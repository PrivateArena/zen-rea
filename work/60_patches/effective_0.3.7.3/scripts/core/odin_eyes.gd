extends RefCounted















const FX_EYE: = "npc_cane_of_evil_eye/npc_cane_of_evil_eye/npc_cane_of_evil_eye"
const FX_OPEN: = "npc_cane_of_evil_eye/npc_cane_of_evil_eye/npc_cane_of_evil_eye_start"
const FX_SHUT: = "npc_cane_of_evil_eye/npc_cane_of_evil_eye/npc_cane_of_evil_eye_end"
const FX_BURST: = "npc_cane_of_evil_eye/npc_cane_of_evil_eye_hit/npc_cane_of_evil_eye_hit"
const RED: = Color(1.0, 0.42, 0.18)

const LOOK_K: = GameData.HELL_EYE_SIZE / 2.2

var world: World

var eyes: Array = []

var _t: = 0.0
var _next_id: = 0
var _sync: = 0.0

var haste_n: = 0
var haste_t: = 0.0

var haste: = 1.0


var gaze_end: = 0.0


var _held: = false
var _held_sync: = 0.0

var _gfx: = {}
var _arrows: = {}
var _layer: CanvasLayer


func _init(p_world: World) -> void :
	world = p_world


func reset() -> void :
	_t = GameData.HELL_EYE_FIRST
	_sync = 0.0
	haste_n = 0
	haste_t = 0.0
	haste = 1.0
	gaze_end = 0.0
	_held = false
	_held_sync = 0.0
	eyes.clear()
	_clear_all_gfx()





func tick(delta: float, quiet: bool, fog_on: bool, fog_in: float) -> void :




	var held: = not quiet and eyes.is_empty() and gaze() > 0\
	and (fog_on or (_t <= 0.0 and fog_in <= GameData.HELL_EYE_TIME + 2.0))
	if held:
		gaze_end += delta
		_held_sync -= delta
		if _held_sync <= 0.0:
			_held_sync = 1.0
			_send(["hz", "gaze", gaze(), gaze_left()])
	elif _held:
		_held_sync = 0.0
		if gaze() > 0:
			_send(["hz", "gaze", gaze(), gaze_left()])
	_held = held
	if haste_t > 0.0 and not held:
		haste_t -= delta
		if haste_t <= 0.0:
			haste_n = 0
			_set_haste()
			world.party_announce(tr("La mirada de Odín se aparta"), Color(1.0, 0.75, 0.5), tr("Los monstruos vuelven a su paso"))
	if quiet or fog_on:

		if not eyes.is_empty():
			for e in eyes:
				_shut_look(int(e.id), e.at, false)
			eyes.clear()
			_send(["hz", "eyes", []])
		return
	if eyes.is_empty():
		_t -= delta

		if _t <= 0.0 and fog_in > GameData.HELL_EYE_TIME + 2.0:
			_open()
		return
	var heroes: = world.heroes.filter( func(h): return is_instance_valid(h) and not h.downed)
	for e in eyes.duplicate():
		var inside: = heroes.filter( func(h): return _flat(h.position, e.at) <= GameData.HELL_EYE_SIZE).size()
		e.fill = float(e.fill) + delta * inside
		e.t = float(e.t) - delta
		if float(e.fill) >= GameData.HELL_EYE_BREAK:
			_end(e, true)
		elif float(e.t) <= 0.0:
			_end(e, false)
	if eyes.is_empty():
		_t = GameData.HELL_EYE_EVERY * randf_range(0.9, 1.1)
		return
	_sync -= delta
	if _sync <= 0.0:
		_sync = 0.4
		_send(_state(), false)


func _open() -> void :
	var standing: = world.heroes.filter( func(h): return is_instance_valid(h) and not h.downed)
	var n: = clampi(standing.size(), 1, GameData.HELL_EYE_MAX)
	var mid: = _party_center(standing)
	var base: = randf() * TAU
	for i in n:
		var at: = Vector3.INF
		if world.map != null:

			for tries in 6:
				var a: = base + TAU * (float(i) / n) + randf_range(-0.6, 0.6)
				var r: = randf_range(GameData.HELL_EYE_NEAR, GameData.HELL_EYE_FAR)
				var p: Vector3 = mid + Vector3(cos(a), 0, sin(a)) * r
				if world.map.is_walkable(p):
					at = p
					break
			if at == Vector3.INF:
				at = world.map.find_point_around(mid, GameData.HELL_EYE_NEAR, GameData.HELL_EYE_FAR)
			if at == Vector3.INF:
				at = world.map.random_point_around(mid, GameData.HELL_EYE_NEAR)
		else:
			at = mid + Vector3(GameData.HELL_EYE_NEAR, 0, 0)
		_next_id += 1
		eyes.append({"id": _next_id, "at": _ground(at), "t": GameData.HELL_EYE_TIME, "fill": 0.0})
	world.party_announce(tr("Se abren los Ojos de Odín") if n > 1 else tr("Se abre un Ojo de Odín"), RED, 
		tr("Párate en su círculo para romperlo antes de que estalle"))
	world.play_sound("warning", 0.2, -4.0)
	_send(_news())
	_sync_look()



