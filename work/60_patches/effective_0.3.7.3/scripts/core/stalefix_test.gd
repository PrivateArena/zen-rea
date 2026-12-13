extends Node










const StaleFix = preload("res://scripts/core/stale_fix.gd")
const CloudSave = preload("res://scripts/core/cloud_save.gd")

var world: World


func run(w: World, _args: Array) -> void :
	world = w
	await get_tree().create_timer(1.5, true, false, true).timeout
	var ok: = true
	var since: = 1797129257
	var until: = since + 3600 * 8
	Save.data["storage"] = []
	var add: = func(id: String, at: int, eternal: Array = []) -> String:
		var it: = Equipment.make(id, 0)
		it["uid"] = "%d_%d" % [at, randi() % 100000]
		it["refine"] = 0
		if not eternal.is_empty():
			it["eternal"] = eternal
		Save.storage().append(it)
		return str(it.uid)
	var before_leg: String = add.call("excalibur", since - 600)
	var in_leg: String = add.call("excalibur", since + 60)
	var in_uniq: String = add.call("sacred_excalibur", until - 60)
	var pad_leg: String = add.call("excalibur", until + 600)
	var after_leg: String = add.call("excalibur", until + 7200)
	var in_plain: String = add.call("sword", since + 60, ["poring_card", "poring_card", "fabre_card"])
	var other_plain: String = add.call("sword", since - 60, ["poring_card", "fabre_card"])


	var traded: = Equipment.make("excalibur", 0)
	traded["uid"] = "%d_%d_t1" % [since + 120, randi() % 100000]
	Save.storage().append(traded)
	var soul_id: = ""
	for id in GameData.ITEMS:
		if GameData.ITEMS[id].has("soul_of"):
			soul_id = str(id)
			break
	var soul: String = add.call(soul_id, since + 180) if soul_id != "" else ""
	var gift: String = add.call("excalibur", since + 240)
	Save.storage().back()["gift"] = true
	var kept_ways: = [str(traded.uid), gift] + ([soul] if soul != "" else [])
	Save.data["eternal"] = {"poring_card": 5, "fabre_card": 2, "lunatic_card": 1}
	Save.data["card_stars"] = {"poring_card": 3, "lunatic_card": 1}
	Save.materials()["legend_coin"] = 500

	var base: = Save.data.duplicate(true)
	base["eternal"] = {"poring_card": 2, "fabre_card": 2}
	base["card_stars"] = {"poring_card": 1}
	base["materials"] = {"legend_coin": 40}
	var packed: = CloudSave.pack(base)
	var back: = CloudSave.unpack(packed)
	if back.get("eternal", {}).get("poring_card", -1) != 2.0 and int(back.get("eternal", {}).get("poring_card", -1)) != 2:
		ok = false
		print("STALEFIX FAIL pack round trip: %s" % str(back.get("eternal")))

	var snap: = Save.data.duplicate(true)
	var out1: = StaleFix.apply(since, until, {})
	var uids: = Save.storage().map( func(it): return str(it.uid))
	print("STALEFIX nobase out=%s left=%d" % [str(out1), uids.size()])
	for u in [in_leg, in_uniq, pad_leg]:
		if uids.has(u):
			ok = false
			print("STALEFIX FAIL kept %s" % u)
	for u in [before_leg, after_leg, in_plain, other_plain] + kept_ways:
		if not uids.has(u):
			ok = false
			print("STALEFIX FAIL removed %s" % u)
	if int(out1.pieces) != 3 or Save.material("legend_coin") != 500 or Save.eternal("poring_card") != 5:
		ok = false
		print("STALEFIX FAIL nobase counts")

	Save.data = snap
	var out2: = StaleFix.apply(since, until, back)
	print("STALEFIX base out=%s eternal=%s stars=%s coins=%d" % [str(out2), str(Save.data.eternal), str(Save.data.card_stars), Save.material("legend_coin")])
	if int(out2.pieces) != 3 or int(out2.copies) != 4 or int(out2.stars) != 3 or int(out2.coins) != 460:
		ok = false
		print("STALEFIX FAIL base counts")
	if Save.eternal("poring_card") != 2 or Save.eternal("fabre_card") != 2 or Save.eternal("lunatic_card") != 0:
		ok = false
		print("STALEFIX FAIL eternal")
	for c in ["poring_card", "fabre_card"]:
		if Save.eternal_used(c) > Save.eternal(c):
			ok = false
			print("STALEFIX FAIL %s set %d > %d" % [c, Save.eternal_used(c), Save.eternal(c)])
	print("STALEFIX slots %s" % str(Save.storage().map( func(it): return it.get("eternal", []))))

	var fix: Node = null
	for c in world.titles.get_children():
		if str(c.get_script().resource_path).ends_with("stale_fix.gd"):
			fix = c
	var nt: Node = null
	for c in world.titles.get_children():
		if str(c.get_script().resource_path).ends_with("notices.gd"):
			nt = c
	if fix == null or nt == null:
		ok = false
		print("STALEFIX FAIL nodes fix=%s notices=%s" % [fix, nt])
	else:
		Save.data["stale_note"] = out2
		fix.call("_tell")
		fix.call("_tell")
		var q: Array = nt.get("_queue")
		print("STALEFIX queue=%d body=%s" % [q.size(), str(q[0].body) if not q.is_empty() else ""])
		if q.size() != 1:
			ok = false
			print("STALEFIX FAIL queue size")
		else:
			nt.call("_ack", int(q[0].id))
			if Save.data.has("stale_note"):
				ok = false
				print("STALEFIX FAIL note kept after Aceptar")

	var fresh: = StaleFix.usable_base({"since": since, "base": packed, "base_at": since - 3600})
	var stale: = StaleFix.usable_base({"since": since, "base": packed, "base_at": since - 86400 * 18})
	var none: = StaleFix.usable_base({"since": since, "base": packed})
	print("STALEFIX base fresh=%s old=%s no_at=%s soul=%s" % [str( not fresh.is_empty()), str( not stale.is_empty()), str( not none.is_empty()), soul_id])
	if fresh.is_empty() or not stale.is_empty() or not none.is_empty():
		ok = false
		print("STALEFIX FAIL base age")
	print("STALEFIX done ok=%s" % str(ok))
	get_tree().quit()
