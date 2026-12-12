extends Node



















var world: World
var _dir: = ""

var _frames: = PackedInt64Array()
var _last_us: = 0
var _ok: = true
var _long_ms: = 40.0


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--hordearena-test")
	_dir = str(args[at + 1]) if at + 1 < args.size() else "user://hordearena_test"
	DirAccess.make_dir_recursive_absolute(_dir)
	var every: = 35.0
	for a in args:
		if str(a).begins_with("every="):
			every = float(str(a).substr(6))
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	Save.set_setting("simple_map", false)
	GameData.set_meta("horde_arena_every", every)
	GameData.set_meta("tour_god", true)

	if "steps" in args:
		GameData.set_meta("descent_steps", true)

	_long_ms = 25.0 if "quiet" in args else 40.0
	world.menus.auto_pick = true
	world.start_horde("wizard" if GameData.CLASSES.has("wizard") else "mage", "prontera", 5, 0, "", {}, false)
	world.autopilot = true
	if "quiet" in args:
		world.stage = world.stage.duplicate()
		world.stage["spawns"] = []
	world.menus.close()
	get_tree().paused = false
	await _wait(0.5)
	var p: Player = world.player
	p.max_hp = 1000000000.0
	p.hp = 1000000000.0
	print("HARENA start stage=%s map=%s every=%.0f next=%s" % [world.stage_id, world.map.map_name, every, world.arcade.descent.next_field])
	var d = world.arcade.descent
	for n in 3:


		if n == 1:
			Save.set_setting("simple_map", true)
			world.map.set_simple(true)
			print("HARENA simple on (field %s)" % world.map.map_name)

		var built_from: = _frames.size()
		await _until( func(): return d.at - world.time <= 12.5)
		await _until( func(): return d.at - world.time <= 5.0)
		await _shot("%d_count" % (n + 1))
		print("HARENA count text=«%s» row=%s" % [d.count_text(world), d.dbm_entry()])

		await _until( func(): return d.at - world.time <= 1.5)
		var arc = world.arcade
		if arc._order == "":
			arc._next = "treasure"
			arc._start_order(world, world.player, 0.5)
		var was_order: String = arc._order
		var swaps: int = d.swaps.size()
		var from: = str(world.map.map_name)
		var frames_at: = _frames.size()
		await _until( func(): return d.swaps.size() > swaps)
		var sw: Dictionary = d.swaps.back()
		var swap_frame: = _frames.size()
		await _wait(0.05)
		print("HARENA build %.0f ms %s %s" % [d.build_ms, "a step a frame, longest per step" if d._stepped() else "on the thread", d.step_ms])
		print("HARENA swap %d %s -> %s: swap %.2f ms; at the swap kills %d -> %d, streak %d -> %d, points %.0f -> %.0f, monsters %d -> %d" % [n + 1, from, sw.to, 
			sw.us / 1000.0, sw.before[0], sw.after[0], sw.before[1], sw.after[1], sw.before[2], sw.after[2], sw.before[3], world.enemies.size()])
		await _wait(1.5)
		var after: = _frames.size()
		var hero: = world.player.position
		var m: = world.map
		var grid_on: bool = m._grid != null and is_instance_valid(m._grid) and m._grid.visible
		var model_on: bool = m._scene != null and is_instance_valid(m._scene) and m._scene.visible
		var fb: bool = m._fallback_sun != null and is_instance_valid(m._fallback_sun)
		print("HARENA field %s: hero %s walkable=%s reach=%s place=«%s» map_child=%s old_freed=%s" % [m.map_name, hero, m.is_walkable(hero), 
			m.can_reach(m.find_point_around(hero, 4.0, 8.0), hero) if m.find_point_around(hero, 4.0, 8.0) != Vector3.INF else false, 
			world.hud._time_title.text, world.get_child(1) == m, d._old == null])
		print("HARENA look simple=%s grid=%s model=%s model_sun=%s fallback_sun=%s town=%s" % [RoMap.simple_on(), grid_on, model_on, m.has_sun, fb, m.town])
		print("HARENA treasure was=%s now=%s spot_walkable=%s" % [was_order, arc._order, m.is_walkable(arc._spot) if arc._order == "treasure" else "-"])
		var worst_build: = _max_ms(built_from, frames_at)
		var worst_swap: = _max_ms(maxi(swap_frame - 3, 0), mini(swap_frame + 3, _frames.size()))
		print("HARENA frames build_max=%.1f ms  swap_window_max=%.1f ms (frames %s)  fps before=%.0f after=%.0f" % [worst_build, worst_swap, 
			_list_ms(maxi(swap_frame - 3, 0), mini(swap_frame + 3, _frames.size())), _fps(maxi(0, frames_at - 120), frames_at), _fps(swap_frame + 1, after)])
		await _shot("%d_after_%s" % [n + 1, m.map_name])
		var good: bool = m.map_name == str(sw.to) and m.is_walkable(hero) and sw.before[0] == sw.after[0] and sw.before[1] == sw.after[1]\
		and grid_on == RoMap.simple_on() and model_on == not RoMap.simple_on() and (fb == not m.has_sun or grid_on)
		if not good:
			_ok = false
			print("HARENA FAIL at swap %d" % (n + 1))
	Save.set_setting("simple_map", false)
	print("HARENA done ok=%s swaps=%s" % [_ok, d.swaps.map( func(s): return "%s %.2fms" % [s.to, s.us / 1000.0])])
	world.autopilot = false
	get_tree().quit()


func _process(_delta: float) -> void :
	var now: = Time.get_ticks_usec()
	if _last_us > 0:
		_frames.append(now - _last_us)
	_last_us = now
	if world != null and world.player != null and world.running:
		world.player.hp = world.player.max_hp
		var ms: = (_frames[_frames.size() - 1] if not _frames.is_empty() else 0) / 1000.0
		if ms > _long_ms and world.arcade != null:
			var d = world.arcade.descent
			print("HARENA long frame %.1f ms at t=%.2f left=%.2f task=%d built=%s swapping=%s order=%s enemies=%d" % [ms, world.time, d.at - world.time, 
				d._task, d._built != null, d._swapping, world.arcade._order, world.enemies.size()])


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout


func _until(cond: Callable) -> void :
	var t0: = Time.get_ticks_msec()
	while not cond.call():
		world.menus.close()
		get_tree().paused = false
		await get_tree().process_frame
		if Time.get_ticks_msec() - t0 > 240000:
			print("HARENA FAIL timed out")
			_ok = false
			return


func _shot(name: String) -> void :
	await RenderingServer.frame_post_draw
	var path: = "%s/%s.png" % [_dir, name]
	get_viewport().get_texture().get_image().save_png(path)
	print("HARENA shot %s" % path)


func _max_ms(a: int, b: int) -> float:
	var m: = 0
	for i in range(a, b):
		m = maxi(m, _frames[i])
	return m / 1000.0


func _list_ms(a: int, b: int) -> String:
	var out: = []
	for i in range(a, b):
		out.append("%.1f" % (_frames[i] / 1000.0))
	return " ".join(out)


func _fps(a: int, b: int) -> float:
	if b <= a:
		return 0.0
	var sum: = 0
	for i in range(a, b):
		sum += _frames[i]
	return (b - a) * 1000000.0 / maxf(1.0, sum)
