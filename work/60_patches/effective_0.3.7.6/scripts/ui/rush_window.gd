extends RefCounted








const ORANGE: = Color(0.95, 0.45, 0.15)
const INK: = Color(0.28, 0.29, 0.38)
const W: = 880.0



static func week_now() -> String:
	return Player.iso_week(int(Time.get_unix_time_from_system()))


static func show(m, class_id: String, board: = {}) -> void :
	var world = m.world
	if world.in_party():
		m.show_npc_line("nearQ", "npc_teleporter", TranslationServer.translate("El Rush de MVP se enfrenta solo. Sal del grupo para entrar."))
		return
	if not Save.hell10_done():
		m.show_npc_line("nearQ", "npc_teleporter", TranslationServer.translate("Vence a un MVP en Infierno 10 para abrirlo."))
		return
	m._mode = "rush"
	var week: = week_now()
	var lineup: = GameData.rush_lineup(week)
	var body: VBoxContainer = m._ro_screen(TranslationServer.translate("nearQ  ·  Rush de MVP"), W)
	body.add_child(m._npc_header("npc_teleporter", "nearQ", TranslationServer.translate("«Los MVP de esta semana te esperan uno tras otro. Cuanto más rápido caen, más alto saltas. ¿Hasta dónde llega tu build?»"), 660))
	var banner: = _banner(m, week, lineup, board)
	body.add_child(banner)
	var lower: = HBoxContainer.new()
	lower.add_theme_constant_override("separation", 12)
	body.add_child(lower)
	var left: = VBoxContainer.new()
	left.add_theme_constant_override("separation", 6)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lower.add_child(left)

	left.add_child(_rules())
	left.add_child(m._ro_text(TranslationServer.translate("Elige una build"), 12, Color(0.12, 0.25, 0.75), true))
	var builds: = Save.tower_builds()
	var first: Button = null
	if builds.is_empty():
		var none: Label = m._ro_text(TranslationServer.translate("Todavía no tienes builds. Juega una partida normal y termínala con tu héroe en Nv %d o más: se guarda sola como build.") % GameData.TOWER_BUILD_MIN_LEVEL, 11, UiKit.MUTED)
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.custom_minimum_size.x = 460
		left.add_child(none)
	else:
		var scroll: = ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.custom_minimum_size = Vector2(470, 232)
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		left.add_child(scroll)
		var list: = VBoxContainer.new()
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_theme_constant_override("separation", 3)
		scroll.add_child(list)



		for i in builds.size():
			var bi: = i
			var row: Control = m._festival_build_row(builds[i], func():
				m.show_loading( func(): world.start_boss_rush(bi), [GameData.WB_ARENA]), TranslationServer.translate("Jugar"))
			list.add_child(row)
			if first == null:
				first = _first_button(row)

	left.add_child(_prizes(m))
	var right: = VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	lower.add_child(right)
	right.add_child(_ranking(m, class_id))
	var footer: = HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	body.add_child(footer)
	var back: Button = m._ro_button(TranslationServer.translate("Volver"), func(): m.show_teleporter(class_id))
	footer.add_child(back)
	(first if first != null else back).grab_focus.call_deferred()




	if board.is_empty():
		var banner_ref: WeakRef = weakref(banner)
		world.board.rush_board( func(d: Dictionary):
			var old_banner: Control = banner_ref.get_ref()
			if m._mode != "rush" or d.is_empty() or old_banner == null:
				return
			_swap(old_banner, _banner(m, week, lineup, d))


			m._ro_placed_root = null



			m._layout_ro_window.call_deferred())



static func _swap(old: Control, fresh: Control) -> void :
	var parent: = old.get_parent()
	var at: = old.get_index()
	parent.remove_child(old)
	old.queue_free()
	parent.add_child(fresh)
	parent.move_child(fresh, at)



static func _first_button(c: Node) -> Button:
	if c is Button:
		return c
	for k in c.get_children():
		var b: = _first_button(k)
		if b != null:
			return b
	return null



