extends Node












func run(w: World, args: Array) -> void :
	var at: = args.find("--bmsoak-test")
	var pieces: = int(args[at + 1]) if args.size() > at + 1 and str(args[at + 1]).is_valid_int() else 400
	var clicks: = int(args[at + 2]) if args.size() > at + 2 and str(args[at + 2]).is_valid_int() else 200
	var cid: = str(args[at + 3]) if args.size() > at + 3 and not str(args[at + 3]).begins_with("--") else "acolyte"
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.set_setting("onboarded", true)
	var ids: Array = GameData.ITEMS.keys().filter( func(id): return GameData.ITEMS[id].has("slot") and not GameData.ITEMS[id].get("fixed", false))
	var st: = Save.storage()
	for i in pieces:
		var it: = Equipment.make(str(ids[randi() % ids.size()]), randi() % 5)
		it["refine"] = randi() % 11
		it["grade"] = randi() % 5
		it["uid"] = "bm_%d" % i
		st.append(it)

	var piece: = str(args[args.find("--piece") + 1]) if "--piece" in args else ""
	if piece != "":
		var pit: = Equipment.make(piece, 4)
		pit["uid"] = "bm_piece"
		pit["refine"] = 10
		st.append(pit)
	print("BMSOAK storage=%d class=%s" % [st.size(), cid])
	var m = w.menus

	if "--cards" in args:
		var times: = []
		for it in st:
			var t0: = Time.get_ticks_usec()
			var card: Control = HoverCard.build(m._item_hover(it))
			card.free()
			times.append([(Time.get_ticks_usec() - t0) / 1000.0, str(it.id)])
		times.sort_custom( func(a, b): return a[0] > b[0])
		var total: = 0.0
		for t in times:
			total += float(t[0])
		print("BMSOAK cards n=%d avg=%.2fms slowest=%s" % [times.size(), total / maxf(1.0, times.size()), str(times.slice(0, 5))])
	m.show_build_manager(cid)
	for i in 10:
		await get_tree().process_frame
	var bm: Node = null
	for n in m.find_children("*", "", true, false):
		if n.get_script() != null and str(n.get_script().resource_path).ends_with("build_manager.gd"):
			bm = n
	if bm == null:
		print("BMSOAK no build manager")
		get_tree().quit()
		return
	var slots: = ["slot:weapon", "slot:armor", "slot:shield", "slot:garment", "slot:shoes", "slot:acc1", "slot:acc2", "slot:head"]
	var worst: = 0.0
	var sum: = 0.0
	for c in clicks:
		var t0: = Time.get_ticks_usec()
		if c % 2 == 0:
			bm._pick(str(slots[(c / 2) % slots.size()]))
		else:

			var cells: Array = bm.find_children("*", "PanelContainer", true, false).filter( func(n): return n.has_meta("bm_uid") and not n.is_queued_for_deletion())
			if not cells.is_empty():
				bm._uid = "bm_piece" if piece != "" else str(cells[randi() % cells.size()].get_meta("bm_uid"))
				bm._refresh()
		var ms: = (Time.get_ticks_usec() - t0) / 1000.0
		await get_tree().process_frame

		if "--hover" in args:
			var live: Array = bm.find_children("*", "PanelContainer", true, false).filter( func(n): return n.has_meta("bm_uid") and not n.is_queued_for_deletion() and n.is_visible_in_tree())
			for h in 3:
				if live.is_empty():
					break
				var cell: Control = live[randi() % live.size()]
				get_viewport().warp_mouse(cell.get_global_rect().get_center())
				for f in 3:
					await get_tree().process_frame
		worst = maxf(worst, ms)
		sum += ms
		if (c + 1) % 25 == 0:
			print("BMSOAK click=%d avg=%.1fms max=%.1fms mem=%.0fMB objects=%d nodes=%d orphans=%d resources=%d video=%.0fMB" % [c + 1, sum / 25.0, worst, 
				OS.get_static_memory_usage() / 1048576.0, Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), 
				Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT), 
				Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
			sum = 0.0
			worst = 0.0
	if "--orphans" in args:
		var seen: = {}
		for oid in Node.get_orphan_node_ids():
			var o = instance_from_id(oid)
			if o is Label:
				var k: = "%s | %s | parent_meta=%s" % [str((o as Label).text).left(40), str((o as Label).get_theme_font_size("font_size")), str(o.get_meta_list())]
				seen[k] = int(seen.get(k, 0)) + 1
		for k in seen:
			print("BMSOAK orphan x%d: %s" % [seen[k], k])
	print("BMSOAK done")
	get_tree().quit()
