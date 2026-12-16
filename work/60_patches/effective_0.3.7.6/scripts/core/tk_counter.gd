extends RefCounted



















const PARRY_MAX: = 0.75
const PARRY_MECH: = 0.5
const APPROACH_REACH: = 2.2
const APPROACH_EACH: = 2.0
const APPROACH_GAP: = 0.5
const APPROACH_PUSH: = 3.5
const SCAN_EVERY: = 0.1
const COUNTER_REACH: = 4.0
const KI_MAX: = 10
const KI_KEEP: = 8.0
const KI_DMG: = 0.05
const SPLASH_R: = 2.0
const SPLASH: = 0.5
const PERFECT_MULT: = 2.5
const PERFECT_R: = 4.5
const PERFECT_GUARD: = 0.8
const ROUND_GUARD: = 1.5
const POP_GAP: = 0.9
const COL: = Color(1.0, 0.86, 0.4)
const COL_PERFECT: = Color(1.0, 0.72, 0.2)



static func chance(p: Player, pierce: bool) -> float:
	if not p.skills.has("counter_kick"):
		return 0.0
	var c: = GameData.skill_value("counter_kick", "stance_chance", int(p.skills.counter_kick.level)) + float(p.effects.get("stance", 0.0))
	c = minf(PARRY_MAX, c)
	if pierce:
		c *= PARRY_MECH
	return c



static func guarded(world: World, p: Player) -> bool:
	return world.clock < float(p.get_meta("tk_guard_until", -99.0))



static func ki(world: World, p: Player) -> int:
	if p.has_meta("net_ki"):
		return int(p.get_meta("net_ki"))
	if world.clock - float(p.get_meta("tk_ki_at", -99.0)) > KI_KEEP:
		return 0
	return int(p.get_meta("tk_ki", 0))



static func parry(world: World, p: Player, from: Enemy, pierce: bool) -> bool:
	if guarded(world, p):
		p.remove_meta("tk_guard_until")
	elif randf() >= chance(p, pierce):
		return false
	parried(world, p, from)
	return true




static func approach_tick(world: World, p: Player) -> void :
	if p.downed or p.hp <= 0.0 or p.powers.has("oath_silence"):
		return
	var guard: = guarded(world, p)
	if not guard and not p.skills.has("counter_kick"):
		return
	if world.clock < float(p.get_meta("tk_scan_at", -99.0)):
		return
	p.set_meta("tk_scan_at", world.clock + SCAN_EVERY)
	if world.clock < float(p.get_meta("tk_parry_at", -99.0)):
		return
	for e in world.enemies_in_radius(p.position, APPROACH_REACH * sqrt(p.area_mult)):
		if e.dead or e.prop != "" or world.clock < float(e.get_meta("tk_parry_at", -99.0)):
			continue
		e.set_meta("tk_parry_at", world.clock + APPROACH_EACH)
		if guard:
			p.remove_meta("tk_guard_until")
		elif randf() >= chance(p, false):
			continue
		p.set_meta("tk_parry_at", world.clock + APPROACH_GAP)
		if not e.is_boss:
			e.knock += ((e.position - p.position) * Vector3(1, 0, 1)).normalized() * APPROACH_PUSH
		parried(world, p, e)
		p._retaliate_dodge(world)
		p.aegis_charge(world)
		return




static func parried(world: World, p: Player, from: Enemy) -> void :
	var at: = p.position + Vector3(0, 0.9, 0)
	if from != null and is_instance_valid(from):
		at = p.position.lerp(from.position, 0.5) + Vector3(0, 0.9, 0)
	var keep: = world.hero_fx_begin(p)
	Vfx.burst(world.fx_root, at, 0.8, COL)
	world.spawn_fx("hit", at, 0.8, 0.9)
	world.play_sound("guard_block", 0.12, -5.0, 1.45)

	if world.clock >= float(p.get_meta("tk_pop_at", -99.0)):
		p.set_meta("tk_pop_at", world.clock + POP_GAP)
		p._defense_pop(world, tr_parry(), COL)
	world.hero_fx_end(keep)

	p.set_meta("tk_parries", int(p.get_meta("tk_parries", 0)) + 1)
	Uniques.bulwark_gain(world, p, "guard")
	if not p.skills.has("counter_kick"):
		return
	var n: = ki(world, p) + 1
	p.set_meta("tk_ki_at", world.clock)
	var alive: = from != null and is_instance_valid(from) and not from.dead

	var near: Enemy = from if alive and p.position.distance_to(from.position) <= COUNTER_REACH else world.nearest_enemy(p.position, COUNTER_REACH)
	if n >= KI_MAX:
		p.set_meta("tk_ki", 0)
		kick(world, p, near, true)
		return
	p.set_meta("tk_ki", n)

	if n >= KI_MAX - 3:
		keep = world.hero_fx_begin(p)
		Vfx.ring(world.fx_root, p.position + Vector3(0, 0.06, 0), 1.2 + 0.2 * (n - KI_MAX + 3), Color(COL_PERFECT, 0.8), 0.3)
		world.hero_fx_end(keep)
	if near != null and p.hit_ready("counter_kick"):
		kick(world, p, near, false)

	if alive and not from.dead and randf() < float(p.effects.get("auto_counter", 0.0)) * (GameData.MVP_BLOCK_MULT if bool(from.def.get("mvp", false)) else 1.0)\
	and p.hit_ready("auto_counter"):
		world.auto_counter(p, from)



