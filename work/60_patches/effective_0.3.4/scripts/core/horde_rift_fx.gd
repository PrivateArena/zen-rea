extends Node


















const COLOR: = Color(0.38, 1.0, 0.78)

const DISSOLVE: = 0.16

const WIPE: = 0.48

const CLOSE: = 0.6

const LEAN: = 0.085
const LEAN_IN: = 0.22
const LEAN_OUT: = 0.45


const REACH_FROM: = 3.2
const REACH_TO: = 8.5
const OPEN_FROM: = 0.16
const OPEN_TO: = 0.42
const VIGNETTE: = 0.5

var world: World

var left: = 10.0
var total: = 10.0

var _rift: MeshInstance3D
var _rift_mat: ShaderMaterial
var _motes: CPUParticles3D
var _layer: CanvasLayer
var _shot: TextureRect
var _shot_mat: ShaderMaterial
var _vignette: ColorRect
var _vig_mat: ShaderMaterial
var _view: SubViewport
var _view_cam: Camera3D


var _phase: = "count"
var _t: = 0.0
var _swap_cb: = Callable()
var _done_cb: = Callable()
var _fov: = -1.0
var _cam: Camera3D
var _lean_t: = -1.0
var _vig: = 0.0
var _vig_from: = 0.0
var _open: = 0.0
var _calm: = false


static var _rift_shader: Shader
static var _wipe_shader: Shader
static var _vig_shader: Shader




func open(w: World, p_left: float) -> void :
	world = w
	left = p_left
	total = maxf(1.0, p_left)
	_calm = bool(Save.setting("no_flash", false))
	w.run_root.add_child(self)
	_rift = MeshInstance3D.new()
	var plane: = PlaneMesh.new()
	plane.size = Vector2(2.0, 2.0)
	_rift.mesh = plane
	_rift_mat = ShaderMaterial.new()
	_rift_mat.shader = rift_shader()
	_rift_mat.set_shader_parameter("tint", COLOR)



	_rift_mat.render_priority = 2
	_rift.material_override = _rift_mat
	_rift.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.run_root.add_child(_rift)
	_rift.global_position = _ground(w.player.global_position)
	_motes = _mote_emitter(_mote_amount(48))
	if _motes != null:
		w.run_root.add_child(_motes)
	_layer = CanvasLayer.new()
	_layer.layer = maxi(0, w.hud.layer - 1)
	add_child(_layer)
	_shot = TextureRect.new()
	_shot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shot.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shot.stretch_mode = TextureRect.STRETCH_SCALE
	_shot_mat = ShaderMaterial.new()
	_shot_mat.shader = wipe_shader()
	_shot_mat.set_shader_parameter("tint", COLOR)
	_shot_mat.set_shader_parameter("glow", 0.45 if _calm else 1.0)
	_shot.material = _shot_mat
	_shot.visible = false
	_layer.add_child(_shot)

	_vignette = ColorRect.new()
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vig_mat = ShaderMaterial.new()
	_vig_mat.shader = vignette_shader()
	_vignette.material = _vig_mat
	_layer.add_child(_vignette)
	_view = SubViewport.new()
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_view.world_3d = w.get_viewport().find_world_3d()
	_view.transparent_bg = false
	_view.audio_listener_enable_3d = false
	_view.gui_disable_input = true
	_view.handle_input_locally = false
	_view_cam = Camera3D.new()
	_view.add_child(_view_cam)
	add_child(_view)
	w.play_sound("portal_open", 0.0, -2.0)
	_update_count(0.0)





func go(swap: Callable, done: Callable) -> void :
	_swap_cb = swap
	_done_cb = done
	_phase = "dissolve"
	_t = 0.0
	var w: = world
	w.play_sound("portal", 0.0, -2.0)
	_cam = w.camera
	if _cam != null:
		_fov = _cam.fov
		_lean_t = 0.0
	_dissolve(w)
	if _motes != null:
		_motes.emitting = false


