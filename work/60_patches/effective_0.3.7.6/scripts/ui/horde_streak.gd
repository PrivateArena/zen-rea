extends Control











const W: = 190.0
const H: = 100.0

const STOPS: = [[1.0, Color(0.92, 0.94, 1.0)], [1.5, Color(1.0, 0.86, 0.32)], [2.0, Color(1.0, 0.56, 0.16)], 
	[2.5, Color(1.0, 0.27, 0.3)], [3.0, Color(0.86, 0.42, 1.0)]]

const NUM_C: = Vector2(W * 0.5, 42)

var world: World
var _cap: Label
var _max: Label
var _mult: Label
var _combo: Label
var _pts: Label
var _streak: = -1
var _tier: = 1.0

var _beat: = 0.0
var _burst: = 0.0
var _hurt: = 0.0
var _shown_pts: = 0.0
var _pts_t: = 0.0
var _combo_n: = -1
var _col: = Color.WHITE

var _sparks: Array = []
var _sweep: = 0.0


func _ready() -> void :
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	_cap = _label(11, HORIZONTAL_ALIGNMENT_CENTER)
	_cap.position = Vector2(0, 4)
	_cap.size = Vector2(W, 16)
	_cap.add_theme_color_override("font_color", Color(0.75, 0.78, 0.9, 0.9))
	_max = _label(11, HORIZONTAL_ALIGNMENT_RIGHT)
	_max.position = Vector2(W * 0.5, 4)
	_max.size = Vector2(W * 0.5 - 12, 16)
	_max.text = "MAX"
	_mult = _label(42, HORIZONTAL_ALIGNMENT_CENTER)
	_mult.position = Vector2(0, 16)
	_mult.size = Vector2(W, 52)
	_combo = _label(13, HORIZONTAL_ALIGNMENT_LEFT)
	_combo.position = Vector2(14, 76)
	_combo.size = Vector2(W * 0.5, 20)
	_combo.add_theme_color_override("font_color", Color(0.85, 0.87, 0.95))
	_pts = _label(13, HORIZONTAL_ALIGNMENT_RIGHT)
	_pts.position = Vector2(W * 0.5 - 14, 76)
	_pts.size = Vector2(W * 0.5, 20)
	_pts.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
	visible = false


func _label(px: int, align: HorizontalAlignment) -> Label:
	var l: = Label.new()
	l.add_theme_font_override("font", UiKit.FONT_TITLE)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_constant_override("outline_size", 8 if px > 20 else 4)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.1, 0.95))
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


static func tier_color(m: float) -> Color:
	if m >= 3.0 - 0.001:

		var h: = fmod(Time.get_ticks_msec() * 0.00012, 1.0)
		return Color.from_hsv(h, 0.45, 1.0).lerp(STOPS[4][1], 0.35)
	for i in STOPS.size() - 1:
		var a: Array = STOPS[i]
		var b: Array = STOPS[i + 1]
		if m <= float(b[0]):
			return (a[1] as Color).lerp(b[1], (m - float(a[0])) / (float(b[0]) - float(a[0])))
	return STOPS[4][1]


func _process(delta: float) -> void :
	var a = world.arcade if world != null and world.running else null
	visible = a != null
	if a == null:
		_streak = -1
		_sparks.clear()
		return
	var m: float = a.mult()
	var st: int = a.streak
	if _streak >= 0:
		if m > _tier + 0.001:
			_burst = 1.0
			_spark_burst()
			world.play_sound("drop_yellow", 0.0, -10.0, 1.0 + 0.15 * (m - 1.0))
		elif st > _streak:
			_beat = 1.0
		elif st < _streak:
			_hurt = 1.0
	_streak = st
	_tier = m
	_beat = maxf(0.0, _beat - delta * 6.0)
	_burst = maxf(0.0, _burst - delta * 1.8)
	_hurt = maxf(0.0, _hurt - delta * 2.5)
	_sweep = fmod(_sweep + delta / 2.6, 1.0)
	for s in _sparks:
		var v: Vector2 = s[1]
		s[0] = (s[0] as Vector2) + v * delta
		v *= 0.92
		v.y += 60.0 * delta
		s[1] = v
		s[2] = float(s[2]) - delta
	_sparks = _sparks.filter( func(s): return float(s[2]) > 0.0)
	var target: = float(a.points(world.danger))
	_shown_pts = target if absf(target - _shown_pts) < 1.0 else lerpf(_shown_pts, target, minf(1.0, delta * 8.0))

	_col = tier_color(snappedf(m, 0.1))
	_cap.text = tr("Racha").to_upper()
	_max.visible = m >= 3.0 - 0.001
	UiKit.set_color(_max, &"font_color", _col)
	_mult.text = "x%.1f" % m

	UiKit.set_color(_mult, &"font_color", _col.lerp(Color(1, 0.3, 0.25), snappedf(_hurt, 0.125) * 0.8).lerp(Color.WHITE, snappedf(_burst, 0.125) * 0.5))
	UiKit.set_color(_mult, &"font_outline_color", Color(0.05, 0.03, 0.1, 0.95).lerp(Color(_col.darkened(0.6), 0.95), clampf((m - 1.0) * 0.5, 0.0, 1.0)))
	_mult.pivot_offset = _mult.size * 0.5
	_mult.scale = Vector2.ONE * (1.0 + 0.06 * _beat + 0.35 * _burst * _burst)
	var shake: = Vector2(sin(Time.get_ticks_msec() * 0.09) * 6.0 * _hurt, 0.0)
	_mult.position = Vector2(0, 16) + shake


	_pts_t -= delta
	if _pts_t <= 0.0 or (_shown_pts == target and st == _combo_n):
		_pts_t = UiKit.COUNT_EVERY
		_combo_n = st
		_combo.text = tr("%d combo") % st
		_pts.text = tr("%s pts") % RoBasicWindow._thousands(roundi(_shown_pts))
		_fit_bottom(st)
	queue_redraw()





