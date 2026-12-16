class_name RoStatusWindow
extends Control
const DarkUi = preload("res://scripts/ui/dark_ui.gd")





const ROOT: = "res://assets/ro/ui/skin/basic_interface/"
const SIZE: = Vector2(280, 120)
const TITLE_H: = 17.0
const ROW_Y: = [6, 22, 38, 54, 70, 86]
const STATS: = ["str", "agi", "vit", "int", "dex", "luk"]

var player: Player

var show_title: = true
var _bg: Texture2D
var _title: Texture2D
var _font: Font = preload("res://assets/ro/fonts/SCDream4.otf")
var _bold: Font = preload("res://assets/ro/fonts/SCDream6.otf")


func _ready() -> void :

	set_meta("dk_drawn", true)
	var sz: = SIZE if show_title else SIZE - Vector2(0, TITLE_H)
	custom_minimum_size = sz
	size = sz
	texture_filter = RoAssets.ui_filter()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg = _load("statwin0_bg")
	_title = _load("titlebar_fix")


	var top: = TITLE_H if show_title else 0.0
	for i in STATS.size():
		_zone(Rect2(3, top + ROW_Y[i] - 1, 101, 15), STATS[i])
	for i in 4:
		_zone(Rect2(116, top + 3 + i * 16, 79, 15), ["atk", "matk", "hit", "crit"][i])
		_zone(Rect2(198, top + 3 + i * 16, 78, 15), ["def", "mdef", "flee", "aspd"][i])
	_refresh_zones()


var _zones: = {}


func _zone(r: Rect2, key: String) -> void :
	var z: = Control.new()
	z.position = r.position
	z.size = r.size
	z.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(z)
	_zones[key] = z



func _refresh_zones() -> void :
	if player == null:
		return
	for key in _zones:
		(_zones[key] as Control).set_meta("hover", _info(str(key)))


const TIP_COLOR: = Color(0.35, 0.5, 0.9)



static func _split() -> bool:
	return GameData.get_script().get_script_constant_map().has("SKILL_SCALE")




const AURA_COLOR: = Color(0.5, 0.3, 0.8)
func _aura_bonus(key: String) -> int:
	if player == null or not key in ["str", "int"]:
		return 0

	return roundi(player.buff_stat_worth(key) * GameData.RO_STAT_PER_PICK)


