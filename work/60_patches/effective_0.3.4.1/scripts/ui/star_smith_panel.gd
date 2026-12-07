extends HBoxContainer















const Potential = preload("res://scripts/core/potential.gd")
const Einherjar = preload("res://scripts/core/einherjar.gd")

var menus: Menus
var world: World

const STAGE: = Vector2(330, 392)

const PIECE: = Vector2(205, 196)
const PIECE_SIZE: = 64.0
const SKY: = Color(0.07, 0.06, 0.17)
const INK: = Color(0.3, 0.22, 0.55)
const GOLD: = Color(1.0, 0.8, 0.3)
const TIER_SOUND: = ["drop_blue", "drop_purple", "drop_yellow"]

var _uid: = ""



var _locks: Array = []

var _before: Array = []
var _busy: = false
var _skip: = false

var _left: VBoxContainer
var _right: VBoxContainer
var _stage: Control
var _ring: TextureRect
var _rays: TextureRect
var _halo: TextureRect
var _socket: PanelContainer
var _piece: TextureRect
var _tier_l: Label
var _crumbs_l: Label
var _bubble: Label
var _flash: ColorRect
var _banner: Label
var _astrid: TextureRect
var _spr: RoSprite
var _frame: = 0
var _frame_t: = 0.0
var _shoot_t: = 1.5
var _rows: Array = []
var _roll_b: Button


var _tears_box: HBoxContainer
var _tears_l: Label
var _tear_ask: = -1


var _roll_ask: = false


var _hold_tier: = -1





var _auto: = false
var _auto_stop: = false
var _auto_n: = 0
var _auto_spent: = 0



var _auto_kept: Array = []




var _auto_bar: HBoxContainer
var _auto_prog: Label
var _head: HBoxContainer


func _ready() -> void :
	add_theme_constant_override("separation", 14)
	_left = VBoxContainer.new()
	_left.add_theme_constant_override("separation", 4)
	_left.custom_minimum_size.x = 262
	add_child(_left)
	_build_stage()
	_right = VBoxContainer.new()
	_right.add_theme_constant_override("separation", 6)
	_right.custom_minimum_size = Vector2(330, STAGE.y)
	add_child(_right)

	var store: = Save.storage().filter( func(s): return not Equipment.is_soul(s))
	if not store.is_empty() and (Save.storage_item(_uid).is_empty() or Equipment.is_soul(Save.storage_item(_uid))):
		_uid = str(store[0].uid)
	_load_locks()
	_refresh(true)
	_say(_greeting())


func _process(delta: float) -> void :

	if _spr != null and _astrid != null:
		_frame_t += delta
		if _frame_t >= maxf(0.08, _spr.frame_delay(0)):
			_frame_t = 0.0
			_frame = (_frame + 1) % maxi(1, _spr.frame_count(0))
			_astrid.texture = _hd(_frame)

	_shoot_t -= delta
	if _shoot_t <= 0.0 and _stage != null:
		_shoot_t = randf_range(2.5, 5.0)
		_shooting_star()
	if _ring != null:
		_ring.rotation += delta * (1.8 if _busy else 0.25)





func _input(event: InputEvent) -> void :

	if not _busy or _skip or _auto or not is_visible_in_tree():
		return

	var mouse: bool = event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]
	var touch: bool = event is InputEventScreenTouch and event.pressed
	var key: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]
	if mouse or touch or key:
		_skip = true
		get_viewport().set_input_as_handled()




func _build_stage() -> void :
	_stage = Control.new()
	_stage.custom_minimum_size = STAGE
	_stage.clip_contents = true
	_stage.mouse_filter = Control.MOUSE_FILTER_PASS
	_stage.gui_input.connect( func(ev: InputEvent):
		if _busy and ev is InputEventMouseButton and ev.pressed:
			_skip = true)
	add_child(_stage)
	var sky: = Panel.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = SKY
	sb.border_color = Color(0.55, 0.48, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sky.add_theme_stylebox_override("panel", sb)
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(sky)

	var dusk: = UiKit.glow(Color(0.45, 0.3, 0.85, 0.5), 420)
	dusk.position = Vector2(STAGE.x * 0.5 - 210, STAGE.y - 170)
	dusk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(dusk)
	for i in 34:
		var st: = ColorRect.new()
		var sz: = randf_range(1.0, 2.6)
		st.size = Vector2(sz, sz)
		st.position = Vector2(randf_range(8, STAGE.x - 8), randf_range(8, STAGE.y * 0.62))
		st.color = Color(1, 1, 1).lerp(Color(0.8, 0.85, 1.0), randf())
		st.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stage.add_child(st)
		var tw: = st.create_tween().set_loops()
		tw.tween_interval(randf_range(0.0, 2.0))
		tw.tween_property(st, "modulate:a", 0.15, randf_range(0.6, 1.4)).set_trans(Tween.TRANS_SINE)
		tw.tween_property(st, "modulate:a", 1.0, randf_range(0.6, 1.4)).set_trans(Tween.TRANS_SINE)

	_rays = UiKit.rays(Color(1, 1, 1, 1), 300)
	_rays.position = PIECE - Vector2(150, 150)
	_rays.pivot_offset = Vector2(150, 150)
	_rays.modulate.a = 0.0
	_rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_rays)
	_halo = UiKit.glow(Color(0.7, 0.6, 1.0, 0.7), 190)
	_halo.position = PIECE - Vector2(95, 95)
	_halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_halo)
	var pulse: = _halo.create_tween().set_loops()
	pulse.tween_property(_halo, "modulate:a", 0.55, 1.3).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(_halo, "modulate:a", 1.0, 1.3).set_trans(Tween.TRANS_SINE)
	_ring = TextureRect.new()
	_ring.texture = _star_ring(132)
	_ring.size = Vector2(132, 132)
	_ring.position = PIECE - Vector2(66, 66)
	_ring.pivot_offset = Vector2(66, 66)
	_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_ring)
	_socket = PanelContainer.new()
	_socket.custom_minimum_size = Vector2(PIECE_SIZE + 16, PIECE_SIZE + 16)
	_socket.position = PIECE - _socket.custom_minimum_size * 0.5
	_socket.pivot_offset = _socket.custom_minimum_size * 0.5
	_socket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_socket)
	_piece = TextureRect.new()
	_piece.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_piece.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_piece.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_piece.custom_minimum_size = Vector2(PIECE_SIZE, PIECE_SIZE)
	_piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_socket.add_child(_piece)
	_tier_l = menus._ro_text("", 13, Color.WHITE, true)
	_tier_l.add_theme_constant_override("outline_size", 5)
	_tier_l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.15))
	_tier_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tier_l.size = Vector2(200, 20)
	_tier_l.position = Vector2(PIECE.x - 100, PIECE.y + 70)
	_tier_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_tier_l)

	_spr = RoAssets.sprite(["npc_star_smith"])
	_astrid = TextureRect.new()
	_astrid.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_astrid.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_astrid.stretch_mode = TextureRect.STRETCH_SCALE
	_astrid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _spr != null:
		var c: = Vector2(_spr.canvas_size) * 2.0
		_astrid.size = c
		_astrid.position = Vector2(4, STAGE.y - c.y - 26)
		_astrid.texture = _hd(0)
	_stage.add_child(_astrid)

	var bub: = PanelContainer.new()
	var bb: = StyleBoxFlat.new()
	bb.bg_color = Color(1, 1, 1, 0.94)
	bb.border_color = Color(0.62, 0.55, 0.95)
	bb.set_border_width_all(1)
	bb.set_corner_radius_all(9)
	bb.set_content_margin_all(7)
	bub.add_theme_stylebox_override("panel", bb)
	bub.position = Vector2(10, 10)
	bub.custom_minimum_size = Vector2(STAGE.x - 20, 0)
	bub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(bub)
	var bcol: = VBoxContainer.new()
	bcol.add_theme_constant_override("separation", 0)
	bub.add_child(bcol)
	bcol.add_child(menus._ro_text(tr("Altair"), 11, INK, true))
	_bubble = menus._ro_text("", 11, Color(0.22, 0.2, 0.3))
	_bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bubble.custom_minimum_size.x = STAGE.x - 40
	bcol.add_child(_bubble)

	var have: = HBoxContainer.new()
	have.add_theme_constant_override("separation", 4)
	have.position = Vector2(STAGE.x - 120, STAGE.y - 32)
	have.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(have)
	have.add_child(UiKit.icon_rect(menus._item_icon("star_crumb"), 24))
	_crumbs_l = menus._ro_text("", 14, Color(1.0, 0.92, 0.7), true)
	_crumbs_l.add_theme_constant_override("outline_size", 4)
	_crumbs_l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.15))
	have.add_child(_crumbs_l)

	_tears_box = HBoxContainer.new()
	_tears_box.add_theme_constant_override("separation", 4)
	_tears_box.position = Vector2(STAGE.x - 120, STAGE.y - 60)
	_tears_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_tears_box)
	_tears_box.add_child(UiKit.icon_rect(menus._item_icon("hel_tear"), 24))
	_tears_l = menus._ro_text("", 14, Color(0.8, 0.85, 1.0), true)
	_tears_l.add_theme_constant_override("outline_size", 4)
	_tears_l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.15))
	_tears_box.add_child(_tears_l)


	_how_b = UiKit.button(tr("¿Cómo funciona?"))
	_how_b.add_theme_font_size_override("font_size", 11)
	_how_b.custom_minimum_size = Vector2(0, 24)

	_how_b.position = Vector2(14, STAGE.y - 44)
	_how_b.pressed.connect(_explain)
	_stage.add_child(_how_b)
	_banner = menus._ro_text("", 26, GOLD, true)
	_banner.add_theme_constant_override("outline_size", 8)
	_banner.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.2))
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.size = Vector2(STAGE.x, 40)
	_banner.position = Vector2(0, PIECE.y - 120)
	_banner.pivot_offset = Vector2(STAGE.x * 0.5, 20)
	_banner.modulate.a = 0.0
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_banner)
	_flash = ColorRect.new()
	_flash.color = Color(1, 1, 1, 0)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_flash)



