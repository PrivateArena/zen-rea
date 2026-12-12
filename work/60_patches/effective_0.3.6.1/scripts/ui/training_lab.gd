extends Control



















const RunSave = preload("res://scripts/core/run_save.gd")

const ACCENT: = Color(0.3, 0.42, 0.78)
const ACCENT_SOFT: = Color(0.9, 0.93, 1.0)
const INK: = Color(0.1, 0.13, 0.24)
const SUB: = Color(0.28, 0.3, 0.4)
const LINE: = Color(0.8, 0.83, 0.92)
const GOOD: = Color(0.15, 0.5, 0.22)
const BAD: = Color(0.72, 0.15, 0.15)
const W: = 720.0
const H: = 430.0


const GODS: = ["odin", "freyja", "thor", "loki", "niflheim", "valkyrie", "emperium", "yggdrasil", "eir", "ullr", "freyr", "vidarr", "skadi"]




const SKILL_MAX: = 999
const Temple = preload("res://scripts/core/temple.gd")

static var tab: = "skills"

var world: World
var menus: Menus
var _body: VBoxContainer
var _tabs: HBoxContainer
var _note: = ""
var _note_ok: = true
var _confirm: = -1


func _ready() -> void :
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(UiKit.backdrop(0.5))
	var center: = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var window: = VBoxContainer.new()
	window.add_theme_constant_override("separation", 0)
	center.add_child(window)
	window.add_child(UiKit.soft_title(tr("Laboratorio de entrenamiento"), 16))
	var panel: = PanelContainer.new()
	var box: = UiKit.soft_body(14)
	panel.add_theme_stylebox_override("panel", box)
	window.add_child(panel)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)
	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override("separation", 6)
	col.add_child(_tabs)
	var scroll: = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(W, H)
	col.add_child(scroll)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 6)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_body)
	var foot: = HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	col.add_child(foot)
	var hint: = UiKit.label(tr("Solo en el Campo de entrenamiento: nada de esto sale de aquí."), 11, SUB)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(hint)
	var done: = UiKit.button(tr("Listo"), true)
	done.pressed.connect(close)
	foot.add_child(done)
	menus._pop_in(window)

	( func():
		if _tabs.get_child_count() > 0:
			(_tabs.get_child(0) as Control).grab_focus()).call_deferred()
	_refresh()


func _unhandled_input(event: InputEvent) -> void :
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func close() -> void :
	world.get_tree().paused = false
	world.hud.bind(world)
	queue_free()


func _say(text: String, ok: = true) -> void :
	_note = text
	_note_ok = ok


func _refresh() -> void :
	for c in _tabs.get_children():
		c.queue_free()
	for t in [["skills", tr("Habilidades")], ["stats", tr("Atributos")], ["gifts", tr("Bendiciones")], ["presets", tr("Presets")]]:
		var id: = str(t[0])
		_tabs.add_child(_chip(str(t[1]), tab == id, func():
			tab = id
			_confirm = -1
			_refresh()))
	for c in _body.get_children():
		c.queue_free()
	if _note != "":
		var l: = UiKit.label(_note, 12, GOOD if _note_ok else BAD, true)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = W - 20
		_body.add_child(l)
		_note = ""
	match tab:
		"skills":
			_skills()
		"stats":
			_stats()
		"gifts":
			_gifts()
		"presets":
			_presets()


func _changed() -> void :
	var p: = world.player
	p.recompute()
	p.hp = p.max_hp
	p.offer = []
	world.hud.bind(world)




	world.reset_meter()
	world.play_sound("ui_click", 0.0, -8.0)
	_refresh()




func _chip(text: String, on: bool, cb: Callable, size: = 12) -> Button:
	var b: = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", UiKit.FONT_TITLE)
	b.add_theme_font_size_override("font_size", size)
	for st in ["normal", "hover", "pressed", "disabled"]:
		var sb: = StyleBoxFlat.new()
		sb.set_corner_radius_all(14)
		sb.content_margin_left = 11
		sb.content_margin_right = 11
		sb.content_margin_top = 4
		sb.content_margin_bottom = 5
		sb.anti_aliasing = true
		sb.bg_color = (ACCENT if st != "hover" else ACCENT.lightened(0.1)) if on else (Color.WHITE if st == "normal" else ACCENT_SOFT)
		sb.border_color = ACCENT.darkened(0.2) if on else LINE
		sb.set_border_width_all(1)
		if st == "disabled":
			sb.bg_color = Color(0.95, 0.95, 0.97)
		b.add_theme_stylebox_override(st, sb)
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(k, Color.WHITE if on else INK)
	b.add_theme_color_override("font_disabled_color", Color(0.6, 0.62, 0.7))
	if Menus.touch_ui():
		b.custom_minimum_size = Vector2(maxf(40.0, b.custom_minimum_size.x), 36.0)
	b.pressed.connect(cb)
	return b


