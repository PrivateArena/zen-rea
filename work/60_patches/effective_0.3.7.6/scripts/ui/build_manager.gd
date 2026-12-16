extends VBoxContainer



























const Potential = preload("res://scripts/core/potential.gd")
const RunPrefs = preload("res://scripts/ui/run_prefs.gd")
const Temple = preload("res://scripts/core/temple.gd")

const ACCENT: = Color(0.3, 0.42, 0.78)
const ACCENT_SOFT: = Color(0.9, 0.93, 1.0)
const INK: = Color(0.1, 0.13, 0.24)
const SUB: = Color(0.28, 0.3, 0.4)
const LINE: = Color(0.8, 0.83, 0.92)
const GOOD: = Color(0.15, 0.5, 0.22)
const BAD: = Color(0.72, 0.15, 0.15)
const GOLDEN: = Color(0.85, 0.62, 0.15)
const LEFT_W: = 452.0
const RIGHT_W: = 600.0
const CELL: = 40.0


const PIECE_MIN_H: = 300.0


const SIDE_W: = 272.0

const MID_W: = 230.0

const CELL_TOUCH: = 46.0


const PHONE_BOX: = Vector2(990, 530)
const TOUCH_H: = 34.0
const COLS: = 12

const DOLL_LEFT: = ["head", "mid", "low", "armor", "garment", "wings"]
const DOLL_RIGHT: = ["weapon", "shield", "shoes", "acc1", "acc2", "soul"]

const TABS: = [["sockets", "Huecos", "socket", "npc_socket", "Abstract"], ["trait", "Rasgo", "socket", "npc_socket", "Abstract"], 
	["refine", "Refino", "refiner", "npc_refiner", "Nakurusa"], ["grade", "Grado", "refiner", "npc_refiner", "Nakurusa"], 
	["star", "Potencial", "star_smith", "npc_star_smith", "Altair"]]


static var _state: = {}

var menus: Menus
var world: World
var cid: = ""

var back: = Callable()

var _sel: = "slot:weapon"
var _uid: = ""
var _tab: = "sockets"
var _filter: = "all"



var _piece_query: = ""
var _card_query: = ""

var _card_tier: = "all"
var _card_slot: = "all"
var _card_sort: = "name"


var _pact_query: = ""
var _plag_query: = ""
var _pet_query: = ""
var _dish_query: = ""

var _pet_kind: = "all"



var _pet_place: = "bonus"

var _pact_tab: = ""


var _plag_tab: = "attack"
var _note: = ""
var _note_ok: = true
var _confirm_delete: = -1
var _confirm_save: = -1




var _last_worn: = -1

var _phone_view: = "build"
var _top: VBoxContainer
var _left: VBoxContainer
var _right: VBoxContainer


func _ready() -> void :
	add_theme_constant_override("separation", 10)
	var st: Dictionary = _state.get(cid, {})
	_sel = str(st.get("sel", _sel))
	_uid = str(st.get("uid", ""))
	_tab = str(st.get("tab", _tab))
	_filter = str(st.get("filter", _filter))
	_phone_view = str(st.get("phone", _phone_view))
	_card_tier = str(st.get("ctier", _card_tier))
	_card_slot = str(st.get("cslot", _card_slot))
	_card_sort = str(st.get("csort", _card_sort))
	_pet_kind = str(st.get("pet", _pet_kind))
	_pet_place = str(st.get("pplace", _pet_place))
	_pact_tab = str(st.get("ptab", _pact_tab))
	_plag_tab = str(st.get("plag", _plag_tab))
	_top = VBoxContainer.new()
	add_child(_top)
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	if _touch():



		var box: = ScrollContainer.new()
		box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		box.custom_minimum_size = PHONE_BOX
		add_child(box)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_child(row)
	else:
		add_child(row)
	_left = VBoxContainer.new()
	_left.add_theme_constant_override("separation", 8)
	_left.custom_minimum_size.x = LEFT_W
	row.add_child(_left)
	_right = VBoxContainer.new()
	_right.add_theme_constant_override("separation", 8)
	_right.custom_minimum_size = Vector2(RIGHT_W if _touch() else _right_w(), 0.0 if _touch() else 470.0)
	row.add_child(_right)
	_refresh()


static func _touch() -> bool:
	return Menus.touch_ui()





static func _right_w() -> float:
	return maxf(RIGHT_W, _info_w() + 12.0 + SIDE_W + 24.0)




static func _info_w() -> float:
	return roundf(HoverCard.TEXT_W * UiKit.text_k()) + 22.0 + 16.0 + 14.0 + INFO_PAD.x + INFO_PAD.z



const INFO_PAD: = Vector4(4, 4, 10, 10)



static func _cols() -> int:
	return 6 if _touch() else COLS


static func _cell_px() -> float:
	return CELL_TOUCH if _touch() else CELL




static func _released(ev: InputEvent) -> bool:
	if not (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed):
		return false
	return not (_touch() and Menus.TouchScroll.dragged)


func _keep() -> void :
	_state[cid] = {"sel": _sel, "uid": _uid, "tab": _tab, "filter": _filter, "phone": _phone_view, 
		"ctier": _card_tier, "cslot": _card_slot, "csort": _card_sort, "pet": _pet_kind, "pplace": _pet_place, "ptab": _pact_tab, "plag": _plag_tab}


func _refresh() -> void :
	_keep()




	for box in [_top, _left, _right]:
		for c in (box as Node).get_children():
			if c is CanvasItem:
				(c as CanvasItem).visible = false
			c.queue_free()
	_build_top()
	var phone: = _touch()
	_left.visible = not phone or _phone_view == "build"
	_right.visible = not phone or _phone_view == "detail"
	if _left.visible:
		_build_left()
	if _right.visible:
		if phone:
			var back_b: = _chip(tr("← Tu build"), false, func():
				_phone_view = "build"
				_refresh())
			back_b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			_right.add_child(back_b)
		_build_right()



func _away(open: Callable) -> void :
	_keep()


	menus._hub_return = menus.show_build_manager.bind(cid, back)
	open.call()


func _say(text: String, ok: = true) -> void :
	_note = text
	_note_ok = ok




static func _card(bg: = Color(1, 1, 1, 0.97), border: = LINE, pad: = 10) -> PanelContainer:
	var p: = PanelContainer.new()
	var sb: = UiKit.panel_box(bg, border, 10, 1)
	sb.shadow_size = 0
	sb.set_content_margin_all(pad)
	p.add_theme_stylebox_override("panel", sb)
	return p


static func _head(text: String, extra: = "") -> HBoxContainer:
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var l: = UiKit.label(text.to_upper(), 11, Color(0.35, 0.4, 0.6), true)
	row.add_child(l)
	if extra != "":
		var e: = UiKit.label(extra, 11, SUB)
		e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		e.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(e)
	return row



func _chip(text: String, on: bool, cb: Callable, size: = 12) -> Button:
	var b: = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", UiKit.FONT_TITLE)
	b.add_theme_font_size_override("font_size", size)
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb: = StyleBoxFlat.new()
		sb.set_corner_radius_all(14)
		sb.content_margin_left = 11
		sb.content_margin_right = 11
		sb.content_margin_top = 4
		sb.content_margin_bottom = 5
		sb.anti_aliasing = true
		if on:
			sb.bg_color = ACCENT if st != "hover" else ACCENT.lightened(0.1)
			sb.border_color = ACCENT.darkened(0.2)
		else:
			sb.bg_color = Color.WHITE if st == "normal" else ACCENT_SOFT
			sb.border_color = LINE if st == "normal" else Color(0.6, 0.68, 0.88)
		sb.set_border_width_all(1)
		if st == "focus":
			sb.draw_center = false
			sb.border_color = Color(0.45, 0.55, 0.9)
			sb.set_border_width_all(2)
		b.add_theme_stylebox_override(st, sb)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, Color.WHITE if on else INK)
	if _touch():
		b.custom_minimum_size.y = TOUCH_H
	b.pressed.connect(cb)
	return b



static func _btn(text: String, cb: Callable, primary: = false, enabled: = true) -> Button:
	var b: = UiKit.button(text, primary)
	b.custom_minimum_size.y = 0
	b.add_theme_font_size_override("font_size", 12)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		var box: = b.get_theme_stylebox(st) as StyleBoxFlat
		if box != null:
			box.content_margin_top = 4
			box.content_margin_bottom = 5
			box.content_margin_left = 10
			box.content_margin_right = 10
	b.disabled = not enabled
	if _touch():
		b.custom_minimum_size.y = TOUCH_H
	b.pressed.connect(cb)
	return b


static func _line_edit(placeholder: String, width: float) -> LineEdit:
	var e: = LineEdit.new()
	e.placeholder_text = placeholder
	e.custom_minimum_size = Vector2(width, 0)
	e.add_theme_font_size_override("font_size", 12)
	e.add_theme_color_override("font_color", INK)
	e.add_theme_color_override("font_placeholder_color", Color(0.45, 0.47, 0.55))
	e.add_theme_color_override("caret_color", INK)
	for st in ["normal", "focus", "read_only"]:
		var sb: = StyleBoxFlat.new()
		sb.bg_color = Color.WHITE
		sb.border_color = ACCENT if st == "focus" else LINE
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(8)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 3
		sb.content_margin_bottom = 3
		e.add_theme_stylebox_override(st, sb)
	return e



func _clickable(card: PanelContainer, sel: String, hint: String) -> void :
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.tooltip_text = hint
	if _sel == sel:
		var sb: = card.get_theme_stylebox("panel") as StyleBoxFlat
		sb.border_color = ACCENT
		sb.set_border_width_all(2)
		sb.bg_color = ACCENT_SOFT
	card.gui_input.connect( func(ev: InputEvent):
		if _released(ev):
			_pick(sel))


func _pick(sel: String) -> void :

	if _touch():
		_phone_view = "detail"
	elif _sel == sel:
		return
	_sel = sel
	_note = ""
	if sel.begins_with("slot:"):
		_uid = str(Save.loadout(cid).get(sel.substr(5), ""))
	world.play_sound("ui_click", 0.0, -8.0)
	_refresh()





static func core_of(k: Variant) -> String:
	if not k is Dictionary:
		return ""
	var d: Dictionary = k
	var sorted: = func(v) -> Array:
		var a: Array = (v as Array).duplicate() if v is Array else []
		a.sort()
		return a
	var g: Dictionary = d.get("gear", {}) if d.get("gear") is Dictionary else {}
	var gear: = {}
	for s in g:
		if str(g[s]) != "":
			gear[str(s)] = str(g[s])
	var core: = {"gear": gear, "cards": sorted.call(d.get("cards")), "dishes": sorted.call(d.get("dishes")), 
		"pet": str(d.get("pet", "")), "pacts": sorted.call(d.get("pacts")), "plag": sorted.call(d.get("plag_on")), 
		"pick": str(d.get("plag_pick", ""))}


	if str(d.get("pet2", "")) != "":
		core["pet2"] = str(d.pet2)

	if d.get("comps") is Array and not (d.comps as Array).is_empty():
		core["comps"] = sorted.call(d.get("comps"))



	var skin: = str(d.get("pet_skin", ""))
	if skin != "" and skin != str(d.get("pet", "")):
		core["look"] = skin
	var skin2: = str(d.get("pet2_skin", ""))
	if skin2 != "" and skin2 != str(d.get("pet2", "")):
		core["look2"] = skin2
	return JSON.stringify(core, "", true)


