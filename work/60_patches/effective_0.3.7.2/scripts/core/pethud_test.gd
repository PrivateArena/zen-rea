extends Node







var world: World


func run(w: World, args: Array) -> void :
	world = w
	var dir: = str(args[args.find("--pethud-test") + 1])
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/ph_%s.png" % [dir, label])
	await wait.call(1.5)

	Save.set_upgrade_level("pet_companion", 1)
	Save.set_setting("onboarded", true)
	var fails: = 0
	var i: = 0
	for id in GameData.PETS:
		i += 1
		if i % 3 == 0:
			continue
		Save.add_pet(id)

		Save.add_pet_love([id], float([0, 8, 20, 60, 130, 200][i % 6]))
	for id in ["baphomet", "baphomet_jr"]:
		Save.add_pet(id)
	Save.add_pet_love(["baphomet"], 200.0)
	Save.set_active_pet("baphomet")
	Save.set_companions([])
	var m: = world.menus
	m._album_tab = "pets"
	m._pet_tab = "mvp"
	m.show_album()
	await wait.call(0.6)
	await shot.call("mvp")
	Save.set_companions(["baphomet_jr"])
	Save.add_pet_love(["baphomet_jr"], 200.0)
	if not m._duo_on("baphomet"):
		fails += 1
	m._pet_tab = "normal"
	m._pet_sel = "smokie"
	m.show_album()
	await wait.call(0.6)
	await shot.call("normal")

	if m._pet_tiles.has("baphomet_jr"):
		(m._pet_tiles["baphomet_jr"] as Control).gui_input.emit(_click())
	await wait.call(0.3)
	print("PETHUD sel=%s" % m._pet_sel)
	if m._pet_sel != "baphomet_jr":
		fails += 1
	await shot.call("normal_jr")

	var sc: = _scroll(m)
	sc.scroll_vertical = 200
	await wait.call(0.2)
	var top: = sc.scroll_vertical
	m.show_album()
	await wait.call(0.4)
	var after: = _scroll(m).scroll_vertical
	print("PETHUD scroll after=%d" % after)
	if top < 20 or absi(after - top) > 4:
		fails += 1
	m._pet_scroll = 0

	if not Save.data.get("classes") is Dictionary:
		Save.data["classes"] = {}
	if not Save.data.classes.get("druid") is Dictionary:
		Save.data.classes["druid"] = {}
	Save.data.classes.druid["rlv"] = 1
	print("PETHUD wild bond=%s" % Save.wild_bond_open())
	Save.add_pet("eddga")
	Save.set_second_pet("eddga")
	Save.set_companions(["baphomet_jr", "poring"])

	Save.data["setup_class"] = "druid"
	m._pet_tab = "mvp"
	m.show_album()
	await wait.call(0.6)
	await shot.call("druid")
	print("PETHUD druid comps=%s wild=%s" % [Save.companions(), Save.wild_companion()])
	if Save.companions().size() != 2 or Save.wild_companion() != "poring":
		fails += 1
	m._pet_tab = "normal"
	m._pet_sel = "poring"
	m.show_album()
	await wait.call(0.6)
	await shot.call("druid_wild")

	Save.data["setup_class"] = "swordsman"
	m.show_album()
	await wait.call(0.6)
	await shot.call("not_druid")
	print("PETHUD swordsman comps=%s" % [Save.companions()])
	if Save.companions() != ["baphomet_jr"]:
		fails += 1
	print("PETHUD fails=%d" % fails)
	get_tree().quit()


func _click() -> InputEventMouseButton:
	var ev: = InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	return ev


func _scroll(root: Node) -> ScrollContainer:
	for s in root.find_children("*", "ScrollContainer", true, false):
		if (s as ScrollContainer).is_visible_in_tree() and (s as ScrollContainer).get_child(0) is GridContainer and (s as ScrollContainer).get_parent() is HBoxContainer:
			return s
	return null
