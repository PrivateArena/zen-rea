extends RefCounted























































const A: = {
	"streak_step": 100, "streak_tier": 0.1, "streak_max": 3.0, "hit_loss": 0.25, "hit_gap": 1.5, 
	"order_from": 20.0, "order_every": [[18.0, 23.0], [9.0, 12.0]], "order_warn": 3.0, "order_bonus": 2, 
	"steady_time": 5.0, "order_tick": 0.5, "steady_pct": [0.09, 0.162], "move_min": 0.5, "still_max": 0.15, 
	"treasure_dist": [10.0, 15.0], "treasure_radius": 1.8, "treasure_time": [6.0, 5.0], "treasure_tiers": 3, "treasure_zeny": 40, 
	"treasure_weight": 3.0, "treasure_mvp": [0.25, 0.5], 
	"out_radius": 6.5, "out_time": [2.8, 2.2], "zone_pct": [0.495, 0.72], 
	"rush_time": [6.0, 8.0], "rush_speed": [1.7, 2.0], 
	"tide_width": [12.0, 15.0], "tide_length": 34.0, "tide_warn": [2.4, 1.9], "tide_speed": 13.0, "tide_gap": 0.9, 
	"tide_reach": 1.3, "tide_pct": [0.45, 0.63], 
	"dark_time": [8.0, 10.0], "dark_radius": [0.22, 0.16], 
	"mark_count": 5, "mark_gap": [1.0, 0.8], "mark_fuse": [1.1, 0.9], "mark_radius": 2.0, "mark_pct": [0.135, 0.207], 
	"blast_from": 15.0, "blast_every": [[10.0, 13.0], [4.0, 5.5]], "blast_count": [1, 4], "blast_size": 2.6, 
	"blast_cast": 1.3, "blast_pct": [0.072, 0.117], "blast_spread": 4.5, 
	"skill_chance": [0.02, 0.12], "skills": ["teleport", "power_up", "drain", "heal"], 
}


const ORDERS: = {
	"move": {"color": Color(1.0, 0.55, 0.2), "mech": "trail", "count": false}, 
	"still": {"color": Color(0.55, 0.8, 1.0), "mech": "still", "count": false}, 
	"treasure": {"color": Color(1.0, 0.85, 0.3), "mech": "kafra", "count": false}, 
	"out": {"color": Color(1.0, 0.35, 0.3), "mech": "slam", "count": true}, 
	"rush": {"color": Color(1.0, 0.75, 0.3), "mech": "charge", "count": false}, 
	"tide": {"color": Color(0.9, 0.45, 0.35), "mech": "sweep", "count": true}, 
	"dark": {"color": Color(0.6, 0.55, 0.9), "mech": "los", "count": false}, 
	"mark": {"color": Color(1.0, 0.5, 0.15), "mech": "brand", "count": false}, 
}


const DARK_SHADER: = "shader_type canvas_item;\nuniform vec2 center = vec2(0.5);\nuniform float radius = 0.2;\nuniform float aspect = 1.7;\nuniform float k = 0.0;\nvoid fragment() {\n\tvec2 d = UV - center;\n\td.x *= aspect;\n\tfloat v = smoothstep(radius, radius + 0.12, length(d));\n\tCOLOR = vec4(0.0, 0.0, 0.03, v * 0.97 * k);\n}\n"






