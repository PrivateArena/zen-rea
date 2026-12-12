extends Node











var world: World
var week: = ""
var lineup: Array = []
var ranked: = false
var build_name: = ""

var level: = 1
var beaten: = 0

var fights: = 0
var mvps: Array[String] = []
var best_jump: = 0

var state: = "load"

var t: = 0.0
var dealt: = 0.0



var _meter0: = 0.0
var fury: = false

var judged: = 0
var _judge_in: = 0.0

var _judge_fx: Array = []

var run_t: = 0.0
var mvp: = ""

var _layer: CanvasLayer
var _box: PanelContainer
var _level_l: Label
var _mvp_l: Label
var _time_bar: ProgressBar
var _time_fill: StyleBoxFlat
var _time_l: Label
var _best_l: Label
var _steps: HBoxContainer


func _init(w: World, p_week: String, p_ranked: bool, name_line: = "") -> void :
	world = w
	week = p_week
	ranked = p_ranked
	build_name = name_line
	lineup = GameData.rush_lineup(week)


func _ready() -> void :
	name = "BossRush"
	_build_ui()
	mvp = GameData.rush_mvp(lineup, 1)
	var raid: MvpRaid = world.raid
	raid.mvp = mvp
	raid.data = arena_data(mvp)
	raid.color = raid.data.color
	raid._enter()


func _exit_tree() -> void :
	if _layer != null and is_instance_valid(_layer):
		_layer.queue_free()



static func arena_data(id: String) -> Dictionary:
	var d: Dictionary = (GameData.RAIDS[id] as Dictionary).duplicate()
	d["arena"] = GameData.WB_ARENA
	d["radius"] = GameData.WB_ARENA_RADIUS
	d["title"] = UiKit.tr_later("Coliseo del Rush")
	return d



func on_boss(e: Enemy) -> void :
	e.max_hp = GameData.rush_hp(level)
	e.hp = e.max_hp
	e.damage *= (1.0 + GameData.RUSH_DMG_STEP * fights) * GameData.BUILD_CUT_DMG
	state = "fight"
	t = 0.0
	dealt = 0.0
	_meter0 = world.party_dealt()
	fury = false
	judged = 0
	_judge_in = 0.0
	_judge_clear()
	world.hud.announce(tr("Nv %d") % level, Color(1.0, 0.82, 0.35), 
		"%s  ·  %d/%d" % [tr(str(GameData.MONSTERS[mvp].name)), posmod(fights, lineup.size()) + 1, lineup.size()])
	_refresh_ui()




func on_hit(e: Enemy, amount: float) -> void :
	if state == "fight" and e == world.raid.boss and amount > 0.0:
		dealt += amount



func cast_mult() -> float:
	return maxf(GameData.RUSH_CAST_MIN, 1.0 - GameData.RUSH_CAST_STEP * fights) * (GameData.RUSH_FURY_CAST if fury else 1.0)



func on_kill(e: Enemy) -> void :
	if state != "fight":
		return
	state = "break"
	beaten = level
	fights += 1
	mvps.append(mvp)
	Save.set_rush_best(week, beaten)
	var raid: MvpRaid = world.raid
	raid._clear_mechanics()
	raid.boss = null
	_judge_clear()
	for m in world.enemies.duplicate():
		if m != e:
			world.banish_enemy(m)

	dealt = maxf(maxf(dealt, world.party_dealt() - _meter0), e.max_hp)
	var dps: = dealt / maxf(0.25, t)
	var want: = 1.0 + log(maxf(1.0, dps * GameData.RUSH_TARGET / GameData.RUSH_BASE_HP)) / log(GameData.RUSH_GROWTH)
	var nxt: = clampi(floori(want), level + 1, level + GameData.RUSH_JUMP_MAX)
	var jump: = nxt - level
	best_jump = maxi(best_jump, jump)
	level = nxt
	for h in world.heroes:
		if not h.downed:
			h.hp = minf(h.max_hp, h.hp + h.max_hp * GameData.RUSH_HEAL)
	Vfx.column(world.fx_root, e.position, world.raid.color)
	Vfx.burst(world.fx_root, e.position, 5.0, Color(1.0, 0.85, 0.45))
	world.shake(0.6)
	world.play_sound("job_levelup", 0.0, -2.0)
	var sub: = tr("%s en %.1f s") % [tr(str(GameData.MONSTERS[str(e.id)].name)), t]
	if jump > 1:
		sub += "  ·  " + tr("¡Saltas %d niveles!") % jump
	world.hud.announce(tr("¡Nivel %d superado!") % beaten, Color(1.0, 0.85, 0.4), sub)
	_refresh_ui()
	get_tree().create_timer(GameData.RUSH_BREATH, false).timeout.connect(_next)


