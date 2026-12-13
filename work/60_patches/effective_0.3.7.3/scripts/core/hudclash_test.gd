extends Node








var world: World
var _dir: = ""
var _view: = Vector2.ZERO
var _total: = 0
var _noregrow: = false
var _tallroll: = false


func run(w: World, args: Array) -> void :
	world = w
	_dir = str(args[args.find("--hudclash-test") + 1])
	DirAccess.make_dir_recursive_absolute(_dir)
	await _wait(1.5)
	var cid: = "swordsman"
	if args.has("dev"):

		var keep: = Save.PATH
		Save.PATH = "user://profile_dev.json"
		Save.load_profile()
		Save.PATH = keep
		cid = "merchant"
	Save.set_setting("onboarded", true)

	if args.has("tls"):
		Leaderboard.tls_blocked = true
	_noregrow = args.has("noregrow")
	_tallroll = args.has("tallroll")
	var only: = []
	for a in args:
		if str(a).begins_with("only="):
			only = str(a).substr(5).split(",")
	world.enter_town(cid)
	await _wait(2.0)
	var m = world.menus
	m._run_class = cid
	if args.has("dark"):
		m.dark_ui.set_on(true)
	if args.has("en"):
		Lang.set_language("en")
	_view = get_viewport().get_visible_rect().size
	var town: = [["sheet", "show_hero_sheet", [cid]], ["builds", "show_build_manager", [cid]], ["storage", "show_loadout", [cid]], 
		["album", "show_album", []], ["friends", "show_friends", []], ["closet", "show_closet", [cid]], ["titles", "show_titles", []], 
		["account", "show_account", []], ["options", "show_options", []], ["kafra", "show_kafra", []], ["kafra_talk", "show_kafra_talk", []], 
		["sage", "show_sage", []], ["pacts", "show_pacts", [cid]], ["refiner", "show_refiner", []], ["endow", "show_endow", []], 
		["transmute", "show_transmute", []], ["abstract", "show_abstract", []], ["socket", "show_socket", []], ["traits", "show_traits", []], 
		["souls", "show_souls", []], ["legend_souls", "show_legend_souls", []], ["star_smith", "show_star_smith", []], ["altair", "show_altair_talk", []], 
		["gacha", "show_gacha", []], ["chef", "show_chef", []], ["armory", "show_armory", []], ["tower", "show_tower", []], 
		["world_boss", "show_world_boss", [cid]], ["artist_shop", "show_artist_shop", []], 
		["guide", "show_guide", []], ["patch_notes", "show_patch_notes", []], ["coop", "show_coop", []], ["town_menu", "show_town_menu", []], 
		["valkyrie", "show_valkyrie_talk", []], ["wings", "show_valkyrie_wings", []], ["leave_town", "show_leave_town", [cid]], 
		["prep", "show_prep", [str(GameData.STAGES.keys()[0])]], ["hero_pick", "show_hero_pick", []], ["town_pick", "show_town_pick", []], 
		["nakurusa", "show_nakurusa", []], ["feedback", "show_feedback", []], ["language", "show_language", []], 
		["channels", "show_channel_list", []], ["start_stats", "show_start_stats", [cid]], ["pick_order", "show_pick_order", [cid]], 
		["wardrobe", "show_wardrobe", [cid]], ["rebirth", "show_rebirth", [cid]], ["cloud", "show_cloud_backups", []]]
	for pg in town:
		if only.is_empty() or only.has(pg[0]):
			await _page(m, pg[0], func(): m.callv(pg[1], pg[2]))


	if only.is_empty() or only.has("star_rolled"):
		await _page(m, "star_rolled", func():
			m.show_star_smith()

			await _wait(1.0)
			for i in 30:
				await get_tree().process_frame
			var panel = _find_panel(m._ro_window_root)

			if _noregrow:
				for c in m._ro_window_root.minimum_size_changed.get_connections():
					m._ro_window_root.minimum_size_changed.disconnect(c.callable)
			if panel != null:

				var it: = Save.storage_item(str(panel._uid))
				var keys: Array = GameData.POTENTIAL_LINES.keys()
				it["pot"] = {"tier": 3, "lines": [{"k": "stats", "t": 3}, {"k": str(keys[1]), "t": 2}, {"k": str(keys[2]), "t": 2}]}
				panel._before = [{"k": str(keys[3]), "t": 2}, {"k": str(keys[4]), "t": 2}, {"k": str(keys[5]), "t": 1}]
				panel._refresh(true)


				if _tallroll:
					var pad: = Control.new()
					pad.custom_minimum_size.y = 260.0
					panel._right.add_child(pad)
					var r: Control = m._ro_window_root
					print("STARFIT before k=%.2f y=%.0f h=%.0f" % [r.scale.x, r.position.y, r.get_combined_minimum_size().y * r.scale.y])
					for i in 5:
						await get_tree().process_frame
					print("STARFIT after k=%.2f y=%.0f h=%.0f conns=%d" % [r.scale.x, r.position.y, r.get_combined_minimum_size().y * r.scale.y, r.minimum_size_changed.get_connections().size()]))




	if only.has("socket_find"):
		var ca: = "fallen_randgris" if GameData.CARDS.has("fallen_randgris") else str(GameData.CARDS.keys()[0])
		var cb: = str(GameData.CARDS.keys().filter( func(c): return str(c) != ca)[3])
		var with: = 0

		for id in ["two_handed_sword", "katzbalger", "muramasa", "slayer", "bastard_sword"]:
			var wpn: = Equipment.make(id, 2)
			wpn["uid"] = "sf_%s" % id
			Save.storage().append(wpn)
		for it in Save.storage():
			if with < 3 and Equipment.item_type(it) == "weapon":
				it["extra_slots"] = 2
				it["eternal"] = [ca, cb] if with == 0 else [ca]
				with += 1
		Save.add_zeny(100000000)
		m._store_query = tr(str(GameData.CARDS[ca].name)).substr(0, 9)
		await _page(m, "socket_find", func(): m.show_socket(), false)
		var grid_seen: = 0
		for c in m._ro_window_root.find_children("*", "Button", true, false):
			if c.has_meta("store_it") and c.is_visible_in_tree():
				grid_seen += 1
		var btn: = ""
		for c in m._ro_window_root.find_children("*", "Button", true, false):
			if c.is_visible_in_tree() and (str(c.text).contains("(") and str(c.text).contains(" z")):
				btn += "[%s dis=%s] " % [c.text, c.disabled]
		print("SOCKFIND query=%s cells=%d buttons=%s" % [m._store_query, grid_seen, btn])
		var items: Array = m._store_shown().filter(m._store_matches)
		var only_c: Dictionary = m._store_query_cards(items)
		m._eternal_out_all(items, only_c)
		await _wait(0.5)
		var left_a: = 0
		var left_b: = 0
		for it in Save.storage():
			left_a += (it.get("eternal", []) as Array).count(ca)
			left_b += (it.get("eternal", []) as Array).count(cb)
		print("SOCKFIND out only=%s left_a=%d left_b=%d" % [only_c.keys(), left_a, left_b])
		m._store_query = ""
		m.close()
		await _wait(0.3)


	if only.has("rule_slots"):
		for k in GameData.CLASS_RULES:
			var ex: Array = GameData.rule_extra_passives(str(k))
			if not ex.is_empty():
				print("RULESLOT %s %s" % [k, ex.map( func(e): return "%s+%d" % [e[0].id, e[1]])])
		await _page(m, "rule_slots", func():
			var layer: = CanvasLayer.new()
			layer.layer = 50
			m.add_child(layer)
			var flow: = HFlowContainer.new()
			flow.position = Vector2(10, 10)
			flow.size = Vector2(_view.x - 20, _view.y - 20)
			layer.add_child(flow)
			for k in ["professor", "druid", "kagerou", "high_wizard"]:
				flow.add_child(HoverCard.build(HoverCard.rule_info(k))))
	if only.has("refiner_find"):
		m._store_query = "sword"
		await _page(m, "refiner_find", func(): m.show_refiner())
		m._store_query = ""
	if only.is_empty() or only.has("rush"):
		await _page(m, "rush", func(): m.RushWindow.show(m, cid))
	if only.is_empty() or only.has("horde"):
		await _page(m, "horde", func(): m.HordeWindow.show(m, cid))


	if args.has("widewin"):
		await _page(m, "horde_wide", func():
			m.HordeWindow.show(m, cid)
			var r: Control = m._ro_window_root
			r.get_child(0).custom_minimum_size.x = _view.x - 120.0
			m._fit_cutin.call_deferred())
	if only.is_empty() or only.has("einherjar"):
		await _page(m, "einherjar", func(): m.EinherjarHall.open(m))




	if only.has("styles"):
		for case in [["gunslinger", 0, ["six_shooter", "rifle", "single_shotgun", "destroyer"], ["desperado", "tracking", "spread_attack", "fire_rain"]], 
				["thief", 0, ["jur", "knife", "blade", "axe"], ["sonic_blow", "meteor_assault"]], 
				["thief", 1, ["knife", "blade", "bow"], ["back_stab", "raid", "double_strafe"]], 
				["ninja", 0, ["knife", "kagekiri", "huuma_bird_wing"], ["cross_slash", "kunai_explosion", "throw_huuma"]], 
				["super_novice", -1, ["knife", "sword", "axe", "mace", "rod"], ["envenom", "bash", "mammonite", "holy_light", "fire_bolt"]]]:
			world.start_run(str(case[0]))
			await _wait(3.0)
			var sp: Player = world.player
			if int(case[1]) >= 0:
				sp.job_change(int(case[1]))
			for wid in case[2]:
				if not GameData.ITEMS.has(str(wid)):
					print("STYLE missing %s" % wid)
					continue
				sp.equipment.slots.weapon = Equipment.make(str(wid), 0)
				sp.recompute()
				var row: = []
				for sk in case[3]:
					row.append("%s=%.3f" % [sk, sp.skill_mult_for(str(sk))])
				print("STYLE %s/%s %s basic=%.3f aspd=%.3f  %s" % [case[0], sp.job_line_id(), wid, sp.basic_mult, sp.aspd_bonus, " ".join(row)])
				for ln in m._style_lines(str(wid)):
					print("STYLE   card: %s" % ln[0])
			for sk in case[3]:
				print("STYLE   tag %s: %s" % [sk, " | ".join(GameData.style_tags(GameData.style_line(sp.class_id, str(sp.job2.get("id", ""))), str(sk)))])

			if str(case[0]) == "gunslinger":
				sp.equipment.reborn = true
				for pair in [["rifle", "lever_action_rifle"], ["rifle", "six_shooter"]]:
					sp.equipment.slots.weapon = Equipment.make(str(pair[0]), 0)
					sp.equipment.slots.shield = Equipment.make(str(pair[1]), 0)
					sp.recompute()
					print("STYLE rebellion %s+%s two=%s tracking=%.3f desperado=%.3f" % [pair[0], pair[1], sp.two_weapons(), sp.skill_mult_for("tracking"), sp.skill_mult_for("desperado")])
				sp.equipment.slots.shield = null
				sp.recompute()
				var card: = HoverCard.build(world.hud._skill_hover("tracking"))
				m.add_child(card)
				card.position = Vector2(40, 40)
				await _wait(0.5)
				get_viewport().get_texture().get_image().save_png(_dir.path_join("style_skill.png"))
				card.queue_free()
				var wcard: = HoverCard.build(m._item_hover(Equipment.make("six_shooter", 0)))
				m.add_child(wcard)
				wcard.position = Vector2(40, 40)
				await _wait(0.5)
				get_viewport().get_texture().get_image().save_png(_dir.path_join("style_weapon.png"))
				wcard.queue_free()
			await _wait(1.0)



	if only.has("archer_dagger"):
		for case in [["archer", -1, false, "m"], ["hunter", 0, false, "m"], ["sniper", 0, true, "m"], ["sniper_f", 0, true, "f"]]:
			world.start_run("archer")
			await _wait(3.0)
			var ap: Player = world.player
			if int(case[1]) >= 0:
				ap.reborn = bool(case[2])
				ap.equipment.reborn = bool(case[2])
				ap.job_change(int(case[1]))
			ap.appearance["gender"] = str(case[3])
			for wid in ["bow", "knife"]:
				ap.equipment.slots.weapon = Equipment.make(wid, 0)
				ap.equipment.slots.shield = Equipment.make("guard", 0) if wid == "knife" else null
				ap.recompute()
				print("ARCHERDAG %s %s job=%s ranged=%s range=%.1f shield_ok=%s shield_view=%s weapon=%s land_mine=%.3f double_strafe=%.3f" % [case[0], wid, 
					ap.job_line_id(), ap.def.basic.get("ranged", false), float(ap.def.basic.range), ap.equipment.usable_shield(), ap.shield_view(), 
					ap.weapon_view()[0], ap.skill_mult_for("land_mine"), ap.skill_mult_for("double_strafe")])
			for ln in m._style_lines("knife"):
				print("ARCHERDAG   card: %s" % ln[0])
			ap._build_visual()
			await _wait(1.2)
			var img: = get_viewport().get_texture().get_image()
			var c: = Vector2i(img.get_width() / 2, img.get_height() / 2)
			var crop: = img.get_region(Rect2i(c.x - 90, c.y - 130, 180, 180))
			crop.resize(540, 540, Image.INTERPOLATE_NEAREST)
			crop.save_png(_dir.path_join("archer_dagger_%s.png" % case[0]))
			if str(case[0]).begins_with("sniper"):
				for fi in 4:
					ap.facing = [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0)][fi]
					await _wait(0.6)
					var im2: = get_viewport().get_texture().get_image()
					var cr2: = im2.get_region(Rect2i(c.x - 90, c.y - 130, 180, 180))
					cr2.resize(360, 360, Image.INTERPOLATE_NEAREST)
					cr2.save_png(_dir.path_join("archer_dagger_%s_dir%d.png" % [case[0], fi]))
	if only.is_empty() or only.has("town"):
		await _page(m, "town", func(): pass)
	if only.is_empty() or only.has("run"):
		m.auto_pick = true
		world.start_run(cid)
		await _wait(4.0)
		m.auto_pick = false
		await _page(m, "run_hud", func(): pass, false)
		var p: Player = world.player
		var ids: = []
		for s in p.skills:
			ids.append(s)
		var shown: = []
		for i in mini(3, ids.size()):
			shown.append({"kind": "skill", "id": ids[i], "level": 2, "from": 1, "rarity": i, "w": 1.0, "mult": 1})
		if not shown.is_empty():
			await _page(m, "run_levelup", func(): m.show_level_up(shown))
		for pg in [["run_pause", "show_pause", []], ["run_inventory", "show_inventory", []], ["run_equipment", "show_equipment", []], 
				["run_status", "show_status", []], ["run_options", "show_options", []], ["run_compendium", "show_compendium", []]]:
			await _page(m, pg[0], func(): m.callv(pg[1], pg[2]))
	print("CLASH done total=%d" % _total)
	get_tree().quit()


