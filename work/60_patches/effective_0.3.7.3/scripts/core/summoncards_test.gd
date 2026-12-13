extends Node







func run(_w, _args: Array) -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	var fails: = 0
	var seen: = {}
	for sid in GameData.STAGES:
		var extra: = GameData.stage_summon_cards(str(sid))
		if extra.is_empty():
			continue
		var pool: = GameData.horde_cards(str(sid))
		for c in extra:
			seen[c] = true
			var bad: = not pool.has(c) or GameData.stage_cards(str(sid)).has(c) or GameData.card_tier(str(c)) == "normal"
			if bad:
				fails += 1
		print("SUMMONCARDS %s mvp=%s extra=%s pool=%d" % [sid, str(GameData.STAGES[sid].get("mvp", "")), extra, pool.size()])
	for c in ["bomb_poring_card", "peco_egg_card", "orc_shaman_card", "marine_sphere_card", "baphomet_jr_card"]:
		if not seen.has(c):
			print("SUMMONCARDS missing %s" % c)
			fails += 1
	print("SUMMONCARDS fails=%d" % fails)
	get_tree().quit()
