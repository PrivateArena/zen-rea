extends Node














const LEVEL: = 500
const BUILDS: = {
	"wolf_basic_bleed": {
		"stats": {"str": 250, "agi": 300, "dex": 150, "luk": 50, "vit": 50, "int": 50}, 
		"skills": {"werewolf": 150, "beasty_nose": 150, "blood_howling": 200, "iron_howling": 150, "wolf_instinct": 50, "earth_bud": 1, 
			"nomercy_claw_x": 5, "cruel_bite_x": 5, "double_slash_x": 5, "claw_wave_x": 5, "ice_totem": 5, "earth_flower": 5}}, 
	"raptor_basic": {
		"stats": {"str": 250, "agi": 300, "dex": 150, "luk": 50, "vit": 50, "int": 50}, 
		"skills": {"wereraptor": 150, "sharp_eyes": 200, "preening": 150, "wind_veil": 150, "raptorial_instinct": 50, "earth_bud": 1, 
			"shooting_feather_x": 5, "typhoon_wing_x": 5, "flicking_tornado_x": 5, "sharpen_hail_x": 5, "ice_totem": 5, "earth_flower": 5}}, 
	"wolf_skills": {
		"stats": {"str": 350, "dex": 300, "agi": 100, "vit": 50, "luk": 50, "int": 0}, 
		"skills": {"werewolf": 100, "wolf_instinct": 150, "beasty_nose": 100, "blood_howling": 5, "iron_howling": 5, "earth_bud": 1, 
			"nomercy_claw_x": 100, "cruel_bite_x": 100, "double_slash_x": 100, "claw_wave_x": 100, "ice_totem": 5, "earth_flower": 5}}, 
	"raptor_skills": {
		"stats": {"str": 350, "dex": 300, "agi": 100, "vit": 50, "luk": 50, "int": 0}, 
		"skills": {"wereraptor": 100, "raptorial_instinct": 150, "sharp_eyes": 100, "preening": 5, "wind_veil": 5, "earth_bud": 1, 
			"shooting_feather_x": 100, "typhoon_wing_x": 100, "flicking_tornado_x": 100, "sharpen_hail_x": 100, "ice_totem": 5, "earth_flower": 5}}, 
	"human_magic": {
		"stats": {"int": 350, "dex": 300, "agi": 100, "vit": 50, "luk": 50, "str": 0}, 
		"skills": {"nature_logic": 150, "truth_of_wind": 100, "truth_of_earth": 100, "truth_of_ice": 50, "earth_bud": 60, "beasty_nose": 0, 
			"thundering_call_x": 80, "earth_stamp_x": 80, "cutting_wind_x": 70, "ice_totem_x": 70, "earth_flower_x": 70, "wind_bomb_x": 70}}, 
}

var world: World
var weapon: = "axe"
var horde_hp: = 0.0


func run(p_world: World, args: Array) -> void :
	world = p_world
	var opt: = func(k: String, dflt: float) -> float: return float(args[args.find(k) + 1]) if args.has(k) else dflt
	var secs: float = opt.call("secs", 30.0)
	var seeds: = int(opt.call("seeds", 2.0))
	var only: = str(args[args.find("only") + 1]) if args.has("only") else ""



	weapon = str(args[args.find("weapon") + 1]) if args.has("weapon") else "axe"
	horde_hp = opt.call("hp", 0.0)
	var modes: Array = [str(args[args.find("mode") + 1])] if args.has("mode") else ["mvp", "horde"]
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("tour_god", true)
	GameData.set_meta("silent", true)
	GameData.set_meta("morroc_at", 1000000000.0)
	GameData.set_meta("mvp_at", 1000000000.0)
	GameData.set_meta("no_spawn", true)
	Save.data.settings["damage_numbers"] = false
	Save.data["max_danger"] = GameData.DANGER_MAX
	Save.data.unlocked["druid"] = true
	for name in BUILDS:
		if only != "" and not str(name).contains(only):
			continue
		for mode in modes:
			for sd in seeds:
				seed(7100 + sd)
				await _one(str(name), BUILDS[name], mode, secs)
	get_tree().quit()


