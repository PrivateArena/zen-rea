extends HBoxContainer

















const Potential = preload("res://scripts/core/potential.gd")
const StarSmith = preload("res://scripts/ui/star_smith_panel.gd")

var menus: Menus
var world: World

const STAGE: = Vector2(380, 392)
const SRC: = Vector2(92, 196)
const DST: = Vector2(288, 196)
const PIECE_SIZE: = 56.0
const SKY: = Color(0.07, 0.06, 0.17)
const INK: = Color(0.3, 0.22, 0.55)
const GOLD: = Color(1.0, 0.8, 0.3)
const RED: = Color(0.75, 0.2, 0.15)
const TIER_SOUND: = ["drop_blue", "drop_purple", "drop_yellow"]

var _src_uid: = ""
var _dst_uid: = ""

var _pick: = "src"
var _busy: = false
var _skip: = false

var _ask: = false


var _done: = false

var _left: VBoxContainer
var _right: VBoxContainer
var _stage: Control
var _bubble: Label
var _flash: ColorRect
var _banner: Label
var _rays: TextureRect
var _crumbs_l: Label

var _paid_crumbs: = false
var _zeny_l: Label
var _go_b: Button

var _sock: = {}
var _spr: RoSprite
var _altair: TextureRect
var _frame: = 0
var _frame_t: = 0.0
var _shoot_t: = 1.2
var _first_cell: Control


func _ready() -> void :
	add_theme_constant_override("separation", 14)
	_left = VBoxContainer.new()
	_left.add_theme_constant_override("separation", 4)
	_left.custom_minimum_size.x = 262
	add_child(_left)
	_build_stage()
	_right = VBoxContainer.new()
	_right.add_theme_constant_override("separation", 5)
	_right.custom_minimum_size = Vector2(300, STAGE.y)
	add_child(_right)
	var with_pot: = Save.storage().filter( func(s): return Potential.has(s) and not Equipment.is_soul(s))
	if not with_pot.is_empty():
		_src_uid = str(with_pot[0].uid)
		_pick = "dst"
	_refresh()
	_say(_greeting())
	if _first_cell != null:
		_first_cell.grab_focus.call_deferred()


func _process(delta: float) -> void :
	if _spr != null and _altair != null:
		_frame_t += delta
		if _frame_t >= maxf(0.08, _spr.frame_delay(0)):
			_frame_t = 0.0
			_frame = (_frame + 1) % maxi(1, _spr.frame_count(0))
			_altair.texture = _hd(_frame)
	_shoot_t -= delta
	if _shoot_t <= 0.0 and _stage != null:
		_shoot_t = randf_range(2.5, 5.0)
		_shooting_star()
	for k in _sock:
		var ring: TextureRect = _sock[k].ring
		ring.rotation += delta * (1.6 if _busy else (0.3 if k == "src" else -0.3))



