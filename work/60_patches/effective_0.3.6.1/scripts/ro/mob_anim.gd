class_name MobAnim
extends RefCounted




signal finished

var ro: RoSprite

var node: Node3D


var _delays: = PackedFloat32Array()
var _counts: = PackedInt32Array()
var _last: = 0
var b_base_action: = 0
var base_action: int:
	get:
		return _astore.gi(_as, 0) if _as >= 0 else b_base_action
	set(v):
		if _as >= 0:
			_astore.si(_as, 0, int(v))
		else:
			b_base_action = v

var b_dir: = 0
var dir: int:
	get:
		return _astore.gi(_as, 1) if _as >= 0 else b_dir
	set(v):
		if _as >= 0:
			_astore.si(_as, 1, int(v))
		else:
			b_dir = v
var b_face: = Vector3.ZERO
var _face: Vector3:
	get:
		return _astore.gface(_as) if _as >= 0 else b_face
	set(v):
		if _as >= 0:
			_astore.sface(_as, v)
		else:
			b_face = v
var b_face_dir: = -1
var _face_dir: int:
	get:
		return _astore.gi(_as, 2) if _as >= 0 else b_face_dir
	set(v):
		if _as >= 0:
			_astore.si(_as, 2, int(v))
		else:
			b_face_dir = v
var b_frame: = 0
var frame: int:
	get:
		return _astore.gi(_as, 3) if _as >= 0 else b_frame
	set(v):
		if _as >= 0:
			_astore.si(_as, 3, int(v))
		else:
			b_frame = v
var b_speed_scale: = 1.0
var speed_scale: float:
	get:
		return _astore.gf(_as, 0) if _as >= 0 else b_speed_scale
	set(v):
		if _as >= 0:
			_astore.sf(_as, 0, float(v))
		else:
			b_speed_scale = v

var b_alpha: = 1.0
var alpha: float:
	get:
		return _astore.gf(_as, 1) if _as >= 0 else b_alpha
	set(v):
		if _as >= 0:
			_astore.sf(_as, 1, float(v))
		else:
			b_alpha = v
var b_flash_time: = 0.0
var flash_time: float:
	get:
		return _astore.gf(_as, 2) if _as >= 0 else b_flash_time
	set(v):
		if _as >= 0:
			_astore.sf(_as, 2, float(v))
		else:
			b_flash_time = v

var b_tint: = 0.0
var tint: float:
	get:
		return _astore.gf(_as, 3) if _as >= 0 else b_tint
	set(v):
		if _as >= 0:
			_astore.sf(_as, 3, float(v))
		else:
			b_tint = v


var b_look: = 0.0
var look: float:
	get:
		return _astore.gf(_as, 4) if _as >= 0 else b_look
	set(v):
		if _as >= 0:
			_astore.sf(_as, 4, float(v))
		else:
			b_look = v
var b_grow: = 1.0
var grow: float:
	get:
		return _astore.gf(_as, 5) if _as >= 0 else b_grow
	set(v):
		if _as >= 0:
			_astore.sf(_as, 5, float(v))
		else:
			b_grow = v

var b_size: = 1.0
var size: float:
	get:
		return _astore.gf(_as, 6) if _as >= 0 else b_size
	set(v):
		if _as >= 0:
			_astore.sf(_as, 6, float(v))
		else:
			b_size = v
var b_shrink: = 0.0
var shrink: float:
	get:
		return _astore.gf(_as, 7) if _as >= 0 else b_shrink
	set(v):
		if _as >= 0:
			_astore.sf(_as, 7, float(v))
		else:
			b_shrink = v
var b_time: = 0.0
var _time: float:
	get:
		return _astore.gf(_as, 8) if _as >= 0 else b_time
	set(v):
		if _as >= 0:
			_astore.sf(_as, 8, float(v))
		else:
			b_time = v
var b_loop: = true
var _loop: bool:
	get:
		return _astore.gi(_as, 4) != 0 if _as >= 0 else b_loop
	set(v):
		if _as >= 0:
			_astore.si(_as, 4, 1 if v else 0)
		else:
			b_loop = v
var b_done: = false
var _done: bool:
	get:
		return _astore.gi(_as, 5) != 0 if _as >= 0 else b_done
	set(v):
		if _as >= 0:
			_astore.si(_as, 5, 1 if v else 0)
		else:
			b_done = v




static var _astore: Object = null
var _as: = -1


func _store_in() -> void :
	if _astore != null and _as < 0:
		_as = int(_astore.add(self))


