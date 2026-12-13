extends Node3D











const GOLD: = Color(1.0, 0.72, 0.12)
const LIGHT: = Color(1.0, 0.86, 0.35)

const STEP: = 0.34

const GLINTS: = 14
const SPARKS: = 40
const GLINT_LIFE: = 0.9
const SPARK_LIFE: = 1.0

const IDLE_EVERY: = 0.45

var _last: = Vector3.INF
var _glints: Array = []
var _sparks: Array = []
var _gi: = 0
var _si: = 0
var _idle: = 0.0

static var _glint_tex: Texture2D



static func set_on(holder: Node3D, on: bool) -> void :
	if holder == null or not is_instance_valid(holder):
		return
	var had: Node = holder.get_node_or_null("GoldTrail")
	if on and had == null:
		var t = load("res://scripts/ro/gold_trail.gd").new()
		t.name = "GoldTrail"
		holder.add_child(t)
	elif not on and had != null:
		holder.remove_child(had)
		had.queue_free()


func _ready() -> void :
	for i in GLINTS:
		var mi: = _piece(_glint_texture(), Vector2.ONE * 0.85, false)
		_glints.append({"node": mi, "t": 1.0})
	for i in SPARKS:
		var mi: = _piece(_glint_texture(), Vector2.ONE * 0.24, true)
		_sparks.append({"node": mi, "t": 1.0, "v": Vector3.ZERO, "gold": i % 3 != 0})


func _piece(tex: Texture2D, size: Vector2, billboard: bool) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_texture = tex
	if billboard:
		var quad: = QuadMesh.new()
		quad.size = size
		mi.mesh = quad
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.render_priority = GameData.HERO_FX_PRIORITY
	else:
		var plane: = PlaneMesh.new()
		plane.size = size
		mi.mesh = plane
		m.no_depth_test = true
		m.render_priority = -6
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.top_level = true
	mi.visible = false
	add_child(mi)
	return mi


func _process(dt: float) -> void :
	var holder: = get_parent() as Node3D
	if holder == null:
		return
	var at: = holder.global_position
	if _last == Vector3.INF:
		_last = at
	var moved: = Vector2(at.x - _last.x, at.z - _last.z).length()
	if moved > 3.0:

		_last = at
	elif moved >= STEP:
		var steps: = mini(3, int(moved / STEP))
		for j in steps:
			_step(_last.lerp(at, float(j + 1) / float(steps)))
		_last = at
		_idle = IDLE_EVERY
	else:
		_idle -= dt
		if _idle <= 0.0:
			_idle = IDLE_EVERY
			_spark(at + Vector3(randf_range(-0.35, 0.35), 0.1, randf_range(-0.35, 0.35)))
	for g in _glints:
		if g.t >= 1.0:
			continue
		g.t = minf(1.0, g.t + dt / GLINT_LIFE)
		var n: MeshInstance3D = g.node
		n.visible = g.t < 1.0
		n.scale = Vector3.ONE * (0.7 + 0.5 * g.t)
		(n.material_override as StandardMaterial3D).albedo_color = Color(GOLD, 0.9 * (1.0 - g.t) * minf(1.0, g.t * 8.0))
	for s in _sparks:
		if s.t >= 1.0:
			continue
		s.t = minf(1.0, s.t + dt / SPARK_LIFE)
		var n: MeshInstance3D = s.node
		n.visible = s.t < 1.0
		s.v.y -= 0.6 * dt
		n.global_position += s.v * dt
		var c: Color = GOLD if s.gold else LIGHT
		(n.material_override as StandardMaterial3D).albedo_color = Color(c, sin(s.t * PI) * 0.95)



func _step(p: Vector3) -> void :
	var g: Dictionary = _glints[_gi]
	_gi = (_gi + 1) % _glints.size()
	g.t = 0.0
	var n: MeshInstance3D = g.node
	n.global_position = Vector3(p.x, p.y + 0.07, p.z)
	n.rotation.y = randf() * TAU
	n.visible = true
	for i in 3:
		_spark(p + Vector3(randf_range(-0.25, 0.25), 0.12, randf_range(-0.25, 0.25)))


func _spark(p: Vector3) -> void :
	var s: Dictionary = _sparks[_si]
	_si = (_si + 1) % _sparks.size()
	s.t = 0.0
	s.v = Vector3(randf_range(-0.25, 0.25), randf_range(0.9, 1.5), randf_range(-0.25, 0.25))
	var n: MeshInstance3D = s.node
	n.global_position = p
	n.visible = true



static func _glint_texture() -> Texture2D:
	if _glint_tex == null:
		var n: = 64
		var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
		for y in n:
			for x in n:
				var p: = Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5) / (n * 0.5)
				var d: = p.length()
				var a: = pow(clampf(1.0 - d, 0.0, 1.0), 2.0) * 0.8

				var arm: = maxf(clampf(1.0 - absf(p.x) / 0.06, 0.0, 1.0), clampf(1.0 - absf(p.y) / 0.06, 0.0, 1.0))
				a = maxf(a, arm * clampf(1.0 - d, 0.0, 1.0))
				img.set_pixel(x, y, Color(1, 1, 1, clampf(a, 0.0, 1.0)))
		_glint_tex = ImageTexture.create_from_image(img)
	return _glint_tex