func _fit_bottom(st: int) -> void :
	var room: = W - 28.0 - 8.0
	var font: Font = UiKit.FONT_TITLE
	for px in [13, 11, 10]:
		if font.get_string_size(_combo.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x + font.get_string_size(_pts.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x <= room:
			_combo.add_theme_font_size_override("font_size", px)
			_pts.add_theme_font_size_override("font_size", px)
			return
	_combo.add_theme_font_size_override("font_size", 11)
	_pts.add_theme_font_size_override("font_size", 11)
	_combo.text = tr("%s combo") % _short(st)
	_pts.text = tr("%s pts") % _short(roundi(_shown_pts))


static func _short(n: int) -> String:
	if n >= 1000000000:
		return "%.1fB" % (n / 1000000000.0)
	if n >= 1000000:
		return "%.1fM" % (n / 1000000.0)
	if n >= 100000:
		return "%dk" % (n / 1000)
	return RoBasicWindow._thousands(n)



func _spark_burst() -> void :
	for i in 18:
		var a: = TAU * i / 18.0 + randf() * 0.3
		_sparks.append([NUM_C, Vector2(cos(a), sin(a)) * randf_range(70.0, 150.0), randf_range(0.45, 0.8)])


func _draw() -> void :
	var a = world.arcade if world != null else null
	if a == null:
		return
	var lvl: = clampf((_tier - 1.0) / 2.0, 0.0, 1.0)

	var plate: = Rect2(Vector2.ZERO, Vector2(W, H))
	var bg: = StyleBoxFlat.new()
	bg.bg_color = Color(0.06, 0.05, 0.12, 0.68).lerp(Color(0.35, 0.05, 0.05, 0.75), _hurt * 0.6)
	bg.set_corner_radius_all(12)
	bg.set_border_width_all(2)
	bg.border_color = Color(_col, 0.45 + 0.3 * lvl + 0.25 * _burst)
	bg.shadow_color = Color(_col, 0.15 + 0.25 * lvl + 0.45 * _burst)
	bg.shadow_size = int(4 + 8 * lvl + 14 * _burst)
	draw_style_box(bg, plate)

	draw_line(Vector2(14, 2), Vector2(W - 14, 2), Color(1, 1, 1, 0.12), 1.0)


	var glow: = 0.08 + 0.22 * lvl + 0.1 * _beat + 0.4 * _burst
	for r in [44.0, 34.0, 24.0, 15.0]:
		draw_circle(NUM_C, r * (0.85 + 0.25 * lvl), Color(_col, glow * (0.18 if r > 30.0 else 0.28)))

	if _tier >= 2.0 - 0.001:
		var x: = -40.0 + (W + 80.0) * _sweep
		var pts: = PackedVector2Array([Vector2(x, 6), Vector2(x + 18, 6), Vector2(x - 12, H - 6), Vector2(x - 30, H - 6)])
		var clipped: = PackedVector2Array()
		for p in pts:
			clipped.append(Vector2(clampf(p.x, 8.0, W - 8.0), p.y))
		draw_colored_polygon(clipped, Color(1, 1, 1, 0.07 + 0.05 * lvl))


	var bar: = Rect2(14, 70, W - 28, 6)
	var track: = StyleBoxFlat.new()
	track.bg_color = Color(1, 1, 1, 0.1)
	track.set_corner_radius_all(3)
	draw_style_box(track, bar)
	var k: float = a.tier_k()
	if k > 0.0:
		var fill: = StyleBoxFlat.new()
		fill.bg_color = Color(_col, 0.95)
		fill.set_corner_radius_all(3)
		draw_style_box(fill, Rect2(bar.position, Vector2(maxf(6.0, bar.size.x * k), bar.size.y)))
		if k < 1.0:
			draw_circle(Vector2(bar.position.x + bar.size.x * k, bar.position.y + 3), 4.0, Color(1, 1, 1, 0.9))

	if _burst > 0.0:
		draw_arc(NUM_C, 22.0 + 80.0 * (1.0 - _burst), 0.0, TAU, 48, Color(_col, _burst * 0.8), 3.0, true)
	for s in _sparks:
		var life: = float(s[2])
		draw_circle(s[0], 1.5 + 2.0 * life, Color(_col.lerp(Color.WHITE, 0.5), clampf(life * 1.6, 0.0, 1.0)))
