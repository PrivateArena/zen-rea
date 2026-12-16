extends RefCounted
const DarkUi = preload("res://scripts/ui/dark_ui.gd")










const JobBoard = preload("res://scripts/ui/job_board.gd")
const HordeCards = preload("res://scripts/core/horde_cards.gd")
const RushWindow = preload("res://scripts/ui/rush_window.gd")

const GOLD: = Color(0.86, 0.62, 0.12)
const BLUE: = Color(0.12, 0.25, 0.75)
const INK: = Color(0.3, 0.3, 0.38)

const W: = 980.0
const IN_W: = 600.0



static var _sid: = ""

static var _sid2: = ""

static var _bars: = {"crowd": 0, "might": 0, "chaos": 0}

static var _ui: = {}
static var _tab: = "cards"

static var _frenzy: = 0

static var _class: = ""



static var _want: = ""
static var _keyed: = {}



static func back(m) -> void :
	m.show_teleporter(_class)



static func _redo(m, class_id: String, key: String) -> void :
	_want = key
	show(m, class_id)



static func _key(c: Control, key: String) -> Control:
	_keyed[key] = c
	return c



static func maps() -> Array:
	var out: = []
	for sid in GameData.STAGES:



		if not Save.is_stage_cleared(str(sid)):
			continue
		if not GameData.stage_cards(str(sid)).is_empty():
			out.append(str(sid))
	return out


static func show(m, class_id: String) -> void :
	var world = m.world


	if world.in_party():
		m.show_npc_line("nearQ", "npc_teleporter", TranslationServer.translate("La Horda se enfrenta solo. Sal del grupo para entrar."))
		return


	if not Save.danger_done(GameData.DANGER_HORDE_OPEN):
		m.show_npc_line("nearQ", "npc_teleporter", (TranslationServer.translate("Vence a un MVP en Infierno %d para abrirlo.") % GameData.hell_level(GameData.DANGER_HORDE_OPEN)))
		return
	var list: = maps()
	if list.is_empty():
		m.show_npc_line("nearQ", "npc_teleporter", TranslationServer.translate("Vence primero el MVP de algún mapa: la Horda se juega en los mapas que ya conquistaste."))
		return
	if not list.has(_sid):
		_sid = str(list[0]) if not list.has(world.stage_id) else str(world.stage_id)
	if not list.has(_sid2) or _sid2 == _sid:
		_sid2 = ""
	m._mode = "horde"
	_class = class_id
	_keyed = {}
	var body: VBoxContainer = m._ro_screen(TranslationServer.translate("nearQ  ·  Modo Horda"), W)
	body.add_child(m._npc_header("npc_teleporter", "nearQ", TranslationServer.translate("¿Tu build barre multitudes? Sin MVP: monstruos sin fin hasta que caigas. Cuantos más tumbes, más Cartas Eternas."), 480))



	body.add_child(_banner(m, class_id))




	var outer: = body
	var lower: = HBoxContainer.new()
	lower.add_theme_constant_override("separation", 12)
	outer.add_child(lower)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 6)
	lower.add_child(body)
	lower.add_child(RushWindow._ranking(m, class_id, GameData.HORDE_STAGE, func(mm, r, _all): return _row(mm, r), "horde_champ"))
	body.add_child(_setup(m, class_id, list))



	body.add_child(m._ro_text(TranslationServer.translate("Elige una build"), 12, BLUE, true))
	var builds: = Save.tower_builds()
	var first: Button = null
	if builds.is_empty():
		var none = m._ro_text(TranslationServer.translate("Todavía no tienes builds. Juega una partida normal y termínala con tu héroe en Nv %d o más: se guarda sola como build. No se gasta en la Horda.") % GameData.TOWER_BUILD_MIN_LEVEL, 11, UiKit.MUTED)
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.custom_minimum_size.x = IN_W
		body.add_child(none)
	else:
		var scroll: = ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED



		scroll.custom_minimum_size = Vector2(IN_W, clampi(builds.size(), 1, 4) * 50.0)
		body.add_child(scroll)
		var blist: = VBoxContainer.new()
		blist.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		blist.add_theme_constant_override("separation", 3)
		scroll.add_child(blist)
		for i in builds.size():
			var bi: = i
			var row: Control = m._festival_build_row(builds[i], func(): _go(m, bi), TranslationServer.translate("¡A la horda!"))
			blist.add_child(row)
			if first == null:
				first = _first_button(row)

	var tabs: = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	body.add_child(tabs)
	if _tab == "board":
		_tab = "cards"
	for t in [["cards", TranslationServer.translate("Cartas de estos mapas") if _sid2 != "" else TranslationServer.translate("Cartas de este mapa")], 
			["rules", TranslationServer.translate("Reglas")]]:
		var key: = str(t[0])
		tabs.add_child(_key(m._album_pill(str(t[1]), _tab == key, func():
			_tab = key
			_redo(m, class_id, "tab_" + key), false, 11), "tab_" + key))
	if _tab == "rules":
		body.add_child(_rules(m))
	else:
		_cards(m, body)
	var footer: = HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.add_theme_constant_override("separation", 6)
	outer.add_child(footer)
	var back: Button = m._ro_button(TranslationServer.translate("Volver"), func(): m.show_teleporter(class_id))
	footer.add_child(back)


	var keep: Control = _keyed.get(_want)
	if keep is BaseButton and (keep as BaseButton).disabled:
		keep = _keyed.get(_want.replace("_up", "_down") if _want.ends_with("_up") else _want.replace("_down", "_up"))
	_want = ""
	if keep != null and not (keep is BaseButton and (keep as BaseButton).disabled):
		keep.grab_focus.call_deferred()
	else:
		(first if first != null else back).grab_focus.call_deferred()



