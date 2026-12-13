extends Node



























var world: World

var pot_lines: Array = []

var pot_by_slot: Dictionary = {}


func run(p_world: World, args: Array) -> void :
	world = p_world
	var rest: Array = args.slice(args.find("--plagsim-test") + 1)
	await _wait(1.5)
	if str(rest[0]) == "fxgal":
		await _fx_gallery(str(rest[1]), rest)
		get_tree().quit()
		return
	if str(rest[0]) == "petshots":
		await _pet_shots(str(rest[1]))
		get_tree().quit(0)
		return
	if str(rest[0]) == "slope":
		await _slope_shots(str(rest[1]), "off" in rest)
		get_tree().quit(0)
		return
	if str(rest[0]) == "shots":
		await _shots(str(rest[1]), rest)
		get_tree().quit()
		return
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	if rest.has("potprop"):
		await _potprop_sim(rest)
		get_tree().quit()
		return
	if rest.has("pot"):
		await _pot_sim(rest)
		get_tree().quit()
		return
	GameData.set_meta("silent", true)

	GameData.set_meta("sig_tag", true)
	Save.data.settings["damage_numbers"] = false
	world.menus.auto_pick = true
	var only: Array = []
	for a in rest:
		if str(a).begins_with("only="):
			only = Array(str(a).substr(5).split(",", false))
	var secs: = int(rest[rest.find("secs") + 1]) if rest.has("secs") else 8
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(str(rest[0])))
	for bi in list.size():
		var d: Dictionary = list[bi]
		var lvl: = int(rest[rest.find("lvl") + 1]) if rest.has("lvl") else (40 if int(d.level) >= 300 else 15)
		var ids: Array = [] if rest.has("nobase") else ["-"]
		for id in GameData.PLAGIARISM_ATTACKS:
			if only.is_empty() or only.has(id):
				ids.append(id)
		for id in ids:

			var hows: Array = ["on", "off"] if id != "-" and not rest.has("noff") else ["on"]
			for a in rest:
				if str(a).begins_with("hows=") and id != "-":
					hows = Array(str(a).substr(5).split(",", false))
			for how in hows:
				for r in (int(rest[rest.find("rep") + 1]) if rest.has("rep") else 1):
					if how == "off":
						GameData.set_meta("sig_off", true)
					elif GameData.has_meta("sig_off"):
						GameData.remove_meta("sig_off")


					if how == "c3off":
						GameData.set_meta("copy3_off", true)
					elif GameData.has_meta("copy3_off"):
						GameData.remove_meta("copy3_off")
					await _one(bi, d, str(id), how, lvl, secs, float(rest[rest.find("warm") + 1]) if rest.has("warm") else 4.0)
	if GameData.has_meta("sig_off"):
		GameData.remove_meta("sig_off")
	print("PLAGSIM done")
	get_tree().quit()


