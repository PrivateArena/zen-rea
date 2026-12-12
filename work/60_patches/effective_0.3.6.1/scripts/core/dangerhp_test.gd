extends Node






var world: World


func run(w: World, _args: Array) -> void :
	world = w
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("mvp_at", 1000000000.0)
	GameData.set_meta("morroc_at", 1000000000.0)
	await get_tree().create_timer(1.5, true, false, true).timeout
	for d in [1, 15, 16, 25, 26]:
		world.set_stage("prontera")
		world.danger = d
		world.start_run("swordsman")
		world.menus.close()
		get_tree().paused = false
		await get_tree().create_timer(0.3, true, false, true).timeout
		world.time = 400.0

		world.danger = d
		var p: Player = world.player
		var m: Enemy = world.spawn_enemy("baphomet", p.position + Vector3(6, 0, 0), true)
		var c: Enemy = world.spawn_enemy("poring", p.position + Vector3(-6, 0, 0), true)
		print("DANGERHP d=%d %s mvp=%s crowd=%s early=%.2f mvpx=%.2f rate=%.2f" % [d, GameData.danger_name(d), str(m.max_hp if m else -1.0), str(c.max_hp if c else -1.0), 
			GameData.hell_early_hp(d), GameData.mvp_danger_hp(d), GameData.danger_rate(d)])
	get_tree().quit()
