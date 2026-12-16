extends Node





















var world: World
var dir: = ""
var which: = "hel"


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout




func _wait_clock(t: float) -> void :
	var until: = world.clock + t
	var wall: = Time.get_ticks_msec() + int(t * 4000.0 / maxf(Engine.time_scale, 0.1)) + 2000
	while world.clock < until and Time.get_ticks_msec() < wall:
		if get_tree().paused and not world.net.is_client() and not world.net.is_host():
			world.menus.close()
			get_tree().paused = false
		await get_tree().process_frame


func _shot(label: String) -> void :
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, label])



func _record(label: String, secs: float) -> void :
	Engine.time_scale = 0.35
	for f in int(secs * 12.0):
		await _wait_clock(1.0 / 12.0)
		await _shot("gif_%s_%s_%03d" % [which, label, f])
	Engine.time_scale = 1.0


func run(w: World, args: Array) -> void :
	world = w
	var i0: = args.find("--helgale-test")
	dir = str(args[i0 + 1])
	which = str(args[i0 + 2]) if args.size() > i0 + 2 else "hel"
	DirAccess.make_dir_recursive_absolute(dir)
	if which == "net":
		if str(args[i0 + 3]) == "host":
			await _net_host(int(args[i0 + 4]) if args.size() > i0 + 4 else NetSync.PORT)
		else:
			await _net_client()
		get_tree().quit()
		return
	var gif: = args.has("gif")
	var natural: = args.has("natural")
	var cls: String = str(args[i0 + 3]) if args.size() > i0 + 3 and not str(args[i0 + 3]).begins_with("--") and not str(args[i0 + 3]) in ["gif", "natural"]\
	else {"hel": "mage", "gale": "merchant", "excal": "swordsman"}.get(which, "mage")
	var stage: String = {"hel": "niflheim", "gale": "biolab", "excal": "glast"}.get(which, "niflheim")
	var item: String = {"hel": "baculum_daemonicum", "gale": "windhawk", "excal": "sacred_excalibur"}.get(which, "baculum_daemonicum")
	var tag: String = {"hel": "u_hel", "gale": "u_gale", "excal": "u_excalibur"}.get(which, "u_hel")
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	GameData.set_meta("sim_undying", true)
	world.set_stage(stage)
	world.start_run(cls)
	world.menus.auto_pick = true
	world.autopilot = true
	var p: Player = world.player
	p.job_change(1)
	p.equipment.slots.weapon = Equipment.make(item, 0)
	p.recompute()
	p.max_hp = 1000000000.0
	p.hp = 1000000000.0
	print("HELGALE %s class=%s job=%s cannon=%s allowed=%s" % [which, cls, p.job2.get("id", "?"), Uniques.cannon(p), 
		GameData.weapon_allowed(cls, str(p.job2.get("id", "")), item)])
	for k in 6:
		await _wait_clock(5.0)
		print("HELGALE charge t=%ds stage=%d steps=%.1f energy=%s text=%s" % [5 * (k + 1), p.ov_stage, float(p.uniq.get("ov_t", 0.0)), 
			Leaderboard.big_digits(float(p.uniq.get("ov_energy", 0.0))), p.ov_text])
	await _shot("%s_charge" % which)
	if not natural:

		if gif:
			var kinds: Array = world.enemies.filter( func(e): return not e.dead and not e.is_boss and e.prop == "").map( func(e): return e.id)
			var kind: = str(kinds[0]) if not kinds.is_empty() else "poring"
			for k in 26:
				var a: = TAU * k / 26.0 + randf() * 0.2
				var e: = world.spawn_enemy(kind, p.position + Vector3(cos(a), 0, sin(a)) * randf_range(3.0, 9.0), true)
				if e != null:
					e.max_hp *= 40.0
					e.hp = e.max_hp
			await _wait_clock(0.6)
		p.uniq["ov_t"] = 400.0
		await _wait_clock(0.1)
		var m0: = float(world.meter.get(tag, {}).get("dmg", 0.0))
		print("HELGALE crowd fire stage=%d power=%s" % [p.ov_stage, p.ov_text])
		Uniques.overload_fire(world, p)
		if gif:
			await _record("crowd", 3.2 if which == "hel" else 9.0)
		else:
			for f in 8:
				await _wait_clock(0.3 if which == "hel" else 1.0)
				await _shot("%s_crowd_%02d" % [which, f])
		await _wait_clock(1.5)
		print("HELGALE crowd dealt=%s" % Leaderboard.big_digits(float(world.meter.get(tag, {}).get("dmg", 0.0)) - m0))

	for k in 60:
		if world.raid.in_arena():
			break
		_to_mvp()
		if world.raid.state == "portal":
			p.position = world.raid.portal_pos
		get_tree().paused = false
		world.menus.close()
		await _wait(0.5)
	p.max_hp = 1000000000.0
	p.hp = 1000000000.0
	var b: Enemy = world.raid.boss
	if natural:

		var all0: = _total()
		var u0: = float(world.meter.get(tag, {}).get("dmg", 0.0))
		var t0: = world.clock
		var shots: = 0
		while world.clock - t0 < 60.0 and world.running:
			await _wait_clock(0.25)
			if p.ov_stage >= GameData.U_OV_STAGES and not p.uniq.has("gale"):
				Uniques.overload_fire(world, p)
				shots += 1
		var u: = float(world.meter.get(tag, {}).get("dmg", 0.0)) - u0
		var all: = _total() - all0
		print("HELGALE natural %s %s: %d R in %.0f s, unique=%s of all=%s (%.0f%%), stage now %d" % [which, p.job2.get("id", "?"), shots, 
			world.clock - t0, Leaderboard.big_digits(u), Leaderboard.big_digits(all), 100.0 * u / maxf(all, 1.0), p.ov_stage])
		get_tree().quit()
		return
	await _wait_clock(10.0)
	p.uniq["ov_t"] = 400.0
	await _wait_clock(0.1)
	b = world.raid.boss
	var before: = b.hp if b != null and is_instance_valid(b) else 0.0
	var all1: = _total()
	var u1: = float(world.meter.get(tag, {}).get("dmg", 0.0))
	print("HELGALE mvp fire stage=%d power=%s boss=%s hp=%s" % [p.ov_stage, p.ov_text, b.id if b != null else "-", Leaderboard.big_digits(before)])
	Uniques.overload_fire(world, p)
	if gif:
		await _record("mvp", 3.2 if which == "hel" else 9.0)
	else:
		for f in 10:
			await _wait_clock(0.25 if which == "hel" else 0.9)
			await _shot("%s_mvp_%02d" % [which, f])
	await _wait_clock(1.5)
	var after: = b.hp if b != null and is_instance_valid(b) else 0.0
	print("HELGALE mvp hp %s -> %s, unique=%s of all=%s" % [Leaderboard.big_digits(before), Leaderboard.big_digits(after), 
		Leaderboard.big_digits(float(world.meter.get(tag, {}).get("dmg", 0.0)) - u1), Leaderboard.big_digits(_total() - all1)])
	get_tree().quit()


