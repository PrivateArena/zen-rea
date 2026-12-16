class_name BossBrain
extends RefCounted



var e: Enemy
var kind: = ""
var _timer: = 4.0
var _state: = "chase"
var _state_time: = 0.0
var _last: = ""
var _dash_dir: = Vector3.ZERO

var _dash_hit: Array = []
var _targets: Array[Vector3] = []


var _elite: = false
var _slam_r: = 3.5
var _dash_speed: = 17.0
var _dash_time: = 0.85
var _hit_k: = 1.0

var _easy: = false


var _broken: = false


func _init(enemy: Enemy, p_kind: String) -> void :
	e = enemy
	kind = p_kind
	_elite = kind == "elite"


	if e.def.has("slam_fx"):
		RoAssets.warm_async(str(e.def.slam_fx))
	if _elite:
		var b: Dictionary = GameData.ELITE_BRAIN
		_slam_r = float(b.slam_radius)
		_dash_speed = float(b.dash_speed)
		_dash_time = float(b.dash_len) / _dash_speed
		_timer = randf_range(2.0, float(b.every[1]))


func tick(delta: float, world: World) -> bool:
	if _elite and e.summoned:
		return false


	if _elite and (_state == "slam" or _state == "windup") and e.knock.length_squared() >= GameData.ELITE_BRAIN_KNOCKED2:
		_broken = true
	if _broken:
		_broken = false
		if _state == "slam" or _state == "windup":
			interrupt()
			e.hold = float(GameData.ELITE_BRAIN.daze)
			world.label_over(e, tr("¡Interrumpido!"), Color(0.55, 0.9, 1.0))
			return false
	_state_time -= delta
	match _state:
		"chase":
			_timer -= delta / (world.mvp_cast() if e.mvp_pace > 0.0 else 1.0)
			if _timer <= 0.0:
				_start_attack(world)
			return false
		"slam":
			e.visual.play(RoVisual.MOB_ATTACK)
			if _state_time <= 0.0:

				_drop_tells()
				for t in _targets:
					Vfx.strike_circle(world.fx_root, t, _slam_r, _strike_color())

					if e.def.has("slam_fx"):
						world.spawn_fx(e.def.slam_fx, t, 1.4, 0.6)

				var struck: Array = []
				for t in _targets:
					for h in world.heroes:
						if not h.downed and not struck.has(h) and _flat_dist(h.position, t) < _slam_r:
							struck.append(h)
							world.hurt_what = "Golpe aplastante"
							h.take_damage(e.damage * (float(GameData.ELITE_BRAIN.slam_dmg) * _hit_k if _elite else 1.6), world, e)
				if e.def.has("slam_sound"):
					world.play_sound(e.def.slam_sound, 0.2, -3.0)
				world.shake(0.4)
				_chase()
			return true
		"windup":
			e.visual.play(RoVisual.MOB_ATTACK)
			if _state_time <= 0.0:
				_drop_tells()
				Vfx.strike_line(world.fx_root, e.position, _dash_dir, _dash_speed * _dash_time + 1.0, 2.0, _strike_color())
				_state = "dash"
				_state_time = _dash_time
				_dash_hit.clear()
			return true
		"dash":
			var p: = world.map.slide(e.position, _dash_dir * _dash_speed * delta)
			e.position = Vector3(p.x, world.map.height_at(p), p.z)
			e.visual.face(_dash_dir)
			for h in world.heroes:
				if not h.downed and not _dash_hit.has(h) and _flat_dist(h.position, e.position) < e.radius + 1.0:
					_dash_hit.append(h)
					world.hurt_what = "Embestida"
					h.take_damage(e.damage * (float(GameData.ELITE_BRAIN.charge_dmg) * _hit_k if _elite else 1.3), world, e)
			if _state_time <= 0.0:
				_chase()
			return true
	return false


