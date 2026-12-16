extends RefCounted









const BuildCard: = preload("res://scripts/core/build_card.gd")
const TEMPLATE: = "res://assets/build_page/build_page.json"
const ICON_ROOT: = "res://assets/ro/ui/skin/"

const ICON_RE: = "^(item_icons|skill_icons|job_icons|element_icons|cards)/[\\w@.-]+$"

const CARD_H: = 80



static func html(packed: String) -> String:
	if not packed.begins_with(BuildCard.PACK_MARK):
		return ""
	var f: = FileAccess.open(TEMPLATE, FileAccess.READ)
	if f == null:
		return ""
	var t = JSON.parse_string(f.get_as_text())
	f.close()
	if not t is Dictionary or str(t.get("html", "")) == "":
		return ""
	var doc: = BuildCard.unpack(packed)
	if doc.is_empty():
		return ""
	var paths: = {}
	_walk(doc, RegEx.create_from_string(ICON_RE), paths)
	var icons: = {}
	for p in paths.keys():
		var uri: = _icon_uri(str(p))
		if uri != "":
			icons[str(p)] = uri
	return str(t.html).replace("\"__MS_BUILD__\"", JSON.stringify(packed)).replace("__MS_ICONS__", JSON.stringify(icons))



static func _walk(v, re: RegEx, out: Dictionary) -> void :
	if v is Dictionary:
		for k in v:
			_walk(v[k], re, out)
	elif v is Array:
		for x in v:
			_walk(x, re, out)
	elif v is String and re.search(v) != null:
		out[v] = true



static func _icon_uri(p: String) -> String:
	var path: = ICON_ROOT + p + ".png"
	if not ResourceLoader.exists(path):
		return ""
	var tex = load(path)
	if not tex is Texture2D:
		return ""
	var img: Image = (tex as Texture2D).get_image()
	if img == null or img.is_empty():
		return ""
	if img.is_compressed() and img.decompress() != OK:
		return ""
	if p.begins_with("cards/"):
		if img.get_height() > CARD_H:
			img.resize(maxi(1, roundi(img.get_width() * float(CARD_H) / img.get_height())), CARD_H, Image.INTERPOLATE_LANCZOS)
		return "data:image/webp;base64," + Marshalls.raw_to_base64(img.save_webp_to_buffer(true, 0.85))
	return "data:image/png;base64," + Marshalls.raw_to_base64(img.save_png_to_buffer())



static func file_name(job: String) -> String:
	var t: = Time.get_datetime_dict_from_system()
	var safe: = ""
	for ch in job:
		safe += ch if (ch >= "a" and ch <= "z") or (ch >= "A" and ch <= "Z") or (ch >= "0" and ch <= "9") else "_"
	return "MidgardSurvivors_build_%s_%04d-%02d-%02d_%02d%02d.html" % [safe if safe != "" else "hero", t.year, t.month, t.day, t.hour, t.minute]



static func folder() -> String:
	var docs: = OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	if docs == "":
		docs = OS.get_user_data_dir()
	return docs.path_join("Midgard Survivors").path_join("Builds")





static func can_save() -> bool:
	if OS.has_feature("web") or not OS.has_feature("mobile"):
		return true
	return DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE)





static func save(packed: String, job: String, done: Callable) -> void :
	var page: = html(packed)
	if page == "":
		done.call("")
		return
	var fname: = file_name(job)
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(page.to_utf8_buffer(), fname, "text/html")
		done.call(fname)
		return
	if not OS.has_feature("mobile"):
		var dir: = folder()
		DirAccess.make_dir_recursive_absolute(dir)
		var path: = dir.path_join(fname)
		if not _write(path, page):
			done.call("")
			return
		OS.shell_open(path)
		done.call(path)
		return
	if not DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):
		done.call("")
		return
	DisplayServer.file_dialog_show("Midgard Survivors", "", fname, false, DisplayServer.FILE_DIALOG_MODE_SAVE_FILE, 
		PackedStringArray(["*.html"]), func(ok: bool, paths: PackedStringArray, _filter: int):
			if not ok or paths.is_empty():
				done.call("-")
				return
			done.call(paths[0] if _write(paths[0], page) else ""))


static func _write(path: String, text: String) -> bool:
	var f: = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.close()
	return true
