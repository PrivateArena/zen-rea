extends RefCounted










const TILE_W: = 248.0
const ART: = Vector2(236, 108)



static func show(m, class_id: String) -> void :
	var world = m.world
	m._mode = "teleporter"
	var body: VBoxContainer = m._ro_screen("nearQ", 3 * TILE_W + 40)
	body.add_child(m._npc_header("npc_teleporter", "nearQ", TranslationServer.translate("Las distancias no son más que una ilusión... y yo sé dónde se rompe. ¿Adónde quieres ir?"), 620))
	var client: bool = world.net.is_client()
	var open: bool = Save.hell10_done()

	var horde_open: bool = Save.danger_done(GameData.DANGER_HORDE_OPEN)
	var lock: = TranslationServer.translate("Vence a un MVP en Infierno 10 para abrirlo.")
	var tiles: Array = []
	var rush_script: GDScript = load("res://scripts/ui/rush_window.gd")



	tiles.append(_tile(m, {
		"title": TranslationServer.translate("Rush de MVP"), "ribbon": TranslationServer.translate("Nuevo"), "accent": Color(0.95, 0.45, 0.15), 
		"desc": TranslationServer.translate("Los MVP de la semana, uno tras otro. Cuanto más lejos llegas, más premio."), 
		"rewards": [["sign_shop", TranslationServer.translate("Zeny")], ["oridecon", TranslationServer.translate("Refinado")], ["card_slot", TranslationServer.translate("Cartas MVP")]], 
		"art": _rays_art(Color(1.0, 0.5, 0.2), GameData.rush_lineup(Player.iso_week(int(Time.get_unix_time_from_system()))).slice(0, 3), Color(0.13, 0.05, 0.03)), 
		"go": func(): rush_script.show(m, class_id), "enabled": not client and open, "locked": "" if open else lock}))
	var wb_boss: = str(GameData.get_meta("wb_boss_now", "baphomet"))
	tiles.append(_tile(m, {
		"title": TranslationServer.translate("Jefe del Mundo"), "accent": Color(0.85, 0.22, 0.25), 
		"desc": TranslationServer.translate("Un MVP gigante contra toda la comunidad. Cambia cada lunes y tu build no se gasta."), 
		"rewards": [["poring_coin", TranslationServer.translate("Poring Coin")], ["star_crumb", TranslationServer.translate("Star Crumb")], ["hel_tear", TranslationServer.translate("Lágrima de Hel")]], 
		"art": _rays_art(Color(0.95, 0.28, 0.25), [wb_boss], Color(0.12, 0.03, 0.07)), 
		"go": func(): m.show_world_boss(class_id), "enabled": not client}))
	var horde_script = m.HordeWindow
	tiles.append(_tile(m, {
		"title": TranslationServer.translate("Modo Horda"), "accent": Color(0.55, 0.35, 0.9), 
		"desc": TranslationServer.translate("Sin MVP: monstruos sin parar hasta que caigas. Para builds de área."), 
		"rewards": [["", TranslationServer.translate("EXP")], ["card_slot", TranslationServer.translate("Cartas Eternas")], ["card_slot", TranslationServer.translate("Cartas MVP")]], 
		"art": _map_art(str(GameData.STAGES.get("orc_dun", {}).get("map", "")), "orc_skeleton", Color(0.2, 0.1, 0.35)), 
		"go": func(): horde_script.show(m, class_id), "enabled": not client and horde_open, 
		"locked": "" if horde_open else (TranslationServer.translate("Vence a un MVP en Infierno %d para abrirlo.") % GameData.hell_level(GameData.DANGER_HORDE_OPEN))}))
	tiles.append(_tile(m, {
		"title": TranslationServer.translate("Emperium Festival"), "accent": Color(0.85, 0.62, 0.12), 
		"desc": TranslationServer.translate("Rompe todos los Emperiums que puedas en 60 segundos. Premio una vez al día."), 
		"rewards": [["sign_shop", TranslationServer.translate("Zeny")], ["oridecon", TranslationServer.translate("Refinado")], ["star_crumb", TranslationServer.translate("Star Crumb")]], 
		"art": _map_art("comodo", "item_emperium", Color(0.25, 0.15, 0.05)), 
		"go": func(): m.show_festival(), "enabled": true}))
	var st: Dictionary = GameData.STAGES[GameData.TRAINING_STAGE]
	tiles.append(_tile(m, {
		"title": TranslationServer.translate("Campo de entrenamiento"), "accent": Color(0.25, 0.65, 0.4), 
		"desc": TranslationServer.translate("Muñecos para medir tu daño y probar equipo. Tu grupo viene contigo."), 
		"rewards": [], 
		"art": _map_art(str(st.map), "training_dummy", Color(0.05, 0.2, 0.1)), 
		"go": func(): m._start_training(class_id), "enabled": not client}))
	var grid: = HFlowContainer.new()
	grid.alignment = FlowContainer.ALIGNMENT_CENTER
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	grid.custom_minimum_size.x = 3 * TILE_W + 20
	body.add_child(grid)
	for tl in tiles:
		grid.add_child(tl.card)
	if client:
		body.add_child(m._ro_text(TranslationServer.translate("Solo el líder del grupo puede llevar al grupo."), 10, Color(0.6, 0.25, 0.2)))
	var footer: = HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	body.add_child(footer)
	var close: Button = m._ro_button(TranslationServer.translate("Cerrar"), m._back_to_hub)
	footer.add_child(close)
	var first: Button = null
	for tl in tiles:
		if not (tl.button as Button).disabled:
			first = tl.button
			break
	(first if first != null else close).grab_focus.call_deferred()