func _end(e: Dictionary, broke: bool) -> void :
	eyes.erase(e)
	var at: Vector3 = e.at
	if broke:

		for m in world.enemies_in_radius(at, GameData.HELL_EYE_SIZE * 2.5):
			if not m.is_boss and not m.dead:
				m.knock = ((m.position - at) * Vector3(1, 0, 1)).normalized() * 20.0
		for h in world.heroes:
			if is_instance_valid(h) and not h.downed and _flat(h.position, at) <= GameData.HELL_EYE_SIZE + 0.5:
				world.label_over(h, tr("¡Ojo roto!"), Color(1.0, 0.85, 0.5))
	else:
		_gaze_up()
		haste_t = GameData.HELL_EYE_RAGE
		_set_haste()
		world.party_announce(tr("¡Un Ojo de Odín estalló!"), RED, 
			tr("Mirada de Odín: los monstruos corren un %d%% más y recibes un %d%% más de daño durante %d s") % [roundi((haste - 1.0) * 100.0), 
				roundi(GameData.HELL_EYE_GAZE * gaze() * 100.0), roundi(GameData.HELL_EYE_RAGE)])
	_send(["hz", "eyeend", int(e.id), at, broke])
	_end_look(int(e.id), at, broke)


func _set_haste() -> void :
	haste = 1.0 + GameData.HELL_EYE_HASTE * haste_n



func _gaze_up() -> void :
	haste_n = mini(gaze() + 1, GameData.HELL_EYE_HASTE_MAX)
	gaze_end = world.clock + GameData.HELL_EYE_RAGE



func gaze() -> int:
	return haste_n if world.clock < gaze_end else 0



func gaze_left() -> float:
	return maxf(0.0, gaze_end - world.clock)




func _news() -> Array:
	return ["hz", "eyes", eyes.map( func(e): return [int(e.id), e.at, float(e.t), float(e.fill)])]


func _state() -> Array:
	return ["hz", "eyest", eyes.map( func(e): return [int(e.id), float(e.t), float(e.fill)])]




func catch_up() -> Array:
	var out: Array = [_news()] if not eyes.is_empty() else []
	if gaze() > 0:
		out.append(["hz", "gaze", gaze(), gaze_left()])
	return out



func net_promote() -> void :
	_t = maxf(_t, GameData.HELL_EYE_EVERY * 0.5)
	for e in eyes:
		_next_id = maxi(_next_id, int(e.id))


	haste_n = gaze()
	haste_t = gaze_left()
	_set_haste()
	_send(_news())



func net_event(ev: Array) -> void :
	match str(ev[1]):
		"eyes":
			var list: Array = []
			for a in ev[2]:
				list.append({"id": int(a[0]), "at": a[1], "t": float(a[2]), "fill": float(a[3])})
			for id in _gfx.keys():
				if not list.any( func(e): return int(e.id) == int(id)):
					_shut_look(int(id), _gfx[id].at, false)
			eyes = list
			_sync_look()
		"eyest":
			for a in ev[2]:
				for e in eyes:
					if int(e.id) == int(a[0]):
						e.t = float(a[1])
						e.fill = float(a[2])
		"gaze":
			haste_n = int(ev[2])
			gaze_end = world.clock + float(ev[3])
		"eyeend":
			eyes = eyes.filter( func(e): return int(e.id) != int(ev[2]))

			if not bool(ev[4]):
				_gaze_up()
			_end_look(int(ev[2]), ev[3], bool(ev[4]))


func _send(ev: Array, reliable: = true) -> void :
	if world.net == null or not world.net.recording():
		return
	if reliable and world.net.has_method("hell_event"):
		world.net.call("hell_event", ev)
	else:
		world.net.record(ev)