func _find_panel(n: Node) -> Node:
	if n == null:
		return null
	if n.get_script() != null and str(n.get_script().resource_path).ends_with("star_smith_panel.gd"):
		return n
	for c in n.get_children():
		var f: = _find_panel(c)
		if f != null:
			return f
	return null


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout


func _page(m, name: String, open: Callable, close: = true) -> void :
	var before: Array = m.get_children()
	open.call()
	await _wait(1.5)

	for i in 10:
		await get_tree().process_frame
	var found: = _scan()


	if not found.is_empty():
		print("CLASH %s early=%d" % [name, found.size()])
		await _wait(10.0)
		found = _scan()
	for line in found:
		print("CLASH %s %s" % [name, line])
	_total += found.size()
	var rl: Control = m._rail
	var rail_s: = "none"
	if rl != null and is_instance_valid(rl):
		rail_s = "x=%.0f vis=%s a=%.1f" % [rl.position.x, rl.is_visible_in_tree(), rl.modulate.a]
	print("CLASH page %s n=%d mode=%s rail=%s" % [name, found.size(), m._mode, rail_s])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_dir, name])
	if close:
		m.close()


		for c in m.get_children():
			if c is CanvasLayer and not before.has(c):
				c.queue_free()
		await _wait(0.3)




func _scan() -> Array:
	var boxes: = []
	for n in get_tree().root.find_children("*", "Control", true, false):
		var c: = n as Control
		if not _is_box(c):
			continue
		var r: = _clipped(c)
		if r.get_area() < 300.0 or r.get_area() > _view.x * _view.y * 0.85:
			continue
		boxes.append({"c": c, "r": r, "layer": _layer(c)})
	var out: = []
	var seen: = {}
	for a in boxes:
		var ar: Rect2 = a.r
		var ca: Control = a.c
		var full: = ca.get_global_rect()

		if full.size.x > 40.0 and (full.position.x < -2.0 or full.position.y < -2.0 or full.end.x > _view.x + 2.0 or full.end.y > _view.y + 2.0) and _clip_parent(ca) == null:
			out.append("OFFSCREEN %s %s" % [_name(ca), full])
		for b in boxes:
			var cb: Control = b.c
			if ca == cb or ca.is_ancestor_of(cb) or cb.is_ancestor_of(ca):
				continue

			if not _above(a, b) or ar.get_area() >= (b.r as Rect2).get_area():
				continue


			if int(a.layer) > int(b.layer) and _group(ca).get_area() > (b.r as Rect2).get_area():
				continue
			var i: = ar.intersection(b.r)
			if i.get_area() < 120.0 or minf(i.size.x, i.size.y) < 6.0:
				continue

			var key: = _top_under(ca, cb)
			if seen.has(key):
				continue
			seen[key] = true
			var inside: bool = (b.r as Rect2).encloses(ar)
			out.append("%s %s %s over %s %s" % ["INSIDE" if inside else "EDGE", _name(ca), ar, _name(cb), b.r])
	return out