static func _go(m, i: int) -> void :
	var world = m.world
	if m.party_apart_alert():
		return
	world.training = false
	var builds: = Save.tower_builds()
	if i >= 0 and i < builds.size():
		m._run_class = str((builds[i] as Dictionary).get("class", _class))
	var sid: = _sid
	var sid2: = _sid2
	var bars: = _bars.duplicate()
	var fl: = _frenzy

	var field: = GameData.horde_random_field()
	world.horde_field_next = field
	var load_maps: Array = [field] if field != "" else [str(GameData.STAGES[sid].map)]
	m.ui_click()
	m.show_loading( func(): world.start_horde_build(i, sid, bars, fl, sid2), load_maps)



static func _first_button(n: Node) -> Button:
	if n is Button:
		return n
	for c in n.get_children():
		var b: = _first_button(c)
		if b != null:
			return b
	return null




static func _banner(m, class_id: String) -> Control:
	var box: = PanelContainer.new()
	var sb: = UiKit.panel_box(Color(0.09, 0.07, 0.16, 0.96), GOLD, 12, 2)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	sb.shadow_color = Color(GOLD, 0.25)
	sb.shadow_size = 6
	box.add_theme_stylebox_override("panel", sb)
	box.custom_minimum_size.x = IN_W
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
	var left: = VBoxContainer.new()
	left.add_theme_constant_override("separation", 0)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(left)
	var title: = UiKit.label(TranslationServer.translate("Modo Horda").to_upper(), 24, Color(1.0, 0.82, 0.35), true)
	title.add_theme_constant_override("outline_size", 6)
	title.add_theme_color_override("font_outline_color", Color(0.25, 0.1, 0.0, 0.9))
	left.add_child(title)
	left.add_child(UiKit.label(TranslationServer.translate("30 minutos y luego infinito  ·  arcade  ·  sin MVP"), 12, Color(0.8, 0.82, 0.95)))
	var right: = VBoxContainer.new()
	right.add_theme_constant_override("separation", 2)
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(right)

	var best: = int(Save.stat("horde_best_" + class_id))
	if best > 0:
		right.add_child(_chip(TranslationServer.translate("Tu récord con esta clase: %s muertes") % RoBasicWindow._thousands(best), Color(0.75, 0.82, 1.0)))
	return box