func _process(delta: float) -> void :
	if world == null or not is_instance_valid(world) or world.player == null:
		return
	_t += delta
	_lean(delta)
	match _phase:
		"count":
			_update_count(delta)
		"dissolve":
			_update_count(delta)
			_rift_mat.set_shader_parameter("flare", clampf(_t / DISSOLVE, 0.0, 1.0))
			if _t >= DISSOLVE:
				_snapshot()
		"shot":


			_phase = "wipe"
			_t = 0.0
			if _swap_cb.is_valid():
				_swap_cb.call()
			_vig_from = _vig
			var h: = world.player.global_position
			_rift.global_position = _ground(h)
			_shot.visible = _shot.texture != null
			_update_wipe()
		"wipe":
			_update_wipe()
			_vig = _vig_from * (1.0 - clampf(_t / WIPE, 0.0, 1.0))
			_vig_mat.set_shader_parameter("amount", _vig)
			if _t >= WIPE:
				_phase = "close"
				_t = 0.0
				_shot.visible = false
				_shot.texture = null
				_view.queue_free()
				_view = null
				_vignette.visible = false
				if _done_cb.is_valid():
					_done_cb.call()
		"close":
			var k: = clampf(_t / CLOSE, 0.0, 1.0)
			_rift.global_position = _ground(world.player.global_position)
			var s: = k * k * (3.0 - 2.0 * k)
			_rift_mat.set_shader_parameter("open", lerpf(OPEN_TO, 0.03, s))
			_rift_mat.set_shader_parameter("alpha", 1.0 - k * k * k)
			_rift_mat.set_shader_parameter("flare", 1.0 - s)
			_rift_mat.set_shader_parameter("cracks", 1.0 - k)
			if _t >= CLOSE and _lean_t < 0.0:
				queue_free()



func _update_count(delta: float) -> void :
	var p: = clampf(1.0 - left / total, 0.0, 1.0)
	var e: = 1.0 - pow(1.0 - p, 2.2)
	var reach: = lerpf(REACH_FROM, REACH_TO, e)
	var h: = _ground(world.player.global_position)
	_rift.global_position = h if delta <= 0.0 else _rift.global_position.lerp(h, 1.0 - exp( - delta * 7.0))
	_rift.scale = Vector3(reach, 1.0, reach)
	_open = lerpf(OPEN_FROM, OPEN_TO, e)
	_rift_mat.set_shader_parameter("open", _open)
	_rift_mat.set_shader_parameter("cracks", clampf(p * 1.6, 0.15, 1.0))
	_rift_mat.set_shader_parameter("charge", clampf(1.0 - left / 3.0, 0.0, 1.0))
	_rift_mat.set_shader_parameter("alpha", clampf(_t / 0.6, 0.0, 1.0) if _phase == "count" else 1.0)
	if _motes != null:
		var r: = reach * _open
		_motes.global_position = _rift.global_position
		_motes.emission_ring_radius = r * 1.7
		_motes.emission_ring_inner_radius = r * 0.85
	_vig = VIGNETTE * clampf(p * 1.4, 0.0, 1.0)
	_vig_mat.set_shader_parameter("amount", _vig)
	_vig_mat.set_shader_parameter("aspect", _aspect())




func _lean(delta: float) -> void :
	if _lean_t < 0.0 or _cam == null or not is_instance_valid(_cam):
		return
	_lean_t += delta
	var k: = 0.0
	if _lean_t < LEAN_IN:
		var u: = _lean_t / LEAN_IN
		k = 1.0 - (1.0 - u) * (1.0 - u)
	else:
		var u: = clampf((_lean_t - LEAN_IN) / LEAN_OUT, 0.0, 1.0)
		k = 1.0 - u * u * (3.0 - 2.0 * u)
	_cam.fov = _fov * (1.0 - LEAN * k)
	if _lean_t >= LEAN_IN + LEAN_OUT:
		_cam.fov = _fov
		_lean_t = -1.0





