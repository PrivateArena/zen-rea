extends Node








var world: World


func run(p_world: World, _args: Array) -> void :
	world = p_world
	await _wait(1.0)
	Save.set_setting("onboarded", true)
	GameData.set_meta("no_spawn", true)
	world.menus.auto_pick = true
	Engine.time_scale = 3.0
	var cases: = [["mage", "high_wizard", ["energy_coat_x"], "ecoat_guard_off"], 
		["archer", "sniper", ["blitz_beat_x"], "falcon_guard_off"], 
		["ninja", "kagerou", ["mirror_image_x"], "kagerou_mirror_off"]]
	for c in cases:
		for off in [true, false]:
			if off:
				GameData.set_meta(str(c[3]), true)
			else:
				GameData.remove_meta(str(c[3]))
			var res: = await _case(str(c[0]), str(c[1]), c[2])
			print("GUARD %-12s %s taken=%.0f (%.1f%% of max HP/s) absorbed=%.0f blows=%d" % [c[1], "OFF" if off else "ON ", res[0], res[0] / 1000000.0 / 30.0 * 100.0, res[1], res[2]])
		GameData.remove_meta(str(c[3]))
	get_tree().quit()


func _case(cid: String, job: String, skills: Array) -> Array:
	seed(3)
	world.start_run(cid)
	world.menus.close()
	get_tree().paused = false
	await _wait(0.5)
	var p: Player = world.player
	p.level = 300
	var jobs: Array = GameData.job_paths(cid)
	for i in jobs.size():
		var j: Dictionary = jobs[i]
		if str(j.get("id", "")) == job or str((j.get("trans", {}) as Dictionary).get("id", "")) == job:
			p.reborn = str(j.get("id", "")) != job
			p.job_change(i)
	world.menus.close()
	get_tree().paused = false
	p.rule_open = true
	p.skills.clear()
	for id in skills:
		p.skills[id] = {"level": 5, "cd": 0.0}
	p.stats["int"] = 150
	p.recompute()
	p.max_hp = 1000000.0
	p.hp = p.max_hp
	for e in world.enemies.duplicate():
		world.banish_enemy(e)
	for i in 12:
		var a: = TAU * i / 12.0
		var e: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * 0.6, true)
		if e != null:
			e.max_hp = 1e+15
			e.hp = e.max_hp
			e.damage = 60000.0
			e.speed = 0.0
	await _wait(0.3)
	var taken0: = p.run_taken
	var abs0: = _absorbed()
	var blows0: = p.run_blows
	var t0: = world.clock
	while world.clock - t0 < 30.0 and world.running:
		get_tree().paused = false
		p.hp = p.max_hp
		await get_tree().process_frame
	var out: = [p.run_taken - taken0, _absorbed() - abs0, p.run_blows - blows0]
	world.abandon_run()
	get_tree().paused = false
	await _wait(0.3)
	return out


func _absorbed() -> float:
	var s: = 0.0
	for k in world.meter_absorb:
		s += float((world.meter_absorb[k] as Dictionary).get("dmg", 0.0))
	return s


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
