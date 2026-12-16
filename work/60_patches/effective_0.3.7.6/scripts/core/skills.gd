class_name Skills
extends RefCounted











static func element_of(p: Player, s: Dictionary) -> String:
	if s.get("uses_arrows", false) or falcon_arrows(p, s) or song_arrows(p, s):
		return p.arrow_element() if not p.effects.has("holy_weapon") else "holy"

	if p.effects.has("holy_weapon") and str(s.get("element", "neutral")) == "neutral":
		return "holy"

	if s.has("elements"):
		return str((s.elements as Array).pick_random())
	return s.get("element", "neutral")






static func falcon_arrows(p: Player, s: Dictionary) -> bool:
	return p != null and p.class_id == "archer" and (s.get("falcon_passive", false) or str(s.get("type", "")) == "falcon_assault")










const MELEE_TYPES: = ["melee_arc", "aoe_self", "backstab", "asura", "drill", "boomerang", "charge", "meteor", "kick", "axe_tornado", "cart_cannon", 
	"flying_kick", "leap", "issen", "soul_breaker", "full_strip"]
static func shown_element(p: Player, s: Dictionary) -> String:
	var type: = str(s.get("type", ""))
	if p != null:


		if p.huuma_on() and (s.has("huuma_form") or type == "huuma_storm"):
			return p.huuma_element()

		if type == "kunai_boom":
			return p.arrow_element()

		if s.get("kick_element", false):
			return p.basic_element()
	return melee_element(p, s) if type in MELEE_TYPES else element_of(p, s)



static func arrow_chip(p: Player, s: Dictionary) -> bool:
	return s.get("uses_arrows", false) or falcon_arrows(p, s) or song_arrows(p, s)





static func song_arrows(p: Player, s: Dictionary) -> bool:
	return p != null and p.class_id == "archer" and s.get("song", false)









static func melee_element(p: Player, s: Dictionary) -> String:
	var el: = element_of(p, s) if p != null else str(s.get("element", "neutral"))
	if el == "neutral" and p != null and not s.has("element") and not s.get("magic", false) and not s.get("song", false):
		el = p.basic_element()
	return el




static func _proj_sprite(p: Player, s: Dictionary) -> String:
	if s.get("ammo_sprite", false) and RoAssets.has_sprite("item_" + p.arrow_id):
		return "item_" + p.arrow_id
	if s.get("boomerang", false) and p.equipment != null:
		var it = p.equipment.slots.get("shield")
		if it != null:
			var key: = "item_%s" % str(it.id)
			if RoAssets.sprite([key]) != null:
				return key
	return s.get("proj_sprite", "")


static func arrow_mult(p: Player, s: Dictionary) -> float:
	var m: = p.arrow_bonus() if s.get("uses_arrows", false) else 1.0

	if s.get("archer_arrow", false):
		m *= 1.0 + float(p.effects.get("arrow_skill_dmg", 0.0))

	if s.get("thrown", false):
		m *= 1.0 + float(p.effects.get("throw_dmg", 0.0))
	return m




static func taunt(world: World, p: Player, e: Enemy) -> void :
	var time: float = float(p.provoke.time) * (GameData.TAUNT_BOSS if e.is_boss else 1.0)
	if e.is_boss and world.clock >= e.taunt_until:
		world.side_word(e, TranslationServer.translate("¡Provocado!"), Color(1.0, 0.45, 0.3))
	e.taunt(p, world.clock + time, float(p.provoke.vuln))
	world.stagger.debuff(world, p, e, "provoke")



const FOREIGN_CAST_TAGS: = ["hindsight", "u_clones", "soul_link"]


static func cast(world: World, p: Player, id: String, level: int, tag: = "") -> bool:
	var ok: = _cast(world, p, id, level, tag)


	if ok and p.class_id == "druid":
		var s: Dictionary = GameData.SKILLS[id]
		DRUID.after_cast(world, p, id, s, func(field: String) -> float:
			var x: = GameData.skill_value(id, field, level)
			return x * DRUID.skill_mult(p, id, s) if field == "damage" else x)
	return ok


const DRUID: = preload("res://scripts/core/druid.gd")


