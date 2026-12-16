extends Node







var world: World


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--tkparry-test")
	var dir: = str(args[at + 1]) if at + 1 < args.size() and not str(args[at + 1]).begins_with("--") else ""
	if dir != "":
		DirAccess.make_dir_recursive_absolute(dir)
	await _wait(1.0)
	GameData.set_meta("no_spawn", true)
	Save.data.settings["onboarded"] = true
	world.menus.auto_pick = true
	var fails: = 0
	var res: = {}
	for build in ["parry", "plain"]:
		world.start_run("taekwon")
		world.menus.close()
		get_tree().paused = false
		await get_tree().process_frame
		var p: Player = world.player
		var ids: = ["tornado_kick", "heel_drop", "kihop"]
		if build == "parry":
			ids += ["counter_kick", "roundhouse_kick"]
		for id in ids:
			for k in 5:
				p.add_skill(id)
		p.recompute()
		p.max_hp = 1000000000.0
		p.hp = p.max_hp
		for i in 18:
			var a: = TAU * i / 18.0
			var e: = world.spawn_enemy("vagabond_wolf" if i % 3 == 0 else "orc_skeleton", p.position + Vector3(cos(a), 0, sin(a)) * (4.0 + (i % 3)), true)
			if e != null:
				e.max_hp = 1000000000000.0
				e.hp = e.max_hp
		var taken: = 0.0
		var last: = p.hp
		var shot: = false
		var shot_ki: = false
		var ki_top: = 0
		var t0: = world.clock
		while world.clock - t0 < 20.0:
			await get_tree().process_frame
			if not is_instance_valid(p):
				break
			taken += maxf(0.0, last - p.hp)
			p.hp = p.max_hp
			last = p.hp

			if build == "plain":
				for id in ["counter_kick", "roundhouse_kick"]:
					p.skills.erase(id)
			ki_top = maxi(ki_top, Player.TK_COUNTER.ki(world, p))
			if dir != "" and not shot_ki and Player.TK_COUNTER.ki(world, p) >= 5:
				shot_ki = true
				get_viewport().get_texture().get_image().save_png("%s/tk_ki.png" % dir)
			if dir != "" and not shot and int(p.get_meta("tk_perfects", 0)) > 0:
				shot = true
				await get_tree().process_frame
				get_viewport().get_texture().get_image().save_png("%s/tk_perfect_a.png" % dir)
				await _wait(0.15)
				get_viewport().get_texture().get_image().save_png("%s/tk_perfect_b.png" % dir)
		var meter: = {}
		for r in world.meter_sorted().slice(0, 8):
			meter[str(r.tag)] = roundi(r.dmg)
		res[build] = {"parries": int(p.get_meta("tk_parries", 0)), "perfects": int(p.get_meta("tk_perfects", 0)), "ki_top": ki_top, 
			"taken": roundi(taken), "chance": snappedf(Player.TK_COUNTER.chance(p, false), 0.01), "in_pool": (GameData.CLASSES.taekwon.skills as Array).has("counter_kick")}
		print("TKPARRY %s %s meter=%s" % [build, str(res[build]), str(meter)])
	var pr: Dictionary = res.parry
	if not bool(pr.in_pool) or int(pr.parries) < 10 or int(pr.perfects) < 1 or int(pr.taken) >= int(res.plain.taken):
		fails += 1
	print("TKPARRY fails=%d" % fails)
	get_tree().quit()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
