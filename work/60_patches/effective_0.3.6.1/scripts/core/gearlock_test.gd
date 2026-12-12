extends Node









var world: World


func run(p_world: World, _args: Array) -> void :
	world = p_world
	await _wait(1.5)
	Save.set_setting("onboarded", true)
	world.menus.auto_pick = true
	world.start_horde("mage", "pay_cave", GameData.HORDE_DANGER, 0, "", {}, false)
	world.menus.close()
	get_tree().paused = false
	await _wait(0.5)
	var ok: = true
	for build: int in [0, -1]:
		var eq: Equipment = world.player.equipment

		eq.bag.append(Equipment.make("rod", 3))
		eq.equip_from_bag(eq.bag.size() - 1, "weapon")
		var w: Dictionary = eq.slots.weapon
		eq.add_card("fabre_card")
		var cards: = (w.cards as Array).size()
		world.horde_build = build
		world.menus._unequip("weapon")
		var off: bool = eq.slots.get("weapon") == null
		if off:
			eq.equip_from_bag(eq.bag.size() - 1, "weapon")
		w = eq.slots.weapon
		eq.bag.append(Equipment.make("rod", 1))
		var bag_n: = eq.bag.size()
		world.menus._inv_equip(bag_n - 1, "weapon")
		var put: bool = not is_same(eq.slots.weapon, w)
		if put:
			eq.equip_from_bag(eq.bag.size() - 1, "weapon")
		w = eq.slots.weapon
		cards = (w.cards as Array).size()
		var unsocketed: = false
		if cards > 0:
			var root: Control = world.menus.get("_root")

			var cell: Control = world.menus._socket_cell("weapon", 0, w)
			if root != null:
				root.add_child(cell)
			var ev: = InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_RIGHT
			ev.pressed = true
			cell.gui_input.emit(ev)
			unsocketed = (w.cards as Array).size() < cards
			if is_instance_valid(cell):
				cell.queue_free()
		var want: bool = build < 0
		var good: bool = off == want and put == want and (cards == 0 or unsocketed == want)
		ok = ok and good
		print("GEARLOCK build=%d unequip=%s equip=%s unsocket=%s (cards %d) %s" % [build, off, put, unsocketed, cards, "ok" if good else "WRONG"])
		world.menus.close()
	print("GEARLOCK done ok=%s" % ok)
	get_tree().quit()


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
