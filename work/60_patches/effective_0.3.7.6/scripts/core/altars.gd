class_name Altars
extends Node







const RO_FONT_BOLD = preload("res://assets/ro/fonts/SCDream6.otf")
const Temple = preload("res://scripts/core/temple.gd")

var world: World

var waiting: Array[Dictionary] = []

var taken: Array[String] = []

var mods: = {}
var _timer: = 0.0
static var _ring_shader: Shader

var _guards: Array = []

var _hypno_due: Array = []

var _floor_rose: = false



var _tier: = 0
var _prayers: = {}
var _drawn: Array = []


# [MOD v33] measured placement statistics for user://mod_probe_altar.txt - one counter per rung of
# _free_spot() (see the comment there), the closest/farthest drop, and the worst walk detour ratio.
var mod_spot_calls: = 0

var mod_spot_rungs: = [0, 0, 0, 0, 0]

var mod_spot_none: = 0

var mod_spot_near: = INF

var mod_spot_far: = 0.0

var mod_spot_detour: = 0.0

var _mod_spot_written: = -1000000


func reset() -> void :
	for a in waiting:
		if is_instance_valid(a.node):
			a.node.queue_free()
	waiting.clear()
	taken.clear()
	mods.clear()
	_guards.clear()
	_hypno_due = GameData.HYPNO_AT.duplicate()
	_floor_rose = false
	_tier = Temple.tier()



	var cid: String = world.player.class_id if world != null and world.player != null else ""
	_prayers = {} if world != null and world.net != null and world.net.is_client() else Temple.prayers(cid)
	_drawn.clear()
	_timer = _next_wait()
	# [MOD v39] What the bucket tables in game_data.gd (MOD_ALTAR_TIER / MOD_ALTAR_TIER_W) pay out at the
	# Temple level this battle starts at, so an edit can be checked without doing arithmetic: one line per
	# tier, "id(bucket) share of the roll", plus a WARNING for every id the tables do not place - the drift
	# that let the old weight map quietly ignore five altars for five versions. Written once per battle;
	# ./play.sh --probe reads it, work/logs/altar_odds/sim_tier.gd prints the same table headless.
	var mod_odds: = GameData.mod_altar_odds()
	print("MODPROBE altar odds (temple tier ", _tier, ")\n", mod_odds)
	var mod_odds_f: = FileAccess.open("user://mod_probe_altar_odds.txt", FileAccess.WRITE)
	if mod_odds_f != null:
		mod_odds_f.store_string("battle start, temple tier %d at %s\n%s" % [
			_tier, Time.get_datetime_string_from_system(), mod_odds])




func _next_wait() -> float:
	var every: Array = Temple.altar_every(_tier)
	# [MOD v47] MOD_ALTAR_EVERY_MIN: take the low end of the live table (60 s / 65 s with constancy)
	# instead of rolling 60-90 / 65-80; false = the shipped uniform roll.
	if GameData.MOD_ALTAR_EVERY_MIN:
		return float(every[0])
	return randf_range(float(every[0]), float(every[1]))



func prayer(id: String) -> String:
	return str(_prayers.get(id, ""))


func mod(key: String) -> float:
	return float(mods.get(key, 0.0))




func set_shown(on: bool) -> void :
	for a in waiting:
		if is_instance_valid(a.node):
			a.node.visible = on





func client_tick(delta: float) -> void :
	for a: Dictionary in waiting:
		if not is_instance_valid(a.get("node")):
			continue
		var dist: = INF
		for h in world.heroes:
			if is_instance_valid(h) and not h.downed:
				dist = minf(dist, Vector2(h.position.x - a.pos.x, h.position.z - a.pos.z).length())
		var on: = dist < GameData.ALTAR_RADIUS
		var was: float = a.fill
		a.fill = clampf(a.fill + _fill_step(a, on, delta), 0.0, GameData.ALTAR_CHANNEL * 0.98)
		a.near = move_toward(float(a.get("near", 0.0)), 1.0 if dist < 9.0 else 0.0, delta * 3.0)
		if a.has("card") and is_instance_valid(a.card):
			for l: Label3D in a.card.get_children():
				l.modulate.a = a.near
				l.outline_modulate.a = 0.9 * a.near
			a.card.visible = a.near > 0.01
		var mat: ShaderMaterial = a.ring.material_override
		mat.set_shader_parameter("progress", a.fill / GameData.ALTAR_CHANNEL)
		mat.set_shader_parameter("near", maxf(a.near, 0.25))
		if on and was <= 0.0:
			world.play_sound("beginspell", 0.0, -4.0)
		if on:
			a.pulse = float(a.get("pulse", 0.0)) - delta
			if a.pulse <= 0.0:
				a.pulse = 0.3
				var col: Color = GameData.ALTARS[a.id].color
				Vfx.ring(world.fx_root, a.pos + Vector3(0, 0.1, 0), 0.6 + 1.6 * a.fill / GameData.ALTAR_CHANNEL, col.lightened(0.3), 0.35)
				world.play_sound("ui_click", 0.0, -16.0 + 10.0 * a.fill / GameData.ALTAR_CHANNEL)




func tick(delta: float, pace: = 1.0) -> void :


	var frozen: = world.raid.active()
	if not world.running or (frozen and world.raid.state != "portal"):
		return
	if not frozen:
		_rise(delta, pace)
	for i in range(waiting.size() - 1, -1, -1):
		var a: Dictionary = waiting[i]
		if not frozen:
			a.life -= delta

		var dist: = INF
		var near: Player = null
		for h in world.heroes:
			if not h.downed:
				var dh: = Vector2(h.position.x - a.pos.x, h.position.z - a.pos.z).length()
				if dh < dist:
					dist = dh
					near = h
		var on: = dist < GameData.ALTAR_RADIUS


		if on and GameData.ALTARS[a.id].get("calm", false):
			_barrier(a)
		a["by"] = near
		var was: float = a.fill
		a.fill = clampf(a.fill + _fill_step(a, on, delta), 0.0, GameData.ALTAR_CHANNEL)

		a.near = move_toward(float(a.near), 1.0 if dist < 9.0 else 0.0, delta * 3.0)
		for l: Label3D in a.card.get_children():
			l.modulate.a = a.near
			l.outline_modulate.a = 0.9 * a.near
		a.card.visible = a.near > 0.01
		var mat: ShaderMaterial = a.ring.material_override
		mat.set_shader_parameter("progress", a.fill / GameData.ALTAR_CHANNEL)
		mat.set_shader_parameter("near", maxf(a.near, 0.25))
		if on and was <= 0.0:
			world.play_sound("beginspell", 0.0, -4.0)
		if on:
			a.pulse = float(a.pulse) - delta
			if a.pulse <= 0.0:
				a.pulse = 0.3
				var col: Color = GameData.ALTARS[a.id].color
				Vfx.ring(world.fx_root, a.pos + Vector3(0, 0.1, 0), 0.6 + 1.6 * a.fill / GameData.ALTAR_CHANNEL, col.lightened(0.3), 0.35)
				world.play_sound("ui_click", 0.0, -16.0 + 10.0 * a.fill / GameData.ALTAR_CHANNEL)
		if a.fill >= GameData.ALTAR_CHANNEL:
			_accept(a)
			waiting.remove_at(i)
		elif a.life <= 0.0:
			_crumble(a)
			waiting.remove_at(i)
	_check_guards()