func _sync_look() -> void :
	if world.fx_root == null:
		return
	for e in eyes:
		var id: = int(e.id)
		if _gfx.has(id):
			continue
		var at: Vector3 = e.at
		var root: = Node3D.new()
		world.fx_root.add_child(root)
		var n: = {"root": root, "at": at}
		n.ring = Vfx.magic_circle(root, at, GameData.HELL_EYE_SIZE, Color(RED, 0.95), 0.0, "mvp_rune", 0.9, -1, true)


		var zone: = Vfx._flat(root, RoAssets.radial(Color.WHITE, 128), at, GameData.HELL_EYE_SIZE * 1.15, Color(1.0, 0.1, 0.04, 0.6))
		zone.modulate = Color(1.0, 0.1, 0.04, 0.6)
		zone.no_depth_test = true
		zone.render_priority = 7
		n.zone = zone
		var fill: = Vfx._flat(root, RoAssets.radial(Color.WHITE, 128), at, 0.1, Color(1.0, 0.55, 0.25, 0.6))
		fill.no_depth_test = true
		fill.render_priority = 6
		n.fill = fill



		var pillar: = Sprite3D.new()
		pillar.texture = Vfx.beam_texture()
		pillar.flip_v = true
		pillar.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		pillar.shaded = false
		pillar.centered = false
		pillar.offset = Vector2(-32, 0)
		pillar.pixel_size = 3.2 / 64.0
		pillar.scale = Vector3(1, 3.4, 1)
		pillar.modulate = Color(1.0, 0.4, 0.15, 1.0)
		pillar.no_depth_test = true
		pillar.render_priority = 4

		pillar.position = at + Vector3(0, 128.0 * pillar.pixel_size * pillar.scale.y, 0)
		root.add_child(pillar)
		n.beam = pillar

		var open: = RoEffect.spawn(root, FX_OPEN, at + Vector3(0, 0.2, 0), 1.6 * LOOK_K)
		if open != null:
			open.intensity = 1.0
		var eye: = RoEffect.spawn(root, FX_EYE, at + Vector3(0, 0.2, 0), 1.6 * LOOK_K)
		if eye != null:
			eye.loop = true
			eye.intensity = 1.0
		n.eye = eye
		var lbl: = Label3D.new()
		lbl.font = UiKit.FONT_TITLE
		lbl.font_size = 64
		lbl.outline_size = 14
		lbl.modulate = Color(1.0, 0.85, 0.6)
		lbl.outline_modulate = Color(0.35, 0.05, 0.0)
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.no_depth_test = true
		lbl.render_priority = 30
		lbl.outline_render_priority = 29
		lbl.pixel_size = 0.009
		lbl.position = at + Vector3(0, 6.6 + 2.0 * (LOOK_K - 1.0), 0)
		root.add_child(lbl)
		n.label = lbl
		_gfx[id] = n



func draw_tick() -> void :
	if _gfx.is_empty():
		_arrows_off()
		return
	var cam: = world.get_viewport().get_camera_3d()
	var vp: = world.get_viewport().get_visible_rect().size
	var shown: = {}
	for e in eyes:
		var n: Dictionary = _gfx.get(int(e.id), {})
		if n.is_empty() or not is_instance_valid(n.root):
			continue
		var k: = clampf(float(e.fill) / GameData.HELL_EYE_BREAK, 0.0, 1.0)
		if is_instance_valid(n.fill):
			(n.fill as Sprite3D).pixel_size = maxf(0.05, GameData.HELL_EYE_SIZE * k) * 2.0 / 128.0
		var left: = maxf(0.0, float(e.t))
		if is_instance_valid(n.label):
			n.label.text = "%s\n%d" % [tr("¡Rómpelo!"), ceili(left)]
			n.label.modulate = Color(1.0, 0.3, 0.2) if left <= 4.0 and fmod(left, 0.5) < 0.25 else Color(1.0, 0.85, 0.6)
		if n.ring != null and is_instance_valid(n.ring):
			n.ring.scale = Vector3.ONE * (1.0 + 0.08 * sin(Time.get_ticks_msec() * 0.01))
		var beat: = 0.5 + 0.5 * sin(Time.get_ticks_msec() * (0.016 if left <= 4.0 else 0.008))
		if is_instance_valid(n.get("beam")):
			(n.beam as Sprite3D).modulate.a = 0.75 + 0.25 * beat
		if is_instance_valid(n.get("zone")):
			(n.zone as Sprite3D).modulate.a = 0.45 + 0.3 * beat
		if cam != null:
			_arrow(int(e.id), e, cam, vp)
			shown[int(e.id)] = true
	for id in _arrows.keys():
		if not shown.has(id) and is_instance_valid(_arrows[id]):
			_arrows[id].visible = false