func _dissolve(w: World) -> void :
	var hero: = w.player.global_position
	var cells: = {}
	for e in w.enemies:
		if not is_instance_valid(e) or e.dead:
			continue
		var p: Vector3 = e.global_position
		if absf(p.x - hero.x) > 34.0 or absf(p.z - hero.z) > 26.0:
			continue
		var c: = Vector2i(floori(p.x / 2.5), floori(p.z / 2.5))
		var cell = cells.get(c)
		if cell == null:
			cells[c] = [p, 1]
		else:
			cell[0] += p
			cell[1] += 1
	var list: Array = cells.values()
	list.sort_custom( func(a, b): return a[1] > b[1])
	var points: = PackedVector3Array()
	var n: = 0
	for cell in list:
		var at: Vector3 = cell[0] / float(cell[1])
		for i in mini(2 + int(cell[1]), 8):
			points.append(at + Vector3(randf_range(-0.9, 0.9), randf_range(0.2, 1.4), randf_range(-0.9, 0.9)))


		if n < 6 and Vfx.quality < 2:
			Vfx.ring(w.fx_root, at + Vector3(0, 0.3, 0), clampf(0.9 + 0.25 * float(cell[1]), 1.0, 3.0), Color(COLOR, 0.7), 0.45)
		n += 1
		if points.size() >= 200:
			break
	w.clear_battlefield()

	Vfx.ring(w.fx_root, _rift.global_position, REACH_TO * 1.1, COLOR, 0.5)
	if points.is_empty():
		return
	var burst: = _mote_emitter(_mote_amount(clampi(points.size() * 2, 32, 320)), true)
	if burst == null:
		return
	burst.emission_shape = CPUParticles3D.EMISSION_SHAPE_POINTS
	burst.emission_points = points
	w.run_root.add_child(burst)
	burst.global_position = Vector3.ZERO
	burst.emitting = true
	burst.finished.connect(burst.queue_free)




func _snapshot() -> void :
	_phase = "shot"
	var root: = world.get_viewport()
	var cam: = world.camera

	if cam == null or DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MINIMIZED:
		return
	var size: = Vector2i(root.get_visible_rect().size)
	if root is Window:
		size = (root as Window).size
	size = Vector2i(clampi(size.x, 64, 2560), clampi(size.y, 64, 1600))
	_view.size = size
	_view.msaa_3d = root.msaa_3d
	_view.screen_space_aa = root.screen_space_aa
	_view.scaling_3d_mode = root.scaling_3d_mode
	_view.scaling_3d_scale = root.scaling_3d_scale
	_view.use_debanding = root.use_debanding
	_view_cam.global_transform = cam.global_transform
	_view_cam.fov = cam.fov
	_view_cam.near = cam.near
	_view_cam.far = cam.far
	_view_cam.cull_mask = cam.cull_mask
	_view_cam.environment = cam.environment
	_view_cam.attributes = cam.attributes
	_view_cam.current = true
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	_shot.texture = _view.get_texture()


func _update_wipe() -> void :
	var k: = clampf(_t / WIPE, 0.0, 1.0)
	var aspect: = _aspect()
	var c: = _hero_uv()
	_shot_mat.set_shader_parameter("aspect", aspect)
	_shot_mat.set_shader_parameter("center", c)
	_shot_mat.set_shader_parameter("prog", k)


	var far: = 0.0
	for corner in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		far = maxf(far, ((corner - c) * Vector2(aspect, 1.0)).length())
	_shot_mat.set_shader_parameter("radius", 0.02 + pow(k, 2.2) * (far * 1.12 + 0.12))



func _hero_uv() -> Vector2:
	var cam: = world.camera
	var at: = world.player.global_position + Vector3(0, 0.8, 0)
	var size: = world.get_viewport().get_visible_rect().size
	if cam == null or cam.is_position_behind(at) or size.x <= 0.0 or size.y <= 0.0:
		return Vector2(0.5, 0.5)
	return cam.unproject_position(at) / size


func _aspect() -> float:
	var size: = world.get_viewport().get_visible_rect().size
	return size.x / maxf(1.0, size.y)


func _ground(p: Vector3) -> Vector3:
	return p + Vector3(0, 0.1, 0)



static func _mote_amount(n: int) -> int:
	return 0 if Vfx.quality >= 2 else (n / 2 if Vfx.quality == 1 else n)



