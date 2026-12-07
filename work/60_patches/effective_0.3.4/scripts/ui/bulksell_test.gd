extends Node






func run(world: World, args: Array) -> void :
	var at: = args.find("--bulksell-test")
	var dir: = str(args[at + 1]) if args.size() > at + 1 else "user://bulksell"
	DirAccess.make_dir_recursive_absolute(dir)
	var m = world.menus
	await _wait(1.5)
	Save.storage().clear()
	for i in 6:
		var it: = Equipment.make("gryphon_ears", 0)
		it["uid"] = "bs_%d" % i
		if i == 1:
			it["lock"] = true
		if i == 2:
			it["refine"] = 4
		Save.storage().append(it)
	Save.set_loadout_slot("swordsman", "mid", "bs_3")
	var coins0: = Save.material("legend_coin")
	m.show_loadout("swordsman")
	await _wait(0.6)
	print("BULKSELL twins=%d" % m._store_twins(Save.storage_item("bs_0")).size())
	m._confirm_store_sell("swordsman", "bs_0")
	await _wait(0.6)
	await _shot(dir, "1_window")
	m._storage_sell_twins("swordsman", Save.storage_item("bs_0"))
	await _wait(0.6)
	var left: Array = Save.storage().map( func(o): return str(o.uid))
	print("BULKSELL left=%s coins=+%d" % [str(left), Save.material("legend_coin") - coins0])
	await _shot(dir, "2_sold")
	get_tree().quit()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout


func _shot(dir: String, name: String) -> void :
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
