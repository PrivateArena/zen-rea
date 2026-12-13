extends Node



























const PICK_PX: = 30.0

const PITCH: = deg_to_rad(60.0)
const ZOOM_MIN: = 8.0
const ZOOM_MAX: = 180.0

const PAN_SPEED: = 0.9

const CELLS_MARGIN: = 6

const KIND_COLOR: = {"npc": Color(1.0, 0.85, 0.35), "portal": Color(0.5, 0.75, 1.0), "wb": Color(1.0, 0.4, 0.4), 
	"hero": Color(0.45, 1.0, 0.5), "center": Color(1, 1, 1), "bounds": Color(1.0, 0.95, 0.3), "radius": Color(1.0, 0.95, 0.3)}
const DIR_NAMES: = ["S", "SO", "O", "NO", "N", "NE", "E", "SE"]
const HELP: = "Editor de ciudad  ·  %s\nClic izq. + arrastrar: mover NPC, portal, Jefe del Mundo, llegada, centro o esquinas / borde (zona amarilla)\nClic der. / medio + arrastrar, WASD: mover la cámara  ·  Rueda: zoom  ·  Inicio: recentrar\nR / Shift+R: girar el NPC elegido  ·  F: mirar al centro (sí / no)\nFlechas: mover el elegido 1 celda  ·  Tab: siguiente NPC  ·  Esc: soltar\nZ o Ctrl+Z: deshacer  ·  G: celdas bloqueadas  ·  H: ocultar esta ayuda\nCtrl+C: copiar las posiciones (portapapeles + archivo)"







var world: World
var town: Town

var _key: = "prontera"



var _items: Array[Dictionary] = []

var _props: Array[Dictionary] = []
var _sel: = -1
var _drag: = -1
var _drag_off: = Vector2i.ZERO
var _drag_before: = {}
var _panning: = false
var _undo: Array = []

var _walk0: = PackedByteArray()
var _cam: Camera3D
var _focus: = Vector3.ZERO
var _dist: = 60.0
var _home: = Vector3.ZERO
var _home_dist: = 60.0
var _mouse: = Vector2.ZERO
var _mouse_cell: = Vector2i(-1, -1)
var _show_cells: = true
var _layer: CanvasLayer
var _overlay: Control
var _panel: PanelContainer
var _help: Label
var _status: Label
var _info: Label
var _rehide_t: = 0.0
var _ready_ok: = false


func run(p_world: World, args: Array) -> void :
	world = p_world
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _wait(1.5)

	var legacy: = {}
	for id in GameData.QUEST_NPC_UNLOCK:
		legacy[id] = true
	Save.data["legacy_npcs"] = legacy
	world.menus.close()
	world.enter_town("swordsman")
	await _wait(2.0)
	town = world.town
	if town == null:
		print("TOWNEDIT no town")
		get_tree().quit(1)
		return
	_setup()
	print("TOWNEDIT map=%s key=%s layout=%s npcs=%d props=%d" % [world.map.map_name, _key, not town.layout.is_empty(), 
		_items.filter( func(it): return it.kind == "npc").size(), _props.size()])
	var at: = args.find("--town-edit-selftest")
	if at >= 0:
		await _selftest(str(args[at + 1]) if args.size() > at + 1 else "user://town_edit_test")




