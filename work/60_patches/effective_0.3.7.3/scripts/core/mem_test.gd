extends Node
















func run(world: World, args: Array) -> void :
	await _wait(1.5)
	if "--memwatch" in args:


		if "--nomark" in args:
			GameData.set_meta("grid_mark_off", true)
		if "--fxkeep" in args:
			GameData.set_meta("fx_bake_keep", true)

		if "--lambdas" in args:
			OS.add_logger(LambdaLog.new())
		while true:
			await _wait(10.0)
			_line(world, "watch t=%d" % roundi(world.time))
		return
	if "--hang-test" in args:
		await _hang(world)
	else:
		await _cycle(world, args)
	get_tree().quit()


func _wait(s: float) -> void :
	await get_tree().create_timer(s, true, false, true).timeout


func _line(world: World, what: String) -> void :
	var mem: Array = world.crash.mem_mb() if world.crash != null else [0, 0]
	var video: = int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0)
	var tex: = int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0)
	var buf: = int(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0)

	var fx: Array = RoEffect.baked_count()
	print("MEMCYCLE %-20s own=%d MB  video=%d MB (textures %d, buffers %d, rest %d)  objects=%d nodes=%d  fx baked=%d/%d meshes=%d  numbers=%d marks=%d  %s" % [
		what, int(mem[0]), video, tex, buf, video - tex - buf, 
		int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), 
		fx[0], fx[1], fx[2], RoAssets._digit_cache.size(), StatusMarks._tex.size(), RoAssets.cache_report().get_slice(" effects=", 0)])


func _cycle(world: World, args: Array) -> void :
	var opt: = func(k: String, d: String) -> String: return str(args[args.find(k) + 1]) if args.has(k) and args.size() > args.find(k) + 1 else d
	var stages: Array = Array(str(opt.call("stages", "prontera,biolab,ice_dun,thor")).split(",", false)).filter( func(s): return GameData.STAGES.has(s))
	var secs: = float(opt.call("secs", "40"))
	var rounds: = int(opt.call("rounds", "1"))
	Save.data["max_danger"] = GameData.DANGER_MAX
	_line(world, "start")
	for r in rounds:
		for st in stages:
			world.danger = 10
			world.set_stage(str(st))
			world.start_run("archer")
			world.menus.close()
			get_tree().paused = false
			world.autopilot = true
			world.menus.auto_pick = true
			world.player._invuln = 1000000000.0
			await _wait(secs)
			_line(world, "run %s" % st)
			world.abandon_run()
			get_tree().paused = false
			world.enter_town("archer")
			await _wait(12.0)
			_line(world, "town after %s" % st)
	await _wait(20.0)
	_line(world, "town, 20 s later")


func _hang(world: World) -> void :
	GameData.set_meta("crash_test", true)
	var cr = load("res://scripts/core/crash_report.gd")
	world.crash.queue_free()
	var c = cr.new()
	c.world = world
	world.crash = c
	world.add_child(c)
	await _wait(1.0)
	print("HANGTEST note there=%s native=%s mem=%s" % [FileAccess.file_exists(cr.FILE), cr._read().get("native", "?"), c.mem_mb()])

	OS.delay_msec(22000)
	var during: Dictionary = cr._read()
	print("HANGTEST while frozen: hang=%s hang_mem=%s" % [during.get("hang", "-"), during.get("hang_mem", "-")])

	await get_tree().process_frame
	await get_tree().process_frame
	await _wait(6.5)
	var after: Dictionary = cr._read()
	print("HANGTEST back: hang=%s stalls=%s stall_max=%s mem=%s rss=%s" % [after.get("hang", "-"), after.get("stalls", "-"), 
		after.get("stall_max", "-"), after.get("mem", "-"), after.get("rss", "-")])




class LambdaLog extends Logger:
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void :
		if not ("Lambda capture" in rationale or "Lambda capture" in code):
			return
		var out: = []
		for bt in script_backtraces:
			for i in bt.get_frame_count():
				out.append("%s:%d %s" % [bt.get_frame_file(i).get_file(), bt.get_frame_line(i), bt.get_frame_function(i)])
		print("LAMBDAERR %s | %s" % [rationale if rationale != "" else code, " < ".join(out) if not out.is_empty() else "(no script frames: a timer, a tween or a signal called it)"])
