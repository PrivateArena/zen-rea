extends Node











var world: World
var dir: = ""
var ok: = true
var sent: Array = []
var ch
var m: Menus


func run(p_world: World, args: Array) -> void :
	world = p_world
	dir = str(args[args.find("--joinask-test") + 1])
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	m = world.menus
	world.enter_town("swordsman")
	await _wait(2.5)
	m.close()
	m.enter_town_mode()
	ch = world.channel
	ch.join_enet("")
	await _wait(1.0)
	_check("channel in", ch.is_in())
	ch.test_sink = func(to: int, kind: String, a: Array): sent.append([to, kind, a])
	var lk: = func(n: String, g: String) -> Dictionary: return {"name": n, "gender": g, "hair": 3, "hair_color": 2, "cloth": 0}


	var people: = [[7, "Ayame", "mage", "ROOMA", true], [8, "Bruno", "swordsman", "ROOMA", false], [9, "Ciro", "archer", "", false], 
		[10, "Dana", "acolyte", "ROOMF", true], [11, "Gus", "thief", "ROOMF", false], [12, "Hana", "merchant", "ROOMF", false], 
		[13, "Ivo", "mage", "ROOMF", false], [14, "Eiko", "thief", "ROOMG", false], [15, "Fio", "archer", "", false]]
	for p in people:
		ch._set_member(int(p[0]), {"name": p[1], "class": p[2], "look": lk.call(p[1], "f"), "views": {"head": "", "extras": []}, 
			"ft": "#A%03d" % int(p[0]), "room": p[3], "lead": p[4]})
	await _wait(0.5)
	await _asker()
	await _leader()
	await _accept_joins()
	await _friends()
	print("JOINASK lines=%s" % str(ch.lines.slice(-30).map( func(l): return str(l[1]))))
	print("JOINASK done ok=%s" % ok)
	get_tree().quit()



func _asker() -> void :

	ch._set_member(16, {"name": "Kai", "class": "mage", "look": {"name": "Kai", "gender": "m", "hair": 3, "hair_color": 2, "cloth": 0}, 
		"views": {"head": "", "extras": []}, "ft": "#A016", "room": "ROOMK", "lead": true})
	_check("alone leader has no party (%s)" % ch.join_why(16), not ch.has_party(16) and ch.join_why(16) == tr("No tiene party") and ch.can_invite(16))
	_check("Ayame has a party", ch.has_party(7) and ch.has_party(8))
	_check("leader of Bruno is Ayame", ch.party_leader_of(8) == 7)
	_check("no party, no ask: %s" % ch.join_why(9), ch.join_why(9) != "")
	_check("full party: %s" % ch.join_why(11), ch.join_why(11) == tr("Su party está llena"))
	_check("leader away: %s" % ch.join_why(14), ch.join_why(14) == tr("Su líder no está en el canal"))

	m.show_trade_menu(-8, Vector2(420, 260))
	await _wait(0.6)
	_menu_items("menu_bruno")
	await _shot("1_menu_bruno")
	await _clear_popups()
	m.show_trade_menu(-11, Vector2(420, 260))
	await _wait(0.6)
	_menu_items("menu_full")
	await _shot("1b_menu_full")
	await _clear_popups()

	sent.clear()
	ch.ask_join(8)
	_check("request to the leader %s" % str(sent), sent.size() == 1 and sent[0][0] == 7 and sent[0][1] == "pj")
	_check("pending", int(ch.join_ask.get("to", 0)) == 7)
	await _wait(0.6)
	await _shot("2_asking_bar")

	ch.ask_join(8)
	_check("one pending (%s)" % ch.join_why(8), sent.size() == 1)

	ch._on_from(7, "pj_no", ["no"])
	_check("refused clears", ch.join_ask.is_empty())
	_check("refused line", str(ch.lines[-1][1]) == tr("%s rechazó tu solicitud.") % "Ayame")

	ch.ask_join(8)
	_check("cooldown (%s)" % str(ch.lines[-1][1]), sent.size() == 1)
	ch._join_asked_at[7] = float(ch._join_asked_at[7]) - 11.0
	ch.ask_join(8)
	_check("after the cooldown", sent.size() == 2)

	ch._on_from(7, "pj_no", ["full"])
	_check("full line", str(ch.lines[-1][1]) == tr("La party de %s está llena.") % "Ayame")

	ch._join_asked_at[7] = -99.0
	sent.clear()
	ch.ask_join(7)
	_check("asked the leader directly", sent.size() == 1 and sent[0][0] == 7)
	var t0: = Time.get_ticks_msec()
	while not ch.join_ask.is_empty() and Time.get_ticks_msec() - t0 < 35000:
		await _wait(0.5)
	var took: = (Time.get_ticks_msec() - t0) / 1000.0
	_check("timeout after %.1f s" % took, ch.join_ask.is_empty() and took > 29.0 and took < 32.0)
	_check("timeout line", str(ch.lines[-1][1]) == tr("%s no respondió.") % "Ayame")

	var n: int = ch.lines.size()
	ch._on_from(7, "pj_no", ["no"])
	_check("stale answer ignored", ch.lines.size() == n)
	await _wait(0.5)
	await _shot("3_timeout_log")