func _build_top() -> void :
	var kind: = "kit:" + cid
	var sets: = Save.sets(kind)
	var now: = core_of(menus._kit_now(cid))
	if _last_worn >= sets.size():
		_last_worn = -1



	var on: = -1
	if _last_worn >= 0 and core_of(sets[_last_worn].value) == now:
		on = _last_worn
	else:
		for i in sets.size():
			if core_of(sets[i].value) == now:
				on = i
				break


	var target: = _last_worn if _last_worn >= 0 else on
	if _confirm_delete != target:
		_confirm_delete = -1
	if _confirm_save != target:
		_confirm_save = -1
	var card: = _card(Color(1, 1, 1, 0.97), LINE, 10)
	_top.add_child(card)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	card.add_child(col)




	var head: = HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	head.custom_minimum_size.y = 20
	col.add_child(head)
	head.add_child(UiKit.label((tr("Builds guardadas  %d / %d") % [sets.size(), Save.SETS_MAX]).to_upper(), 11, Color(0.35, 0.4, 0.6), true))
	var l: = UiKit.label(_note if _note != "" else tr("Guarda todo: equipo, cartas, mesa, mascota, pactos, plegarias, plagio, destierros y prioridad"), 
		11, (GOOD if _note_ok else BAD) if _note != "" else SUB, _note != "")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.clip_text = true
	l.custom_minimum_size.x = 40
	l.tooltip_text = _note
	l.mouse_filter = Control.MOUSE_FILTER_PASS if _note != "" else Control.MOUSE_FILTER_IGNORE
	head.add_child(l)
	_note = ""
	var strip: = ScrollContainer.new()
	strip.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	strip.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	strip.custom_minimum_size.y = (TOUCH_H if _touch() else 26.0) + 14.0
	col.add_child(strip)

	strip.gui_input.connect( func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			strip.scroll_horizontal += 60 if ev.button_index == MOUSE_BUTTON_WHEEL_DOWN else -60
			strip.accept_event())
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	strip.add_child(row)
	for i in sets.size():
		var idx: = i
		var s: Dictionary = sets[i]
		var b: = _chip(("✓ " if i == on else "▸ " if i == target else "") + str(s.name), i == on, func(): _wear(idx))
		b.tooltip_text = tr("Clic: ponerte esta build  ·  clic derecho: elegirla para guardar, renombrar o borrar") if not _touch() else tr("Ponerte esta build")
		b.gui_input.connect( func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT:
				b.accept_event()
				_last_worn = idx
				world.play_sound("ui_click", 0.0, -8.0)
				_refresh())
		row.add_child(b)
	if on < 0:
		var unsaved: = UiKit.tag(tr("SIN GUARDAR") if not sets.is_empty() else tr("AÚN NO GUARDAS NINGUNA"), Color(0.55, 0.58, 0.7), 10)
		unsaved.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		unsaved.tooltip_text = tr("Lo que llevas ahora no coincide con ninguna build guardada.")
		unsaved.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(unsaved)


	var tools: = HBoxContainer.new()
	tools.add_theme_constant_override("separation", 6)
	tools.custom_minimum_size.y = TOUCH_H if _touch() else 26.0
	col.add_child(tools)
	var name_box: = _line_edit(tr("Nombre de la build (granja, torre, prueba...)"), 230)
	if _touch():
		name_box.custom_minimum_size.y = TOUCH_H
	name_box.max_length = 18
	tools.add_child(name_box)
	var save_as: = func():
		var n: = name_box.text.strip_edges()
		if n == "":



			var num: = 1
			while sets.any( func(x): return str(x.name) == tr("Build %d") % num):
				num += 1
			n = tr("Build %d") % num
		var existed: = sets.any( func(x): return str(x.name) == n)
		if Save.save_set(kind, n, menus._kit_now(cid)):
			world.play_sound("ui_click", 0.0, -2.0)
			_say((tr("Build «%s» actualizada.") if existed else tr("Build «%s» guardada.")) % n)
			for i in Save.sets(kind).size():
				if str(Save.sets(kind)[i].name) == n:
					_last_worn = i
		else:
			_say(tr("Máximo %d builds: borra una para guardar otra.") % Save.SETS_MAX, false)
		_refresh()
	name_box.text_submitted.connect( func(_t: String): save_as.call())
	tools.add_child(_btn(tr("Guardar como nueva"), save_as, true))
	if target >= 0:
		var tname: = str(sets[target].name)


		if on != target:
			var sv: = _btn(tr("¿Reemplazar «%s»?") % tname if _confirm_save == target else tr("Guardar en «%s»") % tname, func():
				if _confirm_save != target:
					_confirm_save = target
					_confirm_delete = -1
					_refresh()
					return
				Save.update_set(kind, target, menus._kit_now(cid))
				_confirm_save = -1
				world.play_sound("ui_click", 0.0, -2.0)
				_say(tr("Build «%s» actualizada.") % tname)
				_refresh())
			sv.tooltip_text = tr("Guarda lo que llevas ahora en esta build (su nombre se queda).")
			tools.add_child(sv)
		tools.add_child(_btn(tr("Renombrar"), func():
			var n: = name_box.text.strip_edges()
			if n == "":
				_say(tr("Escribe el nombre nuevo en la casilla y pulsa «Renombrar»."), false)
			elif Save.rename_set(kind, target, n):
				world.play_sound("ui_click", 0.0, -4.0)
				_say(tr("«%s» ahora se llama «%s».") % [tname, n])
			else:
				_say(tr("Ya hay una build con ese nombre."), false)
			_refresh()))
		var del_text: = tr("¿Borrar «%s»?") % tname if _confirm_delete == target else tr("Borrar «%s»") % tname
		var del: = _btn(del_text, func():
			if _confirm_delete != target:
				_confirm_delete = target
				_confirm_save = -1
				_refresh()
				return
			Save.delete_set(kind, target)
			_confirm_delete = -1
			_last_worn = -1
			world.play_sound("ui_click", 0.0, -4.0)
			_say(tr("Build «%s» borrada.") % tname)
			_refresh())
		if _confirm_delete == target:
			del.add_theme_color_override("font_color", BAD)
			del.add_theme_color_override("font_hover_color", BAD)
		tools.add_child(del)


func _wear(idx: int) -> void :
	var sets: = Save.sets("kit:" + cid)
	if idx < 0 or idx >= sets.size():
		return
	var s: Dictionary = sets[idx]
	var note: String = menus._kit_apply(cid, s.value)
	_confirm_delete = -1
	_confirm_save = -1
	_last_worn = idx
	world.play_sound("equip_item", 0.0, -2.0)
	_say(tr("Build «%s» puesta.") % str(s.name) + ("  " + note if note != "" else ""), note == "" or note == menus.kit_note_good)
	if _sel.begins_with("slot:"):
		_uid = str(Save.loadout(cid).get(_sel.substr(5), ""))
	if world.net != null and world.net.mode != "":
		world.net.update_class(cid)
	_refresh()




func _build_left() -> void :
	var lo: = Save.loadout(cid)


	var col_a: VBoxContainer = _left
	var col_b: VBoxContainer = _left




	var col_c: VBoxContainer = null
	if not _touch():
		var three: = HBoxContainer.new()
		three.add_theme_constant_override("separation", 8)
		_left.add_child(three)
		col_a = VBoxContainer.new()
		col_a.add_theme_constant_override("separation", 8)
		col_a.custom_minimum_size.x = LEFT_W
		three.add_child(col_a)
		col_b = col_a
		col_c = VBoxContainer.new()
		col_c.add_theme_constant_override("separation", 8)
		col_c.custom_minimum_size.x = MID_W
		three.add_child(col_c)
	if _touch():
		var two: = HBoxContainer.new()
		two.add_theme_constant_override("separation", 10)
		_left.add_child(two)
		col_a = VBoxContainer.new()
		col_a.custom_minimum_size.x = LEFT_W
		two.add_child(col_a)
		col_b = VBoxContainer.new()
		col_b.add_theme_constant_override("separation", 8)
		col_b.custom_minimum_size.x = LEFT_W
		two.add_child(col_b)

	var doll: = _card()
	col_a.add_child(doll)
	var dcol: = VBoxContainer.new()
	dcol.add_theme_constant_override("separation", 6)
	doll.add_child(dcol)
	dcol.add_child(_head(tr("Equipo inicial"), tr("%d / %d piezas  ·  legendarias %d / %d") % [Save.loadout_pieces(cid), Save.loadout_cap(), 
		_legend_count(lo), GameData.loadout_legend_max(cid)]))
	var drow: = HBoxContainer.new()
	drow.add_theme_constant_override("separation", 6)
	dcol.add_child(drow)
	var lcol: = VBoxContainer.new()
	lcol.add_theme_constant_override("separation", 4)
	drow.add_child(lcol)
	var mid: = PanelContainer.new()
	var msb: = UiKit.panel_box(Color(0.93, 0.95, 1.0), Color(0.86, 0.89, 0.96), 10, 1)
	msb.shadow_size = 0
	mid.add_theme_stylebox_override("panel", msb)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	drow.add_child(mid)
	var look: = Save.look(cid)
	var shown: Dictionary = GameData.shown_job(cid, look)
	var views: = Equipment.loadout_views(cid)
	var hero_col: = VBoxContainer.new()
	hero_col.add_theme_constant_override("separation", 2)
	hero_col.alignment = BoxContainer.ALIGNMENT_CENTER
	mid.add_child(hero_col)
	var portrait: Control = menus._job_portrait(shown.body, shown.weapon, "", look, views.head, views.extras, 150.0, true)
	portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hero_col.add_child(portrait)
	var jn: = UiKit.label(menus._class_title(cid), 12, INK, true)
	jn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero_col.add_child(jn)
	var lvl: = UiKit.label(tr("Nivel de clase %d") % int(Save.class_progress(cid).level), 10, SUB)
	lvl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero_col.add_child(lvl)






	if Save.rule_open(cid):
		var rules: = HFlowContainer.new()
		rules.alignment = FlowContainer.ALIGNMENT_CENTER
		rules.add_theme_constant_override("h_separation", 4)
		rules.add_theme_constant_override("v_separation", 3)
		rules.custom_minimum_size.x = 200
		hero_col.add_child(rules)
		for k in GameData.class_rules(GameData.class_rule_ids(cid)):
			rules.add_child(HoverCard.rule_chip(str(k), 10))
	var st_b: = _chip(tr("Estado al empezar"), false, func(): menus.show_start_stats(cid), 10)
	st_b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hero_col.add_child(st_b)
	var rcol: = VBoxContainer.new()
	rcol.add_theme_constant_override("separation", 4)
	drow.add_child(rcol)




	var right_keys: Array = DOLL_RIGHT + (["soul2"] if GameData.soul2_class(cid) else [])
	var short: = right_keys.size() > DOLL_RIGHT.size()
	for k in DOLL_LEFT:
		lcol.add_child(_slot_pill(k, lo, false, short))
	for k in right_keys:
		rcol.add_child(_slot_pill(k, lo, true, short))

	var cards: = _card()
	_clickable(cards, "cards", tr("Cambiar las cartas del Álbum"))
	col_b.add_child(cards)
	var ccol: = VBoxContainer.new()
	ccol.add_theme_constant_override("separation", 4)
	ccol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cards.add_child(ccol)
	var eq: = Save.equipped_cards()
	ccol.add_child(_head(tr("Cartas del Álbum"), tr("%d / %d  ·  en cada partida") % [eq.size(), GameData.card_slots()]))
	var crow: = HBoxContainer.new()
	crow.add_theme_constant_override("separation", 4)
	crow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ccol.add_child(crow)
	for i in GameData.card_slots():
		if i < eq.size() and GameData.CARDS.has(str(eq[i])):
			var art: = menus._card_art(str(eq[i]), Vector2(24, 34))
			menus._set_hover(art, menus._card_hover(str(eq[i])))
			art.mouse_filter = Control.MOUSE_FILTER_PASS
			crow.add_child(art)
		else:
			crow.add_child(_empty_socket(Vector2(24, 34)))


	if bool(GameData.CLASSES.get(cid, {}).get("custom", false)):
		_sn_card(col_b)


	var row1: BoxContainer = VBoxContainer.new() if col_c != null else HBoxContainer.new()
	row1.add_theme_constant_override("separation", 8)
	(col_c if col_c != null else col_b).add_child(row1)
	var row2: BoxContainer = VBoxContainer.new() if col_c != null else HBoxContainer.new()
	row2.add_theme_constant_override("separation", 8)
	(col_c if col_c != null else col_b).add_child(row2)
	var dishes: = Save.dishes()
	var table: = _mini_card(tr("Mesa de Klaws"), "%d / %d" % [dishes.size(), Save.cook_level()], "dishes", tr("Cambiar los platos"))
	row1.add_child(table.get_parent().get_parent())
	for dish in dishes:
		var r: Dictionary = GameData.RECIPES[dish]
		var ic: = UiKit.icon_rect(menus._item_icon(str(r.icon)), 24)
		menus._set_hover(ic, {"icon": menus._item_icon(str(r.icon)), "title": tr(str(r.name)), "desc": tr(str(r.desc))})
		ic.mouse_filter = Control.MOUSE_FILTER_PASS
		table.add_child(ic)
	if dishes.is_empty():
		table.add_child(UiKit.label(tr("Ninguno"), 11, SUB))
	var pet: = Save.active_pet()
	var petc: = _mini_card(tr("Mascota"), "", "pet", tr("Cambiar la mascota"))
	row1.add_child(petc.get_parent().get_parent())


	var also: = []
	for c in Save.companions():
		also.append([c, tr("Compañero salvaje") if c == Save.wild_companion() else tr("Compañero")])
	if Save.wild_bond_here() and Save.second_pet() != "":
		also.append([Save.second_pet(), tr("Vínculo")])
	if pet != "":
		petc.add_child(UiKit.icon_rect(StagePreview._cropped(pet), 24))
		var pl: = UiKit.label(tr(str(GameData.PETS[pet].name)), 11, INK, true)
		pl.custom_minimum_size.x = maxf(60.0, 140.0 - 24.0 * also.size())
		UiKit.fit_dots(pl)
		petc.add_child(pl)
	elif also.is_empty():
		petc.add_child(UiKit.label(tr("Ninguna"), 11, SUB))
	for a in also:
		var ic: = UiKit.icon_rect(StagePreview._cropped(str(a[0])), 20)
		menus._set_hover(ic, {"icon": StagePreview._cropped(str(a[0])), "title": tr(str(GameData.PETS[a[0]].name)), "tag": str(a[1]), 
			"desc": tr(str(GameData.PETS[a[0]].get("desc", "")))})
		ic.mouse_filter = Control.MOUSE_FILTER_PASS
		petc.add_child(ic)
	var plag: = _mini_card(tr("Plagio"), "", "plag", tr("Cambiar las copias de Plagio"))
	row2.add_child(plag.get_parent().get_parent())
	var copies: Array = Save.plagiarism_picks()


	if cid == "thief":
		for id in Save.plagiarism_active():
			if not copies.has(id):
				copies.append(id)
	for id in copies:
		var ic: = UiKit.icon_rect(UiKit.skill_icon(str(id)), 24)
		menus._set_hover(ic, {"icon": UiKit.skill_icon(str(id)), "title": tr(str(GameData.SKILLS[id].name)), "desc": menus._skill_desc(str(id), true)})
		ic.mouse_filter = Control.MOUSE_FILTER_PASS
		plag.add_child(ic)
	if copies.is_empty():
		plag.add_child(UiKit.label(tr("Ninguno"), 11, SUB))
	var pacts: = Save.pacts(cid)

	var pactc: = _mini_card(tr("Pactos de Gray"), "%d / %d" % [pacts.size(), GameData.MAX_PACTS], "pacts", tr("Cambiar los pactos con Gray"))
	row2.add_child(pactc.get_parent().get_parent())
	for id in pacts:
		var pd: Dictionary = GameData.PACTS[id]
		var ic: = UiKit.icon_rect(UiKit.skill_icon(str(pd.icon)), 24)
		menus._set_hover(ic, {"icon": UiKit.skill_icon(str(pd.icon)), "title": tr(str(pd.name)), "desc": tr(str(pd.desc))})
		ic.mouse_filter = Control.MOUSE_FILTER_PASS
		pactc.add_child(ic)
	if pacts.is_empty():
		pactc.add_child(UiKit.label(tr("Ninguno"), 11, SUB))


	var row3: = HBoxContainer.new()
	row3.add_theme_constant_override("separation", 8)
	col_b.add_child(row3)
	_prayers_card(row3)


	var kind: = _ammo_kind()
	if kind != "":
		var am: = _mini_card(tr(str(GameData.AMMO_NAMES[kind])), tr("Munición inicial"), "ammo", tr("Elegir con qué munición empiezas cada partida"))
		row3.add_child(am.get_parent().get_parent())
		var id: = _start_ammo(kind)
		var a: Dictionary = GameData.AMMO[kind][id]
		var ic: = UiKit.icon_rect(menus._item_icon(id), 24)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		am.add_child(ic)
		am.add_child(UiKit.label(tr(str(a.name)), 11, INK, true))
		am.add_child(UiKit.label(GameData.ammo_kind(a), 11, SUB))

	var run: = HBoxContainer.new()
	run.add_theme_constant_override("separation", 8)
	col_b.add_child(run)

	var bans: Array = Player.saved_bans(cid)
	var favs: Array = Player.saved_favs(cid)
	var pb: = _btn(tr("Destierros y favoritas (%d · ★%d)") % [bans.size(), favs.size()], func():
		_keep()
		RunPrefs.open(menus, cid, false, func(): _refresh()))
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	run.add_child(pb)
	var order: Array = menus._class_setting("pick_order", cid, [])
	var prio: = _btn(tr("Prioridad de mejoras (%d)") % order.size() if not order.is_empty() else tr("Prioridad de mejoras"), func():
		_keep()
		menus.show_pick_order(cid))
	prio.tooltip_text = tr("Qué sube primero «Elegir al azar» con esta clase, y hasta qué nivel.")
	prio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	run.add_child(prio)




