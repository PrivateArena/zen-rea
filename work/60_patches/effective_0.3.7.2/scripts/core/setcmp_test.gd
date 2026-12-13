extends Node

















const ODIN: = ["odin_blessing", "odin_mask", "odin_mantle", "odin_boots"]
const VARIANTS: = ["odin", "none", "bloody_oath", "paracelsus_lab", "bradium_set", "vampire_blood"]
const WARM: = 35.0

var world: World
var _horde: = false



const CROWD: = 24
const CROWD_MOBS: = ["ork_warrior", "zombie", "poring", "skeleton", "wolf", "whisper"]


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--setcmp-test")
	var rest: = args.slice(at + 1)
	await get_tree().create_timer(1.5, true, false, true).timeout

	GameData.set_meta("sim_undying", true)

	if OS.has_environment("OATH_OLD"):
		GameData.set_meta("oath_old", true)
	GameData.set_meta("silent", true)
	GameData.set_meta("morroc_at", 1000000000.0)
	GameData.set_meta("mvp_at", 1000000000.0)
	Save.data.settings["damage_numbers"] = false
	Save.set_setting("onboarded", true)
	var mvp: = rest.has("mvp")
	_horde = rest.has("horde")
	if not _horde:
		GameData.set_meta("no_spawn", true)
	var secs: = float(rest[rest.find("secs") + 1]) if rest.has("secs") else 45.0
	var only: = int(rest[rest.find("only") + 1]) if rest.has("only") else -1
	var variants: Array = VARIANTS
	if rest.has("sets"):
		variants = ["odin"] + Array(str(rest[rest.find("sets") + 1]).split(","))
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(str(rest[0])))
	Save.data["max_danger"] = GameData.DANGER_MAX
	for st in GameData.STAGES:
		Save.data.stages[st] = true
	if not Save.data.has("pacts") or not Save.data.pacts is Dictionary:
		Save.data["pacts"] = {}
	if not Save.data.has("pets") or not Save.data.pets is Dictionary:
		Save.data["pets"] = {}
	for bi in list.size():
		if only >= 0 and bi != only:
			continue
		var d: Dictionary = list[bi]
		for v in variants:
			await _one(bi, d, str(v), mvp, secs)
	print("SETCMP done")
	get_tree().quit()



func _slots(d: Dictionary, v: String) -> Dictionary:
	var slots: = {}
	for k in GameData.EQUIP_SLOTS:
		var it = d.gear.get(k)
		slots[k] = (it as Dictionary).duplicate(true) if it is Dictionary and GameData.ITEMS.has(str(it.get("id", ""))) else null
	if v == "odin":
		return slots
	for k in slots:
		if slots[k] is Dictionary and str(slots[k].id) in ODIN:
			slots[k] = {"id": "", "cards": slots[k].get("cards", []), "slots": slots[k].get("slots", 0), "refine": 10}
	var accs: = ["acc1", "acc2"]
	for pid in (GameData.set_pieces(v) if v != "none" else []):
		var s: = str(GameData.ITEMS[pid].slot)
		if s == "acc":
			s = accs.pop_front()
		var was = slots.get(s)
		slots[s] = {"id": pid, "cards": was.get("cards", []) if was is Dictionary else [], 
			"slots": was.get("slots", 0) if was is Dictionary else 0, "refine": 10}
	for k in slots:
		if slots[k] is Dictionary and str(slots[k].id) == "":
			slots[k] = null
	return slots