static func _tile(m, o: Dictionary) -> Dictionary:
	var accent: Color = o.accent
	var locked: = str(o.get("locked", ""))
	var card: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.985, 0.98, 1.0)
	sb.border_color = accent.lerp(Color(0.75, 0.75, 0.8), 0.55 if locked != "" else 0.15)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 6
	sb.content_margin_bottom = 7
	sb.shadow_color = Color(accent.darkened(0.5), 0.22)
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(0, 2)
	card.add_theme_stylebox_override("panel", sb)
	card.custom_minimum_size = Vector2(TILE_W, 0)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	card.add_child(col)

	var frame: = PanelContainer.new()
	var fb: = StyleBoxFlat.new()
	fb.bg_color = Color(0.08, 0.06, 0.12)
	fb.set_corner_radius_all(7)
	fb.set_content_margin_all(0)
	frame.add_theme_stylebox_override("panel", fb)
	frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(frame)
	var art: Control = o.art
	frame.add_child(art)
	if locked != "":
		var veil: = ColorRect.new()
		veil.color = Color(0.05, 0.04, 0.08, 0.62)
		veil.size = ART
		veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.add_child(veil)
		var lk: = UiKit.label(TranslationServer.translate("Bloqueado"), 15, Color(1.0, 0.88, 0.6), true)
		lk.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		lk.add_theme_constant_override("outline_size", 5)
		lk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lk.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lk.size = ART
		art.add_child(lk)
	if str(o.get("ribbon", "")) != "":
		art.add_child(_ribbon(str(o.ribbon), accent))
	var title: = UiKit.label(str(o.title), 15, accent.darkened(0.35) if locked == "" else Color(0.45, 0.45, 0.52), true)
	col.add_child(title)
	var d: = UiKit.label(locked if locked != "" else str(o.desc), 11, Color(0.6, 0.25, 0.15) if locked != "" else Color(0.28, 0.29, 0.38), locked != "")
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(TILE_W - 14, 30)
	d.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	col.add_child(d)




	var pay: = HFlowContainer.new()
	pay.add_theme_constant_override("h_separation", 4)
	pay.add_theme_constant_override("v_separation", 3)
	pay.custom_minimum_size = Vector2(TILE_W - 12, 24)
	col.add_child(pay)
	var rewards: Array = o.get("rewards", [])
	if rewards.is_empty():
		var none: = UiKit.label(TranslationServer.translate("Sin premios: solo para probar"), 10, UiKit.MUTED)
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.custom_minimum_size.x = TILE_W - 12
		pay.add_child(none)
	for r in rewards:
		pay.add_child(_chip(m, str(r[0]), str(r[1]), accent))

	var push: = Control.new()
	push.size_flags_vertical = Control.SIZE_EXPAND_FILL
	push.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(push)
	var row: = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	col.add_child(row)
	var go: Button = m._ro_button(TranslationServer.translate("Ir"), o.go, bool(o.enabled))
	go.custom_minimum_size.x = 84
	row.add_child(go)
	return {"card": card, "button": go}


