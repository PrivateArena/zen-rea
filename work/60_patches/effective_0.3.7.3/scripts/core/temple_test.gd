extends Node





















const Temple = preload("res://scripts/core/temple.gd")
const SIM: = 2000

var world: World
var _fails: = 0
var _dir: = ""


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--temple-test")
	_dir = str(args[at + 1]) if at + 1 < args.size() else "user://temple_test"
	DirAccess.make_dir_recursive_absolute(_dir)
	var mode: = str(args[at + 2]) if at + 2 < args.size() and not str(args[at + 2]).begins_with("--") else ""
	await _wait(1.5)
	match mode:
		"bg":
			await _bg(args)
		"ui":
			await _ui_shots()
		"coophost", "coopjoin":
			await _coop(mode)
		"fit":
			await _fit()
		"class":
			await _per_class()
		_:
			_donations()
			_sim()
			await _altars_live()
			await _ui_shots()
			await _per_class()
	print("TEMPLE done fails=%d" % _fails)
	get_tree().quit()





func _fit() -> void :
	Temple._data()["tier"] = GameData.TEMPLE_TIERS.size()
	Temple._data()["prayers"] = {}
	Temple._data()["prayers_by_class"] = {}
	world.menus.auto_pick = true
	world.menus.close()
	world.start_run("mage")
	world.menus.close()
	get_tree().paused = false
	await _wait(1.0)
	world.time = 600.0
	var builds: = {
		"basic (Sniper)": {"basic": 0.85, "double_strafe": 0.15}, 
		"skills (Wizard)": {"storm_gust": 0.6, "jupitel_thunder": 0.3, "basic": 0.1}, 
		"procs (Odin/autocast)": {"proc:fire_bolt": 0.55, "proc:lord_of_vermilion": 0.25, "basic": 0.2}, 
		"slow deaths (poison/bleed)": {"poison": 0.5, "bleed": 0.3, "basic": 0.2}, 
		"summons (Maya's ants)": {"u_maya": 0.7, "basic": 0.3}, 
		"none yet (t<45 s)": {}, 
	}
	for name in builds:
		world.meter.clear()
		var shares: Dictionary = builds[name]
		for tag in shares:
			world.meter[tag] = {"dmg": 1000000000.0 * float(shares[tag]), "hits": 100, "crits": 30}
		if shares.is_empty():
			world.time = 10.0
		var fit: = world.altars.build_fit()
		var count: = {}
		var worst: = 0
		var runs: = 400
		for r in runs:
			var recent: = []
			var streak: = 0
			for i in 16:
				var g: = Temple.draw(GameData.TEMPLE_TIERS.size(), {}, recent, [], fit)
				streak = streak + 1 if not recent.is_empty() and recent.back() == g else 1
				worst = maxi(worst, streak)
				recent.append(g)
				count[g] = int(count.get(g, 0)) + 1
		var line: = []
		var keys: = count.keys()
		keys.sort_custom( func(x, y): return int(count[x]) > int(count[y]))
		for g in keys:
			line.append("%s %.1f" % [g, float(count[g]) / runs])
		print("FIT %s: %s | longest streak of one god %d" % [name, ", ".join(line), worst])
		world.time = 600.0

	var old: = {}
	for r in 400:
		for i in 16:
			var total: = 0.0
			for id in Temple.gods(GameData.TEMPLE_TIERS.size()):
				total += float(GameData.ALTARS[id].get("w", 1.0))
			var x: = randf() * total
			for id in Temple.gods(GameData.TEMPLE_TIERS.size()):
				x -= float(GameData.ALTARS[id].get("w", 1.0))
				if x <= 0.0:
					old[id] = int(old.get(id, 0)) + 1
					break
	print("FIT old draw: %s" % str(old))


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout


func _shot(name: String) -> void :
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_dir, name])
	print("TEMPLE shot %s/%s.png" % [_dir, name])


func _check(ok: bool, what: String) -> void :
	if not ok:
		_fails += 1
		print("TEMPLE FAIL %s" % what)




