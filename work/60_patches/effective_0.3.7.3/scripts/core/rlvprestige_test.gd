extends Node








var world: World


func run(w: World, args: Array) -> void :
	world = w
	var dir: = str(args[args.find("--rlvprestige-test") + 1])
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/rp_%s.png" % [dir, label])
		print("RLVPRESTIGE shot ", label)
	await wait.call(1.5)
	if args.has("curve"):

		var cases: = {"merchant": [2053, 1, 0, 0], "ninja": [501, 1, 0, 0], "swordsman": [51, 30, 0, 0], 
			"mage": [40, 20, 0, 0], "thief": [150, 50, 0, 123456789], "archer": [1000, 25, 5000, 0]}
		for c in cases:
			var v: Array = cases[c]
			Save.data.classes[c] = {"level": v[1], "xp": v[2], "stats": {"str": 3}, "rlv": v[0], "rlv_bank": v[3]}
			Save.data.rebirths[c] = 1
		Save.data.erase("rlv_curve")
		Save._rlv_curve_v2()
		for c in cases:
			var pr: = Save.class_progress(c)
			print("RLVCURVE %s %d -> rlv=%d level=%d xp=%d bank=%d stats=%s" % [c, cases[c][0], Save.rebirth_lv(c), int(pr.level), int(pr.xp), Save.rebirth_bank(c), str(pr.stats)])
		var snap: = str(Save.data.classes)
		Save._rlv_curve_v2()
		print("RLVCURVE again unchanged=%s flag=%s recalc=%s" % [snap == str(Save.data.classes), str(Save.data.get("rlv_curve")), str(Save.data.get("rlv_recalc"))])
		for r in [50, 51, 100, 200, 300, 500]:
			print("RLVCURVE mult %d = %.2f" % [r, GameData.rebirth_xp_mult(r)])
		get_tree().quit()
		return
	var tw0: = Time.get_ticks_usec()
	var probe: = RebirthFlair.new()
	probe._wing_tex()
	while RebirthFlair._wing_ready() == null and RebirthFlair._wing_task >= 0:
		OS.delay_msec(5)
	RebirthFlair._wing_ready().get_image().save_png(dir + "/tex_wing.png")
	probe._white_feather().get_image().save_png(dir + "/tex_feather.png")
	print("RLVPRESTIGE wing+feather textures %d ms" % ((Time.get_ticks_usec() - tw0) / 1000))
	probe.free()
	Save.set_setting("onboarded", true)
	Save.set_setting("rlv_backdrop", "prontera")
	GameData.set_meta("no_spawn", true)
	Vfx.quality = 1
	var cid: = "swordsman"
	if not Save.data.has("classes"):
		Save.data["classes"] = {}
	Save.data.classes[cid] = {"level": GameData.REBIRTH_CLASS_MAX_LEVEL, "xp": 0, "stats": {}, "rlv": 1000}
	Save.data.rebirths[cid] = 1
	var menus: Menus = world.menus
	world.enter_town(cid)
	await wait.call(3.0)



	var layer: = CanvasLayer.new()
	layer.layer = 120
	add_child(layer)
	var bg: = ColorRect.new()
	bg.color = Color(0.09, 0.08, 0.11)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var white: = ColorRect.new()
	white.color = Color(0.97, 0.97, 0.99)
	white.position = Vector2(0, 0)
	white.size = Vector2(1280, 470)
	layer.add_child(white)
	var col: = VBoxContainer.new()
	col.position = Vector2(30, 20)
	col.add_theme_constant_override("separation", 14)
	layer.add_child(col)
	for size in [11, 14]:
		if true:
			var row: = HBoxContainer.new()
			row.add_theme_constant_override("separation", 14)
			col.add_child(row)
			for rlv in [50, 75, 100, 150, 250, 500, 1000]:
				row.add_child(RebirthMarks.plate(rlv, size))
	await wait.call(0.3)
	await shot.call("plates_a")
	await wait.call(0.9)
	await shot.call("plates_b")
	layer.queue_free()
	await wait.call(0.2)
	if args.has("platesonly"):
		get_tree().quit()
		return


	menus.show_hero_sheet(cid)
	await wait.call(1.0)
	await shot.call("sheet_1000")
	menus.close()
	await wait.call(0.3)
	Save.data.classes[cid].rlv = 150
	menus.show_hero_sheet(cid)
	await wait.call(1.0)
	await shot.call("sheet_150")
	menus.close()
	Save.data.classes[cid].rlv = 1000
	await wait.call(0.3)



	menus.show_rebirth_lv(cid)
	await wait.call(0.8)
	await shot.call("valkyrie")
	for bg_name in ["", "Noche"]:
		if bg_name != "":
			for b in menus.find_children("*", "Button", true, false):
				if str((b as Button).text) == tr(bg_name):
					(b as Button).pressed.emit()
			await wait.call(0.5)
		for id in ["ein_wings", "valk_feathers", "bifrost", "asgard"]:
			var desc: = tr(str(GameData.REBIRTH_LV_LOOKS.filter( func(l): return str(l.id) == id)[0].desc))
			var found: = false
			for c in menus.find_children("*", "PanelContainer", true, false):
				if str(c.tooltip_text) == desc:
					c.mouse_entered.emit()
					found = true
					break
			print("RLVPRESTIGE hover %s found=%s" % [id, found])
			await wait.call(0.85)
			await shot.call("look_%s%s_a" % [id, bg_name])
			await wait.call(1.1)
			await shot.call("look_%s%s_b" % [id, bg_name])
	menus._back_to_hub()
	menus.close()
	await wait.call(0.4)


	var off: = []
	for l in GameData.REBIRTH_LV_LOOKS:
		if int(l.get("at", 0)) < 100:
			off.append(str(l.id))
	Save.data.classes[cid]["looks_off"] = off
	world.enter_town(cid)
	await wait.call(3.0)
	var town: Town = world.town
	var flair: = town.find_children("*", "Node3D", true, false).filter( func(n): return n is RebirthFlair)
	print("RLVPRESTIGE town flairs=%d looks=%s" % [flair.size(), str((flair[0] as RebirthFlair).looks) if not flair.is_empty() else "[]"])
	for f in flair:
		(f as RebirthFlair)._wing_t = 0.2
	await wait.call(0.9)
	await shot.call("town_stand_a")
	await wait.call(1.4)
	await shot.call("town_stand_b")

	var start: = town.hero.position
	var t0: = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1600:
		var k: = float(Time.get_ticks_msec() - t0) / 1600.0
		town.hero.position = start + Vector3(-4.0 * k, 0, 1.5 * k)
		await get_tree().process_frame
	await shot.call("town_walk")
	get_tree().quit()