static func _banner(m, week: String, lineup: Array, board: Dictionary) -> Control:
	var box: = PanelContainer.new()
	var sb: = UiKit.panel_box(Color(0.1, 0.05, 0.05, 0.97), ORANGE, 12, 2)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	sb.shadow_color = Color(ORANGE, 0.3)
	sb.shadow_size = 7
	box.add_theme_stylebox_override("panel", sb)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	box.add_child(col)
	var top: = HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	col.add_child(top)
	var title: = UiKit.label(TranslationServer.translate("Rush de MVP").to_upper(), 26, Color(1.0, 0.78, 0.35), true)
	title.add_theme_constant_override("outline_size", 6)
	title.add_theme_color_override("font_outline_color", Color(0.3, 0.08, 0.0, 0.9))
	top.add_child(title)
	var sub: = VBoxContainer.new()
	sub.add_theme_constant_override("separation", 0)
	sub.alignment = BoxContainer.ALIGNMENT_CENTER
	sub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sub)
	var wb_script: GDScript = load("res://scripts/core/world_boss.gd")
	var ends: = int(board.get("ends", 0)) - int(board.get("now", 0))
	sub.add_child(UiKit.label(TranslationServer.translate("Semana %s") % week + ("  ·  " + TranslationServer.translate("cierra en %s") % wb_script.time_left(ends) if ends > 0 else ""), 12, Color(0.95, 0.85, 0.75)))
	sub.add_child(UiKit.label(TranslationServer.translate("%d MVP en orden, una y otra vez, cada nivel más fuerte") % lineup.size(), 11, Color(0.8, 0.75, 0.75)))
	var best: = Save.rush_best(week)
	if best > 0:
		var bl: = UiKit.label(TranslationServer.translate("Tu récord: Nv %d") % best, 15, Color(1.0, 0.9, 0.55), true)
		bl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(bl)
	var strip: = HBoxContainer.new()
	strip.add_theme_constant_override("separation", 6)
	strip.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(strip)
	for i in lineup.size():
		strip.add_child(_mvp_cell(str(lineup[i]), i + 1, wb_script))
	return box


static func _mvp_cell(id: String, n: int, wb_script: GDScript) -> Control:
	var cell: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	var col: Color = GameData.RAIDS.get(id, {}).get("color", ORANGE)
	sb.bg_color = Color(0.16, 0.1, 0.12)
	sb.border_color = Color(col, 0.9)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(2)
	cell.add_theme_stylebox_override("panel", sb)
	cell.tooltip_text = "%d. %s" % [n, TranslationServer.translate(str(GameData.MONSTERS.get(id, {}).get("name", id)))]
	var art: = Control.new()
	art.custom_minimum_size = Vector2(86, 86)
	art.clip_contents = true
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(art)
	var g: = Gradient.new()
	g.set_color(0, Color(col, 0.0))
	g.set_color(1, Color(col, 0.45))
	var gt: = GradientTexture2D.new()
	gt.gradient = g
	gt.fill_to = Vector2(0, 1)
	gt.width = 4
	gt.height = 32
	var glow: = TextureRect.new()
	glow.texture = gt
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.size = Vector2(86, 86)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.add_child(glow)
	var tex: Texture2D = wb_script.boss_picture(id)
	if tex != null:
		var pic: = TextureRect.new()
		pic.texture = tex
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pic.position = Vector2(3, 2)
		pic.size = Vector2(80, 76)
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.add_child(pic)
	var num: = UiKit.label(str(n), 13, Color(1.0, 0.92, 0.7), true)
	num.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	num.add_theme_constant_override("outline_size", 4)
	num.position = Vector2(5, 1)
	art.add_child(num)
	return cell



static func _rules() -> Control:
	var row: = VBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	var rules: = [
		[TranslationServer.translate("Mata rápido, salta alto"), TranslationServer.translate("Cuanto antes cae un MVP, más niveles saltas: tu build siempre pelea a su altura.")], 
		[TranslationServer.translate("%d segundos por MVP") % roundi(GameData.RUSH_LIMIT), TranslationServer.translate("Después se pone furioso, y %d segundos más tarde empieza su juicio: daño que no se esquiva, cada vez más fuerte, hasta que caiga uno de los dos.") % roundi(GameData.RUSH_JUDGE)], 
		[TranslationServer.translate("Juega y decide al final"), TranslationServer.translate("Juega gratis las veces que quieras. Al caer eliges: rankear gasta tu build y entra al ranking de la semana (premios, una vez por semana); si no, tu build sigue guardada.")], 
	]
	for r in rules:
		var card: = PanelContainer.new()
		var sb: = UiKit.panel_box(Color(1.0, 0.97, 0.93), Color(0.92, 0.7, 0.5), 9, 1)
		sb.shadow_size = 0
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 4
		sb.content_margin_bottom = 5
		card.add_theme_stylebox_override("panel", sb)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var v: = VBoxContainer.new()
		v.add_theme_constant_override("separation", 0)
		card.add_child(v)
		var head: = HBoxContainer.new()
		head.add_theme_constant_override("separation", 6)
		head.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(head)
		head.add_child(UiKit.label(str(r[0]), 12, Color(0.7, 0.3, 0.05), true))
		var d: = UiKit.label(str(r[1]), 10, INK)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size.x = 440
		v.add_child(d)



		if r == rules[1]:
			var more: = UiKit.label(TranslationServer.translate("¿Qué es el juicio?"), 10, Color(0.55, 0.3, 0.8), true)
			more.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			head.add_child(more)
			card.mouse_filter = Control.MOUSE_FILTER_STOP
			card.mouse_default_cursor_shape = Control.CURSOR_HELP
			card.set_meta("hover", judge_hover())
		row.add_child(card)
	return row




