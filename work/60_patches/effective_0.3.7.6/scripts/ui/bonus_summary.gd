extends RefCounted








const Einherjar = preload("res://scripts/core/einherjar.gd")






const ROWS: = [
	["pot_all_pct", "Todos los atributos (Potencial y cartas ★5)", true], ["all_pct", "Todos los atributos", true], 



	["str_pct", "FUE", true], ["agi_pct", "AGI", true], ["vit_pct", "VIT", true], ["int_pct", "INT", true], 
	["dex_pct", "DES", true], ["luk_pct", "SUE", true], 
	["dmg", "Daño", true], ["grade_mult", "Daño del grado del arma", true], ["skill_dmg", "Daño de habilidades", true], 
	["basic_dmg", "Daño básico", true], ["proc_dmg", "Daño de procs", true], ["proc_power", "Poder de procs", true], 




	["vs_boss", "Daño a jefes, MVP y élites", true], ["vs_mvp", "Daño extra a MVP", true], ["double_cast", "Doble lanzamiento", true], 
	["double", "Golpe doble", true], 

	["count", "Proyectiles y golpes extra", false], ["crit", "Crítico", true], ["crit_dmg", "Daño crítico", true], 
	["aspd", "Vel. de ataque", true], ["haste", "Recarga", true], ["grade_haste", "Recarga del grado", true], 
	["area", "Área", true], ["duration", "Duración", true], ["buff_power", "Poder de bufos", true], 
	["proc_chance", "Prob. de efectos de cartas", true], 


	["skill_burn", "Probabilidad de quemar", true], ["burn_hit", "Quemar con el ataque básico", true], ["burn_power", "Daño de quemadura", true], 


	["burn_time", "Duración de las quemaduras", true], 
	["bleed_hit", "Sangrado con el ataque básico", true], 





	["bleed_power", "Sangrado por corte", true], ["bleed_dmg", "Daño de sangrado", true], ["poison_dmg", "Daño de veneno", true], 

	["poison_cap", "Cargas máx. de veneno", true], ["poison_stack", "Cargas por dosis", false], 
	["poison_growth", "Crecimiento del veneno", true], ["poison_amp", "Corrosión del veneno", true], 




	["poison_hit", "Veneno con el ataque básico (% del golpe)", true], ["stun_hit", "Aturdir con el ataque básico", true], 
	["status_vuln", "Daño a monstruos con estado de control", true], ["weak_bonus", "Daño con ventaja de elemento", true], 
	["vs_undead", "Daño a no-muertos y Sombra", true], ["homun_power", "Daño de homúnculos y plantas", true], 
	["summon_boss", "Daño de invocaciones a jefes y élites", true], ["song_dmg", "Daño de canciones y danzas", true], 
	["hit_proc", "Prob. de procs al recibir golpes", true], ["hit_proc_power", "Poder de procs al recibir golpes", true], 
	["block", "Bloqueo (con escudo)", true], 





	["free_skill_dmg", "Daño de habilidades por ranura libre", true], ["free_haste", "Recarga por ranura libre", true], 
	["free_area", "Área por ranura libre", true], ["free_basic_dmg", "Daño básico por ranura libre", true], 
	["free_crit", "Crítico por ranura libre", true], ["free_targets", "Objetivos del ataque básico por ranura libre", false], 
	["free_sweep", "Alcance del ataque básico por ranura libre", false], 
	["full_skill_dmg", "Arsenal: daño de habilidades", true], ["full_haste", "Arsenal: recarga", true], 
	["full_taken", "Arsenal: menos daño recibido", true], 
	["veng_dmg", "Venganza: daño por golpe recibido", true], ["ill_dmg", "Agonía: daño por cada DoT", true], 
	["far_dmg", "Horizonte: daño de lejos", true], ["close_cut", "Horizonte: daño de cerca", true], 
	["near_dmg", "Refriega: daño de cerca", true], ["far_cut", "Refriega: daño de lejos", true], 
	["summon_dmg", "Daño de invocaciones", true], ["falcon_dmg", "Daño del halcón", true], ["status_chance", "Probabilidad de estados de control", true], 
	["status_time", "Duración de estados de control", true], ["wing_fill", "Llenado del Aguante", true], 
	["wing_broken", "Daño a jefes aturdidos", true], 
	["max_hp_pct", "Vida máx.", true], ["grade_hp", "Vida máx. del grado", true], ["max_hp", "Vida", false], 
	["armor", "Defensa", false], ["def_pct", "Defensa %", true], ["dodge", "Evasión", true], ["grade_mech", "Menos daño de mecánicas", true], 
	["grade_hit", "Menos daño recibido", true], ["heal_power", "Curación", true], 

	["heal_in", "Curación recibida", true], ["kill_heal", "Curación al matar", true], ["lifesteal", "Robo de vida", true], 
	["regen", "Regeneración", false], ["move", "Velocidad", true], ["magnet", "Radio de recogida", true], ["proj_speed", "Vel. de proyectiles", true], 
	["loot", "Zeny", true], ["xp", "EXP", true], 
	["card", "Probabilidad de cartas", true], ["drop_find", "Probabilidad de drop", true]]




