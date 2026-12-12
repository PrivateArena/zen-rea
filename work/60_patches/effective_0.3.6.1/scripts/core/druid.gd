extends RefCounted




















const CHARGE_FULL: = 6
const CHARGE_MULT: = 2.0
const CHARGE_USES: = 3

const GROWTH_FULL: = 8








const CYCLE_MAX: = 5
const CYCLE_STEP: = 2.25
const CYCLE_TIME: = 5.0
const CYCLE_FX: = "druid/dr_ground_grow/ground_grow/ground_grow_full"


const CLAW_EVERY: = 3
const CLAW_ALPHA: = 3.0


const NOVA_MULT: = 2.5
const NOVA_AREA: = 4.0


const BLADE_REACH: = 9.0










const STACK_MAX: = 10
const STACK_TIME: = 2.0
const FURY_BLEED: = 0.05
const FURY_STATUS: = 0.03

const FURY_REACH: = 3.5
const FURY_FX: = "druid/kr_iron_howling/iron_howling/iron_howling"







const HUNT_MAX: = 4
const HUNT_TIME: = 4.0


const HUNT_DMG: = 0.25
const HUNT_BLEED: = 0.15
const HUNT_ECHOES: = 2
const HUNT_ECHO: = 0.6
const HUNT_ECHO_REACH: = 9.0
const GALE_ASPD: = 0.03
const GALE_EVERY: = 6
const GALE_SHOTS: = 3
const GALE_SHARE: = 0.6
const GALE_FX: = "druid/kr_wind_veil/wild_veil/wild_veil"
const FEAST_FX: = "druid/at_frenzy_fang/frenzy_fang/frenzy_fang"




const DIVE_EVERY: = 5
const DIVE_FULL: = 5.0









const PREY_VULN: = 0.3
const PREY_TIME: = 6.0
const PREY_CD: = 0.15
const PREY_GAP: = 0.3
const PREY_SPREAD: = 2
const PREY_KEEP: = 60
const PREY_PER_CAST: = 6


const LUNGE_STEPS: = 4
const LUNGE_SHARE: = 0.6
const LUNGE_REACH: = 9.0
const LUNGE_FX: = "druid/at_savage_lunge/savage_lunge/savage_lunge"



const PACK_MAX: = 5
const PACK_BITE: = 0.6
const PACK_REACH: = 12.0


const DEVOUR_MAX: = 4
const DEVOUR_TICKS: = 4.0






const FEATHER_MAX: = 10
const FEATHER_DRAWN: = 3
const FEATHER_SHOWN: = 90


const RECALL_SHARE: = 0.06
const RECALL_MAX: = 12
const RECALL_REACH: = 14.0
const RECALL_WIDTH: = 1.1
const SHARD_SHARE: = 0.08
const SHARD_AREA: = 2.2
const SHARD_FX: = "druid/kr_sharpen_hail/sharpen_hail_shot/sharpen_hail_shot"



const FIRE_TIME: = 5.0
const FIRE_BURN: = 0.15
const FIRE_SHOTS: = 6
const FIRE_SHARE: = 0.3


const VIVATUS_SPELL: = {"water": "ice_cloud", "wind": "thundering_call", "earth": "earth_stamp"}
const VIVATUS_AREA: = 3.0





const BEAST_FULL: = 12
const BEAST_TIME: = 8.0
const BEAST_DMG: = 2.0
const BEAST_HASTE: = 2.0
const BEAST_AREA: = 1.3
const BEAST_SCALE: = 1.5
const INSTINCT: = {"wolf": "wolf_instinct", "raptor": "raptorial_instinct"}







const HARMONY_TIME: = 5.0
const HARMONY_ELS: = ["water", "wind", "earth"]
const HARMONY_SPELL: = {"water": "ice_cloud", "wind": "thundering_call", "earth": "earth_stamp"}
const STORM_TIME: = 6.0
const STORM_PULSE: = 0.5
const STORM_SHARE: = 10.0
const STORM_AREA: = 3.5
const DIVE_FX: = "druid/at_pinion_shot/pinion_shot/pinion_shot"
const ALPHA_FX: = "druid/at_alpha_claw/alpha_claw/alpha_claw"
const NOVA_FX: = "druid/at_glacier_nova/glacier_nova/glacier_nova"
const CHARGE_FX: = "druid/thundering_attack/thundering_attack_y/thundering_attack_y"
const GROWTH_FX: = "druid/dr_ground_grow/ground_grow/ground_grow_full"
const BLOOM_UNDER: = "druid/kr_ground_bloom/ground_bloom_bottom/ground_bloom_bottom"
const SHAPE_FX: = {"wolf": "druid/dr_werewolf/werewolf/werewolf", "raptor": "druid/dr_wereraptor/wereraptor/wereraptor"}
const SHAPE_SOUND: = {"wolf": "dr_werewolf", "raptor": "dr_wereraptor"}


const SHAPE_BODY: = {"wolf": "druid_werewolf", "raptor": "druid_wereraptor"}



static func form(p: Player) -> String:


	if p.has_meta("net_shape"):
		return str(p.get_meta("net_shape"))
	if p.skills.has("werewolf"):
		return "wolf"
	if p.skills.has("wereraptor"):
		return "raptor"
	return ""



static func mount(p: Player) -> Dictionary:
	var f: = form(p)
	if f == "" or not RoAssets.has_sprite(str(SHAPE_BODY[f])):
		return {}
	return {"body": SHAPE_BODY[f], "weapon": "", "weapon_fx": "", "attack": 10}




