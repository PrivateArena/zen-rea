extends Node











const SID: = "pay_cave"

var world: World
var _dir: = ""


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--hordecards-shot")
	_dir = str(args[at + 1]) if at + 1 < args.size() else "user://hordecards_shot"
	DirAccess.make_dir_recursive_absolute(_dir)
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	for st in GameData.STAGES:
		Save.data.stages[st] = true
	GameData.set_meta("tour_god", true)


	var cards: Array = GameData.horde_cards(SID, "")
	if not Save.data.has("eternal") or not Save.data.eternal is Dictionary:
		Save.data["eternal"] = {}
	if not Save.data.has("card_stars") or not Save.data.card_stars is Dictionary:
		Save.data["card_stars"] = {}
	var preset: = [[2, 9], [1, 3], [0, 1], [5, 0], [3, 2]]
	for i in mini(preset.size(), cards.size()):
		Save.data.card_stars[str(cards[i])] = int(preset[i][0])
		Save.data.eternal[str(cards[i])] = int(preset[i][1])
		Save.add_card(str(cards[i]))
	Save.data["zeny"] = 60000000
	world.menus.auto_pick = true
	world.start_horde("mage", SID, GameData.HORDE_DANGER, 0, "", {}, false)
	world.autopilot = true
	world.menus.close()
	get_tree().paused = false
	await _wait(0.5)
	var p: Player = world.player
	p.max_hp = 1000000000.0
	p.hp = 1000000000.0

	world.time = GameData.HORDE_MIN_TIME + 1.0
	var ok: = true
	for i in 14:
		world.kills += int(GameData.HORDE_KILLS_PER_COPY)
		p.hp = p.max_hp
		await _wait(0.45)
		if i == 9:
			await _shot("1_notice")
	print("HCARDS won=%s" % str(world.horde_won))
	ok = ok and not world.horde_won.is_empty()


	var paid: = 0
	for c in world.horde_won:
		paid += int(world.horde_won[c])
		if not Save.has_card(str(c)):
			ok = false
			print("HCARDS not owned but paid %s" % c)
	print("HCARDS rolls=%d paid=%d cards=%d owned=%d" % [world.horde_rolls, paid, cards.size(), cards.filter( func(c): return Save.has_card(str(c))).size()])
	var head = world.hud.get("_horde_head")
	head._pinned = true
	await _wait(0.4)
	await _shot("2_header")


	if "--many" in args:
		for c in GameData.CARDS.keys().slice(0, 14):
			if not world.horde_won.has(c):
				world.horde_won[c] = 1 + randi() % 4
	var won0: Dictionary = world.horde_won.duplicate()
	var before: = {}
	for c in won0:
		before[c] = Save.eternal(str(c))
	world._end_run(true)
	await _wait(1.5)

	for c in won0:
		var got: = Save.eternal(str(c)) - int(before[c])
		if got < int(won0[c]):
			ok = false
			print("HCARDS pay short %s got=%d rolled=%d" % [c, got, int(won0[c])])
	print("HCARDS paid=%s" % str(world.horde_won))
	await _shot("3_end")


	var lang: = TranslationServer.get_locale()
	for sz in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		get_window().size = sz
		await _wait(1.2)
		ok = _fits("end_%d_%s" % [sz.y, lang]) and ok
		await _shot("3_end_%d_%s" % [sz.y, lang])
	print("HCARDS done ok=%s" % ok)
	get_tree().quit()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout




func _fits(tag: String) -> bool:
	var view: = get_viewport().get_visible_rect()
	var root: Control = world.menus.get("_root")
	for c in root.get_children():
		if c is CenterContainer and c.get_child_count() > 0:
			var win: Control = c.get_child(0)
			var r: = win.get_global_rect()
			var inside: = r.position.x >= -1.0 and r.position.y >= -1.0 and r.end.x <= view.size.x + 1.0 and r.end.y <= view.size.y + 1.0
			print("HCARDS fit %s view=%s window=%s min=%s scale=%s inside=%s" % [tag, view.size, r, win.get_combined_minimum_size(), c.scale, inside])
			return inside
	print("HCARDS fit %s no window" % tag)
	return false


func _shot(name: String) -> void :
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_dir, name])
	print("HCARDS shot %s" % name)