func _mote_emitter(amount: int, one_shot: = false) -> CPUParticles3D:
	if amount <= 0:
		return null
	var p: = CPUParticles3D.new()
	p.amount = amount
	p.local_coords = false
	p.one_shot = one_shot
	p.explosiveness = 0.85 if one_shot else 0.0
	p.lifetime = 0.8 if one_shot else 1.6
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_height = 0.1
	p.emission_ring_radius = 1.0
	p.emission_ring_inner_radius = 0.5
	p.direction = Vector3.UP
	p.spread = 45.0 if one_shot else 10.0
	p.initial_velocity_min = 1.6 if one_shot else 0.7
	p.initial_velocity_max = 3.6 if one_shot else 1.6
	p.gravity = Vector3(0, 1.2 if one_shot else 0.7, 0)
	p.damping_min = 1.5 if one_shot else 0.0
	p.damping_max = 2.5 if one_shot else 0.0
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.3
	var sc: = Curve.new()
	sc.add_point(Vector2(0.0, 0.3))
	sc.add_point(Vector2(0.2, 1.0))
	sc.add_point(Vector2(1.0, 0.0))
	p.scale_amount_curve = sc
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.15, 0.6, 1.0])
	g.colors = PackedColorArray([Color(COLOR, 0.0), Color(COLOR.lightened(0.45), 0.95), Color(COLOR, 0.6), Color(COLOR, 0.0)])
	p.color_ramp = g
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE * (0.5 if one_shot else 0.34)
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = RoAssets.radial(Color.WHITE, 64)
	m.albedo_color = Color(Vfx.add_k(), Vfx.add_k(), Vfx.add_k(), 1.0)
	m.render_priority = 6

	m.no_depth_test = true
	quad.material = m
	p.mesh = quad
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p






static func warm(w: World) -> void :
	if w.camera == null:
		return
	var holder: = Node.new()
	w.run_root.add_child(holder)
	var mi: = MeshInstance3D.new()
	var plane: = PlaneMesh.new()
	plane.size = Vector2(0.5, 0.5)
	mi.mesh = plane
	var rm: = ShaderMaterial.new()
	rm.shader = rift_shader()
	rm.set_shader_parameter("alpha", 0.0)
	rm.render_priority = 2
	mi.material_override = rm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.camera.add_child(mi)
	mi.position = Vector3(0, 0, -6)
	mi.rotation.x = PI * 0.5
	var layer: = CanvasLayer.new()
	layer.layer = maxi(0, w.hud.layer - 1)
	holder.add_child(layer)
	var shot: = TextureRect.new()
	shot.texture = RoAssets.radial(Color.WHITE, 8)
	shot.size = Vector2(4, 4)
	var wm: = ShaderMaterial.new()
	wm.shader = wipe_shader()

	wm.set_shader_parameter("radius", 50.0)
	shot.material = wm
	shot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(shot)
	var vig: = ColorRect.new()
	vig.size = Vector2(4, 4)
	var vm: = ShaderMaterial.new()
	vm.shader = vignette_shader()
	vig.material = vm
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(vig)
	var t: = holder.get_tree().create_timer(1.0)
	t.timeout.connect(holder.queue_free)
	t.timeout.connect(mi.queue_free)


func _exit_tree() -> void :
	if _cam != null and is_instance_valid(_cam) and _fov > 0.0:
		_cam.fov = _fov
	for n in [_rift, _motes]:
		if n != null and is_instance_valid(n):
			n.queue_free()