static var _ring_tex: Texture2D
static func _star_ring(size: int) -> Texture2D:
	if _ring_tex != null:
		return _ring_tex
	var img: = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c: = size * 0.5
	var r: = size * 0.46
	for k in 12:
		var a: = TAU * k / 12.0
		var p: = Vector2(c, c) + Vector2(cos(a), sin(a)) * r
		var big: = k % 3 == 0
		for dy in range(-3, 4):
			for dx in range(-3, 4):
				var on: = (dx == 0 and absi(dy) <= (3 if big else 2)) or (dy == 0 and absi(dx) <= (3 if big else 2))\
				or (big and absi(dx) == 1 and absi(dy) == 1)
				if on:
					var x: = int(p.x) + dx
					var y: = int(p.y) + dy
					if x >= 0 and y >= 0 and x < size and y < size:
						img.set_pixel(x, y, Color(1, 0.95, 0.8, 1.0 if dx == 0 or dy == 0 else 0.6))

	for i in 360:
		var a: = TAU * i / 360.0
		var x: = int(c + cos(a) * r)
		var y: = int(c + sin(a) * r)
		if img.get_pixel(x, y).a < 0.1:
			img.set_pixel(x, y, Color(0.8, 0.75, 1.0, 0.35))
	_ring_tex = ImageTexture.create_from_image(img)
	return _ring_tex



static var _frames: = {}
func _hd(f: int) -> Texture2D:
	if _frames.has(f):
		return _frames[f]
	var img: = _spr.compose_image(0, f)
	if img == null:
		return null
	img.convert(Image.FORMAT_RGBA8)
	img = _scale2x(_scale2x(img))
	img.generate_mipmaps()
	var tex: = ImageTexture.create_from_image(img)
	_frames[f] = tex
	return tex



static func _scale2x(src: Image) -> Image:
	var w: = src.get_width()
	var h: = src.get_height()
	var p: = src.get_data().to_int32_array()
	var o: = PackedInt32Array()
	o.resize(w * h * 4)
	var ow: = w * 2
	for y in h:
		var up: = maxi(y - 1, 0) * w
		var row: = y * w
		var dn: = mini(y + 1, h - 1) * w
		for x in w:
			var e: = p[row + x]
			var a: = p[up + x]
			var d: = p[dn + x]
			var c: = p[row + maxi(x - 1, 0)]
			var b: = p[row + mini(x + 1, w - 1)]
			var i: = (y * 2) * ow + x * 2
			o[i] = a if c == a and c != d and a != b else e
			o[i + 1] = b if a == b and a != c and b != d else e
			o[i + ow] = c if d == c and d != b and c != a else e
			o[i + ow + 1] = d if b == d and b != a and d != c else e
	return Image.create_from_data(ow, h * 2, false, Image.FORMAT_RGBA8, o.to_byte_array())


func _shooting_star() -> void :
	var s: = ColorRect.new()
	s.size = Vector2(26, 2)
	s.color = Color(1, 1, 1, 0.9)
	s.rotation = deg_to_rad(28)
	s.position = Vector2(randf_range(20, STAGE.x - 80), randf_range(10, 90))
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(s)
	var t: = s.create_tween().set_parallel()
	t.tween_property(s, "position", s.position + Vector2(90, 48), 0.6)
	t.tween_property(s, "modulate:a", 0.0, 0.6)
	t.chain().tween_callback(s.queue_free)




var _how: = -1
var _how_b: Button
func _how_steps() -> Array:
	return [
		tr("«Cada Star Crumb vuelve a tirar las tres líneas de la pieza. La primera vez despiertan tres líneas Raras.»"), 
		tr("«En cada tirada la pieza puede subir de rango sola: un %d%% de Raro a Épico y un %d%% de Épico a Legendario. No hace falta fijar nada, y el rango nunca baja.»") % [
			roundi(float(GameData.POTENTIAL_UP[0]) * 100.0), roundi(float(GameData.POTENTIAL_UP[1]) * 100.0)], 
		tr("«La primera línea siempre es del rango de la pieza. La segunda y la tercera tienen un %d%% de serlo; si no, salen un rango más abajo.»") % roundi(GameData.POTENTIAL_SAME * 100.0), 
		tr("«Fijar una línea la guarda tal cual en la próxima tirada, hasta dos líneas, por %d Star Crumbs más cada una. Sirve para quedarte con una buena, no para subir de rango.»") % GameData.POTENTIAL_LOCK_COST, 
		tr("«Una línea Legendaria sale perfecta, con su valor más alto, un %d%% de las veces; si no, semi perfecta.»") % roundi(GameData.POTENTIAL_PERFECT * 100.0), 
	]


func _explain() -> void :
	if _busy:
		return
	world.menus.ui_click()
	var steps: = _how_steps()
	_how += 1
	if _how >= steps.size():
		_how = -1
		_how_b.text = tr("¿Cómo funciona?")
		_say(_greeting())
		return
	_say(steps[_how])
	_how_b.text = tr("Siguiente (%d/%d)") % [_how + 1, steps.size()]


func _say(text: String) -> void :
	if _bubble != null:
		_bubble.text = text


func _greeting() -> String:
	if Save.storage().is_empty():
		return tr("«Sin equipo no hay estrellas. Guarda algo en el Almacén Kafra y tráemelo.»")
	if Save.material("star_crumb") <= 0:
		return tr("«No tienes Star Crumbs. Salen de los MVP, de la Endless Tower y de los monstruos desde Infierno 10, más con cada Juramento, muy de vez en cuando.»")
	return tr("«Cada Star Crumb despierta tres líneas al azar. A veces la pieza sube de rango: Raro, Épico... y Legendario.»")