static func _chip(text: String, col: Color) -> Label:
	var l: = UiKit.label(text, 11, col, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return l



static func _bar(key: String) -> int:
	return _frenzy if key == "frenzy" else int(_bars.get(key, 0))


static func _set_bar(key: String, v: int) -> void :
	v = clampi(v, 0, GameData.HORDE_BAR_MAX)
	if key == "frenzy":
		_frenzy = v
	else:
		_bars[key] = v



static func _level() -> int:
	return GameData.horde_level(_bars)



static func _bar_effect(key: String, v: int) -> String:
	match key:
		"crowd":
			return TranslationServer.translate("+%d%% a la vez · +%d%% por segundo") % [roundi(100.0 * GameData.HORDE_CROWD_CAP * v), roundi(100.0 * GameData.HORDE_CROWD_STEP * v)]
		"might":
			return TranslationServer.translate("en manadas de %s · golpes x%s") % [_num(minf(pow(GameData.HORDE_MIGHT_HP, v), GameData.CROWD_FUSE_MAX)), _num(pow(GameData.HORDE_MIGHT_DMG, v))]
	return TranslationServer.translate("órdenes %d%% más seguidas · daño x%s") % [roundi(100.0 * (1.0 - pow(GameData.HORDE_CHAOS_GAP, v))), 
		_num(pow(GameData.HORDE_CHAOS_HURT, v))]


static func _num(x: float) -> String:
	return ("%.2f" % x).trim_suffix("0").trim_suffix("0").trim_suffix(".")








static func _setup(m, class_id: String, list: Array) -> Control:
	var box: = PanelContainer.new()
	var sb: = UiKit.panel_box(Color(1, 1, 1, 0.55), Color(0.62, 0.68, 0.88), 10, 1)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	sb.shadow_size = 0
	box.add_theme_stylebox_override("panel", sb)
	box.custom_minimum_size.x = IN_W
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	box.add_child(v)

	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	v.add_child(row)
	var lead = m._ro_text(TranslationServer.translate("Monstruos de:"), 12, BLUE, true)
	lead.custom_minimum_size.x = 96
	row.add_child(lead)
	var names: = list.map( func(s): return TranslationServer.translate(str(GameData.STAGES[s].name)))
	var first: OptionButton = m._album_select(names, list.find(_sid), func(i: int):
		_sid = str(list[i])
		if _sid2 == _sid:
			_sid2 = ""
		_redo(m, class_id, "map"))
	first.custom_minimum_size.x = 190
	row.add_child(_key(first, "map"))
	row.add_child(m._ro_text("+", 13, BLUE, true))
	var others: = list.filter( func(s): return str(s) != _sid)
	var names2: Array = [TranslationServer.translate("(solo uno)")]
	names2.append_array(others.map( func(s): return TranslationServer.translate(str(GameData.STAGES[s].name))))
	var second: OptionButton = m._album_select(names2, others.find(_sid2) + 1, func(i: int):
		_sid2 = "" if i == 0 else str(others[i - 1])
		_redo(m, class_id, "map2"))
	second.custom_minimum_size.x = 190
	row.add_child(_key(second, "map2"))





	var titles: = {"crowd": TranslationServer.translate("Multitud"), "might": TranslationServer.translate("Ferocidad"), 
		"chaos": TranslationServer.translate("Caos")}
	_ui = {}
	for key in GameData.HORDE_BARS:
		var k: = str(key)
		var br: = HBoxContainer.new()
		br.add_theme_constant_override("separation", 6)
		v.add_child(br)
		var name = m._ro_text(str(titles[k]), 12, BLUE, true)
		name.custom_minimum_size.x = 96
		br.add_child(name)
		var minus: Button = _key(m._ro_button("-", func():
			_set_bar(k, _bar(k) - 1)
			m.ui_click()
			_refresh(m)), k + "_down")
		br.add_child(minus)
		var pips: = BarPips.new()
		pips.value = _bar(k)
		pips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pips.changed_to.connect( func(n: int):
			if n != _bar(k):
				_set_bar(k, n)
				m.ui_click()
			_refresh(m))
		br.add_child(pips)
		var plus: Button = _key(m._ro_button("+", func():
			_set_bar(k, _bar(k) + 1)
			m.ui_click()
			_refresh(m)), k + "_up")
		br.add_child(plus)
		var fx: Label = m._ro_text("", 10, INK)
		fx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fx.clip_text = true
		br.add_child(fx)
		_ui[k] = {"pips": pips, "minus": minus, "plus": plus, "fx": fx}

	var fz: = HBoxContainer.new()
	fz.add_theme_constant_override("separation", 6)
	v.add_child(fz)
	var fl = m._ro_text(TranslationServer.translate("Frenesí"), 12, Color(0.6, 0.2, 0.1), true)
	fl.custom_minimum_size.x = 96
	fz.add_child(fl)
	var pills: = HBoxContainer.new()
	pills.add_theme_constant_override("separation", 6)
	fz.add_child(pills)
	var ffx: Label = m._ro_text("", 10, INK)
	fz.add_child(ffx)
	_ui["frenzy"] = {"pills": pills, "fx": ffx}

	var sum: = HBoxContainer.new()
	v.add_child(sum)

	var al = m._ro_text(TranslationServer.translate("Arena: un campo de la Biosfera al azar"), 10, INK)
	al.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sum.add_child(al)
	var total_l: Label = m._ro_text("", 11, INK, true)
	sum.add_child(total_l)
	_ui["total"] = total_l
	_refresh(m)
	return box



static func _refresh(m) -> void :
	for key in GameData.HORDE_BARS:
		var k: = str(key)
		var u: Dictionary = _ui.get(k, {})
		if u.is_empty() or not is_instance_valid(u.pips):
			return
		var lv: = _bar(k)
		(u.pips as BarPips).set_value(lv)
		(u.minus as Button).disabled = lv <= 0
		(u.plus as Button).disabled = lv >= GameData.HORDE_BAR_MAX
		var fx: = u.fx as Label
		fx.text = _bar_effect(k, lv) if lv > 0 else TranslationServer.translate("normal")
		fx.add_theme_color_override("font_color", Color(0.45, 0.3, 0.12) if lv > 0 else INK)
	var f: Dictionary = _ui.get("frenzy", {})
	if not f.is_empty() and is_instance_valid(f.pills):
		var pills: = f.pills as HBoxContainer
		var had: = -1
		for c in pills.get_children():
			if c.has_focus():
				had = c.get_index()
			c.queue_free()
			pills.remove_child(c)
		for i in GameData.HORDE_FRENZY.size():
			var lv: = i
			var pill: Button = _key(m._album_pill(TranslationServer.translate("No") if i == 0 else "x" + _num(float(GameData.HORDE_FRENZY[i].speed)), _frenzy == i, func():
				_frenzy = lv
				m.ui_click()
				_refresh(m), i > 0, 11), "frenzy_%d" % i)
			pills.add_child(pill)
			if i == had:
				pill.grab_focus.call_deferred()
		var ffx: = f.fx as Label
		ffx.text = TranslationServer.translate("todo más rápido, puntos x%s") % _num(float(GameData.HORDE_FRENZY[_frenzy].pts)) if _frenzy > 0\
		else TranslationServer.translate("velocidad normal")
		ffx.add_theme_color_override("font_color", Color(0.45, 0.3, 0.12) if _frenzy > 0 else INK)
	var tl = _ui.get("total")
	if tl is Label and is_instance_valid(tl):
		var total: = _level()
		(tl as Label).text = TranslationServer.translate("Dificultad %d/%d  ·  puntos x%s  ·  botín x%s  ·  Cartas Eternas x%s") % [total, GameData.HORDE_BAR_MAX * GameData.HORDE_BARS.size(), 
			_num(GameData.horde_points_k(total) * float(GameData.HORDE_FRENZY[_frenzy].pts)), _num(GameData.horde_loot_k(total)), _num(GameData.horde_copy_k(total))]
		(tl as Label).add_theme_color_override("font_color", Color(0.6, 0.2, 0.1) if total > 0 or _frenzy > 0 else INK)



static func _rules(m) -> Control:
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.custom_minimum_size.x = IN_W
	var per: = GameData.HORDE_KILLS_PER_COPY / GameData.horde_copy_k(_level())
	var top: = "%.0f" % float(World.HordeArcade.A.streak_max)
	for r in [["increase_agi", TranslationServer.translate("Racha"), 
			TranslationServer.translate("Cada muerte la sube, hasta x%s de puntos. Cada golpe que recibes te quita un cuarto.") % top], 
		["signum_crucis", TranslationServer.translate("Órdenes del mapa"), 
			TranslationServer.translate("¡Muévete!, ¡Quieto!, ¡Marea!, ¡Marcado!... Si no obedeces, mucho daño y adiós racha. Lo que resiste las mecánicas sirve.")], 
		["service_for_you", TranslationServer.translate("Cartas Eternas"), 
			(TranslationServer.translate("1 de estos mapas cada %d muertes (menos con más dificultad; en el infinito, el doble): suben las estrellas de tus cartas.") if _sid2 != "" else
				TranslationServer.translate("1 de este mapa cada %d muertes (menos con más dificultad; en el infinito, el doble): suben las estrellas de tus cartas.")) % roundi(per)]]:
		row.add_child(_rule_card(m, str(r[0]), str(r[1]), str(r[2])))


	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	col.add_child(row)

	var rage = m._ro_text(TranslationServer.translate("Los monstruos que no matas se enfurecen: más daño y velocidad cuanto más viven"), 11, Color(0.62, 0.12, 0.08), true)
	rage.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rage.custom_minimum_size.x = IN_W
	col.add_child(rage)
	var out = m._ro_text(TranslationServer.translate("Sal cuando quieras: en la pausa, «Terminar la Horda» te deja con todo (botín, Cartas Eternas y puntos)."), 11, Color(0.45, 0.3, 0.12), true)
	out.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	out.custom_minimum_size.x = IN_W
	col.add_child(out)
	return col


static func _rule_card(m, icon: String, title: String, text: String) -> Control:
	var box: = PanelContainer.new()
	var sb: = UiKit.panel_box(Color(1.0, 0.97, 0.88, 0.9), Color(GOLD, 0.7), 10, 1)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	sb.shadow_size = 0
	box.add_theme_stylebox_override("panel", sb)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.custom_minimum_size.x = (IN_W - 16.0) / 3.0
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	box.add_child(h)
	var ic: = UiKit.icon_rect(UiKit.skill_icon(icon), 26)
	ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(ic)
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 1)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(m._ro_text(title, 12, Color(0.55, 0.32, 0.0), true))
	var t = m._ro_text(text, 9, INK)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size.x = (IN_W - 16.0) / 3.0 - 50.0
	v.add_child(t)
	return box



