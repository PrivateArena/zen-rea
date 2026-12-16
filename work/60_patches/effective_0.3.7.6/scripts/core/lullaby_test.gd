extends Node








var world: World


func run(w: World, args: Array) -> void :
	world = w
	var dir: = str(args[args.find("--lullaby-test") + 1])
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(label: String):
		await wait.call(0.35)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/lb_%s.png" % [dir, label])
	await wait.call(1.5)
	Save.set_setting("onboarded", true)
	var fails: = 0
	var m: Menus = world.menus
	m.auto_pick = true
	world.start_run("archer")
	await wait.call(1.5)
	m.close()
	get_tree().paused = false
	var p: Player = world.player
	p.song_book = 0
	p.level = 90
	p.job_change(1)
	m.close()
	get_tree().paused = false
	for id in ["dissonance", "poem_of_bragi", "assassin_cross_sunset", "lullaby", "tarot_fate"]:
		if not p.skills.has(id):
			p.add_skill(id)
		p.skills[id].level = GameData.MAX_SKILL_LEVEL
	p.recompute()
	print("LB job=%s passives=%s skills=%s" % [p.job_name(), p.job2.get("passives", []), p.skills.keys()])
	if not (p.job2.get("passives", []) as Array).has("lullaby") or not (p.job2.get("passives", []) as Array).has("tarot_fate"):
		fails += 1

	m.auto_pick = false
	m.show_level_up([{"kind": "skill", "id": "lullaby", "level": 2, "from": 1, "rarity": 1, "w": 1.0}, 
		{"kind": "skill", "id": "tarot_fate", "level": 2, "from": 1, "rarity": 0, "w": 1.0}, 
		{"kind": "skill", "id": "service_for_you", "level": 3, "from": 2, "rarity": 0, "w": 1.0}])
	await wait.call(1.8)
	await shot.call("cards")
	m.close()
	get_tree().paused = false
	m.auto_pick = true
	Save.set_setting("endless_auto_pick", true)

	var hp0: = p.max_hp
	var t: = 0.0
	var top_cut: = 0.0
	var top_n: = 0
	var asleep_seen: = 0
	var shot_buff: = false
	while t < 24.0:
		if world.enemies_in_radius(p.position, 7.0).size() < 30:
			for k in 6:
				var a: = randf() * TAU
				var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(2.0, 5.5), true)
				if e != null:
					e.max_hp = 1000000000000.0
					e.hp = 1000000000000.0
		await get_tree().process_frame
		t += get_process_delta_time()
		if get_tree().paused:
			m.close()
			get_tree().paused = false
		p.hp = p.max_hp
		var cut: = World.Encore.lull_cut(world, p)
		if cut > top_cut:
			top_cut = cut
		top_n = maxi(top_n, p.lull_n)
		for e in world.enemies_in_radius(p.position, 7.0):
			if e.status == "sleep":
				asleep_seen += 1
		if not shot_buff and cut >= 0.1:
			shot_buff = true
			await wait.call(0.5)
			var slot: Control = null
			for n in world.hud.find_children("*", "PanelContainer", true, false):
				if world.hud._buff_timers.get("lull") != null and is_instance_valid(world.hud._buff_timers.lull) and world.hud._buff_timers.lull.get_parent() == n:
					slot = n
			print("LB buff slot=%s label=%s" % [slot != null, world.hud._buff_timers.lull.text if world.hud._buff_timers.has("lull") else "-"])
			var hcs: = world.get_children().filter( func(n): return n is HoverCard)
			if slot != null and not hcs.is_empty():
				var rebuilt: = 0
				for f in 40:
					if not is_instance_valid(hcs[0].test_target):
						rebuilt += 1
						var lab: Variant = world.hud._buff_timers.get("lull")
						if lab != null and is_instance_valid(lab):
							hcs[0].test_target = lab.get_parent()
					await get_tree().process_frame
				print("LB hover rebuilt=%d" % rebuilt)
				var sl: Control = hcs[0].test_target
				world.hud._show_hover(sl, (sl.get_meta("hover_build") as Callable).call())
				await shot.call("lull_hover")
				world.hud._hide_hover()
				hcs[0].test_target = null
			else:
				await shot.call("lull_row")
				fails += 1
		if p.tarot_count == 1 and not has_meta("tarot_shot"):
			set_meta("tarot_shot", true)
			await wait.call(0.15)
			await shot.call("tarot_from_song")

	p.lull_n = 4
	p.lull_until = world.clock + 5.0
	var with_cut: = World.Encore.lull_cut(world, p)
	p.lull_n = 30
	var capped: = World.Encore.lull_cut(world, p)
	print("LB songs=%s bis=%d tarot=%d sleepers_max=%d cut_max=%.2f asleep_frames=%d cut4=%.2f cut30=%.2f (cap %.2f) hp0=%.0f" % [p.songs, p.bis_count, p.tarot_count, top_n, top_cut, asleep_seen, with_cut, capped, GameData.skill_value("lullaby", "lull_max", 5), hp0])
	var row: Dictionary = world.meter.get("tarot_fate", {})
	print("LB meter tarot_fate dmg=%.0f hits=%d dissonance=%.0f" % [float(row.get("dmg", 0.0)), int(row.get("hits", 0)), float((world.meter.get("dissonance", {}) as Dictionary).get("dmg", 0.0))])
	if p.tarot_count == 0 or top_n == 0 or float(row.get("dmg", 0.0)) <= 0.0 or not is_equal_approx(with_cut, 0.08) or not is_equal_approx(capped, GameData.skill_value("lullaby", "lull_max", 5)):
		fails += 1
	print("LB fails=%d" % fails)
	get_tree().quit()
