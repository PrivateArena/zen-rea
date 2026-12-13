extends RefCounted












const IMP_MAX: = 10
const IMP_EVERY: = 0.5
const IMP_DMG: = 0.06
const CHARGE_PER: = 0.2
const PIERCE_GAP: = 0.2
const SLASH_EVERY: = 0.3
const SLASH_DMG: = 1.2
const SLASH_LEN: = 7.5
const SLASH_W: = 2.4
const SLASH_TILT: = 0.42
const X_EVERY: = 3
const X_MULT: = 2.0
const COL: = Color(0.62, 0.85, 1.0)
const COL_X: = Color(1.0, 0.82, 0.45)


static func on(p: Player) -> bool:
	return p != null and is_instance_valid(p) and str(p.job2.get("id", "")) == "lord_knight"\
	and p.skills.has("peco_riding") and not p.mount().is_empty()


static func stacks(p: Player) -> int:
	return int(p.get_meta("lk_imp", 0))


static func _set_stacks(p: Player, n: int) -> void :
	p.set_meta("lk_imp", clampi(n, 0, IMP_MAX))



static func tick(world: World, p: Player, delta: float) -> void :
	edge_tick(world, p)
	approach_tick(world, p)
	berserk_tick(world, p, delta)
	if not on(p) or p.downed:
		if p.has_meta("lk_imp"):
			p.remove_meta("lk_imp")
		return
	var t: = float(p.get_meta("lk_imp_t", 0.0)) + delta
	if t >= IMP_EVERY:
		t -= IMP_EVERY
		var was: = stacks(p)
		_set_stacks(p, was + (1 if p._moving else -1))
		if stacks(p) == IMP_MAX and was < IMP_MAX:
			world.label_over(p, TranslationServer.translate("¡Ímpetu!"), COL_X)
			world.play_sound("maximize_power", 0.2, -4.0, 1.15)
			Vfx.ring(world.fx_root, p.position + Vector3(0, 0.05, 0), 2.4, COL_X, 0.4)
	p.set_meta("lk_imp_t", t)
	if stacks(p) < IMP_MAX:
		return
	var s: = float(p.get_meta("lk_slash_t", 0.0)) - delta
	if s <= 0.0 and world.any_enemy_near(p.position, SLASH_LEN + 1.5):
		s = SLASH_EVERY
		_slash(world, p)
	p.set_meta("lk_slash_t", s)



static func pierce_hit(world: World, p: Player) -> void :
	if not on(p) or world.clock < float(p.get_meta("lk_pierce_at", -99.0)):
		return
	p.set_meta("lk_pierce_at", world.clock + PIERCE_GAP)
	_set_stacks(p, stacks(p) + 1)



static func mult(p: Player, tag: String) -> float:

	var m: = edge_mult(p)
	var n: = stacks(p)
	if n <= 0:
		return m
	m *= 1.0 + IMP_DMG * n
	if Player.base_skill(tag) == "charge_attack":
		m *= 1.0 + CHARGE_PER * n
	return m



static func _slash(world: World, p: Player) -> void :
	var k: = int(p.get_meta("lk_slash_n", 0))
	p.set_meta("lk_slash_n", k + 1)
	var dir: = p.facing * Vector3(1, 0, 1)
	dir = dir.normalized() if dir.length_squared() > 0.0001 else Vector3.FORWARD
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "aura_blade"
	world.damage_by = p
	if (k + 1) % X_EVERY == 0:

		var c: = p.position + dir * SLASH_LEN * 0.5
		for sgn in [-1.0, 1.0]:
			var d: = dir.rotated(Vector3.UP, sgn * PI * 0.25)
			var from: = c - d * SLASH_LEN * 0.5
			slash_fx(world, from, d, SLASH_LEN, SLASH_W * 1.2, true)
			_lane(world, p, from, d, X_MULT)
		world.spawn_fx("jyumonjikiri", c + Vector3(0, 0.6, 0), 1.5, 1.0)
		Vfx.ray_flash(world.fx_root, c + Vector3(0, 1.0, 0), world.camera.global_basis, COL_X, 0.9)
		world.play_sound("shadow_slash", 0.08, -5.0)
	else:
		var d: = dir.rotated(Vector3.UP, SLASH_TILT * (1.0 if k % 2 == 0 else -1.0))
		slash_fx(world, p.position, d, SLASH_LEN, SLASH_W, false)

		Vfx.arc(world.fx_root, p.position + Vector3(0, 0.7, 0), d, 2.6, 1.3, Color(COL, 0.7))
		_lane(world, p, p.position, d, 1.0)
		world.play_sound("mist_slash", 0.06, -9.0, randf_range(1.0, 1.2))
	world.damage_tag = keep[0]
	world.damage_by = keep[1]