const GROUPS: = [
	["Atributos", ["pot_all_pct", "all_pct", "str_pct", "agi_pct", "vit_pct", "int_pct", "dex_pct", "luk_pct"]], 
	["Ofensiva", ["dmg", "grade_mult", "crit", "crit_dmg", "veng_dmg", "far_dmg", "close_cut", "near_dmg", "far_cut"]], 
	["Ataque básico", ["basic_dmg", "aspd", "double", "count", "free_basic_dmg", "free_crit", "free_targets", "free_sweep"]], 
	["Habilidades", ["skill_dmg", "double_cast", "haste", "grade_haste", "area", "duration", "proj_speed", "buff_power", "song_dmg", 
		"free_skill_dmg", "free_haste", "free_area", "full_skill_dmg", "full_haste"]], 
	["Efectos automáticos", ["proc_dmg", "proc_power", "proc_chance", "hit_proc", "hit_proc_power"]], 
	["DoT", ["skill_burn", "burn_hit", "burn_power", "burn_time", "bleed_hit", "bleed_power", "bleed_dmg", "poison_hit", "poison_dmg", 
		"poison_cap", "poison_stack", "poison_growth", "poison_amp", "ill_dmg"]], 
	["Estados de control", ["stun_hit", "status_chance", "status_time", "status_vuln", "wing_fill", "wing_broken"]], 
	["Invocaciones", ["summon_dmg", "summon_boss", "homun_power", "falcon_dmg"]], 
	["Contra monstruos", ["vs_boss", "vs_mvp", "weak_bonus", "vs_undead"]], 
	["Defensa y evasión", ["armor", "def_pct", "dodge", "block", "grade_mech", "grade_hit", "full_taken"]], 
	["Vida y recuperación", ["max_hp_pct", "grade_hp", "max_hp", "heal_power", "heal_in", "kill_heal", "lifesteal", "regen"]], 
	["Utilidad", ["move", "magnet", "loot", "xp", "card", "drop_find"]]]



static func grouped(rows: Array) -> Array:
	var out: = []
	var placed: = {}
	for g in GROUPS:
		var mine: = rows.filter( func(r): return (g[1] as Array).has(str(r[0])))
		for r in mine:
			placed[str(r[0])] = true
		if not mine.is_empty():
			out.append([TranslationServer.translate(str(g[0])), mine])

	var rest: = rows.filter( func(r): return not placed.has(str(r[0])))
	if not rest.is_empty():
		out.append(["", rest])
	return out




const EFFECT_ROWS: = ["proc_power", "double_cast", "buff_power", "vs_boss", "double", "burn_power", "bleed_power", "bleed_dmg", 
	"poison_dmg", "poison_cap", "poison_stack", "poison_growth", "poison_amp", "summon_dmg", "status_chance", "status_time", "wing_fill", "wing_broken", "heal_power", "lifesteal", 
	"drop_find", "proc_chance", "skill_burn", "bleed_hit", "kill_heal", "burn_hit", "burn_time", 


	"falcon_dmg", 

	"poison_hit", "stun_hit", "status_vuln", "weak_bonus", "vs_undead", "homun_power", "summon_boss", "song_dmg", 
	"hit_proc", "hit_proc_power", "block"]