func _bg(args: Array) -> void :
	var vec: = func(key: String, def: Vector3) -> Vector3:
		for a in args:
			if str(a).begins_with(key + "="):
				var p: = str(a).substr(key.length() + 1).split(",")
				return Vector3(float(p[0]), float(p[1]), float(p[2]))
		return def
	var map: = "prontera"
	var fov: = 50.0
	for a in args:
		if str(a).begins_with("map="):
			map = str(a).substr(4)
		if str(a).begins_with("fov="):
			fov = float(str(a).substr(4))
	GameData.set_meta("no_spawn", true)
	world.leave_town()
	world.running = false
	world.hud.hide()
	world.menus.close()
	for c in world.run_root.get_children():
		c.queue_free()
	world.player = null
	world._load_map(map, "town" in args)
	await _wait(1.5)
	for c in world.fx_root.get_children():
		c.queue_free()
	var at: = func(p: Vector3) -> Vector3:
		var c: Vector3 = world.map.cell_center(int(p.x), int(p.y))
		return Vector3(c.x, world.map.height_at(c) + p.z, c.z)
	var from: Vector3 = vec.call("from", Vector3(150, 150, 30))
	var to: Vector3 = vec.call("to", Vector3(150, 200, 0))
	world.camera.fov = fov
	world.camera.position = at.call(from)
	world.camera.look_at(at.call(to))

	for we in world.find_children("*", "WorldEnvironment", true, false):
		(we as WorldEnvironment).environment.background_mode = Environment.BG_CLEAR_COLOR
	get_viewport().transparent_bg = true
	await _wait(0.6)
	await _shot("temple_bg")






func _rich() -> Array:
	Save.data["zeny"] = 60000000000
	for m in ["elunium", "oridecon"]:
		Save.materials()[m] = 2000
	for m in ["enriched_elunium", "enriched_oridecon", "hd_elunium", "hd_oridecon"]:
		Save.materials()[m] = 400
	Save.materials()["star_crumb"] = 100000
	Save.materials()["legend_coin"] = 20000
	var uniq: = []
	for id in GameData.ITEMS:
		if GameData.ITEMS[id].get("unique", false) and not GameData.ITEMS[id].has("soul_of") and GameData.ITEMS[id].has("slot"):
			uniq.append(str(id))

		if uniq.size() >= 5:
			break
	Save.data["storage"] = []
	var n: = 0
	for id in uniq:
		for c in 4:
			n += 1
			Save.storage().append({"id": id, "slots": 0, "extra_slots": 0, "refine": 7 if c == 1 else 0, "cards": [], "uid": "tt_%d" % n})
	Save.loadouts()["swordsman"] = {"weapon": "tt_4"}
	return uniq


