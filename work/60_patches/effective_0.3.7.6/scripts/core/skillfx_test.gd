extends Node






const MAIN: = ["magnum_break", "bowling_bash", "brandish_spear", "spiral_pierce", "shield_chain", "grand_cross", 
	"fire_wall", "storm_gust", "meteor_storm", "lord_of_vermilion", "jupitel_thunder", "heavens_drive", "thunder_storm", 
	"double_strafe", "arrow_shower", "blitz_beat", "sharp_shooting", "arrow_vulcan", 
	"sonic_blow", "grimtooth", "holy_light", "magnus_exorcismus", "asura_strike", 
	"mammonite", "cart_revolution", "acid_demonstration", "desperado", "throw_huuma"]

var world: World
var _moving: = false


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--skillfx-shots")
	var dir: = str(args[at + 1]) if at + 1 < args.size() else "user://skillfx"
	var list: Array = MAIN
	if at + 2 < args.size() and not str(args[at + 2]).begins_with("--"):
		list = Array(str(args[at + 2]).split(","))
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(1.0)
	GameData.set_meta("no_spawn", true)
	world.menus.auto_pick = true


	_moving = "--moving" in args
	if "--perf" in args:
		if list.size() == 1 and str(list[0]) == "all":
			list = _all_attack()
		await _perf(list)
		get_tree().quit()
		return
	for i in list.size():
		var id: = str(list[i])
		var who: = _owner(id)


		var as_copy: = "--copy" in args and GameData.PLAG_REWORK.has(id.trim_suffix("_x"))
		if as_copy:
			who = {"cls": "gunslinger", "path": -1}
		if who.is_empty():
			print("SKILLFX %s: no class has it" % id)
			continue
		world.start_run(str(who.cls))
		world.menus.close()
		get_tree().paused = false
		await _wait(0.5)
		var p: Player = world.player
		p.max_hp = 99999.0
		p.hp = 99999.0
		if int(who.path) >= 0:
			p.job_change(int(who.path))
			world.menus.close()
			get_tree().paused = false
		for e in world.enemies:
			e.queue_free()
		world.enemies.clear()
		for k in 10:
			var a: = TAU * k / 10.0
			var e: = world.spawn_enemy("poring", p.position + Vector3(4.0 + cos(a) * 2.2, 0, sin(a) * 1.8), true)
			if e != null:
				e.max_hp = 1000000000.0
				e.hp = e.max_hp
				e.speed = 0.0
		await _wait(0.4)
		p.skills.clear()
		p.skills[id] = {"level": 5, "cd": 999.0}
		p.spheres = 5
		p.recompute()
		if as_copy:
			p.plag_rw = {id.trim_suffix("_x"): GameData.PLAG_REWORK[id.trim_suffix("_x")]}

		Skills.cast(world, p, id, 5)
		Skills.flair(world, p, id)

		if GameData.SKILL_REWORK.has(id.trim_suffix("_x")):
			Player.SKILL_REWORK.after_cast(world, p, id)
		if as_copy:
			Player.PLAG_REWORK.after_cast(world, p, id)

		var fr: = args.find("--frames")
		if fr >= 0:
			for f in int(args[fr + 1]):
				await _wait(0.15)
				await _shot(dir, "%02d_%s_f%02d" % [i, id, f])
			world.abandon_run()
			get_tree().paused = false
			await _wait(0.2)
			continue
		await _wait(0.12)
		await _shot(dir, "%02d_%s_a" % [i, id])
		await _wait(maxf(0.1, float(GameData.SKILLS[id].get("tour_wait", 0.35)) + 0.2))
		await _shot(dir, "%02d_%s_b" % [i, id])
		world.abandon_run()
		get_tree().paused = false
		await _wait(0.2)
	get_tree().quit()




func _perf(list: Array) -> void :
	for id in list:
		var who: = _owner(str(id)) if str(id) != "none" else {"cls": "mage", "path": -1}
		if who.is_empty():
			continue
		world.start_run(str(who.cls))
		world.menus.close()
		get_tree().paused = false
		await _wait(0.5)
		var p: Player = world.player
		p.max_hp = 1000000000.0
		p.hp = p.max_hp
		if int(who.path) >= 0:
			p.job_change(int(who.path))
			world.menus.close()
			get_tree().paused = false
		for k in 200:
			var a: = randf() * TAU
			var e: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(2.0, 9.0), true)
			if e != null:
				e.max_hp = 1e+15
				e.hp = e.max_hp
				if not _moving:
					e.speed = 0.0
		await _wait(1.0)
		p.skills.clear()
		if str(id) != "none":
			p.skills[id] = {"level": 5, "cd": 999.0}
		p.recompute()

		Engine.max_fps = 0
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		var frames: Array[float] = []
		var proc_ms: = 0.0
		var draws: = 0.0
		var nodes: = 0.0
		var t0: = Time.get_ticks_usec()
		var last: = t0
		var next_cast: = 0
		while Time.get_ticks_usec() - t0 < 4000000:
			if Time.get_ticks_usec() >= next_cast and str(id) != "none":
				next_cast = Time.get_ticks_usec() + 100000
				Skills.cast(world, p, str(id), 5)
				Skills.flair(world, p, str(id))
			await get_tree().process_frame
			proc_ms += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
			draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			nodes += Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
			var now: = Time.get_ticks_usec()
			frames.append((now - last) / 1000.0)
			last = now
		frames.sort()
		var avg: = 0.0
		for f in frames:
			avg += f
		avg /= maxf(1.0, frames.size())
		var nf: = maxf(1.0, frames.size())
		print("SKILLFX_PERF %s avg=%.2fms p99=%.2fms frames=%d process=%.2fms draws=%d nodes=%d" % [id, avg, frames[int(frames.size() * 0.99)], frames.size(), 
			proc_ms / nf, roundi(draws / nf), roundi(nodes / nf)])
		world.abandon_run()
		get_tree().paused = false
		await _wait(0.3)




func _all_attack() -> Array:
	var out: = ["none"]
	for id in GameData.SKILLS:
		var d: Dictionary = GameData.SKILLS[id]
		if str(id).ends_with("_x") or not Player.counts_as_attack(str(id)) or _owner(str(id)).is_empty():
			continue
		out.append(str(id))
		if GameData.SKILLS.has(str(id) + "_x"):
			out.append(str(id) + "_x")
	return out



func _owner(id: String) -> Dictionary:

	if id.ends_with("_x") and not GameData.SKILLS.get(id, {}).is_empty():
		id = id.trim_suffix("_x")
	for cid in GameData.CLASSES:
		var d: Dictionary = GameData.CLASSES[cid]
		if (d.get("skills", []) as Array).has(id):
			return {"cls": cid, "path": -1}
		var paths: Array = GameData.job_paths(cid)
		for k in paths.size():
			var job: Dictionary = paths[k]
			if (job.get("skills", []) as Array).has(id) or (job.has("trans") and (job.trans.get("skills", []) as Array).has(id)):
				return {"cls": cid, "path": k}
	return {}


func _shot(dir: String, name: String) -> void :
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
