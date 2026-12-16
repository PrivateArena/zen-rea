extends Node







var world: World


func run(w: World, _args: Array) -> void :
	world = w
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("mvp_at", 1000000000.0)
	GameData.set_meta("morroc_at", 1000000000.0)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	world.set_stage("prontera")
	world.start_run("merchant")
	world.menus.close()
	get_tree().paused = false
	await wait.call(0.5)
	var p: Player = world.player
	p.job_change(0)
	await wait.call(0.3)
	world.menus.close()
	get_tree().paused = false
	print("TEMPER job=%s forge_on=%s" % [str(p.job2.get("id", "")), p.forge_on()])
	var fails: = 0

	p.forge = maxi(0, 4 - p.weapon_refine())
	var crowd: Array = []
	for i in 6:
		crowd.append(world.spawn_enemy("poring", p.position + Vector3(4, 0, i - 3), true))
	await wait.call(0.2)
	world.forge_up(p)
	await wait.call(0.2)
	var t1: = p.tempered()
	print("TEMPER milestone refine=%d tempered=%s" % [p.forge_refine(), t1])
	if p.forge_refine() == 5 and t1 == "":
		fails += 1


	for e in crowd:
		if is_instance_valid(e):
			e.queue_free()
	world.spawn_enemy("eddga", p.position + Vector3(5, 0, 0), true)
	var left0: = float(p.powers.get("temper_" + t1, 0.0))
	await wait.call(2.2)
	var t2: = p.tempered()
	var left1: = float(p.powers.get("temper_" + t2, 0.0))
	print("TEMPER retune %s -> %s left %.1f -> %.1f" % [t1, t2, left0, left1])
	if t2 != "water" or left1 > left0:
		fails += 1
	print("TEMPER fails=%d" % fails)
	get_tree().quit()