static func judge_hover() -> Dictionary:
	var steps: Array[String] = []
	for i in 5:
		steps.append("%d%%" % roundi(100.0 * GameData.RUSH_JUDGE_PCT * pow(GameData.RUSH_JUDGE_GROW, i)))
	var desc: = TranslationServer.translate("A los %d s el MVP se pone furioso: pega x%s, va un %d%% más rápido y lanza sus mecánicas el doble de seguido.")\
	%[roundi(GameData.RUSH_LIMIT), str(GameData.RUSH_FURY_DMG), roundi((GameData.RUSH_FURY_SPEED - 1.0) * 100.0)]
	desc += "\n" + TranslationServer.translate("%d s después empieza su juicio: cada %d s cae un rayo sobre ti, estés donde estés. No se esquiva; un círculo rojo lo avisa justo antes.")\
	%[roundi(GameData.RUSH_JUDGE), roundi(GameData.RUSH_JUDGE_EVERY)]
	desc += "\n" + TranslationServer.translate("El primero quita el %s de tu vida máxima y cada uno pega más que el anterior (%s...). Derrótalo antes de que te gane.")\
	%[steps[0], ", ".join(steps)]
	return {"title": TranslationServer.translate("Furioso y juicio"), "color": Color(1.0, 0.35, 0.3), "desc": desc}




static var _job: = ""
static var _job_dir: = 0
const JobBoard = preload("res://scripts/ui/job_board.gd")
const TouchScroll: = preload("res://scripts/ui/touch_scroll.gd")
const MEDALS: = [Color(0.95, 0.72, 0.15), Color(0.68, 0.72, 0.8), Color(0.78, 0.5, 0.28)]










static func _ranking(m, class_id: String, stage: = GameData.RUSH_STAGE, row_fn: = Callable(), champ: = "rush_champ") -> Control:
	var panel: = PanelContainer.new()
	var sb: = UiKit.panel_box(Color(0.99, 0.97, 0.95), Color(0.9, 0.6, 0.4), 10, 1)
	sb.set_content_margin_all(8)
	sb.shadow_size = 3
	sb.shadow_color = Color(0.4, 0.2, 0.1, 0.15)
	panel.add_theme_stylebox_override("panel", sb)
	panel.custom_minimum_size = Vector2(360, 0)
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 5)
	panel.add_child(col)
	_fill_ranking(m, class_id, col, stage, row_fn, champ)
	return panel