func _sn_card(host: Container) -> void :
	var d: Dictionary = GameData.CLASSES[cid]
	var sn: = Save.sn_build()
	var acts: Array = sn.get("skills", [])
	var pas: Array = sn.get("passives", [])
	var row: = _mini_card(tr("Habilidades del Super Novice"), 
		tr("activas %d / %d  ·  pasivas %d / %d") % [acts.size(), int(d.max_skills), pas.size(), int(d.max_passives)], "", 
		tr("Elegir qué habilidades y pasivas pueden salirte al subir de nivel"))
	var card: Control = row.get_parent().get_parent()
	host.add_child(card)
	for id in acts + pas:
		if not GameData.SKILLS.has(str(id)):
			continue
		var ic: = UiKit.icon_rect(UiKit.skill_icon(str(id)), 24)
		menus._set_hover(ic, {"icon": UiKit.skill_icon(str(id)), "title": tr(str(GameData.SKILLS[id].name)), "desc": menus._skill_desc(str(id), true)})
		ic.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(ic)
	if acts.is_empty() and pas.is_empty():
		row.add_child(UiKit.label(tr("Ninguna"), 11, SUB))

	var again: = menus.show_build_manager.bind(cid, back)
	card.gui_input.connect( func(ev: InputEvent):
		if _released(ev):
			_keep()
			world.play_sound("ui_click", 0.0, -8.0)
			menus.show_sn_build(again))


static func _legend_count(lo: Dictionary) -> int:
	var n: = 0
	for k in lo:

		if k == "soul2":
			continue
		var it: = Save.storage_item(str(lo[k]))
		if not it.is_empty() and Equipment.is_legendary(it):
			n += 1
	return n




func _mini_card(title: String, count: String, sel: String, hint: String) -> HBoxContainer:
	var card: = _card(Color(1, 1, 1, 0.97), LINE, 8)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_stretch_ratio = 1.0
	if sel != "":
		_clickable(card, sel, hint)
	else:
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.tooltip_text = hint
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(col)
	col.add_child(_head(title, count))
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.custom_minimum_size.y = 26
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(row)
	return row


func _empty_socket(size: Vector2) -> Control:
	var p: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.95, 0.96, 0.99)
	sb.border_color = Color(0.78, 0.81, 0.9)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	p.add_theme_stylebox_override("panel", sb)
	p.custom_minimum_size = size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p




func _slot_pill(key: String, lo: Dictionary, right: bool, short: = false) -> Control:
	var it: = Save.storage_item(str(lo.get(key, "")))
	var closed: = (key == "soul" and not GameData.soul_slot_open(cid)) or (key == "wings" and not GameData.wings_slot_open(cid)) or (key == "soul2" and not GameData.soul2_slot_open(cid))
	var both: = key == "shield" and it.is_empty() and Menus._hands_full(lo) and not Menus._akimbo_two(cid, lo)
	var sel: = "slot:" + key
	var pill: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.set_corner_radius_all(18)
	sb.anti_aliasing = true
	sb.content_margin_left = 6
	sb.content_margin_right = 8
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	sb.bg_color = Color(0.96, 0.97, 0.99) if it.is_empty() else Color.WHITE
	sb.border_color = Equipment.item_color(it) if not it.is_empty() else LINE
	sb.set_border_width_all(1)
	if _sel == sel:
		sb.border_color = ACCENT
		sb.bg_color = ACCENT_SOFT
		sb.set_border_width_all(2)
	pill.add_theme_stylebox_override("panel", sb)
	pill.custom_minimum_size = Vector2(156, 34 if short else 40)
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if right:
		row.alignment = BoxContainer.ALIGNMENT_END
	pill.add_child(row)
	var icon_box: = PanelContainer.new()
	var ib: = StyleBoxFlat.new()
	ib.bg_color = Color(0.93, 0.95, 1.0)
	ib.set_corner_radius_all(14)
	ib.set_content_margin_all(2)
	icon_box.add_theme_stylebox_override("panel", ib)
	icon_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not it.is_empty():
		icon_box.add_child(UiKit.icon_rect(menus._item_icon(Equipment.item_def(it).icon), 26))
	else:
		var hole: = Control.new()
		hole.custom_minimum_size = Vector2(26, 26)
		icon_box.add_child(hole)
	var texts: = VBoxContainer.new()
	texts.add_theme_constant_override("separation", 0)
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var name_l: Label
	if not it.is_empty():
		name_l = UiKit.label(Equipment.item_name(it), 11, Equipment.item_color(it).darkened(0.25), true)
	else:
		name_l = UiKit.label(menus._kafra_slot_name(key) + ("  ·  " + tr("dos manos") if both else ""), 11, Color(0.5, 0.52, 0.62))
	name_l.custom_minimum_size.x = 98
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if right else HORIZONTAL_ALIGNMENT_LEFT
	UiKit.fit_dots(name_l)
	texts.add_child(name_l)
	var n: = Equipment.sockets(it) if not it.is_empty() else 0
	if n > 0:
		var dots: = HBoxContainer.new()
		dots.add_theme_constant_override("separation", 2)
		dots.alignment = BoxContainer.ALIGNMENT_END if right else BoxContainer.ALIGNMENT_BEGIN
		var et: Array = it.get("eternal", [])
		for i in n:
			var d: = ColorRect.new()
			d.custom_minimum_size = Vector2(7, 7)
			d.color = Color(0.35, 0.3, 0.6) if i < et.size() else Color(0.82, 0.84, 0.92)
			dots.add_child(d)
		texts.add_child(dots)
	if right:
		row.add_child(texts)
		row.add_child(icon_box)
	else:
		row.add_child(icon_box)
		row.add_child(texts)
	if closed:
		pill.modulate = Color(1, 1, 1, 0.55)
		pill.tooltip_text = tr("Ranura cerrada") if key != "soul2" else menus._kafra_slot_name(key) + "\n" + Menus._slot_shut_why(cid, key)
		return pill

	var soul2_why: Array = [tr("Solo el Creator: otra alma, que no cuenta para el límite de únicas.")] if key == "soul2" else []
	if key == "soul2" and it.is_empty():
		pill.tooltip_text = tr("Clic: ver en el almacén las piezas de esta ranura") + "\n" + str(soul2_why[0])
	elif not it.is_empty():
		menus._set_hover(pill, menus._item_hover(it, soul2_why, [tr("Clic: ver en el almacén las piezas de esta ranura") if _touch()
			else tr("Clic: ver en el almacén las piezas de esta ranura  ·  clic derecho: quitarla")]))
	else:
		pill.tooltip_text = tr("Clic: ver en el almacén las piezas de esta ranura")
	pill.mouse_filter = Control.MOUSE_FILTER_STOP
	pill.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pill.gui_input.connect( func(ev: InputEvent):

		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT and not it.is_empty() and not _touch():
			pill.accept_event()
			_unequip(key)
			return
		if _released(ev):
			_pick(sel))
	return pill




func _build_right() -> void :
	if _sel.begins_with("slot:"):
		_slot_view(_sel.substr(5))
	elif _sel == "cards":
		_cards_view()
	elif _sel == "dishes":
		_dishes_view()
	elif _sel == "pet":
		_pet_view()
	elif _sel == "plag":
		_plag_view()
	elif _sel == "pacts":
		_pacts_view()
	elif _sel == "prayers":
		_prayers_view()
	elif _sel == "ammo" and _ammo_kind() != "":
		_ammo_view()




func _ammo_kind() -> String:
	var d: Dictionary = GameData.CLASSES.get(cid, {})
	if bool(d.get("custom", false)):
		return str(GameData.sn_def(Save.sn_build()).get("ammo", ""))
	if d.has("ammo"):
		return str(d.ammo)
	return "arrows" if cid == "thief" else ""




func _start_ammo(kind: String) -> String:
	var id: = str(Player.start_ammo(cid).get(kind, ""))
	return id if GameData.AMMO[kind].has(id) else str(GameData.AMMO[kind].keys()[0])