static func _ribbon(text: String, accent: Color) -> Control:
	var ribbon: = PanelContainer.new()
	var rb: = StyleBoxFlat.new()
	rb.bg_color = Color(accent, 0.92)
	rb.corner_radius_bottom_right = 8
	rb.corner_radius_top_left = 7
	rb.content_margin_left = 8
	rb.content_margin_right = 9
	rb.content_margin_top = 2
	rb.content_margin_bottom = 3
	ribbon.add_theme_stylebox_override("panel", rb)
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rl: = UiKit.label(text.to_upper(), 10, Color.WHITE, true)
	rl.add_theme_color_override("font_outline_color", Color(accent.darkened(0.6), 0.9))
	rl.add_theme_constant_override("outline_size", 3)
	ribbon.add_child(rl)
	return ribbon



static func _chip(m, icon: String, text: String, accent: Color) -> Control:
	var chip: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = accent.lerp(Color.WHITE, 0.86)
	sb.border_color = accent.lerp(Color.WHITE, 0.45)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(9)
	sb.content_margin_left = 4 if icon != "" else 7
	sb.content_margin_right = 7
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	chip.add_theme_stylebox_override("panel", sb)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	chip.add_child(row)
	if icon != "":
		var ic: = UiKit.icon_rect(m._item_icon(icon), 18)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(ic)
	var l: = UiKit.label(text, 10, accent.darkened(0.45), true)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(l)
	return chip



static func _map_art(map: String, mob: String, tint: Color) -> Control:
	var art: = Control.new()
	art.custom_minimum_size = ART
	art.clip_contents = true
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg: = ColorRect.new()
	bg.color = tint
	bg.size = ART
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.add_child(bg)
	var path: = "res://assets/ro/ui/map/%s.png" % map
	if map != "" and ResourceLoader.exists(path):
		var pic: = TextureRect.new()
		pic.texture = load(path)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.size = ART
		pic.modulate = Color(0.9, 0.9, 0.95)
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.add_child(pic)
	art.add_child(_shade(tint))
	var spr: RoSprite = RoAssets.sprite([mob]) if mob != "" else null
	if spr != null:
		var mv: = UiKit.icon_rect(spr.get_frame(0, 0), 0)
		mv.size = Vector2(spr.canvas_size)
		mv.position = Vector2(ART.x - 46, ART.y - 10) - Vector2(spr.origin)
		art.add_child(mv)
	return art



static func _rays_art(color: Color, ids: Array, dark: Color) -> Control:
	var art: = Control.new()
	art.custom_minimum_size = ART
	art.clip_contents = true
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg: = ColorRect.new()
	bg.color = dark
	bg.size = ART
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.add_child(bg)
	var rays: = UiKit.rays(Color(color, 0.85), 260)
	rays.position = Vector2(ART.x * 0.5 - 130, ART.y * 0.5 - 130)
	rays.pivot_offset = Vector2(130, 130)
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.add_child(rays)
	var spin: = rays.create_tween().set_loops().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	spin.tween_property(rays, "rotation", TAU, 22.0).as_relative()
	var wb_script: GDScript = load("res://scripts/core/world_boss.gd")
	var n: = ids.size()

	var order: Array = [1, 0, 2] if n == 3 else range(n)
	for oi in order:
		var i: = int(oi)
		if i >= n:
			continue
		var tex: Texture2D = wb_script.boss_picture(str(ids[i]))
		if tex == null:
			continue
		var pic: = TextureRect.new()
		pic.texture = tex
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var big: bool = n == 1 or i == 1
		var sz: = Vector2(96, 96) if big else Vector2(74, 74)
		var cx: float = ART.x * 0.5 + (0.0 if n == 1 else (i - 1) * 70.0)
		pic.size = sz
		pic.position = Vector2(cx - sz.x * 0.5, ART.y - sz.y - 2)
		if not big:
			pic.modulate = Color(0.75, 0.72, 0.8)
		art.add_child(pic)
	art.add_child(_shade(dark))
	return art




static func _shade(col: Color) -> TextureRect:
	var g: = Gradient.new()
	g.set_color(0, Color(col, 0.0))
	g.set_color(1, Color(col, 0.55))
	var gt: = GradientTexture2D.new()
	gt.gradient = g
	gt.fill_to = Vector2(0, 1)
	gt.width = 4
	gt.height = 64
	var r: = TextureRect.new()
	r.texture = gt
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.size = ART
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r