func _row_box(lit: = false) -> PanelContainer:
	var p: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.97, 0.88) if lit else Color.WHITE
	sb.border_color = Color(0.85, 0.66, 0.25) if lit else LINE
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", sb)
	return p


func _head(text: String) -> void :
	var l: = UiKit.label(text.to_upper(), 11, Color(0.35, 0.4, 0.6), true)
	_body.add_child(l)





func _stepper(value: int, lo: int, hi: int, set_to: Callable, big: = 10) -> HBoxContainer:
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	for d in [ - big, -1]:
		var step: int = d
		var b: = _chip("%d" % step, false, func(): set_to.call(clampi(value + step, lo, hi)), 11)
		b.disabled = value <= lo
		row.add_child(b)
	row.add_child(_value_box(value, lo, hi, set_to))
	for d in [1, big]:
		var step: int = d
		var b: = _chip("+%d" % step, false, func(): set_to.call(clampi(value + step, lo, hi)), 11)
		b.disabled = value >= hi
		row.add_child(b)
	return row






func _value_box(value: int, lo: int, hi: int, set_to: Callable) -> LineEdit:
	var e: = LineEdit.new()
	e.text = "%d" % value
	e.max_length = maxi(str(hi).length(), str(lo).length())
	e.custom_minimum_size = Vector2(48, 36 if Menus.touch_ui() else 24)
	e.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	e.alignment = HORIZONTAL_ALIGNMENT_CENTER
	e.select_all_on_focus = true
	e.focus_mode = Control.FOCUS_CLICK
	e.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	e.tooltip_text = tr("Escribe un número (%d-%d)") % [lo, hi]
	e.add_theme_font_override("font", UiKit.FONT_TITLE)
	e.add_theme_font_size_override("font_size", 14)
	e.add_theme_color_override("font_color", INK)
	e.add_theme_color_override("caret_color", INK)
	for st in ["normal", "focus", "read_only"]:
		var sb: = StyleBoxFlat.new()
		sb.bg_color = Color.WHITE if st == "focus" else Color(0.97, 0.98, 1.0)
		sb.border_color = ACCENT if st == "focus" else LINE
		sb.set_border_width_all(2 if st == "focus" else 1)
		sb.set_corner_radius_all(6)
		sb.content_margin_left = 3
		sb.content_margin_right = 3
		sb.anti_aliasing = true
		e.add_theme_stylebox_override(st, sb)
	e.text_changed.connect( func(t: String):
		var d: = ""
		for ch in t:
			if ch >= "0" and ch <= "9":
				d += ch
		if d != t:
			var at: = e.caret_column
			e.text = d
			e.caret_column = mini(at, d.length()))
	var done: = [false]
	var apply: = func():
		var t: = e.text.strip_edges()


		if done[0] or e.is_queued_for_deletion() or not e.is_inside_tree():
			return
		if t == "" or not t.is_valid_int() or int(t) == value:
			e.text = "%d" % value
			return
		done[0] = true
		set_to.call_deferred(clampi(int(t), lo, hi))
	e.text_submitted.connect( func(_t: String):
		apply.call()
		e.release_focus())
	e.focus_exited.connect(apply)
	return e




