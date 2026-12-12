extends RefCounted











const SIZE: = 40.0
const GROW: = 1.5

const PARTY: = 0.5


const STUN: = 2.5
const STUN_MAX: = 4.0
const LOCK: = 5.0

const SKILL_GAP: = 0.5

const BROKEN_DMG: = 0.3





const SMITH_STUN: = 1.5
const SMITH_GROW: = 1.2
const GOLD: = Color(1.0, 0.85, 0.35)

# [MOD] mod-v34 (PATCH_SYSTEM §40): the boss/mini-boss break FX package in break_fx() is pure
# presentation — a camera-facing ray flash, two ground rings and a burst sprite at
# MVP_FX_PRIORITY, the looping 63-frame "stun" stars (a RoEffect whose per-frame meshes are
# baked on demand, trimmed after 60 s idle and re-baked on the next break), a full-screen hud
# flash and a 0.12 s Engine.time_scale=0.05 hit-stop. None of it is simulation; the stars and
# the priority-13 flats are also the recurring per-break allocation — the break cadence
# (STUN+LOCK = 7.5 s) keeps re-warming what trim_bakes()/clear_flats() evict.
# MOD_STAGGER_QUIET replaces the package with _quiet_break(): the boss tint flash, the two
# break sounds, the camera shake and the ¡ATURDIDO! alert — everything a player needs to know
# the break landed. Insertion-only: the shipped break_fx() body is untouched.
# A/B back to the shipped FX: GameData.set_meta("stagger_fx_on", true).
const MOD_STAGGER_QUIET: = true




const THOR_SPAN: = 8.0
const THOR_TAG: = "thor_bolt"



const THOR_CHAIN_RADIUS: = 6.0
const THOR_CHAIN_MAX: = 8
const THOR_CHAIN_SHARE: = 0.5




const GROW_MIN: = 1.2





const THOR_STORM_MAX: = 3.0
const THOR_STORM_RADIUS: = 9.0
const THOR_STORM_HITS: = 3
const THOR_STORM_GAP: = 0.5
const THOR_STORM_SECS: = 1.0
const DREAM_COLOR: = Color(0.8, 0.6, 1.0)
const THOR_COLOR: = Color(0.5, 0.82, 1.0)


var _of: = {}

var shown: = {}


var _dealt: = {}


func clear() -> void :
	_of.clear()
	shown.clear()
	_dealt.clear()
	_debuff_at.clear()







func on_hit(world: World, src: Player, e: Enemy, amount: float, source: String, tag: String) -> void :
	if src == null or tag == THOR_TAG or source == "poison":
		return
	var bolt: = float(src.effects.get("thor_bolt", 0.0))
	var per: = float(src.effects.get("stagger_hit", 0.0))
	if bolt <= 0.0 and per <= 0.0:
		return


	if not fits(world, e):
		return
	if bolt > 0.0 and e.is_boss:
		var id: = e.get_instance_id()
		if not _dealt.has(id):
			_dealt[id] = {}
		var mine: Dictionary = _dealt[id].get(src.get_instance_id(), {"t0": world.clock, "sum": 0.0})
		mine.sum = float(mine.sum) + maxf(0.0, amount)
		_dealt[id][src.get_instance_id()] = mine
	if per > 0.0 and (source == "basic" or source == "skill"):
		add(world, e, per, "hit:%d:%s" % [src.get_instance_id(), tag])