func _arrow(id: int, e: Dictionary, cam: Camera3D, vp: Vector2) -> void :
	var at: Vector3 = e.at
	var behind: = cam.is_position_behind(at)
	var p: = cam.unproject_position(at)
	var margin: = 48.0
	var inside: = not behind and Rect2(Vector2(margin, margin), vp - Vector2(margin, margin) * 2.0).has_point(p)
	var a: Polygon2D = _arrows.get(id)
	if inside:
		if a != null and is_instance_valid(a):
			a.visible = false
		return
	if _layer == null or not is_instance_valid(_layer):
		_layer = CanvasLayer.new()
		_layer.layer = 4
		world.add_child(_layer)
	if a == null or not is_instance_valid(a):
		a = Polygon2D.new()
		a.polygon = PackedVector2Array([Vector2(24, 0), Vector2(-13, -16), Vector2(-5, 0), Vector2(-13, 16)])
		a.color = Color(1.0, 0.5, 0.25)
		var rim: = Polygon2D.new()
		rim.polygon = PackedVector2Array([Vector2(29, 0), Vector2(-17, -20), Vector2(-8, 0), Vector2(-17, 20)])
		rim.color = Color(0.3, 0.04, 0.0, 0.9)
		rim.show_behind_parent = true
		a.add_child(rim)
		var lbl: = Label.new()
		lbl.name = "Info"
		lbl.add_theme_font_override("font", UiKit.FONT_TITLE)
		lbl.add_theme_font_size_override("font_size", 17)
		lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.65))
		lbl.add_theme_color_override("font_outline_color", Color(0.3, 0.04, 0.0))
		lbl.add_theme_constant_override("outline_size", 6)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.size = Vector2(150, 30)
		lbl.pivot_offset = lbl.size * 0.5
		a.add_child(lbl)
		_layer.add_child(a)
		_arrows[id] = a
	a.visible = true
	var mid: = vp * 0.5
	var dir: = (p - mid).normalized() * (-1.0 if behind else 1.0)
	var reach: = minf((vp.x * 0.5 - margin) / maxf(0.001, absf(dir.x)), (vp.y * 0.5 - margin) / maxf(0.001, absf(dir.y)))


	a.position = mid + dir * minf(reach, vp.y * 0.34)
	a.rotation = dir.angle()
	a.scale = Vector2.ONE * (0.95 + 0.15 * absf(sin(Time.get_ticks_msec() * 0.008)))

	var info: = a.get_node_or_null("Info") as Label
	if info != null:
		var me: Player = world.player
		var far: = _flat(me.position, at) if me != null and is_instance_valid(me) else 0.0
		info.text = "%d m  ·  %d s" % [roundi(far), ceili(maxf(0.0, float(e.t)))]
		info.position = Vector2(-72, 0) - info.size * 0.5
		info.rotation = - a.rotation
		info.scale = Vector2.ONE / a.scale




func holds(p: Player) -> bool:
	for e in eyes:
		if _flat(p.position, e.at) <= GameData.HELL_EYE_SIZE:
			return true
	return false


func _arrows_off() -> void :
	for id in _arrows.keys():
		if is_instance_valid(_arrows[id]):
			_arrows[id].queue_free()
	_arrows.clear()




func _end_look(id: int, at: Vector3, broke: bool) -> void :
	_shut_look(id, at, broke)
	if world.fx_root == null:
		return
	if broke:
		Vfx.column(world.fx_root, at, Color(1.0, 0.8, 0.45))
		world.play_sound("refine_ok", 0.0, -6.0)
	else:
		var b: = RoEffect.spawn(world.fx_root, FX_BURST, at + Vector3(0, 0.3, 0), 2.2)
		if b != null:
			b.intensity = 1.0
		world.play_sound("exploding_dragon", 0.1, -2.0)


func _shut_look(id: int, at: Vector3, closing: bool) -> void :
	var n: Dictionary = _gfx.get(id, {})
	_gfx.erase(id)
	if n.has("root") and is_instance_valid(n.root):
		n.root.queue_free()
	if _arrows.has(id):
		if is_instance_valid(_arrows[id]):
			_arrows[id].queue_free()
		_arrows.erase(id)
	if closing and world.fx_root != null:
		var s: = RoEffect.spawn(world.fx_root, FX_SHUT, at + Vector3(0, 0.2, 0), 1.6)
		if s != null:
			s.intensity = 1.0


func _clear_all_gfx() -> void :
	for id in _gfx.keys():
		var n: Dictionary = _gfx[id]
		if n.has("root") and is_instance_valid(n.root):
			n.root.queue_free()
	_gfx.clear()
	_arrows_off()




func _party_center(list: Array) -> Vector3:
	if list.is_empty():
		return world.player.position
	var sum: = Vector3.ZERO
	for h in list:
		sum += (h as Player).position
	return sum / list.size()


func _ground(at: Vector3) -> Vector3:
	return Vector3(at.x, world.map.height_at(at), at.z) if world.map != null else at


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