static func _lane(world: World, p: Player, from: Vector3, dir: Vector3, mult: float) -> void :
	var dmg: = p.basic_atk() * SLASH_DMG * mult
	for e in world.enemies_in_radius(from + dir * SLASH_LEN * 0.5, SLASH_LEN * 0.5 + SLASH_W + 1.0):
		if e.dead:
			continue
		var to: Vector3 = (e.position - from) * Vector3(1, 0, 1)
		var along: = to.dot(dir)
		if along < -0.3 or along > SLASH_LEN:
			continue
		if (to - dir * along).length() <= SLASH_W * 0.5 + e.radius:
			world.damage_enemy(e, dmg, dir * 1.2, "skill", p.basic_element(), "aura_blade")




static func draw(p: Player) -> void :
	var n: = stacks(p)
	var ring: Sprite3D = p.get_meta("lk_ring") if p.has_meta("lk_ring") else null
	if n <= 0:
		if ring != null and is_instance_valid(ring):
			ring.queue_free()
		if p.has_meta("lk_ring"):
			p.remove_meta("lk_ring")
		return
	if ring == null or not is_instance_valid(ring):
		ring = Sprite3D.new()
		ring.texture = Vfx.ring_texture()
		ring.shaded = false
		ring.render_priority = 4
		ring.pixel_size = 2.4 / float(ring.texture.get_width())
		ring.rotation_degrees.x = -90.0
		ring.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		p.add_child(ring)
		ring.position = Vector3(0, 0.06, 0)
		p.set_meta("lk_ring", ring)
	var top: = n >= IMP_MAX
	var t: = Time.get_ticks_msec() / 1000.0
	var pulse: = 0.5 + 0.5 * sin(t * (9.0 if top else 4.0))
	var col: = COL_X if top else COL
	ring.modulate = Color(col, (0.2 + 0.05 * n + (0.25 * pulse if top else 0.0)) * Vfx.dim)
	ring.scale = Vector3.ONE * (0.8 + 0.04 * n + (0.08 * pulse if top else 0.0))
	ring.rotation_degrees.y = fmod(t * (220.0 if top else 60.0), 360.0)







static func slash_fx(world: World, from: Vector3, dir: Vector3, length: float, width: float, x: bool) -> void :
	if world.net.recording():
		world.net.record(["ov", "lks", from, dir, length, width, x])
	var at: = from + Vector3(0, 0.15, 0)
	if x:
		var life: = 0.4
		for layer in [[1.0, Color(COL_X, 0.75), false], [0.5, Color(COL_X.lightened(0.4), 0.95), true], [0.16, Color(1, 1, 1, 1.0), true]]:
			var w: float = width * float(layer[0])
			Uniques._ex_band(world, at, dir, length * 0.5, w * 0.15, w, layer[1], layer[2], life)
			Uniques._ex_band(world, at + dir * length * 0.5, dir, length * 0.5, w, w * 0.15, layer[1], layer[2], life)
		Uniques._sparks(world, at + dir * length * 0.9, dir, 0.8, COL_X)
		return
	_crescent(world, at, dir, width, length, Color(COL, 0.85), 1.0, false)
	_crescent(world, at, dir, width, length, Color(COL.lightened(0.5), 1.0), 0.45, true)
	_crescent(world, at, dir, width, length, Color(1, 1, 1, 1.0), 0.16, true)
	world.get_tree().create_timer(0.24, false).timeout.connect( func():
		Uniques._sparks(world, at + dir * length, dir, 0.8, COL))




