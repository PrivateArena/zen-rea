extends Node







var world: World


func run(w: World, args: Array) -> void :
	world = w
	var dir: = str(args[args.find("--petduo-test") + 1])
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/pd_%s.png" % [dir, label])
	await wait.call(1.5)

	Save.set_upgrade_level("pet_companion", 1)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("silent", true)
	Save.set_setting("onboarded", true)
	var fails: = 0
	for mvp in GameData.PET_DUOS:
		for id in [mvp, str(GameData.PET_DUOS[mvp].with)]:
			Save.add_pet(id)
			Save.add_pet_love([id], 200.0)
	world.set_stage("prontera")
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await wait.call(1.0)
	var p: Player = world.player
	p.max_hp = 1000000000000.0
	p.hp = 1000000000000.0
	world._duo_cameo("baphomet_jr", p.position + Vector3(2, 0, 0))
	world._duo_cameo("andre", p.position + Vector3(-2, 0, 0), Vector3(1, 0, 0), 0.9, 0.45)
	await wait.call(0.04)
	await shot.call("cameo")
	for mvp in GameData.PET_DUOS:
		var partner: = str(GameData.PET_DUOS[mvp].with)
		var dealt: = {}
		var notes: = {}
		for on in [false, true]:
			var at: = p.position
			var mobs: Array = []
			for i in 10:
				var a: = TAU * i / 10.0
				mobs.append(world.spawn_enemy("poring", at + Vector3(cos(a), 0, sin(a)) * (3.0 + 0.3 * (i % 3)), true))

			for i in 4:
				var a: = TAU * i / 4.0 + 0.4
				mobs.append(world.spawn_enemy("poring", at + Vector3(cos(a), 0, sin(a)) * 8.5, true))
			for e in mobs:
				if e != null:
					e.max_hp = 1e+15
					e.hp = 1e+15
					e.speed = 0.0
					e.xp = 0
			world.menus.close()
			get_tree().paused = false
			p.pet_id = mvp
			p.comp_ids = [partner] if on else []
			p.leal_pets = [mvp, partner]
			p.pet_skill_t = 0.0
			p.powers.erase("pet_war_cry")
			p.powers.erase("pet_war_cry2")
			p.pet_shell_until = -1.0
			await wait.call(0.15)
			p.max_hp = 1000000000000.0
			p.hp = 1000000000000.0
			world.meter.clear()
			var near_n: = world.enemies_in_radius(p.position, 9.0).size()
			world._tick_pet_skills(0.016)
			print("PETDUO   cast %s on=%s near=%d t=%.1f paused=%s menu=%s hp=%.0f" % [mvp, on, near_n, p.pet_skill_t, get_tree().paused, world.menus.mode(), p.hp])
			await wait.call(0.3)
			var bled: = 0
			var slowed: = 0
			for e in mobs:
				if e != null and is_instance_valid(e) and world.dots.bleeding.has(e):
					bled += 1
				if e != null and is_instance_valid(e) and e.slow_time > 0.0:
					slowed += 1
			if on and mvp in ["baphomet", "maya", "eddga", "golden_bug"]:
				await shot.call("cast_" + mvp)
			await wait.call(3.6)
			var sum: = 0.0
			for e in mobs:
				if e != null and is_instance_valid(e) and not e.dead:
					sum += 1e+15 - e.hp
			dealt[on] = sum
			notes[on] = "slowed=%d bled=%d shell=%s powers=%s" % [slowed, bled, p.pet_shell_until > world.clock, ",".join(PackedStringArray(p.powers.keys().filter( func(k): return str(k).begins_with("pet_"))))]
			for e in mobs:
				if e != null and is_instance_valid(e) and not e.dead:
					world.damage_enemy(e, 1e+17)
			await wait.call(0.4)
		var sk: = world._duo_skill(p, mvp, GameData.PETS[mvp].skill)
		var ratio: float = dealt[true] / maxf(1.0, dealt[false])
		print("PETDUO %-20s off=%s on=%s x%.2f | off %s | on %s | keys=%s" % [mvp, String.num_scientific(dealt[false]), String.num_scientific(dealt[true]), ratio, 
			notes[false], notes[true], ",".join(PackedStringArray(sk.keys().filter( func(k): return not GameData.PETS[mvp].skill.has(k) or GameData.PETS[mvp].skill[k] != sk[k])))])

		var ok: = ratio > 1.05
		match mvp:
			"ork_hero":
				ok = "pet_war_cry2" in str(notes[true])
			"turtle_general":
				ok = "shell=true" in str(notes[true]) and "shell=false" in str(notes[false])
			"osiris":
				ok = float(sk.radius) > 100.0
			"apocalips":

				ok = ratio > 1.0
			"incantation_samurai":
				ok = int(str(notes[true]).get_slice("bled=", 1).get_slice(" ", 0)) > int(str(notes[false]).get_slice("bled=", 1).get_slice(" ", 0))
			"ktullanux", "kraken":
				ok = ok or int(str(notes[true]).get_slice("slowed=", 1).get_slice(" ", 0)) > int(str(notes[false]).get_slice("slowed=", 1).get_slice(" ", 0))
		if not ok:
			fails += 1
			print("PETDUO FAIL %s" % mvp)

	p.pet_id = "baphomet"
	p.comp_ids = ["baphomet_jr"]
	p.leal_pets = ["baphomet"]
	print("PETDUO not leal -> %s" % p.pet_duo("baphomet"))
	if not p.pet_duo("baphomet").is_empty():
		fails += 1

	Save.set_active_pet("baphomet")
	Save.set_companions(["baphomet_jr"])
	world.menus._album_tab = "pets"
	world.menus._pet_tab = "mvp"
	world.menus.show_album()
	await wait.call(0.8)
	await shot.call("album_mvp")
	world.menus._pet_tab = "normal"
	world.menus.show_album()
	await wait.call(0.8)
	await shot.call("album_normal")
	print("PETDUO fails=%d" % fails)
	get_tree().quit()
