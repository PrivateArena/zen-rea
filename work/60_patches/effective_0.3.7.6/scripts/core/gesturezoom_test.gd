extends Node







var world: World


func run(p_world: World, _args: Array) -> void :
	world = p_world
	await _wait(1.0)
	Save.set_setting("onboarded", true)
	world.menus.auto_pick = true
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await _wait(1.0)
	if world.menus.mode() != "closed":
		world.menus.close()
	world._cam_distance = 30.0
	var ok: = true
	var d0: = world._cam_distance
	for i in 10:
		await _send_pan(Vector2(0.0, 0.5))
	var d1: = world._cam_distance
	print("GZOOM pan down %.1f -> %.1f" % [d0, d1])
	ok = ok and d1 > d0
	for i in 10:
		await _send_pan(Vector2(0.0, -0.5))
	var d2: = world._cam_distance
	print("GZOOM pan up %.1f -> %.1f" % [d1, d2])
	ok = ok and d2 < d1
	for i in 10:
		await _send_pan(Vector2(0.8, 0.1))
	var d3: = world._cam_distance
	print("GZOOM pan sideways %.1f -> %.1f" % [d2, d3])
	ok = ok and is_equal_approx(d3, d2)
	for i in 10:
		var m: = InputEventMagnifyGesture.new()
		m.factor = 1.05
		Input.parse_input_event(m)
		await get_tree().process_frame
	var d4: = world._cam_distance
	print("GZOOM pinch out %.1f -> %.1f" % [d3, d4])
	ok = ok and d4 < d3
	for i in 10:
		var m: = InputEventMagnifyGesture.new()
		m.factor = 0.95
		Input.parse_input_event(m)
		await get_tree().process_frame
	var d5: = world._cam_distance
	print("GZOOM pinch in %.1f -> %.1f" % [d4, d5])
	ok = ok and d5 > d4
	print("GZOOM done ok=%s" % ok)
	get_tree().quit()


func _send_pan(delta: Vector2) -> void :
	var p: = InputEventPanGesture.new()
	p.delta = delta
	p.position = get_viewport().get_visible_rect().size * 0.5
	Input.parse_input_event(p)
	await get_tree().process_frame


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