const SLASH_FLY: = 0.26
static func _crescent(world: World, at: Vector3, dir: Vector3, width: float, travel: float, color: Color, thick: float, additive: bool) -> void :
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half: = 1.15
	var r: = width * 0.6
	var th: = width * 0.28 * thick
	var n: = 14
	var outer: Array[Vector3] = []
	var inner: Array[Vector3] = []
	for i in n + 1:
		var a: = - half + 2.0 * half * i / n
		var taper: = cos(a / half * PI * 0.5)
		outer.append(Vector3(sin(a) * r, 0, cos(a) * r - r * 0.6))
		inner.append(Vector3(sin(a) * (r - th * taper), 0, cos(a) * (r - th * taper) - r * 0.6))
	for i in n:
		for v in [outer[i], outer[i + 1], inner[i + 1], outer[i], inner[i + 1], inner[i]]:
			st.set_color(Color.WHITE)
			st.add_vertex(v)
	var m: = MeshInstance3D.new()
	m.mesh = st.commit()
	var mat: = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = true
	mat.render_priority = 7 if additive else 6
	mat.vertex_color_use_as_albedo = true
	var k: = Vfx.add_k() if additive else 1.0
	mat.albedo_color = Color(color.r * k, color.g * k, color.b * k, color.a * Vfx.dim)
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.fx_root.add_child(m)
	var side: = Vector3.UP.cross(dir).normalized()
	m.global_transform = Transform3D(Basis(side, Vector3.UP, dir), at)
	var tw: = m.create_tween().set_parallel()
	tw.tween_property(m, "global_position", at + dir * travel, SLASH_FLY).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(m, "scale", Vector3.ONE * 1.7, SLASH_FLY).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, SLASH_FLY).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	tw.chain().tween_callback(m.queue_free)
























const PARRY_MAX: = 0.75
const PARRY_MECH: = 0.5
const PULL_RADIUS: = 5.0
const PULL_EVERY: = 0.5
const PULL_FORCE: = 1.5
const PULL_MIN: = 1.6
const PULL_TAUNT: = 1.0


const HOLD_PUSH: = 0.1
const EDGE_MAX: = 10
const EDGE_KEEP: = 6.0
const EDGE_DMG: = 0.02
const EDGE_GUARD: = 0.06
const RIPOSTE_EVERY: = 4
const RIPOSTE_EDGE: = 0.1
const RIPOSTE_AREA: = 3.0
const RIPOSTE_HEAL: = 0.02





const MURA_EDGE_ADD: = 1
const MURA_EDGE_MAX: = 15
const MURA_RIPOSTE_EVERY: = 2
const MURA_LINE: = 9.0
const MURA_LINE_WIDTH: = 1.4
const MURA_LINE_MULT: = 2.0
const MURA_COL: = Color(0.85, 0.3, 0.45)
const EDGE_COL: = Color(0.75, 0.9, 1.0)


static func edge(p: Player) -> int:
	return int(p.get_meta("lk_edge", 0))



static func parry_chance(p: Player, from: Enemy, pierce: bool) -> float:
	var c: = float(p.effects.get("parry", 0.0))
	if c <= 0.0 or not two_handed(p):
		return 0.0
	c = minf(PARRY_MAX, c)



	if pierce:
		c *= PARRY_MECH
	return c




static func parry(world: World, p: Player, from: Enemy, pierce: bool) -> bool:
	var c: = parry_chance(p, from, pierce)
	if c <= 0.0 or randf() >= c:
		return false
	_parried(world, p, from, pierce)
	return true









const APPROACH_REACH: = 2.2
const APPROACH_EACH: = 2.0
const APPROACH_GAP: = 0.25
const APPROACH_PUSH: = 4.0




static func two_handed(p: Player) -> bool:
	if p.equipment == null:
		return false
	if p.equipment.slots.get("weapon") != null and GameData.two_handed(str(p.equipment.slots.weapon.id)):
		return true
	return p.two_weapons() and GameData.two_handed(str(p.equipment.offhand().get("id", "")))


static func approach_tick(world: World, p: Player) -> void :
	var on_now: = float(p.effects.get("parry", 0.0)) > 0.0 and not p.downed and two_handed(p)

	if on_now != p.has_meta("lk_hold"):
		if on_now:
			p.set_meta("lk_hold", true)
		else:
			p.remove_meta("lk_hold")
	if not on_now:
		return

	if world.clock >= float(p.get_meta("lk_pull_at", -99.0)):
		p.set_meta("lk_pull_at", world.clock + PULL_EVERY)
		for e in world.enemies_in_radius(p.position, PULL_RADIUS):
			if e.dead:
				continue


			if e.taunt_vuln <= 0.0 or world.clock >= e.taunt_until:
				e.taunt(p, world.clock + PULL_TAUNT, 0.0)
			var to: = (p.position - e.position) * Vector3(1, 0, 1)
			if not e.is_boss and to.length() > PULL_MIN:
				e.knock += to.normalized() * PULL_FORCE
	if world.clock < float(p.get_meta("lk_guard_at", -99.0)):
		return
	for e in world.enemies_in_radius(p.position, APPROACH_REACH * sqrt(p.area_mult)):
		if e.dead or world.clock < float(e.get_meta("lk_parry_at", -99.0)):
			continue
		e.set_meta("lk_parry_at", world.clock + APPROACH_EACH)
		if randf() >= parry_chance(p, e, false):
			continue
		p.set_meta("lk_guard_at", world.clock + APPROACH_GAP)
		if not e.is_boss:
			e.knock += ((e.position - p.position) * Vector3(1, 0, 1)).normalized() * APPROACH_PUSH
		_parried(world, p, e, false)


		p._retaliate_dodge(world)
		p.aegis_charge(world)
		return





