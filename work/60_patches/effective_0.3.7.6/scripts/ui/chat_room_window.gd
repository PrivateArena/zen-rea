extends Control







const UiStyles = preload("res://scripts/ui/ro_ui_styles.gd")
const TownChannel = preload("res://scripts/net/town_channel.gd")
const TITLE_FONT = preload("res://assets/ro/fonts/SCDream6.otf")
const WIN_SIZE: = Vector2(470, 0)
const LOG_SIZE: = Vector2(300, 170)
const LIST_W: = 140.0
const EDGE: = 16.0
const TEXT: = Color(0.12, 0.14, 0.22)

const SYS: = Color(0.05, 0.5, 0.42)
const OWNER: = Color(0.75, 0.2, 0.15)
const KIND_COLORS: = {"chat": Color(0.12, 0.14, 0.22), "trade": Color(0.12, 0.42, 0.12), "party": Color(0.12, 0.3, 0.72)}
const DEFAULT_PLACES: = 6

var world: World
var crowd: TownCrowd
var _win: Control
var _title: Label
var _kind: Label
var _log: RichTextLabel
var _list: VBoxContainer
var _say_box: LineEdit
var _invite_all: Button
var _settings: Button
var _dialog: Control
var _dialog_input: LineEdit
var _dialog_error: Label

var _knocking: = []


func setup(p_world: World, p_crowd: TownCrowd) -> void :
	world = p_world
	crowd = p_crowd
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ch: TownChannel = world.channel
	ch.room_changed.connect(_on_room_changed)
	ch.room_logged.connect(_fill_log)
	ch.changed.connect(_on_channel_changed)
	ch.room_refused.connect(_on_refused)


func _process(_delta: float) -> void :
	var on: = world.menus.mode() == "town"
	if visible != on:
		visible = on


	if _win != null and is_instance_valid(_win) and world.channel.room_id() == "":
		_close_window()



func typing() -> bool:
	var f: = get_viewport().gui_get_focus_owner()
	return f is LineEdit and is_ancestor_of(f)


func has_window() -> bool:
	return _win != null and is_instance_valid(_win)



func focus_input() -> void :
	if has_window() and _say_box != null:
		_say_box.grab_focus()


func _input(event: InputEvent) -> void :
	if not visible:
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if _dialog != null and is_instance_valid(_dialog):
			_close_dialog()
			get_viewport().set_input_as_handled()
		elif typing():
			get_viewport().gui_release_focus()
			get_viewport().set_input_as_handled()


	elif event is InputEventMouseButton and event.pressed and typing():
		var f: = get_viewport().gui_get_focus_owner()
		var box: Control = _dialog if _dialog != null and is_instance_valid(_dialog) and _dialog.is_ancestor_of(f) else _win
		if box != null and is_instance_valid(box) and not box.get_global_rect().has_point(event.position):
			get_viewport().gui_release_focus()




func _on_room_changed() -> void :
	var ch: TownChannel = world.channel
	if ch.room_id() == "":
		_close_window()
		return
	if _knocking.size() == 2 and str(_knocking[1]) == ch.room_id():
		_knocking = []
		_close_dialog()


	if not has_window() and _hidden_room != ch.room_id():
		_build_window()
	_fill()



var _hidden_room: = ""



var _shown_sig: = ""


func _on_channel_changed() -> void :
	if not has_window():
		return
	var ch: TownChannel = world.channel
	var rid: = ch.room_id()
	var sig: = str([ch.room_info(rid), ch.room_people(rid).map( func(id): return ch.name_of(int(id))), not ch.my_room.is_empty()])
	if sig == _shown_sig:
		return
	_fill()


func toggle_window() -> void :
	if has_window():
		_close_window()
		_hidden_room = world.channel.room_id()
	elif world.channel.room_id() != "":
		_hidden_room = ""
		_build_window()
		_fill()


func _close_window() -> void :
	if _win != null and is_instance_valid(_win):
		_win.queue_free()
	_win = null


