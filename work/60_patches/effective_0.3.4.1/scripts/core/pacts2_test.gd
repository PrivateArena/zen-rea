extends Node







var world: World


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--pacts2-test")
	var dir: = str(args[at + 1]) if at + 1 < args.size() else "user://pacts2"
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(1.0)
	GameData.set_meta("no_spawn", true)
	Save.data["max_danger"] = 30
	await _counter(dir)
	await _retaliation()
	await _yoke()
	await _venom()
	await _ashes()
	await _obsession()
	await _devotion_card(dir)
	await _sets(dir)
	await _ori()
	await _bone_festival()
	for core_off in [false, true]:
		await _temper(core_off)
	get_tree().quit()


func _begin(cid: String, pacts: Array) -> Player:
	Save.data.pacts[cid] = pacts
	world.start_run(cid)
	world.menus.close()
	get_tree().paused = false
	await _wait(0.6)
	var p: Player = world.player
	return p


func _end() -> void :
	world.abandon_run()
	get_tree().paused = false
	await _wait(0.3)


func _ring(p: Player, id: String, n: int, r: float) -> Array:
	var out: = []
	for i in n:
		var a: = TAU * i / n
		var e: = world.spawn_enemy(id, p.position + Vector3(cos(a), 0, sin(a)) * r, true, false)
		e.max_hp = 1000000000.0
		e.hp = e.max_hp
		e.speed = 0.0
		out.append(e)
	return out


func _hurt(list: Array) -> int:
	return list.filter( func(e): return is_instance_valid(e) and e.hp < e.max_hp).size()


func _counter(dir: String) -> void :
	for pacts in [[], ["counter"]]:
		var p: = await _begin("swordsman", pacts)
		var mobs: = _ring(p, "poring", 8, 2.2)

		await _wait(0.1)
		for e in mobs:
			e.hp = e.max_hp
		world.auto_counter(p, mobs[0])
		await _wait(0.05)
		if pacts.has("counter"):
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/counter_wave.png" % dir)
		var lost: = mobs.map( func(e): return roundi(e.max_hp - e.hp) if is_instance_valid(e) else -1)
		print("PACT2 counter pacts=%s hurt=%d/8 wave=%s lost=%s dist=%s" % [pacts, _hurt(mobs), p.effects.has("counter_wave"), lost, mobs.map( func(e): return snappedf(e.position.distance_to(p.position), 0.1))])
		await _end()


func _retaliation() -> void :
	for pacts in [[], ["retaliation"]]:
		var p: = await _begin("swordsman", pacts)
		var mob: Enemy = _ring(p, "poring", 1, 3.0)[0]
		p.procs_hit = [{"skill": "fire_bolt", "chance": 1.0, "level": 1}]
		p._invuln = 0.0
		p.perfect_dodge = 1.0
		p.take_damage(10.0, world, mob)
		var dodged: = p._proc_hit_cd.has("fire_bolt")
		print("PACT2 retaliation pacts=%s dodge_autocast=%s" % [pacts, dodged])
		await _end()


func _yoke() -> void :
	for pacts in [[], ["yoke"]]:
		var p: = await _begin("acolyte", pacts)
		var e: = world.spawn_enemy("mastering", p.position + Vector3(3, 0, 0), true, false)
		e.max_hp = 1000000000.0
		e.hp = e.max_hp
		e.speed = 0.0
		var before: = p.dmg_mult
		world.damage_by = p
		for k in 30:
			world.stagger.add(world, e, 99.0, "t%d" % k, true)
			if e.status == "stun":
				break
		await _wait(0.1)
		print("PACT2 yoke pacts=%s stunned=%s rally=%s dmg %.2f -> %.2f" % [pacts, e.status == "stun", p.powers.has("yoke_rally"), before, p.dmg_mult])
		await _end()


