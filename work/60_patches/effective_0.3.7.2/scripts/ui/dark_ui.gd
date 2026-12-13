extends Node



















static var active: = false
static var _old_ink: = OS.get_cmdline_user_args().has("--thin-font")

static var _gen: = 0


const BODY: = Color(0.102, 0.114, 0.157)
const BODY_HI: = Color(0.29, 0.31, 0.38)

const RIM_HI: = Color(0.44, 0.48, 0.6)
const RIM_LO: = Color(0.25, 0.28, 0.38)

const BUTTON_COLORS: = ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", 
	"font_focus_color", "font_disabled_color"]
const BUTTON_STYLES: = ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]
const EDIT_COLORS: = ["font_color", "font_placeholder_color", "font_uneditable_color", "caret_color", 
	"font_selected_color", "font_readonly_color"]
const EDIT_STYLES: = ["normal", "focus", "read_only"]
const TAB_COLORS: = ["font_selected_color", "font_unselected_color", "font_hovered_color", "font_disabled_color"]
const TAB_STYLES: = ["panel", "tab_selected", "tab_unselected", "tab_hovered", "tab_disabled", "tabbar_background"]
const BAR_STYLES: = ["scroll", "grabber", "grabber_highlight", "grabber_pressed", "scroll_focus"]
const SLIDER_STYLES: = ["slider", "grabber_area", "grabber_area_highlight"]
const LIST_COLORS: = ["font_color", "font_selected_color", "font_hovered_color"]
const LIST_STYLES: = ["panel", "selected", "selected_focus", "hovered", "cursor", "cursor_unfocused"]

var _queue: Array = []
var _flushing: = false

var _busy: = false


func _ready() -> void :
	_inst = self
	active = bool(Save.setting("dark_ui", false))


	if not _dirty.is_empty():
		_sync_dirty.call_deferred()
	get_tree().node_added.connect(_on_node_added)

	if active:
		_walk(get_tree().root, true)



func set_on(on: bool) -> void :
	if on == active:
		return
	active = on
	if on:
		_gen += 1
	_walk(get_tree().root, on)


func _on_node_added(node: Node) -> void :
	if active and node is Control:
		_enqueue(node)


func _enqueue(c: Control) -> void :
	if not active or _busy or _syncing or c.has_meta("dk_q"):
		return
	c.set_meta("dk_q", true)
	_queue.append(c)
	if not _flushing:
		_flushing = true
		_flush.call_deferred()


func _flush() -> void :

	var i: = 0
	while i < _queue.size():
		var c: Variant = _queue[i]
		i += 1
		if is_instance_valid(c) and c.is_inside_tree():
			(c as Control).remove_meta("dk_q")
			if active:
				darken(c)
	_queue.clear()
	_flushing = false


func _walk(node: Node, on: bool) -> void :
	if node is Control:
		if on:
			darken(node)
		else:
			_revert(node)

		node.queue_redraw()
	for child in node.get_children():
		_walk(child, on)




static func _lum(c: Color) -> float:
	return (maxf(c.r, maxf(c.g, c.b)) + minf(c.r, minf(c.g, c.b))) * 0.5


static func _chroma(c: Color) -> float:
	return maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b))



static func is_light(c: Color) -> bool:
	var l: = _lum(c)
	return l >= 0.6 and (_chroma(c) < 0.36 or l > 0.86)



static func surf(c: Color) -> Color:
	if not active or not is_light(c):
		return c
	var l: = _lum(c)
	var t: = clampf((l - 0.6) / 0.4, 0.0, 1.0)
	var base: = BODY_HI.lerp(BODY, t)
	var k: = 0.55


	var a: = lerpf(c.a, 1.0, 0.75) if c.a >= 0.75 else c.a
	return Color(clampf(base.r + (c.r - l) * k, 0.0, 1.0), clampf(base.g + (c.g - l) * k, 0.0, 1.0), 
		clampf(base.b + (c.b - l) * k, 0.0, 1.0), a)



static func box(sb: StyleBox) -> StyleBox:
	return _dark_box(sb) if active else sb



static func rim(c: Color) -> Color:
	if not active:
		return c
	var l: = _lum(c)
	if l >= 0.55 and _chroma(c) < 0.4:
		var t: = clampf((l - 0.55) / 0.45, 0.0, 1.0)
		var base: = RIM_HI.lerp(RIM_LO, t)
		return Color(clampf(base.r + (c.r - l) * 0.75, 0.0, 1.0), clampf(base.g + (c.g - l) * 0.75, 0.0, 1.0), 
			clampf(base.b + (c.b - l) * 0.75, 0.0, 1.0), c.a)
	if l < 0.6 and _chroma(c) >= 0.25:
		return lift(c, 0.6)
	return c