const EDGE_SHADER: = "shader_type canvas_item;\nuniform float k = 0.0;\nuniform float fire = 0.0;\nuniform float flash = 0.0;\nuniform float aspect = 1.7;\nfloat hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }\nfloat noise(vec2 p) {\n\tvec2 i = floor(p);\n\tvec2 f = fract(p);\n\tf = f * f * (3.0 - 2.0 * f);\n\treturn mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);\n}\nfloat fbm(vec2 p) {\n\tfloat v = 0.0;\n\tfloat a = 0.5;\n\tfor (int i = 0; i < 5; i++) {\n\t\tv += a * noise(p);\n\t\tp *= 2.03;\n\t\ta *= 0.5;\n\t}\n\treturn v;\n}\nvoid fragment() {\n\tvec2 e = min(UV, 1.0 - UV);\n\te.x *= aspect;\n\tfloat d = min(e.x, e.y);\n\tvec2 p = UV * vec2(aspect, 1.0);\n\tfloat reach = 0.065 + 0.035 * flash;\n\tif (fire < 0.5) {\n\t\tfloat n = fbm(p * 7.0);\n\t\tfloat crust = clamp(1.0 - (d - n * 0.05) / reach, 0.0, 1.0);\n\t\tfloat lines = abs(fract(fbm(p * 16.0) * 5.0) - 0.5);\n\t\tvec3 col = mix(vec3(0.5, 0.8, 1.0), vec3(0.96, 1.0, 1.0), clamp(smoothstep(0.3, 0.0, lines) + n * 0.4, 0.0, 1.0));\n\t\tfloat glint = smoothstep(0.92, 1.0, noise(p * 40.0 + TIME * 0.5)) * crust;\n\t\tCOLOR = vec4(col + glint, clamp(pow(crust, 1.4) * 0.7 + glint * 0.4, 0.0, 1.0) * k);\n\t} else {\n\t\tfloat n = fbm(p * 5.0 + vec2(TIME * 0.6, -TIME * 2.2));\n\t\tfloat m = fbm(p * 9.0 + vec2(-TIME * 0.9, -TIME * 3.1));\n\t\tfloat flame = clamp(1.0 - (d - (n * 0.07 + m * 0.03)) / (reach * 0.85), 0.0, 1.0);\n\t\tvec3 col = mix(vec3(0.6, 0.04, 0.0), vec3(1.0, 0.42, 0.02), smoothstep(0.1, 0.75, flame));\n\t\tcol = mix(col, vec3(1.0, 0.85, 0.35), smoothstep(0.8, 1.0, flame) * smoothstep(0.42, 0.72, m));\n\t\tCOLOR = vec4(col, clamp(pow(flame, 1.5) * 0.75, 0.0, 1.0) * k * (0.88 + 0.12 * sin(TIME * 9.0)));\n\t}\n}\n"













































const EDGE_WARN: = 0.25



static func _name_es(id: String) -> String:
	match id:
		"move":
			return "¡Muévete!"
		"still":
			return "¡Quieto!"
		"treasure":
			return "¡Tesoro!"
		"rush":
			return "¡Estampida!"
		"tide":
			return "¡Marea!"
		"dark":
			return "¡Oscuridad!"
		"mark":
			return "¡Marcado!"
	return "¡Fuera!"


func _name(id: String) -> String:
	match id:
		"move":
			return tr("¡Muévete!")
		"still":
			return tr("¡Quieto!")
		"treasure":
			return tr("¡Tesoro!")
		"rush":
			return tr("¡Estampida!")
		"tide":
			return tr("¡Marea!")
		"dark":
			return tr("¡Oscuridad!")
		"mark":
			return tr("¡Marcado!")
	return tr("¡Fuera!")



func _alert(id: String) -> String:
	match id:
		"move":
			return tr("¡Muévete!: no pares de caminar en 5 segundos")
		"still":
			return tr("¡Quieto!: no te muevas en 5 segundos")
		"treasure":
			return tr("¡Tesoro!: llega al tesoro dorado antes de que desaparezca")
		"rush":
			return tr("¡Estampida!: los monstruos corren el doble, que no te toquen")
		"tide":
			return tr("¡Marea!: una ola de monstruos cruza la franja roja, sal por los costados")
		"dark":
			return tr("¡Oscuridad!: casi no ves nada, que no te toquen")
		"mark":
			return tr("¡Marcado!: cada número deja fuego bajo tus pies, apártate a tiempo")
	return tr("¡Fuera!: sal de la zona roja")


var state: = "fight"
var mvp: = ""
var streak: = 0
var best: = 0

var score: = 0.0


var frenzy_k: = 1.0

var rush: = 1.0
var _order: = ""
var _order_left: = 0.0
var _order_total: = 1.0
var _next: = ""
var _next_in: = 0.0
var _next_total: = 1.0
var _warned: = false
var _failed: = false
var _tick: = 0.0

var _walked: = 0.0

var _spot: = Vector3.ZERO
var _marks: Array = []

var _tide_dir: = Vector3.ZERO
var _tide_out: = false
var _tide_mobs: Array = []

var _dark: CanvasLayer = null
var _dark_rect: ColorRect = null


var _edge: CanvasLayer = null
var _edge_rect: ColorRect = null
var _edge_for: = ""
var _edge_flash: = 0.0


var _mark_n: = 0
var _mark_t: = 0.0
var _fires: Array = []
var _blast_in: = 0.0
var _blast_total: = 1.0
var _hit_at: = -99.0


