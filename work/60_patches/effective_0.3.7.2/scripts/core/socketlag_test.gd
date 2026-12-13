extends Node











var world: World


func run(p_world: World, _args: Array) -> void :
	world = p_world
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.set_setting("onboarded", true)
	var ids: Array = GameData.ITEMS.keys().filter( func(i): return Equipment.item_type(Equipment.make(str(i), 0)) != "")
	var n: = 0
	while Save.storage().size() < 690 and n < 5000:
		Save.add_to_storage(Equipment.make(str(ids[n % ids.size()]), 1), true)
		n += 1
	var m = world.menus
	m._store_group = ""
	m.show_socket()
	await get_tree().process_frame
	var times: = []
	for i in 4:
		var t0: = Time.get_ticks_usec()
		m.show_socket()
		times.append((Time.get_ticks_usec() - t0) / 1000.0)
		await get_tree().process_frame
	var cells: Array = m.find_children("*", "Button", true, false).filter( func(c): return c.has_meta("store_it"))
	var lazy: = cells.filter( func(c): return c.has_meta("hover_fn")).size()

	var h: Dictionary = (cells[0].get_meta("hover_fn") as Callable).call() if lazy > 0 else {}

	var t1: = Time.get_ticks_usec()
	for c in cells:
		(c.get_meta("hover_fn") as Callable).call()
	print("SOCKLAG old_hover_cost_ms=%.1f" % ((Time.get_ticks_usec() - t1) / 1000.0))
	print("SOCKLAG pieces=%d cells=%d lazy=%d rebuild_ms=%s hover_title=%s" % [Save.storage().size(), cells.size(), lazy, str(times), str(h.get("title", ""))])
	var ok: bool = cells.size() > 500 and lazy == cells.size() and str(h.get("title", "")) != ""

	var at: = _args.find("--shot")
	if at >= 0 and at + 1 < _args.size():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/socket.png" % str(_args[at + 1]))
	print("SOCKLAG done ok=%s" % ok)
	get_tree().quit()