func _donations() -> void :
	Save.data.erase(Temple.KEY)
	_check(Temple.tier() == 0 and Temple.prayers().is_empty() and not Temple.is_open(Temple.PREFER), "an old save is tier 0 with no prayers")
	_check( not Temple.constancy() and Temple.altar_every() == GameData.ALTAR_EVERY, "tier 0 keeps the 60-90 s altars")
	var uniq: = _rich()
	print("TEMPLE uniques in storage=%d spare=%d (4 copies each of %s; tt_4 worn, tt_2 +7)" % [Save.storage().size(), Temple.spare_uniques().size(), str(uniq)])
	var spare_ids: = Temple.spare_uniques().map( func(it): return str(it.uid))
	_check( not spare_ids.has("tt_4"), "a worn unique is never given")
	_check(Temple.spare_uniques().size() == uniq.size() * 3, "of each unique the best copy stays")

	var z0: = Save.zeny()
	var gave: = Temple.donate("zeny", 1000000)
	print("TEMPLE partial zeny gave=%d paid=%d/%d progress=%.3f full=%s zeny %d -> %d" % [gave, Temple.paid("zeny"), Temple.need("zeny"), Temple.progress(), 
		Temple.tier_full(), z0, Save.zeny()])
	_check(gave == 1000000 and Save.zeny() == z0 - 1000000 and not Temple.tier_full(), "a partial donation fills only its bar")
	_check( not Temple.complete(), "an unfinished tier is not done")
	var over: = Temple.donate("zeny", 999999999999)
	_check(Temple.paid("zeny") == Temple.need("zeny"), "a bar never takes past its need (gave %d)" % over)
	_check(Temple.donate("zeny", 5) == 0, "a full bar takes nothing")
	_check(Temple.donate("star_crumb", 5) == 0, "a material the tier does not ask is refused")
	Save.materials()["elunium"] = 20
	var e: = Temple.donate("elunium", 150)
	_check(e == 20 and Save.material("elunium") == 0, "a donation is what the player has (gave %d)" % e)
	Save.materials()["elunium"] = 2000
	while not Temple.maxed():
		var t: = Temple.tier()
		if Temple.mats().has("legend_coin"):

			var lc0: = Save.material("legend_coin")
			Temple._data().paid["legend_coin"] = Temple.need("legend_coin") + 4000
			var back: = Temple.refund_excess()
			_check(back == 4000 and Temple.paid("legend_coin") == Temple.need("legend_coin") and Save.material("legend_coin") == lc0 + 4000, 
				"coins over the cost go back (%d)" % back)
			Temple._data().paid["legend_coin"] = 0
			Save.materials()["legend_coin"] = lc0
		var line: = []
		for m in Temple.mats():
			var n: = Temple.donate(str(m), Temple.need(str(m)))
			line.append("%s %d" % [m, n])
		var done: = Temple.complete()
		print("TEMPLE tier %d -> %d (%s) gave %s | favor %d (+%d%%) defy %d constancy %s gods %d" % [t, Temple.tier(), GameData.TEMPLE_TIERS[t].name, 
			", ".join(line), int(Temple.is_open(Temple.PREFER)) + int(Temple.is_open(Temple.FAVOR)), roundi(Temple.kind_w(Temple.PREFER) * 100.0), 
			int(Temple.is_open(Temple.DEFY)), Temple.constancy(), Temple.gods().size()])
		_check(done and Temple.tier() == t + 1, "tier %d done" % (t + 1))
		if not done:
			break
	print("TEMPLE left zeny=%d crumbs=%d coins=%d uniques=%d (worn kept: %s)" % [Save.zeny(), Save.material("star_crumb"), Save.material("legend_coin"), 
		Save.storage().size(), not Save.storage_item("tt_4").is_empty()])
	_check( not Save.storage_item("tt_4").is_empty(), "the worn unique is still there")

	var lc1: = Save.material("legend_coin")
	Save.data.erase("dome_4k")
	Save._dome_refund()
	Save._dome_refund()
	_check(Save.material("legend_coin") == lc1 + 4000 and int(Save.data.get("dome_refund", 0)) == 4000, "the dome at 8000 pays 4000 back once (%d -> %d)" % [lc1, Save.material("legend_coin")])
	Save.data.erase("dome_refund")

	_check(Temple.set_state("odin", Temple.PREFER) and Temple.set_state("freyja", Temple.FAVOR) and Temple.set_state("niflheim", Temple.DEFY), "the three marks at tier 6")
	_check(Temple.set_state("thor", Temple.PREFER) and Temple.state("odin") == "" and Temple.god_of(Temple.PREFER) == "thor", "a mark moves: Odin loses Preferido to Thor")
	_check(Temple.cycle("odin") == Temple.PREFER and Temple.state("thor") == "", "a tap: none -> preferred (moved again)")
	_check(Temple.cycle("odin") == Temple.FAVOR and Temple.state("freyja") == "", "a tap: preferred -> favoured")
	_check(Temple.cycle("odin") == Temple.DEFY and Temple.state("niflheim") == "", "a tap: favoured -> rejected")
	_check(Temple.cycle("odin") == "", "a tap: rejected -> none")
	Temple.set_state("odin", Temple.PREFER)
	Temple.set_state("freyja", Temple.FAVOR)
	Temple.set_state("niflheim", Temple.DEFY)
	_check( not Temple.set_state("hel", Temple.FAVOR) and not Temple.set_state("hypnotist", Temple.FAVOR), "Karma's altars and the Hypnotist take no prayers")
	print("TEMPLE prayers %s" % Temple.prayers())

	Temple._data()["tier"] = 1
	Temple._fit_prayers()
	print("TEMPLE fit at tier 1: %s" % Temple.prayers())
	_check(Temple.count(Temple.PREFER) == 1 and Temple.count(Temple.FAVOR) == 0 and Temple.count(Temple.DEFY) == 0, "marks not open yet are dropped")
	Temple._data()["prayers"] = {"odin": "p", "thor": "p"}
	Temple._fit_prayers()
	_check(Temple.count(Temple.PREFER) == 1, "one god a mark")






const RUN: = 16