func _input(event: InputEvent) -> void :
	if not _busy or _skip or not is_visible_in_tree():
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
	var dusk: = UiKit.glow(Color(0.45, 0.3, 0.85, 0.5), 460)
	dusk.position = Vector2(STAGE.x * 0.5 - 230, STAGE.y - 180)
	dusk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(dusk)
	for i in 40:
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

	for i in 15:
		var f: = (i + 1) / 16.0
		var d: = ColorRect.new()
		d.size = Vector2(3, 3)
		d.color = Color(0.85, 0.8, 1.0, 0.45)
		d.position = _arc(SRC, DST, f) - Vector2(1.5, 1.5)
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stage.add_child(d)
		var tw: = d.create_tween().set_loops()
		tw.tween_interval(f * 1.2)
		tw.tween_property(d, "modulate:a", 0.2, 0.6).set_trans(Tween.TRANS_SINE)
		tw.tween_property(d, "modulate:a", 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	_rays = UiKit.rays(Color(1, 1, 1, 1), 300)
	_rays.position = DST - Vector2(150, 150)
	_rays.pivot_offset = Vector2(150, 150)
	_rays.modulate.a = 0.0
	_rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_rays)
	_sock["src"] = _make_socket(SRC, tr("Da su potencial"))
	_sock["dst"] = _make_socket(DST, tr("Lo recibe"))

	_spr = RoAssets.sprite(["npc_star_smith"])
	_altair = TextureRect.new()
	_altair.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_altair.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_altair.stretch_mode = TextureRect.STRETCH_SCALE
	_altair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _spr != null:
		var c: = Vector2(_spr.canvas_size) * 1.6
		_altair.size = c
		_altair.position = Vector2(STAGE.x * 0.5 - c.x * 0.5, STAGE.y - c.y - 30)
		_altair.texture = _hd(0)
	_stage.add_child(_altair)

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

	var purse: = VBoxContainer.new()
	purse.add_theme_constant_override("separation", 0)
	purse.position = Vector2(STAGE.x - 128, STAGE.y - 58)
	purse.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(purse)
	var c_row: = HBoxContainer.new()
	c_row.add_theme_constant_override("separation", 4)
	purse.add_child(c_row)

	c_row.visible = GameData.POT_TRANSFER_PERFECT > 0 or GameData.POT_TRANSFER_COST.any( func(c): return int(c.crumbs) > 0)
	c_row.add_child(UiKit.icon_rect(menus._item_icon("star_crumb"), 22))
	_crumbs_l = _outlined("", 13, Color(1.0, 0.92, 0.7))
	c_row.add_child(_crumbs_l)
	var z_row: = HBoxContainer.new()
	z_row.add_theme_constant_override("separation", 4)
	purse.add_child(z_row)
	z_row.add_child(UiKit.icon_rect(menus._item_icon("gold_coin"), 22))
	_zeny_l = _outlined("", 13, Color(1.0, 0.86, 0.45))
	z_row.add_child(_zeny_l)
	_banner = menus._ro_text("", 24, GOLD, true)
	_banner.add_theme_constant_override("outline_size", 8)
	_banner.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.2))
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.size = Vector2(STAGE.x, 40)
	_banner.position = Vector2(0, SRC.y - 112)
	_banner.pivot_offset = Vector2(STAGE.x * 0.5, 20)
	_banner.modulate.a = 0.0
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_banner)
	_flash = ColorRect.new()
	_flash.color = Color(1, 1, 1, 0)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_flash)




func _make_socket(at: Vector2, caption: String) -> Dictionary:
	var halo: = UiKit.glow(Color(0.7, 0.6, 1.0, 0.7), 160)
	halo.position = at - Vector2(80, 80)
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(halo)
	var pulse: = halo.create_tween().set_loops()
	pulse.tween_property(halo, "modulate:a", 0.55, 1.3).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(halo, "modulate:a", 1.0, 1.3).set_trans(Tween.TRANS_SINE)
	var ring: = TextureRect.new()
	ring.texture = StarSmith._star_ring(132)
	ring.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ring.size = Vector2(112, 112)
	ring.position = at - Vector2(56, 56)
	ring.pivot_offset = Vector2(56, 56)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(ring)
	var socket: = PanelContainer.new()
	socket.custom_minimum_size = Vector2(PIECE_SIZE + 14, PIECE_SIZE + 14)
	socket.position = at - socket.custom_minimum_size * 0.5
	socket.pivot_offset = socket.custom_minimum_size * 0.5
	socket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(socket)
	var piece: = TextureRect.new()
	piece.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	piece.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	piece.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	piece.custom_minimum_size = Vector2(PIECE_SIZE, PIECE_SIZE)
	piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
	socket.add_child(piece)
	var cap: = _outlined(caption.to_upper(), 10, Color(0.82, 0.78, 1.0))
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.size = Vector2(170, 16)
	cap.position = Vector2(at.x - 85, at.y - 76)
	_stage.add_child(cap)
	var tier: = _outlined("", 11, Color.WHITE)
	tier.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tier.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tier.size = Vector2(170, 30)
	tier.position = Vector2(at.x - 85, at.y + 58)
	_stage.add_child(tier)
	return {"socket": socket, "piece": piece, "halo": halo, "ring": ring, "tier": tier, "cap": cap, "at": at}


func _outlined(text: String, fs: int, col: Color) -> Label:
	var l: = menus._ro_text(text, fs, col, true)
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.15))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l



static func _arc(a: Vector2, b: Vector2, f: float) -> Vector2:
	var top: = (a + b) * 0.5 + Vector2(0, -118)
	return a.lerp(top, f).lerp(top.lerp(b, f), f)



