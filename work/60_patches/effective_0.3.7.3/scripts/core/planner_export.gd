extends Node















const BuildCard: = preload("res://scripts/core/build_card.gd")
const BonusSummary: = preload("res://scripts/ui/bonus_summary.gd")
const Potential: = preload("res://scripts/core/potential.gd")
const LANGS: = ["es", "en", "pt", "ru", "de", "fr", "zh_TW", "th", "ja"]

const CHECKS: = 60

var world: World
var bc
var menus
var out_dir: = ""


func run(w: World, args: Array) -> void :
	world = w
	await get_tree().create_timer(1.5, true, false, true).timeout
	var out: = str(args[args.find("--planner-export") + 1]) if args.find("--planner-export") + 1 < args.size() else "user://planner"
	DirAccess.make_dir_recursive_absolute(out)
	out_dir = out
	bc = BuildCard.new()
	menus = world.menus
	Save.data["card_stars"] = {}
	var core: = _core()
	core["check"] = _checks()
	_write(out + "/core.json", core)
	var was: = TranslationServer.get_locale()
	for lang in LANGS:
		TranslationServer.set_locale(lang)
		_write(out + "/text.%s.json" % ("zh" if lang == "zh_TW" else lang), _text())
	TranslationServer.set_locale(was)
	print("PLANNER export done: %s" % out)
	get_tree().quit()


func _write(path: String, data) -> void :
	var f: = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()





static func _f(d) -> Dictionary:
	var out: = {}
	if d is Dictionary:
		for k in d:
			if d[k] is float or d[k] is int:
				out[str(k)] = float(d[k])
	return out


func _icon_of(tex) -> String:
	return bc._icon(tex)


