extends Node










func run(p_world: World, args: Array) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.set_setting("onboarded", true)
	var dir: = str(args[args.find("--skilldb-test") + 1])
	var cid: = "mage"
	var at: = args.find("--class")
	if at >= 0 and at + 1 < args.size():
		cid = str(args[at + 1])
	var m = p_world.menus
	m._album_tab = "evo"
	m._book_tab = "skills"
	m._evo_class = cid
	m._evo_for = cid
	at = args.find("--level")
	if at >= 0 and at + 1 < args.size():
		m._book_level = int(args[at + 1])
	m._book_ex = "--ex" in args
	m.show_album()
	await get_tree().process_frame
	await get_tree().process_frame
	var cards: = 0
	var nums: = 0
	var ex: = 0
	for l in m.find_children("*", "Label", true, false):
		var t: = str((l as Label).text)
		if t.begins_with(tr("Nv %d") % m._book_level + ":"):
			nums += 1
		if t == "EX":
			ex += 1
	for pc in m.find_children("*", "PanelContainer", true, false):
		if pc.has_meta("hover") and str((pc.get_meta("hover") as Dictionary).get("tag", "")) != "":
			cards += 1
	print("SKILLDB class=%s level=%d ex=%s cards=%d numbers=%d ex_badges=%d" % [cid, m._book_level, str(m._book_ex), cards, nums, ex])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/skilldb_%s.png" % [dir, cid])


	var sc: = _book_scroll(m)
	var kept: = -1
	if sc != null:
		sc.scroll_vertical = 900
		await get_tree().process_frame
		var before: = sc.scroll_vertical
		for b in m.find_children("*", "Button", true, false):
			if str((b as Button).text) == "EX":
				(b as Button).pressed.emit()
				break
		for i in 5:
			await get_tree().process_frame
		sc = _book_scroll(m)
		kept = sc.scroll_vertical if sc != null else -1
		print("SKILLDB scroll before=%d after_ex=%d ex=%s" % [before, kept, str(m._book_ex)])
		m._book_ex = not m._book_ex

	var prio_cls: = "swordsman" if cid == "super_novice" else cid
	var first: = str((GameData.CLASSES[prio_cls].skills as Array)[0])
	var card: Dictionary = m._pick_skill_card(first)
	for f in card.get("foot", []):
		print("SKILLDB prio %s foot: %s" % [first, str(f[0])])

	var went: = false
	for b in m.find_children("*", "Button", true, false):
		if str((b as Button).text) == tr("Mecánicas de clase"):
			(b as Button).pressed.emit()
			went = true
			break
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/skilldb_%s_guide.png" % [dir, cid])
	print("SKILLDB guide link=%s mode=%s family=%d" % [str(went), str(m._mode), int(m._guide_family)])
	m._guide_leave()
	await get_tree().process_frame
	print("SKILLDB back mode=%s" % str(m._mode))
	print("SKILLDB done ok=%s" % str(cards > 0 and nums > 0 and (ex > 0 or not m._book_ex) and not card.get("foot", []).is_empty() and kept > 0))
	get_tree().quit()



func _book_scroll(m) -> ScrollContainer:
	var best: ScrollContainer = null
	for c in m.find_children("*", "ScrollContainer", true, false):
		if c.is_queued_for_deletion() or c.get_child_count() == 0 or not (c.get_child(0) is Control):
			continue
		if best == null or c.get_child(0).size.y > best.get_child(0).size.y:
			best = c
	return best