func _one(bi: int, d: Dictionary, id: String, how: String, lvl: int, secs: int, warm: float) -> void :
	var cls: = str(d.class_id)
	var path: = 0
	var paths: Array = GameData.job_paths(cls)
	for i in paths.size():
		if str(paths[i].id) == str(d.job) or str((paths[i] as Dictionary).get("trans", {}).get("id", "")) == str(d.job):
			path = i
	var slots: = {}
	for k in GameData.EQUIP_SLOTS:
		var it = d.gear.get(k)
		slots[k] = it.duplicate(true) if it is Dictionary else null
		if slots[k] != null and pot_by_slot.has(k):
			slots[k]["pot"] = {"tier": 3, "lines": (pot_by_slot[k] as Array).map( func(x): return {"k": x, "t": 3, "p": true})}
		elif slots[k] != null and not pot_lines.is_empty():
			slots[k]["pot"] = {"tier": 3, "lines": pot_lines.map( func(x): return {"k": x, "t": 3, "p": true})}
	var skills: = []
	var owned: = false
	for sid in d.skills:
		skills.append([sid, int(d.skills[sid])])
		if id != "-" and Player.base_skill(str(sid)) == id:
			owned = true
	if id != "-" and not owned:
		skills.append([id, lvl])
	var snap: = {"stage": "prontera", "danger": 1, "class": cls, "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
		"skills": skills, "stats": d.stats, "base_stats": {}, "cards": d.cards, "book": 0, 
		"job2": true, "job_path": path, "slots": slots.duplicate(true), "card_bag": [], "ores": {"elunium": 0, "oridecon": 0}, "quiver": [], "arrow": "", 
		"gods": [], "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
	Engine.time_scale = 1.0
	world.start_run(cls)
	world.menus.close()
	get_tree().paused = false
	await get_tree().process_frame
	world.player.reborn = true
	RunSave.apply_hero(world, snap)
	await get_tree().process_frame
	var p: Player = world.player
	p.pacts = (d.get("pacts", []) as Array).duplicate()
	p.dishes = d.get("dishes", [])
	if p.equipment.slots.get("soul") != null:
		p.equipment.soul_open = true

	p.profile["plagiarism"] = []
	p.profile["plagiarism_any"] = [id] if id != "-" else []
	p._copied_frame = -1
	p.recompute()
	var foes: Array = []
	var boss: Enemy = null
	for i in 14:
		var mob: = "baphomet" if i == 0 else "poring"
		var ring: = 2.0 + 0.6 * (i % 4)
		var e: = world.spawn_enemy(mob, p.position + Vector3(cos(i * 0.45), 0, sin(i * 0.45)) * ring, true, false)
		if mob == "baphomet":
			boss = e
		e.max_hp = 1e+30 if e != boss else 1e+20
		e.hp = e.max_hp
		e.brain = null
		e.element_override = "neutral"
		foes.append(e)
	Engine.time_scale = 2.0
	await get_tree().create_timer(warm, true).timeout
	world.meter.clear()
	var t0: = world.clock
	var boss0: = boss.hp
	var sigs: = 0
	var last: = -1.0
	var t_end: = world.clock + secs
	while world.clock < t_end:
		await get_tree().process_frame
		var at: = float((p.get_meta("sig_at", {}) as Dictionary).get(id, -1.0))
		if at != last and at > t0:
			sigs += 1
		last = at
	var span: = maxf(1.0, world.clock - t0)
	var tot: = 0.0
	var own: = 0.0
	for tag in world.meter:
		var v: = float(world.meter[tag].get("dmg", 0.0))
		tot += v
		if id != "-" and GameData.skill_of_tag(str(tag)) != "" and Player.base_skill(GameData.skill_of_tag(str(tag))) == id:
			own += v
	var mr: Array = world.meter.keys()
	mr.sort_custom( func(x, y): return float(world.meter[x].get("dmg", 0.0)) > float(world.meter[y].get("dmg", 0.0)))
	var sig_row: = float(world.meter.get(id + "@sig", {}).get("dmg", 0.0))
	for tag in world.meter:
		if str(tag).ends_with("@sig") and str(tag) != id + "@sig":
			sig_row += float(world.meter[tag].get("dmg", 0.0))
	print("PLAGSIM %d %s lv%d %s %s %s total=%s boss=%s copy=%s sig=%s sigs=%d | %s" % [bi, str(d.get("kind", d.job)), int(d.level), id, 
		("own%d" % _lvl_of(p, id) if owned else "cp%d" % _lvl_of(p, id)), how, 
		String.num_scientific(tot / span), String.num_scientific((boss0 - boss.hp) / span), String.num_scientific(own / span), String.num_scientific(sig_row / span), sigs, 
		", ".join(mr.slice(0, 5).map( func(t): return "%s %s" % [t, String.num_scientific(float(world.meter[t].get("dmg", 0.0)) / span)]))])
	for e in foes:
		world.enemies.erase(e)
		e.queue_free()


func _pot_sim(rest: Array) -> void :
	GameData.set_meta("silent", true)
	Save.data.settings["damage_numbers"] = false
	world.menus.auto_pick = true
	var only: Array = []
	for a in rest:
		if str(a).begins_with("only="):
			only = Array(str(a).substr(5).split(",", false))
	var secs: = int(rest[rest.find("secs") + 1]) if rest.has("secs") else 8
	var warm: = float(rest[rest.find("warm") + 1]) if rest.has("warm") else 4.0
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(str(rest[0])))
	var cfgs: Array = [["stats", "stats", "stats"], ["stats", "stats", "stats"]]
	for k in GameData.POTENTIAL_LINES:
		if k != "stats" and (only.is_empty() or only.has(k)):
			cfgs.append(["stats", "stats", k])
	for bi in list.size():
		var d: Dictionary = list[bi]
		for cfg in cfgs:
			for r in (int(rest[rest.find("rep") + 1]) if rest.has("rep") else 1):
				pot_lines = cfg
				var label: = str(cfg[2]) if cfg[2] != "stats" else "3stats"
				world.meter.clear()

				seed(1234 + r)
				await _one(bi, d, "-", label, int(d.level), secs, warm)
				print("POTSIM %d %s %s hp=%d def=%d" % [bi, str(d.get("kind", d.job)), label, int(world.player.max_hp), int(world.player.armor)])
	pot_lines = []
	print("POTSIM done")







