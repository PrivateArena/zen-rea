extends Node









const Bot = preload("res://scripts/net/channel_bot.gd")
const TownChannel = preload("res://scripts/net/town_channel.gd")

var world: World
var _bots: Array = []
var _dir: = ""
var _fails: = 0


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--towns-test")
	_dir = str(args[at + 1]) if args.size() > at + 1 else "user://towns"
	DirAccess.make_dir_recursive_absolute(_dir)
	if not Town.can_choose():
		print("TOWNSTEST no payon map here")
		get_tree().quit(1)
		return
	var apart_at: = args.find("--apart")
	if apart_at >= 0 and args.size() > apart_at + 2:
		await _apart(str(args[apart_at + 1]), int(args[apart_at + 2]))
		return
	var party_at: = args.find("--party")
	if party_at >= 0 and args.size() > party_at + 2:
		await _party(str(args[party_at + 1]), int(args[party_at + 2]))
		return

	if "--split" in args or Array(args).any( func(a): return str(a).begins_with("--relay=")):
		await _split()
		return
	Save.set_setting("town", "prontera")
	await _wait(1.5)
	world.enter_town("swordsman")
	await _wait(2.0)
	world.menus.enter_town_mode()
	if not world.channel.join_enet(""):
		print("TOWNSTEST no channel: %s" % world.channel.error)
		get_tree().quit(1)
		return
	await _wait(1.0)
	var ch: TownChannel = world.channel
	var town: Town = world.town

	for i in 4:
		var b: = TownBot.new()
		b.name = "TownBot%d" % i
		b.info = Bot.make_info(i + 3)
		b.info["tk"] = "%08x%04x" % [randi() & 2147483647, i]
		b.info["tw"] = "prontera" if i < 2 else "payon"
		b.pos = town.hero.position + Vector3(-3.0 + 2.0 * i, 0, -3.0)
		add_child(b)
		_bots.append(b)
		await _wait(0.15)
	await _wait(3.0)
	_check("members", ch.members.size() == 5, "members=%d" % ch.members.size())
	_drawn("prontera, start", [0, 1])

	_bots[2].say("hola desde Payon")
	await _wait(0.8)
	_check("payon line heard in prontera", _heard_host("hola desde Payon"), "")
	_check("payon line reaches a prontera bot", _bots[0].heard_text("hola desde Payon"), "")
	ch.say("%s : hola desde Prontera" % Save.char_name("swordsman"))
	await _wait(0.8)
	_check("own line reaches payon bots", _bots[2].heard_text("hola desde Prontera") and _bots[3].heard_text("hola desde Prontera"), "")

	_bots[3].whisper(ch.my_id(), "psst, te veo luego")
	await _wait(0.8)
	_check("whisper across towns", _heard_host("psst, te veo luego"), "")

	_bots[1].open({"t": "Sala en Prontera", "k": "chat", "c": 6, "l": false})
	_bots[2].open({"t": "Sala en Payon", "k": "chat", "c": 6, "l": false})
	await _wait(1.5)
	var signs: Dictionary = town._crowd._room_signs
	_check("room signs in prontera", signs.has(_bots[1].my_id) and not signs.has(_bots[2].my_id), "signs=%s" % str(signs.keys()))
	await _shot("1_prontera")

	await _teleport("payon")
	ch = world.channel
	town = world.town
	_check("in payon", world.map.map_name == "payon" and Town.chosen() == "payon", "map=%s" % world.map.map_name)
	_check("channel kept", ch.is_in() and ch.members.size() == 5, "in=%s members=%d" % [ch.is_in(), ch.members.size()])
	_drawn("payon, after teleport", [2, 3])
	_check("bots see the host in payon", _bots.all( func(b): return b.tw_of(1) == "payon"), str(_bots.map( func(b): return b.tw_of(1))))
	signs = town._crowd._room_signs
	_check("room signs in payon", signs.has(_bots[2].my_id) and not signs.has(_bots[1].my_id), "signs=%s" % str(signs.keys()))
	_bots[0].say("sigo en Prontera")
	await _wait(0.8)
	_check("prontera line heard in payon", _heard_host("sigo en Prontera"), "")
	await _shot("2_payon")

	_bots[0].go("payon")
	await _wait(2.0)
	_drawn("payon, one more came", [0, 2, 3])

	await _teleport("prontera")
	ch = world.channel
	_check("in prontera again", world.map.map_name == Town.map_name() and Town.chosen() == "prontera", "map=%s" % world.map.map_name)
	_check("channel kept again", ch.is_in() and ch.members.size() == 5, "in=%s members=%d" % [ch.is_in(), ch.members.size()])
	_drawn("prontera, back", [1])
	await _shot("3_prontera_back")
	print("TOWNSTEST done fails=%d" % _fails)
	get_tree().quit(1 if _fails > 0 else 0)





