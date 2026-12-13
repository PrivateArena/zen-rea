class_name RebirthMarks
extends RefCounted






const UiStyles = preload("res://scripts/ui/ro_ui_styles.gd")

static var _stars: = {}
static var _fills: = {}


const TIERS: = [
	[Color(1.0, 0.95, 0.62), Color(0.86, 0.5, 0.1), Color(0.36, 0.18, 0.03)], 
	[Color(1.0, 0.78, 0.8), Color(0.86, 0.2, 0.32), Color(0.36, 0.04, 0.1)], 
	[Color(0.9, 0.8, 1.0), Color(0.55, 0.3, 0.9), Color(0.2, 0.08, 0.38)], 
	[Color(0.78, 0.95, 1.0), Color(0.2, 0.55, 0.95), Color(0.04, 0.16, 0.4)], 
	[Color(1.0, 1.0, 0.96), Color(1.0, 0.8, 0.4), Color(0.45, 0.3, 0.08)], 
]



static func tier_of(rlv: int) -> int:
	return clampi((rlv - 1) / 10, 0, TIERS.size() - 1)




static func star_tex(on: bool, px: = 15, tier: = 0) -> Texture2D:
	tier = clampi(tier, 0, TIERS.size() - 1)
	var key: = "%s_%d_%d" % [on, px, tier]
	if _stars.has(key):
		return _stars[key]
	var img: = Image.create(px, px, false, Image.FORMAT_RGBA8)
	var c: = Vector2(px, px) * 0.5 + Vector2(0, 0.5)
	var outer: = RoCharSelect._star_points(c, px * 0.5)
	var inner: = RoCharSelect._star_points(c + Vector2(0, 0.15), px * 0.5 - maxf(1.3, px / 9.0))
	for y in px:
		for x in px:
			var p: = Vector2(x + 0.5, y + 0.5)
			if not Geometry2D.is_point_in_polygon(p, outer):
				continue
			var col: Color
			if not Geometry2D.is_point_in_polygon(p, inner):
				col = TIERS[tier][2] if on else Color(0.5, 0.53, 0.63)
			elif on:

				col = (TIERS[tier][0] as Color).lerp(TIERS[tier][1], float(y) / px)
			else:
				col = Color(0.86, 0.88, 0.94).lerp(Color(0.74, 0.77, 0.85), float(y) / px)
			img.set_pixel(x, y, col)

	if on:
		var g: = Vector2i(roundi(c.x - px * 0.14), roundi(c.y - px * 0.16))
		img.set_pixelv(g, Color(1, 1, 0.95))
		if px >= 13:
			img.set_pixelv(g + Vector2i(1, 0), Color(1, 0.99, 0.85))
	var tex: = ImageTexture.create_from_image(img)
	_stars[key] = tex
	return tex







static func stars(rlv: int, n: int, px: = 15, scale: = 2) -> Control:
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", scale)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tier: = 0
	var lit: = rlv
	if n > 10:
		tier = tier_of(rlv)
		lit = rlv - tier * 10
		n = 10
	for k in n:
		var r: = TextureRect.new()
		r.texture = star_tex(k < lit or tier > 0, px, tier if k < lit else tier - 1)
		r.custom_minimum_size = Vector2(px, px) * scale
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		r.texture_filter = RoAssets.ui_filter()
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(r)
		if k < lit:
			var tw: = r.create_tween().set_loops()
			tw.tween_interval(0.25 * k)
			tw.tween_property(r, "modulate", Color(1.35, 1.3, 1.15), 0.3).set_trans(Tween.TRANS_SINE)
			tw.tween_property(r, "modulate", Color.WHITE, 0.45).set_trans(Tween.TRANS_SINE)
			tw.tween_interval(maxf(0.4, 0.25 * (lit - k)) + 1.2)
	return row



static func _gold_fill(part: String) -> Texture2D:
	if _fills.has(part):
		return _fills[part]
	var src: = load(UiStyles.BASE_ROOT + "gzeblue_%s.png" % part) as Texture2D
	if src == null:
		return null
	var img: = RoAssets.tex_image(src)
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var p: = img.get_pixel(x, y)
			var v: = p.get_luminance()
			var gold: = Color(0.55, 0.3, 0.02).lerp(Color(1.0, 0.82, 0.3), clampf(v * 1.4, 0.0, 1.0))
			gold = gold.lerp(Color(1.0, 0.98, 0.85), clampf((v - 0.75) * 3.0, 0.0, 1.0))
			img.set_pixel(x, y, Color(gold, p.a))
	var tex: = ImageTexture.create_from_image(img)
	_fills[part] = tex
	return tex




