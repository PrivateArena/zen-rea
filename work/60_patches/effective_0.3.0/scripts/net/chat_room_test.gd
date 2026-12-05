extends Node







const Bot = preload("res://scripts/net/channel_bot.gd")
const TownChannel = preload("res://scripts/net/town_channel.gd")

var world: World
var _bots: Array = []
var _dir: = ""


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--chatroom-test")
	_dir = str(args[at + 1]) if args.size() > at + 1 else "user://chatroom"
	DirAccess.make_dir_recursive_absolute(_dir)
	await _wait(1.5)
	world.enter_town("swordsman")
	await _wait(2.0)
	world.menus.enter_town_mode()
	if not world.channel.join_enet(""):
		print("ROOMTEST no channel: %s" % world.channel.error)
		get_tree().quit(1)
		return
	await _wait(1.0)
	var town: Town = world.town
	var spots: = [Vector3(-4.5, 0, -2.5), Vector3(4.5, 0, -3.0), Vector3(-1.0, 0, -6.5), Vector3(2.0, 0, 3.0), Vector3(-3.0, 0, 3.5), Vector3(5.5, 0, 2.0)]
	for i in spots.size():
		var b: = RoomBot.new()
		b.name = "RoomBot%d" % i
		b.info = Bot.make_info(i + 3)
		b.info["tk"] = "%08x%04x" % [randi() & 2147483647, i]

		if i == spots.size() - 1:
			b.info["name"] = _bots[4].info.name
		b.pos = town.hero.position + spots[i]
		add_child(b)
		_bots.append(b)
		await _wait(0.15)
	await _wait(3.0)
	var ch: TownChannel = world.channel
	print("ROOMTEST members=%d" % ch.members.size())

	_bots[0].open({"t": "Busco party Glast Heim", "k": "party", "c": 6, "l": false}, "")
	_bots[1].open({"t": "Vendo cartas de MVP baratas", "k": "trade", "c": 4, "l": true}, "poring")
	_bots[2].open({"t": "Charla en español", "k": "chat", "c": 10, "l": false}, "")
	await _wait(2.5)
	var fakes: = town._crowd._people.filter( func(p): return p.role == "chatroom").size()
	print("ROOMTEST rooms=%d signs=%d fake_rooms_left=%d" % [ch.rooms().size(), town._crowd._room_signs.size(), fakes])
	await _shot("1_plaza_signs")

	var ui = town._crowd.room_ui
	ui.knock(_bots[0].my_id, ch.room_info(_bots[0].rid))
	await _wait(1.5)
	_bots[3].join(_bots[0], "")
	await _wait(1.5)
	_bots[0].say("¡Bienvenidos! Falta un sacer y salimos")
	await _wait(0.6)
	ch.room_say("Hola, soy Knight, ¿llevan mapa?")
	await _wait(0.6)
	_bots[3].say("Yo voy de wizard")
	await _wait(1.2)
	print("ROOMTEST in_room=%s people=%d lines=%d sat=%s heard: in=%d out=%d" % [ch.room_id() == _bots[0].rid, 
		ch.room_people(ch.room_id()).size(), ch.room_lines.size(), town.sitting, _bots[3].heard_room, _bots[2].heard_room])
	await _shot("2_party_room")

	var names: Array = ui._list.get_children().filter( func(b): return not str(b.text).contains(Save.char_name("swordsman")))
	if names.size() > 1:
		(names[1] as Button).pressed.emit()
		await _wait(0.6)
		await _shot("3_member_menu")
		for c in ui.get_children():
			if c is PopupMenu:
				c.hide()
	await _wait(0.3)

	ch.leave_room()
	await _wait(0.8)
	ui.knock(_bots[1].my_id, ch.room_info(_bots[1].rid))
	await _wait(0.6)
	await _shot("4_password")
	ui._dialog_input.text = "porin"
	ui._dialog_input.text_submitted.emit("porin")
	await _wait(1.2)
	print("ROOMTEST dialog=%s pos=%s vis=%s size=%s" % [ui._dialog != null and is_instance_valid(ui._dialog), ui._dialog.position if ui._dialog != null else Vector2.ZERO, ui._dialog.is_visible_in_tree() if ui._dialog != null else false, ui._dialog.size if ui._dialog != null else Vector2.ZERO])
	await _shot("5_password_wrong")
	ui._dialog_input.text = "poring"
	ui._dialog_input.text_submitted.emit("poring")
	await _wait(1.5)
	print("ROOMTEST locked_in=%s" % (ch.room_id() == _bots[1].rid))
	await _shot("6_trade_room")
	ch.leave_room()
	await _wait(0.8)

	town._crowd.room_button()
	await _wait(0.5)
	ui._dialog_input.text = "Busco amigos para charlar"
	await _shot("7_open_dialog")
	ui._dialog_input.text_submitted.emit(ui._dialog_input.text)
	await _wait(1.5)
	_bots[4].join_id(ch.my_id(), ch.room_id(), "")
	await _wait(1.5)
	_bots[4].say("hola! de dónde sos?")
	await _wait(1.0)
	print("ROOMTEST own=%s guests=%s" % [ch.room_id() != "", str(ch.my_room.get("m", []))])

	await _wait(7.0)
	print("ROOMTEST namesake heard=%d guest_heard=%d guest_kept=%s" % [_bots[5].heard_room, _bots[4].heard_room, (ch.my_room.get("m", []) as Array).has(str(_bots[4].info.tk))])
	await _shot("8_own_room")
	ui.open_dialog(true)
	await _wait(0.5)
	await _shot("9_settings")
	ui._close_dialog()

	town.sitting = false
	await _wait(2.0)
	print("ROOMTEST left=%s heir_has_room=%s" % [ch.room_id() == "", _bots[4].rid != ""])

	Save.data.stats["play_time"] = 3600.0 * 12 + 60 * 34
	town._crowd._send_chat("/played")
	town._crowd._send_chat("/played")
	print("ROOMTEST played: %s | %s" % [ch.lines[-2][1], ch.lines[-1][1]])
	await _shot("10_after_leaving")
	get_tree().quit()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout


