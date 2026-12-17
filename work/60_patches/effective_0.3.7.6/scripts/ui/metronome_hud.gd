extends Control

















var world: World
var _button: Button

var _root: Node3D
var _circle: MeshInstance3D
var _closing: Sprite3D



var _closing2: Sprite3D
var _closing_shade: Sprite3D


var _thin: MeshInstance3D
var _thin_mesh: ImmediateMesh
const THIN_W: = 0.06
const THIN_SHADE_W: = 0.13
var _edge: Sprite3D
var _glow: Sprite3D
var _motes: Array[Sprite3D] = []
var _of: Player
var _spin: = 0.0

var _seen: = Vector2i(0, 0)
var _rhythm: = -1
var _pulse: = 0.0

var _badge_t: = 0.0



const HINT_TIME: = 25.0
var _hint_t: = 0.0


func _hint_wanted(p: Player) -> bool:


	if World.Encore.focus_mode():
		if bool(Save.setting("focus_hint_done", false)):
			return false
		if p.focus_hit == 1:
			Save.set_setting("focus_hint_done", true)
			return false
		return true
	if p.rhythm_used or bool(Save.setting("rhythm_hint_done", false)):
		if p.rhythm_used and not bool(Save.setting("rhythm_hint_done", false)):
			Save.set_setting("rhythm_hint_done", true)
		return false
	return true
var _badge_box: StyleBoxFlat


const R0: = GameData.FOCUS_RADIUS
const FROM: = 3.2
const LILAC: = Color(0.78, 0.55, 1.0)




const BODY_H: = 0.9

const FOCUS_LIFT: = 0.1


static func lift() -> float:
	return 0.0 if str(Save.setting("metronome_pos", "body")) == "feet" else BODY_H
const GOLD: = Color(1.0, 0.84, 0.4)


func _ready() -> void :
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_PAUSABLE
	tree_exiting.connect(_free_aura)

	if Menus.touch_ui() and not World.Encore.focus_mode():
		_button = Button.new()
		_button.text = "♪"
		_button.focus_mode = Control.FOCUS_NONE
		_button.custom_minimum_size = Vector2(76, 76)
		_button.add_theme_font_size_override("font_size", 34)
		var sb: = StyleBoxFlat.new()
		sb.bg_color = Color(0.14, 0.1, 0.2, 0.78)
		sb.border_color = GOLD
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(38)
		for st in ["normal", "hover", "pressed", "focus"]:
			_button.add_theme_stylebox_override(st, sb)
		_button.button_down.connect( func():
			var p: Player = world.player if world != null else null
			if p != null:
				World.Encore.tap(world, p))
		add_child(_button)


func _free_aura() -> void :
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	if _max_root != null and is_instance_valid(_max_root):
		_max_root.queue_free()
	_max_root = null
	_motes.clear()
	_of = null