func _ammo_view() -> void :
	var kind: = _ammo_kind()
	var on: = _start_ammo(kind)

	var hint: = tr("Cada partida empieza con esta.") + " " + (tr("Los arqueros y pistoleros cambian el tipo de munición tocando el Carcaj.") if _touch()
		else tr("Los arqueros y pistoleros cambian el tipo de munición con C / V (o haciendo clic en el Carcaj)."))
	if cid == "thief":
		hint += " " + tr("Solo con un arco en la mano (Rogue, Stalker).")
	var col: = _picker(tr(str(GameData.AMMO_NAMES[kind])), tr("Munición inicial"), hint)
	var list: = VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	col.add_child(_scroll(list, 360))
	for id in GameData.AMMO[kind]:
		var a: Dictionary = GameData.AMMO[kind][id]
		var row: = _list_row(menus._item_icon(str(id)), tr(str(a.name)), GameData.ammo_kind(a), str(id) == on)
		list.add_child(row)
		var pick: = str(id)
		row.gui_input.connect( func(ev: InputEvent):
			if _released(ev):
				var now: = Player.start_ammo(cid)
				now[kind] = pick
				Menus._set_class_setting("start_ammo", cid, now)
				Save.flush()
				world.play_sound("ui_click", 0.0, -6.0)
				_refresh())



func _pieces_for(key: String) -> Array:
	var want: = Equipment.slot_kind(key)
	var out: Array = []
	for it in Save.storage():
		var t: = Equipment.item_type(it)
		if t == want or (key == "shield" and t == "weapon" and Menus._loadout_left_ok(cid, it)):
			out.append(it)
	return out


func _slot_view(key: String) -> void :
	var lo: = Save.loadout(cid)
	var all: = _pieces_for(key)
	var shown: = all.filter( func(it): return _passes(it))



	var at: = {}
	for i in all.size():
		at[str(all[i].get("uid", ""))] = i
	shown.sort_custom( func(a, b):
		var ua: = Menus._class_can_use(cid, a)
		var ub: = Menus._class_can_use(cid, b)
		if ua != ub:
			return ua
		var sa: = Equipment.score(a)
		var sb: = Equipment.score(b)
		if sa != sb:
			return sa > sb
		return int(at.get(str(a.get("uid", "")), 0)) < int(at.get(str(b.get("uid", "")), 0)))


	var host: Container = _right
	if _touch():
		host = HBoxContainer.new()
		host.add_theme_constant_override("separation", 8)
		_right.add_child(host)
	var store: = _card()
	host.add_child(store)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	store.add_child(col)
	var title: = HBoxContainer.new()
	title.add_theme_constant_override("separation", 6)
	col.add_child(title)
	var tl: = UiKit.label(tr("Almacén Kafra  ·  %s") % menus._kafra_slot_name(key), 15, INK, true)
	title.add_child(tl)
	title.add_child(UiKit.label("(%d)" % all.size(), 13, SUB))
	var gap: = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_child(gap)

	var filters: Container = title
	if _touch():
		var flow: = HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 4)
		flow.add_theme_constant_override("v_separation", 4)
		flow.custom_minimum_size.x = _cols() * (_cell_px() + 6.0)
		col.add_child(flow)
		filters = flow
	for f in [["all", tr("Todas")], ["mine", tr("De mi clase")], ["plus", tr("+7 o más")], ["legend", tr("Legendarias")], ["lock", tr("Bloqueadas")]]:
		var fid: = str(f[0])
		filters.add_child(_chip(str(f[1]), _filter == fid, func():
			_filter = fid
			_refresh(), 11))

	var find: = _line_edit(tr("Buscar: nombre, set, efecto..."), _cols() * (_cell_px() + 6.0))
	find.text = _piece_query
	find.clear_button_enabled = true
	col.add_child(find)

	var grid: = GridContainer.new()
	grid.columns = _cols()
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	var scroll: = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(_cols() * (_cell_px() + 6.0), 3 * (_cell_px() + 6.0))
	scroll.add_child(grid)
	col.add_child(scroll)
	if _uid != "" and Save.storage_item(_uid).is_empty():
		_uid = ""
	if _uid == "":
		_uid = str(lo.get(key, ""))
	if _uid == "" and not shown.is_empty():
		_uid = str(shown[0].uid)
	for it in shown:
		var cell: = _cell(it, key, lo)
		cell.set_meta("bm_text", Menus._fold(menus._store_text(it)))
		grid.add_child(cell)
	for i in maxi(0, _cols() * 2 - shown.size()):
		grid.add_child(_empty_socket(Vector2(_cell_px(), _cell_px())))
	var sift: = func():
		var needle: = Menus._fold(_piece_query.strip_edges())
		for c in grid.get_children():
			c.visible = needle == "" if not c.has_meta("bm_text") else (needle == "" or str(c.get_meta("bm_text")).contains(needle))
	find.text_changed.connect( func(t: String):
		_piece_query = t
		sift.call())
	sift.call()
	if shown.is_empty():
		var none: = UiKit.label(tr("No tienes piezas para esta ranura con este filtro.") if not all.is_empty()
			else tr("No tienes piezas para esta ranura: llévate una al almacén al terminar una partida."), 12, SUB)
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.custom_minimum_size.x = _cols() * (_cell_px() + 6.0)
		col.add_child(none)
	var legend: = UiKit.label(tr("+N refino  ·  borde = grado  ·  candado = bloqueada  ·  ★ en un equipo inicial  ·  ● en esta build  ·  otra vez sobre la elegida: equipar") if _touch()
		else tr("+N refino  ·  borde = grado  ·  candado = bloqueada  ·  ★ en un equipo inicial  ·  ● en esta build  ·  otra vez sobre la elegida o clic derecho: equipar"), 10, SUB)
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legend.custom_minimum_size.x = _cols() * (_cell_px() + 6.0)
	col.add_child(legend)

	var it: = Save.storage_item(_uid)
	if it.is_empty():
		var hint: = _card(Color(0.97, 0.98, 1.0), LINE, 12)
		host.add_child(hint)
		var hl: = UiKit.label(tr("Elige una pieza del almacén para verla, equiparla o mejorarla.") if lo.get(key, "") == ""
			else tr("Elige una pieza del almacén para verla, equiparla o mejorarla."), 12, SUB)
		hint.add_child(hl)
		return
	_piece_view(it, key, lo, host)


func _passes(it: Dictionary) -> bool:
	match _filter:
		"mine":
			return Menus._class_can_use(cid, it)
		"plus":
			return int(it.get("refine", 0)) >= 7
		"legend":
			return Equipment.is_legendary(it) or Equipment.is_unique(it)
		"lock":
			return Equipment.is_locked(it)
	return true





func _cell(it: Dictionary, key: String, lo: Dictionary) -> Control:
	var uid: = str(it.uid)
	var chosen: = uid == _uid
	var cell: = PanelContainer.new()
	cell.custom_minimum_size = Vector2(_cell_px(), _cell_px())
	var sb: StyleBoxFlat = menus._cell_box(Equipment.item_color(it), true, 3 if chosen else 2)
	if chosen:
		sb.bg_color = ACCENT_SOFT
		sb.border_color = ACCENT
	cell.add_theme_stylebox_override("panel", sb)
	menus._grade_deco(cell, it)
	var layer: = Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(layer)
	var ic: = UiKit.icon_rect(menus._item_icon(Equipment.item_def(it).icon), 30)
	ic.position = Vector2(2, 2)
	ic.size = Vector2(30, 30)
	if not Menus._class_can_use(cid, it):
		ic.modulate = Color(1, 1, 1, 0.3)
	layer.add_child(ic)
	if int(it.get("refine", 0)) > 0:
		var tag: = menus._ro_text("+%d" % int(it.refine), 11, Color(0.1, 0.12, 0.3), true)
		tag.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.95))
		tag.add_theme_constant_override("outline_size", 4)
		tag.position = Vector2(-1, -4)
		layer.add_child(tag)
	var owner: = Save.loadout_owner(uid)
	if owner != "":
		var star: = menus._ro_text("★", 12, Color(1.0, 0.82, 0.25), false)
		star.add_theme_font_override("font", ThemeDB.fallback_font)
		star.add_theme_color_override("font_outline_color", Color(0.3, 0.18, 0.0))
		star.add_theme_constant_override("outline_size", 4)
		star.position = Vector2(22, -5)
		layer.add_child(star)
	if lo.values().has(uid):
		var dot: = ColorRect.new()
		dot.color = Color(0.2, 0.7, 0.3)
		dot.size = Vector2(7, 7)
		dot.position = Vector2(26, 26)
		layer.add_child(dot)
	if Equipment.is_locked(it):
		layer.add_child(menus._padlock(Vector2(1, 21)))
	var feet: Array = [tr("En el equipo de: %s") % menus._owners_text(uid)] if owner != "" else []
	var worn: = str(lo.get(key, "")) == uid
	var hint: = (tr("Toca: elegirla  ·  otra vez: equiparla") if _touch() else tr("Clic: elegirla  ·  otra vez o clic derecho: equiparla"))\
	if not worn else (tr("Equipada en esta ranura") if _touch() else tr("Equipada en esta ranura  ·  clic derecho: quitarla"))



	cell.tooltip_text = ""


	if not chosen:
		cell.set_meta("hover_fn", func(): return menus._item_hover(it, feet, [hint]))
	cell.set_meta("bm_uid", uid)
	cell.mouse_filter = Control.MOUSE_FILTER_STOP
	cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


	cell.gui_input.connect( func(ev: InputEvent):

		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT and not _touch():
			cell.accept_event()
			if worn:
				_unequip(key)
			else:
				_equip(uid, key)
			return
		if not _released(ev):
			return
		if _uid == uid:
			if not worn:
				_equip(uid, key)
			return
		_uid = uid
		world.play_sound("ui_click", 0.0, -10.0)
		_refresh())
	return cell


func _equip(uid: String, key: String) -> void :
	var it: = Save.storage_item(uid)
	if it.is_empty():
		return

	var why: = Menus._loadout_block(cid, it, key)
	if why != "":
		_say(why, false)
		world.play_sound("ui_error", 0.0, -6.0)
		_refresh()
		return
	Save.set_loadout_slot(cid, key, uid)
	var msg: = tr("%s en el equipo inicial.") % tr(str(Equipment.item_def(it).name))
	if key == "weapon" and Menus._left_blocked(cid, Save.loadout(cid)):
		Save.set_loadout_slot(cid, "shield", "")
		msg += " " + tr("Ocupa las dos manos: lo de la mano izquierda vuelve al almacén.")
	world.play_sound("equip_item", 0.0, -2.0)
	_uid = uid
	_say(msg)
	if world.net != null and world.net.mode != "":
		world.net.update_class(cid)
	_refresh()


func _unequip(key: String) -> void :
	Save.set_loadout_slot(cid, key, "")
	world.play_sound("ui_click", 0.0, -4.0)
	_say(tr("La ranura queda libre: la pieza vuelve al almacén."))
	if world.net != null and world.net.mode != "":
		world.net.update_class(cid)
	_refresh()




