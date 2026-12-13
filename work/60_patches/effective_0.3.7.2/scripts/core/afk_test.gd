extends Node









var world: World


func run(w: World, args: Array) -> void :
	world = w
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("silent", true)
	GameData.set_meta("morroc_at", 1000000000.0)
	GameData.set_meta("mvp_at", 1000000000.0)
	Save.set_setting("onboarded", true)
	Save.data.settings["damage_numbers"] = false
	var rest: Array = args.slice(args.find("--afk-test") + 1)
	var opt: = func(k: String, dflt: float) -> float: return float(rest[rest.find(k) + 1]) if rest.has(k) else dflt
	var secs: float = opt.call("secs", 60.0)
	var minute: float = opt.call("min", 20.0)
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(str(rest[0])))
	Save.data["max_danger"] = GameData.DANGER_MAX
	for st in GameData.STAGES:
		Save.data.stages[st] = true
	if not Save.data.has("pacts") or not Save.data.pacts is Dictionary:
		Save.data["pacts"] = {}
	var dbg: Node = get_parent()
	for bi in list.size():
		var d: Dictionary = list[bi]
		for eye in [false, true]:
			seed(7100 + bi)
			var pacts: Array = (d.get("pacts", []) as Array).duplicate()
			if eye:
				var at: = pacts.size() - 1
				while at >= 0 and str(pacts[at]) == "halo":
					at -= 1
				if at < 0:
					pacts.append("storm_eye")
				else:
					pacts[at] = "storm_eye"
			await _one(dbg, bi, d, pacts, secs, minute)
	get_tree().quit()


func _one(dbg: Node, bi: int, d: Dictionary, pacts: Array, secs: float, minute: float) -> void :
	var cid: = str(d.class_id)
	var skills: = []
	for id in d.skills:
		if GameData.SKILLS.has(id):
			skills.append([id, int(d.skills[id])])
	var slots: = {}
	for k in GameData.EQUIP_SLOTS:
		var it = d.gear.get(k)
		slots[k] = (it as Dictionary).duplicate(true) if it is Dictionary and GameData.ITEMS.has(str(it.get("id", ""))) else null
	Save.data.pacts[cid] = pacts
	Save.data.rebirths[cid] = maxi(1, int(Save.data.rebirths.get(cid, 0)))
	var sid: = str(d.stage_id) if GameData.STAGES.has(str(d.stage_id)) else "payon"
	Save.data["pet"] = ""
	world.set_stage(sid)
	world.danger = GameData.DANGER_MAX
	var all_oaths: = {}
	for o in GameData.OATHS:
		all_oaths[str(o.id)] = (o.pts as Array).size()
	world.oaths_next = all_oaths
	Engine.time_scale = 1.0
	world.start_run(cid)
	world.menus.auto_pick = true
	world.autopilot = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	var snap: = {"stage": sid, "danger": GameData.DANGER_MAX, "class": cid, "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
		"skills": skills, "stats": d.stats, "base_stats": {}, "cards": (d.get("cards", []) as Array).filter( func(x): return GameData.CARDS.has(str(x))), 
		"job2": str(d.get("job", "")) != "", "job_path": dbg._bench_path(cid, str(d.get("job", ""))), "slots": slots.duplicate(true), "card_bag": [], "ores": {"oridecon": 0, "elunium": 0}, 
		"quiver": [], "arrow": "", "gods": [], "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
	RunSave.apply_hero(world, snap, null, false)
	var p: Player = world.player
	p.pacts = pacts
	p.dishes = d.get("dishes", [])
	p.reborn = true
	p.equipment.reborn = true
	for g in d.get("gods", []):
		if GameData.ALTARS.has(str(g)):
			world.altars.take(str(g), true)
	p.recompute()
	p.hp = p.max_hp
	world.time = minute * 60.0

	var c0: = world.clock
	while world.running and world.clock - c0 < 4.0:
		Engine.time_scale = 3.0
		world.menus.close()
		get_tree().paused = false
		await get_tree().process_frame
		p.hp = p.max_hp
	world.meter_clear()
	var kills0: = world.kills
	var taken0: = p.run_taken
	var falls: = 0
	var low: = 1.0
	c0 = world.clock
	while world.running and world.clock - c0 < secs:
		Engine.time_scale = 3.0
		world.menus.close()
		get_tree().paused = false
		await get_tree().process_frame
		low = minf(low, p.hp / maxf(1.0, p.max_hp))
		if p.hp < p.max_hp * 0.25:
			falls += 1
			p.hp = p.max_hp
	var dmg: = 0.0
	var top: = []
	world.meter_sync()
	for tag in world.meter:
		dmg += float(world.meter[tag].dmg)
		top.append([float(world.meter[tag].dmg), str(tag)])
	top.sort()
	top.reverse()
	var tops: = []
	for t in top.slice(0, 4):
		tops.append("%s=%s" % [t[1], String.num_scientific(float(t[0]))])
	var t: = world.clock - c0
	print("AFK %d %s pacts=%s kills=%d (%.1f/s) dmg=%s falls=%d low=%.2f taken/s=%.2f%%maxhp enemies=%d top=%s" % [bi, str(d.get("job", cid)), ",".join(pacts), 
		world.kills - kills0, (world.kills - kills0) / maxf(1.0, t), String.num_scientific(dmg), falls, low, 100.0 * (p.run_taken - taken0) / maxf(1.0, t) / maxf(1.0, p.max_hp), 
		world.enemies.size(), " ".join(tops)])
	world.abandon_run()
	await get_tree().create_timer(0.5, true, false, true).timeout