func _setup() -> void :


	world.menus._mode = "town_edit"
	var lay: Dictionary = town.layout
	if not lay.is_empty():
		_key = world.map.map_name
	var grid: = RoAssets.map_grid(world.map.map_name)
	if grid.has("walk"):
		_walk0 = grid.walk if grid.walk is PackedByteArray else str(grid.walk).to_ascii_buffer()

	if town._crowd != null:
		town._crowd.queue_free()
		town._crowd = null
	var spots: Dictionary = lay.get("npcs", {})
	for n in town._npcs:
		var def: Dictionary = n.def
		if def.has("poster_of"):
			continue
		var v: RoVisual = n.node
		v.visible = true

		for c in v.get_children():
			if c is Label3D:
				(c as Label3D).visible = false


		var spot: Dictionary = spots.get(str(def.id), {})
		if lay.is_empty():
			for k in ["nudge", "through"]:
				if def.has(k):
					spot[k] = def[k]
		_add("npc", str(def.id), str(def.name), def.cell, v, int(def.get("dir", 0)), bool(def.get("face_center", false)), spot)
	var portal_cell: Vector2i = town._cell("portal_cell")
	for c in town.get_children():
		if c is Node3D and not c is RoVisual and c.get_script() == null and not c.has_meta("town_prop")\
		and (c as Node3D).position.is_equal_approx(town._at(portal_cell)):
			_add("portal", "portal_cell", "Portal", portal_cell, c)
			break
	for c in town.get_children():
		var sc: Script = c.get_script()
		if sc != null and sc.resource_path.ends_with("wb_portal.gd"):

			c.process_mode = Node.PROCESS_MODE_DISABLED
			_add("wb", "wb_portal", "Jefe del Mundo", lay.get("wb_portal", GameData.WB_PORTAL_CELL), c)
	_add("hero", "hero_cell", "Llegada", town._cell("hero_cell"), town.hero)
	_add("center", "center", "Centro", town._cell("center"), null)
	if lay.has("bounds"):
		var b: Array = lay.bounds
		_add("bounds", "b0", "Esquina", Vector2i(int(b[0]), int(b[1])), null)
		_add("bounds", "b1", "Esquina", Vector2i(int(b[2]), int(b[3])), null)
	else:


		_add("radius", "radius", "Borde", town._cell("center") + Vector2i(int(roundf(town._radius())), 0), null)
	for pr in town.props():
		_props.append({"def": pr, "cell": Vector2(pr.cell), "cell0": Vector2(pr.cell), "npc": str(pr.get("npc", "")), "nodes": []})
	for c in town.get_children():
		if not c.has_meta("town_prop"):
			continue
		var tag = c.get_meta("town_prop")
		for p in _props:
			if is_same(p.def, tag) or p.def == tag:
				p.nodes.append({"node": c, "pos0": (c as Node3D).position})
				break
	_reblock()
	_refresh_faces()

	var span: = town._radius() * 2.0
	if lay.has("bounds"):
		var b: Array = lay.bounds
		span = town._at(Vector2i(int(b[0]), int(b[1]))).distance_to(town._at(Vector2i(int(b[2]), int(b[3]))))
	_home = town._at(town._cell("center"))
	_home_dist = clampf(span * 1.05, ZOOM_MIN, ZOOM_MAX)
	_focus = _home
	_dist = _home_dist
	_cam = Camera3D.new()
	_cam.fov = 45.0
	_cam.far = 2000.0
	world.add_child(_cam)
	_cam.current = true
	_update_cam()
	_hide_layers()
	_build_ui()
	_ready_ok = true


func _add(kind: String, id: String, label: String, cell: Vector2i, node: Node3D, dir: = 0, face: = false, spot: = {}) -> void :
	var off: = Vector3.ZERO
	if node != null:
		off = node.position - town._at(cell)
		off.y = 0.0
	_items.append({"kind": kind, "id": id, "name": label, "cell": cell, "cell0": cell, "dir": dir, "face": face, 
		"node": node, "off": off, "spot": spot})




func _hide_layers() -> void :
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		if c != _layer and (c as CanvasLayer).visible:
			(c as CanvasLayer).visible = false


func _build_ui() -> void :
	_layer = CanvasLayer.new()
	_layer.layer = 120
	add_child(_layer)
	_overlay = Overlay.new()
	_overlay.ed = self
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_overlay)
	_panel = PanelContainer.new()
	var box: = UiKit.panel_box(Color(0.06, 0.08, 0.14, 0.82), Color(0.6, 0.67, 0.86), 8)
	box.set_content_margin_all(10)
	_panel.add_theme_stylebox_override("panel", box)
	_panel.position = Vector2(10, 10)
	_layer.add_child(_panel)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	_panel.add_child(col)
	_help = _text(HELP % _town_title(), 13, Color(0.92, 0.94, 1.0))
	col.add_child(_help)
	_info = _text("", 13, Color(1.0, 0.88, 0.5))
	col.add_child(_info)
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	col.add_child(row)
	for b in [["Copiar (Ctrl+C)", _export], ["Deshacer (Z)", _undo_last], ["Recentrar", _recenter]]:
		var btn: = Button.new()
		btn.text = b[0]
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 13)
		btn.pressed.connect(b[1])
		row.add_child(btn)
	_status = _text("", 12, Color(0.6, 1.0, 0.65))
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size = Vector2(560, 0)
	col.add_child(_status)


func _text(t: String, size: int, color: Color) -> Label:
	var l: = Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 4)
	return l


func _town_title() -> String:
	return "%s (mapa %s)" % [Town.town_name(_key), world.map.map_name]




func _process(delta: float) -> void :
	if not _ready_ok or town == null or not is_instance_valid(town):
		return
	if world.menus._mode == "town":
		world.menus._mode = "town_edit"
	_rehide_t -= delta
	if _rehide_t <= 0.0:
		_rehide_t = 1.0
		_hide_layers()
	if not _cam.current:
		_cam.current = true

	if not Input.is_key_pressed(KEY_CTRL):
		var pan: = Vector3.ZERO
		if Input.is_key_pressed(KEY_W):
			pan.z -= 1.0
		if Input.is_key_pressed(KEY_S):
			pan.z += 1.0
		if Input.is_key_pressed(KEY_A):
			pan.x -= 1.0
		if Input.is_key_pressed(KEY_D):
			pan.x += 1.0
		if pan != Vector3.ZERO:
			_focus += pan.normalized() * _dist * PAN_SPEED * delta
	_update_cam()
	var g: = _ground_at(_mouse)
	_mouse_cell = world.map.tile_of(g) if g != Vector3.INF else Vector2i(-1, -1)
	if _drag >= 0 and _mouse_cell.x >= 0:
		var to: = _mouse_cell + _drag_off
		if to != _items[_drag].cell:
			_move_item(_drag, to)
	_update_info()
	_overlay.queue_redraw()