func _next() -> void :
	if state != "break" or world == null or not world.running:
		return


	mvp = GameData.rush_mvp(lineup, fights + 1)
	state = "load"
	world.raid.rush_next(mvp, arena_data(mvp))
	_refresh_ui()



func hero_fell() -> void :
	if state in ["fight", "break", "load"]:
		_finish(tr("¡Caíste!"))


func _process(delta: float) -> void :
	if world == null or not world.running or world.get_tree().paused:
		return
	_place_ui()
	if state != "fight":
		return
	t += delta
	run_t += delta
	if not fury and t >= GameData.RUSH_LIMIT:
		_go_fury()
	if t >= GameData.RUSH_LIMIT + GameData.RUSH_JUDGE:
		_judge_in -= delta
		if _judge_in <= 0.0:
			_judge_in = GameData.RUSH_JUDGE_EVERY
			_judgement()
	_refresh_ui()



func _go_fury() -> void :
	fury = true
	var b: Enemy = world.raid.boss
	if b != null and is_instance_valid(b):
		b.damage *= GameData.RUSH_FURY_DMG
		b.speed *= GameData.RUSH_FURY_SPEED
		Vfx.ring(world.fx_root, b.position, 6.0, Color(1.0, 0.2, 0.15), 0.7)
		b.visual.tint = Color(1.0, 0.55, 0.5)
	world.shake(0.8)
	world.play_sound("warning", 0.0, 2.0)
	world.hud.announce(tr("¡Furioso!"), Color(1.0, 0.35, 0.3), tr("En %d s empieza su juicio: daño que no se esquiva, cada vez más fuerte") % roundi(GameData.RUSH_JUDGE))








func _judgement() -> void :
	var b: Enemy = world.raid.boss
	judged += 1
	if GameData.has_meta("rush_judge_log"):
		print("JUDGE mark %d at %d ms" % [judged, Time.get_ticks_msec()])
	if judged == 1:
		world.hud.announce(tr("¡Juicio del MVP!"), Color(1.0, 0.3, 0.25), tr("Cada vez más fuerte: derrótalo ya"))
		world.play_sound("warning", 0.0, 2.0)
	_judge_sigils()
	if b != null and is_instance_valid(b):
		Vfx.burst(world.fx_root, b.position, 5.0, Color(1.0, 0.25, 0.15))
		world.spawn_fx("hell_in", b.position, 1.4, 1.0)
	world.play_sound("curse", 0.2, -6.0)
	for h in world.heroes:
		if is_instance_valid(h) and not h.downed and h.hp > 0.0:
			Vfx.telegraph_circle(world.fx_root, h.position, 2.2, GameData.RUSH_JUDGE_WARN)
			Vfx.magic_circle(world.fx_root, h.position + Vector3(0, 0.06, 0), 2.4, Color(1.0, 0.2, 0.12, 0.8), GameData.RUSH_JUDGE_WARN + 0.3, "mvp_rune", 2.5)
	var pct: = GameData.RUSH_JUDGE_PCT * pow(GameData.RUSH_JUDGE_GROW, judged - 1)


	var me: WeakRef = weakref(self)
	get_tree().create_timer(GameData.RUSH_JUDGE_WARN, false).timeout.connect( func():
		var r = me.get_ref()
		if r != null:
			r._judge_strike(pct))




