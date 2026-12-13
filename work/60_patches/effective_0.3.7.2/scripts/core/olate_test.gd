extends Node












func run(_world: Node, args: Array) -> void :
	await get_tree().process_frame
	var at: = args.find("--olate-test")
	var path: = str(args[at + 1])
	var late: = 0.375
	if args.has("late"):
		late = float(args[args.find("late") + 1])



	var steps_x: = 0.0
	if args.has("steps"):
		steps_x = float(args[args.find("steps") + 1])
	var by_boss: = args.has("boss")
	var rows: Array = JSON.parse_string(FileAccess.get_file_as_string(path))
	var groups: = {"proc": [], "skill": []}
	var by_job: = {}
	var top_lv: = {}
	for r in rows:
		var sk: Dictionary = r.sk if r.sk is Dictionary else {}
		var kills: Dictionary = r.kills if r.kills is Dictionary else {}
		if by_boss:
			kills = r.boss if r.get("boss") is Dictionary else {}
		var total: = 0.0
		var proc: = 0.0
		for t in kills:
			total += float(kills[t])
			if str(t).begins_with("proc:"):
				proc += float(kills[t])
		if total <= 0.0:
			continue
		var gain: = 0.0
		for t in kills:
			var share: = float(kills[t]) / total
			var id: = GameData.skill_of_tag(str(t))
			var lv: = 0
			if id != "":
				if sk.has(id + "_x"):
					id += "_x"
				if sk.has(id):
					lv = int(sk[id])
			var ratio: = 1.0
			if lv > 0 and GameData.SKILLS.has(id) and GameData.SKILLS[id].has("damage"):
				var top: = GameData.skill_cap(id)
				if lv > top:
					var s: Dictionary = GameData.SKILLS[id]
					GameData.ol_dmg_late = 0.25
					var a: = GameData.over_mult(s, "damage", lv - top)
					GameData.ol_dmg_late = late
					var b: = GameData.over_mult(s, "damage", lv - top)
					if steps_x > 0.0:
						GameData.ol_dmg_late = 0.25
						var st: = float(s.get("over_dmg_step", s.get("over_step", GameData.OVERLEVEL_STEP)))
						b = 1.0 + st * GameData.ol_dmg_k * GameData.overlevel_steps(lv - top) * steps_x
					GameData.ol_dmg_late = 0.25
					ratio = b / a
			gain += share * ratio
		var kind: = "proc" if proc / total >= 0.5 else "skill"

		var best: = ""
		for t in kills:
			if not str(t).begins_with("proc:") and (best == "" or float(kills[t]) > float(kills[best])):
				best = str(t)
		var bid: = GameData.skill_of_tag(best)
		if bid != "" and sk.has(bid + "_x"):
			bid += "_x"
		if bid != "" and sk.has(bid) and GameData.SKILLS.has(bid) and GameData.SKILLS[bid].has("damage"):
			(top_lv.get_or_add(kind, []) as Array).append(int(sk[bid]))
		(groups[kind] as Array).append(gain)
		var jk: = "%s %s" % [str(r.job), kind]
		(by_job.get_or_add(jk, []) as Array).append(gain)
	for kind in groups:
		var g: Array = groups[kind]
		g.sort()
		var mean: = 0.0
		for v in g:
			mean += float(v)
		print("OLATE %s late=%.3f runs=%d median=x%.3f mean=x%.3f p90=x%.3f" % [kind, late, g.size(), float(g[g.size() / 2]) if not g.is_empty() else 1.0, 
			mean / maxf(1.0, g.size()), float(g[int(g.size() * 0.9)]) if not g.is_empty() else 1.0])
	for kind in top_lv:
		var g: Array = top_lv[kind]
		g.sort()
		print("OLATE toplevel %s runs=%d p10=%d p25=%d median=%d p75=%d p90=%d" % [kind, g.size(), g[int(g.size() * 0.1)], g[g.size() / 4], g[g.size() / 2], g[g.size() * 3 / 4], g[int(g.size() * 0.9)]])
	var keys: = by_job.keys()
	keys.sort()
	for k in keys:
		var g: Array = by_job[k]
		if g.size() < 15:
			continue
		g.sort()
		print("OLATE job %s runs=%d median=x%.3f" % [k, g.size(), float(g[g.size() / 2])])
	get_tree().quit()
