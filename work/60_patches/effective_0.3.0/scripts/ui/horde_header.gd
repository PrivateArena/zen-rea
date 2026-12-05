extends Control








const W: = 300.0
const H: = 66.0

var world: World
var _time: Label
var _kills: Label
var _kills_cap: Label
var _cards: Label
var _cards_cap: Label
var _badge: Label
var _mode: Label
var _copies: = -1
var _flash: = 0.0
var _shown_kills: = 0.0
var _badge_w: = 110.0


func _ready() -> void :
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	_time = _label(30, HORIZONTAL_ALIGNMENT_CENTER, Vector2(W * 0.3, 4), Vector2(W * 0.4, 40))
	_kills = _label(18, HORIZONTAL_ALIGNMENT_CENTER, Vector2(6, 8), Vector2(W * 0.3, 24))
	_kills_cap = _label(10, HORIZONTAL_ALIGNMENT_CENTER, Vector2(6, 32), Vector2(W * 0.3, 14))
	_cards = _label(18, HORIZONTAL_ALIGNMENT_CENTER, Vector2(W * 0.7 - 6, 8), Vector2(W * 0.3, 24))
	_cards_cap = _label(10, HORIZONTAL_ALIGNMENT_CENTER, Vector2(W * 0.7 - 6, 32), Vector2(W * 0.3, 14))
	_badge = _label(10, HORIZONTAL_ALIGNMENT_CENTER, Vector2(W * 0.5 - 55, H + 4), Vector2(110, 15))
	_mode = _label(9, HORIZONTAL_ALIGNMENT_CENTER, Vector2(W * 0.15, 39), Vector2(W * 0.7, 11))
	_mode.add_theme_color_override("font_color", Color(0.85, 0.6, 1.0))
	for l in [_kills_cap, _cards_cap]:
		l.add_theme_color_override("font_color", Color(0.7, 0.73, 0.85, 0.9))


	for l in [_kills_cap, _cards_cap, _mode, _badge]:
		l.clip_text = true
	_kills.add_theme_color_override("font_color", Color(0.92, 0.94, 1.0))
	_badge.add_theme_color_override("font_color", Color(1.0, 0.75, 0.4))
	visible = false


func _label(px: int, align: HorizontalAlignment, at: Vector2, sz: Vector2) -> Label:
	var l: = Label.new()
	l.add_theme_font_override("font", UiKit.FONT_TITLE)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_constant_override("outline_size", 7 if px > 20 else 4)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.1, 0.95))
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.position = at
	l.size = sz
	add_child(l)
	return l




func _fit(l: Label, text: String, px: int) -> void :
	if l.text == text:
		return
	l.text = text
	var font: Font = l.get_theme_font("font")
	var room: = l.size.x
	var fs: = px
	while fs > 7 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
		fs -= 1
	l.add_theme_font_size_override("font_size", fs)