func _leader() -> void :
	var opened: bool = await ch._open_room()
	_check("room opened", opened)
	ch._info_key = ""
	ch._send_info()
	await _wait(0.5)
	_check("leader flag", world.net.is_host() and str(ch.members[1].get("room", "")) != "")

	_check("alone in its room is no party", not ch.in_party() and ch.join_why(8) != tr("Sal de tu party primero."))
	sent.clear()

	ch._on_from(9, "pj", [])
	_check("request listed", ch.join_asks.size() == 1 and int(ch.join_asks[0].from) == 9)
	await _wait(0.6)
	await _shot("4_leader_row")

	ch._on_from(9, "pj", [])
	_check("one row per asker", ch.join_asks.size() == 1)

	ch.answer_join(9, false)
	_check("refusal sent %s" % str(sent), sent.size() == 1 and sent[0] == [9, "pj_no", ["no"]])

	ch._on_from(9, "pj", [])
	_check("spam ignored", ch.join_asks.is_empty() and sent.size() == 1)

	ch._join_heard[9] = -99.0
	ch._on_from(9, "pj", [])
	sent.clear()
	await ch.answer_join(9, true)
	_check("accept invites %s" % str(sent), sent.size() == 1 and sent[0][0] == 9 and sent[0][1] == "inv" and str(sent[0][2][0]) == ch.room_key())

	sent.clear()
	ch._on_from(8, "pj", [])
	_check("asker in a party %s" % str(sent), sent.size() == 1 and sent[0] == [8, "pj_no", ["in"]] and ch.join_asks.is_empty())

	var keep: Array = world.net.roster.duplicate()
	var full: Array = []
	for i in int(ch.PARTY_MAX):
		full.append({"id": 1 + i, "name": "P%d" % i, "class": "swordsman"})
	world.net.roster = full
	sent.clear()
	ch._on_from(15, "pj", [])
	_check("full party %s" % str(sent), sent.size() == 1 and sent[0] == [15, "pj_no", ["full"]])

	world.net.roster = keep
	ch._join_heard[15] = -99.0
	ch._on_from(15, "pj", [])
	world.net.roster = full
	sent.clear()
	await ch.answer_join(15, true)
	_check("filled meanwhile %s" % str(sent), sent.size() == 1 and sent[0] == [15, "pj_no", ["full"]])
	world.net.roster = keep

	Save.set_setting("chat_muted", ["Ciro"])
	ch._join_heard[9] = -99.0
	sent.clear()
	ch._on_from(9, "pj", [])
	_check("muted ignored", ch.join_asks.is_empty() and sent.is_empty())
	Save.set_setting("chat_muted", [])

	ch._join_heard[9] = -99.0
	ch._on_from(9, "pj", [])
	ch.join_asks[0]["until"] = Time.get_ticks_msec() / 1000.0 + 0.5
	await _wait(1.0)
	_check("leader row expires", ch.join_asks.is_empty())

	for id in [9, 15]:
		ch._join_heard[id] = -99.0
		ch._on_from(id, "pj", [])
	await _wait(0.6)
	await _shot("5_leader_two_rows")
	ch.join_asks.clear()
	ch.changed.emit()
	world.net.leave()
	await _wait(0.5)




