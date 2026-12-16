extends Node







var world: World


func run(w: World, args: Array) -> void :
	world = w
	var dir: = str(args[args.find("--petlook2-test") + 1])
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/pl2_%s.png" % [dir, label])
	await wait.call(1.5)

	Save.set_upgrade_level("pet_companion", 1)
	Save.set_setting("onboarded", true)
	var fails: = 0
	for id in ["baphomet", "eddga", "poring", "smokie", "lunatic"]:
		Save.add_pet(id)
	if not Save.data.get("classes") is Dictionary:
		Save.data["classes"] = {}
	if not Save.data.classes.get("druid") is Dictionary:
		Save.data.classes["druid"] = {}
	Save.data.classes.druid["rlv"] = 1
	Save.data["setup_class"] = "druid"
	Save.set_active_pet("baphomet")
	Save.set_second_pet("eddga")
	Save.set_companions(["smokie", "lunatic"])
	print("PL2 none skin2=%s" % Save.pet2_skin())
	if Save.pet2_skin() != "eddga":
		fails += 1
	Save.set_pet2_skin("poring")
	var m: = world.menus
	m._album_tab = "pets"
	m._pet_tab = "normal"
	m._pet_sel = "poring"
	m.show_album()
	await wait.call(0.6)
	await shot.call("album")
	m.close()
	world.start_run("druid")
	await wait.call(1.0)
	m.close()
	get_tree().paused = false
	await wait.call(0.5)
	var p: Player = world.player
	var look: = str(world.pet2.get_meta("pet_id", "")) if world.pet2 != null and is_instance_valid(world.pet2) else ""
	print("PL2 run wild=%s pet2=%s skin2=%s drawn=%s" % [p.wild_bond(), p.pet2_id, p.pet2_skin, look])
	if p.pet2_id != "eddga" or look != "poring":
		fails += 1
	await shot.call("run")

	GameData.set_meta("build_one_lang", true)
	var doc: Dictionary = load("res://scripts/core/build_card.gd").make(world, true)
	var pets: Array = doc.get("pet", [])
	for x in pets:
		print("PL2 card %s | %s | %s" % [x.get("tag", ""), x.get("title", ""), x.get("foot", [])])
	if pets.size() != 4 or str(pets[1].get("tag", "")) != tr("Vínculo salvaje"):
		fails += 1

	var picks: = RunSave.picks(p)
	print("PL2 picks pet2_skin=%s" % picks.get("pet2_skin", ""))
	if str(picks.get("pet2_skin", "")) != "poring":
		fails += 1
	print("PL2 fails=%d" % fails)
	get_tree().quit()