static func skill_mult(p: Player, id: String, s: Dictionary) -> float:
	s = adapt(p, id, s)
	var m: = 1.0
	var el: = str(s.get("druid_el", ""))
	if el != "":
		m *= 1.0 + float(p.effects.get("druid_" + el, 0.0))
		if s.get("magic", false):
			m *= 1.0 + float(p.effects.get("druid_magic", 0.0))
		if el == "wind" and full_charge(p):
			m *= CHARGE_MULT
	var f: = str(s.get("form", ""))
	if f != "":
		m *= 1.0 + float(p.effects.get("druid_" + f, 0.0))
	if f == "wolf":
		m *= 1.0 + HUNT_DMG * int(p.get_meta("druid_hunt", 0))
	if f != "" and p.powers.has("druid_beast"):
		m *= BEAST_DMG
	if s.get("claw_combo", false) and int(p.get_meta("druid_claw", 0)) % CLAW_EVERY == CLAW_EVERY - 1:
		m *= CLAW_ALPHA

	m *= cycle_mult(p)




	if str(p.job2.get("id", "")) == "karnos":
		m *= GameData.proc_level_mult(p.level)

	var cycle: = float(p.effects.get("lg_nature_cycle", 0.0))
	if cycle > 0.0 and el != "" and s.get("magic", false):
		var last: = str(p.get_meta("druid_last_el", ""))
		var prev: = str(p.get_meta("druid_prev_el", ""))
		if last != "" and el != last:
			m *= 1.0 + cycle
			if prev != "" and prev != last and el != prev:
				m *= 1.0 + cycle
	return m







static func adapt(p: Player, id: String, s: Dictionary) -> Dictionary:
	if s.has("druid_el") or s.has("form") or not p.is_copy(id):
		return s


	var f: = Engine.get_process_frames()
	if f != _adapt_frame:
		_adapt_frame = f
		_adapted.clear()
	var key: = "%d|%s|%s" % [p.get_instance_id(), id, form(p)]
	if _adapted.has(key):
		return _adapted[key]
	var d: = s.duplicate()
	var el: = str(s.get("element", ""))
	if el in ["water", "wind", "earth"]:
		d["druid_el"] = el
		if el == "earth":
			d["growth"] = 1
	if not s.get("magic", false) and form(p) != "":
		d["form"] = form(p)
	_adapted[key] = d
	return d
static var _adapt_frame: = -1
static var _adapted: = {}



static func full_charge(p: Player) -> bool:
	return str(p.job2.get("id", "")) == "karnos" and int(p.get_meta("druid_charge", 0)) >= CHARGE_FULL



static func base_id(id: String) -> String:
	return id.trim_suffix("_x")



static func cycle(p: Player) -> int:
	return int(p.get_meta("druid_cycle", 0)) if str(p.job2.get("id", "")) == "karnos" else 0



static func cycle_mult(p: Player) -> float:
	return pow(CYCLE_STEP, cycle(p))



