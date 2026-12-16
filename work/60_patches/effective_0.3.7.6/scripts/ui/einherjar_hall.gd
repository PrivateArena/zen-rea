extends RefCounted





















const Einherjar = preload("res://scripts/core/einherjar.gd")
const UiStyles = preload("res://scripts/ui/ro_ui_styles.gd")
const GOLD: = Color(0.86, 0.62, 0.12)
const GOLD_INK: = Color(0.55, 0.36, 0.0)
const BLUE: = Color(0.12, 0.25, 0.75)


const BG_PATH: = "res://assets/ro/ui/einherjar_hall.jpg"


const ORDER: = ["taekwon", "ninja", "archer", "mage", "acolyte", "swordsman", "merchant", "thief", "gunslinger", "doram", "druid", "super_novice"]


const SEEN_KEY: = "einherjar_seen"

const INK: = Color(1.0, 0.94, 0.82)
const INK_DIM: = Color(0.84, 0.78, 0.68)
const GILT: = Color(1.0, 0.8, 0.38)
const GREEN: = Color(0.6, 0.96, 0.52)
const OUTLINE: = Color(0.06, 0.03, 0.02, 0.9)


const RANK_COLORS: = [Color(0.5, 0.5, 0.55), Color(0.74, 0.46, 0.25), Color(0.84, 0.55, 0.32), Color(0.72, 0.77, 0.84), 
	Color(0.84, 0.88, 0.95), Color(0.95, 0.72, 0.3), Color(1.0, 0.8, 0.36), Color(1.0, 0.84, 0.4), Color(1.0, 0.87, 0.46), 
	Color(1.0, 0.9, 0.52), Color(1.0, 0.93, 0.6)]
const RANK_GLOW: = [0.0, 0.2, 0.24, 0.28, 0.32, 0.4, 0.46, 0.55, 0.64, 0.75, 0.9]

const RANK_SPARKS: = 9

const ZOOM: = 2.0


static func pose(cid: String, dir: = 0) -> Dictionary:
	return Art.pose(cid, dir)


static func portrait(cid: String) -> Texture2D:
	return Art.portrait(cid)


static func job_icon(cid: String) -> Texture2D:
	return Art.job_icon(cid)


static func forget_portraits() -> void :
	Art._poses.clear()




class Art:



	static var _poses: = {}






	static func pose(cid: String, dir: = 0) -> Dictionary:
		var look: = Save.look(cid) if GameData.CLASSES.has(cid) else {}
		var views: = Equipment.loadout_views(cid) if GameData.CLASSES.has(cid) else {}
		var key: = "%s|%s" % [str(look), str(views)]
		var slot: = "%s|%d" % [cid, dir]
		if _poses.has(slot) and str(_poses[slot].key) == key:
			return _poses[slot]
		var out: = {"key": key, "frames": [], "offs": [], "top": 0.0, "delay": 0.2}
		if GameData.CLASSES.has(cid):
			var shown: Dictionary = GameData.shown_job(cid, look)
			var ro = RoAssets.styled_character(str(shown.body), str(shown.get("weapon", "")), "", [], str(views.get("head", "")), look, "", 
				views.get("extras", []) if views.get("extras") is Array else [])
			if ro != null:
				var act: int = RoVisual.PC_READY * RoSprite.DIRS + dir
				var n: = clampi(ro.frame_count(act), 1, 12)
				out.frames.resize(n)
				out.offs.resize(n)
				out.ro = ro
				out.act = act
				out.delay = clampf(ro.frame_delay(act), 0.08, 0.4)
				_make(out, 0)
				out.top = float(out.offs[0].y) + 2.0 if out.offs[0] is Vector2 else 0.0
		_poses[slot] = out
		return out




	static func _make(p: Dictionary, f: int) -> void :
		var ro = p.get("ro")
		if ro == null:
			return
		var img: Image = ro.compose_image(int(p.act), f)
		var r: = img.get_used_rect()
		if r.has_area():
			r = r.grow(2).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
			p.frames[f] = ImageTexture.create_from_image(img.get_region(r))
			p.offs[f] = Vector2(r.position - ro.origin)
		else:
			p.offs[f] = Vector2.ZERO
		if not p.frames.has(null):
			p.erase("ro")



	static func make_next(p: Dictionary) -> bool:
		if not p.has("ro"):
			return false
		var f: int = (p.frames as Array).find(null)
		if f < 0:
			p.erase("ro")
			return false
		_make(p, f)
		return true



	static func portrait(cid: String) -> Texture2D:
		var frames: Array = pose(cid).frames
		return frames[0] if not frames.is_empty() else null



	static func job_icon(cid: String) -> Texture2D:
		var id = GameData.JOB_ICON_IDS.get(str(GameData.CLASSES.get(cid, {}).get("name", "")), null)
		if id == null:
			return null
		var path: = "res://assets/ro/ui/skin/job_icons/%d.png" % int(id)
		return load(path) as Texture2D if ResourceLoader.exists(path) else null


	static func forget_portraits() -> void :
		_poses.clear()



	static func arc_order() -> Array:
		var out: Array = []
		for cid in ORDER:
			if GameData.EINHERJAR.has(cid):
				out.append(cid)
		for cid in Einherjar.classes():
			if not out.has(cid):
				out.append(cid)
		return out


	static func rank_color(r: int) -> Color:
		return RANK_COLORS[clampi(r, 0, RANK_COLORS.size() - 1)]


	static func _font(title: bool) -> Font:
		return UiKit.FONT_TITLE if title else UiKit.FONT_BODY



	static func _text(text: String, size: int, color: Color, title: = false) -> Label:
		var l: = UiKit.label(text, UiKit.text_size(size, 1.15), color, title)
		l.add_theme_color_override("font_outline_color", OUTLINE)
		l.add_theme_constant_override("outline_size", 4 if size >= 16 else 3)
		return l