func _refresh(stage: = false) -> void :
	_fill_left()
	_fill_right()
	if stage:
		_show_piece()
	_crumbs_l.text = "x%d" % Save.material("star_crumb")
	_tears_l.text = "x%d" % Save.material("hel_tear")
	_tears_box.visible = Save.material("hel_tear") > 0


func _fill_left() -> void :
	for c in _left.get_children():
		_left.remove_child(c)
		c.queue_free()
	var store: = Save.storage()
	_left.add_child(menus._ro_text(tr("Almacén Kafra  %d / %d") % [Save.storage_used(), Save.storage_cap()], 12, Color(0.12, 0.25, 0.75), true))
	_left.add_child(menus._store_tabs( func(): _refresh(), func(s): return not Equipment.is_soul(s)))
	var grid: = GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 3)
	_left.add_child(menus._store_scroll(grid, 6))
	var shown: = menus._store_shown( func(s): return not Equipment.is_soul(s))
	for s_it in shown:
		var uid: = str(s_it.uid)
		var cell: = Button.new()
		cell.custom_minimum_size = Vector2(40, 40)
		cell.focus_mode = Control.FOCUS_NONE
		var sel: = uid == _uid
		var t: = Potential.tier(s_it)
		var col: = Potential.tier_color(t) if t > 0 else Equipment.item_color(s_it)
		var box: = menus._cell_box(col, sel or t > 0, 3 if sel else (2 if t > 0 else 1))
		for sn in ["normal", "hover", "pressed"]:
			cell.add_theme_stylebox_override(sn, box)
		var center: = CenterContainer.new()
		center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(center)
		center.add_child(UiKit.icon_rect(menus._item_icon(Equipment.item_def(s_it).icon), 30))
		if t > 0:
			var star: = menus._ro_text("★", 10, col, true)
			star.add_theme_constant_override("outline_size", 3)
			star.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.2))
			star.mouse_filter = Control.MOUSE_FILTER_IGNORE
			star.position = Vector2(26, 0)
			cell.add_child(star)
		menus._owner_star(cell, uid)
		menus._set_hover(cell, menus._item_hover(s_it, menus._owner_feet(uid)))
		cell.pressed.connect( func():
			if _busy:
				return
			if _uid != uid:
				_before = []
				_tear_ask = -1
				_roll_ask = false
			_uid = uid
			_load_locks()
			world.menus.ui_click()
			_refresh(true))
		grid.add_child(cell)
	for i in maxi(0, 18 - shown.size()):
		var empty: = Panel.new()
		empty.custom_minimum_size = Vector2(40, 40)
		empty.add_theme_stylebox_override("panel", menus._cell_box(Color(0.84, 0.86, 0.92), false, 1))
		empty.modulate.a = 0.7
		grid.add_child(empty)



func _show_piece() -> void :
	var it: = Save.storage_item(_uid)
	_piece.texture = menus._item_icon(Equipment.item_def(it).icon) if not it.is_empty() else null
	var t: = Potential.tier(it)
	var col: = Potential.tier_color(t) if t > 0 else Color(0.7, 0.72, 0.85)
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.1, 0.25, 0.92)
	sb.border_color = col
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(40)
	sb.set_content_margin_all(8)
	sb.shadow_color = Color(col, 0.6)
	sb.shadow_size = 10 if t > 0 else 4
	sb.anti_aliasing = true
	_socket.add_theme_stylebox_override("panel", sb)
	_halo.self_modulate = col if t > 0 else Color(0.7, 0.6, 1.0)
	_tier_l.text = (tr("Potencial %s") % Potential.tier_name(t)).to_upper() if t > 0 else (tr("Sin potencial") if not it.is_empty() else "")
	_tier_l.add_theme_color_override("font_color", col.lightened(0.2) if t > 0 else Color(0.8, 0.82, 0.95))




func _fill_right(hidden: = false) -> void :
	for c in _right.get_children():
		_right.remove_child(c)

		if c != _auto_bar or not _auto:
			c.queue_free()
	if not _auto:
		_drop_auto_bar()
	_rows.clear()
	_roll_b = null
	var it: = Save.storage_item(_uid)
	if it.is_empty():
		_drop_auto_bar()
		_right.add_child(menus._ro_text(tr("Tu Almacén Kafra está vacío."), 12, Color(0.28, 0.3, 0.4)))
		return
	var t: = Potential.tier(it)
	_right.add_child(menus._ro_text(Equipment.item_name(it), 15, Equipment.item_color(it), true))
	_right.add_child(menus._owner_line(str(it.uid)))

	_head = HBoxContainer.new()
	_head.add_theme_constant_override("separation", 8)
	_right.add_child(_head)
	_fill_head(_head, _hold_tier if _hold_tier >= 0 else t)

	var lines: = Potential.lines(it)
	_stat_over = _stats_over(_uid)
	for i in Potential.LINES:
		var row: = _line_row(lines[i] if i < lines.size() else {}, i, i < lines.size())
		_right.add_child(row)
		_rows.append(row)
		if hidden:
			row.modulate.a = 0.0




	if not hidden and lines.any( func(l): return str(l.get("k", "")) == "stats"):
		var over_txt: = ""
		if not _stat_over.is_empty():
			var who: = ", ".join(_stat_over.map( func(o): return menus._class_title(str(o[0]))))
			var top: = "%+d%%" % roundi(float(_stat_over[0][1]) * 100.0)
			over_txt = (tr("Con esta pieza, %s llega a %s en todos los atributos (equipo inicial, cartas, Einherjar...): pasa del tope de 60%% y lo que sobra no cuenta.") % [who, top]) if str(_stat_over[0][2]) == "" else (tr("Con esta pieza, %s llega a %s de %s (equipo inicial, cartas, Einherjar...): pasa del tope de 60%% y lo que sobra no cuenta.") % [who, top, tr(str(_stat_over[0][2]))])
		var cap: = menus._ro_text(over_txt if over_txt != "" else tr("Los % de atributos de todas tus piezas se suman y cuentan como máximo 60%: lo que pase no cuenta."), 
			10, Color(0.8, 0.15, 0.12) if over_txt != "" else Color(0.45, 0.3, 0.7))
		cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cap.custom_minimum_size.x = 300
		_right.add_child(cap)




	if not _before.is_empty() and not hidden and not _auto:
		var was: = VBoxContainer.new()
		was.add_theme_constant_override("separation", 0)
		_right.add_child(was)

		was.add_child(menus._ro_text(tr("Antes:"), 11, Color(0.3, 0.32, 0.42), true))
		for l in _before:
			var bl: = menus._ro_text("· " + Potential.line_text(l), 11, Potential.tier_color(int(l.t)).darkened(0.45))

			bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			bl.custom_minimum_size.x = 320
			was.add_child(bl)
	var gap: = Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_right.add_child(gap)

	var locks: = _locks.filter( func(x): return int(x) < lines.size()).size()
	var cost: = Potential.cost(locks)
	var have: = Save.material("star_crumb")
	var foot: = HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	_right.add_child(foot)
	var price: = HBoxContainer.new()
	price.add_theme_constant_override("separation", 3)
	price.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(price)
	price.add_child(UiKit.icon_rect(menus._item_icon("star_crumb"), 22))
	var pl: = menus._ro_text(tr("%d de %d") % [cost, have], 12, INK if have >= cost else Color(0.75, 0.2, 0.2), true)
	pl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	price.add_child(pl)
	if locks > 0:
		var ll: = menus._ro_text(tr("(%d fijadas)") % locks, 10, Color(0.55, 0.42, 0.1))
		ll.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		price.add_child(ll)

	var risky: = false
	for i in lines.size():
		if not _locks.has(i) and int(lines[i].get("t", 0)) >= GameData.POTENTIAL_TIERS.size():
			risky = true
	if not risky:
		_roll_ask = false
	_roll_b = UiKit.button(tr("¿Seguro? Pierdes una Legendaria") if _roll_ask else (tr("Despertar") if t == 0 else tr("Volver a tirar")), true)
	_roll_b.custom_minimum_size = Vector2(170, 40)
	_roll_b.disabled = have < cost or _busy
	if _roll_ask:
		_roll_b.add_theme_color_override("font_color", Color(0.75, 0.2, 0.15))
		_roll_b.tooltip_text = tr("Tienes una línea Legendaria sin fijar: la nueva tirada la cambia. Fíjala o vuelve a hacer clic.")
	_roll_b.pressed.connect( func():
		if risky and not _roll_ask:
			_roll_ask = true
			world.menus.ui_click()
			_fill_right()
			return
		_roll_ask = false
		_roll(cost))
	foot.add_child(_roll_b)


	if _auto:
		_right.add_child(_auto_row())
	else:
		var auto_row: = HBoxContainer.new()
		auto_row.add_theme_constant_override("separation", 8)
		_right.add_child(auto_row)
		var hint: = menus._ro_text(tr("Tira sola hasta que salga lo que buscas."), 10, Color(0.28, 0.3, 0.42))
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		auto_row.add_child(hint)
		auto_row.custom_minimum_size.y = AUTO_ROW_H

		var ab: = menus._ro_button(tr("Automático..."), func(): pass)
		ab.custom_minimum_size = Vector2(96, 22)
		ab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ab.disabled = _busy or have < cost
		ab.pressed.connect(_auto_setup)
		auto_row.add_child(ab)






