extends Control








const W: = 300.0
const H: = 66.0
const HordeCards = preload("res://scripts/core/horde_cards.gd")

var world: World
var _time: Label
var _kills: Label
var _kills_cap: Label
var _cards: Label
var _cards_cap: Label
var _badge: Label
var _mode: Label


var _rift: Label
var _rift_n: = ""
var _copies: = -1
var _flash: = 0.0
var _shown_kills: = 0.0
var _kills_t: = 0.0
var _badge_w: = 110.0



var _hot: Control
var _list: EternalList
var _hover: = false
var _pinned: = false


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
	_rift = _label(13, HORIZONTAL_ALIGNMENT_CENTER, Vector2(-20, H + 4), Vector2(W + 40, 18))
	_rift.add_theme_color_override("font_color", Color(0.86, 0.72, 1.0))
	_rift.visible = false
	for l in [_kills_cap, _cards_cap]:
		l.add_theme_color_override("font_color", Color(0.7, 0.73, 0.85, 0.9))


	for l in [_kills_cap, _cards_cap, _mode, _badge]:
		l.clip_text = true
	_kills.add_theme_color_override("font_color", Color(0.92, 0.94, 1.0))
	_badge.add_theme_color_override("font_color", Color(1.0, 0.75, 0.4))
	_hot = Control.new()
	_hot.position = Vector2(W * 0.7 - 6, 4)
	_hot.size = Vector2(W * 0.3, 44)
	_hot.mouse_filter = Control.MOUSE_FILTER_STOP
	_hot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_hot.mouse_entered.connect( func(): _hover = true)
	_hot.mouse_exited.connect( func(): _hover = false)
	_hot.gui_input.connect( func(ev: InputEvent):
		if (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and ev.pressed):
			_pinned = not _pinned
			_hot.accept_event())
	add_child(_hot)
	_list = EternalList.new()
	_list.visible = false
	add_child(_list)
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
	UiKit.set_font_size(l, &"font_size", fs)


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
	UiKit.set_color(_time, &"font_color", tcol)
	_time.pivot_offset = _time.size * 0.5
	_time.scale = Vector2.ONE * (1.0 + (0.05 * beat if last else 0.0))
	_shown_kills = lerpf(_shown_kills, float(world.kills), minf(1.0, delta * 10.0))

	_kills_t -= delta
	if _kills_t <= 0.0:
		_kills_t = UiKit.COUNT_EVERY
		_kills.text = RoBasicWindow._thousands(roundi(_shown_kills))
	_fit(_kills_cap, tr("Derrotados").to_upper(), 10)
	var n: = GameData.horde_copies(GameData.horde_copy_kills(world.kills + world.kafra_walk.harvest_kills(), world.horde_late_kills + world.kafra_walk.harvest_late()), world.horde_level())
	if _copies >= 0 and n > _copies:
		_flash = 1.0
		world.play_sound("drop_yellow", 0.0, -8.0, 1.25)
	_copies = n
	_flash = maxf(0.0, _flash - delta * 1.5)
	_cards.text = str(n)
	UiKit.set_color(_cards, &"font_color", Color(1.0, 0.88, 0.45).lerp(Color.WHITE, _flash))
	_cards.pivot_offset = _cards.size * 0.5
	_cards.scale = Vector2.ONE * (1.0 + 0.3 * _flash * _flash)
	_fit(_cards_cap, tr("Cartas Eternas").to_upper(), 10)
	_list_tick()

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
	_rift_tick()
	queue_redraw()




func _list_tick() -> void :




	var alerts = world.hud.alerts if world != null and world.hud != null else null
	_list.visible = (_hover or _pinned) and not (alerts != null and alerts.busy())
	if not _list.visible:
		return
	_list.position = Vector2(W * 0.5 - EternalList.LW * 0.5, H + 4.0 + (19.0 if _badge.visible else 0.0) + (19.0 if _rift.visible else 0.0))
	_list.show_won(world)




