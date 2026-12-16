extends Node






var world: World


func run(w: World, _args: Array) -> void :
	world = w
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("silent", true)
	Save.set_setting("onboarded", true)
	var path: = 0
	var paths: Array = GameData.job_paths("taekwon")
	for i in paths.size():
		if str(paths[i].id) == "star_gladiator":
			path = i
	var slots: = {}
	for k in GameData.EQUIP_SLOTS:
		slots[k] = null
	var snap: = {"stage": "prontera", "danger": 1, "class": "taekwon", "level": 99, "xp": 0.0, "xp_need": 1000000000, 
		"skills": [["union", 5]], "stats": {"str": 50, "agi": 1, "vit": 1, "int": 1, "dex": 1, "luk": 1}, "base_stats": {}, "cards": [], "book": 0, 
		"job2": true, "job_path": path, "slots": slots, "card_bag": [], "ores": {"elunium": 0, "oridecon": 0}, "quiver": [], "arrow": "", 
		"gods": [], "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
	world.start_run("taekwon")
	world.menus.close()
	get_tree().paused = false
	await get_tree().process_frame
	RunSave.apply_hero(world, snap)
	await get_tree().process_frame
	var p: Player = world.player
	p.max_hp = 1000000000.0
	p.hp = 1000000000.0
	p.recompute()
	print("SGJUDGE job=%s weapon=%s union_time=%.2f star_every=%.1f" % [str(p.job2.get("id", "")), str(p.equipment.slots.get("weapon", {}).get("id", "") if p.equipment.slots.get("weapon") is Dictionary else ""), 
		float(p.effects.get("union_time", 0.0)), GameData.STAR_BOSS_EVERY])
	for with_boss in [true, false]:
		var at: = p.position + Vector3(5, 0, 0)
		var mobs: Array = []
		if with_boss:
			mobs.append(world.spawn_enemy("baphomet", at, true))
		for i in 8:
			var a: = TAU * i / 8.0
			mobs.append(world.spawn_enemy("poring", at + Vector3(cos(a), 0, sin(a)) * 2.0, true))
		for e in mobs:
			if e != null:
				e.max_hp = 1e+15
				e.hp = 1e+15
		world.menus.close()
		get_tree().paused = false
		await get_tree().create_timer(0.3, true, false, true).timeout
		print("SGJUDGE near=%d paused=%s running=%s menu=%s e0=%s at=%s n=%d" % [world.enemies_in_radius(at, 6.0).size(), get_tree().paused, world.running, world.menus.mode(), str(mobs[0].position), str(at), world.enemies.size()])
		p._orbital_from = p._dealt_total(world) - 100000000.0
		p._orbital_strike(world, at, 6.0)

		await get_tree().create_timer(0.6, true, false, true).timeout
		var parts: = []
		for e in mobs:
			if e != null:
				parts.append("%s:%s" % [e.id, String.num_scientific(1e+15 - e.hp)])
		print("SGJUDGE boss=%s floor=%s %s" % [with_boss, String.num_scientific(p.basic_atk() * GameData.ORBITAL_MULT), " ".join(PackedStringArray(parts))])
		for e in mobs:
			if e != null and is_instance_valid(e):
				world.damage_enemy(e, 1e+16)
		await get_tree().create_timer(0.3, true, false, true).timeout
	get_tree().quit()
