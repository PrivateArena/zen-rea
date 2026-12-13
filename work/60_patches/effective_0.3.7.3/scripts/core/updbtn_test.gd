extends Node












var world: World
var dir: = ""
var ok: = true
var m: Menus
var bc: Node
var calls: Array = []


func run(p_world: World, args: Array) -> void :
	world = p_world
	dir = str(args[args.find("--updbtn-test") + 1])
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	Save.set_setting("privacy_seen", true)
	m = world.menus
	m.set("_resume_asked", true)
	bc = m._broadcast()
	_check(bc != null, "broadcast found")
	if bc == null:
		_done()
		return

	var got: Array = await _ask()
	_check(got[0] == "off", "no stub in a test run -> %s (want off)" % got[0])

	m.show_login()
	await _wait(1.2)
	await _shot("login_0")
	var b: = m._root.find_child("UpdateCheck", true, false) as Button
	_check(b != null and b.is_visible_in_tree(), "title screen button visible")
	if b != null:
		var r: = b.get_global_rect()
		var view: = get_viewport().get_visible_rect().size
		print("UPDBTN title button rect=%s view=%s text=%s" % [r, view, b.text])

	calls.clear()
	bc.check_stub = func(url: String) -> Array:
		calls.append(url)
		await get_tree().create_timer(0.6, true, false, true).timeout
		return [HTTPRequest.RESULT_CANT_CONNECT, 0, PackedByteArray()]
	b.pressed.emit()
	await _wait(0.3)
	await _shot("login_searching")
	var said: = _said(b)
	_check(said == tr("Buscando..."), "searching text '%s'" % said)

	var extra: Array = [""]
	bc.check_now( func(res: String, _v: String): extra[0] = res)
	await _wait(1.6)
	await _shot("login_failed")
	said = _said(b)
	_check(said == tr("No se pudo conectar. Inténtalo más tarde."), "failed text '%s'" % said)
	_check(calls.size() == 2 and calls[0] == Updater.MANIFEST_URL and calls[1] == Updater.MANIFEST_FALLBACK, 
		"failed: both copies asked once %s" % [calls])
	_check(extra[0] == "failed" and not b.disabled, "second caller got the same answer (%s), button back" % extra[0])

	bc.check_stub = _manifest_stub({"base": Updater._eff_base, "patch": {"version": Updater.version, "file": "patches/p.bin", "size": 10}})
	b.pressed.emit()
	await _wait(0.4)
	await _shot("login_latest")
	said = _said(b)
	_check(said == tr("Ya tienes la última versión (v%s).") % Updater.version, "latest text '%s'" % said)
	_check(Updater._win == null, "no window when nothing is newer")

	calls.clear()
	var latest: = _manifest_stub({"base": Updater._eff_base})
	bc.check_stub = func(url: String) -> Array:
		if url == Updater.MANIFEST_URL:
			calls.append(url)
			return [HTTPRequest.RESULT_CANT_CONNECT, 0, PackedByteArray()]
		return await latest.call(url)
	got = await _ask()
	_check(got[0] == "latest" and Updater._source == Updater.MANIFEST_FALLBACK, "fallback copy -> %s source=%s" % [got[0], Updater._source])
	Updater._source = Updater.MANIFEST_URL

	bc.check_stub = _manifest_stub({"base": Updater._eff_base, "patch": {"version": "9.9.9", "file": "patches/patch_9.9.9.bin", 
		"size": 12345678, "sha256": "00"}, "notes": []})
	b.pressed.emit()
	await _wait(0.8)
	await _shot("login_found")
	said = _said(b)
	_check(Updater._win != null and said == tr("¡Actualización disponible!"), "found: window=%s text '%s'" % [Updater._win != null, said])

	calls.clear()
	bc.check_stub = func(url: String) -> Array:
		calls.append(url)
		return [HTTPRequest.RESULT_CANT_CONNECT, 0, PackedByteArray()]
	got = await _ask()
	_check(got[0] == "found" and calls.is_empty(), "window open -> %s, %d reads" % [got[0], calls.size()])
	if Updater._win != null:
		Updater._close()
	await _wait(0.3)
	_check( not get_tree().paused, "tree unpaused after the window closed")

	m.show_options("game")
	await _wait(0.8)
	await _shot("options_0")
	var ob: = m._options.find_child("UpdateCheck", true, false) as Button if m._options != null else null
	_check(ob != null and ob.is_visible_in_tree(), "options button visible")
	if ob != null:
		print("UPDBTN options button rect=%s" % ob.get_global_rect())
		bc.check_stub = _manifest_stub({"base": Updater._eff_base})
		ob.pressed.emit()
		await _wait(0.4)
		await _shot("options_latest")
		var note: = _note(ob)
		_check(note == tr("Ya tienes la última versión (v%s).") % Updater.version, "options latest text '%s'" % note)

	Save.set_setting("dark_ui", true)
	m.dark_ui.set_on(true)
	m.show_options("game")
	await _wait(0.6)
	await _shot("options_dark")
	m.close_options()
	m.show_login()
	await _wait(1.0)
	await _shot("login_dark")
	Save.set_setting("dark_ui", false)
	m.dark_ui.set_on(false)

	bc.check_as_web = true
	bc.check_stub = func(url: String) -> Array:
		calls.append(url)
		return [HTTPRequest.RESULT_SUCCESS, 200, JSON.stringify({"version": "9.9.9"}).to_utf8_buffer()]
	calls.clear()
	got = await _ask()
	_check(got[0] == "reload" and got[1] == "9.9.9" and calls == [load("res://scripts/ui/broadcast.gd").WEB_CURRENT], "web newer -> %s %s %s" % [got[0], got[1], calls])
	print("UPDBTN web text: %s" % m._update_answer(got[0], got[1]))
	bc.check_stub = func(_url: String) -> Array:
		return [HTTPRequest.RESULT_SUCCESS, 200, JSON.stringify({"version": Updater.version}).to_utf8_buffer()]
	got = await _ask()
	_check(got[0] == "latest", "web same -> %s" % got[0])
	bc.check_as_web = false
	bc.check_stub = Callable()
	_done()



func _ask() -> Array:
	var out: Array = []
	bc.check_now( func(res: String, v: String): out.append_array([res, v]))
	var t: = 0.0
	while out.is_empty() and t < 10.0:
		await get_tree().process_frame
		t += get_process_delta_time()
	return out if not out.is_empty() else ["timeout", ""]


func _manifest_stub(manifest: Dictionary) -> Callable:
	return func(url: String) -> Array:
		calls.append(url)
		return [HTTPRequest.RESULT_SUCCESS, 200, JSON.stringify(manifest).to_utf8_buffer()]



func _said(b: Button) -> String:
	var l: = b.get_parent().get_child(0).get_child(0) as Label
	return l.text if l != null else ""



func _note(b: Button) -> String:
	var row: = b.get_parent().get_parent()
	var names: = row.get_child(0)
	var l: = names.get_child(names.get_child_count() - 1) as Label
	return l.text if l != null else ""


func _check(cond: bool, what: String) -> void :
	if not cond:
		ok = false
	print("UPDBTN %s %s" % ["ok" if cond else "FAIL", what])


func _done() -> void :
	print("UPDBTN done ok=%s" % ok)
	get_tree().quit()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout


func _shot(label: String) -> void :
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, label])