func _piece_view(it: Dictionary, key: String, lo: Dictionary, host: Container) -> void :
	var uid: = str(it.uid)
	var card: = _card()
	host.add_child(card)
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	card.add_child(row)
	var info: = HoverCard.build(menus._item_hover(it))
	info.size_flags_vertical = Control.SIZE_SHRINK_BEGIN



	var still: = not _touch()
	if still:
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL



		var isc: = ScrollContainer.new()
		isc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		isc.custom_minimum_size = Vector2(_info_w(), PIECE_MIN_H)
		isc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var pad: = MarginContainer.new()
		pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pad.add_theme_constant_override("margin_left", int(INFO_PAD.x))
		pad.add_theme_constant_override("margin_top", int(INFO_PAD.y))
		pad.add_theme_constant_override("margin_right", int(INFO_PAD.z))
		pad.add_theme_constant_override("margin_bottom", int(INFO_PAD.w))
		pad.add_child(info)
		isc.add_child(pad)
		row.add_child(isc)
	else:
		row.add_child(info)
	var side: = VBoxContainer.new()
	side.add_theme_constant_override("separation", 8)
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if still:
		side.custom_minimum_size.x = SIDE_W
	row.add_child(side)

	var acts: = HBoxContainer.new()
	acts.add_theme_constant_override("separation", 6)
	side.add_child(acts)
	var worn_here: = str(lo.get(key, "")) == uid
	if worn_here:
		acts.add_child(UiKit.tag(tr("✓ EQUIPADA"), GOOD))
		acts.add_child(_btn(tr("Quitar"), func(): _unequip(key)))
	else:
		var why: = Menus._loadout_block(cid, it, key)
		var eb: = _btn(tr("Equipar en %s") % menus._kafra_slot_name(key), func(): _equip(uid, key), true, why == "")
		if why != "":
			eb.tooltip_text = why
		acts.add_child(eb)


	var keep: = HBoxContainer.new()
	keep.add_theme_constant_override("separation", 6)
	side.add_child(keep)
	var locked: = Equipment.is_locked(it)
	keep.add_child(_btn(tr("Desbloquear") if locked else tr("Bloquear"), func(): _lock(uid)))
	var sell_b: = _btn(tr("Vender  ·  %s") % Equipment.price_text(it), func(): _sell(uid))
	var no_sell: = _sell_block(it)
	if no_sell != "":
		sell_b.disabled = true
		sell_b.tooltip_text = no_sell
	keep.add_child(sell_b)

	var others: Array = Save.loadout_owners(uid).filter( func(c): return str(c) != cid)
	if not others.is_empty():
		var ol: = UiKit.label(tr("También la llevan: %s") % ", ".join(others.map( func(c): return menus._class_title(str(c)))), 11, Color(0.6, 0.4, 0.1))
		ol.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ol.custom_minimum_size.x = 250
		side.add_child(ol)

	var tabs: = HFlowContainer.new()
	tabs.add_theme_constant_override("h_separation", 4)
	tabs.add_theme_constant_override("v_separation", 4)
	side.add_child(tabs)
	for t in TABS:
		var tid: = str(t[0])
		var tb: = _chip(_tab_title(tid), _tab == tid, func():
			_tab = tid
			_refresh(), 10)
		for st in ["normal", "hover", "pressed", "focus"]:
			var sb: = tb.get_theme_stylebox(st) as StyleBoxFlat
			sb.content_margin_left = 8
			sb.content_margin_right = 8
		tabs.add_child(tb)
	var pane: = _card(Color(0.97, 0.98, 1.0), LINE, 10)
	pane.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(pane)
	var body: = VBoxContainer.new()
	body.add_theme_constant_override("separation", 6)
	if still:
		var bsc: = ScrollContainer.new()
		bsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		bsc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bsc.add_child(body)
		pane.add_child(bsc)
	else:
		pane.add_child(body)
	var t: Array = TABS.filter( func(x): return str(x[0]) == _tab)[0] if TABS.any( func(x): return str(x[0]) == _tab) else TABS[0]
	if not Save.npc_unlocked(str(t[2])):
		_locked_npc(body, t)
		return
	match _tab:
		"sockets":
			_tab_sockets(body, it)
		"trait":
			_tab_trait(body, it)
		"refine":
			_tab_refine(body, it)
		"grade":
			_tab_grade(body, it)
		"star":
			_tab_star(body, it)




func _sell_block(it: Dictionary) -> String:
	if str(it.get("id", "")) == GameData.TOWER_WINGS:
		return tr("Las %s no se pueden vender: cada clase las gana una sola vez.") % Equipment.item_name(it)
	if Equipment.item_def(it).get("fixed", false):
		return tr("Tus Puños no se venden: son el arma del Taekwon.")
	if Equipment.is_locked(it):
		return tr("%s está bloqueado: desbloquéalo para venderlo.") % Equipment.item_name(it)
	if not Save.loadout_owners(str(it.get("uid", ""))).is_empty():
		return tr("Está en un equipo inicial: quítala de él para venderla.")
	return ""


func _lock(uid: String) -> void :
	var it: = Save.storage_item(uid)
	if it.is_empty():
		return
	var on: = not Equipment.is_locked(it)
	if on:
		it["lock"] = true
	else:
		it.erase("lock")
	Save.mark_dirty()
	Save.flush()
	world.play_sound("equip_item" if on else "ui_click", 0.0, -4.0)
	_say((tr("%s bloqueado: no se venderá ni se podrá intercambiar.") if on else tr("%s desbloqueado.")) % Equipment.item_name(it))
	_refresh()




var _sell_armed: = ""
func _sell(uid: String) -> void :
	var it: = Save.storage_item(uid)
	if it.is_empty():
		return
	var why: = _sell_block(it)
	if why != "":
		_say(why, false)
		_refresh()
		return
	if _sell_armed != uid:
		_sell_armed = uid
		_say(tr("¿Vender %s por %s? Pulsa «Vender» otra vez.") % [Equipment.item_name(it), Equipment.price_text(it)], false)
		world.play_sound("ui_click", 0.0, -6.0)
		_refresh()
		return
	_sell_armed = ""
	var z: = Equipment.sell_price(it)
	var price: = Equipment.price_text(it)
	Equipment.cash_in(it)
	Save.remove_from_storage(uid)
	Save.add_zeny(z)
	Save.flush()
	world.play_sound("get_coin", 0.0, -4.0)
	_uid = ""
	_say(tr("%s vendido por %s.") % [Equipment.item_name(it), price])
	_refresh()



func _tab_title(id: String) -> String:
	match id:
		"sockets":
			return tr("Huecos")
		"trait":
			return tr("Rasgo")
		"refine":
			return tr("Refino")
		"grade":
			return tr("Grado")
	return tr("Potencial")



func _locked_npc(body: VBoxContainer, t: Array) -> void :
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	body.add_child(row)
	var spr: = RoAssets.sprite([str(t[3])])
	if spr != null:
		var pic: = UiKit.icon_rect(spr.get_frame(0, 0), 0)
		pic.custom_minimum_size = Vector2(48, 60)
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.modulate = Color(0.55, 0.58, 0.7)
		row.add_child(pic)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	row.add_child(col)
	col.add_child(UiKit.label(tr(str(t[4])), 13, INK, true))
	var stage: = str(GameData.QUEST_NPC_UNLOCK.get(str(t[2]), ""))
	var l: = UiKit.label(tr("Aún no está en Prontera: llega al completar la quest de %s.") % tr(str(GameData.STAGES[stage].name)) if GameData.STAGES.has(stage)
		else tr("Aún no está en Prontera."), 11, SUB)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 200
	col.add_child(l)


func _npc_button(body: VBoxContainer, text: String, open: Callable) -> void :
	var b: = _btn(text, func(): _away(open), true)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	body.add_child(b)


func _line(body: VBoxContainer, text: String, color: = INK, bold: = false) -> void :
	var l: = UiKit.label(text, 12, color, bold)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 250
	body.add_child(l)


func _tab_sockets(body: VBoxContainer, it: Dictionary) -> void :
	var n: = Equipment.sockets(it)
	var et: Array = it.get("eternal", [])
	_line(body, tr("Huecos: %d  ·  Abstract aún puede abrir %d") % [n, Equipment.socket_room(it)], INK, true)
	if n > 0:
		var row: = HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		body.add_child(row)
		for i in n:
			if i < et.size() and GameData.CARDS.has(str(et[i])):
				var art: = menus._card_art(str(et[i]), Vector2(26, 36))
				menus._set_hover(art, menus._card_hover(str(et[i])))
				art.mouse_filter = Control.MOUSE_FILTER_PASS
				row.add_child(art)
			else:
				row.add_child(_empty_socket(Vector2(26, 36)))
		_line(body, tr("Cartas Eternas: %d / %d. Van con la pieza a cada partida.") % [et.size(), n], SUB)
	var uid: = str(it.uid)
	_npc_button(body, tr("Engarzar con Abstract"), func():
		menus._socket_uid = uid
		menus._eternal_find = ""
		menus.show_socket())


func _tab_trait(body: VBoxContainer, it: Dictionary) -> void :
	if not Equipment.can_trait(it):
		_line(body, tr("Esta pieza no lleva rasgo: solo las verdes, azules y moradas que no sean legendarias, únicas ni alas."), SUB)
		return
	var t: = Equipment.trait_of(it)
	if t.is_empty():
		_line(body, tr("Sin rasgo todavía."), SUB, true)
	else:
		_line(body, tr(str(t.name)), Color(0.45, 0.25, 0.65), true)
		_line(body, str(t.text), INK)
	var uid: = str(it.uid)
	_npc_button(body, tr("Rasgos con Abstract"), func():
		menus._trait_uid = uid
		menus.show_traits())


func _tab_refine(body: VBoxContainer, it: Dictionary) -> void :
	var r: = int(it.get("refine", 0))
	_line(body, tr("Refino: +%d  ·  seguro hasta +%d") % [r, Equipment.refine_safe(it)], INK, true)
	_line(body, tr("Pasado el refino seguro, Nakurusa puede fallar y romper la pieza."), SUB)
	var uid: = str(it.uid)
	_npc_button(body, tr("Refinar con Nakurusa"), func():
		menus._refine_uid = uid
		menus._refiner_mode = "refine"
		menus.show_refiner())


func _tab_grade(body: VBoxContainer, it: Dictionary) -> void :
	if not Equipment.gradable_kind(Equipment.item_type(it)):
		_line(body, tr("Esta pieza no lleva grado."), SUB)
		return
	var g: = Equipment.grade(it)
	if g > 0:
		var gd: Dictionary = GameData.WEAPON_GRADES[g]
		_line(body, tr("Grado: %s") % str(gd.get("name", g)), (gd.color as Color).darkened(0.3), true)
	else:
		_line(body, tr("Sin grado todavía."), SUB, true)
	_line(body, tr("Nakurusa sube el grado de una pieza +10."), SUB)
	var uid: = str(it.uid)
	_npc_button(body, tr("Grado con Nakurusa"), func():
		menus._refine_uid = uid
		menus._refiner_mode = "grade"
		menus.show_refiner())


func _tab_star(body: VBoxContainer, it: Dictionary) -> void :
	if Equipment.is_soul(it):
		_line(body, tr("Un alma no lleva Potencial estelar."), SUB)
		return
	var lines: = Potential.lines(it)
	if lines.is_empty():
		_line(body, tr("Sin Potencial estelar todavía."), SUB, true)
	else:
		var tier: = Potential.tier(it)
		_line(body, Potential.tier_name(tier), Potential.tier_color(tier).darkened(0.25), true)
		for l in lines:
			_line(body, "· " + Potential.line_text(l), INK)
	var uid: = str(it.uid)
	_npc_button(body, tr("Potencial con Altair"), func(): menus.show_star_smith(uid))




func _picker(title: String, count: String, hint: String) -> VBoxContainer:
	var card: = _card()
	_right.add_child(card)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	card.add_child(col)
	var head: = HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(UiKit.label(title, 15, INK, true))
	if count != "":
		head.add_child(UiKit.tag(count, ACCENT, 11))
	if hint != "":
		var h: = UiKit.label(hint, 11, SUB)
		h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		h.custom_minimum_size.x = RIGHT_W - 30
		col.add_child(h)
	return col



func _search_box(col: Container, query: String, changed: Callable) -> LineEdit:
	var e: = _line_edit(tr("Buscar por nombre o efecto..."), 300)
	e.text = query
	e.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	e.text_changed.connect(changed)
	col.add_child(e)
	return e



static func _matches(q: String, texts: Array) -> bool:
	if q == "":
		return true
	for t in texts:
		if str(t).to_lower().contains(q):
			return true
	return false


func _scroll(child: Control, height: float) -> ScrollContainer:
	var s: = ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.custom_minimum_size = Vector2(RIGHT_W - 24, height)
	s.add_child(child)
	return s


