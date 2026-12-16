extends Node











var world: World


func run(w: World, args: Array) -> void :
	world = w
	var dir: = str(args[args.find("--wpfix-test") + 1]) if args.find("--wpfix-test") + 1 < args.size() else "user://wpfix"
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	Save.set_setting("onboarded", true)
	var ok: = true

	for sid in ["soul_storm_bow", "soul_clone_blade", "soul_critical_ring", "soul_tiger_footskin"]:
		var txt: = Equipment.desc_of(Equipment.make(sid, 0))
		print("WPFIX soul %s own=%s | %s" % [sid, Equipment.soul_desc(str(GameData.ITEMS[sid].soul_of)) != "", txt.left(90)])
		if txt == "":
			ok = false
	if Equipment.desc_of(Equipment.make("soul_storm_bow", 0)).contains("arco de Viento"):
		ok = false

	for k in ["no_skills", "no_basic"]:
		print("WPFIX cond %s long=%s | short=%s" % [k, WorldBossText.long(k), WorldBossText.short(k)])

	var BS = load("res://scripts/ui/bonus_summary.gd")
	var pacts: = ["devotion", "solitude", "arsenal", "vengeance", "agony", "horizon", "brawl", "retaliation", "venom", "glacial", "affinity", "bond", "chorus"]
	var src: Array = BS._sources(null, ["lord_of_death_card"], [], "", pacts, {})
	var pact_col: Dictionary = {}
	var card_col: Dictionary = {}
	for s in src:
		if str(s[0]) == TranslationServer.translate("Pactos"):
			pact_col = s[1]
		if str(s[0]) == TranslationServer.translate("Cartas"):
			card_col = s[1]
	print("WPFIX pacts %s" % str(pact_col))
	print("WPFIX cards %s" % str(card_col))
	for k in ["free_skill_dmg", "free_sweep", "free_targets", "full_skill_dmg", "full_taken", "veng_dmg", "ill_dmg", "far_dmg", "close_cut", 
			"near_dmg", "far_cut", "hit_proc", "poison_hit", "status_vuln", "weak_bonus", "summon_boss", "song_dmg"]:
		if absf(float(pact_col.get(k, 0.0))) < 0.0005:
			print("WPFIX missing pact row %s" % k)
			ok = false
	if absf(float(card_col.get("stun_hit", 0.0))) < 0.0005:
		ok = false
	BS.open(world.menus, src)
	await wait.call(0.8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/bonus_pacts.png" % dir)
	world.menus.close()

	GameData.set_meta("wb_fake", {"boss": "baphomet", "conds": ["no_skills", "no_basic", "weak:fire"], "kills": 2, "need": 30000.0, "into": 12000.0, 
		"players": 37, "ends": 140000, "now": 0, "week": "2026-50", "top": [], "me": null})
	world.menus.show_world_boss("swordsman")
	await wait.call(1.5)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/wb_window.png" % dir)
	world.menus.close()
	GameData.remove_meta("wb_fake")

	var idx: int = get_parent().call("_tower_build")
	var st: = {"week": "2026-50", "boss": "baphomet", "conds": ["no_skills"], "kills": 0, "need": 1000000000000.0, "into": 0.0, 
		"players": 0, "ends": 140000, "now": 0, "top": [], "me": null}
	GameData.set_meta("wb_time", 60.0)
	world.start_world_boss(idx, st)
	for k in 40:
		await wait.call(0.5)
		if world.world_boss != null and str(world.world_boss.state) == "fight" and world.raid.boss != null:
			break
	var wb = world.world_boss
	if wb == null or str(wb.state) != "fight":
		print("WPFIX no fight")
		ok = false
	else:
		var p: Player = world.player
		p.max_hp = 1000000000000.0
		p.hp = 1000000000000.0
		var e: Enemy = world.raid.boss
		var hp0: = e.hp
		p.effects["stagger_hit"] = 1.0
		var g0: = float(world.stagger.gauge(world, e).k)
		world.damage_by = p
		world.damage_tag = "wpfix_skill"
		world.damage_enemy(e, 1000.0, Vector3.ZERO, "skill", "neutral", "wpfix_skill")
		var g1: = float(world.stagger.gauge(world, e).k)
		var shown_at = wb._immune_at.get("wpfix_skill")
		world.damage_tag = "wpfix_skill"
		world.damage_enemy(e, 1000.0, Vector3.ZERO, "skill", "neutral", "wpfix_skill")
		var shown_again = wb._immune_at.get("wpfix_skill")
		print("WPFIX wb skill: hp %.0f -> %.0f gauge %.3f -> %.3f immune_at=%s again=%s" % [hp0, e.hp, g0, g1, shown_at, shown_again])
		if e.hp < hp0 or g1 > g0 + 0.0001 or shown_at == null or shown_at != shown_again:
			ok = false
		world.damage_tag = "basic"
		world.damage_enemy(e, 1000.0, Vector3.ZERO, "basic", "neutral", "basic")
		var g2: = float(world.stagger.gauge(world, e).k)
		print("WPFIX wb basic: hp -> %.0f gauge -> %.3f" % [e.hp, g2])
		if e.hp >= hp0:
			ok = false
		p.effects.erase("stagger_hit")



		var until_clock: = world.clock + float(wb.IMMUNE_EVERY) + 0.3
		var guard: = 0
		while world.clock < until_clock and guard < 200:
			await wait.call(0.1)
			guard += 1
		world.damage_by = p
		world.damage_tag = "wpfix_skill"
		world.damage_enemy(e, 1000.0, Vector3.ZERO, "skill", "neutral", "wpfix_skill")
		var shown_later = wb._immune_at.get("wpfix_skill")
		print("WPFIX wb immune later=%s (first %s) clock=%.2f state=%s paused=%s hp=%.0f" % [shown_later, shown_at, world.clock, wb.state, 
			get_tree().paused, e.hp])
		if shown_later == null or float(shown_later) <= float(shown_at):
			ok = false
		await wait.call(0.6)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/wb_fight.png" % dir)

	var p2: Player = world.player
	if p2 != null:
		var u_tags: Array = p2.hc_rule_tags.keys().filter( func(t): return str(t).begins_with("u_"))
		print("WPFIX rule tags=%s" % str(p2.hc_rule_tags))
		if not u_tags.is_empty():
			ok = false


	var audit: Array = GameData.growth_audit()
	print("WPFIX growth_audit=%d %s" % [audit.size(), str(audit.slice(0, 5))])
	if not audit.is_empty():
		ok = false
	print("WPFIX done ok=%s" % ok)
	get_tree().quit()



class WorldBossText:
	static func long(k: String) -> String:
		return load("res://scripts/core/world_boss.gd").cond_text(k, "")

	static func short(k: String) -> String:
		return load("res://scripts/core/world_boss.gd").cond_text(k, "", true)
