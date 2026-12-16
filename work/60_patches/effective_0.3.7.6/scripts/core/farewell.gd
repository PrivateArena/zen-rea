extends Node










const SEEN: = "farewell"
const ID: = "farewell"

const WAIT: = 2.5

var world: Node
var _t: = 0.0
var _done: = false


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	_done = Save.has_seen(SEEN, ID)


func _process(delta: float) -> void :
	if _done or world == null:
		return
	var m = world.get("menus")
	var town = world.get("town")
	if m == null or town == null or not is_instance_valid(town) or bool(world.get("running")) or str(m.mode()) != "town":
		_t = 0.0
		return
	_t += delta
	if _t < WAIT:
		return
	_done = true
	Save.mark_seen(SEEN, ID)

	Save.mark_seen("titles_told", ID)
	Save.flush()
	show_gift(m)



func show_gift(m: Node) -> void :
	var titles = world.get("titles")
	var w: Dictionary = m._float_window(tr("Un regalo de despedida"), Callable(), 0.55)
	var body: VBoxContainer = w.body
	body.add_theme_constant_override("separation", 10)
	var lead: Label = m._ro_text(tr("nearQ te deja un recuerdo antes de partir."), 13, Color(0.2, 0.26, 0.43), true)
	lead.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(lead)
	if titles != null:
		var row: = CenterContainer.new()
		row.custom_minimum_size = Vector2(0, 54)
		body.add_child(row)
		row.add_child(titles.chip(ID, 18))
	var d: Dictionary = GameData.TITLES[ID]
	var text: Label = m._ro_text(tr(str(d.desc)), 12, Color(0.15, 0.17, 0.28))
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 400
	body.add_child(text)
	var foot: = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", 10)
	body.add_child(foot)
	var wear: Button = m._ro_button(tr("Ponérmelo"), func():
		if titles != null:
			titles.set_active(ID)
		m.ui_click()
		w.shut.call())
	foot.add_child(wear)
	foot.add_child(m._ro_button(tr("Ahora no"), w.shut))
	m._float_show(w, wear)
	if world.has_method("play_sound"):
		world.play_sound("levelup", 0.0, -4.0)
