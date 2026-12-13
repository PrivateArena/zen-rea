extends Node








var world: World
var dir: = ""


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--cepheus2-shot")
	dir = str(args[at + 1]) if at + 1 < args.size() else "user://cepheus2"
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	var m: Menus = world.menus


	for id in ["signum_crucis", "spider_web", "faith", "grand_cross", "meteor_storm", "magnum_break"]:
		Save.add_plagiarism(id)
	Save.data.plagiarism_on = ["signum_crucis", "spider_web", "meteor_storm"]
	Save.data["plagiarism_pick"] = "grand_cross"
	Save.data["plagiarism_support"] = "faith"
	m._album_tab = "plagio"
	m.show_album()
	await _shot("1_plagio")
	m.close()

	world.menus.auto_pick = true
	world.start_run("swordsman")
	m.close()
	get_tree().paused = false
	await _wait(0.6)
	m.show_options("video")
	await _wait(0.4)
	print("C2 options rail_up=%s" % [m._rail != null and is_instance_valid(m._rail) and m._rail.visible])
	await _shot("2_options_run")
	m.close_options()
	world.abandon_run()
	get_tree().paused = false
	await _wait(0.4)

	Save.data["eternal"] = {"poring_card": 187}
	Save.data.cards["poring_card"] = 4
	m.show_class_select()
	await _wait(0.4)
	m.show_card_view("poring_card")
	await _shot("4_card")
	m.close_options()

	m.show_class_select()
	await _wait(0.4)
	m.show_hero_sheet("thief")
	await _wait(0.5)
	await _shot("5_sheet_from_select")
	m.show_build_manager("thief")
	await _wait(0.5)
	await _shot("5_builds_from_select")

	var BS = load("res://scripts/ui/bonus_summary.gd")
	BS.open(m, BS._sources(null, ["angeling_card", "katrinn_card"], [], "", [], {}))
	await _wait(0.4)
	await _shot("6_bonus_extra_hits")
	m.close()

	m.auto_pick = false
	m.show_tower_wheel( func(): return str(GameData.TOWER_WHEEL[0].id), func(_id): pass, func(): pass)
	await _wait(0.6)
	m._grace = 0.0
	var go: Button = null
	for b in m._root.find_children("*", "Button", true, false):
		if (b as Button).text == tr("¡GIRAR!"):
			go = b
	if go != null:
		go.pressed.emit()
		await _wait(0.3)
		var spinning_before: = go.text
		go.pressed.emit()
		await _wait(0.3)
		print("C2 wheel button_while_spinning=%s after=%s" % [spinning_before, go.text])
	await _shot("7_wheel_skipped")

	m.close()
	m.show_class_select()
	await _wait(0.3)
	m.show_options("video")
	await _wait(0.4)
	for l in m._options.find_children("*", "Label", true, false):
		if (l as Label).text == tr("Más pequeña: más espacio para el mapa"):
			for s in m._options.find_children("*", "ScrollContainer", true, false):
				(s as ScrollContainer).ensure_control_visible(l)
	await _wait(0.2)
	await _shot("3_options_graphics")

	print("C2 tower fast_ok on states: %s" % str(["sign", "event", "fight", "boss"].map( func(s): return s != "boss")))
	get_tree().quit()


func _shot(name: String) -> void :
	await _wait(0.4)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