func _thor(world: World, e: Enemy, src: Player, stun: = 0.0) -> void :
	if src == null or not is_instance_valid(src) or e.dead:
		return
	var secs: = float(src.effects.get("thor_bolt", 0.0))
	var mine = (_dealt.get(e.get_instance_id(), {}) as Dictionary).get(src.get_instance_id())
	if secs <= 0.0 or mine == null:
		return
	var dps: = float(mine.sum) / maxf(THOR_SPAN, world.clock - float(mine.t0))
	if dps <= 0.0:
		return

	var storm: = float(src.effects.get("thor_storm", 0.0))
	var st: Dictionary = _of.get(e.get_instance_id(), {})
	var n: = int(st.get("thor", 0))
	st["thor"] = n + 1
	var k: = minf(THOR_STORM_MAX, 1.0 + storm * n)
	secs *= k
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = THOR_TAG
	world.damage_by = src




	var around: Array = []
	for o in world.enemies:
		if o != e and is_instance_valid(o) and not o.dead and o.prop == "" and o.position.distance_squared_to(e.position) <= THOR_CHAIN_RADIUS * THOR_CHAIN_RADIUS:
			around.append(o)
	around.sort_custom( func(a, b): return a.position.distance_squared_to(e.position) < b.position.distance_squared_to(e.position))
	around = around.slice(0, THOR_CHAIN_MAX)

	var to: Array = around.map( func(o): return o.position)
	thor_fx(world, e, false, to, k)

	if world.net != null and world.net.recording():
		world.net.record(["sgt", world.net.ref_of(e), to, k])
	if src == world.player:
		world.hud.flash(THOR_COLOR, 0.25, 0.12)
	world.damage_enemy(e, dps * secs, Vector3.ZERO, "poison", "neutral", THOR_TAG)
	for o in around:
		if not is_instance_valid(o) or o.dead:
			continue
		world.spawn_fx("lightning", o.position, 0.9, 0.8)
		world.damage_enemy(o, dps * secs * THOR_CHAIN_SHARE, Vector3.ZERO, "poison", "neutral", THOR_TAG)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	if storm > 0.0 and stun > 0.0:
		_storm(world, weakref(e), weakref(src), dps * THOR_STORM_SECS * k, stun)





func _storm(world: World, boss_ref: WeakRef, src_ref: WeakRef, dmg: float, left: float) -> void :
	if left <= 0.0:
		return
	world._own_timer(THOR_STORM_GAP, func():
		var b = boss_ref.get_ref()
		var src = src_ref.get_ref()
		if b == null or src == null or not is_instance_valid(world) or not world.running or (b as Enemy).dead\
		or (b as Enemy).status != "stun":
			return
		var boss: = b as Enemy
		var near: Array = []
		for o in world.enemies:
			if o != boss and is_instance_valid(o) and not o.dead and o.prop == ""\
			and o.position.distance_squared_to(boss.position) <= THOR_STORM_RADIUS * THOR_STORM_RADIUS:
				near.append(o)
		near.shuffle()
		var keep: = [world.damage_tag, world.damage_by]
		world.damage_tag = THOR_TAG
		world.damage_by = src
		for o in near.slice(0, THOR_STORM_HITS):
			arc_fx(world, boss.position, o.position)
			if world.net != null and world.net.recording():
				world.net.record(["sga", boss.position, o.position])
			world.spawn_fx("lightning", o.position, 1.0, 0.9)
			world.damage_enemy(o, dmg, Vector3.ZERO, "poison", "neutral", THOR_TAG)
		world.damage_tag = keep[0]
		world.damage_by = keep[1]
		_storm(world, boss_ref, src_ref, dmg, left - THOR_STORM_GAP))








func thor_fx(world: World, e: Enemy, guest: = false, to: Array = [], k: = 1.0) -> void :
	if e == null or not is_instance_valid(e):
		return
	var at: = e.position
	var big: = e.radius + 1.5
	Vfx.beam_flash(world.fx_root, at, THOR_COLOR, 14.0, 1.1)
	for p in to:
		arc_fx(world, at, p as Vector3)
	if guest:
		return


	world.spawn_fx("lightning", at, 2.0, 1.0)
	for i in 3:
		var off: = Vector3(cos(TAU * i / 3.0 + 0.5), 0, sin(TAU * i / 3.0 + 0.5)) * (big * 0.8)
		world._own_timer(0.07 * (i + 1), func():
			if is_instance_valid(world) and world.running:
				world.spawn_fx("lightning", at + off, 1.2, 0.9))
	Vfx.magic_circle(world.fx_root, at + Vector3(0, 0.05, 0), big * 1.4, Color(THOR_COLOR, 0.7), 1.4, "mvp_rune", 2.4)
	Vfx.ring(world.fx_root, at + Vector3(0, 0.1, 0), big * 2.2, THOR_COLOR, 0.6)
	Vfx.column(world.fx_root, at, THOR_COLOR)
	Vfx.burst(world.fx_root, at + Vector3(0, 1.0, 0), big, Color(0.7, 0.85, 1.0))

	var word: = TranslationServer.translate("Ira de Thor")
	if k > 1.001:
		word += "  x%s" % String.num(k, 1)
	world.side_word(e, word, THOR_COLOR)
	world.play_sound("lightning_crash", 0.0, -1.0, -1.0, false, true)
	world.play_sound("thunder", 0.0, -3.0, -1.0, false, true)