func _core() -> Dictionary:
	var c: = {"ver": str(Updater.version)}
	var tiers: = []
	for t in GameData.ITEM_TIERS:
		tiers.append(float(t.mult))
	c["k"] = {"max_skills": GameData.MAX_SKILLS, "max_passives": GameData.MAX_PASSIVES, "max_pacts": GameData.MAX_PACTS, 
		"max_refine": GameData.MAX_REFINE, "album": GameData.BASE_CARD_SLOTS + int(GameData.UPGRADES.card_slot.max), "dishes": GameData.CHEF_MAX_LEVEL, 
		"two_hand": GameData.TWO_HANDED_BONUS, "tiers": tiers, "refine_step": GameData.REFINE_STAT_STEP, "refine_slow": _f(GameData.REFINE_SLOW_GROWTH), 
		"refine_over": GameData.REFINE_OVER_DMG, "hel_mult": GameData.HEL_WINGS_MULT, "hel_keep": GameData.HEL_WINGS_KEEP, 
		"wgrades": GameData.WEAPON_GRADES.map( func(g): return float((g as Dictionary).get("dmg", 0.0))), 
		"grade_names": GameData.WEAPON_GRADES.map( func(g): return str((g as Dictionary).get("name", ""))), 
		"grade_colors": GameData.WEAPON_GRADES.map( func(g): return bc._hex(g.color) if (g as Dictionary).has("color") else ""), 
		"ggrades": GameData.GEAR_GRADES, "harmony_slots": GameData.HARMONY_SLOTS, "harmony_min": GameData.HARMONY_MIN_PIECES, 
		"harmony_share": GameData.HARMONY_SHARE, "star_mult": GameData.CARD_STAR_MULT, "star_fixed": GameData.CARD_STAR_FIXED, 
		"star_max": GameData.CARD_STAR_MAX, "stat_pct_cap": GameData.STAT_PCT_CAP, "pot_tiers": GameData.POTENTIAL_TIERS.size(), 
		"pot_lines": Potential.LINES, "socket_extra": GameData.SOCKET_MAX_EXTRA, "socket_legendary": GameData.SOCKET_MAX_LEGENDARY, 
		"offhand": GameData.OFFHAND_SHARE, "akimbo": GameData.AKIMBO_SHARE, "shield_classes": GameData.SHIELD_CLASSES, 
		"shield_jobs": GameData.SHIELD_JOBS, "dual_jobs": GameData.DUAL_JOBS, "akimbo_jobs": GameData.AKIMBO_JOBS, 
		"akimbo_kinds": GameData.AKIMBO_KINDS, "offhand_kinds": GameData.OFFHAND_KINDS, "grade_min_refine": GameData.GRADE_MIN_REFINE, 
		"max_skill_level": GameData.MAX_SKILL_LEVEL, "mastery_at": GameData.MASTERY_AT, "mastery_dmg": GameData.MASTERY_DMG, 
		"mastery_colors": GameData.MASTERY_COLORS.map( func(x): return bc._hex(x)), 
		"ol_step": GameData.OVERLEVEL_STEP, "ol_full": GameData.OVERLEVEL_FULL, "ol_half": GameData.OVERLEVEL_HALF, 
		"ol_fields": GameData.OVERLEVEL_FIELDS, "ol_never": GameData.OVERLEVEL_NEVER, "ol_shrink": GameData.OVERLEVEL_SHRINK, 
		"ol_dmg_k": GameData.OVERLEVEL_DMG_K, "ol_buff_k": GameData.OVERLEVEL_BUFF_K, "buff_v2": GameData.buff_v2(), 
		"mult_fields": menus.MULT_FIELDS, "cleave_dmg": GameData.AGI_CLEAVE_DMG, "stat_per_pick": GameData.RO_STAT_PER_PICK, 
		"slots": menus.LOADOUT_ORDER, "colors": {"legendary": bc._hex(HoverCard.rim(GameData.LEGENDARY_COLOR)), "unique": bc._hex(HoverCard.rim(GameData.UNIQUE_COLOR)), 
			"wings": bc._hex(HoverCard.rim(GameData.WINGS_COLOR)), "hel": bc._hex(HoverCard.rim(GameData.HEL_WINGS_COLOR)), 
			"tiers": GameData.ITEM_TIERS.map( func(t): return bc._hex(HoverCard.rim(t.color))), 
			"tier_ink": GameData.ITEM_TIERS.map( func(t): return bc._ink(t.color))}}

	c["rows"] = BonusSummary.ROWS.map( func(r): return [str(r[0]), bool(r[2])])
	c["effect_rows"] = BonusSummary.EFFECT_ROWS
	c["slot_kind"] = {}
	for k in menus.LOADOUT_ORDER:
		c.slot_kind[k] = Equipment.slot_kind(k)
	c["items"] = _items()
	c["cards"] = _cards()
	c["sets"] = {}
	for sid in GameData.SETS:
		var st: Dictionary = GameData.SETS[sid]
		c.sets[sid] = {"items": st.get("items", []), "cards": st.get("cards", []), "more": st.get("more", []), 
			"mods": _f(st.get("mods", {})), "fx": _f(BonusSummary._shown(st.get("effects", {}))), 
			"full_mods": _f(st.get("full_mods", {})), "full_fx": _f(BonusSummary._shown(st.get("full_effects", {})))}
	c["pacts"] = {}
	for id in GameData.PACTS:
		var d: Dictionary = GameData.PACTS[id]
		c.pacts[id] = {"ic": _icon_of(UiKit.skill_icon(str(d.icon))), "tab": str(d.get("tab", "")), "unlock": int(d.get("unlock", 0)), 
			"mods": _f(d.get("mods", {})), "fx": _f(BonusSummary._shown(d.get("effects", {})))}
	c["pact_tabs"] = GameData.PACT_TABS.map( func(t): return str(t.id))
	c["pets"] = {}
	for id in GameData.PETS:
		var d: Dictionary = GameData.PETS[id]


		var ic: String = bc._file_icon("item_icons", str(d.get("tame", "")))
		var tex: Texture2D = menus._pet_tex(id)
		if tex != null:
			DirAccess.make_dir_recursive_absolute(out_dir + "/pets")
			tex.get_image().save_png(out_dir + "/pets/%s.png" % id)
			ic = "pets/" + id
		c.pets[id] = {"ic": ic, "mods": _f(d.get("mods", {})), "fx": _f(BonusSummary._shown(d.get("effects", {})))}
	c["dishes"] = {}
	for id in GameData.RECIPES:
		var d: Dictionary = GameData.RECIPES[id]
		c.dishes[id] = {"ic": bc._file_icon("item_icons", str(d.get("icon", ""))), "mods": _f(d.get("mods", {})), "fx": _f(BonusSummary._shown(d.get("effects", {})))}
	c["kafra"] = {}
	for id in GameData.UPGRADES:
		var d: Dictionary = GameData.UPGRADES[id]
		var m: = _f(d.get("mods", {}))
		if m.is_empty():
			continue
		c.kafra[id] = {"max": int(d.max), "mods": m, "ic": _icon_of(menus._upgrade_icon(id, d))}
	c["pot"] = {}
	for k in GameData.POTENTIAL_LINES:
		var d: Dictionary = GameData.POTENTIAL_LINES[k]
		c.pot[k] = {"mod": str(d.get("mod", "")), "fx": d.get("fx", []), "vals": d.vals}
	c["traits"] = {}
	for id in GameData.PURPLE_TRAITS:
		c.traits[id] = {"fx": [_f(GameData.trait_fx(id, 1)), _f(GameData.trait_fx(id, 2)), _f(GameData.trait_fx(id, 3))]}
	c["wing_fx"] = []
	for r in 31:
		c.wing_fx.append(_f(GameData.wing_fx(r)))
	c["classes"] = _classes()
	c["skills"] = _skills()
	c["plag"] = []
	for b in GameData.PLAGIARISM:
		var v = GameData.PLAGIARISM[b]
		for s in (v if v is Array else [v]):
			if GameData.SKILLS.has(str(s)) and not c.plag.has(str(s)):
				c.plag.append(str(s))


	c["plag_sup"] = c.plag.filter( func(id): return GameData.plag_support(str(id)))
	c["plag_any"] = GameData.PLAGIARISM_ANY
	c["plag_rogue"] = GameData.PLAGIARISM_ROGUE_EACH
	c["plag_rule_jobs"] = GameData.PLAG_RULE_JOBS
	c["rules"] = {}
	for key in GameData.CLASS_RULES:
		c.rules[key] = {"ic": _icon_of(HoverCard.rule_icon(key)), "always": bool(GameData.CLASS_RULES[key].get("always", false))}
	c["rule_of"] = GameData.CLASS_RULE_OF
	c["sn_rules"] = GameData.SN_RULE_PICKS
	c["stats"] = GameData.STATS.keys()
	c["max_stat"] = GameData.MAX_STAT
	return c