func _shot(name: String) -> void :
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_dir, name])



class RoomBot extends Node:
	var info: Dictionary
	var pos: Vector3
	var my_id: = 0
	var rid: = ""
	var pw: = ""
	var cr: = {}
	var in_room: = ""
	var heard_room: = 0
	var members: = {}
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
			_send_u("pos", [snappedf(pos.x, 0.06), snappedf(pos.z, 0.06), 0, 2 if rid != "" or in_room != "" else RoVisual.PC_IDLE])

	func _hi() -> void :
		var i: = info.duplicate()
		if not cr.is_empty():
			i["cr"] = cr
		if in_room != "":
			i["in"] = in_room
		_send("hi", [i])

	func open(room: Dictionary, p_pw: String) -> void :
		rid = "%08x" % (randi() & 2147483647)
		pw = p_pw
		cr = room.duplicate()
		cr["id"] = rid
		cr["m"] = []
		cr["n"] = []
		_hi()

	func join(owner: Node, p: String) -> void :
		join_id(owner.my_id, owner.rid, p)

	func join_id(owner_id: int, room_id: String, p: String) -> void :
		_send("to", [owner_id, "cr_join", [room_id, p]])

	func say(text: String) -> void :
		_send("rsay", [rid if rid != "" else in_room, "%s : %s" % [info.name, text]])

	func _got(kind: String, args: Array) -> void :
		match kind:
			"all":
				members = args[0]
			"add":
				members[int(args[0])] = args[1]
			"rsaid":
				heard_room += 1
			"from":
				var from: = int(args[0])
				var what: = str(args[1])
				var a: Array = args[2]
				if what == "cr_join":
					var n: = str(members.get(from, {}).get("name", "?"))
					var t: = str(members.get(from, {}).get("tk", ""))
					if rid == "" or str(a[0]) != rid:
						_send("to", [from, "cr_no", [str(a[0]), "gone"]])
					elif pw != "" and str(a[1]) != pw:
						_send("to", [from, "cr_no", [rid, "pass"]])
					else:
						if not (cr.m as Array).has(t):
							cr.m.append(t)
							cr.n.append(n)
						_hi()
						_send("to", [from, "cr_ok", [rid]])
				elif what == "cr_ok":
					in_room = str(a[0])
					_hi()
				elif what == "cr_give":
					rid = str(a[0])
					in_room = ""
					pw = str(a[4])
					cr = {"id": rid, "t": str(a[1]), "k": str(a[2]), "c": int(a[3]), "l": pw != "", "m": a[5], "n": a[7]}
					_hi()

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