static func _cards(m, body: VBoxContainer) -> void :
	var cards: = HFlowContainer.new()
	cards.add_theme_constant_override("h_separation", 6)
	cards.add_theme_constant_override("v_separation", 4)
	cards.custom_minimum_size.x = IN_W
	body.add_child(cards)
	for c in GameData.horde_cards(_sid, _sid2):
		var cell: = VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		var art: = UiKit.icon_rect(RoAssets.card_art(str(c)), 0)
		art.custom_minimum_size = Vector2(32, 46)
		art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		art.modulate = Color.WHITE if Save.has_card(str(c)) else Color(0.3, 0.32, 0.45, 0.45)
		art.tooltip_text = "%s\n%s  ·  %s" % [TranslationServer.translate(str(GameData.CARDS[c].name)), 
			m.card_stars_text(Save.card_star(str(c))), TranslationServer.translate("Eternas libres: %d") % Save.eternal_free(str(c))]

		if not Save.has_card(str(c)):
			art.tooltip_text += "\n" + TranslationServer.translate("Aún no la tienes: consíguela en el mapa para que la Horda te dé copias.")
		art.mouse_filter = Control.MOUSE_FILTER_PASS
		cell.add_child(art)
		var st = m._ro_text(m.card_stars_text(Save.card_star(str(c))), 8, GameData.CARD_STAR_COLOR, true)
		st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(st)

		var pr: = HordeCards.progress(str(c))
		var cp = m._ro_text(TranslationServer.translate("MÁX") if bool(pr.max) else "%d/%d" % [int(pr.have), int(pr.need)], 8, 
			GOLD if bool(pr.ready) or bool(pr.max) else INK, true)
		cp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(cp)
		art.tooltip_text += "\n" + HordeCards.progress_text(pr)
		cards.add_child(cell)


	if GameData.horde_cards(_sid, _sid2).any( func(c): return not Save.has_card(str(c))):
		var why = m._ro_text(TranslationServer.translate("Las cartas en gris aún no las tienes: consíguelas en el mapa para que la Horda te dé copias."), 9, INK)
		why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		why.custom_minimum_size.x = IN_W
		body.add_child(why)