func _items() -> Dictionary:
	var out: = {}
	for id in GameData.ITEMS:
		var d: Dictionary = GameData.ITEMS[id]
		var slot: = str(d.get("slot", ""))
		if slot == "":
			continue
		var it: = Equipment.make(id, 0)
		var e: = {"s": slot, "ic": _icon_of(menus._item_icon(str(d.get("icon", id)))), "mods": _f(d.get("mods", {})), "ref": _f(d.get("refine", {})), 
			"refinable": d.has("refine"), "fx": _f(BonusSummary._shown(d.get("effects", {}))), "safe": Equipment.refine_safe(it)}
		for flag in ["legendary", "unique", "wings", "fixed", "face", "purple", "offhand_full", "left_only"]:
			if d.get(flag, false):
				e[flag] = true
		if d.has("fixed_slots"):
			e["fs"] = int(d.fixed_slots)
		if d.has("rank"):
			e["rank"] = int(d.rank)
		if d.has("class"):
			e["cls"] = str(d. class )
		if d.has("soul_of"):
			e["soul_of"] = str(d.soul_of)
			e["fx"] = _f(BonusSummary._shown(GameData.ITEMS.get(str(d.soul_of), {}).get("effects", {})))
		if slot == "weapon":
			e["kind"] = GameData.weapon_kind(id)
			e["two"] = GameData.two_handed(id)
			e["dagger"] = str(d.get("weapon_type", "")) == "dagger"
			var users: = []
			for cid in GameData.CLASSES:
				for job in [""] + _jobs_of(cid):
					if GameData.weapon_allowed(cid, job, id):
						users.append(cid + "/" + job)
			e["users"] = users
			if d.has("book"):
				e["book"] = str(d.book)
		if Equipment.can_trait(Equipment.make(id, 3)):
			e["trait_ok"] = true
		var sets: = []
		for sid in GameData.SETS:
			if GameData.set_pieces(sid).has(id):
				sets.append(sid)
		if not sets.is_empty():
			e["sets"] = sets
		out[id] = e
	return out


func _jobs_of(cid: String) -> Array:
	var out: = []
	for path in GameData.job_paths(cid):
		for job in [path, path.get("trans", {})]:
			if not (job as Dictionary).is_empty():
				out.append(str(job.id))
	return out