static func gauge(height: = 14.0) -> Dictionary:
	var b: = ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = Vector2(0, height)
	b.texture_filter = RoAssets.ui_filter()
	b.add_theme_stylebox_override("background", UiStyles.gauge_box("background"))
	var fill: = _gold_fill("mid")
	if fill != null:
		var st: = StyleBoxTexture.new()
		st.texture = fill
		st.texture_margin_top = 1
		st.texture_margin_bottom = 1
		st.set_content_margin_all(0)
		b.add_theme_stylebox_override("fill", st)
	else:
		b.add_theme_stylebox_override("fill", UiStyles.gauge_box("blue"))
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l: = UiKit.label("", 11, Color(0.22, 0.13, 0.02), true)
	l.add_theme_color_override("font_outline_color", Color(1, 0.98, 0.9, 0.85))
	l.add_theme_constant_override("outline_size", 3)
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	b.add_child(l)
	return {"bar": b, "label": l}









static func plate(rlv: int, size: = 11) -> PanelContainer:
	var t: = GameData.rebirth_prestige(rlv)
	var text: = GameData.rebirth_name(rlv).to_upper()
	if t < 0:
		return UiKit.tag(text, GameData.REBIRTH_LV_GOLD.darkened(0.15), size)
	var d: Dictionary = GameData.REBIRTH_PRESTIGE[t]
	var rim: Color = d.rim
	var p: = PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	p.tooltip_text = TranslationServer.translate("Marco de %s") % TranslationServer.translate(str(d.name))
	var sb: = StyleBoxEmpty.new()
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 2
	sb.content_margin_bottom = 3
	p.add_theme_stylebox_override("panel", sb)
	p.set_meta("glow", 0.0)

	p.draw.connect( func():
		var sz: = p.size
		var c: = 3.0
		var poly: = PackedVector2Array([Vector2(c, 0), Vector2(sz.x - c, 0), Vector2(sz.x, c), Vector2(sz.x, sz.y - c), 
			Vector2(sz.x - c, sz.y), Vector2(c, sz.y), Vector2(0, sz.y - c), Vector2(0, c)])
		var cols: = PackedColorArray()
		for v in poly:
			cols.append(rim.darkened(0.5).lerp(rim.darkened(0.78), v.y / maxf(1.0, sz.y)))
		p.draw_polygon(poly, cols)
		var closed: = poly.duplicate()
		closed.append(poly[0])
		p.draw_polyline(closed, rim.lightened(0.15 + 0.35 * float(p.get_meta("glow", 0.0))), 1.5, true)

		p.draw_line(Vector2(4, 2), Vector2(sz.x - 4, 2), Color(1, 1, 1, 0.18), 1.0)
		var k: = float(p.get_meta("k", -1.0))
		if k >= 0.0:
			var x: = -14.0 + k * (sz.x + 28.0)
			var band: = PackedVector2Array([Vector2(x, 0), Vector2(x + 9, 0), Vector2(x + 3, sz.y), Vector2(x - 6, sz.y)])
			for part in Geometry2D.intersect_polygons(band, poly):
				p.draw_colored_polygon(part, Color(1, 1, 1, 0.4)))
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(row)
	var gem_col: = rim.lightened(0.35)
	var gem: = func() -> Control:
		var g: = Control.new()
		g.custom_minimum_size = Vector2(7, 7)
		g.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g.draw.connect( func():
			var c: = g.size * 0.5
			var r: = 3.5
			g.draw_colored_polygon(PackedVector2Array([c + Vector2(0, - r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2( - r, 0)]), gem_col.darkened(0.35))
			r -= 1.2
			g.draw_colored_polygon(PackedVector2Array([c + Vector2(0, - r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2( - r, 0)]), gem_col.lightened(0.3))
			g.draw_rect(Rect2(c + Vector2(-1, -1.5), Vector2(1, 1)), Color(1, 1, 1, 0.9)))
		return g
	row.add_child(gem.call())
	var l: = UiKit.label(text, size, rim.lightened(0.72), true)
	l.add_theme_color_override("font_outline_color", rim.darkened(0.85))
	l.add_theme_constant_override("outline_size", 3)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	row.add_child(gem.call())

	if t >= 3:
		var sweep: = func(v: float) -> void :
			p.set_meta("k", v)
			p.queue_redraw()
		var tw: = p.create_tween().set_loops()
		tw.tween_method(sweep, 0.0, 1.0, 0.7)
		tw.tween_callback(sweep.bind(-1.0))
		tw.tween_interval(2.2)

	if t >= GameData.REBIRTH_PRESTIGE.size() - 1:
		var breathe: = func(v: float) -> void :
			p.set_meta("glow", v)
			p.queue_redraw()
		var bt: = p.create_tween().set_loops()
		bt.tween_method(breathe, 0.0, 1.0, 0.9).set_trans(Tween.TRANS_SINE)
		bt.tween_method(breathe, 1.0, 0.0, 0.9).set_trans(Tween.TRANS_SINE)
	return p
