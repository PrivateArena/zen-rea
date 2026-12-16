extends Node







func run(world: World, args: Array) -> void :
	var dir: = str(args[args.find("--dropclip-test") + 1])
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.set_setting("onboarded", true)
	var m = world.menus
	m.show_album()
	for i in 20:
		await get_tree().process_frame
	var picks: Array = m.find_children("*", "OptionButton", true, false)
	var bad: = 0
	if picks.is_empty():
		print("DROPCLIP no dropdown")
		bad += 1
	else:
		picks.sort_custom( func(a, b): return a.item_count > b.item_count)
		var o: OptionButton = picks[0]
		o.select(o.item_count - 1)
		o.show_popup()
		for i in 6:
			await get_tree().process_frame
		var pop: = o.get_popup()
		var view: = get_viewport().get_visible_rect().size
		var r: = Rect2(Vector2(pop.position), Vector2(pop.size))
		var inside: = r.position.y >= 0.0 and r.end.y <= view.y + 0.5 and r.position.x >= 0.0 and r.end.x <= view.x + 0.5
		print("DROPCLIP items=%d view=%s popup=%s inside=%s max=%s min=%s scale=%s" % [o.item_count, view, r, inside, pop.max_size, pop.get_contents_minimum_size(), pop.content_scale_factor])
		if not inside:
			bad += 1
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/dropclip.png" % dir)
	print("DROPCLIP bad=%d" % bad)
	get_tree().quit()