static func rift_shader() -> Shader:
	if _rift_shader != null:
		return _rift_shader
	_rift_shader = Shader.new()
	_rift_shader.code = "\nshader_type spatial;\nrender_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled;\nuniform vec4 tint : source_color = vec4(0.38, 1.0, 0.78, 1.0);\nuniform float open = 0.2;\nuniform float alpha = 1.0;\nuniform float charge = 0.0;\nuniform float cracks = 1.0;\nuniform float flare = 0.0;\nfloat hash(vec2 p) {\n\tvec3 p3 = fract(vec3(p.xyx) * 0.1031);\n\tp3 += dot(p3, p3.yzx + 33.33);\n\treturn fract((p3.x + p3.y) * p3.z);\n}\nfloat noise(vec2 p) {\n\tvec2 i = floor(p);\n\tvec2 f = fract(p);\n\tf = f * f * (3.0 - 2.0 * f);\n\treturn mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);\n}\nfloat fbm(vec2 p) {\n\tfloat s = 0.5 * noise(p);\n\ts += 0.25 * noise(p * 2.03 + vec2(1.7, 9.2));\n\ts += 0.125 * noise(p * 4.1 + vec2(8.3, 2.8));\n\treturn s / 0.875;\n}\nmat2 rot(float a) {\n\treturn mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));\n}\nvoid fragment() {\n\tvec2 c = (UV - 0.5) * 2.0;\n\tfloat r = length(c);\n\tif (r > 1.0) {\n\t\tdiscard;\n\t}\n\tvec2 dir = c / max(r, 0.0001);\n\tfloat t = TIME;\n\tfloat p = max(open * (1.0 + 0.25 * flare), 0.01);\n\t// The rim breathes and wobbles; faster as the swap nears.\n\tfloat beat = sin(t * (2.2 + 7.0 * charge));\n\tfloat pr = p * (1.0 + (noise(rot(t * 0.3) * dir * 3.0 + vec2(t * 0.5)) - 0.5) * 0.08 + 0.025 * beat);\n\tfloat x = r / pr;\n\t// The vortex: the ground's noise twisted round the middle (no seam).\n\tvec2 sc = rot(t * (0.8 + 1.2 * charge) + (1.0 - min(x, 1.0)) * 3.2) * c / p;\n\tfloat sw = fbm(sc * 2.4 + vec2(t * 0.2, 0.0));\n\tfloat arms = smoothstep(0.42, 0.8, sw);\n\tfloat inside = 1.0 - smoothstep(0.9, 1.0, x);\n\tvec3 deep = vec3(0.01, 0.045, 0.05);\n\tvec3 col = mix(deep, tint.rgb * 1.1, arms * (0.25 + 0.75 * x * x));\n\t// (Dark but see-through: what walks over it still shows.)\n\tfloat a = inside * (0.38 + 0.3 * arms + 0.12 * x);\n\t// Its rim: a bright thin line in a soft glow.\n\tfloat rim = exp(-pow((x - 1.0) / 0.05, 2.0)) * (0.85 + 0.15 * beat) + exp(-abs(x - 1.0) / 0.22) * 0.35;\n\t// Runes turning just outside it (dashes: a whole number per turn).\n\tvec2 dr = rot(t * 0.35) * dir;\n\tfloat ang = atan(dr.y, dr.x);\n\tfloat runes = smoothstep(0.35, 0.85, sin(ang * 22.0)) * smoothstep(0.2, 0.7, sin(ang * 3.0 + 1.0) * 0.5 + 0.5);\n\trunes *= exp(-pow((x - 1.22) / 0.045, 2.0));\n\t// Cracks running out over the ground, each its own length, jagged,\n\t// thinning and fading to their tips; light pulses out along them. Big\n\t// ones and, nearer the rim, fine ones between them.\n\tfloat out_d = r - pr;\n\tfloat span = max(1.0 - pr, 0.001) * cracks;\n\tfloat reach = span * (0.45 + 0.55 * noise(dir * 2.3 + vec2(7.1, 3.3)));\n\tfloat u = clamp(out_d / max(reach, 0.001), 0.0, 1.0);\n\tfloat along = smoothstep(-0.02, 0.03, out_d) * (1.0 - smoothstep(0.35, 1.0, u));\n\tfloat ridge = 1.0 - abs(noise(dir * 4.5 + vec2(r * 2.6, -r * 2.1)) * 2.0 - 1.0);\n\tfloat crack = pow(ridge, mix(9.0, 26.0, u)) * along;\n\tfloat reach2 = span * 0.45 * (0.4 + 0.6 * noise(dir * 5.1 + vec2(1.3, 8.7)));\n\tfloat u2 = clamp(out_d / max(reach2, 0.001), 0.0, 1.0);\n\tfloat ridge2 = 1.0 - abs(noise(dir * 10.0 + vec2(-r * 3.3, r * 2.7)) * 2.0 - 1.0);\n\tcrack += pow(ridge2, mix(16.0, 34.0, u2)) * smoothstep(-0.02, 0.03, out_d) * (1.0 - smoothstep(0.3, 1.0, u2)) * 0.7;\n\tcrack *= 0.7 + 0.3 * sin(out_d * 22.0 - t * (4.0 + 6.0 * charge));\n\tfloat halo = exp(-max(out_d, 0.0) / 0.12) * step(0.0, out_d) * (0.2 + 0.18 * charge + 0.25 * flare);\n\tfloat light = clamp(rim + runes * 0.9 + crack + halo, 0.0, 1.0);\n\tvec3 lit = mix(tint.rgb, vec3(1.0), 0.3 * clamp(rim + flare * 0.3, 0.0, 1.0));\n\tcol = mix(col, lit, light);\n\ta = max(a, light);\n\ta *= smoothstep(1.0, 0.82, r) * alpha * tint.a;\n\tALBEDO = col;\n\tALPHA = clamp(a, 0.0, 1.0);\n}\n"


















































































	return _rift_shader