func _sim_case(label: String, t: int, pr: Dictionary, watch: Array) -> void :
	var counts: = {}
	var per_run: = []
	var recent: = []
	var in_run: = 0
	for i in SIM:
		var id: = Temple.draw(t, pr, recent, [])
		recent.append(id)
		counts[id] = int(counts.get(id, 0)) + 1
		if watch.has(id):
			in_run += 1
		if recent.size() >= RUN:
			per_run.append(in_run)
			recent.clear()
			in_run = 0
	var keys: = counts.keys()
	keys.sort_custom( func(a, b): return int(counts[a]) > int(counts[b]))
	var parts: = []
	for k in keys:
		var mark: = "**" if str(pr.get(k, "")) == "p" else ("*" if str(pr.get(k, "")) == "f" else ("-" if str(pr.get(k, "")) == "d" else ""))
		parts.append("%s%s %d (%.1f%%)" % [k, mark, counts[k], 100.0 * counts[k] / SIM])
	var mn: = 99
	var mx: = 0
	var sum: = 0
	var zero: = 0
	for n in per_run:
		mn = mini(mn, int(n))
		mx = maxi(mx, int(n))
		sum += int(n)
		if int(n) == 0:
			zero += 1
	print("TEMPLE sim %s tier=%d: %s" % [label, t, ", ".join(parts)])
	if not watch.is_empty():
		print("TEMPLE sim %s: %s per run of %d altars min %d mean %.2f max %d, runs with none %d/%d" % [label, "+".join(watch), RUN, mn, 
			float(sum) / maxi(1, per_run.size()), mx, zero, per_run.size()])


func _sim() -> void :
	seed(20261130)
	_sim_case("no temple", 0, {}, ["niflheim"])
	_sim_case("tier1 prefer niflheim", 1, {"niflheim": "p"}, ["niflheim"])
	_sim_case("tier2 prefer niflheim + reject valkyrie (constancy)", 2, {"niflheim": "p", "valkyrie": "d"}, ["niflheim"])
	_sim_case("tier6 no prayers", 6, {}, ["niflheim"])
	_sim_case("tier6 prefer niflheim, favour thor, reject valkyrie", 6, 
		{"niflheim": "p", "thor": "f", "valkyrie": "d"}, ["niflheim", "thor"])

	for t in [1, 2]:
		var mn: = 999.0
		var mx: = 0.0
		var sum: = 0.0
		for i in SIM:
			var every: Array = Temple.altar_every(t)
			var v: = randf_range(float(every[0]), float(every[1]))
			mn = minf(mn, v)
			mx = maxf(mx, v)
			sum += v
		print("TEMPLE interval tier=%d: min %.1f mean %.1f max %.1f s (%d picks)" % [t, mn, sum / SIM, mx, SIM])



	for t in [1, 2, 6]:
		var recent: = []
		var worst: = 0
		var run_len: = 0
		for i in SIM:
			var id: = Temple.draw(t, {"niflheim": "p", "odin": "f"}, recent, [])
			recent.append(id)
			run_len = 0 if id == "niflheim" else run_len + 1
			worst = maxi(worst, run_len)
		print("TEMPLE pity tier=%d: longest run with no favoured altar %d (pity at %d: %s)" % [t, worst, GameData.TEMPLE_PITY, Temple.constancy(t)])
		if Temple.constancy(t):
			_check(worst <= GameData.TEMPLE_PITY, "the pity holds")

	var got: = 0
	for i in SIM:
		if Temple.draw(6, {}, [], ["skadi"]) == "skadi":
			got += 1
	_check(got == 0, "a skipped once-god is never drawn")

	var low: = 0
	for i in SIM:
		if Temple.draw(2, {}, [], []) in ["eir", "vidarr", "skadi"]:
			low += 1
	_check(low == 0, "no temple god below tier 3")


	var off: = 0
	for i in SIM:
		if Temple.draw(6, {"eir": Temple.OFF, "skadi": Temple.OFF, "vidarr": Temple.OFF}, [], []) in ["eir", "vidarr", "skadi"]:
			off += 1
	_check(off == 0, "a god left out is never drawn")
	_sim_case("tier3 prefer niflheim, favour thor, eir+skadi out", 3, 
		{"niflheim": "p", "thor": "f", "valkyrie": "d", "eir": Temple.OFF, "skadi": Temple.OFF}, ["niflheim", "thor"])
	_sim_case("tier3 prefer niflheim, favour thor", 3, 
		{"niflheim": "p", "thor": "f", "valkyrie": "d"}, ["niflheim", "thor"])




func _hero_sheet(p: Player) -> Dictionary:
	p.recompute()
	return {"heal": p.vit_heal, "regen": p.regen, "aspd": p.aspd(), "aspd_bonus": p.aspd_bonus, "basic": p.basic_mult, 
		"reflect": float(p.effects.get("reflect", 0.0)), "armor": p.armor, "count": p.extra_count, "skill": p._skill_amp, "move": p.move_speed, "status": float(p.effects.get("status_chance", 0.0)), 
		"status_time": float(p.effects.get("status_time", 0.0)), "burn": float(p.effects.get("burn_power", 0.0)), "poison": float(p.effects.get("poison_dmg", 0.0)), "summon": p.summon_power(), "heal_power": float(p.effects.get("heal_power", 0.0)), 
		"spawn": world.altars.mod("spawn"), "enemy_speed": world.altars.mod("enemy_speed"), "enemy_dmg": world.altars.mod("enemy_dmg")}


