extends RefCounted















static var _sight: Texture2D




static func gun_tag(p: Player, tag: String) -> bool:
	return p.class_id == "gunslinger" and not tag.begins_with("proc:")\
	and (GameData.GUN_MARK_SKILLS.has(tag.trim_suffix("_x")) or p.is_copy(tag))



static func after_hit(world: World, p: Player, e: Enemy, tag: String) -> void :

	if GameData.has_meta("rebel_off"):
		return

	if e.dead or e.hp <= 0.0 or e.prop != "" or not gun_tag(p, tag):
		return
	mark(world, p, e)



static func on_cast(world: World, p: Player, id: String, dmg: float, reach: float) -> void :
	if GameData.has_meta("rebel_off") or not gun_tag(p, id) or str(world.damage_tag).begins_with("proc:"):
		return

	p.set_meta("gun_cast", int(p.get_meta("gun_cast", 0)) + 1)

	drum_shot(world, p, null, dmg * GameData.DRUM_SKILL_MULT, reach, "skill")
	if world.clock < float(p.get_meta("dragon_tail_at", -100.0)) + GameData.DRAGON_TAIL_GAP:
		return
	if world.nearest_enemy(p.position, reach + 1.0) == null:
		return
	dragon_tail(world, p, dmg)





static func mark(world: World, p: Player, e: Enemy) -> void :
	var marks: = marks_of(world, p)
	var until: = world.clock + GameData.CRIMSON_TIME
	var cast: = int(p.get_meta("gun_cast", 0))


	var cast_id: = "%d:%d" % [p.get_instance_id(), cast]
	if e.is_boss and str(e.get_meta("crimson_cast", "")) != cast_id:
		e.set_meta("crimson_cast", cast_id)
		var was: = int(e.get_meta("crimson_stacks", 0))
		e.set_meta("crimson_stacks", mini(was + 1, GameData.CRIMSON_BOSS_STACKS))
		if was + 1 >= GameData.CRIMSON_BOSS_STACKS and was < GameData.CRIMSON_BOSS_STACKS:
			world.side_word(e, TranslationServer.translate("¡Marcas al máximo!"), GameData.DRAGON_TAIL_COLOR)
	if marks.has(e):
		e.set_meta("crimson_until", until)
		return

	while marks.size() >= GameData.CRIMSON_MAX:
		unmark(marks.pop_front())
	marks.append(e)
	e.set_meta("crimson_until", until)
	e.set_meta("crimson_at", world.clock)
	_sights(world)



static func marks_of(world: World, p: Player) -> Array:
	if not p.has_meta("crimson_marks"):
		p.set_meta("crimson_marks", [])
	var marks: Array = p.get_meta("crimson_marks")
	for i in range(marks.size() - 1, -1, -1):
		var e = marks[i]
		if not is_instance_valid(e) or (e as Enemy).dead:
			marks.remove_at(i)
			continue
		if world.clock >= float((e as Enemy).get_meta("crimson_until", 0.0)):
			unmark(e)
			marks.remove_at(i)
	return marks


static func unmark(e) -> void :
	if not is_instance_valid(e):
		return
	var en: Enemy = e
	en.remove_meta("crimson_until")
	en.remove_meta("crimson_at")
	en.remove_meta("crimson_stacks")
	en.remove_meta("crimson_cast")





static func recoil(world: World, p: Player) -> void :
	if world.clock < float(p.get_meta("recoil_at", -1.0)):
		return
	p.set_meta("recoil_at", world.clock + GameData.REBEL_RECOIL_GAP)
	var thrown: = 0
	for e in world.enemies_in_radius(p.position, GameData.REBEL_RECOIL_RADIUS):
		if e.dead or e.is_boss or e.prop != "":
			continue
		var away: = e.position - p.position
		away.y = 0.0
		if away.length_squared() < 0.01:
			away = Vector3(randf_range(-1.0, 1.0), 0, randf_range(-1.0, 1.0))
		e.shove(away.normalized() * GameData.REBEL_RECOIL_PUSH)
		thrown += 1
	if thrown > 0:
		Vfx.ring(world.fx_root, p.position + Vector3(0, 0.08, 0), GameData.REBEL_RECOIL_RADIUS, Color(1.0, 0.78, 0.35, 0.8), 0.25)
		world.play_sound("desperado", 0.1, -10.0)