static func after_cast(world: World, p: Player, id: String, s: Dictionary, v: Callable) -> void :
	s = adapt(p, id, s)
	if s.has("bite_heal"):
		p.heal(p.max_hp * float(s.bite_heal), world, false, id)
		world.spawn_fx("druid/dr_hunger/hunger_target/hunger_target", p.position, 0.7, 0.8, p)
	var keep_tag: String = world.damage_tag
	var keep_by = world.damage_by
	world.damage_tag = id
	world.damage_by = p
	if s.get("claw_combo", false):
		var n: = int(p.get_meta("druid_claw", 0))
		if n % CLAW_EVERY == CLAW_EVERY - 1:
			world.spawn_fx(ALPHA_FX, p.position, 1.4 * p.area_mult, 1.0)
			world.play_sound("at_alpha_claw", 0.1, -3.0)
			world.shake(0.12)

			if s.get("prey", false):
				var k: = 0
				for e in world.enemies_in_radius(p.position, float(v.call("range")) * 1.4 * sqrt(p.area_mult)):
					_mark(world, p, e)
					k += 1
					if k >= PREY_PER_CAST * 2:
						break
		p.set_meta("druid_claw", n + 1)
	var f: = str(s.get("form", ""))

	if f == "wolf" and float(p.effects.get("lg_blood_feast", 0.0)) > 0.0:
		for e in world.nearest_enemies(p.position, maxf(float(v.call("range")), 4.0), PREY_PER_CAST):
			_mark(world, p, e)
	if s.get("devour", false):
		_devour(world, p, float(v.call("range")))
	if s.get("lunge", false):
		_lunge(world, p, v.call("damage") * LUNGE_SHARE)
	if s.get("pack", false):
		_pack(world, p, v.call("damage") * PACK_BITE)

	if f == "raptor":
		var dive: = float(p.effects.get("lg_raptor_dive", 0.0)) > 0.0
		if s.get("fire_eye", false):
			p.set_meta("druid_fire_until", world.clock + FIRE_TIME)
			_fire_feathers(world, p, v.call("damage") * FIRE_SHARE, float(v.call("range")))
		if s.get("recall", false):
			_recall(world, p, v.call("damage") * RECALL_SHARE, s, not dive)
		if s.get("shards", false):
			_shards(world, p, v.call("damage") * SHARD_SHARE, float(v.call("range")), not dive)
		if s.get("stick", false) or dive:
			var burn: float = v.call("damage") * FIRE_BURN
			for e in world.nearest_enemies(p.position, float(v.call("range")), maxi(1, roundi(v.call("count")))):
				stick(world, p, e, burn)
	world.damage_tag = keep_tag
	world.damage_by = keep_by


	_beast_count(world, p, f)
	if f == "" and s.get("magic", false) and str(s.get("druid_el", "")) != "" and not s.get("auto", false):
		_harmony(world, p, str(s.druid_el), v.call("damage"))
	if s.has("nova"):
		var n: = int(p.get_meta("druid_nova", 0)) + 1
		p.set_meta("druid_nova", n)
		if n % int(s.nova) == 0:
			_nova(world, p, s, v)
	if str(s.get("form", "")) == "wolf" and p.skills.has("wolf_instinct"):
		_hunt(world, p, id, v)

	if s.get("magic", false) and str(s.get("druid_el", "")) != "":
		var el: = str(s.druid_el)
		if el != str(p.get_meta("druid_last_el", "")):
			p.set_meta("druid_prev_el", p.get_meta("druid_last_el", ""))
			p.set_meta("druid_last_el", el)


	var twin: = float(p.effects.get("lg_beast_wind", 0.0))
	if twin > 0.0 and str(s.get("form", "")) != "":
		var spell: = "cutting_wind"
		var top: = 0.0
		for el in VIVATUS_SPELL:
			if float(p.effects.get("druid_" + el, 0.0)) > top:
				top = float(p.effects.get("druid_" + el, 0.0))
				spell = str(VIVATUS_SPELL[el])
		var sk: Dictionary = GameData.SKILLS[spell]

		var near: Array = world.nearest_enemies(p.position, BLADE_REACH, 8).duplicate()
		var most: = -1
		for e in near:
			var c: = world.enemies_in_radius(e.position, VIVATUS_AREA).size()
			if c > most:
				most = c
				near[0] = e
		if not near.is_empty():



			var kt: String = world.damage_tag
			var kb = world.damage_by
			world.damage_tag = "lg_beast_wind"
			world.damage_by = p
			world.delayed_aoe(near[0].position, maxf(float(sk.area), VIVATUS_AREA) * sqrt(p.area_mult), v.call("damage") * twin, 0.15, sk, true)
			world.damage_tag = kt
			world.damage_by = kb
			if str(p.job2.get("id", "")) == "karnos":
				var seen0: Dictionary = p.get_meta("druid_cycle_set", {})
				seen0[spell] = CYCLE_TIME
				p.set_meta("druid_cycle_set", seen0)


	if str(s.get("druid_el", "")) == "wind" and str(p.job2.get("id", "")) == "karnos":
		if full_charge(p):
			var left: = int(p.get_meta("druid_charge_uses", CHARGE_USES)) - 1
			p.set_meta("druid_charge_uses", left)
			if left <= 0:
				p.set_meta("druid_charge", 0)
		else:
			var c: = mini(CHARGE_FULL, int(p.get_meta("druid_charge", 0)) + int(s.get("charge", 0)))
			p.set_meta("druid_charge", c)
			if c >= CHARGE_FULL:
				p.set_meta("druid_charge_uses", CHARGE_USES)
				world.spawn_fx(CHARGE_FX, p.position, 0.9, 1.0, p)
				world.number(p.position + Vector3(0, 2.4, 0), TranslationServer.translate("¡Viento cargado!"), Color(1.0, 0.95, 0.5))


	if str(p.job2.get("id", "")) == "karnos" and not s.get("auto", false) and (s.has("druid_el") or s.has("form")):
		var seen: Dictionary = p.get_meta("druid_cycle_set", {})
		seen[base_id(id)] = CYCLE_TIME
		p.set_meta("druid_cycle_set", seen)
		var was: = int(p.get_meta("druid_cycle", 0))
		var n: = clampi(seen.size() - 1, 0, CYCLE_MAX)
		p.set_meta("druid_cycle", n)
		if n == CYCLE_MAX and was < CYCLE_MAX:
			world.spawn_fx(CYCLE_FX, p.position, 0.9, 1.0, p)
			world.number(p.position + Vector3(0, 2.4, 0), TranslationServer.translate("¡Ciclo salvaje!"), Color(0.6, 1.0, 0.6))

	if s.has("growth") and p.skills.has("earth_bud"):
		var g: = int(p.get_meta("druid_growth", 0)) + int(s.growth)
		if g >= GROWTH_FULL:
			g = 0
			bloom(world, p)
		p.set_meta("druid_growth", g)





static func _hunt(world: World, p: Player, id: String, v: Callable) -> void :
	var n: = int(p.get_meta("druid_hunt", 0))
	if str(p.get_meta("druid_hunt_last", "")) != id and n < HUNT_MAX:
		n += 1
		p.set_meta("druid_hunt", n)

		p.recompute()
		if n == HUNT_MAX:
			world.spawn_fx(FURY_FX, p.position, 0.9, 1.0, p)
			world.play_sound("kr_iron_howling", 0.3, -4.0)
	p.set_meta("druid_hunt_last", id)
	p.set_meta("druid_hunt_t", HUNT_TIME)
	if n < HUNT_MAX:
		return

	var wave: Dictionary = GameData.SKILLS.claw_wave
	var area: = float(wave.area) * sqrt(p.area_mult)
	var picked: Array = []
	for e in world.nearest_enemies(p.position, HUNT_ECHO_REACH, 16):
		if picked.size() >= HUNT_ECHOES:
			break
		if e.dead or e.position.distance_to(p.position) < area:
			continue
		if picked.any( func(o): return o.distance_to(e.position) < area * 1.5):
			continue
		picked.append(e.position)
	var keep_tag: String = world.damage_tag
	world.damage_tag = "wolf_hunt"
	world.damage_by = p
	var first: = true
	for at in picked:
		world.delayed_aoe(at, area, v.call("damage") * HUNT_ECHO, 0.12, wave, first)
		first = false
	world.damage_tag = keep_tag