static func ink(c: Color) -> Color:
	if not active:
		return c
	var l: = _lum(c)
	var ch: = _chroma(c)



	if l < 0.56 and ch < 0.3:
		var nl: = 0.95 - l * 0.55 if _old_ink else 0.98 - l * 0.35
		return Color(clampf(nl + (c.r - l), 0.0, 1.0), clampf(nl + (c.g - l), 0.0, 1.0), 
			clampf(nl + (c.b - l), 0.0, 1.0), c.a)
	if l < 0.64 and ch >= 0.3:
		return lift(c, 0.74 if _old_ink else 0.8)
	return c



static func lift(c: Color, to: float) -> Color:
	var d: = to - _lum(c)
	if d <= 0.0:
		return c
	return Color(clampf(c.r + d, 0.0, 1.0), clampf(c.g + d, 0.0, 1.0), clampf(c.b + d, 0.0, 1.0), c.a)





static func _lists(c: Control) -> Array:
	if c is Label:
		return [["font_color"], ["normal"], ["normal"]]
	if c is RichTextLabel:
		return [["default_color"], ["normal"], ["normal"]]
	if c is PanelContainer or c is Panel:
		return [[], ["panel"], ["panel"]]
	if c is BaseButton:
		return [BUTTON_COLORS, BUTTON_STYLES, ["normal"]]
	if c is LineEdit or c is TextEdit:
		return [EDIT_COLORS, EDIT_STYLES, ["normal"]]
	if c is ProgressBar:
		return [["font_color"], ["background", "fill"], []]
	if c is TabContainer or c is TabBar:
		return [TAB_COLORS, TAB_STYLES, ["panel"]]
	if c is ScrollBar:
		return [[], BAR_STYLES, []]
	if c is Slider:
		return [[], SLIDER_STYLES, []]
	if c is Separator:
		return [[], ["separator"], []]
	if c is ItemList or c is Tree:
		return [LIST_COLORS, LIST_STYLES, ["panel"]]
	if c is ScrollContainer:
		return [[], ["panel"], ["panel"]]
	return [[], [], []]



static func _remember(c: Control, key: String, old: Variant, now: Variant) -> void :








	var m: Dictionary = c.get_meta("dk0", {})
	if m.has(key) and old == m[key][1]:
		m[key][1] = now
	else:
		m[key] = [old, now]
	c.set_meta("dk0", m)


func darken(c: Control) -> void :
	if c.has_meta("no_dark"):
		return

	if c.get_canvas_layer_node() == null:
		return
	_busy = true
	if not c.has_meta("dk_hook"):
		c.set_meta("dk_hook", true)
		c.theme_changed.connect(_enqueue.bind(c))
	var lists: = _lists(c)
	for name in lists[1]:
		if not c.has_theme_stylebox_override(name):
			continue
		var sb: = c.get_theme_stylebox(name)
		var dark: = _dark_box(sb)
		if dark != sb:
			_remember(c, "s:" + name, sb, dark)
			c.add_theme_stylebox_override(name, dark)
		if name in lists[2] and _paints(dark):
			c.set_meta("dk_lit", bool(dark.get_meta("dk_lit_box", false)))
	if c is ColorRect:
		_rect(c)

	if c is CheckBox and _on_light(c):
		for nm in ["unchecked", "unchecked_disabled", "radio_unchecked", "radio_unchecked_disabled"]:
			if not c.has_theme_icon_override(nm):
				_remember(c, "i:" + nm, null, _box_tex(nm.begins_with("radio")))
				c.add_theme_icon_override(nm, _box_tex(nm.begins_with("radio")))
	if not lists[0].is_empty() and _on_light(c):
		for name in lists[0]:
			if not c.has_theme_color_override(name):
				continue
			var col: = c.get_theme_color(name)
			var now: = ink(col)
			if now != col:
				_remember(c, "c:" + name, col, now)
				c.add_theme_color_override(name, now)



				if name == "font_color" and c.has_theme_color_override("font_outline_color"):
					var oc: = c.get_theme_color("font_outline_color")
					if _lum(oc) > 0.6:
						var od: = Color(0.05, 0.06, 0.1, oc.a)
						_remember(c, "c:font_outline_color", oc, od)
						c.add_theme_color_override("font_outline_color", od)
		if c is Label and c.label_settings != null and not c.label_settings.has_meta("dk_dark"):
			var ls: LabelSettings = c.label_settings
			var col2: = ink(ls.font_color)
			if col2 != ls.font_color:
				var dup: LabelSettings = ls.duplicate()
				dup.font_color = col2
				if _lum(ls.outline_color) > 0.6 and ls.outline_size > 0:
					dup.outline_color = Color(0.05, 0.06, 0.1, ls.outline_color.a)
				dup.set_meta("dk_dark", true)
				_remember(c, "ls", ls, dup)
				c.label_settings = dup
	_busy = false