func _cards_view() -> void :
	var eq: = Save.equipped_cards()
	var slots: = GameData.card_slots()
	var col: = _picker(tr("Cartas del Álbum"), "%d / %d" % [eq.size(), slots], 
		tr("Van contigo en cada partida, con cualquier clase. Clic: ponerla o quitarla. Más huecos con la Kafra."))


	var search: = _line_edit(tr("Buscar en el nombre o el texto (proc, Fire Bolt...)"), 300)
	search.text = _card_query
	search.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_card_sets(col)
	col.add_child(search)
	var chips: = HFlowContainer.new()
	chips.add_theme_constant_override("h_separation", 4)
	chips.add_theme_constant_override("v_separation", 4)
	chips.custom_minimum_size.x = RIGHT_W - 40
	col.add_child(chips)
	for f in [["all", tr("Todas")], ["normal", tr("Normales")], ["boss", tr("Jefes")], ["mvp", tr("MVP")]]:
		var fid: = str(f[0])
		chips.add_child(_chip(str(f[1]), _card_tier == fid, func():
			_card_tier = fid
			_refresh(), 11))
	chips.add_child(_chip(tr("Por nombre") if _card_sort == "name" else tr("Por rareza"), true, func():
		_card_sort = "tier" if _card_sort == "name" else "name"
		_refresh(), 11))
	var slot_row: = HFlowContainer.new()
	slot_row.add_theme_constant_override("h_separation", 4)
	slot_row.add_theme_constant_override("v_separation", 4)
	slot_row.custom_minimum_size.x = RIGHT_W - 40
	col.add_child(slot_row)
	for t in ["all", "weapon", "armor", "shield", "garment", "shoes", "acc", "head"]:
		var tid: = str(t)
		var label: = tr("Toda ranura") if tid == "all" else tr(str(GameData.SLOT_NAMES.get(tid, tid)))
		slot_row.add_child(_chip(label, _card_slot == tid, func():
			_card_slot = tid
			_refresh(), 11))
	var flow: = HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	flow.custom_minimum_size.x = RIGHT_W - 40
	col.add_child(_scroll(flow, 230))
	var owned: Array = GameData.CARDS.keys().filter( func(c): return Save.has_card(c) and (_card_tier == "all" or _tier_of(str(c)) == _card_tier) and (_card_slot == "all" or str(GameData.CARDS[c].get("type", "")) == _card_slot))

	var rank: = {"mvp": 0, "boss": 1, "normal": 2}
	owned.sort_custom( func(a, b):
		if eq.has(a) != eq.has(b):
			return eq.has(a)
		if _card_sort == "tier":
			var ra: = int(rank.get(_tier_of(str(a)), 3))
			var rb: = int(rank.get(_tier_of(str(b)), 3))
			if ra != rb:
				return ra < rb
		return tr(str(GameData.CARDS[a].name)) < tr(str(GameData.CARDS[b].name)))
	var fill: = func():
		for c in flow.get_children():
			c.queue_free()
		var q: = search.text.strip_edges().to_lower()
		for id in owned:
			if q != "" and not tr(str(GameData.CARDS[id].name)).to_lower().contains(q) and not tr(str(GameData.CARDS[id].get("desc", ""))).to_lower().contains(q) and not GameData.card_awaken_text(str(id)).to_lower().contains(q):
				continue
			flow.add_child(_card_cell(str(id), eq.has(id)))
	search.text_changed.connect( func(t: String):
		_card_query = t
		fill.call())
	fill.call()
	if owned.is_empty():
		col.add_child(UiKit.label(tr("Aún no tienes cartas: los monstruos las sueltan a veces.") if not GameData.CARDS.keys().any( func(c): return Save.has_card(c))
			else tr("Ninguna carta con estos filtros."), 12, SUB))






func _card_sets(col: Container) -> void :
	var sets: = Save.sets("cards")
	var head: = HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	col.add_child(head)
	head.add_child(UiKit.label(tr("Sets de cartas") + "  %d/%d" % [sets.size(), Save.SETS_MAX], 12, INK, true))
	var flow: = HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 4)
	flow.add_theme_constant_override("v_separation", 4)
	flow.custom_minimum_size.x = RIGHT_W - 40
	col.add_child(flow)
	var now: = Save.equipped_cards()
	for i in sets.size():
		var idx: = i
		var s: Dictionary = sets[i]
		var sname: = str(s.name)
		var worn: bool = s.value is Array and (s.value as Array).size() == now.size()\
		and (s.value as Array).all( func(c): return now.has(c))
		var pair: = HBoxContainer.new()
		pair.add_theme_constant_override("separation", 1)
		flow.add_child(pair)
		var use: = _chip(sname, worn, func():
			var miss: String = menus._load_card_set(s.value)
			_say(tr("Set «%s» puesto.") % sname + ("  " + miss if miss != "" else ""), miss == "")
			world.play_sound("equip_item", 0.0, -4.0)
			_refresh(), 11)
		use.tooltip_text = tr("Clic: ponerte este set")
		pair.add_child(use)
		var upd: = _chip("↻", false, func():
			Save.update_set("cards", idx, Save.equipped_cards())
			_say(tr("Set «%s» actualizado.") % sname)
			world.play_sound("ui_click", 0.0, -6.0)
			_refresh(), 11)
		upd.add_theme_font_override("font", ThemeDB.fallback_font)
		upd.tooltip_text = tr("Actualizar este set con lo que tienes puesto")
		pair.add_child(upd)
		var del: = _chip("×", false, func():
			Save.delete_set("cards", idx)
			_say(tr("Set «%s» borrado.") % sname)
			world.play_sound("ui_click", 0.0, -6.0)
			_refresh(), 11)
		del.add_theme_font_override("font", ThemeDB.fallback_font)
		del.tooltip_text = tr("Borrar este set")
		pair.add_child(del)
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	col.add_child(row)
	var name_box: = _line_edit(tr("Nombre del set"), 180)
	name_box.max_length = 20
	row.add_child(name_box)
	var keep: = func():
		var n: = name_box.text.strip_edges()
		if n == "":
			n = tr("Set %d") % (Save.sets("cards").size() + 1)
		if Save.save_set("cards", n, Save.equipped_cards()):
			_say(tr("Set «%s» guardado.") % n)
			world.play_sound("ui_click", 0.0, -6.0)
		else:
			_say(tr("Máximo %d sets: borra uno primero.") % Save.SETS_MAX, false)
			world.play_sound("ui_error", 0.0, -6.0)
		_refresh()
	row.add_child(_chip(tr("Guardar el actual"), false, keep, 11))
	name_box.text_submitted.connect( func(_t: String): keep.call())




static var _tiers: = {}
static func _tier_of(card: String) -> String:
	if not _tiers.has(card):
		_tiers[card] = GameData.card_tier(card)
	return str(_tiers[card])


func _card_cell(id: String, on: bool) -> Control:
	var box: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.96, 0.84) if on else Color.WHITE
	sb.border_color = GOLDEN if on else LINE
	sb.set_border_width_all(2 if on else 1)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(3)
	box.add_theme_stylebox_override("panel", sb)
	var art: = menus._card_art(id, Vector2(34, 48))
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(art)

	var hint: = tr("Clic: quitarla") if on else tr("Clic: ponerla")
	box.set_meta("hover_fn", func(): return menus._card_hover(id, [], [hint]))
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	box.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	box.gui_input.connect( func(ev: InputEvent):
		if _released(ev):
			var eq: = Save.equipped_cards()
			if eq.has(id):
				eq.erase(id)
			elif eq.size() < GameData.card_slots():
				eq.append(id)
			else:
				_say(tr("No quedan huecos de cartas: quita una primero."), false)
				world.play_sound("ui_error", 0.0, -6.0)
				_refresh()
				return
			Save.set_equipped_cards(eq)
			world.play_sound("ui_click", 0.0, -6.0)
			_refresh())
	return box


func _dishes_view() -> void :
	var on: = Save.dishes()
	var cap: = Save.cook_level()
	var col: = _picker(tr("Mesa de Klaws"), "%d / %d" % [on.size(), cap], 
		tr("Platos que comes al empezar cada partida. Clic: ponerlo o quitarlo. Klaws enseña recetas al completar quests y sube su nivel por zeny."))
	var list: = VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	_search_box(col, _dish_query, func(t: String):
		_dish_query = t
		_fill_dishes(list, on))
	col.add_child(_scroll(list, 320))
	_fill_dishes(list, on)


func _fill_dishes(list: VBoxContainer, on: Array) -> void :
	for c in list.get_children():
		c.queue_free()
	var q: = _dish_query.strip_edges().to_lower()
	var ids: Array = GameData.RECIPES.keys()
	ids.sort_custom( func(a, b):
		var ka: = Save.recipe_known(str(a))
		var kb: = Save.recipe_known(str(b))
		if ka != kb:
			return ka
		return on.has(a) and not on.has(b))
	for id in ids:
		var r: Dictionary = GameData.RECIPES[id]
		var known: = Save.recipe_known(str(id))
		if not _matches(q, [tr(str(r.name)), tr(str(r.desc)) if known else ""]):
			continue
		var lit: = on.has(id)
		var row: = _list_row(menus._item_icon(str(r.icon)), tr(str(r.name)), tr(str(r.desc)) if known
			else tr("Klaws la enseña al completar la quest de %s.") % tr(str(GameData.STAGES[str(r.quest)].name)) if GameData.STAGES.has(str(r.quest)) else "", lit, known)
		list.add_child(row)
		if not known:
			continue
		var dish: = str(id)
		row.gui_input.connect( func(ev: InputEvent):
			if _released(ev):
				var now: = Save.dishes()
				if now.has(dish):
					now.erase(dish)
				elif now.size() < Save.cook_level():
					now.append(dish)
				else:
					_say(tr("La mesa está llena (%d): quita un plato o sube el nivel de Klaws.") % Save.cook_level(), false)
					world.play_sound("ui_error", 0.0, -6.0)
					_refresh()
					return
				Save.set_dishes(now)
				Save.flush()
				world.play_sound("ui_click", 0.0, -6.0)
				_refresh())






func _list_row(icon: Texture2D, title: String, text: String, lit: bool, can: = true, text_w: = 0.0) -> PanelContainer:
	var row: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.96, 0.84) if lit else Color.WHITE
	sb.border_color = GOLDEN if lit else LINE
	sb.set_border_width_all(2 if lit else 1)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(6)
	row.add_theme_stylebox_override("panel", sb)
	row.custom_minimum_size.x = RIGHT_W - 40
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(h)
	var ic: = UiKit.icon_rect(icon, 30)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(ic)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(col)
	var tl: = UiKit.label(title, 12, INK, true)
	if text_w > 0.0:
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tl.custom_minimum_size.x = text_w
	col.add_child(tl)
	if text != "":
		var t: = UiKit.label(text, 11, SUB)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.custom_minimum_size.x = text_w if text_w > 0.0 else RIGHT_W - 120
		col.add_child(t)
	if lit:
		var ok: = UiKit.label("✓", 16, GOLDEN, true)
		ok.add_theme_font_override("font", ThemeDB.fallback_font)
		h.add_child(ok)
	if not can:
		row.modulate = Color(1, 1, 1, 0.55)
	else:
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return row


func _pet_view() -> void :
	var col: = _picker(tr("Mascota"), "", tr("La mascota da su bonus en cada partida. Se doman con objetos que sueltan los monstruos; su aspecto se cambia en el Álbum."))

	var places: = ["bonus", "comp", "look"]
	if Save.wild_bond_here():
		places += ["bond", "wild"]
		if Save.second_pet() != "":
			places.append("look2")
	if not places.has(_pet_place):
		_pet_place = "bonus"
	var tabs: = HFlowContainer.new()
	tabs.add_theme_constant_override("h_separation", 4)
	tabs.add_theme_constant_override("v_separation", 4)
	col.add_child(tabs)
	for pl in places:
		var pid: = str(pl)
		var b: = _chip(menus._pet_role_name(pid), _pet_place == pid, func():
			_pet_place = pid
			_pet_query = ""
			_refresh(), 11)

		if _pet_place != pid:
			var ink: Color = Menus.PET_ROLE_COLORS[pid]
			b.add_theme_color_override("font_color", ink.darkened(0.25))
		tabs.add_child(b)
	var what: = UiKit.label(_pet_place_text(_pet_place), 11, SUB)
	what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	what.custom_minimum_size.x = RIGHT_W - 40
	col.add_child(what)

	if _pet_place == "comp" and not Save.companion_unlocked():
		col.add_child(UiKit.label(tr("Mejora de la Kafra «%s» (Prontera).") % tr("Compañero"), 12, INK, true))
		return

	if not _pet_place in ["comp", "wild"]:
		var kinds: = HBoxContainer.new()
		kinds.add_theme_constant_override("separation", 4)
		col.add_child(kinds)
		for f in [["all", tr("Todas")], ["normal", tr("Normales")], ["mvp", tr("MVP")]]:
			var fid: = str(f[0])
			kinds.add_child(_chip(str(f[1]), _pet_kind == fid, func():
				_pet_kind = fid
				_refresh(), 11))


	var list: = VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	_search_box(col, _pet_query, func(t: String):
		_pet_query = t
		_fill_pets(list))
	col.add_child(_scroll(list, 280))
	_fill_pets(list)