static func _nova(world: World, p: Player, s: Dictionary, v: Callable) -> void :
	var near: = world.enemies_in_radius(p.position, v.call("range"))
	if near.is_empty():
		return
	var best: Enemy = near[0]
	var most: = -1
	for e in near.slice(0, 12):
		var n: = world.enemies_in_radius(e.position, NOVA_AREA).size()
		if n > most:
			most = n
			best = e
	var nova: = {"name": "Glacial Nova", "magic": true, "element": "water", "fx": NOVA_FX, "slow": 2.0, 
		"color": Color(0.6, 0.85, 1.0), "sound": "at_glacier_nova"}
	world.delayed_aoe(best.position, NOVA_AREA * sqrt(p.area_mult), v.call("damage") * NOVA_MULT, 0.35, nova, true)




static func bloom(world: World, p: Player) -> void :
	var lvl: = int(p.skills.earth_bud.level)
	var s: Dictionary = GameData.SKILLS.ground_bloom
	var was_tag: String = world.damage_tag
	world.damage_tag = "ground_bloom"
	world.damage_by = p
	var reach: = GameData.skill_value("ground_bloom", "range", lvl) * p.area_mult
	var dmg: = GameData.skill_value("ground_bloom", "damage", lvl) * skill_mult(p, "ground_bloom", s)
	for e in world.enemies_in_radius(p.position, reach):
		var away: = (e.position - p.position) * Vector3(1, 0, 1)
		world.damage_enemy(e, dmg, away.normalized() * float(s.knock), "skill", "earth")
	p.heal(p.max_hp * GameData.skill_value("ground_bloom", "heal", lvl), world, true, "ground_bloom")
	world.spawn_fx(str(s.fx), p.position, float(s.fx_size) * sqrt(p.area_mult), 1.0)
	world.spawn_fx(BLOOM_UNDER, p.position, float(s.fx_size) * sqrt(p.area_mult), 1.0)
	world.spawn_fx(GROWTH_FX, p.position, 0.8, 1.0, p)
	world.play_skill_sound(s)
	world.shake(0.14)
	world.damage_tag = was_tag



static func basic_mult(p: Player) -> float:
	var per: = float(p.effects.get("druid_gale", 0.0))
	if per <= 0.0 or form(p) != "raptor":
		return 1.0
	return 1.0 + per * int(p.get_meta("druid_fury_n", 0))



static func fury_aspd(p: Player) -> float:
	if float(p.effects.get("druid_gale", 0.0)) <= 0.0 or form(p) != "raptor":
		return 0.0
	return GALE_ASPD * int(p.get_meta("druid_fury_n", 0))




static func fury_effects(p: Player, effects: Dictionary) -> void :

	var hunt: = int(p.get_meta("druid_hunt", 0))
	if hunt > 0 and form(p) == "wolf":
		effects["bleed_dmg"] = float(effects.get("bleed_dmg", 0.0)) + HUNT_BLEED * hunt
	var per: = float(effects.get("druid_fury", 0.0))
	var n: = int(p.get_meta("druid_fury_n", 0))
	if per <= 0.0 or n <= 0 or form(p) != "wolf":
		return
	effects["proc_chance"] = float(effects.get("proc_chance", 0.0)) + per * n
	effects["bleed_dmg"] = float(effects.get("bleed_dmg", 0.0)) + FURY_BLEED * n
	effects["status_chance"] = float(effects.get("status_chance", 0.0)) + FURY_STATUS * n



static func tick(world: World, p: Player, delta: float) -> void :

	if int(p.get_meta("druid_hunt", 0)) > 0:
		var ht: = float(p.get_meta("druid_hunt_t", 0.0)) - delta
		p.set_meta("druid_hunt_t", ht)
		if ht <= 0.0:
			p.set_meta("druid_hunt", 0)
			p.set_meta("druid_hunt_last", "")
			p.recompute()

	if p.has_meta("druid_prey"):
		var prey: Array = p.get_meta("druid_prey")
		var i: = prey.size() - 1
		while i >= 0:
			if i >= prey.size():
				i = prey.size() - 1
				continue
			var e = prey[i]
			if not is_instance_valid(e):
				prey.remove_at(i)
			elif e.dead:
				prey.remove_at(i)
				_howl(world, p, e.position)
			elif world.clock >= e.mark_until:
				prey.remove_at(i)
			i -= 1

	if p.powers.has("druid_beast"):
		var fb: = form(p)
		for id in p.skills:
			var sd: Dictionary = GameData.SKILLS[id]
			if str(sd.get("form", "")) == fb and fb != "" and sd.type != "passive":
				p.skills[id].cd -= delta * (BEAST_HASTE - 1.0)
	show_big(p, p.powers.has("druid_beast"))

	if p.powers.has("druid_storm"):
		var st: = float(p.get_meta("druid_storm_t", 0.0)) - delta
		while st <= 0.0:
			st += STORM_PULSE
			_storm_blow(world, p)
		p.set_meta("druid_storm_t", st)

	var seen: Dictionary = p.get_meta("druid_cycle_set", {})
	if not seen.is_empty():
		for k in seen.keys():
			seen[k] = float(seen[k]) - delta
			if float(seen[k]) <= 0.0:
				seen.erase(k)
		p.set_meta("druid_cycle", clampi(seen.size() - 1, 0, CYCLE_MAX))
	if int(p.get_meta("druid_fury_n", 0)) <= 0:
		return
	var t: = float(p.get_meta("druid_fury_t", 0.0)) - delta
	p.set_meta("druid_fury_t", t)
	if t <= 0.0:
		_set_stacks(p, 0)