func _build(p: Player) -> void :
	_free_aura()
	_of = p
	_root = Node3D.new()
	world.fx_root.add_child(_root)
	var was: = Vfx.dim
	Vfx.dim = 1.0

	_glow = Vfx.ground_glow(_root, Vector3(0, 0.03, 0), R0 * 1.6, Color(LILAC, 0.3))

	_circle = Vfx.magic_circle(_root, Vector3.ZERO, R0, Color(LILAC, 0.75), 0.0, "mvp_hexa", -0.8)

	_edge = Vfx._flat(_root, Vfx.ring_texture(), Vector3(0, 0.03, 0), R0 / 0.86, Color(LILAC, 0.9))

	_closing_shade = Vfx._flat(_root, Vfx.ring_texture(), Vector3(0, 0.015, 0), R0 * FROM, Color(0.1, 0.03, 0.18, 0.0))
	_closing = Vfx._flat(_root, Vfx.ring_texture(), Vector3(0, 0.02, 0), R0 * FROM, Color(LILAC, 0.0))
	_closing2 = Vfx._flat(_root, Vfx.ring_texture(), Vector3(0, 0.025, 0), R0 * FROM, Color(LILAC, 0.0))

	for i in GameData.RHYTHM_MAX:
		var m: = Vfx.ground_glow(_root, Vector3(0, 0.05, 0), 0.2, Color(1, 1, 1, 0.25))
		_motes.append(m)
	Vfx.dim = was


	_thin_mesh = ImmediateMesh.new()
	_thin = MeshInstance3D.new()
	_thin.mesh = _thin_mesh
	_thin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tm: = StandardMaterial3D.new()
	tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tm.vertex_color_use_as_albedo = true
	tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tm.cull_mode = BaseMaterial3D.CULL_DISABLED
	tm.render_priority = 10
	_thin.material_override = tm
	_thin.position = Vector3.ZERO
	_root.add_child(_thin)


	_closing_shade.modulate = Color(0.1, 0.03, 0.18, 0.0)
	_closing_shade.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS



	var depth_off: = not World.Encore.focus_mode()
	for sp in [_glow, _closing, _closing2, _closing_shade, _edge] + _motes:
		(sp as Sprite3D).no_depth_test = depth_off
		(sp as Sprite3D).render_priority = 9
	_glow.render_priority = 8
	var mat: = _circle.material_override as StandardMaterial3D
	mat.no_depth_test = depth_off
	mat.render_priority = 9


var _focus_seen: = -1




var _max_root: Node3D
var _max_circle: MeshInstance3D
var _max_glow: Sprite3D
var _max_edge: Sprite3D
const MAX_R: = 1.7
var _max_a: = 0.0
var _was_full: = false


func _build_max() -> void :
	_max_root = Node3D.new()
	world.fx_root.add_child(_max_root)
	var was: = Vfx.dim
	Vfx.dim = 1.0
	_max_glow = Vfx.ground_glow(_max_root, Vector3(0, 0.03, 0), MAX_R * 1.3, Color(GOLD, 0.0))
	_max_circle = Vfx.magic_circle(_max_root, Vector3.ZERO, MAX_R, Color(GOLD, 0.0), 0.0, "mvp_hexa", 1.2)
	_max_edge = Vfx._flat(_max_root, Vfx.ring_texture(), Vector3(0, 0.04, 0), MAX_R / 0.86, Color(GOLD, 0.0))
	Vfx.dim = was
	_max_glow.render_priority = 8
	_max_edge.render_priority = 8
	(_max_circle.material_override as StandardMaterial3D).render_priority = 8



func _max_burst(at: Vector3) -> void :
	var was: = Vfx.dim
	Vfx.dim = 1.0
	Vfx.ring(world.fx_root, at, R0 * 1.4, Color(1.0, 0.97, 0.8, 1.0), 0.3)
	Vfx.ring(world.fx_root, at, R0 * 2.6, Color(GOLD, 0.95), 0.5)
	Vfx.ring(world.fx_root, at, R0 * 4.0, Color(GOLD, 0.7), 0.75)
	Vfx.dim = was
	if _of != null and is_instance_valid(_of):
		world.rising_tex(_of, "melody_a", 4)


func _max_look(p: Player, focus: bool, delta: float) -> void :
	var full: = focus and p.rhythm >= GameData.RHYTHM_MAX
	if full and not _was_full:
		_max_burst(p.global_position + Vector3(0, 0.05, 0))
	_was_full = full
	_max_a = move_toward(_max_a, 1.0 if full else 0.0, delta * 3.0)
	if _max_a <= 0.0:
		if _max_root != null and is_instance_valid(_max_root):
			_max_root.visible = false
		return
	if _max_root == null or not is_instance_valid(_max_root):
		_build_max()
	_max_root.visible = true
	_max_root.global_position = p.global_position + Vector3(0, 0.06, 0)

	var k_add: = Vfx.add_k()
	var lift: = 1.0 + 0.5 * _pulse
	var mat: = _max_circle.material_override as StandardMaterial3D
	mat.albedo_color = Color(GOLD.r * k_add * lift, GOLD.g * k_add * lift, GOLD.b * k_add * lift, 0.4 * _max_a)
	_max_circle.scale = Vector3.ONE * (1.0 + 0.1 * _pulse)
	_max_glow.modulate = Color(GOLD, (0.1 + 0.12 * _pulse) * _max_a)
	_max_edge.modulate = Color(GOLD.lightened(0.2), (0.75 + 0.25 * _pulse) * _max_a)
	_max_edge.scale = Vector3.ONE * (1.0 + 0.08 * _pulse)




