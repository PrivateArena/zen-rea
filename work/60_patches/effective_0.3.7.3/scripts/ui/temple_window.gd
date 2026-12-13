extends Control















const Temple = preload("res://scripts/core/temple.gd")
const BG_PATH: = "res://assets/ro/ui/temple_bg.png"
const ILLUST: = "res://assets/ro/ui/skin/illust/npc_aruna.png"
const GOLD: = Color(1.0, 0.83, 0.42)
const GOLD_INK: = Color(0.5, 0.33, 0.04)
const RED: = Color(1.0, 0.42, 0.38)
const SILVER: = Color(0.74, 0.87, 1.0)
const STONE: = Color(0.58, 0.55, 0.64)

const GLASS: = [Color(0.3, 0.52, 1.0), Color(0.92, 0.25, 0.3), Color(0.25, 0.82, 0.45), Color(0.66, 0.38, 1.0), 
	Color(1.0, 0.66, 0.2), Color(1.0, 0.95, 0.75)]
const ROMAN: = ["I", "II", "III", "IV", "V", "VI"]

var menus: Menus
var world: World
var _touch: = false
var _k: = 1.0

var _frame: Control
var _scene: Control
var _panes: Array = []
var _statues: Array = []
var _bubble_l: Label
var _bubble: PanelContainer
var _info: VBoxContainer
var _chips: HBoxContainer
var _plaque_box: VBoxContainer
var _first_focus: Control


var _keep_focus: = ""
var _kept: Button

var _chooser: Control
var _chooser_of: Control

var _moment: = -1
var _said: = ""

var _u: = 1.0



const ARUNA_H: = 0.47
var _glass_bottom: = 0.0
var _built: = false


var cls: = ""


static func open(m) -> void :
	m._clear()
	if m.world != null:
		m.world.hud.clear_announce()
	m._mode = "npc_line"
	m._root.mouse_filter = Control.MOUSE_FILTER_STOP
	var w: Control = load("res://scripts/ui/temple_window.gd").new()
	w.set("menus", m)
	w.set("world", m.world)
	m._root.add_child(w)


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_touch = Menus.touch_ui()
	_k = 1.25 if _touch else 1.0
	if cls == "":
		cls = str(world.town.class_id) if world != null and world.town != null and is_instance_valid(world.town) else RoCharSelect.last_id
	if not GameData.CLASSES.has(cls):
		cls = ""

	var d: = Temple._data()
	if not bool(d.get("met", false)):
		d["met"] = true
		Save.mark_dirty()
		_said = tr("«Soy Aruna. Este templo cayó hace siglos... Si me ayudas a levantarlo, los dioses escucharán tus plegarias.»")
	elif Temple.maxed():
		_said = tr("«El templo está completo. Los dioses te sonríen.»")
	else:
		_said = [tr("«Que los dioses guíen tu camino.»"), tr("«Cada ofrenda acerca el templo al cielo.»")].pick_random()


	Temple.refund_excess()
	var t: = Temple.tier()
	if Temple.complete():
		_moment = t
	_build()
	get_viewport().size_changed.connect(_build)
	tree_exiting.connect( func():
		if get_viewport().size_changed.is_connected(_build):
			get_viewport().size_changed.disconnect(_build))


func _fs(n: float) -> int:
	return roundi(n * _k)


func _lab(text: String, size: float, color: Color, bold: = false, outline: = 0) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_override("font", UiKit.FONT_TITLE if bold else UiKit.FONT_BODY)
	l.add_theme_font_size_override("font_size", _fs(size))
	l.add_theme_color_override("font_color", color)
	if outline > 0:
		l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.08, 0.9))
		l.add_theme_constant_override("outline_size", outline)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _icon(id: String) -> Texture2D:
	var path: = "res://assets/ro/ui/skin/item_icons/%s.png" % id
	return load(path) if ResourceLoader.exists(path) else null




func _build() -> void :
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_panes.clear()
	_statues.clear()
	var view: = get_viewport_rect().size
	var shade: = UiKit.backdrop(0.6)
	add_child(shade)
	var fsize: = view if _touch else Vector2(minf(view.x - 40.0, 1220.0), minf(view.y - 36.0, 690.0))
	_frame = Panel.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.06, 0.12)
	sb.border_color = Color(0.86, 0.68, 0.32)

	sb.set_border_width_all(0)
	sb.set_corner_radius_all(0 if _touch else 4)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 0 if _touch else 14
	_frame.add_theme_stylebox_override("panel", sb)
	_frame.size = fsize
	_frame.position = ((view - fsize) * 0.5).floor()
	_frame.clip_contents = true
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_frame)
	var F: = fsize
	_u = clampf(F.y / 690.0, 0.7, 1.4)
	var m: = 14.0
	var pw: = clampf(F.x * 0.3, 330.0, 420.0) * (1.08 if _touch else 1.0)
	var top: = 60.0 * _k
	var plaque: = Rect2(F.x - pw - m, top, pw, F.y - top - m)
	var scene: = Rect2(m, top - 4.0, plaque.position.x - 2.0 * m, F.y - top + 4.0)

	var aruna_w: = F.y * ARUNA_H * 0.83
	var apse_x: = scene.position.x + aruna_w * 0.84
	var apse: = Rect2(apse_x, scene.position.y, scene.end.x - apse_x, scene.size.y)
	_backdrop(F, apse)
	_title(F, plaque)
	_glass(apse, F)
	_aruna(scene, F)
	_ring(apse, F)
	_bubble_box(scene, F)
	_info_box(apse)
	_plaque(plaque)
	_close_button(F)


	var deco: = FrameDeco.new()
	deco.size = F
	deco.thin = _touch
	_frame.add_child(deco)


	if _first_focus != null and is_instance_valid(_first_focus) and not _touch:
		_first_focus.grab_focus.call_deferred()
	if _moment >= 0:
		var t: = _moment
		_moment = -1
		_tier_moment.call_deferred(t)
	_built = true




func _backdrop(F: Vector2, scene: Rect2) -> void :

	var sky: = Gradient.new()
	sky.offsets = PackedFloat32Array([0.0, 0.5, 0.85, 1.0])
	sky.colors = PackedColorArray([Color(0.05, 0.05, 0.16), Color(0.2, 0.12, 0.32), Color(0.62, 0.32, 0.36), Color(0.85, 0.55, 0.38)])
	var st: = GradientTexture2D.new()
	st.gradient = sky
	st.fill_from = Vector2(0, 0)
	st.fill_to = Vector2(0, 1)
	var dusk: = TextureRect.new()
	dusk.texture = st
	dusk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dusk.size = Vector2(F.x, F.y * 0.62)
	dusk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(dusk)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 7
	for i in 40:
		var star: = ColorRect.new()
		var sz: = rng.randf_range(1.0, 2.4)
		star.size = Vector2(sz, sz)
		star.position = Vector2(rng.randf_range(0.0, F.x), rng.randf_range(0.0, F.y * 0.3))
		star.color = Color(1, 1, 1, rng.randf_range(0.35, 0.9))
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_frame.add_child(star)
		var tw: = star.create_tween().set_loops()
		tw.tween_interval(rng.randf_range(0.0, 2.0))
		tw.tween_property(star, "modulate:a", 0.2, rng.randf_range(0.8, 1.6)).set_trans(Tween.TRANS_SINE)
		tw.tween_property(star, "modulate:a", 1.0, rng.randf_range(0.8, 1.6)).set_trans(Tween.TRANS_SINE)
	var tex: Texture2D = load(BG_PATH) if ResourceLoader.exists(BG_PATH) else null
	if tex != null:

		var bg: = TextureRect.new()
		bg.texture = tex
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		var shift: = scene.get_center().x - F.x * 0.5
		bg.size = Vector2(F.x + absf(shift) * 2.0, F.y)
		bg.position = Vector2(minf(0.0, shift * 2.0), 0)
		bg.modulate = Color(0.6, 0.56, 0.72)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_frame.add_child(bg)
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	g.colors = PackedColorArray([Color(0.06, 0.04, 0.14, 0.35), Color(0.1, 0.07, 0.16, 0.42), 
		Color(0.03, 0.02, 0.05, 0.94)])
	var gt: = GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	var shade: = TextureRect.new()
	shade.texture = gt
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.size = F
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(shade)

	var floor_glow: = UiKit.glow(Color(1.0, 0.78, 0.45, 0.32), scene.size.x * 0.9)
	floor_glow.size = Vector2(scene.size.x * 0.9, scene.size.x * 0.42)
	floor_glow.position = Vector2(scene.position.x + scene.size.x * 0.05, F.y - scene.size.x * 0.3)
	_frame.add_child(floor_glow)
	_scene = Control.new()
	_scene.position = scene.position
	_scene.size = scene.size
	_scene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_scene)