var _frames: = {}
func _hd(f: int) -> Texture2D:
	if _frames.has(f):
		return _frames[f]
	var img: = _spr.compose_image(0, f)
	if img == null:
		return null
	img.convert(Image.FORMAT_RGBA8)
	img = StarSmith._scale2x(StarSmith._scale2x(img))
	img.generate_mipmaps()
	var tex: = ImageTexture.create_from_image(img)
	_frames[f] = tex
	return tex


func _shooting_star() -> void :
	var s: = ColorRect.new()
	s.size = Vector2(26, 2)
	s.color = Color(1, 1, 1, 0.9)
	s.rotation = deg_to_rad(28)
	s.position = Vector2(randf_range(20, STAGE.x - 80), randf_range(60, 110))
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(s)
	var t: = s.create_tween().set_parallel()
	t.tween_property(s, "position", s.position + Vector2(90, 48), 0.6)
	t.tween_property(s, "modulate:a", 0.0, 0.6)
	t.chain().tween_callback(s.queue_free)


func _say(text: String) -> void :
	if _bubble != null:
		_bubble.text = text


func _greeting() -> String:
	if not Save.storage().any( func(s): return Potential.has(s)):
		return tr("«Ninguna de tus piezas tiene Potencial estelar. Despiértalo en mi forja y vuelve.»")
	return tr("«Puedo pasar las estrellas de una pieza a otra del mismo tipo. La primera se queda sin nada, y no es barato.»")




func _src() -> Dictionary:
	return Save.storage_item(_src_uid) if _src_uid != "" else {}


func _dst() -> Dictionary:
	return Save.storage_item(_dst_uid) if _dst_uid != "" else {}


func _refresh() -> void :
	if _done and (_src().is_empty() or _dst().is_empty()):
		_done = false
		_src_uid = ""
		_dst_uid = ""
	var src: = _src()
	if not _done and not Potential.has(src):
		_src_uid = ""
		_pick = "src"
	if not _done and _dst_uid != "" and not Potential.can_receive(_src(), _dst()):
		_dst_uid = ""
	_fill_left()
	_fill_right()
	_show_socket("src", _src())
	_show_socket("dst", _dst())
	_crumbs_l.text = "x%d" % Save.material("star_crumb")
	_zeny_l.text = RoBasicWindow._thousands(Save.zeny())




func _keep(s: Dictionary) -> bool:
	if Equipment.is_soul(s):
		return false
	if _pick == "src":
		return Potential.has(s)
	return Potential.can_receive(_src(), s)