static func _set_stacks(p: Player, n: int) -> void :
	p.set_meta("druid_fury_n", n)
	if float(p.effects.get("druid_fury", 0.0)) > 0.0:
		p.recompute()





static func on_basic_hit(world: World, p: Player, target: Enemy) -> void :
	var f: = form(p)
	if f == "raptor" and not target.dead:


		if float(p.effects.get("lg_raptor_dive", 0.0)) > 0.0:
			stick(world, p, target, p.basic_atk() * FIRE_BURN)
		elif fire_eye(world, p):
			world.dots.burn_on(world, target, p.basic_atk() * FIRE_BURN, "flicking_tornado_x", p)
	if f == "wolf" and float(p.effects.get("druid_fury", 0.0)) > 0.0:
		var n: = int(p.get_meta("druid_fury_n", 0))
		p.set_meta("druid_fury_t", STACK_TIME)
		if n < STACK_MAX:
			n += 1
			_set_stacks(p, n)
			if n == STACK_MAX:
				world.spawn_fx(FURY_FX, p.position, 0.9, 1.0, p)
				world.play_sound("kr_iron_howling", 0.5, -4.0)
		if n >= STACK_MAX and not p.has_meta("druid_fury_hit"):

			p.set_meta("druid_fury_hit", true)
			for o in world.nearest_enemies(target.position, FURY_REACH, 2):
				if o != target and not o.dead:
					world.pool_basic(o, p.basic_atk(), ((o.position - p.position) * Vector3(1, 0, 1)).normalized() * 1.2, p.basic_element(), p)
					break
			p.remove_meta("druid_fury_hit")
	elif f == "raptor" and float(p.effects.get("druid_gale", 0.0)) > 0.0:
		var n: = mini(STACK_MAX, int(p.get_meta("druid_fury_n", 0)) + 1)
		p.set_meta("druid_fury_t", STACK_TIME)
		if n != int(p.get_meta("druid_fury_n", 0)):
			_set_stacks(p, n)
			if n == STACK_MAX:
				world.spawn_fx(GALE_FX, p.position, 0.8, 1.0, p)
		if n < STACK_MAX:
			return
		var k: = int(p.get_meta("druid_gale_n", 0)) + 1
		if k < GALE_EVERY:
			p.set_meta("druid_gale_n", k)
			return
		p.set_meta("druid_gale_n", 0)
		_gale(world, p)




static func _dive(world: World, p: Player, target: Enemy) -> void :
	if target.dead or target.hp <= 0.0:
		return
	var n: = int(target.get_meta("druid_dive", 0)) + 1
	if n < DIVE_EVERY:
		target.set_meta("druid_dive", n)
		return
	target.set_meta("druid_dive", 0)
	var mult: = float(p.effects.get("lg_raptor_dive", 0.0))
	if float(p.effects.get("druid_gale", 0.0)) > 0.0 and int(p.get_meta("druid_fury_n", 0)) >= STACK_MAX:
		mult = maxf(mult, DIVE_FULL)
	world.spawn_fx(DIVE_FX, target.position, 0.9, 1.0)
	world.play_sound("at_pinion_shot", 0.15, -6.0)

	var sf: = "shooting_feather_x" if p.skills.has("shooting_feather_x") else ("shooting_feather" if p.skills.has("shooting_feather") else "")
	var keep_tag: String = world.damage_tag
	var keep_by = world.damage_by
	world.damage_tag = "lg_raptor_dive"
	world.damage_by = p
	if sf != "":
		var sd: Dictionary = GameData.SKILLS[sf]
		var dmg: = GameData.skill_value(sf, "damage", int(p.skills[sf].level)) * skill_mult(p, sf, sd)
		world.damage_enemy(target, dmg * mult, Vector3.ZERO, "skill", Skills.element_of(p, sd), "lg_raptor_dive")
	else:
		world.damage_enemy(target, p.basic_atk() * mult, Vector3.ZERO, "basic", p.basic_element(), "lg_raptor_dive")
	world.damage_tag = keep_tag
	world.damage_by = keep_by



static func _gale(world: World, p: Player) -> void :
	var dmg: = p.basic_atk() * GALE_SHARE
	var basic: Dictionary = GameData.DRUID_BASIC.raptor
	world.spawn_fx(GALE_FX, p.position, 0.8, 1.0, p)
	world.play_sound("kr_wind_veil", 0.3, -6.0)
	var k: = 0
	for e in world.nearest_enemies(p.position, float(basic.range) + 1.0, GALE_SHOTS):
		var d: Vector3 = ((e.position - p.position) * Vector3(1, 0, 1)).normalized()
		world.spawn_projectile({
			"source": "basic", "basic": false, "tag": "wind_veil", "by": p, 
			"pos": p.position + Player.BOW_MUZZLE_UP + d * Player.BOW_MUZZLE_AHEAD, "dir": d, "speed": 22.0 * p.proj_mult, 
			"damage": dmg, "pierce": 0, "size": 0.22, "color": Color(0.8, 1.0, 0.9), 
			"slow": 0.0, "knock": 1.0, "arrow": false, "delay": 0.05 * k, 
			"image": str(basic.image), "tex_scale": float(basic.image_scale), 
			"hit_fx": "", "hit_fx_intensity": 1.0, "hit_sound": "", "element": p.basic_element(), 
			"bounces": 0, "seek": e, 
		})
		k += 1






