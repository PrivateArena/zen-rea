extends Node






var world: World


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--oboro-test")
	var dir: = str(args[at + 1]) if at + 1 < args.size() else "user://oboro"
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(1.0)
	GameData.set_meta("no_spawn", true)
	world.menus.auto_pick = true
	await _oboro(dir)
	await _scythe()
	await _reaper()
	await _ankh()
	await _orc()
	await _clocks()
	for core_off in [false, true]:
		await _gloom(core_off)
	get_tree().quit()


func _begin(cid: String) -> Player:
	world.start_run(cid)
	world.menus.close()
	get_tree().paused = false
	await _wait(0.6)
	var p: Player = world.player
	p.max_hp = 1000000.0
	p.hp = p.max_hp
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
		e.max_hp = 1000000000000.0
		e.hp = e.max_hp
		e.speed = 0.0
		e.damage = 0.0
		out.append(e)
	return out


func _oboro(dir: String) -> void :
	var p: = await _begin("ninja")
	p.appearance["gender"] = "f"
	p.level = 70
	p.job_change(0)
	world.menus.close()
	get_tree().paused = false
	var pool: Array = GameData.job_paths("ninja")[0].get("skills_f", [])
	print("OBORO female=%s pool=%s" % [p.female(), str(pool)])
	p.skills.clear()
	for id in ["flaming_petals", "freezing_spear", "lightning_crash", "mirror_image"]:
		p.skills[id] = {"level": 5, "cd": 999.0}
	p.recompute()
	_ring(p, "poring", 10, 2.6)
	await _wait(0.2)

	Skills.cast(world, p, "mirror_image", 5)
	await _wait(0.1)
	print("OBORO shadows=%d max=%d" % [p.mirror_count(), p.charm_max()])
	var casts: = 0
	for i in 40:
		if p.mirror_count() == 0:
			Skills.cast(world, p, "mirror_image", 5)
		if Skills.cast(world, p, "flaming_petals", 5):
			p._after_cast("flaming_petals", world)
			casts += 1
		await _wait(0.2)
	print("OBORO fire casts=%d charms=%s copies=%d (expected about %.0f at 45%%)" % [casts, str(p.charms), p.charm_copies, casts * 0.45])

	p.charms.clear()
	world.meter.clear()
	for id in ["flaming_petals", "freezing_spear", "lightning_crash"]:
		Skills.cast(world, p, id, 5)
		p._after_cast(id, world)
		await _wait(0.05)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/oboro_triple.png" % dir)

	print("OBORO triple charms=%s row=%s name=%s icon=%s" % [str(p.charms), world.meter.has("seal:kaihou"), world.meter_label("seal:kaihou"), world.meter_icon("seal:kaihou") != null])

	p.skills["mirror_image_x"] = {"level": 1, "cd": 999.0}
	p.charms = ["fire", "fire", "water", "water", "fire", "fire"]
	while p.charms.size() > p.charm_max():
		p.charms.pop_front()
	print("OBORO ex max=%d charms=%d" % [p.charm_max(), p.charms.size()])
	p.charms = ["fire", "water"]
	await _wait(0.4)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/oboro_pips.png" % dir)
	print("OBORO pips visible=%s" % world.hud._charm_pips.visible)
	await _end()


func _scythe() -> void :
	var p: = await _begin("swordsman")
	p.equipment.slots["weapon"] = Equipment.make("crescent_scythe", 0)
	p.recompute()
	_ring(p, "poring", 12, 2.0)
	await _wait(0.2)
	p.uniq["scy_souls"] = 26
	Uniques._scythe(world, p)
	var after_moon: = int(p.uniq.get("scy_souls", 0))
	p.uniq["scy_souls"] = 35
	Uniques._scythe(world, p)
	print("UNIQ scythe 26 -> moon leaves %d; 35 + a sweep of 12 -> %d (max %d)" % [after_moon, int(p.uniq.scy_souls), GameData.U_SCYTHE_SOULS_MAX])
	await _end()


func _reaper() -> void :
	var p: = await _begin("taekwon")
	p.level = 70
	p.job_change(1)
	world.menus.close()
	get_tree().paused = false
	print("UNIQ reaper job=%s" % str(p.job2.get("id", "")))
	p.equipment.slots["weapon"] = Equipment.make("reaper_ledger", 0)
	p.recompute()
	var mobs: = _ring(p, "poring", 4, 2.0)
	await _wait(0.2)
	p.uniq["souls"] = 29
	Uniques.on_kill(world, p, mobs[0])
	Uniques.on_kill(world, p, mobs[1])
	var full: = int(p.uniq.souls)
	var mult: = Uniques.damage_mult(p, "neutral")
	Uniques.on_kick(world, p)
	print("UNIQ reaper 29 + 2 kills -> %d (x%.2f); judgement -> %d" % [full, mult, int(p.uniq.souls)])
	await _end()