static func _board(m, body: VBoxContainer) -> void :
	var outer: = VBoxContainer.new()
	outer.add_theme_constant_override("separation", 4)
	outer.custom_minimum_size = Vector2(IN_W, 120)
	body.add_child(outer)



	var scroll: = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(IN_W, 228)
	outer.add_child(scroll)
	var rows_box: = VBoxContainer.new()
	rows_box.add_theme_constant_override("separation", 4)
	rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows_box)
	var list: = VBoxContainer.new()
	list.add_theme_constant_override("separation", 3)
	outer.add_child(list)
	var wait = m._ro_text(TranslationServer.translate("Cargando el ranking..."), 11, INK)
	rows_box.add_child(wait)
	m.world.board.board(JobBoard.ALL, GameData.HORDE_STAGE, func(d: Dictionary):
		if not is_instance_valid(list):
			return
		wait.queue_free()
		if d.is_empty():


			var off: Label = m._ro_text(Leaderboard.offline_text(TranslationServer.translate("Sin conexión: el ranking no se pudo cargar.")), 11, INK)
			off.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			off.custom_minimum_size.x = 260
			rows_box.add_child(off)
			return
		var top: Array = d.get("top", [])
		if top.is_empty():
			rows_box.add_child(m._ro_text(TranslationServer.translate("Nadie entró todavía esta semana. ¡Sé el primero!"), 11, INK))

			scroll.custom_minimum_size.y = 28
		var rows: Array = []
		for r in top:
			var row: = _row(m, r)
			rows_box.add_child(row)
			rows.append(row)
		var me = d.get("me")
		if me is Dictionary and not top.any( func(r): return bool(r.get("me", false))):
			list.add_child(m._ro_text(TranslationServer.translate("Tu puesto: %d de %d  ·  %s puntos") % [int(me.get("rank", 0)), int(d.get("total", 0)), 
				RoBasicWindow._thousands(int(me.get("score", 0)))], 11, BLUE, true))
		JobBoard.reveal(rows)
		var how = m._ro_text(TranslationServer.translate("Puntos: cada muerte vale tu racha (x1 a x3) y un 10% más por cada nivel de dificultad. Se reinicia cada lunes."), 9, INK)
		how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		how.custom_minimum_size.x = IN_W
		list.add_child(how)

		var prize = m._ro_text(TranslationServer.translate("El primero de cada clase al terminar la semana gana el título «%s» (+5%% de botín) durante la semana siguiente.") % TranslationServer.translate(str(GameData.TITLES.horde_champ.name)), 
			10, Color(0.62, 0.38, 0.0), true)
		prize.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		prize.custom_minimum_size.x = IN_W
		list.add_child(prize))




