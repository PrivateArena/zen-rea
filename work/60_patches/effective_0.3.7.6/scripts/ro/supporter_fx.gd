extends RefCounted









const SKY: = 13.0
const FALL: = 0.2

const SHINE: = 1.1
const SPARKS: = 14

static var _beam_tex: Texture2D
static var _ring_tex: Texture2D
static var _flash_tex: Texture2D



static func beam(parent: Node3D, pos: Vector3, color: Color) -> void :
	if parent == null or not is_instance_valid(parent):
		return
	var root: = Node3D.new()
	parent.add_child(root)
	root.position = pos



	var outer: = _quad(root, _beam_texture(), Vector2(1.6, SKY), Color(color.darkened(0.08), 0.0), BaseMaterial3D.BILLBOARD_FIXED_Y)
	(outer.material_override as StandardMaterial3D).blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	var core: = _quad(root, _beam_texture(), Vector2(0.32, SKY), Color(color.lerp(Color.WHITE, 0.4), 0.0), BaseMaterial3D.BILLBOARD_FIXED_Y)
	for q in [outer, core]:
		q.position.y = SKY * 1.5
		var tw: Tween = (q as Node).create_tween()
		tw.tween_property(q, "position:y", SKY * 0.5, FALL).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_method( func(a: float): _alpha(q, a), 0.0, 1.0, FALL * 0.6)
		tw.tween_interval(0.15)
		tw.tween_method( func(a: float): _alpha(q, a), 1.0, 0.0, SHINE)
		tw.parallel().tween_property(q, "scale:x", 0.25, SHINE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	var land: = root.create_tween()
	land.tween_interval(FALL)
	land.tween_callback( func(): _land(root, color))
	land.tween_interval(SHINE + 0.6)
	land.tween_callback(root.queue_free)


static func _land(root: Node3D, color: Color) -> void :
	if not is_instance_valid(root):
		return
	var flash: = _flat(root, _flash_texture(), 2.6, Color(color.lerp(Color.WHITE, 0.4), 0.95))
	flash.position.y = 0.08
	var ft: = flash.create_tween()
	ft.tween_property(flash, "scale", Vector3.ONE * 1.4, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	ft.parallel().tween_method( func(a: float): _alpha(flash, a), 0.95, 0.0, 0.7)
	var ring: = _flat(root, _ring_texture(), 1.0, Color(color.darkened(0.1), 0.9))
	(ring.material_override as StandardMaterial3D).blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	ring.position.y = 0.1
	var rt: = ring.create_tween()
	rt.tween_property(ring, "scale", Vector3.ONE * 4.2, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	rt.parallel().tween_method( func(a: float): _alpha(ring, a), 0.9, 0.0, 0.8)
	var spark: = RoAssets.effect_tex("lv99_bubble")
	if spark != null:
		for i in SPARKS:
			var s: = _quad(root, spark, Vector2.ONE * randf_range(0.18, 0.3), Color(color.lerp(Color.WHITE, 0.3), 0.95), BaseMaterial3D.BILLBOARD_ENABLED)
			var a: = TAU * float(i) / float(SPARKS) + randf() * 0.3
			var r: = randf_range(0.3, 0.9)
			s.position = Vector3(cos(a) * r * 0.4, 0.15, sin(a) * r * 0.4)
			var to: = Vector3(cos(a) * r, randf_range(1.2, 2.6), sin(a) * r)
			var life: = randf_range(0.8, 1.3)
			var st: = s.create_tween()
			st.tween_property(s, "position", to, life).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			st.parallel().tween_method( func(v: float): _alpha(s, v), 0.95, 0.0, life).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


static func _alpha(mi: MeshInstance3D, a: float) -> void :
	if is_instance_valid(mi):
		var m: = mi.material_override as StandardMaterial3D
		m.albedo_color.a = a


static func _quad(root: Node3D, tex: Texture2D, size: Vector2, col: Color, billboard: int) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var quad: = QuadMesh.new()
	quad.size = size
	mi.mesh = quad
	mi.material_override = _mat(tex, col, billboard)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	return mi


static func _flat(root: Node3D, tex: Texture2D, size: float, col: Color) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var plane: = PlaneMesh.new()
	plane.size = Vector2.ONE * size
	mi.mesh = plane
	var m: = _mat(tex, col, BaseMaterial3D.BILLBOARD_DISABLED)
	m.no_depth_test = true
	m.render_priority = -4
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	return mi


static func _mat(tex: Texture2D, col: Color, billboard: int) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.billboard_mode = billboard
	m.albedo_texture = tex
	m.albedo_color = col
	m.render_priority = GameData.HERO_FX_PRIORITY + 2
	return m




static func _beam_texture() -> Texture2D:
	if _beam_tex == null:
		var w: = 32
		var h: = 256
		var img: = Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in h:

			var v: = (float(y) + 0.5) / float(h)
			var along: = smoothstep(0.0, 0.7, v) * smoothstep(1.0, 0.96, v)
			for x in w:
				var u: = absf((float(x) + 0.5) / float(w) * 2.0 - 1.0)
				img.set_pixel(x, y, Color(1, 1, 1, pow(1.0 - u, 1.6) * along))
		_beam_tex = ImageTexture.create_from_image(img)
	return _beam_tex



static func _ring_texture() -> Texture2D:
	if _ring_tex == null:
		var n: = 96
		var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
		for y in n:
			for x in n:
				var d: = Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
				img.set_pixel(x, y, Color(1, 1, 1, exp( - pow((d - 0.85) / 0.07, 2.0)) * (1.0 if d < 1.0 else 0.0)))
		_ring_tex = ImageTexture.create_from_image(img)
	return _ring_tex



static func _flash_texture() -> Texture2D:
	if _flash_tex == null:
		var n: = 64
		var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
		for y in n:
			for x in n:
				var d: = Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
				img.set_pixel(x, y, Color(1, 1, 1, pow(clampf(1.0 - d, 0.0, 1.0), 1.5)))
		_flash_tex = ImageTexture.create_from_image(img)
	return _flash_tex
