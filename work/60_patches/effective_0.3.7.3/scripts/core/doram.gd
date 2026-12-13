class_name Doram
extends RefCounted













const MAX_PETS: = 14




const LEASH: = 12.0
const SEEK: = 9.0
const LEAVE: = 3.0

var _pets: Array = []
var _dashes: Array = []





var news: Array = []

var _tracked: = {}

var _net: = {}



func cast(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var reach: float = v.call("range")
	var first: = world.nearest_enemy(p.position, reach)
	if first == null:
		return false
	var power: = p.summon_power()
	var count: = maxi(1, int(v.call("count")) + int(p.effects.get("summon_count", 0.0)))
	var dmg: float = v.call("damage") * power



	var dur: = 0.0
	var over: = 1.0
	if str(s.doram) in ["picky", "tarou"]:
		dur = v.call("duration")
		if dur > GameData.SKILL_DURATION_MAX:
			over = dur / GameData.SKILL_DURATION_MAX
			dur = GameData.SKILL_DURATION_MAX
	match str(s.doram):
		"picky":
			for i in count:
				_spawn(world, p, s, "picky", dmg * GameData.SUMMON_POWER * over, dur, _around(world, p.position, 1.0, 2.2), 0.75)
		"tarou":
			for i in count:
				_spawn(world, p, s, "tarou", dmg * GameData.SUMMON_POWER * over, dur, _around(world, p.position, 0.6, 1.4), 0.8)
		"arclouse":
			_arclouse_dash(world, p, s, first, dmg * move_share(p), count, reach)
		"lunatic":
			_carrot_beat(world, p, s, reach, dmg, count, v.call("area") * sqrt(p.area_mult))
	p.play_attack(first.position - p.position, true)
	world.play_skill_sound(s)
	return true




static func _speed(p: Player) -> float:
	var bare: = maxf(0.1, (200.0 - float(p.def.basic.aspd)) * 0.02)
	return bare / maxf(1e-06, p.attack_delay() / maxf(1.0, p.swing_hits()))





static func aspd_share(p: Player) -> float:
	return clampf(1.0 / _speed(p), GameData.SUMMON_ASPD_MIN, 1.0)






static func summon_hits(p: Player) -> float:
	if p == null or not is_instance_valid(p):
		return 1.0
	var over: = _speed(p) * GameData.SUMMON_ASPD_MIN
	return pow(over, GameData.SUMMON_HITS_POW) if over > 1.0 else 1.0






static func move_share(p: Player) -> float:
	var free: = float(p.def.speed) * (1.0 + GameData.AGI_MOVE * p.eff_stat("agi") + float(p._last_mods.get("move", 0.0)))
	return clampf(maxf(p.move_speed, free) / maxf(0.1, float(p.def.get("speed", 4.8))), 1.0, GameData.SUMMON_MOVE_MAX)



func _around(world: World, at: Vector3, near: float, far: float) -> Vector3:
	var a: = randf() * TAU
	var spot: = at + Vector3(cos(a), 0.0, sin(a)) * randf_range(near, far)
	if world.map != null:
		spot = world.map.slide(at, spot - at)
		spot.y = world.map.height_at(spot)
	return spot


func _spawn(world: World, p: Player, s: Dictionary, kind: String, dmg: float, duration: float, at: Vector3, size: float) -> void :
	var mine: = _pets.filter( func(pt): return pt.by == p and pt.kind == kind)
	if mine.size() >= MAX_PETS:




		var old: Dictionary = mine[mine.size() - 1]
		old.dmg = float(old.dmg) + dmg * minf(1.0, float(old.t) / maxf(0.1, duration))
		old["merged"] = int(old.get("merged", 0)) + 1
		var ov = old.v
		if is_instance_valid(ov):
			var big: = Vector3.ONE * (1.35 if kind == "picky" else 1.1) * minf(1.6, 1.0 + 0.04 * float(old.merged))
			ov.create_tween().tween_property(ov, "scale", big, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			world.spawn_fx("su_pickypeck/su_pickypeck" if kind == "picky" else "su_scaroftarou/su_scaroftarou", ov.position, 0.45, 0.7)
		return
	var v: = RoVisual.new()
	world.run_root.add_child(v)
	v.setup(RoAssets.sprite([kind]), s.color, 24, size)
	v.position = at
	v.play(RoVisual.MOB_WALK, true)
	_track(world, v, kind, s.color, size)

	v.scale = Vector3(0.3, 0.3, 0.3)

	var grown: = Vector3.ONE * (1.35 if kind == "picky" else 1.1)
	v.create_tween().tween_property(v, "scale", grown, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	world.spawn_fx("su_pickypeck/su_pickypeck" if kind == "picky" else "su_scaroftarou/su_scaroftarou", at, 0.45, 0.7)

	_pets.append({"v": v, "kind": kind, "t": duration, "cd": 0.25, "every": float(s.get("tick", 0.8)) * aspd_share(p), "dmg": dmg * summon_hits(p), 
		"sk": s, "tag": world.damage_tag, "by": p, "target": null, "look": 0.0, "latched": false, 
		"burst": float(s.get("burst", 0.0)), "area": float(s.get("area", 1.6)) * sqrt(p.area_mult), "dur": duration, "gen": 0})


func update(world: World, delta: float) -> void :
	for i in range(_pets.size() - 1, -1, -1):
		var pt: Dictionary = _pets[i]
		var v = pt.v
		pt.t -= delta
		if not is_instance_valid(v):
			_pets.remove_at(i)
			continue


		world.damage_by = pt.by if is_instance_valid(pt.by) else null
		if pt.t <= 0.0 or not world.hero_valid(pt.by):
			if pt.burst > 0.0 and world.hero_valid(pt.by):
				_burst(world, pt)
				_hatch(world, pt)




			if world.hero_valid(pt.by) and (pt.by as Player).effects.has("alch_pop"):
				(pt.by as Player).alch_pop(world, v.position)
			_vanish(v)
			_pets.remove_at(i)
			continue


		var hero: Player = pt.by
		if _flat(v.position, hero.position) > LEASH:
			var at: = _around(world, hero.position, 1.2, 2.6)
			world.spawn_fx("su_pickypeck/su_pickypeck" if pt.kind == "picky" else "su_scaroftarou/su_scaroftarou", at, 0.4, 0.7)
			v.position = at
			pt.target = null
			pt.latched = false
		if pt.target != null and is_instance_valid(pt.target) and not _fair(world, pt.target, hero):
			pt.target = null
			pt.latched = false
		if pt.kind == "tarou":
			_tick_tarou(world, pt, delta)
		else:
			_tick_picky(world, pt, delta)
	for i in range(_dashes.size() - 1, -1, -1):
		if not _tick_dash(world, _dashes[i], delta):
			_dashes.remove_at(i)



func _tick_picky(world: World, pt: Dictionary, delta: float) -> void :
	var v: RoVisual = pt.v
	pt.cd -= delta
	pt.look -= delta
	var target = pt.target
	if pt.look <= 0.0 or target == null or not is_instance_valid(target) or target.dead:
		pt.look = 0.25

		target = _nearest(world, hero_of(pt).position, SEEK)
		pt.target = target
	var hero: Player = pt.by
	var goal: Vector3 = hero.position if target == null else target.position
	var close: = GameData.SUMMON_RANGE if target != null else 2.2
	var to: Vector3 = (goal - v.position) * Vector3(1, 0, 1)
	if to.length() > close:
		_step(world, v, to, float(pt.sk.get("speed", 5.5)), delta)
		return
	if target == null:
		v.play(RoVisual.MOB_IDLE, true)
		return
	if pt.cd > 0.0:
		return
	pt.cd = pt.every
	v.face(to)
	v.play(RoVisual.MOB_ATTACK, false, true)
	world.summons.shoot(world, v.position, target, "picky", pt.dmg, str(pt.sk.get("element", "neutral")), str(pt.tag), pt.by)
	world.play_sound("picky_hop", 0.12, -14.0)




func _tick_tarou(world: World, pt: Dictionary, delta: float) -> void :
	var v: RoVisual = pt.v
	pt.cd -= delta
	var target = pt.target
	if target == null or not is_instance_valid(target) or target.dead:
		pt.latched = false
		target = toughest(world, (pt.by as Player).position, SEEK)
		pt.target = target
	if target == null:
		var hero: Player = pt.by
		var home: Vector3 = (hero.position - v.position) * Vector3(1, 0, 1)
		if home.length() > 2.0:
			_step(world, v, home, 8.0, delta)
		else:
			v.play(RoVisual.MOB_IDLE, true)
		return
	var to: Vector3 = (target.position - v.position) * Vector3(1, 0, 1)
	if to.length() > GameData.SUMMON_RANGE:
		pt.latched = false
		_step(world, v, to, float(pt.sk.get("speed", 9.0)), delta)
		return
	if not pt.latched:
		pt.latched = true
		pt.cd = 0.0
		world.spawn_fx("su_scaroftarou/su_scaroftarou", target.position, 0.6, 0.9)
		if not target.is_boss:
			world.apply_status(target, "stun", float(pt.sk.get("stun", 0.6)))
	if pt.cd > 0.0:
		return
	pt.cd = pt.every
	v.face(to)
	v.play(RoVisual.MOB_ATTACK, false, true)

	var burst: = {}
	var every: = int(pt.sk.get("scar", 0))
	pt["blows"] = int(pt.get("blows", 0)) + 1
	if every > 0 and int(pt.blows) % every == 0:
		burst = {"dmg": pt.dmg * float(pt.sk.scar_dmg), "area": pt.area, "stun": float(pt.sk.stun)}
	world.summons.shoot(world, v.position, target, "tarou", pt.dmg, str(pt.sk.get("element", "neutral")), str(pt.tag), pt.by, burst)


func toughest(world: World, at: Vector3, reach: float) -> Enemy:
	var best: Enemy = null
	var score: = -1.0
	for e in world.enemies_in_radius(at, reach):
		if e.dead or e.prop != "" or _walled(world, e):
			continue
		var taken: = _pets.any( func(o): return o.kind == "tarou" and o.target == e)

		var sc: float = Skills.rank(world, e, 0.35 if taken else 1.0)
		if sc > score:
			score = sc
			best = e
	return best


func hero_of(pt: Dictionary) -> Player:
	return pt.by





func _fair(world: World, e: Enemy, hero: Player) -> bool:
	return not e.dead and e.prop == "" and not _walled(world, e) and _flat(e.position, hero.position) <= SEEK + LEAVE


func _walled(world: World, e: Enemy) -> bool:
	return (world.morroc != null and world.morroc.walled(e)) or (world.raid != null and world.raid.untouchable(e))



func _nearest(world: World, at: Vector3, reach: float) -> Enemy:
	var best: Enemy = null
	var bd: = INF
	for e in world.enemies_in_radius(at, reach):
		if e.dead or e.prop != "" or _walled(world, e):
			continue
		var d: = (e.position - at).length_squared()
		if d < bd:
			bd = d
			best = e
	return best


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _step(world: World, v: RoVisual, to: Vector3, speed: float, delta: float) -> void :
	var move: = to.normalized() * speed * delta
	var at: = world.map.slide(v.position, move) if world.map != null else v.position + move
	if world.map != null:
		at.y = world.map.height_at(at)
	v.position = at
	v.face(to)
	if v.base_action != RoVisual.MOB_WALK:
		v.play(RoVisual.MOB_WALK, true)



func _burst(world: World, pt: Dictionary) -> void :
	var v: RoVisual = pt.v
	world.damage_tag = pt.tag
	world.damage_by = pt.by
	world.spawn_fx("su_pickypeck/su_pickypeck", v.position, 0.8, 1.0)
	Vfx.burst(world.fx_root, v.position, pt.area, Color(1.0, 0.6, 0.3))
	world.play_mob_sound(str(pt.kind), "die")
	for e in world.enemies_in_radius(v.position, pt.area):
		world.damage_enemy(e, pt.dmg * pt.burst, ((e.position - v.position) * Vector3(1, 0, 1)).normalized() * 2.0, "skill", "fire")





func _hatch(world: World, pt: Dictionary) -> void :
	var p: Player = pt.by
	if pt.kind != "picky" or not p.effects.has("lg_picky_chain") or int(pt.get("gen", 0)) >= GameData.DORAM_PICKY_GENS:
		return
	var v: RoVisual = pt.v
	var tag: = world.damage_tag
	world.damage_tag = pt.tag
	var before: = _pets.size()
	var dur: = float(pt.get("dur", 6.0)) * GameData.DORAM_PICKY_HATCH
	_spawn(world, p, pt.sk, "picky", 0.0, dur, _around(world, v.position, 0.3, 0.9), 0.65)
	world.damage_tag = tag
	if _pets.size() > before:
		var young: Dictionary = _pets.back()

		young.dmg = float(pt.dmg) * GameData.DORAM_PICKY_HATCH
		young.gen = int(pt.get("gen", 0)) + 1




func _arclouse_dash(world: World, p: Player, s: Dictionary, first: Enemy, dmg: float, count: int, reach: float) -> void :
	var dir: = ((first.position - p.position) * Vector3(1, 0, 1)).normalized()
	var crash_look: = {"fx": 0}
	world.spawn_fx("su_arclousedash/su_arclousedash", p.position, 0.8, 1.0)
	world.play_mob_sound("arclouse", "attack")
	for i in count:
		var d: = dir.rotated(Vector3.UP, (i - (count - 1) * 0.5) * 0.22)
		var v: = RoVisual.new()
		world.run_root.add_child(v)
		v.setup(RoAssets.sprite(["arclouse"]), s.color, 24, 0.8)
		v.position = p.position + d * 0.6
		v.face(d)
		v.play(RoVisual.MOB_WALK, true)
		_track(world, v, "arclouse", s.color, 0.8)
		_dashes.append({"v": v, "dir": d, "left": reach * 1.3, "reach": reach * 1.3, "back": s.get("back", false), "dmg": dmg, "hit": {}, "by": p, "tag": world.damage_tag, 
			"sk": s, "run": minf(2.0, move_share(p)), "width": float(s.get("width", 0.9)) * sqrt(p.area_mult), "delay": i * 0.06, 

			"crash": true, "area": sqrt(p.area_mult), "cast": crash_look, "drag": []})





func stampede(world: World, p: Player, herd_i: = -1, at_boss: = true) -> void :
	var dir: = (p.facing * Vector3(1, 0, 1)).normalized()
	if dir.length_squared() < 0.01:
		dir = Vector3(0, 0, 1)


	var boss: Enemy = null
	for e in (world.bosses_alive() if at_boss else []):
		if (e.position - p.position).length() <= GameData.STAMPEDE_BOSS_REACH and (boss == null or e.position.distance_to(p.position) < boss.position.distance_to(p.position)):
			boss = e
	if boss != null:
		var to: = (boss.position - p.position) * Vector3(1, 0, 1)
		if to.length_squared() > 0.01:
			dir = to.normalized()
	var side: = dir.cross(Vector3.UP).normalized()




	var base: = GameData.skill_value("arclouse_dash", "damage", 10)
	for id in p.skills:
		var s: Dictionary = GameData.SKILLS.get(id, {})
		if str(s.get("type", "")) == "doram" and s.has("damage"):
			base = maxf(base, GameData.skill_value(id, "damage", int(p.skills[id].level)))
	var dmg: = base * p.summon_power() * GameData.STAMPEDE_SHARE

	var herds: Array = GameData.STAMPEDE_HERDS
	var h: Dictionary = herds[(herd_i if herd_i >= 0 else p.stampede_count) % herds.size()]
	var kind: = str(h.kind)
	var sk: = {"speed": float(h.speed), "element": "neutral", "color": Color(0.85, 0.95, 0.7)}
	var n: = mini(int(h.count), GameData.STAMPEDE_MAX)
	var waves: = maxi(1, int(h.get("waves", 1)))
	var per: = ceili(float(n) / waves)
	var tag: = world.damage_tag
	world.damage_tag = "stampede"
	for i in n:
		var wave: = i / per
		var j: = i % per
		var row: = float(j) / float(maxi(1, per - 1)) - 0.5
		var back: = 6.0 + randf() * 2.5 + wave * float(h.get("wave_gap", 0.0))


		match str(h.get("form", "line")):
			"wedge":
				back += absf(row) * 6.0
			"swarm":
				back += randf() * 5.0
				row += randf_range(-0.04, 0.04)
		var start: = p.position - dir * back + side * row * GameData.STAMPEDE_BAND
		if world.map != null:
			start.y = world.map.height_at(start)
		var v: = RoVisual.new()
		world.run_root.add_child(v)
		v.setup(RoAssets.sprite([kind]), sk.color, 24, 1.0)
		v.position = start

		v.scale = Vector3.ONE * float(h.scale)



		v.sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
		v.sprite.render_priority = GameData.HERO_PRIORITY - 1
		v.face(dir)
		v.play(RoVisual.MOB_WALK, true)

		_track(world, v, kind, sk.color, 0.9, float(h.scale), true)
		_dashes.append({"v": v, "dir": dir, "left": GameData.STAMPEDE_LENGTH + back, "reach": GameData.STAMPEDE_LENGTH + back, "back": false, "dmg": dmg, "hit": {}, 
			"by": p, "tag": "stampede", "sk": sk, "run": 1.0, "width": float(h.width) * sqrt(p.area_mult), "delay": randf() * 0.25, "dust": true, "boss_k": GameData.STAMPEDE_BOSS_MULT if at_boss else 1.0, 
			"hop": float(h.get("hop", 0.0)), "weave": float(h.get("weave", 0.0)), "t": randf() * TAU, "base_y": start.y})
	world.damage_tag = tag

	world.label_over(p, TranslationServer.translate(str(h.name)), Color(0.75, 1.0, 0.6))
	if boss != null:
		Vfx.ring(world.fx_root, boss.position + Vector3(0, 0.05, 0), boss.radius + 2.0, Color(0.6, 1.0, 0.5), 0.6)


	world.word(p.position + Vector3(0, 3.2, 0), UiKit.tr_later("¡Estampida!"), Color(0.95, 0.85, 0.45), 1.0, Color(0.35, 0.22, 0.05, 0.95))
	Vfx.ring(world.fx_root, p.position + Vector3(0, 0.05, 0), 3.0, Color(0.9, 0.8, 0.45), 0.4)
	Vfx.ring(world.fx_root, p.position + Vector3(0, 0.05, 0), 5.5, Color(0.6, 1.0, 0.5), 0.6)
	Vfx.glow(p.position + Vector3(0, 1.2, 0), 5.0, Color(0.6, 1.0, 0.5, 0.6), 0.7, 1.8)
	_great_spirit(world, p.position, dir, kind)

	if world.net.recording():
		news.append(["dg", p.position, dir, kind])
	world.spawn_fx("su_arclousedash/su_arclousedash", p.position - dir * 4.0, 1.4, 1.0)
	world.play_mob_sound(kind, "attack")
	world.play_mob_sound(kind, "move")

	world.shake(0.35)
	for k in 4:
		world._own_timer(0.35 * (k + 1), func(): world.shake(0.3 - 0.05 * k))





func warm_stampede(world: World, p: Player) -> void :
	for h in GameData.STAMPEDE_HERDS:
		var kind: = str((h as Dictionary).kind)
		var v: = RoVisual.new()
		world.run_root.add_child(v)
		v.setup(RoAssets.sprite([kind]), Color.WHITE, 24, 1.0)
		v.sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
		v.sprite.render_priority = GameData.HERO_PRIORITY - 1
		v.position = p.position + Vector3(0, -60, 0)
		var g: = RoVisual.new()
		world.run_root.add_child(g)
		g.setup(RoAssets.sprite([kind]), Color.WHITE, 24, 0.0)
		g.sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		g.sprite.transparent = true
		g.sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		g.position = p.position + Vector3(0, -60, 0)
		for n in [v, g]:
			world.get_tree().create_timer(0.3, false).timeout.connect((n as Node).queue_free)





func _great_spirit(world: World, at: Vector3, dir: Vector3, kind: = "tarou") -> void :

	if Vfx.hidden():
		return
	var g: = RoVisual.new()
	world.run_root.add_child(g)
	g.setup(RoAssets.sprite([kind]), Color(0.6, 1.0, 0.5), 24, 0.0)
	g.position = at - dir * 1.5
	g.scale = Vector3.ONE * 5.5
	g.sprite.render_priority = GameData.HERO_PRIORITY - 2

	g.sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	g.sprite.transparent = true

	g.sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	g.sprite.modulate = Color(1, 1, 1, 0.0)
	g.face(dir)
	g.play(RoVisual.MOB_WALK, true)
	var tw: = g.create_tween()
	tw.tween_property(g.sprite, "modulate:a", 0.45 * Vfx.dim, 0.25)
	tw.parallel().tween_property(g, "position:y", at.y + 0.6, 0.6)
	tw.tween_property(g.sprite, "modulate:a", 0.0, 0.6)
	tw.parallel().tween_property(g, "scale", Vector3.ONE * 7.0, 0.6)
	tw.tween_callback(g.queue_free)


func _tick_dash(world: World, d: Dictionary, delta: float) -> bool:
	var v = d.v
	if not is_instance_valid(v):
		return false
	if d.delay > 0.0:
		d.delay -= delta
		return true

	world.damage_by = d.by if is_instance_valid(d.by) else null
	var step: float = float(d.sk.get("speed", 16.0)) * float(d.get("run", 1.0)) * delta
	d.left -= step
	var at: Vector3 = (v as RoVisual).position + d.dir * step


	var weave: = float(d.get("weave", 0.0))
	if weave > 0.0:
		d.t = float(d.t) + delta * 7.0
		at += d.dir.cross(Vector3.UP).normalized() * cos(float(d.t)) * weave * delta * 7.0
	if world.map != null:
		at.y = world.map.height_at(at)
	var hop: = float(d.get("hop", 0.0))
	if hop > 0.0:
		d.t = float(d.t) + delta * 9.0
		at.y += absf(sin(float(d.t))) * hop
	v.position = at

	if d.get("crash", false) and not (d.drag as Array).is_empty():
		for id in d.drag:
			var o = instance_from_id(id)
			if o is Enemy and is_instance_valid(o) and not (o as Enemy).dead:
				var oe: Enemy = o
				oe.position = world.map.step(oe.position, d.dir * step) if world.map != null else oe.position + d.dir * step


	if d.get("dust", false):






		d.fx_t = float(d.get("fx_t", randf() * 0.08)) - delta
		if d.fx_t <= 0.0:
			d.fx_t = float(d.fx_t) + 0.08
			d.fx_n = int(d.get("fx_n", randi() % 12)) + 1


			Vfx.glow(at + Vector3(0, 0.9, 0), 2.6, Color(0.5, 1.0, 0.4, 0.35), 0.6, 1.5, true, true, true)
			if int(d.fx_n) % 2 == 0:
				Vfx.glow(at + Vector3(0, 0.2, 0) - d.dir * 1.0, 1.8, Color(0.72, 0.6, 0.4, 0.22), 0.9, 2.0, true, false, true)
			if int(d.fx_n) % 11 == 0:
				Vfx.burst(world.fx_root, at + Vector3(0, 0.1, 0) - d.dir * 1.2, 1.1, Color(0.78, 0.66, 0.46, 0.55))
	if world.hero_valid(d.by):
		world.damage_tag = d.tag
		world.damage_by = d.by
		for e in world.enemies_in_radius(at, d.width):

			var eid: = e.get_instance_id()
			if d.hit.has(eid) or e.dead:
				continue
			d.hit[eid] = true

			var k: = float(d.get("boss_k", GameData.STAMPEDE_BOSS_MULT)) if d.get("dust", false) and e.is_boss else 1.0
			world.damage_enemy(e, d.dmg * k, d.dir * 3.0, "skill", str(d.sk.get("element", "neutral")))


			if d.get("crash", false) and not d.get("back_run", false) and not e.is_boss and not e.dead and (d.drag as Array).size() < GameData.DORAM_DASH_DRAG_MAX:
				(d.drag as Array).append(eid)
			world.spawn_fx("hit", e.position + Vector3(0, 0.5, 0), 0.5, 0.8)
	if d.left <= 0.0:

		if d.get("crash", false) and world.hero_valid(d.by):
			_arclouse_crash(world, d, at)

		if d.back:
			d.back = false
			d.left = d.reach
			d.dir = - d.dir
			d.hit = {}
			v.face(d.dir)


			if d.get("crash", false):
				d.drag = []
				d.back_run = true
			return true
		_vanish(v)
		return false
	return true






func _arclouse_crash(world: World, d: Dictionary, at: Vector3) -> void :
	var r: = GameData.ARCLOUSE_CRASH_RADIUS * float(d.get("area", 1.0))
	world.damage_tag = d.tag
	world.damage_by = d.by
	for e in world.enemies_in_radius(at, r):
		if not e.dead:
			world.damage_enemy(e, float(d.dmg) * GameData.ARCLOUSE_CRASH, Vector3.ZERO, "skill", str(d.sk.get("element", "neutral")))
	var look: Dictionary = d.get("cast", {})
	if int(look.get("fx", 0)) < 2:
		look["fx"] = int(look.get("fx", 0)) + 1
		world.spawn_fx("su_arclousedash/su_arclousedash", at, 1.0, 1.0)
		Vfx.ring(world.fx_root, at + Vector3(0, 0.05, 0), r, Color(0.75, 0.9, 0.55, 0.8), 0.3)
		Vfx.burst(world.fx_root, at + Vector3(0, 0.1, 0), r * 0.6, Color(0.8, 0.7, 0.5, 0.7))
		world.shake(0.06)




func _carrot_mine(world: World, p: Player, s: Dictionary, spot: Vector3, dmg: float, r: float, tag: String, by) -> void :
	var c: Sprite3D = null
	var spr: = RoAssets.sprite(["loot_carrot"])
	if spr != null and not Vfx.hidden():
		c = Sprite3D.new()
		c.texture = spr.get_frame(0, 0)
		c.pixel_size = GameData.PIXEL_SIZE * 1.1
		c.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		c.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		c.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		world.fx_root.add_child(c)
		c.global_position = spot + Vector3(0, 0.3, 0)
		var tw: = c.create_tween()
		tw.tween_property(c, "scale", Vector3.ONE * 1.5, GameData.CARROT_MINE_DELAY).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(c, "modulate", Color(1.0, 0.55, 0.4), GameData.CARROT_MINE_DELAY)
	world._own_timer(GameData.CARROT_MINE_DELAY, func():
		if c != null and is_instance_valid(c):
			c.queue_free()
		if not world.running or not world.hero_valid(p):
			return
		world.damage_tag = tag
		world.damage_by = by
		world.sprite_fx("fx_carrot_beat", spot, 0, 1.0)
		Vfx.burst(world.fx_root, spot + Vector3(0, 0.1, 0), r * 0.7, Color(1.0, 0.6, 0.25, 0.8))
		Vfx.ring(world.fx_root, spot + Vector3(0, 0.05, 0), r, Color(1.0, 0.65, 0.3), 0.3)
		for e in world.enemies_in_radius(spot, r):
			if not e.dead:
				world.damage_enemy(e, dmg, Vector3.ZERO, "skill", str(s.get("element", "neutral"))))




func _carrot_beat(world: World, p: Player, s: Dictionary, reach: float, dmg: float, count: int, area: float) -> void :
	var near: = world.nearest_enemies(p.position, reach, 14)
	var center: Vector3 = near[0].position
	var most: = -1
	for e in near:
		var c: = world.enemies_in_radius(e.position, area).size()
		if c > most:
			most = c
			center = e.position
	world.spawn_fx("su_lunaticcarrotbeat/su_lunaticcarrotbeat", center, 1.0, 1.0)
	world.play_mob_sound("lunatic", "attack")
	for i in mini(count, 6):
		var a: = TAU * i / float(mini(count, 6))
		var v: = RoVisual.new()
		world.run_root.add_child(v)
		v.setup(RoAssets.sprite(["lunatic"]), s.color, 24, 0.7)
		var spot: = center + Vector3(cos(a), 0, sin(a)) * area * 0.9
		if world.map != null:
			spot.y = world.map.height_at(spot)
		v.position = spot
		v.face(center - spot)
		v.play(RoVisual.MOB_ATTACK, true)
		_track(world, v, "lunatic", s.color, 0.7)
		v.scale = Vector3(0.2, 0.2, 0.2)
		var tw: = v.create_tween()
		tw.tween_property(v, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_BACK)
		tw.tween_interval(1.1)
		tw.tween_property(v, "scale", Vector3(1.0, 0.05, 1.0), 0.2)
		tw.tween_callback(v.queue_free)
	var tag: = world.damage_tag
	var by: = world.damage_by
	var hit: = float(s.get("hit_area", 1.4)) * sqrt(p.area_mult)
	var stun: = float(s.get("stun_chance", 0.0))


	var bunny: = p.effects.has("lg_carrot_stun")
	if bunny:
		stun *= 2.0
	var rains: = [0]

	var mines: = mini(count, GameData.CARROT_MINES)
	var mine_every: = float(count) / maxf(1.0, mines)
	var mine_r: = GameData.CARROT_MINE_RADIUS * hit / 1.4
	for i in count:
		var spot: = center + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * area * 0.7
		var mine: = mines > 0 and fmod(float(i), mine_every) < 1.0
		world._own_timer(0.25 + i * 0.1, func():
			if not world.running or not world.hero_valid(p):
				return
			world.damage_tag = tag
			world.damage_by = by
			world.sprite_fx("fx_carrot_beat", spot, 0, 0.7)
			Vfx.ring(world.fx_root, spot, hit, Color(1.0, 0.65, 0.3), 0.3)
			if mine:
				_carrot_mine(world, p, s, spot, dmg * GameData.CARROT_MINE_DMG, mine_r, tag, by)
			for e in world.enemies_in_radius(spot, hit):
				world.damage_enemy(e, dmg, Vector3.ZERO, "skill", str(s.get("element", "neutral")))
				if stun > 0.0 and not e.is_boss and randf() < stun:
					world.apply_status(e, "stun", 1.0)
					if bunny and rains[0] < GameData.DORAM_CARROT_RAINS_MAX:
						rains[0] += 1
						_carrot_rain(world, p, s, e.position, dmg, hit, tag, by))



func _carrot_rain(world: World, p: Player, s: Dictionary, at: Vector3, dmg: float, hit: float, tag: String, by) -> void :
	world.spawn_fx("su_lunaticcarrotbeat/su_lunaticcarrotbeat", at, 0.7, 0.9)
	for k in GameData.DORAM_CARROT_RAIN:
		var spot: = at + Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6))
		world._own_timer(0.2 + k * 0.12, func():
			if not world.running or not world.hero_valid(p):
				return
			world.damage_tag = tag
			world.damage_by = by
			world.sprite_fx("fx_carrot_beat", spot, 0, 0.6)
			for e in world.enemies_in_radius(spot, hit):
				world.damage_enemy(e, dmg, Vector3.ZERO, "skill", str(s.get("element", "neutral"))))






func spear_meteor(world: World, p: Player, at: Vector3, element: String) -> void :
	var mid: = "catnip_meteor_x" if p.skills.has("catnip_meteor_x") else ("catnip_meteor" if p.skills.has("catnip_meteor") else "")
	if mid == "" or world.clock < float(p.get_meta("spear_meteor_at", -99.0)):
		return
	p.set_meta("spear_meteor_at", world.clock + GameData.DORAM_SPEAR_METEOR_GAP)
	var lv: = int(p.skills[mid].level)
	var sk: Dictionary = (GameData.SKILLS[mid] as Dictionary).duplicate()
	sk["element"] = element
	var dmg: = GameData.skill_value(mid, "damage", lv) * float(p.effects.get("lg_spear_meteor", 0.0))
	var area: = GameData.skill_value(mid, "area", lv) * p.area_mult
	var tag: = world.damage_tag
	var by: = world.damage_by
	world.damage_tag = mid
	world.damage_by = p
	world.delayed_aoe(at, area, dmg, 0.6, sk, true)
	if p.effects.has("lg_catnip_powder"):
		catnip_powder(world, p, at, area, dmg, 0.6)
	world.damage_tag = tag
	world.damage_by = by





func catnip_powder(world: World, p: Player, at: Vector3, radius: float, dmg: float, delay: float) -> void :
	var tag: = world.damage_tag
	var by: = world.damage_by
	var ticks: = roundi(GameData.DORAM_POWDER_TIME / GameData.DORAM_POWDER_TICK)
	var col: = Color(0.75, 0.95, 0.5)
	world._own_timer(delay, func():
		if not world.running or not world.hero_valid(p):
			return
		Vfx.magic_circle(world.fx_root, at + Vector3(0, 0.03, 0), radius, Color(col, 0.55), GameData.DORAM_POWDER_TIME, "mvp_hexa", 0.8)

		world.lasting_field("powder|%s" % tag, p, at, radius, GameData.DORAM_POWDER_TICK, ticks, dmg * GameData.DORAM_POWDER_DMG, func(total: float, _n: int):
			if not world.hero_valid(p):
				return
			world.damage_tag = tag
			world.damage_by = by
			Vfx.ring(world.fx_root, at, radius * 0.9, Color(col, 0.5), 0.35)
			for e in world.enemies_in_radius(at, radius):
				if e.dead:
					continue
				e.slow_time = maxf(e.slow_time, GameData.DORAM_POWDER_TICK + 0.2)
				world.damage_enemy(e, total, Vector3.ZERO, "skill", "earth")))




func sea_wave(world: World, p: Player, at: Vector3, amount: float) -> void :
	var k: = float(p.effects.get("sea_wave", 0.0))
	if k <= 0.0 or amount <= 0.0:
		return
	var reach: = GameData.SEA_WAVE_RADIUS * sqrt(p.area_mult)
	var keep_tag: = world.damage_tag
	var keep_by: = world.damage_by
	world.damage_tag = "spirit_of_sea"
	world.damage_by = p
	world.spawn_fx("su_freshshrimp/su_freshshrimp", at, 1.0, 1.0)
	Vfx.ring(world.fx_root, at, reach, Color(0.45, 0.8, 1.0), 0.5)
	for e in world.enemies_in_radius(at, reach):
		world.damage_enemy(e, amount * k, ((e.position - at) * Vector3(1, 0, 1)).normalized() * 3.0, "skill", "water")
	world.damage_tag = keep_tag
	world.damage_by = keep_by



func count(tag: String, by: Player = null) -> int:
	return _pets.filter( func(pt): return str(pt.tag) == tag and (by == null or pt.by == by)).size()


func clear() -> void :
	for pid in _net:
		if is_instance_valid(_net[pid]):
			_net[pid].queue_free()
	_net.clear()
	_tracked.clear()
	news.clear()
	for pt in _pets:
		if is_instance_valid(pt.v):
			pt.v.queue_free()
	for d in _dashes:
		if is_instance_valid(d.v):
			d.v.queue_free()
	_pets.clear()
	_dashes.clear()


func _vanish(v) -> void :
	if v == null or not is_instance_valid(v):
		return
	if v.has_meta("pid"):
		_untrack(int(v.get_meta("pid")))
	var tw: Tween = v.create_tween()
	tw.tween_property(v, "scale", Vector3(1.0, 0.05, 1.0), 0.2)
	tw.tween_callback(v.queue_free)






func _track(world: World, v: RoVisual, sprite: String, color: Color, size: float, scale: = 1.0, over: = false) -> void :
	if not world.net.recording():
		return
	var pid: = world.net.next_nid()
	v.set_meta("pid", pid)
	_tracked[pid] = {"v": v, "at": v.position, "act": v.base_action}
	news.append(["ds", pid, sprite, color.to_html(), size, v.position, v.base_action, v.get("_face"), scale, over])


func _untrack(pid: int) -> void :
	if _tracked.erase(pid):
		news.append(["dx", pid])




func net_news() -> Array:
	for pid in _tracked.keys():
		var t: Dictionary = _tracked[pid]
		var v = t.v
		if not is_instance_valid(v) or v.is_queued_for_deletion():
			_untrack(pid)
			continue
		var rv: = v as RoVisual
		if rv.position.distance_squared_to(t.at) > 0.09 or rv.base_action != int(t.act):
			t.at = rv.position
			t.act = rv.base_action
			news.append(["dm", pid, rv.position, rv.base_action, rv.get("_face")])
	var out: = news
	news = []
	return out



func net_in(world: World, n: Array) -> void :
	match str(n[0]):
		"ds":
			if _net.has(n[1]) or world.run_root == null:
				return
			var v: = RoVisual.new()
			world.run_root.add_child(v)
			v.setup(RoAssets.sprite([str(n[2])]), Color.html(str(n[3])), 24, float(n[4]))
			v.position = n[5]
			v.play(int(n[6]), int(n[6]) != RoVisual.MOB_ATTACK)
			if n[7] is Vector3:
				v.face(n[7])

			var big: = float(n[8]) if n.size() > 8 else 1.0
			if n.size() > 9 and bool(n[9]):
				v.sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
				v.sprite.render_priority = GameData.HERO_PRIORITY - 1
			v.scale = Vector3.ONE * 0.3 * big
			v.create_tween().tween_property(v, "scale", Vector3.ONE * big, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_net[n[1]] = v
		"dg":
			if world.run_root != null:
				_great_spirit(world, n[1], n[2], str(n[3]))
		"dm":
			var v = _net.get(n[1])
			if v == null or not is_instance_valid(v):
				return


			if (v.position as Vector3).distance_to(n[2]) > 4.0:
				v.position = n[2]
			else:
				v.create_tween().tween_property(v, "position", n[2], 1.0 / 15.0)
			if n[4] is Vector3:
				v.face(n[4])
			v.play(int(n[3]), int(n[3]) != RoVisual.MOB_ATTACK, int(n[3]) == RoVisual.MOB_ATTACK)
		"dx":
			var v = _net.get(n[1])
			_net.erase(n[1])
			if v != null and is_instance_valid(v):
				var tw: Tween = v.create_tween()
				tw.tween_property(v, "scale", Vector3(1.0, 0.05, 1.0), 0.2)
				tw.tween_callback(v.queue_free)