func _rift_tick() -> void :
	var t: String = world.arcade.descent.count_text(world)
	_rift.visible = t != ""
	if t == "":
		_rift_n = ""
		return
	_rift.position.y = H + (23.0 if _badge.visible else 4.0)
	_fit(_rift, t.to_upper(), 13)
	if t != _rift_n:
		_rift_n = t
		_rift.pivot_offset = _rift.size * 0.5
		_rift.scale = Vector2.ONE * 1.25
		create_tween().tween_property(_rift, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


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





class EternalList extends Control:
	const LW: = 300.0
	const ROW: = 22.0
	const TOP: = 22.0
	const MAX_ROWS: = 8
	var _rows: Array = []
	var _more: = 0
	var _key: = ""
	var _every: = 0
	var _k: = 1.0




	var _why: = ""

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func show_won(w) -> void :
		var won: Dictionary = w.horde_won
		var why: = "wait" if w.time < GameData.HORDE_MIN_TIME else ("none" if won.is_empty() and int(w.horde_rolls) > 0 else "")
		var key: = str(won) + why
		_why = why

		_every = roundi(GameData.HORDE_KILLS_PER_COPY / GameData.horde_copy_k(w.horde_level()))


		_k = GameData.horde_copy_k(w.horde_level())
		if key == _key:
			return
		_key = key
		var ids: Array = won.keys()
		ids.sort_custom( func(a, b): return int(won[a]) > int(won[b]) if int(won[a]) != int(won[b]) else str(a) < str(b))
		_rows = []
		for id in ids.slice(0, MAX_ROWS):
			_rows.append({"id": str(id), "n": int(won[id]), "pr": HordeCards.progress(str(id), int(won[id])), 
				"name": TranslationServer.translate(str(GameData.CARDS[id].name)), "art": RoAssets.card_art(str(id))})
		_more = maxi(0, ids.size() - MAX_ROWS)
		size = Vector2(LW, TOP + ROW * maxi(1, _rows.size()) + (16.0 if _more > 0 else 0.0) + 6.0 + (14.0 if _split() else 0.0) + (14.0 if _rows.is_empty() and _why == "wait" else 0.0))
		queue_redraw()



	func _split() -> bool:
		return _rows.is_empty() and _k > 1.001 and _why != "none"


	static func _cut(font: Font, t: String, px: int, room: float) -> String:
		if font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x <= room:
			return t
		while t.length() > 1 and font.get_string_size(t + "...", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > room:
			t = t.left(t.length() - 1)
		return t.strip_edges() + "..."

	func _text(font: Font, at: Vector2, t: String, px: int, col: Color, width: = -1.0, align: = HORIZONTAL_ALIGNMENT_LEFT) -> void :
		draw_string_outline(font, at, t, align, width, px, 3, Color(0.05, 0.03, 0.1, 0.9))
		draw_string(font, at, t, align, width, px, col)

	func _draw() -> void :
		var font: Font = UiKit.FONT_TITLE
		var bg: = StyleBoxFlat.new()
		bg.bg_color = Color(0.06, 0.05, 0.12, 0.8)
		bg.set_corner_radius_all(10)
		bg.set_border_width_all(1)
		bg.border_color = Color(GameData.ETERNAL_COLOR, 0.5)
		draw_style_box(bg, Rect2(Vector2.ZERO, size))
		_text(font, Vector2(10, 15), _cut(font, TranslationServer.translate("Cartas Eternas de esta partida").to_upper(), 10, LW - 20), 10, Color(1.0, 0.88, 0.45))
		if _rows.is_empty():
			var line: = TranslationServer.translate("Una copia cada %s derrotados") % RoBasicWindow._thousands(_every)
			if _why == "none":
				line = TranslationServer.translate("Solo de cartas que ya tienes en el álbum")
			_text(font, Vector2(10, TOP + 14), _cut(font, line, 11, LW - 20), 11, Color(0.8, 0.82, 0.9))
			var ly: = TOP + 28.0
			if _split():
				var kx: = ("%.2f" % _k).trim_suffix("0").trim_suffix("0").trim_suffix(".")
				var why: = TranslationServer.translate("(%s ÷ x%s por la dificultad)") % [RoBasicWindow._thousands(roundi(GameData.HORDE_KILLS_PER_COPY)), kx]
				_text(font, Vector2(10, ly), _cut(font, why, 10, LW - 20), 10, Color(0.65, 0.68, 0.78))
				ly += 14.0
			if _why == "wait":
				_text(font, Vector2(10, ly), _cut(font, TranslationServer.translate("Se reparten desde el minuto 1"), 10, LW - 20), 10, Color(1.0, 0.88, 0.45))
			return
		var y: = TOP
		for r in _rows:
			var pr: Dictionary = r.pr
			if r.art != null:
				draw_texture_rect(r.art, Rect2(10, y + 1, 14, 19), false)
			_text(font, Vector2(30, y + 15), _cut(font, str(r.name).trim_suffix(" Card"), 11, 104), 11, Color(0.94, 0.95, 1.0))
			_text(font, Vector2(136, y + 15), "+%d" % int(r.n), 11, GameData.ETERNAL_COLOR)
			_text(font, Vector2(164, y + 14), "★".repeat(int(pr.star)) + "☆".repeat(GameData.CARD_STAR_MAX - int(pr.star)), 9, GameData.CARD_STAR_COLOR)


			var bar: = Rect2(220, y + 8, 34, 5)
			var track: = StyleBoxFlat.new()
			track.bg_color = Color(1, 1, 1, 0.14)
			track.set_corner_radius_all(2)
			draw_style_box(track, bar)
			var k: = 1.0 if bool(pr.max) else clampf(float(pr.have) / maxf(1.0, float(pr.need)), 0.0, 1.0)
			if k > 0.0:
				var fill: = StyleBoxFlat.new()
				fill.bg_color = Color(1.0, 0.8, 0.25) if bool(pr.ready) or bool(pr.max) else Color(0.55, 0.7, 1.0)
				fill.set_corner_radius_all(2)
				draw_style_box(fill, Rect2(bar.position, Vector2(maxf(3.0, bar.size.x * k), bar.size.y)))
			var num: String = TranslationServer.translate("MÁX") if bool(pr.max) else "%d/%d" % [int(pr.have), int(pr.need)]
			_text(font, Vector2(256, y + 15), num, 10, Color(1.0, 0.85, 0.4) if bool(pr.ready) else Color(0.8, 0.82, 0.9), LW - 262, HORIZONTAL_ALIGNMENT_RIGHT)
			y += ROW
		if _more > 0:
			_text(font, Vector2(10, y + 12), TranslationServer.translate("y %d más") % _more, 10, Color(0.75, 0.77, 0.86))
