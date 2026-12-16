extends RefCounted



















const CELL: = 2.0
const SEP_CELL: = 1.0

const SEP_MAX_TOUCH: = 6

const BITS: = 12
const MASK: = (1 << BITS) - 1

const OFF: = 16384
const ROW: = 32768

var world: World

var mobs: Array[Enemy] = []
var px: = PackedFloat32Array()
var pz: = PackedFloat32Array()
var pr: = PackedFloat32Array()


var cells: = {}
var order: = PackedInt32Array()
var sep_cells: = {}
var sep_order: = PackedInt32Array()

var big: Array[Enemy] = []

var max_radius: = 0.4
var _keys: = PackedInt64Array()
var _sep_keys: = PackedInt64Array()





const Native: = preload("res://scripts/core/native.gd")
var native: Object = null
var _native_on: = false

var _index: = {}


var _mobs_native: = false

var _can_mark: = false


func _init(p_world: World) -> void :
	world = p_world
	native = Native.make("GridNative")


static func key(x: int, z: int) -> int:
	return (x + OFF) * ROW + (z + OFF)


func clear() -> void :
	mobs.clear()




	if _mobs_native and native != null:
		native.rebuild_mobs([], SEP_CELL)
	cells.clear()
	sep_cells.clear()
	big.clear()
	px.clear()
	pz.clear()
	pr.clear()
	order.clear()
	sep_order.clear()





func gone(e: Enemy) -> void :
	if _mobs_native and _can_mark and is_instance_valid(e):
		native.mark_off(e.get_instance_id())


func rebuild(list: Array[Enemy]) -> void :
	mobs = list.duplicate()
	_native_on = native != null and not GameData.has_meta("native_off")



	_mobs_native = _native_on and native.has_method("rebuild_mobs") and not GameData.has_meta("grid_mobs_off")
	if _mobs_native:
		_can_mark = native.has_method("mark_off") and not GameData.has_meta("grid_mark_off")

		native.rebuild_mobs(mobs, SEP_CELL, Enemy._store if not GameData.has_meta("grid_store_off") else null)
		return
	var n: = mobs.size()
	px.resize(n)
	pz.resize(n)
	pr.resize(n)
	_keys.resize(n)
	_sep_keys.resize(n)
	big.clear()
	var top: = 0.0
	var ns: = 0
	for i in n:
		var e: Enemy = mobs[i]
		var p: = e.position
		var r: = e.radius
		px[i] = p.x
		pz[i] = p.z
		pr[i] = r
		_keys[i] = (((floori(p.x / CELL) + OFF) * ROW + floori(p.z / CELL) + OFF) << BITS) | i
		if e.is_boss:
			big.append(e)
			continue
		_sep_keys[ns] = (((floori(p.x / SEP_CELL) + OFF) * ROW + floori(p.z / SEP_CELL) + OFF) << BITS) | i
		ns += 1
		if r > top:
			top = r
	max_radius = top
	_sep_keys.resize(ns)
	_keys.sort()
	_sep_keys.sort()
	order = _runs(_keys, cells)
	sep_order = _runs(_sep_keys, sep_cells)
	_native_on = native != null and not GameData.has_meta("native_off")
	if _native_on:
		var props: = PackedByteArray()
		props.resize(n)
		var ids: = PackedInt64Array()
		ids.resize(n)
		_index.clear()
		for i in n:
			var e: Enemy = mobs[i]
			var id: = e.get_instance_id()
			ids[i] = id
			_index[id] = i
			if e.prop != "":
				props[i] = 1
		var py: = PackedFloat32Array()
		py.resize(n)
		for i in n:
			py[i] = mobs[i].position.y
		native.rebuild(px, py, pz, pr, PackedByteArray(), props)
		native.set_ids(ids)




static func _runs(keys: PackedInt64Array, into: Dictionary) -> PackedInt32Array:
	into.clear()
	var n: = keys.size()
	var idx: = PackedInt32Array()
	idx.resize(n)
	var last: = -1
	var start: = 0
	for j in n:
		var k: = keys[j]
		idx[j] = k & MASK
		var c: = k >> BITS
		if c != last:
			if last != -1:
				into[last] = Vector2i(start, j)
			last = c
			start = j
	if last != -1:
		into[last] = Vector2i(start, n)
	return idx










