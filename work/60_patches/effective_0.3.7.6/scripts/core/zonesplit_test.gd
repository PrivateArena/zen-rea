extends Node














var world: Node
var p: Node
var mobs: Array = []
var homes: Array = []


func run(w: Node, _args: Array) -> void :
	world = w
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("acolyte")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	p = world.player
	world.set_process(false)
	p.set_process(false)
	p.crit = 0.0
	var fails: = 0
	for kind in ["magnus_exorcismus_x", "sanctuary_x", "volcano_x", "quagmire_x", "acid_demonstration_x", "demonstration_x"]:
		var got: = {}
		for mode in ["off", "on"]:
			got[mode] = await _same(kind, mode)
		var r: float = float(got.on.taken) / maxf(1.0, float(got.off.taken))
		var hr: float = (float(got.on.heal) + 1.0) / (float(got.off.heal) + 1.0)
		var ok: bool = absf(r - 1.0) <= 0.05 and absf(hr - 1.0) <= 0.05
		if not ok:
			fails += 1
		print("ZONESPLIT same %s dmg_ratio=%.3f heal_ratio=%.3f %s" % [kind, r, hr, "ok" if ok else "FAIL"])


	for kind in ["magnus_exorcismus_x", "grand_cross_x", "sanctuary_x", "acid_demonstration_x", "fire_wall_x"]:
		var sk2: Dictionary = GameData.SKILLS[kind]
		var zd: = {"every": float(sk2.get("tick", 0.5)), "sk": sk2, "tag": kind}
		var b1: float = world._zone_beat(zd, 1)
		var b10: float = world._zone_beat(zd, 10)
		var want: float = zd.every if kind == "fire_wall_x" else GameData.ZONE_BEAT_MIN
		var fok: bool = is_equal_approx(b10, want) and is_equal_approx(b1, zd.every)
		if not fok:
			fails += 1
		print("ZONESPLIT floor %s tick=%.2f beat1=%.3f beat2=%.3f beat10=%.3f %s" % [kind, zd.every, b1, world._zone_beat(zd, 2), b10, "ok" if fok else "FAIL"])
	var kills: = {}
	for mode in ["off", "on"]:
		kills[mode] = await _kills(mode)
	print("ZONESPLIT kills off=%d on=%d x%.2f" % [kills.off, kills.on, float(kills.on) / maxf(1.0, float(kills.off))])
	if int(kills.on) <= int(kills.off):
		fails += 1
	var wh: = {}
	for mode in ["off", "on"]:
		wh[mode] = await _whirl(mode)
	var wr: float = float(wh.on.taken) / maxf(1.0, float(wh.off.taken))
	var wok: bool = absf(wr - 1.0) <= 0.05
	if not wok:
		fails += 1
	print("ZONESPLIT whirl dmg_ratio=%.3f hits off=%d on=%d update off=%.0f us on=%.0f us %s" % [wr, wh.off.hits, wh.on.hits, 
		wh.off.us, wh.on.us, "ok" if wok else "FAIL"])
	print("ZONESPLIT done fails=%d" % fails)
	GameData.remove_meta("zone_split_off")
	GameData.remove_meta("whirl_merge_off")
	get_tree().quit()


func _clear() -> void :
	world._zones.clear()
	world._fields.clear()
	world._sched.clear()
	world._zone_looks.clear()
	for k in world._whirls.keys():
		world._whirl_drop(k)
	for e in world.enemies.duplicate():
		world.banish_enemy(e)
	mobs.clear()
	homes.clear()


func _crowd(rng: RandomNumberGenerator, n: int, hp: float, spread: float) -> void :
	var c: Vector3 = p.position
	for i in n:
		_one(rng, c, hp, spread)
	world._rebuild_grid()


func _one(rng: RandomNumberGenerator, c: Vector3, hp: float, spread: float) -> void :
	var at: = c + Vector3(rng.randfn(0.0, spread), 0, rng.randfn(0.0, spread))
	var e = world.spawn_enemy("poring", at, true)
	e.position = at
	e.max_hp = hp
	e.hp = hp
	e.set_process(false)
	mobs.append(e)
	homes.append(at)


func _hold() -> void :
	for i in mobs.size():
		var e = mobs[i]
		if is_instance_valid(e):
			e.position = homes[i]
			e.knock = Vector3.ZERO


func _mode(mode: String) -> void :
	if mode == "off":
		GameData.set_meta("zone_split_off", true)
		GameData.set_meta("whirl_merge_off", true)
	else:
		GameData.remove_meta("zone_split_off")
		GameData.remove_meta("whirl_merge_off")