const CREDIT_GAP: = 0.12


static func credit(world: World, p: Player, from: Enemy, pierce: bool) -> void :
	if float(p.effects.get("parry", 0.0)) <= 0.0 or not two_handed(p) or world.clock < float(p.get_meta("lk_credit_at", -99.0)):
		return
	p.set_meta("lk_credit_at", world.clock + CREDIT_GAP)
	_parried(world, p, from, pierce, false)



static func _parried(world: World, p: Player, from: Enemy, pierce: bool, say: = true) -> void :

	if say and world.clock >= float(p.get_meta("lk_pop_at", -99.0)):
		p.set_meta("lk_pop_at", world.clock + 0.6)
		var head: = p.visual.height() if p.visual != null else 1.8
		world.number(p.position + Vector3(0, head + 0.9, 0), "Parry", EDGE_COL, true)
	world.play_sound("guard_block", 0.15, -6.0, 1.35)
	var at: = p.position + Vector3(0, 0.9, 0)
	if from != null and is_instance_valid(from):
		at = p.position.lerp(from.position, 0.45) + Vector3(0, 0.9, 0)
	Vfx.burst(world.fx_root, at, 0.7, EDGE_COL)


	var mura: = p.effects.has("lg_muramasa")
	var cap: = MURA_EDGE_MAX if mura else EDGE_MAX
	var n: = edge(p) if world.clock - float(p.get_meta("lk_edge_at", -99.0)) <= EDGE_KEEP else 0
	var add: = (2 if p.shield > 0.0 and Player.base_skill(p.shield_src) == "endure" else 1) + (MURA_EDGE_ADD if mura else 0)
	var was: = n
	n = mini(cap, n + add)
	p.set_meta("lk_edge", n)
	p.set_meta("lk_edge_at", world.clock)
	if n == cap and was < cap:
		Vfx.ring(world.fx_root, p.position + Vector3(0, 0.05, 0), 2.0, MURA_COL if mura else EDGE_COL, 0.4)
	p.set_meta("lk_parry_n", int(p.get_meta("lk_parry_n", 0)) + 1)



	if p.effects.has("lg_masamune"):
		p._masamune_iai(world)


	var k: = int(p.get_meta("lk_parries", 0)) + 1
	if k >= (MURA_RIPOSTE_EVERY if mura else RIPOSTE_EVERY):
		k = 0
		riposte(world, p, from if mura else null)
	p.set_meta("lk_parries", k)

	if from != null and is_instance_valid(from) and not from.dead and not pierce\
	and randf() < float(p.effects.get("auto_counter", 0.0)) * (GameData.MVP_BLOCK_MULT if bool(from.def.get("mvp", false)) else 1.0)\
	and p.hit_ready("auto_counter"):
		world.auto_counter(p, from)




static func riposte(world: World, p: Player, from: Enemy = null) -> void :
	var r: = RIPOSTE_AREA * sqrt(p.area_mult)
	var dmg: = p.basic_atk() * (1.0 + float(p.effects.get("riposte", 0.0))) * (1.0 + RIPOSTE_EDGE * edge(p))
	var keep: = [world.damage_tag, world.damage_by]

	world.damage_tag = "parrying"
	world.damage_by = p
	for e in world.enemies_in_radius(p.position, r):
		if e.dead:
			continue
		var away: = ((e.position - p.position) * Vector3(1, 0, 1)).normalized()
		world.damage_enemy(e, dmg, away * 3.0, "basic", p.basic_element(), "parrying")
	world.damage_tag = keep[0]
	world.damage_by = keep[1]

	p.heal(p.max_hp * RIPOSTE_HEAL, world, true, "parrying")
	var to: = p.facing * Vector3(1, 0, 1)
	to = to.normalized() if to.length_squared() > 0.0001 else Vector3.FORWARD
	p.play_attack(to)
	Vfx.arc(world.fx_root, p.position + Vector3(0, 0.6, 0), to, r, TAU, Color(EDGE_COL, 0.75))
	Vfx.ring(world.fx_root, p.position + Vector3(0, 0.05, 0), r, Color(1, 1, 1), 0.3)
	world.spawn_fx("autocounter", p.position, 1.4, 1.0)
	world.play_sound("auto_counter", 0.1, -3.0)
	world.label_over(p, "Riposte", EDGE_COL)
	if p.effects.has("lg_muramasa"):
		_muramasa_cut(world, p, from, dmg * MURA_LINE_MULT)




