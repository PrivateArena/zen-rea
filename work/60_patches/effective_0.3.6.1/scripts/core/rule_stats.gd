





extends RefCounted

const SoulLinker: = preload("res://scripts/core/soul_linker.gd")



static func lines(w: World, p: Player) -> Array:
	var out: Array = []
	if w == null or p == null or not is_instance_valid(p):
		return out
	var key: = p.rule_key()
	match key:
		"paladin":
			out.append([TranslationServer.translate("Fe"), "%d/%d" % [p.faith, GameData.FAITH_HITS]])
			out.append([TranslationServer.translate("Glorias"), str(p.glory_count)])
			out.append([TranslationServer.translate("Golpes por minuto"), "%.0f" % (p.run_blows * 60.0 / maxf(60.0, played(w)))])
			_dealt(out, w, p, ["pal_glory"])
		"star_gladiator":
			out.append([TranslationServer.translate("Estrellas"), "%d/%d" % [p.star_count(), GameData.STAR_MAX]])
			out.append([TranslationServer.translate("Juicios estelares"), str(p.orbital_count)])
			if p.star_count() > 0:
				out.append([TranslationServer.translate("Carga del Juicio"), DamageMeter.short(maxf(0.0, p._dealt_total(w) - p._orbital_from) * GameData.ORBITAL_SHARE)])
			_dealt(out, w, p, ["sg_orbital"])
		"champion":
			out.append([TranslationServer.translate("Avatares"), str(p.ashura_count)])
			out.append([TranslationServer.translate("Carga"), TranslationServer.translate("Ashura %.0f s") % p.ashura_t if p.ashura_t > 0.0 else "%d%%" % roundi(100.0 * p.ashura_charge / GameData.ASHURA_CHARGE)])
		"high_priest":
			out.append([TranslationServer.translate("Estallidos"), str(p.light_dealt_bursts)])
			out.append([TranslationServer.translate("Sacramentos"), "%d/%d (+%d%%)" % [p.sacraments, GameData.SACRAMENTS.size(), roundi(100.0 * GameData.SACRAMENT_DMG * p.sacraments)]])
			out.append([TranslationServer.translate("Santificado"), str(p.sanct_count) if p.sanctified else "%d/%d" % [p.sacraments, GameData.SANCTIFIED_AT]])
			_dealt(out, w, p, ["hp_light", "hp_sanct"])
		"spirit_handler":
			out.append([TranslationServer.translate("Estampidas"), str(p.stampede_count)])
			out.append([TranslationServer.translate("Próxima estampida"), "%.0f s" % maxf(0.0, p._stampede_t)])
			_dealt(out, w, p, ["stampede"])
		"professor":
			var dc: = 0.0
			for id in p.skills:
				if not Player.is_passive(id):
					dc = maxf(dc, p.double_cast_chance(id))
			out.append([TranslationServer.translate("Doble lanzamiento"), "%d%%" % roundi(100.0 * dc)])
			out.append([TranslationServer.translate("Bono de sus hechizos"), "+%d%%" % roundi(100.0 * GameData.CONCLAVE_OVER * dc)])
			out.append([TranslationServer.translate("Ilusiones"), str(p.conclave_ghost_count)])
		"kagerou":
			out.append([TranslationServer.translate("Sellos cargados"), "%d/%d" % [p.seals, GameData.HIJUTSU_SEALS]])
			out.append([TranslationServer.translate("Técnicas lanzadas"), str(p.hijutsu_count)])
			out.append([TranslationServer.translate("Lanzamientos por técnica"), str(p.max_skills())])
		"sniper":
			out.append([TranslationServer.translate("Bono por distancia (media)"), "+%d%%" % roundi(100.0 * p.elite_far_sum / maxf(1.0, float(p.elite_kills)))])
			out.append([TranslationServer.translate("Recarga devuelta"), "%.0f s" % p.elite_refunded])
		"lord_knight", "rebellion":
			var left: Dictionary = p.equipment.offhand() if p.equipment != null else {}
			out.append([TranslationServer.translate("Mano izquierda"), Equipment.item_name(left) if p.two_weapons() else "-"])
			if key == "lord_knight":
				out.append([TranslationServer.translate("Bono de daño"), "+%d%%" % roundi(100.0 * (GameData.DUAL_EDGE_MULT - 1.0)) if p.dual_edge_on() else "-"])
		"high_wizard":
			out.append([TranslationServer.translate("Casillas activas"), "%d/%d" % [p.count_skills(false), p.max_skills()]])
			out.append([TranslationServer.translate("Elemental Combo"), "+%d%%" % roundi(GameData.HW_FULL_COMBO * 100.0) if p.combo_full_mult() > 1.0 else "-"])
		"assassin_cross":
			out.append([TranslationServer.translate("Daño crítico"), "x%.1f / x%.1f" % [p.crit_dmg, GameData.lethal_at(p)]])
			out.append([TranslationServer.translate("Letales"), str(p.lethal_count)])
			out.append([TranslationServer.translate("Asesinatos"), str(p.assassin_count)])
		"stalker":
			var copied: Array = p._copied()
			out.append([TranslationServer.translate("Copias en uso"), "%d/4" % p.skills.keys().filter( func(id): return copied.has(id)).size()])
		"whitesmith":
			var best: = 0
			var over: = 0
			if p.equipment != null:
				for k in p.equipment.slots:
					var it = p.equipment.slots[k]
					if it is Dictionary:
						best = maxi(best, int(it.get("refine", 0)))
						if int(it.get("refine", 0)) > GameData.MAX_REFINE:
							over += 1
			out.append([TranslationServer.translate("Refino más alto"), "+%d" % best])
			out.append([TranslationServer.translate("Piezas sobre +10"), str(over)])
			out.append([TranslationServer.translate("Fortuna"), "x%.2f  (%s z)" % [GameData.ws_fortune(p.bank_zeny()), DamageMeter.short(p.bank_zeny())]])
		"creator":
			var souls: = []
			if p.equipment != null:
				for k in ["soul", "soul2"]:
					var it = p.equipment.slots.get(k)
					if it is Dictionary:
						souls.append(Equipment.item_name(it))
			out.append([TranslationServer.translate("Almas"), "%d/2" % souls.size()])
		"soul_linker":
			var left: = SoulLinker.union_left(p)
			out.append([TranslationServer.translate("Espíritus prestados"), "%d/%d" % [SoulLinker.WHEEL.size() - left, SoulLinker.WHEEL.size()]])
		"druid":
			var pets: = []
			for id in [p.pet_id, p.pet2_id]:
				if GameData.PETS.has(str(id)):
					pets.append(TranslationServer.translate(str(GameData.PETS[id].name)))
			out.append([TranslationServer.translate("Mascotas"), " + ".join(pets) if not pets.is_empty() else "-"])
		"clown":
			if p.performer() == "dance":
				out.append([TranslationServer.translate("Monstruos hechizados"), str(int(p.get_meta("hypno_n", 0)))])
			elif p.performer() == "song":
				out.append([TranslationServer.translate("Compases por Bis"), str(p.bis_every())])
	return out




