extends Node








var world: World


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--metronome-test")
	var dir: = str(args[at + 1]) if at + 1 < args.size() and not str(args[at + 1]).begins_with("--") and not str(args[at + 1]) in ["checks", "v1", "feet", "dark", "shots_only"] else ""
	if dir != "":
		DirAccess.make_dir_recursive_absolute(dir)
	await _wait(1.0)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	Save.data.settings["damage_numbers"] = false
	world.menus.auto_pick = true
	if args.has("checks"):
		await _checks()
		get_tree().quit()
		return



	Save.data.settings["metronome_pos"] = "feet" if args.has("feet") else "body"

	if args.has("v1"):
		GameData.set_meta("rhythm_v1", true)

	Save.data.settings["dark_ui"] = args.has("dark")
	world.menus.dark_ui.set_on(args.has("dark"))
	var whos: = ["on_beat"] if args.has("shots_only") else ["never", "on_beat", "sloppy", "rough", "masher", "late", "x2_on_beat", "x2_sloppy", "x2_every_bis", "x2_masher"]
	for who in whos:
		world.start_run("archer")
		world.menus.close()
		get_tree().paused = false
		await _wait(0.3)
		var p: Player = world.player
		p.reborn = true
		p.job_change(1)
		for id in ["dissonance", "poem_of_bragi", "assassin_cross_sunset"]:
			for k in 10:
				p.add_skill(id)

		if dir != "" and who == "on_beat":
			for id in p.skills.keys():
				if not str(id) in ["dissonance", "poem_of_bragi", "assassin_cross_sunset"]:
					p.skills.erase(id)
		p.recompute()
		for i in 16:
			var a: = TAU * i / 16.0
			var e: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(2.0, 4.5), true)
			if e != null:
				e.max_hp = 1000000000000.0
				e.hp = 1000000000000.0
				e.speed = 0.0

		world.game_fast = who.begins_with("x2")
		await _wait(2.0)
		world.meter.clear()
		var t0: = world.clock
		var next_mash: = 0.0
		var planned: = -1.0
		var shot: = false
		var log: = []
		var gif_n: = 0
		var gif_k: = 0
		while world.clock - t0 < 24.0:
			await get_tree().process_frame
			if p.songs.is_empty():
				continue
			var ahead: float = World.Encore.to_next_bis(p)
			match who:
				"on_beat", "x2_on_beat":

					if planned < 0.0 and ahead < 0.6:
						planned = world.clock + ahead + randf_range(-0.15, 0.15)
				"sloppy":
					if planned < 0.0 and ahead < 0.6:
						planned = world.clock + ahead + randf_range(-0.25, 0.25)
				"rough":

					if planned < 0.0 and ahead < 0.6:
						planned = world.clock + ahead + randf_range(-0.35, 0.35)
				"x2_sloppy":

					if planned < 0.0 and ahead < 1.0:
						planned = world.clock + ahead + randf_range(-0.5, 0.5)
				"late":
					if planned < 0.0 and ahead < 0.6:
						planned = world.clock + ahead + 0.45
				"x2_every_bis":

					var raw: float = p.beat_t + GameData.BEAT_TIME * (p.bis_every() - (p.beat_n % p.bis_every()) - 1)
					if planned < 0.0 and raw < 0.6:
						planned = world.clock + raw
				"masher", "x2_masher":
					if world.clock >= next_mash:
						next_mash = world.clock + 0.2
						World.Encore.tap(world, p)
			if planned > 0.0 and world.clock >= planned:
				planned = -1.0
				World.Encore.tap(world, p)

			if who == "on_beat" and p.rhythm >= 4 and dir != "":
				if not shot and ahead > 0.9 and ahead < 1.1:
					shot = true
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png("%s/metronome.png" % dir)
				elif shot and p.rhythm >= 6 and not FileAccess.file_exists("%s/metronome_hit.png" % dir) and p.rhythm_cur == 1:
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png("%s/metronome_hit.png" % dir)

			if who == "on_beat" and dir != "" and p.rhythm >= 2 and gif_n < 120:
				gif_k += 1
				if gif_k % 2 == 0:
					await RenderingServer.frame_post_draw
					var img: = get_viewport().get_texture().get_image()
					var cam: = get_viewport().get_camera_3d()
					var hero_at: = cam.unproject_position(p.global_position)
					var rect: = Rect2i(int(hero_at.x) - 240, int(hero_at.y) - 200, 480, 330).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
					img.get_region(rect).save_png("%s/gif_%03d.png" % [dir, gif_n])
					gif_n += 1
			if log.is_empty() or int(log.back()) != p.rhythm:
				log.append(p.rhythm)
		var dis: = float(world.meter.get("dissonance", {}).get("dmg", 0.0))
		print("METRO %-12s every=%d stacks=%d mult=%.2f dmg_mult=%.2f dissonance=%s path=%s" % [who, World.Encore.rhythm_every(p), p.rhythm, 1.0 + GameData.RHYTHM_DMG * p.rhythm, 
			p.dmg_mult, String.num_scientific(dis), log])
		world.game_fast = false


		if who == "on_beat" and dir != "" and args.has("shots_only"):
			p.rhythm = 5
			p.rhythm_misses = 2
			await _wait(0.2)
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/metronome_miss.png" % dir)
			p.rhythm_misses = 0
		if who == "on_beat" and dir != "" and args.has("shots_only"):
			world.menus.show_pause()
			await _wait(0.6)
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/pause.png" % dir)
			world.menus._resume()
		world.abandon_run()
		await _wait(0.5)
	get_tree().quit()