static func wipe_shader() -> Shader:
	if _wipe_shader != null:
		return _wipe_shader
	_wipe_shader = Shader.new()
	_wipe_shader.code = "\nshader_type canvas_item;\nuniform vec4 tint : source_color = vec4(0.38, 1.0, 0.78, 1.0);\nuniform vec2 center = vec2(0.5);\nuniform float radius = 0.0;\nuniform float aspect = 1.78;\nuniform float prog = 0.0;\nuniform float glow = 1.0;\nfloat hash(vec2 p) {\n\tvec3 p3 = fract(vec3(p.xyx) * 0.1031);\n\tp3 += dot(p3, p3.yzx + 33.33);\n\treturn fract((p3.x + p3.y) * p3.z);\n}\nfloat noise(vec2 p) {\n\tvec2 i = floor(p);\n\tvec2 f = fract(p);\n\tf = f * f * (3.0 - 2.0 * f);\n\treturn mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);\n}\nvoid fragment() {\n\tvec2 d = (UV - center) * vec2(aspect, 1.0);\n\tfloat r = length(d);\n\tvec2 dir = d / max(r, 0.0001);\n\tfloat n = noise(dir * 3.0 + vec2(TIME * 2.0, -TIME * 1.3));\n\tfloat n2 = noise(dir * 13.0 + vec2(-TIME * 3.1, TIME * 2.2));\n\tfloat e = radius * (1.0 + 0.12 * (n - 0.5) + 0.05 * (n2 - 0.5));\n\tfloat x = r - e;\n\tvec2 suv = center + (UV - center) * (1.0 - 0.09 * prog);\n\tvec3 old = texture(TEXTURE, suv).rgb * (1.0 - 0.22 * prog);\n\tfloat keep = smoothstep(-0.01, 0.014, x);\n\tfloat w = 0.006 + 0.01 * min(radius, 1.0);\n\tfloat core = exp(-pow(x / w, 2.0));\n\tfloat halo = exp(-abs(x) / (0.02 + 0.035 * min(radius, 1.0))) * 0.45;\n\tfloat sparks = pow(n2, 5.0) * exp(-abs(x) / 0.02) * 1.1;\n\tfloat light = clamp((core + halo + sparks) * glow, 0.0, 1.0);\n\t// The old field near the ring takes its light.\n\told = mix(old, tint.rgb * 0.7 + old * 0.5, exp(-max(x, 0.0) / 0.1) * 0.45 * keep * glow);\n\tvec3 col = mix(old, mix(tint.rgb, vec3(1.0), clamp(core, 0.0, 1.0) * 0.55), light);\n\tCOLOR = vec4(col, max(keep, light * 0.85));\n}\n"








































	return _wipe_shader



static func vignette_shader() -> Shader:
	if _vig_shader != null:
		return _vig_shader
	_vig_shader = Shader.new()
	_vig_shader.code = "\nshader_type canvas_item;\nuniform float amount = 0.0;\nuniform float aspect = 1.78;\nvoid fragment() {\n\tvec2 d = (UV - 0.5) * vec2(aspect, 1.0);\n\tfloat r = length(d) / length(vec2(aspect, 1.0) * 0.5);\n\tfloat v = smoothstep(0.36, 1.05, r);\n\tfloat breath = 0.88 + 0.12 * sin(TIME * 2.4);\n\tCOLOR = vec4(0.0, 0.035, 0.04, v * amount * breath);\n}\n"











	return _vig_shader