func _store_out(keep: = true) -> void :
	if _as < 0:
		return

	if not keep:
		_astore.remove(_as)
		_as = -1
		return
	b_speed_scale = _astore.gf(_as, 0)
	b_alpha = _astore.gf(_as, 1)
	b_flash_time = _astore.gf(_as, 2)
	b_tint = _astore.gf(_as, 3)
	b_look = _astore.gf(_as, 4)
	b_grow = _astore.gf(_as, 5)
	b_size = _astore.gf(_as, 6)
	b_shrink = _astore.gf(_as, 7)
	b_time = _astore.gf(_as, 8)
	b_base_action = _astore.gi(_as, 0)
	b_dir = _astore.gi(_as, 1)
	b_face_dir = _astore.gi(_as, 2)
	b_frame = _astore.gi(_as, 3)
	b_loop = _astore.gi(_as, 4) != 0
	b_done = _astore.gi(_as, 5) != 0
	b_face = _astore.gface(_as)
	_astore.remove(_as)
	_as = -1


func _notification(what: int) -> void :
	if what == NOTIFICATION_PREDELETE and _as >= 0 and _astore != null:
		_astore.remove(_as)
		_as = -1


func _init(p_ro: RoSprite, delays: = PackedFloat32Array(), counts: = PackedInt32Array()) -> void :
	ro = p_ro
	if delays.is_empty():
		var t: = tables(p_ro)
		delays = t[0]
		counts = t[1]
	_delays = delays
	_counts = counts
	_last = mini(delays.size(), counts.size()) - 1




static func tables(p_ro: RoSprite) -> Array:
	var delays: = PackedFloat32Array()
	var counts: = PackedInt32Array()
	for a in maxi(1, p_ro.action_count()):
		delays.append(p_ro.frame_delay(a))
		counts.append(p_ro.frame_count(a))
	return [delays, counts]


func play(base: int, loop: = true, restart: = false) -> void :
	if base == base_action and not restart and not _done:
		return
	base_action = base
	_loop = loop
	_done = false
	frame = 0
	_time = 0.0


func face(v: Vector3) -> void :
	if v.length_squared() < 0.0001:
		return


	dir = posmod(roundi(atan2( - v.x, v.z) / (PI / 4.0)), 8)
	_face = Vector3(v.x, 0.0, v.z)
	_face_dir = dir


func flash() -> void :
	flash_time = 0.12


func height() -> float:
	return ro.origin.y * GameData.PIXEL_SIZE


func action() -> int:
	return base_action * RoSprite.DIRS + (dir if RoVisual.view_yaw == 0.0 else RoVisual.view_dir(dir, _face, _face_dir))


func advance(delta: float) -> void :
	flash_time -= delta
	if shrink > 0.0 or size < 1.0:
		shrink -= delta
		size = move_toward(size, GameData.SHRINK_SIZE if shrink > 0.0 else 1.0, delta * 3.0)
	if _done:
		return
	_time += delta * speed_scale
	var a: = clampi(action(), 0, _last)
	var delay: = _delays[a]
	while _time >= delay:
		_time -= delay
		frame += 1
		if frame >= _counts[a]:
			if _loop:
				frame = 0
			else:
				frame = _counts[a] - 1
				_done = true
				finished.emit()
				return





func write(buf: PackedFloat32Array, o: int, delta: float, lift: Vector3, starts: PackedInt32Array, cells: PackedFloat32Array) -> void :

	flash_time -= delta
	if shrink > 0.0 or size < 1.0:
		shrink -= delta
		size = move_toward(size, GameData.SHRINK_SIZE if shrink > 0.0 else 1.0, delta * 3.0)
	var a: = base_action * RoSprite.DIRS + (dir if RoVisual.view_yaw == 0.0 else RoVisual.view_dir(dir, _face, _face_dir))
	if not _done:
		_time += delta * speed_scale
		var k: = clampi(a, 0, _last)
		var delay: = _delays[k]
		while _time >= delay:
			_time -= delay
			frame += 1
			if frame >= _counts[k]:
				if _loop:
					frame = 0
				else:
					frame = _counts[k] - 1
					_done = true
					finished.emit()
					break
	a = mini(a, starts.size() - 1)
	var pos: = node.position
	buf[o] = size * grow
	buf[o + 3] = pos.x + lift.x
	buf[o + 7] = pos.y + lift.y
	buf[o + 11] = pos.z + lift.z
	buf[o + 12] = cells[mini(starts[a] + frame, cells.size() - 1)]
	buf[o + 13] = look + 1.0 if flash_time > 0.0 else look
	buf[o + 14] = alpha
	buf[o + 15] = tint
