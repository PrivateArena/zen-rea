extends Node







var world: World


func run(p_world: World, args: Array) -> void :
	world = p_world
	await _wait(1.0)
	GameData.set_meta("no_spawn", true)
	world.menus.auto_pick = true
	var owner_of: = _owners()
	var by_class: = {}
	for id in GameData.SKILLS:
		var s: Dictionary = GameData.SKILLS[id]
		if not s.has("damage") or not s.has("type"):
			continue
		var base: = str(id).trim_suffix("_x")
		var cls: = str(owner_of.get(base, owner_of.get(id, "swordsman")))
		if not by_class.has(cls):
			by_class[cls] = []
		by_class[cls].append(id)
	var at: = args.find("--elaudit-test")
	var only: = str(args[at + 1]) if at + 1 < args.size() else ""
	if GameData.CLASSES.has(only):
		by_class = {only: by_class.get(only, [])}
	var bad: = 0
	var nocast: = []
	for cls in by_class:
		world.start_run(cls)
		world.menus.close()
		get_tree().paused = false
		await _wait(0.5)
		var p: Player = world.player
		p.max_hp = 1000000000.0
		p.hp = p.max_hp
		p.level = 120
		for id in by_class[cls]:
			_arm(p)
			var mobs: = _ring(p, 8)
			await _wait(0.1)
			p.skills.clear()
			p.skills[id] = {"level": 5, "cd": 999.0}
			p.recompute()
			_arm(p)
			var shown: = Skills.shown_element(p, GameData.SKILLS[id])
			world.el_log = []
			var ok: = false
			for k in 3:
				if Skills.cast(world, p, id, 5):
					ok = true
				await _wait(0.35)
				if get_tree().paused:
					world.menus.close()
					get_tree().paused = false
			await _wait(0.9)
			var counts: = {}
			for h in world.el_log:
				var sk: = GameData.skill_of_tag(str(h[0]))
				if sk != id and sk.trim_suffix("_x") != str(id).trim_suffix("_x"):
					continue
				counts[str(h[1])] = int(counts.get(str(h[1]), 0)) + 1
			world.el_log = null
			for e in mobs:
				if is_instance_valid(e):
					world.banish_enemy(e)
			if counts.is_empty():
				nocast.append("%s(%s%s)" % [id, cls, "" if ok else ",no cast"])
				continue
			var main: = ""
			for el in counts:
				if main == "" or int(counts[el]) > int(counts[main]):
					main = el
			var own: bool = GameData.SKILLS[id].has("element") or GameData.SKILLS[id].has("elements")
			var mism: bool = not counts.has(shown) or (main != shown and not own)
			if mism:
				bad += 1
			print("ELAUDIT %s %s %s shown=%s hits=%s" % ["MISMATCH" if mism else "ok", cls, id, shown, str(counts)])
		world.abandon_run()
		get_tree().paused = false
		await _wait(0.3)
	print("ELAUDIT mismatches=%d no_hits=%d: %s" % [bad, nocast.size(), ", ".join(nocast)])
	get_tree().quit()



func _arm(p: Player) -> void :
	var w = p.equipment.slots.get("weapon")
	if w is Dictionary:
		w["endow"] = "wind"
	p.mild_element = "wind"
	p.powers["mild_wind"] = 999.0




func _owners() -> Dictionary:
	var out: = {}
	for cls in GameData.CLASSES:
		_walk(GameData.CLASSES[cls], str(cls), out)
	return out


func _walk(d, cls: String, out: Dictionary) -> void :
	if d is Dictionary:
		for k in ["skills", "skills_f", "passives"]:
			if d.has(k) and d[k] is Array:
				for id in d[k]:
					if not out.has(str(id)):
						out[str(id)] = cls
		for k in d:
			if d[k] is Dictionary or d[k] is Array:
				_walk(d[k], cls, out)
	elif d is Array:
		for x in d:
			if x is Dictionary:
				_walk(x, cls, out)


func _ring(p: Player, n: int) -> Array:
	var out: = []
	for i in n:
		var a: = TAU * i / n
		var r: = 2.2 if i % 2 == 0 else 4.5
		var e: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * r, true, false)
		if e == null:
			continue
		e.max_hp = 1e+15
		e.hp = e.max_hp
		e.speed = 0.0
		e.damage = 0.0
		out.append(e)
	return out


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