static func open(m, then: = Callable()) -> void :
	var shade: = UiKit.backdrop(0.72)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP

	shade.set_meta("overlay", true)
	m._root.add_child(shade)
	m._root.mouse_filter = Control.MOUSE_FILTER_STOP
	var win: = UiStyles.ro_window(TranslationServer.translate("Salón de los Einherjar"), UiKit.FONT_TITLE)
	var root: Control = win.root
	var hall: = Hall.new()
	hall.m = m
	hall.touch = m.touch_ui()
	win.body.add_child(hall)
	var shut: = func():
		if is_instance_valid(shade):
			shade.queue_free()
		if is_instance_valid(root):
			root.queue_free()

		if m._mode in ["closed", "town"] and m._root.get_child_count() <= 2:
			m._root.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if then.is_valid():
			then.call()
	hall.shut = shut
	m._root.add_child(root)


	var fit: = func():
		if not is_instance_valid(root):
			return
		var view: Vector2 = m.get_viewport().get_visible_rect().size
		var want: = (view - Vector2(8, 8)) if hall.touch else Vector2(minf(view.x - 40.0, 1240.0), minf(view.y - 24.0, 696.0))

		hall.custom_minimum_size = Vector2(400, 300)
		var extra: Vector2 = root.get_combined_minimum_size() - hall.custom_minimum_size
		hall.custom_minimum_size = (want - extra).floor()
		root.reset_size()
		root.position = ((view - root.size) * 0.5).floor()
	fit.call()
	var viewport: Viewport = m.get_viewport()
	viewport.size_changed.connect(fit)
	root.tree_exiting.connect( func():
		if is_instance_valid(viewport) and viewport.size_changed.is_connected(fit):
			viewport.size_changed.disconnect(fit))