func arc_fx(world: World, from: Vector3, to: Vector3, life: = 0.45, again: = true) -> void :
	if Vfx.hidden():
		return
	var a: = from + Vector3(0, 1.4, 0)
	var b: = to + Vector3(0, 0.7, 0)
	var flat: = (b - a) * Vector3(1, 0, 1)
	if flat.length() < 0.2:
		return
	var side: = flat.normalized().cross(Vector3.UP)
	var n: = clampi(int(flat.length() / 0.7), 4, 14)
	var pts: Array[Vector3] = []
	for i in n + 1:
		var t: = float(i) / n
		var jag: = 0.0 if i == 0 or i == n else randf_range(-0.45, 0.45)
		pts.append(a.lerp(b, t) + side * jag + Vector3(0, randf_range(-0.15, 0.15) if i > 0 and i < n else 0.0, 0))
	var node: = Node3D.new()

	node.set_meta("thor_arc", true)
	world.fx_root.add_child(node)
	for layer in [[1.0, Color(0.35, 0.65, 1.0, 0.85)], [0.45, Color(0.7, 0.9, 1.0, 0.9)], [0.2, Color(1, 1, 1, 1)]]:
		var w: float = layer[0]


		var im: = ImmediateMesh.new()
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		var z: = Color(1, 1, 1, 0)
		for i in n:
			var p0: Vector3 = pts[i]
			var p1: Vector3 = pts[i + 1]
			var c0: = Color(1, 1, 1, 0.0 if i == 0 else 1.0)
			var c1: = Color(1, 1, 1, 0.0 if i + 1 == n else 1.0)
			for v in [[p0 - side * w * 0.5, z], [p0, c0], [p1, c1], [p0 - side * w * 0.5, z], [p1, c1], [p1 - side * w * 0.5, z], 
					[p0, c0], [p0 + side * w * 0.5, z], [p1 + side * w * 0.5, z], [p0, c0], [p1 + side * w * 0.5, z], [p1, c1]]:
				im.surface_set_color(v[1])
				im.surface_add_vertex(v[0])
		im.surface_end()
		var mi: = MeshInstance3D.new()
		mi.mesh = im
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat: = Vfx._material(layer[1])
		mi.material_override = mat
		node.add_child(mi)
		var tw: = mi.create_tween()
		tw.tween_property(mat, "albedo_color:a", mat.albedo_color.a * 0.25, life * 0.2)
		tw.tween_property(mat, "albedo_color:a", mat.albedo_color.a, life * 0.15)
		tw.tween_property(mat, "albedo_color:a", 0.0, life * 0.65)
	var end: = node.create_tween()
	end.tween_interval(life + 0.05)
	end.tween_callback(node.queue_free)
	if again:
		world._own_timer(0.12, func():
			if is_instance_valid(world) and world.running:
				arc_fx(world, from, to, life * 0.8, false))




func fits(world: World, e: Enemy) -> bool:




	if e == null or e.dead or e.prop != "":
		return false
	if not e.is_boss:
		return elite(world, e)



	if world.morroc != null and world.morroc.fighting() and not world.morroc.stagger_ok(e):
		return false
	if world.raid != null and world.raid.epic != null and world.raid.boss == e:
		return str(world.raid.epic.state) == "fight"
	return true