static func played(w: World) -> float:
	var fights: = float(w.raid.stats.get("time", 0.0)) if w.raid != null and is_instance_valid(w.raid) else 0.0
	return w.time + fights




static func _dealt(out: Array, w: World, p: Player, tags: Array) -> void :
	var mine: = 0.0
	var rows: Dictionary = w.meter if p == w.player or w.heroes.size() < 2 or p.slot >= w.meter_hero.size() else w.meter_hero[p.slot]
	for tag in tags:
		mine += float((rows.get(tag, {}) as Dictionary).get("dmg", 0.0))
	var total: = maxf(1.0, p._dealt_total(w))
	out.append([TranslationServer.translate("Daño en la partida"), "%s (%s%%)" % [DamageMeter.short(mine), str(snappedf(100.0 * mine / total, 0.1))]])






static func net_pack(p: Player) -> Array:
	return [p.glory_count, p.run_blows, p.orbital_count, roundf(p._orbital_from), p.ashura_count, 
		p.light_dealt_bursts, p.sanct_count, p.stampede_count, ceilf(maxf(0.0, p._stampede_t)), p.conclave_ghost_count, 
		p.seals, p.hijutsu_count, p.elite_kills, snappedf(p.elite_far_sum, 0.01), roundf(p.elite_refunded), 
		p.lethal_count, p.assassin_count, int(p.get_meta("hypno_n", 0)), (p.get_meta("wheel_seen", []) as Array).duplicate()]


static func net_apply(p: Player, a: Array) -> void :
	if p == null or a.size() < 19:
		return
	p.glory_count = int(a[0])
	p.run_blows = int(a[1])
	p.orbital_count = int(a[2])
	p._orbital_from = float(a[3])
	p.ashura_count = int(a[4])
	p.light_dealt_bursts = int(a[5])
	p.sanct_count = int(a[6])
	p.stampede_count = int(a[7])
	p._stampede_t = float(a[8])
	p.conclave_ghost_count = int(a[9])
	p.seals = int(a[10])
	p.hijutsu_count = int(a[11])
	p.elite_kills = int(a[12])
	p.elite_far_sum = float(a[13])
	p.elite_refunded = float(a[14])
	p.lethal_count = int(a[15])
	p.assassin_count = int(a[16])
	if int(a[17]) > 0:
		p.set_meta("hypno_n", int(a[17]))
	if a[18] is Array:
		p.set_meta("wheel_seen", (a[18] as Array).duplicate())



static func counters(w: World, p: Player) -> Dictionary:
	var key: = p.rule_key()
	if key == "":
		return {}
	var c: = {"key": key, "blows": p.run_blows}
	match key:
		"paladin": c["n"] = p.glory_count
		"star_gladiator": c["n"] = p.orbital_count
		"champion": c["n"] = p.ashura_count
		"high_priest":
			c["n"] = p.light_dealt_bursts
			c["sacr"] = p.sacraments
			c["cross"] = p.sanct_count
		"spirit_handler": c["n"] = p.stampede_count
		"professor": c["n"] = p.conclave_ghost_count
		"kagerou": c["n"] = p.hijutsu_count
		"sniper":
			c["n"] = p.elite_kills
			c["refund"] = roundi(p.elite_refunded)
			c["far"] = snappedf(p.elite_far_sum / maxf(1.0, float(p.elite_kills)), 0.01)
		"assassin_cross":
			c["n"] = p.lethal_count
			c["kill"] = p.assassin_count
		"clown": c["n"] = int(p.get_meta("hypno_n", 0))
		"lord_knight", "rebellion": c["two"] = p.two_weapons()
	return c