func _update_cam() -> void :
	_focus.y = world.map.height_at(_focus)
	_cam.global_position = _focus + Vector3(0.0, sin(PITCH), cos(PITCH)) * _dist
	_cam.look_at(_focus, Vector3.UP)



func _ground_at(sp: Vector2) -> Vector3:
	var o: = _cam.project_ray_origin(sp)
	var d: = _cam.project_ray_normal(sp)
	if d.y > -0.001:
		return Vector3.INF
	var h: = _focus.y
	var p: = o
	for i in 4:
		p = o + d * ((h - o.y) / d.y)
		h = world.map.height_at(p)
	return p


func _recenter() -> void :
	_focus = _home
	_dist = _home_dist




func _input(event: InputEvent) -> void :
	if not _ready_ok:
		return
	if event is InputEventMouse:
		_mouse = (event as InputEventMouse).position

		if _drag < 0 and not _panning and _panel.get_global_rect().has_point(_mouse):
			return
	if event is InputEventMouseButton:
		_mouse_button(event)
	elif event is InputEventMouseMotion:
		if _panning:
			var m: = event as InputEventMouseMotion
			var a: = _ground_at(m.position - m.relative)
			var b: = _ground_at(m.position)
			if a != Vector3.INF and b != Vector3.INF:
				_focus += Vector3(a.x - b.x, 0.0, a.z - b.z)
	elif event is InputEventKey and event.pressed:
		_key_pressed(event)
	get_viewport().set_input_as_handled()


func _mouse_button(e: InputEventMouseButton) -> void :
	match e.button_index:
		MOUSE_BUTTON_WHEEL_UP:
			if e.pressed:
				_dist = maxf(ZOOM_MIN, _dist * 0.88)
		MOUSE_BUTTON_WHEEL_DOWN:
			if e.pressed:
				_dist = minf(ZOOM_MAX, _dist / 0.88)
		MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE:
			_panning = e.pressed
		MOUSE_BUTTON_LEFT:
			if e.pressed:
				_sel = _pick(e.position)
				if _sel >= 0:
					_drag = _sel
					var g: = _ground_at(e.position)
					var under: Vector2i = world.map.tile_of(g) if g != Vector3.INF else _items[_sel].cell
					_drag_off = _items[_sel].cell - under
					_drag_before = _snapshot()
			else:
				if _drag >= 0 and _snapshot() != _drag_before:
					_undo.append(_drag_before)
					var it: Dictionary = _items[_drag]
					_say("%s -> (%d, %d)" % [_label_of(it), it.cell.x, it.cell.y])
				_drag = -1


func _key_pressed(e: InputEventKey) -> void :
	var k: = e.keycode
	if e.ctrl_pressed and (k == KEY_C or k == KEY_S):
		_export()
	elif k == KEY_Z:
		_undo_last()
	elif k == KEY_R and _sel_npc():
		_undo.append(_snapshot())
		var it: Dictionary = _items[_sel]
		it.face = false
		it.dir = posmod(int(it.dir) + (-1 if e.shift_pressed else 1), 8)
		_place(it)
		_say("%s: dir %d (%s)" % [_label_of(it), it.dir, DIR_NAMES[it.dir]])
	elif k == KEY_F and _sel_npc():
		_undo.append(_snapshot())
		var it: Dictionary = _items[_sel]
		it.face = not it.face
		_place(it)
		_say("%s: mirar al centro %s" % [_label_of(it), "sí" if it.face else "no"])
	elif k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN] and _sel >= 0:

		var step: Vector2i = {KEY_LEFT: Vector2i(-1, 0), KEY_RIGHT: Vector2i(1, 0), KEY_UP: Vector2i(0, 1), KEY_DOWN: Vector2i(0, -1)}[k]
		_undo.append(_snapshot())
		_move_item(_sel, _items[_sel].cell + step)
	elif k == KEY_TAB:
		_next_npc(-1 if e.shift_pressed else 1)
	elif k == KEY_ESCAPE:
		_sel = -1
	elif k == KEY_G and not e.echo:
		_show_cells = not _show_cells
		if _cells_mesh != null:
			_cells_mesh.visible = _show_cells
	elif k == KEY_H and not e.echo:
		_help.visible = not _help.visible
	elif k == KEY_HOME:
		_recenter()


func _sel_npc() -> bool:
	return _sel >= 0 and _items[_sel].kind == "npc"


