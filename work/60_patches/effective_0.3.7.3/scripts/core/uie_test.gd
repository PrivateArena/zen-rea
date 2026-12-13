extends Node










var world: World
var dir: = ""
var ok: = true
const CID: = "swordsman"


func run(p_world: World, args: Array) -> void :
	world = p_world
	dir = str(args[args.find("--uie-test") + 1])
	DirAccess.make_dir_recursive_absolute(dir)
	var tag: = ("dark" if args.has("dark") else "light") + ("_select" if args.has("select") else "_town")
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	var m: Menus = world.menus
	m.dark_ui.set_on(args.has("dark"))
	Save.set_setting("dark_ui", args.has("dark"))

	for slot in GameData.COSMETIC_SLOTS:
		var ids: Array = GameData.COSMETICS.keys().filter( func(id): return str(GameData.COSMETICS[id].slot) == slot)
		for id in ids.slice(0, 6):
			Save.add_cosmetic(str(id))
	var lk: = Save.look(CID)
	lk["name"] = "Tester"
	Save.set_look(CID, lk)
	if args.has("select"):
		m.show_class_select(CID)
		await _wait(2.0)
	else:
		world.enter_town(CID)
		await _wait(4.0)
	m._wardrobe_from_rail(CID)
	await _wait(1.5)
	var rail_on: bool = m._rail != null and is_instance_valid(m._rail) and m._rail.visible
	var rail_ids: Array = m._rail_items.map( func(it): return str(it[0]))
	_check("rail beside it mode=%s rail=%s items=%s" % [m._mode, rail_on, rail_ids], m._mode == "wardrobe" and rail_on and rail_ids.has("wardrobe"))
	var win: = _window(m)
	if win != null:
		var r: = win.get_global_rect()
		var view: = get_viewport().get_visible_rect().size
		_check("window %s in view %s rail_right=%.0f" % [r, view, m._rail.get_global_rect().end.x if rail_on else 0.0], 
			r.position.y >= 0.0 and r.end.y <= view.y and r.end.x <= view.x and ( not rail_on or r.position.x >= m._rail.get_global_rect().end.x))
	await _shot(tag + "_1_open")

	var before: = Save.look(CID)
	for f in ["hair", "hair_color", "cloth"]:
		await _press(m, "wr_step", "%s:1" % f)
	var after: = Save.look(CID)
	_check("steps hair %d->%d colour %d->%d cloth %d->%d" % [int(before.hair), int(after.hair), int(before.hair_color), int(after.hair_color), int(before.cloth), int(after.cloth)], 
		int(after.hair) != int(before.hair) and int(after.hair_color) != int(before.hair_color))

	var hat: = ""
	for id in Save.owned_cosmetics():
		if str(GameData.COSMETICS[id].slot) == "top":
			hat = str(id)
			break
	Save.wear_cosmetic(CID, "top", hat)
	var edit: = _find(m, "wr_style_name") as LineEdit
	if edit != null:
		edit.text = "Rojo"
	await _press(m, "wr_style_save", true)
	var saved: Dictionary = m._look_style_now(CID)
	_check("style saved n=%d hat=%s" % [Save.sets("look:" + CID).size(), hat], Save.sets("look:" + CID).size() == 1)

	await _press(m, "wr_step", "hair:1")
	Save.wear_cosmetic(CID, "top", "")
	await _press(m, "wr_style", 0)
	_check("style put back same=%s" % (m._look_style_key(m._look_style_now(CID)) == m._look_style_key(saved)), 
		m._look_style_key(m._look_style_now(CID)) == m._look_style_key(saved))
	await _shot(tag + "_2_styles")

	var show0: = str(Save.look(CID).get("show", ""))
	await _press(m, "wr_seen", 1)
	_check("seen as %s -> %s" % [show0, str(Save.look(CID).get("show", ""))], str(Save.look(CID).get("show", "")) != show0)

	var ne: = _find(m, "wr_name") as LineEdit
	if ne != null:
		ne.text = "Nuevo"
		ne.text_submitted.emit(ne.text)
		await _wait(0.4)
	_check("renamed to %s" % Save.char_name(CID), Save.char_name(CID) == "Nuevo")
	ne = _find(m, "wr_name") as LineEdit
	_check("name box locked now editable=%s" % (ne.editable if ne != null else true), ne != null and not ne.editable)
	_check("rename refused: '%s'" % m._closet_rename(CID, "Otro"), m._closet_rename(CID, "Otro") != "" and Save.char_name(CID) == "Nuevo")
	await _shot(tag + "_3_name")

	Save.set_setting("kit_look", true)
	var kind: = "kit:" + CID
	while not Save.sets(kind).is_empty():
		Save.delete_set(kind, 0)
	var want: String = m._look_style_key(m._look_style_now(CID))
	Save.save_set(kind, "K", m._kit_now(CID))
	var lk2: = Save.look(CID)
	lk2["hair"] = 1 if int(lk2.hair) != 1 else 2
	Save.set_look(CID, lk2)
	m._kit_apply(CID, Save.sets(kind)[0].value)
	_check("build kept the style", m._look_style_key(m._look_style_now(CID)) == want)
	Save.set_setting("kit_look", false)
	var kit_off: Dictionary = m._kit_now(CID)
	_check("option off: no look in a build", not kit_off.has("look"))

	m._wardrobe_leave()
	await _wait(0.6)
	_check("left to mode=%s" % m._mode, m._mode == ("class_select" if args.has("select") else "town"))
	print("UIE done ok=%s" % ok)
	get_tree().quit()


func _check(what: String, good: bool) -> void :
	print("UIE %s %s" % ["OK " if good else "BAD", what])
	if not good:
		ok = false



func _window(m: Menus) -> Control:
	for c in m._root.get_children():
		if c is Control and not c.is_queued_for_deletion() and not c.has_meta("login_bg") and (c as Control).find_children("*", "ScrollContainer", true, false).size() > 0:
			return c
	return null


func _find(m: Menus, meta: String, value: Variant = null) -> Control:
	for c in m._root.find_children("*", "Control", true, false):
		if c.has_meta(meta) and not c.is_queued_for_deletion() and (value == null or c.get_meta(meta) == value):
			var gone: = false
			var p: Node = c
			while p != null:
				if p.is_queued_for_deletion():
					gone = true
					break
				p = p.get_parent()
			if not gone:
				return c
	return null


func _press(m: Menus, meta: String, value: Variant) -> void :
	var b: = _find(m, meta, value) as Button
	if b == null:
		_check("no button %s=%s" % [meta, value], false)
		return
	b.pressed.emit()
	await _wait(0.4)


func _shot(name: String) -> void :
	await _wait(0.5)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