func _process(delta: float) -> void :
	var on: bool = world != null and world.running and world.arcade != null
	visible = on
	if not on:
		_copies = -1
		return
	var left: = maxf(0.0, GameData.HORDE_TIME - world.time)

	var endless: = world.time >= GameData.HORDE_TIME
	var last: = left <= 60.0 and not endless
	_time.text = UiKit.time_text(world.time if endless else left)
	_mode.visible = endless

	_fit(_mode, "%s  ·  %s %.1f%%/s" % [tr("Infinito").to_upper(), tr("Desgaste").to_upper(), 
		100.0 * float(GameData.HORDE_LATE.drain) * GameData.horde_over(world.time)] if endless else "", 9)
	var beat: = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.012)
	var tcol: = Color(0.85, 0.6, 1.0) if endless else (Color(1.0, 0.35, 0.3).lerp(Color.WHITE, 0.3 * beat) if last else Color(1, 1, 1))
	_time.add_theme_color_override("font_color", tcol)
	_time.pivot_offset = _time.size * 0.5
	_time.scale = Vector2.ONE * (1.0 + (0.05 * beat if last else 0.0))
	_shown_kills = lerpf(_shown_kills, float(world.kills), minf(1.0, delta * 10.0))
	_kills.text = RoBasicWindow._thousands(roundi(_shown_kills))
	_fit(_kills_cap, tr("Derrotados").to_upper(), 10)
	var n: = GameData.horde_copies(GameData.horde_copy_kills(world.kills, world.horde_late_kills), world.horde_level())
	if _copies >= 0 and n > _copies:
		_flash = 1.0
		world.play_sound("drop_yellow", 0.0, -8.0, 1.25)
	_copies = n
	_flash = maxf(0.0, _flash - delta * 1.5)
	_cards.text = str(n)
	_cards.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45).lerp(Color.WHITE, _flash))
	_cards.pivot_offset = _cards.size * 0.5
	_cards.scale = Vector2.ONE * (1.0 + 0.3 * _flash * _flash)
	_fit(_cards_cap, tr("Cartas Eternas").to_upper(), 10)

	var lv: int = world.horde_level()
	var fz: int = world.horde_frenzy
	_badge.visible = lv > 0 or fz > 0
	if _badge.visible:
		var sp: = "x%s" % ("%.2f" % float(GameData.HORDE_FRENZY[clampi(fz, 0, GameData.HORDE_FRENZY.size() - 1)].speed)).trim_suffix("0").trim_suffix("0").trim_suffix(".")
		var bt: String = (tr("DIFICULTAD %d") % lv + ("  ·  " + sp if fz > 0 else "")) if lv > 0 else tr("FRENESÍ %s") % sp


		var font: Font = _badge.get_theme_font("font")
		var bw: = clampf(font.get_string_size(bt, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 22.0, 90.0, W - 20.0)
		if absf(bw - _badge_w) > 0.5:
			_badge_w = bw
			_badge.size = Vector2(bw, 15)
			_badge.position = Vector2(W * 0.5 - bw * 0.5, H + 4)
		_fit(_badge, bt, 10)
	queue_redraw()


func _draw() -> void :
	if world == null:
		return
	var left: = maxf(0.0, GameData.HORDE_TIME - world.time)
	var endless: = world.time >= GameData.HORDE_TIME
	var last: = left <= 60.0 and not endless
	var edge: = Color(0.85, 0.5, 1.0) if endless else (Color(1.0, 0.35, 0.3) if last else Color(0.75, 0.78, 1.0))
	var bg: = StyleBoxFlat.new()
	bg.bg_color = Color(0.06, 0.05, 0.12, 0.68)
	bg.set_corner_radius_all(12)
	bg.set_border_width_all(2)
	bg.border_color = Color(edge, 0.45)
	bg.shadow_color = Color(edge, 0.18 + 0.4 * _flash)
	bg.shadow_size = int(4 + 12 * _flash)
	draw_style_box(bg, Rect2(Vector2.ZERO, Vector2(W, H)))
	draw_line(Vector2(14, 2), Vector2(W - 14, 2), Color(1, 1, 1, 0.12), 1.0)

	for x in [W * 0.3, W * 0.7]:
		draw_line(Vector2(x, 12), Vector2(x, 44), Color(1, 1, 1, 0.12), 1.0)

	var bar: = Rect2(14, H - 13, W - 28, 5)
	var track: = StyleBoxFlat.new()
	track.bg_color = Color(1, 1, 1, 0.1)
	track.set_corner_radius_all(3)
	draw_style_box(track, bar)
	var k: = clampf(world.time / GameData.HORDE_TIME, 0.0, 1.0)
	if k > 0.0:
		var fill: = StyleBoxFlat.new()
		fill.bg_color = Color(0.8, 0.5, 1.0, 0.6 + 0.35 * (0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006))) if endless\
		else Color(1.0, 0.82, 0.35, 0.9).lerp(Color(1.0, 0.35, 0.3, 0.95), clampf((k - 0.85) / 0.15, 0.0, 1.0))
		fill.set_corner_radius_all(3)
		draw_style_box(fill, Rect2(bar.position, Vector2(maxf(5.0, bar.size.x * k), bar.size.y)))

	if world.horde_level() > 0 or world.horde_frenzy > 0:
		var badge: = StyleBoxFlat.new()
		badge.bg_color = Color(0.35, 0.12, 0.05, 0.8)
		badge.set_corner_radius_all(8)
		badge.border_color = Color(1.0, 0.6, 0.25, 0.8)
		badge.set_border_width_all(1)
		draw_style_box(badge, Rect2(W * 0.5 - _badge_w * 0.5, H + 4, _badge_w, 15))