static func show_big(p: Player, big: bool) -> void :
	if p.visual == null:
		return
	var vid: = p.visual.get_instance_id()
	var was: = int(p.get_meta("druid_big", 0))
	if big and was != vid:
		p.set_meta("druid_big", vid)
		p.visual.create_tween().tween_property(p.visual, "scale", Vector3.ONE * BEAST_SCALE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	elif not big and was != 0:
		p.remove_meta("druid_big")
		if was == vid:
			p.visual.create_tween().tween_property(p.visual, "scale", Vector3.ONE, 0.3)



static func _mark(world: World, p: Player, e: Enemy) -> void :
	if e.dead or e.hp <= 0.0:
		return
	var live: = world.clock < e.mark_until
	e.mark_vuln = maxf(e.mark_vuln if live else 0.0, PREY_VULN)
	e.mark_until = maxf(e.mark_until, world.clock + PREY_TIME)
	if not p.has_meta("druid_prey"):
		p.set_meta("druid_prey", [])
	var list: Array = p.get_meta("druid_prey")
	if not list.has(e):
		if list.size() >= PREY_KEEP:
			list.pop_front()
		list.append(e)
		world._skill_mark(e, "nomercy_claw_x", "mark_until", 0.75)




static func _howl(world: World, p: Player, at: Vector3) -> void :
	if float(p.effects.get("lg_blood_feast", 0.0)) > 0.0:
		var k: = 0
		for o in world.nearest_enemies(at, 6.0, PREY_SPREAD + 3).duplicate():
			if k >= PREY_SPREAD:
				break
			if o.dead or world.clock < o.mark_until:
				continue
			_mark(world, p, o)
			k += 1
	if world.clock < float(p.get_meta("druid_howl_at", -99.0)) + PREY_GAP:
		return
	p.set_meta("druid_howl_at", world.clock)
	for id in p.skills:
		var sd: Dictionary = GameData.SKILLS[id]
		if str(sd.get("form", "")) != "wolf" or sd.type == "passive":
			continue
		var s: Dictionary = p.skills[id]
		if float(s.cd) > 0.0:
			s.cd = maxf(0.0, float(s.cd) - PREY_CD * GameData.skill_value(id, "cooldown", int(s.level)) * p.cd_for(id))
	world.play_sound("kr_iron_howling", 1.5, -12.0)



static func _prey_near(world: World, p: Player, reach: float) -> Array:
	var out: Array = []
	if not p.has_meta("druid_prey"):
		return out
	for e in p.get_meta("druid_prey"):
		if is_instance_valid(e) and not e.dead and world.clock < e.mark_until and e.position.distance_to(p.position) <= reach:
			out.append(e)
	return out




static func _devour(world: World, p: Player, reach: float) -> void :
	var k: = 0
	for e in _prey_near(world, p, reach + 1.0):
		if k >= DEVOUR_MAX:
			break
		k += 1
		world.spawn_fx(FEAST_FX, e.position, 0.8, 1.0)
		if e.blood_stacks > 0 and e.blood > 0.0:
			world.dots.burst(world, e)
		if not e.dead:
			world.poison_burst(e, DEVOUR_TICKS, k <= 2)
	if k > 0:
		world.play_sound("at_frenzy_fang", 0.1, -4.0)



static func _lunge(world: World, p: Player, dmg: float) -> void :
	var near: Array = world.nearest_enemies(p.position, LUNGE_REACH, 12).duplicate()
	if near.is_empty():
		return
	var best: Enemy = near[0]
	var most: = -1
	for e in near:
		var c: = world.enemies_in_radius(e.position, 3.0).size()
		if c > most:
			most = c
			best = e
	var sk: = {"name": "Savage Lunge", "fx": LUNGE_FX, "fx_scale": 0.7, "color": Color(0.55, 0.65, 1.0), "sound": "at_savage_lunge"}
	var from: = p.position
	var to: = best.position
	for i in LUNGE_STEPS:
		var at: = from.lerp(to, float(i + 1) / LUNGE_STEPS)
		world.delayed_aoe(at, 2.0 * sqrt(p.area_mult), dmg, 0.05 + 0.06 * i, sk, i == 0)



static func _pack(world: World, p: Player, bite: float) -> void :
	var wolves: = mini(PACK_MAX, 1 + int(p.get_meta("druid_hunt", 0)))
	if float(p.effects.get("lg_blood_feast", 0.0)) > 0.0:
		wolves *= 2
	var targets: = _prey_near(world, p, PACK_REACH)
	if targets.size() < wolves:
		for e in world.nearest_enemies(p.position, PACK_REACH, wolves).duplicate():
			if targets.size() >= wolves:
				break
			if not targets.has(e):
				targets.append(e)
	if targets.is_empty():
		return
	var sk: = {"name": "Spectral Pack", "fx": FEAST_FX, "fx_scale": 0.7, "color": Color(0.5, 0.6, 1.0), "sound": "at_frenzy_fang"}
	for i in wolves:
		var e: Enemy = targets[i % targets.size()]
		if i < 5:
			world.spawn_fx(str(SHAPE_FX.wolf), e.position, 0.5, 0.7)
		world.delayed_aoe(e.position, 1.6 * sqrt(p.area_mult), bite, 0.12 + 0.05 * i, sk, i == 0)



static func fire_eye(world: World, p: Player) -> bool:
	return p.has_meta("druid_fire_until") and world.clock < float(p.get_meta("druid_fire_until"))




static func stick(world: World, p: Player, e: Enemy, burn: = 0.0) -> void :
	if e.dead or e.hp <= 0.0:
		return
	var n: = mini(FEATHER_MAX, int(e.get_meta("druid_feathers", 0)) + 1)
	e.set_meta("druid_feathers", n)
	_feather_look(world, e, n)
	if burn > 0.0 and fire_eye(world, p):
		world.dots.burn_on(world, e, burn, "flicking_tornado_x", p)
	if float(p.effects.get("lg_raptor_dive", 0.0)) > 0.0:
		_dive(world, p, e)




static func _feather_look(world: World, e: Enemy, n: int) -> void :
	if Vfx.hidden():
		return
	if world.get_tree().get_node_count_in_group("druid_feather") >= FEATHER_SHOWN:
		return
	if not e.has_meta("druid_feather_nodes"):
		e.set_meta("druid_feather_nodes", [])
	var nodes: Array = e.get_meta("druid_feather_nodes")
	if nodes.size() >= mini(n, FEATHER_DRAWN):
		return
	var tex: = RoAssets.effect_tex("druid_feather")
	if tex == null:
		return
	var spr: = Sprite3D.new()
	spr.texture = tex
	spr.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	spr.shaded = false
	spr.no_depth_test = true
	spr.render_priority = 11
	spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	spr.pixel_size = GameData.PIXEL_SIZE * 0.55
	var h: float = e.visual.height() if e.visual != null else 1.0
	spr.position = Vector3(randf_range(-0.35, 0.35), h * randf_range(0.3, 0.75), 0.05)
	spr.rotation.z = randf_range(-1.2, 1.2)
	spr.add_to_group("druid_feather")
	e.add_child(spr)
	nodes.append(spr)



static func feathers_off(e: Enemy) -> void :
	e.remove_meta("druid_feathers")
	if e.has_meta("druid_feather_nodes"):
		for n in e.get_meta("druid_feather_nodes"):
			if is_instance_valid(n):
				n.queue_free()
		e.remove_meta("druid_feather_nodes")



static func _feathered(world: World, p: Player, reach: float, most: int) -> Array:
	var out: Array = []
	for e in world.nearest_enemies(p.position, reach, most * 4).duplicate():
		if out.size() >= most:
			break
		if not e.dead and int(e.get_meta("druid_feathers", 0)) > 0:
			out.append(e)
	return out




static func _recall(world: World, p: Player, per: float, s: Dictionary, spend: bool) -> void :
	var el: = Skills.element_of(p, s)
	var hero: = p.position
	var basic: Dictionary = GameData.DRUID_BASIC.raptor
	var k: = 0



	var hit: = {}
	for e in _feathered(world, p, RECALL_REACH, RECALL_MAX):
		var n: = int(e.get_meta("druid_feathers", 0))
		var from: Vector3 = e.position
		if spend:
			feathers_off(e)
		var seg: = (hero - from) * Vector3(1, 0, 1)
		var length: = seg.length()
		if length < 0.3:
			continue
		var dir: = seg / length
		for o in world.enemies_in_radius(from + seg * 0.5, length * 0.5 + RECALL_WIDTH).duplicate():
			if o.dead:
				continue
			var rel: Vector3 = (o.position - from) * Vector3(1, 0, 1)
			var along: = clampf(rel.dot(dir), 0.0, length)
			if (rel - dir * along).length() <= RECALL_WIDTH:
				var oid: int = o.get_instance_id()
				if hit.has(oid):
					hit[oid][1] += per * n
				else:
					hit[oid] = [o, per * n]

		world.spawn_projectile({
			"source": "skill", "basic": false, "tag": "", "by": p, "ghost": true, 
			"pos": from + Vector3(0, 0.9, 0), "dir": dir, "speed": 30.0, 
			"damage": 0.0, "pierce": 99, "size": 0.25, "color": Color(0.8, 1.0, 0.9), 
			"slow": 0.0, "knock": 0.0, "arrow": false, "delay": 0.02 * k, "max_life": length / 30.0, 
			"image": str(basic.image), "tex_scale": float(basic.image_scale) * 1.3, 
			"hit_fx": "", "hit_fx_intensity": 1.0, "hit_sound": "", "element": el, "bounces": 0, 
		})
		k += 1
	for oid in hit:
		var o = hit[oid][0]
		if is_instance_valid(o) and not o.dead:
			world.damage_enemy(o, hit[oid][1], Vector3.ZERO, "skill", el, "typhoon_wing_x")
	if k > 0:
		world.play_sound("kr_wind_veil", 0.2, -6.0)



static func _shards(world: World, p: Player, per: float, reach: float, spend: bool) -> void :
	var sk: = {"name": "Feather Shards", "fx": SHARD_FX, "fx_scale": 0.8, "color": Color(0.75, 0.95, 0.85), "sound": "at_pinion_shot"}
	var first: = true
	for e in _feathered(world, p, reach + 2.0, FEATHER_MAX):
		var n: = int(e.get_meta("druid_feathers", 0))
		if spend:
			feathers_off(e)
		world.delayed_aoe(e.position, SHARD_AREA * sqrt(p.area_mult), per * n, 0.2, sk, first)
		first = false



static func _fire_feathers(world: World, p: Player, dmg: float, reach: float) -> void :
	var basic: Dictionary = GameData.DRUID_BASIC.raptor
	var k: = 0
	for e in world.nearest_enemies(p.position, reach, FIRE_SHOTS).duplicate():
		var d: Vector3 = ((e.position - p.position) * Vector3(1, 0, 1)).normalized()
		world.spawn_projectile({
			"source": "skill", "basic": false, "tag": "flicking_tornado_x", "by": p, 
			"pos": p.position + Player.BOW_MUZZLE_UP + d * Player.BOW_MUZZLE_AHEAD, "dir": d, "speed": 24.0 * p.proj_mult, 
			"damage": dmg, "pierce": 0, "size": 0.24, "color": Color(1.0, 0.6, 0.3), 
			"slow": 0.0, "knock": 1.0, "arrow": false, "delay": 0.04 * k, 
			"image": str(basic.image), "tex_scale": float(basic.image_scale) * 1.2, 
			"hit_fx": "", "hit_fx_intensity": 1.0, "hit_sound": "", "element": "fire", 
			"bounces": 0, "seek": e, 
		})
		stick(world, p, e, dmg)
		k += 1




static func _beast_count(world: World, p: Player, f: String) -> void :
	if f == "" or str(p.job2.get("id", "")) != "karnos" or not p.skills.has(str(INSTINCT.get(f, ""))):
		return
	if p.powers.has("druid_beast"):
		return
	var n: = int(p.get_meta("druid_beast_n", 0)) + 1
	if n < BEAST_FULL:
		p.set_meta("druid_beast_n", n)
		return
	p.set_meta("druid_beast_n", 0)
	p.add_power("druid_beast", BEAST_TIME)

	p.powers["druid_beast"] = BEAST_TIME
	world.spawn_fx(str(SHAPE_FX[f]), p.position, 1.8, 1.0, p)
	world.play_sound(str(SHAPE_SOUND[f]), 0.2, 0.0)
	world.shake(0.3)
	world.number(p.position + Vector3(0, 3.0, 0), TranslationServer.translate("¡Bestia primigenia!"), Color(0.95, 0.55, 0.3), true)




static func _harmony(world: World, p: Player, el: String, dmg: float) -> void :
	if str(p.job2.get("id", "")) != "karnos" or not p.skills.has("nature_logic") or not el in HARMONY_ELS:
		return
	var seen: Dictionary = p.get_meta("druid_harmony", {})
	seen[el] = [world.clock, dmg]
	p.set_meta("druid_harmony", seen)
	if p.powers.has("druid_storm"):
		return
	var sum: = 0.0
	for k in HARMONY_ELS:
		if not seen.has(k) or world.clock - float(seen[k][0]) > HARMONY_TIME:
			return
		sum += float(seen[k][1])
	seen.clear()
	p.set_meta("druid_storm_dmg", sum / HARMONY_ELS.size())
	p.set_meta("druid_storm_t", 0.0)
	p.set_meta("druid_storm_el", 0)
	p.add_power("druid_storm", STORM_TIME)

	p.powers["druid_storm"] = STORM_TIME
	world.spawn_fx(CYCLE_FX, p.position, 1.6, 1.0, p)
	world.play_sound("kr_thundering_call_y", 0.2, -2.0)
	world.shake(0.25)
	world.number(p.position + Vector3(0, 3.0, 0), TranslationServer.translate("¡Tormenta primigenia!"), Color(0.55, 0.95, 0.5), true)




static func _thickest(world: World, p: Player, reach: float, area: float):
	var best = null
	var most: = -1
	for e in world.nearest_enemies(p.position, reach, 8):
		var c: = world.enemies_in_radius(e.position, area).size() + (1000 if e.is_boss else 0)
		if c > most:
			most = c
			best = e
	return best




static func _storm_blow(world: World, p: Player) -> void :
	var area: = STORM_AREA * sqrt(p.area_mult)
	var at = _thickest(world, p, BLADE_REACH * sqrt(p.area_mult), area)
	if at == null:
		return
	var k: = int(p.get_meta("druid_storm_el", 0))
	p.set_meta("druid_storm_el", k + 1)
	var el: String = HARMONY_ELS[k % HARMONY_ELS.size()]
	var sk: Dictionary = GameData.SKILLS[str(HARMONY_SPELL[el])]
	var kt: String = world.damage_tag
	var kb = world.damage_by


	world.damage_tag = "druid_storm"
	world.damage_by = p
	world.delayed_aoe(at.position, area, float(p.get_meta("druid_storm_dmg", 0.0)) * STORM_SHARE, 0.05, sk, el == "wind")
	world.damage_tag = kt
	world.damage_by = kb




static func shape_taken(world: World, p: Player, f: String) -> void :
	if f == "" or world == null:
		return
	world.spawn_fx(str(SHAPE_FX[f]), p.position, 1.0, 1.0, p)
	world.play_sound(str(SHAPE_SOUND[f]), 0.2, -2.0)
