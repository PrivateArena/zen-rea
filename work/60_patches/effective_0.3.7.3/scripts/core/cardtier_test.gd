extends Node






var world: World


func run(w: World, args: Array) -> void :
	world = w
	var dir: = str(args[args.find("--cardtier-test") + 1])
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/ct_%s.png" % [dir, label])
	await wait.call(1.5)

	if not Save.data.has("eternal"):
		Save.data["eternal"] = {}
	for c in GameData.CARDS:
		Save.data.cards[c] = 1
		if str(GameData.CARDS[c].get("type", "")) == "weapon":
			Save.data.eternal[c] = 1
	Save.add_to_storage(Equipment.make("knife", 4))
	var uid: = str(Save.storage()[-1].uid)
	var m: Menus = world.menus
	for t in m.CARD_TIER_IDS:
		m._album_tier = t
		var ids: Array = m._album_ids([])
		var tiers: = {}
		for id in ids:
			tiers[GameData.card_tier(str(id))] = int(tiers.get(GameData.card_tier(str(id)), 0)) + 1
		print("CARDTIER album tier='%s' n=%d %s" % [t, ids.size(), tiers])
	m._album_tier = "mvp_boss"
	m._album_tab = "cards"
	m.show_album()
	await wait.call(0.8)
	await shot.call("album")
	m.close()
	m._socket_uid = uid
	for t in ["", "mvp", "mvp_boss"]:
		m._eternal_tier = t
		m._eternal_sel = 0
		m.show_socket()
		await wait.call(0.5)
		await shot.call("socket_" + (t if t != "" else "all"))
	m._eternal_find = "zzzz"
	m.show_socket()
	await wait.call(0.4)
	await shot.call("socket_none")
	get_tree().quit()
