extends Node






func run(world: Node, _args: Array) -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	Save.data.rebirths["acolyte"] = 1
	world.start_run("acolyte")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p = world.player
	p.job_change(1)
	p.add_skill("asura_strike")
	p.max_hp = 10000000.0
	p.hp = 10000000.0
	var sk: Dictionary = GameData.SKILLS.asura_strike
	var fails: = 0
	var e = world.spawn_enemy("orc_skeleton", p.position + Vector3(2, 0, 0), true)
	e.max_hp = 1e+15
	e.hp = 1e+15
	await get_tree().create_timer(1.5, true, false, true).timeout
	for round_i in 3:
		e.position = p.position + Vector3(2, 0, 0)
		await get_tree().process_frame
		p.spheres = 5
		var before: float = e.hp
		world.asura_strike(p, 10.0, 1000.0, sk)
		await get_tree().create_timer(0.6, true, false, true).timeout
		var first: float = before - e.hp
		var left: int = p.spheres
		e.position = p.position + Vector3(2, 0, 0)
		await get_tree().process_frame
		p.echo_cast = true
		before = e.hp
		world.asura_strike(p, 10.0, 1000.0, sk)
		p.echo_cast = false
		await get_tree().create_timer(0.6, true, false, true).timeout
		var copy: float = before - e.hp
		var ratio: = copy / maxf(1.0, first)
		var ok: bool = left == 0 and p.asura_spheres == 5 and ratio > 0.7 and ratio < 1.4
		if not ok:
			fails += 1
		print("ASURADC round=%d first=%.0f copy=%.0f ratio=%.2f spheres_left=%d spent=%d %s" % [round_i, first, copy, ratio, left, p.asura_spheres, "ok" if ok else "FAIL"])
	print("ASURADC fails=%d" % fails)
	get_tree().quit()
