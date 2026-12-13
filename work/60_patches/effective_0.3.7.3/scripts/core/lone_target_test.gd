extends Node












var world: World


func run(p_world: World, args: Array) -> void :
	world = p_world
	await _wait(1.5)
	GameData.set_meta("tour_god", true)
	GameData.set_meta("silent", true)
	Save.data.settings["damage_numbers"] = false
	var secs: = 8.0
	var at: = args.find("secs")
	if at >= 0 and args.size() > at + 1:
		secs = float(args[at + 1])
	if "--sllone-test" in args:
		await _sl_lone(args, secs)
	else:
		await _twin_pact(args, secs)
	get_tree().quit()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout


func _start(cls: String, args: Array) -> Player:
	world.menus.auto_pick = true
	world.menus._start_training(cls)
	await _wait(4.0)
	world.menus.close()
	get_tree().paused = false
	if "nocore" in args:
		GameData.set_meta("core_off", true)
		world._core_on = false
	return world.player


func _sl_lone(args: Array, secs: float) -> void :
	var p: = await _start("taekwon", args)
	p.job_change(1)
	p.skills.clear()
	var lv: = GameData.MAX_SKILL_LEVEL
	var lv_at: = args.find("lv")
	if lv_at >= 0 and args.size() > lv_at + 1:
		lv = int(args[lv_at + 1])
	for id in ["estin", "esma", "eswoo", "soul_link"]:
		p.add_skill(id)
		p.skills[id].level = lv
	p.recompute()
	p.hp = p.max_hp
	world.hud.bind(world)
	print("SLLONE job=%s core=%s skills=%s" % [p.job2.get("id", ""), world._core_on, p.skills.keys()])
	for n in [1, 2]:
		world.training_clear()
		await _wait(0.3)
		world.training_dummies(n, true)
		world.reset_meter()
		World.SoulLinker.stats.clear()
		await _wait(secs)
		var rows: = world.meter_sorted()
		var total: = 0.0
		for r in rows:
			total += float(r.dmg)
		var share: = []
		for r in rows:
			share.append("%s=%.1f%%(%d hits)" % [r.tag, 100.0 * float(r.dmg) / maxf(1.0, total), int(r.get("hits", 0))])
		print("SLLONE mvp_dummies=%d dps=%.0f share=%s wheel=%s" % [n, total / maxf(0.1, world.meter_time()), share, World.SoulLinker.stats])


func _twin_pact(args: Array, secs: float) -> void :
	var lv: = 300
	var p: = await _start("super_novice" if GameData.CLASSES.has("super_novice") else "novice", args)
	p.skills.clear()
	for id in ["double_attack", "chain_action"]:
		p.add_skill(id)
		p.skills[id].level = lv
	world.training_dummies(1)
	for e in world.enemies:
		if is_instance_valid(e) and e.def.get("dummy", false):
			p.position = e.position - Vector3(1.0, 0, 0)
	for pacts in [[], ["twin"]]:
		p.pacts = pacts
		p.recompute()
		p.hp = p.max_hp
		var tally: = {}
		for k in 2000:
			var h: = p.double_hits()
			tally[h] = int(tally.get(h, 0)) + 1
		world.reset_meter()
		await _wait(secs)
		var basic: Dictionary = world.meter.get("basic", {})
		print("TWINPACT pacts=%s double=%.2f extra_hits=%s power=%.3f basic_hits=%d basic_dps=%.0f dmg_per_hit=%.0f meter=%s" % [pacts, 
			float(p.effects.get("double", 0.0)), tally, p.double_power, int(basic.get("hits", 0)), 
			float(basic.get("dmg", 0.0)) / maxf(0.1, world.meter_time()), float(basic.get("dmg", 0.0)) / maxf(1.0, float(basic.get("hits", 0))), world.meter.keys()])