func _build_window() -> void :
	var w: = UiStyles.hud_window("", TITLE_FONT)
	_win = w.root
	_win.custom_minimum_size = WIN_SIZE
	_win.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_win)

	_title = w.title
	_title.add_theme_font_size_override("font_size", 12)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.clip_text = true
	var bar: Control = _title.get_parent()
	bar.remove_child(_title)
	var head: = HBoxContainer.new()
	head.add_theme_constant_override("separation", 4)
	bar.add_child(head)
	head.add_child(_title)
	var shut: = _button("x", 11)
	shut.tooltip_text = tr("Ocultar la ventana (sigues en la sala)")
	shut.custom_minimum_size = Vector2(20, 16)
	shut.pressed.connect( func():
		_close_window()
		_hidden_room = world.channel.room_id())
	head.add_child(shut)
	var body: VBoxContainer = w.body
	body.add_theme_constant_override("separation", 5)
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	body.add_child(row)
	var log_box: = PanelContainer.new()
	log_box.add_theme_stylebox_override("panel", _inset())
	log_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(log_box)
	_log = RichTextLabel.new()
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_log.custom_minimum_size = LOG_SIZE
	_log.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_log.add_theme_font_override("normal_font", World.RO_UI_FONT)
	_log.add_theme_font_size_override("normal_font_size", 12)
	_log.add_theme_color_override("default_color", TEXT)
	_log.add_theme_font_override("bold_font", TITLE_FONT)
	_log.add_theme_font_size_override("bold_font_size", 12)
	log_box.add_child(_log)
	var list_box: = PanelContainer.new()
	list_box.add_theme_stylebox_override("panel", _inset())
	list_box.custom_minimum_size = Vector2(LIST_W, 0)
	row.add_child(list_box)
	var scroll: = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list_box.add_child(scroll)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 1)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	var write: = HBoxContainer.new()
	write.add_theme_constant_override("separation", 5)
	body.add_child(write)
	_say_box = LineEdit.new()
	_say_box.max_length = 120
	_say_box.placeholder_text = tr("Escribe a la sala y pulsa Enter")
	_say_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_line_style(_say_box)
	_say_box.text_submitted.connect(_send)
	write.add_child(_say_box)
	var send: = _button(tr("Enviar"))
	send.pressed.connect( func(): _send(_say_box.text))
	write.add_child(send)
	var foot: = HBoxContainer.new()
	foot.add_theme_constant_override("separation", 5)
	body.add_child(foot)
	_kind = Label.new()
	_kind.add_theme_font_override("font", World.RO_UI_FONT)
	_kind.add_theme_font_size_override("font_size", 11)
	_kind.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(_kind)
	_invite_all = _button(tr("Invitar a todos a party"))
	_invite_all.tooltip_text = tr("Invita a tu party a los que están en la sala (hasta llenarla)")
	_invite_all.pressed.connect(_invite_everyone)
	foot.add_child(_invite_all)
	_settings = _button(tr("Ajustes"))
	_settings.pressed.connect( func(): open_dialog(true))
	foot.add_child(_settings)
	var leave: = _button(tr("Salir"))
	leave.pressed.connect( func():
		world.channel.leave_room()
		world.channel.log_line("sys", tr("Saliste de la sala.")))
	foot.add_child(leave)
	_place_window()




func _place_window() -> void :
	if not has_window():
		return
	var view: = get_viewport_rect().size
	var size: = _win.get_combined_minimum_size()
	var y: = EDGE + 44.0 if MouseWalk.touch() else (view.y - size.y) * 0.42
	_win.position = Vector2(view.x - size.x - EDGE, y).floor()


func _fill() -> void :
	if not has_window():
		return
	var ch: TownChannel = world.channel
	var rid: = ch.room_id()
	var cr: = ch.room_info(rid)
	if cr.is_empty():
		return
	_shown_sig = str([cr, ch.room_people(rid).map( func(id): return ch.name_of(int(id))), not ch.my_room.is_empty()])
	_title.text = "%s (%d/%d)" % [str(cr.t), 1 + (cr.m as Array).size(), int(cr.c)]
	var mine: = not ch.my_room.is_empty()
	var what: = kind_name(str(cr.k))
	if bool(cr.l):
		what += "  ·  " + tr("Con contraseña")
	_kind.text = what
	_kind.add_theme_color_override("font_color", KIND_COLORS.get(str(cr.k), TEXT))
	_settings.visible = mine
	_invite_all.visible = mine and str(cr.k) == "party"
	_fill_list()
	_fill_log()
	_place_window.call_deferred()


