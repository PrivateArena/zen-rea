extends Node









var world: World


func run(w: World, args: Array) -> void :
	world = w
	var dir: = str(args[args.find("--tipfix-test") + 1]) if args.find("--tipfix-test") + 1 < args.size() else "user://"
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	Save.set_setting("onboarded", true)
	var ok: = true

	for cid in ["swordsman", "thief", "archer"]:
		RoCharSelect.last_id = cid
		var styles: Array = world.menus.call("_style_lines", "knife")
		print("TIPFIX knife styles out of run (hub %s): %s" % [world.menus.call("_hub_class"), str(styles.map( func(l): return str(l[0])))])
		if cid == "thief" and not (str(styles[0][0]).begins_with("» ") and str(styles[1][0]).begins_with("» ")):
			ok = false
			print("TIPFIX FAIL thief marks")
	world.training = true
	world.danger = 1
	world.set_stage(GameData.TRAINING_STAGE)
	world.start_run("mage", true)
	await wait.call(0.8)
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	for id in ["fire_bolt", "storm_gust", "frost_diver", "magnum_break", "axe_tornado", "warmth_sun", "esma", "ruwach"]:
		if GameData.SKILLS.has(id) and not p.skills.has(id):
			p.add_skill(id)
	p.extra_count = 2
	p.level = 120
	p.dmg_mult = 1000000000.0
	var chips_of: = func(id: String) -> Array:
		var h: Dictionary = world.hud.call("_skill_hover", id)
		return (h.chips as Array).map( func(c): return str(c[0]))
	for id in ["fire_bolt", "storm_gust", "frost_diver", "magnum_break", "axe_tornado", "warmth_sun", "esma"]:
		if not GameData.SKILLS.has(id):
			print("TIPFIX skip %s (no such skill)" % id)
			continue
		var h: Dictionary = world.hud.call("_skill_hover", id)
		print("TIPFIX %s chips=%s lines=%s" % [id, str((h.chips as Array).map( func(c): return str(c[0]))), str(h.lines)])
	var fb: Array = chips_of.call("fire_bolt")
	if not fb.has(tr("Proyectil")) or not fb.has(tr("Cantidad")):
		ok = false
		print("TIPFIX FAIL fire_bolt chips")
	var fb_lines: Array = (world.hud.call("_skill_hover", "fire_bolt").lines as Array)
	var count_line = fb_lines.filter( func(l): return str(l[0]) == tr("Cantidad"))
	var dmg_line = fb_lines.filter( func(l): return str(l[0]) == tr("Daño"))
	if count_line.is_empty() or not str(count_line[0][1]).ends_with(" +2"):
		ok = false
		print("TIPFIX FAIL count line %s" % str(count_line))
	if dmg_line.is_empty() or str(dmg_line[0][1]).length() > 8:
		ok = false
		print("TIPFIX FAIL short damage %s" % str(dmg_line))
	if GameData.SKILLS.has("frost_diver") and not chips_of.call("frost_diver").has(tr("Control")):
		ok = false
		print("TIPFIX FAIL frost_diver control")
	if GameData.SKILLS.has("axe_tornado") and not chips_of.call("axe_tornado").has(tr("Área")):
		ok = false
		print("TIPFIX FAIL axe_tornado area")

	var before: Array = chips_of.call("storm_gust")
	p.effects["storm_eye"] = 0.5
	var after: Array = chips_of.call("storm_gust")
	print("TIPFIX storm_gust before=%s after=%s" % [str(before), str(after)])
	if before.has(tr("Aura")) or not after.has(tr("Aura")) or after.has(tr("Área")):
		ok = false
		print("TIPFIX FAIL storm eye aura")


	if not chips_of.call("ruwach").has(tr("Aura")):
		ok = false
		print("TIPFIX FAIL ruwach chip")
	p.effects.erase("storm_eye")
	var orbit_of: = func() -> Dictionary:
		for it in world._orbits:
			if it.get("by") == p and str(it.sk.get("name", "")) == "Ruwach":
				return it
		return {}
	Skills.cast(world, p, "ruwach", 5)
	var o1: Dictionary = orbit_of.call()
	var r1: = float(o1.get("r", 0.0))
	var d1: = float(o1.get("dmg", 0.0))
	p.effects.merge(GameData.PACTS.halo.effects, true)
	Skills.cast(world, p, "ruwach", 5)
	var o2: Dictionary = orbit_of.call()
	print("TIPFIX ruwach r %.2f -> %.2f  dmg %.0f -> %.0f  (x%.2f, x%.2f)" % [r1, float(o2.get("r", 0.0)), d1, float(o2.get("dmg", 0.0)), 
		float(o2.get("r", 0.0)) / maxf(r1, 0.001), float(o2.get("dmg", 0.0)) / maxf(d1, 0.001)])
	if r1 <= 0.0 or absf(float(o2.get("r", 0.0)) / r1 - 1.5) > 0.01 or absf(float(o2.get("dmg", 0.0)) / d1 - 1.3 * 1.6) > 0.01:
		ok = false
		print("TIPFIX FAIL ruwach halo")

	world.hud.call("_show_skill_hover", "fire_bolt") if world.hud.has_method("_show_skill_hover") else null
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/tip_run.png" % dir)
	print("TIPFIX done ok=%s" % str(ok))
	get_tree().quit()