class Hall extends Control:
	var m
	var touch: = false
	var shut: Callable
	var calm: = false
	var statues: Array = []
	var selected: = ""
	var t: = 0.0
	var bg: TextureRect
	var fx: HallFx
	var gauge: Gauge
	var plaque: PanelContainer
	var close_b: Button
	var p_name: Label
	var p_level: Label
	var p_track: RankTrack
	var p_next: Label
	var p_reward: Label
	var p_now: Label
	var p_top: Label
	var p_desc: Label

	var note: Label
	var _closing: = false

	func _ready() -> void :
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_STOP
		calm = bool(Save.setting("no_flash", false))

		bg = TextureRect.new()
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		if ResourceLoader.exists(BG_PATH):
			bg.texture = load(BG_PATH)
		else:
			var g: = Gradient.new()
			g.set_color(0, Color(0.22, 0.14, 0.09))
			g.set_color(1, Color(0.04, 0.03, 0.05))
			var gt: = GradientTexture2D.new()
			gt.gradient = g
			gt.fill_from = Vector2(0.5, 1.0)
			gt.fill_to = Vector2(0.5, 0.0)
			bg.texture = gt
		add_child(bg)
		fx = HallFx.new()
		fx.hall = self
		add_child(fx)

		var seen: Dictionary = Save.data.get(SEEN_KEY) if Save.data.get(SEEN_KEY) is Dictionary else {}
		var first_visit: = not Save.data.get(SEEN_KEY) is Dictionary
		var fresh: = ""
		var order: = Art.arc_order()
		for i in order.size():
			var cid: = str(order[i])
			var s: = Statue.new()
			s.hall = self
			s.cid = cid
			s.prog = Einherjar.progress(cid)
			s.rank = Einherjar.rank(s.prog)
			s.index = i
			s.count = order.size()
			var mid: = (order.size() - 1) * 0.5
			s.dir = 0 if absf(i - mid) < 0.6 else (7 if i < mid else 1)
			add_child(s)
			statues.append(s)
			if not first_visit and s.rank > int(seen.get(cid, 0)) and (fresh == "" or s.rank > Einherjar.rank(Einherjar.progress(fresh))):
				fresh = cid
			seen[cid] = s.rank
		Save.data[SEEN_KEY] = seen
		if fresh != "" or first_visit:
			Save.mark_dirty()
		gauge = Gauge.new()
		gauge.hall = self
		gauge.z_index = 10
		add_child(gauge)
		_build_plaque()
		plaque.z_index = 10
		close_b = m._ro_button(TranslationServer.translate("Cerrar"), close)
		close_b.custom_minimum_size = Vector2(120, 40) if touch else Vector2(84, 26)
		if touch:
			close_b.add_theme_font_size_override("font_size", 15)
		close_b.z_index = 10
		add_child(close_b)
		note = Art._text(TranslationServer.translate("Cada clase deja un Einherjar que crece con sus Rebirth de la Valkyrie (hasta el Rebirth 50): un rango cada 5. Su bono es para todos tus héroes."), 
			13, INK_DIM)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.z_index = 10
		add_child(note)

		for i in statues.size():
			var s: Statue = statues[i]
			s.focus_neighbor_left = s.get_path_to(statues[posmod(i - 1, statues.size())])
			s.focus_neighbor_right = s.get_path_to(statues[posmod(i + 1, statues.size())])
			s.focus_neighbor_bottom = s.get_path_to(close_b)
			s.focus_neighbor_top = s.get_path_to(close_b)
		resized.connect(_layout)



		var pick: = fresh
		if pick == "":
			pick = _playing()
		select_class(pick, false)
		var st: = _statue(pick)
		if st != null:
			st.grab_focus()
			if fresh != "":
				st.burst(0.55)
				var w = m.world
				get_tree().create_timer(0.55, true, false, true).timeout.connect( func():
					if is_instance_valid(w):
						w.play_sound("job_levelup", 0.0, -3.0))

		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.22)
		_layout()

	func _playing() -> String:
		var w = m.world
		if w != null and w.town != null and is_instance_valid(w.town) and GameData.EINHERJAR.has(str(w.town.class_id)):
			return str(w.town.class_id)
		if w != null and w.player != null and is_instance_valid(w.player) and GameData.EINHERJAR.has(str(w.player.class_id)):
			return str(w.player.class_id)
		for h in Save.history():
			if h is Dictionary and GameData.EINHERJAR.has(str(h.get("class", ""))):
				return str(h.get("class"))
		var best: = ""
		for s in statues:
			if best == "" or s.prog > Einherjar.progress(best):
				best = s.cid
		return best

	func _statue(cid: String) -> Statue:
		for s in statues:
			if s.cid == cid:
				return s
		return null

	func close() -> void :
		if _closing:
			return
		_closing = true
		m.ui_click()
		shut.call()

	func _input(event: InputEvent) -> void :
		if not is_visible_in_tree() or _closing:
			return
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
			get_viewport().set_input_as_handled()
			close()

	func _process(delta: float) -> void :
		t += delta


		for s in statues:
			if s._pose.is_empty():
				s._pose = Art.pose(s.cid, s.dir)
				return
		var made: = 0
		for s in statues:
			while made < 2 and Art.make_next(s._pose):
				made += 1
			if made >= 2:
				break


	func select_class(cid: String, sound: = true) -> void :
		var st: = _statue(cid)
		if st == null:
			return

		if not st.has_focus() and is_inside_tree():
			st.grab_focus()
		if cid == selected:
			return
		selected = cid
		if sound:
			m.ui_nav()
		for s in statues:
			s.lit_t = 0.0 if s.cid == cid else s.lit_t
		_fill_plaque()

	func _build_plaque() -> void :
		plaque = PanelContainer.new()
		var sb: = StyleBoxFlat.new()
		sb.bg_color = Color(0.07, 0.05, 0.045, 0.86)
		sb.border_color = Color(0.78, 0.6, 0.3, 0.9)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(10)
		sb.content_margin_left = 18
		sb.content_margin_right = 18
		sb.content_margin_top = 10
		sb.content_margin_bottom = 10
		sb.shadow_color = Color(0, 0, 0, 0.45)
		sb.shadow_size = 10
		sb.anti_aliasing = true
		plaque.add_theme_stylebox_override("panel", sb)
		plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(plaque)
		var row: = HBoxContainer.new()
		row.add_theme_constant_override("separation", 18)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plaque.add_child(row)
		var left: = VBoxContainer.new()
		left.add_theme_constant_override("separation", 2)
		left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		left.size_flags_stretch_ratio = 1.0
		left.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(left)
		var head: = HBoxContainer.new()
		head.add_theme_constant_override("separation", 12)
		head.mouse_filter = Control.MOUSE_FILTER_IGNORE
		left.add_child(head)
		p_name = Art._text("", 22, INK, true)
		head.add_child(p_name)
		p_level = Art._text("", 15, GILT, true)
		p_level.size_flags_vertical = Control.SIZE_SHRINK_END
		head.add_child(p_level)
		p_track = RankTrack.new()
		p_track.custom_minimum_size = Vector2(0, 40)
		left.add_child(p_track)
		var up: = 1 if touch else 0
		p_next = Art._text("", 13 + up, INK_DIM)
		left.add_child(p_next)

		p_reward = Art._text("", 13 + up, GILT)
		left.add_child(p_reward)
		var line: = ColorRect.new()
		line.color = Color(0.78, 0.6, 0.3, 0.45)
		line.custom_minimum_size = Vector2(1, 0)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(line)
		var right: = VBoxContainer.new()
		right.add_theme_constant_override("separation", 2)
		right.alignment = BoxContainer.ALIGNMENT_CENTER
		right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		right.size_flags_stretch_ratio = 1.0
		right.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(right)
		p_now = Art._text("", 22, GREEN, true)
		right.add_child(p_now)
		p_top = Art._text("", 13 + up, INK_DIM)
		right.add_child(p_top)
		p_desc = Art._text("", 14 + up, INK)
		p_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		right.add_child(p_desc)

	func _fill_plaque() -> void :
		var cid: = selected
		var p: = Einherjar.progress(cid)
		var r: = Einherjar.rank(p)
		var top: = float(GameData.EINHERJAR_MAX)
		var d: Dictionary = GameData.EINHERJAR.get(cid, {})
		p_name.text = Einherjar.name_of_class(cid)
		p_track.prog = p
		p_track.queue_redraw()
		if p <= 0.0:
			p_level.text = TranslationServer.translate("Sin despertar")
			p_level.add_theme_color_override("font_color", INK_DIM)
			p_next.text = TranslationServer.translate("Juega con esta clase para despertarlo")
			p_now.text = TranslationServer.translate("En el Rebirth %d: %s") % [GameData.EINHERJAR_MAX, Einherjar.bonus_text(cid, top)]
			p_now.add_theme_color_override("font_color", INK_DIM)
			p_top.text = ""
		else:

			var rlv: = Save.rebirth_lv(cid)
			var share: = clampi(int(floorf((p - floorf(p)) * 100.0)), 0, 99)
			var step: String
			if p >= top:
				step = TranslationServer.translate("Rebirth %d · cima de Valhalla") % GameData.EINHERJAR_MAX
			elif rlv <= 0:
				step = TranslationServer.translate("Sin Rebirth · %d%% de la escalada") % share
			else:
				step = TranslationServer.translate("Rebirth %d · %d%% de la escalada") % [rlv, share]
			p_level.text = TranslationServer.translate("Rango %s · %s") % [Einherjar.roman(r), step] if r > 0 else TranslationServer.translate("Sin rango · %s") % step
			p_level.add_theme_color_override("font_color", Art.rank_color(r).lightened(0.15) if r > 0 else INK_DIM)
			p_next.text = TranslationServer.translate("Rango máximo: el bono está completo") if r >= Einherjar.rank_max()\
			else TranslationServer.translate("Rango %s en el Rebirth %d") % [Einherjar.roman(r + 1), Einherjar.rank_rebirth(r + 1)]
			p_now.text = Einherjar.bonus_text(cid, p)
			p_now.add_theme_color_override("font_color", GREEN)
			p_top.text = TranslationServer.translate("En el Rebirth %d: %s") % [GameData.EINHERJAR_MAX, Einherjar.bonus_text(cid, top)] if p < top else ""
		p_top.visible = p_top.text != ""
		p_desc.text = TranslationServer.translate(str(d.get("desc", "")))

		var tid: = Einherjar.class_title(cid)
		p_reward.visible = tid != ""
		if tid != "":
			var tname: = TranslationServer.translate(str(GameData.TITLES[tid].name))
			var won: = Save.rebirth_lv(cid) >= int(GameData.TITLES[tid].get("goal", GameData.EINHERJAR_MAX))
			p_reward.text = TranslationServer.translate("Título del rango %s: «%s» · conseguido") % [Einherjar.roman(Einherjar.rank_max()), tname] if won\
			else TranslationServer.translate("Recompensa del rango %s: el título «%s»") % [Einherjar.roman(Einherjar.rank_max()), tname]
			p_reward.add_theme_color_override("font_color", GILT if won else Color(0.92, 0.8, 0.6))

	func _layout() -> void :
		var w: = size.x
		var h: = size.y
		if w < 200.0 or h < 200.0:
			return
		bg.position = Vector2.ZERO
		bg.size = size
		fx.position = Vector2.ZERO
		fx.size = size

		close_b.reset_size()
		gauge.compact = h < 600.0
		var gw: = minf(w - 2.0 * (close_b.size.x + 24.0), 900.0) if gauge.compact else minf(w - 220.0, 660.0)
		gauge.size = Vector2(gw, gauge.height())
		gauge.position = Vector2(floorf((w - gw) * 0.5), 8.0)

		var nw: = gauge.position.x - 40.0
		note.visible = not gauge.compact and nw >= 200.0
		if note.visible:
			note.custom_minimum_size.x = minf(nw, 300.0)
			note.size = Vector2(note.custom_minimum_size.x, 0)
			note.update_minimum_size()
			note.reset_size()
			note.position = Vector2(16.0, 12.0)
		close_b.position = Vector2(w - close_b.size.x - 10.0, 10.0)

		var pw: = minf(w - 24.0, 980.0)

		p_desc.custom_minimum_size.x = floorf((pw - 36.0 - 37.0) * 0.5)
		p_desc.size = Vector2(p_desc.custom_minimum_size.x, 0)
		p_desc.update_minimum_size()
		plaque.custom_minimum_size = Vector2(pw, 0)
		plaque.reset_size()
		plaque.size = Vector2(pw, plaque.get_combined_minimum_size().y)
		plaque.position = Vector2(floorf((w - pw) * 0.5), h - plaque.size.y - 10.0)

		var top_y: = gauge.position.y + gauge.height()
		var floor_y: = plaque.position.y - 6.0
		var n: = statues.size()
		var margin: = 14.0
		var step: = (w - margin * 2.0) / maxf(1.0, n)
		var arc: = 10.0 if gauge.compact else clampf((floor_y - top_y) * 0.12, 10.0, 46.0)
		for i in n:
			var s: Statue = statues[i]
			var u: = (i - (n - 1) * 0.5) / maxf(1.0, (n - 1) * 0.5)
			var feet_y: = floor_y - Statue.BELOW - arc * (1.0 - u * u)
			s.size = Vector2(step, feet_y + Statue.BELOW - top_y)
			s.position = Vector2(margin + step * i, top_y)
			s.feet = Vector2(step * 0.5, feet_y - top_y)

			s._z = int(absf(u) * 5.0)
			s.z_index = s._z
		fx.queue_redraw()




