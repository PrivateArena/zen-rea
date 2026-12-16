extends Node








var world: World


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--plagrw-test")
	var dir: = str(args[at + 1]) if at + 1 < args.size() else "user://plagrw_test"
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	GameData.set_meta("tour_god", true)
	for id in ["fire_bolt", "auto_guard", "heal", "blessing", "cross_slash", "meltdown"]:
		Save.add_plagiarism(id)
	Save.set_plagiarism_pick("fire_bolt")
	Save.set_plagiarism_pick("blessing")
	world.menus.auto_pick = true
	world.start_run("thief")
	await _wait(1.0)
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	var ok: = true
	print("PRW copied=%s" % [p._copied()])
	for id in ["fire_bolt", "blessing"]:
		if not p.skills.has(id):
			p.add_skill(id)
	p.recompute()
	print("PRW plag_rw=%s" % [p.plag_rw.keys()])
	ok = ok and p.plag_rw.has("fire_bolt") and p.plag_rw.has("blessing") and not p.plag_rw.has("meltdown")
	var c0: = GameData.skill_value("fire_bolt", "count", 1)
	var c1: = p.sv("fire_bolt", "count", 1)
	var cd0: = GameData.skill_value("fire_bolt", "cooldown", 1)
	var cd1: = p.sv("fire_bolt", "cooldown", 1)
	print("PRW fire_bolt count %.1f -> %.1f  cooldown %.2f -> %.2f" % [c0, c1, cd0, cd1])
	ok = ok and is_equal_approx(c1, c0 + 3.0) and is_equal_approx(cd1, cd0 * 0.8)
	print("PRW blessing dmg own=%.3f copy=%.3f" % [GameData.skill_value("blessing", "dmg", 1), p.sv("blessing", "dmg", 1)])

	var hov: Dictionary = world.hud._skill_hover("fire_bolt")
	var foot: = []
	for f in hov.get("foot", []):
		foot.append(str(f[0]))
	print("PRW hover foot=%s" % [foot])
	ok = ok and foot.any( func(t): return str(t).begins_with("Copia:"))
	var desc: String = world.menus._skill_desc("blessing")
	print("PRW blessing desc=%s" % desc.replace("\n", " | "))
	ok = ok and desc.contains("Copia:")

	await _wait(3.0)
	for i in 3:
		Skills.cast(world, p, "fire_bolt", int(p.skills.fire_bolt.level))
		await _wait(0.9)
	get_viewport().get_texture().get_image().save_png("%s/fire_bolt.png" % dir)

	Save.set_plagiarism_pick("cross_slash")
	Save.set_plagiarism_pick("auto_guard")
	world.start_run("thief")
	await _wait(1.0)
	world.menus.close()
	get_tree().paused = false
	p = world.player
	for id in ["cross_slash", "auto_guard"]:
		if not p.skills.has(id):
			p.add_skill(id)
	p.recompute()
	print("PRW run2 plag_rw=%s shield=%s block=%.3f effect_block=%.3f own_block=%.3f" % [p.plag_rw.keys(), p.equipment.slots.get("shield") if p.equipment != null else null, 
		p.block_chance(), float(p.effects.get("block", 0.0)), GameData.skill_value("auto_guard", "block", int(p.skills.auto_guard.level))])
	ok = ok and p.block_chance() > 0.0
	await _wait(3.0)
	Skills.cast(world, p, "cross_slash", int(p.skills.cross_slash.level))
	await _wait(0.35)
	get_viewport().get_texture().get_image().save_png("%s/cross_slash.png" % dir)
	await _wait(1.0)

	world.start_run("mage")
	await _wait(1.0)
	world.menus.close()
	get_tree().paused = false
	var m: Player = world.player
	print("PRW mage plag_rw=%s fire_bolt count=%.1f" % [m.plag_rw.keys(), m.sv("fire_bolt", "count", 1)])
	ok = ok and not m.plag_rw.has("fire_bolt") and is_equal_approx(m.sv("fire_bolt", "count", 1), c0)
	print("PRW done ok=%s" % ok)
	get_tree().quit()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