func _checks() -> void :
	print("METRO CHECK lute two-handed=%s whip=%s bow=%s" % [GameData.two_handed("lute"), GameData.two_handed("rante_whip"), GameData.two_handed("bow")])
	world.start_run("archer")
	world.menus.close()
	get_tree().paused = false
	await _wait(0.3)
	var p: Player = world.player
	p.reborn = true
	p.job_change(1)
	for id in ["dissonance", "poem_of_bragi", "assassin_cross_sunset"]:
		for k in 10:
			p.add_skill(id)
	for st in [["str", 200, "int", 10], ["str", 10, "int", 200]]:
		p.stats[st[0]] = st[1]
		p.stats[st[2]] = st[3]
		p.recompute()
		var w: = {}
		var tot: = 0.0
		for k in GameData.TAROT_CARDS:
			w[k] = World.Encore.card_weight(k, p)
			tot += w[k]
		var share: = []
		for k in w:
			share.append("%s %.0f%%" % [k, 100.0 * w[k] / tot])
		print("METRO CHECK %s=%d %s=%d dissonance grows with %s | tarot %s" % [st[0], st[1], st[2], st[3], p.skill_weights("dissonance"), ", ".join(share)])
	for i in 16:
		var a: = TAU * i / 16.0
		var e: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(2.0, 4.0), true)
		if e != null:
			e.max_hp = 1000000000000.0
			e.hp = 1000000000000.0
			e.speed = 0.0
	var frozen: = 0
	var bleeding: = 0
	var t0: = world.clock
	while world.clock - t0 < 10.0:
		await get_tree().process_frame
		for e in world.enemies:
			if is_instance_valid(e) and e.blood_stacks > 0:
				bleeding = maxi(bleeding, world.enemies.filter( func(x): return is_instance_valid(x) and x.blood_stacks > 0).size())
				break
		frozen = maxi(frozen, world.enemies.filter( func(x): return is_instance_valid(x) and str(x.status) == "freeze").size())
	print("METRO CHECK songs=%s most bleeding at once=%d of 16, frozen (if tracked)=%d, bleed meter=%s" % [p.songs, bleeding, frozen, 
		String.num_scientific(float(world.meter.get("bleed", {}).get("dmg", 0.0)))])
	world.abandon_run()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