func _top_under(a: Control, b: Control) -> String:
	var t: Node = a
	while t.get_parent() != null and t.get_parent() is Control and not (t.get_parent() as Node).is_ancestor_of(b):
		t = t.get_parent()
	return str(t.get_instance_id()) + "|" + str(b.get_instance_id())



func _group(c: Control) -> Rect2:
	var t: Control = c
	while t.get_parent() is Control and (t.get_parent() as Control).get_global_rect().get_area() < _view.x * _view.y * 0.95:
		t = t.get_parent()
	return t.get_global_rect()


func _is_box(c: Control) -> bool:
	if not c.is_visible_in_tree() or c.get_window() != get_tree().root:
		return false
	if _alpha(c) < 0.2:
		return false
	if c is Button:
		return true
	if c is PanelContainer or c is Panel:
		var sb: = c.get_theme_stylebox("panel")
		return sb != null and not (sb is StyleBoxEmpty)
	return false


func _alpha(c: CanvasItem) -> float:
	var a: = c.self_modulate.a
	var n: Node = c
	while n != null and n is CanvasItem:
		a *= (n as CanvasItem).modulate.a
		n = n.get_parent()
	return a


func _clip_parent(c: Control) -> Control:
	var n: = c.get_parent()
	while n != null and n is Control:
		if (n as Control).clip_contents or n is ScrollContainer:
			return n
		n = n.get_parent()
	return null