func _altars_live() -> void :
	GameData.set_meta("no_spawn", true)
	Temple._data()["tier"] = GameData.TEMPLE_TIERS.size()
	Temple._data()["prayers"] = {"eir": "p", "loki": "d"}
	Temple._data()["prayers_by_class"] = {}
	world.menus.auto_pick = true
	world.menus.close()
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await _wait(1.0)
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	print("TEMPLE run tier=%d prayers=%s every=%s" % [world.altars._tier, world.altars._prayers, Temple.altar_every(world.altars._tier)])
	for id in ["eir", "ullr", "vidarr", "skadi", "niflheim", "freyr"]:
		var before: = _hero_sheet(p)
		world.altars.spawn(id, p.position + Vector3(3.0, 0, 0), world.altars.prayer(id))
		var a: Dictionary = world.altars.waiting.back()
		p.position = a.pos
		await _wait(0.9)
		if id == "eir":
			await _shot("temple_altar_card")
		await _wait(GameData.ALTAR_CHANNEL + 0.4)
		var after: = _hero_sheet(p)
		var diff: = []
		for k in before:
			if absf(float(after[k]) - float(before[k])) > 0.0001:
				diff.append("%s %.3f -> %.3f" % [k, float(before[k]), float(after[k])])
		print("TEMPLE altar %s taken=%s: %s" % [id, world.altars.taken.has(id), ", ".join(diff)])
		_check(world.altars.taken.has(id), "%s taken through its circle" % id)

	var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(1.5, 0, 0), true)
	if e != null:
		e.max_hp = 1000000000.0
		e.hp = 1000000000.0
		await _wait(0.3)
		p.hp = p.max_hp
		var hp0: = e.hp
		p.take_damage(1000.0, world, e)
		await _wait(0.2)
		print("TEMPLE vidarr reflect: hero hit for 1000, the monster lost %.0f (reflect %.2f)" % [hp0 - e.hp, float(p.effects.get("reflect", 0.0))])
		_check(hp0 - e.hp > 0.0, "Víðarr reflects")

	var skadi_again: = 0
	var drawn0: = world.altars._drawn.size()
	for i in 400:
		world.altars.spawn("", p.position + Vector3(20, 0, 20))
		if not world.altars.waiting.is_empty():
			var w: Dictionary = world.altars.waiting.pop_back()
			if str(w.id) == "skadi":
				skadi_again += 1
			if is_instance_valid(w.node):
				(w.node as Node).queue_free()
	_check(skadi_again == 0, "Skaði not drawn again after taken (%d)" % skadi_again)
	var drawn: Array = world.altars._drawn.slice(drawn0)
	print("TEMPLE drawn in the run after Skaði (%d): eir (favoured) %d, loki (defied) %d, odin %d, skadi %d" % [drawn.size(), 
		drawn.count("eir"), drawn.count("loki"), drawn.count("odin"), drawn.count("skadi")])
	world.hud.refresh_altars()
	await _wait(0.5)
	await _shot("temple_run_hud")
	world.running = false
	world.menus.close()
	await _wait(0.5)




func _open_window() -> Control:
	world.menus.close()
	load("res://scripts/ui/temple_window.gd").open(world.menus)
	await _wait(0.8)
	for c in world.menus._root.get_children():
		if c.get_script() != null and str(c.get_script().resource_path).ends_with("temple_window.gd"):
			return c
	return null


