extends Node






var world: World
var dir: = ""


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--uifb-test")
	dir = str(args[at + 1]) if at + 1 < args.size() else "user://uifb"
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	var m: Menus = world.menus
	m.close()
	get_tree().paused = false
	for c in ["poring_card", "lunatic_card", "fabre_card", "chonchon_card", "baphomet_card"]:
		Save.add_card(c)
	Save.set_equipped_cards(["poring_card"])
	Save.save_set("cards", "Farm", ["poring_card", "lunatic_card"])
	for id in ["signum_crucis", "spider_web", "faith", "grand_cross", "meteor_storm", "magnum_break"]:
		Save.add_plagiarism(id)
	for p in GameData.PETS.keys().slice(0, 6):
		Save.add_pet(str(p))
	m.show_build_manager("swordsman")
	await _wait(0.5)
	var bm: Node = null
	for n in m._root.find_children("*", "VBoxContainer", true, false):
		if n.get_script() != null and str(n.get_script().resource_path).ends_with("build_manager.gd"):
			bm = n
	print("UF bm=%s" % [bm != null])
	if bm == null:
		get_tree().quit()
		return

	bm._sel = "cards"
	bm._refresh()
	await _shot("1_cards_sets")
	var miss: String = m._load_card_set(Save.sets("cards")[0].value)
	print("UF cardset worn=%s miss='%s'" % [str(Save.equipped_cards()), miss])
	bm._refresh()
	await _shot("1b_cards_set_on")

	var tabs: Array = GameData.pact_tabs()
	var other: = ""
	for id in GameData.PACTS:
		if str(GameData.PACTS[id].tab) == str(tabs[1].id) and GameData.pact_shown(str(id)):
			other = tr(str(GameData.PACTS[id].name)).split(" ")[0]
			break
	bm._sel = "pacts"
	bm._pact_tab = str(tabs[0].id)
	bm._pact_query = other
	bm._refresh()
	await _shot("2_pacts_search")
	print("UF pacts query='%s' rows=%d" % [other, _rows(bm)])

	bm._sel = "plag"
	bm._plag_tab = "support"
	bm._plag_query = "meteor"
	bm._refresh()
	await _shot("3_plag_search")
	print("UF plag rows=%d" % _rows(bm))

	bm._sel = "pet"
	bm._pet_query = tr(str(GameData.PETS[GameData.PETS.keys()[0]].name)).left(4)
	bm._refresh()
	await _shot("4_pet_search")
	print("UF pet query='%s' rows=%d" % [bm._pet_query, _rows(bm)])
	bm._sel = "dishes"
	bm._dish_query = "zzzz"
	bm._refresh()
	await _shot("5_dish_none")
	print("UF dish none rows=%d" % _rows(bm))

	var row: Control = m._oaths_end_row({"tough": 2, "kyrie": 1})
	print("UF oaths children=%d" % row.get_child_count())
	row.queue_free()
	get_tree().quit()



func _rows(bm: Node) -> int:
	var n: = 0
	for s in (bm._right as Node).find_children("*", "ScrollContainer", true, false):
		var list: Node = s.get_child(0)
		for c in list.get_children():
			if c is PanelContainer and not c.is_queued_for_deletion():
				n += 1
	return n


func _shot(name: String) -> void :
	await _wait(0.4)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