const AUTO_ROW_H: = 32.0
func _auto_row() -> HBoxContainer:
	var text: = tr("Automático: %d tiradas · %d Star Crumbs") % [_auto_n, _auto_spent]
	if _auto_bar != null and is_instance_valid(_auto_bar):
		_auto_prog.text = text
		return _auto_bar
	_auto_bar = HBoxContainer.new()
	_auto_bar.add_theme_constant_override("separation", 8)
	_auto_bar.custom_minimum_size.y = AUTO_ROW_H
	_auto_prog = menus._ro_text(text, 11, Color(0.12, 0.25, 0.75), true)
	_auto_prog.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_auto_prog.custom_minimum_size.x = 200
	_auto_prog.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_auto_prog.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_auto_bar.add_child(_auto_prog)
	var stop: = menus._ro_button(tr("Detener"), func(): pass)
	stop.custom_minimum_size = Vector2(96, 22)
	stop.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stop.disabled = _auto_stop

	stop.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	stop.pressed.connect( func():
		_auto_stop = true

		_skip = true
		stop.disabled = true)
	_auto_bar.add_child(stop)
	stop.grab_focus.call_deferred()
	return _auto_bar



func _drop_auto_bar() -> void :
	if _auto_bar != null and is_instance_valid(_auto_bar):
		if _auto_bar.get_parent() != null:
			_auto_bar.get_parent().remove_child(_auto_bar)
		_auto_bar.queue_free()
	_auto_bar = null
	_auto_prog = null




func _fill_head(head: HBoxContainer, t: int) -> void :
	for c in head.get_children():
		head.remove_child(c)
		c.queue_free()
	if t > 0:
		head.add_child(_pill(Potential.tier_name(t).to_upper(), Potential.tier_color(t)))
		if t < GameData.POTENTIAL_TIERS.size():
			var up: = menus._ro_text(tr("%d%% de subir a %s en cada tirada") % [roundi(float(GameData.POTENTIAL_UP[t - 1]) * 100.0), Potential.tier_name(t + 1)], 
				10, Color(0.28, 0.3, 0.4))
			up.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_head_wrap(up)
			head.add_child(up)
		else:
			var pf: = menus._ro_text(tr("Cada línea Legendaria: %d%% de salir perfecta") % roundi(GameData.POTENTIAL_PERFECT * 100.0), 10, Color(0.55, 0.42, 0.1))
			pf.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_head_wrap(pf)
			head.add_child(pf)
	else:
		var none: = menus._ro_text(tr("Sin potencial: el primer Star Crumb le da tres líneas Raras."), 11, Color(0.28, 0.3, 0.4))
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.custom_minimum_size.x = 290
		head.add_child(none)
	head.add_child(_lines_help())





func _head_wrap(l: Label) -> void :
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 150
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_stretch_ratio = 8.0



func _lines_help() -> Control:
	var gap: = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box: = HBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(gap)
	var help: = UiKit.tag("?", Color(0.45, 0.52, 0.75), 11)
	help.mouse_filter = Control.MOUSE_FILTER_STOP
	help.mouse_default_cursor_shape = Control.CURSOR_HELP
	help.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var rows: = [tr("Líneas que pueden salir (Raro / Épico / Legendario / perfecta):")]
	for k in GameData.POTENTIAL_LINES:
		var vals: Array = GameData.POTENTIAL_LINES[k].vals
		var nums: = "/".join(vals.map( func(v): return str(roundi(float(v) * 100.0))))
		rows.append("· " + tr(str(GameData.POTENTIAL_LINES[k].text)) % nums)
	help.tooltip_text = "\n".join(rows)
	box.add_child(help)
	return box


func _pill(text: String, col: Color) -> PanelContainer:
	var p: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(9)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	sb.shadow_color = Color(col, 0.5)
	sb.shadow_size = 4
	p.add_theme_stylebox_override("panel", sb)
	var l: = menus._ro_text(text, 12, Color.WHITE, true)
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_outline_color", col.darkened(0.45))
	p.add_child(l)
	return p











var _stat_over: Array = []
const _STAT_NAMES: = {"str": "FUE", "agi": "AGI", "vit": "VIT", "int": "INT", "dex": "DES", "luk": "SUE"}
func _stats_over(uid: String) -> Array:
	var out: Array = []
	if uid == "":
		return out
	var ein: = Einherjar.mods()
	for c in Save.loadout_owners(uid):
		var tot: = {}
		for src in menus.BonusSummary.of_class(str(c)):
			var m: Dictionary = src[1]
			for k in m:
				if str(k) == "all_pct" or (str(k).ends_with("_pct") and _STAT_NAMES.has(str(k).get_slice("_", 0))):
					tot[k] = float(tot.get(k, 0.0)) + float(m[k])
		for k in ein:
			if str(k) == "all_pct" or (str(k).ends_with("_pct") and _STAT_NAMES.has(str(k).get_slice("_", 0))):
				tot[k] = float(tot.get(k, 0.0)) + float(ein[k])
		var all: = float(tot.get("all_pct", 0.0))
		var best: = all
		var which: = ""
		for st in _STAT_NAMES:
			var v: = all + float(tot.get(st + "_pct", 0.0))
			if v > best + 0.0005:
				best = v
				which = str(_STAT_NAMES[st])
		if best > GameData.STAT_PCT_CAP + 0.0005:
			out.append([str(c), best, which])
	out.sort_custom( func(a, b): return float(a[1]) > float(b[1]))
	return out