class HallFx extends Control:
	var hall: Hall
	const MOTES: = 46
	var _seed: = PackedFloat32Array()
	var _spot: = -1.0

	func _ready() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var add: = CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = add
		var rng: = RandomNumberGenerator.new()
		rng.seed = 7
		for i in MOTES * 3:
			_seed.append(rng.randf())

	func _process(_delta: float) -> void :
		queue_redraw()

	func _draw() -> void :
		var w: = size.x
		var h: = size.y
		var t: = hall.t

		var src: = Vector2(w * 0.5, - h * 0.15)
		for i in 5:
			var ang: = (i - 2) * 0.24 + sin(t * 0.21 + i * 1.7) * 0.03
			var half: = 0.045 + 0.012 * (i % 2)
			var a: = (0.05 + 0.025 * sin(t * 0.5 + i * 2.1)) * (0.6 if hall.calm else 1.0)
			_shaft(src, ang, half, h * 1.25, Color(1.0, 0.85, 0.58, a))

		var s = hall._statue(hall.selected)
		if s != null:
			var x: float = s.position.x + s.feet.x
			_spot = x if _spot < 0.0 else lerpf(_spot, x, minf(1.0, get_process_delta_time() * 10.0))
			var top: = Vector2(_spot, 0.0)
			var foot_y: float = s.position.y + s.feet.y
			var breathe: = 0.0 if hall.calm else 0.03 * sin(t * 2.2)
			var poly: = PackedVector2Array([top + Vector2(-18, 0), top + Vector2(18, 0), Vector2(_spot + 70, foot_y + 10), Vector2(_spot - 70, foot_y + 10)])
			var ca: = Color(1.0, 0.9, 0.65, 0.16 + breathe)
			var cb: = Color(1.0, 0.9, 0.65, 0.0)
			draw_polygon(poly, PackedColorArray([cb, cb, ca, ca]))

		var n: = MOTES / 2 if hall.calm else MOTES
		for i in n:
			var sx: = _seed[i * 3]
			var sy: = _seed[i * 3 + 1]
			var sp: = 0.012 + _seed[i * 3 + 2] * 0.03
			var y: = h * (1.0 - fposmod(sy + t * sp, 1.0))
			var x: = w * sx + sin(t * 0.6 + i) * 14.0
			var tw: = 0.5 + 0.5 * sin(t * (1.0 + sp * 30.0) + i * 2.3)
			var r: = 0.8 + _seed[i * 3 + 2] * 1.4
			draw_circle(Vector2(x, y), r * 2.2, Color(1.0, 0.8, 0.5, 0.06 * tw))
			draw_circle(Vector2(x, y), r, Color(1.0, 0.9, 0.7, 0.35 * tw))

	func _shaft(src: Vector2, ang: float, half: float, length: float, c: Color) -> void :
		var d1: = Vector2(sin(ang - half), cos(ang - half)) * length
		var d2: = Vector2(sin(ang + half), cos(ang + half)) * length
		var clear: = Color(c, 0.0)
		draw_polygon(PackedVector2Array([src, src + d1, src + d2]), PackedColorArray([c, clear, clear]))




