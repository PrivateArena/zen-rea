extends Node






func run(world: Node, _args: Array) -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("mage")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p = world.player
	p.max_hp = 1000000000.0
	p.hp = 1000000000.0
	var id: = "fire_bolt"
	for k in p.skills.keys():
		if Player.counts_as_attack(str(k)):
			p.skills.erase(k)
	p.add_skill(id)
	var fails: = 0
	var e = world.spawn_enemy("orc_skeleton", p.position + Vector3(2.5, 0, 0), true)
	e.max_hp = 1e+15
	e.hp = 1e+15
	e.set_process(false)
	await get_tree().create_timer(0.5, true, false, true).timeout
	for lv in [20, 100, 200]:
		p.skills[id].level = lv
		var got: = {}
		for mode in ["off", "on", "proc"]:
			if mode == "off":
				p.pacts.erase("obsession")
			elif not p.pacts.has("obsession"):
				p.pacts.append("obsession")
			p.recompute()
			p.crit = 0.0

			p.effects["double_cast"] = 0.0
			e.position = p.position + Vector3(2.5, 0, 0)
			world.meter_clear()
			seed(77)
			for i in 14:
				Skills.cast(world, p, id, lv, "proc:" + id if mode == "proc" else "")
				await get_tree().create_timer(0.4, true, false, true).timeout
				e.position = p.position + Vector3(2.5, 0, 0)
			await get_tree().create_timer(0.8, true, false, true).timeout
			world._fold_flush(true)

			var sum: = 0.0
			var hits: = 0
			for r in world.meter_sorted():
				sum += float(r.dmg)
				hits += int(r.hits)
			got[mode] = sum / maxi(1, hits)
		var want: = GameData.over_mult_k(GameData.SKILLS[id], lv - GameData.skill_cap(id), float(GameData.PACTS.obsession.over_k))
		var r: float = float(got.on) / maxf(1.0, float(got.off))
		var ok: bool = absf(r / want - 1.0) < 0.05 and p.obsession_on()
		if not ok:
			fails += 1
		print("OBSESS lv=%d off=%s on=%s ratio=%.3f want=%.3f proc_cast=%s %s" % [lv, String.num(got.off, 0), String.num(got.on, 0), r, want, 
			String.num(got.proc, 0), "ok" if ok else "FAIL"])
	print("OBSESS done fails=%d" % fails)
	get_tree().quit()