func _info(key: String) -> Dictionary:
	var p: = player
	var pct: = func(v: float) -> String: return "%d%%" % roundi(v * 100.0)
	if GameData.STATS.has(key):
		var s: Dictionary = GameData.STATS[key]
		var picks: = int(p.stats[key])
		var lines: = [[tr("Valor"), big(p.ro_stat(key) + _aura_bonus(key))]]








		var for_skills: = 1.0 + p.skill_stat(key) * GameData.RO_STAT_PER_PICK
		if roundi(for_skills) != roundi(p.capped_ro(key)):
			lines.append([tr("Para tus habilidades"), big(for_skills), Color(0.2, 0.45, 0.2)])
			lines.append([tr("Para lo demás"), big(p.capped_ro(key)), Color(0.2, 0.45, 0.2)])
		else:
			lines.append([tr("Valor efectivo"), big(p.capped_ro(key)), Color(0.2, 0.45, 0.2)])



		var parts: Dictionary = p.stat_parts(key)
		lines.append([tr("Base (clase y perfil)"), big(float(parts.base) * GameData.RO_STAT_PER_PICK)])
		lines.append([tr("Ganado en la partida"), "+" + big(float(parts.run) * GameData.RO_STAT_PER_PICK)])
		if float(parts.raw_pct) > 0.0:
			var shown: = "%+d%%" % roundi(float(parts.raw_pct) * 100.0)

			if float(parts.pct) < float(parts.raw_pct) - 0.001:
				shown = "%+d%% → %+d%%" % [roundi(float(parts.raw_pct) * 100.0), roundi(float(parts.pct) * 100.0)]
			lines.append([tr("% de objetos"), shown, Color(0.45, 0.3, 0.7)])
		if picks > 0:
			lines.append([tr("Mejoras elegidas en la partida"), "+%d" % picks])


		var share: Dictionary = p.stat_share(key)
		if not share.is_empty():
			lines.append([tr("Parte de tu daño"), "", Color(0.6, 0.35, 0.1)])
		var share_names: = {"skill": tr("· Habilidades mágicas") if key == "int" else tr("· Habilidades físicas"), 
			"basic": tr("· Ataque básico"), "proc": tr("· Procs")}
		for k in ["skill", "basic", "proc"]:
			if share.has(k):
				lines.append([share_names[k], "%d%%" % roundi(float(share[k]) * 100.0), Color(0.6, 0.35, 0.1)])
		if _aura_bonus(key) > 0:



			var lent: = roundi(p.buff_stat(key) * GameData.RO_STAT_PER_PICK)
			var shown: = "+%d" % _aura_bonus(key)
			if lent > _aura_bonus(key) + 1:
				shown = "+%d → +%d" % [lent, _aura_bonus(key)]
			lines.append([tr("Ninja Aura"), shown, AURA_COLOR])
		return {"title": "%s  ·  %s" % [tr(str(s.name)), tr(str(s.full))], "color": TIP_COLOR, "lines": lines, 
			"desc": tr(str(s.desc)) + """
""" + tr("Pasado el tope, cada punto vale la mitad, salvo para tus habilidades.")}
	match key:
		"atk":
			return {"title": tr("Ataque"), "color": TIP_COLOR, 
				"desc": tr("El daño de tu ataque básico: el del arma más tu FUE (o tu INT, si tu clase pega con magia), por tus bonus de daño.") if _split()
					else tr("El daño de tu ataque básico: el del arma más tu FUE, por tus bonus de daño. No cambia el de tus habilidades.")}
		"matk":
			return {"title": tr("Ataque mágico"), "color": TIP_COLOR, 
				"desc": tr("INT × 2, de referencia. Lo que cuenta es la INT: sube el daño, el área y el doble lanzamiento de las habilidades mágicas.") if _split()
					else tr("INT × 2, de referencia. Lo que cuenta es la INT: sube el daño, el área y el doble lanzamiento de todas tus habilidades.")}
		"hit":
			return {"title": tr("Precisión"), "color": TIP_COLOR, 
				"desc": tr("Nivel + DES, de referencia: tus golpes no fallan nunca. Un elemento malo contra el monstruo les quita daño, pero siempre pegan.")}
		"crit":
			var lines: = [[tr("Probabilidad"), "%s  (%s 100%%)" % [pct.call(p.crit), tr("máx.")], CAP_COLOR if at_cap("crit") else null], 
				[tr("Daño crítico"), "×%.2f" % p.crit_dmg]]
			if p.crit_over > 0.0:
				lines.append([tr("Pasado del 100%"), "+%s %s" % [pct.call(p.crit_over * GameData.CRIT_OVERFLOW_DMG), tr("daño crítico")], Color(0.85, 0.5, 0.1)])


			var assassin: = GameData.assassin_crit(p)
			if assassin:
				lines.append([tr("Asesinato"), tr("%d%% de los letales") % roundi(GameData.assassinate_chance(p) * 100.0) if p.crit_dmg >= GameData.ASSASSIN_LETHAL_AT else "-", GameData.ASSASSINATE_COLOR])
			return {"title": tr("Crítico"), "color": TIP_COLOR, "lines": lines, 
				"desc": tr("Probabilidad de golpe crítico, hasta el 100%%. Lo que pasa del 100%% no se pierde: cada 1%% de más es +%d%% de daño crítico.") % roundi(GameData.CRIT_OVERFLOW_DMG)
					+ "\n" + tr("Con daño crítico ×%s todos tus críticos son ultra (×%s); con ×%s, uno de cada 4 es letal (×%s más y explota alrededor).") % [
						str(GameData.ULTRA_CRIT_AT), str(GameData.ULTRA_CRIT_BONUS), str(GameData.LETHAL_CRIT_AT), str(GameData.LETHAL_CRIT_BONUS)]
					+ ("\n" + tr("Assassin Cross con Enchant Deadly Poison: letal desde ×%s y 2 de cada 5 críticos, y sus letales pegan ×%s. Un letal puede ser Asesinato: ×%s ahora (crece con el daño crítico, hasta ×%s) y su sombra salta a %d monstruos cercanos con otro letal. Más daño crítico, más Asesinatos (hasta el %d%%).") % [
						str(GameData.ASSASSIN_LETHAL_AT), str(GameData.ASSASSIN_LETHAL_BONUS), "%.1f" % GameData.assassinate_bonus(p), str(GameData.ASSASSINATE_BONUS_MAX), 
						GameData.ASSASSINATE_JUMPS, roundi(GameData.ASSASSINATE_MAX * 100.0)] if assassin else "")}
		"def":
			return {"title": tr("Defensa"), "color": TIP_COLOR, "lines": [[tr("Daño que te quita"), pct.call(p.damage_reduction())]], 
				"desc": tr("Reduce todo el daño que recibes: Def ÷ (Def + %d). Cada punto rinde algo menos que el anterior.") % roundi(GameData.DEF_K)}
		"mdef":
			return {"title": tr("Defensa mágica"), "color": TIP_COLOR, 
				"desc": tr("INT ÷ 2, de referencia. Contra la magia también te protege la Def.")}
		"flee":
			var lines: = [[tr("Esquiva"), "%s  (%s %s)" % [pct.call(p.dodge), tr("máx."), pct.call(GameData.FLEE_CAP)], CAP_COLOR if at_cap("flee") else null], 
				[tr("Lucky"), "%s  (%s %s)" % [pct.call(p.perfect_dodge), tr("máx."), pct.call(GameData.PERFECT_DODGE_CAP)], CAP_COLOR if at_cap("lucky") else null]]
			if p.block_chance() > 0.0:
				lines.append([tr("Bloqueo"), "%s  (%s %s)" % [pct.call(p.block_chance()), tr("máx."), pct.call(GameData.BLOCK_MAX)], CAP_COLOR if at_cap("block") else null])


			var shadow: = float(p.effects.get("shadow_flee", 0.0)) > 0.0
			if shadow:
				lines.append([tr("Esquiva sombría"), "%s  ·  %s %s  (%s %s)" % [pct.call(p.shadow_cut(p.dodge)), tr("MVP"), 
					pct.call(p.shadow_cut(p.dodge * (1.0 - GameData.MVP_FLEE_IGNORE))), tr("máx."), pct.call(GameData.SHADOW_FLEE_MAX)]])
			return {"title": tr("Esquiva"), "color": TIP_COLOR, "lines": lines, 
				"desc": tr("Probabilidad de que un golpe falle. Los jefes ignoran la mitad, los MVP el %s, y las mecánicas (rayos, zonas marcadas, peligros del Infierno) no se esquivan.") % pct.call(GameData.MVP_FLEE_IGNORE)
					+ "\n" + tr("El Lucky (SUE) esquiva cualquier cosa, también las mecánicas.")
					+ ("\n" + tr("Esquiva sombría (Improve Dodge): la esquiva que no cuenta contra un golpe (la que pasa del tope, la que ignoran jefes y MVP, la que quita un Juramento; toda contra una mecánica) le quita daño, hasta el %s.") % pct.call(GameData.SHADOW_FLEE_MAX) if shadow else "")}
		"aspd":
			var top_aspd: = 200.0 - GameData.MIN_ATTACK_DELAY / 0.02
			var lines: = [[tr("ASPD"), "%d  (%s %d)" % [roundi(p.aspd()), tr("máx."), roundi(top_aspd)], CAP_COLOR if at_cap("aspd") else null], 
				[tr("Ataques por segundo"), "%.1f" % (1.0 / p.attack_delay())]]
			if p.swing_hits() >= 1.05:
				lines.append([tr("Golpes por ataque"), "×%.1f" % p.swing_hits(), Color(0.85, 0.5, 0.1)])


			var soft: = p.swing_hits_raw() > GameData.SWING_SOFT_FROM
			if soft:
				lines.append([tr("Sin el tope suave"), "×%s" % RoAssets.short_number(roundi(p.swing_hits_raw())), Color(0.55, 0.5, 0.45)])
			return {"title": tr("Velocidad de ataque"), "color": TIP_COLOR, "lines": lines, 
				"desc": tr("Cuanto más cerca de 200, más rápido pega tu ataque básico. El tope es %d (un ataque cada %s s).") % [roundi(top_aspd), str(GameData.MIN_ATTACK_DELAY)]
					+ "\n" + tr("Lo que pasa del tope no se pierde: cada ataque golpea varias veces (el ×N junto al ASPD).")
					+ ("\n" + tr("Pasados ×%d golpes, cada golpe de más cuenta menos (potencia %s): los «Golpes por ataque» ya son los que pegan. Los venenos y sangrados de un mismo ataque cuentan todavía menos cada uno.") % [roundi(GameData.SWING_SOFT_FROM), str(GameData.SWING_SOFT_POW)] if soft else "")}
	return {}