func _next_npc(step: int) -> void :
	var npcs: Array = []
	for i in _items.size():
		if _items[i].kind == "npc":
			npcs.append(i)
	if npcs.is_empty():
		return
	var at: = npcs.find(_sel)
	_sel = npcs[posmod(at + step, npcs.size())] if at >= 0 else npcs[0]

	_focus = town._at(_items[_sel].cell)



func _pick(sp: Vector2) -> int:
	var best: = -1
	var best_d: = PICK_PX
	for i in _items.size():
		var it: Dictionary = _items[i]
		var pts: Array = [town._at(it.cell)]
		if it.node != null:
			pts.append((it.node as Node3D).position + Vector3(0, 1.0, 0))
		for p in pts:
			if _cam.is_position_behind(p):
				continue
			var d: = _cam.unproject_position(p).distance_to(sp)

			if it.kind != "npc":
				d += 4.0
			if d < best_d:
				best_d = d
				best = i
	return best




func _move_item(i: int, cell: Vector2i) -> void :
	var it: Dictionary = _items[i]
	var step: Vector2i = cell - it.cell
	it.cell = cell
	_place(it)

	if it.kind == "npc":
		for p in _props:
			if p.npc == it.id:
				p["cell"] = p.cell + Vector2(step)
				_place_prop(p)
		_reblock()
	if it.kind == "center":
		_refresh_faces()

		for r in _items:
			if r.kind == "radius":
				r["cell"] = r.cell + step
	if it.kind in ["center", "bounds", "radius"]:
		_build_cells()


func _place(it: Dictionary) -> void :
	var node: Node3D = it.node
	if node == null:
		return
	node.position = town._at(it.cell) + it.off
	if node is RoVisual and it.kind == "npc":
		if it.face:
			(node as RoVisual).face(_center_pos() - node.position)
		else:
			(node as RoVisual).dir = int(it.dir)


func _refresh_faces() -> void :
	for it in _items:
		if it.kind == "npc":
			_place(it)


func _center_pos() -> Vector3:
	for it in _items:
		if it.kind == "center":
			return town._at(it.cell)
	return town._at(town._cell("center"))



func _prop_ground(cell: Vector2) -> Vector3:
	var c: = world.map.cell_center(int(cell.x), int(cell.y)) + Vector3(fposmod(cell.x, 1.0) - 0.5, 0, 0.5 - fposmod(cell.y, 1.0))
	c.y = world.map.height_at(c)
	return c


func _place_prop(p: Dictionary) -> void :
	var by: = _prop_ground(p.cell) - _prop_ground(p.cell0)
	for e in p.nodes:
		if is_instance_valid(e.node):
			(e.node as Node3D).position = e.pos0 + by


func _snapshot() -> Dictionary:
	var s: = {"items": [], "props": []}
	for it in _items:
		s.items.append([it.cell, it.dir, it.face])
	for p in _props:
		s.props.append(p.cell)
	return s


func _undo_last() -> void :
	if _undo.is_empty():
		_say("Nada que deshacer.")
		return
	var s: Dictionary = _undo.pop_back()
	for i in _items.size():
		_items[i].cell = s.items[i][0]
		_items[i].dir = s.items[i][1]
		_items[i].face = s.items[i][2]
	for i in _props.size():
		_props[i].cell = s.props[i]
		_place_prop(_props[i])
	_reblock()
	for it in _items:
		_place(it)
	_say("Deshecho.")





func _walkable(c: Vector2i) -> bool:
	var m: = world.map
	if c.x < 1 or c.y < 1 or c.x >= m.width - 1 or c.y >= m.height - 1:
		return false
	if not _walk0.is_empty() and _walk0[c.y * m.width + c.x] != 49:
		return false
	return not _prop_cells.has(c)



var _prop_cells: = {}

func _reblock() -> void :
	_prop_cells.clear()
	for p in _props:
		_prop_cells[Vector2i(int(p.cell.x), int(p.cell.y))] = true
	_build_cells()





var _cells_mesh: MeshInstance3D

const CELL_TRIS: = [Vector3(-0.5, 0, -0.5), Vector3(0.5, 0, -0.5), Vector3(0.5, 0, 0.5), 
	Vector3(-0.5, 0, -0.5), Vector3(0.5, 0, 0.5), Vector3(-0.5, 0, 0.5)]