func _fill_list() -> void :
	if not has_window() or _list == null:
		return
	var ch: TownChannel = world.channel
	for c in _list.get_children():
		c.queue_free()
	var people: = ch.room_people(ch.room_id())
	for i in people.size():
		var id: = int(people[i])
		var me: = id == ch.my_id()
		var b: = Button.new()
		b.flat = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.text = ("★ " if i == 0 else "") + ch.name_of(id)
		b.tooltip_text = tr("Dueño de la sala") if i == 0 else ""
		b.add_theme_font_override("font", World.RO_UI_FONT)
		b.add_theme_font_size_override("font_size", 12)
		var col: = OWNER if i == 0 else TEXT
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(k, col if k == "font_color" else col.lightened(0.2))
		b.clip_text = true
		b.custom_minimum_size = Vector2(LIST_W - 12, 18)
		if not me:
			b.pressed.connect(_member_menu.bind(id, b))
		_list.add_child(b)


func _fill_log() -> void :
	if not has_window() or _log == null:
		return
	var out: = PackedStringArray()
	for l in world.channel.room_lines:
		var text: = str(l[1]).replace("[", "[lb]")
		if str(l[0]) == "rsys":
			out.append("[color=#%s]%s[/color]" % [SYS.to_html(false), text])
			continue
		var at: = "[color=#8a8f9c]%s[/color] " % str(l[2])
		var title: = str(l[3]) if l.size() > 3 else ""

		if title != "" and GameData.TITLES.has(title.get_slice(":", 0)):
			at += "[color=#%s][lb]%s][/color] " % [Color(GameData.TITLES[title.get_slice(":", 0)].color).darkened(0.25).to_html(false), world.titles.name_of(title)]
		if " : " in text:
			var who: = text.get_slice(" : ", 0)
			text = "[b]%s[/b]%s" % [who, text.substr(who.length())]
		out.append(at + text)
	_log.text = "\n".join(out)


func _send(text: String) -> void :
	if text.strip_edges() != "" and world.channel.room_say(text):
		world.play_sound("ui_click", 0.0, -8.0)
	_say_box.text = ""




func _member_menu(id: int, at: Control) -> void :
	var ch: TownChannel = world.channel
	var menu: = PopupMenu.new()
	menu.add_theme_font_override("font", World.RO_UI_FONT)
	world.menus._trade_setup()
	var trade = world.menus.trade
	menu.add_item(tr("Comerciar con %s") % ch.name_of(id), 0)
	if trade == null or not trade.can_trade() or trade.active():
		menu.set_item_disabled(0, true)


	if ch.has_party(id) and not ch.in_my_party(id):
		menu.add_item(tr("Pedir unirse"), 7)
		var why: String = ch.join_why(id)
		menu.set_item_disabled(1, why != "")
		menu.set_item_tooltip(1, why)
		if why != "":
			menu.set_item_text(1, "%s  (%s)" % [tr("Pedir unirse"), why])
	else:
		menu.add_item(tr("Invitar a party"), 1)
		menu.set_item_disabled(1, not ch.can_invite(id))
	menu.add_item(tr("Ver equipo"), 2)
	menu.add_item(tr("Ver cosméticos"), 6)
	menu.add_item(tr("Susurrar"), 3)
	if not ch.my_room.is_empty():
		menu.add_separator()
		menu.add_item(tr("Pasarle la sala"), 4)
		menu.add_item(tr("Echar de la sala"), 5)
	menu.id_pressed.connect(_member_pick.bind(id))
	menu.popup_hide.connect(menu.queue_free)
	add_child(menu)
	var r: = at.get_global_rect()
	menu.popup(Rect2i(Vector2i(r.position + Vector2(0, r.size.y)), Vector2i.ZERO))


func _member_pick(i: int, id: int) -> void :
	var ch: TownChannel = world.channel
	match i:
		0:
			if world.menus.trade != null:
				world.menus.trade.ask( - id)
		1:
			ch.invite_async(id)
		2:
			world.menus._ask_gear(id)
		3:
			if crowd != null:
				crowd.open_chat("/w %s " % ch.name_of(id))
		4:
			ch.room_give(id)
		5:
			ch.room_kick(id)
		6:
			world.menus.show_player_cosmetics(id)
		7:
			ch.ask_join(id)




func _invite_everyone() -> void :
	var ch: TownChannel = world.channel
	var people: = ch.room_people(ch.room_id())
	var sent: = 0
	for id in people:
		if world.net.roster.size() + sent >= TownChannel.PARTY_MAX:
			break
		if int(id) != ch.my_id() and ch.can_invite(int(id)):
			await ch.invite_async(int(id))
			sent += 1
	if sent == 0:
		ch.log_line("sys", tr("No hay nadie a quien invitar."))