func _party(role: String, port: int) -> void :
	Save.set_setting("town", "prontera")
	await _wait(1.5)
	world.enter_town("swordsman" if role == "host" else "archer")
	await _wait(2.0)
	world.menus.enter_town_mode()
	if role == "host":
		if not world.net.host(port):
			print("TOWNSTEST host failed")
			get_tree().quit(1)
			return
		for i in 60:
			if not world.net.ready_peers().is_empty():
				break
			await _wait(0.5)
		print("TOWNSTEST host guests=%d" % world.net.ready_peers().size())
		await _wait(3.0)
		for tw in ["payon", "prontera", "payon"]:
			await _teleport(tw)
			world.net._send_roster()
			print("TOWNSTEST host now %s" % world.map.map_name)
			await _wait(7.0)
			await _shot("party_host_" + tw)
		print("TOWNSTEST host closes")
		get_tree().quit()
		return
	world.net.join("127.0.0.1", port, "archer")
	var last: = ""
	var gone: = 0.0
	for i in 120:
		await _wait(0.5)
		var now: = "%s|%s|%s" % [world.map.map_name, Town.chosen(), world.net.mode]
		if now != last:
			print("TOWNSTEST guest map=%s chosen=%s net=%s" % [world.map.map_name, Town.chosen(), world.net.mode])
			last = now
		if world.net.mode == "" and i > 10:
			gone += 0.5
			if gone > 4.0:
				break
	_check("guest left alone where it stands", Town.party_town == "" and Town.chosen() == "payon" and world.map.map_name == "payon", 
		"party_town=%s chosen=%s map=%s" % [Town.party_town, Town.chosen(), world.map.map_name])
	await _shot("party_guest_end")
	Save.set_setting("town", "prontera")
	print("TOWNSTEST done fails=%d" % _fails)
	get_tree().quit(1 if _fails > 0 else 0)






