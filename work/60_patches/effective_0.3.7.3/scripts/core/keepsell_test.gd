extends Node






var world: World


func run(w: World, args: Array) -> void :
	world = w
	var dir: = str(args[args.find("--keepsell-test") + 1])
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/ks_%s.png" % [dir, label])
	await wait.call(1.5)
	var m: Menus = world.menus
	var common: Array = m._gear_common()
	var by_slot: = {}
	for id in common:
		var sl: = str(GameData.ITEMS[id].slot)
		by_slot[sl] = int(by_slot.get(sl, 0)) + 1
	print("KEEPSELL common=%d %s" % [common.size(), by_slot])

	for i in common.size():
		if i % 2 == 0:
			Save.mark_seen("items", str(common[i]))
	var keep_ids: = [str(common[0]), str(common[2]), str(common[4])]
	Save.set_setting("autosell_keep", keep_ids)
	m._album_tab = "gear"
	m._gear_tab = "common"
	m.show_album()
	await wait.call(0.8)
	await shot.call("1_common")
	m._gear_tab = "legend"
	m.show_album()
	await wait.call(0.6)
	await shot.call("2_legend")
	m.close()

	Save.set_setting("autosell", [0, 1, 2])
	Save.set_setting("autosell_purple", true)
	world.set_stage("prontera")
	world.start_run("swordsman")
	await wait.call(1.0)
	var eq: Equipment = world.player.equipment

	for k in eq.slots:
		if eq.slots[k] == null:
			eq.slots[k] = {"id": "knife", "slots": 0, "refine": 0, "cards": [], "perm": true}
	eq.auto_upgrade = false
	var kept_one: = str(keep_ids[0])
	var other: = ""
	for id in common:
		if not keep_ids.has(str(id)):
			other = str(id)
			break
	for tier in [0, 3]:
		var a: = eq.receive(Equipment.make(kept_one, tier))
		var b: = eq.receive(Equipment.make(other, tier))
		print("KEEPSELL tier=%d kept %s -> %s | other %s -> %s" % [tier, kept_one, a.result, other, b.result])

	Save.set_setting("autosell", [])
	Save.set_setting("autosell_purple", false)
	while eq.bag.size() < eq.bag_max:
		eq.receive(Equipment.make(other, 0))
	var r: = eq.receive(Equipment.make(other, 0))
	print("KEEPSELL full bag: new %s, sold=%s kept_in_bag=%d" % [r.result, str(r.get("sold", {}).get("id", "-")), 
		eq.bag.filter( func(x): return str(x.id) == kept_one).size()])
	Save.set_setting("autosell", [0, 1, 2])
	Save.set_setting("autosell_purple", true)
	print("KEEPSELL filtered_value=%s (bag %d, kept %d)" % [eq.filtered_value(), eq.bag.size(), eq.bag.filter( func(x): return str(x.id) == kept_one).size()])
	m.show_inventory()
	await wait.call(0.6)
	await shot.call("3_inventory")


	Save.set_setting("autosell_keep_purple", true)
	eq.bag.clear()
	for tier in [0, 3]:
		var c: = eq.receive(Equipment.make(kept_one, tier))
		print("KEEPSELL purple_only tier=%d -> %s" % [tier, c.result])
	Save.set_setting("autosell_keep_purple", false)
	var faces: Array = common.filter( func(id): return GameData.ITEMS[id].get("face", false))
	print("KEEPSELL face_in_common=%d" % faces.size())

	m._keep_sell_window( func(): print("KEEPSELL window closed"))
	await wait.call(0.8)
	await shot.call("4_window")

	m._evo_class = "acolyte"
	m._evo_for = "acolyte"
	m._album_tab = "evo"
	m.show_album()
	await wait.call(0.4)
	print("KEEPSELL evo_class=%s (hero %s)" % [m._evo_class, world.player.class_id])
	m._evo_class = "mage"
	m.show_album()
	print("KEEPSELL evo_class kept pick=%s" % m._evo_class)
	get_tree().quit()
