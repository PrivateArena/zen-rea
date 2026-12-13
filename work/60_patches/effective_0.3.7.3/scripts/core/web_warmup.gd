extends Node













const FRAMES: = 4

const EFFECTS: = ["hit", "h_levelup"]


const MATERIALS: = "res://scenes/warm_materials.tscn"

const SPRITES: = ["fx_coin", "woodbox", "steelbox", "item_potion", "fx_emotion"]

var world: World
var _anims: Array = []
var _fx: Array[Node] = []
var _holder: Node3D
var _at: = Vector3.ZERO
var _warming: = false


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run()




func _process(_delta: float) -> void :
	if not _warming:
		return
	for mmi in [world.get("_num_mmi"), world.get("_burst_mmi")]:
		if mmi == null or not is_instance_valid(mmi):
			continue
		var mm: MultiMesh = (mmi as MultiMeshInstance3D).multimesh
		if mm.instance_count < 1:
			continue
		mm.set_instance_transform(0, Transform3D(Basis.from_scale(Vector3(0.5, 0.5, 0.5)), _at + Vector3(0, 1.0, 0)))
		mm.set_instance_color(0, Color.WHITE)
		mm.set_instance_custom_data(0, Color(0.0, 0.0, 0.1, 0.1))
		mm.visible_instance_count = 1


func _run() -> void :
	var cam: Camera3D = world.camera
	if cam == null or not is_instance_valid(cam):
		queue_free()
		return
	var t0: = Time.get_ticks_msec()
	var cover: = CanvasLayer.new()
	cover.layer = 120
	var black: = ColorRect.new()
	black.color = Color.BLACK
	black.mouse_filter = Control.MOUSE_FILTER_STOP
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.add_child(black)

	var note: = UiKit.label(tr("Preparando los gráficos..."), 15, Color(0.85, 0.85, 0.9))
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	note.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.add_child(note)
	add_child(cover)
	_holder = Node3D.new()
	world.add_child(_holder)
	var ahead: = - cam.global_basis.z
	ahead.y = 0.0
	ahead = ahead.normalized() if ahead.length() > 0.01 else Vector3.FORWARD
	var side: = ahead.cross(Vector3.UP).normalized()
	var at: = cam.global_position + ahead * 7.0
	if world.player != null and is_instance_valid(world.player):
		at = world.player.global_position + ahead * 1.5
	var spot: = func(i: int) -> Vector3: return at + side * (float(i % 5) - 2.0) * 1.2 + ahead * float(i / 5) * 0.8
	var n: = 0

	var mr: MobRenderer = world.mob_renderer
	for id in world._run_mobs():
		if mr == null or mr._kinds.get(id) == null:
			continue
		var dummy: = Node3D.new()
		_holder.add_child(dummy)
		dummy.global_position = spot.call(n)
		n += 1
		_anims.append([id, mr.new_anim(id, dummy)])

	var names: Array = EFFECTS.duplicate()
	for e in world.warm_effects:
		if not names.has(e):
			names.append(e)
	for e in names:
		var fx: = RoEffect.spawn(_holder, str(e), spot.call(n))
		n += 1
		if fx != null:
			_fx.append(fx)

	for key in SPRITES:
		var ro: = RoAssets.sprite([key])
		if ro == null:
			continue
		var v: = RoVisual.new()
		_holder.add_child(v)
		v.setup(ro, Color.WHITE, 28, 0.8)
		v.global_position = spot.call(n)
		n += 1

	var kinds: = load(MATERIALS) as PackedScene
	if kinds != null:
		var all: = kinds.instantiate() as Node3D
		_holder.add_child(all)
		var i: = 0
		for c in all.get_children():
			if c is Node3D:
				(c as Node3D).global_position = at + side * (float(i % 8) - 3.5) * 0.5 + Vector3(0, 0.6 + float(i / 8) * 0.5, 0)
				i += 1


			if c is MeshInstance3D and (c as MeshInstance3D).material_override != null:
				var q: = QuadMesh.new()
				q.size = Vector2(0.4, 0.4)
				q.material = (c as MeshInstance3D).material_override
				var mm: = MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = q
				mm.instance_count = 1
				mm.set_instance_transform(0, Transform3D(Basis.IDENTITY, (c as Node3D).global_position + Vector3(0, 0.25, 0)))
				var mmi: = MultiMeshInstance3D.new()
				mmi.multimesh = mm
				_holder.add_child(mmi)


	world._update_number_batch()
	_at = at
	_warming = true

	Vfx.ring(_holder, at, 1.0, Color.WHITE, 0.3)
	Vfx.burst(_holder, at, 1.0, Color.WHITE)
	Vfx.glow(at, 1.0, Color.WHITE, 0.05)
	for i in FRAMES:
		await RenderingServer.frame_post_draw
		if world.get("perf") != null:
			world.perf.skip()
	_warming = false
	for a in _anims:
		mr.untrack(str(a[0]), a[1])
	_holder.queue_free()
	cover.queue_free()
	if RoAssets._log_loads:
		print("WARMUP %d monsters, %d effects, %d ms" % [_anims.size(), _fx.size(), Time.get_ticks_msec() - t0])
	queue_free()
