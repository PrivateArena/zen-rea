extends Node










var world: World


func run(p_world: World, args: Array) -> void :
	world = p_world
	await _wait(1.5)
	world.menus.close()
	if "--fbfix-arenas" in args:
		for st in ["nameless", "toy_factory", "clock_tower", "pyramid", "culvert", "abbey", "prontera"]:
			await _compare(st)
		get_tree().quit()
		return
	await _arena("toy_factory", Vector2i(172, 22))
	await _arena("nameless", Vector2i(88, 64))
	await _kafra()
	_cloud()
	get_tree().quit()




func _compare(stage: String) -> void :
	if not GameData.STAGES.has(stage):
		return
	await _start(stage, Vector2i(0, 0))
	var m: = world.morroc
	m._use(GameData.MORROC_FINALE, true)
	var tot: = [0.0, 0.0]
	var none: = [0, 0]
	for i in 8:
		var p: = world.map.find_point_around(world.map.spawn_point(), 0.0, 60.0)
		if p == Vector3.INF:
			continue
		world.player.position = Vector3(p.x, world.map.height_at(p), p.z)
		var old_r: = _old_radius(p, float(m.data.radius))
		var new_here: float = m._open_radius(p, float(m.data.radius))
		var old_best: = _old_find(p, m)
		print("FBFIX cmp2 %s %s old_here=%.0f new_here=%.0f old_best=%.0f" % [stage, world.map.tile_of(p), old_r, new_here, old_best])
		var spot: Array = m._find_arena()
		var new_r: float = 0.0 if spot.is_empty() else float(spot[1])
		tot[0] += old_r
		tot[1] += new_r
		none[1] += 1 if spot.is_empty() else 0
		none[0] += 1 if old_r < float(m.data.min_radius) else 0
		print("FBFIX cmp %s %s old_here=%.0f new_best=%.0f" % [stage, world.map.tile_of(p), old_r, new_r])
	print("FBFIX cmp %s sum old_here=%.0f new_best=%.0f none old_here=%d new=%d" % [stage, tot[0], tot[1], none[0], none[1]])
	world.abandon_run()
	get_tree().paused = false
	await _wait(0.3)


func _old_find(at: Vector3, m) -> float:
	var want: = float(m.data.radius)
	var reach: = float(m.data.search)
	var best_r: = 0.0
	for ring: float in [0.0, reach * 0.5, reach]:
		var n: = 1 if ring == 0.0 else 8
		for i in n:
			var a: = TAU * i / float(n)
			var c: = at + Vector3(cos(a), 0, sin(a)) * ring
			if world.map.is_walkable(c):
				best_r = maxf(best_r, _old_radius(c, want))
		if best_r >= want:
			break
	return best_r if best_r >= float(m.data.min_radius) else 0.0


func _old_radius(c: Vector3, want: float) -> float:
	var r: = 2.0
	while r <= want + 0.01:
		var blocked: = 0
		for i in 24:
			var a: = TAU * i / 24.0
			if not world.map.is_walkable(c + Vector3(cos(a), 0, sin(a)) * r):
				blocked += 1
		if blocked > 6:
			return r - 2.0
		r += 2.0
	return want


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout


func _start(stage: String, cell: Vector2i) -> void :
	world.set_stage(stage)
	world.start_run("merchant")
	await _wait(0.6)
	world.endless = true
	var at: = world.map.cell_center(cell.x, cell.y)
	world.player.position = Vector3(at.x, world.map.height_at(at), at.z)
	world.player._invuln = 999.0


func _arena(stage: String, cell: Vector2i) -> void :
	await _start(stage, cell)
	var m: = world.morroc
	var here: = world.player.position
	print("FBFIX %s hero %s walkable=%s" % [stage, world.map.tile_of(here), world.map.is_walkable(here)])
	m._use(GameData.MORROC_FINALE, true)
	var t0: = Time.get_ticks_usec()
	var spot: Array = m._find_arena()
	var ms: = (Time.get_ticks_usec() - t0) / 1000.0
	if spot.is_empty():
		print("FBFIX %s arena none (%.1f ms)" % [stage, ms])
	else:
		var c: Vector3 = spot[0]

		var ok: = 0
		for i in 24:
			var a: = TAU * i / 24.0
			var p: Vector3 = c + Vector3(cos(a), 0, sin(a)) * (float(spot[1]) - 1.0)
			if world.map.can_reach(p, here, 60):
				ok += 1
		print("FBFIX %s arena at %s r=%.1f reach_hero=%s edge_reachable=%d/24 dy=%.1f (%.1f ms)" % [stage, world.map.tile_of(c), float(spot[1]), 
			world.map.can_reach(c, here, 60), ok, c.y - here.y, ms])

	var wall: = Vector3.INF
	for r in range(1, 12):
		for k in 16:
			var a: = TAU * k / 16.0
			var p: = here + Vector3(cos(a), 0, sin(a)) * float(r)
			if not world.map.is_walkable(p):
				wall = p
				break
		if wall != Vector3.INF:
			break
	if wall != Vector3.INF:
		m.center = Vector3(wall.x, world.map.height_at(wall), wall.z)
		m.radius = 15.0
		m._spawn_boss()
		print("FBFIX %s spawn on wall %s: boss=%s state=%s finale=%s finale_due=%s" % [stage, world.map.tile_of(wall), 
			m.boss != null, m.state, m.finale, m.finale_due()])
		m.reset()
	world.abandon_run()
	get_tree().paused = false
	await _wait(0.3)


func _kafra() -> void :
	await _start("clock_tower", Vector2i(185, 187))
	var kw = world.kafra_walk
	var open: = 0
	for i in 10:
		kw._clear()
		kw._spawn()
		if kw.kafra.is_empty():
			continue
		var at: Vector3 = kw.kafra.pos
		open += 1 if world.map.open_ground(at) else 0
		print("FBFIX kafra %s open=%s" % [world.map.tile_of(at), world.map.open_ground(at)])
	print("FBFIX kafra open %d/10" % open)
	kw._clear()
	world.abandon_run()
	get_tree().paused = false
	await _wait(0.3)


func _cloud() -> void :
	var cloud = world.cloud
	cloud.set_meta("no_restart", true)
	Save.data.stats["runs"] = maxi(3, int(Save.data.stats.get("runs", 0)))

	Save.set_setting("cloud_secret", "")
	Save.set_setting("cloud_user", "fbfix")
	var runs: = int(Save.data.stats.runs)
	cloud._owned(0)
	print("FBFIX cloud owned: linked=%s user=%s runs %d -> %d dialog=%s" % [cloud.linked(), str(Save.setting("cloud_user", "")), 
		runs, int(Save.data.stats.get("runs", 0)), cloud._dialog != null])
	cloud.close_dialog()