func _cards() -> Dictionary:
	var out: = {}
	for id in GameData.CARDS:
		var d: Dictionary = GameData.CARDS[id]
		out[id] = {"t": str(d.get("type", "")), "mods": _f(d.get("mods", {})), "fx": _f(BonusSummary._shown(d.get("effects", {}))), 
			"aw_mods": _f(GameData.card_awaken_mods(id, GameData.CARD_STAR_MAX)), "aw_fx": _f(BonusSummary._shown(GameData.card_awaken_fx(id, GameData.CARD_STAR_MAX))), 
			"mvp": GameData.is_mvp_card(id), "ic": _icon_of(RoAssets.card_art(id)), "tier": GameData.card_tier(id)}
	return out


func _classes() -> Dictionary:
	var out: = {}
	for cid in GameData.CLASSES:
		var d: Dictionary = GameData.CLASSES[cid]
		var jobs: = []
		for path in GameData.job_paths(cid):
			var j: = {"id": str(path.id), "ic": _icon_of(menus._friend_job_icon(cid, str(path.id))), "skills": path.get("skills", []), "passives": path.get("passives", [])}
			if (path.get("trans", {}) as Dictionary).size() > 0:
				var t: Dictionary = path.trans
				j["trans"] = {"id": str(t.id), "ic": _icon_of(menus._friend_job_icon(cid, str(t.id))), "skills": t.get("skills", []), "passives": t.get("passives", [])}
			jobs.append(j)
		out[cid] = {"ic": _icon_of(menus._friend_job_icon(cid, "")), "color": bc._hex(d.get("color", Color.WHITE)), "skills": d.get("skills", []), 
			"passives": d.get("passives", []), "jobs": jobs, "weapon": Equipment.new(cid).class_weapon(), "stats": d.get("stats", {})}
	return out




func _skills() -> Dictionary:
	var out: = {}
	for id in GameData.SKILLS:
		var s: Dictionary = GameData.SKILLS[id]
		var e: = {"ic": _icon_of(UiKit.skill_icon(id)), "type": str(s.get("type", "")), "v": _f(s), "per": _f(s.get("per_level", {})), 
			"cap": GameData.skill_cap(id), "pas": Player.is_passive(id), "sup": Player.is_support(id), "evo": bool(s.get("evolved", false))}
		for k in ["over_add"]:
			if s.has(k):
				e[k] = _f(s[k])
		for k in ["over_never", "bonus"]:
			if s.has(k):
				e[k] = s[k]
		for k in ["over_step", "over_dmg_step"]:
			if s.has(k):
				e[k] = float(s[k])
		if s.get("acid_grows", false):
			e["acid_grows"] = true
		if s.has("job_only"):
			e["job_only"] = s.job_only
		if GameData.evolves(id):
			e["to"] = str(GameData.EVOLUTIONS[id].to)
			e["evo_pas"] = GameData.evo_passives(id)
		out[id] = e
	return out




func _card(info: Dictionary) -> Dictionary:
	return bc._c(info)


