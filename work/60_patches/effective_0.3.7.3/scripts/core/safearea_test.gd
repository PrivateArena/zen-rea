extends Node








var world: World


func run(w: World, args: Array) -> void :
	world = w
	var dir: = str(args[args.find("--safearea-test") + 1])
	DirAccess.make_dir_recursive_absolute(dir)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("mvp_at", 1000000000.0)
	GameData.set_meta("morroc_at", 1000000000.0)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/sa_%s_canvas.png" % [dir, label])
	await wait.call(2.0)
	var win: = get_window()
	print("SAFEAREA window=%s aspect=%d size=%s factor=%.2f visible=%s" % [win.size, win.content_scale_aspect, win.content_scale_size, win.content_scale_factor, get_viewport().get_visible_rect().size])

	var layer: = CanvasLayer.new()
	layer.layer = 120
	add_child(layer)
	var btn: = Button.new()
	btn.text = "X"
	btn.position = Vector2(10, 300)
	btn.size = Vector2(40, 40)
	layer.add_child(btn)
	var hits: = [0]
	btn.gui_input.connect( func(ev):
		if ev is InputEventMouseButton and ev.pressed:
			hits[0] += 1)
	await wait.call(0.2)
	var at: = Vector2(30, 320)
	for tf in ["final", "screen"]:
		hits[0] = 0
		var xf: Transform2D = get_tree().root.get_final_transform() if tf == "final" else get_tree().root.get_screen_transform()
		var px: Vector2 = xf * at
		for pressed in [true, false]:
			var ev: = InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = pressed
			ev.position = px
			ev.global_position = px
			Input.parse_input_event(ev)
		await wait.call(0.2)
		print("SAFEAREA click %s at=%s -> px=%s hit=%d" % [tf, at, px, hits[0]])
	layer.queue_free()
	await shot.call("town")
	world.set_stage("prontera")
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await wait.call(1.5)
	await shot.call("run")

	TouchHelpRef.fit(win, 0)
	await wait.call(0.3)
	print("SAFEAREA off aspect=%d size=%s visible=%s" % [win.content_scale_aspect, win.content_scale_size, get_viewport().get_visible_rect().size])
	await shot.call("run_off")
	get_tree().quit()


class TouchHelpRef:
	static func fit(win: Window, side: int) -> void :
		load("res://scripts/ui/touch_help.gd").fit_safe_area(win, side)
