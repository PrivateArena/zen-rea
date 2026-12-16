extends RefCounted































const WARN: = 10.0


const PREP: = 40.0
const PREFETCH: = 60.0


const HOLD: = 5.0
const FREE_BUDGET_US: = 1500
const COLOR: = Color(0.78, 0.6, 1.0)


var next_field: = ""
var at: = 0.0
var _started: = false
var _warned: = false
var _fetched: = false


var _built: RoMap = null
var _task: = -1









const LOADING: = -2
var _model: = ""


var _step: = -1
const SKETCH_STEP: = 99

const SKETCH_ROWS: = 24
var _sk_img: Image = null
var _sk_row: = 0

var step_ms: = {}
var _swapping: = false
var _grace: = 0.0

var _old: Node = null




const RiftFx = preload("res://scripts/core/horde_rift_fx.gd")
var _fx: Node = null
var _built_simple: = false
var _built_dark: = false


var _follow_from: = Vector3.INF

var swaps: Array = []

var _time: = 0.0

var build_ms: = 0.0



func tick(w: World, delta: float) -> void :
	_time = w.time
	_free_old()
	if not _started:
		_started = true
		next_field = _after(str(w.map.map_name))
		var every: = GameData.horde_arena_every()
		at = (floorf(w.time / every) + 1.0) * every
		if next_field != "":
			RiftFx.warm(w)
	if _follow_from != Vector3.INF:
		_follow(w)
	_grace = maxf(0.0, _grace - delta)
	if next_field == "" or _swapping:
		return
	var left: = at - w.time
	if not _fetched and left <= PREFETCH:
		_fetched = true
		if w.web != null and w.web.get("packs") != null:
			w.web.packs.prefetch(["map:" + next_field])
	if _step >= 0:
		_build_next()
	if _task == LOADING:
		_start_task()
	if _built == null and left <= PREP and _pack_here(w):
		_build(w)
	elif _built != null and _stale() and _is_built():
		_drop_model()
		_built.free()
		_built = null
		if _pack_here(w):
			_build(w)
	if not _warned and left <= WARN:
		_warned = true
		_fx_open(w, left)
		w.hud.alerts.warn(tr("¡Grieta!: la Biosfera cambia en %d segundos") % roundi(WARN), COLOR, "warning", true)
	if _fx != null and is_instance_valid(_fx):
		_fx.left = maxf(0.0, left)
	if left > 0.0 or not _is_built() or _stale():
		return
	_swapping = true
	_fx_open(w, 0.0)
	_fx.go(_swap.bind(w), func(): _swapping = false)




func holds(w: World) -> bool:
	if _swapping or _grace > 0.0:
		return true
	var left: = at - w.time
	return next_field != "" and left <= HOLD and left > - HOLD



func count_text(w: World) -> String:
	if next_field == "" or not _warned:
		return ""
	var left: = at - w.time
	return tr("¡Grieta! La Biosfera cambia en %d") % ceili(left) if left > 0.0 else tr("¡Grieta! La Biosfera cambia...")



func dbm_entry() -> Dictionary:
	var left: = at - _time
	if next_field == "" or left > PREFETCH:
		return {}
	return {"name": tr("¡Grieta!"), "left": maxf(0.0, left), "total": PREFETCH, "lethal": false, "now": false, 
		"mech": "vortex", "alert": ""}




func stop() -> void :
	_step = -1
	_sk_img = null
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_drop_model()
	if _built != null and is_instance_valid(_built) and not _built.is_inside_tree():
		_built.free()
	_built = null
	if _old != null and is_instance_valid(_old):
		_old.free()
	_old = null
	if _fx != null and is_instance_valid(_fx):
		_fx.queue_free()
	_fx = null
	next_field = ""








static func _after(field: String) -> String:
	var list: Array = GameData.HORDE_DESCENT
	var at: = list.find(field)
	for k in range(1, list.size() + 1):
		var f: = str(list[(at + k) % list.size()])
		if f != field and RoAssets.map_exists(f):
			return f
	return ""



func _pack_here(w: World) -> bool:
	return w.web == null or w.web.get("packs") == null or w.web.packs.ready_now("map:" + next_field)