func _venom() -> void :
	for pacts in [[], ["venom"]]:
		var p: = await _begin("thief", pacts)
		var mobs: = _ring(p, "poring", 4, 2.0)
		var e: Enemy = mobs[0]
		world.damage_by = p
		world.damage_tag = "basic"
		world.apply_poison(e, 50.0, 6.0)
		e.max_hp = 100.0
		e.hp = 1.0
		world.damage_enemy(e, 1000000.0, Vector3.ZERO, "skill", "neutral", "bash")
		await _wait(0.3)
		var got: = mobs.slice(1).filter( func(o): return is_instance_valid(o) and o.poison_time > 0.0).size()
		print("PACT2 venom pacts=%s jumps=%d neighbours_poisoned=%d" % [pacts, int(p.effects.get("poison_jumps", 0.0)), got])
		await _end()


func _ashes() -> void :
	for pacts in [[], ["ashes"]]:
		var p: = await _begin("mage", pacts)
		var mobs: = _ring(p, "poring", 12, 4.0)
		world.damage_by = p
		for e in mobs:
			world.damage_tag = "cold_bolt"
			world.damage_enemy(e, 100.0, Vector3.ZERO, "skill", "water", "cold_bolt")
		var lit: = mobs.filter( func(o): return is_instance_valid(o) and o.burn_time > 0.0).size()
		print("PACT2 ashes pacts=%s skill_burn=%.2f burn_power=%.2f lit=%d/12" % [pacts, float(p.effects.get("skill_burn", 0.0)), float(p.effects.get("burn_power", 0.0)), lit])
		await _end()


func _obsession() -> void :
	for pacts in [[], ["obsession"]]:
		var p: = await _begin("mage", pacts)
		print("PACT2 obsession pacts=%s attack_skills=%d on=%s double=%.2f" % [pacts, p.attack_skill_count(), p.obsession_on(), p.double_cast_chance(p.skills.keys()[0])])
		await _end()


