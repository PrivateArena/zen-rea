extends Node3D







var reach: = 0.6


func _ready() -> void :
	var glow: = MeshInstance3D.new()
	var plane: = PlaneMesh.new()
	plane.size = Vector2.ONE * reach * 2.4
	glow.mesh = plane
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_texture = RoAssets.radial(Color.WHITE, 64)
	m.albedo_color = Color(1.0, 0.7, 0.78, 0.26)
	m.render_priority = GameData.MVP_UNDER_PRIORITY
	glow.material_override = m
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glow.position = Vector3(0, 0.06, 0)
	add_child(glow)
	var tw: = create_tween().set_loops()
	tw.tween_property(m, "albedo_color:a", 0.14, 1.8).set_trans(Tween.TRANS_SINE)
	tw.tween_property(m, "albedo_color:a", 0.26, 1.8).set_trans(Tween.TRANS_SINE)