func _build_cells() -> void :
	if world == null or town == null:
		return
	if _cells_mesh == null:
		_cells_mesh = MeshInstance3D.new()
		var mat: = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.vertex_color_use_as_albedo = true
		mat.no_depth_test = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.render_priority = 10
		_cells_mesh.material_override = mat
		_cells_mesh.mesh = ImmediateMesh.new()
		_cells_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(_cells_mesh)
	_cells_mesh.visible = _show_cells
	var im: = _cells_mesh.mesh as ImmediateMesh
	im.clear_surfaces()
	var b: = _bounds()
	var r: = b

	var mid: Vector2i = world.map.tile_of(_center_pos())
	var rad2: = _rad() * _rad()
	if r.is_empty():
		var rad: = int(ceil(_rad()))
		r = [mid.x - rad, mid.y - rad, mid.x + rad, mid.y + rad]
	var any: = false
	for y in range(int(r[1]) - CELLS_MARGIN, int(r[3]) + CELLS_MARGIN + 1):
		for x in range(int(r[0]) - CELLS_MARGIN, int(r[2]) + CELLS_MARGIN + 1):
			var cell: = Vector2i(x, y)
			if _walkable(cell):
				continue
			if not any:
				im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
				any = true
			var m: = world.map.cell_center(x, y)
			m.y = world.map.height_at(m) + 0.05
			var inside: bool = (x >= b[0] and y >= b[1] and x <= b[2] and y <= b[3]) if not b.is_empty()\
			else float((x - mid.x) * (x - mid.x) + (y - mid.y) * (y - mid.y)) <= rad2
			im.surface_set_color(Color(1.0, 0.15, 0.1, 0.3 if inside else 0.14))
			for v in CELL_TRIS:
				im.surface_add_vertex(m + v)
	if any:
		im.surface_end()



func _bounds() -> Array:
	var a: = Vector2i(-1, -1)
	var b: = Vector2i(-1, -1)
	for it in _items:
		if it.id == "b0":
			a = it.cell
		elif it.id == "b1":
			b = it.cell
	if a.x < 0 or b.x < 0:
		return []
	return [mini(a.x, b.x), mini(a.y, b.y), maxi(a.x, b.x), maxi(a.y, b.y)]


func _inside(c: Vector2i) -> bool:
	var b: = _bounds()
	if not b.is_empty():
		return c.x >= b[0] and c.y >= b[1] and c.x <= b[2] and c.y <= b[3]
	return Vector2(town._at(c).x - _center_pos().x, town._at(c).z - _center_pos().z).length() <= _rad()



func _rad() -> float:
	for it in _items:
		if it.kind == "radius":
			var a: = town._at(it.cell)
			var c: = _center_pos()
			return maxf(1.0, Vector2(a.x - c.x, a.z - c.z).length())
	return town._radius()


func _label_of(it: Dictionary) -> String:
	return "%s (%s)" % [it.name, it.id] if it.kind == "npc" else str(it.name)


func _update_info() -> void :
	var t: = "Celda bajo el ratón: "
	if _mouse_cell.x >= 0:
		t += "(%d, %d) %s%s" % [_mouse_cell.x, _mouse_cell.y, "transitable" if _walkable(_mouse_cell) else "BLOQUEADA", 
			"" if _inside(_mouse_cell) else ", fuera de la plaza"]
	else:
		t += "-"
	if _sel >= 0:
		var it: Dictionary = _items[_sel]
		t += "\nElegido: %s  (%d, %d)" % [_label_of(it), it.cell.x, it.cell.y]
		if it.kind == "radius":
			t += "  ·  radio %.1f" % _rad()
		if it.kind == "npc":
			t += "  dir %d (%s)  ·  al centro: %s" % [it.dir, DIR_NAMES[it.dir], "sí" if it.face else "no"]
		if not _walkable(it.cell):
			t += "  ·  ¡celda bloqueada!"
	if _info.text != t:
		_info.text = t


func _say(t: String) -> void :
	_status.text = t
	print("TOWNEDIT " + t)




class Overlay extends Control:
	var ed: Node

	func _draw() -> void :
		ed.call("_draw_overlay", self)


func _proj(p: Vector3) -> Vector2:
	return _cam.unproject_position(p)



func _cell_quad(c: Vector2i) -> PackedVector2Array:
	var m: = world.map.cell_center(c.x, c.y)
	m.y = world.map.height_at(m)
	return PackedVector2Array([_proj(m + Vector3(-0.5, 0, -0.5)), _proj(m + Vector3(0.5, 0, -0.5)), 
		_proj(m + Vector3(0.5, 0, 0.5)), _proj(m + Vector3(-0.5, 0, 0.5))])