func _start_attack(world: World) -> void :
	if _elite:
		_elite_attack(world)
		return
	var options: Array[String] = []
	if kind == "summoner":
		options.append("summon")
		options.append("heal" if float(e.def.get("heal", 0.0)) > 0.0 else "charge")
	else:
		options = ["slam", "charge", "summon"]
	options.erase(_last)

	var foe: Player = e.hero_target if e.hero_target != null and is_instance_valid(e.hero_target) and not e.hero_target.downed else world.nearest_hero(e.position)
	if foe == null:
		foe = world.player



	if _flat_dist(foe.position, e.position) > GameData.BOSS_STRIKE_REACH:
		options.erase("slam")
		options.erase("charge")
		if options.is_empty():
			_chase()
			return
	var pick: String = options.pick_random()
	_last = pick
	var enraged: = e.hp < e.max_hp * 0.5
	match pick:
		"slam":
			_targets = [foe.position]
			if enraged:
				for i in 2:
					_targets.append(world.map.random_point_around(foe.position, 3.5))
			for t in _targets:
				_tells.append(Vfx.telegraph_circle(world.fx_root, t, 3.5, 1.1))
			_state = "slam"
			_state_time = 1.1
		"charge":
			_dash_dir = ((foe.position - e.position) * Vector3(1, 0, 1)).normalized()
			_tells.append(Vfx.telegraph_line(world.fx_root, e.position, _dash_dir, 14.5, 2.0, 0.8))
			_state = "windup"
			_state_time = 0.8
		"summon":



			if world.raid.state == "portal":
				_chase()
				return
			var summon = e.def.get("summon", "poring")
			var mob: String = summon.pick_random() if summon is Array else str(summon)
			var count: = 6 if kind == "summoner" else (10 if enraged else 7)
			Vfx.ring(world.fx_root, e.position, 3.5, Color(0.8, 0.5, 1.0), 0.6)
			for i in count:
				var a: = TAU * i / count
				var m: = world.spawn_enemy(mob, e.position + Vector3(cos(a), 0, sin(a)) * 3.0)

				if m != null:
					m.summoned = true
			_chase()
		"heal":
			var heal: = float(e.def.get("heal", 0.04))
			e.hp = minf(e.max_hp, e.hp + e.max_hp * heal)
			Vfx.ring(world.fx_root, e.position, 2.5, Color(0.5, 1, 0.6), 0.7)
			world.number(e.position + Vector3(0, 1.5, 0), "+%d" % roundi(e.max_hp * heal), Color(0.45, 1, 0.5))
			_chase()





func _elite_attack(world: World) -> void :
	var b: Dictionary = GameData.ELITE_BRAIN
	var foe: Player = e.hero_target if e.hero_target != null and is_instance_valid(e.hero_target) and not e.hero_target.downed else world.nearest_hero(e.position)
	if foe == null or foe.downed:
		_timer = 1.0
		return

	if e.target != null and is_instance_valid(e.target):
		_timer = 1.0
		return
	var easy: = world.danger <= 1
	_easy = easy

	if not _turn(world.clock):
		_timer = randf_range(0.6, 1.4)
		return
	_hit_k = float(b.easy_dmg) if easy else 1.0
	var dist: = _flat_dist(foe.position, e.position)
	if dist <= float(b.slam_near):
		_last = "slam"
		_busy(world.clock, float(b.slam_time))
		_targets = [foe.position]
		_tells.append(Vfx.telegraph_circle(world.fx_root, foe.position, _slam_r, float(b.slam_time)))
		_state = "slam"
		_state_time = float(b.slam_time)
		return
	if dist >= float(b.charge_min) and dist <= float(b.dash_len):
		_last = "charge"
		_busy(world.clock, float(b.windup) + _dash_time)
		_dash_dir = ((foe.position - e.position) * Vector3(1, 0, 1)).normalized()
		e.visual.face(_dash_dir)
		_tells.append(Vfx.telegraph_line(world.fx_root, e.position, _dash_dir, _dash_speed * _dash_time, 2.0, float(b.windup)))
		_state = "windup"
		_state_time = float(b.windup)
		return
	_last = ""
	_timer = 0.8







static var _busy_until: = {}


func _turn(now: float) -> bool:
	var n: = 0
	for id in _busy_until.keys():
		var t: = float(_busy_until[id])
		if t <= now or t > now + 120.0:
			_busy_until.erase(id)
		else:
			n += 1
	return n < int(GameData.ELITE_BRAIN.busy)


func _busy(now: float, seconds: float) -> void :
	_busy_until[e.get_instance_id()] = now + seconds




func break_off() -> void :
	if _state == "slam" or _state == "windup":
		_broken = true



var _tells: Array = []


func _drop_tells() -> void :
	for n in _tells:
		if n != null and is_instance_valid(n):
			n.queue_free()
	_tells.clear()





func interrupt() -> void :
	if _state == "slam" or _state == "windup":
		_drop_tells()
		_chase()


func _strike_color() -> Color:
	return Color(e.def.get("color", Color(0.8, 0.3, 1.0))).lightened(0.25)


func _chase() -> void :
	_state = "chase"
	if _elite:
		var every: Array = GameData.ELITE_BRAIN.every_easy if _easy else GameData.ELITE_BRAIN.every
		_timer = randf_range(float(every[0]), float(every[1]))
		return
	_timer = randf_range(2.8, 4.0) if kind != "summoner" else randf_range(5.0, 7.0)
	if e.hp < e.max_hp * 0.5:
		_timer *= 0.7


func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