static func _row_names() -> Array:
	return [TranslationServer.translate("Poder de procs"), TranslationServer.translate("Poder de bufos"), 
		TranslationServer.translate("Quemar con el ataque básico"), TranslationServer.translate("Duración de las quemaduras"), 
		TranslationServer.translate("Todos los atributos"), TranslationServer.translate("Todos los atributos (Potencial y cartas ★5)"), TranslationServer.translate("Defensa %"), TranslationServer.translate("Daño del grado del arma"), 
		TranslationServer.translate("Golpe doble"), TranslationServer.translate("Recarga del grado"), 
		TranslationServer.translate("Daño de quemadura"), TranslationServer.translate("Daño de sangrado"), 
		TranslationServer.translate("Sangrado por corte"), 
		TranslationServer.translate("Daño de veneno"), TranslationServer.translate("Daño de invocaciones"), 
		TranslationServer.translate("Probabilidad de estados de control"), TranslationServer.translate("Duración de estados de control"), 
		TranslationServer.translate("Llenado del Aguante"), TranslationServer.translate("Daño a jefes aturdidos"), 
		TranslationServer.translate("Daño a jefes, MVP y élites"), TranslationServer.translate("Daño extra a MVP"), 
		TranslationServer.translate("Vida máx. del grado"), TranslationServer.translate("Menos daño de mecánicas"), 
		TranslationServer.translate("Menos daño recibido"), TranslationServer.translate("Probabilidad de cartas"), 
		TranslationServer.translate("Potencial"), TranslationServer.translate("Cargas máx. de veneno"), 
		TranslationServer.translate("Cargas por dosis"), TranslationServer.translate("Crecimiento del veneno"), 
		TranslationServer.translate("Corrosión del veneno"), TranslationServer.translate("Probabilidad de drop"), 
		TranslationServer.translate("Proyectiles y golpes extra"), 
		TranslationServer.translate("Veneno con el ataque básico (% del golpe)"), TranslationServer.translate("Aturdir con el ataque básico"), 
		TranslationServer.translate("Daño a monstruos con estado de control"), TranslationServer.translate("Daño con ventaja de elemento"), 
		TranslationServer.translate("Daño a no-muertos y Sombra"), TranslationServer.translate("Daño de homúnculos y plantas"), 
		TranslationServer.translate("Daño de invocaciones a jefes y élites"), TranslationServer.translate("Daño de canciones y danzas"), 
		TranslationServer.translate("Prob. de procs al recibir golpes"), TranslationServer.translate("Poder de procs al recibir golpes"), 
		TranslationServer.translate("Bloqueo (con escudo)"), 
		TranslationServer.translate("Daño de habilidades por ranura libre"), TranslationServer.translate("Recarga por ranura libre"), 
		TranslationServer.translate("Área por ranura libre"), TranslationServer.translate("Daño básico por ranura libre"), 
		TranslationServer.translate("Crítico por ranura libre"), TranslationServer.translate("Objetivos del ataque básico por ranura libre"), 
		TranslationServer.translate("Alcance del ataque básico por ranura libre"), 
		TranslationServer.translate("Arsenal: daño de habilidades"), TranslationServer.translate("Arsenal: recarga"), 
		TranslationServer.translate("Arsenal: menos daño recibido"), 
		TranslationServer.translate("Venganza: daño por golpe recibido"), TranslationServer.translate("Agonía: daño por cada DoT"), 
		TranslationServer.translate("Horizonte: daño de lejos"), TranslationServer.translate("Horizonte: daño de cerca"), 
		TranslationServer.translate("Refriega: daño de cerca"), TranslationServer.translate("Refriega: daño de lejos")]



static func _starred(c: String, part: Dictionary) -> Dictionary:
	var k: = GameData.card_star_mult(Save.card_star(c))
	if k == 1.0:
		return part
	var out: = {}
	for mk in part:
		out[mk] = GameData.card_star_value(str(mk), float(part[mk]), k)
	return out



static func _awakened(c: String) -> Dictionary:
	var st: = Save.card_star(c)
	var out: = GameData.card_awaken_mods(c, st)
	_add(out, _shown(GameData.card_awaken_fx(c, st)))
	return out