static func _cast(world: World, p: Player, id: String, level: int, tag: = "") -> bool:
	var s: Dictionary = GameData.SKILLS[id]

	if GameData.SKILL_REWORK.has(id.trim_suffix("_x")):
		s = Player.SKILL_REWORK.look(id, s)

	var plag_look: Dictionary = p.plag_of(id).get("look", {})
	if not plag_look.is_empty():
		s = s.duplicate()
		s.merge(plag_look, true)


	var crush: = 1.0
	var crush_far: = 1.0
	if s.get("combo_only", false):
		if tag != "combo":
			return false
		tag = id
		crush = p.crush_mult
		crush_far = p.crush_reach

	if GameData.is_stance(s):
		if tag != "stance":
			return false
		tag = id

	world.damage_tag = tag if tag != "" else id
	world.damage_by = p

	if s.get("lance", false) and float(p.effects.get("spear_stack", 0.0)) > 0.0:
		Player.LORD_KNIGHT.spear_cast(world, p)


	var power: = world.cast_power




	var foreign: = tag.begins_with("proc:") or tag in FOREIGN_CAST_TAGS or tag in GameData.AUTOCAST_TAGS


	var obsess: = 1.0
	if not foreign and p.obsession_on() and s.has("damage") and level > GameData.skill_cap(id):
		obsess = GameData.over_mult_k(s, level - GameData.skill_cap(id), float(GameData.PACTS.obsession.over_k))
	var v: = func(field: String) -> float:
		var x: = p.sv(id, field, level)
		if field == "damage":
			x *= obsess

		if field == "damage" and s.get("song", false):
			x *= p.song_power(id)
			if s.get("pulse", false):
				x *= p.pulse_mult

				x *= p.halo_mult(GameData.AURA_STACK_MAX)
		elif field == "range" and s.get("song", false):
			x *= p.halo_area()
		elif field == "status_chance" and s.get("song", false):
			x = x * p.song_cast + p.rhythm_status()




		if str(s.get("type", "")) == "orbit":
			if field == "damage":
				x *= p.halo_mult(GameData.AURA_STACK_MAX)
			elif field == "range":
				x *= p.halo_area()



		if field == "damage" and not tag.begins_with("proc:") and p.rule_open and str(p.job2.get("id", "")) == "professor":
			x *= p.conclave_mult(id)


		var amp: = float(p.effects.get("amp", 0.0))
		if amp > 0.0 and s.get("magic", false) and field == "damage":
			x *= 1.0 + amp

		if tag.begins_with("proc:") and field in ["amount", "heal_amount"]:
			x *= GameData.proc_level_mult(p.level)


		if field == "damage" and p.has_meta("st_raid_boost"):
			x *= float(p.get_meta("st_raid_boost"))

		if field == "damage" and not tag.begins_with("proc:") and p.rogue_copy(id):
			x *= 1.0 + GameData.ROGUE_COPY_DMG


		if field == "damage" and not foreign and p.powers.has("union") and p.effects.has("u_cosmos")\
		and p.own_as_proc(id) and p.is_copy(id):
			x *= GameData.U_COSMOS_KICK




		if field == "damage" and p.class_id == "ninja" and not tag.begins_with("proc:"):
			if s.get("thrown", false) and p.skills.has("mirror_image_x") and p.mirror_count() > 0:
				x *= 1.0 + p.mirror_count() * GameData.skill_value("mirror_image_x", "mult", int(p.skills.mirror_image_x.level))
			if s.get("ninjutsu", false) and str(s.get("element", "")) == "fire":
				x *= 1.0 + float(p.effects.get("burn_power", 0.0))

		if field == "damage" and s.get("ninjutsu", false) and not p.charms.is_empty():
			x *= 1.0 + (GameData.CHARM_DMG + float(p.effects.get("charm_dmg", 0.0))) * p.charms.size()


		if field == "damage" and not foreign:
			x *= p.copy_cast_mult(id, s)


		if field == "damage" and s.has("tank_hp"):
			x += p.scaling_hp() * float(s.tank_hp) + p.armor * float(s.tank_def)


		if field == "damage" and tag.begins_with("proc:"):
			x *= p.proc_bake





			var top: = GameData.skill_cap(id)
			if s.has("over_dmg_step") and level > top:
				x *= GameData.over_mult(s, "damage", level - top, float(s.get("over_step", GameData.OVERLEVEL_STEP))) / GameData.over_mult(s, "damage", level - top)
			if s.get("archer_arrow", false):
				x /= 1.0 + float(p.effects.get("arrow_skill_dmg", 0.0))

		if field == "damage":
			x *= crush * power

			if s.has("druid_el") or s.has("form") or (p.class_id == "druid" and p.is_copy(id) and not foreign):
				x *= DRUID.skill_mult(p, id, s)
		elif field == "range":
			x *= crush_far
		if field == "duration":



			return x * p.duration_mult if s.get("type", "") in ["ground", "gravity", "petal_rain"] or str(s.get("doram", "")) in ["picky", "tarou"] else minf(x * p.duration_mult, GameData.SKILL_DURATION_MAX)
		return x + p.extra_count if field == "count" and s.has("count") else x


	if p.class_id == "gunslinger" and s.has("damage") and not (foreign and p.is_copy(id)):
		World.Rebel.on_cast(world, p, id, v.call("damage") * arrow_mult(p, s), v.call("range") if s.has("range") else 6.0)


	if p.class_id == "doram" and tag == "":
		p.stampede_cast(id)
	match s.type:
		"melee_arc":
			return _melee_arc(world, p, s, v)
		"meteor":
			return _meteor_assault(world, p, s, v)
		"kick":
			return _kick(world, p, s, v)
		"flying_kick":
			return _flying_kick(world, p, s, v)
		"leap":
			return _leap(world, p, s, v)
		"warmth":



			var up: = p.powers.has("warmth_" + str(s.aura)) and p.aura.has(str(s.aura))
			if (up and not p.effects.has("aura_dmg")) or world.nearest_enemy(p.position, v.call("range") * p.area_mult * p.halo_area() + 1.0) == null:
				return false
			var charges: = mini(int(p.aura[str(s.aura)].get("charges", -1)) + 1, GameData.AURA_STACK_MAX) if up else 0
			var was: Dictionary = p.aura[str(s.aura)] if up else {}
			p.aura[str(s.aura)] = {"kind": str(s.aura), "dmg": v.call("damage") * p.aura_mult(id, level, charges), 
				"range": v.call("range") * p.area_mult * p.halo_area(), 
				"every": float(s.every), "knock": float(s.get("knock", 0.0)), "area": v.call("area") * p.halo_area(), 
				"element": element_of(p, s), "color": s.color, "tag": id, "t": float(was.get("t", 0.1)), 
				"leech": v.call("leech"), "chance": v.call("status_chance"), "charges": charges}
			if was.has("glow"):
				p.aura[str(s.aura)]["glow"] = was.glow
			p.add_power("warmth_" + str(s.aura), v.call("duration"))
			world.number(p.position + Vector3(0, 2.4, 0), TranslationServer.translate(str(s.name)), s.color, true)
			Vfx.burst(world.fx_root, p.position, float(p.aura[str(s.aura)].range), s.color)
			p.play_attack(p.facing, true)
			world.play_skill_sound(s)
			return true
		"union":
			if p.powers.has("union") or world.nearest_enemy(p.position, 8.0) == null:
				return false



			p.add_power("union", v.call("duration") * (GameData.U_COSMOS_DURATION if p.effects.has("u_cosmos") else 1.0 + float(p.effects.get("union_time", 0.0))))
			p.union_ext_left = float(p.powers.get("union", 0.0)) * GameData.U_COSMOS_EXT_CAP if p.effects.has("u_cosmos") else 0.0
			world.number(p.position + Vector3(0, 2.6, 0), TranslationServer.translate("¡Unión del Sol, la Luna y las Estrellas!"), s.color, true)
			world.shake(0.5)
			Vfx.column(world.fx_root, p.position, Color(1.0, 0.9, 0.5))
			Vfx.burst(world.fx_root, p.position, 4.0, s.color)
			Vfx.ring(world.fx_root, p.position, 5.0, Color(1.0, 0.95, 0.7), 0.6)
			world.spawn_fx("efst_gold_shower", p.position, 1.2, 0.9, p)
			world.play_skill_sound(s)
			world.play_sound("sg_electric", 0.0, -6.0)
			return true
		"soul_link":
			return _soul_link(world, p, s, v)
		"backstab":


			if not p.dash.is_empty() or p.blinking > 0.0:
				return false
			var stabs: = maxi(1, int(v.call("count")))


			if id.begins_with("back_stab"):
				stabs = maxi(1, stabs - p.extra_count + mini(p.extra_count, GameData.BS_EXTRA_STABS))
			var bs: = s


			if p.effects.has("lg_backstab") and id.begins_with("back_stab"):
				stabs = maxi(stabs, GameData.LG_BACKSTAB_EVOLVED if id.ends_with("_x") else GameData.LG_BACKSTAB_HITS + level)
				bs = s.duplicate()
				bs["lone_repeat"] = true



			if id == "back_stab_x":
				var luk: = float(p.eff_stat("luk"))
				var chance: = luk / (luk + GameData.BS_LUK_K)
				while randf() < chance:
					stabs += 1
					chance *= GameData.BS_LUK_FADE
			return world.blink_chain(p, bs, v.call("damage"), v.call("area") * sqrt(p.area_mult), stabs, v.call("range"))
		"aoe_self":
			return _aoe_self(world, p, s, v)
		"projectile":
			return _projectile(world, p, s, v)
		"radial":
			return _radial(world, p, s, v)
		"mirror":

			var want: = int(v.call("count")) + int(p.effects.get("mirror_extra", 0.0))

			if id == "mirror_image_x" and p.has_rule("kagerou") and not GameData.has_meta("kagerou_mirror_off"):
				want += GameData.KAGEROU_MIRROR_EXTRA
			if p.mirror_count() >= want:
				return false
			p.make_mirrors(world, want)
			world.play_skill_sound(s)
			return true
		"issen":
			return _issen(world, p, s, v)
		"aoe_target":
			return _aoe_target(world, p, s, v)
		"petal_rain":
			return _petal_rain(world, p, s, v)
		"huuma_storm":
			return _huuma_storm(world, p, s, v)
		"line":
			return _line(world, p, s, v)
		"bolt":
			return _bolt(world, p, s, v)
		"soul_strike":
			return _soul_strike(world, p, s, v)
		"falcon":
			return _falcon(world, p, s, v)
		"finger":
			return _finger(world, p, s, v)
		"asura":



			var reach: float = v.call("range") * sqrt(p.area_mult)
			if world.enemies_in_radius(p.position, reach).is_empty():
				return false
			world.asura_strike(p, reach, v.call("damage"), s)
			return true
		"steal":
			return _steal(world, p, s, v)
		"ice_trail":
			return _ice_trail(world, p, s, v)
		"ground":
			return _ground(world, p, s, v)
		"acid_terror":
			return _acid_terror(world, p, s, v)
		"signum":
			return _signum(world, p, s, v)
		"charge":
			return _charge(world, p, s, v)
		"boomerang":
			var going: = Vector3(p._last_stick.x, 0.0, p._last_stick.y)
			var aim: = going.normalized() if going.length() > 0.3 else Vector3.ZERO

			if p.effects.has("lg_gungnir"):
				var best: Enemy = null
				for e in world.enemies_in_radius(p.position, v.call("range") * GameData.GUNGNIR_SEEK):
					if not e.dead and e.prop == "" and (best == null or e.max_hp > best.max_hp):
						best = e
				if best != null:
					aim = ((best.position - p.position) * Vector3(1, 0, 1)).normalized()

					p.set_meta("gungnir_reach", maxf(2.5, ((best.position - p.position) * Vector3(1, 0, 1)).length()))
			if aim == Vector3.ZERO:
				var near: = world.nearest_enemy(p.position, v.call("range"))
				if near == null:
					return false
				aim = ((near.position - p.position) * Vector3(1, 0, 1)).normalized()
			var n: = maxi(1, int(v.call("count")))




			var spread: = GameData.SPEAR_FAN
			var focus: = strongest(world, p.position, v.call("range"))
			if focus != null and not focus.is_boss and not focus.def.get("elite", false) and not focus.has_meta("raid_guard")\
			and world.enemies_in_radius(p.position, v.call("range")).filter( func(e): return not e.dead and e.prop == "").size() > n:
				focus = null
			if focus != null and n > 1:
				spread = GameData.SPEAR_FOCUS
				var to: = (focus.position - p.position) * Vector3(1, 0, 1)
				if not p.effects.has("lg_gungnir") and to.length() > 0.05:
					aim = to.normalized()
			for i in n:
				var a: = (i - (n - 1) * 0.5) * spread
				world.spear_boomerang(p, aim.rotated(Vector3.UP, a), minf(v.call("range"), float(p.get_meta("gungnir_reach", 999.0))), v.call("width") * sqrt(p.area_mult), v.call("damage"), s, i == n / 2)
			if p.has_meta("gungnir_reach"):
				p.remove_meta("gungnir_reach")
			p.play_attack(aim)
			world.play_skill_sound(s)
			return true
		"sightrasher":
			var reach: float = v.call("range") * p.area_mult
			if world.enemies_in_radius(p.position, reach).is_empty():
				return false
			world.sightrasher(p, reach, v.call("damage"), s, int(s.get("waves", 1.0)))
			world.play_skill_sound(s)
			return true
		"gravity":

			var near: = world.nearest_enemies(p.position, v.call("range"), 14)
			if near.is_empty():
				return false
			var best: Enemy = near[0]
			var most: = -1
			for e in near:
				var c: = world.enemies_in_radius(e.position, 2.5).size()
				if c > most:
					most = c
					best = e
			world.gravitation(p, best.position, v.call("area") * sqrt(p.area_mult), v.call("damage"), v.call("duration"), s)
			world.play_skill_sound(s)
			return true
		"kunai_boom":
			var stuck: = world.enemies_in_radius(p.position, v.call("range")).filter( func(e): return not e.dead and e.kunai_stuck > 0 and e.kunai_until > world.time)
			var total: = 0
			for e in stuck:
				total += e.kunai_stuck
			if total < int(s.get("min_kunai", 3.0)):
				return false
			world.kunai_explosion(p, stuck, v.call("damage") * (1.0 + float(p.effects.get("kunai_dmg", 0.0))), float(s.get("splash", 0.0)) * sqrt(p.area_mult), s)
			world.play_skill_sound(s)
			return true
		"kaihou":
			if p.charms.size() < GameData.CHARM_MAX or world.enemies_in_radius(p.position, v.call("range") * 1.5).is_empty():
				return false
			world.kaihou(p, v.call("damage"), v.call("range") * p.area_mult, s)
			return true
		"axe_tornado":


			var heat: = p.forge_temp()
			var reach: float = v.call("range") * p.area_mult * (1.0 + float(s.get("forge_area", 0.0)) * p.forge_refine()) * (1.0 + GameData.AT_HEAT_AREA * heat)
			if world.enemies_in_radius(p.position, reach).is_empty():
				return false
			world.axe_tornado(p, reach, v.call("damage"), int(v.call("hits")), s, heat)
			world.play_skill_sound(s)
			return true
		"cart_cannon":

			var foes: = world.enemies_in_radius(p.position, v.call("range")).filter( func(e): return not e.dead and e.prop == "")
			if foes.is_empty():
				return false
			foes.sort_custom( func(a, b): return rank(world, a) > rank(world, b))
			var blast: float = v.call("area") * sqrt(p.area_mult) * (1.0 + float(s.get("forge_area", 0.0)) * p.forge_refine())
			for i in mini(foes.size(), maxi(1, int(v.call("count")))):
				world.cart_cannon(p, foes[i], v.call("damage"), blast, s, i * 0.14)
			world.play_skill_sound(s)
			return true
		"drill":
			var foes: = world.enemies_in_radius(p.position, v.call("range")).filter( func(e): return not e.dead and e.prop == "")
			if foes.is_empty():
				return false
			foes.sort_custom( func(a, b): return rank(world, a) > rank(world, b))
			world.spiral_drill(p, foes[0], v.call("damage") * p.spiral_power(), int(v.call("hits")), s)

			if p.effects.has("lg_gungnir"):
				world.gungnir_strike(p, foes[0].position, v.call("damage"), s, true, "gungnir", world.damage_tag)
			world.play_skill_sound(s)
			return true
		"jupitel":

			var foes: = world.enemies_in_radius(p.position, v.call("range")).filter( func(e): return not e.dead and e.prop == "")
			if foes.is_empty():
				return false
			foes.sort_custom( func(a, b): return a.position.distance_squared_to(p.position) < b.position.distance_squared_to(p.position))
			var n: = mini(foes.size(), maxi(1, int(v.call("count"))))
			for i in n:
				world.jupitel(p, foes[i], v.call("damage"), int(v.call("hits")), s, 0.06 * i)
			p.play_attack((foes[0].position - p.position) * Vector3(1, 0, 1), true)
			world.play_skill_sound(s)
			return true
		"lex":


			var near: = world.enemies_in_radius(p.position, v.call("range")).filter( func(e): return not e.dead and e.prop == "" and e.lex_until <= world.time)
			if near.is_empty():
				return false

			var want: = maxi(1, int(v.call("count"))) * maxi(1, p.lex_batch)




			var top: = near
			if near.size() > want:
				var ranks: = PackedFloat64Array()
				ranks.resize(near.size())
				for i in near.size():
					ranks[i] = rank(world, near[i])
				top = []
				for _k in want:
					var best: = -1
					for i in near.size():
						if ranks[i] > - INF and (best < 0 or ranks[i] > ranks[best]):
							best = i
					top.append(near[best])
					ranks[best] = - INF
			world.lex_aeterna(p, top, 1.0 + (v.call("mult") - 1.0) * p.debuff_mult(id), v.call("duration"))
			world.play_skill_sound(s)
			return true
		"fury":

			if p.powers.has("critical_explosion") or world.nearest_enemy(p.position, 8.0) == null:
				return false
			p.fury_crit = v.call("crit") * p.buff_boost_dmg()
			p.fury_crit_dmg = v.call("crit_dmg") * p.buff_boost_dmg()
			p.fury_chain = v.call("ki_chain")
			p.add_power("critical_explosion", v.call("duration"))
			p.recompute()
			world.critical_explosion(p, s)
			return true
		"steel_body":

			if p.powers.has("steel_body") or world.nearest_enemy(p.position, 6.0) == null:
				return false




			p.steel_guard = v.call("guard") * p.buff_mult_for("guard", id)
			p.steel_proc = v.call("proc_power") * p.buff_boost()


			if GameData.buff_v2():
				p.steel_proc *= (1.0 + GameData.buff_lv_dmg() * p.level) * GameData.STEEL_PROC_V2
			p.add_power("steel_body", v.call("duration"))
			world.spawn_fx("maximizepower", p.position, 1.0, 1.0, p)
			Vfx.column(world.fx_root, p.position, s.color)
			world.number(p.position + Vector3(0, 2.4, 0), "Steel Body", Color(0.75, 0.82, 0.95), true)
			world.play_skill_sound(s)
			return true
		"soul_breaker":
			return World.JobEngines.THIEF.soul_breaker(world, p, s, v)
		"full_strip":
			return World.JobEngines.THIEF.full_strip(world, p, s, v)
		"shield_chain":

			return World.JobEngines.PALADIN.shield_chain(world, p, s, v)
		"taunt":
			var reach: float = v.call("range") * p.area_mult
			var near: = world.enemies_in_radius(p.position, reach)
			if near.is_empty():
				return false
			var time: float = v.call("duration")




			p.provoke = {"range": reach, "time": time, "vuln": v.call("vuln") * p.buff_mult_for("frail", id) * p.debuff_mult(id), "pulse": float(s.get("pulse", 0.0)), "t": float(s.get("pulse", 0.0))}
			for e in near:
				Skills.taunt(world, p, e)
			p.add_power("provoke_x" if s.get("evolved", false) else "provoke", time)
			world.number(p.position + Vector3(0, 2.4, 0), TranslationServer.translate(str(s.name)), s.color, true)
			Vfx.ring(world.fx_root, p.position, reach, Color(s.color, 0.8), 0.45)
			Vfx.burst(world.fx_root, p.position, minf(reach, 5.0), s.color)
			p.play_attack(p.facing, false)
			world.play_skill_sound(s)
			return true
		"gospel":
			var up: = p.powers.has("gospel") and not p.gospel.is_empty()
			if (up and not p.effects.has("aura_dmg")) or world.nearest_enemy(p.position, v.call("range") * p.halo_area()) == null:
				return false

			var charges: = mini(int(p.gospel.get("charges", -1)) + 1, GameData.AURA_STACK_MAX) if up else 0
			var was: Dictionary = p.gospel if up else {}
			p.gospel = {"dmg": v.call("damage") * p.aura_mult(id, level, charges), "range": v.call("range") * p.area_mult * p.halo_area(), 
				"every": float(s.every), "t": float(was.get("t", 0.3)), "charges": charges}
			if was.has("glow"):
				p.gospel["glow"] = was.glow
			p.add_power("gospel", v.call("duration"))
			world.number(p.position + Vector3(0, 2.4, 0), "Gospel", s.color, true)
			world.spawn_fx("magnus", p.position, 1.2, 0.7)
			world.play_skill_sound(s)
			return true
		"sacrifice":
			if p.powers.has("martyr") or world.nearest_enemy(p.position, 4.0) == null or p.hp < p.max_hp * 0.25:
				return false
			p.hp -= p.hp * float(s.hp_cost)
			p.martyr_pct = (v.call("hp_dmg") + p.armor * float(s.get("tank_def_pct", 0.0))) * p.buff_boost_dmg()
			p.add_power("martyr", v.call("duration"))
			world.spawn_fx("red_cross", p.position, 0.8, 0.9, p)
			world.number(p.position + Vector3(0, 2.4, 0), "Martyr's Reckoning", s.color, true)
			world.play_skill_sound(s)
			return true
		"orbit":


			var f: = _huuma_form(p, s)
			var os: = s
			if not f.is_empty():

				os = s.duplicate()
				os["sprite"] = "item_huuma"
				os["sprite_px"] = float(f.px)
				os["orbit_speed"] = float(s.orbit_speed) * float(f.speed)


				os["element"] = p.huuma_element()
			world.orbit_skill(p, os, v.call("range") * p.area_mult * float(f.get("range", 1.0)), v.call("damage") * float(f.get("dmg", 1.0)), 
				maxi(1, ceili(int(v.call("count")) * float(f.get("count", 1.0)))), 
				s.cooldown + 0.4, minf(pow(p.area_mult, GameData.ORBIT_SIZE_POW), GameData.ORBIT_SIZE_MAX))
			world.play_skill_sound(s)
			return true
		"passive":

			if s.get("falcon_passive", false):
				return _falcon(world, p, s, v)

			return false
		"falcon_assault":

			var near: = world.enemies_in_radius(p.position, v.call("range")).filter( func(e): return not e.dead and e.prop == "")
			if near.is_empty():
				return false
			near.sort_custom( func(a, b): return rank(world, a) > rank(world, b))
			world.falcon_strike(p, SNIPER.dives(near, maxi(1, int(v.call("count")))), v.call("damage"), v.call("area") * sqrt(p.area_mult), s)
			return true
		"buff":


			if s.get("forge_vent", false) and p.forge_on() and not World.Forge.vent(world, p):
				return false


			if s.has("fx"):
				world.spawn_fx(s.fx, p.position, 1.0, 1.0, p)
			elif s.has("tex_fx"):
				world.rising_tex(p, str(s.tex_fx), int(s.get("tex_count", 1)))
			elif s.has("spr_fx"):
				world.sprite_fx(str(s.spr_fx), p.position, 0, float(s.get("spr_size", 1.0)), p)
			elif not s.has("cloak"):
				Vfx.column(world.fx_root, p.position, s.color)
			if s.has("cloak"):

				var hide: float = v.call("cloak")
				p.cloak_until = world.clock + hide
				world.cloak(p, hide)
			elif s.has("ring_fx"):
				Vfx.ring(world.fx_root, p.position, 1.8, s.color, 0.5)

			if not s.get("song", false):
				_party_buff(world, p, id, level, s)
			world.play_skill_sound(s)
			return true
		"heat":


			return false
		"shield":



			var amount: = shield_amount(p, id, v.call("amount"))
			if id.begins_with("kaite"):
				Vfx.magic_circle(world.fx_root, p.position, 2.4, Color(s.color, 0.8), 0.9, "mvp_hexa", -1.5)
				Vfx.ring(world.fx_root, p.position, 3.0, s.color, 0.4)

			var to: = _neediest(world, p, id in GameData.PARTY_SHIELD_SKILLS and not str(world.damage_tag).begins_with("proc:"), func(h): return h.shield / maxf(1.0, amount))


			amount *= to.vit_shield_mult()



			if to.shield > minf(amount, to.max_hp * GameData.SHIELD_CAP_HP) * 0.5:
				return false
			to.shield = maxf(to.shield, amount)
			to.shield_peak = maxf(to.shield, amount)
			to.shield_src = id
			if id.begins_with("kaite"):
				World.SoulLinker.kaite_cast(to, p)
			world.doram.sea_wave(world, p, to.position, amount)
			if s.has("fx"):
				world.spawn_fx(s.fx, to.position, float(s.get("fx_size", 1.0)), 1.0, to)
			elif s.has("tex_fx"):
				world.rising_tex(to, str(s.tex_fx), int(s.get("tex_count", 1)))
			elif s.has("spr_fx"):

				world.sprite_fx(str(s.spr_fx), to.position, 0, 1.0, to)
			if s.has("ring_fx"):
				Vfx.ring(world.fx_root, to.position, 1.8, s.color, 0.5)
			world.play_skill_sound(s)
			return true
		"heal":


			var to: = _neediest(world, p, id in GameData.PARTY_HEAL_SKILLS and not str(world.damage_tag).begins_with("proc:"), func(h): return h.hp / maxf(1.0, h.max_hp))


			var smite: bool = p.effects.has("lg_heal") and id == "heal"\
			and world.nearest_enemy(p.position, GameData.LG_HEAL_RADIUS * p.area_mult) != null


			var bandage: = 0.0
			if s.has("shield_hp"):
				bandage = p.max_hp * minf(v.call("shield_hp") * p.support_mult, GameData.FIRST_AID_SHIELD_MAX) * p.vit_shield_mult()


			var wrap: = bandage > 0.0 and p.shield < bandage * 0.5 and p.shield_x().is_empty()





			var bless: bool = to == p and p.effects.has("u_bishop") and world.clock >= float(p.uniq.get("bishop_cd", 0.0))\
			and world.nearest_enemy(p.position, GameData.U_BISHOP_RADIUS * p.area_mult) != null
			if to.hp >= to.max_hp - 1.0 and not smite and not wrap and not bless:
				return false
			if wrap:
				p.shield = maxf(p.shield, bandage)
				p.shield_peak = maxf(p.shield, bandage)
				p.shield_src = id
			if smite:

				var by_card: = str(world.damage_tag).begins_with("proc:")
				var held: = p.proc_bake if by_card else 1.0









				var amount_hit: float = v.call("amount")



				var on_hit: = str(world.damage_tag).contains("@hit")
				if by_card and p.own_proc_mult(on_hit, "heal") <= p.proc_kind_mult(on_hit, "heal"):
					amount_hit /= GameData.proc_level_mult(p.level)


				_holy_burst(world, p, amount_hit * (1.0 + float(p.effects.get("heal_power", 0.0)) * (1.0 if GameData.has_meta("heal_dmg_dex") else GameData.HEAL_POWER_DMG_SHARE)) * p.support_dmg_mult() * GameData.LG_HEAL_DMG * held)



			var healed: = heal_amount(p, id, v.call("amount"), to)
			to.heal(healed, world, true, id, p)

			world.doram.sea_wave(world, p, to.position, healed)

			if id in GameData.PARTY_HEAL_SKILLS:
				world.label_over(p, TranslationServer.translate("%s !!") % TranslationServer.translate(str(s.name)), Color(1.0, 0.97, 0.85))
			if s.has("fx"):
				world.spawn_fx(s.fx, to.position, 1.0, 1.0, to)
			else:

				Vfx.heal_light(world.fx_root, to.position, s.color)
			world.play_skill_sound(s)
			return true
		"doram":
			return world.doram.cast(world, p, s, v)
		"summon":
			if world.nearest_enemy(p.position, v.call("range") + 3.0) == null:
				return false


			world.summons.plant(world, p, s, level, int(v.call("count")), v.call("damage") * (1.0 + float(p.effects.get("homun_power", 0.0))), v.call("range"), v.call("duration"))
			world.play_skill_sound(s)
			return true
	return false


