extends Node







var world: World


func run(w: World, args: Array) -> void :
	world = w
	var dir: = str(args[args.find("--songex-test") + 1])
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(label: String):
		await wait.call(0.35)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/sx_%s.png" % [dir, label])
	await wait.call(1.5)
	Save.set_setting("onboarded", true)
	Save.set_setting("endless_auto_pick", true)
	var fails: = 0
	var m: Menus = world.menus
	m.auto_pick = true
	world.start_run("archer")
	await wait.call(1.5)
	m.close()
	get_tree().paused = false
	var p: Player = world.player
	var ally: Player = null
	for h in world.heroes:
		if h != p:
			ally = h
	p.song_book = 0
	p.level = 90
	p.job_change(1)
	m.close()
	get_tree().paused = false
	for id in ["dissonance", "poem_of_bragi", "assassin_cross_sunset", "music_lessons"]:
		if not p.skills.has(id):
			p.add_skill(id)
		p.skills[id].level = GameData.MAX_SKILL_LEVEL
	p.recompute()
	print("SX heroes=%d ally=%s" % [world.heroes.size(), ally.class_id if ally != null else "-"])

	var odin: = GameData.SKILLS.keys().filter( func(k): return GameData.odin_scaled(str(k)))
	print("SX odin %d: %s" % [odin.size(), odin])


	p.add_skill("aura_blade")
	p.skills["aura_blade"].level = 5
	p.recompute()
	var ab90: = float(p.effects.get("aura_blade", 0.0))
	p.level = 300
	p.recompute()
	var ab300: = float(p.effects.get("aura_blade", 0.0))
	print("SX aura_blade bard lv90=%.3f lv300=%.3f on=%s desc_copy=%s" % [ab90, ab300, p.lk_buff_on("aura_blade", "aura_blade"), 
		GameData.skill_desc("aura_blade", false, p.job_line_id()).ends_with("Crece como tus bufos.")])
	if not ab300 > ab90 * 1.5:
		fails += 1
	p.skills.erase("aura_blade")
	p.level = 90
	p.recompute()

	m.auto_pick = false
	m.show_level_up([{"kind": "evolve", "id": "poem_of_bragi", "to": "poem_of_bragi_x", "level": 10, "w": 6.0, "rarity": 2}, 
		{"kind": "evolve", "id": "assassin_cross_sunset", "to": "assassin_cross_sunset_x", "level": 10, "w": 6.0, "rarity": 2}])
	await wait.call(1.8)
	await shot.call("evolve_cards")
	m.close()
	get_tree().paused = false
	m.auto_pick = true
	var base: = await _measure(p, ally, 10.0, "base")
	p.evolve("poem_of_bragi")
	p.evolve("assassin_cross_sunset")
	p.recompute()
	print("SX skills=%s owned_songs=%s" % [p.skills.keys(), p.owned_songs()])
	var ex: = await _measure(p, ally, 10.0, "ex")
	await shot.call("ex_playing")

	if ally != null:
		ally.party_buffs.clear()
		var tt: = 0.0
		while tt < 1.5:
			ally.position = p.position + Vector3(8.0, 0, 0)
			await get_tree().process_frame
			tt += get_process_delta_time()
		print("SX ally at %.1f m: buffs=%s songs=%s" % [ally.position.distance_to(p.position), ally.party_buffs.keys(), p.songs])
		if not ally.party_buffs.has("poem_of_bragi_x"):
			fails += 1
	if not p.owned_songs().has("poem_of_bragi_x") or not p.owned_songs().has("assassin_cross_sunset_x"):
		fails += 1
	if float(ex.skill) <= float(base.skill) or float(ex.basic) <= float(base.basic):
		fails += 1
	if ally != null and (float(ex.a_skill) <= float(base.a_skill) or float(ex.a_basic) <= float(base.a_basic)):
		fails += 1
	if int(ex.freeze) <= int(base.freeze):
		fails += 1
	print("SX fails=%d" % fails)
	get_tree().quit()




func _measure(p: Player, ally: Player, t: float, tag: String) -> Dictionary:
	var out: = {"skill": 0.0, "basic": 0.0, "aspd": 0.0, "a_skill": 0.0, "a_basic": 0.0, "a_aspd": 0.0, "freeze": 0, "bleed": 0, "a_buffs": []}
	var seen: = {}
	var left: = t
	while left > 0.0:
		if world.enemies_in_radius(p.position, 7.0).size() < 30:
			for k in 6:
				var a: = randf() * TAU
				var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(2.0, 5.5), true)
				if e != null:
					e.max_hp = 1000000000000.0
					e.hp = 1000000000000.0
		if ally != null and ally.position.distance_to(p.position) > 3.0:
			ally.position = p.position + Vector3(1.5, 0, 0)
		await get_tree().process_frame
		left -= get_process_delta_time()
		if get_tree().paused:
			world.menus.close()
			get_tree().paused = false
		p.hp = p.max_hp
		if ally != null:
			ally.hp = ally.max_hp
		out.skill = maxf(out.skill, p.skill_mult_for("dissonance"))
		out.basic = maxf(out.basic, p.basic_mult)
		out.aspd = maxf(out.aspd, p.aspd_mult if "aspd_mult" in p else 0.0)
		if ally != null:
			out.a_skill = maxf(out.a_skill, ally.skill_mult_for("bash"))
			out.a_basic = maxf(out.a_basic, ally.basic_mult)
			for k in ally.party_buffs:
				if not (out.a_buffs as Array).has(k):
					out.a_buffs.append(k)
		for e in world.enemies_in_radius(p.position, 9.0):
			var key: = e.get_instance_id()
			if e.status == "freeze":
				out.freeze += 1
			if e.blood_stacks > 0 and not seen.has("b%d" % key):
				seen["b%d" % key] = true
				out.bleed += 1
	print("SX %s skill=%.2f basic=%.2f | ally skill=%.2f basic=%.2f buffs=%s | frozen_frames=%d bled=%d" % [tag, out.skill, out.basic, out.a_skill, out.a_basic, out.a_buffs, out.freeze, out.bleed])
	return out
