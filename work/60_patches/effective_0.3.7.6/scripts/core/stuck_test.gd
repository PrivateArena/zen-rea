extends Node






var world: World

var args_still: = false


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--stuck-test")
	var stage: = str(args[at + 1]) if at + 1 < args.size() and not str(args[at + 1]).begins_with("--") else "toy_factory"
	await _wait(1.0)

	Save.set_setting("onboarded", true)
	args_still = args.has("still")
	if args.has("wall"):
		await _wall(stage)
		get_tree().quit()
		return
	if args.has("live"):
		await _live(stage)
		get_tree().quit()
		return
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	for off in [true, false]:
		if off:
			GameData.set_meta("stuck_off", true)
		else:
			GameData.remove_meta("stuck_off")
		seed(7)
		world.set_stage(stage)
		world.start_run("swordsman")
		world.menus.close()
		get_tree().paused = false
		await _wait(0.6)
		var p: Player = world.player
		p.skills.clear()
		p.recompute()
		var mobs: = []
		var tries: = 0
		while mobs.size() < 60 and tries < 2000:
			tries += 1
			var a: = randf() * TAU
			var r: = randf_range(14.0, 30.0)
			var q: = p.position + Vector3(cos(a), 0, sin(a)) * r
			if not world.map.is_walkable(q):
				continue
			var e: = world.spawn_enemy("poring", q, true, false)
			if e == null:
				continue
			e.max_hp = 1e+15
			e.hp = e.max_hp
			mobs.append(e)
		for k in 4:
			await _wait(5.0)
			world.menus.close()
			get_tree().paused = false
			var far: = mobs.filter( func(e): return is_instance_valid(e) and Vector2(e.position.x - p.position.x, e.position.z - p.position.z).length() > 4.0)
			var ghosts: = mobs.filter( func(e): return is_instance_valid(e) and e._unstick > 0.0).size()
			print("STUCK %s stage=%s t=%ds far=%d/%d ghosting=%d" % ["OFF" if off else "ON ", stage, (k + 1) * 5, far.size(), mobs.size(), ghosts])
			if k == 3:
				for e in far.slice(0, 5):
					print("  far d=%.1f n=%d want=%.2f clock=%.2f unstick=%.1f spd=%.1f status=%s hold=%.1f walk=%s" % [Vector2(e.position.x - p.position.x, e.position.z - p.position.z).length(), 
						e._stuck_n, e._stuck_want, e._stuck_clock, e._unstick, e.speed, e.status, e.hold, world.map.is_walkable(e.position)])
		world.abandon_run()
		get_tree().paused = false
		await _wait(0.3)
	get_tree().quit()




func _live(stage: String) -> void :
	GameData.set_meta("tour_god", true)
	for off in [true, false]:
		if off:
			GameData.set_meta("stuck_off", true)
		else:
			GameData.remove_meta("stuck_off")
		seed(11)
		world.set_stage(stage)
		world.danger = 30 if args_still else 20
		world.menus.auto_pick = true
		world.start_run("swordsman")
		world.menus.close()
		get_tree().paused = false
		world.autopilot = not args_still
		await _wait(0.6)
		print("STUCKLIVE start running=%s paused=%s mode=%s no_spawn=%s" % [world.running, get_tree().paused, world.menus.mode(), GameData.has_meta("no_spawn")])
		var p: Player = world.player
		var last: = {}
		var total: = 0
		for k in 20:
			await _wait(3.0)
			if world.menus.mode() != "":
				world.menus.close()
			get_tree().paused = false
			var still: = 0
			var n: = 0
			for e in world.enemies:
				if not is_instance_valid(e) or e.dead or e.is_boss:
					continue
				n += 1
				var id: = e.get_instance_id()
				var d: = Vector2(e.position.x - p.position.x, e.position.z - p.position.z).length()


				if e._stuck_n >= GameData.STUCK_WINDOWS:
					still += 1
				last[id] = e.position
			total += still
			if k % 5 == 4:
				print("STUCKLIVE %s stage=%s t=%ds mobs=%d stood_3s=%d" % ["OFF" if off else "ON ", stage, (k + 1) * 3, n, still])
		print("STUCKLIVE %s stage=%s total_stood=%d" % ["OFF" if off else "ON ", stage, total])
		world.autopilot = false
		world.abandon_run()
		get_tree().paused = false
		await _wait(0.3)




func _wall(stage: String) -> void :
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	for off in [true, false]:
		if off:
			GameData.set_meta("stuck_off", true)
		else:
			GameData.remove_meta("stuck_off")
		seed(5)
		world.set_stage(stage)
		world.start_run("swordsman")
		world.menus.close()
		get_tree().paused = false
		await _wait(0.6)
		var p: Player = world.player
		p.skills.clear()
		p.recompute()
		var mobs: = []
		var tries: = 0
		while mobs.size() < 20 and tries < 5000:
			tries += 1
			var a: = randf() * TAU
			var q: = p.position + Vector3(cos(a), 0, sin(a)) * randf_range(6.0, 14.0)
			if world.map.is_walkable(q):
				continue
			var e: = world.spawn_enemy("poring", p.position + Vector3(20, 0, 0), true, false)
			if e == null:
				continue
			e.position = Vector3(q.x, world.map.height_at(q), q.z)
			e.max_hp = 1e+15
			e.hp = e.max_hp
			mobs.append(e)
		for i in 12:
			await _wait(1.0)
			if world.menus.mode() != "closed":
				print("  menu open: %s" % world.menus.mode())
				world.menus.close()
			get_tree().paused = false
		var walled: = mobs.filter( func(e): return is_instance_valid(e) and not world.map.is_walkable(e.position)).size()
		var near: = mobs.filter( func(e): return is_instance_valid(e) and Vector2(e.position.x - p.position.x, e.position.z - p.position.z).length() < 4.0).size()
		for e in mobs.slice(0, 3):
			print("  wall n=%d want=%.2f clock=%.2f unstick=%.2f d=%.1f moved_from=%s" % [e._stuck_n, e._stuck_want, e._stuck_clock, e._unstick, 
				Vector2(e.position.x - p.position.x, e.position.z - p.position.z).length(), e._stuck_at])
		print("STUCKWALL %s stage=%s in_wall=%d/%d at_hero=%d" % ["OFF" if off else "ON ", stage, walled, mobs.size(), near])
		world.abandon_run()
		get_tree().paused = false
		await _wait(0.3)


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