static func _melee_arc(world: World, p: Player, s: Dictionary, v: Callable) -> bool:



	var reach: float = v.call("range") * p.area_mult + 0.8
	var target: = world.nearest_enemy(p.position, reach + 0.3)
	if target == null:


		if s.has("wave_range"):
			return _melee_wave(world, p, s, v)
		return false
	var dir: = (target.position - p.position) * Vector3(1, 0, 1)
	dir = dir.normalized() if dir.length_squared() > 0.0 else p.facing
	var half_arc: = deg_to_rad(s.arc) * 0.5
	var hit: = false
	var dmg: float = v.call("damage") * _zeny_mult(world, p, s, v)
	var slashes: = 0
	var bursts: = 0
	var struck: Array[Vector3] = []
	var in_arc: Array[Enemy] = []
	for e in world.enemies_in_radius(p.position, reach):
		var to: = (e.position - p.position) * Vector3(1, 0, 1)
		if to.length() < 0.6 or absf(dir.signed_angle_to(to, Vector3.UP)) <= half_arc:
			in_arc.append(e)

	var bowl: bool = s.get("bowl", false)
	var packed: = _bowl_packed(in_arc) if bowl else {}

	var el: = melee_element(p, s)

	var chance: float = v.call("status_chance")
	var poison_s: float = v.call("poison") if s.has("poison") else 0.0
	for e in in_arc:
		var to: = (e.position - p.position) * Vector3(1, 0, 1)





		if s.has("poison_burst") and e.poison_time > 0.0 and not str(world.damage_tag).begins_with("proc:"):
			world.poison_burst(e, float(s.poison_burst) * p.proc_stack, bursts < 5)
			bursts += 1
		if e.dead:
			continue
		world.damage_enemy(e, dmg, to.normalized() * s.knock, "skill", el)
		if bowl and packed.has(e) and not e.dead:
			world.damage_enemy(e, dmg, Vector3.ZERO, "skill", el)
		world.try_status(e, s, chance)
		if s.has("poison"):
			world.apply_poison(e, dmg * GameData.POISON_DPS, poison_s, int(p.proc_stack))

		if s.has("hit_sprite") and slashes < 3:
			slashes += 1
			world.sprite_fx(str(s.hit_sprite), e.position + Vector3(0, 0.8, 0), 0, 0.9)
		if struck.size() < 4:
			struck.append(e.position)
		hit = true
	if bursts > 0:
		world.play_sound("venom_dust", 0.15, -6.0)
	if bowl and hit:
		_bowl_chain(world, p, s, in_arc, dmg)

	if hit and s.get("coin_rain", false):
		world.coin_rain(target.position if target != null else p.position + dir * 1.5, reach)


	if hit and s.get("bash_fx", false):
		var big: bool = s.get("evolved", false)
		Vfx.arc(world.fx_root, p.position, dir, reach, deg_to_rad(s.arc), Color(1.0, 0.85, 0.45, 0.8))

		if world.time >= float(p.get_meta("bash_flash", -9.0)):
			p.set_meta("bash_flash", world.time + 0.9)
			Vfx.ray_flash(world.fx_root, target.position + Vector3(0, 0.9, 0), world.camera.global_basis, Color(1.0, 0.95, 0.8))
		world.spawn_fx("hit", target.position + Vector3(0, 0.7, 0), 1.6 if big else 1.2, 1.0)
		world.shake(0.16 if big else 0.09)


	if s.get("venom_fx", false) and hit and world.time >= float(p.get_meta("venom_fx", -9.0)):
		var big: bool = s.get("evolved", false)
		p.set_meta("venom_fx", world.time + 0.3)
		Vfx.arc(world.fx_root, p.position, dir, reach, deg_to_rad(s.arc), Color(0.45, 0.72, 0.4, 0.22))
		for at in struck.slice(0, 2):
			world.spawn_fx("invenom", at + Vector3(0, 0.7, 0), 0.55, 0.35)
		if world.time >= float(p.get_meta("venom_cloud", -9.0)):
			p.set_meta("venom_cloud", world.time + (0.9 if big else 1.4))
			world.spawn_fx("venomdust", struck[0], 1.1 if big else 0.8, 0.5)


	p.play_attack(dir)
	if s.has("fx"):


		world.spawn_fx(s.fx, p.position + dir * reach * 0.4 + Vector3(0, float(s.get("fx_y", 0.0)), 0), 
			s.get("fx_size", 1.0) * p.area_mult, s.get("fx_intensity", 1.0))
	world.play_skill_sound(s)
	if hit and s.has("hit_sound"):
		world.play_sound(s.hit_sound, 0.12, -6.0)
	return true




static func _bowl_packed(list: Array[Enemy]) -> Dictionary:
	var out: = {}
	var n: = mini(list.size(), 60)
	for i in n:
		var a: = list[i]
		for j in range(i + 1, n):
			var b: = list[j]
			var gap: float = a.radius + b.radius + GameData.BOWL_CLUMP_GAP
			var d: Vector3 = (a.position - b.position) * Vector3(1, 0, 1)
			if d.length_squared() < gap * gap:
				out[a] = true
				out[b] = true
	return out




static func _bowl_chain(world: World, p: Player, s: Dictionary, sources: Array[Enemy], dmg: float) -> void :
	var length: = GameData.BOWL_CHAIN_LEN * sqrt(p.area_mult)
	var element: String = s.get("element", "neutral")
	var done: = {}
	for e in sources:
		done[e] = true
	var wave: Array = []
	for e in sources.slice(0, GameData.BOWL_CHAIN_SOURCES):
		if not is_instance_valid(e):
			continue
		var d: Vector3 = (e.position - p.position) * Vector3(1, 0, 1)
		if d.length_squared() > 0.01:
			wave.append([e.position, d.normalized()])
	var hits: = 0
	for step in (2 if s.get("evolved", false) else 1):
		var next: Array = []
		for w in wave:
			var from: Vector3 = w[0]
			var way: Vector3 = w[1]
			for o in world.enemies_in_radius(from + way * length * 0.5, length * 0.5 + 1.0):
				if done.has(o) or not is_instance_valid(o) or o.dead:
					continue
				var to: Vector3 = (o.position - from) * Vector3(1, 0, 1)
				var along: = to.dot(way)
				if along < 0.0 or along > length or (to - way * along).length() > o.radius + 0.7:
					continue
				done[o] = true
				world.damage_enemy(o, dmg * GameData.BOWL_CHAIN_SHARE, way * float(s.knock) * 0.5, "skill", element)
				if hits < 6:
					world.spawn_fx("hit", o.position + Vector3(0, 0.7, 0), 0.8, 0.8)
				hits += 1
				next.append([o.position, way])
				if hits >= GameData.BOWL_CHAIN_MAX:
					return
		wave = next




