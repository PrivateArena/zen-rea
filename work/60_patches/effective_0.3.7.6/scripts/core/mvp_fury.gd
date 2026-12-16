extends RefCounted












var world: World

var at: = 0.0

var on: = false
var judged: = 0
var _t: = 0.0
var _judge_in: = 0.0
var _fx: Array = []
var _boss: WeakRef = weakref(null)
var _sync: = 0.0

var _seen: = 0


func _init(w: World) -> void :
	world = w



func begin(limit: float) -> void :
	clear()
	if GameData.has_meta("mvpfury_at") and limit > 0.0:
		limit = float(GameData.get_meta("mvpfury_at"))
	at = limit



func clear() -> void :
	if at > 0.0 and world != null and is_instance_valid(world) and world.raid != null and not world.net.is_client():
		world.raid._net(["fury_fx", "clear"])
	at = 0.0
	on = false
	judged = 0
	_t = 0.0
	_judge_in = 0.0
	_clear_fx()



func cast_mult() -> float:
	return GameData.RUSH_FURY_CAST if on else 1.0




func tick(delta: float, boss: Enemy, center: Vector3, radius: float) -> bool:
	if at <= 0.0 or boss == null or not is_instance_valid(boss) or boss.dead:
		return false
	_boss = weakref(boss)
	_t += delta
	var went: = false
	if not on and _t >= at:
		on = true
		went = true
		_go(boss)
	if on and _t >= at + GameData.RUSH_JUDGE:
		_judge_in -= delta
		if _judge_in <= 0.0:
			_judge_in = GameData.RUSH_JUDGE_EVERY
			_judgement(boss)

	_sync -= delta
	if _sync <= 0.0 and (on or at - _t <= GameData.MVP_FURY_WARN):
		_sync = 0.25
		world.raid._net(["fury_st", at, _t, on, judged, _judge_in])
	return went




func dbm() -> Array:
	if at <= 0.0:
		return []
	if not on:
		var left: = at - _t
		if left > GameData.MVP_FURY_WARN:
			return []
		return [{"name": tr("MVP furioso"), "left": maxf(0.0, left), "total": GameData.MVP_FURY_WARN, "lethal": true, "now": false}]
	if judged == 0:
		return [{"name": tr("Juicio del MVP"), "left": maxf(0.0, at + GameData.RUSH_JUDGE - _t), "total": GameData.RUSH_JUDGE, 
			"lethal": true, "now": true}]
	return [{"name": tr("Juicio x%d") % judged, "left": maxf(0.0, _judge_in), "total": GameData.RUSH_JUDGE_EVERY, "lethal": true, "now": true}]



func _go(b: Enemy) -> void :
	b.speed *= GameData.RUSH_FURY_SPEED
	Vfx.ring(world.fx_root, b.position, 6.0, Color(1.0, 0.2, 0.15), 0.7)
	world.spawn_fx("hell_in", b.position, 1.6, 1.0)
	world.raid._announce(tr("¡Furioso!"), Color(1.0, 0.35, 0.3), 
		tr("En %d s empieza su juicio: daño que no se esquiva, cada vez más fuerte") % roundi(GameData.RUSH_JUDGE))
	world.raid._net(["fury_fx", "fury"])
	_local_fx("fury", 0)
	if world.autopilot:
		print("MVPFURY on at %.1f s boss=%s dmg=%s speed=%.2f" % [_t, b.id, String.num_scientific(b.damage), b.speed])



func _judgement(b: Enemy) -> void :
	judged += 1
	if judged == 1:
		world.raid._announce(tr("¡Juicio del MVP!"), Color(1.0, 0.3, 0.25), tr("Cada vez más fuerte: derrótalo ya"))


	world.spawn_fx("hell_in", b.position, 1.4, 1.0)
	world.raid._net(["fury_fx", "mark", judged])
	_local_fx("mark", judged)
	var pct: = GameData.RUSH_JUDGE_PCT * pow(GameData.RUSH_JUDGE_GROW, judged - 1)

	var me: WeakRef = weakref(self)
	var n: = judged
	world.get_tree().create_timer(GameData.RUSH_JUDGE_WARN, false).timeout.connect( func():
		var f = me.get_ref()
		if f != null:
			f._strike(pct, n))