static func _paints(sb: StyleBox) -> bool:
	if sb is StyleBoxTexture:
		return _gradient_of(sb) != null
	return sb is StyleBoxFlat and sb.draw_center and sb.bg_color.a > 0.2




static func _gradient_of(sb: StyleBox) -> Gradient:
	if not (sb is StyleBoxTexture):
		return null
	var t: Texture2D = (sb as StyleBoxTexture).texture
	if t is GradientTexture2D:
		return (t as GradientTexture2D).gradient
	if t is GradientTexture1D:
		return (t as GradientTexture1D).gradient
	return null


const FLAT_PROPS: = ["draw_center", "skew", "border_width_left", "border_width_top", "border_width_right", 
	"border_width_bottom", "border_blend", "corner_radius_top_left", "corner_radius_top_right", 
	"corner_radius_bottom_right", "corner_radius_bottom_left", "corner_detail", "expand_margin_left", 
	"expand_margin_top", "expand_margin_right", "expand_margin_bottom", "shadow_color", "shadow_size", 
	"shadow_offset", "anti_aliasing", "anti_aliasing_size", "content_margin_left", "content_margin_top", 
	"content_margin_right", "content_margin_bottom"]
const LINE_PROPS: = ["grow_begin", "grow_end", "thickness", "vertical", "content_margin_left", 
	"content_margin_top", "content_margin_right", "content_margin_bottom"]






static func _dark_box(sb: StyleBox) -> StyleBox:
	if sb == null or sb.has_meta("dk_dark"):
		return sb
	if sb.has_meta("dk_copy"):

		var old: StyleBox = sb.get_meta("dk_copy")
		if int(old.get_meta("dk_gen", 0)) != _gen:
			old.set_meta("dk_gen", _gen)
			_sync_box(sb, old, true)
		return old
	if _gradient_of(sb) != null:
		return _dark_gradient_box(sb)
	if not (sb is StyleBoxFlat or sb is StyleBoxLine):
		return sb
	var d: StyleBox = sb.duplicate()
	d.set_meta("dk_dark", true)
	d.set_meta("dk_gen", _gen)
	_sync_box(sb, d, false)
	sb.set_meta("dk_copy", d)

	sb.changed.connect(_resync.bind(weakref(sb), d))
	return d




static var _dirty: Array = []
static var _syncing: = false
static var _inst: Node




static func _dark_gradient_box(sb: StyleBox) -> StyleBox:
	var g: = _gradient_of(sb)
	var lit: = false
	var ng: Gradient = g.duplicate()
	var cols: = ng.colors
	for i in cols.size():
		lit = lit or is_light(cols[i])
		cols[i] = surf(cols[i])
	ng.colors = cols
	var d: StyleBoxTexture = sb.duplicate()
	var tex: Texture2D = (sb as StyleBoxTexture).texture.duplicate()
	tex.set("gradient", ng)
	d.texture = tex
	d.set_meta("dk_dark", true)
	d.set_meta("dk_lit_box", lit)
	sb.set_meta("dk_copy", d)
	return d


static func _resync(wr: WeakRef, d: StyleBox) -> void :
	if not active or d.has_meta("dk_dirty"):
		return
	d.set_meta("dk_dirty", wr)
	_dirty.append(d)
	if _dirty.size() == 1 and is_instance_valid(_inst):
		_inst._sync_dirty.call_deferred()


func _sync_dirty() -> void :
	_syncing = true
	for d in _dirty:
		var wr: WeakRef = d.get_meta("dk_dirty")
		d.remove_meta("dk_dirty")
		var sb: StyleBox = wr.get_ref()
		if sb != null:
			_sync_box(sb, d, true)
	_dirty.clear()
	_syncing = false