static func _fill_ranking(m, class_id: String, col: VBoxContainer, stage: = GameData.RUSH_STAGE, row_fn: = Callable(), champ: = "rush_champ") -> void :
	for c in col.get_children():
		c.queue_free()
	if _job == "" or not JobBoard.valid(_job):
		_job = JobBoard.default_for(class_id) if GameData.CLASSES.has(class_id) else JobBoard.ALL
	if not JobBoard.valid(_job):
		_job = JobBoard.ALL
	var keys: = JobBoard.keys()
	var cid: = _job
	var dir: = _job_dir
	_job_dir = 0
	var head: = HBoxContainer.new()
	col.add_child(head)
	var ht: Label = m._ro_text(TranslationServer.translate("Ranking de la semana"), 12, Color(0.6, 0.25, 0.05), true)
	ht.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(ht)
	var days: Label = m._ro_text("", 10, UiKit.MUTED)
	head.add_child(days)
	var step: = func(d: int):
		_job = str(keys[posmod(keys.find(_job) + d, keys.size())])
		_job_dir = d
		m.ui_click()
		_fill_ranking(m, class_id, col, stage, row_fn, champ)
	var open: = func():
		if m._root == null or m._root.find_child("JobPicker", false, false) != null:
			return
		m.ui_click()
		JobBoard.picker(m._root, _job, func(key: String):
			if key != _job and is_instance_valid(col):
				_job_dir = 1 if keys.find(key) > keys.find(_job) else -1
				_job = key
				_fill_ranking(m, class_id, col, stage, row_fn, champ), m.ui_click)
	col.add_child(JobBoard.selector(cid, step, open, dir, false))
	var mine_box: = VBoxContainer.new()
	col.add_child(mine_box)
	var scroll: = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size.y = 240
	col.add_child(scroll)
	var list: = VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var foot: = VBoxContainer.new()
	foot.add_theme_constant_override("separation", 3)
	col.add_child(foot)
	var wait: Label = m._ro_text(TranslationServer.translate("Cargando récords..."), 11, UiKit.MUTED)
	list.add_child(wait)
	m.world.board.board(cid, stage, func(d: Dictionary):
		if not is_instance_valid(list):
			return
		for box in [list, mine_box, foot]:
			for c in box.get_children():
				c.queue_free()
		if d.is_empty():

			var off: Label = m._ro_text(Leaderboard.offline_text(TranslationServer.translate("Sin conexión: los récords no se pueden ver ahora.")), 11, UiKit.MUTED)
			off.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			off.custom_minimum_size.x = 260
			list.add_child(off)
			return
		var top: Array = d.get("top", [])
		mine_box.add_child(_standing(m, d, stage))
		if top.is_empty():
			var none: Label = m._ro_text(TranslationServer.translate("Nadie todavía esta semana con este oficio. ¡Sé el primero!") if cid != JobBoard.ALL\
			else TranslationServer.translate("Nadie todavía esta semana. ¡Sé el primero!"), 11, UiKit.MUTED)
			none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			list.add_child(none)
		var rows: Array = []
		for r in top:
			var row: Control = row_fn.call(m, r, cid == JobBoard.ALL) if row_fn.is_valid() else _row(m, r, cid == JobBoard.ALL)
			list.add_child(row)
			rows.append(row)
		var me = d.get("me")
		if me is Dictionary and not top.any( func(r): return bool(r.get("me", false))):
			foot.add_child(UiKit.label(TranslationServer.translate("Tu mejor marca"), 10, UiKit.MUTED, true))
			var mine: = (me as Dictionary).duplicate()
			var mcls: = str(mine.get("class", JobBoard.class_of(cid)))
			mine["name"] = Save.char_name(mcls if GameData.CLASSES.has(mcls) else class_id)
			mine["tag"] = Leaderboard.tag()
			mine["me"] = true
			var mr: Control = row_fn.call(m, mine, cid == JobBoard.ALL) if row_fn.is_valid() else _row(m, mine, cid == JobBoard.ALL)
			foot.add_child(mr)
			rows.append(mr)
		var total: = int(d.get("total", 0))
		var n: = UiKit.label(TranslationServer.translate_plural("%d jugador", "%d jugadores", total) % total, 10, UiKit.MUTED)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		foot.add_child(n)

		var prize: Label = m._ro_text(TranslationServer.translate("El primero de cada clase al terminar la semana gana el título «%s» (+5%% de botín) durante la semana siguiente.") % TranslationServer.translate(str(GameData.TITLES[champ].name)), 
			10, Color(0.62, 0.38, 0.0), true)
		prize.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		prize.custom_minimum_size.x = 330
		foot.add_child(prize)
		if is_instance_valid(days):
			var dl: = int(d.get("days_left", 0))
			days.text = TranslationServer.translate_plural("Se reinicia en %d día", "Se reinicia en %d días", dl) % dl
		JobBoard.reveal(rows, dir), 50)



static func _standing(m, d: Dictionary, stage: = GameData.RUSH_STAGE) -> Control:
	var me = d.get("me")
	var total: = int(d.get("total", 0))
	var box: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.95, 0.78)
	sb.border_color = Color(0.88, 0.62, 0.12)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	box.add_theme_stylebox_override("panel", sb)
	var text: = TranslationServer.translate("Aún no estás en este ranking: juega una ranked para entrar.") if stage == GameData.RUSH_STAGE else TranslationServer.translate("Aún no estás en este ranking: juega una Horda para entrar.")
	if me is Dictionary:
		var rank: = int(me.get("rank", 0))
		text = TranslationServer.translate("Tú: #1 de %d  ·  ¡vas primero!") % total if rank <= 1\
		else TranslationServer.translate("Tú: #%d de %d") % [rank, total]
	var l: Label = m._ro_text(text, 11, Color(0.5, 0.3, 0.0), true)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(l)
	return box







