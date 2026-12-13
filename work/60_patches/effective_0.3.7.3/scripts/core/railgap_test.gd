extends Node






var world: World


func run(w: World, args: Array) -> void :
	world = w
	var dir: = str(args[args.find("--railgap-test") + 1])
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)

	var cid: = "swordsman"
	if args.has("dev"):
		var keep: = Save.PATH
		Save.PATH = "user://profile_dev.json"
		Save.load_profile()
		Save.PATH = keep
		cid = "merchant"
		print("RAILGAP dev loaded zeny=%d" % Save.zeny())
	Save.set_setting("onboarded", true)


	if not args.has("notown"):
		world.enter_town(cid)
	await wait.call(1.5)
	var m: = world.menus
	if args.has("dark"):
		m.dark_ui.set_on(true)
	if args.has("en"):
		Lang.set_language("en")
	var view: = get_viewport().get_visible_rect().size
	var bad: = 0
	var pages: = [["wardrobe_rail", func(): m._wardrobe_from_rail(cid)], ["auras_rail", func(): m._wardrobe_from_rail(cid);m.show_closet(cid, "auras")]] if args.has("notown") else []
	for pg in pages + [["sheet", func(): m.show_hero_sheet(cid)], ["builds", func(): m.show_build_manager(cid)], 
			["storage", func(): m.show_loadout(cid)], ["album", func(): m.show_album()], 
			["friends", func(): m.show_friends()], ["wardrobe", func(): m.show_closet(cid)], 
			["sheet2", func(): m.show_hero_sheet(cid)], ["storage2", func(): m.show_loadout(cid)], ["sheet3", func(): m.show_hero_sheet(cid)]]:
		if args.has("notown") and not str(pg[0]).ends_with("_rail"):
			continue
		pg[1].call()

		for t in [0.1, 0.2, 0.2, 0.7]:
			await wait.call(t)
			var r0: Control = m._rail
			if r0 != null and is_instance_valid(r0):
				print("RAILGAP   %s rail_x=%.0f alpha=%.0f" % [pg[0], r0.get_global_rect().position.x, r0.modulate.a])
		var rail: Control = m._rail
		var rr: = rail.get_global_rect() if rail != null and is_instance_valid(rail) else Rect2()

		var left: = INF
		for c in m._root.find_children("*", "PanelContainer", true, false):
			var pc: = c as Control
			if not pc.is_visible_in_tree() or (rail != null and rail.is_ancestor_of(pc)):
				continue
			var r: = pc.get_global_rect()
			if r.size.x > view.x * 0.3 and r.position.x >= 0.0:
				left = minf(left, r.position.x)
		var over: = rr.end.x - left
		print("RAILGAP %s view=%s rail=%s window_left=%.0f overlap=%.0f" % [pg[0], view, rr, left, over])
		if over > 0.5:
			bad += 1
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/rg_%s_%dx%d.png" % [dir, pg[0], int(view.x), int(view.y)])

		if not args.has("chain"):
			m.close()
			await wait.call(0.3)
	print("RAILGAP bad=%d" % bad)
	get_tree().quit()