func _ui_shots() -> void :
	GameData.set_meta("no_spawn", true)
	world.running = false
	world.enter_town("swordsman")
	world.menus.close()
	await _wait(3.0)
	var tag: = "phone" if Menus.touch_ui() else "pc"
	print("TEMPLE view %s %s" % [tag, get_viewport().get_visible_rect().size])

	Save.data.erase(Temple.KEY)
	Save.data["zeny"] = 3200000
	Save.materials()["elunium"] = 90
	Save.materials()["oridecon"] = 210
	var w: = await _open_window()
	_check(w != null, "the window opens")
	await _shot("temple_%s_t0" % tag)

	_rich()
	Temple._data()["tier"] = 3
	Temple._data()["paid"] = {"zeny": 700000000, "star_crumb": 2500, "legend_coin": 120, "hd_elunium": 2}
	Temple._data()["prayers"] = {"niflheim": "p", "eir": "f", "valkyrie": "d", "skadi": Temple.OFF}
	w = await _open_window()
	await _shot("temple_%s_t3" % tag)
	_check(Temple.state("skadi", "swordsman") == Temple.OFF, "Skaði out of the draw kept")
	_check( not Temple.set_state("thor", Temple.OFF, "swordsman"), "a god of always can't be left out")
	for s in w._statues:
		if s.god == "skadi":
			w.pray(s)
	await _wait(0.4)
	await _shot("temple_%s_offchooser" % tag)
	w._close_chooser()
	await _wait(0.2)

	for s in w._statues:
		if s.god == "eir":
			s.grab_focus()
	await _wait(0.4)
	await _shot("temple_%s_focus" % tag)


	var thor_s = null
	for s in w._statues:
		if s.god == "thor":
			thor_s = s
	w.pray(thor_s)
	await _wait(0.4)
	await _shot("temple_%s_chooser" % tag)
	var focused = w.get_viewport().gui_get_focus_owner()
	print("TEMPLE chooser open=%s focus=%s" % [w._chooser != null, focused.text if focused is Button else str(focused)])
	w._set_prayer(thor_s, Temple.PREFER)
	_check(Temple.god_of(Temple.PREFER, "swordsman") == "thor" and Temple.state("niflheim", "swordsman") == "", "the chooser moves Preferido to Thor")
	w.pray(thor_s)
	await _wait(0.2)
	var esc: = InputEventAction.new()
	esc.action = "ui_cancel"
	esc.pressed = true
	Input.parse_input_event(esc)
	await _wait(0.3)
	_check(w._chooser == null and is_instance_valid(w), "B / Esc closes only the chooser")
	await _shot("temple_%s_prefer_thor" % tag)


	var cost4: Dictionary = GameData.TEMPLE_TIERS[3].cost
	var paid4: = cost4.duplicate()
	paid4["hd_oridecon"] = 0
	Temple._data()["paid"] = paid4
	Save.materials()["hd_oridecon"] = maxi(Save.material("hd_oridecon"), int(cost4.hd_oridecon))
	w._give("hd_oridecon", int(cost4.hd_oridecon))
	await _wait(0.9)
	await _shot("temple_%s_tierup" % tag)
	await _wait(3.5)
	await _shot("temple_%s_t4" % tag)
	_check(Temple.tier() == 4, "the window's donation finished tier 4")

	Temple._data()["tier"] = GameData.TEMPLE_TIERS.size()
	Temple._data()["prayers"] = {"niflheim": "p", "thor": "f", "valkyrie": "d"}
	Temple._data()["prayers_by_class"] = {}
	w = await _open_window()
	await _shot("temple_%s_full" % tag)
	world.menus.close()








const COOP_PORT: = 24711


func _coop(mode: String) -> void :
	if mode == "coophost":
		GameData.set_meta("tour_god", true)
		GameData.set_meta("no_spawn", true)
		world.menus.auto_pick = true
		Temple._data()["tier"] = GameData.TEMPLE_TIERS.size()
		Temple._data()["prayers"] = {"eir": "p", "vidarr": "f", "loki": "d"}
		Temple._data()["prayers_by_class"] = {}
		if not await world._net_test_host(["--net-port=%d" % COOP_PORT]):
			print("TEMPLE coop host failed")
			return
		for i in 120:
			if world.net.ready_peers().size() >= 1:
				break
			await _wait(0.5)
		print("TEMPLE coop host peers=%d" % world.net.ready_peers().size())
		world.start_run("swordsman")
		await _wait(5.0)
		var p: Player = world.player
		var at: = [Vector3(4, 0, 0), Vector3(-4, 0, 3), Vector3(0, 0, -5), Vector3(6, 0, 6)]
		var ids: = ["eir", "vidarr", "ullr", "skadi"]
		for i in ids.size():
			world.altars.spawn(ids[i], world.map.reachable_point(p.position + at[i], p.position), world.altars.prayer(ids[i]))
		for i in 3:
			world.altars.spawn("", world.map.reachable_point(p.position + Vector3(-6, 0, -6 + 6 * i), p.position))
		print("TEMPLE coop host waiting=%s" % str(world.altars.waiting.map( func(a): return "%s:%s" % [a.id, a.pray])))
		await _wait(6.0)

		for a in world.altars.waiting:
			if a.id == "vidarr":
				p.position = a.pos
		await _wait(GameData.ALTAR_CHANNEL + 1.0)
		print("TEMPLE coop host taken=%s mods=%s" % [world.altars.taken, world.altars.mods])
		await _wait(8.0)
		return

	for i in 120:
		if world.running and world.player != null:
			break
		await _wait(0.5)
	var seen: = {}
	for i in 30:
		await _wait(0.7)
		for a in world.altars.waiting:
			var key: = "%s:%s" % [a.id, a.get("pray", "")]
			if not seen.has(key):
				seen[key] = true
				var lines: = []
				for l in (a.card as Node).get_children():
					lines.append((l as Label3D).text)
				print("TEMPLE coop guest altar %s card=%s" % [key, " / ".join(lines)])
		if i == 6 and not world.altars.waiting.is_empty():
			await _shot("temple_coop_guest")
	print("TEMPLE coop guest taken=%s mods=%s prayers=%s" % [world.altars.taken, world.altars.mods, world.altars._prayers])
	_check(world.altars.taken.has("vidarr"), "the guest sees Víðarr taken")
	_check(seen.has("eir:f") and seen.has("vidarr:f"), "the guest got the leader's prayers on the altars")