func _potprop_sim(rest: Array) -> void :
	GameData.set_meta("silent", true)
	Save.data.settings["damage_numbers"] = false
	world.menus.auto_pick = true
	var secs: = int(rest[rest.find("secs") + 1]) if rest.has("secs") else 8
	var warm: = float(rest[rest.find("warm") + 1]) if rest.has("warm") else 4.0
	var only: Array = []
	for a in rest:
		if str(a).begins_with("only="):
			only = Array(str(a).substr(5).split(",", false)).map( func(x): return int(x))
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(str(rest[0])))
	for bi in list.size():
		if not only.is_empty() and not only.has(bi):
			continue
		var d: Dictionary = list[bi]
		var worn: Array = []
		for k in GameData.EQUIP_SLOTS:
			if d.gear.get(k) is Dictionary:
				worn.append(k)
		for mix in [["dmg", "boss", "skill"], ["dmg", "boss", "basic"]]:
			for how in ["now", "prop"]:
				pot_by_slot = {}
				for i in worn.size():
					pot_by_slot[worn[i]] = ["stats", "stats", "stats"] if how == "now" and i < 4 else mix
				if how == "prop":
					GameData.set_meta("pot_all_extra", 0.55)
				elif GameData.has_meta("pot_all_extra"):
					GameData.remove_meta("pot_all_extra")
				world.meter.clear()
				seed(1234)
				await _one(bi, d, "-", "%s_%s" % [how, mix[2]], int(d.level), secs, warm)
				var p: Player = world.player
				print("POTPROP %d %s %s %s pieces=%d str=%.0f int=%.0f hp=%d" % [bi, str(d.get("kind", d.job)), how, mix[2], worn.size(), 
					p.eff_stat("str"), p.eff_stat("int"), int(p.max_hp)])
	pot_by_slot = {}
	if GameData.has_meta("pot_all_extra"):
		GameData.remove_meta("pot_all_extra")
	print("POTPROP done")




func _shots(dir: String, rest: Array) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var only: Array = []
	var times: Array = [0.1, 0.35, 0.7]
	for a in rest:
		if str(a).begins_with("only="):
			only = Array(str(a).substr(5).split(",", false))
		if str(a).begins_with("times="):
			times = Array(str(a).substr(6).split(",", false)).map( func(x): return float(x))
	Save.data.settings["damage_numbers"] = false
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	world.start_run("mage")
	await _wait(1.0)
	world.menus.close()
	get_tree().paused = false
	await _wait(1.0)
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	for id in GameData.PLAGIARISM_SIGNATURES:
		if not only.is_empty() and not only.has(id):
			continue
		for e in world.enemies.duplicate():
			if is_instance_valid(e):
				e.queue_free()
		world.enemies.clear()
		for i in 14:
			var e: Enemy = world.spawn_enemy("lunatic" if i % 3 else "poring", p.position + Vector3(cos(i * 0.45), 0, sin(i * 0.45)) * (2.0 + 0.8 * (i % 4)), true, false)
			e.max_hp = 1000000000000.0
			e.hp = e.max_hp
			e.brain = null

		p.skills.clear()
		p.skills[str(id)] = {"level": 5, "cd": 999.0}
		p.profile["plagiarism_any"] = [id]
		p._copied_frame = -1
		world.hud._refresh_skills()
		world.menus.close()
		get_tree().paused = false
		await _wait(0.5)
		p.set_meta("sig_at", {})
		world.signature_cast(p, str(id), 5)
		var t: = 0.0
		for k in times:
			await _wait(float(k) - t)
			t = float(k)
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [dir, id, int(float(k) * 100)])
		await _wait(0.6)
	print("PLAGSIM shots done")




