extends Node












var _known: = {}


func run(w: World, args: Array) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.set_setting("onboarded", true)


	var ids: Array = GameData.ITEMS.keys().filter( func(id): return GameData.ITEMS[id].has("slot") and not GameData.ITEMS[id].get("fixed", false))
	for i in 120:
		var it: = Equipment.make(str(ids[(i * 37) % ids.size()]), i % 5)
		it["refine"] = i % 11
		it["grade"] = i % 5
		it["uid"] = "oa_%d" % i
		Save.storage().append(it)
	var m = w.menus
	var only: = str(args[args.find("--only") + 1]) if args.has("--only") else ""
	var steps: Array = [
		["class_select", func(): m.show_class_select()], 
		["hero_sheet", func(): m.show_hero_sheet("swordsman")], 
		["friends", func(): m.show_friends()], 
		["closet", func(): m.show_closet("swordsman")], 
		["titles", func(): m.show_titles()], 
		["pick_order", func(): m.show_pick_order("mage")], 
		["account", func(): m.show_account()], 
		["options", func(): m.show_options("sound")], 
		["options_video", func(): m.show_options("video")], 
		["options_game", func(): m.show_options("game")], 
		["options_prefs", func(): m.show_options("prefs")], 
		["options_controls", func(): m.show_options("controls")], 
	]
	for t in ["cards", "ach", "evo", "plagio", "gear", "hist", "maps"]:
		steps.append(["album_" + t, func():
			m._album_tab = t
			m.show_album()])
	steps.append(["album_evo_ex", func():
		m._album_tab = "evo"
		m._book_tab = "skills"
		m._book_ex = true
		m.show_album()])
	var guide = load("res://scripts/ui/guide.gd")
	for t in guide.tabs():
		var id: = str(t[0])
		steps.append(["guide_" + id, func():
			m._guide_tab = id
			m.show_guide()])
	for sel in ["slot:weapon", "slot:armor", "cards", "dishes", "pet", "plag", "pacts", "prayers"]:
		steps.append(["bm_" + sel, func():
			m.show_build_manager("acolyte")
			await get_tree().process_frame
			for n in m.find_children("*", "", true, false):
				if n.get_script() != null and str(n.get_script().resource_path).ends_with("build_manager.gd"):
					n._sel = sel
					n._refresh()])
	if "--run" in args:
		steps.append(["run_start", func():
			w.set_stage("prontera")
			w.start_run("mage")
			await get_tree().create_timer(2.0, true, false, true).timeout])
		steps.append(["pause", func(): m.show_pause()])
		steps.append(["equipment", func(): m.show_equipment()])
		steps.append(["inventory", func(): m.show_inventory()])
		steps.append(["compendium", func(): m.show_compendium()])
		steps.append(["status", func(): m.show_status()])
		steps.append(["level_up", func(): w.player.add_xp(w.player.xp_to_next() if w.player.has_method("xp_to_next") else 100.0)])
	_known = _orphans()
	var total: = 0
	for pass_i in 2:
		for s in steps:
			if only != "" and not str(s[0]).begins_with(only):
				continue
			if pass_i == 1 and str(s[0]) == "run_start":
				continue
			var before: = _orphans()
			await (s[1] as Callable).call()
			for f in 4:
				await get_tree().process_frame
			_cards(m)
			if str(s[0]) != "run_start":
				m.close()
				if w.running:
					get_tree().paused = false
			for f in 4:
				await get_tree().process_frame
			var after: = _orphans()
			var fresh: = {}
			for oid in after:
				if not before.has(oid):
					fresh[oid] = true
			if pass_i == 1 and not fresh.is_empty():
				total += fresh.size()
				print("ORPHAN %s +%d: %s" % [s[0], fresh.size(), _describe(fresh.keys())])
	print("ORPHAN done steps=%d leaked_second_pass=%d now=%d" % [steps.size(), total, Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)])
	get_tree().quit()




func _cards(m) -> void :
	var n: = 0
	for c in m.find_children("*", "Control", true, false):
		if n >= 80:
			break
		var info = null
		if c.has_meta("hover_fn"):
			info = (c.get_meta("hover_fn") as Callable).call()
		elif c.has_meta("hover"):
			info = c.get_meta("hover")
		if info is Dictionary and not (info as Dictionary).is_empty():
			var card: Control = HoverCard.build(info)
			card.free()
			n += 1


func _orphans() -> Dictionary:
	var out: = {}
	for oid in Node.get_orphan_node_ids():
		out[oid] = true
	return out


func _describe(ids: Array) -> String:
	var groups: = {}
	for oid in ids:
		var o = instance_from_id(oid)
		if o == null:
			continue
		var k: = o.get_class()
		if o is Label:
			k += "«%s»" % str((o as Label).text).left(24)
		elif o is Button:
			k += "«%s»" % str((o as Button).text).left(24)
		elif o.get_script() != null:
			k += "(%s)" % str(o.get_script().resource_path).get_file()
		var kids: = (o as Node).get_child_count()
		if kids > 0:
			k += "[%d kids]" % kids
		groups[k] = int(groups.get(k, 0)) + 1
	var parts: = []
	for k in groups:
		parts.append("%s x%d" % [k, groups[k]])
	return ", ".join(parts)