const HordeDescent = preload("res://scripts/core/horde_descent.gd")
var descent = HordeDescent.new()
var _rift_gift: = false


func _init() -> void :
	_next = _draw(ORDERS.keys())
	_next_in = float(A.order_from)
	_next_total = _next_in
	_blast_in = float(A.blast_from)
	_blast_total = _blast_in



func mult() -> float:
	return minf(float(A.streak_max), 1.0 + float(A.streak_tier) * floorf(streak / float(A.streak_step)))



func tier_k() -> float:
	if mult() >= float(A.streak_max):
		return 1.0
	return fmod(float(streak), float(A.streak_step)) / float(A.streak_step)




func points(_danger: int) -> int:
	return roundi(score * frenzy_k)



static func _k(w: World) -> float:
	return clampf(w.time / GameData.HORDE_TIME, 0.0, 1.0)


static func _lerp2(pair: Array, k: float) -> float:
	return lerpf(float(pair[0]), float(pair[1]), k)


static func _range(pairs: Array, k: float) -> float:
	return randf_range(lerpf(float(pairs[0][0]), float(pairs[1][0]), k), lerpf(float(pairs[0][1]), float(pairs[1][1]), k))


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()



func on_kill(w: World, n: = 1) -> void :

	streak += n
	best = maxi(best, streak)
	score += mult() * n





var _still_hit: = false
func on_hurt(w: World, mech: bool) -> void :

	if (_order == "rush" or _order == "dark") and not mech:
		_failed = true
	if streak <= 0:
		return





	if mech and _order == "still" and not _still_hit:
		return
	if mech:
		_lose(w, streak)
		return
	if w.clock - _hit_at < float(A.hit_gap):
		return
	_hit_at = w.clock

	streak = int(streak * (1.0 - float(A.hit_loss)))




var _rage_told: = false
func rage_seen(w: World) -> void :
	if _rage_told or w.hud == null:
		return
	_rage_told = true
	var line: = tr("Los monstruos que no matas se enfurecen: más daño y velocidad cuanto más viven")
	w.hud.announce(tr("¡Furia!"), Color(1.0, 0.35, 0.25), line)
	w.hud.log_line("", tr("¡Furia!"), Color(1.0, 0.35, 0.25), line)


func _lose(w: World, n: int) -> void :
	streak = maxi(0, streak - n)
	if w.player != null:
		w.label_over(w.player, tr("¡Racha perdida!"), Color(1.0, 0.3, 0.25))


static func _x(m: float) -> String:
	return "%.1f" % m



func tick(w: World, delta: float) -> void :
	var h: Player = w.player
	if h == null or h.downed or h.hp <= 0.0 or w.raid.in_arena():
		return
	var k: = _k(w)
	descent.tick(w, delta)
	_orders(w, h, delta, k)
	_burn_marks(w, h, delta, k)
	_drain(w, h, delta)
	if not descent.holds(w):
		_blast_in -= delta
	if _blast_in <= 0.0:
		_blast_total = _range(A.blast_every, k) * chaos_gap(w)
		_blast_in = _blast_total
		_blast(w, h, k)


func _orders(w: World, h: Player, delta: float, k: float) -> void :
	_edge_tick(w, delta)
	if _order != "":
		_order_left -= delta
		match _order:
			"move", "still":
				_steady(w, h, delta, k)
			"treasure":
				if _flat(h.position, _spot) <= float(A.treasure_radius):
					_treasure(w, h, k)
					_end_order(w, h, false)
					return

				_tick -= delta
				if _tick <= 0.0:
					_tick = 0.6
					Vfx.ring(w.fx_root, _spot, float(A.treasure_radius) * 2.2, Color(1.0, 0.85, 0.3), 0.5)
					Vfx.column(w.fx_root, _spot, Color(1.0, 0.85, 0.3))
			"tide":
				_tide(w, h, k)
			"dark":
				_dark_tick(w, h)
			"mark":
				_mark(w, h, delta, k)
		if _order_left <= 0.0:
			if _order == "out":
				_out_end(w, h, k)
			elif _order == "treasure":
				w.label_over(h, tr("El tesoro se fue"), Color(0.8, 0.75, 0.6))
				_end_order(w, h, false)
				return
			_end_order(w, h, true)
		return

	if descent.holds(w):
		return
	_next_in -= delta
	if not _warned and _next_in <= float(A.order_warn):
		_warned = true
		w.hud.alerts.warn(_alert(_next), ORDERS[_next].color, "warning", true)
		if _next in ["move", "still"]:
			_edge_on(w, _next)
	if _next_in <= 0.0:
		_start_order(w, h, k)