func _text() -> Dictionary:
	var t: = {"lang": TranslationServer.get_locale()}
	var ui: = {}
	for w in ["Equipo", "Armonía", "Potencial", "Cartas", "Sets", "Platos", "Mascota", "Pactos", "Total", "Resumen de bonos", 
			"Tus atributos, tus habilidades y lo que ganes durante la partida suman aparte.", "Habilidad", "Pasiva", "Apoyo", "Evolución", 
			"Carta", "Pacto de Gray", "Plato de Klaws", "Única", "Legendaria", "Grado", "Refinado", "Rasgo", "Estrellas", "Nv %d", 
			"Los % de atributos se suman y multiplican ese atributo. Las líneas de Potencial de % a todos los atributos y los despertares ★5 de cartas con esa línea cuentan juntos como máximo 60%; el Einherjar, las piezas y el resto de las cartas suman encima.", 
			"Mano izquierda", "Alma", "Despertar a ★5: %s", "Despertar: %s", "Ranuras", "Vacío", "Ninguna coincide con la búsqueda.", 
			"Plagiarism", "Mejoras Kafra", "Regla única", "Atributos", "Habilidades", "Mascota", "Pactos", "Daño", "Recarga", "Área", "Cantidad", 
			"Común", "Poco común", "Raro", "Épico", "Legendario", "Único", "Mítico", "Potencial %s", "Todas las clases: ataque", "Todas las clases: apoyo"]:
		ui[w] = tr(w)
	t["ui"] = ui
	t["rows"] = {}
	t["row_help"] = {}
	for r in BonusSummary.ROWS:
		t.rows[str(r[0])] = TranslationServer.translate(str(r[1]))
		var h: = BonusSummary._row_help(str(r[0]))
		if h != "":
			t.row_help[str(r[0])] = h
	t["slots"] = {}
	for k in menus.LOADOUT_ORDER:
		t.slots[k] = menus._kafra_slot_name(k)
	t["stats"] = {}
	for k in GameData.STATS:
		var d: Dictionary = GameData.STATS[k]
		t.stats[k] = {"name": tr(str(d.name)), "full": tr(str(d.get("full", d.name))), "desc": tr(str(d.get("desc", "")))}
	t["grade_text"] = {}
	for kind in ["weapon"] + GameData.GEAR_GRADES.keys():
		var g: = []
		for i in GameData.WEAPON_GRADES.size():
			g.append(GameData.grade_text(kind, i))
		t.grade_text[kind] = g
	t["pot_tiers"] = []
	for i in GameData.POTENTIAL_TIERS.size():
		t.pot_tiers.append(Potential.tier_name(i + 1))
	t["pot"] = {}
	for k in GameData.POTENTIAL_LINES:
		t.pot[k] = tr(str(GameData.POTENTIAL_LINES[k].text))
	t["traits"] = {}
	for id in GameData.PURPLE_TRAITS:
		t.traits[id] = {"name": tr(str(GameData.PURPLE_TRAITS[id].name)), "text": [GameData.trait_text(id, 1), GameData.trait_text(id, 2), GameData.trait_text(id, 3)]}
	t["pact_tabs"] = {}
	for tab in GameData.PACT_TABS:
		t.pact_tabs[str(tab.id)] = {"name": tr(str(tab.name)), "desc": tr(str(tab.desc))}

	var fn: Array = menus._skill_field_names("heal")
	t["fields"] = fn[0]
	t["fields_heal"] = (menus._skill_field_names("heal")[0] as Dictionary).get("amount", "")
	t["fields_shield"] = (menus._skill_field_names("energy_coat")[0] as Dictionary).get("amount", "") if GameData.SKILLS.has("energy_coat") else ""
	t["pct_fields"] = fn[1]
	t["classes"] = {}
	for cid in GameData.CLASSES:
		var d: Dictionary = GameData.CLASSES[cid]
		var jobs: = {}
		for path in GameData.job_paths(cid):
			for job in [path, path.get("trans", {})]:
				if not (job as Dictionary).is_empty():
					jobs[str(job.id)] = {"name": tr(GameData.job_title(job, false)), "desc": tr(str(job.get("desc", "")))}
		t.classes[cid] = {"name": tr(str(d.name)), "desc": tr(str(d.get("desc", ""))), "jobs": jobs}
	t["rules"] = {}
	for key in GameData.CLASS_RULES:
		t.rules[key] = _card(HoverCard.rule_info(key))
	t["items"] = {}
	for id in GameData.ITEMS:
		var d: Dictionary = GameData.ITEMS[id]
		if str(d.get("slot", "")) == "":
			continue
		var it: = Equipment.make(id, 0 if d.get("legendary", false) or d.get("unique", false) or d.get("fixed", false) else 3)
		var info: Dictionary = menus._item_hover(it)



		var rest: = {}
		var mods: = Equipment.item_mods(it, false)
		for k in mods:
			if not menus._MOD_ROWS.has(k):
				rest[k] = mods[k]
		var rest_text: String = menus._mods_text(rest)
		info.erase("lines")
		info.erase("extra")
		info["foot"] = (info.get("foot", []) as Array).filter( func(f): return str(f[0]) != rest_text)
		var card: = _card(info)
		card["name"] = tr(str(d.name))
		t.items[id] = card
	t["cards"] = {}
	for id in GameData.CARDS:
		var card: = _card(menus._card_hover(id))
		card["aw"] = GameData.card_awaken_text(id)
		t.cards[id] = card
	t["sets"] = {}
	for sid in GameData.SETS:
		var st: Dictionary = GameData.SETS[sid]
		t.sets[sid] = {"name": tr(str(st.name)), "build": tr(str(st.get("build", ""))), "desc": tr(str(st.get("desc", ""))), "desc4": tr(str(st.get("full_desc", "")))}
	t["skills"] = {}
	for id in GameData.SKILLS:
		var s: Dictionary = GameData.SKILLS[id]
		var passive: = Player.is_passive(id)
		var evolved: bool = s.get("evolved", false)
		var col: Color = GameData.LEGENDARY_COLOR if evolved else (Color(0.55, 0.75, 1.0) if passive else s.get("color", Color(0.95, 0.8, 0.4)))
		var tag: = tr("Evolución") if evolved else (tr("Pasiva") if passive else (tr("Apoyo") if Player.is_support(id) else tr("Habilidad")))
		var el: = str(s.get("element", "")) if GameData.skill_has_element(id) else ""
		var foot: = []
		if GameData.evolves(id):
			var pas: Array = GameData.evo_passives(id).map( func(k): return tr(str(GameData.SKILLS[k].name)))
			var evo: String = tr("Evoluciona a %s: Nv 5 %s  ·  pasiva %s %s") % [tr(str(GameData.SKILLS[GameData.EVOLUTIONS[id].to].name)), "", " / ".join(pas), ""]
			while evo.contains("   "):
				evo = evo.replace("   ", "  ")
			foot.append([evo.strip_edges(), Color(1.0, 0.8, 0.4)])
		var info: = {"icon": UiKit.skill_icon(id), "title": tr(str(s.name)), "color": col, "tag": tag, 
			"chips": HoverCard.skill_chips(id, GameData.support_scaling(id) if not s.has("damage") else "", el), "desc": menus._skill_desc(id, true), "foot": foot}
		t.skills[id] = _card(info)
	t["pacts"] = {}
	for id in GameData.PACTS:
		var d: Dictionary = GameData.PACTS[id]
		t.pacts[id] = _card({"icon": UiKit.skill_icon(str(d.icon)), "title": tr(str(d.name)), "color": Color(0.9, 0.3, 0.32), 
			"tag": tr("Pacto de Gray"), "desc": tr(str(d.desc))})
	t["pets"] = {}
	for id in GameData.PETS:
		var d: Dictionary = GameData.PETS[id]
		t.pets[id] = {"title": tr(str(d.name)), "tag": tr("Mascota"), "icon": bc._file_icon("item_icons", str(d.get("tame", ""))), 
			"rim": "#b0507a", "ink": "#7a2a50", "desc": tr(str(d.get("desc", "")))}
	t["dishes"] = {}
	for id in GameData.RECIPES:
		var r: Dictionary = GameData.RECIPES[id]
		t.dishes[id] = _card({"icon": world.hud._dish_icon(str(r.icon)), "title": tr(str(r.name)), "color": Color(1.0, 0.8, 0.35), 
			"tag": tr("Plato de Klaws"), "desc": tr(str(r.desc))})
	t["kafra"] = {}
	for id in GameData.UPGRADES:
		var d: Dictionary = GameData.UPGRADES[id]
		t.kafra[id] = {"name": tr(str(d.name)), "desc": tr(str(d.desc))}
	return t