func _title(F: Vector2, plaque: Rect2) -> void :
	var t: = _lab(tr("Templo de Aruna"), 24, GOLD, true, 6)
	t.position = Vector2(18, 10 * _k)
	_frame.add_child(t)
	var sub: = _lab(tr("Nivel %d de %d") % [Temple.tier(), GameData.TEMPLE_TIERS.size()] if not Temple.maxed() else tr("Templo completo"), 
		13, Color(0.86, 0.84, 0.95), false, 4)
	sub.position = Vector2(20, 40 * _k)
	_frame.add_child(sub)

	_chips = HBoxContainer.new()
	_chips.add_theme_constant_override("separation", 6)
	_chips.position = Vector2(250 * _k, 14 * _k)
	_frame.add_child(_chips)
	_fill_chips()

	if cls != "" and menus != null:
		var who: = _lab(tr("Plegarias de: %s") % menus._class_title(cls), 12, Color(1.0, 0.9, 0.62), true, 4)
		who.position = Vector2(252 * _k, 41 * _k)
		who.tooltip_text = tr("Cada clase tiene sus propias plegarias; también se cambian en el Gestor de builds.")
		who.mouse_filter = Control.MOUSE_FILTER_PASS
		_frame.add_child(who)


func _fill_chips() -> void :
	for c in _chips.get_children():
		c.queue_free()
	for kind in Temple.KINDS:
		var g: = Temple.god_of(kind, cls)
		var who: = tr(str(GameData.ALTARS[g].god)) if g != "" else "—"
		_chips.add_child(_chip(_mark_glyph(kind) + " " + _mark_name(kind) + ": " + who, _mark_color(kind), Temple.is_open(kind)))
	var cons: = _chip(tr("Constancia"), Color(0.6, 0.9, 1.0), Temple.constancy())

	cons.tooltip_text = _constancy_text() + ("" if Temple.constancy() else "\n" + tr("Se abre en el nivel %d del templo.") % GameData.TEMPLE_CONSTANCY)
	cons.mouse_filter = Control.MOUSE_FILTER_PASS
	_chips.add_child(cons)


func _constancy_text() -> String:
	return tr("Bendición de constancia: altares cada %d-%d s, y si en %d no sale tu preferido, el siguiente lo es")\
	%[int(GameData.TEMPLE_ALTAR_EVERY[0]), int(GameData.TEMPLE_ALTAR_EVERY[1]), GameData.TEMPLE_PITY]


func _chip(text: String, col: Color, on: bool) -> PanelContainer:
	var p: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(col.darkened(0.7), 0.85) if on else Color(0.12, 0.12, 0.16, 0.7)
	sb.border_color = col if on else Color(0.4, 0.4, 0.46)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 9
	sb.content_margin_right = 9
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	p.add_theme_stylebox_override("panel", sb)
	p.add_child(_lab(text, 12, col if on else Color(0.55, 0.55, 0.62), true))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p




func _glass(apse: Rect2, F: Vector2) -> void :
	var n: = GameData.TEMPLE_TIERS.size()
	var gh: = F.y * 0.27
	var pwid: = minf(66.0 * _u * _k, apse.size.x / (n + 1.8))
	var gap: = pwid * 0.3
	var total: = n * pwid + (n - 1) * gap
	var x0: = apse.position.x + (apse.size.x - total) * 0.5
	var heights: = [0.74, 0.88, 1.0, 1.0, 0.88, 0.74]
	var t: = Temple.tier()
	_glass_bottom = apse.position.y + 10.0 + gh
	for i in n:
		var h: float = gh * float(heights[i])
		var pane: = Pane.new()
		pane.col = GLASS[i]
		pane.lit = 1.0 if i < t else 0.0
		pane.fill = Temple.progress() if i == t else 0.0
		pane.size = Vector2(pwid, h)
		pane.position = Vector2(x0 + i * (pwid + gap), _glass_bottom - h)
		pane.tooltip_text = "%s  ·  %s" % [tr("Nivel %d") % (i + 1), tr(str(GameData.TEMPLE_TIERS[i].name))]
		pane.mouse_filter = Control.MOUSE_FILTER_PASS

		if i < t:
			_frame.add_child(_shaft(pane.position, pane.size, GLASS[i], 0.14))
		_frame.add_child(pane)
		var num: = _lab(ROMAN[i], 13, GOLD if i < t else Color(0.72, 0.72, 0.8), true, 4)
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num.size = Vector2(pwid, 20)
		num.position = pane.position + Vector2(0, h + 1.0)
		_frame.add_child(num)
		_panes.append(pane)
	_glass_bottom += 20.0 * _k



func _shaft(at: Vector2, sz: Vector2, col: Color, alpha: float) -> Polygon2D:
	var p: = Polygon2D.new()
	var floor_y: = _frame.size.y
	var spread: = sz.x * 1.4
	p.polygon = PackedVector2Array([at + Vector2(sz.x * 0.1, sz.y * 0.4), at + Vector2(sz.x * 0.9, sz.y * 0.4), 
		Vector2(at.x + sz.x * 0.5 + spread, floor_y), Vector2(at.x + sz.x * 0.5 - spread * 0.5, floor_y)])
	p.vertex_colors = PackedColorArray([Color(col.lightened(0.4), alpha), Color(col.lightened(0.4), alpha), Color(col, 0.0), Color(col, 0.0)])
	var mat: = CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	p.material = mat
	return p






func _aruna(scene: Rect2, F: Vector2) -> void :
	var tex: Texture2D = load(ILLUST) if ResourceLoader.exists(ILLUST) else null
	if tex == null:
		return
	var h: = F.y * ARUNA_H
	var w: = h * tex.get_width() / float(tex.get_height())
	var x: = scene.position.x - w * 0.1
	var halo: = UiKit.glow(Color(1.0, 0.86, 0.55, 0.4), h * 1.05)
	halo.size = Vector2(h * 1.05, h * 1.05)
	halo.position = Vector2(x + w * 0.5 - h * 0.52, F.y - h * 0.95)
	_frame.add_child(halo)
	var pulse: = halo.create_tween().set_loops()
	pulse.tween_property(halo, "modulate:a", 0.6, 1.8).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(halo, "modulate:a", 1.0, 1.8).set_trans(Tween.TRANS_SINE)
	var art: = TextureRect.new()
	art.texture = tex
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	art.size = Vector2(w, h)
	art.position = Vector2(x, F.y - h)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(art)



func _bubble_box(scene: Rect2, F: Vector2) -> void :
	_bubble = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.985, 0.95, 0.96)
	sb.border_color = Color(0.86, 0.7, 0.35)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 7
	sb.content_margin_bottom = 8
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 6
	_bubble.add_theme_stylebox_override("panel", sb)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 1)
	_bubble.add_child(col)
	col.add_child(_lab(tr("Aruna"), 12, Color(0.62, 0.42, 0.08), true))
	_bubble_l = _lab(_said, 13, Color(0.16, 0.13, 0.22))
	_bubble_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var w: = F.y * ARUNA_H * 0.83 * 0.86
	_bubble_l.custom_minimum_size.x = w - 24.0
	col.add_child(_bubble_l)
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_bubble)

	_bubble.reset_size()
	var crown: = F.y * (1.0 - ARUNA_H) + 6.0
	_bubble.position = Vector2(scene.position.x + 4.0, maxf(scene.position.y + 4.0, crown - _bubble.get_combined_minimum_size().y))


func _say(text: String) -> void :
	_said = text
	if _bubble_l == null or not is_instance_valid(_bubble_l):
		return
	var bottom: = _bubble.position.y + _bubble.size.y
	_bubble_l.text = text
	_bubble.reset_size()
	_bubble.position.y = maxf(56.0 * _k, bottom - _bubble.get_combined_minimum_size().y)
	_bubble.pivot_offset = Vector2(30, _bubble.size.y)
	_bubble.scale = Vector2(0.94, 0.94)
	_bubble.create_tween().tween_property(_bubble, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)