func _fill_step(a: Dictionary, on: bool, delta: float) -> float:
	if on:
		a["out_t"] = 0.0
		return delta
	a["out_t"] = float(a.get("out_t", 0.0)) + delta
	return - delta * GameData.ALTAR_DRAIN if float(a.out_t) > GameData.ALTAR_GRACE else 0.0




func holds(p: Player) -> bool:
	for a: Dictionary in waiting:
		if Vector2(p.position.x - a.pos.x, p.position.z - a.pos.z).length() < GameData.ALTAR_RADIUS:
			return true
	return false




func _barrier(a: Dictionary) -> void :
	var r: = GameData.BALDUR_BARRIER
	for e in world.enemies_in_radius(a.pos, r):
		if e.dead or e.prop != "":
			continue
		var away: Vector3 = (e.position - a.pos) * Vector3(1, 0, 1)
		if away.length_squared() < 0.01:
			away = Vector3(1, 0, 0).rotated(Vector3.UP, randf() * TAU)
		e.knock = away.normalized() * GameData.BALDUR_PUSH
	if world.clock >= float(a.get("barrier_fx", -99.0)):
		a["barrier_fx"] = world.clock + 0.45
		Vfx.ring(world.fx_root, a.pos + Vector3(0, 0.15, 0), r, Color(GameData.ALTARS[a.id].color).lightened(0.2), 0.45)



func _rise(delta: float, pace: float) -> void :


	var climb: = world.tower
	if climb != null and (climb.state != "fight" or _floor_rose):
		return
	var had: = waiting.size()
	_timer -= delta * pace
	if _timer <= 0.0:
		_timer = _next_wait()


		if waiting.filter( func(w): return str(w.get("id", "")) != "hypnotist").size() < GameData.ALTAR_MAX:
			spawn()



	if climb == null:
		if not _hypno_due.is_empty() and world.time >= float(_hypno_due[0]):
			var due: = float(_hypno_due[0])
			if world.time > due + GameData.HYPNO_WINDOW:
				_hypno_due.pop_front()
			elif _hypno_ok():
				_hypno_due.pop_front()
				spawn("hypnotist")
			if _hypno_due.is_empty() and world.endless:
				_hypno_due.append(maxf(due, world.time) + GameData.HYPNO_ENDLESS_EVERY)
		elif _hypno_due.is_empty() and world.endless:
			_hypno_due.append(world.time + GameData.HYPNO_ENDLESS_EVERY)
	_floor_rose = climb != null and waiting.size() > had




const ALTAR_APART: = 9.0


const ALTAR_MIN_GAP: = 4.6



# [MOD v33] The shipped search, one rung wider at a time: the MOD_ALTAR_DIST ring, then that ring widened
# out to MOD_ALTAR_WIDE, then the whole band from the MOD_ALTAR_MIN standoff out to the shipped far bound,
# then the 8-direction projection at the mod radius, and last the shipped projection at the shipped radius,
# line for line. Rung 1 is the answer in an open field; 2-5 only mean the hero is standing in a corner, and
# every rung is nearer than the shipped 25-30 tiles.
func _free_spot(any_gap: = false) -> Vector3:
	var best: = _free_spot_try(float(GameData.MOD_ALTAR_DIST[0]), float(GameData.MOD_ALTAR_DIST[1]), any_gap)
	var rung: = 1

	if best == Vector3.INF:
		rung = 2
		best = _free_spot_try(float(GameData.MOD_ALTAR_DIST[0]), GameData.MOD_ALTAR_WIDE, any_gap)



	if best == Vector3.INF:
		rung = 3
		best = _free_spot_try(GameData.MOD_ALTAR_MIN, float(GameData.ALTAR_DIST[1]), any_gap)



	if best == Vector3.INF:
		rung = 4
		best = _free_spot_aim(any_gap, float(GameData.MOD_ALTAR_DIST[0]))



	if best == Vector3.INF:
		rung = 5
		var from: = world.player.position
		for k in 8:
			var p: = world.map.reachable_point(from + Vector3(float(GameData.ALTAR_DIST[0]), 0, 0).rotated(Vector3.UP, TAU * k / 8.0 + randf() * 0.5), from)
			if p == Vector3.INF:
				continue
			if any_gap or waiting.all( func(a): return Vector2(p.x - a.pos.x, p.z - a.pos.z).length() >= ALTAR_MIN_GAP):
				best = p
				break
	_probe_spot(rung, best)
	return best





# [MOD v33] the 8-direction projection at the mod radius - eight rays at `at` tiles, each snapped to the
# nearest walkable tile - like the shipped one below it, with two changes: the closest hit wins instead of
# the first one, and a point the snap dragged back inside the MOD_ALTAR_MIN standoff is only used if nothing
# else was found, so a hero who already stands next to an altar does not get a second one dropped under his
# feet while a usable tile is a few steps away.
func _free_spot_aim(any_gap: bool, at: float) -> Vector3:
	var from: = world.player.position
	var near_best: = Vector3.INF
	var near_d: = INF
	var last: = Vector3.INF
	var last_d: = INF
	for k in 8:
		var p: = world.map.reachable_point(from + Vector3(at, 0, 0).rotated(Vector3.UP, TAU * k / 8.0 + randf() * 0.5), from)
		if p == Vector3.INF:
			continue
		if not any_gap and not waiting.all( func(a): return Vector2(p.x - a.pos.x, p.z - a.pos.z).length() >= ALTAR_MIN_GAP):
			continue
		var d: = Vector2(p.x - from.x, p.z - from.z).length()
		if d < GameData.MOD_ALTAR_MIN:
			if d < last_d:
				last = p
				last_d = d
			continue
		if d < near_d:
			near_best = p
			near_d = d
	if near_best != Vector3.INF:
		return near_best
	return last





