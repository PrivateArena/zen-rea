extends Node









var world: World


func run(w: World, _args: Array) -> void :
	world = w
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	for id in ["poring", "lunatic"]:
		Save.add_pet(id)
	for id in ["fire_bolt", "storm_gust"]:
		Save.add_plagiarism(id)
	world.enter_town("swordsman")
	await wait.call(1.0)
	var fails: = 0
	var put: = func(pet: String, copy: String):
		Save.set_active_pet(pet)
		if Save.plagiarism_pick() != copy:
			Save.set_plagiarism_pick(copy)
	var check: = func(label: String, pet: String, copy: String) -> int:
		var ok: = Save.active_pet() == pet and Save.plagiarism_pick() == copy
		print("CLASSKIT %s pet=%s copy=%s %s" % [label, Save.active_pet(), Save.plagiarism_pick(), "ok" if ok else "FAIL (want %s %s)" % [pet, copy]])
		return 0 if ok else 1
	put.call("poring", "fire_bolt")
	world.town.change_hero("mage")
	await wait.call(0.5)

	fails += check.call("mage_first", "poring", "fire_bolt")
	put.call("lunatic", "storm_gust")
	world.town.change_hero("swordsman")
	await wait.call(0.5)
	fails += check.call("back_swordsman", "poring", "fire_bolt")
	world.town.change_hero("mage")
	await wait.call(0.5)
	fails += check.call("back_mage", "lunatic", "storm_gust")
	fails += await _shared_cards(wait)
	world.menus.close()
	world.set_stage("prontera")
	world.start_run("swordsman")
	await wait.call(0.5)
	fails += check.call("run_swordsman", "poring", "fire_bolt")
	print("CLASSKIT fails=%d" % fails)
	get_tree().quit()




func _shared_cards(wait: Callable) -> int:
	var acc: = ""
	for id in GameData.ITEMS:
		var d: Dictionary = GameData.ITEMS[id]
		if str(d.get("slot", "")) == "acc" and not d.has("classes") and not d.has("jobs")\
		and Equipment.card_fits({"id": id, "slots": 1}, "lunatic_card"):
			acc = str(id)
			break
	if not Save.add_to_storage({"id": acc, "slots": 1}, true):
		print("CLASSKIT shared FAIL (no storage for %s)" % acc)
		return 1
	var uid: = str(Save.storage()[-1].uid)
	for cid in ["mage", "swordsman"]:
		Save.set_loadout_slot(cid, "acc1", uid)
	if not Save.data.get("eternal") is Dictionary:
		Save.data["eternal"] = {}
	for c in ["lunatic_card", "ghoul_card"]:
		Save.data.eternal[c] = int(Save.data.eternal.get(c, 0)) + 1
	Save.add_zeny(100000)
	Save.set_eternal(uid, "lunatic_card")
	var z0: = Save.zeny()
	var fails: = 0
	var check: = func(label: String, want: String) -> int:
		var got: Array = Save.storage_item(uid).get("eternal", [])
		var ok: = got == [want] and Save.zeny() == z0
		print("CLASSKIT %s %s cards=%s zeny=%d %s" % [label, acc, got, Save.zeny() - z0, "ok" if ok else "FAIL (want %s)" % want])
		return 0 if ok else 1
	world.town.change_hero("swordsman")
	await wait.call(0.5)
	fails += check.call("shared_first", "lunatic_card")
	Save.unset_eternal(uid, 0, true)
	Save.set_eternal(uid, "ghoul_card")
	world.town.change_hero("mage")
	await wait.call(0.5)
	fails += check.call("shared_mage", "lunatic_card")
	world.town.change_hero("swordsman")
	await wait.call(0.5)
	fails += check.call("shared_swordsman", "ghoul_card")
	world.town.change_hero("mage")
	await wait.call(0.5)
	return fails