func open_dialog(edit: = false) -> void :
	var ch: TownChannel = world.channel
	if not ch.is_in():
		ch.log_line("sys", tr("Las salas de chat son de Prontera online."))
		return
	_close_dialog()
	var mine: Dictionary = ch.my_room if edit else {}
	var w: = UiStyles.hud_window(tr("Ajustes de la sala") if edit else tr("Abrir una sala de chat"), TITLE_FONT)
	_dialog = w.root
	_dialog.custom_minimum_size = Vector2(360, 0)
	_dialog.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dialog)
	var body: VBoxContainer = w.body
	body.add_theme_constant_override("separation", 6)
	body.add_child(_small(tr("Te sientas con un cartel; los demás lo tocan para entrar. Si te mueves, sales de la sala."), 11, Color(0.35, 0.38, 0.48), 340.0))
	body.add_child(_small(tr("Título"), 12, TEXT))
	var title: = _line(TownChannel.ROOM_TITLE_MAX, tr("Ej.: Busco party para Glast Heim"))
	title.text = str(mine.get("t", ""))
	body.add_child(title)
	_dialog_input = title
	body.add_child(_small(tr("Tipo"), 12, TEXT))
	var kinds: = HBoxContainer.new()
	kinds.add_theme_constant_override("separation", 4)
	body.add_child(kinds)
	var group: = ButtonGroup.new()
	var kind: = [str(mine.get("k", "chat"))]
	for k in TownChannel.ROOM_KINDS:
		var b: = _button(kind_name(k))
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = k == kind[0]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect( func(): kind[0] = k)
		kinds.add_child(b)
	var places_row: = HBoxContainer.new()
	places_row.add_theme_constant_override("separation", 6)
	body.add_child(places_row)
	var pl: = _small(tr("Lugares (contándote)"), 12, TEXT)
	pl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	places_row.add_child(pl)
	var places: = [int(mine.get("c", DEFAULT_PLACES))]
	var lo: = 2 if not edit else maxi(2, (mine.get("m", []) as Array).size() + 1)
	var count: = _small(str(places[0]), 13, TEXT)
	count.custom_minimum_size.x = 28
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var less: = _button("-")
	less.custom_minimum_size.x = 28
	less.pressed.connect( func():
		places[0] = maxi(lo, places[0] - 1)
		count.text = str(places[0]))
	var more: = _button("+")
	more.custom_minimum_size.x = 28
	more.pressed.connect( func():
		places[0] = mini(TownChannel.MAX_PLAYERS, places[0] + 1)
		count.text = str(places[0]))
	places_row.add_child(less)
	places_row.add_child(count)
	places_row.add_child(more)
	body.add_child(_small(tr("Contraseña (opcional)"), 12, TEXT))
	var pw: = _line(TownChannel.ROOM_PASS_MAX, tr("Sin contraseña: entra cualquiera"))
	pw.text = str(mine.get("pw", ""))
	body.add_child(pw)
	_dialog_error = _small("", 11, Color(0.8, 0.15, 0.15), 340.0)
	_dialog_error.visible = false
	body.add_child(_dialog_error)
	var buttons: = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 6)
	buttons.alignment = BoxContainer.ALIGNMENT_END
	body.add_child(buttons)
	if edit:
		var shut: = _button(tr("Cerrar la sala"))
		shut.pressed.connect( func():
			ch.close_room()
			_close_dialog())
		buttons.add_child(shut)
		var gap: = Control.new()
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buttons.add_child(gap)
	var cancel: = _button(tr("Cancelar"))
	cancel.pressed.connect(_close_dialog)
	buttons.add_child(cancel)
	var ok: = _button(tr("Guardar") if edit else tr("Abrir sala"))
	var go: = func():
		if ch.open_room(title.text, kind[0], places[0], pw.text):
			_close_dialog()
		else:
			_dialog_error.text = ch.error
			_dialog_error.visible = true
	ok.pressed.connect(go)
	title.text_submitted.connect( func(_t): go.call())
	pw.text_submitted.connect( func(_t): go.call())
	buttons.add_child(ok)
	_center(_dialog)
	title.grab_focus.call_deferred()



