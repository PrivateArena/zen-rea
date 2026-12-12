extends Node










var world: World
var _fails: = 0


func run(p_world: World, _args: Array) -> void :
	world = p_world
	await _wait(1.5)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	GameData.set_meta("silent", true)
	GameData.set_meta("mvp_at", 1000000000.0)
	GameData.set_meta("morroc_at", 1000000000.0)
	for st in GameData.STAGES:
		Save.data.stages[st] = true
	Save.data["danger_best"] = {"niflheim": GameData.DANGER_HORDE_OPEN}
	Save.data["plagiarism"] = ["mammonite", "signum_crucis", "quagmire", "edp"]
	Save.data["plagiarism_pick"] = "mammonite"
	Save.data["plagiarism_support"] = "signum_crucis"
	world.menus.auto_pick = true
	world.set_stage("prontera")
	world.start_run("archer")
	world.menus.close()
	get_tree().paused = false
	await _wait(0.3)
	var p: Player = world.player
	p.add_skill("mammonite")
	p.add_skill("signum_crucis")
	var snap: = RunSave.hero_snapshot(world)
	print("PLAGHORDE saved skills=%s" % [snap.get("skills", [])])
	Save.data.tower.builds = [snap]

	Save.data["plagiarism_pick"] = "quagmire"
	Save.data["plagiarism_support"] = "edp"
	world.start_horde_build(0, "niflheim", {"crowd": 1, "might": 1, "chaos": 1}, 1)
	await _wait(1.0)
	world.menus.close()
	get_tree().paused = false
	p = world.player
	var copied: = p._copied()
	var offered: = {}
	for old in world.altars.forgettable(p):
		for id in world.altars.hypno_offer(str(old), p):
			offered[str(id)] = true
	print("PLAGHORDE horde=%s skills=%s any=%s copied=%s pool_q=%s pool_edp=%s" % [world.horde, p.skills.keys(), 
		p.profile.get("plagiarism_any", []), copied, p.skill_pool().has("quagmire"), p.skill_pool().has("edp")])
	_check("Hypnotist offers no Quagmire", not offered.has("quagmire"))
	_check("Hypnotist offers no Enchant Deadly Poison", not offered.has("edp"))
	_check("level-ups draw no Album copy", not copied.has("quagmire") and not copied.has("edp"))

	Save.data["plagiarism_pick"] = "mammonite"
	Save.data["plagiarism_support"] = "signum_crucis"
	_check("run saved", RunSave.save(world))
	Save.data["plagiarism_pick"] = "quagmire"
	Save.data["plagiarism_support"] = "edp"
	_check("run resumed", RunSave.resume(world))
	await _wait(1.0)
	world.menus.close()
	get_tree().paused = false
	p = world.player
	copied = p._copied()
	offered = {}
	for old in world.altars.forgettable(p):
		for id in world.altars.hypno_offer(str(old), p):
			offered[str(id)] = true
	print("PLAGHORDE resumed horde=%s skills=%s any=%s copied=%s" % [world.horde, p.skills.keys(), p.profile.get("plagiarism_any", []), copied])
	_check("resumed: Hypnotist offers no Quagmire", not offered.has("quagmire"))
	_check("resumed: Hypnotist offers no Enchant Deadly Poison", not offered.has("edp"))
	_check("resumed: level-ups draw no Album copy", not copied.has("quagmire") and not copied.has("edp"))
	print("PLAGHORDE done fails=%d" % _fails)
	get_tree().quit()


func _check(what: String, ok: bool) -> void :
	if not ok:
		_fails += 1
	print("PLAGHORDE %s %s" % ["ok  " if ok else "FAIL", what])


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout
