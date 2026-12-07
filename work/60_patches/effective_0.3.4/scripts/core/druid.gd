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


const BLADE_COUNT: = 2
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




const FEAST_MAX: = 8
const FEAST_MULT: = 2.0
const FEAST_SPREAD: = 3
const FEAST_FX: = "druid/at_frenzy_fang/frenzy_fang/frenzy_fang"



const DIVE_EVERY: = 5
const DIVE_FULL: = 5.0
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
		if float(p.effects.get("lg_blood_feast", 0.0)) > 0.0:
			_feast(world, p, float(v.call("range")))
	if s.get("claw_combo", false):
		var n: = int(p.get_meta("druid_claw", 0))
		if n % CLAW_EVERY == CLAW_EVERY - 1:
			world.spawn_fx(ALPHA_FX, p.position, 1.4 * p.area_mult, 1.0)
			world.play_sound("at_alpha_claw", 0.1, -3.0)
			world.shake(0.12)
		p.set_meta("druid_claw", n + 1)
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

	var blades: = float(p.effects.get("lg_beast_wind", 0.0))
	if blades > 0.0 and str(s.get("form", "")) != "":
		var wind: Dictionary = GameData.SKILLS.cutting_wind
		var first: = true
		for e in world.nearest_enemies(p.position, BLADE_REACH, BLADE_COUNT):
			world.delayed_aoe(e.position, float(wind.area) * sqrt(p.area_mult), v.call("damage") * blades, 0.15, wind, first)
			first = false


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



static func _feast(world: World, p: Player, reach: float) -> void :
	var list: Array = []
	for e in world.enemies_in_radius(p.position, reach + 0.5):
		if not e.dead and e.blood_stacks > 0 and e.blood > 0.0:
			list.append(e)
			if list.size() >= FEAST_MAX:
				break
	if list.is_empty():
		return
	world.spawn_fx(FEAST_FX, p.position, 1.0, 1.0, p)
	world.play_sound("at_frenzy_fang", 0.1, -4.0)
	for e in list:
		if not is_instance_valid(e) or e.dead or e.blood_stacks <= 0:
			continue

		var per: float = e.blood / maxf(1.0, e.blood_stacks) / GameData.BLEED_STORE
		var at: Vector3 = e.position
		e.blood *= FEAST_MULT
		e.blood_tag = "lg_blood_feast"
		e.blood_by = p
		world.dots.burst(world, e)
		var k: = 0
		for o in world.nearest_enemies(at, GameData.BLEED_SPLASH_RANGE + 1.0, FEAST_SPREAD + 2):
			if k >= FEAST_SPREAD:
				break
			if o == e or o.dead or o.hp <= 0.0:
				continue
			world.dots.bleed_on(world, o, per, "lg_blood_feast", p, true)
			k += 1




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
	if f == "raptor" and float(p.effects.get("lg_raptor_dive", 0.0)) > 0.0:
		_dive(world, p, target)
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
	var keep_tag: String = world.damage_tag
	world.damage_tag = "lg_raptor_dive"
	world.damage_by = p
	world.damage_enemy(target, p.basic_atk() * mult, Vector3.ZERO, "basic", p.basic_element(), "lg_raptor_dive")
	world.damage_tag = keep_tag



static func _gale(world: World, p: Player) -> void :
	var dmg: = p.basic_atk() * GALE_SHARE
	var basic: Dictionary = GameData.DRUID_BASIC.raptor
	world.spawn_fx(GALE_FX, p.position, 0.8, 1.0, p)
	world.play_sound("kr_wind_veil", 0.3, -6.0)
	var k: = 0
	for e in world.nearest_enemies(p.position, float(basic.range) + 1.0, GALE_SHOTS):
		var d: = ((e.position - p.position) * Vector3(1, 0, 1)).normalized()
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




static func shape_taken(world: World, p: Player, f: String) -> void :
	if f == "" or world == null:
		return
	world.spawn_fx(str(SHAPE_FX[f]), p.position, 1.0, 1.0, p)
	world.play_sound(str(SHAPE_SOUND[f]), 0.2, -2.0)
