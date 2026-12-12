extends Node








const PIECES: = ["tyr_gauntlet", "tyr_mail", "tyr_greaves", "tyr_cloak"]
const SLOTS: = {"tyr_gauntlet": "acc1", "tyr_mail": "armor", "tyr_greaves": "shoes", "tyr_cloak": "garment"}

var world: World
var _dir: = ""


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--tyrset-test")
	_dir = str(args[at + 1]) if at + 1 < args.size() and not str(args[at + 1]).begins_with("--") else ""
	if _dir != "":
		DirAccess.make_dir_recursive_absolute(_dir)
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	var ok: = true
	for cls in ["swordsman", "archer"]:
		for n in [0, 2, 4]:
			ok = await _try(cls, n) and ok
	print("TYRSET done ok=%s" % ok)
	get_tree().quit()


func _try(cls: String, n: int) -> bool:
	world.menus.auto_pick = true
	world.start_run(cls, true)
	world.autopilot = true
	await _wait(0.6)
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	var eq: Equipment = p.equipment
	for i in n:
		var id: String = PIECES[i]
		eq.bag.append(Equipment.make(id, 0))
		eq.equip_from_bag(eq.bag.size() - 1, str(SLOTS[id]))
	p.recompute()
	p.max_hp = 1000000000.0
	p.hp = 1000000000.0
	var sets: Array = eq.active_sets([])
	var eff: = {}
	for k in ["tyr_x", "tyr_spear", "tyr_fan", "cleave_extra", "bounce"]:
		if p.effects.has(k):
			eff[k] = p.effects[k]
	var want_x: float = [0.0, 0.15 + 0.25 + 0.5, 0.15 + 0.25 + 0.5 + 0.3 + 0.6][[0, 2, 4].find(n)]
	var good: = absf(float(eff.get("tyr_x", 0.0)) - want_x) < 0.001
	if n >= 2:
		good = good and sets.has("tyr_edge") and float(eff.get("tyr_spear", 0.0)) >= 2.0
	if n == 4:
		good = good and sets.has("tyr_edge@4") and eff.has("tyr_fan")

	world.time = 420.0
	var t0: = Time.get_ticks_msec()
	var shot: = false
	while Time.get_ticks_msec() - t0 < 14000:
		p.hp = p.max_hp
		await _wait(0.5)
		if _dir != "" and n == 4 and not shot and world.meter.has("tyr_spear") and Time.get_ticks_msec() - t0 > 6000:
			shot = true
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/tyr_%s.png" % [_dir, cls])
	var spear: = float((world.meter.get("tyr_spear", {}) as Dictionary).get("dmg", 0.0))
	var basic: = float((world.meter.get("basic", {}) as Dictionary).get("dmg", 0.0))
	if n >= 2:
		good = good and spear > 0.0
	else:
		good = good and spear == 0.0
	print("TYRSET %s pieces=%d sets=%s eff=%s basic=%s spear=%s (%.0f%% of basic) %s" % [cls, n, sets, eff, 
		String.num_scientific(basic), String.num_scientific(spear), 100.0 * spear / maxf(1.0, basic), "ok" if good else "WRONG"])
	world.running = false
	return good


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
