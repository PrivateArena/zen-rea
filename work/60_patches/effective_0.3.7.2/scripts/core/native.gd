extends RefCounted






















const DIR: = "user://native"
const GUARD: = "user://native/loading.txt"
const BAD: = "user://native/bad.txt"
const LIBS: = {"windows": "dll", "linux": "so", "macos": "dylib", "android": "so", "web": "wasm", "ios": "dylib"}

static var ok: = false
static var _tried: = false
static var _why: = ""




static func load_native() -> bool:
	if _tried:
		return ok
	_tried = true
	if "--no-native" in OS.get_cmdline_user_args() or GameData.has_meta("native_off"):
		_why = "off"
		return false
	var os_name: = OS.get_name().to_lower().replace("macos", "macos")
	if os_name == "macos" or os_name == "osx":
		os_name = "macos"
	var ext: String = LIBS.get(os_name, "")
	var arch: = Engine.get_architecture_name()
	var src: = "res://native/midgard.%s.%s.bin" % [os_name, arch]

	if not FileAccess.file_exists(src) and FileAccess.file_exists("res://native/midgard.%s.universal.bin" % os_name):
		arch = "universal"
		src = "res://native/midgard.%s.universal.bin" % os_name
	var bundled: = os_name == "ios"
	if bundled:
		src = OS.get_executable_path().get_base_dir().path_join("Frameworks/libmidgard.dylib")
	if ext == "" or not FileAccess.file_exists(src):
		_why = "none for %s.%s" % [os_name, arch]
		return false
	var sum: = FileAccess.get_md5(src)
	var dir: = "%s/%s" % [DIR, sum.left(12)]




	DirAccess.make_dir_recursive_absolute(DIR)
	var died_web: = _web_guard("")
	if FileAccess.file_exists(GUARD) or died_web != "":
		var died: = died_web if died_web != "" else FileAccess.get_file_as_string(GUARD).strip_edges()
		var b: = FileAccess.open(BAD, FileAccess.READ_WRITE if FileAccess.file_exists(BAD) else FileAccess.WRITE)
		if b != null:
			b.seek_end()
			b.store_line(died)
			b.close()
		DirAccess.remove_absolute(GUARD)
	if (FileAccess.file_exists(BAD) and FileAccess.get_file_as_string(BAD).contains(sum.left(12))) or _web_guard("?").contains(sum.left(12)):
		_why = "crashed before (%s)" % sum.left(12)
		print("NATIVE %s" % _why)
		return false
	var lib: = "midgard.%s" % ext


	if bundled:
		DirAccess.make_dir_recursive_absolute(dir)
		lib = src
	elif not FileAccess.file_exists(dir + "/" + lib) or FileAccess.get_md5(dir + "/" + lib) != sum:
		DirAccess.make_dir_recursive_absolute(dir)
		var f: = FileAccess.open(dir + "/" + lib, FileAccess.WRITE)
		if f == null:
			_why = "copy failed"
			return false
		f.store_buffer(FileAccess.get_file_as_bytes(src))
		f.close()
	var cfg: = FileAccess.open(dir + "/midgard.gdextension", FileAccess.WRITE)
	if cfg == null:
		_why = "config failed"
		return false
	cfg.store_string("[configuration]\n\nentry_symbol = \"midgard_library_init\"\ncompatibility_minimum = \"4.5\"\n\n[libraries]\n\n%s = \"%s\"\n" % [os_name, lib])
	cfg.close()
	var g: = FileAccess.open(GUARD, FileAccess.WRITE)
	if g != null:
		g.store_string(sum.left(12))
		g.close()
	if OS.has_feature("web"):
		_web_guard(sum.left(12))



		OS.set_environment("LD_LIBRARY_PATH", ProjectSettings.globalize_path(dir))
	var status: = GDExtensionManager.load_extension(ProjectSettings.globalize_path(dir + "/midgard.gdextension"))
	ok = (status == GDExtensionManager.LOAD_STATUS_OK or status == GDExtensionManager.LOAD_STATUS_ALREADY_LOADED)\
	and ClassDB.class_exists("GridNative")


	if ok:
		for cls in ["GridNative", "CombatCore", "FxBatch", "NumBatch"]:
			if ClassDB.class_exists(cls):
				ClassDB.instantiate(cls)
	DirAccess.remove_absolute(GUARD)
	_web_guard("-")
	_why = "loaded" if ok else "load status %d" % status
	print("NATIVE %s (%s)" % [_why, sum.left(12)])
	_clean(sum.left(12))
	return ok







static func _web_guard(v: String) -> String:
	if not OS.has_feature("web"):
		return ""



	if v == "":
		var got = JavaScriptBridge.eval("(function(){try{var v=localStorage.getItem('midgard_native_loading')||'';localStorage.removeItem('midgard_native_loading');if(v)localStorage.setItem('midgard_native_bad',(localStorage.getItem('midgard_native_bad')||'')+' '+v);return v;}catch(e){return '';}})()", true)
		return str(got) if got != null else ""
	if v == "?":
		var bad = JavaScriptBridge.eval("(function(){try{return localStorage.getItem('midgard_native_bad')||'';}catch(e){return '';}})()", true)
		return str(bad) if bad != null else ""
	if v == "-":
		JavaScriptBridge.eval("try{localStorage.removeItem('midgard_native_loading')}catch(e){}", true)
	else:
		JavaScriptBridge.eval("try{localStorage.setItem('midgard_native_loading','%s')}catch(e){}" % v, true)
	return ""



static func make(cls: String) -> Object:
	if not load_native() or not ClassDB.class_exists(cls):
		return null
	return ClassDB.instantiate(cls)



static func state() -> String:
	return _why



static func _clean(keep: String) -> void :
	var d: = DirAccess.open(DIR)
	if d == null:
		return
	for sub in d.get_directories():
		if sub == keep:
			continue
		var old: = DirAccess.open(DIR + "/" + sub)
		if old == null:
			continue
		for f in old.get_files():
			old.remove(f)
		d.remove(sub)