class Statue extends Control:

	const BELOW: = 60.0
	const PED_W: = 78.0
	const PED_TOP: = 20.0
	const PED_FACE: = 18.0
	var hall: Hall
	var cid: = ""

	var prog: = 0.0
	var rank: = 0
	var index: = 0
	var count: = 1
	var dir: = 0
	var feet: = Vector2.ZERO
	var lit_t: = 0.0
	var _pose: = {}
	var _burst: = -1.0
	var _born: = 0.0

	var _tex: Texture2D
	var _rect: = Rect2()
	var _rim: Control
	var _glow: Texture2D

	var _z: = 0

	func _ready() -> void :
		focus_mode = Control.FOCUS_ALL
		mouse_filter = Control.MOUSE_FILTER_STOP
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		_born = -0.05
		_glow = RoAssets.radial(Color.WHITE, 64)

		_rim = Rim.new()
		_rim.statue = self
		add_child(_rim)
		mouse_entered.connect( func():
			if not hall.touch:
				hall.select_class(cid))
		focus_entered.connect( func(): hall.select_class(cid))
		tooltip_text = ""

	func _gui_input(event: InputEvent) -> void :
		if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed):
			hall.select_class(cid)
			grab_focus()
			accept_event()


	func burst(delay: float) -> void :
		_burst = - delay

	func _process(delta: float) -> void :
		if _pose.is_empty():
			return
		_born += delta
		lit_t += delta
		if _burst > -10.0:
			_burst += delta
			z_index = 30 if _burst >= 0.0 and _burst < 1.6 else _z
		queue_redraw()
		_rim.visible = hall.selected == cid and prog > 0.0
		if _rim.visible:
			_rim.queue_redraw()

	func _draw() -> void :
		var on: = hall.selected == cid
		var awake: = prog > 0.0
		var rise: = clampf(_born / 0.35, 0.0, 1.0)
		if rise <= 0.0:
			return
		var ease_k: = 1.0 - pow(1.0 - rise, 3.0)
		var f: = feet + Vector2(0, (1.0 - ease_k) * 14.0)
		var a: = ease_k
		var col: = Art.rank_color(rank)
		var t: = hall.t

		var g: float = RANK_GLOW[rank] if awake else 0.0
		if on:
			g = maxf(g, 0.3) + (0.0 if hall.calm else 0.08 * sin(t * 2.4))
		if g > 0.0:
			var gc: = Color(col.lightened(0.2), g * a)
			draw_texture_rect(_glow, Rect2(f - Vector2(70, 34), Vector2(140, 68)), false, gc)
			draw_texture_rect(_glow, Rect2(f - Vector2(46, 150), Vector2(92, 170)), false, Color(gc, gc.a * 0.45))

		if _burst >= 0.0 and _burst < 1.6:
			var k2: = _burst / 1.6
			var fade: = 1.0 - k2
			if not hall.calm:
				for i in 12:
					var ang: = i * TAU / 12.0 + _burst * 0.6
					var tip: = f + Vector2(0, -70) + Vector2(cos(ang), sin(ang)) * (60.0 + 90.0 * k2)
					var base_l: = f + Vector2(0, -70) + Vector2(cos(ang + 0.08), sin(ang + 0.08)) * 10.0
					var base_r: = f + Vector2(0, -70) + Vector2(cos(ang - 0.08), sin(ang - 0.08)) * 10.0
					draw_colored_polygon(PackedVector2Array([base_l, tip, base_r]), Color(1.0, 0.88, 0.5, 0.35 * fade))
			draw_texture_rect(_glow, Rect2(f + Vector2(-90, -170), Vector2(180, 200)), false, Color(1.0, 0.92, 0.6, 0.5 * fade))

		_pedestal(f, col, awake, a, on)

		var frames: Array = _pose.get("frames", [])
		if not frames.is_empty() and frames[0] != null:
			var k: = int(floorf((t + index * 0.37) / float(_pose.delay))) % frames.size()
			if frames[k] == null:
				k = 0
			var tex2: Texture2D = frames[k]
			var sz: = tex2.get_size() * ZOOM
			var stand: = f - Vector2(0, PED_TOP * 0.25)
			var at: = (stand + (_pose.offs[k] as Vector2) * ZOOM).floor()
			var tint: = Color(1, 1, 1, a)
			if not awake:
				tint = Color(0.16, 0.14, 0.17, 0.95 * a)
			elif not on:
				tint = Color(0.7, 0.68, 0.66, a)
			draw_texture_rect(tex2, Rect2(at, sz), false, tint)
			_tex = tex2
			_rect = Rect2(at, sz)

			var head_y: = floorf(stand.y + float(_pose.top) * ZOOM)

			if awake and rank > 0:
				_pennant(Vector2(f.x, head_y - 6.0), col, Einherjar.roman(rank), a, on)
			elif not awake:
				var font: = Art._font(true)
				var q: = "?"
				var fs: = 26
				var qw: = font.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				draw_string(font, Vector2(f.x - qw * 0.5, (head_y + stand.y) * 0.5), q, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 
					Color(1.0, 0.85, 0.55, (0.5 + 0.12 * sin(t * 1.6 + index)) * a))

		if awake:
			var font2: = Art._font(true)
			var txt: = Einherjar.num(prog)
			var fs2: = UiKit.text_size(16 if hall.touch else 15, 1.15)
			var tw: = font2.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x
			var p: = Vector2(f.x - tw * 0.5, f.y + PED_FACE + PED_TOP * 0.5 + fs2 + 4.0)
			var c2: = GILT if prog >= float(GameData.EINHERJAR_MAX) else (INK if on else INK_DIM)
			draw_string_outline(font2, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, 4, Color(OUTLINE, a))
			draw_string(font2, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, Color(c2, a))

		if awake and rank >= RANK_SPARKS and not hall.calm:
			var top_rank: = rank >= Einherjar.rank_max()
			for i in (24 if top_rank else 12):
				var ph: = fposmod(t * 0.45 + i * 0.117 + index * 0.3, 1.0)
				var sx: = f.x + (fposmod(i * 0.618 + index * 0.13, 1.0) - 0.5) * PED_W * 0.9 + sin(t * 2.0 + i) * 4.0
				var sy: = f.y - ph * (170.0 if top_rank else 120.0)
				var al: = (1.0 - ph) * 0.8 * a
				draw_circle(Vector2(sx, sy), 4.0, Color(1.0, 0.85, 0.4, al * 0.3))
				draw_circle(Vector2(sx, sy), 1.8, Color(1.0, 0.96, 0.75, al))


	static var _shapes: = {}

	static func _shape(key: String) -> PackedVector2Array:
		if _shapes.is_empty():
			var hw: = PED_W * 0.5
			var hh: = PED_TOP * 0.5
			var ring: = func(rx: float, ry: float, dy: float, from: float, to: float, n: int) -> PackedVector2Array:
				var out: = PackedVector2Array()
				for i in n + 1:
					var ang: = lerpf(from, to, float(i) / n)
					out.append(Vector2(cos(ang) * rx, sin(ang) * ry + dy))
				return out

			var slab: PackedVector2Array = ring.call(hw + 9.0, hh + 3.0, PED_FACE, PI, TAU, 14)
			slab.append_array(ring.call(hw + 9.0, hh + 3.0, PED_FACE + 7.0, 0.0, PI, 14))
			_shapes["slab"] = slab
			_shapes["slab_top"] = ring.call(hw + 9.0, hh + 3.0, PED_FACE, 0.0, TAU, 28)
			var drum: PackedVector2Array = ring.call(hw, hh, 0.0, 0.0, PI, 14)
			drum.append_array(ring.call(hw, hh, PED_FACE, PI, 0.0, 14))
			_shapes["drum"] = drum
			_shapes["band"] = ring.call(hw, hh, PED_FACE * 0.5, 0.0, PI, 14)
			_shapes["lip"] = ring.call(hw, hh, 2.0, 0.0, PI, 14)
			_shapes["top"] = ring.call(hw, hh, 0.0, 0.0, TAU, 28)
		return _shapes[key]

	func _pedestal(f: Vector2, col: Color, awake: bool, a: float, on: bool) -> void :
		var stone_top: = Color(0.56, 0.52, 0.49) if awake else Color(0.3, 0.28, 0.3)
		var stone_side: = Color(0.3, 0.27, 0.27) if awake else Color(0.17, 0.16, 0.18)
		if on:
			stone_top = stone_top.lightened(0.15)
			stone_side = stone_side.lightened(0.08)
		var lit: = awake and rank > 0
		draw_set_transform(f)
		draw_colored_polygon(_shape("slab"), Color(stone_side.darkened(0.25), a))
		draw_colored_polygon(_shape("slab_top"), Color(stone_side.darkened(0.05), a))
		draw_colored_polygon(_shape("drum"), Color(stone_side, a))
		draw_polyline(_shape("lip"), Color(0, 0, 0, 0.25 * a), 2.0, true)

		if lit:
			draw_polyline(_shape("band"), Color(col.darkened(0.2), a), 5.0, true)
			draw_polyline(_shape("band"), Color(col.lightened(0.25), 0.8 * a), 1.5, true)
		draw_colored_polygon(_shape("top"), Color(stone_top, a))
		draw_polyline(_shape("top"), Color(col.lightened(0.2), (0.9 if lit else 0.3) * a), 1.5 if not on else 2.0, true)
		draw_set_transform(Vector2.ZERO)

	func _pennant(at: Vector2, col: Color, text: String, a: float, on: bool) -> void :
		var font: = Art._font(true)
		var fs: = UiKit.text_size(14, 1.15)
		var tw: = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var w: = maxf(26.0, tw + 14.0)
		var h: = 30.0
		var x0: = at.x - w * 0.5
		var y0: = at.y - h
		var shape: = PackedVector2Array([Vector2(x0, y0), Vector2(x0 + w, y0), Vector2(x0 + w, y0 + h - 7), Vector2(at.x, y0 + h), 
			Vector2(x0, y0 + h - 7)])
		var dark: = col.darkened(0.55)
		draw_colored_polygon(shape, Color(dark, 0.95 * a))
		var inner: = PackedVector2Array([Vector2(x0 + 2, y0 + 2), Vector2(x0 + w - 2, y0 + 2), Vector2(x0 + w - 2, y0 + h - 8), Vector2(at.x, y0 + h - 2.5), 
			Vector2(x0 + 2, y0 + h - 8)])
		draw_colored_polygon(inner, Color(col.darkened(0.25), 0.95 * a))
		shape.append(shape[0])
		draw_polyline(shape, Color(col.lightened(0.35 if on else 0.15), a), 1.5, true)
		var p: = Vector2(at.x - tw * 0.5, y0 + 4.0 + fs * 0.92)
		draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(OUTLINE, a))
		draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1.0, 0.97, 0.88, a))