func add(world: World, e: Enemy, duration: float, key: = "", uncapped: = false) -> void :
	if not fits(world, e) or e.status == "stun":
		return

	if world.training and world.training_poise_inf and e.def.get("dummy", false):
		return

	if world.raid != null and world.raid.boss == e and (world.raid.untouchable(e) or (world.raid.has_method("calm") and world.raid.call("calm"))):
		return
	var id: = e.get_instance_id()
	if not _of.has(id):
		var size: = SIZE * (GameData.HELL_STAGGER_ELITE if not e.is_boss else 1.0)
		_of[id] = {"v": 0.0, "max": size * (1.0 + PARTY * maxi(0, world.heroes.size() - 1)), "breaks": 0, "lock": 0.0, "gaps": {}}
	var s: Dictionary = _of[id]
	if world.clock < float(s.lock):
		return
	var src: = world.acting_hero()

	var tag: = "%d|%s" % [src.get_instance_id() if src != null else 0, key if key != "" else str(world.damage_tag)]
	if world.clock < float(s.gaps.get(tag, 0.0)):
		return
	s.gaps[tag] = world.clock + SKILL_GAP
	var longer: = 1.0 + (float(src.effects.get("status_time", 0.0)) if src != null else 0.0)

	var fill: = 1.0 + (float(src.effects.get("wing_fill", 0.0)) if src != null else 0.0)

	if world.encore.on:
		fill *= world.encore.fill_mult(e)
	var awake: = not drowsy(e)
	s.v = minf(float(s.max), float(s.v) + (duration if uncapped else minf(duration, GameData.STATUS_MAX_TIME)) * longer * fill)

	if awake and e.is_boss and src != null and src.effects.has("dream_vuln") and drowsy(e):
		world.side_word(e, TranslationServer.translate("Sueño de Morfeo"), DREAM_COLOR)
		Vfx.ring(world.fx_root, e.position + Vector3(0, 0.1, 0), e.radius + 1.6, DREAM_COLOR, 0.5)
	if float(s.v) < float(s.max):
		_show(world, e, float(s.v) / float(s.max), 0.0)
		return

	var stun: = minf(STUN * longer, STUN_MAX) + (float(src.effects.get("wing_stun", 0.0)) if src != null else 0.0)
	var smith: = src != null and src.forge_on()
	if smith:
		stun += SMITH_STUN
	s.breaks = int(s.breaks) + 1
	s.v = 0.0


	var grow: = maxf(GROW_MIN, GROW - (float(src.effects.get("stagger_grow", 0.0)) if src != null else 0.0))
	s.max = float(s.max) * (minf(grow, SMITH_GROW) if smith else grow)
	s.lock = world.clock + stun + LOCK
	e.set_status("stun", stun)


	if world.raid != null and world.raid.boss == e:
		world.raid.interrupt()
	if e.brain != null:
		e.brain.interrupt()
	_show(world, e, 1.0, stun)
	if smith:
		_forge_break(world, e)
	_yoke_rally(world, e)


	if src != null and src == world.player and not world.training:
		Save.bump("stagger_breaks")
		if int(s.breaks) >= GameData.TITLE_BREAKS and e.def.get("mvp", false) and not world.is_coop() and not src.tampered:
			Save.mark_seen("titles", "thor_hammer")

	if src != null and float(src.effects.get("thor_bolt", 0.0)) > 0.0:
		_thor(world, e, src, stun)


	if src != null and is_instance_valid(src):
		src.on_break(world, e, stun)







func _yoke_rally(world: World, e: Enemy) -> void :
	var on: = false
	for h in world.heroes:
		if h != null and is_instance_valid(h) and h.effects.has("yoke_rally"):
			on = true
			break
	if not on:
		return
	for h in world.heroes:
		if h != null and is_instance_valid(h) and not h.downed:
			h.add_power("yoke_rally", GameData.YOKE_RALLY_TIME)
	world.side_word(e, TranslationServer.translate("¡Yugo!"), Color(1.0, 0.78, 0.35))