func _judge_strike(pct: float) -> void :
	if state != "fight" or world == null or not world.running:
		return
	world.shake(0.7 + minf(0.8, 0.06 * judged))
	world.hud.flash(Color(1.0, 0.1, 0.05), 0.45, minf(0.55, 0.25 + 0.04 * judged))
	world.play_sound("thunder", 0.1, -2.0)
	world.play_sound("meteor", 0.1, -6.0)
	world.hurt_what = "Juicio del MVP"
	if GameData.has_meta("rush_judge_log"):
		print("JUDGE strike %d at %d ms" % [judged, Time.get_ticks_msec()])
	var b: Enemy = world.raid.boss
	for h in world.heroes:
		if not is_instance_valid(h) or h.downed or h.hp <= 0.0:
			continue
		var at: = h.position


		world.spawn_fx("lord", at, 0.9, 1.0)
		world.spawn_fx("firepillar", at, 1.3, 1.0)
		world.spawn_fx("lightning", at, 1.8, 1.0)
		world.spawn_fx("hell_in", at, 1.4, 1.0)
		Vfx.column(world.fx_root, at, Color(1.0, 0.2, 0.1))
		Vfx.strike_circle(world.fx_root, at, 2.4, Color(1.0, 0.25, 0.12))
		Vfx.burst(world.fx_root, at + Vector3(0, 0.6, 0), 3.0, Color(1.0, 0.35, 0.2))

		if b != null and is_instance_valid(b):
			var d: = (at - b.position) * Vector3(1, 0, 1)
			if d.length() > 0.5:
				Vfx.strike_line(world.fx_root, b.position, d.normalized(), d.length(), 0.6, Color(1.0, 0.2, 0.1))
		h.take_damage(h.max_hp * pct, world, null, true, true)



func _judge_sigils() -> void :
	var raid: MvpRaid = world.raid
	if _judge_fx.is_empty():
		var at: = raid.center + Vector3(0, 0.08, 0)
		var outer = Vfx.magic_circle(world.fx_root, at, raid.radius * 0.95, Color(1.0, 0.15, 0.08, 0.55), 0.0, "mvp_hexa", 0.3)
		var inner = Vfx.magic_circle(world.fx_root, at, raid.radius * 0.6, Color(1.0, 0.35, 0.15, 0.5), 0.0, "mvp_rune", -0.5)
		for c in [outer, inner]:
			if c != null:
				_judge_fx.append(c)
		Vfx.ring(world.fx_root, at, raid.radius, Color(1.0, 0.2, 0.1), 0.8)

	for c in _judge_fx:
		if is_instance_valid(c):
			(c as Node3D).scale = Vector3.ONE * (1.0 + 0.02 * minf(10.0, judged))
			if c is GeometryInstance3D:
				(c as GeometryInstance3D).transparency = maxf(0.0, 0.45 - 0.04 * judged)


func _judge_clear() -> void :
	for c in _judge_fx:
		if is_instance_valid(c):
			(c as Node).queue_free()
	_judge_fx.clear()

func _finish(word: String) -> void :
	if state == "done":
		return
	state = "done"
	_judge_clear()
	var raid: MvpRaid = world.raid
	raid._clear_mechanics()
	raid.state = "won"
	var b: Enemy = raid.boss
	if b != null and is_instance_valid(b) and not b.dead:
		b.hold = 999.0
	var res: = {"level": beaten, "fights": fights, "time": roundi(run_t), "word": word, "week": week, "ranked": ranked, 
		"mvps": mvps.duplicate(), "jump": best_jump, "build": build_name, "at": level}
	world.hud.announce(word, Color(1.0, 0.6, 0.4), tr("Nivel alcanzado: %d") % beaten if beaten > 0 else tr("Ningún MVP derrotado"))
	world.play_sound("job_levelup", 0.0, -4.0)
	world.get_tree().create_timer(1.8, false).timeout.connect( func(): world.menus.show_rush_result(res))






const PANEL_W: = 190.0