class Rim extends Control:
	var statue: Statue
	static var _sh: Shader

	func _ready() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _sh == null:
			_sh = Shader.new()
			_sh.code = "shader_type canvas_item;\nvoid fragment() {\n\tvec2 px = TEXTURE_PIXEL_SIZE;\n\tfloat a = texture(TEXTURE, UV).a;\n\tfloat n = max(max(texture(TEXTURE, UV + vec2(px.x, 0.0)).a, texture(TEXTURE, UV - vec2(px.x, 0.0)).a),\n\t\tmax(texture(TEXTURE, UV + vec2(0.0, px.y)).a, texture(TEXTURE, UV - vec2(0.0, px.y)).a));\n\tCOLOR = vec4(1.0, 0.86, 0.5, step(0.5, n) * (1.0 - step(0.5, a))) * COLOR;\n}"







		var mat: = ShaderMaterial.new()
		mat.shader = _sh
		material = mat

	func _draw() -> void :
		if statue._tex == null:
			return
		var k: = 0.9 if statue.hall.calm else 0.78 + 0.22 * sin(statue.hall.t * 2.4)
		draw_texture_rect(statue._tex, statue._rect, false, Color(1, 1, 1, k))





class Gauge extends Control:
	const HEIGHT: = 92.0
	const HEIGHT_COMPACT: = 64.0
	var hall: Hall
	var compact: = false
	var _total: = 0.0
	var _top: = 1.0
	var _name: = ""
	var _num: = ""
	var _of: = ""
	var _next: = ""
	var _marks: Array = []
	var _shade: Texture2D
	static var _diamond: = PackedVector2Array([Vector2(0, -10), Vector2(8, 0), Vector2(0, 10), Vector2(-8, 0)])
	static var _diamond_ring: = PackedVector2Array([Vector2(0, -10), Vector2(8, 0), Vector2(0, 10), Vector2(-8, 0), Vector2(0, -10)])

	func height() -> float:
		return HEIGHT_COMPACT if compact else HEIGHT

	func _ready() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_shade = RoAssets.radial(Color.BLACK, 64)
		_total = Einherjar.total()
		_top = maxf(1.0, Einherjar.total_max())
		_name = TranslationServer.translate("Nivel del Salón")
		_num = Einherjar.num(_total)
		_of = " / " + Einherjar.num(_top)
		var goal: = 0
		for gv in GameData.EINHERJAR_TITLE_GOALS:
			_marks.append([int(gv), str(int(gv))])
			if _total + 0.0001 < float(gv) and goal == 0:
				goal = int(gv)
		_next = TranslationServer.translate("Todos los títulos del Salón conseguidos")
		for id in GameData.TITLES:
			if goal > 0 and str(GameData.TITLES[id].get("check", "")) == "einherjar" and not GameData.TITLES[id].has("class")\
			and int(GameData.TITLES[id].goal) == goal:
				_next = TranslationServer.translate("Próximo título: «%s» a %s") % [TranslationServer.translate(str(GameData.TITLES[id].name)), 
					str(goal)]

	func _draw() -> void :
		var w: = size.x
		var h: = height()
		var ft: = Art._font(true)
		var fb: = Art._font(false)
		var up: = 1 if hall.touch else 0

		draw_texture_rect(_shade, Rect2(Vector2(-80, -40), Vector2(w + 160, h + 70)), false, Color(1, 1, 1, 0.6))
		var fs1: = UiKit.text_size(14 + up, 1.15)
		var fs2: = UiKit.text_size(24, 1.1)
		var fs3: = UiKit.text_size(12 + up, 1.15)
		var fs4: = UiKit.text_size(13 + up, 1.15)
		var w1: = ft.get_string_size(_name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs1).x
		var w2: = ft.get_string_size(_num, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x
		var w3: = fb.get_string_size(_of, HORIZONTAL_ALIGNMENT_LEFT, -1, fs1).x
		var lw2: = fb.get_string_size(_next, HORIZONTAL_ALIGNMENT_LEFT, -1, fs4).x
		var base: = 26.0
		var x: = 10.0 if compact else (w - (w1 + 12.0 + w2 + w3)) * 0.5
		_txt(ft, Vector2(x, base - 2.0), _name, fs1, GILT)
		_txt(ft, Vector2(x + w1 + 12.0, base), _num, fs2, INK)
		_txt(fb, Vector2(x + w1 + 12.0 + w2, base), _of, fs1, INK_DIM)
		if compact:
			_txt(fb, Vector2(w - 10.0 - lw2, base - 2.0), _next, fs4, INK_DIM)
		else:
			_txt(fb, Vector2((w - lw2) * 0.5, h - 4.0), _next, fs4, INK_DIM)

		var bar: = Rect2(10.0, 38.0, w - 20.0, 12.0)
		draw_rect(bar.grow(2.0), Color(0.78, 0.6, 0.3, 0.55), false, 1.0, true)
		draw_rect(bar, Color(0.03, 0.02, 0.02, 0.85))
		var k: = clampf(_total / _top, 0.0, 1.0)
		if k > 0.0:
			var fill: = Rect2(bar.position, Vector2(bar.size.x * k, bar.size.y))
			draw_rect(fill, Color(0.86, 0.6, 0.18))
			draw_rect(Rect2(fill.position, Vector2(fill.size.x, 4.0)), Color(1.0, 0.86, 0.5, 0.8))
			if not hall.calm:
				var gx: = fposmod(hall.t * 0.25, 1.4) * bar.size.x * k
				if gx < fill.size.x:
					draw_rect(Rect2(bar.position + Vector2(gx, 0), Vector2(minf(10.0, fill.size.x - gx), bar.size.y)), Color(1, 1, 0.9, 0.35))

		for mk in _marks:
			var reached: = _total + 0.0001 >= float(mk[0])
			var mx: = bar.position.x + bar.size.x * clampf(float(mk[0]) / _top, 0.0, 1.0)
			draw_set_transform(Vector2(mx, bar.get_center().y))
			draw_colored_polygon(_diamond, Color(1.0, 0.84, 0.4) if reached else Color(0.16, 0.12, 0.1))
			draw_polyline(_diamond_ring, Color(1.0, 0.95, 0.75) if reached else Color(0.78, 0.6, 0.3), 1.5, true)
			draw_set_transform(Vector2.ZERO)
			var lab: String = mk[1]
			var lw: = fb.get_string_size(lab, HORIZONTAL_ALIGNMENT_LEFT, -1, fs3).x
			_txt(fb, Vector2(clampf(mx - lw * 0.5, 0.0, w - lw), bar.end.y + 6.0 + fs3), lab, fs3, GILT if reached else INK_DIM)

	func _process(_delta: float) -> void :
		if not hall.calm:
			queue_redraw()

	func _txt(font: Font, p: Vector2, s: String, fs: int, c: Color) -> void :
		draw_string_outline(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, OUTLINE)
		draw_string(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)




class RankTrack extends Control:
	var prog: = 0.0

	func _ready() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void :
		var top: = float(GameData.EINHERJAR_MAX)
		var n: = Einherjar.rank_max()
		var x0: = 10.0
		var x1: = size.x - 12.0
		var y: = 11.0
		draw_line(Vector2(x0, y), Vector2(x1, y), Color(0.25, 0.2, 0.16), 6.0, true)
		var k: = clampf(prog / top, 0.0, 1.0)
		if k > 0.0:
			draw_line(Vector2(x0, y), Vector2(lerpf(x0, x1, k), y), Color(0.9, 0.66, 0.24), 6.0, true)
		var font: = Art._font(true)
		var fs: = UiKit.text_size(12, 1.15)
		for r in range(1, n + 1):
			var x: = lerpf(x0, x1, float(r) / float(n))
			var reached: = Einherjar.rank(prog) >= r
			var col: = Art.rank_color(r)
			draw_circle(Vector2(x, y), 8.0, Color(0.1, 0.08, 0.07))
			draw_circle(Vector2(x, y), 6.0, col if reached else Color(0.22, 0.19, 0.17))
			draw_arc(Vector2(x, y), 8.0, 0.0, TAU, 20, col.lightened(0.3) if reached else Color(0.5, 0.42, 0.32), 1.5, true)
			var s: = Einherjar.roman(r)
			var tw: = font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var p: = Vector2(x - tw * 0.5, y + 12.0 + fs)
			draw_string_outline(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, OUTLINE)
			draw_string(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col.lightened(0.2) if reached else Color(0.6, 0.54, 0.46))











static func end_line(m, got: Dictionary) -> Control:
	var cid: = str(got.get("cid", ""))
	var to: = float(got.get("to", 0.0))
	var rank_to: = int(got.get("rank_to", 0))
	var banner: = Banner.new()
	banner.ranked = true
	banner.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var sb: = UiKit.panel_box(Color(1.0, 0.96, 0.82), GOLD, 10, 2)
	sb.shadow_size = 0
	sb.content_margin_left = 12
	sb.content_margin_right = 14
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	banner.add_theme_stylebox_override("panel", sb)
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(row)


	var pic: = UiKit.icon_rect(job_icon(cid), 50)
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(pic)
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(v)
	var cname: = Einherjar.name_of_class(cid)
	var head: String = TranslationServer.translate("Einherjar de %s: rango %s") % [cname, Einherjar.roman(rank_to)]
	v.add_child(m._ro_text(head, 14, GOLD_INK, true))
	var rlv: = int(got.get("rlv", 0))
	var line: = TranslationServer.translate("%s para todos tus héroes  ·  %s") % [Einherjar.bonus_text(cid, to), 
		GameData.rebirth_name(rlv) if rlv > 0 else TranslationServer.translate("Salón de los Einherjar")]
	v.add_child(m._ro_text(line, 11, Color(0.1, 0.45, 0.2), true))

	var tid: = Einherjar.class_title(cid)
	if rank_to >= Einherjar.rank_max() and tid != "":
		v.add_child(m._ro_text(TranslationServer.translate("Nuevo título: «%s»") % TranslationServer.translate(str(GameData.TITLES[tid].name)), 
			11, Color(0.55, 0.32, 0.0), true))
	var badge: Label = m._ro_text(Einherjar.roman(rank_to), 24, GOLD_INK, true)
	badge.add_theme_color_override("font_outline_color", Color(1.0, 0.93, 0.6))
	badge.add_theme_constant_override("outline_size", 4)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(badge)
	var w = m.world
	banner.ready.connect( func():
		if w != null and is_instance_valid(w):
			w.play_sound("job_levelup", 0.0, -3.0)
			w.get_tree().create_timer(0.35, true, false, true).timeout.connect( func():
				if is_instance_valid(w):
					w.play_sound("blessing", 0.0, -6.0)))
	return banner




static func popup(m, got: Dictionary) -> void :
	if got.is_empty() or m == null:
		return
	var holder: = CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	var layer: = CanvasLayer.new()
	layer.layer = 40
	m.add_child(layer)
	var box: = Control.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(box)
	holder.anchor_left = 0.0
	holder.anchor_right = 1.0
	holder.offset_left = 0.0
	holder.offset_right = 0.0
	holder.offset_top = 96.0
	box.add_child(holder)
	holder.add_child(end_line(m, got))
	var tw: = holder.create_tween()
	tw.tween_interval(5.5)
	tw.tween_property(holder, "modulate:a", 0.0, 0.8)
	tw.tween_callback(layer.queue_free)




class Banner extends PanelContainer:
	var ranked: = false
	var _t: = 0.0

	func _ready() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		pivot_offset = size * 0.5
		resized.connect( func(): pivot_offset = size * 0.5)
		scale = Vector2(0.6, 0.6)
		modulate.a = 0.0
		var tw: = create_tween()
		tw.tween_property(self, "modulate:a", 1.0, 0.18)
		tw.parallel().tween_property(self, "scale", Vector2.ONE, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _process(delta: float) -> void :
		_t += delta
		if _t < 4.0:
			queue_redraw()

	func _draw() -> void :
		var life: = 4.0
		if _t >= life:
			return

		var sweeps: = 2 if ranked else 1
		var u: = fmod(_t * 0.9, 1.6) - 0.3
		if _t * 0.9 < 1.6 * sweeps:
			var x: = u * size.x
			var band: = 26.0
			for i in 6:
				var a: = 0.22 * (1.0 - absf(i - 2.5) / 3.0)
				draw_rect(Rect2(Vector2(x + (i - 3) * band / 6.0, 2.0), Vector2(band / 6.0, size.y - 4.0)).intersection(Rect2(Vector2(2, 2), size - Vector2(4, 4))), 
					Color(1.0, 1.0, 0.9, a))

		var n: = 14 if ranked else 8
		for i in n:
			var seed: = float(i) * 1.618
			var start: = fmod(seed * 0.37, 0.9)
			var k: = (_t - start) / 1.4
			if k < 0.0 or k > 1.0:
				continue
			var px: = size.x * fmod(seed * 0.611, 1.0)
			var py: = size.y - k * (size.y + 18.0)
			var r: = (2.4 if ranked else 1.8) * (1.0 - k)
			draw_circle(Vector2(px, py), r * 2.0, Color(1.0, 0.85, 0.3, 0.25 * (1.0 - k)))
			draw_circle(Vector2(px, py), r, Color(1.0, 0.95, 0.6, 0.9 * (1.0 - k)))