# [MOD v33] the measurement, not the guess: which rung answered, how far the drop really was, and the worst
# detour the walk filter let through. Counters run per placement (a spawn, and a relocation when a Horde
# Descent floor changes under the hero - horde_descent.gd:365 asks the same search); the print and the file
# are throttled to GameData.MOD_PROBE_MS like the other probes, and walk_steps is already built for this
# frame by the search above it.
func _probe_spot(rung: int, at: Vector3) -> void :
	mod_spot_calls += 1
	mod_spot_rungs[rung - 1] = int(mod_spot_rungs[rung - 1]) + 1
	if at == Vector3.INF:
		mod_spot_none += 1
	else:
		var from: = world.player.position
		var d: = Vector2(at.x - from.x, at.z - from.z).length()
		var s: = float(world.map.walk_steps(at, from))
		mod_spot_near = minf(mod_spot_near, d)
		mod_spot_far = maxf(mod_spot_far, d)
		if s > 0.0:
			mod_spot_detour = maxf(mod_spot_detour, s / maxf(1.0, d))
	if Time.get_ticks_msec() - _mod_spot_written < GameData.MOD_PROBE_MS:
		return
	_mod_spot_written = Time.get_ticks_msec()
	var t: = "placements=%d none=%d rung[7-10,7-18,4-30,aim7,aim25]=%s dist=%.1f..%.1f tiles (%.2f..%.2f s at 4 u/s) worst_walk/straight=%.2f (ring=%s wide=%.0f min=%.1f shipped=%s)" % [
		mod_spot_calls, mod_spot_none, str(mod_spot_rungs), mod_spot_near, mod_spot_far, mod_spot_near / 4.0,
		mod_spot_far / 4.0, mod_spot_detour, str(GameData.MOD_ALTAR_DIST), GameData.MOD_ALTAR_WIDE,
		GameData.MOD_ALTAR_MIN, str(GameData.ALTAR_DIST)]
	print("MODPROBE altar: ", t)
	var f: = FileAccess.open("user://mod_probe_altar.txt", FileAccess.WRITE)
	if f != null:
		f.store_string(t + "\nat=" + Time.get_datetime_string_from_system() + "\n")
		f.close()






func _free_spot_try(near: float, far: float, any_gap: bool) -> Vector3:
	var best: = Vector3.INF
	var best_gap: = -1.0
	var from: = world.player.position
	for i in 24:
		var p: = world.map.find_point_around(from, near, far)
		if p == Vector3.INF or not world.map.can_reach(p, from):
			continue

		var steps: = world.map.walk_steps(p, from)
		if steps < 0 or steps > Vector2(p.x - from.x, p.z - from.z).length() * GameData.ALTAR_WALK_MULT + GameData.ALTAR_WALK_SLACK:
			continue
		var gap: = INF
		for a in waiting:
			gap = minf(gap, Vector2(p.x - a.pos.x, p.z - a.pos.z).length())
		if gap >= ALTAR_APART:
			return p
		if gap > best_gap and (any_gap or gap >= ALTAR_MIN_GAP):
			best_gap = gap
			best = p
	return best



func floor_over() -> void :
	for a in waiting:
		_crumble(a)
	waiting.clear()
	_floor_rose = false






func build_fit() -> Dictionary:
	var p: Player = world.player
	if p == null or not is_instance_valid(p) or world.time < GameData.ALTAR_FIT_AFTER:
		return {}
	var share: = {"basic": 0.0, "proc": 0.0, "skill": 0.0, "slow": 0.0, "summon": 0.0}
	var total: = 0.0
	var crits: = 0.0
	var hits: = 0.0
	for tag in world.meter:
		var m: Dictionary = world.meter[tag]
		var d: = float(m.get("dmg", 0.0))
		total += d
		hits += float(m.get("hits", 0))
		crits += float(m.get("crits", 0))
		var t: = str(tag)
		var sk: Dictionary = GameData.SKILLS.get(t, {})
		if t == "basic":
			share.basic += d
		elif t.begins_with("proc:"):
			share.proc += d
		elif t in ["poison", "bleed", "burn"]:
			share.slow += d
		elif str(sk.get("type", "")) == "summon" or t.begins_with("homun") or GameData.HOMUNCULI.has(t) or t == "u_maya":
			share.summon += d
		else:
			share.skill += d
	if total <= 0.0:
		return {}
	var fit: = {}
	var k: = func(x: float) -> float:
		return clampf(GameData.ALTAR_FIT_MIN + GameData.ALTAR_FIT_K * x, GameData.ALTAR_FIT_MIN, GameData.ALTAR_FIT_MAX)


	var dots: = 0.0
	for key in ["burn_power", "bleed_power", "poison_dmg"]:

		dots += float(p.effects.get(key, 0.0)) - float(p.altar_mods.get(key, 0.0))

	var summoner: bool = p.homun_type != "" or float(p.effects.get("summon_dmg", 0.0)) - float(p.altar_mods.get("summon_dmg", 0.0)) > 0.0\
	or p.skills.keys().any( func(s): return str(GameData.SKILLS.get(s, {}).get("type", "")) == "summon")
	for id in GameData.ALTAR_ROLE:
		match str(GameData.ALTAR_ROLE[id]):
			"basic", "proc", "skill":
				fit[id] = k.call(float(share[GameData.ALTAR_ROLE[id]]) / total)
			"slow":
				fit[id] = k.call(share.slow / total + (0.25 if dots > 0.0 else 0.0))
			"summon":
				fit[id] = k.call(share.summon / total + (0.3 if summoner else 0.0))
			"crit":
				fit[id] = k.call(0.5 * crits / maxf(1.0, hits))
			"sustain":



				var healer: = false
				for h in world.heroes:
					if is_instance_valid(h) and (float(h.effects.get("heal_power", 0.0)) - float(h.altar_mods.get("heal_power", 0.0)) > 0.0
							or h.skills.keys().any( func(s): return str(GameData.SKILLS.get(s, {}).get("type", "")) == "heal")):
						healer = true
				var coop: bool = world.heroes.size() > 1
				fit[id] = GameData.ALTAR_FIT_MAX if healer and coop else (GameData.ALTAR_FIT_MAX * 0.8 if healer or float(p.effects.get("lifesteal", 0.0)) > 0.0
					else (1.1 if coop else 0.8))
			"tank":



				var own_reflect: = float(p.effects.get("reflect", 0.0)) - float(p.altar_mods.get("reflect", 0.0))
				fit[id] = GameData.ALTAR_FIT_MAX * 0.8 if own_reflect > 0.0 or p.block_chance() > 0.15 or p.armor - float(p.altar_mods.get("armor", 0.0)) >= 150.0 else 0.8
			"status":
				fit[id] = GameData.ALTAR_FIT_MAX * 0.8 if p.skills.keys().any( func(s): return GameData.SKILLS.get(s, {}).has("status")) else 0.6
	return fit