func _ring_strip(r: float, w: float, col: Color, ys: PackedFloat32Array) -> void :
	_thin_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var n: = ys.size() - 1
	for i in n + 1:
		var a: = TAU * i / n
		var d: = Vector3(cos(a), 0.0, sin(a))
		var up: = Vector3(0, ys[i], 0)
		_thin_mesh.surface_set_color(col)
		_thin_mesh.surface_add_vertex(d * (r - w * 0.5) + up)
		_thin_mesh.surface_set_color(col)
		_thin_mesh.surface_add_vertex(d * (r + w * 0.5) + up)
	_thin_mesh.surface_end()



func _ring_heights(r: float) -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	var n: = 72
	out.resize(n + 1)
	var c: = _thin.global_position
	for i in n + 1:
		var a: = TAU * i / n
		var at: = c + Vector3(cos(a), 0.0, sin(a)) * r
		out[i] = world.map.height_at(at) - c.y + 0.07
	return out



func _burst_at(at: Vector3, ok: bool) -> void :

	var was: = Vfx.dim
	Vfx.dim = 1.0
	_burst_look(at, ok)
	Vfx.dim = was


func _burst_look(at: Vector3, ok: bool) -> void :
	if ok:
		Vfx.ring(world.fx_root, at, R0 * 2.2, Color(GOLD, 0.9), 0.4)
		Vfx.ring(world.fx_root, at, R0 * 1.4, Color(1.0, 0.95, 0.75, 0.9), 0.25)
		if _of != null and is_instance_valid(_of):
			world.rising_tex(_of, "melody_a", 2)
		_pulse = 1.0
	else:
		Vfx.ring(world.fx_root, at, R0 * 1.6, Color(1.0, 0.35, 0.35, 0.6), 0.3)


func _burst(ok: bool) -> void :
	if _root == null or _of == null:
		return
	var at: = _of.global_position + Vector3(0, lift(), 0)
	if ok:
		Vfx.ring(world.fx_root, at, R0 * 2.2, Color(GOLD, 0.9), 0.4)
		Vfx.ring(world.fx_root, at, R0 * 1.4, Color(1.0, 0.95, 0.75, 0.9), 0.25)
		world.rising_tex(_of, "melody_a", 2)
		_pulse = 1.0
	else:
		Vfx.ring(world.fx_root, at, R0 * 1.6, Color(1.0, 0.35, 0.35, 0.6), 0.3)