static func _muramasa_cut(world: World, p: Player, from: Enemy, dmg: float) -> void :
	var way: = p.facing * Vector3(1, 0, 1)
	if from != null and is_instance_valid(from) and not from.dead:
		way = (from.position - p.position) * Vector3(1, 0, 1)
	way = way.normalized() if way.length_squared() > 0.0001 else Vector3.FORWARD
	var reach: = MURA_LINE * sqrt(p.area_mult)
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "lg_muramasa"
	world.damage_by = p
	for e in world.enemies_in_radius(p.position + way * reach * 0.5, reach * 0.5 + MURA_LINE_WIDTH):
		if e.dead:
			continue
		var rel: = (e.position - p.position) * Vector3(1, 0, 1)
		var along: = rel.dot(way)
		if along < -0.5 or along > reach or (rel - way * along).length() > MURA_LINE_WIDTH:
			continue
		world.damage_enemy(e, dmg, way * 4.0, "basic", p.basic_element(), "lg_muramasa")
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	Vfx.strike_line(world.fx_root, p.position, way, reach, 1.2, MURA_COL)
	world.play_sound("bowling", 0.1, -6.0, 0.85)




static func edge_mult(p: Player) -> float:
	return 1.0 + EDGE_DMG * edge(p)





static func edge_taken(p: Player) -> float:
	return 1.0 - EDGE_GUARD * mini(edge(p), EDGE_MAX)



static func edge_tick(world: World, p: Player) -> void :
	if p.has_meta("lk_edge") and world.clock - float(p.get_meta("lk_edge_at", -99.0)) > EDGE_KEEP:
		p.remove_meta("lk_edge")
		p.set_meta("lk_parries", 0)




static func draw_edge(p: Player) -> void :
	var n: = edge(p)
	var nodes: Array = p.get_meta("lk_edge_nodes") if p.has_meta("lk_edge_nodes") else []
	while nodes.size() > n:
		var s = nodes.pop_back()
		if is_instance_valid(s):
			s.queue_free()
	while nodes.size() < n:
		var s: = Sprite3D.new()
		s.texture = RoAssets.radial(Color.WHITE, 64)
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.shaded = false
		s.no_depth_test = true
		s.render_priority = 20
		s.pixel_size = 0.9 / 64.0
		s.scale = Vector3(0.45, 1.6, 1.0)
		p.add_child(s)
		nodes.append(s)
	if nodes.is_empty():
		if p.has_meta("lk_edge_nodes"):
			p.remove_meta("lk_edge_nodes")
		return
	p.set_meta("lk_edge_nodes", nodes)
	var t: = Time.get_ticks_msec() / 1000.0
	var h: = p.visual.height() if p.visual != null else 1.6
	var top: = n >= EDGE_MAX
	for i in nodes.size():
		var s: Sprite3D = nodes[i]
		var a: = - t * (2.4 if top else 1.6) + TAU * i / float(EDGE_MAX)
		s.position = RoVisual.lift + Vector3(cos(a) * 0.95, h * 0.45, sin(a) * 0.95)
		s.modulate = Color(Color(1, 1, 1) if top else EDGE_COL, 0.9 * Vfx.dim)