func _one(bi: int, d: Dictionary, v: String, mvp: bool, secs: float) -> void :
	seed(7100 + bi)
	var cid: = str(d.class_id)
	var skills: = []
	for id in d.skills:
		if GameData.SKILLS.has(id):
			skills.append([id, int(d.skills[id])])
	Save.data.pacts[cid] = d.get("pacts", [])
	Save.data.rebirths[cid] = maxi(1, int(Save.data.rebirths.get(cid, 0)))
	if str(d.get("pet", "")) != "":
		Save.data.pets[str(d.pet)] = true
	Save.data["pet"] = str(d.get("pet", ""))
	var sid: = str(d.stage_id) if GameData.STAGES.has(str(d.stage_id)) else "payon"
	world.set_stage(sid)
	world.danger = int(d.danger)
	Engine.time_scale = 1.0
	world.start_run(cid)
	world.menus.auto_pick = true
	world.autopilot = true
	await get_tree().create_timer(0.5, true, false, true).timeout
	var snap: = {"stage": sid, "danger": int(d.danger), "class": cid, "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
		"skills": skills, "stats": d.stats, "base_stats": {}, "cards": (d.get("cards", []) as Array).filter( func(x): return GameData.CARDS.has(str(x))), 
		"job2": str(d.get("job", "")) != "", "job_path": _path(cid, str(d.get("job", ""))), "slots": _slots(d, v), "card_bag": [], 
		"ores": {"oridecon": 0, "elunium": 0}, "quiver": [], "arrow": "", "gods": [], "rerolls": 0, "banishes": 0, "banished": [], 
		"revives": 0, "karma": {}, "stats_v3": true}
	RunSave.apply_hero(world, snap, null, false)
	var p: Player = world.player
	for lid in (d.get("lvup", {}) as Dictionary):
		if p.skills.has(str(lid)):
			p.skills[str(lid)].level = int(p.skills[str(lid)].level) + int(d.lvup[lid])
	p.pacts = d.get("pacts", [])
	p.dishes = d.get("dishes", [])
	p.reborn = true
	p.equipment.reborn = true
	for g in d.get("gods", []):
		if GameData.ALTARS.has(str(g)):
			world.altars.take(str(g), true)
	world.run_zeny = int(d.get("zeny", 0))
	p.recompute()
	p.hp = p.max_hp
	world.time = 15.0 * 60.0
	world.reset_meter()
	var boss: Enemy = null
	if not mvp and not _horde:
		for i in CROWD:
			var a: = TAU * i / CROWD
			var e: = world.spawn_enemy(str(CROWD_MOBS[i % CROWD_MOBS.size()]), p.position + Vector3(cos(a), 0, sin(a)) * (4.0 + (i % 3) * 2.0), true, false)
			if e != null:
				e.max_hp = 1e+30
				e.hp = e.max_hp
	if mvp:
		for off in [Vector3(3, 0, 0), Vector3(-3, 0, 0), Vector3(0, 0, 3), Vector3.ZERO]:
			boss = world.spawn_enemy(str(GameData.STAGES[sid].mvp), p.position + off, true)
			if boss != null:
				break
		if boss != null:
			boss.max_hp = 1e+22
			boss.hp = boss.max_hp

	await _play(WARM, p)
	var t0: = _totals()
	var hp0: = boss.hp if boss != null and is_instance_valid(boss) else 0.0
	var c0: = world.clock
	var pms: Array = []
	while world.running and world.clock - c0 < secs:
		Engine.time_scale = 3.0
		world.menus.close()
		get_tree().paused = false
		await get_tree().process_frame
		p.hp = p.max_hp
		if OS.has_environment("SETCMP_TRACE") and int(world.clock * 2) != int((world.clock - get_process_delta_time()) * 2):
			print("TRACE t=%.1f ldps=%s total=%s legend=%s" % [world.clock - c0, String.num_scientific(p.legend_dps(world)), 
				String.num_scientific(float(world.meter_stats.total)), String.num_scientific(float(world.meter_stats.get("legend_%d" % p.slot, 0.0)))])
		pms.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	Engine.time_scale = 1.0
	var span: = maxf(0.01, world.clock - c0)
	var t1: = _totals()
	var all: = (float(t1.get("", 0.0)) - float(t0.get("", 0.0))) / span
	var own: = 0.0
	var rows: = []
	for t in Player.LEGEND_ROWS:
		var dd: = float(t1.get(t, 0.0)) - float(t0.get(t, 0.0))
		if dd > 0.0:
			own += dd
			rows.append("%s:%.1f%%" % [t, 100.0 * dd / maxf(1.0, all * span)])
	var on_boss: = (hp0 - boss.hp) / span if boss != null and is_instance_valid(boss) else 0.0
	var top: = []
	for r in world.meter_sorted().slice(0, 4):
		top.append("%s:%s" % [r.tag, String.num_scientific(float(r.dmg))])

	var oid: = p.oath_skill_id()
	if p.effects.has("oath_skill") and oid != "":
		var ot: = "proc:%s@hit" % Player.base_skill(oid)
		rows.append("oath=%s:%.1f%%" % [oid, 100.0 * (float(t1.get(ot, 0.0)) - float(t0.get(ot, 0.0))) / maxf(1.0, all * span)])
	rows.append("top=" + "|".join(top))
	pms.sort()
	var avg: = 0.0
	for x in pms:
		avg += float(x)
	avg /= maxf(1.0, pms.size())
	print("SETCMP %d %s %s %s dps=%s boss=%s legend=%.1f%% res=%d blows=%d taken=%s procs_hit=%d mobs=%d ms=%.2f p95=%.2f rows=%s" % [bi, str(d.get("job", "")), v, 
		"mvp" if mvp else ("horde" if _horde else "crowd"), String.num_scientific(all), String.num_scientific(on_boss), 100.0 * own / maxf(1.0, all * span), 
		p.res_stacks, p.run_blows, String.num_scientific(float(world.meter_stats.get("taken", 0.0))), p.procs_hit.size(), world.enemies.size(), avg, float(pms[int(pms.size() * 0.95)]) if not pms.is_empty() else 0.0, ",".join(rows)])
	world.abandon_run()
	get_tree().paused = false
	await get_tree().create_timer(0.4, true, false, true).timeout


func _play(s: float, p: Player) -> void :
	var c0: = world.clock
	while world.running and world.clock - c0 < s:
		Engine.time_scale = 3.0
		world.menus.close()
		get_tree().paused = false
		await get_tree().process_frame
		p.hp = p.max_hp



func _totals() -> Dictionary:
	var out: = {"": float(world.meter_stats.get("total", 0.0))}
	for t in world.meter:
		out[t] = float(world.meter[t].get("dmg", 0.0))
	return out


func _path(cid: String, job: String) -> int:
	var paths: = GameData.job_paths(cid)
	for i in paths.size():
		if str(paths[i].get("id", "")) == job or str((paths[i] as Dictionary).get("trans", {}).get("id", "")) == job:
			return i
	return 0