func _ring(apse: Rect2, F: Vector2) -> void :
	var front: = []
	var back: = []
	for id in GameData.ALTARS:
		var d: Dictionary = GameData.ALTARS[id]
		if d.has("npc") or d.has("karma"):
			continue
		(back if d.has("temple") else front).append(str(id))
	var sw: = 74.0 * _u * (1.1 if _touch else 1.0)
	var sh: = 118.0 * _u * (1.1 if _touch else 1.0)

	if front.size() > 8:
		sw *= 8.5 / front.size()
		sh *= 8.5 / front.size()
	var cx: = apse.get_center().x

	var back_k: = 0.86
	var by: = _glass_bottom + 6.0 + sh * back_k * 0.5
	var bgap: = sw * 1.5
	var spots: = []
	for i in back.size():
		spots.append([back[i], Vector2(cx + (i - (back.size() - 1) * 0.5) * bgap, by), back_k])
	_dais(Vector2(cx, by + sh * back_k * 0.5 - 4.0), bgap * back.size() + sw * 0.3, F)

	var name_h: = 18.0 * _k
	var front_y: = F.y - name_h - 10.0 - sh * 0.5
	var lift: = 58.0 * _u
	var rx: = minf(apse.size.x * 0.5 - sw * 0.5, 390.0 * _u)
	for i in front.size():
		var dx: = - rx + 2.0 * rx * i / float(maxi(1, front.size() - 1))
		var depth: = sqrt(maxf(0.0, 1.0 - pow(dx / rx, 2.0)))
		spots.append([front[i], Vector2(cx + dx, front_y - depth * lift), 1.06 - 0.16 * depth])
	_info_y = by + sh * back_k * 0.5 + name_h + 8.0
	_info_bottom = front_y - lift - sh * 0.45 - 6.0

	spots.sort_custom( func(a, b): return a[1].y < b[1].y)
	var names: Array[Label] = []
	for sp in spots:
		var k: float = sp[2]
		var s: = Statue.new()
		s.win = self
		s.god = sp[0]
		s.size = Vector2(sw, sh) * k
		s.position = (sp[1] as Vector2) - s.size * 0.5
		_frame.add_child(s)
		_statues.append(s)
		var name: = _lab(tr(str(GameData.ALTARS[sp[0]].god)), 12.0 * minf(1.0, k + 0.05), Color(0.95, 0.93, 1.0), true, 5)
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER



		var room: float = (bgap if back.has(sp[0]) else 2.0 * rx / float(maxi(1, front.size() - 1))) - 4.0
		room = maxf(room, s.size.x)
		var font: Font = name.get_theme_font("font")
		var fs: int = name.get_theme_font_size("font_size")
		while fs > _fs(8) and font.get_string_size(name.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
			fs -= 1
		name.add_theme_font_size_override("font_size", fs)

		name.clip_text = true
		name.size = Vector2(room, name_h)
		name.position = Vector2((sp[1] as Vector2).x - room * 0.5, s.position.y + s.size.y - 3.0)
		UiKit.fit_dots(name)
		names.append(name)
		s.name_label = name

	for name in names:
		_frame.add_child(name)

	var firsts: = _statues.filter( func(st): return front.has(st.god))
	firsts.sort_custom( func(a, b): return a.position.x < b.position.x)
	if not firsts.is_empty() and _first_focus == null:
		_first_focus = firsts[0]
	for st in _statues:
		st.refresh()



func _dais(mid: Vector2, w: float, F: Vector2) -> void :
	var step: = Polygon2D.new()
	var h: = 12.0 * _u
	step.polygon = PackedVector2Array([mid + Vector2( - w * 0.5, 0), mid + Vector2(w * 0.5, 0), mid + Vector2(w * 0.5 + h, h), mid + Vector2( - w * 0.5 - h, h)])
	step.color = Color(0.34, 0.31, 0.4, 0.9)
	_frame.add_child(step)
	var lip: = ColorRect.new()
	lip.color = Color(0.62, 0.58, 0.7, 0.9)
	lip.size = Vector2(w, 3)
	lip.position = mid + Vector2( - w * 0.5, -1)
	lip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(lip)



func pray(s) -> void :
	var id: String = s.god
	var d: Dictionary = GameData.ALTARS[id]
	if int(d.get("temple", 0)) > Temple.tier():
		menus.ui_click()
		_say(tr("«%s despertará cuando el templo llegue al nivel %d.»") % [tr(str(d.god)), int(d.temple)])
		s.shake()
		return
	if not Temple.is_open(Temple.PREFER):
		menus.ui_click()
		_say(tr("«Primero levantemos los cimientos: entonces podrás rezar.»"))
		s.shake()
		return
	menus.ui_click()
	_choose(s)



func _mark_glyph(kind: String) -> String:
	return "✖" if kind == Temple.DEFY else "★"


func _mark_color(kind: String) -> Color:
	return GOLD if kind == Temple.PREFER else (SILVER if kind == Temple.FAVOR else RED)


func _mark_name(kind: String) -> String:
	match kind:
		Temple.PREFER:
			return tr("Preferido")
		Temple.FAVOR:
			return tr("Favorecido")
		Temple.DEFY:
			return tr("Rechazado")
		Temple.OFF:
			return tr("Fuera del sorteo")
	return tr("Sin plegaria")



func _mark_amount(kind: String, t: = -1) -> String:
	var w: = Temple.kind_w(kind, t)
	return (tr("+%d%% de altares") if w >= 0.0 else tr("−%d%% de altares")) % roundi(absf(w) * 100.0)





func _choose(s) -> void :
	_close_chooser(false)
	var id: String = s.god
	var d: Dictionary = GameData.ALTARS[id]
	var catcher: = Control.new()
	catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	catcher.gui_input.connect( func(e: InputEvent):
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
			_close_chooser())
	_frame.add_child(catcher)
	_chooser = catcher
	_chooser_of = s
	var box: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.08, 0.16, 0.97)
	sb.border_color = Color(d.color).lightened(0.2)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(10.0 * _k)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 8
	box.add_theme_stylebox_override("panel", sb)
	catcher.add_child(box)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", roundi(6 * _k))
	box.add_child(col)
	var head: = _lab(tr("Plegaria a %s") % tr(str(d.god)), 15, Color(d.color).lightened(0.35), true)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(head)
	var now: = Temple.state(id, cls)
	var focus: Button = null
	var first: Button = null
	for kind in Temple.KINDS + ([Temple.OFF] if Temple.can_off(id) else []) + [""]:
		var text: = ""
		var open: bool = kind == "" or kind == Temple.OFF or Temple.is_open(kind)
		if kind == "":
			text = tr("Sin plegaria")
		elif kind == Temple.OFF:
			text = _mark_name(kind)
		elif not open:

			var at: = 0
			for t in range(Temple.tier() + 1, GameData.TEMPLE_TIERS.size() + 1):
				if Temple.kind_w(kind, t) != 0.0:
					at = t
					break
			text = "%s %s  ·  %s" % [_mark_glyph(kind), _mark_name(kind), tr("nivel %s del templo") % ROMAN[maxi(0, at - 1)]]
		else:
			text = "%s %s  ·  %s" % [_mark_glyph(kind), _mark_name(kind), _mark_amount(kind)]
			var holder: = Temple.god_of(kind, cls)
			if holder != "" and holder != id:
				text += "  " + tr("(ahora: %s)") % tr(str(GameData.ALTARS[holder].god))
		if kind == now and kind != "":
			text = "✓ " + text
		var b: = UiKit.button(text)
		b.custom_minimum_size = Vector2(300.0 * _k, 40.0 * _k)
		b.add_theme_font_size_override("font_size", _fs(14))
		b.disabled = not open
		if kind != "" and kind != Temple.OFF and open:

			var ink: Color = GOLD_INK if kind == Temple.PREFER else (Color(0.16, 0.3, 0.56) if kind == Temple.FAVOR else Color(0.62, 0.12, 0.12))
			for key in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
				b.add_theme_color_override(key, ink)
		b.pressed.connect( func(): _set_prayer(s, kind))
		col.add_child(b)
		if open and first == null:
			first = b
		if kind == now:
			focus = b

	box.reset_size()
	var bs: = box.get_combined_minimum_size()
	var fr: Vector2 = _frame.size
	var at_x: float = s.position.x + s.size.x * 0.5 - bs.x * 0.5
	var at_y: float = s.position.y - bs.y - 6.0
	if at_y < 8.0:
		at_y = s.position.y + s.size.y + 6.0
	box.position = Vector2(clampf(at_x, 8.0, fr.x - bs.x - 8.0), clampf(at_y, 8.0, fr.y - bs.y - 8.0))
	box.scale = Vector2(0.9, 0.9)
	box.pivot_offset = bs * 0.5
	box.create_tween().tween_property(box, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	((focus if focus != null and not focus.disabled else first) as Button).grab_focus.call_deferred()


func _close_chooser(refocus: = true) -> void :
	if _chooser != null and is_instance_valid(_chooser):
		_chooser.queue_free()
	_chooser = null
	if refocus and _chooser_of != null and is_instance_valid(_chooser_of):
		_chooser_of.grab_focus.call_deferred()
	_chooser_of = null



func _input(e: InputEvent) -> void :
	if _chooser != null and is_instance_valid(_chooser) and e.is_action_pressed("ui_cancel"):
		_close_chooser()
		get_viewport().set_input_as_handled()



func _set_prayer(s, kind: String) -> void :
	var id: String = s.god
	var d: Dictionary = GameData.ALTARS[id]
	var before: = Temple.state(id, cls)
	_close_chooser()
	if kind == before:
		return
	if not Temple.set_state(id, kind, cls):
		s.shake()
		return
	match kind:
		Temple.PREFER:
			_sound("blessing", -4.0)
			_say(tr("«%s es tu dios preferido: sus altares saldrán mucho más.»") % tr(str(d.god)))
		Temple.FAVOR:
			_sound("blessing", -8.0)
			_say(tr("«%s escuchará tu plegaria: sus altares saldrán más.»") % tr(str(d.god)))
		Temple.DEFY:
			_sound("ui_click", -2.0)
			_say(tr("«Rechazas a %s... sus altares saldrán mucho menos.»") % tr(str(d.god)))
		Temple.OFF:
			_sound("ui_click", -2.0)
			_say(tr("«%s no vendrá a tus partidas.»") % tr(str(d.god)))
		_:
			_sound("ui_click", -4.0)
			_say(tr("«Tu plegaria a %s queda en silencio.»") % tr(str(d.god)))

	for st in _statues:
		if is_instance_valid(st):
			st.refresh()
	s.pop()
	_fill_chips()
	if _info_panel.visible:
		show_info(id)


func _sound(key: String, db: = 0.0) -> void :
	if world != null:
		world.play_sound(key, 0.05, db)




var _info_y: = 0.0
var _info_bottom: = 0.0
var _info_panel: PanelContainer


func _info_box(apse: Rect2) -> void :
	_info_panel = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.05, 0.1, 0.78)
	sb.border_color = Color(0.62, 0.52, 0.78, 0.8)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 7
	_info_panel.add_theme_stylebox_override("panel", sb)
	_info_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info = VBoxContainer.new()
	_info.add_theme_constant_override("separation", 1)
	_info.custom_minimum_size.x = minf(apse.size.x * 0.7, 400.0 * _k)
	_info_panel.add_child(_info)
	_frame.add_child(_info_panel)
	_info_panel.set_meta("cx", apse.get_center().x)
	show_info("")


