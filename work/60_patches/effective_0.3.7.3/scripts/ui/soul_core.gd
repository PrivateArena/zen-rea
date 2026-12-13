extends Control









var tint: = Color(0.62, 0.42, 0.95)
var icon: Texture2D = null

var lit: = true

var chosen: = false

var _t: = 0.0


func _ready() -> void :
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(lit)


func _process(delta: float) -> void :
	if not is_visible_in_tree():
		return
	_t += delta
	queue_redraw()


func _draw() -> void :
	var c: = size * 0.5
	var r: = minf(size.x, size.y) * 0.5
	var a: = 1.0 if lit else 0.45
	var has: = icon != null
	var breathe: = 0.5 + 0.5 * sin(_t * 2.2) if lit else 0.3

	if has:
		for i in 6:
			var k: = 1.0 - i / 6.0
			draw_circle(c, r * (0.55 + 0.75 * (1.0 - k)), Color(tint, (0.05 + 0.05 * breathe) * k * a))


	var rim: = Color(tint.lightened(0.35), (0.85 if has else 0.5) * a)
	if chosen:
		rim = Color(1.0, 1.0, 1.0, a)
	var spin: = _t * 0.8
	for i in 3:
		var from: = spin + TAU * i / 3.0
		draw_arc(c, r * 0.92, from, from + TAU / 3.0 - 0.5, 16, rim, 1.6 if chosen else 1.2, true)

		draw_circle(c + Vector2.from_angle(from + TAU / 3.0 - 0.25) * r * 0.92, 1.4, rim)
	draw_arc(c, r * 0.7, 0.0, TAU, 32, Color(rim, rim.a * 0.6), 1.0, true)
	var star: = Color(rim, rim.a * (0.35 + 0.25 * breathe))
	for tri in 2:
		var pts: = PackedVector2Array()
		for j in 4:
			pts.append(c + Vector2.from_angle( - spin * 0.6 + PI * tri / 3.0 + TAU * j / 3.0 - PI * 0.5) * r * 0.7)
		draw_polyline(pts, star, 1.0, true)
	if not has:
		return

	draw_circle(c, r * 0.5, Color(tint.darkened(0.6), 0.55 * a))
	draw_circle(c, r * (0.5 + 0.04 * breathe), Color(tint, 0.35 * a), false, 1.5, true)
	var s: = r * 1.05
	draw_texture_rect(icon, Rect2(c - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color(1, 1, 1, (0.85 + 0.15 * breathe) * a))