static func _add(into: Dictionary, mods: Dictionary, share: = 1.0) -> void :
	for k in mods:
		into[k] = float(into.get(k, 0.0)) + float(mods[k]) * share



static func _two_handed(mods: Dictionary, k: float) -> Dictionary:
	if k == 1.0:
		return mods
	var out: = {}
	for m in mods:
		out[m] = float(mods[m]) * k if float(mods[m]) > 0.0 else float(mods[m])
	return out



static func _shown(effects: Variant) -> Dictionary:
	var out: = {}
	if effects is Dictionary:
		for k in EFFECT_ROWS:
			if (effects as Dictionary).has(k):
				out[k] = float(effects[k])


		if (effects as Dictionary).has("u_goldbug"):
			out["grade_mech"] = float(out.get("grade_mech", 0.0)) + float(effects.u_goldbug)
	return out







static func _pact_rows(id: String) -> Dictionary:
	var pd: Dictionary = GameData.PACTS.get(id, {})
	var out: = {}
	var pf: Dictionary = pd.get("per_free", {})
	for k in pf:

		var key: = "free_sweep" if id == "solitude" and str(k) == "area" else "free_" + str(k)
		out[key] = float(out.get(key, 0.0)) + float(pf[k])
	var full: Dictionary = pd.get("full", {})
	for k in full:
		out["full_" + str(k)] = float(full[k])
	if pd.has("taken"):
		out["full_taken"] = float(pd.taken)
	if pd.get("vengeance") is Dictionary:
		out["veng_dmg"] = float(pd.vengeance.get("per", 0.0))
	if pd.has("per_ill"):
		out["ill_dmg"] = float(pd.per_ill)
	if pd.get("far") is Dictionary:
		out["far_dmg"] = float(pd.far.get("max", 0.0))
		out["close_cut"] = float(pd.far.get("close_mult", 1.0)) - 1.0
	if pd.get("near") is Dictionary:
		out["near_dmg"] = float(pd.near.get("max", 0.0))
		out["far_cut"] = float(pd.near.get("far_mult", 1.0)) - 1.0
	if pd.get("retaliate") is Dictionary:
		out["hit_proc"] = float(pd.retaliate.get("chance", 0.0))
	return out