func _start_order(w: World, h: Player, k: float) -> void :


	var gift: = Vector3.INF
	if _next == "treasure":
		gift = _spot_away(w, h, A.treasure_dist, true)
		if gift == Vector3.INF:
			_next = "rush"
	_order = _next
	_failed = false
	_tick = float(A.order_tick)
	_walked = 0.0
	match _order:
		"treasure":



			_order_left = _lerp2(A.treasure_time, k) * float(GameData.HORDE_FRENZY[w.horde_bar("frenzy")].speed)
			_place_treasure(w, gift)
		"out":
			_order_left = _lerp2(A.out_time, k)
			_spot = h.position
			_marks.append(Vfx.telegraph_circle(w.fx_root, _spot, float(A.out_radius), _order_left))
		"rush":
			_order_left = _lerp2(A.rush_time, k)
			rush = _lerp2(A.rush_speed, k)
			w.shake(0.25)
			w.play_sound("fury", 0.2, -6.0)
		"tide":
			var warn: = _lerp2(A.tide_warn, k)
			var width: = _lerp2(A.tide_width, k)
			var length: = float(A.tide_length)
			_tide_dir = _tide_way(w, h, length)
			_spot = h.position - _tide_dir * length * 0.5
			_tide_out = false
			_tide_mobs.clear()
			_order_left = warn + length / float(A.tide_speed) + 0.3
			_marks.append(Vfx.telegraph_line(w.fx_root, _spot, _tide_dir, length, width, warn))
		"dark":
			_order_left = _lerp2(A.dark_time, k)
			_dark_on(w, k)
		"mark":
			_mark_n = int(A.mark_count)
			_mark_t = 0.0
			_order_left = _mark_n * _lerp2(A.mark_gap, k) + _lerp2(A.mark_fuse, k) + 0.2
		_:
			_order_left = float(A.steady_time)
			_edge_on(w, _order)
			w.play_sound("frost_diver" if _order == "still" else "fire_wall", 0.1, -2.0)
	_order_total = _order_left
	w.hud.alerts.warn(_alert(_order), ORDERS[_order].color, "warning", true)
	var pool: = ORDERS.keys()
	pool.erase(_order)
	_next = _draw(pool)
	_next_total = _range(A.order_every, k) * chaos_gap(w)
	_next_in = _next_total
	_warned = false




func _place_treasure(w: World, at_: Vector3) -> void :
	_spot = at_
	var r: = float(A.treasure_radius)
	var at: = Vector3(_spot.x, w.map.height_at(_spot) + 0.06, _spot.z)
	_marks.append(Vfx._flat(w.fx_root, Vfx.disc_texture(), at, r, Color(1.0, 0.8, 0.2, 0.35)))
	_marks.append(Vfx._flat(w.fx_root, Vfx.ring_texture(), at, r * 1.05, Color(1.0, 0.9, 0.4, 1.0)))

	for m in _marks:
		Vfx.danger(m)
	Vfx.ring(w.fx_root, at, r * 1.6, Color(1.0, 0.85, 0.3), 0.7)
	w.spawn_fx("angelus", at, 0.8, 0.8)



	var spr: = RoAssets.sprite(["chest_golden_poring", "chest"])
	if spr != null:
		var s: = Sprite3D.new()
		s.texture = spr.get_frame(0, 0)
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		s.shaded = false
		s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD


		s.pixel_size = GameData.PIXEL_SIZE * 1.0
		s.position = at + Vector3(0, 0.4, 0)
		w.fx_root.add_child(s)
		var tw: = s.create_tween().set_loops()
		tw.tween_property(s, "position:y", at.y + 0.6, 0.5).set_trans(Tween.TRANS_SINE)
		tw.tween_property(s, "position:y", at.y + 0.4, 0.5).set_trans(Tween.TRANS_SINE)
		_marks.append(s)
	Vfx.column(w.fx_root, at, Color(1.0, 0.85, 0.3))



