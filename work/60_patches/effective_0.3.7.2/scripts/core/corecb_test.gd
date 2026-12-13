extends Node










var world: World
var ok: = true


func run(p_world: World, _args: Array) -> void :
	world = p_world
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.set_setting("onboarded", true)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("mvp_at", 1000000000.0)
	GameData.set_meta("morroc_at", 1000000000.0)
	world.start_run("gunslinger")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p._invuln = 1000000000.0
	print("CORECB core_on=%s" % world._core_on)
	var mob: = func() -> Enemy:
		var e: = world.spawn_enemy("orc_skeleton", p.position + Vector3(2, 0, 0), true)
		e.max_hp = 1e+30
		e.hp = e.max_hp
		return e
	var hit: = func(e: Enemy, source: String, tag: String) -> void :
		world.damage_by = p
		world.damage_tag = tag
		world.damage_enemy(e, 10.0, Vector3.ZERO, source, "neutral", tag)

	var a: Enemy = mob.call()
	hit.call(a, "basic", "basic")
	hit.call(a, "skill", "rule:rebellion")
	hit.call(a, "skill", "proc:hammer_of_god")
	_check("no mark from basic/rule/proc", not World.Rebel.marks_of(world, p).has(a))
	hit.call(a, "skill", "hammer_of_god_x")
	_check("gun skill marks", World.Rebel.marks_of(world, p).has(a))

	p.effects["lg_track"] = 1.0
	var b: Enemy = mob.call()
	hit.call(b, "basic", "basic")
	_check("lg_track: basic no mark", p.lg_mark != b)
	hit.call(b, "skill", "tracking_x")
	_check("lg_track: tracking marks", p.lg_mark == b)
	p.effects.erase("lg_track")

	p.effects["melt"] = 0.3
	var c: Enemy = mob.call()
	hit.call(c, "basic", "basic")
	var until0: = c.acid_until
	var frail0: = c.acid_frail
	_check("melt applied", until0 > world.clock and frail0 > 0.0)
	world.clock += 1.0
	p.effects["melt"] = 0.5
	hit.call(c, "basic", "basic")
	var want: = 0.5 * (GameData.MELT_V2 if GameData.buff_v2() else 1.0)
	_check("melt renewed until=%.2f>%.2f frail=%.3f want=%.3f by=%s" % [c.acid_until, until0, c.acid_frail, want, c.acid_by == p.get_instance_id()], 
		c.acid_until > until0 + 0.5 and is_equal_approx(c.acid_frail, want) and c.acid_by == p.get_instance_id())
	p.effects["melt"] = 0.1
	hit.call(c, "basic", "basic")
	_check("melt keeps the bigger", is_equal_approx(c.acid_frail, want))
	print("CORECB done ok=%s" % ok)
	get_tree().quit()


func _check(what: String, good: bool) -> void :
	print("CORECB %s %s" % ["ok" if good else "FAIL", what])
	ok = ok and good
