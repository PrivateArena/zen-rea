extends Node












var world: World


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--bradium-test")
	var secs: = float(args[at + 1]) if at + 1 < args.size() and str(args[at + 1]).is_valid_float() else 60.0
	if args.has("--old"):
		GameData.set_meta("legend_dummy_off", true)
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	world.menus.auto_pick = true
	world.menus._start_training("merchant")
	await _wait(4.0)
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	var eq: Equipment = p.equipment
	for pair in [["bradium_armor", "armor"], ["bradium_helm", "head"]]:
		eq.bag.append(Equipment.make(str(pair[0]), 0))
		eq.equip_from_bag(eq.bag.size() - 1, str(pair[1]))
	p.recompute()
	var pieces: = float(p.effects.get("bradium_burst", 0.0))
	print("BRADIUM pieces=%s effect=%s" % [pieces, p.effects.get("bradium_burst", 0.0)])
	world.training_poise_inf = true
	world.training_dummies(1, true)
	world.autopilot = true
	world.reset_meter()
	Engine.time_scale = 3.0
	var t0: = world.time
	var next: = 10.0
	var x: = 0.0
	while world.time - t0 < secs:
		p.hp = p.max_hp
		for e in world.enemies:
			if is_instance_valid(e) and e.def.get("dummy", false):
				e.signum_frail = 9.0
				e.signum_until = world.clock + 100.0
		await _wait(0.1)
		if world.time - t0 >= next:
			next += 10.0
			x = _line(p, world.time - t0, float(pieces))
	Engine.time_scale = 1.0
	print("BRADIUM done x_text=%.2f ok=%s" % [x, x > 0.3 and x < 3.0])
	get_tree().quit()




func _line(p: Player, t: float, pieces: float) -> float:
	var total: = float(world.meter_stats.get("total", 0.0))
	var burst: = 0.0
	var hits: = 0
	for k in world.meter:
		if str(k).contains("bradium"):
			burst += float(world.meter[k].dmg)
			hits += int(world.meter[k].hits)
	var rest_dps: = (total - burst) / maxf(1.0, t)
	var per: = burst / maxf(1.0, hits)
	var text: = rest_dps * GameData.BRADIUM_SECS * pieces
	var x: = per / maxf(1e-09, text)
	print("BRADIUM t=%.0f total=%s burst=%s (%d) share=%.3f rest_dps=%s per_burst=%s text=%s x_text=%.2f m_boss=%.2f g=%.2f" % [t, 
		String.num_scientific(total), String.num_scientific(burst), hits, burst / maxf(1.0, total), String.num_scientific(rest_dps), 
		String.num_scientific(per), String.num_scientific(text), x, p._legend_m_boss, log(p.dmg_mult * p.skill_mult_for("bradium_burst"))])
	return x


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
