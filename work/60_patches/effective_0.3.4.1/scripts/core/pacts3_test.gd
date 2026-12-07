extends Node







var world: World


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--pacts3-test")
	var dir: = str(args[at + 1]) if at + 1 < args.size() else "user://pacts3"
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(1.0)
	GameData.set_meta("no_spawn", true)
	Save.data["max_danger"] = 30
	await _terrain()
	await _bastion(dir)
	await _distance()
	await _window(dir)
	get_tree().quit()


func _begin(cid: String, pacts: Array) -> Player:
	Save.data.pacts[cid] = pacts
	world.start_run(cid)
	world.menus.close()
	get_tree().paused = false
	await _wait(0.6)
	return world.player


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
		out.append(e)
	return out



func _terrain() -> void :
	var sk: Dictionary = GameData.SKILLS.magnus_exorcismus
	for pacts in [[], ["terrain"]]:
		var p: = await _begin("acolyte", pacts)
		world.damage_by = p
		world.damage_tag = "magnus_exorcismus"
		var before: = world._zones.size()
		var at: = p.position + Vector3(3, 0, 0)
		world.ground_zone(at, sk, 2.0, 100.0, 0.0, 10.0)
		world.ground_zone(at + Vector3(0.4, 0, 0), sk.duplicate(), 2.0, 100.0, 0.0, 10.0)
		world.ground_zone(at + Vector3(0, 0, 0.4), sk.duplicate(), 2.0, 100.0, 0.0, 10.0)
		var mine: = world._zones.slice(before)
		var dmg: = []
		for z in mine:
			for l in z.layers:
				dmg.append(snappedf(float(l[0]), 0.1))
		world.place_trap(p.position + Vector3(-3, 0, 0), 1.0, 100.0, GameData.SKILLS.get("land_mine", {}))
		var trap: Dictionary = world._traps[-1]
		print("PACT3 terrain pacts=%s zones=%d layer_dmg=%s time=%.1f trap_dmg=%.1f trap_life=%.1f" % [pacts, mine.size(), dmg, 
			float(mine[0].t) if not mine.is_empty() else 0.0, float(trap.dmg), float(trap.t)])
		world.damage_by = null
		await _end()



func _bastion(dir: String) -> void :
	for pacts in [[], ["bastion"]]:
		var p: = await _begin("swordsman", pacts)
		var mobs: = _ring(p, "poring", 8, 2.0)
		await _wait(0.1)
		p.max_hp = 10000.0
		p.hp = p.max_hp
		p.shield = 3000.0
		for i in 6:
			p._invuln = 0.0
			p.take_damage(500.0, world, mobs[i % mobs.size()])
		var stored: = p.bastion_store
		world.menus.close()
		get_tree().paused = false
		world._grid_fresh = false
		await _wait(0.1)
		p._tick_bastion(world, 10.0)
		await _wait(0.1)
		if pacts.has("bastion"):
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/bastion_burst.png" % dir)
		var hurt: = mobs.filter( func(e): return is_instance_valid(e) and e.hp < e.max_hp).size()
		var row: Dictionary = world.meter.get("pact_bastion", {})
		print("PACT3 bastion pacts=%s stored=%.0f (%.0f%% of max HP, x%.1f) hurt=%d/8 meter=%s label=%s icon=%s" % [pacts, stored, stored / p.max_hp * 100.0, 
			minf(24.0, 4.0 + stored / p.max_hp / 0.02), hurt, String.num_scientific(float(row.get("dmg", 0.0))), world.meter_label("pact_bastion"), 
			world.meter_icon("pact_bastion") != null])
		await _end()



func _distance() -> void :
	for pacts in [["horizon"], ["brawl"], ["horizon", "brawl"]]:
		var p: = await _begin("archer", pacts)
		p.hit_cache()
		var e: Enemy = _ring(p, "poring", 1, 1.0)[0]
		var row: = []
		for d in [1.0, 2.5, 3.0, 5.0, 9.0, 12.0, 13.0, 15.0, 16.0]:
			e.position = p.position + Vector3(d, 0, 0)
			row.append("%d m x%.2f" % [roundi(d), p.pos_mult(e)])
		print("PACT3 distance pacts=%s %s" % [pacts, ", ".join(row)])
		await _end()



func _window(dir: String) -> void :
	var m: Menus = world.menus
	for tab in ["position", "retaliate"]:
		m._pact_tab = tab
		m.show_pacts("swordsman")
		await _wait(0.4)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/pacts_%s.png" % [dir, tab])
		var view: = get_viewport().get_visible_rect().size
		for c in m._root.get_children():
			if c is Control and (c as Control).visible and c.get_child_count() > 0:
				var r: = Rect2((c as Control).global_position, (c as Control).size)
				print("PACT3 window tab=%s rect=%s fits=%s" % [tab, r, Rect2(Vector2.ZERO, view).encloses(r)])
		m.close()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