static func _sources(eq: Equipment, album: Array, dishes: Array, pet: String, pacts: Array, meta: Dictionary, ein: = {}) -> Array:
	var gear: = {}
	var pot: = {}
	var cards: = {}
	var sets: = {}
	var food: = {}
	var pet_mods: = {}
	var pact_mods: = {}
	var harm: = {}
	var harmony: = {}
	if eq != null:
		for k in eq.slots:
			var it = eq.slots[k]
			if it == null:
				continue

			var share: = eq.offhand_mult(it) if k == "shield" and Equipment.item_type(it) == "weapon" else 1.0



			var two: = 1.0 + GameData.TWO_HANDED_BONUS if Equipment.two_hands(it) else 1.0
			_add(gear, _two_handed(Equipment._base_mods(it, int(it.refine)), two), share)
			_add(gear, _shown(Equipment.item_effects(it)), share)


			_add(gear, _shown(Equipment.trait_of(it).get("fx", {})))

			var g: = Equipment.grade(it)
			if g > 0 and Equipment.item_type(it) == "weapon":
				_add(gear, {"grade_mult": float(GameData.WEAPON_GRADES[g].dmg)}, share)
			elif g > 0 and GameData.GEAR_GRADES.has(Equipment.item_type(it)):
				var gg: Dictionary = GameData.GEAR_GRADES[Equipment.item_type(it)]
				for gk in gg.keys:
					_add(gear, {gk: float(gg.vals[g])}, share)

			if Equipment.item_def(it).get("wings", false):
				_add(gear, _shown(GameData.wing_fx(int(it.get("refine", 0)))), share)

			_add(pot, _two_handed(Equipment.Potential.mods(it), two), share)
			_add(pot, _shown(Equipment.Potential.fx(it)), share * two)


			var wing_k: = 0.0
			if Equipment.item_def(it).get("wings", false):
				wing_k = float(GameData.wing_fx(int(it.get("refine", 0))).get("wing_card", 0.0))
			for c in it.get("cards", []):
				if GameData.CARDS.has(c):
					for part in [_starred(c, GameData.CARDS[c].mods), _starred(c, _shown(GameData.CARDS[c].get("effects", {})))]:
						var more: = {}
						for mk in part:
							more[mk] = float(part[mk]) * (1.0 + wing_k if float(part[mk]) > 0.0 else 1.0)
						_add(cards, more, share)
					var aw: = _awakened(c)
					for ak in aw:
						if float(aw[ak]) > 0.0:
							aw[ak] = float(aw[ak]) * (1.0 + wing_k)
					_add(cards, aw, share)
		for sid in eq.active_sets(eq.socketed_cards() + album):
			_add(sets, GameData.set_part(sid).get("mods", {}))
			_add(sets, _shown(GameData.set_part(sid).get("effects", {})))

		harmony = Equipment.harmony_of(eq.slots)
		_add(harm, Equipment.harmony_mods(eq.slots, int(harmony.level)))
	for c in album:
		if GameData.CARDS.has(c):
			_add(cards, _starred(c, GameData.CARDS[c].mods))
			_add(cards, _starred(c, _shown(GameData.CARDS[c].get("effects", {}))))
			_add(cards, _awakened(c))
	for d in dishes:
		_add(food, GameData.RECIPES.get(str(d), {}).get("mods", {}))
		_add(food, _shown(GameData.RECIPES.get(str(d), {}).get("effects", {})))
	if GameData.PETS.has(pet):
		_add(pet_mods, GameData.PETS[pet].get("mods", {}))
		_add(pet_mods, _shown(GameData.PETS[pet].get("effects", {})))


	for id in pacts:
		_add(pact_mods, GameData.PACTS.get(str(id), {}).get("mods", {}))
		_add(pact_mods, _shown(GameData.PACTS.get(str(id), {}).get("effects", {})))
		_add(pact_mods, _pact_rows(str(id)))

	return [[TranslationServer.translate("Equipo"), gear], [TranslationServer.translate("Armonía"), harm, harmony], 
		[TranslationServer.translate("Potencial"), pot], [TranslationServer.translate("Cartas"), cards], 
		[TranslationServer.translate("Sets"), sets], [TranslationServer.translate("Platos"), food], 
		[TranslationServer.translate("Mascota"), pet_mods], [TranslationServer.translate("Pactos"), pact_mods], 



		[TranslationServer.translate("Einherjar"), Einherjar.clean_mods(ein)], ["Kafra", meta]]








static func _counted(src: Array) -> Array:
	var gear: Dictionary = src[0][1]
	var tens: = float(mini(Save.tower_top(), GameData.TOWER_GEAR_TOP) / GameData.TOWER_TIER_FLOORS)
	for tk in [["tower_dmg", "dmg"], ["tower_hp", "max_hp_pct"]]:
		if gear.has(tk[0]):
			gear[tk[1]] = float(gear.get(tk[1], 0.0)) + float(gear[tk[0]]) * tens
			gear.erase(tk[0])

	var kafra: Dictionary = (src[src.size() - 1][1] as Dictionary).duplicate()
	for k in GameData.UPGRADE_EFFECTS:
		if kafra.has(k) and not (GameData.UPGRADE_EFFECTS[k] as Array).has(k):
			for fx in GameData.UPGRADE_EFFECTS[k]:
				kafra[fx] = float(kafra.get(fx, 0.0)) + float(kafra[k])
			kafra.erase(k)
	src[src.size() - 1][1] = kafra
	return src



static func of_player(p: Player) -> Array:
	return _counted(_sources(p.equipment, p.album_cards, p.dishes, p.pet_id, p.pacts, p.meta, p.profile.get("ein", {})))




