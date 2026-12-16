extends Node













var world: World


func run(w: World, args: Array) -> void :
	world = w
	var at: = args.find("--memsoak-test")
	var n: = int(args[at + 1]) if args.size() > at + 1 else 6
	var secs: = float(args[at + 2]) if args.size() > at + 2 else 40.0
	var cid: = str(args[at + 3]) if args.size() > at + 3 else "mage"
	var where: = str(args[at + 4]) if args.size() > at + 4 and not str(args[at + 4]).begins_with("--") else "prontera"
	var ts: = float(args[args.find("--ts") + 1]) if args.has("--ts") else 1.0
	var wait: = func(t: float):
		var end: = Time.get_ticks_msec() + int(t * 1000.0)
		while Time.get_ticks_msec() < end:
			if world.menus.is_open():
				world.menus.close()
			get_tree().paused = false
			await get_tree().create_timer(0.1, true, false, true).timeout
	await wait.call(1.5)
	Save.set_setting("onboarded", true)
	var stages: Array = GameData.STAGES.keys()
	var build: Dictionary = {}
	if args.has("--build"):
		build = JSON.parse_string(FileAccess.get_file_as_string(str(args[args.find("--build") + 1])))
		cid = str(build.class_id)
		GameData.set_meta("tour_god", true)
	var base: = {}
	for i in n:
		var sid: = where if where != "rotate" else str(stages[i % stages.size()])
		world.set_stage(sid)
		if not build.is_empty():
			Save.data["max_danger"] = GameData.DANGER_MAX
			world.danger = int(build.danger)
		if args.has("--horde"):
			world.start_horde(cid, sid, 0, 0, "", {}, false)
		else:
			world.start_run(cid)
		if not build.is_empty():
			await get_tree().create_timer(0.3, true, false, true).timeout
			RunSave.apply_hero(world, _snap(build))
			world.player.pacts = (build.get("pacts", []) as Array).duplicate()
			world.player.recompute()
			world.player.hp = world.player.max_hp
		world.autopilot = true
		world.menus.auto_pick = true
		Engine.time_scale = ts
		await wait.call(secs / ts)
		Engine.time_scale = 1.0
		world.abandon_run()
		await wait.call(2.0)
		if args.has("--town"):
			world.enter_town(cid)
			await wait.call(6.0)
		var row: = _row()
		if i == 1:
			base = row
		var grow: = ""
		if not base.is_empty():
			for k in row:
				grow += " %s%+d" % [k, int(row[k]) - int(base.get(k, 0))]
		print("MEMSOAK run=%d stage=%s %s | since run 2:%s" % [i + 1, sid, " ".join(row.keys().map( func(k): return "%s=%d" % [k, int(row[k])])), grow])
		print("MEMSOAK caches %s sheetsMB=%d bakes=%s" % [RoAssets.cache_report().left(120), _sheets_mb(), str(RoEffect._baked.size())])

	print("MEMSOAK orphans:")
	Node.print_orphan_nodes()
	get_tree().quit()


func _row() -> Dictionary:
	var m: Array = world.crash.mem_mb() if world.crash != null else [0, 0]
	return {"priv": int(m[0]), "ws": int(m[1]), "static": OS.get_static_memory_usage() / 1048576, 
		"video": int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) / 1048576, 
		"tex": int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)) / 1048576, 
		"objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)), 
		"resources": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), 
		"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), 
		"orphans": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))}



func _snap(d: Dictionary) -> Dictionary:
	var cid: = str(d.class_id)
	var skills: = []
	for id in d.skills:
		skills.append([id, int(d.skills[id])])
	var slots: = {}
	for k in GameData.EQUIP_SLOTS:
		var it = d.gear.get(k)
		slots[k] = (it as Dictionary).duplicate(true) if it is Dictionary else null
	var jpath: = 0
	var jobs: Array = GameData.job_paths(cid)
	for i in jobs.size():
		if str(jobs[i].get("id", "")) == str(d.job) or str((jobs[i].get("trans", {}) as Dictionary).get("id", "")) == str(d.job):
			jpath = i
	return {"stage": str(d.stage_id), "danger": int(d.danger), "class": cid, "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
		"skills": skills, "stats": d.stats, "base_stats": {}, "cards": d.cards, "job2": str(d.job) != "", "job_path": jpath, "slots": slots, 
		"card_bag": [], "ores": {"oridecon": 0, "elunium": 0}, "quiver": [], "arrow": "", "gods": d.get("gods", []), "rerolls": 0, 
		"banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}



func _sheets_mb() -> int:
	var mb: = 0.0
	for id in RoAssets._sprites.keys():
		var spr = RoAssets._sprites.get(id)
		if spr == null:
			continue
		for part in spr.parts:
			var img: Image = part.get("image")
			if img != null:
				mb += img.get_width() * img.get_height() * 4 / 1048576.0
	return int(mb)