func _steady(w: World, h: Player, delta: float, k: float) -> void :

	if h.choosing:
		return
	_tick -= delta
	if h._moving:
		_walked += delta
	if _tick > 0.0:
		return
	var walked: = _walked / float(A.order_tick)
	_walked = 0.0
	_tick = float(A.order_tick)
	var bad: = walked < float(A.move_min) if _order == "move" else walked > float(A.still_max)
	if bad:
		_failed = true
		_still_hit = true
		_hurt(w, h, _lerp2(A.steady_pct, k))
		_still_hit = false
		w.label_over(h, _name(_order), Color(1.0, 0.3, 0.25))

		_edge_flash = 1.0
		w.play_sound("frost_hit" if _order == "still" else "fire_hit1", 0.15, -3.0)





func _hurt(w: World, h: Player, pct: float, deadly: = false) -> void :
	_failed = true
	w.hurt_what = _name_es(_order)
	w.hurt_sure = true
	h.take_damage(h.max_hp * map_pct(w, pct, deadly), w, null, true)




static func late(w: World) -> float:
	return pow(float(GameData.HORDE_LATE.map_x), GameData.horde_over(w.time))






static func chaos_gap(w: World) -> float:
	return pow(GameData.HORDE_CHAOS_GAP, w.horde_bar("chaos"))


static func map_pct(w: World, pct: float, deadly: = false) -> float:
	var over: = GameData.horde_over(w.time)
	var p: = pct * late(w) * pow(GameData.HORDE_CHAOS_HURT, w.horde_bar("chaos"))
	if deadly and over > 0.0:
		var dl: Array = GameData.HORDE_LATE.deadly
		p = maxf(p, lerpf(float(dl[0]), float(dl[1]), clampf(over / float(GameData.HORDE_LATE.deadly_min), 0.0, 1.0)))
	return minf(p, float(GameData.HORDE_LATE.hit_max))




static func _draw(pool: Array) -> String:
	var total: = 0.0
	for id in pool:
		total += float(A.treasure_weight) if id == "treasure" else 1.0
	var r: = randf() * total
	for id in pool:
		r -= float(A.treasure_weight) if id == "treasure" else 1.0
		if r <= 0.0:
			return str(id)
	return str(pool.back())




static func _mvp_card() -> String:
	var got: Array = []
	for m in GameData.MONSTERS:
		var d: Dictionary = GameData.MONSTERS[m]
		var c: = str(d.get("card", ""))
		if d.get("mvp", false) and c != "" and GameData.CARDS.has(c) and Save.has_card(c) and not got.has(c):
			got.append(c)

	for c in GameData.HORDE_TREASURE_EXTRA:
		if GameData.CARDS.has(c) and Save.has_card(c) and not got.has(c):
			got.append(c)
	return str(got.pick_random()) if not got.is_empty() else ""



func _treasure(w: World, h: Player, k: float) -> void :
	if randf() < _lerp2(A.treasure_mvp, k):
		var c: = _mvp_card()
		if c != "":
			w._take_card(c, _spot)
	streak += int(A.treasure_tiers) * int(A.streak_step)
	best = maxi(best, streak)
	var z: = roundi(float(A.treasure_zeny) * w.danger * (1.0 + 2.0 * k))
	w.add_zeny(z, "horde")
	Vfx.ring(w.fx_root, _spot, float(A.treasure_radius) * 2.0, Color(1.0, 0.85, 0.3), 0.5)
	w.spawn_fx("steal_coin", _spot, 1.2, 1.0)
	w.play_sound("drop_yellow", 0.1, -4.0)
	w.label_over(h, tr("¡Tesoro!  Racha x%s  ·  +%s z") % [_x(mult()), RoBasicWindow._thousands(z)], Color(1.0, 0.85, 0.3))


	w.hud.log_line("", tr("¡Tesoro!"), Color(1.0, 0.85, 0.3), tr("+%s zeny  ·  racha x%s") % [RoBasicWindow._thousands(z), _x(mult())])
	w.hud.announce(tr("¡Tesoro!"), Color(1.0, 0.85, 0.3), tr("+%s zeny  ·  racha x%s") % [RoBasicWindow._thousands(z), _x(mult())])
	Vfx.burst(w.fx_root, _spot + Vector3(0, 0.6, 0), 3.0, Color(1.0, 0.85, 0.3))
	Vfx.column(w.fx_root, _spot, Color(1.0, 0.9, 0.5))
	w.play_sound("coin3", 0.1, -2.0)