func _fill_left() -> void :
	for c in _left.get_children():
		_left.remove_child(c)
		c.queue_free()
	_first_cell = null

	var steps: = HBoxContainer.new()
	steps.add_theme_constant_override("separation", 4)
	_left.add_child(steps)
	for st in [["src", tr("1. Da su potencial")], ["dst", tr("2. Lo recibe")]]:
		var on: bool = _pick == st[0]
		var b: = UiKit.button(str(st[1]), on)
		b.custom_minimum_size = Vector2(128, 28)
		b.add_theme_font_size_override("font_size", 11)
		b.disabled = st[0] == "dst" and (_src_uid == "" or _done)
		var key: String = st[0]
		b.pressed.connect( func():
			if _busy or _pick == key:
				return
			_pick = key
			_ask = false
			world.menus.ui_click()
			_refresh())
		steps.add_child(b)
	var hint: = tr("Elige la pieza que da su potencial") if _pick == "src" else tr("Elige una pieza del mismo tipo que lo recibe")
	_left.add_child(menus._ro_text(hint, 11, Color(0.12, 0.25, 0.75), true))
	_left.add_child(menus._store_tabs( func(): _refresh(), func(s): return _keep(s)))
	var grid: = GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 3)
	_left.add_child(menus._store_scroll(grid, 6, 5))
	var shown: = menus._store_shown( func(s): return _keep(s))
	if shown.is_empty():
		var none: = menus._ro_text(tr("Ninguna pieza con Potencial estelar.") if _pick == "src" else tr("Ninguna otra pieza de ese tipo en tu almacén."), 11, Color(0.45, 0.47, 0.55))
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.custom_minimum_size.x = 250
		_left.add_child(none)
	for s_it in shown:
		var uid: = str(s_it.uid)
		var cell: = Button.new()
		cell.custom_minimum_size = Vector2(40, 40)
		cell.focus_mode = Control.FOCUS_ALL
		var sel: = not _done and uid == (_src_uid if _pick == "src" else _dst_uid)
		var other: = not _done and uid == (_dst_uid if _pick == "src" else _src_uid)
		var t: = Potential.tier(s_it)
		var col: = Potential.tier_color(t) if t > 0 else Equipment.item_color(s_it)
		var box: = menus._cell_box(col, sel or t > 0, 3 if sel else (2 if t > 0 else 1))
		for sn in ["normal", "hover", "pressed"]:
			cell.add_theme_stylebox_override(sn, box)
		var fb: = menus._cell_box(Color(1.0, 0.75, 0.2), true, 3)
		cell.add_theme_stylebox_override("focus", fb)
		var center: = CenterContainer.new()
		center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(center)
		center.add_child(UiKit.icon_rect(menus._item_icon(Equipment.item_def(s_it).icon), 30))
		if other:
			cell.modulate = Color(1, 1, 1, 0.45)
		if t > 0:
			var star: = menus._ro_text("★", 10, col, true)
			star.add_theme_constant_override("outline_size", 3)
			star.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.2))
			star.mouse_filter = Control.MOUSE_FILTER_IGNORE
			star.position = Vector2(26, 0)
			cell.add_child(star)
		menus._owner_star(cell, uid)
		menus._set_hover(cell, menus._item_hover(s_it, menus._owner_feet(uid)))
		cell.pressed.connect( func(): _pick_item(uid))
		grid.add_child(cell)
		if _first_cell == null or sel:
			_first_cell = cell
	for i in maxi(0, 12 - shown.size()):
		var empty: = Panel.new()
		empty.custom_minimum_size = Vector2(40, 40)
		empty.add_theme_stylebox_override("panel", menus._cell_box(Color(0.84, 0.86, 0.92), false, 1))
		empty.modulate.a = 0.7
		grid.add_child(empty)


func _pick_item(uid: String) -> void :
	if _busy:
		return
	world.menus.ui_click()
	_ask = false
	if _done:
		_done = false
		_dst_uid = ""
	if _pick == "src":
		if uid == _dst_uid:
			_dst_uid = ""
		_src_uid = uid
		if _dst_uid != "" and not Potential.can_receive(_src(), _dst()):
			_dst_uid = ""

		_pick = "dst"
		_say(tr("«Bien. Ahora la pieza que recibe las estrellas: tiene que ser del mismo tipo.»"))
	else:
		_dst_uid = uid
		var d: = _dst()
		_say(tr("«Cuidado: esa pieza ya tiene su propio potencial. Lo perderá.»") if Potential.has(d)
			else tr("«Una pieza sin estrellas... Las recibirá todas.»"))
	_refresh()
	if _go_b != null and _dst_uid != "" and not _go_b.disabled:
		_go_b.grab_focus.call_deferred()



func _show_socket(key: String, it: Dictionary) -> void :
	var s: Dictionary = _sock[key]
	var piece: TextureRect = s.piece
	piece.texture = menus._item_icon(Equipment.item_def(it).icon) if not it.is_empty() else null
	var t: = Potential.tier(it)
	var col: = Potential.tier_color(t) if t > 0 else Color(0.7, 0.72, 0.85)
	_style_socket(s.socket, col, t > 0)
	(s.halo as CanvasItem).self_modulate = col if t > 0 else Color(0.7, 0.6, 1.0)
	var tier: Label = s.tier
	if it.is_empty():
		tier.text = tr("Elige una pieza") if key == "src" or _src_uid != "" else ""
		tier.add_theme_color_override("font_color", Color(0.75, 0.75, 0.9))
	else:
		tier.text = Potential.tier_name(t).to_upper() if t > 0 else tr("Sin potencial")
		tier.add_theme_color_override("font_color", col.lightened(0.2) if t > 0 else Color(0.8, 0.82, 0.95))


