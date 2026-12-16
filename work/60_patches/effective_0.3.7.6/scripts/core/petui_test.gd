extends Node









var world: World


func run(w: World, args: Array) -> void :
	world = w
	var dir: = str(args[args.find("--petui-test") + 1])
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(label: String):
		await wait.call(0.35)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/pu_%s.png" % [dir, label])
	await wait.call(1.5)
	Save.set_upgrade_level("pet_companion", 1)
	Save.set_setting("onboarded", true)
	for id in ["baphomet", "baphomet_jr", "eddga", "baby_leopard", "poring", "smokie", "lunatic", "ork_warrior"]:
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

	if not Save.data.get("temple") is Dictionary:
		Save.data["temple"] = {}
	Save.data.temple["tier"] = GameData.TEMPLE_TIERS.size()
	var temple: Variant = load("res://scripts/core/temple.gd")
	temple.set_state("eir", temple.OFF, "druid")
	temple.set_state("odin", temple.PREFER, "druid")
	var fails: = 0
	world.enter_town("druid")
	await wait.call(2.0)
	var m: Menus = world.menus
	m.show_build_manager("druid")
	await wait.call(0.8)
	var bm: Node = m.find_children("*", "VBoxContainer", true, false).filter( func(n): return n.get_script() == Menus.BuildManager)[0]
	bm._pick("pet")
	for place in ["bonus", "comp", "look", "bond", "wild", "look2"]:
		bm._pet_place = place
		bm._refresh()
		await shot.call("bm_" + place)
		print("PU place=%s in=%s" % [place, bm._pet_in(place)])

	bm._pet_put("comp", "baphomet_jr")
	print("PU comp after=%s" % [Save.companions()])
	if not Save.companions().has("baphomet_jr"):
		fails += 1
	bm._pet_place = "comp"
	bm._refresh()
	await shot.call("bm_comp_duo")
	bm._pet_place = "bonus"
	bm._refresh()
	await shot.call("bm_bonus2")
	bm._pick("prayers")
	await shot.call("bm_prayers")
	print("PU eir=%s" % temple.state("eir", "druid"))
	m.close()

	m._album_tab = "pets"
	m._pet_tab = "normal"
	m.show_album()
	await wait.call(0.8)
	var tile: Control = m._pet_tiles.get("poring")
	if tile != null:
		print("PU hover=%s" % tile.get_meta("hover", {}))
		var hcs: = world.get_children().filter( func(n): return n is HoverCard)
		if not hcs.is_empty():
			hcs[0].test_target = tile
		await wait.call(1.0)
		await shot.call("album_hover")
		if not hcs.is_empty():
			hcs[0].test_target = null
	else:
		fails += 1
	m.close()

	Save.set_setting("endless_auto_pick", true)
	world.start_run("druid")
	await wait.call(1.0)
	m.close()
	get_tree().paused = false
	var p: Player = world.player
	p.add_skill("werewolf")
	p.recompute()
	await wait.call(0.5)
	var back: = 0
	var front: = 0
	var side: = 0
	var during_attack: = 0
	var swings: = 0
	var t: = 0.0
	Input.action_press("move_up")
	while t < 8.0:
		if int(t * 10.0) % 5 == 0:
			for k in 3:
				var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(randf_range(-3.0, 3.0), 0, 3.0 + randf() * 2.0), true)

				if e != null:
					e.max_hp = 1000000000000.0
					e.hp = 1000000000000.0
		await get_tree().process_frame
		t += get_process_delta_time()
		if get_tree().paused:
			world.menus.close()
			get_tree().paused = false
		if p._attack_anim > 0.0:
			swings += 1
		var d: int = p.visual.shown_dir()
		if d in [3, 4, 5]:
			back += 1
		elif d in [0, 1, 7]:
			front += 1
			if p._attack_anim > 0.0:
				during_attack += 1
		else:
			side += 1
		if absf(t - 4.0) < 0.02:
			await shot.call("wolf_up")
	Input.action_release("move_up")
	print("PU wolf form=%s back=%d front=%d (attacking %d) side=%d swing_frames=%d time=%.1f" % [DRUID.form(p), back, front, during_attack, side, swings, world.time])
	print("PU fails=%d" % fails)
	get_tree().quit()


const DRUID: = preload("res://scripts/core/druid.gd")
