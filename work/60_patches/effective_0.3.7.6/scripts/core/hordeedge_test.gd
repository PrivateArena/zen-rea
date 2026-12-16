extends Node






var world: World


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--hordeedge-test")
	var dir: = str(args[at + 1]) if at + 1 < args.size() else "user://hordeedge_test"
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	GameData.set_meta("tour_god", true)
	world.menus.auto_pick = true
	world.start_horde("mage", "prontera", 5, 0, "", {}, false)
	world.menus.close()
	get_tree().paused = false
	await _wait(0.5)
	var arc = world.arcade
	var ok: = true
	for kind in ["still", "move"]:
		arc._order = ""
		arc._next = kind
		arc._warned = false
		arc._next_in = 2.0
		await _wait(0.6)
		print("HEDGE %s warn layer=%s k=%.2f" % [kind, arc._edge != null, _k(arc)])
		ok = ok and arc._edge != null
		get_viewport().get_texture().get_image().save_png("%s/%s_warn.png" % [dir, kind])
		await _until( func(): return arc._order == kind, 8.0)
		await _wait(1.0)
		print("HEDGE %s on order=%s k=%.2f" % [kind, arc._order, _k(arc)])
		ok = ok and arc._order == kind and _k(arc) > 0.9
		get_viewport().get_texture().get_image().save_png("%s/%s_on.png" % [dir, kind])
		await _until( func(): return arc._order == "", 12.0)
		await _wait(0.2)
		var end_k: = _k(arc)
		print("HEDGE %s end order=%s layer=%s" % [kind, arc._order, arc._edge != null])
		ok = ok and arc._order == "" and arc._edge == null
		if end_k < 0.0:
			ok = false
	print("HEDGE done ok=%s" % ok)
	get_tree().quit()


func _k(arc) -> float:
	if arc._edge_rect == null or not is_instance_valid(arc._edge_rect):
		return 0.0
	return float((arc._edge_rect.material as ShaderMaterial).get_shader_parameter("k"))


func _until(f: Callable, most: float) -> void :
	var t0: = Time.get_ticks_msec()
	while not f.call() and Time.get_ticks_msec() - t0 < most * 1000.0:
		await get_tree().process_frame


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