func _ankh() -> void :
	var p: = await _begin("acolyte")
	p.equipment.slots["acc1"] = Equipment.make("osiris_ankh", 0)
	p.recompute()
	var before: = p.dmg_mult
	var saved: = Uniques.try_ankh(world, p)
	await _wait(0.1)
	print("UNIQ ankh saved=%s countdown=%.0f dmg x%.3f -> x%.3f" % [saved, float(p.powers.get("ankh_wait", -1.0)), before, p.dmg_mult])
	await _end()


func _orc() -> void :
	var p: = await _begin("swordsman")
	p.equipment.slots["head"] = Equipment.make("orc_hero_helm", 0)
	p.recompute()
	var lost: = []
	for n in [0, 6, 14]:
		for e in world.enemies.duplicate():
			e.queue_free()
		world.enemies.clear()
		if n > 0:
			_ring(p, "poring", n, 2.0)
		await _wait(0.5)
		p.max_hp = 1000000.0
		p.dodge = 0.0
		p.perfect_dodge = 0.0
		p._invuln = 0.0
		p.hp = p.max_hp
		p.take_damage(1000.0, world, null, false, false)
		lost.append("%d around (orc_n %d): -%d" % [n, int(p.uniq.get("orc_n", 0)), roundi(p.max_hp - p.hp)])
	print("UNIQ orc %s" % " | ".join(lost))
	await _end()


func _clocks() -> void :
	var p: = await _begin("ninja")
	var slow: = Uniques.quicker(p, 1.8)
	p.aspd_bonus = 3.0
	var fast: = Uniques.quicker(p, 1.8)
	print("UNIQ kraken clock delay=%.2f -> %.2fs; fast -> %.2fs" % [p.attack_delay(), slow, fast])
	for lv in [1, 60, 100, 200]:
		print("UNIQ moon Lv %d leaps=%d" % [lv, mini(GameData.U_MOON_JUMPS_MAX, GameData.U_MOON_JUMPS + lv / GameData.U_MOON_LV_STEP)])
	await _end()


func _gloom(core_off: bool) -> void :
	var p: = await _begin("mage")
	if core_off:
		GameData.set_meta("core_off", true)
	else:
		GameData.remove_meta("core_off")
	world._core_on = world._core != null and not core_off
	var e: = world.spawn_enemy("poring", p.position + Vector3(3, 0, 0), true)
	e.max_hp = 1000000000000.0
	e.hp = e.max_hp
	e.speed = 0.0
	await _wait(0.2)
	var out: = []
	for night in [false, true]:
		p.effects["status_vuln"] = 0.5
		e.night_until = world.clock + 5.0 if night else 0.0
		e.hp = e.max_hp
		world.damage_by = p
		world.damage_tag = "basic"
		p.crit = 0.0
		world.damage_enemy(e, 100.0, Vector3.ZERO, "basic", "neutral")
		out.append(roundi(e.max_hp - e.hp))
	GameData.remove_meta("core_off")

	print("UNIQ gloom core=%s plain=%d night=%d ratio=%.2f" % [world._core_on, out[0], out[1], float(out[1]) / maxf(1.0, out[0])])
	if not core_off:
		p.effects.erase("status_vuln")
		p.equipment.slots["acc1"] = Equipment.make("dark_rune", 0)
		p.recompute()
		var boss: = world.spawn_enemy("baphomet", p.position + Vector3(2, 0, 0), true)
		if boss != null:
			boss.max_hp = 1000000000000.0
			boss.hp = boss.max_hp
			boss.speed = 0.0
			boss.damage = 0.0
			p.uniq["night_until"] = world.clock + 6.0
			p.uniq["night_end"] = world.clock + 6.0
			await _wait(2.0)
			var st: Dictionary = world.stagger._of.get(boss.get_instance_id(), {})
			print("UNIQ gloom boss=%s aguante=%.1f/%.1f" % [boss.is_boss, float(st.get("v", 0.0)), float(st.get("max", 0.0))])
	await _end()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
