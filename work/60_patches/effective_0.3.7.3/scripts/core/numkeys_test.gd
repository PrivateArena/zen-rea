extends Node








var world: World


func run(p_world: World, _args: Array) -> void :
	world = p_world
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	world.start_run("swordsman", true)
	await _wait(1.0)
	world.menus.close()
	get_tree().paused = false
	var ok: = true
	for key in [KEY_1, KEY_2]:
		var got: = [""]
		world.menus.show_corrupt_chest( func(): got[0] = "hel", func(): got[0] = "valhalla")
		await _wait(0.8)
		_press(key)
		await _wait(0.2)
		var want: = "hel" if key == KEY_1 else "valhalla"
		ok = ok and got[0] == want
		print("NUMKEYS corrupt key=%d -> %s (want %s)" % [key - KEY_0, got[0], want])
		world.corrupt_auto = ""
		world.menus.close()
		get_tree().paused = false
	var ids: Array = GameData.TOWER_BLESSINGS.keys().slice(0, 3)
	var picked: = [""]
	world.menus.show_tower_blessing(ids, func(id: String): picked[0] = id)
	await _wait(0.8)
	_press(KEY_3)
	await _wait(0.2)
	ok = ok and picked[0] == str(ids[2])
	print("NUMKEYS blessing key=3 -> %s (want %s)" % [picked[0], ids[2]])
	world.menus.close()
	get_tree().paused = false


	world.corrupt_auto = ""
	for c in [["", -1], ["dark", 1], ["light", 0]]:
		Save.set_setting("corrupt_path", c[0])
		var a: int = world.menus.corrupt_auto()
		ok = ok and a == int(c[1])
		print("NUMKEYS corrupt_path=%s -> %d (want %d)" % [c[0], a, c[1]])
	Save.set_setting("corrupt_path", "dark")
	world.corrupt_auto = "light"
	ok = ok and world.menus.corrupt_auto() == 0
	print("NUMKEYS map light over setting dark -> %d" % world.menus.corrupt_auto())
	world.corrupt_auto = ""

	world.karma.chest_choice(world.player.global_position, world.player)
	await _wait(0.3)
	var shown: bool = world.menus.get("_mode") == "corrupt"
	print("NUMKEYS chest with setting dark: window=%s mode=%s" % [shown, world.menus.get("_mode")])
	ok = ok and not shown
	Save.set_setting("corrupt_path", "")
	world.menus.close()
	world.menus.show_pause()
	await _wait(0.8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://numkeys_pause.png")
	print("NUMKEYS shot %s" % ProjectSettings.globalize_path("user://numkeys_pause.png"))
	print("NUMKEYS done ok=%s" % ok)
	get_tree().quit()


func _press(key: Key) -> void :
	var ev: = InputEventKey.new()
	ev.keycode = key
	ev.physical_keycode = key
	ev.pressed = true
	Input.parse_input_event(ev)


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