func _skills() -> void :
	var p: = world.player
	_head(tr("Activas %d / %d  ·  pasivas %d / %d") % [p.count_skills(false), p.max_skills(), p.count_skills(true), p.max_passives()])
	var ids: Array = p.skills.keys()
	ids.sort_custom( func(a, b):
		if Player.is_passive(str(a)) != Player.is_passive(str(b)):
			return not Player.is_passive(str(a))
		return false)
	for id in ids:
		_body.add_child(_skill_row(str(id)))
	if ids.is_empty():
		_body.add_child(UiKit.label(tr("Aún no tienes habilidades: añádelas abajo o sube de nivel."), 12, SUB))

	_head(tr("Añadir"))
	var flow: = HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 4)
	flow.add_theme_constant_override("v_separation", 4)
	flow.custom_minimum_size.x = W - 20
	_body.add_child(flow)
	var pool: Array = []
	for id in p.skill_pool() + p.passive_pool():
		var sid: = str(id)
		if GameData.SKILLS.has(sid) and not p.skills.has(sid) and not p.skills.has(sid + "_x") and not p.evolved_from(sid) and not pool.has(sid):
			pool.append(sid)
	for sid in pool:
		var passive: = Player.is_passive(sid)
		var room: = p.count_skills(passive) < (p.max_passives() if passive else p.max_skills())
		var b: = Button.new()
		b.icon = UiKit.skill_icon(sid)
		b.expand_icon = true
		b.custom_minimum_size = Vector2(34, 34)
		b.focus_mode = Control.FOCUS_NONE
		b.disabled = not room
		b.modulate = Color.WHITE if room else Color(1, 1, 1, 0.4)
		var sb: = StyleBoxFlat.new()
		sb.bg_color = Color(0.98, 0.98, 1.0)
		sb.border_color = Color(0.6, 0.45, 0.85) if passive else LINE
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(6)
		sb.set_content_margin_all(3)
		for st in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(st, sb)
		menus._set_hover(b, {"icon": UiKit.skill_icon(sid), "title": tr(str(GameData.SKILLS[sid].name)), 
			"tag": tr("Pasiva") if passive else tr("Habilidad activa"), "chips": menus._skill_chips_for(sid), "desc": menus._skill_desc(sid, true), 
			"foot": [[tr("Clic: añadirla a Nv 1") if room else tr("No quedan huecos de este tipo"), SUB]]})
		b.pressed.connect( func():
			p.add_skill(sid)
			_changed())
		flow.add_child(b)


func _skill_row(id: String) -> Control:
	var p: = world.player
	var row: = _row_box()
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	row.add_child(h)
	var ic: = UiKit.icon_rect(UiKit.skill_icon(id), 30)
	ic.mouse_filter = Control.MOUSE_FILTER_PASS
	menus._set_hover(ic, {"icon": UiKit.skill_icon(id), "title": tr(str(GameData.SKILLS[id].name)), "chips": menus._skill_chips_for(id), "desc": menus._skill_desc(id, true)})
	h.add_child(ic)
	var names: = VBoxContainer.new()
	names.add_theme_constant_override("separation", 0)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(names)
	var nl: = UiKit.label(tr(str(GameData.SKILLS[id].name)), 12, INK, true)
	nl.custom_minimum_size.x = 220
	UiKit.fit_dots(nl)
	names.add_child(nl)
	names.add_child(UiKit.label(tr("Pasiva") if Player.is_passive(id) else tr("Habilidad activa"), 10, SUB))
	var lv: = int(p.skills[id].level)
	h.add_child(_stepper(lv, 1, SKILL_MAX, func(v: int):
		if not p.skills.has(id):
			return
		p.skills[id].level = v
		_changed()))
	if GameData.EVOLUTIONS.has(id) and p.can_evolve(id):
		h.add_child(_chip(tr("Evolucionar"), false, func():
			p.evolve(id)
			_changed(), 11))
	var out: = _chip("×", false, func():
		p.skills.erase(id)
		_changed(), 12)
	out.tooltip_text = tr("Quitarla")
	h.add_child(out)
	return row




func _stats() -> void :
	var p: = world.player
	_head(tr("Puntos de cada atributo (con los de tu clase y tu perfil)"))
	for sid in GameData.STATS:
		var k: = str(sid)
		var row: = _row_box()
		var h: = HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		row.add_child(h)
		var name_box: = VBoxContainer.new()
		name_box.add_theme_constant_override("separation", 0)
		name_box.custom_minimum_size.x = 260
		name_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(name_box)
		name_box.add_child(UiKit.label(tr(str(GameData.STATS[k].get("full", GameData.STATS[k].name))), 12, INK, true))
		var eff: = p.eff_stat(k)
		name_box.add_child(UiKit.label(tr("Efectivo: %s") % str(snappedf(eff, 0.1)), 10, SUB))
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		menus._set_hover(row, {"icon": null, "title": tr(str(GameData.STATS[k].get("full", GameData.STATS[k].name))), "tag": tr(str(GameData.STATS[k].name)), 
			"desc": tr(str(GameData.STATS[k].desc))})
		h.add_child(_stepper(int(p.stats[k]), 1, GameData.STAT_HARD_CAP, func(v: int):
			p.stats[k] = v
			_changed(), 10))
		_body.add_child(row)
	var quick: = HBoxContainer.new()
	quick.add_theme_constant_override("separation", 6)
	_body.add_child(quick)
	quick.add_child(UiKit.label(tr("Todos a:"), 12, SUB))
	for v in [10, 50, 99, 200]:
		var n: int = v
		quick.add_child(_chip("%d" % n, false, func():
			for k in p.stats:
				p.stats[k] = n
			_changed(), 11))




