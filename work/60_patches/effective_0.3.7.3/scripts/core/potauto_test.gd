extends Node






var world: World


func run(p_world: World, _args: Array) -> void :
	world = p_world
	await _wait(1.5)
	var m: Menus = world.menus
	var it: = Equipment.make("odin_blessing", 0)
	it["refine"] = 10

	if not "fresh" in OS.get_cmdline_user_args():
		it["pot"] = {"tier": 3, "lines": [{"k": "dmg", "t": 3}, {"k": "stats", "t": 2}, {"k": "zeny", "t": 1}]}
	Save.add_to_storage(it, true)
	var uid: = str(Save.storage().back().uid)
	if it.has("pot"):
		Save.storage().back()["pot"] = it.pot.duplicate(true)
	Save.add_material("star_crumb", 1000)
	Save.set_setting("pot_auto", {"keys": ["heal"], "min": 3, "need": 1, "lock": true, "tier": 0, "legend": true, "budget": 50, "speed": 2, 
		"per": [[], [], []], "skip": [false, false, false]})
	m.show_star_smith(uid)
	await _wait(0.8)
	var panel: Node = null
	for n in m.get_tree().root.find_children("*", "", true, false):
		if n.get_script() != null and str(n.get_script().resource_path).ends_with("star_smith_panel.gd"):
			panel = n
	if panel == null:
		print("POTAUTO no panel")
		get_tree().quit()
		return
	var crumbs0: = Save.material("star_crumb")
	panel._auto_setup()
	await _wait(0.5)
	var go: Button = null
	for b in m.get_tree().root.find_children("*", "Button", true, false):
		if (b as Button).text == tr("Empezar") and (b as Button).is_visible_in_tree():
			go = b
	print("POTAUTO start button found=%s busy=%s" % [go != null, panel._busy])
	if go != null:
		go.pressed.emit()
	await _wait(3.0)
	print("POTAUTO rolls=%d spent=%d crumbs %d -> %d busy=%s auto=%s" % [panel._auto_n, panel._auto_spent, crumbs0, Save.material("star_crumb"), panel._busy, panel._auto])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://potauto.png")
	get_tree().quit()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