func _line_row(l: Dictionary, i: int, has: bool) -> PanelContainer:
	var lt: = int(l.get("t", 0)) if has else 0
	var perfect: = has and Potential.is_perfect(l)
	var col: = Potential.tier_color(lt) if lt > 0 else Color(0.8, 0.82, 0.88)
	var row: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.95, 0.78) if perfect else (Color(col, 0.1) if lt > 0 else Color(0.96, 0.965, 0.98))
	sb.border_color = Color(col, 0.85)
	sb.set_border_width_all(2 if perfect else 1)
	sb.border_width_left = 5
	sb.set_corner_radius_all(7)
	sb.content_margin_left = 9
	sb.content_margin_right = 6
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	if perfect:
		sb.shadow_color = Color(GOLD, 0.55)
		sb.shadow_size = 6
	row.add_theme_stylebox_override("panel", sb)
	row.custom_minimum_size = Vector2(320, 40)
	row.pivot_offset = Vector2(160, 20)
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	row.add_child(h)
	var txtcol: = VBoxContainer.new()
	txtcol.add_theme_constant_override("separation", -2)
	txtcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(txtcol)

	var over_cap: = has and str(l.get("k", "")) == "stats" and not _stat_over.is_empty()
	var txt: = menus._ro_text(Potential.line_text(l) if has else tr("Línea por despertar"), 12, 
		Color(0.85, 0.15, 0.12) if over_cap else (col.darkened(0.4) if lt > 0 else Color(0.42, 0.44, 0.52)), lt > 0)
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.custom_minimum_size.x = 220
	txtcol.add_child(txt)
	if lt > 0:
		var tag: = Potential.tier_name(lt)
		if lt >= GameData.POTENTIAL_TIERS.size():
			tag = ("★ " + tr("Perfecta")) if perfect else tr("Semi perfecta")
		txtcol.add_child(menus._ro_text(tag, 9, GOLD.darkened(0.25) if perfect else col.darkened(0.2), perfect))


	if has and Potential.is_semi(l) and Save.material("hel_tear") > 0:
		var ask: = _tear_ask == i
		var tb: = UiKit.button(tr("¿Seguro?") if ask else "", ask)
		tb.icon = menus._item_icon("hel_tear")
		tb.expand_icon = false
		tb.custom_minimum_size = Vector2(70 if ask else 34, 28)
		tb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tb.tooltip_text = tr("Lágrima de Hel: esta línea Legendaria semi perfecta pasa a perfecta (tienes %d).") % Save.material("hel_tear")
		tb.disabled = _busy
		tb.pressed.connect( func():
			if _tear_ask == i:
				_use_tear(i)
			else:
				_tear_ask = i
				world.menus.ui_click()
				_fill_right())
		h.add_child(tb)
	if has:
		var locked: = _locks.has(i)
		var lock: = UiKit.button(tr("Fijada") if locked else tr("Fijar"), locked)
		lock.custom_minimum_size = Vector2(64, 28)
		lock.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lock.tooltip_text = tr("Una línea fijada se queda en la próxima tirada (+%d Star Crumbs cada una).") % GameData.POTENTIAL_LOCK_COST
		lock.disabled = _busy
		lock.pressed.connect( func():
			if _locks.has(i):
				_locks.erase(i)
			elif _locks.size() < Potential.LINES - 1:
				_locks.append(i)
			_save_locks()
			_roll_ask = false
			world.menus.ui_click()
			_fill_right())
		h.add_child(lock)
	return row




func _load_locks() -> void :
	_locks = []
	var all = Save.setting("pot_locks", {})
	if not (all is Dictionary) or not (all.get(_uid) is Array):
		return
	for x in all[_uid]:
		var i: = int(x)
		if i >= 0 and i < Potential.LINES and not _locks.has(i) and _locks.size() < Potential.LINES - 1:
			_locks.append(i)




func _save_locks() -> void :
	var old = Save.setting("pot_locks", {})
	var all: Dictionary = (old as Dictionary).duplicate(true) if old is Dictionary else {}
	if _locks.is_empty():
		all.erase(_uid)
	else:
		all[_uid] = _locks.duplicate()
	var have: = {}
	for it in Save.storage():
		have[str(it.get("uid", ""))] = true
	for k in all.keys():
		if not have.has(str(k)):
			all.erase(k)
	Save.set_setting("pot_locks", all)




func _roll(cost: int) -> void :
	var it: = Save.storage_item(_uid)
	if _busy or it.is_empty() or Save.material("star_crumb") < cost:
		return
	var had: = Potential.has(it)
	var locks: = _locks.filter( func(x): return int(x) < Potential.lines(it).size())
	var old_tier: = Potential.tier(it)
	_before = Potential.lines(it).duplicate(true) if had else []

	Save.add_material("star_crumb", - cost)

	_how = -1
	_how_b.text = tr("¿Cómo funciona?")
	var up: = Potential.roll(it, locks)
	Save.mark_dirty()
	Save.flush()
	_busy = true
	_skip = false
	_crumbs_l.text = "x%d" % Save.material("star_crumb")
	_hold_tier = old_tier
	_fill_right(true)
	await _play(it, up or old_tier == 0, locks)
	_hold_tier = -1
	if not is_inside_tree():
		return
	_busy = false
	_refresh(true)
	_say(_comment(it, up, had))
















func _auto_cfg() -> Dictionary:
	var c: = {"keys": [], "min": 2, "need": 1, "lock": true, "tier": 0, "legend": true, "budget": 25, "speed": 1, "per": [[], [], []], 
		"skip": [false, false, false]}
	var saved = Save.setting("pot_auto", {})
	if saved is Dictionary:
		for k in c:
			if saved.has(k):
				c[k] = saved[k]

		if not saved.has("speed") and saved.has("fast"):
			c["speed"] = 1 if bool(saved.fast) else 0
	c["speed"] = clampi(int(c.speed), 0, 2)
	var skip: = []
	for i in Potential.LINES:
		skip.append(c.skip is Array and i < (c.skip as Array).size() and bool(c.skip[i]))
	c["skip"] = skip
	c["keys"] = (c.keys as Array).filter( func(k): return GameData.POTENTIAL_LINES.has(str(k)))


	var per: = []
	for i in Potential.LINES:
		var p = (c.per as Array)[i] if c.per is Array and i < (c.per as Array).size() else []
		per.append((p as Array).filter( func(k): return GameData.POTENTIAL_LINES.has(str(k))) if p is Array else [])
	c["per"] = per
	return c




static func _per_line(cfg: Dictionary) -> bool:
	return (cfg.get("per", []) as Array).any( func(p): return not (p as Array).is_empty()) or _skips(cfg) > 0



static func _skipped(cfg: Dictionary, i: int) -> bool:
	var s = cfg.get("skip", [])
	return s is Array and i >= 0 and i < (s as Array).size() and bool(s[i])


static func _skips(cfg: Dictionary) -> int:
	var n: = 0
	for i in Potential.LINES:
		if _skipped(cfg, i):
			n += 1
	return n




static func _no_goal(cfg: Dictionary) -> bool:
	return _skips(cfg) >= Potential.LINES


