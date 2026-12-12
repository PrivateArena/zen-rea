extends Node







var world: World


func run(w: World, args: Array) -> void :
	world = w
	var dir: = str(args[args.find("--outfitdye-test") + 1])
	DirAccess.make_dir_recursive_absolute(dir)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("mvp_at", 1000000000.0)
	GameData.set_meta("morroc_at", 1000000000.0)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/od_%s.png" % [dir, label])
	await wait.call(1.5)

	for c in [["antes", ""], ["ahora", "high_wizard"]]:
		var lk: = Save.look("mage").duplicate()
		lk["show"] = "outfit_summer"
		lk["show_prev"] = str(c[1])
		lk["cloth"] = 3
		Save.set_look("mage", lk)
		world.set_stage("prontera")
		world.start_run("mage")
		world.menus.close()
		get_tree().paused = false
		await wait.call(0.6)
		var p: Player = world.player
		var b0: = str(p.look.body)
		await shot.call("%s_inicio" % c[0])
		p.job_change(0)
		await wait.call(0.6)
		var b1: = str(p.look.body)
		await shot.call("%s_job" % c[0])
		print("OUTFITDYE %s prev=%s start=%s job=%s(%s) cloth=%d" % [c[0], c[1], b0, str(p.job2.get("id", "")), b1, int(p.appearance.get("cloth", -1))])
	get_tree().quit()