func _gifts() -> void :
	var counts: = {}
	for id in world.altars.taken:
		counts[str(id)] = int(counts.get(str(id), 0)) + 1
	_head(tr("Altares de los dioses (veces tomado)"))
	for gid in GODS:
		var id: = str(gid)
		if not GameData.ALTARS.has(id) or int(GameData.ALTARS[id].get("temple", 0)) > Temple.tier():
			continue
		var d: Dictionary = GameData.ALTARS[id]
		var n: = int(counts.get(id, 0))
		var row: = _row_box(n > 0)
		var h: = HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		row.add_child(h)
		h.add_child(UiKit.icon_rect(menus._item_icon(str(d.icon)), 28))
		var col: = VBoxContainer.new()
		col.add_theme_constant_override("separation", 0)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(col)
		col.add_child(UiKit.label(tr(str(d.god)), 12, INK, true))
		var good: = UiKit.label(tr(str(d.get("good", ""))) + ("  ·  " + tr(str(d.bad)) if str(d.get("bad", "")) != "" else ""), 10, SUB)
		good.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		good.custom_minimum_size.x = 380
		col.add_child(good)
		h.add_child(_stepper(n, 0, 1 if d.get("once", false) else World.TRAINING_GOD_MAX, func(v: int):
			counts[id] = v
			world.training_set_gods(counts)
			_changed(), 3))
		_body.add_child(row)

	var p: = world.player
	var had: Array = p.get_meta("build_boon", ["", 0])
	var boon: = str(had[0])
	var stacks: = maxi(1, int(had[1]))
	_head(tr("La Valkyrie y los Cofres Corruptos"))
	var vrow: = HBoxContainer.new()
	vrow.add_theme_constant_override("separation", 6)
	_body.add_child(vrow)
	for b in [["", tr("Sin ruta")], ["valhalla", tr("Valhalla (Reginleif)")], ["hel_pact", tr("Pacto de Hel (Randgris)")]]:
		var bid: = str(b[0])
		vrow.add_child(_chip(str(b[1]), boon == bid, func():
			world.training_set_boon(bid, stacks if bid != "" else 0, p.hel_marks, p.feathers)
			_changed(), 11))
	if boon != "":
		var srow: = HBoxContainer.new()
		srow.add_theme_constant_override("separation", 8)
		_body.add_child(srow)
		srow.add_child(UiKit.label(tr("Veces ganada:"), 12, SUB))
		srow.add_child(_stepper(stacks, 1, 30, func(v: int):
			world.training_set_boon(boon, v, p.hel_marks, p.feathers)
			_changed(), 5))
	for m in [["marks", tr("Marcas de Hel"), tr("Cada una multiplica tu daño (×%s)") % str(GameData.HEL_MARK_DMG)], 
			["feathers", tr("Plumas de la Valkyrie"), tr("Cada una multiplica tu vida máxima (×%s)") % str(GameData.FEATHER_HP)]]:
		var key: = str(m[0])
		var row: = _row_box()
		var h: = HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		row.add_child(h)
		var col: = VBoxContainer.new()
		col.add_theme_constant_override("separation", 0)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(col)
		col.add_child(UiKit.label(str(m[1]), 12, INK, true))
		col.add_child(UiKit.label(str(m[2]), 10, SUB))
		var now: = p.hel_marks if key == "marks" else p.feathers
		h.add_child(_stepper(now, 0, 30, func(v: int):
			world.training_set_boon(boon, int(had[1]) if boon != "" else 0, v if key == "marks" else p.hel_marks, v if key == "feathers" else p.feathers)
			_changed(), 5))
		_body.add_child(row)




