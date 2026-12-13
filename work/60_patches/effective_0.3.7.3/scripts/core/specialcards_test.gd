extends Node








func run(_w: World, _args: Array) -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	for c in ["peco_egg_card", "orc_shaman_card", "baphomet_jr_card", "bomb_poring_card", "marine_sphere_card", "randgris_card", "ghostring_card", "moonlight_card", "poring_card"]:
		var l: = GameData.card_awaken_line(c)
		print("SPECIAL tier %s %s fuse=%d stars=%s awaken=%s" % [c, GameData.card_tier(c), GameData.fuse_cost(c), str(GameData.CARD_STAR_COPIES[GameData.card_tier(c)]), str(l)])


	var id: = GameData.REBIRTH_CARD
	Save.data.rebirths = {"swordsman": 1, "mage": 1}
	for cid in ["swordsman", "mage", "gunslinger"]:
		if not Save.data.classes.get(cid) is Dictionary:
			Save.data.classes[cid] = {"level": 1, "xp": 0, "stats": {}}
	Save.data.classes.swordsman["rlv"] = 3
	Save.data.classes.mage["rlv"] = 1
	Save.data.classes.gunslinger["rlv"] = 2
	Save.data.erase("randgris_given")
	if Save.data.has("eternal"):
		Save.data.eternal.erase(id)
	Save.data.cards.erase(id)
	Save._pay_randgris()
	print("SPECIAL randgris earned=%d eternal=%d album=%s given=%d" % [Save.randgris_earned(), Save.eternal(id), Save.has_card(id), int(Save.data.get("randgris_given", 0))])
	Save._pay_randgris()
	print("SPECIAL randgris again eternal=%d (same: never twice)" % Save.eternal(id))

	Save.data.classes.mage["rlv"] = 2
	Save._pay_randgris()
	print("SPECIAL randgris +1 eternal=%d" % Save.eternal(id))

	Save.data["zeny"] = 1000000000
	var r: = Save.card_star_up(id)
	Save._pay_randgris()
	print("SPECIAL randgris star=%d (%s) eternal=%d" % [Save.card_star(id), r, Save.eternal(id)])

	Save.data.cards["ghostring_card"] = 1
	Save.data.cards["peco_egg_card"] = 1
	var seen: = {}
	var arcade = load("res://scripts/core/horde_arcade.gd")
	for i in 3000:
		seen[str(arcade._mvp_card())] = true
	print("SPECIAL horde ghostring=%s peco=%s orc_shaman=%s pool=%d" % [seen.has("ghostring_card"), seen.has("peco_egg_card"), seen.has("orc_shaman_card"), seen.size()])
	get_tree().quit()