static func two_hand_swing(world: World, p: Player, target: Enemy, power: float) -> void :
	var share: = float(p.effects.get("th_share", 0.0))
	if share <= 0.0:
		return
	if target == null or not is_instance_valid(target) or target.dead:
		target = world.nearest_enemy(p.position, 3.0)
	if target != null:
		var keep: = [world.damage_tag, world.damage_by]
		world.damage_tag = "two_hand_mastery"
		world.damage_by = p
		world.damage_enemy(target, p.basic_atk() * power * share, Vector3.ZERO, "basic", p.basic_element(), "two_hand_mastery")
		world.damage_tag = keep[0]
		world.damage_by = keep[1]
	if float(p.effects.get("parry", 0.0)) > 0.0 and two_handed(p) and world.clock >= float(p.get_meta("lk_th_parry_at", -99.0)) and randf() < float(p.effects.get("th_parry", 0.0)):
		p.set_meta("lk_th_parry_at", world.clock + GameData.TH_PARRY_GAP)
		_parried(world, p, target if target != null and is_instance_valid(target) else null, false, false)








static func berserk_k(p: Player) -> float:
	if p == null or not is_instance_valid(p) or p.downed or float(p.effects.get("berserk_aspd", 0.0)) <= 0.0:
		return 0.0
	return 1.0 if p.powers.has("lk_frenzy") else 0.0



static func berserk_aspd(p: Player) -> float:
	var a: = float(p.effects.get("berserk_aspd", 0.0))
	return a * berserk_k(p) if a > 0.0 else 0.0







static func berserk_tick(world: World, p: Player, delta: float) -> void :
	if float(p.effects.get("berserk_aspd", 0.0)) <= 0.0 or p.downed or p.hp <= 0.0 or not world.running or world.town != null:
		return
	if not world.any_enemy_near(p.position, GameData.BERSERK_RANGE):
		return
	var was: = p.powers.has("lk_frenzy")
	p.powers["lk_frenzy"] = GameData.BERSERK_HOLD
	if not was:
		p.recompute()
		p.hp = minf(p.hp, p.max_hp)



static func draw_berserk(p: Player) -> void :
	var k: = berserk_k(p)
	var glow: Sprite3D = p.get_meta("lk_bers") if p.has_meta("lk_bers") else null
	if k <= 0.02:
		if glow != null and is_instance_valid(glow):
			glow.queue_free()
		if p.has_meta("lk_bers"):
			p.remove_meta("lk_bers")
		return
	if glow == null or not is_instance_valid(glow):
		glow = Sprite3D.new()
		glow.texture = RoAssets.radial(Color.WHITE, 64)
		glow.shaded = false
		glow.render_priority = 3
		glow.pixel_size = 2.6 / 64.0
		glow.rotation_degrees.x = -90.0
		glow.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		p.add_child(glow)
		glow.position = Vector3(0, 0.05, 0)
		p.set_meta("lk_bers", glow)
	var pulse: = 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * (3.0 + 5.0 * k))
	glow.modulate = Color(1.0, 0.2, 0.15, (0.12 + 0.3 * k + 0.08 * pulse * k) * Vfx.dim)
	glow.scale = Vector3.ONE * (0.8 + 0.35 * k)




static func spear_cast(world: World, p: Player) -> void :
	var n: = spear_stacks(world, p)
	p.set_meta("lk_spear", mini(GameData.SPEAR_STACK_MAX, n + 1))
	p.set_meta("lk_spear_at", world.clock)


static func spear_stacks(world: World, p: Player) -> int:
	if world.clock - float(p.get_meta("lk_spear_at", -99.0)) > GameData.SPEAR_STACK_TIME:
		return 0
	return int(p.get_meta("lk_spear", 0))







static func spear_mult(world: World, p: Player, tag: String) -> float:
	var n: = spear_stacks(world, p)
	if n <= 0:
		return 1.0
	var sk: Dictionary = GameData.SKILLS.get(tag.trim_prefix("proc:").get_slice("@", 0), {})
	var m: = 1.0
	if not tag.begins_with("proc:") and not sk.is_empty():
		m *= 1.0 + float(p.effects.get("spear_conc", 0.0)) * n
	if bool(sk.get("lance", false)):
		m *= 1.0 + float(p.effects.get("spear_stack", 0.0)) * n
	return m






static func aura_skill_mult(p: Player, tag: String) -> float:
	var a: = float(p.effects.get("aura_blade", 0.0))
	if a <= 0.0 or tag.begins_with("proc:"):
		return 1.0
	var sk: Dictionary = GameData.SKILLS.get(tag.get_slice("@", 0), {})
	if sk.is_empty() or bool(sk.get("lance", false)) or str(sk.get("type", "")) in ["passive", "buff"]:
		return 1.0
	return 1.0 + a * GameData.AURA_SKILL_SHARE