func _draw_overlay(o: Control) -> void :
	var font: = ThemeDB.fallback_font
	var b: = _bounds()
	var center: = _center_pos()

	var fence: = PackedVector2Array()
	if not b.is_empty():
		var w: = world.map
		var x0: = w.cell_center(b[0], b[1]).x - 0.5
		var x1: = w.cell_center(b[2], b[1]).x + 0.5
		var z0: = w.cell_center(b[0], b[3]).z - 0.5
		var z1: = w.cell_center(b[0], b[1]).z + 0.5
		var corners: Array = [Vector2(x0, z1), Vector2(x1, z1), Vector2(x1, z0), Vector2(x0, z0), Vector2(x0, z1)]
		for i in 4:
			var a: Vector2 = corners[i]
			var e: Vector2 = corners[i + 1]
			var n: = int(ceil(a.distance_to(e)))
			for s in n:
				var p: = a.lerp(e, float(s) / n)
				var q: = Vector3(p.x, 0, p.y)
				q.y = w.height_at(q)
				fence.append(_proj(q))
		fence.append(fence[0])
	else:
		for s in 73:
			var ang: = TAU * s / 72.0
			var q: = center + Vector3(cos(ang), 0, sin(ang)) * _rad()
			q.y = world.map.height_at(q)
			fence.append(_proj(q))
	o.draw_polyline(fence, Color(1.0, 0.95, 0.3, 0.85), 2.0)

	if _mouse_cell.x >= 0:
		var q: = _cell_quad(_mouse_cell)
		q.append(q[0])
		o.draw_polyline(q, Color(1, 1, 1, 0.9), 1.5)
		var txt: = "%d, %d" % [_mouse_cell.x, _mouse_cell.y]
		_text_at(o, font, _mouse + Vector2(16, -8), txt, 14, Color(1, 1, 1) if _walkable(_mouse_cell) else Color(1, 0.45, 0.4), false)

	for p in _props:
		var at: = _proj(_prop_ground(p.cell))
		o.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -5), at + Vector2(5, 0), at + Vector2(0, 5), at + Vector2(-5, 0)]), 
			Color(0.75, 0.75, 0.8, 0.9))

	var order: Array = range(_items.size())
	order.sort_custom( func(a, c): return (1 if a == _sel else 0) < (1 if c == _sel else 0))
	for i in order:
		var it: Dictionary = _items[i]


		var pos: Vector3 = town._at(it.cell) + it.off
		if _cam.is_position_behind(pos):
			continue

		var under: Vector2i = world.map.tile_of(pos) if it.kind == "wb" else it.cell
		var bad: bool = not _walkable(under) and not it.kind in ["center", "bounds", "radius"]
		var outside: bool = not _inside(it.cell) and not it.kind in ["bounds", "radius"]
		var col: Color = KIND_COLOR[it.kind]
		if i == _sel or i == _drag:
			var q: = _cell_quad(it.cell)
			o.draw_colored_polygon(q, Color(1.0, 0.1, 0.1, 0.6) if bad else Color(0.2, 1.0, 0.35, 0.45))
		var at: = _proj(pos)
		if it.kind == "center":
			o.draw_line(at + Vector2(-9, 0), at + Vector2(9, 0), col, 2.0)
			o.draw_line(at + Vector2(0, -9), at + Vector2(0, 9), col, 2.0)
		elif it.kind == "bounds" or it.kind == "radius":
			o.draw_rect(Rect2(at - Vector2(5, 5), Vector2(10, 10)), col)
		else:
			o.draw_circle(at, 5.0, Color(1, 0.2, 0.15) if bad else col)
		if i == _sel:
			o.draw_arc(at, 12.0, 0, TAU, 24, Color(1, 1, 0.3), 2.0)
		var line1: String = it.name if it.kind != "bounds" else "Esquina"
		var line2: = "%s (%d, %d)" % [it.id, it.cell.x, it.cell.y]
		if it.kind == "radius":
			line2 = "radio %.1f" % _rad()
		if it.kind == "npc":
			line2 += "  al centro" if it.face else "  dir %d" % it.dir
		if bad:
			line2 += "  ¡BLOQUEADA!"
		elif outside:
			line2 += "  ¡FUERA!"
		var tc: = Color(1, 0.4, 0.35) if bad or outside else col
		_text_at(o, font, at + Vector2(0, 20), line1, 13, tc, true)
		_text_at(o, font, at + Vector2(0, 34), line2, 11, Color(1, 0.55, 0.5) if bad or outside else Color(0.9, 0.92, 1.0), true)


func _text_at(o: Control, font: Font, at: Vector2, t: String, size: int, col: Color, centred: bool) -> void :
	var w: = font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p: Vector2 = at - Vector2(w * 0.5, 0) if centred else at
	o.draw_string_outline(font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, Color(0, 0, 0, 0.9))
	o.draw_string(font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)




func _export() -> void :
	var text: = export_text()
	DisplayServer.clipboard_set(text)
	var path: = "user://town_edit_%s.txt" % _key
	var f: = FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(text)
		f.close()
	print("TOWNEDIT export %s\n%s\nTOWNEDIT end" % [ProjectSettings.globalize_path(path), text])
	_say("Copiado al portapapeles y guardado en %s" % ProjectSettings.globalize_path(path))




