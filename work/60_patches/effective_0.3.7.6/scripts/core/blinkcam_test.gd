extends Node











var world: World


func run(w: World, args: Array) -> void :
	world = w
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("silent", true)
	GameData.set_meta("morroc_at", 1000000000.0)
	GameData.set_meta("mvp_at", 1000000000.0)
	Save.set_setting("onboarded", true)
	var rest: Array = args.slice(args.find("--blinkcam-test") + 1)
	var opt: = func(k: String, dflt: float) -> float: return float(rest[rest.find(k) + 1]) if rest.has(k) else dflt
	var secs: float = opt.call("secs", 30.0)
	var minute: float = opt.call("min", 12.0)
	var frames: = str(rest[rest.find("frames") + 1]) if rest.has("frames") else ""
	Save.data.settings["damage_numbers"] = false
	if frames != "":
		DirAccess.make_dir_recursive_absolute(frames)
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(str(rest[0])))
	Save.data["max_danger"] = GameData.DANGER_MAX
	for st in GameData.STAGES:
		Save.data.stages[st] = true
	var dbg: Node = get_parent()
	for bi in list.size():
		for now in [false, true]:
			seed(8200 + bi)
			if now:
				GameData.remove_meta("blink_far")
			else:
				GameData.set_meta("blink_far", true)
			await _one(dbg, bi, list[bi], now, secs, minute, frames)
	GameData.remove_meta("blink_far")
	get_tree().quit()


func _one(dbg: Node, bi: int, d: Dictionary, now: bool, secs: float, minute: float, frames: String) -> void :
	var cid: = str(d.class_id)
	var skills: = []
	for id in d.skills:
		if GameData.SKILLS.has(id):
			skills.append([id, int(d.skills[id])])
	var slots: = {}
	for k in GameData.EQUIP_SLOTS:
		var it = d.gear.get(k)
		slots[k] = (it as Dictionary).duplicate(true) if it is Dictionary and GameData.ITEMS.has(str(it.get("id", ""))) else null
	Save.data.rebirths[cid] = maxi(1, int(Save.data.rebirths.get(cid, 0)))
	var sid: = str(d.stage_id) if GameData.STAGES.has(str(d.stage_id)) else "payon"
	Save.data["pet"] = ""
	world.set_stage(sid)
	world.danger = GameData.DANGER_MAX
	Engine.time_scale = 1.0
	world.start_run(cid)
	world.menus.auto_pick = true
	world.autopilot = true
	await get_tree().create_timer(0.5, true, false, true).timeout
	var snap: = {"stage": sid, "danger": GameData.DANGER_MAX, "class": cid, "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
		"skills": skills, "stats": d.stats, "base_stats": {}, "cards": (d.get("cards", []) as Array).filter( func(x): return GameData.CARDS.has(str(x))), 
		"job2": str(d.get("job", "")) != "", "job_path": dbg._bench_path(cid, str(d.get("job", ""))), "slots": slots.duplicate(true), "card_bag": [], "ores": {"oridecon": 0, "elunium": 0}, 
		"quiver": [], "arrow": "", "gods": [], "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
	RunSave.apply_hero(world, snap, null, false)
	var p: Player = world.player
	p.pacts = d.get("pacts", [])
	p.reborn = true
	p.equipment.reborn = true
	p.recompute()
	p.hp = p.max_hp
	world.time = minute * 60.0

	var c0: = world.clock
	while world.running and world.clock - c0 < 4.0:
		world.menus.close()
		get_tree().paused = false
		await get_tree().process_frame
		p.hp = p.max_hp
	world.meter_clear()
	var speeds: Array[float] = []
	var jolts: = 0
	var far: = 0.0
	var last: = world.camera.position - world._cam_off
	var vel: = Vector3.ZERO
	var n: = 0
	c0 = world.clock
	while world.running and world.clock - c0 < secs:
		world.menus.close()
		get_tree().paused = false
		await get_tree().process_frame
		p.hp = p.max_hp
		var dt: = maxf(1.0 / 240.0, get_process_delta_time())
		var look: = world.camera.position - world._cam_off
		var v: = (look - last) * Vector3(1, 0, 1) / dt
		last = look
		speeds.append(v.length())
		if (v - vel).length() / dt > 60.0:
			jolts += 1
		vel = v
		far = maxf(far, ((p.position - look) * Vector3(1, 0, 1)).length())
		n += 1
		if frames != "" and n % 2 == 0:
			get_viewport().get_texture().get_image().save_png("%s/%s_%04d.png" % [frames, "new" if now else "old", n / 2])
	var t: = maxf(1.0, world.clock - c0)
	var mean: = 0.0
	for s in speeds:
		mean += s
	mean /= maxf(1.0, speeds.size())
	speeds.sort()
	var dmg: = 0.0
	var top: = []
	world.meter_sync()
	for tag in world.meter:
		dmg += float(world.meter[tag].dmg)
		top.append([float(world.meter[tag].dmg), str(tag)])
	top.sort()
	top.reverse()
	var tops: = []
	for row in top.slice(0, 3):
		tops.append("%s=%s" % [row[1], String.num_scientific(float(row[0]))])
	var bs: = 0.0
	for tag in ["back_stab", "back_stab_x", "shadow_slash", "shadow_slash_x"]:
		if world.meter.has(tag):
			bs += float(world.meter[tag].dmg)
	var half: = world._cam_distance * tan(deg_to_rad(world.camera.fov * 0.5)) / sin(World.cam_pitch)
	print("BLINKCAM %d %s %s mean=%.1f p95=%.1f top=%.1f m/s jolts=%.1f/s far=%.1f m (%.0f%% of %.1f) kills=%d stab=%s dmg=%s %s" % [bi, str(d.get("job", cid)), 
		"new" if now else "old", mean, speeds[int(speeds.size() * 0.95)] if not speeds.is_empty() else 0.0, speeds[-1] if not speeds.is_empty() else 0.0, 
		jolts / t, far, 100.0 * far / maxf(0.1, half), half, world.kills, String.num_scientific(bs), String.num_scientific(dmg), " ".join(tops)])
	world.abandon_run()
	await get_tree().create_timer(0.5, true, false, true).timeout