func _runs_in(cx: int, cz: int, r: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if (2 * r + 1) * (2 * r + 1) > cells.size():
		var x0: = cx - r + OFF
		var x1: = cx + r + OFF
		var z0: = cz - r + OFF
		var z1: = cz + r + OFF
		for k: int in cells:
			var z: = k % ROW
			if z < z0 or z > z1:
				continue
			var x: = k / ROW
			if x < x0:
				continue
			if x > x1:
				break
			out.append(cells[k])
		return out
	for x in range(cx - r, cx + r + 1):
		var kx: = (x + OFF) * ROW + OFF
		for z in range(cz - r, cz + r + 1):
			var run = cells.get(kx + z)
			if run != null:
				out.append(run)
	return out


func in_radius(center: Vector3, radius: float) -> Array[Enemy]:
	var out: Array[Enemy] = []


	if _native_on and world._core_on and not GameData.has_meta("grid_list_off"):
		out.assign(world._core.enemies_in_radius(center, radius))
		return out
	var walled: = world.morroc != null and world.morroc.fighting()
	if _native_on:
		for i: int in native.in_radius(center, radius):
			if i >= mobs.size():
				continue
			var e: Enemy = mobs[i]
			if is_instance_valid(e) and not e.dead and not (walled and world.morroc.walled(e)):
				out.append(e)
		return out
	var r: = ceili(radius / CELL)
	var cx: = floori(center.x / CELL)
	var cz: = floori(center.z / CELL)
	for run: Vector2i in _runs_in(cx, cz, r):
		for j in range(run.x, run.y):
			var e: Enemy = mobs[order[j]]


			if not is_instance_valid(e) or e.dead:
				continue
			var ep: = e.position
			var dx: = ep.x - center.x
			var dz: = ep.z - center.z
			var rr: = radius + e.radius
			if dx * dx + dz * dz <= rr * rr:
				if walled and world.morroc.walled(e):
					continue
				out.append(e)
	return out





func nearest_unhit(center: Vector3, radius: float, from: Enemy, hit: Dictionary, spread_after: float) -> Enemy:
	if _native_on:
		return _nearest_unhit_native(center, radius, from, hit, spread_after)
	var best: Enemy = null
	var best_d: = INF
	var walled: = world.morroc != null and world.morroc.fighting()
	for run: Vector2i in _runs_in(floori(center.x / CELL), floori(center.z / CELL), ceili(radius / CELL)):
		for j in range(run.x, run.y):
			var e: Enemy = mobs[order[j]]
			if not is_instance_valid(e) or e.dead:
				continue
			var ep: = e.position
			var d: = center.distance_squared_to(ep)

			if d >= best_d:
				continue
			var dx: = ep.x - center.x
			var dz: = ep.z - center.z
			var rr: = radius + e.radius
			if dx * dx + dz * dz > rr * rr or e == from or hit.has(e):
				continue
			if spread_after > - INF and float(e.get_meta("spread_at", - INF)) > spread_after:
				continue
			if walled and world.morroc.walled(e):
				continue
			best_d = d
			best = e
	return best









func nearest_unhit_reaches(center: Vector3, reaches: Array, from: Enemy, hit: Dictionary, spread_after: float, 
		spread_ids: = PackedInt64Array()) -> Enemy:
	if not (_native_on and _mobs_native):
		for r: float in reaches:
			var e: = nearest_unhit(center, r, from, hit, spread_after)
			if e != null:
				return e
		return null
	var ids: = _hit_ids(hit)
	ids.append_array(spread_ids)
	for r: float in reaches:
		var e: = _nearest_unhit_native(center, r, from, hit, spread_after, ids)
		if e != null:
			return e
	return null


func _hit_ids(hit: Dictionary) -> PackedInt64Array:
	var hit_ids: = PackedInt64Array()






	for o in hit.keys():
		if is_instance_valid(o):
			hit_ids.append(o.get_instance_id())
	return hit_ids


func _nearest_unhit_native(center: Vector3, radius: float, from: Enemy, hit: Dictionary, spread_after: float, ids: = PackedInt64Array()) -> Enemy:
	if _mobs_native:

		var hit_ids: = ids.duplicate() if not ids.is_empty() or hit.is_empty() else _hit_ids(hit)
		var w: = world.morroc != null and world.morroc.fighting()
		var own_id: = from.get_instance_id() if is_instance_valid(from) else 0
		var masked: = {}
		while true:
			var i: int = native.nearest_unhit_ids(center, radius, own_id, hit_ids)


			if i < 0 or i >= mobs.size():
				return null
			var e: Enemy = mobs[i]
			if is_instance_valid(e) and not e.dead and e != from and not hit.has(e)\
			and not (spread_after > - INF and float(e.get_meta("spread_at", - INF)) > spread_after)\
			and not (w and world.morroc.walled(e)):
				return e


			var id: int = native.id_at(i)
			if id == 0 or masked.has(id) or masked.size() > 256:
				return null
			masked[id] = true
			hit_ids.append(id)
		return null
	var mask: = PackedByteArray()
	mask.resize(mobs.size())

	for o in hit.keys():
		var i = _index.get(o.get_instance_id() if is_instance_valid(o) else 0)
		if i != null:
			mask[i] = 1
	var walled: = world.morroc != null and world.morroc.fighting()
	var own: = int(_index.get(from.get_instance_id(), -1)) if is_instance_valid(from) else -1

	while true:
		var i: int = native.nearest_unhit(center, radius, own, mask)
		if i < 0 or i >= mobs.size() or mask[i] == 1:
			return null
		var e: Enemy = mobs[i]
		if is_instance_valid(e) and not e.dead and e != from and not hit.has(e) and not (spread_after > - INF and float(e.get_meta("spread_at", - INF)) > spread_after) and not (walled and world.morroc.walled(e)):
			return e
		mask[i] = 1
	return null




func nearest(center: Vector3, max_range: float, count: int) -> Array[Enemy]:
	var best: Array[Enemy] = []
	var best_d: = PackedFloat32Array()
	if count <= 0:
		return best
	var boss: Enemy = world.boss
	var boss_in: = false
	var walled: = world.morroc != null and world.morroc.fighting()
	if _native_on:

		for i: int in native.nearest(center, max_range, count + 4):
			if i >= mobs.size():
				continue
			var e: Enemy = mobs[i]
			if is_instance_valid(e) and not e.dead and not (walled and world.morroc.walled(e)):
				if best.size() < count:
					best.append(e)
		if is_instance_valid(boss) and not boss.dead and boss.prop == "":
			var bp: = boss.position
			var dx: = bp.x - center.x
			var dz: = bp.z - center.z
			var rr: = max_range + boss.radius
			boss_in = dx * dx + dz * dz <= rr * rr and not (walled and world.morroc.walled(boss))
		if boss_in and boss.position.distance_to(center) < max_range * 0.5:
			best.erase(boss)
			best.push_front(boss)
			if best.size() > count:
				best.resize(count)
		return best
	var r: = ceili(max_range / CELL)
	var cx: = floori(center.x / CELL)
	var cz: = floori(center.z / CELL)
	for run: Vector2i in _runs_in(cx, cz, r):
		for j in range(run.x, run.y):
			var e: Enemy = mobs[order[j]]


			if not is_instance_valid(e) or e.dead or e.prop != "":
				continue
			var ep: = e.position
			var dx: = ep.x - center.x
			var dz: = ep.z - center.z
			var rr: = max_range + e.radius
			if dx * dx + dz * dz > rr * rr:
				continue
			if walled and world.morroc.walled(e):
				continue
			if e == boss:
				boss_in = true
			var d: = ep.distance_squared_to(center)
			var n: = best.size()
			if n >= count and d >= best_d[n - 1]:
				continue
			var at: = n
			while at > 0 and best_d[at - 1] > d:
				at -= 1
			best.insert(at, e)
			best_d.insert(at, d)
			if best.size() > count:
				best.resize(count)
				best_d.resize(count)



	if boss_in and boss.position.distance_to(center) < max_range * 0.5:
		best.erase(boss)
		best.push_front(boss)
		if best.size() > count:
			best.resize(count)
	return best



func any_near(center: Vector3, radius: float) -> bool:
	if _mobs_native:
		for e in in_radius(center, radius):
			if e.prop == "":
				return true
		return false
	var r: = ceili(radius / CELL)
	var cx: = floori(center.x / CELL)
	var cz: = floori(center.z / CELL)
	for run: Vector2i in _runs_in(cx, cz, r):
		for j in range(run.x, run.y):
			var e: Enemy = mobs[order[j]]
			if not is_instance_valid(e) or e.dead or e.prop != "":
				continue
			var ep: = e.position
			var dx: = ep.x - center.x
			var dz: = ep.z - center.z
			var rr: = radius + e.radius
			if dx * dx + dz * dz <= rr * rr:
				return true
	return false







func push_of(e: Enemy, ex: float, ez: float, er: float) -> Vector3:
	if _mobs_native:
		return native.push_of(e.get_instance_id(), ex, ez, er)
	var push_x: = 0.0
	var push_z: = 0.0
	for o in big:
		if o == e:
			continue
		var op: = o.position
		var dx: = ex - op.x
		var dz: = ez - op.z
		var min_d: = er + o.radius
		var l2: = dx * dx + dz * dz
		if l2 < min_d * min_d and l2 > 1e-06:
			var l: = sqrt(l2)
			var k: = (min_d - l) / (min_d * l)
			push_x += dx * k
			push_z += dz * k
	var touching: = 0

	var reach: = er + max_radius
	for x in range(floori((ex - reach) / SEP_CELL), floori((ex + reach) / SEP_CELL) + 1):
		var kx: = (x + OFF) * ROW + OFF
		for z in range(floori((ez - reach) / SEP_CELL), floori((ez + reach) / SEP_CELL) + 1):
			var run = sep_cells.get(kx + z)
			if run == null:
				continue
			for j in range(run.x, run.y):
				var i: = sep_order[j]
				var dx: = ex - px[i]
				var dz: = ez - pz[i]
				var min_d: = er + pr[i]
				var l2: = dx * dx + dz * dz
				if l2 < min_d * min_d and l2 > 1e-06 and mobs[i] != e:
					var l: = sqrt(l2)
					var k: = (min_d - l) / (min_d * l)
					push_x += dx * k
					push_z += dz * k
					touching += 1
					if touching >= SEP_MAX_TOUCH:
						return Vector3(push_x, 0.0, push_z)
	return Vector3(push_x, 0.0, push_z)
