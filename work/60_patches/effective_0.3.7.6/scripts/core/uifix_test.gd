extends Node










var world: World
var _dir: = ""
var _fails: = 0


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--uifix-test")
	_dir = str(args[at + 1]) if at + 1 < args.size() else "user://uifix_test"
	DirAccess.make_dir_recursive_absolute(_dir)
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	for st in GameData.STAGES:
		Save.data.stages[st] = true
	Save.data["danger_best"] = {"payon": GameData.DANGER_HORDE_OPEN}
	var lang: = TranslationServer.get_locale().substr(0, 2)
	world.enter_town("swordsman")
	await _wait(2.5)
	await _nearq(lang)
	await _horde()
	await _temple()
	_star_smith()
	await _header(lang)
	print("UIFIX done fails=%d" % _fails)
	get_tree().quit()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout


func _shot(name: String) -> void :
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_dir, name])
	print("UIFIX shot %s/%s.png" % [_dir, name])


func _check(ok: bool, what: String) -> void :
	print("UIFIX %s %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		_fails += 1


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()




func _nearq(lang: String) -> void :
	world.menus.show_teleporter("swordsman")
	await _wait(1.0)
	await _shot("nearq_" + lang)
	var grid: HFlowContainer = null
	for f in world.menus._ro_window_root.find_children("*", "HFlowContainer", true, false):
		if f.get_child_count() == 5:
			grid = f
	_check(grid != null, "nearQ grid found")
	if grid == null:
		return
	var ys: = []
	var widths: = []
	for c in grid.get_children():
		ys.append(roundi(c.position.y))
		widths.append(roundi(c.size.x))
	print("UIFIX nearq tiles y=%s w=%s" % [ys, widths])
	_check(ys[0] == ys[1] and ys[1] == ys[2] and ys[3] == ys[4] and ys[3] > ys[0], "nearQ tiles 3 + 2")
	_check(widths.all( func(w): return w <= 248), "nearQ tiles no wider than 248")




func _horde() -> void :
	var m = world.menus
	var hw = m.HordeWindow
	hw._danger = 1
	hw._frenzy = 0
	hw._tab = "cards"
	hw.show(m, "swordsman")
	await _wait(0.6)
	_check(_focus() is Button and (_focus() as Button).text == tr("¡Que venga la horda!"), "horde opens on «¡Que venga la horda!»")
	(hw._keyed["danger_up"] as Button).pressed.emit()
	await _wait(0.3)
	_check(_focus() == hw._keyed.get("danger_up"), "horde «+» keeps the focus (danger %d)" % hw._danger)
	(hw._keyed["frenzy_2"] as Button).pressed.emit()
	await _wait(0.3)
	_check(_focus() == hw._keyed.get("frenzy_2") and hw._frenzy == 2, "horde Frenzy II keeps the focus")
	(hw._keyed["tab_board"] as Button).pressed.emit()
	await _wait(0.3)
	_check(_focus() == hw._keyed.get("tab_board"), "horde board tab keeps the focus")
	(hw._keyed["tab_cards"] as Button).pressed.emit()
	await _wait(0.3)

	for i in 40:
		var up: Button = hw._keyed["danger_up"]
		if up.disabled:
			break
		up.pressed.emit()
		await get_tree().process_frame
		await get_tree().process_frame
	await _wait(0.3)
	_check(_focus() == hw._keyed.get("danger_down"), "horde «+» at its top gives the focus to «-»")
	await _shot("horde_focus")

	var ev: = InputEventAction.new()
	ev.action = "ui_cancel"
	ev.pressed = true
	Input.parse_input_event(ev)
	await _wait(0.4)
	_check(m._mode == "teleporter", "horde Esc goes back to nearQ (mode %s)" % m._mode)
	hw._danger = 0




func _temple() -> void :
	var Temple = load("res://scripts/core/temple.gd")
	Save.data.erase(Temple.KEY)
	Save.data["zeny"] = 900000000
	Save.materials()["elunium"] = 900
	Save.materials()["oridecon"] = 900
	world.menus.close()
	load("res://scripts/ui/temple_window.gd").open(world.menus)
	await _wait(0.8)
	var w: Node = null
	for c in world.menus._root.get_children():
		if c.get_script() != null and str(c.get_script().resource_path).ends_with("temple_window.gd"):
			w = c
	_check(w != null, "temple window opens")
	if w == null:
		return
	var b10: = _temple_button(w, "+10%")
	_check(b10 != null, "temple «+10%» found")
	if b10 == null:
		return
	b10.pressed.emit()
	await _wait(0.4)
	var f: = _focus()
	_check(f is Button and (f as Button).text == "+10%" and f != b10, "temple focus stays on «+10%» after a donation")
	var all: = _temple_button(w, tr("Todo"))
	var z0: = int(Save.data.zeny)
	var paid0: Dictionary = (Temple._data().get("paid", {}) as Dictionary).duplicate()
	all.pressed.emit()
	await _wait(0.2)
	_check(int(Save.data.zeny) == z0 and Temple._data().get("paid", {}) == paid0 and all.text != tr("Todo"), "temple «Todo» asks first (%s)" % all.text)
	await _shot("temple_todo_armed")
	all.pressed.emit()
	await _wait(0.4)
	_check(Temple._data().get("paid", {}) != paid0, "temple «Todo» donates on the second press")
	f = _focus()
	_check(f is Button, "temple focus after «Todo»: %s" % (f.get("text") if f != null else "none"))
	world.menus.close()
	w.queue_free()
	world.menus._mode = "town"



func _temple_button(w: Node, text: String) -> Button:
	for b in w._plaque_box.find_children("*", "Button", true, false):
		if (b as Button).text == text and not (b as Button).disabled:
			return b
	return null




func _star_smith() -> void :
	var ss = load("res://scripts/ui/star_smith_panel.gd")
	_check(ss._no_goal({"skip": [true, true, true]}), "star smith: all «No importa» is no goal")
	_check( not ss._no_goal({"skip": [true, false, true]}), "star smith: one line asked is a goal")




func _header(lang: String) -> void :
	world.menus.auto_pick = true
	world.start_horde("swordsman", "pay_cave", 5, 2)
	await _wait(2.5)
	var p: Player = world.player
	p.max_hp = 1000000000.0
	p.hp = 1000000000.0
	var head = world.hud._horde_head
	for l in [head._kills_cap, head._cards_cap, head._badge]:
		var font: Font = l.get_theme_font("font")
		var fs: int = l.get_theme_font_size("font_size")
		var tw: = font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		_check(tw <= l.size.x and l.size.x <= 100.0, "header «%s» %d px at %d px in %d" % [l.text, roundi(tw), fs, roundi(l.size.x)])
	await _shot("horde_header_" + lang)
	world.time = GameData.HORDE_TIME + 5.0
	await _wait(0.6)
	var ml: Label = head._mode
	var mw: = ml.get_theme_font("font").get_string_size(ml.text, HORIZONTAL_ALIGNMENT_LEFT, -1, ml.get_theme_font_size("font_size")).x
	_check(mw <= ml.size.x, "header endless line «%s» fits" % ml.text)
	await _shot("horde_header_endless_" + lang)
	world.abandon_run()
