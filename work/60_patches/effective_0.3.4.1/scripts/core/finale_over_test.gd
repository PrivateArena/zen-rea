extends Node






var world: World


func run(p_world: World, _args: Array) -> void :
	world = p_world
	await _wait(1.0)
	Save.set_setting("onboarded", true)
	GameData.set_meta("finale_at", 20.0)
	GameData.set_meta("tour_god", true)
	world.endless = true
	world.menus.auto_pick = true
	world.start_run("swordsman")
	world.endless = true
	world.menus.close()
	get_tree().paused = false
	world.autopilot = true
	for i in 30:
		await _wait(2.0)
		if world.menus.mode() != "closed":
			world.menus.close()
		get_tree().paused = false
		var fast: = world.enemies.filter( func(e): return is_instance_valid(e) and not e.is_boss and e.speed > world.player.move_speed).size()
		print("FINALEOVER t=%.0f state=%s over=%d fast=%d/%d" % [world.time, world.morroc.state, world.endless_over, fast, world.enemies.size()])
		if world.morroc.state == "fight" and i > 20:
			break
	get_tree().quit()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
