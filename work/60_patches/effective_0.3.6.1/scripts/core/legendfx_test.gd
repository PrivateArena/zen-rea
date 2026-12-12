extends Node









const RUNS: = [
	["mage", {"einherjar_boots": "shoes", "valkyrie_ring": "acc1", "jarngreipr": "acc2", "aegis_helm": "head", "arcane_manteau": "garment"}, 
		["einherjar", "valk_spear", "mjolnir", "aegis"]], 
	["thief", {"valkyrja_greaves": "shoes"}, ["valk_gale"]], 



	["swordsman", {"flame_armor": "armor", "thor_helm": "head", "executioner_gloves": "acc1", "imperial_ring": "acc2", 
		"punishment_shoes": "shoes", "asprika": "garment"}, 
		["burn:flame_aura", "thor_chain", "thor_hammers", "thor_quake", "asprika_mark", "thor_echo"]], 
	["mage", {"morpheus_shawl": "garment", "morpheus_bracelet": "acc1"}, ["dream_burst", "nightmare"]], 



	["swordsman", {"bloody_knight_shield": "shield", "bloody_knight_armor": "armor", "resonance_helm": "head"}, 
		["blood_wave", "blood_sword"]], 
	["merchant", {"paracelsus_coat": "armor", "paracelsus_hat": "head", "homunculus_charm": "acc1", "embryo": "acc2"}, 
		["alch_flora", "alch_pop"]], 
	["mage", {"bradium_earring": "acc1", "bradium_helm": "head", "bradium_armor": "armor"}, ["bradium_burst"]], 
	["thief", {"vampire_hairband": "head", "vampire_fang": "acc1", "blood_boots": "shoes"}, ["vamp_bite", "vamp_bats"]], 
]

var world: World
var _dir: = ""


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--legendfx-test")
	_dir = str(args[at + 1]) if at + 1 < args.size() and not str(args[at + 1]).begins_with("--") else ""
	if _dir != "":
		DirAccess.make_dir_recursive_absolute(_dir)
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	var ok: = true

	var only: = int(args[args.find("--legendfx-only") + 1]) if args.has("--legendfx-only") else -1
	for i in RUNS.size():
		if only >= 0 and i != only:
			continue
		var r: Array = RUNS[i]
		ok = await _try(str(r[0]), r[1], r[2]) and ok
	print("LEGENDFX done ok=%s" % ok)
	get_tree().quit()


func _try(cls: String, pieces: Dictionary, tags: Array) -> bool:
	world.menus.auto_pick = true
	world.start_run(cls, true)
	world.autopilot = true
	await _wait(0.6)
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	var eq: Equipment = p.equipment
	for id in pieces:
		eq.bag.append(Equipment.make(str(id), 0))
		eq.equip_from_bag(eq.bag.size() - 1, str(pieces[id]))
	p.recompute()
	p.max_hp = 1000000000.0
	p.hp = 1000000000.0
	world.time = 420.0

	for k in ["mjolnir", "alch_flora", "vamp_bite"]:
		if p.effects.has(k):
			p._legend_cd[k] = 2.0
	var dropped: = false
	var t0: = Time.get_ticks_msec()
	var echoes: = 0
	var last_n: = 0
	var shot: = false
	var broke: = false
	var res_top: = 0
	while Time.get_ticks_msec() - t0 < 24000:
		p.hp = p.max_hp

		p.perfect_dodge = 0.5
		if pieces.has("thor_helm") and p._thor_kills < 90:
			p._thor_kills = 95
		if pieces.has("asprika") and not broke and Time.get_ticks_msec() - t0 > 10000:
			var near: = world.nearest_enemy(p.position, 12.0)
			if near != null:
				broke = true

				near.max_hp = 1000000000.0
				near.hp = near.max_hp
				p.on_break(world, near, 2.0)

		if pieces.has("paracelsus_coat") and not dropped and Time.get_ticks_msec() - t0 > 9000:
			for pl in world.summons._plants.duplicate():

				if pl.by == p and is_instance_valid(pl.v) and world.nearest_enemy(pl.v.position, 2.5) != null:
					dropped = true
					world.summons.drop(world, pl)

		if pieces.has("vampire_hairband"):
			var keep = world.damage_by
			world.damage_by = p
			for e in world.nearest_enemies(p.position, 6.0, 3):
				world.dots.bleed_on(world, e, 5.0, "basic", p)
			world.damage_by = keep
		if pieces.has("resonance_helm"):
			p._oath_card(world)
			res_top = maxi(res_top, p.res_stacks)
		if pieces.has("morpheus_bracelet"):
			var keep = world.damage_by
			world.damage_by = p
			for e in world.nearest_enemies(p.position, 8.0, 6):
				world.apply_status(e, "sleep", 2.0)
			world.damage_by = keep
		await _wait(0.05)
		if p._echo_n < last_n:
			echoes += 1
		last_n = p._echo_n
		if _dir != "" and not shot and Time.get_ticks_msec() - t0 > 15000:
			shot = true
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/legendfx_%s.png" % [_dir, cls])

			for fx in SHOTS:
				if p.effects.has(fx):
					_force(p, str(fx))
					await _wait(float(SHOTS[fx]))
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png("%s/legendfx_%s.png" % [_dir, fx])
	var good: = true
	var out: = []
	for t in tags:
		var d: = float((world.meter.get(t, {}) as Dictionary).get("dmg", 0.0))

		for dot in ["burn", "poison"]:
			d += float((world.meter.get("%s:%s" % [dot, t], {}) as Dictionary).get("dmg", 0.0))
		out.append("%s=%s" % [t, String.num_scientific(d)])
		good = good and d > 0.0
	if pieces.has("resonance_helm"):
		out.append("resonance_top=%d" % res_top)
		good = good and res_top >= 5
	if pieces.has("arcane_manteau"):
		out.append("echoes=%d" % echoes)
		good = good and echoes > 0
	var rows: = []
	for k in world.meter:
		if ["flame", "dream", "thor", "blood", "alch", "bradium", "vamp", "homun"].any( func(w): return str(k).contains(w)):
			rows.append(str(k))
	if not rows.is_empty():
		out.append("rows=%s" % [rows])
	var total: = float(world.meter_stats.get("total", 0.0))
	print("LEGENDFX %s %s total=%s dps=%s %s" % [cls, " ".join(out), String.num_scientific(total), 
		String.num_scientific(p.legend_dps(world)), "ok" if good else "WRONG"])
	world.running = false
	return good



const SHOTS: = {"blood_wave": 0.12, "blood_sword": 0.1, "alch_pop": 0.12, "alch_flora": 0.6, "homun_splash": 0.1, 
	"bradium_burst": 0.15, "vamp_bats": 0.1, "vamp_bite": 0.12, "blood_trail": 0.0}



func _force(p: Player, fx: String) -> void :
	p._legend_cd.erase(fx)
	match fx:
		"blood_wave":
			p._oath_hits = GameData.BLOOD_WAVE_HITS
			p._oath_hit(world)
		"blood_sword":
			p._oath_card(world)
		"alch_pop":
			p.alch_pop(world, p.position + Vector3(2, 0, 0))
		"alch_flora":
			p._alch_flora(world)
		"bradium_burst":
			p._bradium_burst(world)
		"vamp_bats":
			var e: = world.nearest_enemy(p.position, 8.0)
			if e != null:
				p.vamp_bats(world, e)
		"vamp_bite":
			p._vamp_bite(world)


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
