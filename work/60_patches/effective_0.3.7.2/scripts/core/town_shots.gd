extends Node












var world: World
var _dir: = ""


func run(p_world: World, args: Array) -> void :
	world = p_world
	var at: = args.find("--townshots")
	_dir = str(args[at + 1]) if args.size() > at + 1 else "user://townshots"
	DirAccess.make_dir_recursive_absolute(_dir)
	await _wait(1.5)

	Save.data["legacy_npcs"] = {"chef": true, "socket": true, "refiner": true, "star_smith": true}
	world.menus.close()
	world.enter_town("swordsman")
	await _wait(3.0)
	var town: Town = world.town
	if town == null:
		print("TOWNSHOTS no town")
		get_tree().quit(1)
		return
	print("TOWNSHOTS map=%s layout=%s" % [world.map.map_name, not town.layout.is_empty()])
	var center: Vector3 = town._at(town._cell("center"))

	var span: = town._radius() * 2.0
	if town.layout.has("bounds"):
		var b: Array = town.layout.bounds
		span = town._at(Vector2i(int(b[0]), int(b[1]))).distance_to(town._at(Vector2i(int(b[2]), int(b[3]))))
	await _overview(center, span)


	if "grid" in args:
		await _grid(town, center, span)



	var only_close: = false
	for i in args.size():
		if str(args[i]) == "gridat" and args.size() > i + 3:
			only_close = true
			await _grid_at(town, Vector2i(int(args[i + 1]), int(args[i + 2])), int(args[i + 3]))
	if only_close:
		print("TOWNSHOTS done")
		get_tree().quit()
		return

	var spots: Array = [["1_arrival", town._cell("hero_cell"), 42.0], ["2_center", town._cell("center"), 42.0], 
		["3_portal", town._cell("portal_cell"), 30.0]]
	if town.layout.has("wb_portal"):
		spots.append(["3_wb_portal", town.layout.wb_portal, 30.0])
	var n: = 4
	for d in town.npc_defs():
		if d.has("cell"):
			spots.append(["%d_npc_%s" % [n, str(d.id)], d.cell, 26.0])
			n += 1
	for s in spots:
		var cell: Vector2i = Vector2i(s[1])
		var pos: Vector3 = town._at(cell)


		var stand: = pos
		if str(s[0]).contains("npc"):
			stand = pos + (center - pos).normalized() * 1.6
		elif str(s[0]).contains("portal"):
			stand = pos + (center - pos).normalized() * 4.0
		town.hero.position = stand
		world._cam_distance = float(s[2])
		world.place_camera(stand)
		await _wait(0.8)
		await _shot(str(s[0]))
		print("TOWNSHOTS %s cell=%s walkable=%s inside=%s" % [s[0], cell, world.map.is_walkable(pos), town.inside(pos)])
	print("TOWNSHOTS done")
	get_tree().quit()



func _overview(center: Vector3, span: float) -> void :
	var hidden: Array = []
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		if (c as CanvasLayer).visible:
			(c as CanvasLayer).visible = false
			hidden.append(c)
	var cam: = Camera3D.new()
	cam.fov = 45.0
	cam.far = 2000.0
	world.add_child(cam)
	cam.global_position = center + Vector3(0.0, span * 0.95, span * 0.62)
	cam.look_at(center, Vector3.UP)
	var was: = get_viewport().get_camera_3d()
	cam.current = true
	await _wait(0.6)
	await _shot("0_overview")
	if was != null:
		was.current = true
	cam.queue_free()
	for c in hidden:
		(c as CanvasLayer).visible = true
	await _wait(0.3)


func _grid(town: Town, center: Vector3, span: float) -> void :
	var marks: Array = []
	var b: Array = town.layout.get("bounds", [0, 0, 0, 0])
	for x in range(int(b[0]), int(b[2]) + 1, 6):
		for y in range(int(b[1]), int(b[3]) + 1, 6):
			var at: Vector3 = town._at(Vector2i(x, y))
			var l: = Label3D.new()
			l.text = "%d,%d" % [x, y]
			l.font_size = 96
			l.outline_size = 24
			l.pixel_size = 0.012
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			l.no_depth_test = true
			l.modulate = Color(1, 1, 0.4) if world.map.is_walkable(at) else Color(1, 0.35, 0.3)
			world.add_child(l)
			l.global_position = at + Vector3(0, 0.6, 0)
			marks.append(l)
	var hidden: Array = []
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		if (c as CanvasLayer).visible:
			(c as CanvasLayer).visible = false
			hidden.append(c)
	var cam: = Camera3D.new()
	cam.fov = 45.0
	cam.far = 2000.0
	world.add_child(cam)
	cam.global_position = center + Vector3(0.0, span * 1.25, span * 0.12)
	cam.look_at(center, Vector3.UP)
	var was: = get_viewport().get_camera_3d()
	cam.current = true
	await _wait(0.6)
	await _shot("0_grid")
	if was != null:
		was.current = true
	cam.queue_free()
	for m in marks:
		m.queue_free()
	for c in hidden:
		(c as CanvasLayer).visible = true
	await _wait(0.3)


func _grid_at(town: Town, cell: Vector2i, r: int) -> void :
	var marks: Array = []
	for x in range(cell.x - r, cell.x + r + 1, 2):
		for y in range(cell.y - r, cell.y + r + 1, 2):
			var at: Vector3 = town._at(Vector2i(x, y))
			var l: = Label3D.new()
			l.text = "%d,%d" % [x, y]
			l.font_size = 64
			l.outline_size = 16
			l.pixel_size = 0.006
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			l.no_depth_test = true
			l.modulate = Color(1, 1, 0.4) if world.map.is_walkable(at) else Color(1, 0.35, 0.3)
			world.add_child(l)
			l.global_position = at + Vector3(0, 0.3, 0)
			marks.append(l)
	var hidden: Array = []
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		if (c as CanvasLayer).visible:
			(c as CanvasLayer).visible = false
			hidden.append(c)
	var focus: Vector3 = town._at(cell)
	var span: float = town._at(Vector2i(cell.x - r, cell.y)).distance_to(town._at(Vector2i(cell.x + r, cell.y)))
	var cam: = Camera3D.new()
	cam.fov = 45.0
	cam.far = 2000.0
	world.add_child(cam)
	cam.global_position = focus + Vector3(0.0, span * 0.85, span * 0.7)
	cam.look_at(focus, Vector3.UP)
	var was: = get_viewport().get_camera_3d()
	cam.current = true
	await _wait(0.6)
	await _shot("grid_%d_%d" % [cell.x, cell.y])
	if was != null:
		was.current = true
	cam.queue_free()
	for m in marks:
		m.queue_free()
	for c in hidden:
		(c as CanvasLayer).visible = true
	await _wait(0.2)


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout


func _shot(shot: String) -> void :
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_dir, shot])
