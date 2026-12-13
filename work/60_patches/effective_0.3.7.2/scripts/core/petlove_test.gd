extends Node






var world: World


func run(w: World, args: Array) -> void :
	world = w
	var dir: = str(args[args.find("--petlove-test") + 1])
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/pl_%s.png" % [dir, label])
	await wait.call(1.5)
	var fails: = 0
	for id in ["poring", "lunatic", "smokie", "baphomet", "ork_warrior"]:
		Save.add_pet(id)
	Save.set_active_pet("baphomet")
	Save.set_pet_skin("poring")
	Save.set_companions([])

	Save.set_upgrade_level("pet_companion", 0)
	var locked_ok: = not Save.toggle_companion("poring") and Save.companions().is_empty()
	print("PETLOVE locked: toggle refused, no companion=%s" % locked_ok)
	if not locked_ok:
		fails += 1
	Save.set_upgrade_level("pet_companion", 1)
	print("PETLOVE toggle poring=%s comps=%s" % [Save.toggle_companion("poring"), Save.companions()])
	print("PETLOVE toggle lunatic (full: replaces)=%s comps=%s" % [Save.toggle_companion("lunatic"), Save.companions()])
	print("PETLOVE mvp as companion=%s" % Save.toggle_companion("baphomet"))
	if Save.companions() != ["lunatic"]:
		fails += 1

	var up: = Save.add_pet_love(["poring", "poring", "smokie"], 200.0)
	Save.data.pet_love["smokie"] = 20.0
	print("PETLOVE up=%s poring lv=%d (%.0f min) smokie lv=%d" % [up, Save.pet_love_level("poring"), Save.pet_love("poring"), Save.pet_love_level("smokie")])
	if Save.pet_love_level("poring") != GameData.PET_LOVE_MAX or Save.pet_love("poring") > float(GameData.PET_LOVE_STEPS.back()):
		fails += 1

	world.set_stage("prontera")
	world.start_run("swordsman")
	await wait.call(1.2)
	var p: = world.player
	var aura: = world.pet != null and is_instance_valid(world.pet) and world.pet.get_children().any( func(c): return c.get_script() != null and str(c.get_script().resource_path).ends_with("pet_leal_aura.gd"))
	print("PETLOVE run comps=%s leal=%s aura_on_poring=%s card_mod=%.2f" % [p.comp_ids, p.leal_pets, aura, float(p._last_mods.get("card", 0.0))])
	if p.comp_ids != ["lunatic"] or not aura:
		fails += 1
	world.pet_react("grats")
	await wait.call(0.3)
	await shot.call("1_run")
	var img: = get_viewport().get_texture().get_image()
	var cp: = world.camera.unproject_position(world.pet.global_position)
	img.get_region(Rect2i(int(cp.x) - 80, int(cp.y) - 90, 160, 130)).save_png("%s/pl_1b_pet.png" % dir)

	Save.data.pet_love["lunatic"] = 8.0
	var before: = Save.pet_love("lunatic")
	world.time = 600.0
	world.board._keep_history(world, true)
	print("PETLOVE end lunatic %.1f -> %.1f up=%s" % [before, Save.pet_love("lunatic"), world.get_meta("pet_love_up", [])])
	if absf(Save.pet_love("lunatic") - before - 10.0) > 0.01:
		fails += 1
	world.menus.show_end(true, {"time": 600.0, "kills": 10, "level": p.level, "zeny": 0, "best": {}, "class": "Swordsman"})
	await wait.call(0.8)
	await shot.call("2_end")
	world.menus._album_tab = "pets"
	world.menus._pet_tab = "normal"
	world.menus.show_album()
	await wait.call(0.8)
	await shot.call("3_album")

	var t: Node = world.titles
	var pets: Array = GameData.PETS.keys()
	for i in 10:
		Save.data.pet_love[str(pets[i])] = 200.0
	print("PETLOVE titles 10 has=%s/%s prog10=%s prog30=%s progall=%s" % [t.has("pets_leal_10"), t.has("pets_leal_30"), t.progress("pets_leal_10"), t.progress("pets_leal_30"), t.progress("pets_leal_all")])
	if not t.has("pets_leal_10") or t.has("pets_leal_30"):
		fails += 1
	for id in pets:
		Save.data.pet_love[str(id)] = 200.0
	print("PETLOVE titles all has=%s/%s/%s news=%s" % [t.has("pets_leal_10"), t.has("pets_leal_30"), t.has("pets_leal_all"), t.news()])
	if not t.has("pets_leal_all"):
		fails += 1
	Save.data.pet_love["poring"] = 0.0
	Save.data.pet_love["smokie"] = 60.0

	world.menus.show_build_manager("swordsman")
	await wait.call(0.5)
	var bm: Node = world.menus.find_children("*", "", true, false).filter( func(n): return n.get_script() != null and str(n.get_script().resource_path).ends_with("build_manager.gd")).front()
	bm.set("_sel", "pet")
	bm.call("_refresh")
	await wait.call(0.6)
	await shot.call("4_picker")
	print("PETLOVE fails=%d" % fails)
	get_tree().quit()