func _style_socket(socket: PanelContainer, col: Color, lit: bool) -> void :
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.1, 0.25, 0.92)
	sb.border_color = col
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(40)
	sb.set_content_margin_all(7)
	sb.shadow_color = Color(col, 0.6)
	sb.shadow_size = 10 if lit else 4
	sb.anti_aliasing = true
	socket.add_theme_stylebox_override("panel", sb)




func _fill_right() -> void :
	for c in _right.get_children():
		_right.remove_child(c)
		c.queue_free()
	_go_b = null
	var src: = _src()
	var dst: = _dst()
	if _done:
		_fill_result(src, dst)
		return
	_right.add_child(_head(tr("Da su potencial"), src))
	if Potential.has(src):
		for l in Potential.lines(src):
			_right.add_child(_line_row(l, false))
	else:
		_right.add_child(_muted(tr("Elige en tu almacén la pieza con Potencial estelar que lo da.")))
	var arrow: = menus._ro_text("▼", 14, INK.lightened(0.3), true)
	arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_right.add_child(arrow)
	_right.add_child(_head(tr("Lo recibe"), dst))
	if dst.is_empty():
		_right.add_child(_muted(tr("Elige una pieza del mismo tipo: un arma para un arma, un accesorio para un accesorio...")))
	elif Potential.has(dst):
		var warn: = menus._ro_text(tr("Pierde su potencial actual:"), 11, RED, true)
		_right.add_child(warn)
		for l in Potential.lines(dst):
			_right.add_child(_line_row(l, true))
	else:
		_right.add_child(_muted(tr("Sin potencial: recibe las tres líneas.")))
	var gap: = Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_right.add_child(gap)

	var cost: = Potential.transfer_cost(src)
	var crumbs: = int(cost.get("crumbs", 0))
	var zeny: = int(cost.get("zeny", 0))
	var have_c: = Save.material("star_crumb")
	var have_z: = Save.zeny()
	var price: = HBoxContainer.new()
	price.add_theme_constant_override("separation", 4)
	price.visible = not cost.is_empty()
	_right.add_child(price)
	price.add_child(menus._ro_text(tr("Precio:"), 11, Color(0.28, 0.3, 0.4), true))

	if crumbs > 0:
		price.add_child(UiKit.icon_rect(menus._item_icon("star_crumb"), 20))
		var cl: = menus._ro_text(tr("%d de %d") % [crumbs, have_c], 12, INK if have_c >= crumbs else RED, true)
		cl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		price.add_child(cl)
	price.add_child(UiKit.icon_rect(menus._item_icon("gold_coin"), 20))
	var zl: = menus._ro_text(_short_z(zeny), 12, INK if have_z >= zeny else RED, true)
	zl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	zl.tooltip_text = tr("%s z de %s z") % [RoBasicWindow._thousands(zeny), RoBasicWindow._thousands(have_z)]
	zl.mouse_filter = Control.MOUSE_FILTER_PASS
	price.add_child(zl)
	if not src.is_empty():
		var perfect: = Potential.lines(src).filter( func(l): return Potential.is_perfect(l)).size()
		var why: = tr("Por su rango %s") % Potential.tier_name(Potential.tier(src))
		if perfect > 0 and GameData.POT_TRANSFER_PERFECT > 0:
			why += tr(", +%d Star Crumbs por cada línea perfecta") % GameData.POT_TRANSFER_PERFECT
		var wl: = menus._ro_text(why, 10, Color(0.4, 0.42, 0.52))
		wl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		wl.custom_minimum_size.x = 290
		_right.add_child(wl)
	var can_go: = Potential.can_receive(src, dst)
	var afford: = have_c >= crumbs and have_z >= zeny
	_go_b = UiKit.button(tr("¿Seguro? Pulsa otra vez") if _ask else tr("Trasvasar"), true)
	_go_b.custom_minimum_size = Vector2(0, 40)
	_go_b.disabled = _busy or not can_go or not afford
	if _ask:
		_go_b.add_theme_color_override("font_color", RED)
	if can_go and not afford:
		_go_b.tooltip_text = tr("No te alcanza: faltan Star Crumbs o zeny.") if have_c < crumbs else tr("Zeny insuficiente: necesitas %s z.") % RoBasicWindow._thousands(zeny)
	_go_b.pressed.connect( func():
		if _busy or not Potential.can_receive(_src(), _dst()):
			return
		if not _ask:
			_ask = true
			world.menus.ui_click()
			_say(tr("«Las líneas de %s pasarán a %s, y %s se quedará sin potencial. ¿Lo hago?»") % [
				Equipment.item_name(_src()), Equipment.item_name(_dst()), Equipment.item_name(_src())])
			_fill_right()
			if _go_b != null:
				_go_b.grab_focus.call_deferred()
			return
		_ask = false
		_transfer())
	_right.add_child(_go_b)