func _process(delta: float) -> void :
	var p: Player = world.player if world != null else null
	var on: bool = p != null and is_instance_valid(p) and world.running and World.Encore.rhythm_on(world, p)
	visible = on
	if on and _hint_wanted(p):
		_hint_t += delta
		if _hint_t >= HINT_TIME:
			Save.set_setting("focus_hint_done" if World.Encore.focus_mode() else "rhythm_hint_done", true)
	if not on:
		if _root != null and is_instance_valid(_root):
			_root.visible = false
		if _max_root != null and is_instance_valid(_max_root):
			_max_root.visible = false
		_was_full = false
		_max_a = 0.0
		return
	if _of != p or _root == null or not is_instance_valid(_root):
		_build(p)
	_root.visible = true
	var focus: bool = World.Encore.focus_mode()
	_max_look(p, focus, delta)


	if focus:
		if p.focus_n != _focus_seen:
			if _focus_seen >= 0:
				_burst_at(_root.global_position, p.focus_hit == 1)
			_focus_seen = p.focus_n
		# [MOD] G (MOD_FOCUS_AT_PLAYER): the disc rides on the character - re-anchor every frame so
		# place_focus's position (the previous bis, up to a sprint away by now) never decides the grade (§45)
		if GameData.MOD_FOCUS_AT_PLAYER and p.focus_at != Vector3.INF:
			p.focus_at = p.position
		if p.focus_at != Vector3.INF:
			_root.global_position = p.focus_at + Vector3(0, FOCUS_LIFT, 0)
		else:

			_root.visible = false
	else:
		_root.global_position = p.global_position + Vector3(0, 0.02 + lift(), 0)

	var marks: = Vector2i(p.rhythm_next, p.rhythm_cur)
	if not focus and marks != _seen:
		if marks.x == 1 and _seen.x != 1 or marks.y == 1 and _seen.y != 1:
			_burst(true)
		elif marks.x == -1 and _seen.x != -1:
			_burst(false)
		_seen = marks
	if p.rhythm != _rhythm:
		if _rhythm >= 0 and p.rhythm > _rhythm:
			_pulse = 1.0
		_rhythm = p.rhythm
		_badge_t = 2.2
	_pulse = maxf(0.0, _pulse - delta * 2.5)
	_badge_t = maxf(0.0, _badge_t - delta)
	var cycle: float = World.Encore.rhythm_cycle(p)
	var ahead: float = World.Encore.to_next_bis(p)
	var since: float = world.clock - p.rhythm_last_bis
	var win: float = World.Encore.rhythm_window()
	var late: = p.rhythm_judge > 0.0 and since <= win and not focus

	var in_win: = World.Encore.in_focus(p) if focus else (ahead <= win or late)
	var full: = p.rhythm >= GameData.RHYTHM_MAX

	var tc: = GOLD if in_win or full else LILAC
	var mat: = _circle.material_override as StandardMaterial3D
	var k_add: = Vfx.add_k()
	var a: = 0.55 + 0.3 * (1.0 if in_win else 0.0) + 0.3 * _pulse
	var lift: = 1.0 + 0.6 * _pulse
	mat.albedo_color = Color(tc.r * k_add * lift, tc.g * k_add * lift, tc.b * k_add * lift, minf(1.0, a))
	_circle.scale = Vector3.ONE * (1.0 + 0.18 * _pulse)
	_glow.modulate = Color(tc, 0.16 + 0.22 * _pulse + (0.1 if in_win else 0.0))
	_edge.modulate = Color(tc.lightened(0.15), 0.85 + 0.15 * _pulse)
	_edge.scale = Vector3.ONE * (1.0 + 0.12 * _pulse)


	var k: = 0.0 if late else clampf(ahead / cycle, 0.0, 1.0)
	var r: = R0 * (1.0 + (FROM - 1.0) * k) / 0.86
	_closing.pixel_size = r * 2.0 / 128.0
	_closing.modulate = Color(GOLD if in_win else Color(0.95, 0.88, 1.0), (1.0 if in_win else 0.45 + 0.55 * (1.0 - k)))


	_closing2.visible = false
	_closing_shade.visible = false
	_thin.visible = focus
	if focus:

		_closing.visible = false
		var rr: = R0 * (1.0 + (FROM - 1.0) * k)
		var rc: = GOLD.lightened(0.2) if in_win else Color(1.0, 1.0, 1.0)
		_thin_mesh.clear_surfaces()
		var ys: = _ring_heights(rr)
		_ring_strip(rr, THIN_SHADE_W, Color(0.08, 0.02, 0.15, 0.5), ys)
		_ring_strip(rr, THIN_W, Color(rc, 1.0), ys)
	else:
		_closing.visible = true

	_spin += delta * (1.6 if full else 0.6)
	var n: = _motes.size()
	for i in n:
		var ang: = _spin + TAU * i / n
		var m: = _motes[i]
		m.position = Vector3(cos(ang), 0.0, sin(ang)) * (R0 * 1.2) + Vector3(0, 0.05, 0)
		var lit: = i < p.rhythm
		m.modulate = Color(GOLD if full else Color(1.0, 0.9, 0.55), 1.0) if lit else Color(1, 1, 1, 0.3)
		m.pixel_size = (0.3 if lit else 0.16) * 2.0 / 128.0 * (1.0 + 0.4 * _pulse)

	_bar_k = k
	_bar_win = in_win
	_bar_full = full
	if _button != null:
		var view: = get_viewport_rect().size


		var hk: = UiKit.whole_k(view)
		var side: = 76.0 * hk
		_button.scale = Vector2(hk, hk)
		_button.position = Vector2(view.x - side - 24.0 * hk, view.y - side - 170.0 * hk)
		var mw = world.get("mouse_walk") if world != null else null
		if mw != null and is_instance_valid(mw):
			var c: Vector2 = mw.cam_stick_center()
			var reach: = MouseWalk.stick_r()
			if Rect2(_button.position, Vector2(side, side)).intersects(Rect2(c - Vector2(reach, reach), Vector2(reach, reach) * 2.0)):
				_button.position.y = c.y - reach - 10.0 - side
	queue_redraw()