func _total() -> float:
	var s: = 0.0
	for k in world.meter:
		s += float(world.meter[k].get("dmg", 0.0))
	return s


func _to_mvp() -> void :
	if not world.running:
		return
	var mvp: = str(world.stage.mvp)
	if world.raid.active():
		if world.raid.state == "portal":
			world.player.position = world.raid.portal_pos
		return
	world.time = maxf(world.time, float(world.stage.mvp_time))
	var events: Array = world.stage.events
	while world._event_index < events.size() and float(events[world._event_index].at) <= world.time + 1.0:
		world._event_index += 1
	if not world.raid.supports(mvp):
		world._run_event({"type": "boss", "mob": mvp})
		return
	world.raid.open_portal(mvp)





func _net_host(port: int) -> void :
	GameData.set_meta("tour_god", true)
	world.autopilot = true
	world.menus.auto_pick = true
	if not await world._net_test_host(["--net-port=%d" % port]):
		print("HGNET host failed")
		return
	for i in 120:
		if world.net.ready_peers().size() >= 1:
			break
		await _wait(0.5)
	print("HGNET host peers=%d" % world.net.ready_peers().size())
	world.set_stage("niflheim")
	world.start_run("mage")
	await _wait(2.0)
	var t0: = Time.get_ticks_msec()
	var fired: = false
	var filled: = false
	var gale_seen: = false
	while world.running and Time.get_ticks_msec() - t0 < 40000:
		await get_tree().process_frame
		for h in world.heroes:
			var want: = "baculum_daemonicum" if h.slot == 0 else "windhawk"
			if not h.effects.has("u_hel" if h.slot == 0 else "u_gale"):
				h.equipment.slots.weapon = Equipment.make(want, 0)
				h.recompute()
			h.hp = h.max_hp
		var t: = (Time.get_ticks_msec() - t0) / 1000.0
		if t > 8.0 and not fired:
			fired = true
			world.player.uniq["ov_t"] = 400.0
			await _wait(0.2)
			print("HGNET host fires hel stage=%d" % world.player.ov_stage)
			Uniques.overload_fire(world, world.player)
		if t > 12.0 and not filled and world.heroes.size() > 1:
			filled = true
			world.heroes[1].uniq["ov_t"] = 400.0
			print("HGNET host guest charge full")
		if world.heroes.size() > 1 and world.heroes[1].uniq.has("gale") and not gale_seen:
			gale_seen = true
			print("HGNET host guest's hurricane up (fired by the guest's R)")
	for h in world.heroes:
		var mine: Dictionary = world.meter_hero[h.slot] if h.slot < world.meter_hero.size() else {}
		print("HGNET host hero=%d u_hel=%s u_gale=%s" % [h.slot, Leaderboard.big_digits(float(mine.u_hel.dmg) if mine.has("u_hel") else 0.0), 
			Leaderboard.big_digits(float(mine.u_gale.dmg) if mine.has("u_gale") else 0.0)])
	world.net.send_end(true)
	await _wait(2.0)