static func of_class(cid: String) -> Array:
	var profile: = Player.profile_of(cid)
	var eq: = Equipment.new(cid)
	var gear: Dictionary = profile.get("gear", {})
	for slot_key in gear:
		var stored: Dictionary = gear[slot_key]
		if stored.is_empty() or not GameData.ITEMS.has(str(stored.id)) or not eq.slots.has(slot_key):
			continue
		if slot_key == "weapon" and GameData.ITEMS[stored.id].slot != "weapon":
			continue
		eq.slots[slot_key] = Equipment.from_storage(stored)
	var dishes: Array = (profile.get("dishes", []) as Array).filter( func(d): return GameData.RECIPES.has(str(d)))
	return _counted(_sources(eq, profile.get("cards", []), dishes, str(profile.get("pet", "")), 
		(profile.get("pacts", []) as Array).slice(0, GameData.MAX_PACTS), profile.get("meta", {}), profile.get("ein", Einherjar.mods())))





static func _row_help(key: String) -> String:
	match key:
		"skill_burn":
			return TranslationServer.translate("Probabilidad de que tus golpes prendan fuego.")
		"burn_power":
			return TranslationServer.translate("Daño de quemadura: cuánto quema el fuego que prendes. Es el único bono de daño de la quemadura.")
		"burn_time":
			return TranslationServer.translate("Duración de las quemaduras: el fuego dura más y quema igual de fuerte todo ese tiempo, así que hace más daño en total.")
		"burn_hit":
			return TranslationServer.translate("Probabilidad de que tu ataque básico prenda fuego.")
		"bleed_power":
			return TranslationServer.translate("Sangrado por corte: cada corte guarda sangre en el monstruo, y este bono guarda más en cada uno.")
		"bleed_dmg":
			return TranslationServer.translate("Daño de sangrado: al llenarse, la sangre guardada estalla, y este bono hace más fuerte el estallido. Se multiplica con «Sangrado por corte».")
		"bleed_hit":
			return TranslationServer.translate("Probabilidad de que tu ataque básico haga sangrar.")
		"status_chance":
			return TranslationServer.translate("Probabilidad de los estados de control: aturdir, congelar, petrificar, dormir o cegar. Lo que pasa del 100% no se pierde: alarga el estado (hasta el doble) y en los jefes llena más el Aguante. Los DoT (veneno, quemadura y sangrado) no la usan: tienen sus propias probabilidades.")
		"poison_hit":
			return TranslationServer.translate("Cada golpe de tu ataque básico envenena con este % de su daño (acumulable).")
		"status_vuln":
			return TranslationServer.translate("Todo tu daño contra un monstruo con un estado de control (aturdido, congelado, petrificado, dormido...), multiplicado aparte.")
		"block":
			return TranslationServer.translate("Probabilidad de bloquear un golpe. Necesita escudo; cada refino del escudo suma un poco más.")
		"free_skill_dmg", "free_haste", "free_area", "free_basic_dmg", "free_crit", "free_targets", "free_sweep":
			return TranslationServer.translate("Por ranura libre: por cada ranura sin una habilidad de ataque (Pactos de Devoción y de Soledad). Los buffs, curas, escudos y apoyos no la ocupan.")
		"full_skill_dmg", "full_haste", "full_taken":
			return TranslationServer.translate("Arsenal: solo con todas tus ranuras llenas de habilidades de ataque; un buff, cura, escudo o apoyo en una ranura lo apaga.")
		"veng_dmg":
			var v: Dictionary = GameData.PACTS.vengeance.vengeance
			return TranslationServer.translate("Venganza: cada golpe que recibes suma esto durante %s s, hasta %d veces.") % [String.num(float(v.time), 1), int(v.max)]
		"ill_dmg":
			return TranslationServer.translate("Agonía: todo tu daño, esto por cada DoT que sufre el monstruo (veneno, quemadura y sangrado: hasta 3).")
		"far_dmg", "close_cut":
			var f: Dictionary = GameData.PACTS.horizon.far
			return TranslationServer.translate("Horizonte: +%s%% por metro pasados los %s m, hasta el máximo; a %s m o menos, su daño de cerca.")\
			%[String.num(float(f.per) * 100.0, 1), String.num(float(f.from), 1), String.num(float(f.close), 1)]
		"near_dmg", "far_cut":
			var n: Dictionary = GameData.PACTS.brawl.near
			return TranslationServer.translate("Refriega: todo a %s m o menos, cada vez menos hasta los %s m; a más de %s m, su daño de lejos.")\
			%[String.num(float(n.full), 1), String.num(float(n.fade), 1), String.num(float(n.far), 1)]


		"regen":
			return TranslationServer.translate("Regeneración: cada punto cura un %s%% de tu vida máxima por segundo (al menos 1 de vida).") % String.num(GameData.REGEN_PCT * 100.0, 2)
		"count":
			return TranslationServer.translate("Cada uno: +1 proyectil en las habilidades que lanzan varios y +1 flecha / bala / golpe en el ataque básico, al 50% de daño (más con las estrellas de la carta: 100% a ★5).")
	return ""



