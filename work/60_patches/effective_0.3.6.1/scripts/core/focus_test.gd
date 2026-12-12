extends Node








var world: World


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--focus-test")
	var dir: = str(args[at + 1]) if at + 1 < args.size() and not str(args[at + 1]).begins_with("--") and not str(args[at + 1]) in ["alloff", "react"] else ""
	if dir != "":
		DirAccess.make_dir_recursive_absolute(dir)
	await _wait(1.0)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	Save.data.settings["damage_numbers"] = false
	world.menus.auto_pick = true

	if args.has("alloff"):
		for kv in [["fx_alpha", 0.0], ["fx_alpha_boss", 0.0], ["fx_alpha_proc", 0.0], ["fx_quality", 3], ["no_flash", true], ["weather", false], 
				["mob_names", false], ["loot_popups", false], ["mob_shadows", false]]:
			Save.data.settings[kv[0]] = kv[1]


	var whos: = ["h04"] if dir != "" else (["h04", "h06", "fz_h04", "fz_h06", "x2_h04", "x2_h06"] if args.has("react") else ["walker", "still", "half", "x2_walker"])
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
		if dir != "":
			for id in p.skills.keys():
				if not str(id) in ["dissonance", "poem_of_bragi", "assassin_cross_sunset"]:
					p.skills.erase(id)
		p.recompute()
		for i in 14:
			var a: = TAU * i / 14.0
			var e: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(4.0, 7.0), true)
			if e != null:
				e.max_hp = 1000000000000.0
				e.hp = 1000000000000.0
				e.speed = 0.0
				e.damage = 0.0
		world.game_fast = who.begins_with("x2")
		world.frenzy = who.begins_with("fz")
		var react: = 0.4 if who.ends_with("h04") else (0.6 if who.ends_with("h06") else 0.0)
		var shown_at: = Vector3.INF
		var shown_ms: = 0
		var real_left: = []
		var hits: = 0

		var rests: = []
		var max_at: = -1.0
		await _wait(2.0)
		world.meter.clear()
		var t0: = world.clock
		var log: = []
		var gif_n: = 0
		var gif_k: = 0
		var skip: = false
		var seen_n: = p.focus_n
		while world.clock - t0 < 24.0:
			await get_tree().process_frame
			world.menus.close()
			get_tree().paused = false
			if p.focus_n != seen_n:
				seen_n = p.focus_n
				skip = who == "half" and not skip
				if p.focus_hit == 1:
					hits += 1
			if p.focus_at != shown_at:
				shown_at = p.focus_at
				shown_ms = Time.get_ticks_msec()
				if shown_at != Vector3.INF:
					real_left.append(snappedf(World.Encore.to_next_bis(p) / Engine.time_scale, 0.01))
				elif p.focus_n > 0:
					rests.append(p.rhythm)
			var waited: bool = (Time.get_ticks_msec() - shown_ms) / 1000.0 >= react
			var go: bool = who != "still" and p.focus_at != Vector3.INF and not skip and waited
			if go:
				var to: = p.focus_at - p.position
				to.y = 0.0
				var d: = to.length()
				if d > 0.4:
					var step: = minf(d - 0.3, p.move_speed * get_process_delta_time())
					p.position += to.normalized() * step
					p.position.y = world.map.height_at(p.position)

			if who in ["walker", "h04"] and dir != "" and world.clock - t0 > 6.0 and p.focus_at != Vector3.INF:
				var ahead: float = World.Encore.to_next_bis(p)
				var name: = ""
				if ahead > 0.9 and ahead < 1.0 and not FileAccess.file_exists("%s/still_half.png" % dir):
					name = "still_half"
				elif ahead < 0.15 and World.Encore.in_focus(p) and not FileAccess.file_exists("%s/still_in.png" % dir):
					name = "still_in"
				if name != "":
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])

			if p.rhythm >= GameData.RHYTHM_MAX and max_at < 0.0:
				max_at = world.clock
			if dir != "" and max_at > 0.0 and world.clock - max_at > 1.6 and not FileAccess.file_exists("%s/still_max.png" % dir):
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/still_max.png" % dir)
			if who in ["walker", "h04"] and dir != "" and gif_n < 150 and world.clock - t0 > 3.0:
				gif_k += 1
				if gif_k % 2 == 0:
					await RenderingServer.frame_post_draw
					var img: = get_viewport().get_texture().get_image()
					var cam: = get_viewport().get_camera_3d()
					var c: = cam.unproject_position(p.global_position)
					var rect: = Rect2i(int(c.x) - 300, int(c.y) - 230, 600, 420).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
					img.get_region(rect).save_png("%s/gif_%03d.png" % [dir, gif_n])
					gif_n += 1
			if log.is_empty() or int(log.back()) != p.rhythm:
				log.append(p.rhythm)
		var dis: = float(world.meter.get("dissonance", {}).get("dmg", 0.0))
		if react > 0.0:
			print("FOCUSREACT %-8s speed=x%.1f move=%.1f m/s hits=%d/%d real_s=%s" % [who, Engine.time_scale, p.move_speed, hits, p.focus_n, real_left])
		world.frenzy = false
		print("FOCUSREST %-8s rests_at_stacks=%s" % [who, rests])
		print("FOCUS %-10s judged=%d stacks=%d mult=%.2f dissonance=%s path=%s" % [who, p.focus_n, p.rhythm, 1.0 + GameData.RHYTHM_DMG * p.rhythm, 
			String.num_scientific(dis), log])
		world.game_fast = false
	get_tree().quit()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