const CAP_COLOR: = Color(0.85, 0.12, 0.12)





func at_cap(key: String) -> bool:
	var p: = player
	if p == null:
		return false
	match key:
		"crit":
			return p.crit >= 0.9995
		"flee":
			return p.dodge >= GameData.FLEE_CAP - 0.0005
		"lucky":
			return p.perfect_dodge >= GameData.PERFECT_DODGE_CAP - 0.0005
		"block":
			return p.block_chance() >= GameData.BLOCK_MAX - 0.0005
		"aspd":
			return p.attack_delay() <= GameData.MIN_ATTACK_DELAY + 1e-05
	return false


func _load(file: String) -> Texture2D:
	return Lang.ui_tex(ROOT + file + ".png")


func _draw() -> void :
	if not show_title:
		draw_set_transform(Vector2(0, - TITLE_H))


	if show_title:
		var body: = StyleBoxFlat.new()
		body.bg_color = Color(0.975, 0.98, 1.0)
		body.border_color = Color(0.7, 0.76, 0.9)
		body.set_border_width_all(1)
		body.set_corner_radius_all(7)
		body.anti_aliasing = true
		draw_style_box(DarkUi.box(body), Rect2(Vector2.ZERO, SIZE))
		var title: = StyleBoxFlat.new()
		title.bg_color = Color(0.8, 0.86, 0.97)
		title.corner_radius_top_left = 6
		title.corner_radius_top_right = 6
		title.border_color = Color(0.58, 0.66, 0.86)
		title.border_width_bottom = 1
		title.anti_aliasing = true
		draw_style_box(DarkUi.box(title), Rect2(1, 1, SIZE.x - 2, TITLE_H - 1))
		draw_string(_bold, Vector2(9, 12), tr("Estado"), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, DarkUi.ink(Color(0.12, 0.18, 0.4)))
	var box: = StyleBoxFlat.new()
	box.bg_color = Color(0.945, 0.955, 0.99)
	box.border_color = Color(0.8, 0.84, 0.93)
	box.set_border_width_all(1)
	box.set_corner_radius_all(5)
	box.anti_aliasing = true
	for i in STATS.size():
		draw_style_box(DarkUi.box(box), Rect2(3, TITLE_H + ROW_Y[i] - 1, 101, 15))
	var line: = Color(0.84, 0.87, 0.95)
	for i in 4:
		var y: float = TITLE_H + 16 + i * 16 + 1
		draw_line(Vector2(118, y), Vector2(193, y), DarkUi.rim(line), 1.0)
		draw_line(Vector2(200, y), Vector2(274, y), DarkUi.rim(line), 1.0)
	draw_line(Vector2(118, TITLE_H + 81), Vector2(274, TITLE_H + 81), DarkUi.rim(line), 1.0)
	draw_line(Vector2(118, TITLE_H + 97), Vector2(274, TITLE_H + 97), DarkUi.rim(line), 1.0)
	if player == null:
		return
	_refresh_zones()

	var labels: = [tr("FUE"), tr("AGI"), tr("VIT"), tr("INT"), tr("DES"), tr("SUE")]
	for i in STATS.size():
		var y: float = TITLE_H + ROW_Y[i] + 10
		draw_string(_bold, Vector2(8, y), labels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, DarkUi.ink(Color(0.3, 0.38, 0.62)))

		var aura: = _aura_bonus(STATS[i])
		draw_string(_font, Vector2(36, y), big(player.ro_stat(STATS[i]) + aura), HORIZONTAL_ALIGNMENT_RIGHT, 36, 11, 
			DarkUi.ink(AURA_COLOR if aura > 0 else Color(0.1, 0.13, 0.24)))





		var worth: = player.capped_ro(STATS[i])
		var gap: = roundi(worth - float(player.ro_stat(STATS[i]) + aura))


		var box_t: = "(%s)" % big(worth) if gap != 0 else ""
		var fs: = 9
		while fs > 6 and box_t != "" and _font.get_string_size(box_t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 25.0:
			fs -= 1
		draw_string(_font, Vector2(64, y), box_t, HORIZONTAL_ALIGNMENT_RIGHT, 34, fs, 
			DarkUi.ink(Color(0.2, 0.45, 0.2) if gap > 0 else Color(0.45, 0.47, 0.55)))

	var left: = [[tr("Atq"), big(player.basic_atk() * player.dmg_mult * _floor_mult())], 
		[tr("Matq"), big(player.ro_stat("int") * 2)], 
		[tr("Prec"), big(player.level + player.ro_stat("dex"))], 
		[tr("Crít"), ("%d" % roundi(player.crit * 100.0)) if player.crit_over <= 0.0 else "100 +%d%%" % roundi(player.crit_over * 100.0 * GameData.CRIT_OVERFLOW_DMG)]]
	var right: = [[tr("Def"), "%s (%d%%)" % [big(player.armor), roundi(player.damage_reduction() * 100.0)]], 
		[tr("Mdef"), big(player.ro_stat("int") / 2.0)], 
		[tr("Flee"), "%d%%" % roundi(player.dodge * 100.0)], 
		[tr("ASPD"), ("%d" % roundi(player.aspd())) if player.swing_hits() < 1.05 else
			("%d ×%.1f" if player.swing_hits() < 10.0 else "%d ×%d") % [roundi(player.aspd()), player.swing_hits()]]]

	var capped: = {3: at_cap("crit")}
	var capped_r: = {2: at_cap("flee"), 3: at_cap("aspd")}
	for i in 4:
		var y: float = TITLE_H + 16 + i * 16 - 2
		_value(Vector2(118, y), 75, left[i][0], left[i][1], CAP_COLOR if capped.get(i, false) else VALUE_COLOR)
		_value(Vector2(200, y), 74, right[i][0], right[i][1], CAP_COLOR if capped_r.get(i, false) else VALUE_COLOR)
	_value(Vector2(118, TITLE_H + 79), 156, tr("Nivel base"), str(player.level))
	_value(Vector2(118, TITLE_H + 95), 156, tr("Oficio"), player.job_name())


const VALUE_COLOR: = Color(0.1, 0.13, 0.24)


func _value(at: Vector2, width: float, label: String, value: String, color: = VALUE_COLOR) -> void :
	draw_string(_font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, DarkUi.ink(Color(0.27, 0.29, 0.37)))

	var room: = width - _font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x - 3.0
	var size: = 11
	while size > 7 and _bold.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > room:
		size -= 1
	draw_string(_bold, at, value, HORIZONTAL_ALIGNMENT_RIGHT, width, size, DarkUi.ink(color))







static func big(v: float) -> String:
	return RoAssets.short_number(roundi(v)) if v < 9e+17 else DamageMeter.short(v)


func _floor_mult() -> float:
	var n: Node = player
	while n != null and not (n is World):
		n = n.get_parent()
	var w: = n as World
	if w != null and w.tower != null and is_instance_valid(w.tower):
		return w.tower.hero_mult()
	return 1.0