func _build(_w: World) -> void :
	_built = RoMap.new()
	_built_simple = RoMap.simple_on()
	_built_dark = RoMap.simple_dark()
	if _stepped():
		_step = 0
		_sk_img = null
		build_ms = 0.0
		return

	_model = RoAssets.ROOT + "maps/%s.glb" % next_field
	if _built_simple or not ResourceLoader.exists(_model)\
	or ResourceLoader.load_threaded_request(_model, "", false) != OK:
		_model = ""
	_task = LOADING
	_start_task()



func _start_task() -> void :
	var scene: PackedScene = null
	if _model != "":
		var st: = ResourceLoader.load_threaded_get_status(_model)
		if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			scene = ResourceLoader.load_threaded_get(_model) as PackedScene
		_model = ""
	_task = WorkerThreadPool.add_task(_build_task.bind(_built, next_field, _built_simple, _built_dark, scene), false, "Horde descent: " + next_field)




func _drop_model() -> void :
	if _model != "" and ResourceLoader.load_threaded_get_status(_model) == ResourceLoader.THREAD_LOAD_LOADED:
		ResourceLoader.load_threaded_get(_model)
	_model = ""




func _stale() -> bool:
	if _built == null or _step >= 0:
		return false
	var simple: = RoMap.simple_on()
	return simple != _built_simple or (simple and RoMap.simple_dark() != _built_dark)



func _stepped() -> bool:
	return OS.has_feature("web") or GameData.has_meta("descent_steps")



func _build_next() -> void :
	if _built == null:
		_step = -1
		return
	var t0: = Time.get_ticks_usec()
	var at_step: = "sketch" if _step == SKETCH_STEP else ""
	if _step == SKETCH_STEP:
		if _sk_img == null:
			_sk_img = Image.create(_built.width, _built.height, false, Image.FORMAT_RGBA8)
			_sk_row = 0
		RoMinimap.sketch_rows(_built, _sk_img, _sk_row, _sk_row + SKETCH_ROWS)
		_sk_row += SKETCH_ROWS
		if _sk_row >= _built.height:
			RoMinimap.put_sketch(_built.map_name, _sk_img)
			_sk_img = null
			_step = -1
	elif _built.build_step(next_field, _built_simple, _built_dark):
		at_step = _built.build_phase
		_step = SKETCH_STEP if RoMinimap.needs_sketch(_built) and _built.width > 0 else -1
	else:
		at_step = _built.build_phase
	var ms: = (Time.get_ticks_usec() - t0) / 1000.0
	step_ms[at_step] = maxf(float(step_ms.get(at_step, 0.0)), ms)
	build_ms += ms



func _build_task(m: RoMap, field: String, simple: bool, dark: bool, scene: PackedScene) -> void :
	var t0: = Time.get_ticks_usec()
	m.build_off_tree(field, simple, dark, scene)
	RoMinimap.keep_sketch(m)
	build_ms = (Time.get_ticks_usec() - t0) / 1000.0


func _is_built() -> bool:
	if _built == null or _step >= 0:
		return false
	if _task == LOADING:
		return false
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return false
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	return true





func _fx_open(w: World, left: float) -> void :
	if _fx != null and is_instance_valid(_fx) and _fx._phase == "count":
		return
	_fx = RiftFx.new()
	_fx.open(w, left)



