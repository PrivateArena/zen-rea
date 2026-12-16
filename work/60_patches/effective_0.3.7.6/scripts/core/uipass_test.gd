extends Node









var world: World
var _dir: = ""


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--uipass-test")
	_dir = str(args[at + 1]) if at + 1 < args.size() else "user://uipass_test"
	DirAccess.make_dir_recursive_absolute(_dir)
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	for st in GameData.STAGES:
		Save.data.stages[st] = true
	Save.data["danger_best"] = {"payon": GameData.DANGER_HORDE_OPEN}
	var lang: = TranslationServer.get_locale().substr(0, 2)
	world.enter_town("swordsman")
	await _wait(2.5)
	_fill_boards()
	await _rush(lang)
	await _horde(lang)
	await _level_up(lang)
	if "horderun" in args:
		await _horde_run(lang)
	print("UIPASS done")
	get_tree().quit()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout


func _shot(name: String) -> void :
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_dir, name])
	print("UIPASS shot %s/%s.png" % [_dir, name])



func _fill_boards() -> void :
	var names: = ["Lucille", "ElCaballeroDeLaNoche99", "Nyx", "ZzzSleepyPoringzZz", "Brandon", "Heisenberg_RO", "Kibou", "Dan", "MuyLargoNombreDePrueba", "Corio"]
	var jobs: = [["swordsman", "lord_knight"], ["mage", "high_wizard"], ["archer", "sniper"], ["acolyte", "high_priest"], ["thief", "assassin_cross"]]
	var titles: = GameData.TITLES.keys()
	var now: = int(Time.get_unix_time_from_system())
	var rush_rows: = []
	var horde_rows: = []
	for i in 10:
		var j: Array = jobs[i % jobs.size()]
		var base: = {"rank": i + 1, "name": names[i], "tag": "#A%d1F" % i, "class": j[0], "job": j[1], "at": now - i * 7200, 
			"title": str(titles[(i * 7) % titles.size()]) if i % 2 == 0 else ""}
		var r: = base.duplicate()
		r["danger"] = 160 - i * 13
		r["time"] = 1800.0 - i * 97.0
		r["mvps"] = 40 - i * 3
		rush_rows.append(r)
		var h: = base.duplicate()
		h["score"] = 98765432 - i * 4567890
		h["zeny"] = 123456 - i * 9876
		h["danger"] = GameData.DANGER_HELL10 - i
		h["look"] = {"hmap": ["payon", "orc_dun", "prt_fild"][i % 3]}
		horde_rows.append(h)
	var stamp: = Time.get_ticks_msec() + 600000
	for key in load("res://scripts/ui/job_board.gd").keys():
		world.board._cache[str(key) + "|" + GameData.RUSH_STAGE] = {"top": rush_rows, "me": {"rank": 23, "danger": 61, "time": 900.0, "mvps": 12}, 
			"total": 412, "days_left": 3, "_at": stamp}
	world.board._cache["all|" + GameData.HORDE_STAGE] = {"top": horde_rows, "me": {"rank": 57, "score": 1234567}, 
		"total": 812, "days_left": 3, "_at": stamp}


func _rush(lang: String) -> void :
	world.menus.RushWindow.show(world.menus, "swordsman")
	await _wait(1.5)
	await _shot("rush_" + lang)
	world.menus.close()


func _horde(lang: String) -> void :
	var hw = world.menus.HordeWindow
	hw._tab = "board"
	hw.show(world.menus, "swordsman")
	await _wait(1.0)
	await _shot("horde_board_" + lang)
	hw._tab = "cards"
	world.menus.close()




func _horde_run(lang: String) -> void :
	world.menus.auto_pick = true
	world.start_horde("swordsman", "pay_cave", 5, 2)
	var mechs: Control = world.hud.alerts.get("_win")
	for i in 12:
		await _wait(0.25)
		var tw: Control = world.hud._time_window
		print("UIPASS horde t=%.2f tree_paused=%s mechs vis=%s pos=%s | map pos=%s size=%s min=%s" % [world.time, get_tree().paused, 
			mechs.visible, mechs.position, tw.position, tw.size, tw.get_combined_minimum_size()])
		if i == 3 or i == 11:
			await _shot("horde_start_%d_%s" % [i, lang])


func _level_up(lang: String) -> void :
	world.menus.auto_pick = false
	world.start_run("mage")
	await _wait(2.5)
	var p: Player = world.player
	p.skills["fire_bolt"] = {"level": 3, "cd": 0.0}
	p.rerolls = 2
	p.banishes = 1
	for worth in [2, 5]:
		p.level = 40 if worth == 2 else 320
		p.pending_levels = 3
		p.pick_values = [worth, worth, worth]
		var shown: = [{"kind": "skill", "id": "fire_bolt", "level": 3 + worth, "from": 3, "rarity": 0, "w": 1.0, "mult": worth}, 
			{"kind": "skill", "id": "fire_wall", "level": 2 * worth, "from": 0, "rarity": 1, "w": 1.0, "mult": worth}, 
			{"kind": "stat", "id": "dex", "level": 11 + 2 * worth, "from": 11, "rarity": 1, "w": 1.0, "mult": worth}, 
			{"kind": "skill", "id": "energy_coat", "level": 3 * worth, "from": 0, "rarity": 3, "w": 1.0, "mult": worth}]
		world.menus.show_level_up(shown)
		await _wait(1.4)
		await _shot("levelup_x%d_%s" % [worth, lang])
		world.menus.close()