var _bar_k: = 1.0
var _bar_sb: StyleBoxFlat
var _bar_win: = false
var _bar_full: = false


func _draw_bar(p: Player) -> void :
	var hud = world.hud
	if hud == null or not is_instance_valid(hud):
		return
	var win = hud.get("_skill_window")
	if win == null or not is_instance_valid(win) or not (win as Control).is_visible_in_tree():
		return
	var rect: = (win as Control).get_global_rect()
	var inv: = get_global_transform_with_canvas().affine_inverse()


	var k: = clampf((win as Control).scale.x, 0.5, 4.0)
	var r: = 9.0

	var mult: = ("♪ ×%s" % GameData._grade_num("%.2f" % (1.0 + GameData.RHYTHM_DMG * p.rhythm))) if p.rhythm > 0 else "♪"
	var f: = UiKit.FONT_TITLE
	var fs: = 13
	var tw: = f.get_string_size(mult, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var size: = Vector2(r * 2.0 + 24.0 + tw + 10.0, 40.0)

	var at: Vector2 = inv * Vector2(rect.end.x, rect.position.y) - Vector2(size.x * k, (size.y + 6.0) * k)


	for nm in ["_held_button", "_chest_button"]:
		var b = hud.get(nm)
		if b != null and is_instance_valid(b) and (b as Control).is_visible_in_tree():
			var br: = (b as Control).get_global_rect()
			var mine: = Rect2(get_global_transform_with_canvas() * at, size * k)
			if br.intersects(mine):
				at.y = (inv * br.position).y - (size.y + 6.0) * k
	draw_set_transform(at, 0.0, Vector2(k, k))
	var c: = Vector2(r + 12.0, 14.0)
	var pill: = Rect2(Vector2.ZERO, size)
	if _bar_sb == null:
		_bar_sb = StyleBoxFlat.new()
		_bar_sb.bg_color = Color(0.14, 0.08, 0.22, 0.82)
		_bar_sb.set_border_width_all(1)
		_bar_sb.set_corner_radius_all(12)
	_bar_sb.border_color = Color(GOLD if _bar_win or _bar_full else LILAC, 0.9)
	draw_style_box(_bar_sb, pill)
	var tc: = GOLD if _bar_win or _bar_full else LILAC
	draw_circle(c, r, Color(tc, 0.35 + 0.4 * _pulse))
	draw_arc(c, r, 0.0, TAU, 24, Color(tc, 1.0), 2.0, true)

	var rr: = r * (1.0 + 1.6 * _bar_k)
	draw_arc(c, rr, 0.0, TAU, 32, Color(GOLD if _bar_win else Color(0.95, 0.88, 1.0), 0.95 if _bar_win else 0.6), 1.5, true)

	for i in GameData.RHYTHM_MAX:
		var dx: = c.x - r - 2.0 + i * ((r * 2.0 + 4.0) / float(GameData.RHYTHM_MAX - 1))
		var lit: = i < p.rhythm
		var dc: = Color(GOLD, 1.0) if lit else Color(1, 1, 1, 0.3)



		if lit and i == p.rhythm - 1 and p.rhythm_misses > 0:
			var warn: = clampf(float(p.rhythm_misses) / float(GameData.RHYTHM_MISS_AFTER - 1), 0.0, 1.0)
			var blink: = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.012 * (1.0 + warn))
			dc = GOLD.lerp(Color(1.0, 0.25, 0.25), warn)
			dc.a = lerpf(1.0, 0.35, blink * warn)
		draw_circle(Vector2(dx, c.y + r + 8.0), 2.0 if lit else 1.4, dc)

	if p.rhythm > 0 and p.rhythm_misses > 0:
		for j in GameData.RHYTHM_MISS_AFTER - 1:
			var mx: = c.x - 6.0 + j * 6.0
			var on: = j < p.rhythm_misses
			draw_line(Vector2(mx - 1.5, c.y + r + 13.0), Vector2(mx + 1.5, c.y + r + 13.0), Color(1.0, 0.3, 0.3, 0.95) if on else Color(1, 1, 1, 0.25), 1.5)
	var mc: = Color(GOLD.lightened(0.2 * _pulse), 1.0)

	if p.rhythm > 0 and p.rhythm_misses >= GameData.RHYTHM_MISS_AFTER - 1:
		mc = mc.lerp(Color(1.0, 0.35, 0.35), 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.02))
	draw_string(f, Vector2(c.x + r + 8.0, c.y + 5.0), mult, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, mc)
	draw_set_transform(Vector2.ZERO)


