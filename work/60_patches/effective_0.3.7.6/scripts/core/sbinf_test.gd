extends Node









var world: World
var crit: = false


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--sbinf-test")
	var secs: = float(args[at + 1]) if at + 1 < args.size() and str(args[at + 1]).is_valid_float() else 25.0


	crit = "--sbinf-crit" in args
	await _wait(1.0)
	GameData.set_meta("no_spawn", true)
	Save.data.settings["onboarded"] = true
	world.menus.auto_pick = true
	for ver in ["v1", "v2"]:
		for stats in (["str"] if crit else ["str", "agi"]):
			for gear in ["infiltrator", "plain"]:
				if ver == "v1":
					GameData.set_meta("sbv1", true)
				elif GameData.has_meta("sbv1"):
					GameData.remove_meta("sbv1")
				var r: = await _one(stats, gear, secs)
				print("SBINF %s %s %s %s" % [ver, stats, gear, str(r)])
	if GameData.has_meta("sbv1"):
		GameData.remove_meta("sbv1")
	get_tree().quit()


func _one(stats: String, gear: String, secs: float) -> Dictionary:
	world.start_run("thief")
	world.menus.close()
	get_tree().paused = false
	await get_tree().process_frame
	var p: Player = world.player
	p.reborn = true
	p.level = 120
	p.job_change(0)
	world.menus.close()
	get_tree().paused = false
	for id in ["sonic_blow", "enchant_poison", "envenom", "katar_mastery"]:
		for k in 10:
			p.add_skill(id)

	for id in ["sonic_blow", "envenom"]:
		if GameData.EVOLUTIONS.has(id) and p.skills.has(id) and not p.skills.has(id + "_x"):
			p.skills.erase(id)
			p.add_skill(id + "_x")
	for id in p.skills.keys():
		if not str(id) in ["sonic_blow_x", "sonic_blow", "enchant_poison", "envenom", "envenom_x", "katar_mastery"]:
			p.skills.erase(id)
	if gear == "infiltrator":
		p.equipment.slots["weapon"] = Equipment.make("infiltrator", 0)
	else:
		p.equipment.slots["weapon"] = Equipment.make("jamadhar", 0)
	var st: = {"str": 120, "agi": 60} if stats == "str" else {"str": 50, "agi": 140}
	for k in st:
		p.stats[k] = st[k]
	p.recompute()
	p.max_hp = 1000000000000.0
	p.hp = p.max_hp
	var boss: = world.spawn_enemy("orc_skeleton", p.position + Vector3(2.5, 0, 0), true)
	if boss != null:
		boss.is_boss = true
		boss.max_hp = 1e+15
		boss.hp = boss.max_hp
		boss.speed = 0.0
		boss.damage = 0.0
	for i in 12:
		var a: = TAU * i / 12.0
		var e: = world.spawn_enemy("orc_skeleton", p.position + Vector3(cos(a), 0, sin(a)) * (2.5 + (i % 2)), true)
		if e != null:
			e.max_hp = 100000000000000.0
			e.hp = e.max_hp
			e.speed = 0.0
			e.damage = 0.0
	var t0: = world.clock
	var bursts: = 0
	var had: = false
	while world.clock - t0 < secs:
		await get_tree().process_frame
		if not is_instance_valid(p):
			break
		p.hp = p.max_hp
		if crit:
			p.crit = 1.0
			p.crit_dmg = 7.7
		for id in p.skills.keys():
			if not str(id) in ["sonic_blow_x", "sonic_blow", "enchant_poison", "envenom", "envenom_x", "katar_mastery"]:
				p.skills.erase(id)
		var on: = p.uniq.has("sb_ring")
		if had and not on and int(p.uniq.get("sb_cuts", 0)) == 0:
			bursts += 1
		had = on
	var out: = {"job": str(p.job2.get("id", "")), "skills": p.skills.keys()}
	var total: = 0.0
	for r in world.meter_sorted():
		total += float(r.dmg)
		var tag: = str(r.tag)
		if tag.contains("sonic") or tag == "u_sonic" or tag.contains("envenom") or tag == "poison":
			out[tag] = String.num_scientific(snappedf(float(r.dmg), 1.0))
	out["total"] = String.num_scientific(snappedf(total, 1.0))
	out["bursts~"] = bursts
	out["sb_mult"] = snappedf(p.skill_mult_for("sonic_blow_x" if p.skills.has("sonic_blow_x") else "sonic_blow"), 0.01)
	return out


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