static func dragon_tail(world: World, p: Player, dmg: float) -> void :
	var marks: = marks_of(world, p).duplicate()


	var keep: = marks.filter( func(e): return (e as Enemy).is_boss and int((e as Enemy).get_meta("crimson_stacks", 1)) < GameData.CRIMSON_BOSS_STACKS)
	marks = marks.filter( func(e): return not keep.has(e))
	if marks.is_empty():
		return
	p.set_meta("dragon_tail_at", world.clock)
	(p.get_meta("crimson_marks") as Array).assign(keep)
	var r: = GameData.DRAGON_TAIL_RADIUS * sqrt(p.area_mult)
	var blast: = dmg * GameData.DRAGON_TAIL_MULT
	var tag: = world.damage_tag
	var by: = world.damage_by
	var shown: = 0
	for e in marks:
		var en: Enemy = e
		var at: = en.position

		var stacks: = maxi(1, int(en.get_meta("crimson_stacks", 1)))
		var boss: = en.is_boss
		world.damage_tag = "dragon_tail"
		world.damage_by = p


		for o in world.enemies_in_radius(at, r):
			if not o.dead:


				world.damage_enemy(o, blast * (GameData.DRAGON_TAIL_BOSS_MULT / GameData.DRAGON_TAIL_MULT * stacks if boss and o == en else 1.0), 
					Vector3.ZERO, "skill", "fire", "dragon_tail")


		unmark(en)


		if shown < GameData.DRAGON_TAIL_FX:
			shown += 1
			world.spawn_fx("tetravortex/tetra_01_fire_sub_explosion/tetra_01_fire_sub_expn", at + Vector3(0, 0.3, 0), r / 2.2 * (1.0 + 0.15 * (stacks - 1)), 1.0)
		Vfx.ring(world.fx_root, at + Vector3(0, 0.06, 0), r, Color(1.0, 0.3, 0.15, 0.85), 0.3)
	world.damage_tag = tag
	world.damage_by = by
	world.shake(minf(0.5, 0.08 + 0.02 * marks.size()))
	world.play_sound("fire", 0.08, -4.0, 0.8)
	if marks.size() >= 6:
		world.number(p.position + Vector3(0, 2.4, 0), TranslationServer.translate("¡Dragon Tail x%d!") % marks.size(), Color(1.0, 0.4, 0.25), true)