func export_text() -> String:
	var out: = PackedStringArray()
	var stamp: = Time.get_datetime_string_from_system(false, true)
	out.append("# Town editor: %s (mapa %s), %s" % [Town.town_name(_key), world.map.map_name, stamp])
	out.append("# Corto:")
	for it in _items:
		var l: = "%s (%d, %d)" % [it.id, it.cell.x, it.cell.y]
		if it.kind == "npc":
			l += " al centro" if it.face else " dir %d" % it.dir
		if it.cell != it.cell0:
			l += "  [antes (%d, %d)]" % [it.cell0.x, it.cell0.y]
		out.append("#   " + l)
	out.append("")
	var lay: Dictionary = town.layout
	if lay.is_empty():
		out.append("# Prontera no tiene entrada en TOWN_LAYOUTS: center / hero_cell / portal_cell son Town.CENTER /")
		out.append("# HERO_CELL / PORTAL_CELL, wb_portal es GameData.WB_PORTAL_CELL (+ WB_PORTAL_NUDGE), cada NPC va a su")
		out.append("# entrada de GameData.TOWN_NPCS (cell / dir / face_center) y props es GameData.TOWN_PROPS.")
	else:
		out.append("# GameData.TOWN_LAYOUTS: reemplaza la entrada \"%s\"." % _key)
	var head: = {}
	head["center"] = _cell_of("center")
	var b: = _bounds()
	if not b.is_empty():
		head["bounds"] = b
	head["hero_cell"] = _cell_of("hero_cell")
	head["portal_cell"] = _cell_of("portal_cell")
	if _has("wb_portal"):
		head["wb_portal"] = _cell_of("wb_portal")
		head["wb_nudge"] = lay.get("wb_nudge", GameData.WB_PORTAL_NUDGE)
	if lay.is_empty():
		head["radius"] = snappedf(_rad(), 0.1)
	out.append("\t\"%s\": {\"center\": %s%s," % [_key, _v(head.center), (", \"bounds\": %s" % _v(b)) if head.has("bounds") else ""])
	out.append("\t\t\"hero_cell\": %s, \"portal_cell\": %s," % [_v(head.hero_cell), _v(head.portal_cell)])
	if head.has("wb_portal"):
		out.append("\t\t\"wb_portal\": %s, \"wb_nudge\": %s," % [_v(head.wb_portal), _v(head.wb_nudge)])
	if head.has("radius"):
		out.append("\t\t\"radius\": %s," % _v(head.radius))
	out.append("\t\t\"npcs\": {")
	for it in _items:
		if it.kind != "npc":
			continue
		var spot: = {"cell": it.cell, "dir": it.dir}
		for k in it.spot:
			if not str(k) in ["cell", "dir", "face_center"]:
				spot[k] = it.spot[k]
		if it.face:
			spot["face_center"] = true
		out.append("\t\t\t%s: %s," % [_v(str(it.id)), _v(spot)])
	out.append("\t\t},")
	out.append("\t\t\"props\": [")
	for p in _props:
		var d: Dictionary = (p.def as Dictionary).duplicate()
		d["cell"] = Vector2(snappedf(p.cell.x, 0.01), snappedf(p.cell.y, 0.01))
		out.append("\t\t\t%s," % _v(d))
	out.append("\t\t],")

	var rest: Array = lay.keys().filter( func(k): return not str(k) in ["center", "bounds", "hero_cell", "portal_cell", "wb_portal", "wb_nudge", "npcs", "props"])
	for i in rest.size():
		out.append("\t\t%s: %s%s" % [_v(str(rest[i])), _v(lay[rest[i]]), "," if i < rest.size() - 1 else "},"])
	if rest.is_empty():
		out[out.size() - 1] = "\t\t]},"
	return "\n".join(out) + "\n"


func _has(id: String) -> bool:
	return _items.any( func(it): return it.id == id)


func _cell_of(id: String) -> Vector2i:
	for it in _items:
		if it.id == id:
			return it.cell
	return town._cell(id)



func _v(x) -> String:
	match typeof(x):
		TYPE_VECTOR2I:
			return "Vector2i(%d, %d)" % [x.x, x.y]
		TYPE_VECTOR2:
			return "Vector2(%s, %s)" % [_num(x.x), _num(x.y)]
		TYPE_VECTOR3:
			return "Vector3.ZERO" if x == Vector3.ZERO else "Vector3(%s, %s, %s)" % [_num(x.x), _num(x.y), _num(x.z)]
		TYPE_COLOR:
			return "Color(%s, %s, %s)" % [_num(x.r), _num(x.g), _num(x.b)] if x.a == 1.0 else "Color(%s, %s, %s, %s)" % [_num(x.r), _num(x.g), _num(x.b), _num(x.a)]
		TYPE_FLOAT:
			var s: = str(snappedf(x, 0.001))
			return s if s.contains(".") or s.contains("e") else s + ".0"
		TYPE_INT:
			return str(x)
		TYPE_BOOL:
			return "true" if x else "false"
		TYPE_STRING, TYPE_STRING_NAME:
			return "\"%s\"" % str(x).c_escape()
		TYPE_ARRAY:
			return "[" + ", ".join((x as Array).map(_v)) + "]"
		TYPE_DICTIONARY:
			var parts: = PackedStringArray()
			for k in x:
				parts.append("%s: %s" % [_v(k), _v(x[k])])
			return "{" + ", ".join(parts) + "}"
	return var_to_str(x)