func _pet_place_text(place: String) -> String:
	match place:
		"comp":
			return tr("Una mascota más, con su bonus y su efecto. Solo mascotas normales.")
		"look":
			return tr("Solo cambia la mascota que te sigue. No da su bonus.")
		"bond":
			return tr("Druid: otra mascota con su bonus, su efecto y su habilidad.")
		"wild":
			return tr("Druid: un segundo compañero.")
		"look2":
			return tr("Se ve en lugar de la del Vínculo.")
	return tr("Su bonus, su efecto y su habilidad en cada partida. Solo una a la vez.")



func _pet_in(place: String) -> String:
	match place:
		"comp":
			var c: = Save._companions_normal()
			return str(c[0]) if not c.is_empty() else ""
		"look":
			return str(Save.data.get("pet_skin", "")) if Save.has_pet(str(Save.data.get("pet_skin", ""))) else ""
		"bond":
			return Save.second_pet()
		"wild":
			return Save.wild_companion()
		"look2":
			return str(Save.data.get("pet2_skin", "")) if Save.has_pet(str(Save.data.get("pet2_skin", ""))) else ""
	return Save.active_pet()



func _pet_fits(place: String, id: String) -> bool:
	var d: Dictionary = GameData.PETS[id]
	match place:
		"comp", "wild":
			return not d.get("mvp", false) and id != Save.active_pet() and not (Save.wild_bond_here() and id == Save.second_pet())
		"bond":
			return id != Save.active_pet()
		"look2":
			return id != Save.second_pet()
	return true



func _pet_put(place: String, id: String) -> void :
	match place:
		"comp":
			for c in Save._companions_normal():
				Save.toggle_companion(str(c))
			if id != "":
				Save.toggle_companion(id)
		"look":
			Save.set_pet_skin(id)
		"bond":
			Save.set_second_pet(id)
		"wild":
			var w: = Save.wild_companion()
			if id == "" and w != "":
				Save.toggle_wild_companion(w)
			elif id != "" and id != w:
				Save.toggle_wild_companion(id)
		"look2":
			Save.set_pet2_skin(id)
		_:
			Save.set_active_pet(id)





func _pet_duo(id: String) -> Array:
	var mvp: = id if GameData.PET_DUOS.has(id) else ""
	if mvp == "":
		for m in GameData.PET_DUOS:
			if str(GameData.PET_DUOS[m].with) == id:
				mvp = str(m)
				break
	if mvp == "":
		return []
	var partner: = str(GameData.PET_DUOS[mvp].with)
	var lit: = mvp == Save.active_pet() or (Save.wild_bond_here() and mvp == Save.second_pet())
	return [tr("Dúo: %s") % (tr(str(GameData.PETS[mvp].name)) + " + " + tr(str(GameData.PETS[partner].name))), lit]


func _fill_pets(list: VBoxContainer) -> void :
	for c in list.get_children():
		c.queue_free()
	var place: = _pet_place
	var now: = _pet_in(place)
	var q: = _pet_query.strip_edges().to_lower()
	var kind: = _pet_kind if not place in ["comp", "wild"] else "normal"
	var owned: Array = GameData.PETS.keys().filter( func(p): return Save.has_pet(p) and _pet_fits(place, str(p))\
	and (kind == "all" or bool(GameData.PETS[p].get("mvp", false)) == (kind == "mvp"))\
	and _matches(q, [tr(str(GameData.PETS[p].name)), tr(str(GameData.PETS[p].desc))]))
	owned.sort_custom( func(a, b): return tr(str(GameData.PETS[a].name)) < tr(str(GameData.PETS[b].name)))

	if owned.has(now):
		owned.erase(now)
		owned.push_front(now)
	if q == "":
		var none_text: = tr("Sin mascota: ningún bonus.")
		if place == "look":
			none_text = tr("Te sigue la mascota principal.")
		elif place == "look2":
			none_text = tr("Te sigue la mascota del Vínculo.")
		var none: = _list_row(null, tr("Ninguna"), none_text, now == "")
		list.add_child(none)
		_pet_click(none, place, "")
	for id in owned:
		var d: Dictionary = GameData.PETS[id]
		var row: = _list_row(StagePreview._cropped(str(id)), tr(str(d.name)) + ("  ·  " + tr("MVP") if d.get("mvp", false) else ""), 
			tr(str(d.desc)), now == id)
		var hb: = row.get_child(0)


		var hearts: Control = menus._pet_hearts(str(id), 10.0)
		hearts.mouse_filter = Control.MOUSE_FILTER_PASS
		hb.add_child(hearts)
		hb.move_child(hearts, 2)

		var duo: = _pet_duo(str(id))
		if not duo.is_empty():
			var dl: = UiKit.label("♥ " + str(duo[0]), 10, Menus.PET_HEART.darkened(0.3) if duo[1] else SUB, bool(duo[1]))
			dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			dl.custom_minimum_size.x = RIGHT_W - 120
			(hb.get_child(1) as Control).add_child(dl)
			if duo[1] and now != id:
				var sb: = (row.get_theme_stylebox("panel") as StyleBoxFlat).duplicate() as StyleBoxFlat
				sb.border_color = Menus.PET_HEART
				sb.set_border_width_all(2)
				row.add_theme_stylebox_override("panel", sb)

		var role: = menus._pet_role(str(id))
		if role != "" and role != place and now != id:
			var tag: = UiKit.label(menus._pet_role_name(role), 10, (Menus.PET_ROLE_COLORS[role] as Color).darkened(0.2), true)
			hb.add_child(tag)
		list.add_child(row)
		_pet_click(row, place, str(id))
	if owned.is_empty():
		list.add_child(UiKit.label(tr("Aún no tienes mascotas de este tipo.") if q == "" else tr("Ninguna coincide con la búsqueda."), 12, SUB))


func _pet_click(row: Control, place: String, id: String) -> void :
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	row.gui_input.connect( func(ev: InputEvent):
		if _released(ev):
			_pet_put(place, id)
			Save.flush()
			world.play_sound("ui_click", 0.0, -6.0)
			_refresh())


func _pet_cell(id: String, on: bool) -> Control:
	var box: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.96, 0.84) if on else Color.WHITE
	sb.border_color = GOLDEN if on else LINE
	sb.set_border_width_all(2 if on else 1)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(4)
	box.add_theme_stylebox_override("panel", sb)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(col)
	if id != "":
		var ic: = UiKit.icon_rect(StagePreview._cropped(id), 40)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		col.add_child(ic)
	else:
		var none: = Control.new()
		none.custom_minimum_size = Vector2(40, 40)
		col.add_child(none)
	var l: = UiKit.label(tr(str(GameData.PETS[id].name)) if id != "" else tr("Ninguna"), 10, INK, on)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size.x = 70
	UiKit.fit_dots(l)
	col.add_child(l)
	if id != "":
		menus._set_hover(box, {"icon": StagePreview._cropped(id), "title": tr(str(GameData.PETS[id].name)), "desc": tr(str(GameData.PETS[id].desc))})
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	box.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	box.gui_input.connect( func(ev: InputEvent):
		if _released(ev):
			Save.set_active_pet(id)
			Save.flush()
			world.play_sound("ui_click", 0.0, -6.0)
			_refresh())
	return box


func _plag_view() -> void :
	var have: = Save.plagiarized()
	var thief: = cid == "thief"
	var col: = _picker(tr("Plagio"), "", 
		tr("Las habilidades que copiaste a los jefes. «Para todas»: un ataque (con la firma de su MVP) y una de apoyo que salen con cualquier clase.") + ("  " + tr("La línea del Rogue saca además hasta %d, como mucho %d ataques y %d de apoyo contando las «Para todas».") % [GameData.PLAGIARISM_ACTIVE, GameData.PLAGIARISM_ROGUE_EACH, GameData.PLAGIARISM_ROGUE_EACH] if thief else ""))

	var atk_n: = have.filter( func(x): return GameData.SKILLS.has(str(x)) and not GameData.plag_support(str(x))).size()
	var kinds: = HBoxContainer.new()
	kinds.add_theme_constant_override("separation", 4)
	col.add_child(kinds)
	for f in [["attack", tr("Ataque  %d") % atk_n], ["support", tr("Apoyo  %d") % (have.size() - atk_n)]]:
		var fid: = str(f[0])
		kinds.add_child(_chip(str(f[1]), _plag_tab == fid, func():
			_plag_tab = fid
			_refresh(), 11))
	var list: = VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	if have.is_empty():
		col.add_child(_scroll(list, 330))
		col.add_child(UiKit.label(tr("Aún no copiaste ninguna: un Rogue con Plagiarism las copia de los jefes que lo golpean."), 12, SUB))
		return

	_search_box(col, _plag_query, func(t: String):
		_plag_query = t
		_fill_plag(list))
	col.add_child(_scroll(list, 300))
	_fill_plag(list)


func _fill_plag(list: VBoxContainer) -> void :
	for c in list.get_children():
		c.queue_free()
	var have: = Save.plagiarized()
	var picks: = Save.plagiarism_picks()
	var on: = Save.plagiarism_active()
	var thief: = cid == "thief"
	var q: = _plag_query.strip_edges().to_lower()
	var shown: Array = have.filter( func(x): return GameData.SKILLS.has(str(x))\
	and (GameData.plag_support(str(x)) == (_plag_tab == "support") if q == ""\
	else _matches(q, [tr(str(GameData.SKILLS[x].name)), tr(str(GameData.SKILLS[x].desc)), 
		tr(str(GameData.PLAGIARISM_SIGNATURES.get(str(x), {}).get("desc", "")))])))


	var owns: = {}
	for x in shown:
		owns[str(x)] = menus._class_owns(cid, str(x))
	shown.sort_custom( func(a, b):
		var ua: = picks.has(str(a)) or (thief and on.has(str(a)))
		var ub: = picks.has(str(b)) or (thief and on.has(str(b)))
		if ua != ub:
			return ua
		if owns[str(a)] != owns[str(b)]:
			return not owns[str(a)]
		return tr(str(GameData.SKILLS[a].name)) < tr(str(GameData.SKILLS[b].name)))
	if shown.is_empty():
		list.add_child(UiKit.label(tr("Ninguna de este tipo todavía.") if q == "" else tr("Ninguna coincide con la búsqueda."), 12, SUB))
	for id in shown:
		var sid: = str(id)
		var picked: = picks.has(sid)
		var lit: = picked or (thief and on.has(sid))

		var sig: Dictionary = GameData.PLAGIARISM_SIGNATURES.get(sid, {})
		var icon: Texture2D = UiKit.sig_icon(sid, sig.color) if not sig.is_empty() else UiKit.skill_icon(sid)
		var kind: = tr("Habilidad pasiva") if Player.is_passive(sid) else tr("Habilidad activa")


		var row: = _list_row(icon, tr(str(GameData.SKILLS[sid].name)) + "  ·  " + kind + ("  ·  " + tr("tu clase ya la tiene") if owns[sid] else ""), 
			tr(str(GameData.SKILLS[sid].desc)), lit, true, RIGHT_W - (300.0 if thief else 220.0))
		if owns[sid] and not lit:
			row.modulate = Color(1, 1, 1, 0.55)
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		menus._set_hover(row, {"icon": icon, "title": tr(str(GameData.SKILLS[sid].name)), "chips": menus._skill_chips_for(sid), 
			"desc": menus._skill_desc(sid, true), "foot": [[tr(str(sig.desc)), Color(sig.color).lightened(0.2)]] if not sig.is_empty() else []})
		var h: HBoxContainer = row.get_child(0)
		var all_b: = _chip(tr("Para todas") if not picked else tr("✓ Para todas"), picked, func():
			Save.set_plagiarism_pick(sid)
			Save.flush()
			world.play_sound("ui_click", 0.0, -6.0)
			_refresh(), 11)
		h.add_child(all_b)
		if thief:
			var rb: = _chip(tr("Rogue") if not on.has(sid) else tr("✓ Rogue"), on.has(sid), func():
				if not Save.toggle_plagiarism(sid):
					if not GameData.plag_rogue_trim(Save.plagiarism_active() + [sid]).has(sid):
						_say((tr("Ya llevas %d de apoyo: quita una primero.") if GameData.plag_support(sid)\
						else tr("Ya llevas %d de ataque: quita uno primero.")) % GameData.PLAGIARISM_ROGUE_EACH, false)
					else:
						_say(tr("El Rogue ya saca %d copias: quita una primero.") % GameData.PLAGIARISM_ACTIVE, false)
				Save.flush()
				world.play_sound("ui_click", 0.0, -6.0)
				_refresh(), 11)
			h.add_child(rb)
		list.add_child(row)





