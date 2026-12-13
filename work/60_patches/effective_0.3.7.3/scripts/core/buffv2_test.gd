extends Node












var world: World
var _fails: = 0


func run(p_world: World, args: Array) -> void :
	world = p_world
	await _wait(1.5)
	GameData.set_meta("buff_lv", true)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	GameData.set_meta("silent", true)
	Save.data.settings["damage_numbers"] = false
	world.menus.auto_pick = true
	world.menus.close()
	world.start_run("merchant")
	world.menus.close()
	get_tree().paused = false
	await _wait(0.5)

	world._core_setup()
	if "nocore" in args:
		GameData.set_meta("core_off", true)
		world._core_on = false
	print("BUFFV2 core=%s v2=%s" % [world._core_on, GameData.buff_v2()])
	var p: Player = world.player

	p.crit = 0.0
	var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(3, 0, 0), true)
	e.max_hp = 1000000000000.0
	e.hp = 1000000000000.0
	e.brain = null
	e.element_override = "neutral"
	await _wait(0.3)
	get_tree().paused = true
	var hit: = func() -> float:
		var before: = e.hp
		seed(12345)
		world.damage_by = p
		world.damage_tag = "bash"
		world.damage_enemy(e, 1000.0, Vector3.ZERO, "skill", "neutral", "bash")
		return before - e.hp
	var clean: = func() -> void :
		e.signum_until = 0.0
		e.acid_until = 0.0
		e.signum_by = 0
		e.acid_by = 0
		e.web_until = 0.0
	clean.call()
	var base: float = hit.call()
	var me: = p.get_instance_id()

	e.signum_frail = 0.5
	e.signum_until = world.clock + 99.0
	e.signum_by = me
	_near("signum alone", float(hit.call()) / base, 1.5)
	e.acid_frail = 0.8
	e.acid_until = world.clock + 99.0
	e.acid_by = me
	_near("one hero's: 1 + acid + signum", float(hit.call()) / base, 2.3)
	e.acid_by = me + 1
	_near("two heroes': (1 + acid)(1 + signum)", float(hit.call()) / base, 2.7)
	e.acid_by = 0
	_near("acid of nobody known: summed", float(hit.call()) / base, 2.3)

	clean.call()
	p.effects["melt"] = 0.5
	hit.call()
	_check("plain Meltdown: a skill does not melt", e.acid_until <= world.clock, "until=%.1f clock=%.1f" % [e.acid_until, world.clock])
	p.effects["melt_all"] = 1.0
	hit.call()
	_check("Meltdown EX: a skill melts", e.acid_until > world.clock and is_equal_approx(e.acid_frail, 0.5 * GameData.MELT_V2), "frail=%.3f" % e.acid_frail)
	_check("its caster kept", e.acid_by == me, "by=%d" % e.acid_by)
	clean.call()
	e.is_boss = true
	hit.call()
	_check("Meltdown EX: a boss melts more", is_equal_approx(e.acid_frail, 0.5 * GameData.MELT_V2 * GameData.MELT_X_BOSS), "frail=%.3f" % e.acid_frail)
	e.is_boss = false
	p.effects.erase("melt")
	p.effects.erase("melt_all")

	clean.call()
	var fire0: float = _el_hit(p, e, "fire")
	e.web_until = world.time + 99.0
	e.web_k = GameData.web_mult("spider_web_x", 1)
	_near("web at its cap: x2", _el_hit(p, e, "fire") / fire0, GameData.WEB_FIRE)
	var k150: = GameData.web_mult("spider_web_x", 150)
	e.web_k = k150
	_near("web Nv 150: x%.2f" % k150, _el_hit(p, e, "fire") / fire0, k150)
	_check("web grows past the cap", k150 > GameData.WEB_FIRE + 1.0, "k=%.2f" % k150)

	var q1: = GameData.skill_value("quagmire_x", "acid", 1)
	var q150: = GameData.skill_value("quagmire_x", "acid", 150)
	var s150: = GameData.skill_value("signum_crucis_x", "frail", 150)
	_check("Quagmire EX grows with its level", is_equal_approx(q1, 0.4) and q150 > 2.0, "Nv1=%.2f Nv150=%.2f (Signum EX Nv150 %.2f)" % [q1, q150, s150])
	GameData.remove_meta("buff_lv")

	if not GameData.BUFF_V2_LIVE:
		_check("Quagmire EX as it was without the switch", is_equal_approx(GameData.skill_value("quagmire_x", "acid", 150), 0.4)
			and is_equal_approx(GameData.web_mult("spider_web_x", 150), GameData.WEB_FIRE) and not GameData.evolves("meltdown"), "")
	print("BUFFV2 done fails=%d" % _fails)
	get_tree().paused = false
	get_tree().quit(1 if _fails > 0 else 0)


func _el_hit(p: Player, e: Enemy, el: String) -> float:
	var before: = e.hp
	seed(12345)
	world.damage_by = p
	world.damage_tag = "fire_bolt"
	world.damage_enemy(e, 1000.0, Vector3.ZERO, "skill", el, "fire_bolt")
	return before - e.hp


func _near(what: String, got: float, want: float) -> void :
	_check(what, absf(got - want) < 0.01 * want, "x%.3f (want x%.3f)" % [got, want])


func _check(what: String, ok: bool, detail: String) -> void :
	if not ok:
		_fails += 1
	print("BUFFV2 %s %s  %s" % ["ok  " if ok else "FAIL", what, detail])


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