func _strike(pct: float, n: int) -> void :
	if not on or n != judged or world == null or not is_instance_valid(world) or not world.running:
		return
	world.raid._net(["fury_fx", "strike", judged])
	_local_fx("strike", judged)

	var b = _boss.get_ref()
	if b != null and is_instance_valid(b):
		world.spawn_fx("lightning", (b as Enemy).position, 1.4, 1.0)
		world.spawn_fx("hell_in", (b as Enemy).position, 1.6, 1.0)
	for h in world.heroes:
		if not is_instance_valid(h) or h.downed or h.hp <= 0.0:
			continue
		world.hurt_what = "Juicio del MVP"
		var hp0: = h.hp
		h.take_damage(h.max_hp * pct, world, null, true, true)
		if world.autopilot:
			print("MVPFURY strike %d pct=%.2f hero=%s hp %d -> %d / %d" % [n, pct, h.class_id, hp0, h.hp, h.max_hp])




func _local_fx(kind: String, n: int) -> void :
	match kind:
		"fury":
			world.shake(0.8)
			world.play_sound("warning", 0.0, 2.0)
			var b = _boss.get_ref() if not world.net.is_client() else world.boss
			if b != null and is_instance_valid(b):
				aura(b)
		"mark":
			if n == 1:
				world.play_sound("warning", 0.0, 2.0)
			world.play_sound("curse", 0.2, -6.0)
			_pulse(n)
		"strike":
			world.shake(0.7 + minf(0.8, 0.06 * n))
			world.hud.flash(Color(1.0, 0.1, 0.05), 0.3, minf(0.25, 0.12 + 0.02 * n))
			world.play_sound("thunder", 0.1, -2.0)
			world.play_sound("meteor", 0.1, -6.0)




func client_fx(ev: Array) -> void :
	var kind: = str(ev[1])
	var n: = int(ev[2]) if ev.size() > 2 else 0
	if kind == "clear":
		at = 0.0
		on = false
		judged = 0
		_seen = 0
		_clear_fx()
		return
	if kind == "mark":
		judged = n
	_local_fx(kind, n)





func promote(limit: float, fight_t: float, boss: Enemy) -> bool:
	var fresh: = _seen > 0 and (Time.get_ticks_msec() - _seen) / 1000.0 < 3.0 and at > 0.0
	var was_on: = fresh and on
	var t: = _t if fresh else fight_t
	var j: = judged if fresh else 0
	var jin: = _judge_in if fresh else 0.0
	begin(limit)
	if at <= 0.0:
		return false
	_t = t
	_seen = 0
	if was_on:
		on = true
		judged = j
		_judge_in = jin
		if boss != null and is_instance_valid(boss):
			boss.speed *= GameData.RUSH_FURY_SPEED
			if not boss.has_meta("fury_aura"):
				aura(boss)
	return was_on



func net_state(ev: Array) -> void :
	at = float(ev[1])
	_t = float(ev[2])
	on = bool(ev[3])
	judged = int(ev[4])
	_judge_in = float(ev[5])
	_seen = Time.get_ticks_msec()

	var b: Enemy = world.boss
	if on and b != null and is_instance_valid(b) and not b.has_meta("fury_aura"):
		aura(b)




func hud_line() -> Dictionary:
	if at <= 0.0:
		return {}
	var t: = _t
	var judge_in: = _judge_in
	if world.net.is_client():

		var since: = (Time.get_ticks_msec() - _seen) / 1000.0
		if _seen == 0 or since > 1.5:
			return {}
		t += since
		judge_in -= since
	if not on:
		var left: = at - t
		if left > GameData.MVP_FURY_WARN:
			return {}
		return {"text": tr("Furioso en %s") % UiKit.time_text(maxf(0.0, left)), "stage": 0}
	if judged == 0:
		return {"text": tr("Juicio en %d s") % ceili(maxf(0.0, at + GameData.RUSH_JUDGE - t)), "stage": 1}
	return {"text": tr("Juicio x%d") % judged, "stage": 2}





func aura(b: Enemy) -> Node3D:
	b.set_meta("fury_aura", true)
	if b.visual != null:
		b.visual.tint = Color(1.0, 0.55, 0.5)
	var glow: = Vfx.ground_glow(b, Vector3(0, 0.05, 0), b.radius * 2.2, Color(1.0, 0.12, 0.06, 0.75))
	if glow == null:
		return null
	glow.render_priority = GameData.MVP_UNDER_PRIORITY
	var tw: = glow.create_tween().set_loops()
	tw.tween_property(glow, "modulate:a", 0.35, 0.3).set_trans(Tween.TRANS_SINE)
	tw.tween_property(glow, "modulate:a", 1.0, 0.3).set_trans(Tween.TRANS_SINE)
	_fx.append(glow)
	return glow



func _pulse(n: int) -> void :
	for c in _fx:
		if is_instance_valid(c):
			(c as Node3D).scale = Vector3.ONE * (1.0 + 0.06 * minf(8.0, n))


func _clear_fx() -> void :
	for c in _fx:
		if is_instance_valid(c):
			(c as Node).queue_free()
	_fx.clear()