func _apart(role: String, port: int) -> void :
	Save.set_setting("town", "prontera")
	await _wait(1.5)
	world.enter_town("swordsman" if role == "host" else "archer")
	await _wait(2.0)
	world.menus.enter_town_mode()
	if role == "host":
		if not world.net.host(port):
			print("TOWNSTEST host failed")
			get_tree().quit(1)
			return
		for i in 60:
			if not world.net.ready_peers().is_empty():
				break
			await _wait(0.5)
		await _wait(3.0)
		_check("same town at start", world.net.ready_peers().size() == 1 and world.net.party_apart().is_empty(), 
			"guests=%d apart=%s" % [world.net.ready_peers().size(), world.net.party_apart()])
		_check("start allowed together", not world.menus.party_apart_alert(), "")
		await _wait(3.0)
		await _teleport("payon")
		world.net._send_roster()
		await _wait(3.0)
		var apart: Array = world.net.party_apart()
		_check("guest left behind in prontera", apart.size() == 1 and str(apart[0][1]) == "prontera", str(apart))
		_check("start stopped with Lydia's line", world.menus.party_apart_alert() and str(world.menus.mode()) == "npc_line", "mode=%s" % world.menus.mode())
		await _wait(0.6)
		await _shot("apart_alert")
		world.menus.close()
		world.menus.enter_town_mode()
		var t: = 0.0
		while t < 25.0 and not world.net.party_apart().is_empty():
			await _wait(0.5)
			t += 0.5
		_check("guest came once its window closed", world.net.party_apart().is_empty(), "after %.1f s: %s" % [t, world.net.party_apart()])
		_check("start allowed again", not world.menus.party_apart_alert(), "mode=%s" % world.menus.mode())
		await _wait(2.0)
		await _shot("apart_together")
		print("TOWNSTEST done fails=%d" % _fails)
		get_tree().quit(1 if _fails > 0 else 0)
		return
	world.net.join("127.0.0.1", port, "archer")
	for i in 40:
		if world.net._welcomed:
			break
		await _wait(0.5)
	await _wait(2.0)

	world.menus.show_teleporter("archer")
	await _wait(14.0)
	_check("guest stayed behind with a window open", world.net.my_where() == "prontera", "map=%s mode=%s" % [world.map.map_name, world.menus.mode()])
	world.menus.close()
	world.menus.enter_town_mode()
	for i in 40:
		if world.map.map_name == "payon" and world.town != null:
			break
		await _wait(0.5)
	_check("guest followed to payon", world.map.map_name == "payon", "map=%s" % world.map.map_name)
	await _wait(6.0)
	print("TOWNSTEST done fails=%d" % _fails)
	get_tree().quit(1 if _fails > 0 else 0)


func _teleport(id: String) -> void :
	Save.set_setting("town", id)
	world.enter_town(world.town.class_id, "prontera")
	await _wait(2.5)
	world.menus.enter_town_mode()
	await _wait(2.0)



func _drawn(what: String, want: Array) -> void :
	var town: Town = world.town
	var got: = []
	for i in _bots.size():
		var e: Dictionary = town._party.get( - int(_bots[i].my_id), {})
		if not e.is_empty() and e.get("node") != null and is_instance_valid(e.node):
			got.append(i)
	_check("drawn: " + what, got == want, "drawn=%s want=%s" % [got, want])


func _heard_host(text: String) -> bool:
	for l in world.channel.lines:
		if str(l[1]).contains(text):
			return true
	return false







func _split() -> void :
	var ch: TownChannel = world.channel


	Save._name = "towns_split"
	Save.set_setting("town", "prontera")
	await _wait(1.5)
	world.enter_town("swordsman")
	await _wait(1.0)
	world.menus.enter_town_mode()
	var in_town: = func(tw: String) -> bool:
		for i in 60:
			if ch.is_in() and ch.joined_town == tw:
				return true
			await _wait(0.5)
		return false
	_check("joined prontera alone", await in_town.call("prontera"), "in=%s town=%s ch=%d err=%s" % [ch.is_in(), ch.joined_town, ch.number, ch.error])
	var eos = world.net.eos()
	var pr_n: = ch.number

	var relay: = not "--split" in OS.get_cmdline_user_args()
	_check("prontera listed", int(( await eos.town_list_async(10)).get(pr_n, 0)) >= 1, "town_id=%s" % eos.town_id)

	Save.set_setting("town", "payon")
	world.enter_town("swordsman", "prontera")
	await _wait(1.0)
	_check("in payon map", world.map.map_name == "payon", "map=%s" % world.map.map_name)
	_check("joined payon's channel", await in_town.call("payon"), "in=%s town=%s ch=%d" % [ch.is_in(), ch.joined_town, ch.number])
	_check("payon's channels listed apart", int(( await eos.town_list_async(10)).get(ch.number, 0)) >= 1, "town_id=%s" % eos.town_id)
	if relay:
		eos.town_id = "prontera"
		_check("prontera's channel empty now", int(( await eos.town_list_async(10)).get(pr_n, 0)) == 0, "")
	eos.town_id = Town.chosen()
	var code: = Town.channel_code(ch.joined_town, ch.number)
	_check("friend code", code == 1000 + ch.number and Town.channel_of(code) == ["payon", ch.number], "code=%d" % code)
	_check("friend text", world.friends == null or world.friends.where_text({"online": true, "place": "town", "channel": code}).contains("Payon"), "")

	ch.go_to_channel("prontera", 2)
	Save.set_setting("town", "prontera")
	world.enter_town("swordsman", "prontera")
	_check("friend's channel in prontera", await in_town.call("prontera") and ch.number == 2, "town=%s ch=%d" % [ch.joined_town, ch.number])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/split_prontera.png" % _dir)
	print("TOWNSTEST done fails=%d" % _fails)
	get_tree().quit(1 if _fails > 0 else 0)