func _build_ui() -> void :
	_layer = CanvasLayer.new()
	_layer.layer = 4
	world.add_child(_layer)
	_box = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.05, 0.12, 0.7)
	sb.border_color = Color(1.0, 0.66, 0.3, 0.6)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 4
	sb.content_margin_bottom = 7
	sb.shadow_color = Color(1.0, 0.55, 0.2, 0.18)
	sb.shadow_size = 6
	_box.add_theme_stylebox_override("panel", sb)
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.custom_minimum_size.x = PANEL_W
	_layer.add_child(_box)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 1)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(col)
	var cap: = _label(tr("RUSH DE MVP"), 10, Color(1.0, 0.62, 0.35))
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(cap)
	_level_l = _label("", 26, Color(1.0, 0.86, 0.45))
	_level_l.add_theme_font_override("font", UiKit.FONT_TITLE)
	_level_l.add_theme_constant_override("outline_size", 7)
	_level_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_level_l)
	_mvp_l = _label("", 11, Color(0.86, 0.84, 0.96))
	_mvp_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mvp_l.clip_text = true
	col.add_child(_mvp_l)
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(row)
	_time_bar = ProgressBar.new()
	_time_bar.show_percentage = false
	_time_bar.max_value = 1.0
	_time_bar.custom_minimum_size = Vector2(0, 6)
	_time_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_time_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_time_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg: = StyleBoxFlat.new()
	bg.bg_color = Color(1, 1, 1, 0.1)
	bg.set_corner_radius_all(3)
	_time_fill = StyleBoxFlat.new()
	_time_fill.bg_color = Color(0.45, 0.8, 1.0)
	_time_fill.set_corner_radius_all(3)
	_time_bar.add_theme_stylebox_override("background", bg)
	_time_bar.add_theme_stylebox_override("fill", _time_fill)
	row.add_child(_time_bar)
	_time_l = _label("", 11, Color(0.85, 0.95, 1.0))
	_time_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(_time_l)
	var foot: = HBoxContainer.new()
	foot.add_theme_constant_override("separation", 4)
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(foot)

	_steps = HBoxContainer.new()
	_steps.add_theme_constant_override("separation", 3)
	_steps.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_steps.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(_steps)
	for i in lineup.size():
		var dot: = ColorRect.new()
		dot.custom_minimum_size = Vector2(9, 4)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_steps.add_child(dot)
	_best_l = _label("", 10, Color(0.8, 0.76, 0.62))
	foot.add_child(_best_l)
	_refresh_ui()


func _label(text: String, size: int, color: Color) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_override("font", Hud.RO_FONT_BOLD)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.08, 0.95))
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l




func _place_ui() -> void :
	if _box == null:
		return
	var view: = _box.get_viewport_rect().size
	var tw = world.hud.get("_time_window")
	var k: = 1.0
	var right: = view.x
	if tw is Control:
		k = (tw as Control).scale.x
		if (tw as Control).visible:
			right = (tw as Control).position.x
	_box.scale = Vector2(k, k)
	_box.position = Vector2(right - 10.0 - _box.size.x * k, 8.0)



	var bp = world.hud.get("_boss_panel")
	if bp is Control and (bp as Control).visible:
		var b: = bp as Control
		if _box.position.x < b.position.x + b.size.x * b.scale.x + 8.0:
			_box.position.y = b.position.y + b.size.y * b.scale.y + 6.0


func _refresh_ui() -> void :
	if _level_l == null:
		return
	_level_l.text = tr("Nv %d") % level
	_mvp_l.text = "%s  ·  %d/%d" % [tr(str(GameData.MONSTERS.get(mvp, {}).get("name", mvp))), posmod(fights - (1 if state == "break" else 0), maxi(1, lineup.size())) + 1, lineup.size()]
	var lim: = GameData.RUSH_LIMIT
	if state == "fight" and fury:
		var left: = maxf(0.0, lim + GameData.RUSH_JUDGE - t)
		_time_bar.value = left / GameData.RUSH_JUDGE
		_time_fill.bg_color = Color(1.0, 0.28, 0.22)
		_time_l.text = tr("Juicio %d s") % ceili(left) if judged == 0 else tr("Juicio x%d") % judged
		_time_l.add_theme_color_override("font_color", Color(1.0, 0.55, 0.45))

		if judged > 0:
			_time_bar.value = 0.6 + 0.4 * absf(sin(Time.get_ticks_msec() * 0.006))
	else:
		var left: = maxf(0.0, lim - t) if state == "fight" else lim
		_time_bar.value = left / lim
		_time_fill.bg_color = Color(0.45, 0.8, 1.0).lerp(Color(1.0, 0.7, 0.25), 1.0 - left / lim)
		_time_l.text = "%d s" % ceili(left)
		_time_l.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0))
	var now_i: = posmod(fights - (1 if state == "break" else 0), maxi(1, lineup.size()))
	for i in _steps.get_child_count():
		var dot: = _steps.get_child(i) as ColorRect
		dot.color = Color(1.0, 0.8, 0.35) if i == now_i else Color(0.4, 0.36, 0.5, 0.8)
	_best_l.text = tr("Superados: %d") % beaten
