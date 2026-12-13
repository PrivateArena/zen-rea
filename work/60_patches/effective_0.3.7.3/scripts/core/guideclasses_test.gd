extends Node










func run(p_world: World, args: Array) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.set_setting("onboarded", true)
	var lang: = "es"
	var at: = args.find("--lang")
	if at >= 0 and at + 1 < args.size():
		lang = str(args[at + 1])
		TranslationServer.set_locale(lang)
	var guide = load("res://scripts/ui/guide.gd")
	var ents: Array = guide.entries("classes")
	var lines: = 0
	var raw: = 0
	for f in guide._classes():
		for s in f[2]:
			lines += 1

	if lang != "es":
		var es_lines: = {}
		var prev: = TranslationServer.get_locale()
		TranslationServer.set_locale("es")
		for f in guide._classes():
			for s in f[2]:
				es_lines[str(s)] = true
		TranslationServer.set_locale(prev)
		for f in guide._classes():
			for s in f[2]:
				if es_lines.has(str(s)):
					raw += 1
	print("GCLASS lang=%s families=%d lines=%d untranslated=%d tab=%s" % [lang, ents.size(), lines, raw, str(guide.tabs().map( func(t): return t[0]).has("classes"))])

	var untitled: = 0
	for f in guide.class_families():
		for ln in f.lines:
			if str(ln.title) == "":
				untitled += 1
				print("GCLASS   no title: %s | %s" % [str(ln.who), str(ln.text).left(70)])
	print("GCLASS untitled=%d" % untitled)


	var fams: Array = guide.class_families()
	for f in fams:
		print("GCLASS card family %s jobs=%d lines=%d rules=%d" % [str(f.name), (f.jobs as Array).size(), (f.lines as Array).size(), (f.rules as Array).size()])
	var m = p_world.menus
	m._guide_tab = "classes"
	at = args.find("--family")
	if at >= 0 and at + 1 < args.size():
		m._guide_family = int(args[at + 1])
	m.show_guide()
	await get_tree().process_frame
	at = args.find("--shot")
	if at >= 0 and at + 1 < args.size():
		var dir: = str(args[at + 1])
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/guide_classes_%s_0.png" % [dir, lang])
		var sc: Array = m.find_children("*", "ScrollContainer", true, false)
		for i in [1, 2]:
			for s in sc:
				s.scroll_vertical = 1400 * i
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/guide_classes_%s_%d.png" % [dir, lang, i])
	var ok: bool = ents.size() == 14 and fams.size() == 12 and lines > 60 and raw == 0
	print("GCLASS done ok=%s" % ok)
	get_tree().quit()