func _fill_result(src: Dictionary, dst: Dictionary) -> void :
	_right.add_child(_head(tr("Lo recibió"), dst))
	for l in Potential.lines(dst):
		_right.add_child(_line_row(l, false))
	var arrow: = menus._ro_text("▲", 14, INK.lightened(0.3), true)
	arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_right.add_child(arrow)
	_right.add_child(_head(tr("Lo dio"), src))
	_right.add_child(_muted(tr("Se quedó sin potencial: Altair puede despertarle uno nuevo en su forja.")))
	var gap: = Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_right.add_child(gap)
	_go_b = UiKit.button(tr("Otro trasvase"), true)
	_go_b.custom_minimum_size = Vector2(0, 40)
	_go_b.pressed.connect( func():
		if _busy:
			return
		world.menus.ui_click()
		_done = false
		_src_uid = ""
		_dst_uid = ""
		_pick = "src"
		_refresh()
		_say(_greeting())
		if _first_cell != null:
			_first_cell.grab_focus.call_deferred())
	_right.add_child(_go_b)
	_go_b.grab_focus.call_deferred()



static func _short_z(z: int) -> String:
	if z >= 1000000:
		var m: = z / 1000000.0
		return ("%dM" % roundi(m)) if is_equal_approx(m, roundf(m)) else ("%.1fM" % m)
	return RoBasicWindow._thousands(z)


func _head(title: String, it: Dictionary) -> Control:
	var box: = VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	row.add_child(menus._ro_text(title, 11, Color(0.12, 0.25, 0.75), true))
	var t: = Potential.tier(it)
	if t > 0:
		row.add_child(_pill(Potential.tier_name(t).to_upper(), Potential.tier_color(t)))
	if not it.is_empty():
		var nm: = menus._ro_text(Equipment.item_name(it), 13, Equipment.item_color(it), true)
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nm.custom_minimum_size.x = 290
		box.add_child(nm)
	return box


func _muted(text: String) -> Label:
	var l: = menus._ro_text(text, 11, Color(0.4, 0.42, 0.52))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 290
	return l


func _pill(text: String, col: Color) -> PanelContainer:
	var p: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	p.add_theme_stylebox_override("panel", sb)
	var l: = menus._ro_text(text, 10, Color.WHITE, true)
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_outline_color", col.darkened(0.45))
	p.add_child(l)
	return p




func _line_row(l: Dictionary, lost: bool) -> PanelContainer:
	var lt: = int(l.get("t", 1))
	var perfect: = Potential.is_perfect(l)
	var col: = Potential.tier_color(lt)
	var row: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.97, 0.94, 0.94) if lost else (Color(1.0, 0.95, 0.78) if perfect else Color(col, 0.1))
	sb.border_color = Color(RED, 0.5) if lost else Color(col, 0.85)
	sb.set_border_width_all(1)
	sb.border_width_left = 4
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 8
	sb.content_margin_right = 6
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	row.add_theme_stylebox_override("panel", sb)
	row.custom_minimum_size = Vector2(290, 26)
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	row.add_child(h)
	var txt: = menus._ro_text(("✕ " if lost else "") + Potential.line_text(l), 11, Color(0.6, 0.32, 0.3) if lost else col.darkened(0.4), not lost)
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(txt)
	var tag: = Potential.tier_name(lt)
	if lt >= GameData.POTENTIAL_TIERS.size():
		tag = ("★ " + tr("Perfecta")) if perfect else tr("Semi perfecta")
	var tl: = menus._ro_text(tag, 9, Color(0.6, 0.5, 0.5) if lost else (GOLD.darkened(0.25) if perfect else col.darkened(0.2)), perfect and not lost)
	tl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(tl)
	return row