func _out_end(w: World, h: Player, k: float) -> void :
	Vfx.strike_circle(w.fx_root, _spot, float(A.out_radius), Color(1.0, 0.35, 0.2))
	w.spawn_fx("meteor1", _spot, 1.6, 0.8)
	w.play_sound("meteor", 0.2, -4.0)
	w.shake(0.35)
	if _flat(h.position, _spot) < float(A.out_radius):
		_hurt(w, h, _lerp2(A.zone_pct, k), true)




func _tide(w: World, h: Player, k: float) -> void :
	var run: = float(A.tide_length) / float(A.tide_speed)
	if not _tide_out:
		if _order_left > run + 0.3:
			return
		_tide_out = true
		var width: = _lerp2(A.tide_width, k)
		var side: = Vector3( - _tide_dir.z, 0.0, _tide_dir.x)
		var ids: Array = []
		for e in w.enemies:
			if is_instance_valid(e) and not e.dead and not e.is_boss and e.prop == "" and e.special == "":
				ids.append(e.id)
				if ids.size() >= 8:
					break
		var n: = maxi(2, roundi(width / float(A.tide_gap)))

		w.spawn_room = n
		for i in n:
			var at: Vector3 = _spot + side * ((float(i) / (n - 1) - 0.5) * width)
			var e: = w.spawn_enemy(str(ids.pick_random()) if not ids.is_empty() else "poring", at, true)
			if e == null:
				continue
			e.tide_t = run
			e.tide_dir = _tide_dir
			e.tide_speed = float(A.tide_speed)


			e.kyrie = 1e+30
			e.set_kyrie(true)
			_tide_mobs.append(e)
		w.spawn_room = 0
		w.play_sound("fury", 0.2, -4.0)
		w.shake(0.3)
		return
	if _failed:
		return
	for e in _tide_mobs:
		if is_instance_valid(e) and not e.dead and e.tide_t > 0.0 and _flat(e.position, h.position) < float(A.tide_reach) + e.radius:
			_hurt(w, h, _lerp2(A.tide_pct, k), true)
			w.label_over(h, _name(_order), Color(1.0, 0.3, 0.25))
			return




func _tide_way(w: World, h: Player, length: float) -> Vector3:
	var best: = Vector3(1, 0, 0)
	var best_n: = -1
	var start: = randi() % 12
	for i in 12:
		var d: = Vector3(1, 0, 0).rotated(Vector3.UP, TAU * float((start + i) % 12) / 12.0)
		var n: = 0
		for s in range(-8, 9):
			if w.map.is_walkable(h.position + d * (length * 0.5 * s / 8.0)):
				n += 1
		if n > best_n:
			best_n = n
			best = d
	return best




func _dark_on(w: World, k: float) -> void :
	_dark = CanvasLayer.new()
	_dark.layer = maxi(0, w.hud.layer - 1)
	w.run_root.add_child(_dark)
	_dark_rect = ColorRect.new()
	_dark_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dark_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	var mat: = ShaderMaterial.new()
	var sh: = Shader.new()
	sh.code = DARK_SHADER
	mat.shader = sh
	mat.set_shader_parameter("radius", _lerp2(A.dark_radius, k))
	_dark_rect.material = mat
	_dark.add_child(_dark_rect)


func _dark_tick(w: World, h: Player) -> void :
	if _dark_rect == null or not is_instance_valid(_dark_rect):
		return
	var view: = w.get_viewport().get_visible_rect().size
	var cam: = w.get_viewport().get_camera_3d()
	var mat: = _dark_rect.material as ShaderMaterial
	if cam != null and view.y > 0.0:
		var at: = cam.unproject_position(h.position + Vector3(0, 1.0, 0))
		mat.set_shader_parameter("center", at / view)
		mat.set_shader_parameter("aspect", view.x / view.y)

	var on: = _order_total - _order_left
	mat.set_shader_parameter("k", clampf(minf(on, _order_left) * 3.0, 0.0, 1.0))



func _edge_on(w: World, kind: String) -> void :
	if _edge_for == kind and _edge != null and is_instance_valid(_edge):
		return
	_edge_off()
	_edge_for = kind
	_edge = CanvasLayer.new()
	_edge.layer = maxi(0, w.hud.layer - 1)
	w.run_root.add_child(_edge)
	_edge_rect = ColorRect.new()
	_edge_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_edge_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	var mat: = ShaderMaterial.new()
	var sh: = Shader.new()
	sh.code = EDGE_SHADER
	mat.shader = sh
	mat.set_shader_parameter("fire", 1.0 if kind == "move" else 0.0)
	mat.set_shader_parameter("k", 0.0)
	_edge_rect.material = mat
	_edge.add_child(_edge_rect)