func _devotion_card(dir: String) -> void :
	var p: = await _begin("mage", ["devotion", "obsession"])
	print("PACT2 devotion slots=%d" % p.devotion_slots())
	p.add_xp(p.xp_need)
	await _wait(2.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/levelup_devotion.png" % dir)
	await _end()



func _wear(p: Player, pieces: Array) -> void :
	var accs: = ["acc1", "acc2"]
	for id in pieces:
		var slot: String = GameData.ITEMS[id].slot
		if slot == "acc":
			slot = accs.pop_front()
		p.equipment.slots[slot] = Equipment.make(id, 0)
	p.recompute()


func _sets(dir: String) -> void :

	for pieces in [[], ["ring_resonance", "bloody_knight_shield"], ["ring_resonance", "bloody_knight_shield", "bloody_knight_armor", "resonance_helm"]]:
		var p: = await _begin("swordsman", [])
		_wear(p, pieces)
		var mob: Enemy = _ring(p, "poring", 1, 3.0)[0]
		p.procs_hit = [{"skill": "fire_bolt", "chance": 1.0, "level": 1}]
		var k: = p.proc_kind_mult(true, "fire_bolt")
		p._invuln = 0.0
		p.perfect_dodge = 1.0
		p.take_damage(10.0, world, mob)
		print("SET2 oath pieces=%d hit_mult=%.2f dodge_autocast=%s twice=%s" % [pieces.size(), k, p._proc_hit_cd.has("fire_bolt"), p.effects.has("hit_proc_twice")])
		await _end()

	var pa: = await _begin("swordsman", [])
	_wear(pa, ["valkyrja_shield", "valkyrian_manteau"])
	var d0: = pa.dmg_mult
	for i in 5:
		pa.aegis_charge(world)
		await _wait(0.3)
	await _wait(0.1)
	print("SET2 aegis charges=%d fury=%s dmg %.2f -> %.2f" % [pa.aegis_charges, pa.powers.has("aegis_fury"), d0, pa.dmg_mult])
	await _end()

	for pieces in [["megingjard", "sleipnir"], ["megingjard", "sleipnir", "jarngreipr", "thor_helm"]]:
		var pg: = await _begin("swordsman", [])
		_wear(pg, pieces)
		var mobs: = _ring(pg, "poring", 10, 3.0)
		await _wait(0.2)
		world.meter_stats["total"] = 50000.0
		var g0: = pg.dmg_mult
		for i in 70:
			pg.gods_kill(world)
		await _wait(0.7)
		if pieces.size() == 4:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/gods_thunder.png" % dir)
		print("SET2 gods pieces=%d stacks=%d dmg %.2f -> %.2f thunder_hurt=%d/10" % [pieces.size(), pg.gods_stacks, g0, pg.dmg_mult, _hurt(mobs)])
		await _wait(6.5)
		print("SET2 gods after 6.5 s stacks=%d dmg %.2f" % [pg.gods_stacks, pg.dmg_mult])
		await _end()

	var pm: = await _begin("mage", [])
	_wear(pm, ["diabolus_boots", "diabolus_robe", "archmage_hat", "arcane_manteau"])
	print("SET2 arcane chain=%.2f" % float(pm.effects.get("chain_cast", 0.0)))
	_wear(pm, ["lord_kaho_horn", "morpheus_ring", "morpheus_shawl", "morpheus_bracelet"])
	print("SET2 morpheus vuln=%.2f dream=%.2f chance=%.2f" % [float(pm.effects.get("status_vuln", 0.0)), float(pm.effects.get("dream_vuln", 0.0)), float(pm.effects.get("status_chance", 0.0))])
	await _end()




func _ori() -> void :
	var p: = await _begin("merchant", [])
	p.skills["oridecon_research"] = {"level": 5, "cd": 0.0}
	p.recompute()
	var w = p.equipment.slots.get("weapon")
	w["refine"] = 27
	var snap: = RunSave.hero_snapshot(world)
	var js = JSON.parse_string(JSON.stringify(snap))
	var found: Array = []
	Save._clamp_walk(js, found)
	var saved: Dictionary = js.slots.weapon
	w["refine"] = 3
	RunSave.apply_hero(world, js, p, false)
	print("ORI cap=%d saved_refine=%d ori_x=%d flagged=%s back=%d" % [p.ore_refine_cap(), int(saved.refine), int(saved.get("ori_x", 0)), found, int(p.equipment.slots.weapon.refine)])
	await _end()




func _bone_festival() -> void :
	var p: = await _begin("swordsman", [])
	_wear(p, ["bone_helm"])
	var e: = world.spawn_enemy("item_emperium", p.position + Vector3(4, 0, 0), true, false, "emperium")
	e.set_meta("festival", true)
	e.is_boss = true
	e.speed = 0.0
	e.max_hp = 1000000000000.0
	e.hp = e.max_hp
	await _wait(0.2)
	var before: = world.summons.count_kind("skeleton_general", p)
	await _wait(2.5)
	print("BONE festival general before=%d after=%d u_bone=%s has_uniq=%s boss=%s prop='%s' dist=%.1f t=%s" % [before, world.summons.count_kind("skeleton_general", p), p.effects.has("u_bone"), p.has_uniq, Uniques._bone_boss(world, p), e.prop, e.position.distance_to(p.position), p.uniq.get("bone_gen_t")])
	await _end()





func _temper(core_off: bool) -> void :
	var p: = await _begin("merchant", [])
	if core_off:
		GameData.set_meta("core_off", true)
	else:
		GameData.remove_meta("core_off")
	world._core_on = world._core != null and not core_off
	p.equipment.slots["weapon"] = Equipment.make("tomahawk", 0)
	p.recompute()
	var frozen: = world.spawn_enemy("poring", p.position + Vector3(3, 0, 0), true)
	var fabre: = world.spawn_enemy("fabre", p.position + Vector3(-3, 0, 0), true)
	for e in [frozen, fabre]:
		e.max_hp = 1000000000000.0
		e.hp = e.max_hp
		e.speed = 0.0
	await _wait(0.2)
	var out: = []
	for tempered in [false, true]:
		if tempered:
			p.temper_el = "fire"
			p.add_power("temper_fire", 20.0)
		for e in [frozen, fabre]:
			e.hp = e.max_hp
			if e == frozen:
				e.set_status("freeze", 5.0)
			world.damage_by = p
			world.damage_tag = "basic"
			p.crit = 0.0
			world.damage_enemy(e, 100.0, Vector3.ZERO, "basic", p.basic_element())
			out.append(roundi(e.max_hp - e.hp))
	GameData.remove_meta("core_off")
	print("TEMPER core=%s untempered frozen=%d fabre=%d | tempered fire frozen=%d fabre=%d" % [world._core_on, out[0], out[1], out[2], out[3]])
	await _end()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