static func tr_parry() -> String:
	return TranslationServer.translate("Parada")




static func kick(world: World, p: Player, target: Enemy, perfect: bool) -> void :
	if p.powers.has("oath_silence") or not p.skills.has("counter_kick"):
		return
	if target == null and not perfect:
		return
	var by: = world.damage_by
	var tag: = world.damage_tag
	if target != null:
		p.set_meta("kick_target", target)
	if perfect:
		p.set_meta("tk_perfect", true)
	var keep: = world.hero_fx_begin(p)
	world._stance_sign(p, "tk_ready_counter")
	if Skills.cast(world, p, "counter_kick", int(p.skills.counter_kick.level), "stance") and not perfect:
		p._double_cast("counter_kick", world, "stance")
	p.kick_landed(world)
	if p.has_uniq:
		Uniques.on_kick(world, p)
	world.hero_fx_end(keep)
	p.remove_meta("kick_target")
	p.remove_meta("tk_perfect")
	world.damage_by = by
	world.damage_tag = tag



static func hit(world: World, p: Player, s: Dictionary, target: Enemy, dir: Vector3, dmg: float, el: String) -> void :
	if p.has_meta("tk_perfect"):
		_perfect(world, p, s, dmg, el)
		return
	dmg *= 1.0 + KI_DMG * ki(world, p)
	var before: = p.crit
	p.crit = 1.0
	world.damage_enemy(target, dmg, dir * float(s.knock), "skill", el)
	p.crit = before

	var at: = target.position
	var r: = SPLASH_R * sqrt(p.area_mult)
	for e in world.enemies_in_radius(at, r):
		if e != target and not e.dead:
			world.damage_enemy(e, dmg * SPLASH, ((e.position - at) * Vector3(1, 0, 1)).normalized() * 3.0, "skill", el)
	world.spawn_fx("hit", at + Vector3(0, 0.7, 0), 1.3, 1.0)
	Vfx.burst(world.fx_root, at + Vector3(0, 0.5, 0), 1.4, s.color)
	Vfx.air_impact(world.fx_root, at + Vector3(0, 0.8, 0), dir, 1.6)
	Vfx.ring(world.fx_root, at + Vector3(0, 0.05, 0), r, Color(s.color, 0.7), 0.25)
	world.shake(0.12)





static func _perfect(world: World, p: Player, s: Dictionary, dmg: float, el: String) -> void :
	var r: = PERFECT_R * sqrt(p.area_mult)
	var big: = dmg * PERFECT_MULT * (1.0 + KI_DMG * KI_MAX)
	p._invuln = maxf(p._invuln, PERFECT_GUARD)
	p.set_meta("tk_perfects", int(p.get_meta("tk_perfects", 0)) + 1)
	Skills._spin(p)

	var head: = p.visual.height() if p.visual != null else 1.8
	world.number(p.position + Vector3(0, head + 1.4, 0), TranslationServer.translate("¡Contraataque perfecto!"), COL_PERFECT, true, true, false, 1.0, false, true, false, "", 1.9)
	world.play_sound("tk_power", 0.0, -1.0)
	world.play_sound("auto_counter", 0.05, -3.0, 0.8)
	world.shake(0.6)
	var c: = p.position
	Vfx.column(world.fx_root, c, COL_PERFECT)
	Vfx.burst(world.fx_root, c + Vector3(0, 0.6, 0), r * 0.55, COL_PERFECT)
	Vfx.ring(world.fx_root, c + Vector3(0, 0.06, 0), r, Color(1, 1, 1, 0.9), 0.35)
	Vfx.ring(world.fx_root, c + Vector3(0, 0.06, 0), r * 0.7, Color(COL_PERFECT, 0.9), 0.45)
	for i in 6:
		Vfx.arc(world.fx_root, c, Vector3(1, 0, 0).rotated(Vector3.UP, TAU * i / 6.0), r, 1.2, Color(COL, 0.85))
	var n: = 0
	for e in world.enemies_in_radius(c, r):
		if e.dead:
			continue
		var away: = ((e.position - c) * Vector3(1, 0, 1)).normalized()
		world.damage_enemy(e, big, away * 9.0, "skill", el)
		if n < 8:
			world.spawn_fx("hit", e.position + Vector3(0, 0.6, 0), 1.0, 1.0)
		n += 1

	world._own_timer(0.14, func():
		if not world.hero_valid(p):
			return
		var k: = world.hero_fx_begin(p)
		Vfx.ring(world.fx_root, p.position + Vector3(0, 0.06, 0), r * 1.15, Color(COL_PERFECT, 0.6), 0.5)
		Vfx.burst(world.fx_root, p.position + Vector3(0, 0.4, 0), r * 0.4, Color(1, 1, 1))
		world.hero_fx_end(k)
		world.shake(0.35))



static func round_guard(world: World, p: Player) -> void :
	p.set_meta("tk_guard_until", world.clock + ROUND_GUARD)
	var keep: = world.hero_fx_begin(p)
	Vfx.ring(world.fx_root, p.position + Vector3(0, 0.06, 0), 1.1, Color(COL, 0.75), 0.3)
	world.hero_fx_end(keep)



static func ki_tick(world: World, p: Player) -> void :
	if p.has_meta("tk_ki") and world.clock - float(p.get_meta("tk_ki_at", -99.0)) > KI_KEEP:
		p.remove_meta("tk_ki")
