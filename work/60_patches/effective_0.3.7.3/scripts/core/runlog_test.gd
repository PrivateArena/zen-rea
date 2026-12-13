extends Node






var world: World


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--runlog-shot")
	var dir: = str(args[at + 1]) if at + 1 < args.size() else "user://runlog"
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(1.0)


	var horde: = "horde" in args
	if not horde:
		GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	world.menus.auto_pick = true
	if horde:
		Save.set_setting("hud_map", false)
		world.start_horde("mage", "pay_cave", 5, 0)
	else:
		world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await _wait(1.5)
	if horde:

		for i in 16:
			world.menus.close()
			get_tree().paused = false
			await _wait(0.5)
	var hud: = world.hud

	var win: Control = hud.alerts.get("_win")
	var takers: = [0]
	var count: = func(node: Node, f: Callable) -> void :
		if node is Control and (node as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE:
			takers[0] += 1
		for c in node.get_children():
			f.call(c, f)
	count.call(win, count)
	print("RUNLOG mech_win touch=%s filter=%d controls_taking_input=%d" % [MouseWalk.touch(), win.mouse_filter, takers[0]])


	var n: = 0
	for id in GameData.SKILLS:
		if n < 6 and str(GameData.SKILLS[id].type) == "passive" and not GameData.SKILLS[id].has("needs_kind"):
			world.player.add_skill(str(id))
			n += 1
	await _wait(0.3)
	hud.prize("poring_coin", tr("+1 Poring Coin  ·  tienes %d") % 12, Color(0.6, 0.4, 0.0))
	await _wait(0.4)
	hud.prize("elunium", tr("+%d %s  ·  tienes %d") % [2, tr("Elunium"), 148], Color(0.3, 0.45, 0.9))
	await _wait(0.4)
	hud.log_line("card_slot", tr("Poring Card"), Color(1, 1, 0.3), tr("Nueva"))
	await _wait(0.2)

	hud.log_line("card_slot", tr("Fabre Card"), Color(1, 1, 0.3), tr("Guardada en la bolsa de cartas: cámbiala cuando quieras con Q"))
	await _wait(0.2)
	hud.log_line("card_slot", tr("Lunatic Card"), Color(1, 1, 0.3), tr("Nueva"))
	await _wait(0.4)
	hud.log_line("", tr("Base Lv %d") % 87, Color(1.0, 0.92, 0.55), tr_n("%d mejora elegida con tu prioridad", "%d mejoras elegidas con tu prioridad", 3) % 3)
	await _wait(0.4)
	hud.prize("star_crumb", tr("+%d %s  ·  tienes %d") % [1, tr("Star Crumb"), 2501], Color(0.85, 0.7, 0.2))
	await _wait(0.3)
	world.use_power("bubble_gum")
	await _wait(0.12)
	await _wait(0.2)
	var rect: = func(c: Control) -> Rect2:
		return Rect2(c.global_position, c.size * c.get_global_transform().get_scale())
	var log_r: Rect2 = rect.call(hud.get("_log"))
	var pas: Control = hud.get("_passive_window")
	print("RUNLOG log=%s passives=%s visible=%s overlap=%s" % [log_r, rect.call(pas), pas.visible, pas.visible and log_r.intersects(rect.call(pas))])
	var streak: Control = hud.get("_streak")
	var meter: Control = hud.get("_meter_win")
	print("RUNLOG streak=%s visible=%s meter=%s visible=%s overlap=%s" % [rect.call(streak), streak.visible, rect.call(meter), meter.visible, 
		streak.visible and meter.visible and rect.call(streak).intersects(rect.call(meter))])
	await _shot(dir, "runlog_horde" if horde else "runlog")
	await _wait(1.2)
	await _shot(dir, "runlog_late")
	get_tree().quit()


func _shot(dir: String, name: String) -> void :
	await RenderingServer.frame_post_draw
	var tag: = "phone" if Menus.touch_ui() else "pc"
	get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [dir, name, tag])


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