static func _sync_box(sb: StyleBox, d: StyleBox, all: bool) -> void :
	if sb is StyleBoxFlat:
		if all:
			for prop in FLAT_PROPS:
				var v: Variant = sb.get(prop)
				if d.get(prop) != v:
					d.set(prop, v)
		var f: StyleBoxFlat = sb
		var fd: StyleBoxFlat = d
		var bg: = surf(f.bg_color) if f.draw_center else f.bg_color
		if fd.bg_color != bg:
			fd.bg_color = bg
		var br: = rim(f.border_color)
		if fd.border_color != br:
			fd.border_color = br
		d.set_meta("dk_lit_box", _paints(f) and is_light(f.bg_color))
	elif sb is StyleBoxLine:
		if all:
			for prop in LINE_PROPS:
				var v2: Variant = sb.get(prop)
				if d.get(prop) != v2:
					d.set(prop, v2)
		var lc: = rim((sb as StyleBoxLine).color)
		if (d as StyleBoxLine).color != lc:
			(d as StyleBoxLine).color = lc




func _on_light(c: Control) -> bool:
	var n: Node = c
	for i in 24:
		if n == null or not (n is Control):
			return false
		if n.has_meta("dk_lit"):
			return bool(n.get_meta("dk_lit"))

		if n.has_meta("dk_drawn"):
			return true
		n = n.get_parent()
	return false




func _rect(r: ColorRect) -> void :
	if not _on_light(r.get_parent() as Control if r.get_parent() is Control else r):
		return
	var thin: = minf(r.custom_minimum_size.x if r.custom_minimum_size.x > 0.0 else 99.0, 
		r.custom_minimum_size.y if r.custom_minimum_size.y > 0.0 else 99.0) <= 3.0
	var now: = rim(r.color) if thin else surf(r.color)
	if now != r.color:
		_remember(r, "rect", r.color, now)
		r.color = now


func _revert(c: Control) -> void :
	if not c.has_meta("dk0"):
		c.remove_meta("dk_lit")
		return
	_busy = true
	var m: Dictionary = c.get_meta("dk0")
	for key in m.keys():
		var pair: Array = m[key]
		var k: = str(key)
		if k.begins_with("s:"):
			var nm: = k.substr(2)
			if c.has_theme_stylebox_override(nm) and c.get_theme_stylebox(nm) == pair[1]:
				c.add_theme_stylebox_override(nm, pair[0])
		elif k.begins_with("c:"):
			var nm2: = k.substr(2)
			if c.has_theme_color_override(nm2) and c.get_theme_color(nm2) == pair[1]:
				c.add_theme_color_override(nm2, pair[0])
		elif k.begins_with("i:"):
			var nm3: = k.substr(2)
			if c.has_theme_icon_override(nm3) and c.get_theme_icon(nm3) == pair[1]:
				c.remove_theme_icon_override(nm3)
		elif k == "rect" and c is ColorRect and (c as ColorRect).color == pair[1]:
			(c as ColorRect).color = pair[0]
		elif k == "ls" and c is Label and (c as Label).label_settings == pair[1]:
			(c as Label).label_settings = pair[0]
	c.remove_meta("dk0")
	c.remove_meta("dk_lit")
	_busy = false


static var _box_texs: = {}




static func _box_tex(round_one: bool) -> Texture2D:
	if _box_texs.has(round_one):
		return _box_texs[round_one]
	var n: = 16
	var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	var fill: = Color(0.15, 0.17, 0.24)
	var edge: = Color(0.55, 0.61, 0.78)
	var r: = 7.5 if round_one else 3.0
	for y in n:
		for x in n:

			var px: = absf(x + 0.5 - n * 0.5) - (7.0 - r)
			var py: = absf(y + 0.5 - n * 0.5) - (7.0 - r)
			var d: = Vector2(maxf(px, 0.0), maxf(py, 0.0)).length() + minf(maxf(px, py), 0.0) - r
			var cov: = clampf(0.5 - d, 0.0, 1.0)
			if cov <= 0.0:
				continue
			var e: = clampf(d + 2.0, 0.0, 1.0)
			var col: = fill.lerp(edge, e)
			img.set_pixel(x, y, Color(col, cov))
	var tex: = ImageTexture.create_from_image(img)
	_box_texs[round_one] = tex
	return tex