func _forge_break(world: World, e: Enemy) -> void :
	var r: = e.radius + 2.4
	world.spawn_fx("black_hammerfall", e.position, 1.7, 1.0)
	Vfx.quake(world.fx_root, e.position, r, Color(1.0, 0.55, 0.15))
	Vfx.strike_circle(world.fx_root, e.position, r * 0.8, GOLD)
	Vfx.column(world.fx_root, e.position, GOLD)
	world.side_word(e, TranslationServer.translate("¡Quiebre de forja!"), Color(1.0, 0.7, 0.3))
	world.play_sound("hammer_fall", 0.1, 0.0, 0.8)
	world.shake(0.3)



const DROWSY: = 0.5
func drowsy(e: Enemy) -> bool:
	var s = _of.get(e.get_instance_id())
	return s != null and float(s.v) >= float(s.max) * DROWSY




func elite(world: World, e: Enemy) -> bool:
	if e == null or e.is_boss or world.training:
		return false

	if e.def.get("elite", false) and pact_elites(world):
		return true


	if world.tower != null:
		return world.tower.hel != null and world.tower.hel.has("elites") and (e.def.get("elite", false) or e.feroz)
	return e.def.get("elite", false) and GameData.hell_level(world.danger) >= 12



static func pact_elites(world: World) -> bool:
	for h in world.heroes:
		if h != null and is_instance_valid(h) and h.effects.has("stagger_elites"):
			return true
	return false






const DEBUFF_GAP: = 3.0
func debuff(world: World, p: Player, e: Enemy, key: String) -> void :
	if p == null or not is_instance_valid(p) or e == null or not is_instance_valid(e):
		return
	var secs: = float(p.effects.get("stagger_debuff", 0.0))
	if secs <= 0.0 or not fits(world, e):
		return
	var at: = "deb:%d:%s:%d" % [p.get_instance_id(), key, e.get_instance_id()]
	if world.clock < float(_debuff_at.get(at, -100.0)):
		return
	_debuff_at[at] = world.clock + DEBUFF_GAP

	var was: = world.damage_by
	world.damage_by = p
	add(world, e, secs, "deb:" + key)
	world.damage_by = was
var _debuff_at: = {}


func _show(world: World, e: Enemy, k: float, stun: float) -> void :
	var was: = float((shown.get(e.get_instance_id(), {}) as Dictionary).get("k", 0.0))
	shown[e.get_instance_id()] = {"k": k, "until": world.clock + stun if stun > 0.0 else 0.0}
	_mark(e, k, stun)
	if stun > 0.0:
		break_fx(world, e, stun)
		_refund(world)

	if world.net != null and world.net.recording() and (stun > 0.0 or absf(k - was) >= 0.04 or k < was):
		world.net.record(["sgb", world.net.ref_of(e), k, stun])




func refill(world: World, e: Enemy) -> void :
	_of.erase(e.get_instance_id())
	_show(world, e, 0.0, 0.0)



func net_set(world: World, e: Enemy, k: float, stun: float) -> void :
	if e == null or not is_instance_valid(e):
		return
	shown[e.get_instance_id()] = {"k": k, "until": world.clock + stun if stun > 0.0 else 0.0}
	_mark(e, k, stun)
	if stun > 0.0:
		break_fx(world, e, stun, true)



static func _mark(e: Enemy, k: float, stun: float) -> void :
	if e.is_boss:
		return
	StatusMarks.set_mark(e, "stagger", StatusMarks.BURN_STEPS if stun > 0.0 else ceili(k * StatusMarks.BURN_STEPS), StatusMarks.BURN_STEPS)






func _refund(world: World) -> void :
	for h in world.heroes:
		if h != null and is_instance_valid(h) and h.effects.has("wing_break_cd"):
			h.refund_cooldowns(float(h.effects.wing_break_cd))




