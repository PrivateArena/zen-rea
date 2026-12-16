extends Node








func run(world: World, args: Array) -> void :
	var dir: = str(args[args.find("--wardhover-test") + 1])
	await get_tree().create_timer(1.5, true, false, true).timeout
	var cid: = "swordsman"
	for id in GameData.COSMETICS.keys().slice(0, 40):
		Save.add_cosmetic(str(id))
	world.menus.show_wardrobe(cid)
	await get_tree().create_timer(0.6, true, false, true).timeout
	var cells: Array = world.menus.find_children("*", "Button", true, false).filter( func(b):
		return b.has_meta("hover") and str((b.get_meta("hover") as Dictionary).get("side", "")) == "right" and b.is_visible_in_tree())
	var preview: Control = null
	for n in world.menus.find_children("*", "VBoxContainer", true, false):
		if n.get_script() != null and str(n.get_script().resource_path).ends_with("look_preview.gd"):
			preview = n
			break
	print("WARDHOVER cells=%d preview=%s" % [cells.size(), str(preview.get_global_rect()) if preview != null else "-"])
	var hc: Array = world.get_children().filter( func(n): return n is HoverCard)
	var fails: = 0
	if hc.is_empty() or cells.is_empty() or preview == null:
		print("WARDHOVER fails=1 (no hover card / cells / preview)")
		get_tree().quit()
		return


	var vh: = get_viewport().get_visible_rect().size.y
	cells = cells.filter( func(b): return b.get_global_rect().position.y > 0.0 and b.get_global_rect().end.y < vh)
	if cells.is_empty():
		print("WARDHOVER fails=1 (no cell in view)")
		get_tree().quit()
		return
	cells.sort_custom( func(a, b): return a.get_global_rect().position.x < b.get_global_rect().position.x)
	var picks: = [cells[0], cells[cells.size() / 2], cells.back()]
	for i in picks.size():
		hc[0].test_target = picks[i]
		await get_tree().create_timer(0.5, true, false, true).timeout
		await RenderingServer.frame_post_draw
		var card: Control = hc[0]._card
		var cr: = Rect2(card.global_position, card.get_combined_minimum_size() * card.scale) if card != null else Rect2()
		var hit: = cr.intersects(preview.get_global_rect())
		if hit or card == null:
			fails += 1
		print("WARDHOVER %d cell=%s card=%s covers_preview=%s" % [i, str(picks[i].get_global_rect()), str(cr), str(hit)])
		get_viewport().get_texture().get_image().save_png("%s/wardhover_%d.png" % [dir, i])
	hc[0].test_target = null
	print("WARDHOVER fails=%d" % fails)
	get_tree().quit()
