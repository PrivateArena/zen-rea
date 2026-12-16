extends Node









var world: World


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout


func run(w: World, args: Array) -> void :
	world = w
	var secs: = 20.0
	var party: = 0.0
	var specs: = ["doram:0", "taekwon:0", "taekwon:1"]
	for i in args.size():
		match str(args[i]):
			"secs":
				secs = float(args[i + 1])
			"party":
				party = float(args[i + 1])
			"classes":
				specs = Array(str(args[i + 1]).split(",", false))
	await _wait(1.5)
	GameData.set_meta("sim_undying", true)
	world.coop_classes.clear()
	for s in specs:
		world.coop_classes.append(str(s).split(":")[0])
	world.set_stage("prontera")
	world.start_run("acolyte")
	for i in 80:
		world.menus.close()
		get_tree().paused = false
		await _wait(0.25)
		if world.running and world.heroes.size() > 1:
			break
	print("PARTYFX running=%s heroes=%d" % [world.running, world.heroes.size()])
	world.fx_alpha_run = 1.0
	world.fx_alpha_boss = 1.0
	world.fx_alpha_party = party
	var p: Player = world.player
	var home: = p.position
	var guests: Array = world.heroes.slice(1)
	for i in guests.size():
		var h: Player = guests[i]
		h.level = 120
		h.job_change(int(str(specs[i]).split(":")[1]))
		var ids: Array = []
		var cdef: Dictionary = GameData.CLASSES[h.class_id]
		ids.append_array(cdef.get("skills", []))
		var jp: Array = GameData.job_paths(h.class_id)
		var path: Dictionary = jp[mini(int(str(specs[i]).split(":")[1]), jp.size() - 1)] if not jp.is_empty() else {}
		ids.append_array(path.get("skills", []))
		for id in ids:
			if GameData.SKILLS.has(id):
				h.skills[id] = {"level": 10, "cd": 0.0}
		h.pending_levels = 0
		h.max_hp = 1000000000.0
		h.hp = h.max_hp
		h.recompute()
		print("PARTYFX guest %d %s job=%s skills=%s" % [i + 1, h.class_id, h.job_name(), str(h.skills.keys())])
	world.menus.close()
	get_tree().paused = false
	var counts: = {}
	var seen_ids: = {}
	var samples: = {}
	var robo: = {}
	var t: = 0.0
	var spawn_t: = 0.0
	while t < secs:

		p.position = home + Vector3(120, 0, 0)
		p.hp = p.max_hp
		var mid: = Vector3.ZERO
		for h in guests:
			mid += (h as Player).position
			(h as Player).hp = (h as Player).max_hp
		mid /= maxf(1.0, guests.size())
		spawn_t -= 0.25
		if spawn_t <= 0.0:
			spawn_t = 3.0
			for k in 10:
				var a: = TAU * k / 10.0
				var e: = world.spawn_enemy("poring", mid + Vector3(cos(a), 0, sin(a)) * 3.5, true, false)
				if e != null:
					e.max_hp = 1000000000000.0
					e.hp = e.max_hp
					e.damage = 0.0
		for h in guests:
			(h as Player).pending_levels = 0
		world.menus.close()
		get_tree().paused = false
		await _wait(0.25)
		if is_equal_approx(fmod(t, 5.0), 0.0):
			print("PARTYFX t=%.1f running=%s paused=%s enemies=%d mid=%s hero0=%s menu=%s" % [t, world.running, get_tree().paused, world.enemies.size(), mid, p.position, world.menus._mode])
		t += 0.25
		var roots: Array = [world.fx_root]
		roots.append_array(guests)
		for root in roots:
			for n in (root as Node).find_children("*", "", true, false):
				if not (n is Node3D) or not (n as Node3D).is_visible_in_tree():
					continue
				if _under(n, root):
					continue
				var nd: = n as Node3D
				if root == world.fx_root and _flat(nd.global_position, mid) > 18.0:
					continue
				if not _seen(n):
					continue
				var iid: = n.get_instance_id()
				if seen_ids.has(iid):
					continue
				seen_ids[iid] = true
				var k: = _key(n) + (" [on hero]" if root != world.fx_root else "")
				counts[k] = int(counts.get(k, 0)) + 1
				if not n.has_meta("digits") and not samples.has(k):
					var info: = "pos=%s" % [nd.global_position - mid]
					if n is SpriteBase3D:
						info += " mod=%s px=%.4f prio=%d bb=%d" % [(n as SpriteBase3D).modulate, (n as SpriteBase3D).pixel_size, (n as SpriteBase3D).render_priority, (n as SpriteBase3D).billboard]
					if n is Sprite3D and (n as Sprite3D).texture != null:
						var img: = (n as Sprite3D).texture.get_image()
						if img != null:
							info += " c=%s" % [img.get_pixel(img.get_width() / 2, img.get_height() / 2)]
					info += " children=%d t=%.1f" % [n.get_child_count(), t]
					samples[k] = info

		for n in world.run_root.get_children():
			if n is RoVisual and not seen_ids.has(n.get_instance_id()) and _flat((n as Node3D).global_position, mid) < 18.0 and (n as Node3D).visible:
				seen_ids[n.get_instance_id()] = true
				robo["RoVisual"] = int(robo.get("RoVisual", 0)) + 1
	var keys: = counts.keys()
	keys.sort_custom( func(a, b): return int(counts[a]) > int(counts[b]))
	print("PARTYFX party=%.2f distinct visible effects=%d kinds=%d" % [party, keys.reduce( func(s, k): return s + int(counts[k]), 0), keys.size()])
	for k in keys.slice(0, 40):
		if not str(k).contains("digits"):
			print("PARTYFX  %6d  %s  || %s" % [int(counts[k]), k, samples.get(k, "")])
	for k in robo:
		print("PARTYFX  visual %6d  %s" % [int(robo[k]), k])
	for i in guests.size():
		var rows: Dictionary = world.meter_hero[i + 1] if i + 1 < world.meter_hero.size() else {}
		var top: = rows.keys()
		top.sort_custom( func(a, b): return float(rows[a].dmg) > float(rows[b].dmg))
		print("PARTYFX meter guest %d: %s" % [i + 1, str(top.slice(0, 12))])
	get_tree().quit()