func _auto_setup() -> void :
	if _busy:
		return
	world.menus.ui_click()
	var cfg: = _auto_cfg()
	var w: Dictionary = menus._float_window(tr("Tirada automática"))
	var body: VBoxContainer = w.body
	var intro: = menus._ro_text(tr("Altair tira solo, una tras otra, y se detiene en cuanto sale lo que pides (o al llegar al tope de Star Crumbs)."), 11, Color(0.28, 0.3, 0.42))
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.custom_minimum_size.x = 560
	body.add_child(intro)

	body.add_child(menus._ro_text(tr("Líneas que buscas (ninguna marcada: cualquiera)"), 12, Color(0.12, 0.25, 0.75), true))
	var grid: = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	body.add_child(grid)
	for k in GameData.POTENTIAL_LINES:
		var key: = str(k)
		var b: = menus._ro_button(_line_label(key), func(): pass)
		b.toggle_mode = true
		b.button_pressed = (cfg.keys as Array).has(key)
		b.custom_minimum_size = Vector2(196, 26)
		b.clip_text = true
		b.tooltip_text = tr(str(GameData.POTENTIAL_LINES[key].text)) % "X"

		var full: = b.text
		b.resized.connect( func(): _fit_button(b, full))
		b.toggled.connect( func(on: bool):
			var keys: Array = cfg.keys
			if on and not keys.has(key):
				keys.append(key)
			elif not on:
				keys.erase(key))
		grid.add_child(b)

	body.add_child(menus._ro_text(tr("Por línea (opcional)"), 12, Color(0.12, 0.25, 0.75), true))
	var per_row: = HBoxContainer.new()
	per_row.add_theme_constant_override("separation", 4)
	body.add_child(per_row)
	for i in Potential.LINES:
		per_row.add_child(_per_button(cfg, i))
	var per_note: = menus._ro_text(tr("Con una línea elegida aquí, Altair busca cada línea en su lugar y para cuando están todas («Cuántas» no cuenta). «No importa»: esa línea no se busca ni se fija. La línea 1 siempre sale de la calidad de la pieza."), 10, Color(0.28, 0.3, 0.42))
	per_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	per_note.custom_minimum_size.x = 560
	body.add_child(per_note)
	var rows: = VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	body.add_child(rows)
	var row: = func(label: String, control: Control) -> void :
		var h: = HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var l: = menus._ro_text(label, 12, Color(0.15, 0.17, 0.3), true)
		l.custom_minimum_size.x = 170
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(l)
		h.add_child(control)
		rows.add_child(h)
	row.call(tr("Calidad mínima"), menus._opt_segments([[Potential.tier_name(1), 1], [Potential.tier_name(2), 2], [Potential.tier_name(3), 3], ["★ " + tr("Perfecta"), 4]], 
		int(cfg.min), func(v): cfg["min"] = int(v)))
	row.call(tr("Cuántas"), menus._opt_segments([["1", 1], ["2", 2], ["3", 3]], int(cfg.need), func(v): cfg["need"] = int(v)))
	row.call(tr("Al encontrar una"), menus._opt_segments([[tr("Fijarla y seguir"), true], [tr("Parar"), false]], bool(cfg.lock), func(v): cfg["lock"] = bool(v)))
	row.call(tr("Parar al subir a"), menus._opt_segments([[tr("No"), 0], [Potential.tier_name(2), 2], [Potential.tier_name(3), 3]], int(cfg.tier), func(v): cfg["tier"] = int(v)))
	row.call(tr("Línea Legendaria"), menus._opt_segments([[tr("Parar"), true], [tr("Seguir"), false]], bool(cfg.legend), func(v): cfg["legend"] = bool(v)))
	row.call(tr("Gastar como máximo"), menus._opt_segments([["10", 10], ["25", 25], ["50", 50], ["100", 100], [tr("Todo"), 0]], int(cfg.budget), func(v): cfg["budget"] = int(v)))
	row.call(tr("Velocidad"), menus._opt_segments([[tr("Rápida"), 1], [tr("Con animación"), 0], [tr("Instantánea"), 2]], int(cfg.speed), func(v): cfg["speed"] = int(v)))
	var note: = menus._ro_text(tr("Cada línea fijada suma %d Star Crumbs a cada tirada. Las que ya fijaste se quedan.") % GameData.POTENTIAL_LOCK_COST, 10, Color(0.55, 0.42, 0.1))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 560
	body.add_child(note)
	var foot: = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 6)
	body.add_child(foot)


	var no_goal: = menus._ro_text("", 11, Color(0.7, 0.2, 0.15), true)
	no_goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	no_goal.custom_minimum_size.x = 330
	no_goal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	no_goal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(no_goal)
	foot.add_child(menus._ro_button(tr("Cancelar"), w.shut))
	var go: = menus._ro_button(tr("Empezar"), func():
		if _no_goal(cfg):
			menus.ui_click()
			no_goal.text = tr("Las tres líneas están en «No importa»: elige al menos una para buscar.")
			return
		Save.set_setting("pot_auto", cfg.duplicate(true))
		w.shut.call()
		_auto_run(cfg))
	foot.add_child(go)
	menus._float_show(w, go)



const SKIP_ID: = 1000





func _per_button(cfg: Dictionary, i: int) -> Button:
	var b: = menus._ro_button("", func(): pass)
	b.custom_minimum_size = Vector2(196, 26)
	b.clip_text = true
	var label: = func() -> void :
		var p: Array = cfg.per[i]
		var what: = tr("Cualquiera") if p.is_empty() else (_line_label(str(p[0])) if p.size() == 1 else tr("%d tipos") % p.size())
		if bool(cfg.skip[i]):
			what = tr("No importa")
		var full: = "%s: %s ▾" % [tr("Línea %d") % (i + 1), what]
		b.tooltip_text = full if p.size() <= 1 else ", ".join(p.map( func(k): return _line_label(str(k))))
		b.text = full
		_fit_button(b, full)
	label.call()
	b.resized.connect( func(): label.call())
	b.pressed.connect( func():
		var menu: = PopupMenu.new()
		menu.hide_on_checkable_item_selection = false
		menu.add_item(tr("Cualquiera"), 0)


		menu.add_item(tr("No importa"), SKIP_ID)
		menu.add_separator()
		var keys: Array = GameData.POTENTIAL_LINES.keys()
		for j in keys.size():
			menu.add_check_item(_line_label(str(keys[j])), j + 1)
			menu.set_item_checked(menu.get_item_index(j + 1), (cfg.per[i] as Array).has(str(keys[j])))
		menus._root.add_child(menu)
		menu.id_pressed.connect( func(id: int):
			var p: Array = cfg.per[i]
			cfg.skip[i] = id == SKIP_ID
			if id == 0 or id == SKIP_ID:
				p.clear()
				for j in keys.size():
					menu.set_item_checked(menu.get_item_index(j + 1), false)
				menu.hide()
			else:
				var k: = str(keys[id - 1])
				if p.has(k):
					p.erase(k)
				else:
					p.append(k)
				menu.set_item_checked(menu.get_item_index(id), p.has(k))
			label.call())
		menu.popup_hide.connect(menu.queue_free)
		var at: = b.get_screen_position() + Vector2(0, b.size.y * b.get_global_transform().get_scale().y)
		menu.popup(Rect2i(Vector2i(at), Vector2i.ZERO)))
	return b