static func _melee_wave(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var far: = world.nearest_enemy(p.position, float(s.wave_range) * sqrt(p.area_mult))
	if far == null:
		return false
	var dir: = ((far.position - p.position) * Vector3(1, 0, 1)).normalized()
	var length: = p.position.distance_to(far.position) + 1.0
	var half_w: = 1.3 * sqrt(p.area_mult)
	var dmg: float = v.call("damage") * _zeny_mult(world, p, s, v)
	for e in world.enemies_in_radius(p.position, length + half_w):
		var to: = (e.position - p.position) * Vector3(1, 0, 1)
		var along: = to.dot(dir)
		if along < -0.5 or along > length or (to - dir * along).length() > half_w:
			continue
		world.damage_enemy(e, dmg, dir * s.knock, "skill", s.get("element", "neutral"))
		world.try_status(e, s, v.call("status_chance"))
	p.play_attack(dir)
	if s.has("fx"):
		var steps: = maxi(2, int(length / 2.5))
		for i in steps:
			var at: = p.position + dir * (length * (i + 1) / float(steps))
			var delay: = 0.05 * i
			if delay <= 0.0:
				world.spawn_fx(s.fx, at, s.get("fx_size", 1.0) * p.area_mult, s.get("fx_intensity", 1.0))
			else:
				world._own_timer(delay, func():
					world.spawn_fx(s.fx, at, s.get("fx_size", 1.0) * p.area_mult, s.get("fx_intensity", 1.0)))
	world.play_skill_sound(s)
	return true





static func _zeny_mult(world: World, p: Player, s: Dictionary, v: Callable) -> float:
	var mult: = 1.0


	var golden: bool = p.effects.has("lg_mammon") and str(s.name).begins_with("Mammonite")
	if golden:
		mult = (1.0 + minf(GameData.GOLDEN_AXE_RUN_MAX, world.zeny_of(p) / GameData.CART_ZENY_STEP)) * GameData.bank_mult(p.bank_zeny())
	elif s.has("zeny_cost"):
		var cost: = roundi(v.call("zeny_cost") * maxf(0.0, 1.0 - float(p.effects.get("zeny_discount", 0.0))))
		if not world.spend_run_zeny(cost):
			mult = GameData.MAMMONITE_BROKE
			world.broke_notice(p, str(s.name))
	if s.get("zeny_power", false):
		mult *= 1.0 + minf(GameData.CART_ZENY_MAX, world.zeny_of(p) / GameData.CART_ZENY_STEP)


	if s.get("bank_power", false):
		mult *= GameData.bank_mult(p.bank_zeny())


	if str(s.name).begins_with("Mammonite"):
		mult *= mammonite_early(p.level)
	return mult




const MAMMONITE_EARLY: = 1.0
const MAMMONITE_EARLY_LEVEL: = 30


static func mammonite_early(level: int) -> float:
	return 1.0 + MAMMONITE_EARLY * clampf(1.0 - float(level - 1) / float(MAMMONITE_EARLY_LEVEL - 1), 0.0, 1.0)







static func _meteor_assault(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var reach: float = v.call("range") * p.area_mult
	if world.enemies_in_radius(p.position, reach).is_empty():
		return false
	var dmg: float = v.call("damage")
	var stun: float = v.call("status_chance")
	var blind: float = v.call("blind_chance")
	var tag: = world.damage_tag
	var by: = world.damage_by
	var col: Color = s.color
	p.play_attack(p.facing)


	col = _meteor_tone(col)
	Vfx.magic_circle(world.fx_root, p.position, reach * 0.5, Color(0.6, 0.85, 0.9, 0.35), GameData.METEOR_WINDUP + 0.3, "mvp_hexa", 2.4)
	Vfx.converge(world.fx_root, p.position + Vector3(0, 0.05, 0), reach, Color(col, 0.3), GameData.METEOR_WINDUP)
	world.spawn_fx("maximizepower", p.position, 0.7, 0.8, p)
	world._own_timer(GameData.METEOR_WINDUP, func():
		if not world.running or not world.hero_valid(p):
			return
		world.damage_tag = tag
		world.damage_by = by
		var at: = p.position
		var hits: = world.enemies_in_radius(at, reach)



		var bleeding: Array = []
		for e in hits:
			if not e.dead and e.blood_stacks > 0:
				bleeding.append(e)
		var burst: = bleeding.size()
		if burst > 0:
			world.dots.burst_many(world, bleeding)
		for e in hits:
			if e.dead:
				continue
			var away: = ((e.position - at) * Vector3(1, 0, 1))
			away = away.normalized() if away.length_squared() > 0.0001 else p.facing
			world.damage_enemy(e, dmg, away * float(s.knock), "skill", p.basic_element())
			if not e.dead:
				world.try_status(e, s, stun)
				if randf() < blind + float(p.effects.get("status_chance", 0.0)):
					world.blind_enemy(e, float(s.blind_time) * p.duration_mult)
		world.damage_tag = tag
		world.damage_by = by
		_meteor_look(world, at, reach, col, hits.slice(0, 6))
		world.play_skill_sound(s)
		if burst > 0:
			world.play_sound("bleed_burst", 0.1, -4.0)
		world.shake(0.25)


		if s.has("aftershock"):
			world._own_timer(float(s.aftershock), func():
				if not world.running or not world.hero_valid(p):
					return
				world.damage_tag = tag
				world.damage_by = by
				var at2: = p.position
				var reach2: = reach * float(s.get("aftershock_range", 1.5))
				var struck2: = world.enemies_in_radius(at2, reach2)
				var bled: Array = []
				for e in struck2:
					if e.dead:
						continue
					var away: = ((e.position - at2) * Vector3(1, 0, 1))
					away = away.normalized() if away.length_squared() > 0.0001 else p.facing
					world.damage_enemy(e, dmg * float(s.get("aftershock_dmg", 0.7)), away * float(s.knock), "skill", p.basic_element())
					if not e.dead and e.blood_stacks > 0:
						bled.append(e)

				var bursts: = bled.size()
				if bursts > 0:
					world.dots.burst_many(world, bled)
				world.damage_tag = tag
				world.damage_by = by
				_aftershock_look(world, at2, reach2, col)
				world.play_sound("magnum", 0.0, -2.0, 0.8)
				if bursts > 0:
					world.play_sound("bleed_burst", 0.1, -2.0)
				world.shake(0.35)))
	return true




static func _aftershock_look(world: World, at: Vector3, reach: float, col: Color) -> void :


	var ground: = at + Vector3(0, 0.06, 0)
	_shockwave(world, ground, reach, Color(col.darkened(0.15), 0.3), 0.45)
	Vfx.ring(world.fx_root, ground, reach, Color(col.lightened(0.2), 0.4), 0.4)
	_meteor_cracks(world, ground, reach * 0.9, Color(0.25, 0.08, 0.25, 0.22))
	if not Vfx._skip(1):
		var pillar: = Vfx.beam(world.fx_root, at, Color(col.darkened(0.1), 0.6), 2.6)
		var tw: = pillar.create_tween()
		tw.tween_property(pillar, "scale", Vector3(1.6, 1.0, 1.6), 0.3).set_ease(Tween.EASE_OUT)
		tw.tween_callback(pillar.queue_free)







static func _meteor_look(world: World, at: Vector3, reach: float, col: Color, struck: Array) -> void :
	var ground: = at + Vector3(0, 0.06, 0)
	_shockwave(world, ground, reach * 1.1, Color(col, 0.32), 0.36)
	Vfx.ring(world.fx_root, ground, reach, Color(col.lightened(0.25), 0.45), 0.35)
	Vfx.burst(world.fx_root, ground, reach * 0.3, Color(col, 0.35))
	_meteor_cracks(world, ground, reach * 0.8, Color(col.darkened(0.5), 0.22))
	Vfx.air_impact(world.fx_root, at + Vector3(0, 0.9, 0), Vector3.FORWARD, reach * 0.5)
	if not Vfx._skip(1):
		var pillar: = Vfx.beam(world.fx_root, at, Color(col.lightened(0.1), 0.65), 2.2)
		var tw: = pillar.create_tween()
		tw.tween_property(pillar, "scale", Vector3(1.6, 1.0, 1.6), 0.3).set_ease(Tween.EASE_OUT)
		tw.tween_callback(pillar.queue_free)
	for e in struck:
		if is_instance_valid(e):
			world.spawn_fx("hit", e.position + Vector3(0, 0.6, 0), 0.8, 0.9)




static func _meteor_tone(col: Color) -> Color:
	return col.lerp(Color(0.52, 0.3, 0.62), 0.45)






const METEOR_CRACK_MAX: = 4.0
const METEOR_CRACK_GAP_MS: = 1500
static var _crack_at: = -100000
static func _meteor_cracks(world: World, ground: Vector3, radius: float, col: Color) -> void :
	if Vfx._skip(1):
		return
	var now: = Time.get_ticks_msec()
	if now - _crack_at < METEOR_CRACK_GAP_MS:
		return
	_crack_at = now
	Vfx.quake(world.fx_root, ground, minf(radius, METEOR_CRACK_MAX), col)


static var _wave_tex: Texture2D




static func _shockwave(world: World, at: Vector3, radius: float, col: Color, life: float) -> void :
	if _wave_tex == null:
		var n: = 128
		var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
		for y in n:
			for x in n:
				var d: = Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)

				var a: = 0.0
				if d < 1.0 and d > 0.5:
					a = pow(sin((d - 0.5) / 0.5 * PI), 1.2) * (0.6 + 0.4 * (d - 0.5) / 0.5)
				img.set_pixel(x, y, Color(1, 1, 1, a))
		_wave_tex = ImageTexture.create_from_image(img)
	var s: = Sprite3D.new()
	s.texture = _wave_tex
	s.shaded = false
	s.no_depth_test = true
	s.render_priority = 6
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	s.rotation_degrees.x = -90.0
	s.pixel_size = radius * 2.0 / 128.0
	s.modulate = Color(col, col.a * Vfx.dim)
	world.fx_root.add_child(s)
	s.global_position = at
	s.scale = Vector3.ONE * 0.25
	var tw: = s.create_tween()
	tw.tween_property(s, "scale", Vector3.ONE, life).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(s, "modulate:a", 0.0, life).set_ease(Tween.EASE_IN)
	tw.tween_callback(s.queue_free)


static func _aoe_self(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	if s.get("ignition", false):
		return _ignition(world, p, s, v)
	var reach: float = v.call("range") * p.area_mult
	var hits: = world.enemies_in_radius(p.position, reach)
	if hits.is_empty():
		return false
	var dmg: float = v.call("damage")

	if s.has("speed_dmg"):
		dmg *= 1.0 + float(s.speed_dmg) * maxf(0.0, p.move_speed - 4.0)

	var el: = melee_element(p, s)

	var beat: bool = p.song_pulse
	var knock: float = GameData.PULSE_KNOCK if beat else float(s.knock)

	var native: bool = not (s.get("marks", false) and not p.songs.is_empty()) and not s.has("blind_chance")\
	and world.aoe_native(p.position, reach, dmg, el, knock, s, v.call("status_chance"))
	for e: Enemy in ([] if native else hits):
		var to: = (e.position - p.position) * Vector3(1, 0, 1)
		world.damage_enemy(e, dmg, to.normalized() * knock, "skill", el)



		if s.get("marks", false) and not p.songs.is_empty():
			World.Encore.song_marks(world, p, e, dmg)
		world.try_status(e, s, v.call("status_chance"))

		if s.has("blind_chance") and randf() < v.call("blind_chance"):
			world.blind_enemy(e, float(s.blind_time) * p.duration_mult, s.get("blind_boss", false))

	if s.has("stagger_fill"):
		World.Forge.slam(world, p, hits, v.call("stagger_fill"))
	if s.has("heal_amount"):
		p.heal(v.call("heal_amount"), world, false, world.skill_id_of(s))

	if s.get("grenades", false) and p.effects.has("lg_grenades"):
		world.destroyer_grenades(p, hits, dmg)


	if beat:
		Vfx.ring(world.fx_root, p.position + Vector3(0, 0.08, 0), reach, Color(s.color, 0.35), 0.3)
		if s.has("tex_fx") and p.beat_n % 2 == 0:
			for e in hits.slice(0, 2):
				world.rising_tex(e, str(s.tex_fx), 1)
		return true
	p.play_attack(p.facing, s.get("magic", false))
	if s.has("spr_fx"):
		world.sprite_fx(str(s.spr_fx), p.position + Vector3(0, 0.5, 0), 0, float(s.get("spr_size", 0.9)))
		for e in hits.slice(0, 5):
			world.sprite_fx(str(s.get("hit_sprite", s.spr_fx)), e.position + Vector3(0, 0.6, 0), 0, 0.5)
	elif s.has("fx"):
		var e: = world.spawn_fx(s.fx, p.position, s.get("fx_size", reach / 6.0), s.get("fx_intensity", 1.0))

		if e != null:
			e._time = float(s.get("fx_lead", 0.0))
	else:
		Vfx.burst(world.fx_root, p.position, reach, s.color)
	if s.has("tex_fx"):

		for e in hits.slice(0, 4):
			world.rising_tex(e, str(s.tex_fx), 1)
	world.shake(0.15)
	world.play_skill_sound(s)
	return true








static func _ignition(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var reach: float = v.call("range") * p.area_mult
	var hits: = world.enemies_in_radius(p.position, reach)
	if hits.is_empty():
		return false
	var burst: Array = []
	var dmg: float = v.call("damage")
	if s.has("detonate"):



		var grow: = 1.0 if GameData.has_meta("ign_lv_old") else maxf(1.0, dmg / maxf(1e-09, float(s.damage)))
		burst = world.dots.detonate(world, p, p.position, reach, float(s.detonate), int(s.get("spread", 0)), 
			world.skill_id_of(s), float(s.get("burn_long", 1.0)), grow)
	for e in hits:
		if e.dead:
			continue
		var to: = (e.position - p.position) * Vector3(1, 0, 1)

		var lit: bool = e.burn_time > 0.0
		var was: float = e.burn_pool if lit else 0.0
		world.damage_enemy(e, dmg, to.normalized() * s.knock, "skill", "fire")
		if e.burn_time > 0.0:
			e.burn_own = (e.burn_own if lit else 0.0) + maxf(0.0, e.burn_pool - was)
	p.play_attack(p.facing, false)
	var size: = reach / 3.2
	world.spawn_fx("new_ignitionbreak/new_ignitionbreak_cast/new_ignitionbreak_cast", p.position, 0.7, 1.0, p)
	world.spawn_fx("new_ignitionbreak/new_ignitionbreak_bottom/new_ignitionbreak_bottom", p.position, size, 0.9)
	world.spawn_fx("new_ignitionbreak/new_ignitionbreak/new_ignitionbreak", p.position, size, 1.0)
	Vfx.ring(world.fx_root, p.position, reach, s.color, 0.35)
	for e in burst.slice(0, 8):
		world.spawn_fx("tetravortex/tetra_01_fire_sub_explosion/tetra_01_fire_sub_expn", e.position + Vector3(0, 0.3, 0), 0.9, 1.0)
	if not burst.is_empty():
		world.hero_sound("burn_jump", 0.1, -6.0)
	world.shake(0.25 if not burst.is_empty() else 0.16)
	world.play_skill_sound(s)
	return true


static func _projectile(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var count: = int(v.call("count"))



	if str(s.get("cast_fx", "")) == "flash" and p.bow_class() and p.holding_bow() and not world.damage_tag.begins_with("proc:") and not GameData.has_meta("stalker_v0"):
		count += p.double_hits()


	var songs: = p.vulcan_songs() if s.has("crescendo") else 0
	count += songs
	var targets: = world.nearest_enemies(p.position, v.call("range"), 1 if s.get("same_target", false) else count)
	if targets.is_empty():
		return false

	var hunt: bool = s.get("hunt", false)
	if hunt:
		var prey: Enemy = world.doram.toughest(world, p.position, v.call("range"))
		if prey != null:
			targets = [prey]

	if str(s.get("cast_fx", "")) == "flash":
		world.archer_flash(p)
	if s.get("hitscan", false):
		var pierce: = int(v.call("pierce"))
		var sk: = s


		var fold: = 1
		if p.effects.has("lg_ds") and str(s.get("cast_fx", "")) == "flash":
			pierce += GameData.LG_DS_BOUNCES
			sk = s.duplicate()
			sk["bounce_grow"] = GameData.LG_DS_GROW
			sk["self_bounce"] = true









			if world.damage_tag.begins_with("proc:"):
				fold = count
				count = 1
				sk.erase("bounce_grow")

		if s.get("pierce_line", false):
			for i in count:
				var t: Enemy = targets[i % targets.size()]
				world.pierce_shot(p, t, v.call("damage") * arrow_mult(p, s), element_of(p, s), sk, float(v.call("range")) + 2.0, 
					float(s.get("line_width", 1.3)), i * 0.12)
			p.play_attack(targets[0].position - p.position, s.get("magic", false))
			world.play_skill_sound(s)
			return true




		var each: float = v.call("damage") * arrow_mult(p, s) * fold
		var el: = element_of(p, s)
		var chance: float = v.call("status_chance")
		var gap: = 0.07 if s.get("same_target", false) else 0.0
		for i in count:
			var t: Enemy = targets[i % targets.size()]
			world.hitscan(p, t, each, pierce, el, sk, chance, i * gap)
		p.play_attack(targets[0].position - p.position, s.get("magic", false))
		world.play_skill_sound(s)
		return true

	var zeny: = _zeny_mult(world, p, s, v)
	for i in count:
		var t: Enemy = targets[i % targets.size()]
		var dir: = ((t.position - p.position) * Vector3(1, 0, 1)).normalized()
		if count > targets.size() and not hunt:
			var spread: = (i - (count - 1) / 2.0) * 0.12
			dir = dir.rotated(Vector3.UP, spread)
		var one: = _shot(p, s, v, dir, zeny, i * float(s.get("shot_gap", 0.08)) if s.get("same_target", false) else 0.0)


		if s.has("crescendo"):
			one.damage = float(one.damage) * (1.0 + float(s.crescendo) * i) * (1.0 + GameData.AV_SONG_DMG * songs)
			if i == count - 1:
				one.damage = float(one.damage) * float(s.get("finale", 1.0))
				one.splash = float(s.get("finale_area", 0.0)) * sqrt(p.area_mult)
				one["finale"] = true
		world.spawn_projectile(_huumafy(p, s, one))




	if p.effects.has("lg_mirror") and s.get("thrown", false):
		var k: = 0
		for m in p.mirror_nodes():
			var t: Enemy = targets[k % targets.size()]
			var from: Vector3 = m.global_position * Vector3(1, 0, 1) + Vector3(0, p.position.y, 0)
			var dir: = ((t.position - from) * Vector3(1, 0, 1)).normalized()
			var shot: = _shot(p, s, v, dir, zeny * GameData.LG_MIRROR_DMG * count, 0.04 + k * 0.05)
			shot.pos = from + Player.BOW_MUZZLE_UP


			if not _huuma_form(p, s).is_empty():
				shot.element = p.huuma_element()

			shot["merge_splash"] = true
			world.spawn_projectile(shot)
			k += 1
	p.play_attack(targets[0].position - p.position, s.get("magic", false))
	world.play_skill_sound(s)
	return true





static func id_is_sharp(s: Dictionary) -> bool:
	return str(s.name).begins_with("Sharp Shooting")


const SNIPER: = preload("res://scripts/core/sniper.gd")


static func _line(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var target: = world.nearest_enemy(p.position, v.call("range"))
	if target == null:
		return false


	var focus: = 1.0
	if SNIPER.sharp(world):
		var best: = strongest(world, p.position, v.call("range"))
		if best != null:
			target = best
			focus = SNIPER.SHARP_FOCUS
	var dir: = ((target.position - p.position) * Vector3(1, 0, 1)).normalized()
	var width: float = float(s.width) * p.area_mult
	var dmg: float = v.call("damage") * arrow_mult(p, s)

	var length: float = v.call("length") if s.has("length") else v.call("range")

	if id_is_sharp(s):
		length = minf(GameData.SHARP_LENGTH_MAX, length * p.area_mult)

	var blast: float = p.kaiser_blast if str(s.get("line_fx", "")) == "investigate" else 0.0
	for i in int(v.call("count")):
		var aim: = dir.rotated(Vector3.UP, (i - (int(v.call("count")) - 1) / 2.0) * 0.08)
		world.line_shot(p, target, aim, length, width, dmg, element_of(p, s), s, i * 0.12, blast, focus)

	if id_is_sharp(s):
		world.detonate_traps(p, p.position, dir, length, width)

		if p.effects.has("lg_falken"):
			for side in [-1.0, 1.0]:
				var aim: = dir.rotated(Vector3.UP, side * GameData.LG_FALKEN_ANGLE)
				world.line_shot(p, target, aim, length, width, dmg * GameData.LG_FALKEN_SIDE, element_of(p, s), s, 0.06, blast)
				world.detonate_traps(p, p.position, aim, length, width)
	p.play_attack(target.position - p.position)
	world.play_skill_sound(s)
	return true



static func _radial(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var target: = world.nearest_enemy(p.position, v.call("range"))
	if target == null:
		return false
	var count: = maxi(1, ceili(int(v.call("count")) * float(_huuma_form(p, s).get("count", 1.0))))
	var first: = ((target.position - p.position) * Vector3(1, 0, 1)).normalized()
	for i in count:
		var shot: = _huumafy(p, s, _shot(p, s, v, first.rotated(Vector3.UP, TAU * i / count), 1.0, 0.0))

		shot["max_life"] = v.call("range") / maxf(1.0, float(shot.speed))
		world.spawn_projectile(shot)
	p.play_attack(first)
	world.play_skill_sound(s)
	return true



static func _shot(p: Player, s: Dictionary, v: Callable, dir: Vector3, mult: float, delay: float) -> Dictionary:
	return {
			"pos": p.position + Player.BOW_MUZZLE_UP + dir * Player.BOW_MUZZLE_AHEAD, 
			"dir": dir, 
			"speed": v.call("speed") * p.proj_mult, 
			"damage": v.call("damage") * mult * arrow_mult(p, s) * (p.shield_mult(float(s.shield_scale)) if s.has("shield_scale") else 1.0), 

			"pierce": int(v.call("pierce")) if s.get("boomerang", false) else 0, 
			"bounces": 0 if s.get("boomerang", false) else int(v.call("pierce")), 
			"size": s.size * sqrt(p.area_mult), 
			"boomerang": s.get("boomerang", false), 
			"spin": float(s.get("spin", 0.0)), 
			"range": v.call("range"), 
			"color": s.color, 
			"slow": s.get("slow", 0.0), 
			"knock": s.get("knock", 1.0), 
			"arrow": s.get("arrow", false), 
			"streak": s.get("streak", Color(0, 0, 0, 0)), 
			"delay": delay, 
			"splash": float(s.get("splash", 0.0)), 
			"sprite_scale": float(s.get("sprite_scale", 1.0)), 
			"glow": s.get("spin_glow", not s.get("thrown", false)), 
			"blend": s.get("proj_blend", "add"), 
			"hit_fx": s.get("hit_fx", ""), 
			"hit_fx_intensity": s.get("hit_fx_intensity", 1.0), 
			"hit_sound": s.get("hit_sound", ""), 
			"hit_sounds": s.get("hit_sounds", []), 
			"tex": s.get("proj_tex", ""), 
			"image": s.get("proj_image", ""), 
			"trail_tint": s.get("trail_tint", Color(0.8, 0.9, 1.3)), 
			"impact": float(s.get("impact", 0.0)), 
			"rock": s.get("rock", false), 
			"rock_hot": s.get("rock_hot", false), 
			"sprite": _proj_sprite(p, s), 
			"frames": int(s.get("proj_frames", 0)), 
			"tex_scale": float(s.get("proj_scale", 1.0)), 
			"element": element_of(p, s), 
			"status": s.get("status", ""), 
			"status_chance": v.call("status_chance"), 
			"status_time": s.get("status_time", 2.0), 
		}




static func _finger(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	if p.spheres <= 0:
		return false
	var target: = world.nearest_enemy(p.position, v.call("range"))
	if target == null:
		return false
	var n: = p.take_spheres(99)
	var shot: = s.duplicate()
	shot["same_target"] = true
	var count_v: = func(field: String) -> float: return float(n) if field == "count" else v.call(field)
	return _projectile(world, p, shot, count_v)



static func _trap_sk(id: String, level: int) -> Dictionary:
	var sk: Dictionary = GameData.SKILLS[id].duplicate()
	sk["snare"] = GameData.skill_value(id, "snare", level)
	sk["catch"] = GameData.skill_value(id, "catch", level)
	return sk



static func _huuma_form(p: Player, s: Dictionary) -> Dictionary:
	return s.get("huuma_form", {}) if p.huuma_on() else {}



static func _huumafy(p: Player, s: Dictionary, shot: Dictionary) -> Dictionary:
	var f: = _huuma_form(p, s)
	if f.is_empty():
		return shot
	shot.damage *= float(f.dmg)
	shot.size *= float(f.get("size", 1.0))
	shot.splash *= float(f.get("splash", 1.0))
	shot.sprite = "item_huuma"
	shot.sprite_scale = float(f.get("scale", shot.sprite_scale))
	shot.element = p.huuma_element()
	if f.has("pierce"):
		shot.pierce = int(f.pierce)
		shot.bounces = 0
	return shot



static func _thickest(world: World, p: Player, reach: float, area: float) -> Vector3:
	var center: = Vector3.INF
	var most: = -1
	for e in world.nearest_enemies(p.position, reach, 14):
		var c: = world.enemies_in_radius(e.position, area).size()
		if c > most:
			most = c
			center = e.position
	return center



static func _huuma_storm(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var area: float = v.call("area") * sqrt(p.area_mult)
	var center: = _thickest(world, p, aim_reach(v.call("range"), area), area)
	if center == Vector3.INF:
		return false
	var f: = _huuma_form(p, s)
	var sk: = s
	if not f.is_empty():
		sk = s.duplicate()
		sk["element"] = p.huuma_element()
	var hit: = float(s.hit_area) * sqrt(p.area_mult)
	var dmg: float = v.call("damage") * float(f.get("dmg", 1.0))
	for i in ceili(int(v.call("count")) * float(f.get("count", 1.0))):
		var spot: = center + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * area * 0.8
		world.huuma_fall(spot, i * 0.09)
		world.delayed_aoe(spot, hit, dmg, GameData.HUUMA_FALL + i * 0.09, sk, i == 0)
	p.play_attack(center - p.position, true)
	return true



static func flair(world: World, p: Player, id: String) -> void :
	var s: Dictionary = GameData.SKILLS[id]
	var f: Dictionary = s.get("flair", {})
	if f.is_empty():
		return
	var col: Color = s.color
	if f.has("ring"):
		Vfx.ring(world.fx_root, p.position, float(f.ring) * sqrt(p.area_mult), col.lightened(0.3), 0.4)
	if f.has("rays"):
		Vfx.ray_flash(world.fx_root, p.position + Vector3(0, 1.0, 0), world.camera.global_basis, col, float(f.rays))
	if f.has("column"):
		Vfx.column(world.fx_root, p.position, col)
	world.shake(float(f.get("shake", 0.0)))



static func _petal_rain(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var area: float = v.call("area") * p.area_mult
	var center: = _thickest(world, p, aim_reach(v.call("range"), area), area)
	if center == Vector3.INF:
		return false
	var hit: = float(s.hit_area) * sqrt(p.area_mult)
	for i in int(v.call("count")):
		var spot: = center + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * area * 0.7
		world.delayed_aoe(spot, hit, v.call("damage"), 0.15 + i * 0.05, s, i == 0)
	world.ground_zone(center, s, area, v.call("damage") * 0.5, 0.0, v.call("duration"))
	p.play_attack(center - p.position, true)
	return true







static func rank(world: World, e: Enemy, hp_k: = 1.0) -> float:
	var hp: = maxf(0.0, e.hp * hp_k)
	if e.has_meta("raid_guard") and not e.dead:
		return _tiered(3.0, hp)
	if world.raid != null and world.raid.untouchable(e):
		return 0.0
	if e.is_boss:
		return _tiered(2.0, hp)
	if e.def.get("elite", false):
		return _tiered(1.0, hp)
	return hp





static func _tiered(tier: float, hp: float) -> float:
	return (tier + log(1.0 + hp) / log(10.0) / 100.0) * RANK_TIER






const RANK_TIER: = 1e+30







static func aim_reach(base: float, blast: float) -> float:
	return maxf(base, blast)


static func _aoe_target(world: World, p: Player, s: Dictionary, v: Callable) -> bool:


	var eye: = storm_eye_ok(p, s)

	var aim: float = v.call("range") if s.has("trap") else aim_reach(v.call("range"), v.call("area") * p.area_mult)
	var candidates: = world.enemies_in_radius(p.position, storm_eye_reach(p, v.call("area") * p.area_mult) if eye else aim)
	if candidates.is_empty():
		return false
	candidates.shuffle()

	if s.has("mark"):
		candidates.sort_custom( func(a, b): return int(a.is_boss) > int(b.is_boss))

	if candidates.any( func(e): return e.has_meta("raid_guard") or world.raid.untouchable(e)):
		candidates.sort_custom( func(a, b): return rank(world, a) > rank(world, b))
	var area: float = v.call("area") * p.area_mult
	var sk: = s
	if s.has("snare"):

		sk = s.duplicate()
		sk["snare"] = v.call("snare")
		sk["catch"] = v.call("catch")
	if s.has("status"):

		sk = s.duplicate()
		sk["status_chance_now"] = v.call("status_chance")
	if s.get("kick_element", false):


		sk = sk.duplicate()
		sk["element"] = best_element(candidates, world.world_boss) if p.effects.has("spirit_seek") else p.basic_element()

		if sk.element != "neutral":
			sk["color"] = GameData.ELEMENT_COLORS[sk.element]
	if s.has("elements"):
		sk = sk.duplicate()
		sk["element"] = element_of(p, s)

	if s.get("soul_spell", false):
		p.kick_landed(world)

	if s.get("magic", false) and not s.has("mark") and not s.has("trap") and not world.raid.active():
		candidates = spread(world, p, str(s.get("name", "")), candidates, int(v.call("count")), area)

	var prey: Enemy = null
	if s.has("trap"):
		prey = SNIPER.trap_prey(world, p, v.call("range"))
		if prey != null:
			candidates.erase(prey)
			candidates.push_front(prey)





	if s.get("soul_spell", false):
		var n_left: = int(v.call("count")) - candidates.size()
		for k in maxi(0, n_left):
			candidates.append(candidates[k % candidates.size()])


	var dmg: float = v.call("damage")
	if eye:


		storm_eye_cast(world, p, s, sk, area, dmg, maxi(1, int(v.call("count"))), 
			clampf(v.call("cooldown") if s.has("cooldown") else 0.0, GameData.STORM_EYE_BLAST_LIFE, GameData.STORM_EYE_BLAST_LIFE_MAX))
	for i in (0 if eye else mini(int(v.call("count")), candidates.size())):
		var at: Vector3 = candidates[i].position
		var delay: = 0.25 + i * 0.12


		if s.get("missile", false):
			soul_missile(world, p.position + Vector3(0, 1.2, 0), candidates[i], delay, 1.0 if i % 2 == 0 else -1.0, 
				Color(sk.color), Color(sk.color).lerp(Color(0.62, 0.5, 1.0), 0.65))
		elif s.get("gather", false):
			Vfx.converge(world.fx_root, at, area * 0.6, Color(Color(sk.color), 0.5), delay)
		if s.has("trap"):

			var to: = (at - p.position) * Vector3(1, 0, 1)
			var dist: = to.length()

			if candidates[i] == prey:
				at += Vector3(randf_range(-0.4, 0.4), 0, randf_range(-0.4, 0.4))
			elif dist > 2.0 and not candidates[i]._static:
				at = p.position + to / dist * maxf(1.5, dist * 0.55) + Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6))
			world.place_trap(at, area, dmg, sk)
		else:
			world.delayed_aoe(at, area, dmg, delay, sk, i == 0)


	if s.has("elements") and float(p.effects.get("lg_spear_meteor", 0.0)) > 0.0:
		world.doram.spear_meteor(world, p, candidates[0].position, str(sk.get("element", "neutral")))
	if s.get("catnip", false) and p.effects.has("lg_catnip_powder"):
		for i in mini(int(v.call("count")), candidates.size()):
			world.doram.catnip_powder(world, p, candidates[i].position, area, dmg, 0.25 + i * 0.12)
	if s.has("spr_fx"):

		var to: = candidates[0].position - p.position
		var dir8: = posmod(roundi(atan2( - to.x, to.z) / (PI / 4.0)), 8) if s.get("spr_dir", false) else 0
		world.sprite_fx(str(s.spr_fx), p.position + Vector3(0, 0.6, 0) + to.normalized() * 1.2, dir8, 0.9)
	p.play_attack(candidates[0].position - p.position, s.get("magic", false))
	return true









static func storm_eye_ok(p: Player, s: Dictionary) -> bool:
	if not p.effects.has("storm_eye") or not str(s.get("type", "")) in ["aoe_target", "ground"]:
		return false
	return float(s.get("damage", 0.0)) > 0.0 and not s.has("trap") and not s.has("mark")\
	and not s.has("snare") and not s.has("heal_amount")






static func storm_eye_reach(p: Player, blast: float) -> float:
	var floor_r: = GameData.STORM_EYE_MIN_R * maxf(1.0, p.area_mult)
	return minf(maxf(blast * GameData.STORM_EYE_AREA, floor_r) * p.halo_area(), GameData.STORM_EYE_MAX_R)







static func storm_eye_cast(world: World, p: Player, s: Dictionary, sk: Dictionary, blast: float, dmg: float, n: int, life: float) -> void :
	var r0: = clampf(blast * GameData.STORM_EYE_AREA, GameData.STORM_EYE_MIN_R, GameData.STORM_EYE_SHARE_MAX_R)
	var share: = clampf(n * pow(blast / r0, 2.0), 1.0, maxf(1.0, float(n)))




	var beat: = sk.duplicate()
	beat["no_look"] = true
	beat.erase("cloud")
	beat.erase("knock")
	var chance: = float(sk.get("status_chance_now", sk.get("status_chance", 0.0)))
	beat.erase("status_chance_now")
	beat.erase("status_chance")
	if sk.has("status"):
		beat.erase("status")
		if chance > 0.0:
			beat["eye_status"] = str(sk.status)
			beat["eye_chance"] = chance * GameData.STORM_EYE_STATUS
			beat["eye_time"] = float(sk.get("status_time", 2.0))
	p.storm_eye_add(world, str(s.get("name", "")), s, beat, storm_eye_reach(p, blast), dmg * share, life, dmg * (n - share))

	if sk.has("cloud"):
		world.ground_zone(p.position, sk, blast, dmg * float(sk.cloud_dmg), 0.0, float(sk.cloud), Vector3.ZERO, p)
	world.play_skill_sound(s)







const SPREAD_MEMORY: = 0.8
static func spread(world: World, p: Player, key: String, candidates: Array[Enemy], n: int, area: float) -> Array[Enemy]:
	var gap: = area * 0.9
	var fell: Array = []
	var past = p.spread_hits.get(key)
	if past is Array and world.clock - float(past[0]) <= SPREAD_MEMORY:
		fell = (past[1] as Array).duplicate()
	var first: Array[Enemy] = []
	var rest: Array[Enemy] = []
	for e in candidates:
		var apart: = first.size() < n
		if apart:
			for q in fell:
				if e.position.distance_squared_to(q) < gap * gap:
					apart = false
					break
		if apart:
			first.append(e)
			fell.append(e.position)
		else:
			rest.append(e)

	for i in range(first.size(), mini(n, first.size() + rest.size())):
		fell.append(rest[i - first.size()].position)
	p.spread_hits[key] = [world.clock, fell]
	return first + rest









static func shield_amount(p: Player, id: String, base: float) -> float:
	var s: Dictionary = GameData.SKILLS[id]
	var amount: float = (base + p.max_hp * float(s.get("amount_hp", 0.0))) * p.support_mult * (1.0 + p.grace_power(id, "grace_shield"))


	if GameData.buff_v2() and Player.base_skill(id) == "energy_coat":
		amount *= (1.0 + GameData.DEX_SUPPORT * p.eff_stat("int")) / (1.0 + GameData.DEX_SUPPORT * p.eff_stat("dex"))
	if id.begins_with("kaite"):
		amount *= 1.0 + float(p.effects.get("kaite_power", 0.0))
	return amount




static func heal_amount(p: Player, id: String, base: float, to: Player) -> float:
	return (base + to.max_hp * base * GameData.HEAL_HP_PCT) * (1.0 + float(p.effects.get("heal_power", 0.0)) + p.grace_power(id, "grace_heal")) * p.support_mult


static func _neediest(world: World, p: Player, party: bool, need: Callable) -> Player:
	if not party or world.heroes.size() < 2:
		return p
	var best: = p
	for h in world.heroes:
		if h.downed or h.hp <= 0.0 or h.position.distance_to(p.position) > GameData.PARTY_HEAL_RANGE:
			continue
		if float(need.call(h)) < float(need.call(best)):
			best = h
	return best




static func _party_buff(world: World, p: Player, id: String, level: int, s: Dictionary) -> void :
	if not GameData.PARTY_BUFFS.has(id) or world.heroes.size() < 2:
		return
	var power: = float(GameData.PARTY_BUFFS[id]) * (1.0 + float(p.effects.get("buff_power", 0.0)) + p.grace_buff(id)) * p.support_mult




	if "aura_stats" in s.get("bonus", []):
		power = float(GameData.PARTY_BUFFS[id]) * p.buff_mult_for("aura_stats", id)

	var t: = float(s.get("cooldown", 10.0)) * p.cd_for(id) + GameData.PARTY_BUFF_GRACE
	for h in world.heroes:
		if h == p or h.downed or h.position.distance_to(p.position) > GameData.PARTY_BUFF_RANGE:
			continue
		var fresh: = not h.party_buffs.has(id)
		h.receive_party_buff(id, level, power, t)
		world.smoke_stats["ally_buffs"] = int(world.smoke_stats.get("ally_buffs", 0)) + 1
		if fresh:
			if s.has("fx"):
				world.spawn_fx(s.fx, h.position, 1.0, 1.0, h)
			elif s.has("tex_fx"):
				world.rising_tex(h, str(s.tex_fx), int(s.get("tex_count", 1)))
			elif s.has("spr_fx"):
				world.sprite_fx(str(s.spr_fx), h.position, 0, float(s.get("spr_size", 1.0)), h)





static func _acid_terror(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var foes: = world.enemies_in_radius(p.position, v.call("range"))
	if foes.is_empty():
		return false
	foes.sort_custom( func(a: Enemy, b: Enemy) -> bool:
		if a.is_boss != b.is_boss:
			return a.is_boss
		return a.max_hp > b.max_hp)
	var n: = mini(maxi(1, int(v.call("count"))), foes.size())
	for i in n:
		acid_hit(world, p, foes[i], v.call("damage"), maxi(1, int(v.call("hits"))), s, v.call("acid"), v.call("area") * p.area_mult, 0.09 * i)
	p.play_attack(foes[0].position - p.position)
	return true







static func acid_hit(world: World, p: Player, e: Enemy, dmg: float, hits: int, s: Dictionary, acid: float, puddle: float, delay: = 0.0) -> void :
	var tag: = world.damage_tag
	var from: = p.position + Vector3(0, 1.2, 0)
	var flight: = clampf(from.distance_to(e.position) / 18.0, 0.16, 0.42)
	var col: Color = s.get("color", Color(0.6, 1.0, 0.4))
	var gap: = float(s.get("hit_gap", 0.13))


	var eid: = e.get_instance_id()
	world._own_timer(delay, func():
		var e1: = instance_from_id(eid) as Enemy
		if not world.running or e1 == null or e1.dead or not world.hero_valid(p):
			return
		acid_bottle(world, from, e1, flight)
		world._own_timer(flight, func():
			var e2: = instance_from_id(eid) as Enemy
			if not world.running or e2 == null or e2.dead or not world.hero_valid(p):
				return
			world.play_sound(str(s.get("sound", "acid_terror")), 0.05, float(s.get("sound_db", -6.0)))
			Vfx.burst(world.fx_root, e2.position + Vector3(0, 0.6, 0), 1.2, col)
			for k in hits:
				world._own_timer(gap * k, func():
					var e3: = instance_from_id(eid) as Enemy
					if not world.running or e3 == null or e3.dead or not world.hero_valid(p):
						return
					var last: = k == hits - 1
					world.damage_tag = tag
					world.damage_enemy(e3, dmg, Vector3.ZERO, "skill", element_of(p, s))
					world.damage_tag = ""
					var jitter: = Vector3(randf_range(-0.25, 0.25), 0.5 + randf_range(0.0, 0.5), randf_range(-0.25, 0.25))

					var at: = e3.position + jitter
					Vfx.burst(world.fx_root, at, 0.7 + 0.08 * k, col)
					Vfx.ray_flash(world.fx_root, at, world.camera.global_basis, col.lerp(Color.WHITE, 0.2), 0.55 + 0.05 * k)
					world.play_sound("envenom", 0.0, -9.0, 1.0 + 0.07 * k, false)
					if last and is_instance_valid(e3) and not e3.dead:
						world.shake(0.15)
						Vfx.burst(world.fx_root, e3.position + Vector3(0, 0.5, 0), 1.8, col)
						e3.acid_take(acid, p.get_instance_id(), world.clock)
						e3.acid_until = maxf(e3.acid_until, world.clock + float(s.get("acid_time", 4.0)))
						var zs: = s.duplicate()
						zs["acid_now"] = acid
						world.damage_tag = tag
						world.ground_zone(e3.position, zs, puddle, dmg * float(s.get("puddle_dmg", 0.3)), 0.0, float(s.get("duration", 2.0)))
						world.damage_tag = "")))




static func acid_bottle(world: World, from: Vector3, e: Node3D, flight: float) -> void :
	if world.net.recording():
		world.net.record(["ab", from, world.net.ref_of(e), flight])
	var spr: = RoAssets.sprite(["item_acid_bottle"])
	if spr == null or not is_instance_valid(e):
		return
	var b: = Sprite3D.new()
	b.texture = spr.get_frame(0, 0)
	b.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	b.shaded = false
	b.no_depth_test = true
	b.render_priority = 8
	b.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	b.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	b.pixel_size = GameData.PIXEL_SIZE * 1.1
	b.modulate.a = Vfx.dim
	world.fx_root.add_child(b)
	b.global_position = from

	var fly: = func(t: float) -> void :
		if not is_instance_valid(e) or not is_instance_valid(b):
			return
		var to: = e.global_position + Vector3(0, 0.7, 0)
		b.global_position = from.lerp(to, t) + Vector3(0, sin(t * PI) * 1.4, 0)
		b.scale = Vector3.ONE * (1.0 + 0.12 * sin(t * TAU * 2.0))
	var tw: = b.create_tween()
	tw.tween_method(fly, 0.0, 1.0, flight)
	tw.tween_callback(b.queue_free)




static func _ground(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var area: float = v.call("area") * p.area_mult
	var heal: float = v.call("heal_amount") if s.has("heal_amount") else 0.0
	var points: Array[Vector3] = []



	if storm_eye_ok(p, s):
		if world.enemies_in_radius(p.position, storm_eye_reach(p, area * 1.45)).is_empty():
			return false
		var dur: float = v.call("duration")
		var beats: = dur / maxf(0.05, float(s.get("tick", 0.5)))
		var zs: = s
		if s.has("acid"):
			zs = s.duplicate()
			zs["acid_now"] = v.call("acid")
		storm_eye_cast(world, p, s, zs, area * 1.45, v.call("damage") * beats, maxi(1, int(v.call("count"))), 
			clampf(dur, GameData.STORM_EYE_BLAST_LIFE, GameData.SKILL_DURATION_MAX))
		p.play_attack(p.facing, s.get("magic", false))
		return true
	if s.get("wall", false):
		return _wall(world, p, s, v, area)
	if s.get("on_self", false):

		var hurt: = false
		if heal > 0.0:
			for h in world.heroes:
				if not h.downed and h.hp < h.max_hp - 1.0 and h.position.distance_to(p.position) <= area:
					hurt = true
		if not hurt and world.enemies_in_radius(p.position, area).is_empty():
			return false
		points.append(p.position)
	else:
		var candidates: = world.enemies_in_radius(p.position, aim_reach(v.call("range"), area))
		if candidates.is_empty():
			return false
		candidates.shuffle()
		if s.get("magic", false) and not world.raid.active():
			candidates = spread(world, p, str(s.get("name", "")), candidates, int(v.call("count")), area)
		for i in mini(int(v.call("count")), candidates.size()):
			points.append(candidates[i].position)
	var zs: = s
	if s.has("acid"):

		zs = s.duplicate()
		zs["acid_now"] = v.call("acid")
	for at in points:
		world.ground_zone(at, zs, area, v.call("damage"), heal, v.call("duration"))
	p.play_attack(points[0] - p.position, s.get("magic", false))
	world.play_skill_sound(s)
	return true




static func _wall(world: World, p: Player, s: Dictionary, v: Callable, area: float) -> bool:
	if p.effects.has("lg_firewall"):
		return _fire_ring(world, p, s, v, area)
	var targets: = world.nearest_enemies(p.position, v.call("range"), maxi(1, int(v.call("count"))))
	if targets.is_empty():
		return false
	for t in targets:
		var to: = (t.position - p.position) * Vector3(1, 0, 1)
		var dist: = to.length()
		var dir: = to / dist if dist > 0.01 else p.facing



		var at: = t.position if t._static else p.position + dir * clampf(dist - 1.0, 1.5, 3.5)
		world.ground_zone(at, s, area, v.call("damage"), 0.0, v.call("duration"), dir)
	p.play_attack(targets[0].position - p.position, true)
	world.play_skill_sound(s)
	return true




static func _fire_ring(world: World, p: Player, s: Dictionary, v: Callable, area: float) -> bool:
	if world.nearest_enemy(p.position, v.call("range")) == null:
		return false
	var n: = GameData.LG_RING_SEGMENTS + (2 if s.get("evolved", false) else 0)
	var radius: = GameData.LG_RING_RADIUS * sqrt(p.area_mult) * (1.25 if s.get("evolved", false) else 1.0)
	var turn: = randf() * TAU
	for i in n:
		var a: = turn + TAU * i / n
		var dir: = Vector3(cos(a), 0, sin(a))
		world.ground_zone(p.position + dir * radius, s, area, v.call("damage") * GameData.LG_RING_DMG, 0.0, 
			v.call("duration") * GameData.LG_RING_TIME, dir, p)
	Vfx.ring(world.fx_root, p.position + Vector3(0, 0.05, 0), radius + 0.6, Color(1.0, 0.55, 0.2, 0.9), 0.5)
	world.spawn_fx("firehit1", p.position, radius / 2.2, 0.7)
	p.play_attack(p.facing, true)
	world.play_skill_sound(s)
	return true



static func _signum(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var reach: float = v.call("range") * p.area_mult
	var marked: = world.enemies_in_radius(p.position, reach)

	var bosses: Array = []
	if s.has("boss_reach"):
		for e in world.enemies_in_radius(p.position, float(s.boss_reach)):
			if e.is_boss and not e.dead:
				bosses.append(e)
				marked.erase(e)
	if marked.is_empty() and bosses.is_empty():
		return false


	world.signum_crucis(p, marked, reach, v.call("frail") * p.buff_mult_for("frail", "signum_crucis") * p.debuff_mult("signum_crucis"), v.call("duration"), s)
	if not bosses.is_empty():
		world.signum_crucis(p, bosses, 0.0, v.call("frail") * float(s.get("boss_frail", 1.0)) * p.buff_mult_for("frail", "signum_crucis") * p.debuff_mult("signum_crucis"), v.call("duration"), s)
	world.play_skill_sound(s)
	return true




static func _bolt(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	if s.has("rain"):
		return _arrow_shower(world, p, s, v)
	var target: = world.nearest_enemy(p.position, v.call("range"))
	if target == null:
		return false



	var el: = element_of(p, s)
	var best_d: = INF
	for e in world.enemies_in_radius(p.position, v.call("range")):
		var st: String = e.status if e.status != "" else (e.boss_mark if e.boss_mark_until > world.time else "")
		if st == "" or str(GameData.STATUS_COMBO.get(st, "")) != el or e.dead:
			continue
		var d: = p.position.distance_squared_to(e.position)
		if d < best_d:
			best_d = d
			target = e
	var count: = int(v.call("count"))

	var each: = 1.0
	if count > GameData.BOLTS_MAX:
		each = float(count) / GameData.BOLTS_MAX
		count = GameData.BOLTS_MAX
	var area: float = v.call("area") * p.area_mult if s.has("area") else 0.0
	for i in count:
		var point: = target.position
		if area > 0.0:
			var a: = randf() * TAU
			point += Vector3(cos(a), 0, sin(a)) * sqrt(randf()) * area
		world.drop_bolt({
			"target": target if area <= 0.0 else null, 
			"point": point, 
			"skill": s, 
			"damage": v.call("damage") * arrow_mult(p, s) * each, 
			"element": element_of(p, s), 
			"radius": s.get("hit_radius", 0.0), 
			"delay": i * float(s.get("bolt_gap", 0.12)), 
			"index": i, 
		})
	p.play_attack(target.position - p.position, s.get("magic", false))
	world.play_skill_sound(s)
	return true









static func _soul_strike(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var reach: float = v.call("range")
	var target: = strongest(world, p.position, reach)
	if target == null:
		return false
	var count: = maxi(1, int(v.call("count")))
	var dmg: float = v.call("damage")
	var el: = element_of(p, s)
	var tag: = world.damage_tag
	var gap: = float(s.get("missile_gap", 0.08))
	var flight: = float(s.get("flight", 0.42))
	var col: Color = s.get("color", Color(0.8, 0.72, 1.0))


	var target_id: = target.get_instance_id()
	for i in count:

		var side: = (1.0 if i % 2 == 0 else -1.0) * (0.7 + 0.35 * float((i >> 1) % 3))
		world._own_timer(gap * i, func():
			if not world.running or not world.hero_valid(p):
				return
			var t0: = instance_from_id(target_id) as Enemy
			var t: Enemy = t0 if t0 != null and not t0.dead else strongest(world, p.position, reach)
			if t == null:
				return
			var from: = p.position + Vector3(0, 1.3, 0)
			soul_missile(world, from, t, flight, side, col)
			var last: = [t.position]
			var tid: = t.get_instance_id()
			world._own_timer(flight, func():
				if not world.running or not world.hero_valid(p):
					return
				var t2: = instance_from_id(tid) as Enemy
				var hit: Enemy = t2 if t2 != null and not t2.dead else null
				if hit == null:
					hit = strongest(world, last[0], 2.5)
				if hit == null:
					return
				world.damage_tag = tag
				world.damage_enemy(hit, dmg, Vector3.ZERO, "skill", el)
				world.damage_tag = ""
				Vfx.burst(world.fx_root, hit.position + Vector3(0, 0.8, 0), 0.9, col)

				world.play_sound(str(s.get("sound", "soul_strike")), 0.1, -9.0)))

	Vfx.burst(world.fx_root, p.position + Vector3(0, 1.3, 0), 0.8, Color(1.0, 0.95, 0.8))
	p.play_attack(target.position - p.position, true)
	world.play_skill_sound(s)
	return true




static func strongest(world: World, at: Vector3, reach: float) -> Enemy:
	var best: Enemy = null
	var score: = -1.0
	for e in world.enemies_in_radius(at, reach):
		if e.dead or e.prop != "":
			continue
		var sc: = rank(world, e)
		if sc > score:
			score = sc
			best = e
	return best


static var _soul_mats: = {}




static func _soul_material(add: bool) -> StandardMaterial3D:
	if not _soul_mats.has(add):
		var m: = StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if add else BaseMaterial3D.BLEND_MODE_MIX
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.vertex_color_use_as_albedo = true
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.no_depth_test = true
		m.render_priority = 6 if add else 5
		m.albedo_texture = RoAssets.radial(Color.WHITE, 64)
		_soul_mats[add] = m
	return _soul_mats[add]


static func _soul_sprite(tex: Texture2D, add: bool, size: float, col: Color) -> Sprite3D:
	var s: = Sprite3D.new()
	s.texture = tex
	s.material_override = _soul_material(add)
	s.pixel_size = size / 64.0
	s.modulate = col
	return s









static func soul_missile(world: World, from: Vector3, e: Node3D, flight: float, side: float, col: Color, 
		veil: = Color(1.0, 0.93, 0.72)) -> void :
	if world.net.recording():
		world.net.record(["sm", from, world.net.ref_of(e), flight, side, col, veil])
	if Vfx._skip(3) or not is_instance_valid(e):
		return
	var dim: = Vfx.dim
	var tex: = RoAssets.radial(Color.WHITE, 64)
	var to0: = e.global_position + Vector3(0, 0.8, 0)
	var ahead: = ((to0 - from) * Vector3(1, 0, 1))
	ahead = ahead.normalized() if ahead.length_squared() > 0.01 else Vector3.RIGHT
	var out: = ahead.cross(Vector3.UP) * side * 1.5 + Vector3(0, 0.8 + absf(side) * 0.4, 0) - ahead * 0.5
	var trail: = not Vfx._skip(1)

	if Vfx.batch_root == world.fx_root and Vfx.comet(from, out, e, flight, 
			[Color(veil, 0.5 * dim), Color(col, 0.95 * dim), Color(1.0, 1.0, 1.0, dim)], 
			[Color(veil, 0.85 * dim), Color(1.0, 1.0, 1.0, 0.9 * dim)], 
			0 if not trail else (1 if Vfx._skip(2) or Vfx.foreign else 3)):
		return



	var m: = _soul_sprite(tex, true, 1.15, Color(veil, 0.5 * dim))
	m.add_child(_soul_sprite(tex, true, 0.7, Color(col, 0.95 * dim)))
	m.add_child(_soul_sprite(tex, true, 0.32, Color(1.0, 1.0, 1.0, dim)))
	world.fx_root.add_child(m)
	m.global_position = from

	var seen: = [to0, 0, from]
	var fly: = func(k: float) -> void :
		if not is_instance_valid(m):
			return
		if is_instance_valid(e):
			seen[0] = e.global_position + Vector3(0, 0.8, 0)
		var to: Vector3 = seen[0]
		var bend: Vector3 = from + out + (to - from) * 0.35
		var u: = 1.0 - k
		m.global_position = from * u * u + bend * 2.0 * u * k + to * k * k
		if trail:


			var last: Vector3 = seen[2]
			var here: = m.global_position


			var steps: = clampi(int(last.distance_to(here) / 0.25), 1, 3)
			if Vfx._skip(2) or Vfx.foreign:
				steps = 1
			for i in steps:
				if not Vfx.trail_ok():
					break
				var at: = last.lerp(here, float(i + 1) / steps)
				var ghost: = _soul_sprite(tex, true, 0.75, Color(veil, 0.85 * dim))
				ghost.add_child(_soul_sprite(tex, true, 0.32, Color(1.0, 1.0, 1.0, 0.9 * dim)))
				world.fx_root.add_child(ghost)
				ghost.global_position = at
				var fade: = ghost.create_tween().set_parallel()
				fade.tween_property(ghost, "modulate:a", 0.0, 0.32)
				fade.tween_property(ghost, "scale", Vector3.ONE * 0.08, 0.32)
				fade.chain().tween_callback(ghost.queue_free)
			seen[2] = here
	var tw: = m.create_tween()
	tw.tween_method(fly, 0.0, 1.0, flight).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(m.queue_free)








static func soul_detonate(world: World, p: Player, e: Enemy, base: float, possess: bool) -> void :

	if e.dead or e.combo_mark == "" or e.combo_until <= world.time or world._combo_hold:
		return
	if world.clock < float(e.get_meta("soul_combo_at", -99.0)) + GameData.SOUL_COMBO_GAP:
		return
	var now: = World.game_ms() / 1000.0
	if now - world._combo_window > 0.1 or now < world._combo_window:
		world._combo_window = now
		world._combo_count = 0
	if world._combo_count >= GameData.COMBO_CAP:
		return
	world._combo_count += 1
	e.set_meta("soul_combo_at", world.clock)
	var kind: = str(GameData.SOUL_COMBO_KIND.get(e.combo_mark, "blaze"))
	world._combo_clear(e)

	var dmg: = base * GameData.SOUL_COMBO_MULT * (1.0 + float(p.effects.get("combo_dmg", 0.0))) * possess_mult(world, e) * (1.0 if GameData.has_meta("copy3_off") else p.hc_full_mult)
	if possess:
		e.set_meta("soul_possess", world.clock + GameData.SOUL_POSSESS_TIME)
		var col: = Color(0.8, 0.72, 1.0)
		Vfx.ring(world.fx_root, e.position + Vector3(0, 0.06, 0), e.radius + 0.9, col, 0.5)
		Vfx.burst(world.fx_root, e.position + Vector3(0, 1.0, 0), e.radius + 0.6, col)
		world.side_word(e, TranslationServer.translate("¡Poseído!"), col)
	var at: = e.position
	var eid: = e.get_instance_id()
	world._own_timer(0.05, func(): world._wiz_react(p, kind, at, dmg, eid))




static func possess_mult(world: World, e: Enemy) -> float:
	if not e.has_meta("soul_possess"):
		return 1.0
	var until: = float(e.get_meta("soul_possess"))
	e.remove_meta("soul_possess")
	return 1.0 + GameData.SOUL_POSSESS_DMG if until > world.clock else 1.0






static func _arrow_shower(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var area: float = v.call("area") * p.area_mult
	var reach: float = aim_reach(v.call("range"), area)
	var center: = _rain_spot(world, p, reach, area)
	if center == Vector3.INF:
		return false
	var dmg: float = v.call("damage") * arrow_mult(p, s)
	var el: = element_of(p, s)
	var count: = int(v.call("count"))


	if p.effects.has("lg_rudra"):
		s = s.duplicate()
		s["waves"] = maxi(GameData.LG_RUDRA_WAVES, int(s.get("waves", 1)))
		s["rain"] = GameData.LG_RUDRA_WAVE
		if el == "neutral":
			el = "holy"
		var under: = world.enemies_in_radius(center, area).filter( func(e): return not e.dead).size()
		if under > 0:
			p.heal(p.max_hp * GameData.LG_RUDRA_HEAL * mini(under, GameData.LG_RUDRA_MAX), world)
	world.arrow_rain(p, center, s, dmg, el, count, area)
	p.play_attack(center - p.position, false)
	world.play_skill_sound(s)
	var tag: = world.damage_tag
	for w in range(1, int(s.get("waves", 1))):
		world._own_timer(float(s.rain) * w, func():
			if not world.running or not world.hero_valid(p):
				return
			world._rebuild_grid()
			var at: = _rain_spot(world, p, reach, area)
			if at == Vector3.INF:
				return
			world.damage_tag = tag
			world.arrow_rain(p, at, s, dmg, el, count, area)
			p.play_attack(at - p.position, false)
			world.play_skill_sound(s))
	return true




static func _rain_spot(world: World, p: Player, reach: float, area: float) -> Vector3:
	var center: = _thickest(world, p, reach, area)
	if center == Vector3.INF:
		return center
	var sum: = Vector3.ZERO
	var group: = world.enemies_in_radius(center, area)
	for e in group:
		sum += e.position
	return sum / group.size() if not group.is_empty() else center




static func _ice_trail(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var targets: = world.nearest_enemies(p.position, v.call("range"), int(v.call("count")))
	if targets.is_empty():
		return false
	for t in targets:
		world.ice_trail(p.position, t, v.call("damage"), s, v.call("status_chance"))
	p.play_attack(targets[0].position - p.position, true)
	world.play_skill_sound(s)
	return true



static func _steal(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var target: = world.nearest_enemy(p.position, v.call("range"))
	if target == null:
		return false
	var dir: = (target.position - p.position) * Vector3(1, 0, 1)
	p.play_attack(dir)
	world.damage_enemy(target, v.call("damage"), dir.normalized(), "skill", s.get("element", "neutral"))
	world.gain_zeny(roundi(v.call("zeny") * p.loot_mult), target.position)
	if s.has("fx"):
		world.spawn_fx(s.fx, target.position, 1.0, 1.0)
	world.play_skill_sound(s)
	return true



static func _falcon(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var targets: = world.nearest_enemies(p.position, v.call("range"), int(v.call("count")))

	var prey = p.get_meta("blitz_target") if p.has_meta("blitz_target") else null
	if prey != null and is_instance_valid(prey) and not (prey as Enemy).dead:
		targets.erase(prey)
		targets.push_front(prey)
		if targets.size() > int(v.call("count")):
			targets.resize(int(v.call("count")))
	if targets.is_empty():
		return false
	world.falcon_strike(p, targets, v.call("damage"), v.call("area") * p.area_mult, s)
	return true





static func _issen(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var near: = world.enemies_in_radius(p.position, v.call("range"))
	if near.is_empty():
		return false
	var target: Enemy = near[0]
	for e in near:
		if (e.is_boss and not target.is_boss) or (e.is_boss == target.is_boss and e.hp > target.hp):
			target = e
	var dmg: float = v.call("damage") * (1.0 + pow(maxf(0.0, p.scaling_hp()), GameData.ASURA_X_HP_POW) * float(s.get("hp_k", 0.0)))
	p.hp = maxf(1.0, p.hp - p.hp * float(s.get("hp_cost", 0.1)))
	var dir: = ((target.position - p.position) * Vector3(1, 0, 1)).normalized()
	world.backstab_hit(p, target, dmg, v.call("area") * sqrt(p.area_mult), s, 0.0)
	_issen_show(world, target, s)
	p.play_attack(dir)
	world.play_skill_sound(s)
	return true




static func _issen_show(world: World, target: Enemy, s: Dictionary) -> void :
	var at: = target.position
	var red: = Color(0.95, 0.12, 0.15)
	var cam: = world.camera.global_basis
	world.hud.flash(red, 0.3, 0.35)
	world.side_word(target, TranslationServer.translate("¡Issen!"), Color(1.0, 0.25, 0.2))
	world.sprite_fx(str(s.spr_fx), at + Vector3(0, 1.0, 0), 0, 1.5)
	world.spawn_fx("jyumonjikiri", at + Vector3(0, 0.4, 0), 1.8, 1.0)
	Vfx.blood_spray(world.fx_root, at, 1.2, 2.0)
	Vfx.ray_flash(world.fx_root, at + Vector3(0, 1.0, 0), cam, red, 2.4)
	world.shake(0.4)
	world._own_timer(0.12, func():
		world.spawn_fx("jyumonjikiri", at + Vector3(0, 0.4, 0), 2.6, 1.0)
		Vfx.strike_circle(world.fx_root, at, 2.6, red)
		Vfx.ring(world.fx_root, at, 3.0, Color(1.0, 0.45, 0.35), 0.35))
	world._own_timer(0.24, func():
		Vfx.burst(world.fx_root, at + Vector3(0, 0.6, 0), 3.2, red)
		Vfx.ring(world.fx_root, at, 6.0, Color(1.0, 0.75, 0.6), 0.5)
		world.shake(0.6))







static func _kick(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var reach: float = v.call("range") * sqrt(p.area_mult)
	var target: Enemy = p.get_meta("kick_target") if p.has_meta("kick_target") else null
	if target == null or not is_instance_valid(target) or target.dead:
		target = world.nearest_enemy(p.position, reach + 0.5)
	if target == null:
		return false
	var el: = p.basic_element()



	var dmg: float = v.call("damage") * (1.0 + p.stance_over(str(world.damage_tag))) * p.kick_power()

	if p.powers.has("union") and p.effects.has("u_cosmos"):
		dmg *= GameData.U_COSMOS_KICK
		p.cosmos_kick()
	var dir: = ((target.position - p.position) * Vector3(1, 0, 1)).normalized()
	if dir == Vector3.ZERO:
		dir = p.facing
	p.play_combo(dir, int(s.get("pose", RoVisual.PC_ATTACK)))
	world.play_skill_sound(s)
	match str(s.kick):
		"tornado":
			_tornado(world, p, s, reach, dmg, el)
			if s.get("twice", false):

				world._own_timer(0.22, func():
					if world.hero_valid(p):
						world.play_sound(str(s.sound), 0.0, -2.0)
						world.damage_by = p
						world.damage_tag = str(s.get("id", "tornado_kick_x"))
						_tornado(world, p, s, reach, dmg, el)
						world.damage_by = null)
		"heel":
			var area: float = v.call("area") * sqrt(p.area_mult)
			var at: = target.position
			world.damage_enemy(target, dmg, Vector3.ZERO, "skill", el)
			world.try_status(target, s, v.call("status_chance"))
			for e in world.enemies_in_radius(at, area):
				if e != target:
					world.damage_enemy(e, dmg * 0.5, ((e.position - at) * Vector3(1, 0, 1)).normalized() * 2.0, "skill", el)
					world.try_status(e, s, v.call("status_chance") * 0.5)
			world.spawn_fx("earthhit", at, area / 2.0, 0.9)
			Vfx.ring(world.fx_root, at, area, s.color, 0.35)
			Vfx.burst(world.fx_root, at, area * 0.6, Color(1, 0.95, 0.8))
			world.shake(0.3)
		"round":
			var half: = deg_to_rad(float(s.arc)) * 0.5
			Vfx.arc(world.fx_root, p.position, dir, reach, deg_to_rad(float(s.arc)), Color(s.color, 0.9))
			Vfx.arc(world.fx_root, p.position, dir, reach * 0.7, deg_to_rad(float(s.arc)), Color(1, 1, 1, 0.7))
			var n: = 0
			for e in world.enemies_in_radius(p.position, reach):
				var to: = (e.position - p.position) * Vector3(1, 0, 1)
				if to.length() < 0.6 or absf(dir.signed_angle_to(to, Vector3.UP)) <= half:
					world.damage_enemy(e, dmg, to.normalized() * float(s.knock), "skill", el)
					if n < 4:
						world.spawn_fx("hit", e.position + Vector3(0, 0.6, 0), 0.9, 0.9)
					n += 1
			world.shake(0.2)


			Player.TK_COUNTER.round_guard(world, p)
		"counter":


			Player.TK_COUNTER.hit(world, p, s, target, dir, dmg, el)
	return true



static func _tornado(world: World, p: Player, s: Dictionary, reach: float, dmg: float, el: String) -> void :
	_spin(p)
	Vfx.ring(world.fx_root, p.position, reach, Color(1, 1, 1, 0.85), 0.35)
	Vfx.ring(world.fx_root, p.position, reach * 0.75, s.color, 0.45)
	for i in 4:
		Vfx.arc(world.fx_root, p.position, Vector3(1, 0, 0).rotated(Vector3.UP, TAU * i / 4.0), reach, 1.8, Color(s.color, 0.8))
	var n: = 0
	for e in world.enemies_in_radius(p.position, reach):
		var away: = ((e.position - p.position) * Vector3(1, 0, 1)).normalized()
		world.damage_enemy(e, dmg, away * float(s.knock), "skill", el)
		if n < 5:
			world.spawn_fx("hit", e.position + Vector3(0, 0.6, 0), 0.8, 0.9)
		n += 1
	world.shake(0.15)



static func _spin(p: Player) -> void :
	var start: = p.facing
	var tw: = p.create_tween()
	for i in 8:
		var d: = start.rotated(Vector3.UP, TAU * (i + 1) / 8.0)
		tw.tween_callback( func():
			if is_instance_valid(p) and p.visual != null:
				p.visual.face(d))
		tw.tween_interval(0.035)




static func _flying_kick(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	if not p.dash.is_empty():
		return false
	var reach: float = v.call("range")



	var going: = Vector3(p._last_stick.x, 0.0, p._last_stick.y)
	var moving: = going.length() > 0.3
	going = going.normalized()
	var far: Enemy = null
	var far_d: = 2.5
	for e in world.enemies_in_radius(p.position, reach):


		if e.dead or e.prop != "":
			continue
		var to_e: = (e.position - p.position) * Vector3(1, 0, 1)
		var d: = to_e.length()
		if moving and to_e.normalized().dot(going) < 0.6:
			continue
		if d > far_d:
			far_d = d
			far = e
	if far == null:
		return false
	var dir: = ((far.position - p.position) * Vector3(1, 0, 1)).normalized()
	if moving:

		dir = (going * 0.6 + dir * 0.4).normalized()
	var to: = world.map.slide(p.position, dir * (far_d + 0.8))
	var dmg: float = v.call("damage") * (1.0 + float(p.effects.get("sprint", 0.0))) * p.kick_power()
	p.start_dash(world, Vector3(to.x, world.map.height_at(to), to.z), clampf(far_d / 26.0, 0.16, 0.42), 
		{"kind": "flying", "dmg": dmg, "width": v.call("area") * sqrt(p.area_mult), "knock": float(s.knock), 
		"tag": world.damage_tag, "pose": RoVisual.PC_ATTACK, "height": 0.7, "color": Color(s.color, 0.55), 
		"rebound": s.get("rebound", false) or p.effects.has("lg_fkick"), 

		"rebounds": (1 if s.get("rebound", false) else 0) + (GameData.LG_FKICK_BOUNCES if p.effects.has("lg_fkick") else 0)})
	world.play_skill_sound(s)
	return true




static func _charge(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	var reach: float = v.call("range")
	var going: = Vector3(p._last_stick.x, 0.0, p._last_stick.y)
	var moving: = going.length() > 0.3
	going = going.normalized() if moving else Vector3.ZERO
	var best: Enemy = null
	for pass_i in (2 if moving else 1):
		var top: = -1.0
		for e in world.enemies_in_radius(p.position, reach):
			if e.dead or e.prop != "":
				continue
			var to: = (e.position - p.position) * Vector3(1, 0, 1)
			if pass_i == 0 and moving and to.length() > 0.5 and to.normalized().dot(going) < 0.4:
				continue
			var score: = rank(world, e)
			if score > top:
				top = score
				best = e
		if best != null:
			break
	if best == null:
		return false
	world.charge_attack(p, best, v.call("damage"), reach, v.call("width") * sqrt(p.area_mult), s, int(s.get("chain", 0.0)))
	world.play_skill_sound(s)
	return true



static func _holy_burst(world: World, p: Player, dmg: float) -> void :
	var reach: = GameData.LG_HEAL_RADIUS * p.area_mult
	for e in world.enemies_in_radius(p.position, reach):
		var to: = (e.position - p.position) * Vector3(1, 0, 1)
		world.damage_enemy(e, dmg, to.normalized() * 2.0, "skill", "holy")
	Vfx.ring(world.fx_root, p.position + Vector3(0, 0.05, 0), reach, Color(1.0, 0.95, 0.7), 0.4)
	world.spawn_fx("holyhit", p.position, reach / 3.0, 0.9)



static func _leap(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	if not p.dash.is_empty() or p.hp > p.max_hp * 0.5:
		return false
	var near: = world.enemies_in_radius(p.position, 2.4)
	if near.size() < 3:
		return false
	var mid: = Vector3.ZERO
	for e in near:
		mid += e.position
	mid /= near.size()
	var dir: = ((p.position - mid) * Vector3(1, 0, 1)).normalized()
	if dir == Vector3.ZERO:
		dir = - p.facing
	var to: = world.map.slide(p.position, dir * v.call("range"))
	p.start_dash(world, Vector3(to.x, world.map.height_at(to), to.z), 0.42, 
		{"kind": "leap", "land_dmg": v.call("damage"), "land_area": v.call("area") * sqrt(p.area_mult), 
		"knock": float(s.knock), "tag": world.damage_tag, "pose": RoVisual.PC_READY, "height": 2.4, 
		"color": Color(s.color, 0.45)})
	world.play_skill_sound(s)
	return true




const MILD_ELEMENTS: = ["earth", "wind", "water", "fire", "ghost", "shadow", "holy"]




static func best_element(near: Array, wb: Node = null) -> String:
	if wb != null and not is_instance_valid(wb):
		wb = null
	var best: = ""
	var best_score: = - INF
	for el in MILD_ELEMENTS:
		if wb != null and wb.immune_to(el):
			continue
		var score: = 0.0
		for e in near:


			var w: = 12.0 if e.is_boss else (2.0 if e.def.get("elite", false) else 1.0)
			score += w * GameData.element_mult(el, e.element()) * (wb.weak_k(el) if wb != null and e.is_boss else 1.0)
		if score > best_score + 0.001:
			best_score = score
			best = el
	return best






static func mild_wind_pick(world: World, p: Player) -> void :
	var s: Dictionary = GameData.SKILLS.mild_wind
	var near: = world.enemies_in_radius(p.position, float(s.range))
	if near.is_empty():
		return
	var best: = best_element(near, world.world_boss)
	var changed: = p.mild_element != best or not p.powers.has("mild_wind")
	p.mild_element = best
	p.add_power("mild_wind", GameData.MILD_WIND_EVERY * 3.0)
	if not changed:
		return
	var idx: = MILD_ELEMENTS.find(best) + 1
	world.rising_tex(p, "hanmoon_%d" % idx, 3)
	var col: Color = s.color
	world.number(p.position + Vector3(0, 2.4, 0), "%s: %s" % [TranslationServer.translate("Mild Wind"), 
		TranslationServer.translate(str(GameData.ELEMENT_NAMES.get(best, best)))], col, true)
	world.play_skill_sound(s)






static func _soul_link(world: World, p: Player, s: Dictionary, v: Callable) -> bool:
	if world.nearest_enemy(p.position, 10.0) == null:
		return false

	var lent: Array = World.SoulLinker.next_spirits(p)

	var union: bool = World.SoulLinker.is_union(lent)
	var spirit: = str(lent[0])
	p.set_meta("spirit", spirit)
	var time: float = v.call("duration")
	var party_time: = time * (1.0 + float(p.effects.get("soul_time", 0.0)))
	for h in world.heroes:
		if h.downed or (h != p and h.position.distance_to(p.position) > GameData.SOUL_LINK_RANGE):
			continue
		for k in h.powers.keys():
			if str(k).begins_with("spirit_"):
				h.powers.erase(k)
		for one in lent:
			h.add_power("spirit_" + str(one), party_time, p)

		h.soul_bonds = mini(GameData.SOUL_BOND_MAX, h.soul_bonds + (World.SoulLinker.UNION_BONDS if union else 1))
		h.recompute()
		World.SoulLinker.show_spirit(world, h, lent, time if h == p else party_time, h == p)
	Vfx.magic_circle(world.fx_root, p.position, 2.2, Color(s.color, 0.7), 1.2, "mvp_hexa", 1.5)
	p.play_attack(p.facing, true)
	world.play_skill_sound(s)
	if union:
		world.play_sound("job_levelup", 0.0, -4.0)
	if p.soul_bonds > 0:
		world.number(p.position + Vector3(0, 2.2, 0), TranslationServer.translate("Vínculo x%d") % p.soul_bonds, Color(s.color))

	var lv: = int(p.skills.soul_link.level) if p.skills.has("soul_link") else GameData.MAX_SKILL_LEVEL
	World.SoulLinker.start_wheel(p, lent, time, lv)
	return true
