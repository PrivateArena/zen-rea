extends Node







var world: World


func run(w: World, _args: Array) -> void :
	world = w
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("silent", true)
	Save.set_setting("onboarded", true)



	if "--stormeye-auras" in _args:
		for id in ["warmth_sun", "warmth_moon", "warmth_stars", "gospel"]:
			for off in [true, false]:
				if off:
					GameData.set_meta("aoe_native_off", true)
				elif GameData.has_meta("aoe_native_off"):
					GameData.remove_meta("aoe_native_off")
				print("STORMEYE aoe_native_off=%s" % off)
				await _one(false, id, "")
		get_tree().quit()
		return
	var only: = "--stormeye-focus" in _args
	for pact in ([] if only else [false, true]):
		for job in [["storm_gust", ""], ["heavens_drive", ""], ["meteor_storm", ""], ["quagmire", ""], ["storm_gust", "proc:storm_gust@hit"]]:
			await _one(pact, str(job[0]), str(job[1]))

	for off in [true, false]:
		if off:
			GameData.set_meta("aura_focus_off", true)
		elif GameData.has_meta("aura_focus_off"):
			GameData.remove_meta("aura_focus_off")
		print("STORMEYE focus_off=%s" % off)
		await _one(false, "gospel", "")
		await _one(true, "storm_gust", "")
	get_tree().quit()


func _one(pact: bool, id: String, tag: String) -> void :
	var slots: = {}
	for k in GameData.EQUIP_SLOTS:
		slots[k] = null
	var snap: = {"stage": "prontera", "danger": 1, "class": "mage", "level": 99, "xp": 0.0, "xp_need": 1000000000, 
		"skills": [], "stats": {"str": 1, "agi": 1, "vit": 1, "int": 80, "dex": 1, "luk": 1}, "base_stats": {}, "cards": [], "book": 0, 
		"job2": true, "job_path": 0, "slots": slots, "card_bag": [], "ores": {"elunium": 0, "oridecon": 0}, "quiver": [], "arrow": "", 
		"gods": [], "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
	world.start_run("mage")
	world.menus.close()
	get_tree().paused = false
	await get_tree().process_frame
	RunSave.apply_hero(world, snap)
	await get_tree().process_frame
	var p: Player = world.player
	p.pacts = ["storm_eye"] if pact else []
	p.recompute()
	p.max_hp = 1000000000.0
	p.hp = 1000000000.0
	var mobs: = {"near": [], "mid": [], "far": [], "boss": []}
	for i in 8:
		var a: = TAU * i / 8.0
		mobs.near.append(world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * 3.0, true))
	seed(7)
	for i in 16:
		var a: = randf() * TAU
		mobs.mid.append(world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(4.0, 8.0), true))
	for i in 2:
		mobs.far.append(world.spawn_enemy("poring", p.position + Vector3(12 if i == 0 else -12, 0, 0), true))
	mobs.boss.append(world.spawn_enemy("baphomet", p.position + Vector3(0, 0, 2), true))
	for k in mobs:
		for e in mobs[k]:
			if e != null:
				e.max_hp = 1e+15
				e.hp = 1e+15
				e._static = true
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.3, true, false, true).timeout
	var cast: = 0
	for i in 4:
		if Skills.cast(world, p, id, 10, tag):
			cast += 1
		if i == 0 and pact and id == "storm_gust" and tag == "":
			await get_tree().create_timer(0.5, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("user://stormeye.png")
		if i == 0:
			for key in p.storm_eye:
				for l in p.storm_eye[key].layers:
					print("STORMEYE layer %s total=%s left=%.1f" % [key, String.num_scientific(float(l.rate) * float(l.left)), float(l.left)])
		await get_tree().create_timer(2.0, true, false, true).timeout
	await get_tree().create_timer(GameData.SKILL_DURATION_MAX if id == "quagmire" else 1.5, true, false, true).timeout
	var out: = []
	for k in ["near", "mid", "far", "boss"]:
		var sum: = 0.0
		for e in mobs[k]:
			if e != null and is_instance_valid(e):
				sum += 1e+15 - e.hp
		out.append("%s=%s" % [k, String.num_scientific(sum / maxf(1.0, (mobs[k] as Array).size()))])
	var r: = 0.0
	for key in p.storm_eye:
		r = float(p.storm_eye[key].r)
	if mobs.boss[0] != null:
		out.append("focus=%.2f" % p.aura_focus(mobs.boss[0]))

	if "--stormeye-auras" in OS.get_cmdline_user_args():
		for row in world.meter_sorted():
			out.append("[%s hits=%d avg=%.1f]" % [row.tag, int(row.hits), float(row.dmg) / maxf(1.0, float(row.hits))])
	print("STORMEYE pact=%s skill=%s tag=%s casts=%d aura_r=%.1f %s" % [pact, id, tag, cast, r, " ".join(PackedStringArray(out))])
	world.abandon_run()
	get_tree().paused = false
	await get_tree().create_timer(0.3, true, false, true).timeout