func _pacts_view() -> void :
	var taken: = Save.pacts(cid)
	var col: = _picker(tr("Pactos de Gray"), "%d / %d" % [taken.size(), GameData.MAX_PACTS], 
		tr("Puedes tener hasta %d pactos a la vez; no ocupan ranuras de habilidad.") % GameData.MAX_PACTS)
	var tab_ids: Array = GameData.pact_tabs().map( func(t): return str(t.id))
	if not tab_ids.has(_pact_tab):

		_pact_tab = str(tab_ids[0])
		for id in taken:
			if GameData.PACTS.has(str(id)):
				_pact_tab = str(GameData.PACTS[id].tab)
				break
	var tabs: = HFlowContainer.new()
	tabs.add_theme_constant_override("h_separation", 4)
	tabs.add_theme_constant_override("v_separation", 4)
	tabs.custom_minimum_size.x = RIGHT_W - 40
	col.add_child(tabs)
	for t in GameData.pact_tabs():
		var tid: = str(t.id)
		var n: = taken.filter( func(id): return GameData.PACTS.has(str(id)) and str(GameData.PACTS[id].tab) == tid).size()
		tabs.add_child(_chip(tr(str(t.name)) + ("  (%d)" % n if n > 0 else ""), _pact_tab == tid, func():
			_pact_tab = tid
			_refresh(), 11))
	var tab: Dictionary = GameData.pact_tabs()[tab_ids.find(_pact_tab)]
	var sub: = UiKit.label(tr(str(tab.desc)), 11, SUB)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.custom_minimum_size.x = RIGHT_W - 40
	col.add_child(sub)
	var list: = VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)

	_search_box(col, _pact_query, func(t: String):
		_pact_query = t
		_fill_pacts(list))
	col.add_child(_scroll(list, 270))
	_fill_pacts(list)


func _fill_pacts(list: VBoxContainer) -> void :
	for c in list.get_children():
		c.queue_free()
	var taken: = Save.pacts(cid)
	var q: = _pact_query.strip_edges().to_lower()
	var tab_names: = {}
	for t in GameData.pact_tabs():
		tab_names[str(t.id)] = tr(str(t.name))
	var found: = 0
	for id in GameData.PACTS:
		var pact: Dictionary = GameData.PACTS[id]
		if not GameData.pact_shown(str(id)):
			continue
		if q == "" and str(pact.tab) != _pact_tab:
			continue
		if not _matches(q, [tr(str(pact.name)), tr(str(pact.desc))]):
			continue
		found += 1
		var on: = taken.has(id)
		var open: = GameData.pact_unlocked(str(id))
		var text: = tr(str(pact.desc))
		if not open:
			text = tr("Vence Peligro %d") % int(pact.get("unlock", 0)) + "  ·  " + text
		var row: = _list_row(UiKit.skill_icon(str(pact.icon)), tr(str(pact.name)) + ("  ·  " + str(tab_names.get(str(pact.tab), "")) if q != "" else ""), 
			text, on, open)
		list.add_child(row)
		if not open:
			continue
		var pid: = str(id)
		row.gui_input.connect( func(ev: InputEvent):
			if not _released(ev):
				return
			var had: = Save.pacts(cid).has(pid)
			if not had and Save.pacts(cid).size() >= GameData.MAX_PACTS:
				_say(tr("Ya tienes %d pactos: rompe uno primero.") % GameData.MAX_PACTS, false)
				world.play_sound("ui_error", 0.0, -6.0)
				_refresh()
				return
			Save.toggle_pact(cid, pid)
			Save.flush()
			world.play_sound("ui_click" if had else "equip_item", 0.0, -4.0)
			if world.net != null and world.net.mode != "":
				world.net.update_class(cid)
			_refresh())
	if found == 0 and q != "":
		list.add_child(UiKit.label(tr("Ninguna coincide con la búsqueda."), 12, SUB))






const ROMAN: = ["I", "II", "III", "IV", "V", "VI"]


static func _mark_glyph(kind: String) -> String:
	return "○" if kind == Temple.OFF else ("✖" if kind == Temple.DEFY else "★")


static func _mark_ink(kind: String) -> Color:
	if kind == Temple.OFF:
		return Color(0.4, 0.42, 0.5)
	return Color(0.5, 0.33, 0.04) if kind == Temple.PREFER else (Color(0.16, 0.3, 0.56) if kind == Temple.FAVOR else Color(0.62, 0.12, 0.12))


func _mark_name(kind: String) -> String:
	if kind == Temple.OFF:
		return tr("Fuera del sorteo")
	return tr("Preferido") if kind == Temple.PREFER else (tr("Favorecido") if kind == Temple.FAVOR else tr("Rechazado"))


func _god_hover(id: String) -> Dictionary:
	var d: Dictionary = GameData.ALTARS[id]
	var desc: = "+ " + tr(str(d.good))
	if str(d.get("bad", "")) != "":
		desc = "− " + tr(str(d.bad)) + "\n" + desc
	return {"icon": menus._item_icon(str(d.icon)), "title": tr(str(d.god)) + "  ·  " + tr(str(d.name)), "desc": desc}



func _prayers_card(host: Container) -> void :
	var row: = _mini_card(tr("Plegarias de Aruna"), "", "prayers", tr("Cambiar las plegarias de esta clase (los altares que más salen)"))
	host.add_child(row.get_parent().get_parent())
	if not Temple.is_open(Temple.PREFER):
		var l: = UiKit.label(tr("Templo de Aruna: sin plegarias aún"), 11, SUB)
		l.custom_minimum_size.x = 150
		UiKit.fit_dots(l)
		row.add_child(l)
		return
	for kind in Temple.KINDS:
		if not Temple.is_open(kind):
			continue
		var g: = Temple.god_of(kind, cid)
		var mark: = UiKit.label(_mark_glyph(kind), 13, _mark_ink(kind), true)
		mark.tooltip_text = _mark_name(kind)
		mark.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(mark)
		if g != "":
			var ic: = UiKit.icon_rect(menus._item_icon(str(GameData.ALTARS[g].icon)), 24)
			menus._set_hover(ic, _god_hover(g))
			ic.mouse_filter = Control.MOUSE_FILTER_PASS
			row.add_child(ic)
		else:
			row.add_child(_empty_socket(Vector2(24, 24)))

	var offs: = Temple.prayers(cid).values().filter( func(v): return v == Temple.OFF).size()
	if offs > 0:
		var ol: = UiKit.label("%s %d" % [_mark_glyph(Temple.OFF), offs], 12, _mark_ink(Temple.OFF), true)
		ol.tooltip_text = _mark_name(Temple.OFF)
		ol.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(ol)





func _prayers_view() -> void :
	var col: = _picker(tr("Plegarias de Aruna"), menus._class_title(cid), 
		tr("Los altares de tu dios preferido salen mucho más; los del favorecido, más; los del rechazado, mucho menos. Un dios en cada una. Cada clase tiene las suyas; en grupo mandan las del líder."))
	if not Temple.is_open(Temple.PREFER):
		var l: = UiKit.label(tr("Ayuda a Aruna a levantar su templo en Prontera: al completar el primer nivel podrás rezar."), 12, SUB)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = RIGHT_W - 40
		col.add_child(l)
		return
	if not Temple.has_own(cid):
		var own: = UiKit.label(tr("Esta clase aún usa las plegarias de la cuenta: al cambiar una, pasan a ser solo suyas."), 11, SUB)
		own.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		own.custom_minimum_size.x = RIGHT_W - 40
		col.add_child(own)
	var gods: = Temple.gods()
	var px: = 40.0 if not _touch() else CELL_TOUCH
	for kind in Temple.KINDS:
		var open: = Temple.is_open(kind)
		var holder: = Temple.god_of(kind, cid)
		var box: = _card(Color(1, 1, 1, 0.97), LINE, 8)
		col.add_child(box)
		var inner: = VBoxContainer.new()
		inner.add_theme_constant_override("separation", 6)
		box.add_child(inner)
		var text: = "%s %s" % [_mark_glyph(kind), _mark_name(kind)]
		if not open:
			var at: = 0
			for t in range(Temple.tier() + 1, GameData.TEMPLE_TIERS.size() + 1):
				if Temple.kind_w(kind, t) != 0.0:
					at = t
					break
			text += "  ·  " + tr("nivel %s del templo") % ROMAN[clampi(at - 1, 0, ROMAN.size() - 1)]
		else:
			var w: = Temple.kind_w(kind)
			text += "  ·  " + (tr("+%d%% de altares") if w >= 0.0 else tr("−%d%% de altares")) % roundi(absf(w) * 100.0)
			if holder != "":
				text += "  ·  " + tr(str(GameData.ALTARS[holder].god))
		inner.add_child(UiKit.label(text, 12, _mark_ink(kind) if open else Color(0.5, 0.52, 0.62), true))
		if not open:
			continue
		var flow: = HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 5)
		flow.add_theme_constant_override("v_separation", 5)
		flow.custom_minimum_size.x = RIGHT_W - 60
		inner.add_child(flow)
		for id in gods:
			flow.add_child(_god_button(str(id), kind, holder == str(id), px))



	var offs: = gods.filter( func(g): return Temple.can_off(str(g)))
	if not offs.is_empty():
		var box: = _card(Color(1, 1, 1, 0.97), LINE, 8)
		col.add_child(box)
		var inner: = VBoxContainer.new()
		inner.add_theme_constant_override("separation", 6)
		box.add_child(inner)
		var n: = offs.filter( func(g): return Temple.state(str(g), cid) == Temple.OFF).size()
		var text: = "%s %s" % [_mark_glyph(Temple.OFF), _mark_name(Temple.OFF)]
		if n > 0:
			text += "  ·  " + tr_n("%d altar no saldrá", "%d altares no saldrán", n) % n
		inner.add_child(UiKit.label(text, 12, _mark_ink(Temple.OFF), true))
		var flow: = HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 5)
		flow.add_theme_constant_override("v_separation", 5)
		flow.custom_minimum_size.x = RIGHT_W - 60
		inner.add_child(flow)
		for id in offs:
			flow.add_child(_god_button(str(id), Temple.OFF, Temple.state(str(id), cid) == Temple.OFF, px))




func _god_button(id: String, kind: String, on: bool, px: float) -> Button:
	var b: = Button.new()
	b.icon = menus._item_icon(str(GameData.ALTARS[id].icon))
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(px, px)
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var other: = Temple.state(id, cid)
	if not other in Temple.KINDS and other != Temple.OFF:
		other = ""
	var ink: = _mark_ink(kind)
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb: = StyleBoxFlat.new()
		sb.set_corner_radius_all(8)
		sb.set_content_margin_all(5)
		sb.anti_aliasing = true
		sb.bg_color = Color(1.0, 0.96, 0.84) if on else (Color.WHITE if st == "normal" else ACCENT_SOFT)
		sb.border_color = ink if on else (LINE if st == "normal" else Color(0.6, 0.68, 0.88))
		sb.set_border_width_all(2 if on else 1)
		if st == "focus":
			sb.draw_center = false
			sb.border_color = Color(0.45, 0.55, 0.9)
			sb.set_border_width_all(2)
		b.add_theme_stylebox_override(st, sb)

	if not on and other != "":
		var sign: = UiKit.label(_mark_glyph(other), 12, _mark_ink(other), true)
		sign.position = Vector2(px - 13.0, -4.0)
		sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(sign)
	var hover: = _god_hover(id)
	var foot: = tr("Clic: quitarle la plegaria") if on else tr("Clic: %s") % _mark_name(kind)
	if not on and other != "":
		foot += "  " + tr("(ahora: %s)") % _mark_name(other)
	hover["desc"] = str(hover.desc) + "\n\n" + foot
	menus._set_hover(b, hover)
	b.pressed.connect( func():
		if not Temple.set_state(id, "" if on else kind, cid):
			world.play_sound("ui_error", 0.0, -6.0)
			return
		Save.flush()
		world.play_sound("ui_click" if on else "equip_item", 0.0, -4.0)


		var god: = tr(str(GameData.ALTARS[id].god))
		if on:
			_say(tr("«Tu plegaria a %s queda en silencio.»") % god)
		elif kind == Temple.OFF:
			_say(tr("«%s no vendrá a tus partidas.»") % god)
		elif kind == Temple.PREFER:
			_say(tr("«%s es tu dios preferido: sus altares saldrán mucho más.»") % god)
		elif kind == Temple.FAVOR:
			_say(tr("«%s escuchará tu plegaria: sus altares saldrán más.»") % god)
		else:
			_say(tr("«Rechazas a %s... sus altares saldrán mucho menos.»") % god)
		_refresh())
	return b