func show_info(id: String) -> void :
	if _info == null or not is_instance_valid(_info):
		return


	if _info_bottom - _info_y < 62.0 * _k:
		_info_panel.visible = false
		if id != "":
			var d: Dictionary = GameData.ALTARS[id]
			var line: = """%s
− %s
+ %s""" %[tr(str(d.name)), tr(str(d.bad)), tr(str(d.good))] if str(d.get("bad", "")) != "" else "%s\n+ %s"\
			%[tr(str(d.name)), tr(str(d.good))]
			_say(line)
		return
	for c in _info.get_children():
		_info.remove_child(c)
		c.queue_free()
	var w: float = _info.custom_minimum_size.x
	var add: = func(text: String, size: float, col: Color, bold: = false):
		var l: = _lab(text, size, col, bold)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = w
		_info.add_child(l)
	if id == "":
		add.call(tr("Plegarias"), 13, GOLD, true)
		add.call(tr("Toca una estatua y elige: ★ preferido, ★ favorecido o ✖ rechazado. Un dios cada uno."), 12, Color(0.88, 0.86, 0.95))
		add.call(tr("En grupo, mandan las plegarias del líder."), 12, Color(0.7, 0.85, 1.0))
		_place_info.call_deferred()
		return
	var d: Dictionary = GameData.ALTARS[id]
	add.call(tr(str(d.name)), 14, Color(d.color).lightened(0.3), true)
	if str(d.get("bad", "")) != "":
		add.call("− " + tr(str(d.bad)), 12, Color(1.0, 0.62, 0.58))
	add.call("+ " + tr(str(d.good)), 12, Color(0.6, 1.0, 0.65))
	if int(d.get("temple", 0)) > Temple.tier():
		add.call(tr("Despierta en el nivel %d del templo") % int(d.temple), 12, Color(0.75, 0.75, 0.82), true)
	else:
		var mark: = Temple.state(id, cls)
		if mark == Temple.OFF:
			add.call(_mark_name(mark), 12, Color(0.7, 0.7, 0.76), true)
		elif mark != "":
			add.call("%s %s: %s" % [_mark_glyph(mark), _mark_name(mark), _mark_amount(mark)], 12, _mark_color(mark), true)
	_place_info.call_deferred()



func _place_info() -> void :
	if _info_panel == null or not is_instance_valid(_info_panel):
		return
	_info_panel.reset_size()
	var sz: = _info_panel.get_combined_minimum_size()
	var cy: = (_info_y + _info_bottom) * 0.5
	_info_panel.position = Vector2(float(_info_panel.get_meta("cx")) - sz.x * 0.5, maxf(_info_y, cy - sz.y * 0.5)).floor()




func _plaque(r: Rect2) -> void :
	var p: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.975, 0.96, 0.92, 0.97)
	sb.border_color = Color(0.82, 0.64, 0.3)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 10
	p.add_theme_stylebox_override("panel", sb)
	p.position = r.position
	p.size = r.size
	_frame.add_child(p)
	var scroll: = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	p.add_child(scroll)
	_plaque_box = VBoxContainer.new()
	_plaque_box.add_theme_constant_override("separation", 7)
	_plaque_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_plaque_box)
	_fill_plaque(r.size.x - 30.0)


func _fill_plaque(w: float) -> void :
	var box: = _plaque_box
	for c in box.get_children():
		c.queue_free()
	var t: = Temple.tier()
	if Temple.maxed():
		box.add_child(_lab(tr("El templo está completo"), 17, GOLD_INK, true))
		var l: = _lab(tr("Los seis vitrales brillan. Todo lo que el templo da ya es tuyo:"), 13, Color(0.3, 0.27, 0.36))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = w
		box.add_child(l)
		for line in _blessings():
			var r: = _lab(str(line[0]), 13, line[1], true)
			r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			r.custom_minimum_size.x = w
			box.add_child(r)
		var gods: = HBoxContainer.new()
		gods.add_theme_constant_override("separation", 6)
		for id in ["eir", "skadi", "vidarr"]:
			gods.add_child(UiKit.icon_rect(_icon(str(GameData.ALTARS[id].icon)), 28.0 * _k))
		box.add_child(gods)
		return
	var head: = HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	box.add_child(head)
	var num: = _lab(ROMAN[t], 22, GLASS[t].darkened(0.35), true)
	head.add_child(num)
	var hv: = VBoxContainer.new()
	hv.add_theme_constant_override("separation", 0)
	head.add_child(hv)
	hv.add_child(_lab(tr("Reconstrucción  ·  Nivel %d") % (t + 1), 12, Color(0.45, 0.4, 0.5), true))
	hv.add_child(_lab(tr(str(GameData.TEMPLE_TIERS[t].name)), 17, GOLD_INK, true))
	var all: = _bar(GLASS[t], 10.0 * _k)
	all.value = Temple.progress()
	box.add_child(all)
	var note: = _lab(tr("Dona lo que tengas: cada barra se llena por separado."), 12, Color(0.4, 0.37, 0.46))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = w
	box.add_child(note)
	var first: Control = null
	_kept = null
	for mat in Temple.mats():
		var row: = _mat_row(str(mat), w)
		box.add_child(row)
		if first == null and row.has_meta("focus"):
			first = row.get_meta("focus")
	if first != null and _first_focus == null:
		_first_focus = first

	if _keep_focus != "":
		if _kept != null:
			_first_focus = _kept
		elif first != null and not (first is BaseButton and (first as BaseButton).disabled):
			_first_focus = first
	_keep_focus = ""
	_kept = null
	box.add_child(_lab(tr("Al completar este nivel:"), 13, GOLD_INK, true))
	for u in GameData.TEMPLE_UNLOCKS[t]:
		box.add_child(_unlock_row(str(u), t + 1, w))



func _blessings() -> Array:
	var out: = []
	for kind in Temple.KINDS:
		if Temple.is_open(kind):
			out.append(["%s %s: %s" % [_mark_glyph(kind), _mark_name(kind), _mark_amount(kind)], 
				GOLD_INK if kind == Temple.PREFER else (Color(0.2, 0.32, 0.55) if kind == Temple.FAVOR else Color(0.6, 0.15, 0.15))])
	if Temple.constancy():
		out.append([tr("Bendición de constancia: altares cada %d-%d s, y si en %d no sale tu preferido, el siguiente lo es") % [int(GameData.TEMPLE_ALTAR_EVERY[0]), int(GameData.TEMPLE_ALTAR_EVERY[1]), GameData.TEMPLE_PITY], Color(0.1, 0.38, 0.55)])
	var woke: = Temple.gods().filter( func(id): return GameData.ALTARS[id].has("temple")).map( func(id): return tr(str(GameData.ALTARS[id].god)))
	if not woke.is_empty():
		out.append([tr("Altares despiertos: %s") % ", ".join(woke), Color(0.2, 0.42, 0.3)])
	return out