func _accept_joins() -> void :
	ch._info_key = ""
	ch._send_info()
	_check("out of the party", world.net.mode == "")
	var dummy: = ENetMultiplayerPeer.new()
	var port: = 24731
	_check("dummy room", dummy.create_server(port, 3) == OK)
	ch._join_asked_at.clear()
	sent.clear()
	ch.ask_join(8)
	_check("asked again", int(ch.join_ask.get("to", 0)) == 7)
	ch._on_from(7, "inv", ["127.0.0.1:%d" % port, "Ayame"])
	_check("no second question", ch.invites.is_empty())
	_check("joining (%s, wait=%s)" % [world.net.mode, ch.room_wait], world.net.mode == "client" and ch.room_wait == "joining")
	var t0: = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 3000:
		dummy.poll()
		await _wait(0.1)
	_check("connected to the room", world.net.mode == "client" and world.net.multiplayer.multiplayer_peer != null\
	and world.net.multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED)
	await _shot("6_joining")

	ch._on_from(10, "inv", ["127.0.0.1:1", "Dana"])
	_check("unasked invite while in a room -> busy %s" % str(sent.back()), sent.back()[1] == "inv_busy")
	world.net.leave()
	dummy.close()
	await _wait(0.3)
	ch._on_from(10, "inv", ["127.0.0.1:1", "Dana"])
	_check("unasked invite is a row", ch.invites.size() == 1)
	await _wait(0.5)
	await _shot("7_plain_invite")
	ch.invites.clear()
	ch.changed.emit()




func _friends() -> void :
	ch._join_asked_at.clear()
	var code: int = Town.channel_code(ch.joined_town if ch.joined_town != "" else "prontera", maxi(1, ch.number))
	world.friends.list = [
		{"id": 1, "name": "Bruno", "tag": "#A008", "class": "swordsman", "job": "knight", "state": "friend", "online": true, "place": "town", "channel": code}, 
		{"id": 2, "name": "Ciro", "tag": "#A009", "class": "archer", "job": "", "state": "friend", "online": true, "place": "town", "channel": code}, 
		{"id": 3, "name": "Gus", "tag": "#A011", "class": "thief", "job": "", "state": "friend", "online": true, "place": "town", "channel": code}]
	world.friends.loaded = true
	m.show_friends()
	await _wait(0.8)
	await _shot("8_friends")
	var asks: Array = m.find_children("*", "Button", true, false).filter( func(b): return b.is_visible_in_tree() and str(b.text) == tr("Pedir unirse"))
	_check("friends: two «Pedir unirse» (%d)" % asks.size(), asks.size() == 2)
	sent.clear()
	var live: Array = asks.filter( func(b): return b.modulate.a > 0.9)
	_check("friends: one usable (full one greyed)", live.size() == 1)
	if not live.is_empty():
		live[0].pressed.emit()
		await _wait(0.5)
	_check("friends: asked Ayame %s" % str(sent), sent.size() == 1 and sent[0][0] == 7 and sent[0][1] == "pj")
	await _shot("9_friends_asked")
	m.close()


func _menu_items(tag: String) -> void :
	for p in m._root.get_children():
		if p is PopupMenu:
			var items: = []
			for i in p.item_count:
				items.append("%s%s" % [p.get_item_text(i), " [off]" if p.is_item_disabled(i) else ""])
			print("JOINASK %s %s" % [tag, str(items)])


func _clear_popups() -> void :
	for c in m._root.get_children():
		if c is PopupMenu:
			c.hide()
			c.queue_free()
	await _wait(0.2)


func _check(what: String, cond: bool) -> void :
	if not cond:
		ok = false
	print("JOINASK %s %s" % ["ok" if cond else "FAIL", what])




func _wait(t: float) -> void :
	_heard()
	await get_tree().create_timer(t, true, false, true).timeout
	_heard()


func _heard() -> void :
	if ch == null:
		return
	for id in ch.members:
		if int(id) != 1:
			ch._heard[id] = Time.get_ticks_msec() / 1000.0


func _shot(label: String) -> void :
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, label])