func _clipped(c: Control) -> Rect2:
	var r: = c.get_global_rect()
	var n: = c.get_parent()
	while n != null and n is Control:
		if (n as Control).clip_contents or n is ScrollContainer:
			r = r.intersection((n as Control).get_global_rect())
		n = n.get_parent()
	return r


func _layer(c: Node) -> int:
	var n: = c.get_parent()
	while n != null:
		if n is CanvasLayer:
			return (n as CanvasLayer).layer
		n = n.get_parent()
	return 0


func _above(a: Dictionary, b: Dictionary) -> bool:
	if int(a.layer) != int(b.layer):
		return int(a.layer) > int(b.layer)
	var ca: Control = a.c
	var cb: Control = b.c
	if ca.top_level != cb.top_level:
		return ca.top_level
	return ca.is_greater_than(cb)


func _name(c: Control) -> String:
	var bits: = []
	var n: Node = c
	for i in 3:
		if n == null:
			break
		var s: = str(n.name)
		if n is Button and (n as Button).text != "":
			s += "«%s»" % (n as Button).text.left(18)
		bits.push_front(s)
		n = n.get_parent()
	var txt: = ""
	if not (c is Button):
		for l in c.find_children("*", "Label", true, false):
			if (l as Label).text.strip_edges() != "":
				txt = " «%s»" % (l as Label).text.strip_edges().left(24).replace("\n", " ")
				break
	return "/".join(bits) + txt