func _presets() -> void :
	var list: = Save.training_presets()
	_head(tr("Guardar el héroe de ahora  ·  %d / %d") % [list.size(), Save.TRAINING_PRESETS_MAX])
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_body.add_child(row)
	var name_box: = LineEdit.new()
	name_box.placeholder_text = tr("Nombre del preset")
	name_box.max_length = 24
	name_box.custom_minimum_size.x = 260
	name_box.add_theme_font_size_override("font_size", 12)
	name_box.add_theme_color_override("font_color", INK)
	name_box.add_theme_color_override("font_placeholder_color", Color(0.45, 0.47, 0.55))
	name_box.add_theme_color_override("caret_color", INK)
	for st in ["normal", "focus"]:
		var sb: = StyleBoxFlat.new()
		sb.bg_color = Color.WHITE
		sb.border_color = ACCENT if st == "focus" else LINE
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(8)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 3
		sb.content_margin_bottom = 3
		name_box.add_theme_stylebox_override(st, sb)
	name_box.text = world.training_preset
	row.add_child(name_box)
	var save: = func():
		var p: = world.player
		var n: = name_box.text.strip_edges()
		if n == "":
			n = "%s Lv %d" % [tr(p.job_name()), p.level]
		var ok: = Save.save_training_preset({"name": n, "at": Time.get_datetime_string_from_system(false, true), 
			"build": RunSave.hero_snapshot(world), 
			"dummy": {"element": world.training_element, "hit": world.training_hit, "poise_inf": world.training_poise_inf}})
		if ok:
			world.training_preset = n
			_say(tr("Preset «%s» guardado.") % n)
		else:
			_say(tr("Máximo %d presets: borra uno para guardar otro.") % Save.TRAINING_PRESETS_MAX, false)
		world.play_sound("ui_click", 0.0, -4.0)
		_refresh()
	name_box.text_submitted.connect( func(_t: String): save.call())
	var sb2: = UiKit.button(tr("Guardar preset"), true)
	sb2.pressed.connect(save)
	row.add_child(sb2)
	_body.add_child(UiKit.label(tr("Guarda nivel, habilidades, atributos, equipo, bendiciones y los muñecos. Se carga solo aquí, sin gastar nada."), 11, SUB))
	_head(tr("Tus presets"))
	if list.is_empty():
		_body.add_child(UiKit.label(tr("Aún no guardas ninguno."), 12, SUB))
	for i in list.size():
		var idx: = i
		var pr: Dictionary = list[i]
		var b: Dictionary = pr.get("build", {})
		var cid: = str(b.get("class", ""))
		var lit: = str(pr.get("name", "")) == world.training_preset
		var box: = _row_box(lit)
		var h: = HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		box.add_child(h)
		var job_icon: Texture2D = menus._friend_job_icon(cid, str(b.get("job2", {}).get("id", "")) if b.get("job2") is Dictionary else "")
		if job_icon != null:
			h.add_child(UiKit.icon_rect(job_icon, 28))
		var col: = VBoxContainer.new()
		col.add_theme_constant_override("separation", 0)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(col)
		col.add_child(UiKit.label(str(pr.get("name", "")), 12, INK, true))
		col.add_child(UiKit.label("%s  ·  Base Lv %d  ·  %s" % [menus._class_title(cid) if GameData.CLASSES.has(cid) else cid, int(b.get("level", 1)), 
			str(pr.get("at", "")).substr(0, 16).replace("T", " ")], 10, SUB))
		h.add_child(_chip(tr("Cargar"), false, func(): _load(idx), 11))
		var del: = _chip(tr("¿Borrar?") if _confirm == idx else tr("Borrar"), false, func():
			if _confirm != idx:
				_confirm = idx
				_refresh()
				return
			_confirm = -1
			Save.delete_training_preset(idx)
			_refresh(), 11)
		if _confirm == idx:
			del.add_theme_color_override("font_color", BAD)
		h.add_child(del)
		_body.add_child(box)


func _load(idx: int) -> void :
	var list: = Save.training_presets()
	if idx < 0 or idx >= list.size():
		return
	var pr: Dictionary = list[idx]
	var b: Dictionary = pr.get("build", {})
	if not GameData.CLASSES.has(str(b.get("class", ""))):
		return
	var dummy: Dictionary = pr.get("dummy", {})
	world.training_element = str(dummy.get("element", world.training_element))
	world.training_hit = float(dummy.get("hit", world.training_hit))
	world.training_poise_inf = bool(dummy.get("poise_inf", world.training_poise_inf))
	world.training_preset = str(pr.get("name", ""))
	world.play_sound("equip_item", 0.0, -2.0)
	close()
	world.training_load_build(b)