func _bar(col: Color, h: float) -> ProgressBar:
	var b: = ProgressBar.new()
	b.min_value = 0.0
	b.max_value = 1.0
	b.show_percentage = false
	b.custom_minimum_size = Vector2(0, h)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL


	var bg: = StyleBoxFlat.new()
	bg.bg_color = Color(0.82, 0.8, 0.78)
	bg.set_corner_radius_all(int(h * 0.3))
	b.add_theme_stylebox_override("background", bg)
	var fg: = StyleBoxFlat.new()
	fg.bg_color = col
	fg.set_corner_radius_all(int(h * 0.3))
	b.add_theme_stylebox_override("fill", fg)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


func _mat_name(mat: String) -> String:
	match mat:
		"zeny":
			return tr("Zeny")
		"unique":
			return tr("Únicas repetidas")
	return tr(str(GameData.MATERIALS.get(mat, {}).get("name", mat)))


func _mat_icon(mat: String) -> Texture2D:
	match mat:
		"zeny":
			return _icon("sign_shop")
		"unique":

			var spare: Array = Temple.spare_uniques()
			if not spare.is_empty():
				var t: = _icon(str(GameData.ITEMS.get(str(spare[0].id), {}).get("icon", spare[0].id)))
				if t != null:
					return t
			return _icon("dark_rune")
	return _icon(str(GameData.MATERIALS.get(mat, {}).get("icon", mat)))



func _mat_row(mat: String, w: float) -> Control:
	var row: = VBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	var need: = Temple.need(mat)
	var got: = Temple.paid(mat)
	var have: = Temple.have(mat)
	var full: = got >= need
	var top: = HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	row.add_child(top)
	top.add_child(UiKit.icon_rect(_mat_icon(mat), 26.0 * _k))
	var tv: = VBoxContainer.new()
	tv.add_theme_constant_override("separation", 0)
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(tv)
	var nl: = _lab(_mat_name(mat), 13, Color(0.2, 0.17, 0.26), true)
	tv.add_child(nl)
	var amounts: = _lab(("✓ " if full else "") + "%s / %s" % [RoAssets.short_number(got), RoAssets.short_number(need)], 12, 
		Color(0.15, 0.55, 0.25) if full else Color(0.35, 0.32, 0.42))
	tv.add_child(amounts)
	var bar: = _bar(Color(0.35, 0.78, 0.42) if full else Color(0.92, 0.7, 0.25), 8.0 * _k)
	bar.value = clampf(float(got) / maxf(1.0, float(need)), 0.0, 1.0)
	row.add_child(bar)
	if full:
		return row
	var btns: = HBoxContainer.new()
	btns.add_theme_constant_override("separation", 6)
	row.add_child(btns)
	var hl: = _lab(tr("Tienes %s") % RoAssets.short_number(have), 12, Color(0.4, 0.37, 0.46))
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hl.size_flags_vertical = Control.SIZE_SHRINK_CENTER



	hl.custom_minimum_size.x = 40.0 * _k
	UiKit.fit_dots(hl)
	btns.add_child(hl)
	var left: = need - got
	if mat == "unique":
		var spare: Array = Temple.spare_uniques()
		var b: = _btn(tr("Donar una"), have > 0)
		if have > 0:
			UiKit.fit_dots(hl, tr("Se va: %s") % Equipment.item_name(spare[0]))
			b.pressed.connect( func():
				if not UiKit.confirm_twice(b, tr("Donar una")):
					return
				_give(mat, 1, mat + ":one"))
		btns.add_child(b)
		row.set_meta("focus", b)
		_keep(b, mat + ":one")
		return row



	var some: = maxi(1, mini(ceili(need / 10.0), ceili(have / 10.0)))
	var b10: = _btn("+10%", have > 0)
	b10.tooltip_text = tr("Dona %s") % RoAssets.short_number(mini(mini(some, left), have))
	b10.pressed.connect( func(): _give(mat, some, mat + ":some"))
	btns.add_child(b10)
	var ball: = _btn(tr("Todo"), have > 0)
	ball.tooltip_text = tr("Dona %s") % RoAssets.short_number(mini(left, have))


	ball.pressed.connect( func():
		if not UiKit.confirm_twice(ball, tr("Todo")):
			return
		_give(mat, left, mat + ":all"))
	btns.add_child(ball)
	row.set_meta("focus", ball)
	_keep(b10, mat + ":some")
	_keep(ball, mat + ":all")
	return row




func _keep(b: Button, key: String) -> void :
	if key == _keep_focus and not b.disabled:
		_kept = b


func _btn(text: String, on: bool) -> Button:
	var b: Button = menus._ro_button(text, func(): pass, on)
	b.custom_minimum_size = Vector2(78, 34) * _k if _touch else Vector2(70, 26)
	b.add_theme_font_size_override("font_size", _fs(12))
	return b


func _unlock_row(u: String, tier_n: int, w: float) -> Control:
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var icon: Texture2D = null
	var text: = ""
	var col: = Color(0.25, 0.22, 0.3)
	if u.begins_with("altar:"):
		var d: Dictionary = GameData.ALTARS[u.substr(6)]
		icon = _icon(str(d.icon))
		text = tr("Despierta el %s") % tr(str(d.name))
		col = Color(d.color).darkened(0.45)
	else:
		match u:
			"prefer":
				text = "★ " + tr("Plegaria de dios preferido: %s") % _mark_amount(Temple.PREFER, tier_n)
				col = GOLD_INK
			"favor":
				text = "★ " + tr("Plegaria de dios favorecido: %s") % _mark_amount(Temple.FAVOR, tier_n)
				col = Color(0.2, 0.32, 0.55)
			"defy":
				text = "✖ " + tr("Plegaria de dios rechazado: %s") % _mark_amount(Temple.DEFY, tier_n)
				col = Color(0.6, 0.15, 0.15)
			"prefer_up":
				text = "★ " + tr("El preferido pasa a %s") % _mark_amount(Temple.PREFER, tier_n)
				col = GOLD_INK
			"defy_up":
				text = "✖ " + tr("El rechazado pasa a %s") % _mark_amount(Temple.DEFY, tier_n)
				col = Color(0.6, 0.15, 0.15)
			"constancy":
				text = _constancy_text()
				col = Color(0.1, 0.38, 0.55)
			"favor_up":
				text = "★ " + tr("El favorecido pasa a %s") % _mark_amount(Temple.FAVOR, tier_n)
				col = Color(0.2, 0.32, 0.55)
			"off":
				text = tr("Los dioses del templo pueden quedar fuera del sorteo")
				col = Color(0.32, 0.3, 0.38)
	if icon != null:
		h.add_child(UiKit.icon_rect(icon, 22.0 * _k))
	var l: = _lab(text, 12, col, true)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = w - (28.0 * _k if icon != null else 0.0)
	h.add_child(l)
	return h




func _give(mat: String, amount: int, key: = "") -> void :
	var n: = Temple.donate(mat, amount)
	if n <= 0:
		menus.ui_click()
		_say(tr("«No tienes de eso ahora... vuelve cuando lo tengas.»"))
		return
	_sound("ui_click", -4.0)
	_sound("coin2" if mat == "zeny" else "drop_blue", -6.0)
	var t: = Temple.tier()
	if Temple.complete():
		_moment = t
		_say(tr("«¡El templo crece! Mira la luz en los vitrales...»"))
	else:
		_say([tr("«¡Gracias! Los dioses lo ven todo.»"), tr("«Cada piedra cuenta. Gracias.»")].pick_random())
	_first_focus = null

	_keep_focus = key
	_build()






