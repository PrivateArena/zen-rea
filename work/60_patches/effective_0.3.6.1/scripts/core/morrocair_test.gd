extends Node








var world: World


func run(p_world: World, _args: Array) -> void :
	world = p_world
	await _wait(1.0)
	Save.set_setting("onboarded", true)
	GameData.set_meta("finale_at", 10.0)
	GameData.set_meta("tour_god", true)
	world.endless = true
	world.menus.auto_pick = true
	world.start_run("swordsman")
	world.endless = true
	world.menus.close()
	get_tree().paused = false
	world.autopilot = true
	var ok: = false
	for i in 60:
		await _wait(1.0)
		if world.menus.mode() != "closed":
			world.menus.close()
		get_tree().paused = false
		if world.morroc.state == "fight" and world.morroc.boss != null and is_instance_valid(world.morroc.boss):
			ok = true
			break
	if not ok:
		print("MORROCAIR no fight state=%s" % world.morroc.state)
		print("MORROCAIR done ok=false")
		get_tree().quit()
		return
	var m = world.morroc
	var b: Enemy = m.boss
	await _wait(1.5)
	m._ascend()
	await _wait(1.2)
	var hp0: = b.hp
	for k in 5:
		world.damage_enemy(b, b.max_hp * 0.01, Vector3.ZERO, "skill", "neutral", "bash")
	var up_hit: = hp0 - b.hp
	print("MORROCAIR up airborne=%s hp0=%s took=%s" % [str(m._airborne), String.num_scientific(hp0), String.num_scientific(up_hit)])
	m._airborne = false
	if not world.enemies.has(b):
		world.enemies.append(b)
	var hp1: = b.hp
	world.damage_enemy(b, b.max_hp * 0.01, Vector3.ZERO, "skill", "neutral", "bash")
	var down_hit: = hp1 - b.hp
	print("MORROCAIR down took=%s" % String.num_scientific(down_hit))
	print("MORROCAIR done ok=%s" % str(up_hit <= 0.0 and down_hit > 0.0))
	get_tree().quit()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
