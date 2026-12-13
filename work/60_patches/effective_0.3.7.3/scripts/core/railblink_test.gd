extends Node









func run(p_world: World, _args: Array) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.set_setting("onboarded", true)
	var m = p_world.menus
	m.show_class_select()
	for i in 60:
		await get_tree().process_frame
	var hidden: = 0
	var picks: = 0
	for id in ["mage", "archer", "thief", "swordsman"]:
		if m._class_win == null or not is_instance_valid(m._class_win):
			break
		m._class_win.select_class(id)
		picks += 1
		for f in 20:
			await get_tree().process_frame
			if m._rail == null or not is_instance_valid(m._rail) or m._rail.modulate.a < 0.99:
				hidden += 1
	print("RAILBLINK picks=%d hidden_frames=%d" % [picks, hidden])
	get_tree().quit()