static func _under(n: Node, root: Node) -> bool:
	var q: = n
	while q != null and q != root:
		if q is Enemy or q is RoVisual or q is Label3D:
			return true
		q = q.get_parent()
	return false





func join(w: World, args: Array) -> void :
	world = w
	var secs: = 25.0
	var at: = args.find("secs")
	if at >= 0:
		secs = float(args[at + 1])
	for i in 240:
		await _wait(0.25)
		if world.running and world.heroes.size() > 1:
			break
	print("PARTYFX join running=%s heroes=%d my_slot=%d" % [world.running, world.heroes.size(), world.net.my_slot])
	var counts: = {}
	var samples: = {}
	var seen_ids: = {}
	var t: = 0.0
	while t < secs and world.running:
		world.fx_alpha_run = 0.0
		world.fx_alpha_boss = 0.0
		world.fx_alpha_party = 0.0
		await _wait(0.25)
		t += 0.25
		var host_h: Player = null
		for h in world.heroes:
			if h != world.player and is_instance_valid(h):
				host_h = h
				break
		if host_h == null:
			continue
		var mid: = host_h.position
		var roots: Array = [world.fx_root]
		roots.append_array(world.heroes)
		for root in roots:
			if not is_instance_valid(root):
				continue
			for n in (root as Node).find_children("*", "", true, false):
				if not (n is Node3D) or not (n as Node3D).is_visible_in_tree() or n.has_meta("digits"):
					continue
				if _under(n, root):
					continue
				if root == world.fx_root and _flat((n as Node3D).global_position, mid) > 18.0:
					continue
				if not _seen(n):
					continue
				var iid: = n.get_instance_id()
				if seen_ids.has(iid):
					continue
				seen_ids[iid] = true
				var k: = _key(n) + (" [on hero %d]" % (root as Player).slot if root is Player else "")
				counts[k] = int(counts.get(k, 0)) + 1
				if not samples.has(k):
					var info: = "pos=%s t=%.1f" % [(n as Node3D).global_position - mid, t]
					if n is SpriteBase3D:
						info += " mod=%s px=%.4f prio=%d" % [(n as SpriteBase3D).modulate, (n as SpriteBase3D).pixel_size, (n as SpriteBase3D).render_priority]
					if n is Sprite3D and (n as Sprite3D).texture != null:
						var tx: = (n as Sprite3D).texture
						info += " texclass=%s atlas=%s" % [tx.get_class(), (tx as AtlasTexture).atlas.resource_path if tx is AtlasTexture and (tx as AtlasTexture).atlas != null else ""]
						info += " mat=%s" % [(n as Sprite3D).material_override]
					samples[k] = info
	var keys: = counts.keys()
	keys.sort_custom( func(a, b): return int(counts[a]) > int(counts[b]))
	print("PARTYFX join distinct visible=%d kinds=%d" % [keys.reduce( func(s2, k): return s2 + int(counts[k]), 0), keys.size()])
	for k in keys.slice(0, 40):
		print("PARTYFX join %6d  %s  || %s" % [int(counts[k]), k, samples.get(k, "")])
	get_tree().quit()


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()



