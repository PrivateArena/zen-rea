extends Node









var world: World


func run(w: World, args: Array) -> void :
	world = w
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	Save.set_setting("onboarded", true)
	var ok: = true

	world.training = true
	world.danger = 1
	world.set_stage(GameData.TRAINING_STAGE)
	world.start_run("swordsman", true)
	await wait.call(0.8)
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	var before: = Save.material("legend_coin")

	for i in 5:
		var it: = Equipment.make("tyr_gauntlet", 0)
		it["lent"] = true
		p.equipment.bag.append(it)
	var plain: = Equipment.make("tyr_mail", 0)
	p.equipment.bag.append(plain)
	var worth: Array = p.equipment.unlocked_value()
	var sold: Dictionary = p.equipment.sell_unlocked()
	var after: = Save.material("legend_coin")
	var good: = after == before and int(sold.coins) == 0 and int(worth[2]) == 0 and int(sold.count) == 6
	print("COINDUPE training off=%s worth=%s sold=%s coins %d -> %d ok=%s" % [Equipment.coins_off, worth, sold, before, after, good])
	ok = ok and good
	world.abandon_run()
	get_tree().paused = false
	await wait.call(0.8)

	world.training = false
	world.set_stage("prontera_field" if GameData.STAGES.has("prontera_field") else str(GameData.STAGES.keys()[0]))
	world.start_run("swordsman")
	await wait.call(0.8)
	world.menus.close()
	get_tree().paused = false
	p = world.player
	before = Save.material("legend_coin")
	p.equipment.bag.append(Equipment.make("tyr_mail", 0))
	var lent: = Equipment.make("tyr_greaves", 0)
	lent["lent"] = true
	p.equipment.bag.append(lent)
	sold = p.equipment.sell_unlocked()
	after = Save.material("legend_coin")
	var want: = int(GameData.LEGEND_COINS.legendary)
	good = not Equipment.coins_off and after - before == want and int(sold.coins) == want
	print("COINDUPE run off=%s sold=%s coins %d -> %d want +%d ok=%s" % [Equipment.coins_off, sold, before, after, want, good])
	ok = ok and good
	world.abandon_run()
	get_tree().paused = false
	print("COINDUPE done ok=%s" % ok)
	get_tree().quit()