static func _row_into(menus: Menus, grid: GridContainer, cols: Array, r: Array) -> void :


	var name_cell: = _cell(menus, TranslationServer.translate(str(r[1])), 
		Color(0.15, 0.17, 0.3), true, false)
	var help: = _row_help(str(r[0]))
	if help != "":
		name_cell.mouse_filter = Control.MOUSE_FILTER_PASS
		name_cell.tooltip_text = help
	grid.add_child(name_cell)
	var total: = 0.0
	for s in cols:
		var v: = float((s[1] as Dictionary).get(r[0], 0.0))
		total += v
		if absf(v) < 0.0005:
			grid.add_child(_cell(menus, "·", Color(0.7, 0.72, 0.78)))
		else:

			var good: = v > 0.0
			grid.add_child(_cell(menus, _value(r, v), Color(0.1, 0.5, 0.2) if good else Color(0.8, 0.25, 0.2)))

	var tot_text: = _value(r, total)
	if str(r[0]) == "pot_all_pct" and GameData.stat_pct_soft(total) < total - 0.0005:
		tot_text += " → %+d%%" % roundi(GameData.stat_pct_soft(total) * 100.0)
	grid.add_child(_cell(menus, tot_text, Color(0.7, 0.42, 0.05), true))


static func _cell(menus: Menus, text: String, color: Color, bold: = false, right: = true) -> Label:
	var l: Label = menus._ro_text(text, 12, color, bold)

	l.text = text
	if right:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func _value(row: Array, v: float) -> String:
	if bool(row[2]):

		if str(row[0]) in ["haste", "free_haste", "full_haste"]:
			return "-%d%%" % roundi(v * 100.0)


		var p: = v * 100.0
		return "%+d%%" % roundi(p) if absf(p - roundf(p)) < 0.05 else "%+.1f%%" % p

	if str(row[0]) == "free_sweep":
		return "%+.1f m" % v

	return "%+d" % roundi(v) if absf(v) >= 10.0 or absf(v - roundf(v)) < 0.05 else "%+.1f" % v