static func drum_shot(world: World, p: Player, target: Enemy, worth: float, reach: float, source: String) -> void :
	if GameData.has_meta("drum_off") or not p.rule_open or str(p.job2.get("id", "")) != "rebellion" or not p.two_weapons():
		return
	var n: = int(p.get_meta("drum", 0)) + 1
	var bank: = float(p.get_meta("drum_bank", 0.0))
	if n >= GameData.DRUM_SHOTS:
		n = 0
		bank += worth * GameData.DRUM_MULT
	p.set_meta("drum", n)
	p.set_meta("drum_bank", bank)
	if bank <= 0.0 or world.clock < float(p.get_meta("drum_at", -100.0)) + GameData.DRUM_GAP:
		return
	p.set_meta("drum_bank", 0.0)
	p.set_meta("drum_at", world.clock)
	p.set_meta("drum_volleys", int(p.get_meta("drum_volleys", 0)) + 1)
	if target == null or not is_instance_valid(target) or target.dead:
		target = world.nearest_enemy(p.position, reach)
	var aim: = (target.position - p.position) * Vector3(1, 0, 1) if target != null else Vector3.ZERO
	var a0: = atan2(aim.x, aim.z) if aim.length_squared() > 0.0001 else randf() * TAU

	world.net.mute += 1
	drum_fx(world, p, a0, reach)
	world.net.mute -= 1
	if world.net.recording():
		world.net.record(["drm", world.net.ref_of(p), a0, reach])
	var step: = TAU / GameData.DRUM_BULLETS
	var half: = GameData.DRUM_WIDTH * 0.5
	var el: = p.basic_element()
	var tag: = world.damage_tag
	var by: = world.damage_by
	world.damage_tag = "drum"
	world.damage_by = p
	var sparks: = 0
	for e in world.enemies_in_radius(p.position, reach + 1.5):
		if e.dead:
			continue
		var rel: = (e.position - p.position) * Vector3(1, 0, 1)
		var d: = rel.length()
		if d > reach + e.radius:
			continue

		if d > e.radius + half:
			var ang: = atan2(rel.x, rel.z) - a0
			var off: = wrapf(ang - roundf(ang / step) * step, - PI, PI)
			if absf(sin(off)) * d > half + e.radius:
				continue
		world.damage_enemy(e, bank, rel.normalized() * 0.8 if d > 0.01 else Vector3.ZERO, source, el, "drum")

		if sparks < GameData.DRUM_SPARKS:
			sparks += 1
			world.sprite_fx("fx_triple", e.position + Vector3(0, 0.7, 0), 0, 0.55)
	world.damage_tag = tag
	world.damage_by = by





static func drum_fx(world: World, p: Player, a0: float, reach: float) -> void :
	if p == null or not is_instance_valid(p) or Vfx.hidden():
		return
	var step: = TAU / GameData.DRUM_BULLETS
	var from: = p.position + Vector3(0, 0.95, 0)
	for i in GameData.DRUM_BULLETS:
		var a: = a0 + step * i
		var dir: = Vector3(sin(a), 0, cos(a))

		_bullet(world, from + dir * 0.9, from + dir * (reach + 1.0), 0.012 * i)
	Vfx.burst(world.fx_root, p.position + Vector3(0, 0.15, 0), 0.9, Color(1.0, 0.85, 0.55))
	Vfx.ring(world.fx_root, p.position + Vector3(0, 0.05, 0), 1.6, Color(1.0, 0.8, 0.5, 0.45), 0.22)
	p.play_attack(Vector3(sin(a0 + PI), 0, cos(a0 + PI)))
	world.play_sound("desperado", 0.06, -6.0)




static func _bullet(world: World, a: Vector3, b: Vector3, wait: float) -> void :
	var dir: = (b - a).normalized()
	var root: = Node3D.new()
	world.fx_root.add_child(root)
	root.global_position = a
	root.look_at(a + dir, Vfx.up_for(dir))
	var mats: Array[StandardMaterial3D] = []
	for part in [[0.05, 1.7, Color(1, 1, 1, 1.0)], [0.17, 2.6, Color(1.0, 0.68, 0.25, 0.75)]]:
		var mi: = MeshInstance3D.new()
		mi.mesh = Vfx.soft_tube()
		var m: = StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		Vfx.soft_line_mat(m)
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.no_depth_test = true
		var c: Color = part[2]
		m.albedo_color = Color(c, c.a * Vfx.dim)
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
		var w: = float(part[0]) * 2.0
		var length: = float(part[1])

		mi.position = Vector3(0, 0, length * 0.5)
		mi.scale = Vector3(w, w, length)
		mats.append(m)
	root.visible = wait <= 0.0
	var fly: = GameData.DRUM_FLY
	var tw: = root.create_tween()
	if wait > 0.0:
		tw.tween_interval(wait)
		tw.tween_callback( func(): root.visible = true)
	tw.tween_property(root, "global_position", b, fly)
	for m in mats:
		tw.parallel().tween_property(m, "albedo_color:a", 0.0, fly * 0.5).set_delay(fly * 0.5)
	tw.tween_callback(root.queue_free)