func _checks() -> Array:
	seed(4242)
	var out: = []
	var by_slot: = {}
	for id in GameData.ITEMS:
		var k: = str(GameData.ITEMS[id].get("slot", ""))
		if k == "" or id == "fists":
			continue
		if not by_slot.has(k):
			by_slot[k] = []
		by_slot[k].append(id)
	var card_ids: Array = GameData.CARDS.keys()
	var pot_keys: Array = GameData.POTENTIAL_LINES.keys()
	var trait_ids: Array = GameData.PURPLE_TRAITS.keys()
	var classes: Array = GameData.CLASSES.keys()
	for n in CHECKS:
		var cid: String = classes[randi() % classes.size()]
		var jobs: = [""] + _jobs_of(cid)
		var job: String = jobs[randi() % jobs.size()]
		var eq: = Equipment.new(cid)
		eq.job_id = job
		eq.reborn = true
		var gear: = {}
		for key in menus.LOADOUT_ORDER:
			var kind: = Equipment.slot_kind(key)
			if key == "shield" and randf() < 0.3 and job in GameData.DUAL_JOBS:
				kind = "weapon"
			var pool: Array = by_slot.get(kind, [])
			if pool.is_empty() or randf() < 0.15:
				eq.slots[key] = null
				continue
			var id: String = pool[randi() % pool.size()]
			var d: Dictionary = GameData.ITEMS[id]
			var tier: = int(d.get("fixed_slots", randi() % 4))
			var it: = Equipment.make(id, tier)
			it["refine"] = randi() % 11 if d.has("refine") else 0
			if Equipment.gradable_kind(Equipment.item_type(it)) and randf() < 0.5:
				it["grade"] = 1 + randi() % (GameData.WEAPON_GRADES.size() - 1)
			if randf() < 0.3:
				it["extra_slots"] = 1
			if d.get("wings", false) and randf() < 0.3:
				it["hel"] = true
			var room: = Equipment.sockets(it)
			var cards: = []
			var tries: = 0
			while cards.size() < room and tries < 200:
				tries += 1
				var c: String = card_ids[randi() % card_ids.size()]
				if Equipment.card_fits(it, c):
					cards.append(c)
			it["cards"] = cards
			if randf() < 0.5 and not Equipment.is_soul(it):
				var lines: = []
				for i in Potential.LINES:
					var l: = {"k": pot_keys[randi() % pot_keys.size()], "t": 1 + randi() % GameData.POTENTIAL_TIERS.size()}
					if randf() < 0.3:
						l["p"] = true
					lines.append(l)
				it["pot"] = {"tier": 1 + randi() % GameData.POTENTIAL_TIERS.size(), "lines": lines}
			if Equipment.can_trait(it) and randf() < 0.6:
				it["trait"] = trait_ids[randi() % trait_ids.size()]
			eq.slots[key] = it
			gear[key] = _plan_piece(it)
		var album: = []
		for i in GameData.BASE_CARD_SLOTS + int(GameData.UPGRADES.card_slot.max):
			album.append(card_ids[randi() % card_ids.size()])
		var stars: = {}
		for c in card_ids:
			if randf() < 0.15:
				stars[c] = randi() % (GameData.CARD_STAR_MAX + 1)
		Save.data["card_stars"] = stars
		var dishes: = []
		for i in GameData.CHEF_MAX_LEVEL:
			dishes.append(GameData.RECIPES.keys()[randi() % GameData.RECIPES.size()])
		var pet: String = GameData.PETS.keys()[randi() % GameData.PETS.size()]
		var pacts: = []
		for i in GameData.MAX_PACTS:
			pacts.append(GameData.PACTS.keys()[randi() % GameData.PACTS.size()])
		var kafra: = {}
		var meta: = {}
		for id in GameData.UPGRADES:
			var m: Dictionary = GameData.UPGRADES[id].mods
			if m.is_empty() or randf() < 0.3:
				continue
			var lv: = randi() % (int(GameData.UPGRADES[id].max) + 1)
			kafra[id] = lv
			for k in m:
				meta[k] = float(meta.get(k, 0.0)) + float(m[k]) * lv
		var src: Array = BonusSummary._sources(eq, album, dishes, pet, pacts, meta)
		var expect: = []
		for s in src:


			if str(s[0]) == TranslationServer.translate("Einherjar"):
				continue
			expect.append(_f(s[1]))
		out.append({"build": {"c": cid, "j": job, "g": gear, "a": album, "st": stars, "d": dishes, "pe": pet, "pa": pacts, "k": kafra}, 
			"expect": expect, "harmony": Equipment.harmony_of(eq.slots), "sets": eq.active_sets(eq.socketed_cards() + album)})
	Save.data["card_stars"] = {}

	var sv: = []
	var ids: Array = GameData.SKILLS.keys()
	for n in 400:
		var id: String = ids[randi() % ids.size()]
		var s: Dictionary = GameData.SKILLS[id]
		var fields: Array = (s.get("per_level", {}) as Dictionary).keys() + ["damage", "cooldown", "area", "duration", "amount"]
		var f: String = fields[randi() % fields.size()]
		if not s.has(f):
			continue
		var lv: = 1 + randi() % 320
		sv.append([id, f, lv, GameData.skill_value(id, f, lv)])
	out.append({"skill_values": sv})
	return out



static func _plan_piece(it: Dictionary) -> Dictionary:
	var p: = {"id": str(it.id), "t": int(it.slots), "r": int(it.get("refine", 0))}
	if int(it.get("grade", 0)) > 0:
		p["gr"] = int(it.grade)
	if int(it.get("extra_slots", 0)) > 0:
		p["x"] = int(it.extra_slots)
	if not (it.get("cards", []) as Array).is_empty():
		p["c"] = it.cards
	if it.has("pot"):
		p["p"] = (it.pot.lines as Array).map( func(l): return [str(l.k), int(l.t), 1 if l.get("p", false) else 0])
		p["pt"] = int(it.pot.tier)
	if it.has("trait"):
		p["tr"] = str(it. trait )
	if it.get("hel", false):
		p["hel"] = 1
	return p