func _edge_tick(w: World, delta: float) -> void :
	if _edge_rect == null or not is_instance_valid(_edge_rect):
		return
	var want: = 0.0
	if _order == _edge_for:
		want = clampf(minf(_order_total - _order_left, _order_left) * 4.0, 0.0, 1.0)
	elif _order == "" and _warned and _next == _edge_for:
		want = EDGE_WARN
	else:
		_edge_off()
		return
	_edge_flash = maxf(0.0, _edge_flash - delta * 2.5)
	var mat: = _edge_rect.material as ShaderMaterial
	var view: = w.get_viewport().get_visible_rect().size
	if view.y > 0.0:
		mat.set_shader_parameter("aspect", view.x / view.y)
	var now: = float(mat.get_shader_parameter("k"))
	mat.set_shader_parameter("k", move_toward(now, minf(1.0, want + _edge_flash * 0.3), delta * 3.0))
	mat.set_shader_parameter("flash", _edge_flash)


func _edge_off() -> void :
	if _edge != null and is_instance_valid(_edge):
		_edge.queue_free()
	_edge = null
	_edge_rect = null
	_edge_for = ""
	_edge_flash = 0.0


func _dark_off() -> void :
	if _dark != null and is_instance_valid(_dark):
		_dark.queue_free()
	_dark = null
	_dark_rect = null



func _mark(w: World, h: Player, delta: float, k: float) -> void :
	if _mark_n <= 0:
		return
	_mark_t -= delta
	if _mark_t > 0.0:
		return
	_mark_t = _lerp2(A.mark_gap, k)
	w.label_over(h, str(_mark_n), Color(1.0, 0.45, 0.15) if _mark_n > 1 else Color(1.0, 0.2, 0.15))
	w.play_sound("warning", 0.1, -8.0, 1.0 + 0.08 * (int(A.mark_count) - _mark_n))
	_mark_n -= 1
	var fuse: = _lerp2(A.mark_fuse, k)
	var at: = h.position
	var tell: = Vfx.telegraph_circle(w.fx_root, at, float(A.mark_radius), fuse)
	w.spawn_fx("firewall", at, 0.7, 0.8)
	_fires.append([at, fuse, tell])



func _burn_marks(w: World, h: Player, delta: float, k: float) -> void :
	if _fires.is_empty():
		return
	var keep: Array = []
	for f in _fires:
		f[1] = float(f[1]) - delta
		if float(f[1]) > 0.0:
			keep.append(f)
			continue
		if f[2] != null and is_instance_valid(f[2]):
			f[2].queue_free()
		var at: Vector3 = f[0]
		Vfx.strike_circle(w.fx_root, at, float(A.mark_radius), Color(1.0, 0.45, 0.1))
		w.spawn_fx("firepillar", at, 0.9, 0.9)
		w.play_sound("fire_wall", 0.2, -8.0)
		if _flat(h.position, at) < float(A.mark_radius):
			var was: = _order
			_order = "mark" if was == "" else was
			_hurt(w, h, _lerp2(A.mark_pct, k), true)
			_order = was
	_fires = keep





func _drain(w: World, h: Player, delta: float) -> void :
	var over: = GameData.horde_over(w.time)

	if over <= 0.0 or h.choosing or w.kafra_walk.respite_on():
		return
	var amt: = h.max_hp * float(GameData.HORDE_LATE.drain) * over * delta
	if h.hp - amt > 1.0:
		h.hp -= amt
		h.run_taken += amt
		return
	w.hurt_what = "Desgaste"
	h.take_damage(h.max_hp * 10.0, w, null, true, true)




func stop() -> void :
	rush = 1.0
	_dark_off()
	_edge_off()
	for n in _marks:
		if n != null and is_instance_valid(n):
			n.queue_free()
	_marks.clear()
	for f in _fires:
		if f[2] != null and is_instance_valid(f[2]):
			f[2].queue_free()
	_fires.clear()
	_tide_mobs.clear()
	_order = ""
	descent.stop()





func rift_cancel(_w: World) -> void :
	_rift_gift = _order == "treasure"
	rush = 1.0
	_dark_off()
	_edge_off()
	for n in _marks:
		if n != null and is_instance_valid(n):
			n.queue_free()
	_marks.clear()
	for f in _fires:
		if f[2] != null and is_instance_valid(f[2]):
			f[2].queue_free()
	_fires.clear()
	_tide_mobs.clear()
	_mark_n = 0
	_order = ""