static func open(menus: Menus, sources: Array, then: = Callable(), cid: = "") -> void :
	var w: Dictionary = menus._float_window(TranslationServer.translate("Resumen de bonos"), then, 0.8)


	var sheet: = PanelContainer.new()
	var paper: = StyleBoxFlat.new()
	paper.bg_color = Color(0.96, 0.97, 1.0)
	paper.set_content_margin_all(8)
	paper.set_corner_radius_all(4)
	sheet.add_theme_stylebox_override("panel", paper)
	(w.body as Control).add_child(sheet)
	var body: = VBoxContainer.new()
	body.add_theme_constant_override("separation", 6)
	sheet.add_child(body)


	for s in sources:
		var hs: Dictionary = s[2] if (s as Array).size() > 2 and s[2] is Dictionary else {}
		if int(hs.get("graded", 0)) <= 0:
			continue
		var hl: Array = menus._harmony_lines(hs)
		var hlab: Label = menus._ro_text(str(hl[0]) + ("  ·  " + str(hl[1]) if str(hl[1]) != "" else ""), UiKit.text_size(12, 1.15), hl[2], true)
		hlab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hlab.custom_minimum_size.x = 320
		body.add_child(hlab)
	var cols: Array = sources.filter( func(s): return ROWS.any( func(r): return absf(float((s[1] as Dictionary).get(r[0], 0.0))) >= 0.0005))
	var rows: Array = ROWS.filter( func(r): return cols.any( func(s): return absf(float((s[1] as Dictionary).get(r[0], 0.0))) >= 0.0005))
	var notes_box: VBoxContainer = body
	if rows.is_empty():
		var none: Label = menus._ro_text(TranslationServer.translate("Tu equipo, tus cartas y tus platos aún no dan bonos."), 12, Color(0.27, 0.29, 0.37))
		none.custom_minimum_size.x = 320
		body.add_child(none)
	else:
		var grid: = GridContainer.new()
		grid.columns = cols.size() + 2
		grid.add_theme_constant_override("h_separation", 16)
		grid.add_theme_constant_override("v_separation", 5)


		var scroll: = ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED



		var inner: = VBoxContainer.new()
		inner.add_theme_constant_override("separation", 6)
		inner.add_child(grid)
		scroll.add_child(inner)
		body.add_child(scroll)
		notes_box = inner


		var fit: = func():
			if not is_instance_valid(scroll):
				return
			var wide: = grid.get_combined_minimum_size().x
			for c in inner.get_children():
				if c is Label:
					(c as Label).custom_minimum_size.x = maxf(320.0, wide)
			var room: = menus.get_viewport().get_visible_rect().size.y - 240.0
			scroll.custom_minimum_size.y = minf(inner.get_combined_minimum_size().y, maxf(160.0, room))
			scroll.custom_minimum_size.x = wide + 12.0
		scroll.custom_minimum_size.y = 160.0
		inner.minimum_size_changed.connect(fit)
		fit.call_deferred()
		var head: = Color(0.12, 0.25, 0.75)
		grid.add_child(_cell(menus, "", head, true, false))
		for s in cols:
			grid.add_child(_cell(menus, str(s[0]), head, true))
		grid.add_child(_cell(menus, TranslationServer.translate("Total"), Color(0.7, 0.42, 0.05), true))
		for g in grouped(rows):

			if str(g[0]) != "":
				var title: = _cell(menus, str(g[0]), Color(0.3, 0.42, 0.78), true, false)
				title.add_theme_font_size_override("font_size", 11)
				grid.add_child(title)
				for i in cols.size() + 1:
					grid.add_child(Control.new())
			for r in g[1]:
				_row_into(menus, grid, cols, r)
	var note: Label = menus._ro_text(TranslationServer.translate("Tus atributos, tus habilidades y lo que ganes durante la partida suman aparte.")
		+ (" " + TranslationServer.translate("Para el total con tus atributos y pasivas, abre «Estado al empezar».") if cid != "" else "")
		+ ("""
""" + TranslationServer.translate("Los % de atributos se suman y multiplican ese atributo. Las líneas de Potencial de % a todos los atributos y los despertares ★5 de cartas con esa línea cuentan juntos como máximo 60%; el Einherjar, las piezas y el resto de las cartas suman encima.")
			if rows.any( func(r): return str(r[0]).ends_with("_pct") and str(r[0]) != "max_hp_pct" and str(r[0]) != "def_pct") else ""), 10, Color(0.28, 0.3, 0.4))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 320
	notes_box.add_child(note)



	var said: = []
	for k in ["burn_power", "burn_time", "bleed_power", "bleed_dmg", "count", "regen", "poison_hit", "status_vuln", 
			"free_skill_dmg", "free_haste", "free_area", "free_basic_dmg", "free_crit", "free_targets", "free_sweep", 
			"full_skill_dmg", "full_haste", "full_taken", "veng_dmg", "ill_dmg", "far_dmg", "close_cut", "near_dmg", "far_cut"]:
		if not rows.any( func(r): return str(r[0]) == k):
			continue
		var help_k: = _row_help(k)
		if said.has(help_k):
			continue
		said.append(help_k)
		var hl: Label = menus._ro_text("· " + help_k, 10, Color(0.28, 0.3, 0.4))
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hl.custom_minimum_size.x = 320
		notes_box.add_child(hl)
	var foot: = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	body.add_child(foot)
	if cid != "" and menus.has_method("show_start_stats"):
		foot.add_child(menus._ro_button(TranslationServer.translate("Estado al empezar"), func(): menus.show_start_stats(cid)))
	var close: Button = menus._ro_button(TranslationServer.translate("Cerrar"), w.shut)
	foot.add_child(close)
	menus._float_show(w, close)