func _fx_gallery(dir: String, rest: Array) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var names: Array = []
	var size: = 1.6
	var dy: = 0.0
	for a in rest:
		if str(a).begins_with("fx="):
			names = Array(str(a).substr(3).split(";", false))
		if str(a).begins_with("size="):
			size = float(str(a).substr(5))
		if str(a).begins_with("dy="):
			dy = float(str(a).substr(3))
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	world.start_run("mage")
	await _wait(1.0)
	world.menus.close()
	get_tree().paused = false
	await _wait(1.0)
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	p.skills.clear()
	for n in names.size():
		world.spawn_fx(str(names[n]), p.position + Vector3(2.0, dy, 0), size, 1.0)
		var t: = 0.0
		for k in [0.2, 0.6, 1.2]:
			await _wait(k - t)
			t = k
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/fx%d_%d.png" % [dir, n, int(k * 100)])
		await _wait(2.0)
	print("PLAGSIM fxgal done")


func _lvl_of(p: Player, id: String) -> int:
	for sid in p.skills:
		if Player.base_skill(str(sid)) == id:
			return int(p.skills[sid].level)
	return 0


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout




func _pet_shots(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	Save.data.settings["damage_numbers"] = false
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	world.start_run("mage")
	await _wait(1.0)
	world.menus.close()
	get_tree().paused = false
	await _wait(1.0)
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	for pet in ["lord_of_death", "randgris_fallen", "thanatos"]:
		for e in world.enemies.duplicate():
			if is_instance_valid(e):
				e.queue_free()
		world.enemies.clear()
		for i in 14:
			var e: Enemy = world.spawn_enemy("lunatic" if i % 3 else "poring", p.position + Vector3(cos(i * 0.45), 0, sin(i * 0.45)) * (2.0 + 0.8 * (i % 4)), true, false)
			e.max_hp = 1000000000000.0
			e.hp = e.max_hp
			e.brain = null
		p.skills.clear()
		p.skills["fire_bolt"] = {"level": 5, "cd": 0.0}
		await _wait(0.5)
		var ok: bool = world._pet_skill(p, GameData.PETS[pet].skill, p.position)
		print("PLAGSIM pet %s cast=%s" % [pet, ok])
		var t: = 0.0
		for k in [0.1, 0.4, 0.8]:
			await _wait(k - t)
			t = k
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [dir, pet, int(k * 100)])
		await _wait(1.5)
	print("PLAGSIM petshots done")





func _slope_shots(dir: String, off: bool) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	if off:
		GameData.set_meta("flat_lift_off", true)
	Save.data.settings["damage_numbers"] = false
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	world.start_run("mage")
	await _wait(1.0)
	world.menus.close()
	get_tree().paused = false
	await _wait(1.0)
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	var best: = p.position
	var spread: = -1.0


	for gx in range(-30, 31):
		for gz in range(-30, 31):
			var c: = p.position + Vector3(gx * 2.0, 0, gz * 2.0)
			var lo: = INF
			var hi: = - INF
			var open: bool = world.map.is_walkable(c)
			for k in 8:
				var a: = TAU * k / 8.0
				var q: = c + Vector3(cos(a), 0, sin(a)) * 4.0
				var h: float = world.map._mesh_height(q)
				if is_nan(h) or not world.map.is_walkable(q) or absf(h - world.map.height_at(q)) > 0.05:
					open = false
					break
				lo = minf(lo, h)
				hi = maxf(hi, h)
			if open and hi - lo > spread:
				spread = hi - lo
				best = c
	best.y = world.map.height_at(best)
	p.position = best
	print("PLAGSIM slope spread=%.2f at %s" % [spread, best])
	await _wait(0.6)
	for k in 3:
		Vfx.burst(world.fx_root, best + Vector3(0, 0.05, 0), 4.5, Color(0.7, 0.3, 0.9))
		Vfx.ring(world.fx_root, best, 5.0, Color(1.0, 0.5, 0.2), 0.6)
		await _wait(0.12)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/slope_%s_%d.png" % [dir, "off" if off else "on", k])
	print("PLAGSIM slope done")