func _run_share(god: String, n: int) -> float:
	var p: Player = world.player
	var count: = 0
	var total: = 0
	var by: = {}
	for i in n:
		if i % RUN == 0:
			world.altars._drawn.clear()
		var from: int = world.altars._drawn.size()
		world.altars.spawn("", p.position + Vector3(20, 0, 20))
		if not world.altars.waiting.is_empty():
			var w: Dictionary = world.altars.waiting.pop_back()
			if is_instance_valid(w.node):
				(w.node as Node).queue_free()
		for g in world.altars._drawn.slice(from):
			by[g] = int(by.get(g, 0)) + 1
			total += 1
			if str(g) == god:
				count += 1
	print("TEMPLE class draw %s prayers=%s: %s" % [world.player.class_id, world.altars._prayers, by])
	return float(count) / maxf(1.0, float(total))


func _per_class() -> void :
	GameData.set_meta("no_spawn", true)
	world.running = false
	world.menus.close()

	Save.data.erase(Temple.KEY)
	Temple._data()["tier"] = GameData.TEMPLE_TIERS.size()
	Temple._data()["prayers"] = {"loki": "p", "freyja": "f"}
	_check(Temple.prayers("swordsman") == {"loki": "p", "freyja": "f"} and not Temple.has_own("swordsman"), "a class that never chose prays as the account")
	_check(Temple.set_state("niflheim", Temple.PREFER, "swordsman") and Temple.set_state("valkyrie", Temple.DEFY, "swordsman"), "the swordsman's marks")
	_check(Temple.set_state("niflheim", Temple.DEFY, "mage") and Temple.set_state("odin", Temple.PREFER, "mage"), "the mage's marks")
	print("TEMPLE class swordsman=%s mage=%s archer=%s account=%s" % [Temple.prayers("swordsman"), Temple.prayers("mage"), Temple.prayers("archer"), Temple.prayers()])
	_check(Temple.prayers("swordsman") == {"niflheim": "p", "freyja": "f", "valkyrie": "d"}, "the first change starts from the account's (Freyja kept, Loki moved off)")
	_check(Temple.god_of(Temple.PREFER, "mage") == "odin" and Temple.state("niflheim", "mage") == Temple.DEFY, "the mage prays apart")
	_check(Temple.prayers() == {"loki": "p", "freyja": "f"} and Temple.prayers("archer") == Temple.prayers() and not Temple.has_own("archer"), 
		"the account's stay as they were, every other class's")
	_check( not Temple.set_state("hel", Temple.FAVOR, "mage") and not Temple.set_state("hypnotist", Temple.FAVOR, "mage"), "Karma's altars and the Hypnotist take no class prayers")

	Temple._data()["tier"] = 1
	Temple._fit_prayers()
	_check(Temple.count(Temple.DEFY, "swordsman") == 0 and Temple.count(Temple.PREFER, "swordsman") == 1, "a class's marks not open are dropped")
	Temple._data()["tier"] = GameData.TEMPLE_TIERS.size()
	Temple._data()["prayers"] = {"loki": "p", "freyja": "f"}
	Temple.set_prayers("swordsman", {"niflheim": "p", "freyja": "f", "valkyrie": "d"})
	Temple.set_prayers("mage", {"odin": "p", "freyja": "f", "niflheim": "d"})



	seed(20261205)
	var shares: = {}
	var none: = {}
	world.menus.auto_pick = true
	for cid in ["swordsman", "mage"]:
		world.start_run(cid)
		world.menus.close()
		get_tree().paused = false
		await _wait(1.0)
		world.menus.close()
		get_tree().paused = false
		_check(world.altars._prayers == Temple.prayers(cid), "the %s's run draws with its own prayers (%s)" % [cid, world.altars._prayers])
		shares[cid] = _run_share("niflheim", 1600)
		var mine: Dictionary = world.altars._prayers
		world.altars._prayers = {}
		none[cid] = _run_share("niflheim", 1600)
		world.altars._prayers = mine
		world.running = false
		world.abandon_run()
		await _wait(0.8)
	print("TEMPLE class runs, Niflheim's share: swordsman (Preferido) %.1f%% vs %.1f%% with no prayers, mage (Rechazado) %.1f%% vs %.1f%%" % [
		float(shares.swordsman) * 100.0, float(none.swordsman) * 100.0, float(shares.mage) * 100.0, float(none.mage) * 100.0])
	_check(float(shares.swordsman) > float(none.swordsman) * 1.5, "the Preferido comes more in the swordsman's run")
	_check(float(shares.mage) < float(none.mage) * 0.5, "the Rechazado comes less in the mage's run")

	var kind: = "kit:swordsman"
	var kit: Dictionary = world.menus._kit_now("swordsman")
	_check(kit.get("prayers") == Temple.prayers("swordsman"), "the build keeps the class's prayers")
	Save.save_set(kind, "Plegarias", kit)
	Temple.set_state("thor", Temple.PREFER, "swordsman")
	Temple.set_state("freyja", "", "swordsman")
	var saved: Dictionary = {}
	for st in Save.sets(kind):
		if str(st.name) == "Plegarias":
			saved = st.value
	world.menus._kit_apply("swordsman", saved)
	print("TEMPLE class build applied: %s" % Temple.prayers("swordsman"))
	_check(Temple.prayers("swordsman") == {"niflheim": "p", "freyja": "f", "valkyrie": "d"}, "applying the build puts its prayers back")
	_check(Temple.prayers("mage").get("odin") == Temple.PREFER, "another class's prayers untouched by the build")
	var old: = kit.duplicate()
	old.erase("prayers")
	Temple.set_state("thor", Temple.PREFER, "swordsman")
	world.menus._kit_apply("swordsman", old)
	_check(Temple.god_of(Temple.PREFER, "swordsman") == "thor", "a build saved before the prayers keeps the class's now")
	for i in Save.sets(kind).size():
		if str(Save.sets(kind)[i].name) == "Plegarias":
			Save.delete_set(kind, i)
			break
	Temple.set_prayers("swordsman", {"niflheim": "p", "freyja": "f", "valkyrie": "d"})

	world.enter_town("swordsman")
	world.menus.close()
	await _wait(2.5)
	for cid in ["swordsman", "archer", "super_novice"]:
		world.menus.show_build_manager(cid)
		await _wait(0.8)
		var bms: Array = world.menus.find_children("*", "VBoxContainer", true, false).filter( func(n): return n.get_script() == Menus.BuildManager)
		_check( not bms.is_empty(), "the Build Manager opens (%s)" % cid)
		if bms.is_empty():
			continue
		var bm = bms[0]
		await _shot("temple_bm_%s" % cid)
		bm._pick("prayers")
		await _wait(0.6)
		await _shot("temple_bm_%s_prayers" % cid)
		if cid == "archer":


			var eir_icon: Texture2D = world.menus._item_icon(str(GameData.ALTARS.eir.icon))
			var btn: Button = null
			for b in bm.find_children("*", "Button", true, false):
				if (b as Button).icon == eir_icon and btn == null:
					btn = b
			if btn != null:
				btn.pressed.emit()
				await _wait(0.5)
			_check(Temple.god_of(Temple.PREFER, "archer") == "eir" and Temple.has_own("archer") and Temple.prayers() == {"loki": "p", "freyja": "f"}, 
				"the Build Manager's click changes only the archer's (%s)" % Temple.prayers("archer"))
			await _shot("temple_bm_archer_eir")
		world.menus.close()
		await _wait(0.3)
	var w: = await _open_window()
	_check(w != null and str(w.cls) == "swordsman", "Aruna's window edits the class in town")
	if w != null:
		await _shot("temple_class_window")
		for s in w._statues:
			if s.god == "odin":
				w._set_prayer(s, Temple.FAVOR)
		_check(Temple.state("odin", "swordsman") == Temple.FAVOR and Temple.state("odin", "mage") == Temple.PREFER, "the window's change is the swordsman's only")
	world.menus.close()