func _transfer() -> void :
	var src: = _src()
	var dst: = _dst()
	if _busy or not Potential.can_receive(src, dst):
		return
	var cost: = Potential.transfer_cost(src)
	var crumbs: = int(cost.get("crumbs", 0))
	var zeny: = int(cost.get("zeny", 0))
	if Save.material("star_crumb") < crumbs or Save.zeny() < zeny:
		_fill_right()
		return
	var lines: = Potential.lines(src).duplicate(true)
	var lost: = Potential.has(dst)

	if not Save.spend(zeny):
		return
	Save.add_material("star_crumb", - crumbs)
	_paid_crumbs = crumbs > 0
	if not Potential.transfer(src, dst):

		Save.add_material("star_crumb", crumbs)
		Save.data.zeny = Save.zeny() + zeny
		Save.mark_dirty()
		return
	_forget_locks([_src_uid, _dst_uid])
	Save.mark_dirty()
	Save.flush()
	_busy = true
	_skip = false
	_crumbs_l.text = "x%d" % Save.material("star_crumb")
	_zeny_l.text = RoBasicWindow._thousands(Save.zeny())

	for b in find_children("*", "Button", true, false):
		(b as Button).disabled = true
	_say(tr("«Quietas... Las estrellas cambian de pieza.»"))
	await _play(lines, Potential.tier(dst))
	if not is_inside_tree():
		return
	_busy = false
	_done = true
	_pick = "src"
	_refresh()
	_say(tr("«Hecho. Las estrellas ya brillan en su nueva pieza.»") if not lost
		else tr("«Hecho. Las viejas estrellas se apagaron y las nuevas ya brillan.»"))




func _forget_locks(uids: Array) -> void :
	var old = Save.setting("pot_locks", {})
	if not old is Dictionary:
		return
	var all: Dictionary = (old as Dictionary).duplicate(true)
	for u in uids:
		all.erase(str(u))
	Save.set_setting("pot_locks", all)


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