static func _sights(world: World) -> void :
	if world.has_meta("crimson_sights") and is_instance_valid(world.get_meta("crimson_sights")):
		return
	var s: = Sights.new()
	s.world = world
	s.tex = _sight_texture()
	world.fx_root.add_child(s)
	world.set_meta("crimson_sights", s)




class Sights extends MultiMeshInstance3D:
	const MAX: = 160
	var world: World
	var tex: Texture2D

	func _ready() -> void :
		var quad: = QuadMesh.new()
		quad.size = Vector2.ONE
		var mat: = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.billboard_keep_scale = true
		mat.no_depth_test = true
		mat.render_priority = 12
		mat.albedo_texture = tex

		mat.albedo_color = Color(1, 1, 1, GameData.CRIMSON_ALPHA)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		quad.material = mat
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = quad
		mm.instance_count = MAX
		mm.visible_instance_count = 0
		multimesh = mm
		top_level = true
		cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		custom_aabb = AABB(Vector3(-5000, -50, -5000), Vector3(10000, 100, 10000))

	func _process(_delta: float) -> void :
		if world == null or not is_instance_valid(world):
			return
		var n: = 0
		if not Vfx.hidden():
			for h in world.heroes:
				if not is_instance_valid(h) or not (h as Player).has_meta("crimson_marks"):
					continue
				for e in (h as Player).get_meta("crimson_marks"):
					if n >= MAX or not is_instance_valid(e) or (e as Enemy).dead or not (e as Enemy).has_meta("crimson_until"):
						continue
					var en: Enemy = e
					if world.clock >= float(en.get_meta("crimson_until", 0.0)):
						continue
					var age: = world.clock - float(en.get_meta("crimson_at", 0.0))

					var size: = (GameData.CRIMSON_SIZE_BOSS * (1.0 + 0.12 * (int(en.get_meta("crimson_stacks", 1)) - 1)) if en.is_boss else GameData.CRIMSON_SIZE) * (1.0 + 0.8 * clampf(1.0 - age / 0.18, 0.0, 1.0))
					var at: = en.global_position + Vector3(0, (en.visual.height() if en.visual != null else 1.2) * 0.55, 0)
					multimesh.set_instance_transform(n, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * size), at))
					n += 1
		multimesh.visible_instance_count = n
		transparency = 1.0 - Vfx.dim


static func _sight_texture() -> Texture2D:
	if _sight != null:
		return _sight
	var n: = 64
	var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c: = Vector2(n, n) * 0.5


	var red: = Color(1.0, 0.16, 0.1)
	var rim: = Color(0.12, 0.0, 0.0)
	for y in n:
		for x in n:
			var d: = Vector2(x + 0.5, y + 0.5).distance_to(c)
			var dx: = absf(x + 0.5 - c.x)
			var dy: = absf(y + 0.5 - c.y)


			var ticks: = func(w: float) -> float:
				var best: = 0.0
				for k in 2:
					var perp: = dx if k == 0 else dy
					var along: = dy if k == 0 else dx
					var across: = clampf(w - perp + 0.5, 0.0, 1.0)
					var ends: = smoothstep(8.0 - w, 8.0 - w + 3.0, along) * smoothstep(31.0, 26.0, along)
					best = maxf(best, across * ends)
				return best
			var core: = maxf(clampf(1.0 - absf(d - 21.0) / 2.6, 0.0, 1.0), clampf(1.0 - d / 3.2, 0.0, 1.0))
			core = maxf(core, ticks.call(2.2))
			var edge: = maxf(clampf(1.0 - absf(d - 21.0) / 4.6, 0.0, 1.0), clampf(1.0 - d / 5.0, 0.0, 1.0))
			edge = maxf(edge, ticks.call(3.8))
			if core > 0.0 or edge > 0.0:
				var col: = rim.lerp(red, core)
				img.set_pixel(x, y, Color(col, maxf(core, edge * 0.85)))
	_sight = ImageTexture.create_from_image(img)
	return _sight