static func _row(m, r: Dictionary) -> Control:
	var bits: Array[String] = []
	var cls: = str(r.get("class", ""))
	var jk: = str(r.get("job", ""))
	if JobBoard.valid(jk):
		bits.append(JobBoard.name_of(jk))
	elif GameData.CLASSES.has(cls):
		bits.append(TranslationServer.translate(str(GameData.CLASSES[cls].name)))
	bits.append(TranslationServer.translate("%s muertes") % RoBasicWindow._thousands(int(r.get("zeny", 0))))
	var look: Dictionary = r.get("look") if r.get("look") is Dictionary else {}

	var hb: Array = look.get("hbars") if look.get("hbars") is Array else []
	if hb.size() >= 4:
		var lvl: = int(hb[0]) + int(hb[1]) + int(hb[2])
		bits.append(TranslationServer.translate("Dificultad %d") % lvl + ("  ·  x" + _num(float(GameData.HORDE_FRENZY[clampi(int(hb[3]), 0, GameData.HORDE_FRENZY.size() - 1)].speed)) if int(hb[3]) > 0 else ""))
	var hmap: = str(look.get("hmap", ""))
	if GameData.STAGES.has(hmap):
		var hmap2: = str(look.get("hmap2", ""))
		bits.append(TranslationServer.translate(str(GameData.STAGES[hmap].name)) + (" + " + TranslationServer.translate(str(GameData.STAGES[hmap2].name)) if GameData.STAGES.has(hmap2) else ""))
	if int(r.get("at", 0)) > 0:
		bits.append(m._record_when(int(r.at), false))
	return RushWindow._row(m, r, true, TranslationServer.translate("%s puntos") % RoBasicWindow._thousands(int(r.get("score", 0))), bits)