func _play(lines: Array, t: int) -> void :
	var col: = Potential.tier_color(t)
	var s_src: Dictionary = _sock["src"]
	var s_dst: Dictionary = _sock["dst"]

	_style_socket(s_src.socket, col, true)
	(s_src.halo as CanvasItem).self_modulate = col
	_style_socket(s_dst.socket, Color(0.7, 0.72, 0.85), false)

	for i in 3:
		if _skip:
			break
		var icon: = UiKit.icon_rect(menus._item_icon("star_crumb" if i < 2 and _paid_crumbs else "gold_coin"), 24)
		icon.position = Vector2(STAGE.x - 124, STAGE.y - 56 + (0 if i < 2 and _paid_crumbs else 22))
		icon.pivot_offset = Vector2(12, 12)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stage.add_child(icon)
		var fly: = icon.create_tween().set_parallel()
		fly.tween_property(icon, "position", SRC - Vector2(12, 12), 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fly.tween_property(icon, "rotation", TAU, 0.3)
		fly.tween_property(icon, "scale", Vector2(0.5, 0.5), 0.3)
		fly.chain().tween_callback(icon.queue_free)
		_sound("gem_ding", -4.0, 1.0 + 0.12 * i)
		await _wait(0.12)
	await _wait(0.22)
	if not is_inside_tree():
		return
	_sparks(SRC, Color(1, 0.95, 0.7), 8)

	var sock: PanelContainer = s_src.socket
	var base: = sock.position
	for k in 2:
		if _skip:
			break
		_sound("refine_hammer", -4.0, 0.9 + 0.15 * k)
		sock.scale = Vector2(1.1, 0.9)
		create_tween().tween_property(sock, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK)
		_sparks(SRC, col.lightened(0.3), 6 + k * 4)
		for j in 4:
			sock.position = base + Vector2(randf_range(-4, 4), randf_range(-2, 2))
			await _wait(0.03)
		sock.position = base
		await _wait(0.2)
		if not is_inside_tree():
			return
	sock.position = base
	sock.scale = Vector2.ONE

	for i in lines.size():
		var l: Dictionary = lines[i]
		var lt: = int(l.get("t", 1))
		var lc: = GOLD if Potential.is_perfect(l) else Potential.tier_color(lt)
		if not _skip:
			await _star_flight(lc, Potential.is_perfect(l))
			if not is_inside_tree():
				return
		_sound(str(TIER_SOUND[clampi(lt, 1, 3) - 1]), -3.0 if lt == 1 else 0.0)
		_sparks(DST, lc.lightened(0.2), 6 + lt * 3)
		var ds: PanelContainer = s_dst.socket
		ds.scale = Vector2(1.15, 1.15)
		create_tween().tween_property(ds, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)

		var f: = float(i + 1) / maxf(1.0, float(lines.size()))
		_style_socket(s_src.socket, col.lerp(Color(0.7, 0.72, 0.85), f), f < 1.0)
		(s_src.halo as CanvasItem).self_modulate = col.lerp(Color(0.7, 0.6, 1.0), f)
		_style_socket(ds, Color(0.7, 0.72, 0.85).lerp(col, f), true)
		(s_dst.halo as CanvasItem).self_modulate = Color(0.7, 0.6, 1.0).lerp(col, f)

	_show_socket("src", _src())
	_show_socket("dst", _dst())
	_flash.color = Color(col.lightened(0.6), 0.85)
	create_tween().tween_property(_flash, "color:a", 0.0, 0.5)
	_rays.modulate = Color(col, 0.0)
	var rt: = create_tween()
	rt.tween_property(_rays, "modulate:a", 0.85, 0.2)
	rt.tween_property(_rays, "modulate:a", 0.25, 1.2)
	var spin: = _rays.create_tween().set_loops(6)
	spin.tween_property(_rays, "rotation", TAU, 5.0).from(0.0)
	_sparks(DST, col, 22 + t * 6)
	_sparks(DST, GOLD, 12)
	_sound("refine_ok", -2.0)
	_sound("levelup", -4.0)
	_banner.text = "¡%s!" % tr("Trasvasado").to_upper()
	_banner.add_theme_color_override("font_color", col.lightened(0.2))
	_banner.modulate.a = 1.0
	_banner.scale = Vector2(0.3, 0.3)
	var bt: = create_tween()
	bt.tween_property(_banner, "scale", Vector2(1.12, 1.12), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	bt.tween_property(_banner, "scale", Vector2.ONE, 0.15)
	bt.tween_interval(1.3)
	bt.tween_property(_banner, "modulate:a", 0.0, 0.5)
	await _wait(0.9)




func _star_flight(col: Color, perfect: bool) -> void :
	var sz: = 30.0 if perfect else 22.0
	var star: = UiKit.glow(Color(col, 1.0), int(sz * 2.0))
	star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(star)
	var core: = _outlined("★", 20 if perfect else 15, Color(1, 1, 1).lerp(col, 0.35))
	core.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	core.size = Vector2(30, 24)
	_stage.add_child(core)
	_sound("gem_ding", -6.0, 1.3)
	var dur: = 0.5
	var t: = 0.0
	var trail: = 0.0
	while t < dur and not _skip and is_inside_tree():
		await get_tree().process_frame
		if not is_inside_tree():
			return
		var d: = get_process_delta_time()
		t += d
		var f: = clampf(t / dur, 0.0, 1.0)
		var e: = f * f * (3.0 - 2.0 * f)
		var p: = _arc(SRC, DST, e)
		star.position = p - Vector2(sz, sz)
		core.position = p - Vector2(15, 12)
		core.rotation = e * TAU
		trail += d
		if trail >= 0.03:
			trail = 0.0
			_sparks(p, col.lightened(0.3), 1, 18.0)
	star.queue_free()
	core.queue_free()


func _sparks(at: Vector2, color: Color, n: int, reach: = 110.0) -> void :
	for i in n:
		var s: = ColorRect.new()
		s.color = color.lightened(randf_range(0.0, 0.5))
		s.size = Vector2.ONE * randf_range(2.0, 5.0)
		s.rotation = randf() * TAU
		s.position = at
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stage.add_child(s)
		var to: = at + Vector2.from_angle(randf() * TAU) * randf_range(reach * 0.35, reach)
		var tw: = s.create_tween().set_parallel()
		tw.tween_property(s, "position", to, randf_range(0.4, 0.8)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tw.tween_property(s, "modulate:a", 0.0, 0.8).set_delay(0.2)
		tw.chain().tween_callback(s.queue_free)