func _same(kind: String, mode: String) -> Dictionary:
	_mode(mode)
	_clear()
	await get_tree().process_frame
	p.max_hp = 1000000000000.0
	p.hp = 1.0
	var rng: = RandomNumberGenerator.new()
	rng.seed = 77
	_crowd(rng, 48, 1000000000000.0, 1.6)
	world.meter_clear()
	seed(4242)
	var sk: Dictionary = GameData.SKILLS[kind]
	var c: Vector3 = p.position
	var us: = 0
	for step in 600:
		world.time += 1.0 / 30.0
		world.clock += 1.0 / 30.0

		if step < 360 and step % 6 == 0:
			world.damage_by = p
			world.damage_tag = kind
			var zs: = sk
			if sk.has("acid"):
				zs = sk.duplicate()
				zs["acid_now"] = float(sk.acid)
			world.ground_zone(c, zs, float(sk.area), 100.0, 10.0 if kind.begins_with("sanct") else 0.0, float(sk.get("duration", 4.0)))
		_hold()
		var t0: = Time.get_ticks_usec()
		world._update_zones(1.0 / 30.0)
		world._run_sched(1.0 / 30.0)
		_fold()
		us += Time.get_ticks_usec() - t0
		if step % 30 == 0:
			await get_tree().process_frame
	world._fold_flush(true)
	var out: = {"dmg": 0.0, "hits": 0, "heal": p.hp - 1.0, "us": us / 600.0, "acid": 0.0, "doses": 0}
	for r in world.meter_sorted():
		out.dmg += float(r.dmg)
		out.hits += int(r.hits)
	out["taken"] = 0.0
	for e in mobs:
		if is_instance_valid(e):
			out.acid += e.acid_frail
			out.doses += e.poison_stacks
			out.taken += e.max_hp - e.hp
	print("ZONESPLIT row %s %s taken=%s dmg=%s hits=%d healed=%s acid=%.3f doses=%d update=%.0f us" % [kind, mode, String.num(out.taken, 0), String.num(out.dmg, 0), out.hits, 
		String.num(out.heal, 0), out.acid, out.doses, out.us])
	return out


func _kills(mode: String) -> int:
	_mode(mode)
	_clear()
	await get_tree().process_frame
	var rng: = RandomNumberGenerator.new()
	rng.seed = 91
	var sk: Dictionary = GameData.SKILLS.magnus_exorcismus_x
	var c: Vector3 = p.position

	_crowd(rng, 20, 9.999999999999999e+29, 1.2)
	for i in 6:
		world.damage_by = p
		world.damage_tag = "magnus_exorcismus_x"
		world.ground_zone(c, sk, float(sk.area), 100.0, 0.0, 20.0)
		for s in 3:
			world.time += 1.0 / 30.0
			world.clock += 1.0 / 30.0
			world._update_zones(1.0 / 30.0)
	_clear_mobs_only()



	_crowd(rng, 20, 120.0, 0.15)
	var kills: = 0
	for step in 360:
		world.time += 1.0 / 30.0
		world.clock += 1.0 / 30.0
		_hold()
		world._update_zones(1.0 / 30.0)
		world._run_sched(1.0 / 30.0)
		_fold()
		for i in range(mobs.size() - 1, -1, -1):
			var e = mobs[i]
			if not is_instance_valid(e) or e.dead or e.hp <= 0.0:
				kills += 1
				if is_instance_valid(e):
					world.banish_enemy(e)
				mobs.remove_at(i)
				homes.remove_at(i)
				_one(rng, c, 120.0, 0.15)
		world._rebuild_grid()
		if step % 30 == 0:
			await get_tree().process_frame
	print("ZONESPLIT row kills %s %d (zones %d, layers %d)" % [mode, kills, world._zones.size(), 
		(world._zones[0].layers as Array).size() if not world._zones.is_empty() else 0])
	return kills



func _fold() -> void :
	if world._core != null and world._core_fold:
		world._core.fold_tick(world.clock)
	if world.clock >= world._fold_at:
		world._fold_flush(false)


func _clear_mobs_only() -> void :
	for e in world.enemies.duplicate():
		world.banish_enemy(e)
	mobs.clear()
	homes.clear()


func _whirl(mode: String) -> Dictionary:
	_mode(mode)
	_clear()
	await get_tree().process_frame
	var rng: = RandomNumberGenerator.new()
	rng.seed = 55
	_crowd(rng, 48, 1000000000000.0, 1.6)
	world.meter_clear()
	seed(99)
	var sk: Dictionary = GameData.SKILLS.axe_tornado_x
	var us: = 0
	for step in 300:
		world.time += 1.0 / 30.0
		world.clock += 1.0 / 30.0
		if step < 180 and step % 12 == 0:
			world.damage_by = p
			world.damage_tag = "axe_tornado_x"
			world.axe_tornado(p, 3.0, 100.0, 2, sk, 0.0)
		_hold()
		var t0: = Time.get_ticks_usec()
		world._update_zones(1.0 / 30.0)
		world._update_whirls(1.0 / 30.0)
		world._run_sched(1.0 / 30.0)
		_fold()
		us += Time.get_ticks_usec() - t0
		if step % 30 == 0:
			await get_tree().process_frame
	world._fold_flush(true)
	var out: = {"dmg": 0.0, "hits": 0, "us": us / 300.0, "taken": 0.0}
	for r in world.meter_sorted():
		out.dmg += float(r.dmg)
		out.hits += int(r.hits)
		print("ZONESPLIT meter %s %s %s %d" % [mode, r.get("tag", r.get("name", "?")), String.num(float(r.dmg), 0), int(r.hits)])
	for e in mobs:
		if is_instance_valid(e):
			out.taken += e.max_hp - e.hp
	print("ZONESPLIT row whirl %s taken=%s dmg=%s hits=%d update=%.0f us" % [mode, String.num(out.taken, 0), String.num(out.dmg, 0), out.hits, out.us])
	return out