func spawn(force: = "", where: = Vector3.INF, pray: = "") -> void :



	var pick: = force
	if pick == "":

		var skip: = []
		for id in GameData.ALTARS:
			if GameData.ALTARS[id].get("once", false) and (taken.has(id) or waiting.any( func(w): return str(w.get("id", "")) == id)):
				skip.append(id)
		# [MOD] v36/v38 altar filter: spawn-increasing altars (a positive "spawn" mod) are dead weight once the crowd is deep, so pull them from the roll via the shipped skip list and let the reward altars take the slot.
		# Two arms: the crowd is at MOD_ALTAR_SPAWN_CROWD_AT of the spawn_enemy() cap (v36, dynamic - rollable again when it thins), or the taken spawn stack mod("spawn") has reached MOD_ALTAR_SPAWN_STACK_AT (v38, sticky).
		# The v38 arm exists because the 2026-12-12 play-test showed the crowd arm alone almost never arms: the fuse throttles plain spawns from 30 alive, so a build that keeps killing pins the crowd far under 102 and thor/freyr/eir kept rolling after 3+ stacks.
		# The 1e-6 slack is float hygiene, not balance: three 0.3 stacks accumulate as 0.8999999999999998, so the bare ">=" would let freyr/eir x3 slip past the designed 3-stack boundary (caught by sim_stack.gd part A).
		# Pure insertion into the shipped skip build; the Temple.draw() call below is untouched.
		if _crowd_near_cap() or mod("spawn") >= GameData.MOD_ALTAR_SPAWN_STACK_AT - 0.000001:
			for id in GameData.ALTARS:
				if float(GameData.ALTARS[id].get("mods", {}).get("spawn", 0.0)) > 0.0 and not skip.has(id):
					skip.append(id)
		# [MOD v39] the bad-bucket cap: once GameData.MOD_ALTAR_BAD_MAX altars of the guarded bucket have been
		# OFFERED this battle (counted from _drawn, which is per-run and appended at offer time), every id of
		# that bucket joins the skip list - so "rare" means "at most once", not "once and then again by luck".
		# The shipped repeat decay is why a cap is needed at all: temple.gd:404 multiplies a weight by
		# ALTAR_REPEAT_K (0.6) per time that id has come up, over an _drawn that is never trimmed, so an id
		# nobody has seen keeps its full weight while the good ones sink - measured, that multiplies a small
		# bucket's share 1.8-3.5x over a battle (work/logs/altar_odds/sim_tier.gd, part B). The weight decides
		# how soon the one appearance is; this decides that it is the last. MOD_ALTAR_BAD_MAX = 0 skips the
		# check entirely. Your own prayer is still respected: the pity narrows the pool AFTER the skip filter,
		# so a bad god you marked PREFER can be forced while the bucket is still in the roll - and can never be
		# resurrected once this cap has removed it (the mod changes what the game rolls, not what you chose).
		if GameData.MOD_ALTAR_BAD_MAX > 0:
			var mod_bad_seen: = 0
			for id in _drawn:
				if GameData.mod_altar_tier(str(id)) == GameData.MOD_ALTAR_BAD_TIER:
					mod_bad_seen += 1
			if mod_bad_seen >= GameData.MOD_ALTAR_BAD_MAX:
				for id in GameData.mod_altar_ids(GameData.MOD_ALTAR_BAD_TIER):
					if not skip.has(id):
						skip.append(id)
		pick = Temple.draw(_tier, _prayers, _drawn, skip, build_fit())
		# [MOD v40] MOD_ALTAR_SCRIPTED: slot _drawn.size() of the scripted order outranks the roll above - the
		# random pick is discarded, everything else (rng consumption, the skip build, the empty-pool return for
		# a slot the script does not fill) is the untouched v39 game. The scripted pick flows through the
		# shipped lines below: it is appended to _drawn (repeat decay, bad cap and once-skip all count it) and
		# your prayer mark still decides its good/bad side - the mod changes the order, not what you chose.
		# If the pool went empty (draw "") but the script names an id, the scripted altar still spawns.
		var mod_scripted: = GameData.mod_altar_scripted(_drawn.size())
		if mod_scripted != "":
			pick = mod_scripted
		if pick == "":
			return
		_drawn.append(pick)
		pray = prayer(pick)
	elif pray in Temple.KINDS:

		_prayers[pick] = pray
	elif world.net != null and world.net.is_client():


		_prayers.erase(pick)
	var at: = where if where != Vector3.INF else _free_spot(GameData.ALTARS[pick].has("npc"))
	if at == Vector3.INF:
		return
	at = Vector3(at.x, world.map.height_at(at), at.z)
	var d: Dictionary = GameData.altar_def(pick, world.horde)
	var node: = Node3D.new()
	world.run_root.add_child(node)
	node.global_position = at
	var path: = RoAssets.model_path(str(d.get("model", "")))
	if d.has("npc"):
		var spr: = RoAssets.sprite([str(d.npc)])
		if spr != null:
			var npc: = RoVisual.new()
			node.add_child(npc)
			npc.setup(spr, Color.WHITE, 20, 1.0)
			npc.play(0, true)
			Altars.presence_decor(node, npc, Color(d.color))
	elif ResourceLoader.exists(path):
		var model: = (load(path) as PackedScene).instantiate() as Node3D
		node.add_child(model)
		_fit_height(model, float(d.get("height", 3.5)) * 1.4)
	if not d.has("npc"):
		var glow: = Vfx.ground_glow(node, Vector3(0, 0.04, 0), GameData.ALTAR_RADIUS * 1.3, Color(d.color, 0.55))
		var tw: = glow.create_tween().set_loops()
		tw.tween_property(glow, "modulate:a", 0.35, 0.9).set_trans(Tween.TRANS_SINE)
		tw.tween_property(glow, "modulate:a", 0.9, 0.9).set_trans(Tween.TRANS_SINE)
	var ring: = _rune_circle(Color(d.color))
	node.add_child(ring)
	var card: = _deal_card(d, pray)
	node.add_child(card)

	node.add_to_group(RoVisual.VIEW_GROUP)
	node.rotation.y = RoVisual.view_yaw

	node.scale = Vector3(1, 0.01, 1)
	var rise: = node.create_tween()
	rise.tween_property(node, "scale", Vector3.ONE, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Vfx.ring(world.fx_root, at + Vector3(0, 0.1, 0), 3.0, Color(d.color), 0.6)
	var life: = GameData.HYPNO_LIFE if d.has("npc") else GameData.ALTAR_LIFE
	waiting.append({"id": pick, "node": node, "pos": at, "life": life, "fill": 0.0, "ring": ring, 
		"card": card, "near": 0.0, "pulse": 0.0, "pray": pray})




# [MOD] v36: true when the live crowd is at/over MOD_ALTAR_SPAWN_CROWD_AT of the cap spawn_enemy()
# enforces (same math: solo MAX_ENEMIES, coop MAX_ENEMIES_COOP, tower/horde lower it). Read only by
# spawn()'s crowd-capped altar filter; the roll site is the only consumer, forced spawns bypass it.
func _crowd_near_cap() -> bool:
	if world == null or world.enemies == null or world.heroes == null:
		return false
	var coop: bool = world.heroes.size() > 1
	var cap: int = maxi(GameData.MAX_ENEMIES, GameData.MAX_ENEMIES_COOP if not OS.has_feature("web") else 0) if coop else GameData.MAX_ENEMIES
	if world.tower != null:
		cap = mini(cap, GameData.CROWD_CAP_TOWER_COOP if coop else GameData.CROWD_CAP_TOWER)
	if world.horde:
		cap = GameData.HORDE_CAP_COOP if coop else GameData.HORDE_CAP
	return world.enemies.size() >= int(cap * GameData.MOD_ALTAR_SPAWN_CROWD_AT)


func _rune_circle(col: Color) -> MeshInstance3D:
	if _ring_shader == null:
		_ring_shader = Shader.new()
		_ring_shader.code = "shader_type spatial;\nrender_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, blend_add, shadows_disabled;\nuniform vec4 col : source_color = vec4(1.0);\nuniform float progress = 0.0;\nuniform float near = 0.0;\nvoid fragment() {\n\tvec2 p = UV * 2.0 - 1.0;\n\tfloat r = length(p);\n\tfloat a = atan(p.x, -p.y);\n\tfloat u = fract(a / 6.2831853 + 1.0);\n\tfloat ring = smoothstep(0.80, 0.84, r) * smoothstep(0.97, 0.93, r);\n\tfloat arc = ring * step(u, progress);\n\tfloat inner = smoothstep(0.60, 0.63, r) * smoothstep(0.72, 0.69, r);\n\tfloat marks = step(0.55, fract((a + TIME * (0.6 + progress * 3.0)) / 6.2831853 * 18.0));\n\tfloat glow = exp(-pow((r - 0.88) * 9.0, 2.0)) * progress;\n\tfloat core = smoothstep(0.55, 0.0, r) * progress * progress * 0.5;\n\tfloat pulse = 0.85 + 0.15 * sin(TIME * 5.0);\n\tfloat v = ring * 0.22 * near + arc * 1.3 + inner * marks * (0.18 + 0.8 * progress) * near + glow * 0.7 * pulse + core;\n\tALBEDO = mix(col.rgb, vec3(1.0), arc * 0.35 + core * 0.6);\n\tALPHA = clamp(v, 0.0, 1.0);\n}"




















	var m: = MeshInstance3D.new()
	var q: = PlaneMesh.new()
	q.size = Vector2.ONE * GameData.ALTAR_RADIUS * 2.4
	m.mesh = q
	var mat: = ShaderMaterial.new()
	mat.shader = _ring_shader
	mat.set_shader_parameter("col", col)
	mat.render_priority = -1
	m.material_override = mat
	m.position = Vector3(0, 0.08, 0)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m




func _deal_card(d: Dictionary, pray: = "") -> Node3D:
	var card: = Node3D.new()
	var up: = Vector3(0, cos(World.CAMERA_PITCH), - sin(World.CAMERA_PITCH))
	var top: = float(d.get("height", 3.5)) * 1.4 + 0.9
	var lines: = []
	if pray != "":
		var guest: bool = world.net.is_client()
		var said: = ""
		match pray:
			Temple.PREFER:
				said = tr("Preferido por la plegaria del líder") if guest else tr("Tu dios preferido")
			Temple.FAVOR:
				said = tr("Favorecido por la plegaria del líder") if guest else tr("Favorecido por tu plegaria")
			_:
				said = tr("Rechazado por la plegaria del líder") if guest else tr("Rechazado por tu plegaria")
		lines.append(["✦ " + said + " ✦", Color(1.0, 0.86, 0.45) if pray == Temple.PREFER else (Color(0.75, 0.88, 1.0) if pray == Temple.FAVOR
			else Color(1.0, 0.6, 0.55)), 34])
		top += 0.5
	lines.append([tr(str(d.name)), Color(d.color).lightened(0.35), 54])
	if str(d.get("bad", "")) != "":

		lines.append([tr(str(d.bad)) if d.get("calm", false) else _signed("−", tr(str(d.bad))), Color(d.color).lightened(0.2) if d.get("calm", false) else Color(1.0, 0.55, 0.5), 42])
	lines.append([_signed("+", tr(str(d.good))), Color(0.55, 1.0, 0.6), 42])
	for i in lines.size():
		var l: = Label3D.new()
		l.text = lines[i][0]
		l.font = RO_FONT_BOLD
		l.font_size = lines[i][2]
		l.pixel_size = 0.012
		l.outline_size = 9
		l.outline_modulate = Color(0, 0, 0, 0.9)
		l.modulate = lines[i][1]
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.render_priority = 19
		l.outline_render_priority = 18
		l.position = up * (top - i * 0.62)
		card.add_child(l)
	card.visible = false
	return card



static func _fit_height(model: Node3D, h: float) -> void :
	var box: = AABB()
	var first: = true
	for m in model.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = (m as MeshInstance3D).get_aabb()
		var t: = model.global_transform.affine_inverse() * (m as MeshInstance3D).global_transform
		b = t * b
		box = b if first else box.merge(b)
		first = false
	if first or box.size.y <= 0.01:
		return
	var k: = h / box.size.y
	model.scale = Vector3(k, k, k)
	model.position = Vector3( - box.get_center().x * k, - box.position.y * k, - box.get_center().z * k)



func _accept(a: Dictionary) -> void :
	var id: String = a.id
	var d: Dictionary = GameData.altar_def(id, world.horde)
	if d.has("npc"):
		_hypnotize(a, d)
		return

	if d.has("karma"):
		var by: Player = a.get("by") if a.get("by") != null and is_instance_valid(a.get("by")) else world.player
		world.karma.take_altar(id, by)
		_celebrate(a, d)
		return
	take(id)
	if d.get("mods", {}).has("guardians"):
		_call_guardians(a.pos)
	_celebrate(a, d)

	world.hell_late.profane(a.pos)



func take(id: String, restoring: = false) -> void :

	var d: Dictionary = GameData.altar_def(id, world.horde)
	taken.append(id)

	if world.net.recording() and not restoring:
		world.net.altar_taken(id)
	if not world.autopilot and not restoring:
		Save.bump("altars")
		Save.stat_max("altars_run", taken.size())
	var pm: Dictionary = d.get("mods", {})
	for k in pm:
		mods[k] = mod(k) + float(pm[k])


	if pm.has("mvp_early") and not restoring:
		world.rush_endless_mvp(float(pm.mvp_early))


	for p in world.heroes:
		for k in GameData.ALTAR_HERO_KEYS:
			if pm.has(k):
				p.altar_mods[k] = float(p.altar_mods.get(k, 0.0)) + float(pm[k])
		if pm.has("legend"):
			p.equipment.legend_bonus += float(pm.legend)
		if pm.has("choices"):
			p.extra_choices += int(pm.choices)
		if pm.has("rerolls"):
			p.rerolls += int(pm.rerolls)
		if pm.has("banishes"):
			p.banishes += int(pm.banishes)
		p.recompute()

		if pm.has("lives") and not restoring:
			p.revives += int(pm.lives)
		if pm.has("heal") and not restoring and not p.downed:
			p.hp_free(p.max_hp)
	world.hud.refresh_altars()


func _celebrate(a: Dictionary, d: Dictionary) -> void :

	Vfx.column(world.fx_root, a.pos, d.color)
	Vfx.burst(world.fx_root, a.pos, 4.0, d.color)
	Vfx.ring(world.fx_root, a.pos + Vector3(0, 0.1, 0), 6.0, Color(d.color).lightened(0.4), 0.7)
	if RoEffect.spawn(world.fx_root, "joblvup", a.pos, 1.0, null) == null:
		Vfx.column(world.fx_root, a.pos, Color(1, 1, 0.8))
	world.play_sound("portal_open", 0.0, -2.0)
	world.play_sound("job_levelup", 0.0, -6.0)
	world.shake(0.3)
	world.hud.flash(Color(d.color, 1.0), 0.35)
	var line: = tr(str(d.good)) if str(d.get("bad", "")) == "" or d.get("calm", false) else "%s   ·   %s" % [tr(str(d.bad)), tr(str(d.good))]
	world.party_announce(tr("%s acepta tu ofrenda") % tr(str(d.god)), Color(d.color).lightened(0.25), line)
	var node: Node3D = a.node
	var tw: = node.create_tween()
	tw.tween_property(node, "scale", Vector3(1.15, 1.15, 1.15), 0.15)
	tw.tween_property(node, "scale", Vector3(0.01, 0.01, 0.01), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(node.queue_free)


static var _spiral_shader: Shader








static func presence_decor(node: Node3D, npc: RoVisual, col: Color, opts: = {}) -> void :
	var radius: = float(opts.get("radius", GameData.ALTAR_RADIUS))
	var eyes: Array = opts.get("eyes", [Color(0.85, 0.7, 1.0, 0.95), Color(0.55, 1.0, 1.0, 0.95)])
	if _spiral_shader == null:
		_spiral_shader = Shader.new()
		_spiral_shader.code = "shader_type spatial;\nrender_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, blend_mix, shadows_disabled;\nuniform vec4 col : source_color = vec4(1.0);\nuniform vec4 edge : source_color = vec4(1.0);\nvoid fragment() {\n\tvec2 p = UV * 2.0 - 1.0;\n\tfloat r = length(p);\n\tfloat a = atan(p.y, p.x);\n\t// Dark violet arms turning inwards, a bright line along each one.\n\tfloat s = sin(a * 3.0 + r * 13.0 - TIME * 2.4);\n\tfloat arms = smoothstep(0.1, 0.8, s);\n\tfloat line = exp(-pow((s - 0.95) * 9.0, 2.0));\n\tfloat fade = smoothstep(1.0, 0.62, r) * smoothstep(0.03, 0.2, r);\n\tfloat rim = exp(-pow((r - 0.93) * 20.0, 2.0)) * (0.7 + 0.3 * sin(TIME * 3.0));\n\tvec3 dark = col.rgb * 0.32;\n\tvec3 c = mix(dark, col.rgb * 1.3 + 0.15, line);\n\tc = mix(c, edge.rgb, rim);\n\tALBEDO = c;\n\tALPHA = clamp((arms * 0.62 + line * 0.5) * fade + rim * 0.85 + exp(-r * r * 14.0) * 0.5, 0.0, 0.95);\n}"



















	var spiral: = MeshInstance3D.new()
	var plane: = PlaneMesh.new()
	plane.size = Vector2.ONE * radius * 2.9
	spiral.mesh = plane
	var mat: = ShaderMaterial.new()
	mat.shader = _spiral_shader
	mat.set_shader_parameter("col", col)
	mat.set_shader_parameter("edge", opts.get("edge", Color(0.45, 0.95, 1.0)))
	mat.render_priority = -2
	spiral.material_override = mat
	spiral.position.y = 0.05
	spiral.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(spiral)

	npc.sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	npc.sprite.render_priority = 2

	if bool(opts.get("float", true)):
		var lift: = npc.sprite.position
		var bob: = npc.create_tween().set_loops()
		bob.tween_property(npc.sprite, "position", lift + Vector3(0, 0.55, 0), 1.4).set_trans(Tween.TRANS_SINE)
		bob.tween_property(npc.sprite, "position", lift + Vector3(0, 0.3, 0), 1.4).set_trans(Tween.TRANS_SINE)

	var aura: = Sprite3D.new()
	aura.texture = RoAssets.radial(Color.WHITE, 128)
	aura.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	aura.shaded = false
	aura.pixel_size = 3.2 / 128.0
	aura.modulate = Color(col.darkened(0.35), 0.6)
	aura.position = Vector3(0, 1.3, 0)
	aura.render_priority = -1
	node.add_child(aura)
	var pulse: = aura.create_tween().set_loops()
	pulse.tween_property(aura, "modulate:a", 0.25, 1.1).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(aura, "modulate:a", 0.6, 1.1).set_trans(Tween.TRANS_SINE)

	var orbit: = Node3D.new()
	orbit.position = Vector3(0, 1.25, 0)
	node.add_child(orbit)
	for i in 3:
		var eye: = Sprite3D.new()
		eye.texture = RoAssets.radial(Color.WHITE, 64)
		eye.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		eye.shaded = false
		eye.pixel_size = 0.5 / 64.0
		eye.modulate = eyes[0] if i != 1 else eyes[1]
		var ang: = TAU * i / 3.0
		eye.position = Vector3(cos(ang), 0.15 * sin(ang * 2.0), sin(ang)) * 0.95
		orbit.add_child(eye)
	var spin: = orbit.create_tween().set_loops()
	spin.tween_property(orbit, "rotation:y", TAU, 3.2).as_relative()

	var mist: = CPUParticles3D.new()
	mist.amount = 26
	mist.lifetime = 2.2
	mist.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	mist.emission_ring_axis = Vector3.UP
	mist.emission_ring_radius = radius * 1.1
	mist.emission_ring_inner_radius = 0.3
	mist.emission_ring_height = 0.1
	mist.direction = Vector3.UP
	mist.spread = 12.0
	mist.gravity = Vector3(0, 0.6, 0)
	mist.initial_velocity_min = 0.3
	mist.initial_velocity_max = 0.8
	mist.scale_amount_min = 0.5
	mist.scale_amount_max = 1.1
	var fade: = Gradient.new()
	fade.colors = PackedColorArray([Color(col.darkened(0.3), 0.0), Color(col.darkened(0.2), 0.55), opts.get("mist_end", Color(0.45, 0.25, 0.7, 0.0))])
	fade.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	mist.color_ramp = fade
	var quad: = QuadMesh.new()
	quad.size = Vector2(0.45, 0.45)
	var qm: = StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.vertex_color_use_as_albedo = true
	qm.albedo_texture = RoAssets.radial(Color.WHITE, 64)
	quad.material = qm
	mist.mesh = quad
	node.add_child(mist)



func forgettable(p: Player = null) -> Array:
	if p == null:
		p = world.player

	return p.skills.keys()








func hypno_offer(old: String, p: Player = null) -> Array:
	if p == null:
		p = world.player
	var gone: = [old, _base_of(old)]
	var actives: = p.skills.keys().filter( func(id): return id != old and not p.is_passive(id)).size()
	var passives: = p.skills.keys().filter( func(id): return id != old and p.is_passive(id)).size()



	var out: = p.skills.keys().filter( func(id): return id != old)
	for id in p.skill_pool() + p.passive_pool():
		if not GameData.SKILLS.has(id) or p.skills.has(id) or out.has(id) or gone.has(id) or GameData.HYPNO_KEEP.has(id)\
		or p.evolved_from(id) or not p.has_needs(id) or p.banished.has("skill:" + id) or p.sn_mult_full(id, old):
			continue
		if (passives < p.max_passives()) if p.is_passive(id) else (actives < p.max_skills()):
			out.append(id)


	var lv: = _hypno_levels(old, p)
	return out.filter( func(id): return hypno_gain(id, lv, p) > 0)




func hypno_gain(id: String, lv: int, p: Player = null) -> int:
	if p == null:
		p = world.player
	if GameData.grows_past_cap(id):
		return lv
	var now: = int(p.skills[id].level) if p.skills.has(id) else 0
	return clampi(GameData.skill_cap(id) - now, 0, lv)



func _hypno_levels(old: String, p: Player = null) -> int:
	if p == null:
		p = world.player
	return GameData.MAX_SKILL_LEVEL + int(p.skills[old].level) - 1 if GameData.SKILLS[old].get("evolved", false) else int(p.skills[old].level)


func _hypno_ok() -> bool:
	if world.autopilot or world.menus.auto_pick or waiting.any( func(a): return GameData.ALTARS[a.id].has("npc")):
		return false

	return world.heroes.any( func(h): return is_instance_valid(h) and forgettable(h).any( func(id): return not hypno_offer(id, h).is_empty()))



static func _base_of(id: String) -> String:
	for base in GameData.EVOLUTIONS:
		if str(GameData.EVOLUTIONS[base].to) == id:
			return base
	return ""





func _hypnotize(a: Dictionary, d: Dictionary) -> void :
	var col: Color = d.color
	Vfx.ring(world.fx_root, a.pos + Vector3(0, 0.1, 0), 6.0, col.lightened(0.4), 0.7)
	Vfx.burst(world.fx_root, a.pos, 3.0, col)
	world.play_sound("beginspell", 0.0, -2.0)
	world.hud.flash(Color(col, 1.0), 0.3)
	var node: Node3D = a.node
	var tw: = node.create_tween()
	tw.tween_property(node, "scale", Vector3(0.01, 1.4, 0.01), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(node.queue_free)

	var by: Player = a.get("by") if a.get("by") != null and is_instance_valid(a.get("by")) else world.player
	if by != world.player and world.net.is_host() and world.net.ask_hypno(by):
		return
	hypno_choose()




func hypno_choose(remote: = false) -> void :
	var col: Color = GameData.ALTARS.hypnotist.color
	var p: = world.player
	var options: = forgettable().filter( func(id): return not hypno_offer(id).is_empty())
	if options.is_empty():
		return
	var notes: = {}
	for id in options:
		notes[id] = tr("Nv %d") % _hypno_levels(id)
	world.menus.show_start_skill(options.filter( func(id): return not p.is_passive(id)), func(old: String): _hypno_pick_new(old, remote), 
		tr("Mírame a los ojos... ¿qué técnica olvidas?"), "hypno_none", "-", options.filter( func(id): return p.is_passive(id)), 
		tr("Se olvida para siempre en esta partida y sus niveles pasan a la habilidad o pasiva que elijas"), 
		func(): _hypno_pass(remote), notes)




func _hypno_pass(remote: = false) -> void :
	var col: Color = GameData.ALTARS.hypnotist.color
	if remote:
		world.net.send_hypno("", "")
	else:
		world.player.banishes += GameData.HYPNO_PASS_BANISHES
	world.play_sound("levelup", 0.0, -6.0)
	world.hud.announce(tr("El Hipnotista"), col.lightened(0.3), tr("«Otra vez será... Toma, +%d Holy Water»") % GameData.HYPNO_PASS_BANISHES)


func _hypno_pick_new(old: String, remote: = false) -> void :
	var p: = world.player
	var lv: = _hypno_levels(old)
	var offer: = hypno_offer(old)

	var notes: = {}
	for id in offer:
		var now: = int(p.skills[id].level) if p.skills.has(id) else 0
		var gain: = hypno_gain(id, lv)

		notes[id] = [(tr("Nv %d → %d") % [now, now + gain]) if now > 0 else tr("Nueva  ·  Nv %d") % gain, now, now + gain]
	world.menus.show_start_skill(offer.filter( func(id): return not p.is_passive(id)), func(id: String):
			if remote:
				world.net.send_hypno(old, id)
			else:
				_hypno_learn(old, id, lv), 
		tr("Tu mente en blanco: ¿adónde van sus niveles?"), "hypno_none", "-", offer.filter( func(id): return p.is_passive(id)), 
		tr("%s (Nv %d) pasa todos sus niveles a una habilidad o pasiva, nueva o que ya tienes") % [tr(str(GameData.SKILLS[old].name)), lv], 
		Callable(), notes)


func _hypno_learn(old: String, id: String, lv: int, p: Player = null) -> void :
	if p == null:
		p = world.player
	p.skills.erase(old)
	p.banished.append("skill:" + old)

	if Player.base_skill(old) == "call_homunculus":
		for n in [p.homun_node] + p.homun_extra_nodes:
			if n != null and is_instance_valid(n):
				world.spawn_fx("h_levelup", n.position, 0.8, 0.8)
				n.queue_free()
		p.homun_node = null
		p.homun_extra_nodes.clear()
		p.homun_type = ""
		p.homun_extra.clear()
		if p == world.player:
			world.homun = null
	var base: = _base_of(old)
	if base != "":
		p.banished.append("skill:" + base)


	for i in hypno_gain(id, lv, p):
		p.add_skill(id)
	p.recompute()


	p.offer = []
	if p == world.player and world.menus.mode() == "level_up" and not world.net.is_client():
		world.menus.show_level_up(p.offered_choices(), true)
	var col: Color = GameData.ALTARS.hypnotist.color
	world.spawn_fx("joblvup", p.position, 1.0, 1.0, p)
	world.play_sound("levelup", 0.0, -4.0)
	var line: = tr("%s olvidada  ·  %s Nv %d") % [tr(str(GameData.SKILLS[old].name)), tr(str(GameData.SKILLS[id].name)), int(p.skills[id].level)]
	if p == world.player:
		world.hud.announce(tr("El Hipnotista"), col.lightened(0.3), line)
	else:
		world.label_over(p, line, col.lightened(0.3))



func hypno_remote(p: Player, old: String, id: String) -> void :
	if not p.skills.has(old) or not forgettable(p).has(old) or not hypno_offer(old, p).has(id):
		return
	_hypno_learn(old, id, _hypno_levels(old, p), p)


func _crumble(a: Dictionary) -> void :
	var node: Node3D = a.node
	var tw: = node.create_tween()
	tw.tween_property(node, "scale", Vector3(1, 0.01, 1), 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(node.queue_free)



func _call_guardians(at: Vector3) -> void :
	var pool: Array = []

	var st: Dictionary = TowerRun.tier_stage(world.tower.floor) if world.tower != null else world.stage
	for ev in st.get("events", []):
		if ev.type == "elite" and not pool.has(ev.mob):
			pool.append(ev.mob)
	if pool.is_empty() and not (st.get("spawns", []) as Array).is_empty():
		pool = [str(st.spawns[0].mob)]
	if pool.is_empty():
		pool = ["orc_warrior" if GameData.MONSTERS.has("orc_warrior") else GameData.MONSTERS.keys()[0]]
	var group: = []
	for i in GameData.EMPERIUM_GUARDS:
		var ang: = TAU * i / GameData.EMPERIUM_GUARDS
		var e: = world.spawn_enemy(str(pool[i % pool.size()]), at + Vector3(cos(ang), 0, sin(ang)) * 3.5, true, true, "guardia")
		if e != null:
			group.append(e)

			var pillar: = Vfx.beam(world.fx_root, e.position, Color(1.0, 0.85, 0.3), 7.0)
			get_tree().create_timer(1.4, false).timeout.connect( func():
				if is_instance_valid(pillar):
					pillar.queue_free())
			Vfx.burst(world.fx_root, e.position, 2.0, Color(1.0, 0.85, 0.3))
	if not group.is_empty():
		_guards.append({"at": at, "foes": group})
		world.shake(0.6)
		world.play_sound("warning", 0.0, -2.0)
		world.party_announce(tr("¡La guardia del Emperium despierta!"), Color(1.0, 0.82, 0.3), tr("Derrótala para ganar la Treasure Box del MVP y un nivel"))


func _check_guards() -> void :
	for i in range(_guards.size() - 1, -1, -1):
		var g: Dictionary = _guards[i]
		if g.foes.all( func(e): return not is_instance_valid(e) or e.dead):
			_guards.remove_at(i)
			world._drop_chest(world.player.position + Vector3(1.5, 0, 0.5), GameData.CHEST_ROLLS.boss, 2)


			for h in world.heroes:
				if is_instance_valid(h):
					h.grant_levels(1)
					world.spawn_fx("joblvup", h.position, 1.2, 1.0, h)
					world.label_over(h, tr("+1 nivel"), Color(0.7, 0.9, 1.0))
			world.party_announce(tr("¡La guardia del Emperium ha caído!"), Color(1, 0.85, 0.3), tr("Treasure Box del MVP y +1 nivel"))




static func _signed(sign: String, text: String) -> String:
	if text.begins_with("+") or text.begins_with("-") or text.begins_with("−"):
		return text
	return sign + "  " + text