func _tier_moment(t: int) -> void :
	if t < 0 or t >= _panes.size():
		return
	var pane: Pane = _panes[t]
	pane.lit = 0.0
	var tw: = pane.create_tween()
	tw.tween_property(pane, "lit", 1.0, 1.4).set_trans(Tween.TRANS_SINE)
	var beam: = _shaft(pane.position, pane.size, GLASS[t], 0.0)
	_frame.add_child(beam)
	_frame.move_child(beam, pane.get_index())
	var bt: = beam.create_tween()
	bt.tween_method( func(a: float):
		beam.vertex_colors = PackedColorArray([Color(GLASS[t].lightened(0.5), a), Color(GLASS[t].lightened(0.5), a), Color(GLASS[t], 0.0), Color(GLASS[t], 0.0)]), 
		0.0, 0.7, 0.9)
	bt.tween_method( func(a: float):
		beam.vertex_colors = PackedColorArray([Color(GLASS[t].lightened(0.5), a), Color(GLASS[t].lightened(0.5), a), Color(GLASS[t], 0.0), Color(GLASS[t], 0.0)]), 
		0.7, 0.0, 2.2)
	bt.tween_callback(beam.queue_free)
	var rays: = UiKit.rays(Color(GLASS[t].lightened(0.5), 0.9), pane.size.y * 2.6)
	rays.position = pane.position + pane.size * 0.5 - rays.size * 0.5
	_frame.add_child(rays)
	_frame.move_child(rays, pane.get_index())
	var rt: = rays.create_tween().set_parallel()
	rt.tween_property(rays, "rotation", 0.8, 3.0)
	rt.tween_property(rays, "modulate:a", 0.0, 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	rt.chain().tween_callback(rays.queue_free)
	var motes: = CPUParticles2D.new()
	motes.position = pane.position + Vector2(pane.size.x * 0.5, pane.size.y * 0.7)
	motes.amount = 70
	motes.lifetime = 2.6
	motes.one_shot = true
	motes.explosiveness = 0.25
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(pane.size.x * 0.4, 6)
	motes.direction = Vector2(0.25, 1)
	motes.spread = 25.0
	motes.gravity = Vector2(0, 30)
	motes.initial_velocity_min = 40.0
	motes.initial_velocity_max = 120.0
	motes.scale_amount_min = 1.5
	motes.scale_amount_max = 3.5
	var ramp: = Gradient.new()
	ramp.colors = PackedColorArray([Color(1, 0.95, 0.7, 1), Color(GLASS[t].lightened(0.4), 0.9), Color(1, 0.9, 0.6, 0)])
	ramp.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	motes.color_ramp = ramp
	_frame.add_child(motes)
	motes.emitting = true
	get_tree().create_timer(3.2, true, false, true).timeout.connect( func():
		if is_instance_valid(motes):
			motes.queue_free())
	var flash: = ColorRect.new()
	flash.color = Color(1.0, 0.93, 0.7, 0.0)
	flash.size = _frame.size
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fm: = CanvasItemMaterial.new()
	fm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	flash.material = fm
	_frame.add_child(flash)
	var ft: = flash.create_tween()
	ft.tween_property(flash, "color:a", 0.4, 0.25)
	ft.tween_property(flash, "color:a", 0.0, 1.2)
	ft.tween_callback(flash.queue_free)
	_sound("magnificat", -3.0)
	get_tree().create_timer(0.35, true, false, true).timeout.connect( func(): _sound("job_levelup", -4.0))

	var ban: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.07, 0.16, 0.92)
	sb.border_color = GLASS[t].lightened(0.3)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(14)
	sb.shadow_color = Color(GLASS[t], 0.5)
	sb.shadow_size = 18
	ban.add_theme_stylebox_override("panel", sb)
	ban.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bv: = VBoxContainer.new()
	bv.add_theme_constant_override("separation", 4)
	bv.alignment = BoxContainer.ALIGNMENT_CENTER
	ban.add_child(bv)
	var hl: = _lab(tr("¡Nivel %d del templo!") % (t + 1), 22, GOLD, true, 6)
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(hl)
	var nl: = _lab(tr(str(GameData.TEMPLE_TIERS[t].name)), 15, GLASS[t].lightened(0.45), true, 4)
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(nl)
	for u in GameData.TEMPLE_UNLOCKS[t]:
		var r: = _unlock_row(str(u), t + 1, 330.0 * _k)
		for c in r.get_children():
			if c is Label:
				(c as Label).add_theme_color_override("font_color", Color(0.95, 0.92, 1.0))
		bv.add_child(r)
	_frame.add_child(ban)
	ban.reset_size()
	await get_tree().process_frame
	if not is_instance_valid(ban):
		return
	ban.reset_size()
	ban.position = (Vector2(_scene.position.x + _scene.size.x * 0.5, (_info_y + _info_bottom) * 0.5) - ban.size * 0.5).floor()
	ban.pivot_offset = ban.size * 0.5
	ban.scale = Vector2(0.6, 0.6)
	ban.modulate.a = 0.0
	var bt2: = ban.create_tween()
	bt2.tween_property(ban, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	bt2.parallel().tween_property(ban, "modulate:a", 1.0, 0.25)
	bt2.tween_interval(3.0)
	bt2.tween_property(ban, "modulate:a", 0.0, 0.6)
	bt2.tween_callback(ban.queue_free)


func _close_button(F: Vector2) -> void :
	var b: Button = menus._ro_button(tr("Cerrar"), func():
		menus.ui_click()
		menus._back_to_hub())
	b.custom_minimum_size = Vector2(110, 40) if _touch else Vector2(90, 28)
	b.add_theme_font_size_override("font_size", _fs(12))
	_frame.add_child(b)
	b.reset_size()
	b.position = Vector2(F.x - b.size.x - 16.0, 14.0)


	var g: Button = menus._ro_button(tr("Guía"), func():
		menus.ui_click()
		_guide())
	g.custom_minimum_size = b.custom_minimum_size
	g.add_theme_font_size_override("font_size", _fs(12))
	_frame.add_child(g)
	g.reset_size()
	g.position = Vector2(b.position.x - g.size.x - 8.0, 14.0)




func _guide() -> void :
	var w: Dictionary = menus._float_window(tr("Templo de Aruna  ·  Guía"))
	var body: VBoxContainer = w.body
	body.add_theme_constant_override("separation", 6)
	var width: = 560.0
	var how: = _lab(tr("Las plegarias: elige un dios en su estatua. Tus altares de dios Preferido y Favorecido salen más seguido; los del Rechazado, menos. Ningún dios desaparece del todo. Cada clase tiene sus propias plegarias."), 12, Color(0.25, 0.22, 0.3))
	how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	how.custom_minimum_size.x = width
	body.add_child(how)
	var cons: = _lab(_constancy_text() + ".", 12, Color(0.1, 0.38, 0.55), true)
	cons.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cons.custom_minimum_size.x = width
	body.add_child(cons)
	var scroll: = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(width + 16.0, 300.0)
	body.add_child(scroll)
	var list: = VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	var now: = Temple.tier()
	for i in GameData.TEMPLE_TIERS.size():
		var done: = i < now
		var head: = _lab("%s  ·  %s  ·  %s" % [ROMAN[i], tr(str(GameData.TEMPLE_TIERS[i].name)), 
			tr("hecho") if done else (tr("en obras") if i == now else tr("por construir"))], 13, 
			GOLD_INK if done else (Color(0.2, 0.3, 0.6) if i == now else Color(0.45, 0.45, 0.5)), true)
		list.add_child(head)
		for u in GameData.TEMPLE_UNLOCKS[i]:
			var row: = _unlock_row(str(u), i + 1, width - 20.0)
			if not done:
				row.modulate = Color(1, 1, 1, 0.75)
			list.add_child(row)
	var foot: = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	body.add_child(foot)
	var close_b: Button = menus._ro_button(tr("Cerrar"), w.shut)
	foot.add_child(close_b)
	menus._float_show(w, close_b)







class Pane extends Control:
	var col: = Color.WHITE
	var lit: = 0.0:
		set(v):
			lit = v
			queue_redraw()
	var fill: = 0.0
	var _t: = 0.0

	func _process(delta: float) -> void :
		_t += delta
		if lit > 0.0 or fill > 0.0:
			queue_redraw()

	func _draw() -> void :
		var w: = size.x
		var h: = size.y
		var r: = w * 0.5
		var arch: = PackedVector2Array()
		arch.append(Vector2(0, h))
		for i in 17:
			var a: = PI + PI * i / 16.0
			arch.append(Vector2(r + cos(a) * r, r + sin(a) * r))
		arch.append(Vector2(w, h))

		var rim: = PackedVector2Array()
		for p in arch:
			rim.append(Vector2(r, h * 0.5) + (p - Vector2(r, h * 0.5)) * Vector2(1.16, 1.06))
		draw_colored_polygon(rim, Color(0.42, 0.39, 0.46))
		draw_polyline(rim + PackedVector2Array([rim[0]]), Color(0.18, 0.16, 0.2), 2.0, true)
		if lit > 0.0:
			draw_colored_polygon(rim, Color(col.lightened(0.3), 0.25 * lit))
		draw_colored_polygon(arch, Color(0.05, 0.04, 0.08))

		var rows: = 6
		var cols: = 3
		var cw: = w / cols
		var rh: = (h - r) / rows
		for y in rows:
			for x in cols:
				var k: = float((x * 7 + y * 3) % 5) / 4.0
				var c: = col.lerp(col.lightened(0.45), k) if (x + y) % 2 == 0 else col.darkened(0.15 + 0.25 * k)
				var row_lit: = lit
				if fill > 0.0 and lit < 1.0:
					row_lit = maxf(lit, 0.85 if (rows - y) / float(rows) <= fill + 0.001 else 0.0)
				var shine: = 0.92 + 0.08 * sin(_t * 1.6 + x * 1.3 + y * 0.7)
				draw_rect(Rect2(x * cw, r + y * rh, cw, rh), _glass(c, row_lit, shine))

		var petals: = 8
		for i in petals:
			var a0: = PI + PI * i / petals
			var a1: = PI + PI * (i + 1) / petals
			var tri: = PackedVector2Array([Vector2(r, r)])
			for j in 5:
				var a: = lerpf(a0, a1, j / 4.0)
				tri.append(Vector2(r + cos(a) * (r - 1.0), r + sin(a) * (r - 1.0)))
			var c: = col.lightened(0.5) if i % 2 == 0 else col.darkened(0.1)
			var rose_lit: = lit if fill <= 0.0 or lit >= 1.0 else (0.85 if fill >= 0.999 else lit)
			draw_colored_polygon(tri, _glass(c, rose_lit, 0.94 + 0.06 * sin(_t * 2.0 + i)))
		draw_circle(Vector2(r, r), r * 0.2, _glass(Color(1.0, 0.92, 0.6), maxf(lit, 0.2), 1.0))

		var lead: = Color(0.08, 0.06, 0.1)
		for x in range(1, cols):
			draw_line(Vector2(x * cw, r), Vector2(x * cw, h), lead, 2.0)
		for y in range(0, rows):
			draw_line(Vector2(0, r + y * rh), Vector2(w, r + y * rh), lead, 2.0)
		for i in petals + 1:
			var a: = PI + PI * i / petals
			draw_line(Vector2(r, r), Vector2(r + cos(a) * r, r + sin(a) * r), lead, 1.5)
		draw_arc(Vector2(r, r), r * 0.2, 0, TAU, 20, lead, 1.5)
		draw_polyline(arch + PackedVector2Array([arch[0]]), lead, 2.5, true)

	func _glass(c: Color, l: float, shine: float) -> Color:
		var dark: = Color(c.darkened(0.78), 1.0).lerp(Color(0.12, 0.12, 0.16), 0.5)
		return dark.lerp(Color(c.lightened(0.1) * shine, 1.0), clampf(l, 0.0, 1.0))





class Statue extends Button:
	var win
	var god: = ""
	var name_label: Label
	var _state: = ""
	var _locked: = false
	var _t: = 0.0
	var _tex: Texture2D
	static var _radial: GradientTexture2D

	func _ready() -> void :
		flat = true
		focus_mode = Control.FOCUS_ALL
		for s in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
			add_theme_stylebox_override(s, StyleBoxEmpty.new())
		var d: Dictionary = GameData.ALTARS[god]
		var path: = "res://assets/ro/ui/skin/item_icons/%s.png" % str(d.icon)
		_tex = load(path) if ResourceLoader.exists(path) else null
		pressed.connect( func(): win.pray(self))
		mouse_entered.connect( func(): win.show_info(god))
		focus_entered.connect( func(): win.show_info(god))
		mouse_exited.connect( func(): queue_redraw())
		focus_exited.connect( func(): queue_redraw())
		if _radial == null:
			var g: = Gradient.new()
			g.set_color(0, Color(1, 1, 1, 1))
			g.set_color(1, Color(1, 1, 1, 0))
			_radial = GradientTexture2D.new()
			_radial.gradient = g
			_radial.fill = GradientTexture2D.FILL_RADIAL
			_radial.fill_from = Vector2(0.5, 0.5)
			_radial.fill_to = Vector2(0.5, 0.0)

	func refresh() -> void :
		_locked = int(GameData.ALTARS[god].get("temple", 0)) > Temple.tier()
		_state = "" if _locked else Temple.state(god, str(win.cls))
		if name_label != null:
			name_label.add_theme_color_override("font_color", GOLD if _state == Temple.PREFER else (SILVER if _state == Temple.FAVOR
				else (RED if _state == Temple.DEFY else (Color(0.6, 0.6, 0.66) if _locked or _state == Temple.OFF else Color(0.95, 0.93, 1.0)))))
		queue_redraw()

	func pop() -> void :
		pivot_offset = size * 0.5
		scale = Vector2(1.18, 1.18)
		create_tween().tween_property(self, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func shake() -> void :
		var x: = position.x
		var tw: = create_tween()
		for i in 4:
			tw.tween_property(self, "position:x", x + (5.0 if i % 2 == 0 else -5.0), 0.04)
		tw.tween_property(self, "position:x", x, 0.04)

	func _process(delta: float) -> void :
		_t += delta

		if not _locked:
			queue_redraw()


	static func _oval(c: Vector2, rx: float, ry: float, from: = 0.0, to: = TAU, n: = 28) -> PackedVector2Array:
		var out: = PackedVector2Array()
		for i in n + 1:
			var a: = lerpf(from, to, float(i) / n)
			out.append(c + Vector2(cos(a) * rx, sin(a) * ry))
		return out



	func _drum(cx: float, top: float, bot: float, rx: float, ry: float, stone: Color, rim: = Color(0, 0, 0, 0)) -> void :
		var n: = 24
		var pts: = PackedVector2Array()
		var cols: = PackedColorArray()
		for i in n + 1:
			var a: = PI * float(i) / n
			pts.append(Vector2(cx + cos(a) * rx, top + sin(a) * ry))
		for i in n + 1:
			var a: = PI * float(n - i) / n
			pts.append(Vector2(cx + cos(a) * rx, bot + sin(a) * ry))
		for q in pts:
			var lx: = clampf((q.x - cx) / rx, -1.0, 1.0)
			cols.append(stone.lightened(maxf(0.0, - lx) * 0.22).darkened(0.12 + maxf(0.0, lx) * 0.38))
		draw_polygon(pts, cols)
		draw_polyline(_oval(Vector2(cx, bot), rx, ry, 0.0, PI, 20), Color(0.08, 0.07, 0.1, 0.9), 1.2, true)
		var topc: = _oval(Vector2(cx, top), rx, ry)
		draw_colored_polygon(topc, stone.lightened(0.12))
		draw_polyline(_oval(Vector2(cx, top), rx, ry, PI, TAU, 20), stone.lightened(0.4), 1.2, true)
		draw_polyline(topc, Color(0.08, 0.07, 0.1, 0.85), 1.0, true)
		if rim.a > 0.0:
			draw_polyline(_oval(Vector2(cx, top), rx * 0.98, ry * 0.92, 0.15, PI - 0.15, 20), rim, 1.6, true)

	func _draw() -> void :
		var w: = size.x
		var h: = size.y
		var d: Dictionary = GameData.ALTARS[god]
		var gc: Color = d.color
		var hot: = is_hovered() or has_focus()
		var cx: = w * 0.5

		var off: = _state == Temple.OFF
		var stone: = STONE.darkened(0.35) if _locked or off else (STONE.lerp(Color(0.72, 0.62, 0.45), 0.25) if _state == Temple.PREFER else STONE)
		var lit: = Color(0, 0, 0, 0) if _locked else (GOLD if _state == Temple.PREFER else (SILVER if _state == Temple.FAVOR
			else (Color(0.9, 0.2, 0.2) if _state == Temple.DEFY else (Color(0.5, 0.5, 0.56) if off else gc))))

		var foot: = h * 0.95
		var step1: = h * 0.9
		var step2: = h * 0.855
		var shaft_top: = h * 0.565
		var cap_top: = h * 0.52
		var ry: = h * 0.028
		var mr: = w * 0.29
		var bob: = 0.0 if _locked else sin(_t * 1.7 + float(absi(god.hash()) % 7)) * 2.2 - (2.0 if hot else 0.0)
		var mc: = Vector2(cx, cap_top - mr - 7.0 + bob)

		draw_colored_polygon(_oval(Vector2(cx, foot + 1.0), w * 0.5, ry * 1.5), Color(0, 0, 0, 0.42))

		if _state == Temple.PREFER:
			var sway: = 0.12 + 0.05 * sin(_t * 2.2)
			draw_colored_polygon(PackedVector2Array([Vector2(cx - w * 0.18, - h * 0.1), Vector2(cx + w * 0.18, - h * 0.1), Vector2(cx + w * 0.42, foot), Vector2(cx - w * 0.42, foot)]), 
				Color(1.0, 0.86, 0.5, sway))

		if _state == Temple.FAVOR:
			var ar: = w * (0.8 + 0.04 * sin(_t * 2.0))
			draw_texture_rect(_radial, Rect2(mc - Vector2(ar, ar), Vector2(ar, ar) * 2.0), false, Color(SILVER, 0.55))
			for i in 4:
				var a: = _t * 0.4 + TAU * i / 4.0
				draw_line(mc + Vector2(cos(a), sin(a)) * mr * 1.25, mc + Vector2(cos(a), sin(a)) * mr * 1.6, Color(SILVER, 0.6), 2.0, true)
		elif _state == Temple.PREFER:
			var ar: = w * (0.95 + 0.06 * sin(_t * 3.0))
			draw_texture_rect(_radial, Rect2(mc - Vector2(ar, ar), Vector2(ar, ar) * 2.0), false, Color(1.0, 0.8, 0.3, 0.7))
			for i in 8:
				var a: = _t * 0.6 + TAU * i / 8.0
				draw_line(mc + Vector2(cos(a), sin(a)) * mr * 1.25, mc + Vector2(cos(a), sin(a)) * mr * (1.75 + 0.15 * sin(_t * 4.0 + i)), 
					Color(1.0, 0.88, 0.45, 0.65), 2.0, true)
		elif _state == Temple.DEFY:
			var ar: = w * 0.8
			draw_texture_rect(_radial, Rect2(mc - Vector2(ar, ar), Vector2(ar, ar) * 2.0), false, Color(0.75, 0.08, 0.1, 0.45 + 0.1 * sin(_t * 2.0)))
		elif not _locked and not off:
			var ar: = w * 0.7
			draw_texture_rect(_radial, Rect2(mc - Vector2(ar, ar), Vector2(ar, ar) * 2.0), false, Color(gc, 0.2 if not hot else 0.4))

		_drum(cx, step1, foot, w * 0.47, ry * 1.15, stone.darkened(0.08))
		_drum(cx, step2, step1, w * 0.39, ry, stone)
		_drum(cx, shaft_top, step2, w * 0.24, ry * 0.7, stone.lightened(0.04))
		for f in [-0.75, -0.4, 0.0, 0.4, 0.75]:
			var fx: float = cx + f * w * 0.24
			var dy: float = sqrt(1.0 - f * f) * ry * 0.7
			draw_line(Vector2(fx, shaft_top + dy + 3.0), Vector2(fx, step2 + dy - 1.0), Color(0, 0, 0, 0.22 + 0.12 * maxf(0.0, f)), 1.4)
			draw_line(Vector2(fx - 1.5, shaft_top + dy + 3.0), Vector2(fx - 1.5, step2 + dy - 1.0), Color(1, 1, 1, 0.08 * (1.0 - maxf(0.0, f))), 1.0)

		_drum(cx, step2 - 4.0, step2, w * 0.28, ry * 0.75, stone.lightened(0.1))
		_drum(cx, shaft_top + 1.0, shaft_top + 5.0, w * 0.28, ry * 0.75, stone.lightened(0.14))
		_drum(cx, cap_top, shaft_top, w * 0.36, ry, stone.lightened(0.08), Color(lit, 0.85) if lit.a > 0.0 else Color(0, 0, 0, 0))

		var gem: = Vector2(cx, (shaft_top + step2) * 0.5 + ry * 0.6)
		var gs: = w * 0.075
		if _locked:
			draw_polyline(PackedVector2Array([gem + Vector2( - gs * 0.4, - gs * 1.6), gem + Vector2(gs * 0.3, - gs * 0.3), gem + Vector2( - gs * 0.3, gs * 0.5), gem + Vector2(gs * 0.2, gs * 1.8)]), 
				Color(0.05, 0.04, 0.07, 0.9), 1.3, true)
		else:
			var glow: = 0.35 + 0.15 * sin(_t * 2.4 + float(absi(god.hash()) % 5)) + (0.2 if hot else 0.0)
			draw_texture_rect(_radial, Rect2(gem - Vector2(gs, gs) * 2.6, Vector2(gs, gs) * 5.2), false, Color(lit, glow))
			var dia: = PackedVector2Array([gem + Vector2(0, - gs * 1.3), gem + Vector2(gs, 0), gem + Vector2(0, gs * 1.3), gem + Vector2( - gs, 0)])
			draw_colored_polygon(dia, lit.darkened(0.15))
			draw_colored_polygon(PackedVector2Array([gem + Vector2(0, - gs * 1.3), gem + Vector2(gs, 0), gem]), lit.lightened(0.35))
			var edge: = dia.duplicate()
			edge.append(dia[0])
			draw_polyline(edge, Color(0.08, 0.06, 0.1), 1.0, true)

			var pool: = w * 0.3
			draw_texture_rect(_radial, Rect2(Vector2(cx - pool, cap_top - ry * 1.6), Vector2(pool * 2.0, ry * 3.2)), false, Color(lit, 0.45 + (0.25 if hot else 0.0)))

		var rim: = Color(0.35, 0.35, 0.4) if _locked else (GOLD if _state == Temple.PREFER else (SILVER if _state == Temple.FAVOR
			else (Color(0.65, 0.2, 0.2) if _state == Temple.DEFY else (Color(0.4, 0.4, 0.45) if off else gc))))
		draw_circle(mc + Vector2(0, 2), mr + 4.0, Color(0, 0, 0, 0.35))
		draw_circle(mc, mr + 3.5, Color(0.1, 0.08, 0.12))
		draw_circle(mc, mr + 2.0, rim.darkened(0.25))
		draw_arc(mc, mr + 1.2, PI * 1.05, PI * 1.85, 16, rim.lightened(0.45), 1.6, true)
		for i in 12:
			var a: = TAU * i / 12.0 + (0.0 if _locked else _t * 0.15)
			draw_line(mc + Vector2(cos(a), sin(a)) * (mr - 0.5), mc + Vector2(cos(a), sin(a)) * (mr + 2.0), Color(0.08, 0.06, 0.1, 0.8), 1.0)
		draw_circle(mc, mr - 1.0, Color(0.12, 0.1, 0.18) if not _locked else Color(0.07, 0.07, 0.09))
		if not _locked:
			draw_texture_rect(_radial, Rect2(mc - Vector2(mr, mr), Vector2(mr, mr) * 2.0), false, Color(gc, 0.22))
		if _tex != null:
			var isz: = mr * 1.45


			var tint: = Color(0.42, 0.42, 0.48, 0.75) if _locked or off else (Color(0.62, 0.42, 0.42) if _state == Temple.DEFY else Color.WHITE)
			draw_texture_rect(_tex, Rect2(mc - Vector2(isz, isz) * 0.5, Vector2(isz, isz)), false, tint)
		if _locked:

			var f: = UiKit.FONT_TITLE
			var tier_t: = "%s" % ROMAN[int(d.temple) - 1]
			var bc: = mc + Vector2(mr * 0.8, mr * 0.75)
			draw_circle(bc, 9.5, Color(0.08, 0.07, 0.1))
			draw_circle(bc, 8.0, Color(0.42, 0.4, 0.48))
			draw_string(f, bc + Vector2(-10, 4.5), tier_t, HORIZONTAL_ALIGNMENT_CENTER, 20, 11, Color(0.96, 0.95, 1.0))

		if _state in Temple.KINDS:
			var bc: = mc + Vector2(mr * 0.85, - mr * 0.85)
			draw_circle(bc, 9.0, Color(0.1, 0.08, 0.12))

			if _state == Temple.PREFER:
				draw_circle(bc, 11.0, Color(0.1, 0.08, 0.12))
				draw_arc(bc, 10.0, 0, TAU, 24, GOLD.lightened(0.3), 1.5, true)
			draw_circle(bc, 7.5, GOLD if _state == Temple.PREFER else (SILVER if _state == Temple.FAVOR else Color(0.85, 0.25, 0.25)))
			var glyph: = "✖" if _state == Temple.DEFY else "★"
			draw_string(UiKit.FONT_TITLE, bc + Vector2(-7, 4.5), glyph, HORIZONTAL_ALIGNMENT_CENTER, 14, 11, Color(0.15, 0.08, 0.02))
		if hot:
			draw_arc(mc, mr + 6.0, 0, TAU, 40, Color(1, 1, 1, 0.85), 2.0, true)




class FrameDeco extends Control:
	var thin: = false

	func _ready() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void :
		var r: = Rect2(Vector2.ZERO, size)
		var gold: = Color(0.86, 0.68, 0.32)
		var dark: = Color(0.22, 0.15, 0.06)
		var w: = 3.0 if thin else 5.0

		draw_rect(r.grow( - w * 0.5), dark, false, w + 2.0)
		draw_rect(r.grow( - w * 0.5 - 1.0), gold, false, w)
		draw_rect(r.grow( - w - 1.5), Color(1.0, 0.9, 0.62, 0.8), false, 1.0)

		var gap: = 5.0 if thin else 8.0
		draw_rect(r.grow( - w - gap), Color(gold, 0.55), false, 1.0)

		var c: = 7.0 if thin else 11.0
		for p in [Vector2(w + gap, w + gap), Vector2(size.x - w - gap, w + gap), Vector2(w + gap, size.y - w - gap), Vector2(size.x - w - gap, size.y - w - gap)]:
			var dia: = PackedVector2Array([p + Vector2(0, - c), p + Vector2(c, 0), p + Vector2(0, c), p + Vector2( - c, 0)])
			draw_colored_polygon(dia, dark)
			var inner: = PackedVector2Array([p + Vector2(0, - c + 2.5), p + Vector2(c - 2.5, 0), p + Vector2(0, c - 2.5), p + Vector2( - c + 2.5, 0)])
			draw_colored_polygon(inner, gold)
			draw_circle(p, 2.0, Color(1.0, 0.93, 0.7))