func _seen(n: Node) -> bool:
	if n is SpriteBase3D:
		var s: = n as SpriteBase3D
		if s.modulate.a <= 0.02:
			return false
		if s is Sprite3D and (s as Sprite3D).texture == null and not s.has_meta("digits"):
			return false
		if s.material_override is StandardMaterial3D and (s.material_override as StandardMaterial3D).albedo_color.a <= 0.02:
			return false
		return true
	if n is MeshInstance3D:
		var m: = n as MeshInstance3D
		if m.mesh == null:
			return false
		var mat = m.material_override
		if mat is StandardMaterial3D:
			return (mat as StandardMaterial3D).albedo_color.a > 0.02
		if mat is ShaderMaterial:
			return true
		return mat != null
	if n is MultiMeshInstance3D:
		return false
	if n is GPUParticles3D or n is CPUParticles3D:
		return (n as GeometryInstance3D).visible
	if n is Label3D:
		return false
	return false


func _key(n: Node) -> String:
	var tex: = ""
	if n is Sprite3D and (n as Sprite3D).texture != null:
		tex = (n as Sprite3D).texture.resource_path.get_file()
	elif n is MeshInstance3D and (n as MeshInstance3D).material_override is StandardMaterial3D:
		var at: = ((n as MeshInstance3D).material_override as StandardMaterial3D).albedo_texture
		tex = at.resource_path.get_file() if at != null else "-"
	var par: = n.get_parent()
	if n is Sprite3D and (n as Sprite3D).texture != null:
		tex += "%dx%d" % [(n as Sprite3D).texture.get_width(), (n as Sprite3D).texture.get_height()]
	var nm: = String(n.name)
	if nm.begins_with("@"):
		nm = nm.get_slice("@", 1)
	var pn: = String(par.name) if par != null else ""
	if pn.begins_with("@"):
		pn = pn.get_slice("@", 1)
	var extra: = ""
	if n.get_meta_list().size() > 0:
		extra += " meta=" + str(n.get_meta_list())
	if n.get_script() != null:
		extra += " script=" + (n.get_script() as Script).resource_path.get_file()
	if par != null and par.get_script() != null:
		extra += " pscript=" + (par.get_script() as Script).resource_path.get_file()
	if par != null and par.get_parent() != null and par.get_parent().get_script() != null:
		extra += " gpscript=" + (par.get_parent().get_script() as Script).resource_path.get_file()
	return extra + " %s name=%s tex=%s parent=%s/%s gp=%s" % [n.get_class(), nm.left(18), tex, par.get_class() if par != null else "", pn.left(14), par.get_parent().get_class() if par != null and par.get_parent() != null else ""]