func rift_after(w: World) -> void :
	if not _rift_gift:
		return
	_rift_gift = false
	var h: Player = w.player
	var gift: = _spot_away(w, h, A.treasure_dist, true) if h != null else Vector3.INF
	if gift == Vector3.INF or _order != "":
		return
	_order = "treasure"
	_failed = false
	_order_left = _lerp2(A.treasure_time, _k(w)) * float(GameData.HORDE_FRENZY[w.horde_bar("frenzy")].speed)
	_order_total = _order_left
	_place_treasure(w, gift)



func _end_order(w: World, h: Player, perfect: bool) -> void :
	rush = 1.0
	_dark_off()
	_edge_off()
	for n in _marks:
		if n != null and is_instance_valid(n):
			n.queue_free()
	_marks.clear()

	_tide_mobs.clear()
	if perfect and not _failed:
		streak += int(A.order_bonus) * int(A.streak_step)
		best = maxi(best, streak)
		w.label_over(h, tr("¡Perfecto!  Racha x%s") % _x(mult()), Color(0.55, 1.0, 0.55))
	_order = ""





func _spot_away(w: World, h: Player, dist: Array, walk: = false) -> Vector3:
	for i in 16:
		var a: = randf() * TAU
		var p: = h.position + Vector3(cos(a), 0.0, sin(a)) * randf_range(float(dist[0]), float(dist[1]))
		if not w.map.is_walkable(p):
			continue
		if walk:
			var steps: = w.map.walk_steps(p, h.position)
			if steps < 0 or steps > _flat(p, h.position) * GameData.ALTAR_WALK_MULT + 3.0:
				continue
		return p
	var near: = w.map.reachable_point(w.map.random_point_around(h.position, float(dist[0])), h.position)
	if near == Vector3.INF or _flat(near, h.position) < float(dist[0]) * 0.5:
		return Vector3.INF
	return near



func _blast(w: World, h: Player, k: float) -> void :
	var n: = roundi(lerpf(float(A.blast_count[0]), float(A.blast_count[1]), k))
	var spots: Array = [h.position]
	for i in n - 1:
		spots.append(w.map.random_point_around(h.position, float(A.blast_spread)))
	var fire: = randf() < 0.5
	w._hell_blast(spots, float(A.blast_size), float(A.blast_cast), map_pct(w, _lerp2(A.blast_pct, k)), 
		"meteor1" if fire else "lightning", Color(1, 0.2, 0.05) if fire else Color(1.0, 0.92, 0.3), 
		"meteor" if fire else "lightbolt", "Ataque del mapa", false, true, true)




func on_spawn(w: World, e: Enemy) -> void :
	if e.is_boss or e.prop != "" or e.special == "runner" or e.summoned:
		return
	if randf() >= _lerp2(A.skill_chance, _k(w)):
		return
	w.oath_run.learn_one(e, str((A.skills as Array).pick_random()))




func dbm_entries() -> Array:
	var out: = []
	if _order != "":
		var left: = _order_left
		var total: = _order_total
		var count: = bool(ORDERS[_order].count)

		if _order == "tide":
			var run: = float(A.tide_length) / float(A.tide_speed) + 0.3
			if not _tide_out:
				left = _order_left - run
				total = _order_total - run
			else:
				count = false
		out.append({"name": _name(_order), "left": maxf(0.0, left), "total": total, "lethal": count, "now": true, 
			"mech": ORDERS[_order].mech, "alert": _alert(_order)})
	out.append({"name": _name(_next), "left": maxf(0.0, _next_in), "total": _next_total, "lethal": _order == "", "now": false, 
		"mech": ORDERS[_next].mech, "alert": _alert(_next)})
	out.append({"name": tr("Ataque del mapa"), "left": maxf(0.0, _blast_in), "total": _blast_total, "lethal": false, "now": false, 
		"mech": "hazard", "alert": ""})

	var rift: Dictionary = descent.dbm_entry()
	if not rift.is_empty():
		out.append(rift)
	out.sort_custom( func(a, b): return bool(a.now) and not bool(b.now) or (bool(a.now) == bool(b.now) and float(a.left) < float(b.left)))
	return out



func active_names() -> Array:
	return [_name(_order)] if _order != "" else []



func dbm_title() -> String:
	return tr("Órdenes del mapa")