static func end_line(m, res: Dictionary) -> Control:
	var box: = PanelContainer.new()
	var sb: = UiKit.panel_box(Color(1.0, 0.96, 0.84), GOLD, 10, 2)
	sb.shadow_size = 0
	sb.content_margin_left = 12
	sb.content_margin_right = 14
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	box.add_theme_stylebox_override("panel", sb)
	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	box.add_child(v)
	var won: Dictionary = res.get("won", {})
	var n: = 0
	for c in won:
		n += int(won[c])
	v.add_child(m._ro_text(TranslationServer.translate("Horda: %s muertes  ·  +%d Cartas Eternas") % [RoBasicWindow._thousands(int(res.get("kills", 0))), n], 
		13, Color(0.55, 0.32, 0.0), true))
	if n > 0:
		v.add_child(_won_cards(m, won))
	else:
		v.add_child(m._ro_text(TranslationServer.translate("Sin premio: dura más de un minuto y derrota más monstruos."), 10, INK))
	return box







static func _won_cards(m, won: Dictionary) -> Control:
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	var flow: = HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 4)
	flow.custom_minimum_size.x = 4 * CELL_W + 3 * 6
	var ids: Array = won.keys()


	if ids.size() > 8:
		var scroll: = ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.custom_minimum_size = Vector2(4 * CELL_W + 3 * 6 + 12, 2 * CELL_H + 4)
		flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(flow)
		col.add_child(scroll)


		flow.resized.connect( func():
			var tall: = 0.0
			for i in mini(8, flow.get_child_count()):
				tall = maxf(tall, (flow.get_child(i) as Control).size.y)
			if tall > 0.0:
				scroll.custom_minimum_size.y = 2.0 * tall + 4.0)
	else:
		col.add_child(flow)
	ids.sort_custom( func(a, b): return int(won[a]) > int(won[b]) if int(won[a]) != int(won[b]) else str(a) < str(b))
	var any_ready: = false
	for id in ids:
		var pr: = HordeCards.progress(str(id))
		var ready: = bool(pr.ready) and Save.zeny() >= int(pr.zeny)
		any_ready = any_ready or ready
		flow.add_child(_won_cell(m, str(id), int(won[id]), pr, ready))
	var hint = m._ro_text(TranslationServer.translate("Las estrellas se suben en el Álbum: «★ Subir estrellas».") if any_ready
		else TranslationServer.translate("Las copias se gastan en las estrellas de la carta (Álbum: «★ Subir estrellas»)."), 10, INK)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(hint)
	return col


const CELL_W: = 196.0


const CELL_H: = 58.0