func _num(f: float) -> String:
	if is_equal_approx(f, roundf(f)):
		return str(int(roundf(f)))
	return str(snappedf(f, 0.01))






func _selftest(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(1.0)
	await _shot(dir, "town_edit_0_start")
	var ri: = _find("refiner")
	if ri < 0:
		ri = _items.find(_items.filter( func(it): return it.kind == "npc")[0])
	var it: Dictionary = _items[ri]
	var from_cell: Vector2i = it.cell
	var props0: Array = _props.filter( func(p): return p.npc == it.id).map( func(p): return p.cell)
	var target: Vector2i = from_cell + Vector2i(-4, 3)

	_focus = town._at(from_cell)
	await _wait(0.3)
	await _fake_drag((it.node as Node3D).position + Vector3(0, 0.8, 0), town._at(target) + Vector3(0, 0.8, 0) + it.off)
	var props1: Array = _props.filter( func(p): return p.npc == it.id).map( func(p): return p.cell)
	var moved_ok: bool = it.cell == target
	for i in props0.size():
		moved_ok = moved_ok and (props1[i] as Vector2).is_equal_approx(props0[i] + Vector2(-4, 3))
	print("TOWNEDIT selftest drag %s %s -> %s (want %s) props %d moved %s" % [it.id, from_cell, it.cell, target, props0.size(), "OK" if moved_ok else "FAIL"])

	await _press_key(KEY_R)
	await _press_key(KEY_R)
	print("TOWNEDIT selftest dir %d face %s" % [it.dir, it.face])
	await _press_key(KEY_F)

	var ki: = _find("kafra")
	if ki >= 0:
		var k: Dictionary = _items[ki]
		var k0: Vector2i = k.cell

		_focus = town._at(k0)
		await _wait(0.3)
		await _fake_drag((k.node as Node3D).position + Vector3(0, 0.8, 0), town._at(k0 + Vector2i(5, -2)) + Vector3(0, 0.8, 0) + k.off)
		var k1: Vector2i = k.cell
		await _press_key(KEY_Z)
		print("TOWNEDIT selftest kafra %s -> %s, undo -> %s %s" % [k0, k1, k.cell, "OK" if k.cell == k0 and k1 != k0 else "FAIL"])

	var bi: = _find("radius")
	if bi >= 0:
		var r: Dictionary = _items[bi]
		var r0: = _rad()
		_focus = town._at(r.cell)
		await _wait(0.3)
		await _fake_drag(town._at(r.cell), town._at(r.cell + Vector2i(5, 0)))
		var r1: = _rad()
		var says: = export_text().contains("\"radius\": %s" % _v(snappedf(r1, 0.1)))
		await _press_key(KEY_Z)
		print("TOWNEDIT selftest radius %.1f -> %.1f export %s, undo -> %.1f %s" % [r0, r1, says, _rad(), 
			"OK" if r1 > r0 + 4.0 and says and is_equal_approx(_rad(), r0) else "FAIL"])
	_sel = ri
	_mouse = _proj(town._at(it.cell)) + Vector2(60, 40)
	await _wait(0.5)
	await _shot(dir, "town_edit_1_moved")
	await _press_key(KEY_C, true)
	var saved: = FileAccess.get_file_as_string("user://town_edit_%s.txt" % _key)

	var clip: = DisplayServer.clipboard_get().replace("\r\n", "\n")
	print("TOWNEDIT selftest export %d chars, clipboard %s" % [saved.length(), "OK" if clip == saved else "differs"])

	_focus = town._at(it.cell)
	_dist = 22.0
	await _wait(0.5)
	await _shot(dir, "town_edit_2_close")
	print("TOWNEDIT done")
	get_tree().quit()


func _find(id: String) -> int:
	for i in _items.size():
		if _items[i].id == id:
			return i
	return -1


func _fake_drag(from: Vector3, to: Vector3) -> void :
	var a: = _proj(from)
	var b: = _proj(to)
	var press: = InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = a
	Input.parse_input_event(press)
	await _frames(2)
	for s in range(1, 9):
		var m: = InputEventMouseMotion.new()
		m.position = a.lerp(b, s / 8.0)
		m.relative = (b - a) / 8.0
		Input.parse_input_event(m)
		await _frames(2)
	var up: = InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = b
	Input.parse_input_event(up)
	await _frames(3)


func _press_key(code: Key, ctrl: = false) -> void :
	var e: = InputEventKey.new()
	e.keycode = code
	e.pressed = true
	e.ctrl_pressed = ctrl
	Input.parse_input_event(e)
	await _frames(2)
	var u: = e.duplicate() as InputEventKey
	u.pressed = false
	Input.parse_input_event(u)
	await _frames(2)


func _frames(n: int) -> void :
	for i in n:
		await get_tree().process_frame


func _wait(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout


func _shot(dir: String, shot: String) -> void :
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, shot])
