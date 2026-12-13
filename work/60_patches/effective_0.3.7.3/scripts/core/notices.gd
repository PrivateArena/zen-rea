extends CanvasLayer












const UiStyles = preload("res://scripts/ui/ro_ui_styles.gd")
const CHECK_EVERY: = 300.0

const RETRY_AFTER: = 120.0

const MIN_SECS: = 10

var world: World
var _t: = 0.0

var _queue: Array = []



var _showing: = 0

var _ok_btn: Button = null
var _seen: = {}


var _local: = {}
var _local_n: = 0


func _ready() -> void :
	layer = 125
	process_mode = Node.PROCESS_MODE_ALWAYS
	if Leaderboard.enabled() and Save._name == "profile":
		_t = CHECK_EVERY - 8.0


func _process(delta: float) -> void :
	if world == null:
		return
	_t += delta
	if _t >= CHECK_EVERY:
		_t = 0.0
		if not world.running and Leaderboard.enabled() and Save._name == "profile":
			fetch()

	if _showing == 0 and not _queue.is_empty() and not world.running and world.menus != null\
	and ((world.town != null and is_instance_valid(world.town)) or world.menus.mode() == "class_select"):
		_show(_queue.pop_front())


func fetch() -> void :
	if world == null or world.board == null:
		return
	world.board._call("my_notices", {"p_player": Leaderboard.player_id(), "p_key": Trade.ledger_key()}, func(ok: bool, d):
		if not ok or not d is Array:
			_t = CHECK_EVERY - RETRY_AFTER
			return
		for n in d:
			if n is Dictionary and (n.get("id") is int or n.get("id") is float):
				var id: = int(n.id)
				if _seen.has(id) or id == _showing:
					continue
				_seen[id] = true
				_queue.append({"id": id, "title": text_in(n.get("title")), "body": text_in(n.get("body")), 
					"secs": maxi(MIN_SECS, int(n.get("secs", MIN_SECS)) if (n.get("secs") is int or n.get("secs") is float) else MIN_SECS)}))




func push_local(title: String, body: String, secs: int, done: Callable) -> void :
	_local_n += 1
	var id: = - _local_n
	_local[id] = done
	_queue.append({"id": id, "title": title, "body": body, "secs": maxi(MIN_SECS, secs)})




static func text_in(t) -> String:
	if t is String:
		return str(t)
	if not t is Dictionary or (t as Dictionary).is_empty():
		return ""
	var loc: = TranslationServer.get_locale()
	for k in [loc, loc.substr(0, 2), "zh_TW" if loc.begins_with("zh") else "", "en", "es"]:
		if k != "" and t.has(k) and str(t[k]) != "":
			return str(t[k])
	return str(t.values()[0])


func _show(n: Dictionary) -> void :
	_showing = int(n.id)
	var shade: = UiKit.backdrop(0.75)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var title: = str(n.title) if str(n.title) != "" else tr("Aviso")
	var win: Dictionary = UiStyles.ro_window(title, UiKit.FONT_TITLE)
	var root: Control = win.root
	add_child(root)
	var frame: StyleBoxFlat = (win.body.get_parent() as PanelContainer).get_theme_stylebox("panel").duplicate()
	frame.bg_color = Color(frame.bg_color, 1.0)
	frame.content_margin_left = 18
	frame.content_margin_right = 18
	frame.content_margin_top = 14
	frame.content_margin_bottom = 14
	(win.body.get_parent() as PanelContainer).add_theme_stylebox_override("panel", frame)
	var body: VBoxContainer = win.body
	body.add_theme_constant_override("separation", 12)
	var view: = get_viewport().get_visible_rect().size
	var width: = minf(560.0, view.x - 40.0)
	var scroll: = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(width, minf(300.0, view.y - 200.0))
	body.add_child(scroll)
	var text: = UiKit.label("", 14, Color(0.16, 0.17, 0.27))

	text.text = str(n.body)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = width - 16.0
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(text)
	var foot: = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_child(foot)
	var ok: = UiKit.button("", true)
	ok.custom_minimum_size = Vector2(200, 40)
	ok.disabled = true
	ok.focus_mode = Control.FOCUS_NONE
	foot.add_child(ok)
	_ok_btn = ok

	get_viewport().gui_release_focus()

	var end_at: = Time.get_ticks_msec() + int(n.secs) * 1000
	ok.text = tr("Aceptar (%d)") % int(n.secs)
	var tick: = Timer.new()
	tick.wait_time = 0.25
	tick.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(tick)
	tick.timeout.connect( func():
		var left: = float(end_at - Time.get_ticks_msec()) / 1000.0
		if left > 0.0:
			ok.text = tr("Aceptar (%d)") % ceili(left)
			return
		tick.stop()
		ok.text = tr("Aceptar")
		ok.disabled = false
		ok.focus_mode = Control.FOCUS_ALL
		ok.grab_focus())
	tick.start()
	ok.pressed.connect( func():
		if ok.disabled:
			return
		_ack(int(n.id))
		shade.queue_free()
		root.queue_free()
		_ok_btn = null
		_showing = 0)
	( func():

		scroll.custom_minimum_size.y = clampf(text.get_combined_minimum_size().y + 6.0, 60.0, minf(340.0, view.y - 200.0))
		root.reset_size()
		root.position = ((view - root.size) * 0.5).round()).call_deferred()


func _ack(id: int) -> void :
	if id < 0:
		var done = _local.get(id)
		_local.erase(id)
		if done is Callable and (done as Callable).is_valid():
			(done as Callable).call()
		return
	if world == null or world.board == null:
		return
	world.board._call("ack_notice", {"p_player": Leaderboard.player_id(), "p_key": Trade.ledger_key(), "p_id": id}, func(_ok, _d): pass)




func _input(ev: InputEvent) -> void :
	if _showing == 0 or not (ev is InputEventKey or ev is InputEventJoypadButton):
		return
	var open: = _ok_btn != null and is_instance_valid(_ok_btn) and not _ok_btn.disabled
	if ev is InputEventJoypadButton and (ev as InputEventJoypadButton).button_index == JOY_BUTTON_A and ev.pressed and open:
		get_viewport().set_input_as_handled()
		_ok_btn.pressed.emit()
		return
	var confirm: = ev is InputEventKey and (ev as InputEventKey).keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]
	if not (confirm and open and get_viewport().gui_get_focus_owner() == _ok_btn):
		get_viewport().set_input_as_handled()