static func _won_cell(m, id: String, n: int, pr: Dictionary, ready: bool) -> Control:
	var cell: = PanelContainer.new()
	var sb: = UiKit.panel_box(Color(1.0, 0.99, 0.95) if not ready else Color(1.0, 0.95, 0.78), GOLD if ready else Color(0.86, 0.8, 0.66), 6, 2 if ready else 1)
	sb.shadow_size = 0
	sb.set_content_margin_all(4)
	cell.add_theme_stylebox_override("panel", sb)
	cell.custom_minimum_size.x = CELL_W
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	cell.add_child(row)
	var art: = UiKit.icon_rect(RoAssets.card_art(id), 0)
	art.custom_minimum_size = Vector2(26, 37)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	row.add_child(art)
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(v)
	var name = m._ro_text(TranslationServer.translate(str(GameData.CARDS[id].name)), 10, Color(0.15, 0.2, 0.45), true)
	name.custom_minimum_size.x = CELL_W - 44
	UiKit.fit_dots(name)
	v.add_child(name)
	var line: = HBoxContainer.new()
	line.add_theme_constant_override("separation", 6)
	v.add_child(line)
	line.add_child(m._ro_text(TranslationServer.translate("+%d copias") % n if n != 1 else TranslationServer.translate("+1 copia"), 9, Color(0.62, 0.4, 0.02), true))
	line.add_child(m._ro_text(m.card_stars_text(int(pr.star)), 9, GameData.CARD_STAR_COLOR, true))
	var bar_row: = HBoxContainer.new()
	bar_row.add_theme_constant_override("separation", 5)
	v.add_child(bar_row)
	var bar: = ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(CELL_W - 96, 7)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.max_value = 1.0
	bar.value = 1.0 if bool(pr.max) else clampf(float(pr.have) / maxf(1.0, float(pr.need)), 0.0, 1.0)
	var track: = StyleBoxFlat.new()
	track.bg_color = Color(0.82, 0.8, 0.74)
	track.set_corner_radius_all(3)
	var fill: = StyleBoxFlat.new()
	fill.bg_color = GOLD if ready or bool(pr.max) else Color(0.3, 0.5, 0.9)
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", track)
	bar.add_theme_stylebox_override("fill", fill)
	bar_row.add_child(bar)
	var num_t: String = TranslationServer.translate("★%d (máx.)") % int(pr.star) if bool(pr.max) else "★%d: %d/%d" % [int(pr.next), int(pr.have), int(pr.need)]
	bar_row.add_child(m._ro_text(num_t, 9, Color(0.62, 0.4, 0.02) if ready else INK, true))
	if ready:
		v.add_child(m._ro_text(TranslationServer.translate("¡Ya puedes subir a ★%d!") % int(pr.next), 9, Color(0.1, 0.5, 0.15), true))
	elif bool(pr.ready):
		v.add_child(m._ro_text(TranslationServer.translate("Copias listas para ★%d: faltan %s z") % [int(pr.next), RoBasicWindow._thousands(int(pr.zeny) - Save.zeny())], 9, Color(0.62, 0.3, 0.1), true))
	cell.tooltip_text = "%s\n%s" % [TranslationServer.translate(str(GameData.CARDS[id].name)), HordeCards.progress_text(pr)]
	return cell





class BarPips extends Control:
	signal changed_to(n: int)

	const PIP: = Vector2(9, 16)
	const GAP: = 2.0
	var value: = 0
	var _shown: = 0
	var _down: = false

	func _init() -> void :
		custom_minimum_size = Vector2(GameData.HORDE_BAR_MAX * (PIP.x + GAP) - GAP, PIP.y)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _ready() -> void :
		_shown = value


	func set_value(n: int) -> void :
		value = n
		if not _down:
			_shown = n
			queue_redraw()

	func _at(x: float) -> int:
		return clampi(int(floorf(x / (PIP.x + GAP))) + 1, 0, GameData.HORDE_BAR_MAX)

	func _gui_input(ev: InputEvent) -> void :
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed:
				_down = true
				var n: = _at(ev.position.x)

				_shown = n - 1 if n == value and n == _shown else n
				queue_redraw()
			elif _down:
				_down = false
				changed_to.emit(_shown)
			accept_event()
		elif ev is InputEventMouseMotion and _down:

			var n: = 0 if ev.position.x < PIP.x * 0.4 else _at(ev.position.x)
			if n != _shown:
				_shown = n
				queue_redraw()
			accept_event()

	func _draw() -> void :
		for i in GameData.HORDE_BAR_MAX:
			var r: = Rect2(Vector2(i * (PIP.x + GAP), 0), PIP)
			var sb: = StyleBoxFlat.new()
			sb.set_corner_radius_all(4)
			sb.set_border_width_all(1)
			if i < _shown:
				sb.bg_color = Color(0.98, 0.62, 0.22).lerp(Color(0.86, 0.18, 0.12), float(i) / (GameData.HORDE_BAR_MAX - 1))
				sb.border_color = Color(0.5, 0.22, 0.08, 0.8)
			else:
				sb.bg_color = Color(0.86, 0.88, 0.94)
				sb.border_color = Color(0.66, 0.7, 0.84)
			draw_style_box(DarkUi.box(sb), r)