func _net_client() -> void :
	for i in 120:
		if world.running and world.heroes.size() > 1:
			break
		await _wait(0.5)
	print("HGNET guest running=%s heroes=%d slot=%d" % [world.running, world.heroes.size(), world.net.my_slot])
	var p: Player = world.player
	p.equipment.slots.weapon = Equipment.make("windhawk", 0)
	p.recompute()
	var t0: = Time.get_ticks_msec()
	var pressed: = false
	var n: = 0
	var next_shot: = 6.0
	var tornado_max: = 0
	var hel_text: = false
	while world.running and Time.get_ticks_msec() - t0 < 36000:
		await get_tree().process_frame
		var t: = (Time.get_ticks_msec() - t0) / 1000.0
		if not p.effects.has("u_gale"):
			p.equipment.slots.weapon = Equipment.make("windhawk", 0)
			p.recompute()
		if world.heroes[0].ov_text.begins_with("h:"):
			hel_text = true
		if p.ov_stage >= GameData.U_OV_STAGES and not pressed:
			pressed = true
			print("HGNET guest presses R at %.1f s (stage %d, text %s)" % [t, p.ov_stage, p.ov_text])
			world.skill_switch("u_overload")
		var tornados: = 0
		for c in world.fx_root.get_children():
			if c is RoEffect and (c as RoEffect).loop and (c as RoEffect).follow == p:
				tornados += 1
		tornado_max = maxi(tornado_max, tornados)
		if t >= next_shot and n < 120:
			next_shot += 0.15
			await _shot("net_%03d" % n)
			n += 1
	print("HGNET guest saw: host's charge text h:=%s, its own hurricane's effects (max at once)=%d, shots=%d" % [hel_text, tornado_max, n])