func _draw() -> void :
	var p: Player = world.player if world != null else null
	if p == null or not is_instance_valid(p):
		return
	_draw_bar(p)
	var cam: = get_viewport().get_camera_3d()
	if cam == null or cam.is_position_behind(p.global_position):
		return



	var c: = cam.unproject_position(p.global_position + Vector3(0, lift(), R0 * 1.45))
	var txt: = ""
	var a: = 1.0
	if _hint_wanted(p):
		if World.Encore.focus_mode():
			txt = TranslationServer.translate("¡Entra en el círculo cuando se cierre!")
		else:
			var key: = "♪" if Menus.touch_ui() else ("X" if not Input.get_connected_joypads().is_empty() else "F")
			txt = TranslationServer.translate("%s en el Bis") % key
	elif p.rhythm > 0 and _badge_t > 0.0:
		txt = "♪ ×%s" % GameData._grade_num("%.2f" % (1.0 + GameData.RHYTHM_DMG * p.rhythm))
		a = clampf(_badge_t / 0.5, 0.0, 1.0)
	if txt == "":
		return
	var f: = UiKit.FONT_TITLE
	var fs: = 15
	var tw: = f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var box: = Rect2(Vector2(c.x - tw * 0.5 - 11.0, c.y + 4.0), Vector2(tw + 22.0, 24.0))
	if _badge_box == null:
		_badge_box = StyleBoxFlat.new()
		_badge_box.set_corner_radius_all(12)
		_badge_box.set_border_width_all(1)
		_badge_box.shadow_size = 6
	_badge_box.bg_color = Color(0.16, 0.08, 0.26, 0.82 * a)
	_badge_box.border_color = Color(GOLD, 0.85 * a)
	_badge_box.shadow_color = Color(LILAC, 0.35 * a)
	draw_style_box(_badge_box, box)
	draw_string(f, Vector2(box.position.x, box.position.y + 17.5), txt, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, fs, Color(GOLD.lightened(0.2 * _pulse), a))