func _one(name: String, b: Dictionary, mode: String, secs: float) -> void :
	var skills: = []
	for id in b.skills:
		if GameData.SKILLS.has(id) and int(b.skills[id]) > 0:
			skills.append([id, int(b.skills[id])])
		elif not GameData.SKILLS.has(id):
			print("DRUIDBUILD unknown skill ", id)
	var slots: = {}
	for k in GameData.EQUIP_SLOTS:
		slots[k] = null
	slots["weapon"] = Equipment.make(weapon, 0)
	world.set_stage("payon")
	world.danger = 30
	Engine.time_scale = 1.0
	world.start_run("druid")
	world.menus.auto_pick = true
	world.autopilot = true
	await get_tree().create_timer(0.5, true, false, true).timeout
	var snap: = {"stage": "payon", "danger": 30, "class": "druid", "level": LEVEL, "xp": 0.0, "xp_need": 1000000000, 
		"skills": skills, "stats": b.stats, "base_stats": {}, "cards": [], "job2": true, "job_path": 0, "slots": slots, 
		"card_bag": [], "ores": {"oridecon": 0, "elunium": 0}, "quiver": [], "arrow": "", "gods": [], "rerolls": 0, 
		"banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
	RunSave.apply_hero(world, snap, null, false)
	var p: Player = world.player
	p.reborn = false
	p.recompute()
	p.hp = p.max_hp
	world.time = 15.0 * 60.0
	var foes: Array = []
	if mode == "mvp":
		for off in [Vector3(3, 0, 0), Vector3(-3, 0, 0), Vector3(0, 0, 3), Vector3.ZERO]:
			var boss: = world.spawn_enemy(str(GameData.STAGES["payon"].mvp), p.position + off, true)
			if boss != null:
				foes.append(boss)
				break
	else:
		for i in 24:
			var a: = TAU * i / 24.0
			var e: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(4.0, 9.0), true)
			if e != null:
				foes.append(e)
	for e in foes:
		e.max_hp = horde_hp if mode == "horde" and horde_hp > 0.0 else 1e+22
		e.hp = e.max_hp
		e.element_override = "neutral"
	var kills: = 0
	if foes.is_empty():
		print("DRUIDBUILD %s %s no foes" % [name, mode])
		world.abandon_run()
		return

	var c0: = world.clock
	while world.running and world.clock - c0 < 5.0:
		Engine.time_scale = 3.0
		world.menus.close()
		get_tree().paused = false
		await get_tree().process_frame
		p.hp = p.max_hp
	world.meter.clear()
	c0 = world.clock
	while world.running and world.clock - c0 < secs:
		Engine.time_scale = 3.0
		world.menus.close()
		get_tree().paused = false
		await get_tree().process_frame
		p.hp = p.max_hp
		if mode == "horde" and horde_hp > 0.0:
			for i in foes.size():
				var e = foes[i]
				if is_instance_valid(e) and not e.dead:
					continue
				kills += 1
				var a: = randf() * TAU
				var n: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(6.0, 10.0), true)
				if n != null:
					n.max_hp = horde_hp
					n.hp = horde_hp
					n.element_override = "neutral"
					foes[i] = n
	Engine.time_scale = 1.0
	var span: = maxf(0.01, world.clock - c0)
	var total: = 0.0
	for r in world.meter_sorted():
		total += float(r.dmg)
	var top: = []
	for r in world.meter_sorted().slice(0, 9):
		top.append("%s:%.0f%%" % [r.tag, 100.0 * float(r.dmg) / maxf(1.0, total)])
	print("DRUIDBUILD %s %s %s kills=%d dps=%s aspd=%.1f basic=%s hp=%.0f job=%s skills=%d/%d passives=%d/%d top=%s" % [name, mode, weapon, kills, String.num_scientific(total / span), p.aspd(), 
		String.num_scientific(p.basic_atk()), p.max_hp, p.job2.get("id", ""), p.count_skills(false), p.max_skills(), p.count_skills(true), p.max_passives(), ",".join(top)])
	world.abandon_run()
	get_tree().paused = false
	await get_tree().create_timer(0.4, true, false, true).timeout