static func _fit_button(b: Button, full: String) -> void :
	var f: = b.get_theme_font("font")
	var fs: = b.get_theme_font_size("font_size")
	var room: = b.size.x - 14.0
	if f == null or room <= 0.0:
		return
	var t: = full
	if f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
		while t.length() > 1 and f.get_string_size(t + "...", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
			t = t.left(-1)
		t = t.strip_edges().trim_suffix(",") + "..."
	if b.text != t:
		b.text = t


func _line_label(key: String) -> String:
	var t: String = tr(str(GameData.POTENTIAL_LINES[key].text)) % "X"
	var cut: = t.find(" (")
	return t.left(cut) if cut > 0 else t





static func _auto_match(l: Dictionary, cfg: Dictionary, at: = -1) -> bool:
	if _skipped(cfg, at):
		return false
	var keys: Array = cfg.keys
	var per: Array = cfg.get("per", [])
	if at >= 0 and at < per.size() and not (per[at] as Array).is_empty():
		keys = per[at]
	if not keys.is_empty() and not keys.has(str(l.get("k", ""))):
		return false
	var q: = int(cfg.min)
	if q >= 4:
		return Potential.is_perfect(l)
	return int(l.get("t", 0)) >= q



static func _auto_hits(it: Dictionary, cfg: Dictionary) -> Array:
	var ls: = Potential.lines(it)
	var per: = _per_line(cfg)
	var hits: Array = []
	for i in ls.size():
		if _auto_match(ls[i], cfg, i if per else -1):
			hits.append(i)
	return hits








func _auto_goal(cfg: Dictionary, hits: Array) -> Array:
	if _per_line(cfg):
		var want: = 0
		var found: = 0
		for i in Potential.LINES:
			if _skipped(cfg, i):
				continue
			want += 1
			if hits.has(i) or _auto_kept.has(i):
				found += 1
		return [found, want]
	var stuck: = _auto_kept.filter( func(i): return not hits.has(i)).size()
	return [hits.size(), mini(int(cfg.need), Potential.LINES - stuck)]





func _auto_lock(it: Dictionary, cfg: Dictionary, hits: Array) -> void :
	var changed: = false
	for i in hits:
		if _auto_sure(it, cfg, i):
			continue
		if not _locks.has(i) and _locks.size() < Potential.LINES - 1:
			_locks.append(i)
			changed = true
	if changed:
		_save_locks()




func _auto_check(it: Dictionary, cfg: Dictionary, old_tier: int, fresh: Array) -> String:
	var ls: = Potential.lines(it)
	var hits: = _auto_hits(it, cfg)
	var g: = _auto_goal(cfg, hits)
	if int(g[0]) >= int(g[1]):
		return tr("«Ahí está lo que buscabas.»")
	if bool(cfg.lock):
		_auto_lock(it, cfg, hits)
	elif hits.any( func(i): return fresh.has(i) and not _auto_sure(it, cfg, i)):
		return tr("«Ahí está lo que buscabas.»")
	var t: = Potential.tier(it)
	if int(cfg.tier) > 0 and t >= int(cfg.tier) and old_tier < int(cfg.tier):
		return tr("«¡Tu pieza subió a %s! Me detengo aquí.»") % Potential.tier_name(t)
	if bool(cfg.legend):
		var top: = GameData.POTENTIAL_TIERS.size()
		for i in fresh:
			if i >= ls.size() or _locks.has(i) or int(ls[i].t) < top:
				continue




			if old_tier >= top and (i == 0 or not bool(ls[i].get("p", false))):
				continue
			return tr("«Salió una línea Legendaria: me detengo para que la veas.»")
	return ""




func _auto_sure(it: Dictionary, cfg: Dictionary, i: int) -> bool:
	if i != 0 or int(cfg.min) >= 4:
		return false
	var per: Array = cfg.get("per", [])
	var keys: Array = per[i] if i < per.size() and not (per[i] as Array).is_empty() else cfg.keys
	return keys.is_empty() and Potential.tier(it) >= int(cfg.min)





func _auto_trivial(it: Dictionary, cfg: Dictionary) -> bool:
	var t: = Potential.tier(it)
	if _per_line(cfg) or not (cfg.keys as Array).is_empty() or int(cfg.min) >= 4 or t == 0:
		return false
	var sure: = 0
	for i in Potential.LINES:
		if _locks.has(i):
			continue
		if (t if i == 0 else maxi(1, t - 1)) >= int(cfg.min):
			sure += 1
	return sure >= mini(int(cfg.need), Potential.LINES - _locks.size())





func _auto_run(cfg: Dictionary) -> void :
	var it: = Save.storage_item(_uid)
	if it.is_empty() or _busy:
		return
	if _no_goal(cfg):
		_say(tr("«Si ninguna línea importa, no tengo nada que buscar. Elige al menos una.»"))
		return
	if _auto_trivial(it, cfg):
		_say(tr("«Con esta pieza cada tirada ya trae eso: pide una calidad más alta o elige qué líneas buscas.»"))
		return



	_auto_kept = _locks.duplicate()
	if Potential.has(it):
		var hits: = _auto_hits(it, cfg)
		var g: = _auto_goal(cfg, hits)
		if int(g[0]) >= int(g[1]):
			_say(tr("«Tu pieza ya tiene lo que pides, así que no tiro. Pide más líneas en «Cuántas» o cambia lo que buscas.»"))
			return
		if bool(cfg.lock):
			_auto_lock(it, cfg, hits)
			_auto_kept = _locks.duplicate()
	_auto = true
	_auto_stop = false
	_auto_n = 0
	_auto_spent = 0
	_busy = true
	_how = -1
	_how_b.text = tr("¿Cómo funciona?")
	var budget: = int(cfg.budget)
	var speed: = int(cfg.get("speed", 1 if bool(cfg.get("fast", true)) else 0))
	var why: = ""
	while true:
		it = Save.storage_item(_uid)
		if it.is_empty() or not is_inside_tree():
			break
		if _auto_stop:
			why = tr("«Como digas, me detengo.»")
			break
		var locks: = _locks.filter( func(x): return int(x) < Potential.lines(it).size())
		var cost: = Potential.cost(locks.size())
		if Save.material("star_crumb") < cost:
			why = tr("«Se acabaron tus Star Crumbs.»")
			break
		if budget > 0 and _auto_spent + cost > budget:
			why = tr("«Llegamos al tope que pusiste: %d Star Crumbs.»") % _auto_spent
			break
		var old_tier: = Potential.tier(it)
		_before = Potential.lines(it).duplicate(true) if Potential.has(it) else []
		Save.add_material("star_crumb", - cost)
		_auto_spent += cost
		_auto_n += 1
		var up: = Potential.roll(it, locks)
		var fresh: Array = []
		for i in Potential.LINES:
			if not locks.has(i):
				fresh.append(i)
		Save.mark_dirty()
		_crumbs_l.text = "x%d" % Save.material("star_crumb")
		if speed == 2:


			if _auto_n == 1:
				_fill_right()
			elif _auto_n % 25 == 0:
				_auto_row()
				await get_tree().process_frame
		elif speed == 1:

			_fill_right()
			_show_piece()
			if up or old_tier == 0:
				_sound("refine_ok", -6.0)
			else:
				_sound("gem_ding", -12.0, 1.0 + randf() * 0.2)
			await _wait(0.12)
		else:
			_skip = false
			_hold_tier = old_tier
			_fill_right(true)
			await _play(it, up or old_tier == 0, locks)
			_hold_tier = -1
		if not is_inside_tree():
			return
		why = _auto_check(it, cfg, old_tier, fresh)
		if why != "":
			break
	Save.flush()
	_auto = false
	_busy = false
	if not is_inside_tree():
		return
	if speed == 2 and _auto_n > 0:
		_sound("refine_ok", -6.0)
	_refresh(true)
	_say("%s %s" % [why, tr("(%d tiradas, %d Star Crumbs)") % [_auto_n, _auto_spent]])




func _use_tear(i: int) -> void :
	_tear_ask = -1
	var it: = Save.storage_item(_uid)
	if _busy or it.is_empty() or Save.material("hel_tear") <= 0 or not Potential.tear(it, i):
		_fill_right()
		return
	Save.add_material("hel_tear", -1)
	Save.mark_dirty()
	Save.flush()
	_busy = true
	_skip = false
	_fill_right()
	_tears_l.text = "x%d" % Save.material("hel_tear")
	var tear: = UiKit.icon_rect(menus._item_icon("hel_tear"), 34)
	tear.position = Vector2(PIECE.x - 17, -40)
	tear.pivot_offset = Vector2(17, 17)
	tear.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(tear)
	_sound("gem_ding", -2.0, 0.7)
	if not _skip:
		var fall: = tear.create_tween()
		fall.tween_property(tear, "position:y", PIECE.y - 17, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await _wait(0.55)
	tear.queue_free()
	if not is_inside_tree():
		return
	var cold: = Color(0.55, 0.7, 1.0)
	_flash.color = Color(0.75, 0.85, 1.0, 0.9)
	create_tween().tween_property(_flash, "color:a", 0.0, 0.6)
	_rays.modulate = Color(cold, 0.0)
	var rt: = create_tween()
	rt.tween_property(_rays, "modulate:a", 0.9, 0.2)
	rt.tween_property(_rays, "modulate", Color(GOLD, 0.3), 1.0)
	_sparks(PIECE, cold, 16)
	_sparks(PIECE, GOLD, 12)
	_sound("refine_ok", -2.0)
	_sound("levelup", -4.0)
	_banner.text = "¡%s!" % tr("Perfecta").to_upper()
	_banner.add_theme_color_override("font_color", GOLD)
	_banner.modulate.a = 1.0
	_banner.scale = Vector2(0.3, 0.3)
	var bt: = create_tween()
	bt.tween_property(_banner, "scale", Vector2(1.15, 1.15), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	bt.tween_property(_banner, "scale", Vector2.ONE, 0.15)
	bt.tween_interval(1.0)
	bt.tween_property(_banner, "modulate:a", 0.0, 0.5)
	_busy = false
	_refresh(true)
	if i < _rows.size() and is_instance_valid(_rows[i]):
		var row: Control = _rows[i]
		var glow: = row.create_tween().set_loops(4)
		glow.tween_property(row, "modulate", Color(1.35, 1.25, 0.9), 0.14)
		glow.tween_property(row, "modulate", Color.WHITE, 0.14)
	_say(tr("«Una lágrima de la reina de Niflheim... Mira cómo la línea alcanza su punto más alto.»"))


func _sound(key: String, db: = 0.0, pitch: = -1.0) -> void :
	if world != null:
		world.play_sound(key, 0.0, db, pitch, false, true)


func _wait(t: float) -> void :
	var left: = t
	while left > 0.0 and not _skip and is_inside_tree():
		await get_tree().process_frame
		if not is_inside_tree():
			return
		left -= get_process_delta_time()




func _play(it: Dictionary, new_tier: bool, locks: Array) -> void :
	var t: = Potential.tier(it)
	var col: = Potential.tier_color(t)

	var crumb: = UiKit.icon_rect(menus._item_icon("star_crumb"), 28)
	crumb.position = Vector2(STAGE.x - 112, STAGE.y - 36)
	crumb.pivot_offset = Vector2(14, 14)
	crumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(crumb)
	_sound("gem_ding", -2.0)
	if not _skip:
		var fly: = crumb.create_tween().set_parallel()
		fly.tween_property(crumb, "position", PIECE - Vector2(14, 14), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fly.tween_property(crumb, "rotation", TAU, 0.25)
		fly.tween_property(crumb, "scale", Vector2(0.5, 0.5), 0.25)
		await _wait(0.25)
	crumb.queue_free()
	if not is_inside_tree():
		return
	_sparks(PIECE, Color(1, 0.95, 0.7), 8)


	var base: = _socket.position
	for k in 3:
		if _skip:
			break
		_sound("refine_hammer", -3.0, 0.9 + 0.1 * k)
		_socket.scale = Vector2(1.1 + 0.04 * k, 0.9 - 0.02 * k)
		create_tween().tween_property(_socket, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK)
		_halo.self_modulate = Color(1, 1, 1).lerp(col, (k + 1) / 3.0)
		_sparks(PIECE + Vector2(0, 20), col.lightened(0.3), 6 + k * 4)
		for j in 3 + k:
			_socket.position = base + Vector2(randf_range(-4, 4), randf_range(-2, 2)) * (1.0 + 0.4 * k)
			await _wait(0.03)
		_socket.position = base
		await _wait(0.18 if k < 2 else 0.24)
		if not is_inside_tree():
			return
	_socket.position = base
	_socket.scale = Vector2.ONE

	_show_piece()
	_flash.color = Color(col.lightened(0.6), 0.85)
	create_tween().tween_property(_flash, "color:a", 0.0, 0.5)
	_rays.modulate = Color(col, 0.0)
	var rt: = create_tween()
	rt.tween_property(_rays, "modulate:a", 0.85 if t >= 2 else 0.5, 0.2)
	rt.tween_property(_rays, "modulate:a", 0.25, 1.2)
	var spin: = _rays.create_tween().set_loops(6)
	spin.tween_property(_rays, "rotation", TAU, 5.0).from(0.0)
	_sound("refine_ok", -2.0)
	_sparks(PIECE, col, 14 + t * 6)

	_hold_tier = -1
	if _head != null and is_instance_valid(_head):
		_fill_head(_head, t)

	if new_tier:
		_banner.text = "¡%s!" % Potential.tier_name(t).to_upper()
		_banner.add_theme_color_override("font_color", col.lightened(0.15))
		_banner.modulate.a = 1.0
		_banner.scale = Vector2(0.3, 0.3)
		var bt: = create_tween()
		bt.tween_property(_banner, "scale", Vector2(1.15, 1.15), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		bt.tween_property(_banner, "scale", Vector2.ONE, 0.15)
		bt.tween_interval(1.2)
		bt.tween_property(_banner, "modulate:a", 0.0, 0.5)
		_sound(str(TIER_SOUND[t - 1]), 0.0)
		if t >= 2:
			_sound("levelup", -3.0)

		await _wait(1.1)
		if not is_inside_tree():
			return
	elif not _skip:
		await _wait(0.35)
		if not is_inside_tree():
			return


	var lines: = Potential.lines(it)
	for i in _rows.size():
		var row: PanelContainer = _rows[i]
		if not is_instance_valid(row):
			continue
		var l: Dictionary = lines[i] if i < lines.size() else {}
		var lt: = int(l.get("t", 1))
		if locks.has(i) or _skip:
			row.modulate.a = 1.0
			continue

		if lt >= GameData.POTENTIAL_TIERS.size():
			_sparks(PIECE, GOLD, 10)
			await _wait(0.15)
		var tcol: = Potential.tier_color(lt)
		row.modulate = Color(1.8, 1.8, 1.8, 1.0)
		row.scale = Vector2(1.06, 1.06)
		var home: = row.position.x
		row.position.x = home + 40.0
		var tw: = create_tween().set_parallel()
		tw.tween_property(row, "position:x", home, 0.12).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(row, "modulate", Color.WHITE, 0.22)
		tw.tween_property(row, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_sparks(PIECE + Vector2(0, -10 + 18 * i), tcol.lightened(0.2), 3 + lt * 2)
		_sound(str(TIER_SOUND[clampi(lt, 1, 3) - 1]), -4.0 if lt == 1 else -1.0)
		if Potential.is_perfect(l):
			_sound("levelup", -6.0)
			var glow: = create_tween().set_loops(3)
			glow.tween_property(row, "modulate", Color(1.35, 1.25, 0.9), 0.12)
			glow.tween_property(row, "modulate", Color.WHITE, 0.12)
		await _wait(0.14 if lt < 3 else 0.22)
		if not is_inside_tree():
			return
	for row in _rows:
		if is_instance_valid(row):
			row.modulate.a = 1.0
			row.scale = Vector2.ONE


func _sparks(at: Vector2, color: Color, n: int) -> void :
	for i in n:
		var s: = ColorRect.new()
		s.color = color.lightened(randf_range(0.0, 0.5))
		s.size = Vector2.ONE * randf_range(2.0, 5.0)
		s.rotation = randf() * TAU
		s.position = at
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stage.add_child(s)
		var to: = at + Vector2.from_angle(randf() * TAU) * randf_range(40.0, 120.0)
		var tw: = s.create_tween().set_parallel()
		tw.tween_property(s, "position", to, randf_range(0.4, 0.8)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tw.tween_property(s, "modulate:a", 0.0, 0.8).set_delay(0.2)
		tw.chain().tween_callback(s.queue_free)



func _comment(it: Dictionary, up: bool, had: bool) -> String:
	var lines: = Potential.lines(it)
	var perfect: = lines.filter( func(l): return Potential.is_perfect(l)).size()
	var legend: = lines.filter( func(l): return int(l.t) >= GameData.POTENTIAL_TIERS.size()).size()
	if legend >= 3 and perfect >= 3:
		return tr("«...Tres perfectas. En toda mi vida no había visto algo así.»")
	if legend >= 3:
		return tr("«¡Tres líneas Legendarias! Esto ya es una reliquia.»")
	if perfect > 0:
		return tr("«¡Una línea perfecta! Brilla como la estrella más alta.»")
	if up:
		return tr("«¡Mira cómo brilla! Tu pieza subió a %s.»") % Potential.tier_name(Potential.tier(it))
	if not had:
		return tr("«Tres líneas Raras despiertan. Cada Star Crumb más las vuelve a tirar.»")
	return tr("«Las estrellas se mueven... líneas nuevas.»")