func gauge(world: World, e: Enemy) -> Dictionary:
	var d = shown.get(e.get_instance_id())
	if d == null:


		return {"k": 0.0 if fits(world, e) else -1.0, "broken": false}
	var broken: bool = world.clock < float(d.until)
	if not broken and float(d.until) > 0.0:
		d.k = 0.0
		d.until = 0.0
	return {"k": float(d.k), "broken": broken}








func break_fx(world: World, e: Enemy, stun: float, guest: = false) -> void :
	# [MOD] mod-v34 (PATCH_SYSTEM §40): quiet break — skip the presentation package, keep the
	# informational feedback. GameData.has_meta("stagger_fx_on") is the A/B back to shipped FX.
	if MOD_STAGGER_QUIET and not GameData.has_meta("stagger_fx_on"):
		_quiet_break(world, e, guest)
		return
	var at: = e.position
	var layer: = Vfx.layer
	var dim: = Vfx.dim
	Vfx.dim = 1.0
	if not guest:
		world.fx_layer(GameData.MVP_FX_PRIORITY)
		if e.is_boss:
			Vfx.ray_flash(world.fx_root, at + Vector3(0, 1.4, 0), world.camera.global_basis, GOLD, 2.4)
			Vfx.ring(world.fx_root, at + Vector3(0, 0.06, 0), e.radius + 3.6, Color(1.0, 0.95, 0.7), 0.55)
		Vfx.ring(world.fx_root, at + Vector3(0, 0.06, 0), e.radius + 1.8, GOLD, 0.45)
		Vfx.burst(world.fx_root, at + Vector3(0, 1.0, 0), e.radius + 2.0, GOLD)
	var stars: = RoEffect.spawn(world.fx_root, "stun", at + Vector3(0, e.visual.height() * 0.9, 0), 1.5, e)
	if stars != null:
		stars.loop = true
		world.get_tree().create_timer(stun, false).timeout.connect( func():
			if is_instance_valid(stars):
				stars.queue_free())
	if not guest:
		world.fx_layer(layer)
	Vfx.dim = dim
	e.visual.flash()
	if not guest:
		world.play_sound("guard_block", 0.0, 3.0 if e.is_boss else -3.0, 0.7, false, e.is_boss)
		world.play_sound("stun", 0.0, 2.0 if e.is_boss else -4.0, -1.0, false, e.is_boss)
	if not e.is_boss:
		world.shake(0.15)
		return
	world.shake(0.55)
	world.hud.flash(Color(1.0, 0.97, 0.85), 0.35, 0.22)
	world.hud.alerts.big(TranslationServer.translate("¡ATURDIDO!"), 
		TranslationServer.translate("%s pierde el equilibrio: ¡golpea ahora!") % TranslationServer.translate(str(e.def.name)), GOLD)

	var was: = Engine.time_scale
	if was > 0.2:
		Engine.time_scale = 0.05
		world.get_tree().create_timer(0.12, true, false, true).timeout.connect( func():
			if is_equal_approx(Engine.time_scale, 0.05):
				Engine.time_scale = was)


# [MOD] mod-v34 (PATCH_SYSTEM §40): the informational half of break_fx() — the same feedback
# lines the shipped function plays (boss tint flash, guard_block + stun sounds, camera shake,
# the ¡ATURDIDO! alert), with every Vfx/RoEffect call, the hud flash and the hit-stop removed.
# Mirrors the shipped guest handling: no local sound for guests, alert + shake for everyone.
func _quiet_break(world: World, e: Enemy, guest: bool) -> void :
	e.visual.flash()
	if not guest:
		world.play_sound("guard_block", 0.0, 3.0 if e.is_boss else -3.0, 0.7, false, e.is_boss)
		world.play_sound("stun", 0.0, 2.0 if e.is_boss else -4.0, -1.0, false, e.is_boss)
	if not e.is_boss:
		world.shake(0.15)
		return
	world.shake(0.55)
	world.hud.alerts.big(TranslationServer.translate("¡ATURDIDO!"),
		TranslationServer.translate("%s pierde el equilibrio: ¡golpea ahora!") % TranslationServer.translate(str(e.def.name)), GOLD)