static func _row(m, r: Dictionary, show_class: bool, right: = "", bits_in: Array[String] = []) -> Control:
	var rank: = int(r.get("rank", 0))
	var mine: = bool(r.get("me", false))
	var box: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.95, 0.78) if mine else Color(0.96, 0.97, 1.0)
	sb.border_color = Color(0.88, 0.62, 0.12) if mine else (Color(MEDALS[rank - 1], 0.8) if rank >= 1 and rank <= 3 else Color(0.84, 0.86, 0.93))
	sb.set_border_width_all(2 if mine else 1)
	sb.border_width_left = 4 if rank >= 1 and rank <= 3 else sb.border_width_left
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 6
	sb.content_margin_right = 7
	sb.content_margin_top = 3
	sb.content_margin_bottom = 4
	box.add_theme_stylebox_override("panel", sb)
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(row)
	var badge: = PanelContainer.new()
	var bb: = StyleBoxFlat.new()
	bb.bg_color = MEDALS[rank - 1] if rank >= 1 and rank <= 3 else Color(0.86, 0.88, 0.94)
	bb.set_corner_radius_all(11)
	bb.border_color = bb.bg_color.darkened(0.35)
	bb.set_border_width_all(1)
	badge.add_theme_stylebox_override("panel", bb)
	badge.custom_minimum_size = Vector2(22, 22)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var n: = UiKit.label("%d" % rank, 11, Color.WHITE if rank <= 3 else UiKit.TEXT, true)
	if rank <= 3:
		n.add_theme_color_override("font_outline_color", bb.border_color)
		n.add_theme_constant_override("outline_size", 3)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(n)
	row.add_child(badge)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", -2)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(col)
	var top: = HBoxContainer.new()
	top.add_theme_constant_override("separation", 4)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	var titles = m.world.titles if m.world != null else null
	var sup: = str(r.get("sup", ""))
	var supporter: bool = sup != "" and titles != null
	var who: = UiKit.label(str(r.get("name", "")), 12, titles.support_color(sup, false) if supporter else UiKit.TEXT, true)
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if supporter and r.get("sup_i", true) != false:
		top.add_child(titles.support_badge(sup, 20.0))
	if rank == 1:
		var crown: = UiKit.label("♛", 13, MEDALS[0], true)
		crown.add_theme_color_override("font_outline_color", Color(0.45, 0.28, 0.0))
		crown.add_theme_constant_override("outline_size", 3)
		top.add_child(crown)
	var name_w: float = who.get_theme_font("font").get_string_size(who.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	who.custom_minimum_size.x = minf(ceilf(name_w) + 2.0, 110.0)
	UiKit.fit_dots(who)
	top.add_child(who)
	top.add_child(UiKit.label(str(r.get("tag", "")), 9, UiKit.MUTED))

	var cls: = str(r.get("class", ""))
	var champ: = JobBoard.champ_of(Leaderboard.board_of(cls, str(r.get("job", ""))))
	var shown_title: = champ if bool(r.get("champ", false)) and champ != "" else str(r.get("title", ""))
	if GameData.TITLES.has(shown_title) and titles != null:
		var tgap: = MarginContainer.new()
		tgap.add_theme_constant_override("margin_left", 4)
		tgap.add_theme_constant_override("margin_right", 6)
		tgap.add_theme_constant_override("margin_top", 2)
		tgap.add_theme_constant_override("margin_bottom", 2)
		tgap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tgap.add_child(titles.chip(shown_title, 9))
		top.add_child(tgap)
	var level: = int(r.get("danger", 0))
	var big: = right if right != "" else TranslationServer.translate("Nv %d") % level
	top.add_child(UiKit.label(big, 13, Color(0.75, 0.35, 0.05), true))
	var bits: Array[String] = bits_in.duplicate()
	var t: = float(r.get("time", 0))
	var at: = int(r.get("at", 0))
	if bits_in.is_empty():
		if show_class and GameData.CLASSES.has(cls):
			var jk: = str(r.get("job", ""))
			bits.append(JobBoard.name_of(jk) if JobBoard.valid(jk) else TranslationServer.translate(str(GameData.CLASSES[cls].name)))
		bits.append(TranslationServer.translate("Tiempo %s") % UiKit.time_text(t))
		var fights: = int(r.get("mvps", 0))
		bits.append(TranslationServer.translate_plural("%d MVP", "%d MVPs", fights) % fights)
		if at > 0:
			bits.append(m._record_when(at, false))
	var stats: = UiKit.label(" · ".join(bits), 10, UiKit.MUTED)

	UiKit.fit_dots(stats)
	col.add_child(stats)
	box.tooltip_text = "%s %s\n%s · %s" % [str(r.get("name", "")), str(r.get("tag", "")), big, " · ".join(bits)]\
	+ ("\n" + m._record_when(at, true) if at > 0 else "") + "\n" + TranslationServer.translate("Clic: ver su personaje")


	box.mouse_filter = Control.MOUSE_FILTER_STOP
	box.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var line: = "#%d  ·  %s  ·  %s" % [rank, big, UiKit.time_text(t)] if right == "" else "#%d  ·  %s" % [rank, big]
	var touch: = MouseWalk.touch()
	box.gui_input.connect( func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed != touch\
		and not (touch and TouchScroll.dragged):
			m._wb_look(r, line))
	return box



static func _prizes(m) -> Control:
	var panel: = PanelContainer.new()
	var sb: = UiKit.panel_box(Color(1.0, 0.98, 0.9), Color(0.85, 0.7, 0.3), 10, 1)
	sb.set_content_margin_all(8)
	sb.shadow_size = 0
	panel.add_theme_stylebox_override("panel", sb)
	panel.custom_minimum_size = Vector2(300, 0)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	panel.add_child(col)
	col.add_child(m._ro_text(TranslationServer.translate("Premios en ranked"), 12, Color(0.55, 0.35, 0.0), true))
	for lv in [25, 50, GameData.RUSH_KNEE, GameData.RUSH_KNEE + 50]:
		var p: = GameData.rush_points(lv)
		var line: = HBoxContainer.new()
		line.add_theme_constant_override("separation", 6)
		col.add_child(line)
		var l: Label = m._ro_text(TranslationServer.translate("Nv %d") % lv, 11, Color(0.75, 0.35, 0.05), true)
		l.custom_minimum_size.x = 52
		line.add_child(l)

		var parts: = ["%s z" % Leaderboard.big_text(snappedf(p * float(GameData.RUSH_PRIZE.zeny), 100000.0))]
		parts.append(TranslationServer.translate("%d Oridecon y Elunium") % int(snappedf(p * float(GameData.RUSH_PRIZE.ore), 5.0)))
		var cards: = floori(p / GameData.RUSH_CARD_EVERY)
		if cards > 0:
			parts.append(TranslationServer.translate("%d cartas MVP") % cards if cards > 1 else TranslationServer.translate("1 carta MVP"))
		var tears: = floori(p * float(GameData.RUSH_PRIZE.tears) + 0.0001)
		if tears > 0:
			parts.append(TranslationServer.translate("%d Lágrimas de Hel") % tears if tears > 1 else TranslationServer.translate("%d Lágrima de Hel") % tears)
		var d: Label = m._ro_text("  ·  ".join(parts), 10, INK)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(d)
	var hint: Label = m._ro_text(TranslationServer.translate("Y Oridecon y Elunium enriquecidos, HD, Polvo de estrella, Lágrimas de Hel y Poring Coins. Una vez por semana: tu mejor nivel en ranked (si lo superas, cobras la diferencia). Pasado el Nv %d, cada nivel da menos.") % GameData.RUSH_KNEE, 10, UiKit.MUTED)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size.x = 280
	col.add_child(hint)
	var had: = paid_level(week_now())
	if had > 0:
		col.add_child(m._ro_text(TranslationServer.translate("Esta semana ya cobraste hasta el Nv %d.") % had, 10, Color(0.12, 0.45, 0.2), true))
	return panel




static func result(m, res: Dictionary) -> void :
	var world = m.world
	if world == null or not world.running:
		return
	m._mode = "festival_result"
	var col: VBoxContainer = m._screen(TranslationServer.translate("Rush de MVP"), "")
	col.custom_minimum_size.x = 480
	col.add_theme_constant_override("separation", 6)
	var level: = int(res.get("level", 0))
	var head: = UiKit.label(str(res.get("word", "")), 14, UiKit.MUTED, true)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(head)

	var big: = UiKit.label(TranslationServer.translate("Nv %d") % level, 40, Color(0.85, 0.4, 0.1), true) if level > 0\
	else UiKit.label(TranslationServer.translate("Ningún MVP derrotado"), 24, Color(0.85, 0.4, 0.1), true)
	big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(big)
	var secs: = int(res.get("time", 0))
	var line: = TranslationServer.translate("%d MVP derrotados  ·  %d:%02d") % [int(res.get("fights", 0)), secs / 60, secs % 60] if level > 0\
	else TranslationServer.translate("Tiempo %s") % UiKit.time_text(secs)
	if int(res.get("jump", 0)) > 1:
		line += "  ·  " + TranslationServer.translate("mayor salto +%d") % int(res.jump)
	var n: = UiKit.label(line, 13, UiKit.TEXT)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(n)



	var place: = UiKit.label("", 13, Color(0.4, 0.25, 0.75), true)
	place.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	place.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	place.custom_minimum_size.x = 440
	col.add_child(place)


	var prize_box: = VBoxContainer.new()
	prize_box.add_theme_constant_override("separation", 6)
	col.add_child(prize_box)
	var row: = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	col.add_child(row)
	var go_home: = func():
		m.close()
		world.leave_training()
	var home_text: = TranslationServer.translate("Volver a %s") % Town.here_name()
	var p = world.player
	var idx: int = world.rush_index
	var why: = ""
	if level <= 0:
		why = TranslationServer.translate("Ningún MVP cayó: nada que enviar.")
	elif p == null or p.tampered or not p.stats_plausible():
		why = TranslationServer.translate("No cuenta para el ranking: se detectaron cambios en el héroe (vida o atributos editados).")
	elif world.rush_build.is_empty():
		why = TranslationServer.translate("Esta build ya no está guardada: no se puede rankear.")
	elif Leaderboard.records_off() and Leaderboard.enabled():


		why = m._records_off_text()
	if why != "":

		place.text = why
		if idx >= 0 and idx < Save.tower_builds().size():
			var again: Button = UiKit.button(TranslationServer.translate("Otra vez"), true)
			again.custom_minimum_size.x = 140
			again.pressed.connect( func(): m.show_loading( func(): world.start_boss_rush(idx), [GameData.WB_ARENA]))
			row.add_child(again)
			again.grab_focus.call_deferred()
		var back: Button = UiKit.button(home_text)
		back.custom_minimum_size.x = 160
		back.pressed.connect(go_home)
		row.add_child(back)
		if row.get_child_count() == 1:
			back.grab_focus.call_deferred()
		return
	place.text = TranslationServer.translate("¿Quieres rankear este intento? Tu build «%s» se gasta y tu Nv %d entra al ranking de la semana. Si no, la build sigue guardada.") % [str(res.get("build", "")), level]
	var rank: Button = UiKit.button(TranslationServer.translate("Rankear"), true)
	rank.custom_minimum_size.x = 140
	row.add_child(rank)
	var keep: Button = UiKit.button(TranslationServer.translate("No, volver"))
	keep.tooltip_text = TranslationServer.translate("Tu build sigue guardada; vuelves a %s.") % Town.here_name()
	keep.custom_minimum_size.x = 140
	keep.pressed.connect(go_home)
	row.add_child(keep)
	keep.grab_focus.call_deferred()
	rank.pressed.connect( func():
		m.ui_click()
		for c in row.get_children():
			c.queue_free()
		var home: Button = UiKit.button(home_text)
		home.custom_minimum_size.x = 160
		home.pressed.connect(go_home)
		row.add_child(home)
		home.grab_focus.call_deferred()
		var took: Dictionary = world.rush_spend()
		if took.is_empty():
			place.text = TranslationServer.translate("Esta build ya no está guardada: no se puede rankear.")
			return
		place.text = TranslationServer.translate("Enviando al ranking...")
		_submit(m, world, p, res, level, secs, took, place, prize_box))




static func _submit(m, world, p, res: Dictionary, level: int, secs: int, took: Dictionary, place: Label, prize_box: VBoxContainer) -> void :
	world.board.rush_submit(p.class_id, level, secs, int(res.get("fights", 1)), str(res.get("week", "")), func(d: Dictionary):


		var week: = str(res.get("week", ""))
		var before: = paid_level(week)
		var ok: = not d.is_empty() and bool(d.get("ok", false))
		var got: = pay(level, res.get("mvps", []), week) if ok else {}
		if not ok:
			world.rush_refund(took)
		if not is_instance_valid(place):
			return
		var kept: = "  " + TranslationServer.translate("Tu build sigue guardada.")
		if bool(d.get("records_off", false)):
			place.text = m._records_off_text() + kept
			return
		if d.is_empty() or bool(d.get("off", false)):
			place.text = TranslationServer.translate("Sin conexión: no se pudo enviar al ranking.") + kept
			return
		if not ok:
			place.text = (TranslationServer.translate("La semana cambió mientras jugabas: este intento no entra al ranking.") if bool(d.get("week", false)) else TranslationServer.translate("El ranking rechazó este intento.")) + kept
			return
		var txt: = TranslationServer.translate("Puesto #%d esta semana de %d jugadores") % [int(d.get("rank", 0)), int(d.get("total", 0))]
		if bool(d.get("improved", false)):
			txt = TranslationServer.translate("¡Nuevo récord!") + "  ·  " + txt
		place.text = txt
		if got.is_empty():
			var done_l: = UiKit.label(TranslationServer.translate("Ya cobraste los premios de esta semana hasta el Nv %d: supéralo en ranked para cobrar la diferencia.") % before, 12, UiKit.MUTED, true)
			done_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			done_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			done_l.custom_minimum_size.x = 440
			prize_box.add_child(done_l)
		else:
			_show_prizes(m, prize_box, got), p.record_look(), Leaderboard.job_of(p))



static func paid_level(week: String) -> int:
	var r = Save.data.get("rush_paid", {})
	if not r is Dictionary or str(r.get("week", "")) != week:
		return 0
	return int(r.get("level", 0))







static func pay(level: int, mvps: Array, week: String) -> Dictionary:
	var had: = paid_level(week)
	if level <= had:
		return {}
	var old_pts: = GameData.rush_points(had)
	var pts: = GameData.rush_points(level)
	var add: = pts - old_pts
	Save.data["rush_paid"] = {"week": week, "level": level}
	var pr: Dictionary = GameData.RUSH_PRIZE
	var roll: = func(x: float) -> int: return floori(x) + (1 if randf() < x - floorf(x) else 0)
	var got: = {}
	var ore: = roundi(pts * float(pr.ore)) - roundi(old_pts * float(pr.ore))
	got["oridecon"] = ore
	got["elunium"] = ore
	for i in roll.call(add * float(pr.enriched)):
		var k: String = ["enriched_oridecon", "enriched_elunium"].pick_random()
		got[k] = int(got.get(k, 0)) + 1
	for i in roll.call(add * float(pr.hd)):
		var k: String = ["hd_oridecon", "hd_elunium"].pick_random()
		got[k] = int(got.get(k, 0)) + 1
	var crumbs: int = roll.call(add * float(pr.star_crumb))
	if crumbs > 0:
		got["star_crumb"] = crumbs


	var tears: = floori(pts * float(pr.tears) + 0.0001) - floori(old_pts * float(pr.tears) + 0.0001)
	if tears > 0:
		got["hel_tear"] = tears
	var coins: int = roll.call(add * float(pr.coin))
	if coins > 0:
		got["poring_coin"] = coins
	var zeny: = roundi(pts * float(pr.zeny)) - roundi(old_pts * float(pr.zeny))
	Save.add_zeny(zeny)
	for id in got:
		if id == "poring_coin":
			Save.add_coins(int(got[id]))
		else:
			Save.add_material(id, int(got[id]))

	var cards: Array[String] = []
	var pool: = mvps.filter( func(x): return GameData.CARDS.has(str(GameData.MONSTERS.get(str(x), {}).get("card", ""))))
	for i in floori(pts / GameData.RUSH_CARD_EVERY) - floori(old_pts / GameData.RUSH_CARD_EVERY):
		if pool.is_empty():
			break
		var c: = str(GameData.MONSTERS[str(pool.pick_random())].card)
		Save.add_card(c)
		cards.append(c)
	Save.mark_dirty()
	Save.flush()
	got["zeny"] = zeny
	got["cards"] = cards
	return got


static func _show_prizes(m, col: Control, got: Dictionary) -> void :
	var head: = UiKit.label(TranslationServer.translate("¡Premios del Rush!"), 13, Color(0.55, 0.32, 0.0), true)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(head)
	var flow: = HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 12)
	flow.add_theme_constant_override("v_separation", 2)
	flow.custom_minimum_size.x = 440
	col.add_child(flow)
	flow.add_child(UiKit.label("+%s z" % RoBasicWindow._thousands(int(got.get("zeny", 0))), 12, Color(0.6, 0.42, 0.0), true))
	for id in got:
		if id in ["zeny", "cards"] or int(got[id]) <= 0:
			continue
		var cell: = HBoxContainer.new()
		cell.add_theme_constant_override("separation", 4)
		var coin: bool = id == "poring_coin"
		cell.add_child(UiKit.icon_rect(m._item_icon("poring_coin" if coin else str(GameData.MATERIALS[id].icon)), 24))
		cell.add_child(UiKit.label("%s x%d" % [TranslationServer.translate("Poring Coin") if coin else TranslationServer.translate(str(GameData.MATERIALS[id].name)), int(got[id])], 12, UiKit.TEXT, true))
		flow.add_child(cell)
	for c in got.get("cards", []):
		var cell: = HBoxContainer.new()
		cell.add_theme_constant_override("separation", 4)
		cell.add_child(UiKit.icon_rect(m._item_icon("card_slot"), 24))
		cell.add_child(UiKit.label(TranslationServer.translate(str(GameData.CARDS[c].name)), 12, Color(0.55, 0.2, 0.6), true))
		flow.add_child(cell)