func _swap(w: World) -> void :
	if not w.running or w.player == null or w.arcade == null or _built == null:
		return
	var t0: = Time.get_ticks_usec()
	var field: = next_field
	var from: = str(w.map.map_name)
	var hero_was: = w.player.position
	var before: = [w.kills, w.arcade.streak, w.arcade.score, w.enemies.size()]

	w.arcade.rift_cancel(w)

	var carried: Array[Dictionary] = []
	for p in w.pickups:
		if p.kind in ["xp", "loot", "ore"]:
			w._collect(p)
			p.node.queue_free()
		else:
			carried.append(p)
	w.pickups.clear()



	w.clear_battlefield()
	for z in w._zones:
		if not (z.has("follow") and is_instance_valid(z.follow)):
			z.t = 0.0
	for t in w._traps:
		t.t = 0.0
	for n in w.fx_root.get_children():
		if (n is SpriteBase3D and (n as SpriteBase3D).render_priority == Vfx.DANGER_PRIORITY) or n.has_meta("blast_mark"):
			n.queue_free()
	Vfx.clear_flats()

	var m: = _built
	_built = null
	_old = w.map
	w.remove_child(_old)
	w.add_child(m)
	w.move_child(m, 1)
	w.map = m
	w.stage = w.stage.duplicate()
	w.stage["map"] = field

	var spawn: = m.spawn_point(w.horde_spawn_from())
	for h in w.heroes:
		var p: = spawn + Vector3((h.slot - (w.heroes.size() - 1) * 0.5) * 1.6, 0, 0)
		if not m.is_walkable(p):
			p = spawn
		h.position = Vector3(p.x, m.height_at(p), p.z)
		h.slip = 0.0
	for v in [w.pet, w.pet2]:
		if v != null and is_instance_valid(v):
			v.position = w.player.position + Vector3(1, 0, 0.5)
	for p in carried:
		var c: = m.random_point_around(w.player.position, 2.0)
		p.node.position = c + Vector3(0, 0.5, 0)

		p.erase("hop_t")
		w.pickups.append(p)
	w.snap_camera()
	_follow_from = hero_was

	next_field = _after(field)
	var every: = GameData.horde_arena_every()
	at += every
	if at <= w.time:
		at = (floorf(w.time / every) + 1.0) * every
	_warned = false
	_fetched = false
	_grace = HOLD
	var us: = Time.get_ticks_usec() - t0
	swaps.append({"from": from, "to": field, "us": us, "time": w.time, "before": before, "after": [w.kills, w.arcade.streak, w.arcade.score]})
	if GameData.has_meta("horde_log") or GameData.has_meta("horde_arena_every"):
		print("DESCENT swap %s -> %s at %.1f s: %.2f ms (next %s at %.0f s)" % [from, field, w.time, us / 1000.0, next_field, at])
	var title: = tr(str(GameData.HORDE_ARENAS.get(field, {}).get("name", field)))
	var sub: = tr("Desciendes por la Biosfera") if next_field != "" else tr("El fondo de la Biosfera")
	w.hud.announce(title, COLOR, sub)
	w.hud.log_line("", title, COLOR, sub)




func _follow(w: World) -> void :
	var was: = _follow_from
	_follow_from = Vector3.INF
	if w.player == null or not w.running:
		return
	for a in w.altars.waiting.duplicate():
		if not is_instance_valid(a.node):
			continue
		var p: Vector3 = w.altars._free_spot(GameData.ALTARS[a.id].has("npc"))
		if p == Vector3.INF:
			a.node.queue_free()
			w.altars.waiting.erase(a)
			continue
		a.pos = Vector3(p.x, w.map.height_at(p), p.z)
		(a.node as Node3D).global_position = a.pos
	var k: Dictionary = w.kafra_walk.kafra
	if not k.is_empty():
		var p: = _near_like(w, k.pos, was)
		if p != Vector3.INF:
			k.pos = p
			if is_instance_valid(k.get("node")):
				(k.node as Node3D).global_position = p
	for pl in w.summons._plants:
		if is_instance_valid(pl.get("v")):
			var p: = _near_like(w, (pl.v as Node3D).position, was)
			if p != Vector3.INF:
				(pl.v as Node3D).position = p
	w.arcade.rift_after(w)





static func _near_like(w: World, pos: Vector3, hero_was: Vector3) -> Vector3:
	var off: = (pos - hero_was) * Vector3(1, 0, 1)
	var d: = clampf(off.length(), 1.5, 14.0)
	var from: = w.player.position
	var want: = from + (off.normalized() if off.length() > 0.01 else Vector3.RIGHT) * d
	if not w.map.is_walkable(want):
		want = w.map.find_point_around(from, d * 0.5, d + 2.0)
	if want == Vector3.INF:
		return want
	return Vector3(want.x, w.map.height_at(want), want.z)




func _free_old() -> void :
	if _old == null:
		return
	if not is_instance_valid(_old):
		_old = null
		return
	var t0: = Time.get_ticks_usec()
	while Time.get_ticks_usec() - t0 < FREE_BUDGET_US:
		var n: Node = _old
		while n.get_child_count() > 0:
			n = n.get_child(n.get_child_count() - 1)
		if n == _old:
			_old.free()
			_old = null
			return
		n.get_parent().remove_child(n)
		n.free()