func _check(what: String, ok: bool, detail: String) -> void :
	if not ok:
		_fails += 1
	print("TOWNSTEST %s %s %s" % ["ok  " if ok else "FAIL", what, detail])


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout


func _shot(name: String) -> void :
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_dir, name])



class TownBot extends Node:
	var info: Dictionary
	var pos: Vector3
	var my_id: = 0
	var members: = {}
	var heard: Array = []
	var cr: = {}
	var _api: = SceneMultiplayer.new()
	var _t: = 0.0

	func _ready() -> void :
		get_tree().set_multiplayer(_api, get_path())
		_api.server_relay = false
		_api.connected_to_server.connect( func():
			my_id = _api.get_unique_id()
			_hi())
		var peer: = ENetMultiplayerPeer.new()
		peer.create_client("127.0.0.1", TownChannel.PORT)
		_api.multiplayer_peer = peer

	func _process(delta: float) -> void :
		_t -= delta
		if _t <= 0.0 and _api.multiplayer_peer != null and _api.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
			_t = 0.2
			_send_u("pos", [snappedf(pos.x, 0.06), snappedf(pos.z, 0.06), 0, RoVisual.PC_IDLE])

	func _hi() -> void :
		var i: = info.duplicate()
		if not cr.is_empty():
			i["cr"] = cr
		_send("hi", [i])

	func go(tw: String) -> void :
		info["tw"] = tw
		_hi()

	func say(text: String) -> void :
		_send("say", ["%s : %s" % [info.name, text]])

	func whisper(to: int, text: String) -> void :
		_send("to", [to, "w", [text]])

	func open(room: Dictionary) -> void :
		cr = room.duplicate()
		cr["id"] = "%08x" % (randi() & 2147483647)
		cr["m"] = []
		cr["n"] = []
		_hi()

	func tw_of(id: int) -> String:
		return str(members.get(id, {}).get("tw", "?"))

	func heard_text(text: String) -> bool:
		return heard.any( func(l): return str(l).contains(text))

	func _got(kind: String, args: Array) -> void :
		match kind:
			"all":
				members = args[0]
			"add":
				members[int(args[0])] = args[1]
			"said":
				heard.append(str(args[1]))

	func _send(kind: String, args: Array) -> void :
		_m.rpc_id(1, var_to_bytes([kind, args]))

	func _send_u(kind: String, args: Array) -> void :
		_u.rpc_id(1, var_to_bytes([kind, args]))

	@rpc("any_peer", "reliable")
	func _m(data: PackedByteArray) -> void :
		var msg = bytes_to_var(data)
		if msg is Array and msg.size() == 2:
			_got(str(msg[0]), msg[1])

	var _parts: = {}

	@rpc("any_peer", "reliable")
	func _f(seq: int, i: int, n: int, chunk: PackedByteArray) -> void :
		var parts: Array = _parts.get(seq, [])
		if parts.size() != n:
			parts = []
			parts.resize(n)
		parts[i] = chunk
		_parts[seq] = parts
		if parts.any( func(c): return c == null):
			return
		_parts.erase(seq)
		var data: = PackedByteArray()
		for c in parts:
			data.append_array(c)
		_m(data)

	@rpc("any_peer", "unreliable")
	func _u(_data: PackedByteArray) -> void :
		pass