func ask_password(owner: int, cr: Dictionary, why: = "") -> void :
	_close_dialog()
	var w: = UiStyles.hud_window(str(cr.get("t", "")), TITLE_FONT)
	_dialog = w.root
	_dialog.custom_minimum_size = Vector2(300, 0)
	_dialog.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dialog)
	var body: VBoxContainer = w.body
	body.add_theme_constant_override("separation", 6)
	body.add_child(_small(tr("Esta sala tiene contraseña."), 12, TEXT))
	var pw: = _line(TownChannel.ROOM_PASS_MAX, tr("Contraseña"))
	pw.secret = true
	body.add_child(pw)
	_dialog_input = pw
	_dialog_error = _small(why, 11, Color(0.8, 0.15, 0.15))
	_dialog_error.visible = why != ""
	body.add_child(_dialog_error)
	var buttons: = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 6)
	buttons.alignment = BoxContainer.ALIGNMENT_END
	body.add_child(buttons)
	var cancel: = _button(tr("Cancelar"))
	cancel.pressed.connect( func():
		_knocking = []
		_close_dialog())
	buttons.add_child(cancel)
	var ok: = _button(tr("Entrar"))
	var go: = func():
		_knocking = [owner, str(cr.get("id", ""))]
		world.channel.room_join(owner, pw.text)
	ok.pressed.connect(go)
	pw.text_submitted.connect( func(_t): go.call())
	buttons.add_child(ok)
	_center(_dialog)
	pw.grab_focus.call_deferred()




func knock(owner: int, cr: Dictionary) -> void :
	var ch: TownChannel = world.channel
	if ch.room_id() == str(cr.get("id", "")):
		if not has_window():
			_build_window()
			_fill()
		return
	if bool(cr.get("l", false)):
		ask_password(owner, cr)
		return
	ch.room_join(owner)


func _on_refused(why: String) -> void :

	if _knocking.size() == 2 and _dialog != null and is_instance_valid(_dialog):
		var owner: = int(_knocking[0])
		var cr: Dictionary = world.channel.members.get(owner, {}).get("cr", {})
		if why == "pass" and not cr.is_empty():
			ask_password(owner, cr, tr("Contraseña incorrecta."))
			return
		_knocking = []
		_close_dialog()


func _close_dialog() -> void :
	if _dialog != null and is_instance_valid(_dialog):
		_dialog.queue_free()
	_dialog = null
	_dialog_input = null


func _center(c: Control) -> void :
	await get_tree().process_frame
	if not is_instance_valid(c):
		return
	var view: = get_viewport_rect().size
	var size: = c.get_combined_minimum_size()
	c.position = ((view - size) * Vector2(0.5, 0.38)).max(Vector2(EDGE, EDGE)).floor()




static func kind_name(kind: String) -> String:
	match kind:
		"trade":
			return TranslationServer.translate("Comercio")
		"party":
			return TranslationServer.translate("Busco party")
	return TranslationServer.translate("Charla")


func _button(text: String, size: = 12) -> Button:
	var b: = Button.new()
	b.text = text
	UiStyles.apply_button(b)
	b.add_theme_font_override("font", World.RO_UI_FONT)
	b.add_theme_font_size_override("font_size", size)
	b.focus_mode = Control.FOCUS_NONE
	return b


func _small(text: String, size: int, col: Color, wrap_w: = 0.0) -> Label:
	var l: = Label.new()
	l.text = text


	if wrap_w > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = wrap_w
	l.add_theme_font_override("font", World.RO_UI_FONT)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


func _line(max_len: int, hint: String) -> LineEdit:
	var e: = LineEdit.new()
	e.max_length = max_len
	e.placeholder_text = hint
	_line_style(e)
	return e



static func _line_style(e: LineEdit) -> void :
	e.add_theme_font_override("font", World.RO_UI_FONT)
	e.add_theme_font_size_override("font_size", 12)
	for st in ["normal", "focus", "read_only"]:
		var b: = StyleBoxFlat.new()
		b.bg_color = Color(1, 1, 1)
		b.border_color = Color(0.3, 0.42, 0.78) if st == "focus" else Color(0.7, 0.76, 0.9)
		b.set_border_width_all(1)
		b.set_corner_radius_all(4)
		b.content_margin_left = 6
		b.content_margin_right = 6
		b.content_margin_top = 3
		b.content_margin_bottom = 3
		e.add_theme_stylebox_override(st, b)
	e.add_theme_color_override("font_color", TEXT)
	e.add_theme_color_override("font_placeholder_color", Color(0.55, 0.58, 0.66))
	e.add_theme_color_override("caret_color", TEXT)
	e.add_theme_color_override("selection_color", Color(0.6, 0.72, 1.0, 0.5))


static func _inset() -> StyleBoxFlat:
	var s: = StyleBoxFlat.new()
	s.bg_color = Color(1, 1, 1)
	s.border_color = Color(0.78, 0.82, 0.9)
	s.set_border_width_all(1)
	s.set_corner_radius_all(4)
	s.set_content_margin_all(4)
	return s
