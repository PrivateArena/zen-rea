class_name Player
extends Node3D

# [MOD] Ceiling for "Mechanics" damage - the damage-report row that groups every pierce hit with no
# enemy behind it (hell rain, meteors, heralds, shadow-MVP mechanics, storm, Niflheim fog, Marca del
# Apocalipsis, corrupt burst, tower hazards). Those hits scale with OUR max HP and skip armour, VIT,
# Guard at full rate and the "Aguanta" one-hit save, so at ~1M HP a meteor landed 514k (0.18 pct x 3.0
# stillness stack). See work/60_patches/PATCH_SYSTEM.md §7/§11.
const MOD_MECH_PCT_CAP: = 0.15
# hits bigger than 4x max HP are the game's own executions (main.gd tour/debug kills use 1e9..1e12)
const MOD_MECH_EXECUTE_OVER: = 4.0
static var mod_mech_hits: = 0
static var mod_mech_capped: = 0
static var mod_mech_saved: = 0.0
static var mod_mech_worst: = 0.0
# [MOD] Level-up rarity weights AT 0 LUCK, replacing GameData.CHOICE_RARITY w = [70, 22, 7, 1] (sum
# 100 -> a Legendaria offer is 1.0% at 0 luck, 2.7% at the shipped luck ceiling). Probabilities are
# w[i]/sum(w), so these give 52% / 27% / 15% / 6.0% = 6x the shipped legendary rate. steps (levels
# granted) and the all_stats bonus still come from the shipped table.
const MOD_CHOICE_W: = [52.0, 27.0, 15.0, 6.0]
# [MOD] ...and the profile at the TOP of the luck ramp: the two arrays are blended linearly in
# eff_stat("luk"), so luck carries Común 52% -> 0.01% and Rara 27% -> 20%, and the remaining 79.995%
# splits 47.495% Épica / 32.495% Legendaria (one Legendaria offer every ~3.1; retune by moving rows).
# MOD_CHOICE_LUK_MAX 42.0 is the shipped saturation point (shipped cap (70-20)/CHOICE_LUK_SHIFT 1.2 =
# 41.7), so the same luck that used to max out the vanilla shift now completes the whole ramp; past it
# the profile is fixed. eff_stat 42 == a real LUK of 74 (MAX_STAT 10, then OVERSTAT_EFF 0.5).
const MOD_CHOICE_LUK_MAX: = 42.0
const MOD_CHOICE_W_MAX: = [0.01, 20.0, 47.495, 32.495]
static var mod_choice_n: = [0, 0, 0, 0]
static var mod_choice_rolls: = 0
# [MOD] Flat run-XP multiplier. Every point of run XP enters through add_xp below (kill gems, co-op
# shares, tower, net pickups), so this is the one global knob. The curve is need(L) =
# int((4+5(L-1)+1.2(L-1)^1.6)(1+(L-1)/40)) ~ L^2.6, so XP^0.29 = level: x1.5 XP is ~+56 levels at
# the Lv 443 / 40-minute mark (35.3M -> 53.0M XP), not +50%. It also raises Class Lv, because Class
# EXP is roundi(xp_gained), which this feeds. See PATCH_SYSTEM.md §14.
const MOD_XP_MULT: = 1.5
const MOD_TAG: = "mod-v47 on 0.3.7.6 caps: clock=3.0 tower_floor=90 trap_pct=0.10 mechanics_pct=0.15 choice_w=[52,27,15,6]@luk42->[0.01,20,47.5,32.5] xp=1.5 crumb=1.25 crumb_sites=2 pot_up=[30,18] pot_same=0.85 perfect=0.80 pot_junk=[def,heal,broken,stagger,hp,haste,mech]@0.2 refine=x2 grade=[1,1.15,1.5,2,2.6] altar_bucket=[good12,mid3,bad0.05] altar_bad_max=1 altar_script=[thor,emp,emp,emp,thor,thor] karma_baldur=0.5 gacha_odds=[40,30,15,10,5] event_w=emperium9 emp_every=9 emp_grow=1.4 emp_time=15 emp_prizes=[5,7,9,12,16] mvp_card=2.4 morroc_spawn=2.0 power_w=[49,49,1,1] power_rate=1.0 wings=free+transfer+sell+reaward card_batch=1 card_stack=1 probe_ms=1000 drop_glow=1,max8 death_vanish=1,boss=0 altar_dist=[7,10]min=4.0 altar_crowd=0.85 altar_stack=0.9 focus_circle=on_me karma_altar=150 oath_null=[kyrie,wounds] altar_every=min kafra_dist=[7,10]"


signal leveled_up
signal died


const BOW_MUZZLE_UP: = Vector3(0, 1.15, 0)

const Einherjar = preload("res://scripts/core/einherjar.gd")

var ein_drop: = 0.0



var token_ready_at: = 0.0
const BOW_MUZZLE_AHEAD: = 0.75



var rebirth_aura: = false
var rebirth_looks: Array = []



var angel: = 0

var gold_trail: = false
const GOLD_TRAIL: = preload("res://scripts/ro/gold_trail.gd")
const ANGEL_AURA: = preload("res://scripts/ro/angel_aura.gd")


var core_rev: = 0



const CORE_HOT: = 1 << 32
var class_id: = "":
	set(v):
		class_id = v
		core_rev += 1
var def: = {}



var input: HeroInput = HeroInput.Local.new():
	set(v):
		var was_local: = input is HeroInput.Local
		input = v


		if was_local != (v is HeroInput.Local) and not def.is_empty() and not title_effect_ids().is_empty():
			recompute()

var profile: = {}


var _last_stick: = Vector2.ZERO

var skill_off: = {}


var blinking: = 0.0


var blink_home: = Vector3.INF


var blink_chains: = 0


var blink_cut: = false
var net_action: = -1

var net_speed: = 0.0
var slot: = 0:
	set(v):
		slot = v
		core_rev += 1
var downed: = false

var revive_t: = 0.0


var choosing: = false
var _choosing_sign: Node3D

var homun_node: Homunculus


var purse: = 0

var trap_hunt_until: = 0.0
var visual: RoVisual
var radius: = 0.4



func hp_free(v: float) -> void :
	_hp_free = true
	hp = v
	_hp_free = false



var heal_erode: = 1.0




var heal_cap: = 0.0
var _cap_now: = 0.0
var _heal_budget: = 0.0





var _regen_budget: = 0.0
var _regen_heal: = false
var _hp_free: = false
var hp: = 100.0:
	set(v):
		if v > hp and hp > 0.0 and not _hp_free and (heal_erode < 1.0 or _cap_now > 0.0):
			var gain: = (v - hp) * heal_erode
			if _cap_now > 0.0:
				if _regen_heal:
					gain = minf(gain, _regen_budget)
					_regen_budget -= gain
				else:
					var own: = minf(gain, _heal_budget)
					_heal_budget -= own
					var rest: = minf(gain - own, _regen_budget)
					_regen_budget -= rest
					gain = own + rest
			v = hp + gain
		hp = v
		_hp_seal = v * _seal_k + _seal_c
var max_hp: = 100.0:
	set(v):
		max_hp = v
		_max_seal = v * _seal_k + _seal_c



var tampered: = false

var falls: = 0
var _seal_k: = 1.0
var _seal_c: = 0.0
var _hp_seal: = 0.0
var _max_seal: = 0.0

func _reseal() -> void :
	_seal_k = randf_range(1.37, 3.91)
	_seal_c = randf_range(-9173.0, 9173.0)
	_hp_seal = hp * _seal_k + _seal_c
	_max_seal = max_hp * _seal_k + _seal_c


func _check_seal() -> void :
	if tampered:
		return
	var a: = hp * _seal_k + _seal_c
	var b: = max_hp * _seal_k + _seal_c
	if absf(a - _hp_seal) > 1e-06 * maxf(1.0, absf(a)) or absf(b - _max_seal) > 1e-06 * maxf(1.0, absf(b)):
		tampered = true
		push_warning("run marked: HP changed outside the game")




var shield: = 0.0:
	set(v):
		shield = minf(v, max_hp * GameData.SHIELD_CAP_HP) if max_hp > 0.0 else v


var shield_peak: = 0.0:
	set(v):
		shield_peak = minf(v, max_hp * GameData.SHIELD_CAP_HP) if max_hp > 0.0 else v

var _gryphon_at: = 0.0

var aegis_charges: = 0
var _aegis_at: = 0.0
var level: = 1:
	set(v):
		level = v
		core_rev += 1



		if not _late_look.is_empty() and not _late_shown and level >= int(_late_look.get("level", 1)):
			_show_late_look()


var _late_look: = {}
var _late_shown: = false






var _shown: = {}
var xp: = 0.0
var xp_need: = 5
var pending_levels: = 0



var level_bank: = 0
var pick_values: Array = []


var skills: = {}:
	set(v):
		skills = v
		core_rev += 1
var stats: = {"str": 0, "agi": 0, "vit": 0, "int": 0, "dex": 0, "luk": 0}
var cards: Array[String] = []

var album_cards: Array[String] = []

var job2: = {}

var job_path: = 0

var job_auto_skill: = ""


var spheres: = 0


var ov_stage: = 0
var ov_text: = ""

var coins: = 0
var _coin_nodes: Array[Sprite3D] = []


var _mirrors: Array[Sprite3D] = []
var _mirror_spin: = 0.0
var _cicada_t: = 99.0


var lg_mark: Enemy
var lg_mark_until: = 0.0
var lg_mark_fx: Node3D
var lg_bash_kills: = 0


var lg_fury: = 0:
	set(v):
		if v != lg_fury:
			lg_fury = v
			core_rev += CORE_HOT
var lg_fury_until: = 0.0


var lg_tetra: = {}
var lg_tetra_ready: = 0.0

var _combo_busy: = false


var _monk_live: = 0

var combo_charges: = 0
var combo_charge_at: = -9.0


var crush_mult: = 1.0
var crush_reach: = 1.0

var homun_type: = ""




var druid_shape: = ""

var homun_extra: Array = []



var forge: = 0
var forge_heat: = 0.0



var temper_el: = ""
var _temper_t: = 0.0
var mpt_power: = 0.0

var lex_hits: = 0


var charms: Array = []
var _charm_nodes: Array[Sprite3D] = []

var net_charms = null

var charm_copies: = 0



func charm_list() -> Array:
	return net_charms if net_charms != null else charms



func charm_max() -> int:
	return GameData.CHARM_MAX_EX if skills.has("mirror_image_x") else GameData.CHARM_MAX
var forge_hit_at: = 0
var _forge_aura: Node3D
var homun_extra_nodes: Array = []

var _hindsight_cd: = 0.0
var sphere_max: = 0:
	set(v):
		sphere_max = v
		core_rev += 1

var _sphere_hits: = 0.0
var _sphere_next: = 0.0



var fury_crit: = 0.0
var fury_crit_dmg: = 0.0
var fury_chain: = 0.0
var _fury_aura: Node3D
var _sphere_nodes: Array[Sprite3D] = []

var reborn: = false
var _view: = ""

var look: = {}

var appearance: = {}

var equipment: Equipment

var meta: = {}


var card_stars: = {}
var xp_mult: = 1.0
var loot_mult: = 1.0

var hard_loot: = 1.0



var card_mult: = 1.0

var basic_mult: = 1.0:
	set(v):
		basic_mult = v
		core_rev += 1



var skill_mult: = 1.0
var skill_mult_str: = 1.0
var skill_mult_int: = 1.0:
	set(v):
		skill_mult_int = v
		core_rev += 1

var _skill_base: = 1.0

var _skill_amp: = 1.0


var _skill_mult_cache: = {}

var proc_mult: = 1.0:
	set(v):
		proc_mult = v
		core_rev += 1

var hit_proc_mult: = 1.0




var proc_int_basic: = 0.0
var proc_int_hit: = 0.0


var proc_dmg_bonus: = 0.0

var pacts: Array = []:
	set(v):
		pacts = v
		core_rev += 1

var altar_mods: = {}




var hurt_at: = -99.0


var death_by: = {}


var fell: = false


var stored_uniques: Array = []

var _boom_at: = 0

var _heal_sum: = 0.0
var _hurt_sum: = 0.0
var _hurt_shown_at: = -100000
var _barrier_shown_at: = -100000


var host_max_hp: = 0.0




var run_taken: = 0.0
var run_healed: = 0.0



var karma_altars: Array = []

var _hp_warned: = false
var _heal_shown_at: = 0

var tower_power: = 0.0


var tower_mods: = {}



var toys: = {}
var fogged: = false:
	set(v):
		fogged = v
		core_rev += 1

var dishes: Array = []

var effects: = {}:
	set(v):
		effects = v
		core_rev += 1

var pet_id: = ""

var pet_skin: = ""


var pet2_id: = ""


var pet2_skin: = ""
var pet2_skill_t: = 4.5


var comp_ids: Array = []



var leal_pets: Array = []


var pet_shell_until: = -1.0

var pet_fetch: = true


var party_buffs: = {}

var shield_src: = ""

var pet_skill_t: = 3.0

var quiver: Array[String] = []
var arrow_id: = ""
var _sweat_cd: = 0.0


var _legend_cd: = {}


var tongue_charge: = 0.0
var _tongue_until: = 0.0
var _tongue_now: = 1.0
var stew_hp: = 0.0

var stew_kills: = 0


var root_kills: = 0
var root_hp: = 0.0


var hel_marks: = 0
var feathers: = 0
var thor_stacks: = 0:
	set(v):
		if v != thor_stacks:
			thor_stacks = v
			core_rev += CORE_HOT
var _thor_t: = 0.0


var gallop_bonus: = 0.0:
	set(v):
		if v != gallop_bonus:
			gallop_bonus = v
			core_rev += CORE_HOT
var _gallop_hold: = 0.0
var _gallop_fx: = 0.0
var active_sets: Array = []
var revives: = 0

var has_uniq: = false:
	set(v):
		has_uniq = v
		core_rev += 1
var uniq: = {}


var steel_guard: = 0.0

var steel_proc: = 0.0
var martyr_pct: = 0.0
var gospel: = {}

var provoke: = {}
var _block_heal_at: = -9.0
var _preserve_at: = -9.0
var _preserve_each: = {}
var _blitz_at: = -9.0
var _blitz_saved: = 0




var _proc_next: = {}



var _hit_power: = 1.0


var attack_serial: = 0
var _proc_saved: = {}

var _proc_gate: = {}
var proc_stack: = 1.0
var proc_bake: = 1.0


var kaiser_blast: = 0.0
var _survive_at: = -99.0


var rerolls: = 0
var banishes: = 0
var extra_choices: = 0


var oath_curse: = 0.0

var luck_mult: = 1.0

const MAX_EXTRA_CHOICES: = 1
var banished: Array[String] = []


var run_favs: Array[String] = []

var xp_gained: = 0.0

var pace_xp: = 1.0


var dmg_mult: = 1.0:
	set(v):
		dmg_mult = v
		core_rev += 1

var cd_mult: = 1.0

var def_pct: = 0.0
var _haste: = 0.0
var _agi_haste: = 0.0
var _grade_haste: = 0.0
var move_speed: = 4.0
var area_mult: = 1.0

var area_over: = 0.0

var spread_hits: = {}
var proj_mult: = 1.0
var crit: = 0.0:
	set(v):
		crit = v
		core_rev += 1

var crit_over: = 0.0

var ultra_crit: = false:
	set(v):
		ultra_crit = v
		core_rev += 1

var base_stats: = {}

var crit_dmg: = 1.5:
	set(v):
		crit_dmg = v
		core_rev += 1


var duration_mult: = 1.0

var duration_over: = 0.0

var curse: = 0.0


var doom: = false

var pride: = false


var grade_mech_cut: = 0.0

var chem_guard_cut: = 0.0
var grade_hit_cut: = 0.0


var harmony: = 0


const DOOM_TICK_MULT: = 3.0

var heal_mult: = 1.0

var vit_cut: = 0.0
var vit_heal: = 1.0

var support_mult: = 1.0

var pickup_area: = 1.0


var extra_count: = 0


var star_extra: = 0.0
var dodge: = 0.0


var flee_raw: = 0.0

var cloak_until: = -99.0

var perfect_dodge: = 0.0
var regen: = 0.0
var armor: = 0.0


const BASE_MAGNET: = 5.0
var magnet: = BASE_MAGNET


var _attack_timer: = 0.5

var procs: Array = []


var procs_hit: Array = []





var card_skill_procs: = {}

var hit_proc_skills: = {}
var _proc_hit_cd: = {}
var aspd_bonus: = 0.0

var facing: = Vector3(0, 0, 1)



var _stance_rest: = 0.0
var dash: = {}
var aura: = {}


var storm_eye: = {}

var _eye_status: = {}


var _focus: = {}
var mild_element: = ""

var _mild_t: = 0.0

var _aura_t: = 0.0
var _kaahi_cd: = 0.0

var _hunt_id: = 0
var _hunt_streak: = 0

var kick_streak: = 0

var soul_bonds: = 0
var _bond_nodes: Array[Sprite3D] = []

var _shield_stored: = 0.0
var _kick_until: = 0.0
var _union_shown: = false

var _shape_shown: = ""


var union_ext_left: = 0.0
var _attack_anim: = 0.0
var _attack_turn_lock: = 0.0
var _since_attack: = 10.0

var _in_combat: = false
var _moving: = false
var _invuln: = 0.0



const SKILL_GUARD_EVERY: = 2.0
var _skill_guard_t: = 0.0




var _skill_safe: = 0.0

var slip: = 0.0

var powers: = {}:
	set(v):
		powers = v
		core_rev += 1

var power_dex: = {}

var power_lv: = {}


var power_boost: = 0.0

var heat: = {}


var heat_base: = {}
var heat_level: = 0.0
var _heat_stage: = -1
var _heat_glow: Sprite3D


var _heat_still: = 0.0
var _heat_barrel: Sprite3D
var _heat_steamed: = false
var _heat_fx_t: = 0.0


var _heat_serial: = 0
var _heat_firing: = 0.0

var falcon: RoVisual
const FALCON_SPOT: = Vector3(-0.15, 3.8, 0.05)
var _falcon_away: = 0.0

var cart: Pushcart















const CART_RAM_DMG: = 60.0
const CART_RAM_PER: = 20.0
const CART_RAM_OVER_STEP: = 0.75
const CART_RAM_RADIUS: = 1.0
const CART_RAM_EVERY_MS: = 500
const CART_RAM_PUSH: = 4.0
const CART_RAM_MIN_SPEED: = 1.5
const CART_RAM_TICK: = 0.1
var _ram_t: = 0.0
var _ram_from: = Vector3.INF
var _vel: = Vector3.ZERO




func _init() -> void :
	_reseal()


	add_to_group(RoVisual.VIEW_GROUP)
	rotation.y = RoVisual.view_yaw


func setup(p_class: String, p_profile: = {}) -> void :
	class_id = p_class
	def = GameData.CLASSES[class_id]
	_own_def = {}
	look = def
	if p_profile.is_empty():
		p_profile = Player.profile_of(class_id)
	profile = p_profile

	if def.get("custom", false):
		def = GameData.sn_def(profile.get("sn_build", {}))
		look = def
	appearance = profile.look


	quiver = []
	for a in ammo():
		quiver.append(str(a))
	arrow_id = start_arrow()
	pet_id = str(profile.pet)
	pet_skin = str(profile.get("pet_skin", pet_id))





	rule_open = int(profile.get("rlv", 0)) > 0 if bool(GameData.CLASSES.get(class_id, def).get("no_rebirth", false)) else bool(profile.get("reborn", false))

	if "--rules-open" in OS.get_cmdline_user_args():
		rule_open = true


	sn_rule = str(profile.get("sn_rule", "")) if class_id == "super_novice" else ""
	pet2_id = str(profile.get("pet2", "")) if wild_bond() else ""
	if pet2_id == pet_id or not GameData.PETS.has(pet2_id):
		pet2_id = ""
	pet2_skin = str(profile.get("pet2_skin", "")) if pet2_id != "" else ""
	comp_ids = companions_of(profile.get("comps", []))
	leal_pets = (profile.get("leal", []) as Array).map( func(x): return str(x)) if profile.get("leal") is Array else []

	costume = (profile.get("cos", {}) as Dictionary).duplicate() if profile.get("cos", {}) is Dictionary else {}
	pet_fetch = bool(profile.get("pet_fetch", true))
	_late_look = {}
	_late_shown = false







	var want: = str(appearance.get("show", ""))
	if GameData.town_only_look(want):
		want = str(appearance.get("show_prev", ""))
		if GameData.town_only_look(want):
			want = ""
	for lk in def.get("looks", []):
		if str(lk.id) == want:
			_late_look = lk
	_shown = {}
	if want != "" and _late_look.is_empty() and GameData.CLASSES.has(class_id):
		var shown_as: = appearance.duplicate()
		shown_as["show"] = want
		var e: Dictionary = GameData.shown_job(class_id, shown_as)
		if str((e.get("job", {}) as Dictionary).get("id", "")) == want:
			_shown = e
			_wear_shown()
	if not _late_look.is_empty() and level >= int(_late_look.get("level", 1)):
		_show_late_look()
	_build_visual()
	if def.get("cart", false):

		cart = Pushcart.make(self, int(appearance.get("cart", 0)) if class_id == GameData.CART_LOOK_CLASS else 0)
	xp_need = GameData.xp_to_next(level)

	var start_stats: Dictionary = def.get("stats", {})
	for k in start_stats:
		stats[k] = int(start_stats[k])
	reborn = bool(profile.reborn)
	for k in stats:
		stats[k] += int(profile.rebirth_stats)

	var perm: Dictionary = profile.class_stats
	for k in perm:
		stats[k] += int(perm[k])
	base_stats = stats.duplicate()
	add_skill(def.start)
	equipment = Equipment.new(class_id)
	equipment.reborn = rule_open
	equipment.soul2_pick = class_id == "super_novice" and has_rule("creator")

	equipment.auto_upgrade = bool(profile.get("auto_upgrade", true))


	var gear: Dictionary = profile.gear
	for slot_key in gear:
		var stored: Dictionary = gear[slot_key]
		if not stored.is_empty() and GameData.ITEMS.has(str(stored.id)) and equipment.slots.has(slot_key):

			if slot_key == "weapon" and (GameData.ITEMS[stored.id].slot != "weapon" or (class_id == "taekwon" and not equipment.usable_weapon(str(stored.id)))):
				continue
			equipment.slots[slot_key] = Equipment.from_storage(stored)

	equipment.soul_open = bool(profile.reborn) or bool(def.get("no_rebirth", false))
	if not equipment.soul_open:
		equipment.slots["soul"] = null



	if not equipment.soul_open or (class_id != GameData.SOUL2_CLASS and not equipment.soul2_pick):
		equipment.slots["soul2"] = null


	var own_fists = profile.get("fists", {})
	if class_id == "taekwon" and own_fists is Dictionary and str(own_fists.get("id", "")) == "fists"\
	and (equipment.slots.weapon == null or Equipment.item_def(equipment.slots.weapon).has("fists")):
		equipment.slots.weapon = Equipment.from_storage(own_fists)



	var left: Dictionary = gear.get("shield", {})
	if not gear.has("weapon") and not left.is_empty() and GameData.ITEMS.has(str(left.id)) and GameData.ITEMS[left.id].slot == "weapon"\
	and not Equipment.left_only(left) and class_id != "taekwon" and equipment.usable_weapon(str(left.id)):
		equipment.slots.weapon = Equipment.from_storage(left)
		equipment.slots.shield = null
	meta = profile.meta
	card_stars = (profile.get("card_stars", {}) as Dictionary).duplicate()
	equipment.card_stars = card_stars
	revives = int(meta.get("revive", 0.0)) + gear_lives(false)

	pacts = (profile.pacts as Array).slice(0, GameData.MAX_PACTS)
	dishes = (profile.get("dishes", [profile.get("dish", "")]) as Array).filter( func(d): return GameData.RECIPES.has(str(d)))




	var dev: = NameFilter.dev_name(str(appearance.get("name", "")))
	rebirth_aura = bool(profile.get("aura", false))
	rebirth_looks = (profile.get("looks", []) as Array).duplicate() if profile.get("looks") is Array else []
	RebirthAura.attach(self, rebirth_looks, rebirth_aura and not dev)
	if dev:
		var dev_aura: = RebirthAura.new()
		dev_aura.rainbow = true
		add_child(dev_aura)

	angel = clampi(int(profile.get("angel", 0)), 0, 6) if (profile.get("angel") is int or profile.get("angel") is float) else (1 if profile.get("angel") == true else 0)
	ANGEL_AURA.set_on(self, angel > 0, angel)

	gold_trail = profile.get("gold") is bool and bool(profile.get("gold"))
	GOLD_TRAIL.set_on(self, gold_trail)
	rerolls = int(profile.rerolls)
	stored_uniques = (profile.get("uniques", []) as Array).duplicate()
	banishes = int(profile.banishes)




	for k in profile.get("run_bans", []):
		if banishes > 0 and not banished.has(str(k)):
			banished.append(str(k))
			banishes -= 1



	if start_skill() != str(def.start):
		skills.erase(def.start)
		if start_skill() != "":
			add_skill(start_skill())
	run_favs.assign((profile.get("run_favs", []) as Array).slice(0, GameData.RUN_FAV_MAX))

	extra_choices = mini(int(profile.sage_book), int(GameData.SAGE_UPGRADES.sage_book.max))
	for id in profile.cards:
		if GameData.CARDS.has(id):
			album_cards.append(id)
	recompute()
	hp_free(max_hp)





static func angel_own() -> int:
	return angel_lv_saved() if bool(Save.setting("angel_aura", true)) else 0




static func angel_lv_saved() -> int:
	var got = Save.setting("titles_special", [])
	if got is Array:
		for g in got:
			if g is Dictionary and str(g.get("title", "")) == "angeling":
				return clampi(int(g.get("lv", 1)), 1, 6)
	return 0




static func gold_own() -> bool:
	if not bool(Save.setting("gold_trail", true)):
		return false
	var got = Save.setting("titles_special", [])
	if got is Array:
		for g in got:
			if g is Dictionary and str(g.get("title", "")) == "golden_poring":
				return true
	return false





static func profile_of(class_id: String) -> Dictionary:
	var gear: = {}
	var loadout: Dictionary = Save.loadout(class_id)
	for slot_key in loadout:
		var stored: = Save.storage_item(str(loadout[slot_key]))
		if not stored.is_empty():
			gear[slot_key] = stored.duplicate(true)
	var cards: = []
	for id in Save.equipped_cards().slice(0, GameData.card_slots()):
		if Save.has_card(id):
			cards.append(id)


	var look: = Save.look(class_id)
	if str(look.get("name", "")).strip_edges() != "":
		look["name"] = Save.char_name(class_id)
	return {"look": look, "pet": Save.active_pet(), "pet_skin": Save.pet_skin(), "pet_fetch": bool(Save.setting("pet_fetch", true)), 
		"pet2": Save.second_pet() if class_id in GameData.DRUID_PET2_CLASSES or (class_id == "super_novice" and Save.sn_rule() == "druid") else "", 
		"pet2_skin": Save.pet2_skin(), 
		"comps": Save.companions(), 


		"leal": leal_now(), 
		"cos": Save.worn_cosmetics(class_id), 

		"start_ammo": start_ammo(class_id), 
		"reborn": Save.is_reborn(class_id), 

		"rlv": Save.rebirth_lv(class_id), 
		"rebirth_stats": Save.rebirth_stats(class_id), "class_stats": Save.class_stats(class_id).duplicate(), 


		"bank": Save.zeny(), 
		"gear": gear, "fists": Save.own_fists().duplicate(true) if class_id == "taekwon" else {}, "meta": GameData.meta_mods(), "card_stars": Save.card_stars().duplicate(), "auto_upgrade": bool(Save.setting("auto_upgrade", true)), "pacts": Save.pacts(class_id).duplicate(), "dishes": Save.dishes(), 
		"aura": RebirthAura.earned(class_id), "looks": Save.rebirth_looks(class_id), "rerolls": Save.upgrade_active("magnifier"), 

		"angel": angel_own(), 

		"gold": gold_own(), 

		"tower_cps": Save.tower_checkpoints(), "tower_power": Save.tower_power(), "tower_builds": Save.tower_builds().size(), 
		"tower_wings": Save.tower_wings().duplicate(), "hel_wings": Save.hel_wings().duplicate(), 
		"banishes": Save.upgrade_active("fly_wing"), "sage_book": Save.upgrade_active("sage_book"), 
		"run_bans": saved_bans(class_id).slice(0, Save.upgrade_active("fly_wing")), "run_favs": saved_favs(class_id), 

		"run_bans_paths": range(GameData.job_paths(class_id).size()).map( func(i): return saved_bans(class_id, i).slice(0, Save.upgrade_active("fly_wing"))), 
		"run_favs_paths": range(GameData.job_paths(class_id).size()).map( func(i): return saved_favs(class_id, i)), 
		"sage_start": Save.upgrade_active("sage_start"), 

		"ein": Einherjar.mods(), 
		"passive_slot": Save.upgrade_active("passive_slot"), "sage_root": Save.upgrade_active("sage_root"), "cards": cards, "homun_pick": str(Save.setting("homun_pick", "homun_lif")), 
		"uniques": Save.storage().filter( func(s): return GameData.ITEMS.get(str(s.id), {}).get("unique", false)).map( func(s): return str(s.id)), 
		"plagiarism": Save.plagiarism_active().duplicate(), 
		"plagiarism_any": Save.plagiarism_picks(), 
		"sn_build": Save.sn_build().duplicate(true) if GameData.CLASSES[class_id].get("custom", false) else {}, 

		"sn_rule": Save.sn_rule() if class_id == "super_novice" else ""}


func _show_late_look() -> void :
	_late_shown = true
	look = look.duplicate()
	for k in ["body", "weapon", "weapon_fx", "attack"]:
		look[k] = _late_look[k]
	if visual != null:
		_build_visual()



func _wear_shown() -> void :
	if _shown.is_empty():
		return
	look = look.duplicate()
	for k in ["body", "weapon", "weapon_fx", "attack"]:
		look[k] = _shown[k]




func look_job() -> String:
	if not _shown.is_empty():
		return str(_shown.job.id)
	return str(job2.get("id", "")) if not job2.is_empty() else (str(_late_look.id) if _late_shown else class_id)


func _build_visual() -> void :
	if visual != null:
		visual.queue_free()
	visual = RoVisual.new()
	add_child(visual)
	_view = head_view()

	var m: = mount()
	_shield_view = "" if not m.is_empty() else shield_view()
	_extras = extra_views()
	_weapon_view = weapon_view()
	var wv: Array = _weapon_view
	visual.setup(RoAssets.styled_character(str(m.get("body", look.body)), str(m.get("weapon", wv[0])), 
		str(m.get("weapon_fx", wv[1])), 
		[int(m.get("attack", wv[2]))], _view, appearance, _shield_view, _extras), def.color, 44)



	visual.sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	visual.sprite.render_priority = GameData.HERO_PRIORITY

	visual.show_through(0.6, 15)
	visual.hold_idle = true


	if ashura_t > 0.0:
		_ashura_holder = null
		_ashura_arms.clear()
		visual.scale = Vector3.ONE * GameData.ASHURA_SCALE
		_make_ashura_arms()


var _shield_view: = ""
var _extras: Array = []
var _weapon_view: Array = []






func _assassin_view() -> Array:
	var hands: = []
	for it in [equipment.slots.weapon, equipment.slots.get("shield")]:
		if it != null and Equipment.item_type(it) == "weapon":
			hands.append(GameData.weapon_kind(str(it.id)))
	hands.sort_custom( func(a, b): return GameData.OFFHAND_KINDS.find(a) < GameData.OFFHAND_KINDS.find(b))
	var key: = "weapon_assassin_" + ("dual" if hands == ["dagger", "dagger"] else ("_".join(hands) if not hands.is_empty() else "dagger"))
	if not RoAssets.has_sprite(key):
		key = "weapon_assassin_dagger"
	return [key, key + "_slash", 11 if hands.size() > 1 else 10]





func weapon_view() -> Array:
	var w: = [str(look.get("weapon", "")), str(look.get("weapon_fx", "")), int(look.get("attack", RoVisual.PC_ATTACK))]

	var gun: = gun_look()
	if gun != "":
		var key: = "weapon_%s_%s" % ["rebellion" if look_job() == "rebellion" else "gun", gun]
		var female: = str(appearance.get("gender", "m")) == "f"
		if RoAssets.has_sprite(key) and ( not female or RoAssets.has_sprite(key + "_f")):
			return [key, key + "_fx", 11]
	if equipment != null and look_job() in ["assassin", "assassin_cross"] and equipment.weapon_type() != "katar":
		return _assassin_view()

	if equipment != null and equipment.slots.weapon != null:
		var kind: = GameData.weapon_kind(str(equipment.slots.weapon.id))
		var job: = look_job()

		var own: = own_weapon_kind()
		if not _shown.is_empty():
			var ks: Array = GameData.JOB_WEAPON_KINDS.get(job, GameData.JOB_WEAPON_KINDS.get(str(GameData.TRANS_OF.get(job, job)), []))
			own = str(ks[0]) if not ks.is_empty() else own
		if kind != own:
			job = str(GameData.TRANS_OF.get(job, job))
			var spr: Array = (GameData.JOB_WEAPON_SPRITES.get(job, {}) as Dictionary).get(kind, [])


			var female: = str(appearance.get("gender", "m")) == "f"

			if not spr.is_empty() and (RoAssets.has_sprite(str(spr[0])) or female) and ( not female or RoAssets.has_sprite(str(spr[0]) + "_f")):
				return [str(spr[0]), str(spr[1]), int(spr[2])]
	return w



func gun_look() -> String:
	if equipment == null or equipment.slots.weapon == null:
		return ""
	return str(GameData.GUN_LOOKS.get(str(equipment.slots.weapon.id), ""))



func extra_views() -> Array:
	return Equipment.extra_views(equipment.slots, str(look.get("body", "")), costume) if equipment != null else []




func shield_view() -> String:
	var it = equipment.slots.get("shield") if equipment != null else null
	if it != null and Equipment.item_type(it) == "weapon":
		return ""
	return Equipment.shield_view_of(it, str(look.get("body", ""))) if it != null else ""



func head_view() -> String:

	var top: = Equipment.cosmetic_view(str(costume.get("top", "")))
	if top != "":
		return top

	if str(costume.get("top", "")) == GameData.COSMETIC_HIDE:
		return ""
	if equipment == null or equipment.slots.head == null:
		return ""
	return Equipment.head_view_of(equipment.slots.head)



var costume: = {}





func record_look() -> Dictionary:
	return {"b": str(look.get("body", "")), "w": str(look.get("weapon", "")), "wf": str(look.get("weapon_fx", "")), 
		"h": head_view(), "s": shield_view(), "x": extra_views(), "cos": costume.values().filter( func(c): return str(c) != GameData.COSMETIC_HIDE), 
		"g": str(appearance.get("gender", "m")), "hr": int(appearance.get("hair", 2)), 
		"hc": int(appearance.get("hair_color", 0)), "c": int(appearance.get("cloth", 0)), 
		"a": RebirthAura.earned(class_id), "ach": roundi(Achievements.percent() * 100.0), "doom": doom, "pride": pride, 
		"chk": record_check()}






func record_check() -> Dictionary:
	var st: = []
	for k in ["str", "agi", "vit", "int", "dex", "luk"]:
		st.append(int(stats.get(k, 0)))
	return {"lv": level, "st": st, "t": tampered or not stats_plausible(), "mhp": roundi(max_hp)}









func stats_plausible() -> bool:
	var total: = 0
	for k in stats:
		var v: = int(stats[k])
		if v > GameData.STAT_HARD_CAP or v > 40 + 4 * (level + 2):
			return false
		total += v
	return total <= 80 + 9 * (level + 2)


func job_name() -> String:
	if not job2.is_empty():
		return tr(GameData.job_title(job2, female()))
	return tr(GameData.HIGH_NAMES.get(class_id, def.name) if reborn else def.name)


func female() -> bool:
	return str(appearance.get("gender", "m")) == "f"




func next_job(path: = 0) -> Dictionary:
	var paths: = GameData.job_paths(class_id)
	var job: Dictionary = paths[clampi(path, 0, paths.size() - 1)].duplicate()
	if reborn and job.has("trans"):
		for k in job.trans:
			job[k] = job.trans[k]
	job.erase("trans")

	if job.has("skills_dance"):
		if dance_book():
			job.skills = job.skills_dance
		job.erase("skills_dance")

	if female() and job.has("skills_f"):
		job.skills = job.skills_f



	if str(job.get("id", "")) in ["crusader", "paladin"]:
		if not GameData.paladin_v2():
			job.skills = (job.skills as Array).filter( func(k): return not k in PALADIN.V2_JOB_SKILLS)
		elif GameData.buff_v2() and job.has("dmg_more"):
			job["dmg_more"] = PALADIN.V2_BUFF_DMG_MORE


	if GameData.buff_v2() and GameData.V2_DMG_MORE.has(str(job.get("id", ""))):
		job["dmg_more"] = float(GameData.V2_DMG_MORE[str(job.id)])
	return job


func can_job_change() -> bool:
	return job2.is_empty() and def.has("job2") and level >= GameData.JOB_CHANGE_LEVEL




func job_change(path: = 0) -> void :
	if not job2.is_empty():
		return
	job_path = path
	_prefs_for_path(path)
	song_book = book_for_job()
	job2 = next_job(path)
	equipment.book = performer()
	equipment.job_weapon(job2)

	var kept: Dictionary = profile.gear.get("weapon", {})
	if class_id == "taekwon" and not kept.is_empty() and GameData.ITEMS.has(str(kept.id)) and equipment.usable_weapon(str(kept.id))\
	and GameData.ITEMS[kept.id].slot == "weapon" and not GameData.ITEMS[kept.id].has("fists"):



		var held = equipment.slots.weapon
		if held != null:
			for i in range(int(held.get("eternal_n", 0)), held.cards.size()):
				equipment.card_bag.append(str(held.cards[i]))
		equipment.slots.weapon = Equipment.from_storage(kept)
	look = def.duplicate()
	for k in job2:
		look[k] = job2[k]

	_wear_shown()
	_build_visual()
	_update_falcon()


	job_auto_skill = job_start_skill()
	if job_auto_skill != "":
		add_skill(job_auto_skill)
	recompute()
	hp_free(max_hp)

	if homun_level() <= 0 and homun_type != "":
		for n in [homun_node] + homun_extra_nodes:
			if n != null and is_instance_valid(n):
				n.queue_free()
		homun_node = null
		homun_extra_nodes.clear()
		homun_type = ""
		homun_extra.clear()






func start_options() -> Array:

	var all: = (def.skills as Array).filter( func(id): return not GameData.SKILLS[id].type in GameData.START_EXCLUDED_TYPES and not (GameData.SKILLS[id].has("form") and not has_needs(id))) + _copied_attacks(def.skills)
	var left: = all.filter( func(id): return not banished.has("skill:" + str(id)))
	if not left.is_empty():
		return left



	var other: = (def.skills as Array).filter( func(id): return GameData.SKILLS.has(id) and not Player.is_passive(id)\
	and not banished.has("skill:" + str(id)))


	return other




func start_skill() -> String:
	var id: = str(def.start)
	if not banished.has("skill:" + id):
		return id
	var left: = start_options().filter( func(s): return not banished.has("skill:" + str(s)))
	return str(left[0]) if not left.is_empty() else ""



func job_start_skill() -> String:
	var id: = str(job2.get("start", ""))
	if id == "" or not banished.has("skill:" + id):
		return id
	var left: = job_start_options()

	return str(left[0]) if not left.is_empty() else ""




func job_start_options() -> Array:

	var own: = (job2.get("skills", []) as Array).filter( func(id): return GameData.SKILLS.has(id) and not Player.is_passive(id) and (GameData.SKILLS[id].get("song", false) or not GameData.SKILLS[id].type in GameData.START_EXCLUDED_TYPES))








	return (own + _copied_attacks(own)).filter( func(id): return (id == job_auto_skill or not owns_skill(id)) and not banished.has("skill:" + id) and not bow_locked(id) and not (GameData.SKILLS[id].has("form") and not has_needs(id)))




func _copied_attacks(have: Array) -> Array:
	return _copied().filter( func(id): return not have.has(id) and not Player.is_passive(id)\
	and not GameData.SKILLS[id].type in GameData.START_EXCLUDED_TYPES)






func start_passive_options() -> Array:
	return (def.get("passives", []) as Array).filter( func(id): return GameData.SKILLS.has(id) and not skills.has(id)\
	and not banished.has("skill:" + id) and has_needs(id))




func job_passive_options() -> Array:
	return (job2.get("passives", []) as Array).filter( func(id): return GameData.SKILLS.has(id) and not skills.has(id) and has_needs(id)\
	and not banished.has("skill:" + id))




func set_job_skill(id: String) -> void :
	var start: = job_start_skill()
	if id == start or not GameData.SKILLS.has(id):
		return
	if skills.has(start) and int(skills[start].level) == 1:
		skills.erase(start)
	if not skills.has(id):
		add_skill(id)


	job_auto_skill = id
	recompute()




func set_start_skill(id: String) -> void :
	var start: = start_skill()
	if id == start or not GameData.SKILLS.has(id):
		return
	if skills.has(start) and int(skills[start].level) == 1:
		skills.erase(start)
	if not skills.has(id):
		add_skill(id)
	recompute()


func skill_pool() -> Array:
	var pool: Array = def.skills + job2.get("skills", [])


	for id in _copied():
		if GameData.SKILLS[id].type != "passive" and not pool.has(id):
			pool.append(id)
	return pool





func can_copy() -> bool:
	return str(job2.get("id", "")) in GameData.COPY_JOBS



var rule_open: = false

var sn_rule: = ""





func has_rule(key: String) -> bool:
	if not rule_open:
		return false
	if class_id == "super_novice":
		return sn_rule == key and key in GameData.SN_RULE_PICKS
	var job: = str(job2.get("id", ""))
	return str(GameData.CLASS_RULE_OF.get(job, job)) == key or class_id == key




func rule_key() -> String:
	if not rule_open:
		return ""
	if class_id == "super_novice":
		return sn_rule if sn_rule in GameData.SN_RULE_PICKS else ""
	var job: = str(job2.get("id", ""))
	var k: = str(GameData.CLASS_RULE_OF.get(job, job))
	if GameData.CLASS_RULES.has(k):
		return k
	return class_id if GameData.CLASS_RULES.has(class_id) else ""



func two_weapons() -> bool:
	return str(job2.get("id", "")) in GameData.AKIMBO_JOBS and equipment != null and equipment.holds_two()\
	and not equipment.offhand().is_empty()





static func leal_now() -> Array:
	return ([Save.active_pet(), Save.pet_skin(), Save.second_pet(), Save.pet2_skin()] + Save.companions()).filter(
		func(id): return str(id) != "" and Save.pet_love_level(str(id)) >= GameData.PET_LOVE_MAX)




func pet_duo(mvp: String) -> Dictionary:
	var d: Dictionary = GameData.PET_DUOS.get(mvp, {})
	if d.is_empty() or not comp_ids.has(str(d.with)) or not leal_pets.has(mvp) or not leal_pets.has(str(d.with)):
		return {}
	return d





func companions_of(ids: Variant) -> Array:
	var out: = []
	for v in (ids as Array if ids is Array else []):
		var id: = str(v)
		if GameData.PETS.has(id) and not GameData.PETS[id].get("mvp", false) and id != pet_id and id != pet2_id and not out.has(id):
			out.append(id)
	return out.slice(0, GameData.PET_COMPANIONS + (1 if wild_bond() else 0))


func wild_bond() -> bool:
	return (class_id in GameData.DRUID_PET2_CLASSES and rule_open) or (class_id == "super_novice" and has_rule("druid"))




func pet2_look() -> String:
	if pet2_id == "":
		return ""
	return pet2_skin if pet2_skin != "" and GameData.PETS.has(pet2_skin) else pet2_id




func dual_edge_on() -> bool:
	return str(job2.get("id", "")) == "lord_knight" and equipment != null and equipment.holds_two()\
	and not equipment.offhand().is_empty() and not GameData.has_meta("lk_dual_off")




var ashura_charge: = 0.0
var ashura_t: = 0.0
var ashura_count: = 0
var _ashura_asura: = 0





var _ashura_arms: Array = []
var _ashura_holder: Node3D = null
var _ashura_jab_i: = 0



const ASHURA_ARM_ANGLES: = [42.0, 84.0, 126.0, -42.0, -84.0, -126.0]


const ASHURA_ARM_LEN: = 0.72

const ASHURA_ARM_OUT: = 0.32


const ASHURA_ARM_HIGH: = 0.7


const ASHURA_ARM_KEEP: = 0.6
static var _ashura_gold_tex: Texture2D = null
static var _ashura_glow_mat: StandardMaterial3D = null
var _ashura_warm: = false
var _ashura_glow_t: = 0.0
const ASHURA_GLOW_STEP: = 0.07
static var _ashura_arm_mat: StandardMaterial3D = null
func ashura_on() -> bool:
	return has_rule("champion") and not GameData.has_meta("ashura_off")


func _tick_ashura(world: World, delta: float) -> void :
	if ashura_t > 0.0:
		ashura_t -= delta



		_ashura_glow_t -= delta
		if _ashura_glow_t <= 0.0:
			_ashura_glow_t = ASHURA_GLOW_STEP
			Vfx.glow(position + Vector3(0, 1.0, 0), 2.6, Color(GameData.ASHURA_COLOR, 0.3), 0.3, 1.3)
		_tick_ashura_arms(world)
		if ashura_t <= 0.0:
			_end_ashura()
		return
	if _in_combat:
		ashura_charge += delta
		if ashura_charge >= GameData.ASHURA_CHARGE:
			_start_ashura(world)


func _start_ashura(world: World) -> void :
	ashura_charge = 0.0
	ashura_t = GameData.ASHURA_TIME
	ashura_count += 1
	_ashura_asura = 1
	_asura_ready()
	recompute()
	_ashura_look(world, true)
	world.word(position + Vector3(0, 3.6, 0), UiKit.tr_later("¡Avatar de Ashura!"), Color(1.0, 0.85, 0.4), 1.0, Color(0.45, 0.15, 0.0, 0.95))
	Vfx.ring(world.fx_root, position + Vector3(0, 0.06, 0), 4.0, GameData.ASHURA_COLOR, 0.45)
	Vfx.burst(world.fx_root, position + Vector3(0, 1.0, 0), 3.0, Color(1.0, 0.85, 0.45))
	world.play_sound("fury", 0.0, -2.0)
	world.shake(0.3)





func _make_ashura_arms() -> void :
	if visual == null or (_ashura_holder != null and is_instance_valid(_ashura_holder)):
		return

	if Vfx.hidden():
		return
	var tex: = _ashura_arm_tex()
	if tex == null:
		return
	if _ashura_arm_mat == null:



		_ashura_arm_mat = StandardMaterial3D.new()
		_ashura_arm_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_ashura_arm_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_ashura_arm_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_ashura_arm_mat.no_depth_test = true
		_ashura_arm_mat.albedo_texture = tex
		_ashura_arm_mat.albedo_color = Color(1, 1, 1, 0.8)
		_ashura_glow_mat = _ashura_arm_mat.duplicate()

		_ashura_arm_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		_ashura_glow_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		var k: = Vfx.add_k()
		_ashura_glow_mat.albedo_color = Color(1.0 * k, 0.9 * k, 0.55 * k, 0.25)
	_ashura_arm_mat.albedo_color.a = 0.85 * Vfx.dim
	_ashura_glow_mat.albedo_color.a = 0.25 * Vfx.dim
	_ashura_arm_mat.render_priority = visual.sprite.render_priority - 1
	_ashura_glow_mat.render_priority = visual.sprite.render_priority - 2
	_ashura_holder = Node3D.new()
	visual.add_child(_ashura_holder)
	var quad: = QuadMesh.new()
	var w: = ASHURA_ARM_LEN * float(tex.get_width()) / float(tex.get_height())
	quad.size = Vector2(w, ASHURA_ARM_LEN)

	quad.center_offset = Vector3(0, - ASHURA_ARM_LEN * 0.5, 0)
	var halo: = QuadMesh.new()
	halo.size = quad.size * 1.15
	halo.center_offset = quad.center_offset * 1.15
	for a in ASHURA_ARM_ANGLES:
		var arm: = Node3D.new()
		arm.rotation.z = deg_to_rad(float(a))
		_ashura_holder.add_child(arm)
		var mi: = MeshInstance3D.new()
		mi.mesh = quad
		mi.material_override = _ashura_arm_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		mi.position = Vector3(0, - ASHURA_ARM_OUT, 0)
		mi.set_meta("rest", mi.position.y)
		arm.add_child(mi)
		var glow: = MeshInstance3D.new()
		glow.mesh = halo
		glow.material_override = _ashura_glow_mat
		glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.add_child(glow)
		_ashura_arms.append(mi)

		mi.scale = Vector3(1, 0.1, 1)
		mi.create_tween().tween_property(mi, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)






static func _ashura_arm_tex() -> Texture2D:
	if _ashura_gold_tex != null:
		return _ashura_gold_tex
	var src: = RoAssets.effect_tex("ashura_arm")
	if src == null:
		return null
	var img: = src.get_image()
	if img == null:
		return null
	img = img.duplicate()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var w: = img.get_width()
	var h: = img.get_height()
	var top: = int(h * (1.0 - ASHURA_ARM_KEEP))
	var out: = Image.create(w, h - top, false, Image.FORMAT_RGBA8)

	var dark: = Color(0.36, 0.17, 0.02)
	var mid: = Color(1.0, 0.74, 0.16)
	var lit: = Color(1.0, 0.96, 0.7)
	var fade: = (h - top) * 0.45
	for y in range(top, h):
		var a_k: = clampf(float(y - top) / fade, 0.0, 1.0)
		a_k = a_k * a_k * (3.0 - 2.0 * a_k)
		for x in w:
			var c: = img.get_pixel(x, y)
			if c.a <= 0.01:
				continue

			var l: = clampf((c.r * 0.5 + c.g * 0.35 + c.b * 0.15) * 1.6, 0.0, 1.0)
			var g: = dark.lerp(mid, minf(l * 2.0, 1.0)) if l < 0.5 else mid.lerp(lit, (l - 0.5) * 2.0)
			out.set_pixel(x, y - top, Color(g, c.a * a_k))
	out.generate_mipmaps()
	_ashura_gold_tex = ImageTexture.create_from_image(out)
	return _ashura_gold_tex




func _warm_ashura(world: World) -> void :
	_make_ashura_arms()
	if _ashura_holder == null or not is_instance_valid(_ashura_holder):
		return
	_ashura_holder.position = Vector3(0, -60, 0)
	var holder: = _ashura_holder
	_ashura_holder = null
	_ashura_arms.clear()
	world.get_tree().create_timer(0.3, false).timeout.connect(holder.queue_free)




func _tick_ashura_arms(world: World) -> void :
	if _ashura_holder == null or not is_instance_valid(_ashura_holder) or world.camera == null:
		return
	var cam: Basis = world.camera.global_basis
	_ashura_holder.global_basis = cam.scaled(Vector3.ONE * visual.scale.x)

	_ashura_holder.global_position = global_position + Vector3(0, visual.height() * ASHURA_ARM_HIGH * visual.scale.x, 0) - cam.z * 0.2
	var t: = Time.get_ticks_msec() * 0.004
	for i in _ashura_arms.size():
		var mi = _ashura_arms[i]
		if is_instance_valid(mi):
			(mi.get_parent() as Node3D).rotation.z = deg_to_rad(float(ASHURA_ARM_ANGLES[i]) + 6.0 * sin(t + i * 1.7))



func _ashura_jab() -> void :
	if _ashura_arms.is_empty():
		return
	_ashura_jab_i = (_ashura_jab_i + 1) % _ashura_arms.size()
	var mi = _ashura_arms[_ashura_jab_i]
	if not is_instance_valid(mi) or mi.has_meta("jab"):
		return
	mi.set_meta("jab", true)
	var tw: Tween = mi.create_tween()
	var rest: = float(mi.get_meta("rest", 0.0))
	tw.tween_property(mi, "position:y", rest - 0.28, 0.07).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(mi, "scale", Vector3(1.15, 1.2, 1.0), 0.07)
	tw.tween_property(mi, "position:y", rest, 0.12).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(mi, "scale", Vector3.ONE, 0.12)

	tw.tween_callback(mi.remove_meta.bind("jab"))


func _end_ashura() -> void :
	ashura_t = 0.0
	_ashura_asura = 0
	recompute()
	_ashura_look(null, false)




func _ashura_look(world: World, on: bool) -> void :
	if on:
		if visual != null:
			var grow: = visual.create_tween()
			grow.tween_property(visual, "scale", Vector3.ONE * GameData.ASHURA_SCALE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

		_make_ashura_arms()
		if world != null:
			_tick_ashura_arms(world)
		return
	if visual != null:
		var tw: = visual.create_tween()
		tw.tween_property(visual, "scale", Vector3.ONE, 0.3)
	if _ashura_holder != null and is_instance_valid(_ashura_holder):
		var holder: = _ashura_holder
		var gone: = holder.create_tween()
		for mi in _ashura_arms:
			if is_instance_valid(mi):
				gone.parallel().tween_property(mi, "scale", Vector3(1, 0.05, 1), 0.25)
		gone.tween_callback(holder.queue_free)
	_ashura_holder = null
	_ashura_arms.clear()




static func _ashura_again(me: WeakRef) -> void :
	var p = me.get_ref()
	if p != null and (p as Player).ashura_t > 0.0:
		(p as Player)._asura_ready()




var net_stars: = -1



func star_count() -> int:
	return net_stars if net_stars >= 0 else _stars.size()




func net_ashura(world: World, t: float, charge: float) -> void :
	ashura_charge = charge
	var was: = ashura_t > 0.0
	ashura_t = t
	if t > 0.0 and not was:
		_ashura_look(world, true)
	elif t <= 0.0 and was:
		_ashura_look(null, false)




func net_rule_tick(world: World, delta: float) -> void :
	if ashura_t > 0.0:
		ashura_t = maxf(0.0, ashura_t - delta)
		_tick_ashura_arms(world)
		if ashura_t <= 0.0:
			_ashura_look(null, false)
	if not _stars.is_empty():
		_tick_stars(world)



func _asura_ready() -> void :
	for id in ["asura_strike", "asura_strike_x"]:
		if skills.has(id):
			skills[id].cd = 0.0
	if sphere_max > 0:
		spheres = sphere_max
		refresh_counters()



var faith: = 0
var _faith_at: = -9.0
var glory_count: = 0
var run_blows: = 0
var _blow_at: = -9.0


var sacraments: = 0
var sanctified: = false
var sanct_at: = -9.0
var sanct_count: = 0

var lethal_count: = 0
var assassin_count: = 0

func sacrament_count() -> int:
	var n: = 0
	for id in GameData.SACRAMENTS:
		if skills.has(id) or skills.has(str(id) + "_x"):
			n += 1
	return n


func faith_on() -> bool:
	return has_rule("paladin") and not GameData.has_meta("faith_off")


func faith_hit(world: World) -> void :
	if world.clock < _faith_at:
		return
	_faith_at = world.clock + GameData.FAITH_GAP
	faith += 1
	if faith >= GameData.FAITH_HITS:
		faith = 0
		_glory(world)



func _glory(world: World) -> void :
	glory_count += 1
	var r: = GameData.GLORY_RADIUS * sqrt(area_mult)
	var dmg: = scaling_hp() * GameData.GLORY_HP + armor * GameData.GLORY_DEF
	var tag: = world.damage_tag
	world.damage_tag = "pal_glory"
	world.damage_by = self
	for e in world.enemies_in_radius(position, r):
		if not e.dead:
			world.damage_enemy(e, dmg, ((e.position - position) * Vector3(1, 0, 1)).normalized() * 3.0, "skill", "holy")
	world.damage_tag = tag
	if world.camera != null:
		Vfx.ray_flash(world.fx_root, position + Vector3(0, 1.2, 0), world.camera.global_basis, GameData.FAITH_COLOR, 2.2)
	world.spawn_fx("red_cross", position, r / 2.6, 1.0)
	Vfx.ring(world.fx_root, position + Vector3(0, 0.06, 0), r, GameData.FAITH_COLOR, 0.45)
	Vfx.burst(world.fx_root, position + Vector3(0, 1.0, 0), r * 0.6, Color(1.0, 0.95, 0.7))
	world.word(position + Vector3(0, 3.4, 0), UiKit.tr_later("¡Gloria!"), Color(1.0, 0.9, 0.5), 1.0, Color(0.45, 0.3, 0.0, 0.95))
	world.play_sound("guard_block", 0.0, -2.0, 0.7)
	world.shake(0.3)




func conclave_on() -> bool:
	return rule_open and str(job2.get("id", "")) == "professor" and not GameData.has_meta("conclave_off")




func conclave_mult(id: String) -> float:
	if not conclave_on():
		return 1.0
	return 1.0 + GameData.CONCLAVE_OVER * maxf(0.0, double_cast_chance(id))





var _conclave_ghosts: Array = []
var conclave_ghost_count: = 0
func _conclave_ghost(w: World, i: int) -> void :

	conclave_ghost_count += 1


	if w.net != null and w.net.recording():
		w.net.record(["cg", w.net.ref_of(self), i])
	if w.net != null:
		w.net.mute += 1
	conclave_ghost_fx(w, i)
	if w.net != null:
		w.net.mute -= 1




func conclave_ghost_fx(w: World, i: int) -> void :
	if Vfx.hidden() or visual == null or visual.sprite == null or visual.sprite.texture == null:
		return
	_conclave_ghosts = _conclave_ghosts.filter( func(r): return (r as WeakRef).get_ref() != null)
	if _conclave_ghosts.size() >= GameData.CONCLAVE_GHOSTS:
		return
	var v: RoVisual = visual
	var g: = Sprite3D.new()
	g.texture = v.sprite.texture
	g.offset = v.sprite.offset
	g.centered = false
	g.pixel_size = v.sprite.pixel_size
	g.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	g.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	g.shaded = false
	g.flip_h = v.sprite.flip_h
	g.render_priority = 5
	g.modulate = Color(GameData.CONCLAVE_COLOR, 0.0)
	w.fx_root.add_child(g)
	g.global_transform = v.sprite.global_transform


	var spots: = [Vector3(-1.9, 0, 0.3), Vector3(1.9, 0, 0.3), Vector3(-1.3, 0, -1.4), Vector3(1.3, 0, -1.4)]
	var off: Vector3 = spots[i % spots.size()]
	g.global_position += off
	_conclave_ghosts.append(weakref(g))
	Vfx.ring(w.fx_root, position + off + Vector3(0, 0.05, 0), 0.9, GameData.CONCLAVE_COLOR, 0.35)

	Vfx.glow(position + off + Vector3(0, 0.9, 0), 1.9, Color(GameData.CONCLAVE_COLOR, 0.45), 0.9, 1.2)



	g.modulate = Color(1.25, 1.1, 1.6, 0.0)
	var tw: = g.create_tween()
	tw.tween_property(g, "modulate:a", 0.8 * Vfx.dim, 0.06)
	tw.parallel().tween_property(g, "position:y", g.position.y + 0.15, 0.4)
	tw.tween_interval(0.5)
	tw.tween_property(g, "modulate:a", 0.0, 0.3)
	tw.tween_callback(g.queue_free)




var _stars: Array = []
var _orbital_ready: = -9.0
var orbital_count: = 0

var _miracle_ok: = true
func constellation_on() -> bool:
	return has_rule("star_gladiator") and not GameData.has_meta("orbital_off")



func add_star(world: World, at: Vector3) -> void :
	if world.clock < _orbital_ready or _stars.size() >= GameData.STAR_MAX:
		return

	if _stars.is_empty():
		_orbital_from = _dealt_total(world)
	var sky: = at + Vector3(0, 2.6, 0)
	var s: = _star_fx(world, sky)
	_stars.append({"at": sky, "t": world.clock, "node": s, "tw": s.get_meta("tw")})

	if world.net.recording():
		world.net.record(["sst", world.net.ref_of(self), sky])
	if _stars.size() >= GameData.STAR_MAX:
		_fire_constellation(world)

	elif _miracle_ok and randf() < float(effects.get("miracle_star", 0.0)):
		_miracle_ok = false
		add_star(world, at + Vector3(randf_range(-1.6, 1.6), 0.6, randf_range(-1.6, 1.6)))
		_miracle_ok = true



func _star_fx(world: World, sky: Vector3) -> Sprite3D:

	var s: = Sprite3D.new()
	s.texture = RoAssets.effect_tex("lv99_star")
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.shaded = false
	s.no_depth_test = true


	s.render_priority = 13
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR


	s.pixel_size = 0.0055
	s.modulate = Color(1, 1, 1, Vfx.dim)
	var halo: = _glow_quad(0.55, Color(GameData.STAR_COLOR, 0.55 * Vfx.dim))
	(halo.material_override as StandardMaterial3D).render_priority = 12
	s.add_child(halo)
	world.fx_root.add_child(s)
	s.global_position = sky


	var twinkle: = s.create_tween().set_loops()
	var beat: = randf_range(0.35, 0.6)
	twinkle.tween_property(s, "scale", Vector3.ONE * 1.25, beat).set_trans(Tween.TRANS_SINE)
	twinkle.tween_property(s, "scale", Vector3.ONE * 0.8, beat).set_trans(Tween.TRANS_SINE)
	s.set_meta("tw", twinkle)
	Vfx.glow(sky, 1.8, Color(GameData.STAR_COLOR, 0.9 * Vfx.dim), 0.4, 1.8)
	return s



func net_star(world: World, sky: Vector3) -> void :
	if _stars.size() >= GameData.STAR_MAX:
		return
	var s: = _star_fx(world, sky)
	_stars.append({"at": sky, "t": world.clock, "node": s, "tw": s.get_meta("tw")})



func _tick_stars(world: World) -> void :
	for i in range(_stars.size() - 1, -1, -1):
		var st: Dictionary = _stars[i]
		if world.clock - float(st.t) > GameData.STAR_LIFE or world.clock < float(st.t):
			if is_instance_valid(st.node):
				st.node.queue_free()
			_stars.remove_at(i)




func _fire_constellation(world: World) -> void :
	var pts: Array = _stars.map( func(st): return st.at)
	var c: = Vector3.ZERO
	for p in pts:
		c += p
	c /= float(pts.size())
	var r: = GameData.ORBITAL_MIN_R
	for p in pts:
		r = maxf(r, ((p - c) * Vector3(1, 0, 1)).length() + 1.5)
	_orbital_ready = world.clock + GameData.ORBITAL_CD


	var prey: = _orbital_prey(world, c)
	var ground: = prey.position if prey != null else c
	ground.y = world.map.height_at(ground) if world.map != null else position.y


	world.net.mute += 1
	_constellation_fx(world, pts, ground, r)
	world.net.mute -= 1
	if world.net.recording():
		world.net.record(["sfc", world.net.ref_of(self), pts, ground, r])


	var me: WeakRef = weakref(self)
	var prey_id: = prey.get_instance_id() if prey != null else 0
	world._own_timer(GameData.ORBITAL_DELAY, func():
		var hero = me.get_ref()
		if hero == null or not world.running:
			return

		var at: = ground
		var pr = instance_from_id(prey_id) if prey_id != 0 else null
		if pr is Enemy and not (pr as Enemy).dead:
			at = Vector3((pr as Enemy).position.x, ground.y, (pr as Enemy).position.z)
		hero._orbital_shot(world, at, r))






func _constellation_fx(world: World, pts: Array, ground: Vector3, r: float) -> void :
	var c: = Vector3.ZERO
	for p in pts:
		c += p
	c /= float(maxi(1, pts.size()))
	var order: = pts.duplicate()
	order.sort_custom( func(a, b): return atan2(a.z - c.z, a.x - c.x) < atan2(b.z - c.z, b.x - c.x))
	for i in order.size():
		var a: Vector3 = order[i]
		var b: Vector3 = order[(i + 1) % order.size()]
		var n: = clampi(int(a.distance_to(b) / 0.4), 2, 24)
		for k in n + 1:
			var at: = a.lerp(b, float(k) / float(n))
			var white: = k % 2 == 0
			Vfx.glow(at, 0.55 if white else 0.8, Color(0.95, 0.97, 1.0, 0.95 * Vfx.dim) if white else Color(GameData.STAR_COLOR, 0.8 * Vfx.dim), GameData.ORBITAL_DELAY + 0.4, 1.3)
	for st in _stars:
		Vfx.glow(st.at, 2.4, Color(GameData.STAR_VIOLET, 0.9 * Vfx.dim), GameData.ORBITAL_DELAY + 0.2, 2.2)
		var node = st.node
		if is_instance_valid(node):

			if st.get("tw") is Tween and (st.tw as Tween).is_valid():
				(st.tw as Tween).kill()
			var pulse: Tween = (node as Node3D).create_tween()
			for k in 3:
				pulse.tween_property(node, "scale", Vector3.ONE * 1.7, GameData.ORBITAL_DELAY / 6.0)
				pulse.tween_property(node, "scale", Vector3.ONE * 1.1, GameData.ORBITAL_DELAY / 6.0)

			pulse.tween_callback((node as Node).queue_free)
	_stars.clear()
	_orbital_lock(world, ground, r)




func _orbital_prey(world: World, c: Vector3) -> Enemy:
	var best: Enemy = null
	for e in world.enemies_in_radius(position, GameData.ORBITAL_REACH):
		if e.dead or e.prop != "":
			continue
		if best == null or (e.is_boss and not best.is_boss) or (e.is_boss == best.is_boss and e.hp > best.hp):
			best = e
	return best





func _orbital_lock(world: World, at: Vector3, r: float) -> void :
	var t: = GameData.ORBITAL_DELAY + 0.1
	Vfx.magic_circle(world.fx_root, at, r, Color(GameData.STAR_COLOR, 0.8), t, "mvp_seal", 1.6, -1, true)
	Vfx.magic_circle(world.fx_root, at, r * 0.62, Color(GameData.STAR_VIOLET, 0.75), t, "mvp_hexa", -2.4, -1, true)
	for i in 2:
		Vfx.converge(world.fx_root, at + Vector3(0, 0.05, 0), r * (0.8 + 0.35 * i), Color(GameData.STAR_COLOR if i == 0 else GameData.STAR_VIOLET, 0.8), GameData.ORBITAL_DELAY)

	_star_pillar(world, at, 24.0, 0.3, Color(0.8, 0.9, 1.0, 0.5), GameData.ORBITAL_DELAY)
	world.play_sound("sl_energy", 0.0, 0.0, 0.7, true, true)
	world.play_sound("sg_comfort", 0.0, -6.0)









func _orbital_shot(world: World, at: Vector3, r: float) -> void :
	orbital_count += 1


	world.net.mute += 1
	_orbital_fx(world, at, r)
	world.net.mute -= 1
	if world.net.recording():
		world.net.record(["sos", world.net.ref_of(self), at, r])
	_orbital_strike(world, at, r)


func _orbital_fx(world: World, at: Vector3, r: float) -> void :
	var down: = Vector3.DOWN

	_star_pillar(world, at, 24.0, r * 0.45, Color(0.42, 0.22, 0.95, 0.4), 1.1)
	_star_pillar(world, at, 24.0, r * 0.26, Color(0.25, 0.55, 1.0, 0.6), 0.95)
	_star_pillar(world, at, 24.0, r * 0.11, Color(0.6, 0.85, 1.0, 0.8), 0.85)
	_star_pillar(world, at, 24.0, r * 0.04, Color(1, 1, 1, 1.0), 0.7)
	if world.camera != null:
		Vfx.ray_flash(world.fx_root, at + Vector3(0, 1.2, 0), world.camera.global_basis, Color(0.7, 0.85, 1.0), 2.2)
	Uniques._helix(world, at + Vector3(0, 14.0, 0), down, 14.0, Color(GameData.STAR_COLOR, 0.95), 0.0, r * 0.32)
	Uniques._helix(world, at + Vector3(0, 14.0, 0), down, 14.0, Color(GameData.STAR_VIOLET, 0.9), PI, r * 0.32)
	for i in 4:
		Uniques._shock_ring(world, at + Vector3(0, 0.08 + 0.02 * i, 0), Vector3.UP, r * (0.45 + 0.3 * i), 
			Color(GameData.STAR_COLOR if i % 2 == 0 else GameData.STAR_VIOLET, 0.85 - 0.12 * i), 0.35 + 0.12 * i)
	Vfx.ring(world.fx_root, at + Vector3(0, 0.06, 0), r * 1.35, GameData.STAR_COLOR, 0.6)
	Vfx.burst(world.fx_root, at + Vector3(0, 0.8, 0), r * 0.5, Color(0.55, 0.7, 1.0))
	Uniques._sparks(world, at, Vector3.UP, 3.0, GameData.STAR_COLOR)
	Uniques._sparks(world, at, Vector3.UP, 1.5, GameData.STAR_VIOLET)

	for i in 14:
		var a: = randf() * TAU
		var spot: = at + Vector3(cos(a) * randf_range(0.3, r), randf_range(0.4, 3.5), sin(a) * randf_range(0.3, r))
		Vfx.glow(spot, randf_range(0.3, 0.7), Color(0.9, 0.95, 1.0, 0.95 * Vfx.dim), randf_range(0.4, 0.9), 0.2)
	world.spawn_fx("earthhit", at + Vector3(0, 0.4, 0), r / 2.2, 1.0)
	_orbital_crater(world, at, r)
	world.word(at + Vector3(0, 3.0, 0), UiKit.tr_later("¡Juicio estelar!"), Color(0.8, 0.88, 1.0), 1.0, Color(0.18, 0.1, 0.4, 0.95))
	world.play_sound("final_strike", 0.0, 1.0, -1.0, true, true)
	world.play_sound("lightning_crash", 0.0, -2.0, 0.8, true, true)
	world.play_sound("asura", 0.0, -3.0, -1.0, true, true)
	world.shake(0.7)



func _orbital_strike(world: World, at: Vector3, r: float) -> void :



	var near: = world.enemies_in_radius(at, r).filter( func(o): return not o.dead and o.prop == "")
	var stored: = maxf(0.0, _dealt_total(world) - _orbital_from) * GameData.ORBITAL_SHARE
	var floor_hit: = basic_atk() * GameData.ORBITAL_MULT




	var bosses: = near.filter( func(o): return o.is_boss)
	var takers: int = bosses.size() if not bosses.is_empty() else near.size()
	var share: = stored / maxf(1.0, takers)
	var from_store: = share > floor_hit
	var each: = share if from_store else floor_hit

	var miracle: = 1.0 + float(effects.get("miracle_dmg", 0.0))
	each *= miracle
	var rest: = floor_hit * miracle
	orbital_dealt += each * takers + (rest * (near.size() - takers) if not bosses.is_empty() else 0.0)
	var tag: = world.damage_tag
	world.damage_tag = "sg_orbital"
	world.damage_by = self







	var common_k: = -1.0
	for e in near:
		if e.dead:
			continue

		if not bosses.is_empty() and not e.is_boss:
			world.damage_enemy(e, rest, ((e.position - at) * Vector3(1, 0, 1)).normalized() * 4.0, "poison", "holy", "sg_orbital")
			continue
		var amt: = each
		if from_store:
			var special: bool = e.is_boss or bool(e.def.get("elite", false))
			var k: = common_k
			if special or common_k < 0.0:
				k = _orbital_probe(world, e)
				if not special:
					common_k = k
				if e.dead:
					continue
			if k > 0.01:
				amt = each / k
		world.damage_enemy(e, amt, ((e.position - at) * Vector3(1, 0, 1)).normalized() * 4.0, "poison", "holy", "sg_orbital")
	world.damage_tag = tag

	_orbital_from = _dealt_total(world)




func _orbital_probe(world: World, e: Enemy) -> float:
	var zone_was: bool = world._num_zone
	world._num_zone = true
	var t0: = _dealt_total(world)
	world.damage_enemy(e, 1.0, Vector3.ZERO, "poison", "holy", "sg_orbital")
	world._num_zone = zone_was
	return _dealt_total(world) - t0





var _orbital_warmed: = false
func _orbital_warm(world: World) -> void :
	var keep: = Vfx.dim
	Vfx.dim = 0.003
	world.net.mute += 1
	var at: = position + Vector3(0, -60.0, 0)
	_star_pillar(world, at, 4.0, 0.5, Color(1, 1, 1, 1), 0.1)
	var s: = _star_fx(world, at)
	s.get_tree().create_timer(0.2, false).timeout.connect(s.queue_free)
	_orbital_crater(world, at, 2.0)
	Uniques._helix(world, at, Vector3.DOWN, 2.0, Color(GameData.STAR_COLOR, 0.01), 0.0, 0.5)
	Uniques._shock_ring(world, at, Vector3.UP, 1.0, Color(GameData.STAR_COLOR, 0.01), 0.1)
	world.net.mute -= 1
	Vfx.dim = keep




func _orbital_crater(world: World, at: Vector3, r: float) -> void :
	var m: = MeshInstance3D.new()
	var plane: = PlaneMesh.new()
	plane.size = Vector2(r * 1.1, r * 1.1)
	m.mesh = plane
	var mat: = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_texture = Vfx.disc_texture()
	mat.albedo_color = Color(0.35, 0.5, 1.0, 0.55 * Vfx.dim)
	mat.render_priority = 2
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.fx_root.add_child(m)
	m.global_position = at + Vector3(0, 0.04, 0)
	var tw: = m.create_tween()
	tw.tween_property(mat, "albedo_color", Color(0.35, 0.15, 0.75, 0.35 * Vfx.dim), 0.8)
	tw.tween_property(mat, "albedo_color:a", 0.0, 2.2).set_ease(Tween.EASE_IN)
	tw.tween_callback(m.queue_free)






static var _pillar_tex: Texture2D
func _star_pillar(world: World, at: Vector3, height: float, width: float, color: Color, life: float) -> void :
	if _pillar_tex == null:
		var img: = Image.create(64, 128, false, Image.FORMAT_RGBA8)
		for y in 128:
			var v: = float(y) / 127.0


			var along: = smoothstep(0.0, 0.25, v) * (0.35 + 0.65 * smoothstep(0.0, 1.0, v)) * (1.0 - smoothstep(0.96, 1.0, v))
			for x in 64:
				var u: = (float(x) + 0.5) / 64.0 * 2.0 - 1.0
				img.set_pixel(x, y, Color(1, 1, 1, clampf(exp( - u * u * 4.5) * along, 0.0, 1.0)))
		_pillar_tex = ImageTexture.create_from_image(img)
	var s: = Sprite3D.new()
	s.texture = _pillar_tex
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.shaded = false
	s.no_depth_test = true
	s.render_priority = 7
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	var k: = Vfx.add_k()
	s.modulate = Color(color.r * k, color.g * k, color.b * k, color.a * Vfx.dim)
	s.pixel_size = height / 128.0
	var mat: = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y


	mat.billboard_keep_scale = true
	mat.no_depth_test = true
	mat.albedo_texture = _pillar_tex
	mat.vertex_color_use_as_albedo = true
	mat.render_priority = 7
	s.material_override = mat
	world.fx_root.add_child(s)
	s.global_position = at + Vector3(0, height * 0.5, 0)

	var wk: = width / (height * 0.5)
	s.scale = Vector3(wk * 0.3, 1, 1)
	var tw: = s.create_tween()
	tw.tween_property(s, "scale:x", wk, 0.07).set_ease(Tween.EASE_OUT)
	tw.tween_property(s, "scale:x", wk * 0.15, life).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(s, "modulate:a", 0.0, life).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	tw.tween_callback(s.queue_free)




var _orbital_from: = 0.0
var orbital_dealt: = 0.0
func _dealt_total(world: World) -> float:





	world.meter_sync()
	if self == world.player or world.heroes.size() < 2:
		return float(world.meter_stats.get("total", 0.0))
	var sum: = 0.0
	if slot < world.meter_hero.size():
		for row in world.meter_hero[slot].values():
			sum += float((row as Dictionary).get("dmg", 0.0))
	return sum




var _star_boss_t: = 0.0
func _star_boss_tick(world: World, delta: float) -> void :
	_star_boss_t -= delta
	if _star_boss_t > 0.0:
		return
	_star_boss_t = GameData.STAR_BOSS_EVERY
	for e in world.bosses_alive():
		if e.last_hit_by == self:
			var a: = randf() * TAU
			add_star(world, e.position + Vector3(cos(a), 0, sin(a)) * randf_range(1.0, 3.0))
			return



var _stampede_t: = 6.0
var _stampede_warm: = false
var stampede_count: = 0



var stampede_charge: = 0
var _stampede_gap: = 0.0
var _stampede_boss_t: = 0.0
var _stampede_kinds: = {}


func stampede_cast(id: String) -> void :
	if not stampede_on():
		return
	stampede_charge += 1
	var kind: = str(GameData.SKILLS.get(id, {}).get("doram", ""))
	if kind != "":
		_stampede_kinds[kind] = int(_stampede_kinds.get(kind, 0)) + 1
func stampede_on() -> bool:
	return rule_open and str(job2.get("id", "")) == "spirit_handler" and not GameData.has_meta("stampede_off")



func light_on() -> bool:
	return has_rule("high_priest") and not GameData.has_meta("light_off")



var _light_pool: = 0.0
var _light_by: Player = null
var _light_t: = 0.0
var light_dealt_bursts: = 0
func _light_tick(world: World, delta: float) -> void :
	_light_t -= delta
	if _light_t > 0.0 or _light_pool <= 0.0:
		return
	_light_t = GameData.LIGHT_EVERY
	var dmg: = _light_pool
	_light_pool = 0.0
	var by: Player = _light_by if _light_by != null and is_instance_valid(_light_by) else self
	var near: = world.enemies_in_radius(position, GameData.LIGHT_RADIUS)
	if near.is_empty():
		return
	by.light_dealt_bursts += 1
	var tag: = world.damage_tag
	world.damage_tag = "hp_light"
	world.damage_by = by
	for e in near:
		if not e.dead:
			world.damage_enemy(e, dmg, Vector3.ZERO, "skill", "holy")
	world.damage_tag = tag
	Vfx.ring(world.fx_root, position + Vector3(0, 0.05, 0), GameData.LIGHT_RADIUS, GameData.LIGHT_COLOR, 0.35)
	world.spawn_fx("holyhit", position + Vector3(0, 0.6, 0), 1.4, 0.8)



var seals: = 0
var hijutsu_count: = 0
const SEAL_COLOR: = Color(0.75, 0.45, 1.0)


func _seal(world: World) -> void :
	seals += 1
	if seals < GameData.HIJUTSU_SEALS:

		Vfx.ring(world.fx_root, position + Vector3(0, 0.05, 0), 0.8 + 0.25 * seals, SEAL_COLOR, 0.3)
		return
	seals = 0
	_hijutsu(world)




func _hijutsu(world: World) -> void :
	var ids: Array = []
	for id in skills:
		if counts_as_attack(id) and not is_off(id) and GameData.SKILLS[id].has("damage"):
			ids.append(id)
	if ids.is_empty():
		return
	hijutsu_count += 1
	world.word(position + Vector3(0, 3.2, 0), UiKit.tr_later("¡Técnica secreta!"), Color(0.85, 0.65, 1.0), 1.0, Color(0.25, 0.05, 0.35, 0.95))
	world.play_sound("mist_slash", 0.0, -2.0)
	Vfx.ring(world.fx_root, position + Vector3(0, 0.05, 0), 3.2, SEAL_COLOR, 0.45)
	Vfx.burst(world.fx_root, position + Vector3(0, 0.8, 0), 2.0, SEAL_COLOR)
	for i in max_skills():
		var id: String = ids[i % ids.size()]


		world._own_timer(GameData.HIJUTSU_GAP * (i + 1), Player._hijutsu_cast.bind(weakref(self), world, id))


static func _hijutsu_cast(me: WeakRef, world: World, id: String) -> void :
	var p = me.get_ref()
	if p == null or not is_instance_valid(world) or not world.running:
		return
	var h: = p as Player
	if not h.downed and h.hp > 0.0 and h.skills.has(id):
		if Skills.cast(world, h, id, int(h.skills[id].level)):

			h._casts_hijutsu[id] = int(h._casts_hijutsu.get(id, 0)) + 1







func keep_build_copies(fill_today: = false) -> void :
	_copied_frame = -1
	var own: Array = def.skills + def.get("passives", []) + job2.get("skills", []) + job2.get("passives", [])
	var copyable: = {}
	for pair in GameData.plagiarism_pairs():
		copyable[str(pair[1])] = true
	var held: Array = []
	var key_of: = {}



	var sn: = class_id == "super_novice"
	for id in skills:
		var b: = base_skill(str(id))
		if copyable.has(b) and not own.has(b) and not (sn and GameData.sn_origin(b) != "") and not held.has(b):
			held.append(b)
			key_of[b] = id



	var by_level: = held.duplicate()
	by_level.sort_custom( func(a, b): return int(skills[key_of[a]].level) > int(skills[key_of[b]].level))
	var kept_set: = GameData.plag_mult_trim(by_level, own)
	var kept: = held.filter( func(b): return kept_set.has(b))
	for b in held:
		if not kept.has(b):
			skills.erase(key_of[b])
	held = kept
	if not str(job2.get("id", "")) in GameData.PLAG_RULE_JOBS:





		var by_lv: = held.duplicate()
		by_lv.sort_custom( func(a, b): return int(skills[key_of[a]].level) > int(skills[key_of[b]].level))
		var one_each: = GameData.plag_any_split(by_lv)
		for b in held:
			if not one_each.has(b):
				skills.erase(key_of[b])
		held = held.filter( func(b): return one_each.has(b))

		if fill_today:
			held = GameData.plag_any_split(held + (profile.get("plagiarism_any", []) as Array).filter( func(id): return not held.has(id)))
	if str(job2.get("id", "")) in GameData.PLAG_RULE_JOBS:




		if has_meta("build_plag"):
			remove_meta("build_plag")



			var saved: Array = profile.get("plagiarism", [])
			var dropped: = by_level.filter( func(b): return not kept.has(b))
			var order: = GameData.plag_mult_trim(held + saved.filter( func(id): return not held.has(id) and not dropped.has(id)), own)
			profile["plagiarism"] = order.filter( func(id): return saved.has(id))
		else:
			profile["plagiarism"] = held


		var mine: Array = profile.get("plagiarism", [])
		profile["plagiarism_any"] = GameData.plag_any_split(held.filter( func(id): return not mine.has(id)))
		return
	if not held.is_empty():
		profile["plagiarism_any"] = GameData.plag_any_split(held)











var plag_rw: = {}
var _copied_frame: = -1
var _copied_key: = ""
var _copied_last: Array = []




func sv(id: String, field: String, level: int) -> float:
	var x: = GameData.skill_value(id, field, level)
	if plag_rw.is_empty() or not plag_rw.has(id.trim_suffix("_x")):
		return x
	return GameData.plag_field(id, field, x)




func plag_of(id: String) -> Dictionary:
	return plag_rw.get(id.trim_suffix("_x"), {})


func _plag_rw_now() -> Dictionary:
	var out: = {}
	for id in _copied():
		if GameData.PLAG_REWORK.has(id) and is_plagiarized(str(id)):
			out[id] = GameData.PLAG_REWORK[id]
	return out


func _copied() -> Array:
	var f: = Engine.get_process_frames()
	var key: = "%s|%s|%s|%d" % [job2.get("id", ""), profile.get("plagiarism", []), profile.get("plagiarism_any", []), skills.size()]
	if f == _copied_frame and key == _copied_key:
		return _copied_last
	_copied_frame = f
	_copied_key = key
	_copied_last = _copied_now()
	return _copied_last


func _copied_now() -> Array:
	var copied: Array = []
	if str(job2.get("id", "")) in GameData.PLAG_RULE_JOBS:
		copied = (profile.get("plagiarism", []) as Array).duplicate()
	for id in profile.get("plagiarism_any", []):
		if not copied.has(id):
			copied.append(id)



	var held: = copied.filter( func(id): return skills.has(id) or skills.has(str(id) + "_x"))
	copied = held + copied.filter( func(id): return not held.has(id))


	if str(job2.get("id", "")) in GameData.PLAG_RULE_JOBS:
		copied = GameData.plag_rogue_trim(copied)
	return GameData.plag_mult_trim(copied.filter( func(id): return GameData.SKILLS.has(id)), 
		def.skills + def.get("passives", []) + job2.get("skills", []) + job2.get("passives", []))



func bank_zeny() -> float:
	return float(profile.get("bank", 0))





func signature(id: String) -> bool:
	var b: = base_skill(id)
	return GameData.PLAGIARISM_SIGNATURES.has(b) and _copied().has(b)



func rogue_copy(id: String) -> bool:
	return str(job2.get("id", "")) in GameData.PLAG_RULE_JOBS and is_plagiarized(id)



func is_plagiarized(id: String) -> bool:
	id = base_skill(id)
	return _copied().has(id) and not (def.skills + def.get("passives", []) + job2.get("skills", []) + job2.get("passives", [])).has(id)





func is_copy(id: String) -> bool:
	if id == "" or id.begins_with("proc:"):
		return false
	hit_cache()

	if hc_copies.is_empty():
		return false
	return hc_copies.has(base_skill(id)) or hc_copies.has(base_skill(GameData.skill_of_tag(id)))




func is_copy_physical(id: String) -> bool:
	if not is_copy(id):
		return false
	var s: Dictionary = GameData.SKILLS.get(base_skill(id), {})
	return not s.get("magic", false)




func copy_ninjutsu(id: String) -> bool:
	return class_id == "ninja" and is_copy(id)\
	and str(GameData.SKILLS.get(base_skill(id), {}).get("element", "")) in ["fire", "water", "wind"]









func copy_cast_mult(id: String, s: Dictionary) -> float:
	if not is_copy(id):
		return 1.0
	var m: = 1.0
	var b: = base_skill(id)
	var strike: = hc_copy_strikes.has(b)



	if class_id == "mage" and hc_combo_job and not s.get("magic", false):
		m *= 1.0 + float(effects.get("amp", 0.0))
	if strike and def.has("ammo") and class_id != "ninja":
		m *= arrow_bonus()
		if class_id == "archer":
			m *= 1.0 + float(effects.get("arrow_skill_dmg", 0.0))
	if class_id == "ninja":
		if strike:
			m *= 1.0 + float(effects.get("throw_dmg", 0.0))
			if skills.has("mirror_image_x") and mirror_count() > 0:
				m *= 1.0 + mirror_count() * GameData.skill_value("mirror_image_x", "mult", int(skills.mirror_image_x.level))
		if copy_ninjutsu(id):
			if str(s.get("element", "")) == "fire":
				m *= 1.0 + float(effects.get("burn_power", 0.0))
			if not charms.is_empty():
				m *= 1.0 + (GameData.CHARM_DMG + float(effects.get("charm_dmg", 0.0))) * charms.size()
	return m



func passive_pool() -> Array:
	var pool: Array = def.get("passives", []) + job2.get("passives", [])

	for id in _copied():
		if GameData.SKILLS[id].type == "passive" and not pool.has(id):
			pool.append(id)
	return pool




func max_passives() -> int:
	var job: = 0
	if not job2.is_empty():
		job = GameData.JOB_EXTRA_PASSIVES + (GameData.TRANS_EXTRA_PASSIVES if reborn else 0) + int(job2.get("extra_passives", 0))
	if def.has("max_passives"):
		return int(def.max_passives)
	return GameData.MAX_PASSIVES + job + mini(int(profile.get("passive_slot", 0)), int(GameData.SAGE_UPGRADES.passive_slot.max))


static func is_passive(id: String) -> bool:
	return GameData.SKILLS[id].type == "passive"



static func is_support(id: String) -> bool:
	return str(GameData.SKILLS[id].type) in GameData.SUPPORT_TYPES




func has_needs(id: String) -> bool:

	if bow_locked(id):
		return false




	if not weapon_fits(id):
		return false

	if druid_shape == "human" and GameData.SKILLS[id].has("druid_form"):
		return false

	var other: = str(GameData.SKILLS[id].get("excludes", ""))
	if other != "" and skills.has(other):
		return false
	var need: = str(GameData.SKILLS[id].get("needs", ""))
	if need == "" or skills.has(need):
		return true
	var evo: Dictionary = GameData.EVOLUTIONS.get(need, {})
	return not evo.is_empty() and skills.has(str(evo.to))



func weapon_fits(id: String) -> bool:
	var sk: Dictionary = GameData.SKILLS[id]
	var kind: = str(sk.get("needs_kind", ""))
	if kind == "" and not bool(sk.get("needs_two_hand", false)):
		return true
	var w = equipment.slots.get("weapon") if equipment != null else null
	if _weapon_fits(sk, kind, w):
		return true



	return two_weapons() and _weapon_fits(sk, kind, equipment.offhand())


func _weapon_fits(sk: Dictionary, kind: String, w) -> bool:
	if not w is Dictionary or (w as Dictionary).is_empty():
		return false
	if kind != "" and GameData.weapon_kind(str(w.id)) != kind:
		return false
	return not bool(sk.get("needs_two_hand", false)) or GameData.two_handed(str(w.id))




func play_combo(toward: Vector3, action: int) -> void :
	if toward.length_squared() > 0.0001:
		visual.face(Vector3(toward.x, 0.0, toward.z))
		_attack_turn_lock = 0.35
	var length: = visual.action_length(action)
	var shown: = clampf(length, 0.18, 0.3)
	visual.play(action, false, true)
	visual.speed_scale = length / shown
	_attack_anim = shown
	_since_attack = 0.0




static func base_skill(id: String) -> String:
	return id.trim_suffix("_x")


func is_toggle(id: String) -> bool:
	return GameData.TOGGLE_SKILLS.has(base_skill(id))


func is_hold(id: String) -> bool:
	return GameData.HOLD_SKILLS.has(base_skill(id))


func is_off(id: String) -> bool:
	return skill_off.has(base_skill(id))




func f_skill() -> String:
	for id in skills:
		if is_hold(id):
			return id
	for id in skills:
		if is_toggle(id):
			return id
	return ""




func use_hold(world: World, id: String) -> bool:
	if not skills.has(id) or powers.has("oath_silence"):
		return false
	if base_skill(id) == "heat_barrel" and powers.has("heat_barrel"):
		powers.erase("heat_barrel")
		recompute()
		world.play_sound("guard_block", 0.0, -4.0)
		return true
	var s: Dictionary = skills[id]
	if s.cd > 0.2:
		world.number(position + Vector3(0, 2.2, 0), "%.0f s" % s.cd, Color(0.8, 0.8, 0.9))
		return false
	if Skills.cast(world, self, id, s.level):
		s.cd = sv(id, "cooldown", s.level) * cd_for(id)
		_after_cast(id, world)
		if has_uniq:
			Uniques.after_cast(world, self, id)
		return true
	return false





static func title_effect_ids() -> Array:
	var out: = []

	var groups: = {}
	var got = Save.setting("titles_special", [])
	if got is Array:
		for g in got:
			var tid: = str(g.get("title", "")) if g is Dictionary else ""
			if GameData.TITLES.has(tid) and GameData.TITLES[tid].has("effects") and not out.has(tid) and special_title_live(g):
				var grp: = str(GameData.TITLES[tid].get("group", ""))
				if grp != "":
					if groups.has(grp):
						continue
					groups[grp] = true
				out.append(tid)
	return out








static func special_title_live(g: Dictionary) -> bool:
	var tid: = str(g.get("title", ""))
	if not GameData.TITLES.has(tid) or not bool(GameData.TITLES[tid].get("temp", false)):
		return true




	var week: = str(g.get("week", ""))
	return week == "" or week == iso_week(int(Time.get_unix_time_from_system()) - 7 * 86400)



static func iso_week(t: int) -> String:
	var day: = t - posmod(t, 86400)
	var wd: = (int(Time.get_datetime_dict_from_unix_time(day).weekday) + 6) % 7
	var thu: = day + (3 - wd) * 86400
	var y: = int(Time.get_datetime_dict_from_unix_time(thu).year)
	var jan1: = Time.get_unix_time_from_datetime_dict({"year": y, "month": 1, "day": 1, "hour": 0, "minute": 0, "second": 0})
	return "%04d-%02d" % [y, (thu - jan1) / 604800 + 1]


func count_skills(passive: bool) -> int:
	var n: = 0
	for id in skills:
		if is_passive(id) == passive:
			n += 1
	return n







func sn_mult_full(id: String, without: = "") -> bool:
	if class_id != "super_novice" or not GameData.sn_mult(id):
		return false
	return GameData.sn_mult_count(skills.keys().filter( func(k): return k != without)) >= GameData.SN_MULT_MAX


func max_skills() -> int:
	var extra: = 0
	if not job2.is_empty():
		extra = GameData.JOB_EXTRA_SKILLS + (GameData.TRANS_EXTRA_SKILLS if reborn else 0) + int(job2.get("extra_skills", 0))
	if def.has("max_skills"):
		extra = int(def.max_skills) - GameData.MAX_SKILLS

	if class_id == "super_novice" and has_rule("high_wizard"):
		extra += 1


	return maxi(1, GameData.MAX_SKILLS + extra)




func max_move_speed() -> float:
	var cap: = GameData.MOVE_SPEED_MAX_MOUNTED if not mount().is_empty() else GameData.MOVE_SPEED_MAX

	if powers.has("kafra_star"):
		cap *= 1.0 + float(GameData.KAFRA_WALK.star_over)
	return cap




func job_line_id() -> String:
	return str(job2.get("id", "-")) if not job2.is_empty() else "-"


func mount() -> Dictionary:

	if class_id == "druid":
		var shape: = DRUID.mount(self)
		if not shape.is_empty():
			return shape
	if powers.has("union") and RoAssets.has_sprite("star_gladiator_union"):
		return {"body": "star_gladiator_union"}
	if skills.has("peco_riding") and not job2.is_empty():


		var job: = look_job() if not _shown.is_empty() else str(job2.get("id", ""))
		if GameData.MOUNTS.has(job) and RoAssets.has_sprite(str(GameData.MOUNTS[job].body)):
			var m: Dictionary = GameData.MOUNTS[job]

			if equipment != null and equipment.slots.weapon != null:
				var spr: Array = (m.get("kinds", {}) as Dictionary).get(GameData.weapon_kind(str(equipment.slots.weapon.id)), [])
				var female: = str(appearance.get("gender", "m")) == "f"
				if not spr.is_empty() and RoAssets.has_sprite(str(spr[0])) and ( not female or RoAssets.has_sprite(str(spr[0]) + "_f")):
					var held: = m.duplicate()
					held.weapon = str(spr[0])
					held.weapon_fx = str(spr[1])
					held.attack = int(spr[2])
					return held
			return m
	return {}


func add_skill(id: String) -> void :

	if evolved_from(id):
		id = str(GameData.EVOLUTIONS[id].to)
	if id == "making_arrow":
		for a in ammo():
			add_arrow(a)

	if id == "oridecon_research" and equipment != null:
		equipment.ore_due = true
	if skills.has(id):
		skills[id].level += 1
	else:
		skills[id] = {"level": 1, "cd": 0.0 if GameData.SKILLS[id].type == "passive" else 0.5}

		if id == "peco_riding" and visual != null:
			_build_visual()


func add_stat(id: String) -> void :
	stats[id] += 1
	recompute()




func add_card(id: String) -> String:
	cards.append(id)
	var slot: = equipment.add_card(id)



	if slot != "" or GameData.has_meta("pickup_recompute"):
		recompute()
	return slot



# [MOD] mod-v25: add_card() paid a full recompute() per copy, and a merged card pile is up to
# PICKUP_CAP.card copies collected in one frame. Same end state (n copies in `cards`, n socket attempts,
# the slot key of the first one that fitted), ONE recompute. See World._take_cards.
func add_cards(id: String, n: int) -> String:
	var slot: = ""
	for i in maxi(0, n):
		cards.append(id)
		var s: = equipment.add_card(id)
		if slot == "":
			slot = s
	recompute()
	return slot



func sell_card(id: String) -> int:
	if not equipment.card_bag.has(id):
		return 0
	equipment.card_bag.erase(id)
	cards.erase(id)
	recompute()
	return GameData.CARD_SELL_ZENY






func eff_stat(id: String) -> float:
	var base: = float(base_stats.get(id, 0))
	var run: = maxf(0.0, float(stats.get(id, 0)) - base)




	return (_capped(base) + _capped(run + buff_stat(id))) * (1.0 + float(stat_pct.get(id, 0.0)))










func skill_stat(id: String) -> float:
	return eff_stat(id) if GameData.has_meta("sk_whole_off") else eff_stat_whole(id)



func eff_stat_whole(id: String) -> float:
	var base: = float(base_stats.get(id, 0))
	var run: = maxf(0.0, float(stats.get(id, 0)) - base)
	return (base + run + buff_stat(id)) * (1.0 + float(stat_pct.get(id, 0.0)))






func stat_parts(id: String) -> Dictionary:
	var base: = float(base_stats.get(id, 0))
	var run: = maxf(0.0, float(stats.get(id, 0)) - base)
	return {"base": _capped(base), "run": _capped(run + buff_stat(id)), "raw_pct": float(stat_pct_raw.get(id, 0.0)), 
		"pct": float(stat_pct.get(id, 0.0))}





func stat_share(id: String) -> Dictionary:
	if not id in ["str", "int"]:
		return {}
	var v: = eff_stat(id)
	var out: = {}
	var sk: = GameData.INT_SKILL_DMG * v
	out["skill"] = sk / maxf(0.001, _skill_base + sk)
	var basic_id: = "int" if basic_by_int() and eff_stat("int") > eff_stat("str") else "str"
	if id == basic_id and basic_mult > 0.0:
		out["basic"] = clampf(GameData.STR_DMG * v / basic_mult, 0.0, 1.0)
	if id == "str" and proc_mult > 0.0:
		out["proc"] = clampf(GameData.STR_DMG * v / proc_mult, 0.0, 1.0)
	return out



func buff_stat(id: String) -> float:
	return float(effects.get("aura_stats", 0.0)) if id in ["str", "int"] else 0.0



func buff_stat_worth(id: String) -> float:
	var add: = buff_stat(id)
	if add <= 0.0:
		return 0.0
	var run: = maxf(0.0, float(stats.get(id, 0)) - float(base_stats.get(id, 0)))
	return _capped(run + add) - _capped(run)




var stat_pct: = {}
var stat_pct_raw: = {}


var stat_cap: = float(GameData.MAX_STAT)

var vs_mvp: = 0.0:
	set(v):
		vs_mvp = v
		core_rev += 1




func gear_lives(in_tower: bool) -> int:
	var n: = 0
	if equipment != null:
		n = int(equipment.effects().get("lives", 0.0))
	return n * (GameData.TOWER_LIVES_MULT if in_tower else 1)


func _capped(v: float) -> float:
	return minf(v, stat_cap) + maxf(0.0, v - stat_cap) * GameData.OVERSTAT_EFF



func run_stat(id: String) -> int:
	return maxi(0, int(stats.get(id, 0)) - int(base_stats.get(id, 0)))



func has_dish(id: String) -> bool:
	return dishes.has(id)




func _drop_evolved_bases() -> void :
	for id in skills.keys():
		if evolved_from(id):
			skills.erase(id)


func recompute() -> void :
	_opm_frame = -1
	hc_frame = -1
	_drop_evolved_bases()
	plag_rw = _plag_rw_now()
	if equipment != null:
		equipment.fix_hands()
	_bow_style()
	_archer_dagger_style()
	_druid_style()
	var mods: = meta.duplicate()


	var ein: = Einherjar.clean_mods(profile.get("ein", {}))
	for k in ein:
		mods[k] = float(mods.get(k, 0.0)) + float(ein[k])

	ein_drop = float(ein.get("drop_find", 0.0))

	if equipment != null and equipment.slots.weapon != null and Equipment.item_def(equipment.slots.weapon).has("fists"):
		mods["dmg"] = float(mods.get("dmg", 0.0)) + float(Equipment.item_def(equipment.slots.weapon).fists) * level


	var gear_fx: = equipment.effects() if equipment != null else {}
	stat_cap = float(GameData.MAX_STAT) + float(gear_fx.get("wing_stat_cap", 0.0))
	var sockets: Array = equipment.socketed_cards() if equipment != null else []

	var set_ids: Array = equipment.active_sets(sockets + album_cards) if equipment != null else []
	for sid in set_ids:
		var sfx: Dictionary = GameData.set_part(sid).get("effects", {})
		for k in sfx:
			gear_fx[k] = float(gear_fx.get(k, 0.0)) + float(sfx[k])





	var card_buff: = 0.0
	for c in album_cards + sockets:
		card_buff += float(GameData.CARDS[c].get("effects", {}).get("buff_power", 0.0)) * card_k(c)
	for d in dishes:
		card_buff += float(GameData.RECIPES.get(str(d), {}).get("effects", {}).get("buff_power", 0.0))
	power_boost = float(gear_fx.get("buff_power", 0.0)) + card_buff
	for id in powers:
		var pw: Dictionary = GameData.power_def(id).get("mods", {})
		for k in pw:
			var val: = float(pw[k])
			mods[k] = mods.get(k, 0.0) + val * power_mod_mult(id, k, val)
	if soul_bonds > 0:
		mods["dmg"] = mods.get("dmg", 0.0) + GameData.SOUL_BOND_DMG * soul_bonds
	if powers.has("heat_barrel"):
		for k in heat:
			mods[k] = mods.get(k, 0.0) + float(heat[k])
	for id in pacts:
		var pm: Dictionary = GameData.PACTS[id].get("mods", {})
		for k in pm:
			mods[k] = mods.get(k, 0.0) + float(pm[k])
	for k in altar_mods:
		mods[k] = mods.get(k, 0.0) + float(altar_mods[k])

	var toy_n: = 0
	for id in toys:
		toy_n += int(toys[id])
	for id in toys:
		var tm: Dictionary = GameData.MORROC_TOYS.get(id, {}).get("mods", {})
		for k in tm:
			mods[k] = mods.get(k, 0.0) + float(tm[k]) * int(toys[id])
	if toys.has("broken_toy"):
		mods["dmg"] = mods.get("dmg", 0.0) + GameData.TOY_BROKEN_DMG * toy_n * int(toys.broken_toy)



	mods["risk_dmg"] = float(altar_mods.get("risk_dmg", 0.0)) + float(tower_mods.get("dmg", 0.0))

	if tower_power > 0.0:
		mods["dmg"] = mods.get("dmg", 0.0) + tower_power
		mods["max_hp_pct"] = mods.get("max_hp_pct", 0.0) + tower_power
	for k in tower_mods:
		if k != "dmg":
			mods[k] = mods.get(k, 0.0) + float(tower_mods[k])

	if equipment != null:
		var lh: = int(skills.get("left_hand_mastery", {"level": 0}).level)
		equipment.offhand_share = GameData.OFFHAND_SHARE + (GameData.skill_value("left_hand_mastery", "offhand", lh) if lh > 0 else 0.0)

		if equipment.job_id in GameData.AKIMBO_JOBS:
			equipment.offhand_share = float(GameData.get_meta("akimbo_share")) if GameData.has_meta("akimbo_share") else GameData.AKIMBO_SHARE
	var em: = equipment.mods() if equipment != null else {}
	for k in em:
		mods[k] = mods.get(k, 0.0) + em[k]
	harmony = int(Equipment.harmony_of(equipment.slots).level) if equipment != null else 0


	stat_pct = {}
	stat_pct_raw = {}
	for s in stats:
		var rest: float = mods.get(s + "_pct", 0.0) + mods.get("all_pct", 0.0)
		var pot: float = mods.get("pot_all_pct", 0.0)

		if GameData.has_meta("pot_all_extra"):
			pot += float(GameData.get_meta("pot_all_extra"))
		stat_pct_raw[s] = rest + pot

		stat_pct[s] = GameData.stat_pct_eff(rest, pot)
	vs_mvp = mods.get("vs_mvp", 0.0)
	var tens: = float(mini(Save.tower_top(), GameData.TOWER_GEAR_TOP) / GameData.TOWER_TIER_FLOORS)
	mods["dmg"] = mods.get("dmg", 0.0) + mods.get("tower_dmg", 0.0) * tens
	mods["max_hp_pct"] = mods.get("max_hp_pct", 0.0) + mods.get("tower_hp", 0.0) * tens
	active_sets = []
	effects = {}
	if equipment != null:
		effects = gear_fx
		active_sets = set_ids
		for sid in active_sets:
			var sm: Dictionary = GameData.set_part(sid).mods
			for k in sm:
				mods[k] = mods.get(k, 0.0) + float(sm[k])

	if class_id == "merchant":
		mods["dmg"] = mods.get("dmg", 0.0) + GameData.merchant_bank_dmg(bank_zeny())
	if not job2.is_empty():
		mods["dmg"] = mods.get("dmg", 0.0) + float(job2.get("dmg_bonus", 0.0))
		mods["max_hp_pct"] = mods.get("max_hp_pct", 0.0) + float(job2.get("hp_bonus", 0.0))
	for c in album_cards:
		var card_mods: Dictionary = GameData.CARDS[c].mods
		var ck: = card_k(c)
		for k in card_mods:
			mods[k] = mods.get(k, 0.0) + GameData.card_star_value(str(k), float(card_mods[k]), ck)

		var am: = GameData.card_awaken_mods(c, int(card_stars.get(c, 0)))
		for k in am:
			mods[k] = mods.get(k, 0.0) + float(am[k])



	if input is HeroInput.Local:
		for tid in title_effect_ids():
			var tfx: Dictionary = GameData.TITLES[tid].effects
			for k in tfx:
				effects[k] = float(effects.get(k, 0.0)) + float(tfx[k])
	for pid in [pet_id, pet2_id] + comp_ids:
		if pid != "" and GameData.PETS.has(pid):
			var pm: Dictionary = GameData.PETS[pid].mods
			for k in pm:
				mods[k] = mods.get(k, 0.0) + float(pm[k])

	for kind in ([homun_type] + homun_extra) if homun_type != "" else []:
		var au: Dictionary = GameData.HOMUNCULI.get(str(kind), {}).get("aura", {})
		for k in au:
			var av: = float(au[k]) * (GameData.MUTATION_AURA if homun_mutated() else 1.0)

			if k in EFFECT_BONUS:
				effects[k] = float(effects.get(k, 0.0)) + av
			else:
				mods[k] = mods.get(k, 0.0) + av


	for pid in [pet_id, pet2_id] + comp_ids:
		if pid != "" and GameData.PETS.has(pid):
			var pe: Dictionary = GameData.PETS[pid].get("effects", {})
			for k in pe:
				effects[k] = float(effects.get(k, 0.0)) + float(pe[k])

	for d in dishes:
		var r: Dictionary = GameData.RECIPES.get(str(d), {})
		for k in r.get("mods", {}):
			mods[k] = mods.get(k, 0.0) + float(r.mods[k])
		for k in r.get("effects", {}):
			effects[k] = float(effects.get(k, 0.0)) + float(r.effects[k])

	for c in album_cards + sockets:
		var ce: Dictionary = GameData.CARDS[c].get("effects", {})
		var ck: = card_k(c)
		for k in ce:
			effects[k] = float(effects.get(k, 0.0)) + GameData.card_star_value(str(k), float(ce[k]), ck)
		var af: = GameData.card_awaken_fx(c, int(card_stars.get(c, 0)))
		for k in af:
			effects[k] = float(effects.get(k, 0.0)) + float(af[k])



	for c in _wing_cards():
		var we: Dictionary = GameData.CARDS[c].get("effects", {})
		var wk: = card_k(c)
		var wc: = float(gear_fx.get("wing_card", 0.0))
		for k in we:
			if float(we[k]) > 0.0:
				effects[k] = float(effects.get(k, 0.0)) + GameData.card_star_value(str(k), float(we[k]), wk) * wc
		var waf: = GameData.card_awaken_fx(c, int(card_stars.get(c, 0)))
		for k in waf:
			if float(waf[k]) > 0.0:
				effects[k] = float(effects.get(k, 0.0)) + float(waf[k]) * wc

	for k in GameData.UPGRADE_EFFECTS:
		for fx in GameData.UPGRADE_EFFECTS[k]:
			effects[fx] = float(effects.get(fx, 0.0)) + float(mods.get(k, 0.0))
	for id in toys:
		var tf: Dictionary = GameData.MORROC_TOYS.get(id, {}).get("fx", {})
		for k in tf:
			effects[k] = float(effects.get(k, 0.0)) + float(tf[k]) * int(toys[id])




	for k in ["proc_chance", "hit_proc", "reflect", "burn_power", "bleed_power", "poison_dmg", "status_chance", "status_time", "heal_power"]:
		if altar_mods.has(k):
			effects[k] = float(effects.get(k, 0.0)) + float(altar_mods[k])





	for id in pacts:
		var pfx: Dictionary = GameData.PACTS[id].get("effects", {})
		for k in pfx:
			effects[k] = float(effects.get(k, 0.0)) + float(pfx[k])

	var riding: = not mount().is_empty()
	for id in skills:

		if GameData.SKILLS[id].get("mounted", false) and not riding:
			continue
		if GameData.SKILLS[id].get("needs_shield", false) and (equipment == null or equipment.slots.get("shield") == null)\
		and not plag_of(id).get("no_shield", false):
			continue
		var needs: = str(GameData.SKILLS[id].get("needs_weapon", ""))
		if needs != "" and equipment != null and equipment.weapon_type() != needs:
			continue

		var kind: = str(GameData.SKILLS[id].get("needs_kind", ""))

		if kind != "" and not weapon_fits(id):
			continue


		var sung: bool = GameData.SKILLS[id].get("song", false)
		if sung and not songs.has(id):
			continue

		if sung and party_buffs.has(str(id) + "_x"):
			continue
		for k in GameData.SKILLS[id].get("bonus", []):


			if not GameData.bonus_for_job(id, k, job_line_id()):
				continue
			var val: = sv(id, k, skills[id].level)


			if GameData.buff_scaled(id):


				val *= buff_mult_for(k, id)


			elif lk_buff_on(id, k):
				val *= lk_buff_mult(id)
			if sung and bis_t > 0.0:
				val *= bis_mult()
			if k in EFFECT_BONUS:
				effects[k] = float(effects.get(k, 0.0)) + val
			else:
				mods[k] = mods.get(k, 0.0) + val


		var px: Dictionary = plag_of(id).get("extra", {})
		if not px.is_empty():
			var plv: = GameData.MAX_SKILL_LEVEL if str(id).ends_with("_x") else mini(int(skills[id].level), GameData.MAX_SKILL_LEVEL)
			for k in px:
				var xv: = float(px[k]) * plv
				if k in EFFECT_BONUS:
					effects[k] = float(effects.get(k, 0.0)) + xv
				else:
					mods[k] = mods.get(k, 0.0) + xv


	_styles = weapon_styles()
	for s in _styles:
		var smods: Dictionary = (s[0] as Dictionary).get("mods", {})
		for k in smods:
			mods[k] = mods.get(k, 0.0) + float(smods[k]) * float(s[1])

	if GameData.has_meta("katar_v1"):
		for k in ["katar_poison", "katar_lethal", "katar_guard"]:
			effects.erase(k)
		if skills.has("katar_mastery") and equipment != null and equipment.weapon_type() == "katar":
			for k in ["poison_dmg", "poison_amp"]:
				effects[k] = float(effects.get(k, 0.0)) - GameData.skill_value("katar_mastery", k, int(skills.katar_mastery.level))

	if skills.has("meltdown_x"):
		effects["melt_all"] = 1.0


	var master_of: = str(job2.get("id", "")) if job2 is Dictionary else ""
	for k in GameData.ELEMENT_MASTERS.get(master_of, {}):
		effects[k] = float(GameData.ELEMENT_MASTERS[master_of][k])

	if class_id == "druid":
		DRUID.fury_effects(self, effects)

	for id in party_buffs:
		var pb: Dictionary = party_buffs[id]
		if skills.has(id) and int(skills[id].level) >= int(pb.level):
			continue

		if skills.has(str(id) + "_x") and GameData.SKILLS[id].get("song", false):
			continue
		for k in GameData.SKILLS[id].get("bonus", []):
			var val: = GameData.skill_value(id, k, int(pb.level)) * float(pb.power)
			if k in EFFECT_BONUS:
				effects[k] = float(effects.get(k, 0.0)) + val
			else:
				mods[k] = mods.get(k, 0.0) + val



	if forge_on():
		var wit = equipment.slots.get("weapon") if equipment != null else null
		if wit != null and forge > 0:
			var now: = Equipment._base_mods(wit, int(wit.refine))
			var hot: = Equipment._base_mods(wit, int(wit.refine) + forge)
			for k in hot:
				mods[k] = mods.get(k, 0.0) + float(hot[k]) - float(now.get(k, 0.0))
		var lv: = forge_refine()
		mods["skill_dmg"] = mods.get("skill_dmg", 0.0) + GameData.FORGE_SKILL * lv
		mods["basic_dmg"] = mods.get("basic_dmg", 0.0) + float(effects.get("forge_basic", 0.0)) * lv


	if equipment != null:
		equipment.refine_cap = ore_refine_cap()


	var devoted: = devotion_slots()
	if devoted > 0:
		var per: Dictionary = GameData.PACTS.devotion.per_free
		for k in per:
			mods[k] = mods.get(k, 0.0) + float(per[k]) * devoted
	if obsession_on():
		effects["double_cast"] = float(effects.get("double_cast", 0.0)) + float(GameData.PACTS.obsession.double_cast)
	arsenal_cut = float(GameData.PACTS.arsenal.get("taken", 0.0)) if arsenal_on() else 0.0
	ecoat_cut = minf(GameData.ECOAT_GUARD_MAX, GameData.ECOAT_GUARD + GameData.ECOAT_GUARD_INT * eff_stat("int"))\
	if (skills.has("energy_coat") or skills.has("energy_coat_x")) and not GameData.has_meta("ecoat_guard_off") else 0.0
	if arsenal_on():
		var full: Dictionary = GameData.PACTS.arsenal.full
		for k in full:
			var v: = float(full[k])

			if GameData.has_meta("arsenal_" + str(k)):
				v = float(GameData.get_meta("arsenal_" + str(k)))
			mods[k] = mods.get(k, 0.0) + v

	if _gods_shown > 0:
		mods["dmg"] = mods.get("dmg", 0.0) + GameData.GODS_FURY_DMG * _gods_shown

	if _res_shown > 0:
		mods["dmg"] = mods.get("dmg", 0.0) + GameData.RESONANCE_DMG * _res_shown

	if int(uniq.get("ankh_count", 0)) > 0:
		mods["dmg"] = mods.get("dmg", 0.0) + GameData.U_ANKH_BLESS * mini(int(uniq.ankh_count), GameData.U_ANKH_BLESS_MAX)
	mods["max_hp"] = mods.get("max_hp", 0.0) + stew_hp + root_hp
	var old_max: = max_hp
	_haste = GameData.DEX_HASTE * eff_stat("dex") + mods.get("haste", 0.0)
	_agi_haste = GameData.AGI_SKILL_HASTE * eff_stat("agi")

	_grade_haste = mods.get("grade_haste", 0.0)


	var focus: = clampf(float(effects.get("spell_focus", 0.0)), 0.0, 1.0)
	var soft_h: = GameData.soft_haste(_haste)
	cd_mult = 1.0 / (1.0 + soft_h * (1.0 - focus)) / (1.0 + _grade_haste)
	_focus_amp = 1.0 + float(effects.get("focus_dmg", 0.0)) * focus * maxf(0.0, soft_h)


	grade_mech_cut = minf(0.5, mods.get("grade_mech", 0.0))
	chem_guard_cut = minf(GameData.CHEM_GUARD_MAX, mods.get("chem_guard", 0.0))
	grade_hit_cut = minf(0.5, mods.get("grade_hit", 0.0))
	var raw_move: float = def.speed * (1.0 + GameData.AGI_MOVE * eff_stat("agi") + mods.get("move", 0.0))
	move_speed = minf(max_move_speed(), raw_move)


	gallop_bonus = minf(GameData.GALLOP_MAX, float(effects.get("gallop", 0.0)) * maxf(0.0, raw_move / def.speed - 1.0))
	max_hp = (def.hp + GameData.VIT_FLAT_HP * eff_stat("vit") + mods.get("max_hp", 0.0))\
	* (1.0 + mods.get("max_hp_pct", 0.0) + GameData.VIT_HP_PCT * eff_stat("vit"))

	max_hp *= 1.0 + mods.get("grade_hp", 0.0)

	if effects.has("u_bone") and uniq.has("bone_hp"):
		max_hp *= 1.0 + float(uniq.bone_hp)


	regen = 0.15 + 0.25 * eff_stat("vit") + float(def.get("regen", 0.0))\
	+ mods.get("regen", 0.0) * maxf(1.0, max_hp * GameData.REGEN_PCT)

	if feathers > 0:
		max_hp *= pow(GameData.FEATHER_HP, feathers)
		regen += max_hp * GameData.FEATHER_REGEN * feathers

	regen *= 1.0 + maxf(0.0, float(mods.get("heal_in", 0.0)))

	if oath_curse > 0.0:
		max_hp *= 1.0 - oath_curse

	if powers.has("lk_frenzy"):
		max_hp *= GameData.BERSERK_HP



	var area_cap: = area_cap_now()
	var area_raw: float = GameData.INT_AREA * maxf(eff_stat("str"), eff_stat("int")) + mods.get("area", 0.0)\
	+ mods.get("magnet", 0.0) * float(effects.get("magnet_area", 0.0))
	area_over = maxf(0.0, area_raw - overflow_cap_area())
	area_mult = 1.0 + minf(area_cap, area_raw)

	if powers.has("druid_beast"):
		area_mult *= DRUID.BEAST_AREA

	pickup_area = 1.0 + mods.get("area", 0.0)
	support_mult = 1.0 + GameData.DEX_SUPPORT * eff_stat("dex")
	vit_cut = minf(GameData.VIT_DMG_CUT_MAX, GameData.VIT_DMG_CUT * eff_stat("vit"))

	vit_heal = (1.0 + GameData.VIT_HEAL * eff_stat("vit")) * (1.0 + maxf(0.0, float(mods.get("heal_in", 0.0))))
	extra_count = int(mods.get("count", 0.0))




	star_extra = 0.0
	for c in album_cards + sockets:
		var cn: = float(GameData.CARDS[c].mods.get("count", 0.0))
		if cn > 0.0:
			star_extra += cn * (card_k(c) - 1.0) * GameData.BASIC_EXTRA_DMG
	proj_mult = minf(GameData.PROJ_SPEED_MAX, GameData.PROJ_SPEED_BASE + mods.get("proj_speed", 0.0))


	var lone: = free_slot_bonus()
	var duration_raw: float = GameData.DEX_DURATION * eff_stat("dex") + mods.get("duration", 0.0)
	duration_mult = minf(1.0 + GameData.DURATION_MAX, 1.0 + duration_raw)
	duration_over = maxf(0.0, duration_raw - GameData.DURATION_MAX)
	curse = mods.get("curse", 0.0)
	doom = float(mods.get("doom", 0.0)) > 0.0

	pride = float(mods.get("pride", 0.0)) > 0.0
	if pride:
		effects["drop_find"] = float(effects.get("drop_find", 0.0)) + GameData.PRIDE_DROP
	flee_raw = maxf(0.0, float(def.get("dodge", 0.0)) + mods.get("dodge", 0.0) + GameData.AGI_FLEE * eff_stat("agi"))
	dodge = minf(GameData.FLEE_CAP, flee_raw)

	dodge *= 1.0 - (1.0 - luck_mult) * GameData.OATH_UNLUCKY_FLEE
	perfect_dodge = minf(GameData.PERFECT_DODGE_CAP, GameData.LUK_PERFECT_DODGE * eff_stat("luk")) * luck_mult


	def_pct = maxf(0.0, mods.get("def_pct", 0.0))
	armor = (def.armor + mods.get("armor", 0.0)) * (1.0 + def_pct)
	xp_mult = 1.0 + mods.get("xp", 0.0) + curse * GameData.CURSE_XP
	sphere_max = int(mods.get("spheres", 0.0))
	sphere_power = mods.get("sphere_power", 0.0)

	magnet = BASE_MAGNET * (1.0 + mods.get("magnet", 0.0))
	procs = []
	procs_hit = []
	card_skill_procs = {}

	var wing_left: = _wing_cards()
	var all_cards: Array = album_cards + sockets
	for i in all_cards.size():
		var c: String = all_cards[i]
		var more: = 0.0
		if i >= album_cards.size() and wing_left.has(c):
			wing_left.erase(c)
			more = float(effects.get("wing_card", 0.0))
		for key in ["proc", "proc_hit"]:
			if not GameData.CARDS[c].has(key):
				continue


			var pr: Dictionary = _proc_more(GameData.CARDS[c][key], more).duplicate()
			pr["chance"] = float(pr.chance) * card_k(c)
			var sk: = str(pr.skill)


			pr["card"] = GameData.card_merges(sk)
			(procs if key == "proc" else procs_hit).append(pr)
			if not bool(pr.card):
				continue
			var cur: Array = card_skill_procs.get(sk, [0.0, []])
			cur[0] = float(cur[0]) + float(pr.chance)
			if not (cur[1] as Array).has(str(GameData.CARDS[c].name)):
				(cur[1] as Array).append(str(GameData.CARDS[c].name))
			card_skill_procs[sk] = cur
	if equipment != null:
		for k in equipment.slots:
			var it = equipment.slots[k]
			if it == null:
				continue
			var pd: = Equipment.item_def(it)

			if Equipment.is_soul(it):
				pd = GameData.ITEMS.get(str(pd.soul_of), {}) if equipment.soul_active(it) else {}


			if pd.has("proc") and not (GameData.reb_v1() and GameData.REB_V2_PROCS.any( func(i): return GameData.ITEMS[i] == pd)):
				procs.append(pd.proc)
			if pd.has("proc_hit"):
				procs_hit.append(pd.proc_hit)





	if not GameData.has_meta("proc_v1"):
		procs = _merge_procs(procs)


	if effects.has("bare_blade"):
		procs = []
		procs_hit = []
		card_skill_procs = {}
	hit_proc_skills = {}
	for pr in procs_hit:
		hit_proc_skills[str(pr.skill)] = true
	has_uniq = effects.keys().any( func(k): return str(k).begins_with("u_")) or uniq.has("flies") or uniq.has("soul_nodes")\
	or uniq.has("ember_nodes") or uniq.has("night_disc") or uniq.has("orb_nodes")
	loot_mult = (1.0 + mods.get("loot", 0.0) + curse * GameData.CURSE_ZENY) * hard_loot
	card_mult = 1.0 + mods.get("card", 0.0) + GameData.CARD_LUK_BONUS * eff_stat("luk")
	if visual != null and (head_view() != _view or shield_view() != _shield_view or extra_views() != _extras
			or weapon_view() != _weapon_view):
		_build_visual()
	_last_mods = mods
	_last_lone = lone
	_counters()


	_skill_base = 1.0 + area_over * area_overflow_rate() + duration_over * GameData.DURATION_OVERFLOW_DMG
	var sd: float = mods.get("skill_dmg", 0.0)
	_skill_amp = GameData.skill_dmg_amp(sd)


	if float(effects.get("dragon", 0.0)) > 0.0:
		_skill_amp *= 1.0 + GameData.DRAGON_HASTE_DMG * dragon_haste_over()
	_skill_amp *= _focus_amp



	skill_mult_str = (_skill_base + GameData.INT_SKILL_DMG * eff_stat("str")) * _skill_amp
	skill_mult_int = (_skill_base + GameData.INT_SKILL_DMG * eff_stat("int")) * _skill_amp
	skill_mult = maxf(skill_mult_str, skill_mult_int)
	_skill_mult_cache.clear()
	proc_mult = 1.0 + GameData.STR_DMG * eff_stat("str") + mods.get("proc_dmg", 0.0)

	hit_proc_mult = 1.0 + GameData.STR_DMG * maxf(eff_stat("str"), eff_stat("vit")) + mods.get("proc_dmg", 0.0)
	proc_int_hit = GameData.STR_DMG * maxf(0.0, eff_stat("int") - maxf(eff_stat("str"), eff_stat("vit")))
	proc_dmg_bonus = mods.get("proc_dmg", 0.0)




	if not is_finite(max_hp) or max_hp < 1.0:
		if not _hp_warned:
			_hp_warned = true
			push_warning("max_hp %s: hp=%s vit=%s mods.max_hp=%s max_hp_pct=%s grade_hp=%s feathers=%s curse=%s host=%s" % [max_hp, 
				def.hp, eff_stat("vit"), mods.get("max_hp", 0.0), mods.get("max_hp_pct", 0.0), mods.get("grade_hp", 0.0), feathers, oath_curse, host_max_hp])
		max_hp = maxf(1.0, float(def.hp))
		if not is_finite(hp) or hp > max_hp or hp < 0.0:
			hp_free(max_hp)




	var by_host: = host_max_hp > 0.0 and is_finite(host_max_hp)
	if max_hp > old_max and old_max > 0.0 and not by_host:
		hp_free(hp + max_hp - old_max)
	if by_host:
		max_hp = host_max_hp
		hp = minf(hp, max_hp)





var _last_mods: = {}
var _last_lone: = 0


var dmg_sum: = 1.0
var dmg_parts: = []
func _dmg_part(key: String, x: float) -> void :
	if absf(x - 1.0) > 1e-05:
		dmg_parts.append([key, x])



func dmg_extra() -> float:
	var x: = 1.0
	for part in dmg_parts:
		x *= float(part[1])
	return x


func _counters() -> void :


	_opm_frame = -1
	hc_frame = -1
	var mods: = _last_mods
	var lone: = _last_lone




	dmg_sum = 1.0 + mods.get("dmg", 0.0) + GameData.COIN_DMG * coins
	dmg_parts = []


	_dmg_part("risk", maxf(0.1, 1.0 + float(mods.get("risk_dmg", 0.0))))
	_dmg_part("grade", 1.0 + float(mods.get("grade_mult", 0.0)))


	_dmg_part("job", float(job2.get("dmg_more", 1.0)))


	if str(job2.get("id", "")) == "whitesmith" and not GameData.has_meta("fortune_off"):
		_dmg_part("fortune", GameData.ws_fortune(bank_zeny()))

	sacraments = sacrament_count() if has_rule("high_priest") and not GameData.has_meta("sacr_off") else 0
	sanctified = sacraments >= GameData.SANCTIFIED_AT
	_dmg_part("sacraments", 1.0 + GameData.SACRAMENT_DMG * sacraments)

	if dual_edge_on():
		_dmg_part("dual_edge", GameData.DUAL_EDGE_MULT)

	if ashura_t > 0.0:
		_dmg_part("ashura", GameData.ASHURA_MULT)

	_dmg_part("dragon", 1.0 + float(effects.get("dragon", 0.0)))

	if hel_marks > 0:
		_dmg_part("hel_marks", pow(GameData.HEL_MARK_DMG, hel_marks))

	if mpt_power > 0.0 and powers.has("over_thrust_x"):
		_dmg_part("mpt", 1.0 + mpt_power)

	if rhythm > 0:
		_dmg_part("rhythm", 1.0 + GameData.RHYTHM_DMG * rhythm)
	dmg_mult = dmg_sum
	for part in dmg_parts:
		dmg_mult *= float(part[1])
	crit = 0.03 + GameData.LUK_CRIT * eff_stat("luk") + mods.get("crit", 0.0) + (fury_crit if powers.has("critical_explosion") else 0.0) + GameData.COIN_CRIT * coins + float(GameData.PACTS.solitude.per_free.crit) * lone
	crit_dmg = 1.5 + mods.get("crit_dmg", 0.0) + GameData.LUK_CRIT_DMG * eff_stat("luk") + (fury_crit_dmg if powers.has("critical_explosion") else 0.0)

	crit_over = maxf(0.0, crit - 1.0)
	crit = minf(crit, 1.0)
	crit_dmg += crit_over * GameData.CRIT_OVERFLOW_DMG
	ultra_crit = crit_dmg >= GameData.ULTRA_CRIT_AT
	aspd_bonus = mods.get("aspd", 0.0) + (GameData.SPHERE_ASPD * spheres if sphere_max > 0 else 0.0)
	basic_mult = 1.0 + GameData.STR_DMG * basic_stat() + mods.get("basic_dmg", 0.0) + sphere_power * spheres\
	+ float(GameData.PACTS.solitude.per_free.basic_dmg) * lone
	proc_int_basic = GameData.STR_DMG * maxf(0.0, eff_stat("int") - basic_stat())


func refresh_counters() -> void :
	if _last_mods.is_empty():
		recompute()
	else:
		_counters()


func tick(delta: float, world: World) -> void :
	_check_seal()



	heal_erode = GameData.horde_heal_k(world.time) if world.horde and not world.kafra_walk.respite_on() else 1.0


	_cap_now = heal_cap
	if heal_erode < 1.0:
		var hc: = float(GameData.HORDE_LATE.heal_cap)
		_cap_now = hc if _cap_now <= 0.0 else minf(_cap_now, hc)
	if _cap_now > 0.0:

		var rg: = GameData.HEAL_CAP_REGEN
		_heal_budget = minf(max_hp * _cap_now * GameData.HEAL_CAP_POOL * (1.0 - rg), _heal_budget + max_hp * _cap_now * (1.0 - rg) * delta)
		_regen_budget = minf(max_hp * _cap_now * GameData.HEAL_CAP_POOL * rg, _regen_budget + max_hp * _cap_now * rg * delta)
	_attack_anim -= delta
	_since_attack += delta
	_attack_turn_lock = maxf(0.0, _attack_turn_lock - delta)
	_invuln -= delta
	_tick_powers(delta)
	_tick_legend(delta, world)


	if temper_el != "" and not world.net.is_client() and not GameData.has_meta("temper_v1"):
		_temper_t -= delta
		if _temper_t <= 0.0:
			_temper_t = GameData.TEMPER_REPICK
			World.Forge.retune(world, self)


	if class_id == "druid":
		DRUID.tick(world, self, delta)
	if class_id == "druid" and visual != null and DRUID.form(self) != _shape_shown:
		_shape_shown = DRUID.form(self)
		_build_visual()
		DRUID.shape_taken(world, self, _shape_shown)


	if skills.has("counter_kick") or has_meta("tk_guard_until") or has_meta("tk_ki"):
		TK_COUNTER.approach_tick(world, self)
		TK_COUNTER.ki_tick(world, self)

	if str(job2.get("id", "")) == "lord_knight" or has_meta("lk_imp"):
		LORD_KNIGHT.tick(world, self, delta)

	elif effects.has("berserk_aspd") or powers.has("lk_frenzy"):
		LORD_KNIGHT.berserk_tick(world, self, delta)



	if has_meta("lk_edge"):
		LORD_KNIGHT.edge_tick(world, self)
	if has_dish("nine_tail_dish"):
		_tick_foxfire(world, delta)
	if has_uniq:
		Uniques.tick(world, self, delta)
	if effects.has("bastion"):
		_tick_bastion(world, delta)
	if not gospel.is_empty():
		_tick_gospel(world, delta)
	if powers.has("provoke_x"):
		_tick_provoke(world, delta)
	if not aura.is_empty() or not storm_eye.is_empty() or powers.has("gospel") or not _focus.is_empty():
		_tick_aura_focus(world, delta)
	if not aura.is_empty():
		_tick_aura(world, delta)
	if not storm_eye.is_empty():
		_tick_storm_eye(world, delta)
	_stance_rest -= delta
	_kaahi_cd -= delta
	if powers.has("union") and hp > 1.0 and not effects.has("u_cosmos"):
		hp = maxf(1.0, hp - max_hp * GameData.UNION_DRAIN * delta)
	if falcon != null and visual != null:
		if falcon.dir != visual.dir:
			falcon.dir = visual.dir
			falcon._refresh()
		falcon.visible = _falcon_away <= 0.0
		_falcon_away -= delta

		falcon.position = FALCON_SPOT + Vector3(0, sin(Time.get_ticks_msec() * 0.004) * 0.08, 0)
	var stick: = input.move_vector(self, world)

	if choosing:
		stick = Vector2.ZERO
	_last_stick = stick
	blinking = maxf(0.0, blinking - delta)

	if blinking <= 0.0 and blink_home != Vector3.INF:
		blink_home = Vector3.INF
		blink_chains = 0
	_skill_guard_t = maxf(0.0, _skill_guard_t - delta)
	_skill_safe = maxf(0.0, _skill_safe - delta)


	if blinking > 0.0:
		stick = Vector2.ZERO
	var move: = Vector3(stick.x, 0, stick.y)
	_moving = move.length_squared() > 0.0001
	if choosing:
		_tick_choosing(delta, world)
	_tick_heat(delta, world)
	if _moving and powers.has("sleipnir_gallop"):
		_gallop(delta, world)
	_tick_galope(delta, world)


	var want: = move * move_speed
	_vel = _vel.lerp(want, 1.0 - exp( - delta * 1.6)) if slip > 0.0 else want
	if not dash.is_empty():
		_tick_dash(world, delta)





		if input is HeroInput.Remote:
			var rd: = input as HeroInput.Remote
			rd.pos = position
			rd.deaf_until = Time.get_ticks_msec() + 400
			if Time.get_ticks_msec() >= rd.next_place:
				rd.next_place = Time.get_ticks_msec() + 100
				rd.placed = position
				world.net.place_remote(self, position)
	elif input is HeroInput.Remote:



		var r: = input as HeroInput.Remote
		if r.placed != Vector3.INF and Vector2(position.x - r.placed.x, position.z - r.placed.z).length() > 0.05:
			r.pos = position
			r.deaf_until = Time.get_ticks_msec() + 400

			if Time.get_ticks_msec() >= r.next_place:
				r.next_place = Time.get_ticks_msec() + 100
				r.placed = position
				world.net.place_remote(self, position)
		elif r.pos != Vector3.INF:
			position = Vector3(r.pos.x, world.map.height_at(r.pos), r.pos.z)
			r.placed = position
	elif _vel.length_squared() > 0.0004:
		var p: = world.map.walk_step(position, _vel * delta)
		position = Vector3(p.x, world.map.height_at(p), p.z)
	if _moving:
		facing = move.normalized()
		if _attack_anim <= 0.0:
			visual.face(move)
	_in_combat = world.any_enemy_near(position, 9.0)
	if _attack_anim <= 0.0:
		visual.speed_scale = 1.0
		if _moving:
			visual.play(RoVisual.PC_WALK)
		else:


			var bow: = str(look.get("weapon", "")).contains("bow")
			visual.play(RoVisual.PC_READY if _in_combat or bow else RoVisual.PC_IDLE)
	_regen_heal = true
	hp = minf(max_hp, hp + regen * heal_mult * delta)
	_regen_heal = false




	if equipment != null and equipment.ore_due:
		equipment.ore_due = false
		if skills.has("oridecon_research") and not world.net.is_remote(self):
			world.auto_refine(self)
	if cart != null:
		cart.follow(visual, _moving, world.map)
		_cart_ram(delta, world)

	_tick_spheres(delta)
	if _song_aura != null and is_instance_valid(_song_aura):
		Vfx.hold_dim(_song_aura, Vfx.dim)
	_tick_mirrors(delta)
	_cicada_t += delta
	_tick_coins()
	_hindsight_cd = maxf(0.0, _hindsight_cd - delta)


	if choosing:
		return
	_basic_attack(delta, world)

	_tick_songs(world, delta)


	if powers.has("oath_silence"):
		return

	if has_meta("soul_wheel"):
		World.SoulLinker.tick(world, self, delta)

	if hc_range > 0.0:
		_elite_boss_tick(world, delta)


	if not _stars.is_empty():
		_tick_stars(world)
	if constellation_on():
		_star_boss_tick(world, delta)

		if not _orbital_warmed and self == world.player:
			_orbital_warmed = true
			_orbital_warm(world)

	if ashura_on() or ashura_t > 0.0:


		if not _ashura_warm and ashura_on():
			_ashura_warm = true
			_warm_ashura(world)
		_tick_ashura(world, delta)

	if stampede_on():


		if not _stampede_warm:
			_stampede_warm = true
			world.doram.warm_stampede(world, self)
		_stampede_t -= delta
		_stampede_gap -= delta
		_stampede_boss_t -= delta

		var ready: = _stampede_t <= 0.0 or (stampede_charge >= GameData.STAMPEDE_CHARGES and _stampede_gap <= 0.0)
		if ready and world.nearest_enemy(position, 12.0) != null:
			_stampede_t = GameData.STAMPEDE_EVERY
			_stampede_gap = GameData.STAMPEDE_MIN_GAP
			stampede_charge = 0


			var herd: = -1
			var most: = 0
			for i in GameData.STAMPEDE_HERDS.size():
				var n: = int(_stampede_kinds.get(str(GameData.STAMPEDE_HERDS[i].kind), 0))
				if n > most:
					most = n
					herd = i
			_stampede_kinds.clear()


			var at_boss: = _stampede_boss_t <= 0.0
			if at_boss:
				_stampede_boss_t = GameData.STAMPEDE_EVERY


			world.doram.stampede(world, self, herd, at_boss)
			stampede_count += 1

	if _light_pool > 0.0:
		_light_tick(world, delta)

	if skills.has("mild_wind"):
		_mild_t -= delta
		if _mild_t <= 0.0:
			_mild_t = GameData.MILD_WIND_EVERY
			Skills.mild_wind_pick(world, self)


	if world.heroes.size() > 1:
		_passive_auras(world, delta)
	for id in skills:
		if GameData.SKILLS[id].type == "passive" or GameData.is_stance(GameData.SKILLS[id]):
			continue
		var s: Dictionary = skills[id]

		s.cd -= delta * world.raid.ymir_hero_cd() * world.morroc.hero_cd()


		if GameData.SKILLS[id].get("song", false) and ( not songs.has(id) or GameData.SKILLS[id].type == "buff"):
			continue









		if GameData.SKILLS[id].get("song", false) and GameData.SKILLS[id].get("pulse", false) and not GameData.has_meta("pulse_old"):
			var full: = sv(id, "cooldown", s.level) * cd_for(id)

			s.cd = maxf(s.cd, - full)
			while s.cd <= 0.0:
				s.cd += maxf(0.05, full)

				s["cut"] = 0.0


				s["bank"] = float(s.get("bank", 0.0)) + 1.0 + multi_casts(double_cast_chance(id), GameData.MULTI_CAST_MAX)
				if has_uniq:
					Uniques.after_cast(world, self, id)
				if effects.has("chain_cast"):
					cut_cooldowns(chain_cut(), true)
			continue


		if is_off(id) or is_hold(id) or GameData.STILL_SKILLS.has(base_skill(id)):
			continue

		if bow_locked(id):
			continue
		if s.cd <= 0.0:
			if Skills.cast(world, self, id, s.level):
				_after_cast(id, world)
				_arcane_echo(world, id, int(s.level))
				if has_uniq:
					Uniques.after_cast(world, self, id)
				if effects.has("chain_cast"):
					cut_cooldowns(chain_cut(), true)
				s.cd = sv(id, "cooldown", s.level) * cd_for(id)
				s["cut"] = 0.0
			elif blinking > 0.0 and GameData.SKILLS[id].type == "backstab":



				s.cd = minf(0.15, blinking)
			else:
				s.cd = 0.15






func area_cap_now() -> float:

	if has_rule("high_wizard") and not GameData.has_meta("hw_area_v1"):
		return GameData.HW_AREA_MAX
	return overflow_cap_area()





func overflow_cap_area() -> float:
	return GameData.AMP_AREA_MAX if float(effects.get("amp", 0.0)) > 0.0 else GameData.AREA_MAX


func area_overflow_rate() -> float:
	return GameData.AMP_OVERFLOW_DMG if float(effects.get("amp", 0.0)) > 0.0 else GameData.AREA_OVERFLOW_DMG






func double_cast_chance(id: = "") -> float:
	var pts: = maxf(eff_stat("str"), eff_stat("int"))
	if id != "":
		var w: = skill_weights(id)
		pts = float(w.get("str", 0.0)) * eff_stat("str") + float(w.get("int", 0.0)) * eff_stat("int")
	var sage: = 0.0
	var cap: = GameData.INT_DOUBLE_MAX
	if id != "" and float(effects.get("sage_double", 0.0)) > 0.0:



		if str(job2.get("id", "")) in ["sage", "professor"]:
			sage = float(effects.sage_double) * (GameData.SAGE_DOUBLE_PROF if str(job2.get("id", "")) == "professor" else 1.0)


			cap = INF
		elif is_plagiarized("double_casting"):

			sage = float(effects.sage_double) * GameData.SAGE_DOUBLE_COPIED
	return minf(cap, GameData.INT_DOUBLE * pts) + float(effects.get("double_cast", 0.0)) + sage





func skill_mult_for(tag: String) -> float:



	var key: = tag + "#p" if _sk_for_proc else tag
	var m = _skill_mult_cache.get(key)
	if m == null:
		var id: = GameData.skill_of_tag(tag)
		var out: = skill_mult_int if tag in GameData.MAGIC_TAGS else (maxf(skill_mult, skill_mult_int) if tag in GameData.HYBRID_TAGS else skill_mult)
		var hp_w: = 0.0
		var plain: = out
		if id != "":
			out = _skill_base
			var w: = skill_weights(id)


			var own_hit: = GameData.SKILLS.has(tag.get_slice("@", 0)) and not _sk_for_proc
			for k in w:
				if k == "hp":
					hp_w += float(w[k])
				else:
					out += float(w[k]) * GameData.INT_SKILL_DMG * (skill_stat(k) if own_hit else eff_stat(k))
			out *= _skill_amp
			plain = out



			if not tag.begins_with("proc:") and own_as_proc(id):
				out = maxf(out, proc_kind_mult(false, base_skill(id)) / maxf(1.0, proc_stack))



			elif not tag.begins_with("proc:") and class_id == "thief" and World.JobEngines.THIEF.own_growth(self, id):
				out *= GameData.proc_level_mult(level)


		var cb: = 1.0 + (card_skill_bonus(id) if id != "" and not tag.begins_with("proc:") else 0.0)

		if id != "" and not tag.begins_with("proc:") and not _styles.is_empty():
			cb *= 1.0 + style_skill_bonus(id)
		m = [out * cb, hp_w * cb, plain * cb]
		_skill_mult_cache[key] = m
	return m[0] + (m[1] * GameData.INT_SKILL_DMG * hp_stat() * _skill_amp if m[1] > 0.0 else 0.0)





var _styles: Array = []
func weapon_styles() -> Array:
	if equipment == null or equipment.slots.get("weapon") == null:
		return []
	var line: = GameData.style_line(class_id, str(job2.get("id", "")))
	if line == "":
		return []
	var right: = str(equipment.slots.weapon.id)
	var st: = GameData.weapon_style(line, right)
	if two_weapons():
		var left: = str(equipment.offhand().get("id", ""))
		var st2: = GameData.weapon_style(line, left)
		if GameData.style_key(left) != GameData.style_key(right) and not st2.is_empty():
			return ([[st, GameData.AKIMBO_SHARE]] if not st.is_empty() else []) + [[st2, GameData.AKIMBO_SHARE]]
	return [[st, 1.0]] if not st.is_empty() else []



func style_skill_bonus(id: String) -> float:
	var out: = 0.0
	var b: = base_skill(id)
	for s in _styles:
		if GameData.style_skills(s[0]).has(b):
			out += float((s[0] as Dictionary).get("skill_dmg", 0.0)) * float(s[1])
	return out






var _sk_for_proc: = false
func skill_mult_plain(tag: String) -> float:
	skill_mult_for(tag)
	var m: Array = _skill_mult_cache[tag + "#p" if _sk_for_proc else tag]
	return float(m[2]) + (float(m[1]) * GameData.INT_SKILL_DMG * hp_stat() * _skill_amp if float(m[1]) > 0.0 else 0.0)








func own_as_proc(id: String) -> bool:
	var b: = base_skill(id)

	var copy: bool = is_copy(id) and GameData.SKILLS.get(b, {}).has("damage")
	if class_id == "gunslinger":
		return GameData.GUN_MARK_SKILLS.has(b) or copy
	return class_id == "taekwon" and str(job2.get("id", "")) != "soul_linker" and (str(GameData.SKILLS.get(b, {}).get("type", "")) == "kick" or copy)




func owns_skill(skill: String) -> bool:
	return skills.has(skill) or skills.has(skill + "_x")




func card_skill_bonus(id: String) -> float:
	var c: Array = card_skill_procs.get(base_skill(id), [])
	return float(c[0]) * GameData.CARD_OWN_SKILL_DMG if not c.is_empty() else 0.0





func scaling_hp() -> float:
	return max_hp + maxf(0.0, shield)




func hp_stat() -> float:
	return pow(maxf(1.0, scaling_hp()), GameData.HP_STAT_POW) / GameData.HP_STAT_DIV









func haste_raw() -> float:
	return _haste + _agi_haste


func haste_effective(raw: = -1.0) -> float:
	return GameData.soft_haste(haste_raw() if raw < 0.0 else raw)




func own_buff_bonus(id: String, key: String) -> float:
	if not skills.has(id) or not GameData.SKILLS.has(id):
		return 0.0
	var val: = sv(id, key, int(skills[id].level))
	return val * skill_bonus_mult(id, key)


func cd_for(id: String) -> float:
	var h: = _haste + _agi_haste * (1.0 - float(skill_weights(id).get("int", 0.0)))


	if effects.has("lg_asura_haste") and base_skill(id) == "asura_strike" and GameData.SKILLS.has(id):
		var full: = 1.0 / (1.0 + maxf(0.0, h)) / (1.0 + _grade_haste)
		var base: = GameData.skill_value(id, "cooldown", int(skills[id].level) if skills.has(id) else 1)
		return maxf(full, GameData.ASURA_LG_MIN_CD / base) if base > GameData.ASURA_LG_MIN_CD else 1.0


	var focus: = clampf(float(effects.get("spell_focus", 0.0)), 0.0, 1.0)
	var out: = 1.0 / (1.0 + GameData.soft_haste(h) * (1.0 - focus)) / (1.0 + _grade_haste)

	if base_skill(id) == "mirror_image" and has_rule("kagerou") and not GameData.has_meta("kagerou_mirror_off"):
		out *= GameData.KAGEROU_MIRROR_CD
	return out






func skill_weights(id: String) -> Dictionary:

	if GameData.paladin_v2() and PALADIN.V2_SCALE.has(base_skill(id)) and PALADIN.on(self) and not is_plagiarized(id):
		return PALADIN.v2_weights(self, base_skill(id))


	if GameData.paladin_v2() and PALADIN.on(self) and is_plagiarized(id) and GameData.SKILLS.get(base_skill(id), {}).has("damage")\
	and not GameData.has_meta("copy3_off"):
		return PALADIN.v2_weights(self, "grand_cross")
	if is_plagiarized(id) or GameData.HIGHER_STAT_SKILLS.has(base_skill(id)):
		return {"int": 1.0} if eff_stat("int") > eff_stat("str") else {"str": 1.0}
	if base_skill(id) == "reflect_shield" and PALADIN.on(self):
		return {"str": 1.0, "hp": 1.0}
	return GameData.skill_stats(id)




func scaling_text(id: String) -> String:
	var out: = tr("La más alta de FUE e INT") if is_plagiarized(id) or GameData.HIGHER_STAT_SKILLS.has(base_skill(id)) else GameData.skill_scaling(id)
	if skill_weights(id).has("hp") and is_plagiarized(id):
		out = tr("%s + Vida") % out


	if class_id == "thief" and World.JobEngines.THIEF.own_growth(self, id):
		out += " + " + tr("Nivel base") if out != "" else tr("Nivel base")
	return out


func _double_cast(id: String, w: World, tag: = "", at_lv: = 0, most: = -1) -> void :
	var s: Dictionary = GameData.SKILLS[id]
	if not s.has("damage") or str(s.type) in ["buff", "passive", "shield", "heal", "summon"]:
		return

	var prof: = str(job2.get("id", "")) == "professor"
	var extra: = multi_casts(double_cast_chance(id), GameData.MULTI_CAST_MAX_PROF if prof else GameData.MULTI_CAST_MAX)

	if most >= 0:
		extra = mini(extra, most)
	if extra <= 0:
		return
	var lv: = at_lv if at_lv > 0 else (int(skills[id].level) if skills.has(id) else 1)



	var spread: = float(effects.get("sage_double", 0.0)) > 0.0


	var words: Array = [tr("¡Doble!"), tr("¡Triple!"), tr("¡Cuádruple!"), tr("¡Quíntuple!")]
	var colors: Array = [Color(0.75, 0.6, 1.0), Color(0.4, 0.85, 1.0), Color(1.0, 0.78, 0.25), Color(1.0, 0.45, 0.4)]




	for i in extra:
		w._own_timer(GameData.INT_DOUBLE_DELAY * (i + 1), _extra_cast.bind(w, i, id, lv, tag, spread, str(words[i]), colors[i]))




func _extra_cast(w: World, i: int, id: String, lv: int, tag: String, spread: bool, word: String, col: Color) -> void :
	if downed or hp <= 0.0 or not is_instance_valid(w) or not w.running:
		return
	w.number(position + Vector3(0, 2.4, 0), word, col, true, false, false, 1.0, false, true, false, "", 1.1 + 0.22 * i)


	if conclave_on():
		_conclave_ghost(w, i)
	w.cast_shift = i + 1 if spread else 0
	echo_cast = true
	Skills.cast(w, self, id, lv, tag)
	echo_cast = false
	w.cast_shift = 0





static func multi_casts(c: float, most: = GameData.MULTI_CAST_MAX) -> int:
	if c <= 0.0:
		return 0
	var n: = floori(c)
	if randf() < c - float(n):
		n += 1
	return mini(n, most)





var _focus_amp: = 1.0




func chain_cut() -> float:
	return float(effects.get("chain_cast", 0.0)) * (1.0 - clampf(float(effects.get("spell_focus", 0.0)), 0.0, 1.0))


func dragon_haste_over() -> float:
	return maxf(0.0, _haste - GameData.soft_haste(_haste))





func hit_resist() -> float:
	return minf(GameData.HIT_RESIST_MAX, GameData.HIT_RESIST_VIT * eff_stat("vit"))



var arsenal_cut: = 0.0


var ecoat_cut: = 0.0
var _falcon_guard_at: = 0.0


func damage_reduction() -> float:
	return maxf(0.0, armor) / (maxf(0.0, armor) + GameData.DEF_K)




func shadow_cut(used: float) -> float:
	var k: = float(effects.get("shadow_flee", 0.0))
	if k <= 0.0:
		return 0.0
	return minf(GameData.SHADOW_FLEE_MAX, maxf(0.0, flee_raw - used) * k)




func block_chance() -> float:
	var base: = float(effects.get("block", 0.0))
	var r: = equipment.shield_refine() if equipment != null else -1

	if r < 0 and plag_of("auto_guard").get("no_shield", false):
		r = 0
	if base <= 0.0 or r < 0:
		return 0.0
	return minf(GameData.BLOCK_MAX, base + GameData.BLOCK_PER_REFINE * r)




func shield_mult(per_refine: float) -> float:
	var r: = equipment.shield_refine()
	if r < 0:
		return 1.0

	if GameData.paladin_v2():

		var def_k: = PALADIN.SHIELD_DEF_DMG * equipment.shield_armor() if PALADIN.shield_v3() else 0.0
		return 1.0 + per_refine * r + GameData.SHIELD_RANK_DMG * (equipment.shield_rank() - 1)\
		+ PALADIN.V2_SHIELD_GRADE * Equipment.grade(equipment.slots.shield) + def_k
	return 1.0 + per_refine * r + GameData.SHIELD_RANK_DMG * (equipment.shield_rank() - 1)






var asura_spheres: = 0

var echo_cast: = false


func take_spheres(n: int) -> int:
	var got: = mini(n, spheres)
	spheres -= got
	if got > 0:
		refresh_counters()
	return got



var sphere_power: = 0.0




func sphere_hit() -> void :
	if spheres >= sphere_max:
		return
	_sphere_hits += 2.0 if powers.has("critical_explosion") else 1.0
	var now: = World.game_ms() * 0.001
	if _sphere_hits >= GameData.SPHERE_HITS and now >= _sphere_next:
		_sphere_hits = 0.0
		_sphere_next = now + GameData.SPHERE_GAIN_CD
		spheres += 1

		refresh_counters()





func _tick_spheres(_delta: float) -> void :
	_tick_fury()
	_tick_forge()
	_tick_charms()
	_draw_wing_glow()
	if ov_stage > 0 or uniq.has("ov_nodes"):
		Uniques.draw_overload(self)
	draw_bonds()

	if has_meta("lk_imp") or has_meta("lk_ring"):
		LORD_KNIGHT.draw(self)
	if has_meta("pal_charges") or has_meta("pal_nodes"):
		PALADIN.draw(self)
	if has_meta("lk_edge") or has_meta("lk_edge_nodes"):
		LORD_KNIGHT.draw_edge(self)

	if effects.has("berserk_aspd") or has_meta("lk_bers"):
		LORD_KNIGHT.draw_berserk(self)
	if sphere_max <= 0:
		return
	spheres = mini(spheres, sphere_max)
	draw_spheres()




func draw_bonds() -> void :
	var n: = mini(soul_bonds, GameData.SOUL_BOND_MAX)
	while _bond_nodes.size() < n:
		var s: = Sprite3D.new()
		s.texture = RoAssets.radial(Color.WHITE, 32)
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.shaded = false
		s.no_depth_test = true
		s.render_priority = 15
		s.modulate = Color(0.85, 0.78, 1.0, 0.55)
		s.pixel_size = GameData.PIXEL_SIZE * 0.55
		add_child(s)
		_bond_nodes.append(s)
	while _bond_nodes.size() > n:
		_bond_nodes.pop_back().queue_free()
	if n == 0 or visual == null:
		return
	var t: = Time.get_ticks_msec() * 0.0009
	for i in n:
		var a: = t + TAU * i / float(n)
		var c: = _bond_nodes[i]
		c.position = RoVisual.lift + Vector3(cos(a) * 0.55, visual.height() + 0.25 + sin(a * 3.0 + i) * 0.06, sin(a) * 0.55)
		c.modulate.a = 0.38 + 0.2 * (0.5 + 0.5 * sin(a))




func draw_spheres() -> void :
	_draw_wing_glow()
	draw_bonds()
	if ov_stage > 0 or uniq.has("ov_nodes"):
		Uniques.draw_overload(self)
	if has_meta("lk_imp") or has_meta("lk_ring"):
		LORD_KNIGHT.draw(self)
	if has_meta("pal_charges") or has_meta("pal_nodes"):
		PALADIN.draw(self)
	if has_meta("lk_edge") or has_meta("lk_edge_nodes"):
		LORD_KNIGHT.draw_edge(self)

	if effects.has("berserk_aspd") or has_meta("lk_bers"):
		LORD_KNIGHT.draw_berserk(self)

	if uniq.has("net_u"):
		Uniques.draw_puppet(self)
	while _sphere_nodes.size() < spheres:
		var s: = Sprite3D.new()
		s.texture = RoAssets.effect_tex("spirit_ball_1")
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.shaded = false
		s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR


		s.modulate = Color(0.88, 0.96, 1.0)
		s.pixel_size = GameData.PIXEL_SIZE * 0.7
		s.add_child(_glow_quad(0.5, Color(0.35, 0.65, 1.0, 0.7)))
		add_child(s)
		_sphere_nodes.append(s)
	while _sphere_nodes.size() > spheres:
		_sphere_nodes.pop_back().queue_free()
	var t: = Time.get_ticks_msec() * 0.0022
	for i in _sphere_nodes.size():
		var a: = t + TAU * i / maxf(1.0, _sphere_nodes.size())
		var c: = _sphere_nodes[i]
		var off: = Vector3(cos(a) * 0.95, visual.height() * 0.6 + sin(a * 2.0 + t) * 0.1, sin(a) * 0.95)
		var front: = sin(a) > 0.0
		if not front:
			var view: = RoVisual.lift.normalized()
			off -= view * maxf(0.0, off.dot(view) + 0.3)
		c.position = RoVisual.lift + off
		if c.no_depth_test != front or c.render_priority < 16:
			c.no_depth_test = front
			c.render_priority = 20 if front else 16
			var gm: StandardMaterial3D = (c.get_child(0) as MeshInstance3D).material_override
			gm.no_depth_test = front
			gm.render_priority = 19 if front else 15





var _wing_glow: MeshInstance3D
const HEL_LOOK: = preload("res://scripts/ro/hel_wings.gd")
var _wing_glow_col: = Color(0, 0, 0, 0)


func _draw_wing_glow() -> void :


	if visual != null:
		HEL_LOOK.set_on(visual, Equipment.hel_wings(equipment.slots.get("wings") if equipment != null else null))
	var col: = Equipment.wings_glow(equipment.slots.get("wings") if equipment != null else null)
	if col.a <= 0.0:
		if _wing_glow != null:
			_wing_glow.queue_free()
			_wing_glow = null
		return
	if _wing_glow == null or col != _wing_glow_col:
		if _wing_glow != null:
			_wing_glow.queue_free()
		_wing_glow = _glow_quad(3.6, Color(col, 0.9))
		var m: StandardMaterial3D = _wing_glow.material_override

		m.no_depth_test = true
		m.render_priority = -2
		add_child(_wing_glow)
		_wing_glow_col = col
	var t: = Time.get_ticks_msec() / 1000.0
	var view: = RoVisual.lift.normalized()
	var h: = visual.height() if visual != null else 1.6
	_wing_glow.position = RoVisual.lift + Vector3(0, h * 0.62, 0) - view * 0.35
	_wing_glow.scale = Vector3.ONE * (1.0 + 0.08 * sin(t * 2.2))
	(_wing_glow.material_override as StandardMaterial3D).albedo_color = Color(col * 1.5, (0.6 + 0.15 * sin(t * 2.2)) * Vfx.dim)



static func _glow_quad(size: float, col: Color) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var q: = QuadMesh.new()
	q.size = Vector2(size, size)
	mi.mesh = q
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_texture = RoAssets.radial(Color.WHITE, 64)
	m.albedo_color = col
	m.render_priority = 15
	m.no_depth_test = true
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi




func _tick_fury() -> void :
	var on: = powers.has("critical_explosion")
	if on == (_fury_aura != null):
		if on:
			var g: MeshInstance3D = _fury_aura.get_child(0)

			(g.material_override as StandardMaterial3D).albedo_color.a = (0.55 + 0.25 * sin(Time.get_ticks_msec() * 0.012)) * Vfx.dim
		return
	if not on:
		_fury_aura.queue_free()
		_fury_aura = null
		return
	_fury_aura = Node3D.new()
	add_child(_fury_aura)
	_fury_aura.position = RoVisual.lift * 0.98
	var glow: = _glow_quad(3.2, Color(1.0, 0.72, 0.2, 0.75))
	glow.position = Vector3(0, visual.height() * 0.5, 0)
	_fury_aura.add_child(glow)
	var p: = CPUParticles3D.new()
	var quad: = QuadMesh.new()
	quad.size = Vector2(0.16, 0.16)
	var pm: = StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	pm.vertex_color_use_as_albedo = true
	pm.albedo_texture = RoAssets.radial(Color.WHITE, 32)
	quad.material = pm
	p.mesh = quad
	p.amount = 24
	p.lifetime = 0.8
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_radius = 0.55
	p.emission_ring_inner_radius = 0.2
	p.emission_ring_height = 0.0
	p.direction = Vector3.UP
	p.spread = 8.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 1.6
	p.initial_velocity_max = 2.8
	var ramp: = Gradient.new()
	ramp.set_color(0, Color(1.0, 0.95, 0.6, 1.0))
	ramp.set_color(ramp.get_point_count() - 1, Color(1.0, 0.6, 0.15, 0.0))
	p.color_ramp = ramp
	_fury_aura.add_child(p)
	p.emitting = true



func combo_on() -> bool:

	return str(job2.get("id", "")) in GameData.COMBO_JOBS or pacts.has("elements")



func kunai_on() -> bool:
	return str(job2.get("id", "")) in GameData.KUNAI_JOBS



func _after_cast(id: String, world: World) -> void :

	if GameData.SKILL_REWORK.has(id.trim_suffix("_x")):
		SKILL_REWORK.after_cast(world, self, id)

	if not plag_rw.is_empty() and plag_rw.has(id.trim_suffix("_x")):
		PLAG_REWORK.after_cast(world, self, id)
	if has_rule("kagerou"):
		_casts_own[id] = int(_casts_own.get(id, 0)) + 1
	_double_cast(id, world)
	if ashura_t > 0.0:
		_ashura_jab()


	if ashura_t > 0.0 and _ashura_asura > 0 and base_skill(id) == "asura_strike":
		_ashura_asura -= 1
		world._own_timer(0.05, Player._ashura_again.bind(weakref(self)))

	if has_rule("kagerou") and not GameData.has_meta("hijutsu_off"):
		_seal(world)

	if signature(id):
		world.signature_cast(self, id, int(skills[id].level) if skills.has(id) else 1)
	Skills.flair(world, self, id)

	if class_id == "taekwon":
		World.SoulLinker.after_cast(world, self, id)


		if is_copy(id) and GameData.SKILLS[id].has("damage"):
			kick_landed(world)
	if kunai_on() and (GameData.SKILLS[id].get("ninjutsu", false) or copy_ninjutsu(id)):
		charms.append(str(GameData.SKILLS[id].get("element", "fire")))
		while charms.size() > charm_max():
			charms.pop_front()


		var lv: = int(skills[id].level) if skills.has(id) else 1
		if GameData.SKILLS[id].get("evolved", false):
			lv = maxi(lv, GameData.MAX_SKILL_LEVEL)
		if charms.has("fire") and charms.has("water") and charms.has("wind"):
			world.charm_burst(self, lv)
		else:
			_charm_copy(world, id, int(skills[id].level) if skills.has(id) else 1)




func _charm_copy(world: World, id: String, lv: int) -> void :
	var shadows: = mirror_nodes()
	if shadows.is_empty() or randf() >= minf(GameData.CHARM_COPY_MAX, GameData.CHARM_COPY * charms.size()):
		return

	world._own_timer(GameData.CHARM_COPY_GAP, Player._charm_copy_cast.bind(weakref(self), world, id, lv, weakref(shadows.pick_random())))


static func _charm_copy_cast(ref: WeakRef, world: World, id: String, lv: int, shadow_ref: WeakRef) -> void :
	var p: = ref.get_ref() as Player
	var m: = shadow_ref.get_ref() as Node3D
	if p == null or m == null or not world.running or p.downed or p.hp <= 0.0 or not p.skills.has(id):
		return
	var from: = m.global_position * Vector3(1, 0, 1) + Vector3(0, p.position.y, 0)
	var tint: Color = GameData.CHARM_TINT.get(str(GameData.SKILLS[id].get("element", "fire")), Color.WHITE)
	Vfx.burst(world.fx_root, from + Vector3(0, 0.8, 0), 1.0, tint)
	world.number(from + Vector3(0, 2.3, 0), TranslationServer.translate("¡Bunshin!"), tint.lightened(0.3), true, false, false, 1.0, false, true, false, "", 0.9)

	var home: = p.position
	var keep: = [world.damage_tag, world.damage_by, world.cast_power]
	p.position = from
	p.charm_copies += 1
	world.cast_power = GameData.CHARM_COPY_DMG
	world.damage_by = p
	Skills.cast(world, p, id, lv)
	world.cast_power = keep[2]
	p.position = home
	world.damage_tag = keep[0]
	world.damage_by = keep[1]





func _tick_charms() -> void :
	var charms: = charm_list()
	while _charm_nodes.size() > charms.size():
		var gone: Sprite3D = _charm_nodes.pop_back()
		if is_instance_valid(gone):
			gone.queue_free()
	while _charm_nodes.size() < charms.size():
		var s: = Sprite3D.new()
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.shaded = false
		s.texture = RoAssets.effect_tex("charm_talisman")
		s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		s.pixel_size = 0.011
		add_child(s)
		s.scale = Vector3.ONE * 0.2
		s.create_tween().tween_property(s, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_charm_nodes.append(s)
	var n: = _charm_nodes.size()
	var now: = Time.get_ticks_msec() * 0.001
	for i in n:
		var s: = _charm_nodes[i]
		var el: = str(charms[i])
		if not s.has_meta("el") or str(s.get_meta("el")) != el:
			s.modulate = GameData.CHARM_TINT.get(el, Color.WHITE)
			s.set_meta("el", el)
		var a: = now * 2.2 + TAU * i / n
		var off: = Vector3(cos(a) * 0.85, visual.height() * 0.55 + sin(now * 3.0 + i) * 0.08, sin(a) * 0.85)
		var front: = sin(a) > 0.0
		if not front:

			var view: = RoVisual.lift.normalized()
			off -= view * maxf(0.0, off.dot(view) + 0.3)
		s.position = RoVisual.lift + off
		s.no_depth_test = front
		s.render_priority = 20 if front else 16











func support_dmg_mult() -> float:
	if GameData.buff_v2() and not GameData.has_meta("heal_dmg_dex"):
		return 1.0 + GameData.buff_lv_dmg() * level
	return support_mult


func buff_mult(id: = "") -> float:
	return (1.0 + float(effects.get("buff_power", 0.0)) + grace_buff(id)) * (1.0 + GameData.DEX_SUPPORT * eff_stat("dex"))






func buff_mult_for(key: String, id: = "") -> float:
	var dmg: = key in GameData.BUFF_POWER_DMG_KEYS
	var bp: = (float(effects.get("buff_power", 0.0)) + grace_buff(id)) * (GameData.BUFF_POWER_DMG_SHARE if dmg else 1.0)
	if key == "aura_stats":
		return 1.0 + bp


	if dmg and GameData.buff_v2():
		return (1.0 + bp) * (1.0 + GameData.buff_lv_dmg() * level)

	return (1.0 + bp) * (1.0 + GameData.DEX_SUPPORT * eff_stat("dex") * (GameData.BUFF_DEX_DMG_SHARE if dmg else 1.0))






func grace_on(id: String) -> bool:
	if id == "" or not effects.has("grace_buff"):
		return false
	if is_plagiarized(id):
		return true
	if class_id == "super_novice":
		return false
	return (def.skills + def.get("passives", []) + job2.get("skills", []) + job2.get("passives", [])).has(base_skill(id))



func grace_buff(id: String) -> float:
	return float(effects.get("grace_buff", 0.0)) if grace_on(id) else 0.0



func grace_power(id: String, key: String) -> float:
	return float(effects.get(key, 0.0)) if grace_on(id) else 0.0




func debuff_mult(id: String) -> float:
	return 1.0 + (float(effects.get("grace_debuff", 0.0)) if grace_on(id) else 0.0)


func buff_boost() -> float:

	return 1.0 + float(effects.get("buff_power", 0.0))




func buff_boost_dmg() -> float:
	return 1.0 + float(effects.get("buff_power", 0.0)) * GameData.BUFF_POWER_DMG_SHARE



func forge_on() -> bool:
	return str(job2.get("id", "")) in GameData.FORGE_JOBS






func spiral_power() -> float:
	return (1.0 + GameData.SPIRAL_REFINE * weapon_refine()) * (1.0 + float(effects.get("spiral_dmg", 0.0)))


func weapon_refine() -> int:
	var it = equipment.slots.get("weapon") if equipment != null else null
	return int(it.refine) if it != null else 0



func forge_refine() -> int:
	return weapon_refine() + forge


func forge_safe() -> int:
	var it = equipment.slots.get("weapon") if equipment != null else null
	return Equipment.refine_safe(it) if it != null else int(GameData.REFINE_SAFE.weapon)




func refine_mats_mult() -> float:
	return 1.0 + GameData.ORI_MATS * mini(int(skills.oridecon_research.level), GameData.MAX_SKILL_LEVEL)\
	if skills.has("oridecon_research") else 1.0




func ori_refine_bonus() -> float:
	return GameData.ORI_CHANCE * mini(int(skills.oridecon_research.level), GameData.MAX_SKILL_LEVEL)\
	if skills.has("oridecon_research") else 0.0


const ORI_STEP_BASE: = 2







func ore_refine_cap() -> int:
	var ori: = mini(int(skills.oridecon_research.level), GameData.MAX_SKILL_LEVEL) if skills.has("oridecon_research") else 0
	return GameData.MAX_REFINE + (GameData.ORI_REFINE_STEP if has_rule("whitesmith") else ORI_STEP_BASE) * ori


func forge_max() -> int:


	if skills.has("oridecon_research"):
		return maxi(GameData.FORGE_MAX_WS, weapon_refine() + int(GameData.FORGE_TEMP_FULL))
	return GameData.FORGE_MAX_WS if str(job2.get("id", "")) == "whitesmith" else GameData.FORGE_MAX




func forge_break_chance(to: int) -> float:
	var step: = GameData.FORGE_BREAK_WS if str(job2.get("id", "")) == "whitesmith" else GameData.FORGE_BREAK
	if powers.has("over_thrust_x"):
		step *= GameData.MPT_BREAK

	var safe: = maxi(forge_safe(), weapon_refine()) if skills.has("oridecon_research") else forge_safe()
	return clampf(step * (to - safe), 0.0, 0.9)




func forge_floor() -> int:
	return maxi(forge_safe(), weapon_refine())




func forge_temp_levels() -> float:
	if not forge_on():
		return 0.0
	return maxf(0.0, forge_refine() - forge_floor() + clampf(forge_heat, 0.0, 1.0))



func forge_temp() -> float:
	return clampf(forge_temp_levels() / GameData.FORGE_TEMP_FULL, 0.0, 1.0)



func tempered() -> String:
	return temper_el if temper_el != "" and powers.has("temper_" + temper_el) else ""




func _tick_forge() -> void :
	var over: = forge_refine() - forge_safe() if forge_on() else 0
	if over <= 0:
		if _forge_aura != null:
			_forge_aura.queue_free()
			_forge_aura = null
		return
	if _forge_aura == null:
		_forge_aura = Node3D.new()
		add_child(_forge_aura)
		_forge_aura.position = RoVisual.lift * 0.98
		var glow: = _glow_quad(2.4, Color(1.0, 0.5, 0.15, 0.4))
		glow.position = Vector3(0, visual.height() * 0.45, 0)
		_forge_aura.add_child(glow)
		var p: = CPUParticles3D.new()
		var quad: = QuadMesh.new()
		quad.size = Vector2(0.13, 0.13)
		var pm: = StandardMaterial3D.new()
		pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		pm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		pm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		pm.vertex_color_use_as_albedo = true
		pm.albedo_texture = RoAssets.radial(Color.WHITE, 16)
		quad.material = pm
		p.mesh = quad
		p.amount = 28
		p.lifetime = 0.9
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		p.emission_sphere_radius = 0.45
		p.position = Vector3(0, visual.height() * 0.4, 0)
		p.direction = Vector3.UP
		p.spread = 25.0
		p.gravity = Vector3(0, 0.6, 0)
		p.initial_velocity_min = 0.6
		p.initial_velocity_max = 1.6
		var ramp: = Gradient.new()
		ramp.set_color(0, Color(1.0, 0.9, 0.5, 1.0))
		ramp.set_color(ramp.get_point_count() - 1, Color(1.0, 0.25, 0.05, 0.0))
		p.color_ramp = ramp
		_forge_aura.add_child(p)
		p.emitting = true
	var danger: = clampf(forge_break_chance(forge_refine() + 1) / 0.5, 0.0, 1.0)
	var col: = Color(1.0, 0.55, 0.15).lerp(Color(1.0, 0.12, 0.08), danger)
	var beat: = 0.8 + 0.2 * sin(Time.get_ticks_msec() * (0.006 + 0.018 * danger))
	var g: MeshInstance3D = _forge_aura.get_child(0)
	(g.material_override as StandardMaterial3D).albedo_color = Color(col, (0.3 + 0.45 * danger) * beat)
	(_forge_aura.get_child(1) as CPUParticles3D).speed_scale = 0.8 + 1.6 * danger




func homun_cap() -> int:
	if homun_level() <= 0:
		return 0
	return 1 + (1 if str(job2.get("id", "")) == "creator" else 0) + int(effects.get("homun_extra", 0.0)) + (1 if homun_mutated() else 0)




func _cart_ram(delta: float, world: World) -> void :
	_ram_t += delta
	if _ram_t < CART_RAM_TICK:
		return
	var at: = cart.global_position
	var speed: = 0.0 if _ram_from == Vector3.INF else Vector2(at.x - _ram_from.x, at.z - _ram_from.z).length() / _ram_t
	_ram_from = at
	_ram_t = 0.0
	if not skills.has("pushcart") or speed < CART_RAM_MIN_SPEED or downed or not cart.visible:
		return
	var hits: = world.enemies_in_radius(at, CART_RAM_RADIUS * sqrt(cart_speed_mult()))
	if hits.is_empty():
		return
	var now: = Time.get_ticks_msec()
	var dmg: = cart_ram_dmg()
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "pushcart"
	world.damage_by = self
	for e in hits:
		if e.dead or now - int(e.get_meta("cart_ram", -100000)) < CART_RAM_EVERY_MS:
			continue
		e.set_meta("cart_ram", now)
		var away: = (e.position - at) * Vector3(1, 0, 1)
		world.damage_enemy(e, dmg, away.normalized() * CART_RAM_PUSH, "skill", basic_element(), "pushcart")
	world.damage_tag = keep[0]
	world.damage_by = keep[1]




func cart_ram_dmg() -> float:
	var lv: = int(skills.pushcart.level) if skills.has("pushcart") else 1
	var top: = GameData.MAX_SKILL_LEVEL
	var dmg: = CART_RAM_DMG + CART_RAM_PER * (mini(lv, top) - 1)
	if lv > top:
		dmg *= GameData.over_mult({}, "damage", lv - top, CART_RAM_OVER_STEP)
	return dmg * cart_speed_mult()




func cart_speed_mult() -> float:
	return maxf(1.0, move_speed / maxf(1.0, float(def.get("speed", 4.0))))




func homun_level() -> int:
	if skills.has("call_homunculus_x"):
		return GameData.MAX_SKILL_LEVEL + int(skills.call_homunculus_x.level)
	var lv: = int(skills.get("call_homunculus", {"level": 0}).level)
	return 1 if lv == 0 and embryo_baby() else lv








func embryo_baby() -> bool:
	return class_id == "merchant" and str(job2.get("id", "")) in ["", "alchemist", "creator"]\
	and equipment != null and equipment.has_item_or_soul("embryo")



func calls_homun() -> bool:
	return skills.has("call_homunculus") or skills.has("call_homunculus_x") or embryo_baby()



func homun_mutated() -> bool:
	return skills.has("call_homunculus_x")



func ro_stat(id: String) -> int:
	return 1 + int(stats[id]) * GameData.RO_STAT_PER_PICK




func capped_ro(id: String) -> float:
	return 1.0 + eff_stat(id) * GameData.RO_STAT_PER_PICK





func agi_aspd_cut() -> float:
	return (1.0 + eff_stat("agi") * GameData.AGI_ASPD_PER_POINT) / GameData.AGI_ASPD_DIV / 10.0



func aspd() -> float:
	var basic: Dictionary = def.basic
	var base: = float(basic.aspd) + float(weapon_feel().aspd)
	if not job2.is_empty():
		base += float(GameData.JOB_ASPD_BONUS["trans" if reborn else "job2"])
	var wd: = 200.0 - base
	var cut: = agi_aspd_cut()


	return 200.0 - wd * _keep(cut) * _keep(maxf(0.0, aspd_bonus + LORD_KNIGHT.berserk_aspd(self) + DRUID.fury_aspd(self)))





static func _keep(cut: float) -> float:
	return 1.0 - cut if cut <= 0.8 else 0.2 / (1.0 + 5.0 * (cut - 0.8))



func attack_delay() -> float:
	return maxf(GameData.MIN_ATTACK_DELAY, (200.0 - aspd()) * 0.02)








func swing_hits() -> float:
	var hits: = swing_hits_raw()




	if hits > GameData.SWING_SOFT_FROM:
		hits = GameData.SWING_SOFT_FROM + pow(hits - GameData.SWING_SOFT_FROM, GameData.SWING_SOFT_POW)
	return hits




func swing_hits_raw() -> float:
	var basic: Dictionary = def.basic
	var base: = float(basic.aspd) + float(weapon_feel().aspd)
	if not job2.is_empty():
		base += float(GameData.JOB_ASPD_BONUS["trans" if reborn else "job2"])
	var cut: = agi_aspd_cut()
	var raw: = (200.0 - base) * _keep(cut) * _keep(maxf(0.0, aspd_bonus + LORD_KNIGHT.berserk_aspd(self) + DRUID.fury_aspd(self))) * 0.02
	return maxf(1.0, GameData.MIN_ATTACK_DELAY / maxf(raw, 1e-09))



func poison_speed() -> float:
	return pow(swing_hits(), GameData.POISON_SPEED_POW)



func burn_crit(share: = GameData.BURN_CRIT) -> float:
	return 1.0 + share * maxf(0.0, crit_dmg - 1.0) * clampf(crit, 0.0, 1.0)




func poison_haste() -> float:
	return 1.0 + GameData.POISON_HASTE * maxf(0.0, haste_effective())


func burn_haste() -> float:
	return 1.0 + GameData.BURN_HASTE * maxf(0.0, haste_effective())




func homun_atk() -> float:
	return (float(def.basic.atk) + capped_ro("int") * GameData.BASIC_STR_ATK) * float(weapon_feel().dmg)



func basic_atk() -> float:
	var basic: Dictionary = def.basic




	var power: = maxf(capped_ro("str"), capped_ro("int")) if basic_by_int() else capped_ro("str")


	var bare: = bare_blade_mult() if effects.has("bare_blade") else 1.0

	return (float(basic.atk) + power * GameData.BASIC_STR_ATK) * (1.0 + float(effects.get("aura_blade", 0.0))) * _tongue_now * float(weapon_feel().dmg) * bare\
	* DRUID.basic_mult(self)






func swing_atk() -> float:
	return basic_atk() * (1.0 + float(effects.get("tyr_x", 0.0)))



var _tyr_count: = 0
const TYR_COLOR: = Color(1.0, 0.78, 0.35)







func _tyr_spear(world: World, target: Enemy, power: float) -> void :
	var way: = facing * Vector3(1, 0, 1)
	var reach: = GameData.TYR_SPEAR_LEN * sqrt(area_mult)
	if target != null and is_instance_valid(target):
		way = (target.position - position) * Vector3(1, 0, 1)
		reach = maxf(reach, way.length() + 2.0)
	if way.length_squared() < 0.0001:
		return
	way = way.normalized()
	var dmg: = swing_atk() * power * GameData.TYR_SPEAR_DMG * (float(effects.get("tyr_spear", 0.0)) + float(effects.get("tyr_spear_up", 0.0)))
	var el: = basic_element()
	var half: = GameData.TYR_SPEAR_WIDTH * 0.5
	var lines: = [way]
	if effects.has("tyr_fan"):
		lines.append(way.rotated(Vector3.UP, GameData.TYR_SPEAR_FAN))
		lines.append(way.rotated(Vector3.UP, - GameData.TYR_SPEAR_FAN))
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "tyr_spear"
	world.damage_by = self
	var struck: = {}
	for d: Vector3 in lines:
		for e in world.enemies_in_radius(position + d * reach * 0.5, reach * 0.5 + half + 1.0):
			if e.dead or struck.has(e):
				continue
			var rel: = (e.position - position) * Vector3(1, 0, 1)
			var along: = rel.dot(d)
			if along < -0.3 or along > reach or (rel - d * along).length() > half + e.radius:
				continue
			struck[e] = true
			world.damage_enemy(e, dmg, d * 3.0, "basic", el, "tyr_spear")
		Vfx.strike_line(world.fx_root, position, d, reach, GameData.TYR_SPEAR_WIDTH, TYR_COLOR)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	world.play_sound("bowling", 0.1, -6.0, 1.15)




func bare_blade_mult() -> float:

	return GameData.proc_level_mult(level) * (GameData.PROC_DMG if GameData.has_meta("bare_old") else GameData.BARE_BLADE_DMG)




func lk_buff_on(id: String, k: String) -> bool:
	return GameData.lk_buffs() and (job_line_id() in GameData.LK_BUFF_JOBS or GameData.LK_BUFF_ANY.has(id))\
	and (GameData.LK_BUFF_KEYS.get(id, []) as Array).has(k)


func lk_buff_mult(id: String) -> float:
	return 1.0 + (buff_mult_for("dmg", id) - 1.0) * GameData.lk_buff_share()





func skill_bonus_mult(id: String, key: String) -> float:
	if GameData.buff_scaled(id):
		return buff_mult_for(key, id)
	return lk_buff_mult(id) if lk_buff_on(id, key) else 1.0




func basic_stat() -> float:
	if basic_by_int():
		return maxf(eff_stat("str"), eff_stat("int"))
	return eff_stat("str")




func basic_by_int() -> bool:
	return skills.has("mace_mastery")






var _own_def: = {}
func _bow_style() -> void :
	if _own_def.is_empty():
		_own_def = def


	var bow: = bow_class() and holding_bow()
	if bow == bool(def.get("bow_style", false)):
		return
	if bow:
		var d: Dictionary = _own_def.duplicate()
		d["basic"] = GameData.BOW_ROGUE_BASIC
		d["ammo"] = "arrows"
		d["bow_style"] = true
		def = d
		if quiver.is_empty() or not ammo().has(arrow_id):
			quiver.clear()
			for a in ammo():
				quiver.append(str(a))
			arrow_id = start_arrow()
	else:
		def = _own_def





func _archer_dagger_style() -> void :
	if class_id != "archer":
		return
	if _own_def.is_empty():
		_own_def = def
	var dagger: = equipment != null and equipment.slots.get("weapon") != null\
	and GameData.weapon_kind(str(equipment.slots.weapon.id)) == "dagger"
	if dagger == bool(def.get("dagger_style", false)):
		return
	if dagger:
		var d: Dictionary = _own_def.duplicate()
		d["basic"] = GameData.ARCHER_DAGGER_BASIC
		d["dagger_style"] = true
		def = d
	else:
		def = _own_def





func _druid_style() -> void :
	if class_id != "druid":
		return
	if _own_def.is_empty():
		_own_def = def
	var shape: = DRUID.form(self)
	if shape == str(def.get("druid_form", "")):
		return
	if shape == "":
		def = _own_def
		return
	var d: Dictionary = _own_def.duplicate()
	d["basic"] = GameData.DRUID_BASIC[shape]
	d["druid_form"] = shape
	def = d




func bow_class() -> bool:
	return GameData.BOW_JOBS.has(str(job2.get("id", ""))) or (class_id == "thief" and job2.is_empty())


func holding_bow() -> bool:
	return equipment != null and equipment.slots.get("weapon") != null and GameData.weapon_kind(str(equipment.slots.weapon.id)) == "bow"





func bow_locked(id: String) -> bool:
	return GameData.BOW_JOBS.has(str(job2.get("id", ""))) and GameData.BOW_JOB_SKILLS.has(id) and not holding_bow()





func weapon_feel() -> Dictionary:
	var none: = {"aspd": 0.0, "dmg": 1.0, "reach": 0.0}
	if equipment == null or equipment.slots.weapon == null:
		return none
	var kind: = GameData.weapon_kind(str(equipment.slots.weapon.id))
	var base: = own_weapon_kind()
	var a: Dictionary = GameData.WEAPON_KIND_ATTACK.get(kind, {})
	var b: Dictionary = GameData.WEAPON_KIND_ATTACK.get(base, {})
	if kind == base or a.is_empty() or b.is_empty():
		return none
	return {"aspd": float(a.aspd) - float(b.aspd), "dmg": float(a.dmg) / float(b.dmg), "reach": float(a.reach) - float(b.reach)}






func knuckle_in_hand() -> bool:
	return equipment != null and equipment.slots.weapon != null and GameData.weapon_kind(str(equipment.slots.weapon.id)) == "knuckle"


func monk_combo_cap() -> int:
	return GameData.KNUCKLE_COMBOS if knuckle_in_hand() and not GameData.has_meta("knuckle_two_off") and not GameData.has_meta("knuckle_combo_off") else 1




func own_weapon_kind() -> String:
	var who: = str(job2.get("id", "")) if not job2.is_empty() else class_id
	var kinds: Array = GameData.JOB_WEAPON_KINDS.get(who, GameData.JOB_WEAPON_KINDS.get(class_id, []))
	return str(kinds[0]) if not kinds.is_empty() else ""





func ammo() -> Dictionary:
	return GameData.AMMO[def.get("ammo", "arrows")]





static func start_ammo(class_id: String) -> Dictionary:
	var all = Save.setting("start_ammo", {})
	var v = all.get(class_id, {}) if all is Dictionary else {}
	return (v as Dictionary).duplicate() if v is Dictionary else {}




func start_arrow() -> String:
	var pick = profile.get("start_ammo", {})
	var want: = str((pick as Dictionary).get(str(def.get("ammo", "arrows")), "")) if pick is Dictionary else ""
	return want if quiver.has(want) else str(ammo().keys()[0])




func can_switch_ammo() -> bool:
	return def.get("ammo", "") != "" or skills.has("making_arrow")


func add_arrow(id: String) -> bool:
	if quiver.has(id) or not ammo().has(id):
		return false
	quiver.append(id)
	return true


func set_arrow(id: String) -> void :
	if quiver.has(id):
		arrow_id = id



func cycle_arrow(step: int) -> bool:
	if not can_switch_ammo() or quiver.size() < 2:
		return false
	arrow_id = quiver[posmod(quiver.find(arrow_id) + step, quiver.size())]
	return true




func arrow_element() -> String:
	var a: = ammo_element()
	if a == "neutral" and equipment != null:
		return Equipment.weapon_element(equipment.slots.weapon)
	return a





func ammo_dot(source: String, tag: String) -> String:
	if not def.has("ammo") or not ammo().has(arrow_id):
		return ""
	var dot: = str(ammo()[arrow_id].get("dot", ""))
	if dot == "":
		return ""
	if source == "basic":
		return dot if bool(def.basic.get("ranged", false)) else ""
	if source == "skill":
		var sk: Dictionary = GameData.SKILLS.get(tag.trim_prefix("proc:").get_slice("@", 0), {})
		return dot if sk.get("uses_arrows", false) else ""
	return ""



func ammo_element() -> String:
	return str(ammo()[arrow_id].element) if ammo().has(arrow_id) else "neutral"





func arrow_bonus() -> float:
	var a: = ammo_element()
	if a == "neutral":
		return 1.0
	var m: = 1.0 + float(effects.get("arrow_dmg", 0.0))
	if equipment != null and Equipment.weapon_element(equipment.slots.weapon) == a:
		m *= 1.0 + GameData.ENDOW_MATCH
	return m




func poison_weapon() -> bool:
	return skills.has("enchant_poison") or skills.has("edp")




func basic_element() -> String:

	if mild_element != "" and powers.has("mild_wind"):
		return mild_element

	if effects.has("holy_weapon"):
		return "holy"
	if def.basic.ranged:
		return arrow_element()
	if equipment != null and equipment.slots.weapon != null:


		return Equipment.weapon_element(equipment.slots.weapon)
	return "neutral"




func summon_reach() -> float:
	return float(meta.get("reach", 0.0)) * GameData.REACH_SUMMON



func _basic_attack(delta: float, world: World) -> void :
	_attack_timer -= delta
	if _attack_timer > 0.0:
		return
	var basic: Dictionary = def.basic

	var scope: = float(meta.get("reach", 0.0))
	var reach: = float(basic.range) + float(weapon_feel().reach) + (scope * GameData.REACH_RANGED if basic.ranged else 0.6 + scope * GameData.REACH_MELEE)
	var target: = world.nearest_enemy(position, reach)




	if target == null and not basic.ranged:
		for big in world.nearest_enemies(position, reach * (1.0 + GameData.MELEE_BOSS_REACH), 8):
			if big.is_boss:
				target = big
				break
	if target == null:
		_attack_timer = 0.1
		return
	_attack_timer = attack_delay()
	attack_serial += 1
	var first: = target

	if Uniques.cannon(self) != "":
		Uniques.overload_swing(world, self, target)
	var to: = (target.position - position) * Vector3(1, 0, 1)
	play_attack(to)


	var flow: = swing_hits()
	var hits: = int(flow)
	if randf() < flow - hits:
		hits += 1
	var power: = 1.0
	if hits > GameData.MAX_SWING_HITS:
		power = float(hits) / GameData.MAX_SWING_HITS
		hits = GameData.MAX_SWING_HITS
	_hit_power = power
	if has_dish("steamed_tongue"):

		var r: Dictionary = GameData.RECIPES.steamed_tongue
		var was: = tongue_charge if world.time < _tongue_until else 0.0
		tongue_charge = minf(float(r.cap), was + float(r.step))
		_tongue_until = world.time + float(r.window)
		_tongue_now = 1.0 + tongue_charge
		if tongue_charge >= float(r.cap) and was < float(r.cap):
			world.number(position + Vector3(0, 2.0, 0), tr("¡Ñam!"), Color(1.0, 0.7, 0.4), true)
	if basic.get("bullet", false):

		world.damage_tag = "basic"
		world.damage_by = self
		world.hitscan(self, target, swing_atk() * arrow_bonus() * power, basic_bounces(), basic_element(), {"basic": true})
		for i in range(1, hits):
			world.hitscan(self, target, swing_atk() * arrow_bonus() * power, basic_bounces(), basic_element(), {"basic": true}, 
				0.0, GameData.MIN_ATTACK_DELAY * i / hits)

		var extra: = _basic_extra_targets(world, target, reach)
		for k in extra.size():
			world.hitscan(self, extra[k], swing_atk() * arrow_bonus() * power * basic_extra_dmg(extra.size()), basic_bounces(), basic_element(), 
				{"basic": true}, 0.0, GameData.MIN_ATTACK_DELAY * (k + 1) / (extra.size() + 1))
		world.play_sound(str(GameData.GUN_SOUNDS.get(gun_look(), basic.sound)), 0.12, -8.0)




		for i in double_hits():
			world.hitscan(self, target, swing_atk() * arrow_bonus() * double_power, basic_bounces(), basic_element(), {"basic": true}, 0.0, 0.1 * (i + 1))


		var left: = equipment.offhand() if equipment != null else {}
		if not left.is_empty():
			var lm: = equipment.offhand_mult(left)
			for i in hits:
				world.hitscan(self, target, swing_atk() * arrow_bonus() * power * lm, basic_bounces(), basic_element(), {"basic": true}, 
					0.0, GameData.MIN_ATTACK_DELAY * (i + 0.5) / hits)
			world.play_sound(str(GameData.GUN_SOUNDS.get(str(GameData.GUN_LOOKS.get(str(left.id), "")), basic.sound)), 0.12, -10.0)

			World.Rebel.drum_shot(world, self, target, swing_atk() * arrow_bonus() * power * hits, reach, "basic")
	elif basic.ranged:
		var dir: = to.normalized()
		var shoot: = func(d: Vector3, dmg: float, delay: float, at: Enemy):
			world.spawn_projectile({
				"source": "basic", 
				"pos": position + BOW_MUZZLE_UP + d * BOW_MUZZLE_AHEAD, "dir": d, "speed": 20.0 * proj_mult, 
				"damage": dmg, "pierce": 0, "size": 0.22, "color": Color(0.95, 0.9, 0.75), 
				"slow": 0.0, "knock": 1.0, "arrow": not basic.get("bullet", false) and not basic.has("image"), "delay": delay, 

				"image": str(basic.get("image", "")), "tex_scale": float(basic.get("image_scale", 1.0)), 
				"hit_fx": "", "hit_fx_intensity": 1.0, 
				"hit_sound": basic.get("hit_sound", ""), "basic": true, "element": basic_element(), "tag": "basic", 
				"bounces": basic_bounces(), 

				"seek": at, 
			})
		for i in hits:

			var d: = dir.rotated(Vector3.UP, 0.0 if i == 0 else (0.05 if i % 2 == 1 else -0.05) * ceilf(i / 2.0))
			shoot.call(d, swing_atk() * arrow_bonus() * power, GameData.MIN_ATTACK_DELAY * i / hits, target)


		if bow_class() and holding_bow() and not GameData.has_meta("stalker_v0"):
			for i in double_hits():
				shoot.call(dir, swing_atk() * arrow_bonus() * power * double_power, 0.1 * (i + 1), target)

		var extra: = _basic_extra_targets(world, target, reach)
		for k in extra.size():
			var e: Enemy = extra[k]
			var away: = (e.position - position) * Vector3(1, 0, 1)
			shoot.call(away.normalized() if away.length() > 0.05 else dir, swing_atk() * arrow_bonus() * power * basic_extra_dmg(extra.size()), 
				GameData.MIN_ATTACK_DELAY * (k + 1) / (extra.size() + 1), e)
		world.play_sound(basic.sound, 0.25, -8.0)
	else:
		world.damage_tag = "basic"
		world.damage_by = self
		world.damage_enemy(target, swing_atk() * power, to.normalized() * 2.0, "basic", basic_element())
		world.play_sound(basic.sound, 0.12, -6.0)
		on_basic_hit(world, target)
		_cleave(world, target, reach, power)

		if GameData.paladin_v2() and skills.has("spear_quicken_x"):
			PALADIN.spear_line(world, self, target, power)


		if float(effects.get("th_share", 0.0)) > 0.0:
			LORD_KNIGHT.two_hand_swing(world, self, target, power)



		for i in range(1, hits):
			if target == null or not is_instance_valid(target) or target.dead:
				target = world.nearest_enemy(position, reach)
				if target == null:
					break
			world.damage_enemy(target, swing_atk() * power, Vector3.ZERO, "basic", basic_element())
			on_basic_hit(world, target)
			_cleave(world, target, reach, power)


		var blows: = int(meta.get("melee_hits", 0.0)) + maxi(0, extra_count - int(meta.get("count", 0.0)))
		var blow_k: = basic_extra_dmg(blows)
		for i in blows:
			if target == null or not is_instance_valid(target) or target.dead:
				target = world.nearest_enemy(position, reach)
				if target == null:
					break
			world.damage_enemy(target, swing_atk() * power * blow_k, Vector3.ZERO, "basic", basic_element())
			on_basic_hit(world, target)
			_cleave(world, target, reach, power * blow_k)


		for i in double_hits():
			if target == null or not is_instance_valid(target) or target.dead:
				target = world.nearest_enemy(position, reach)
				if target == null:
					break
			world.damage_enemy(target, swing_atk() * double_power, Vector3.ZERO, "basic", basic_element())
			on_basic_hit(world, target)

		var left: = equipment.offhand() if equipment != null else {}
		if not left.is_empty():
			if target == null or not is_instance_valid(target) or target.dead:
				target = world.nearest_enemy(position, reach)
			if target != null:
				world.damage_enemy(target, swing_atk() * equipment.offhand_mult(left), Vector3.ZERO, "basic", basic_element())
				on_basic_hit(world, target)

	if float(effects.get("tyr_spear", 0.0)) > 0.0:
		_tyr_count += 1
		if _tyr_count >= (GameData.TYR_SPEAR_EVERY_FULL if effects.has("tyr_fan") else GameData.TYR_SPEAR_EVERY):
			_tyr_count = 0
			_tyr_spear(world, first, power)
	_tongue_now = 1.0











const DOUBLE_MAX_HITS: = 9
var double_power: = 1.0
func double_hits() -> int:
	var c: = maxf(0.0, float(effects.get("double", 0.0)))
	double_power = maxf(1.0, c / DOUBLE_MAX_HITS)
	var n: = int(c)
	if randf() < c - float(n):
		n += 1

	var chain: = float(effects.get("lg_chain_double", 0.0))
	if n > 0 and chain > 0.0:
		while n < DOUBLE_MAX_HITS and randf() < chain:
			n += 1
	return mini(n, DOUBLE_MAX_HITS)





func _cleave(world: World, target: Enemy, reach: float, power: float) -> void :
	var extra: = agi_extra() + free_slot_bonus() + int(effects.get("cleave_extra", 0.0))
	if extra <= 0:
		return
	var sweep: = (reach + GameData.AGI_CLEAVE_SWEEP + float(effects.get("cleave_reach", 0.0))) * sqrt(area_mult)
	sweep += float(GameData.PACTS.solitude.per_free.area) * free_slot_bonus() + float(meta.get("reach", 0.0)) * GameData.REACH_SWEEP
	var share: = GameData.AGI_CLEAVE_DMG + float(effects.get("cleave_dmg", 0.0))
	var near: = world.enemies_in_radius(position, sweep).filter( func(e): return e != target)


	if near.size() > extra:


		var keys: = []
		for i in near.size():
			keys.append(Vector2(position.distance_squared_to(near[i].position), i))
		keys.sort()
		var pick: = []
		for k in extra:
			pick.append(near[int(keys[k].y)])
		near = pick




	var blow: = swing_atk() * share * power
	var el: = basic_element()
	if world._core_on and not GameData.has_meta("hit_pool_off"):
		world._core.pool_basic_many(near, blow, el, self, position, 1.2)
		return
	for e in near:
		world.pool_basic(e, blow, ((e.position - position) * Vector3(1, 0, 1)).normalized() * 1.2, el, self)








func basic_extra_dmg(n: int) -> float:
	if n <= 0 or star_extra <= 0.0:
		return GameData.BASIC_EXTRA_DMG
	return minf(1.0, GameData.BASIC_EXTRA_DMG + star_extra / float(n))


func _basic_extra_targets(world: World, target: Enemy, reach: float) -> Array[Enemy]:
	var out: Array[Enemy] = []
	if extra_count <= 0:
		return out
	for e in world.nearest_enemies(position, reach, extra_count + 1):
		if e != target and out.size() < extra_count:
			out.append(e)
	while out.size() < extra_count:
		out.append(target)
	return out








func _wing_cards() -> Array:
	if equipment == null or equipment.slots.get("wings") == null:
		return []
	var w: Dictionary = equipment.slots.wings
	if float(GameData.wing_fx(int(w.get("refine", 0))).get("wing_card", 0.0)) <= 0.0:
		return []
	return (w.get("cards", []) as Array).duplicate()



func card_k(c: String) -> float:
	return GameData.card_star_mult(int(card_stars.get(c, 0)))


static func _proc_more(pr: Dictionary, more: float) -> Dictionary:
	if more <= 0.0:
		return pr
	var out: = pr.duplicate()
	out["chance"] = float(pr.chance) * (1.0 + more)
	return out





static func _merge_procs(list: Array) -> Array:
	var out: Array = []
	var at: = {}
	for pr in list:
		var rest: Dictionary = pr.duplicate()
		rest.erase("chance")
		var key: = var_to_str(rest)
		if at.has(key):
			var m: Dictionary = out[at[key]]
			m["chance"] = float(m.chance) + float(pr.chance)
			m["k"] = int(m.get("k", 1)) + 1
		else:
			at[key] = out.size()
			out.append(pr.duplicate())
	return out




func refund_cooldowns(share: float) -> void :
	for id in skills:
		if GameData.SKILLS[id].type == "passive":
			continue
		var s: Dictionary = skills[id]
		if float(s.cd) > 0.0:
			s.cd = maxf(0.0, float(s.cd) - share * sv(id, "cooldown", int(s.level)) * cd_for(id))


func agi_special() -> float:
	var start: = int((def.get("stats", {}) as Dictionary).get("agi", 0))
	var brought: = maxf(0.0, float(base_stats.get("agi", 0)) - start)
	return _capped(brought) + _capped(run_stat("agi"))




func agi_extra() -> int:
	return int(agi_special()) / GameData.AGI_CLEAVE_EVERY




func basic_bounces() -> int:
	return int(effects.get("bounce", 0.0)) + agi_bounces() + free_slot_bonus()






func agi_bounces() -> int:
	var agi: = agi_special()
	var n: = 0
	var need: = 0.0
	while true:
		need += ceili(float(n + 1) / GameData.AGI_BOUNCE_STEP)
		if agi < need:
			return n
		n += 1
	return n



static func agi_for_bounces(n: int) -> float:
	var total: = 0
	for i in range(1, n + 1):
		total += ceili(float(i) / GameData.AGI_BOUNCE_STEP)
	return total



func free_slot_bonus() -> int:
	if not pacts.has("solitude"):
		return 0
	return free_attack_slots() * int(GameData.PACTS.solitude.per_free.targets)



func arsenal_on() -> bool:
	return pacts.has("arsenal") and attack_skill_count() >= max_skills()





func attack_skill_count() -> int:
	var attacks: = 0
	for id in skills:
		if counts_as_attack(id):
			attacks += 1
	return attacks





static func counts_as_attack(id: String) -> bool:
	var d: Dictionary = GameData.SKILLS[id]
	var t: = str(d.type)
	return t != "passive" and not t in GameData.SOLITUDE_FREE_TYPES and not d.get("combo_only", false)



func free_attack_slots() -> int:
	return maxi(0, max_skills() - attack_skill_count())



func devotion_slots() -> int:
	return free_attack_slots() if pacts.has("devotion") else 0



func obsession_on() -> bool:
	return pacts.has("obsession") and attack_skill_count() == 1




var vengeance: = 0:
	set(v):
		if v != vengeance:
			vengeance = v
			core_rev += CORE_HOT
var _vengeance_until: = -9.0
func vengeance_mult() -> float:
	if vengeance <= 0 or World.game_ms() * 0.001 >= _vengeance_until:
		return 1.0
	return 1.0 + float(GameData.PACTS.vengeance.vengeance.per) * vengeance


func _vengeance_hit(world: World) -> void :
	var v: Dictionary = GameData.PACTS.vengeance.vengeance
	var now: = World.game_ms() * 0.001
	var had: = vengeance if now < _vengeance_until else 0
	if not hit_ready("vengeance"):
		return
	vengeance = mini(int(v.max), had + 1)
	_vengeance_until = now + float(v.time)

	if vengeance == int(v.max) and had < vengeance:
		world.label_over(self, tr("¡Venganza!"), Color(1.0, 0.35, 0.3))










func on_basic_hit(world: World, target: Enemy = null, times: = 1, owe: = false) -> void :
	world.damage_tag = "basic"
	world.damage_by = self

	for _t in times:

		if ashura_t > 0.0:
			_ashura_jab()

		if class_id == "druid" and target != null and is_instance_valid(target):
			DRUID.on_basic_hit(world, self, target)
			world.damage_tag = "basic"
			world.damage_by = self

		if powers.has("martyr"):
			PALADIN.martyr_wave(world, self, target)
			world.damage_tag = "basic"
			world.damage_by = self
		if target != null and is_instance_valid(target) and not target.dead:

			var hs: = float(effects.get("hindsight", 0.0))
			if hs > 0.0 and _hindsight_cd <= 0.0 and randf() < hs * (1.0 + float(effects.get("proc_chance", 0.0))):
				_hindsight_cd = GameData.HINDSIGHT_CD
				var lv: = maxi(1, int(skills.get("hindsight", {"level": 1}).level))
				var hs_id: = str(GameData.HINDSIGHT_SKILLS.pick_random())
				Skills.cast(world, self, hs_id, lv, "hindsight")


				if float(effects.get("sage_double", 0.0)) > 0.0:
					_double_cast(hs_id, world, "hindsight", lv)

			var keep: = float(effects.get("plag_proc", 0.0))



			var now_s: = world.clock


			if keep > 0.0 and GameData.has_meta("preserve_split"):
				for id in _copied().filter( func(c): return GameData.SKILLS[c].has("damage")):
					if now_s >= float(_preserve_each.get(id, -9.0)) and randf() < keep * (1.0 + float(effects.get("proc_chance", 0.0))):
						_preserve_each[id] = now_s + GameData.PRESERVE_CD
						if GameData.has_meta("preserve_log"):
							GameData.set_meta("preserve_log", int(GameData.get_meta("preserve_log")) + 1)
						_proc_cast(world, str(id), int(skills.get("preserve", {"level": 1}).level))
			elif keep > 0.0 and now_s >= _preserve_at and randf() < keep * (1.0 + float(effects.get("proc_chance", 0.0))):



				var copied: Array = _copied().filter( func(id): return GameData.SKILLS[id].has("damage"))
				if not copied.is_empty():
					_preserve_at = now_s + GameData.PRESERVE_CD
					if GameData.has_meta("preserve_log"):
						GameData.set_meta("preserve_log", int(GameData.get_meta("preserve_log")) + 1)
					_proc_cast(world, str(copied.pick_random()), int(skills.get("preserve", {"level": 1}).level))


			var ab: = float(effects.get("auto_blitz", 0.0))



			var hunt: = 1.0




			var b_odds: = (ab + GameData.AUTO_BLITZ_LUK * eff_stat("luk")) * hunt * _hit_power if ab > 0.0 else 0.0
			var b_n: = mini(int(b_odds) + (1 if randf() < b_odds - int(b_odds) else 0), GameData.PROC_POWER_CASTS_MAX)
			if b_n > 0:







				if world.clock < _blitz_at:
					_blitz_saved = mini(_blitz_saved + b_n, GameData.BLITZ_SAVED_MAX)
				else:
					_blitz_saved = mini(_blitz_saved + b_n - 1, GameData.BLITZ_SAVED_MAX)
					_blitz_at = world.clock + GameData.BLITZ_GAP




					set_meta("blitz_mult", 1.0 + _blitz_saved)
					_blitz_saved = 0


					set_meta("blitz_target", target)
					for bid in ["blitz_beat_x", "blitz_beat"]:
						if skills.has(bid):
							Skills.cast(world, self, bid, int(skills[bid].level), "blitz_beat")
							break
					remove_meta("blitz_target")


			var triple: = float(effects.get("triple", 0.0)) * (GameData.LG_FURY_START if effects.has("lg_berserk") else 1.0)

			triple *= 1.0 + GameData.COMBO_ASPD_START * maxf(0.0, aspd_bonus)
			if _monk_live < monk_combo_cap() and randf() < triple:
				world.monk_combo(self, target)


		if not _combo_busy and _stance_rest <= 0.0:
			var kick: = _roll_stance(false)
			if kick != "":
				world.taekwon_kick(self, target if target != null and is_instance_valid(target) and not target.dead else null, kick)
	world.damage_tag = "basic"
	world.damage_by = self
	if owe:
		_basic_owed += times
		_basic_owed_at = target
		_basic_owed_fx = [Vfx.dim, Vfx.hero]
	else:
		_basic_area_procs(world, target, times)
	if target != null and randf() < 1.0 - pow(1.0 - minf(1.0, float(effects.get("stun_hit", 0.0))), times):
		world.apply_status(target, "stun", 1.5)
	var poison: = float(effects.get("poison_hit", 0.0))
	if poison > 0.0 and target != null:

		world.damage_tag = "poison"
		world.damage_by = self

		for _t in times:
			if randf() < swing_dot_weight(target, "poison"):
				world.apply_poison(target, basic_atk() * poison * poison_speed(), GameData.POISON_HIT_TIME)
		world.damage_tag = "basic"
		world.damage_by = self
	if has_uniq:
		for _t in times:
			Uniques.on_basic_hit(world, self, target)







var _basic_owed: = 0
var _basic_owed_at = null
var _basic_owed_fx: = [1.0, true]
func flush_basic(world: World) -> void :
	if _basic_owed <= 0:
		return
	var n: = _basic_owed
	var t = _basic_owed_at
	_basic_owed = 0
	_basic_owed_at = null
	world.damage_tag = "basic"
	world.damage_by = self
	_basic_area_procs(world, t if is_instance_valid(t) else null, n)




func _basic_area_procs(world: World, target: Enemy, times: int) -> void :
	var splash: = float(effects.get("splash", 0.0))

	if free_slot_bonus() > 0 and def.basic.get("ranged", false):
		splash = maxf(splash, 0.6 + float(GameData.PACTS.solitude.per_free.area) * free_slot_bonus())
	if splash > 0.0 and target != null:


		var weapon_boom: = float(effects.get("splash", 0.0))
		var now: = Time.get_ticks_msec()
		if weapon_boom > 0.0 and now - _boom_at >= int(GameData.SPLASH_FX_GAP * 1000.0):
			_boom_at = now
			world.spawn_fx("blastmine", target.position, clampf(weapon_boom * 0.45, 0.5, 1.0), 0.85)
			world.play_sound("forge_blast", GameData.SPLASH_FX_GAP, -17.0, randf_range(1.2, 1.4))


		var blow: = basic_atk() * 0.6 * times
		var el: = basic_element()
		var around: = world.enemies_in_radius(target.position, splash)
		around.erase(target)
		if world._core_on and not GameData.has_meta("hit_pool_off"):
			world._core.pool_basic_many(around, blow, el, self, target.position, 0.0)
		else:
			for e in around:
				world.pool_basic(e, blow, Vector3.ZERO, el, self)
	var proc_more: = 1.0 + float(effects.get("proc_chance", 0.0))

	if bis_t > 0.0 and effects.has("lg_lyre"):
		proc_more *= GameData.LG_LYRE_PROCS





	for pr in procs:
		var odds: = float(pr.chance) * proc_more * _hit_power * times
		var n: = mini(int(odds) + (1 if randf() < odds - int(odds) else 0), GameData.PROC_POWER_CASTS_MAX * int(pr.get("k", 1)) * times)
		if n <= 0:
			continue
		var pskill: = str(pr.skill)

		if pr.get("card", false) and owns_skill(pskill):
			continue


		if pskill == "investigate" and effects.has("lg_kaiser"):
			kaiser_blast = splash
		_proc_cast(world, pskill, int(pr.get("level", 1)), false, n)
		kaiser_blast = 0.0






const DOT_SWING_MS: = 250
func swing_dot_weight(e: Enemy, kind: String, n: = 1) -> float:

	var m: PackedInt64Array = e.dot_swing_bleed if kind == "bleed" else e.dot_swing_poison
	var k0: = 0


	var now: = Time.get_ticks_msec()
	var me: = get_instance_id()
	if m[0] == me and m[1] == attack_serial and now - m[3] < DOT_SWING_MS:
		k0 = int(m[2])
	m[3] = now if k0 == 0 else m[3]
	m[0] = me
	m[1] = attack_serial
	m[2] = k0 + n
	if kind == "bleed":
		e.dot_swing_bleed = m
	else:
		e.dot_swing_poison = m
	return pow(float(k0 + n), GameData.DOT_SWING_POW) - pow(float(k0), GameData.DOT_SWING_POW)




func vit_shield_mult() -> float:
	return 1.0 + GameData.VIT_SHIELD * eff_stat("vit")


func shield_x() -> Dictionary:
	return GameData.SHIELD_X.get(shield_src, {}) if shield > 0.0 else {}



func _shield_broke(world: World, x: Dictionary) -> void :
	var col: Color = x.color
	var r: = GameData.SHIELD_BURST_RADIUS * sqrt(area_mult)
	var dmg: = _shield_stored * float(x.get("burst", 0.0))
	var src: = shield_src
	_shield_stored = 0.0
	Vfx.ring(world.fx_root, position, r * 1.25, col.lightened(0.3), 0.45)
	world.play_sound("guard_block", 0.1, -2.0)
	if x.has("heal"):
		heal(max_hp * float(x.heal), world)
	if dmg <= 0.0:
		return
	Vfx.burst(world.fx_root, position, r, col)
	world.shake(0.3)
	var tag: = world.damage_tag
	var by: = world.damage_by
	world.damage_tag = src
	world.damage_by = self
	for e in world.enemies_in_radius(position, r):
		world.damage_enemy(e, dmg, ((e.position - position) * Vector3(1, 0, 1)).normalized() * 5.0, "skill", "neutral", src)
	world.damage_tag = tag
	world.damage_by = by




func summon_power(extra: = 0.0) -> float:
	return 1.0 + float(effects.get("summon_dmg", 0.0)) + extra



func hunt_mult(e: Enemy) -> float:
	var id: = e.get_instance_id()
	_hunt_streak = mini(GameData.HUNT_MAX, _hunt_streak + 1) if id == _hunt_id else 1
	_hunt_id = id
	return 1.0 + GameData.HUNT_STEP * (_hunt_streak - 1)











static func pick_paths(cid: String) -> Dictionary:
	var all = Save.setting("pick_paths", {})
	var mine = all.get(cid, {}) if all is Dictionary else {}
	return mine if mine is Dictionary else {}


static func pick_target(cid: String) -> int:
	return clampi(int(pick_paths(cid).get("target", 0)), 0, maxi(0, GameData.job_paths(cid).size() - 1))



static func pick_auto_job(cid: String) -> bool:
	return bool(pick_paths(cid).get("auto_job", false))




static func pick_key(cid: String, path: int) -> String:
	if bool(pick_paths(cid).get("split", false)) and GameData.job_paths(cid).size() > 1:
		return "%s@%d" % [cid, clampi(path, 0, GameData.job_paths(cid).size() - 1)]
	return cid



func pick_cid() -> String:
	return Player.pick_key(class_id, job_path if not job2.is_empty() else Player.pick_target(class_id))



func pick_limits() -> Dictionary:
	var all = Save.setting("pick_limits", {})
	var mine = all.get(pick_cid(), {}) if all is Dictionary else {}
	return mine if mine is Dictionary else {}



func pick_order() -> Array:
	var all = Save.setting("pick_order", {})
	var mine = all.get(pick_cid(), []) if all is Dictionary else []
	return mine if mine is Array else []




func pick_bans() -> Array:
	var all = Save.setting("pick_bans", {})
	var mine = all.get(pick_cid(), []) if all is Dictionary else []
	return mine if mine is Array else []



func pick_fill() -> bool:
	return bool(Save.setting("pick_fill", true))




func raisable_skills() -> Array:
	var ids: Array = []
	for o in _choice_pool():
		var id: = base_skill(str(o.id))
		if ids.has(id) or banished.has(_choice_key(o)):
			continue
		if str(o.kind) == "stat" or (str(o.kind) in ["skill", "evolve"] and (skills.has(id) or skills.has(id + "_x"))):
			ids.append(id)
	var order: = pick_order()
	var first: = order.filter( func(id): return ids.has(id))
	return first + ids.filter( func(id): return not first.has(id))



func huuma_on() -> bool:
	return equipment != null and equipment.has_huuma()


func huuma_element() -> String:
	return Equipment.weapon_element(equipment.slots.weapon)




func cosmos_kick() -> void :
	var add: = minf(GameData.U_COSMOS_KICK_EXT, union_ext_left)
	if add <= 0.0 or not powers.has("union"):
		return
	union_ext_left -= add
	powers["union"] = float(powers.union) + add



func kick_landed(world: World) -> void :
	if not effects.has("kick_fury"):
		return
	if world.time >= _kick_until:
		kick_streak = 0
	var before: = kick_streak
	kick_streak = mini(kick_cap(), kick_streak + 1)
	_kick_until = world.time + GameData.KICK_FURY_TIME


	if kick_streak != before and kick_streak % 5 == 0:
		world.label_over(self, tr("Racha x%d") % kick_streak, Color(1.0, 0.6, 0.3))





func kick_cap() -> int:
	var cap: = GameData.KICK_FURY_MAX + int(effects.get("kick_cap", 0.0))
	if str(job2.get("id", "")) == "soul_linker":
		cap = maxi(cap, GameData.KICK_FURY_MAX + GameData.KICK_CAP_FISTS)
	return cap




func kick_now(now: float) -> int:
	if has_meta("net_kick"):
		return int(get_meta("net_kick"))
	return kick_streak if now < _kick_until else 0



func kick_mult(now: float, boss: bool) -> float:
	if kick_streak <= 0 or now >= _kick_until:
		return 1.0
	return 1.0 + float(effects.get("kick_fury", 0.0)) * kick_streak * (GameData.KICK_FURY_BOSS if boss else 1.0)










func _proc_cast(world: World, skill: String, level: int, when_hit: = false, times: = 1) -> void :


	if not when_hit:
		var g = _proc_gate.get(skill)
		if g != null and World.game_ms() < int(g[0]) and int(g[0]) == int(_proc_next.get(g[1], 0)):
			_proc_saved[g[1]] = int(_proc_saved.get(g[1], 0)) + times
			return
	var cast: = skill





	var lex: = str(GameData.SKILLS.get(skill + "_x" if skills.has(skill + "_x") else skill, {}).get("type", "")) == "lex"
	if lex and times > 1:
		lex_batch = times
		times = 1
	if skills.has(skill + "_x"):
		cast = skill + "_x"
		level = int(skills[cast].level)
	elif skills.has(skill):
		level = maxi(level, int(skills[skill].level))





	var sk: Dictionary = GameData.SKILLS.get(cast, {})



	if not when_hit and (sk.has("damage") or str(sk.get("type", "")) == "heal"):

		var now: = World.game_ms()
		if now < int(_proc_next.get(cast, 0)):
			_proc_saved[cast] = int(_proc_saved.get(cast, 0)) + times
			return


		var ground: = str(sk.get("type", "")) == "ground" and not sk.has("heal_amount")
		_proc_next[cast] = now + (GameData.PROC_GROUND_GAP_MS if ground else GameData.PROC_GAP_MS)
		if not lex and not GameData.has_meta("proc_v1"):
			_proc_gate[skill] = [_proc_next[cast], cast]

		var held: = pow(1.0 + int(_proc_saved.get(cast, 0)), GameData.PROC_HELD_POW)

		_proc_saved[cast] = times - 1
		times = 1


		if str(sk.get("type", "")) == "melee_arc":
			proc_stack = held
		else:
			proc_bake = held


	var tag: = world.damage_tag
	var by: = world.damage_by



	var keep_fx: = world.hero_fx_begin(self)
	world.damage_by = by
	var keep_proc: = Vfx.proc
	Vfx.proc = true
	if self == world.player:
		Vfx.dim *= world.fx_alpha_proc
	for i in times:
		Skills.cast(world, self, cast, level, "proc:" + skill + ("@hit" if when_hit else ""))
		world.damage_tag = tag
		world.damage_by = by
	Vfx.proc = keep_proc
	world.hero_fx_end(keep_fx)
	proc_stack = 1.0
	proc_bake = 1.0
	lex_batch = 1









var _opm: = {}
var _opm_frame: = -1

var lex_batch: = 1
func own_proc_mult(when_hit: bool, skill: String) -> float:
	var cache: = not when_hit and proc_stack == 1.0
	if cache:
		var f: = Engine.get_process_frames()
		if f != _opm_frame:
			_opm_frame = f
			_opm.clear()
		var key: = skill if not powers.has("steel_body") else skill + "|steel"
		var got = _opm.get(key)
		if got != null:
			return got
		var v: = _own_proc_mult(when_hit, skill)
		_opm[key] = v
		return v
	return _own_proc_mult(when_hit, skill)


func _own_proc_mult(when_hit: bool, skill: String) -> float:
	var k: = proc_kind_mult(when_hit, skill)
	for id in [skill + "_x", skill]:
		if skills.has(id):



			_sk_for_proc = true
			var own: = skill_mult_plain(id) * proc_stack * (1.0 + float(effects.get("proc_power", 0.0)))
			_sk_for_proc = false
			if powers.has("steel_body"):
				own *= 1.0 + steel_proc
			return maxf(k, own)
	return k







func proc_breakdown(when_hit: bool, skill: String) -> Dictionary:
	var parts: Array = []
	var magic: = skill != "" and GameData.proc_by_int(skill)
	if when_hit:
		parts.append(["hit", (hit_proc_mult + (proc_int_hit if magic else 0.0)) * (1.0 + float(effects.get("hit_proc_power", 0.0)))])
		var root: = GameData.PROC_HIT_HP_ROOT
		if pacts.has("retaliation"):
			root = float(GameData.PACTS.retaliation.retaliate.hp_root)
		parts.append(["hp", 1.0 + sqrt(maxf(0.0, scaling_hp())) * root])
	else:
		parts.append(["basic", basic_mult + proc_dmg_bonus + (proc_int_basic if magic else 0.0)])
	parts.append(["level", GameData.proc_level_mult(level)])
	parts.append(["proc", GameData.PROC_DMG * float(GameData.PROC_SKILL_DMG.get(skill, 1.0)) * (1.0 + float(effects.get("proc_power", 0.0)))])
	if powers.has("steel_body"):
		parts.append(["steel", 1.0 + steel_proc])
	parts.append(["dmg", dmg_mult])
	var k: = proc_kind_mult(when_hit, skill)
	var own: = own_proc_mult(when_hit, skill)
	return {"total": own * dmg_mult, "parts": parts, "own": own > k + 0.0001}


const SNIPER: = preload("res://scripts/core/sniper.gd")

const TK_COUNTER: = preload("res://scripts/core/tk_counter.gd")

const SKILL_REWORK: = preload("res://scripts/core/skill_rework.gd")




func rework_echo(world: World, id: String, lv: int) -> void :
	SKILL_REWORK.echo_now(world, self, id, lv)



func rework_show(world: World, b: String, i: int, foe_at: Vector3) -> void :
	SKILL_REWORK.show_layer(world, self, b, i, foe_at)



const PLAG_REWORK: = preload("res://scripts/core/plag_rework.gd")



func plag_show(world: World, b: String, i: int, foe_at: Vector3) -> void :
	PLAG_REWORK.show_layer(world, self, b, i, foe_at)





func own_auto_mult(tag: String) -> float:
	return maxf(skill_mult_for(tag), basic_mult * GameData.PROC_DMG * (1.0 + float(effects.get("proc_power", 0.0))) * (1.0 + card_skill_bonus(tag))
		* SNIPER.blitz_amp(_skill_amp))








func card_skill_mult(id: String) -> float:
	if base_skill(id) == "blitz_beat":
		return own_auto_mult("blitz_beat") * (1.0 + float(effects.get("falcon_dmg", 0.0)))
	return skill_mult_for(id)





func proc_kind_mult(when_hit: bool, skill: = "") -> float:
	var k: = GameData.proc_level_mult(level) * GameData.PROC_DMG * float(GameData.PROC_SKILL_DMG.get(skill, 1.0))
	k *= (1.0 + float(effects.get("proc_power", 0.0))) * proc_stack

	if powers.has("steel_body"):
		k *= 1.0 + steel_proc

	var magic: = skill != "" and GameData.proc_by_int(skill)
	if not when_hit:


		return (basic_mult + proc_dmg_bonus + (proc_int_basic if magic else 0.0)) * k
	var root: = GameData.PROC_HIT_HP_ROOT
	if pacts.has("retaliation"):
		root = float(GameData.PACTS.retaliation.retaliate.hp_root)

	return (hit_proc_mult + (proc_int_hit if magic else 0.0)) * k * (1.0 + sqrt(maxf(0.0, scaling_hp())) * root) * (1.0 + float(effects.get("hit_proc_power", 0.0)))






func proc_summary() -> Array:
	var out: Array = []
	var from: Array = []
	var sockets: Array = equipment.socketed_cards() if equipment != null else []
	for c in album_cards + sockets:
		from.append([GameData.CARDS[c].name, GameData.CARDS[c]])
	if equipment != null:
		for k in equipment.slots:
			var it = equipment.slots[k]
			if it == null:
				continue


			if Equipment.is_soul(it):
				if equipment.soul_active(it):
					from.append([Equipment.item_name(it), GameData.ITEMS.get(str(Equipment.item_def(it).soul_of), {})])
				continue
			from.append([Equipment.item_name(it), Equipment.item_def(it)])
	for f in from:
		out.append_array(proc_entries(str(f[0]), f[1]))
	return out







func proc_entries(source: String, d: Dictionary) -> Array:
	var out: Array = []
	var on_basic: = 1.0 + float(effects.get("proc_chance", 0.0))
	if bis_t > 0.0 and effects.has("lg_lyre"):
		on_basic *= GameData.LG_LYRE_PROCS
	var on_hit: = 1.0 + float(effects.get("hit_proc", 0.0)) + float(shield_x().get("hit_proc", 0.0))
	if powers.has("gospel"):
		on_hit += GameData.GOSPEL_HIT_PROC
	if powers.has("steel_body"):
		on_hit += GameData.STEEL_HIT_PROC
	if pacts.has("retaliation"):
		on_hit += float(GameData.PACTS.retaliation.retaliate.chance)
	var is_card: = GameData.CARDS.values().any( func(c): return is_same(c, d))

	var star_k: = 1.0
	if is_card:
		for cid in GameData.CARDS:
			if is_same(GameData.CARDS[cid], d):
				star_k = card_k(str(cid))
				break
	for key in ["proc", "proc_hit"]:
		if not d.has(key):
			continue
		var pr: Dictionary = (d[key] as Dictionary).duplicate()
		pr["chance"] = float(pr.chance) * star_k
		var skill: = str(pr.skill)


		if is_card and owns_skill(skill) and GameData.card_merges(skill):
			out.append({"source": source, "skill": skill, "bonus": float(pr.chance) * GameData.CARD_OWN_SKILL_DMG, 
				"total": card_skill_bonus(skill), "when": "basic" if key == "proc" else "hit"})
			continue
		var base_skill: = skill
		var lv: = int(pr.get("level", 1))

		if skills.has(skill + "_x"):
			skill += "_x"
			lv = int(skills[skill].level)
		elif skills.has(skill):
			lv = maxi(lv, int(skills[skill].level))

		var own_lv: = lv > int(pr.get("level", 1)) or skill != base_skill
		var odds: = float(pr.chance) * (on_basic if key == "proc" else on_hit)
		out.append({"source": source, "skill": skill, "level": lv, "own_lv": own_lv, "when": "basic" if key == "proc" else "hit", 
			"base": float(pr.chance), "odds": odds, "chance": minf(1.0, odds), 
			"mult": dmg_mult * own_proc_mult(key == "proc_hit", base_skill)})
	return out





const PROC_HIT_CD: = GameData.HIT_ICD






var _hit_icd: = {}
func hit_ready(key: String) -> bool:
	var now: = World.game_ms()
	if now < int(_hit_icd.get(key, 0)):
		return false
	_hit_icd[key] = now + int(GameData.HIT_ICD * 1000.0)
	return true




var _hit_bank: = {}
func hit_bank(key: String, amount: float) -> float:
	var total: = float(_hit_bank.get(key, 0.0)) + amount
	if not hit_ready(key):
		_hit_bank[key] = total
		return 0.0
	_hit_bank.erase(key)
	return total


func _autocast_when_hit(world: World) -> void :
	var now: = World.game_ms() * 0.001

	_oath_hit(world)

	var mult: = 1.0 + float(effects.get("hit_proc", 0.0))
	if powers.has("gospel"):
		mult += GameData.GOSPEL_HIT_PROC
	if powers.has("steel_body"):
		mult += GameData.STEEL_HIT_PROC
	if pacts.has("retaliation"):
		mult += float(GameData.PACTS.retaliation.retaliate.chance)
	mult += float(shield_x().get("hit_proc", 0.0))
	for pr in procs_hit:
		var key: = str(pr.skill)
		if pr.get("card", false) and owns_skill(key):
			continue
		if now < float(_proc_hit_cd.get(key, 0.0)):
			continue
		if randf() < float(pr.chance) * mult:
			_proc_hit_cd[key] = now + PROC_HIT_CD
			_proc_cast(world, key, int(pr.get("level", 1)), true)

			if effects.has("hit_proc_twice"):
				_proc_cast(world, key, int(pr.get("level", 1)), true)
			if effects.has("hit_heal") and hp > 0.0:
				heal(max_hp * float(effects.hit_heal), world)

			if effects.has("blood_sword") or effects.has("resonance"):
				_oath_card(world)

	if effects.has("oath_skill") and not GameData.has_meta("oath_old"):
		_oath_skill(world, mult)








func _oath_skill(world: World, mult: float) -> void :
	if float(_legend_cd.get("oath_skill", 0.0)) > 0.0 or randf() >= GameData.OATH_SKILL_CHANCE * mult:
		return
	var id: = oath_skill_id()
	if id == "":
		return
	_legend_cd["oath_skill"] = GameData.OATH_SKILL_CD
	var lv: = int(skills[id].level)
	_proc_cast(world, base_skill(id), lv, true)
	if effects.has("hit_proc_twice"):
		_proc_cast(world, base_skill(id), lv, true)
	if effects.has("hit_heal") and hp > 0.0:
		heal(max_hp * float(effects.hit_heal), world)
	if effects.has("blood_sword") or effects.has("resonance"):
		_oath_card(world)



func oath_skill_id() -> String:
	var best: = ""
	var top: = -1
	for id in skills:


		if counts_as_attack(str(id)) and not is_off(str(id)) and int(skills[id].level) > top:
			top = int(skills[id].level)
			best = str(id)
	return best





const ATTACK_ANIM_MIN: = 0.25
func play_attack(toward: Vector3, magic: = false) -> void :

	if _moving and _since_attack < (0.4 if class_id in ["acolyte", "taekwon"] and not magic else 0.9):
		return




	var keep_way: = _moving and class_id == "druid" and DRUID.form(self) != ""
	if toward.length_squared() > 0.0001 and (_moving or _attack_turn_lock <= 0.0) and not keep_way:
		visual.face(Vector3(toward.x, 0.0, toward.z))
		_attack_turn_lock = 0.35




	if _attack_anim > 0.03:
		return

	var swing: int = int(_weapon_view[2]) if _weapon_view.size() > 2 else int(look.get("attack", RoVisual.PC_ATTACK))

	if not mount().is_empty():
		swing = int(mount().get("attack", look.get("attack", RoVisual.PC_ATTACK)))

	var poses: Array = look.get("attack_poses", [])
	if not poses.is_empty():
		swing = int(poses.pick_random())

	if magic and visual.skin_fx != null:
		visual.skin_fx.call("cast")
	var base: int = look.get("cast", swing) if magic else swing
	var length: = visual.action_length(base)


	var shown: = clampf(minf(length, attack_delay()), ATTACK_ANIM_MIN, 0.45)
	visual.play(base, false, true)
	visual.speed_scale = length / shown
	_attack_anim = shown
	_since_attack = 0.0




func _defense_pop(world: World, text: String, color: Color, sound: = "", volume: = -10.0, up: = 0.0) -> void :
	var head: = visual.height() if visual != null else 1.8
	world.number(position + Vector3(0, head + 0.9 + up, 0), text, color, true)
	if sound != "":
		world.play_sound(sound, 0.12, volume)



func _barrier_pop(world: World, text: String, volume: float, up: float) -> void :
	var now: = Time.get_ticks_msec()
	if now - _barrier_shown_at < int(GameData.BARRIER_NUMBER_GAP * 1000.0):
		world.play_sound("kyrie", 0.12, volume)
		return
	_barrier_shown_at = now
	_defense_pop(world, text, Color(0.55, 0.85, 1.0), "kyrie", volume, up)








var _hazard_at: = -99.0
var _hazard_pos: = Vector3.ZERO
var _hazard_stack: = 0
func hell_hazard(world: World, pct: float) -> void :
	var now: = World.game_ms() * 0.001
	var still: = now - _hazard_at < GameData.HELL_STILL_TIME\
	and (position - _hazard_pos).length() < GameData.HELL_STILL_DIST
	_hazard_stack = mini(_hazard_stack + 1, GameData.HELL_STILL_MAX) if still else 0
	_hazard_at = now
	_hazard_pos = position
	if _hazard_stack > 0:
		world.label_over(self, tr("¡Muévete!  x%s") % str(snappedf(1.0 + GameData.HELL_STILL_STEP * _hazard_stack, 0.1)), Color(1.0, 0.4, 0.3))
	_hazard_strike = true
	take_damage(max_hp * pct * (1.0 + GameData.HELL_STILL_STEP * _hazard_stack), world, null, true, true)
	_hazard_strike = false





var _hazard_strike: = false






func take_damage(amount: float, world: World, from: Enemy = null, pierce: = false, hazard: = false) -> void :
	var keep_fx: = world.hero_fx_begin(self)
	_take_damage(amount, world, from, pierce, hazard)
	world.hero_fx_end(keep_fx)


func _take_damage(amount: float, world: World, from: Enemy = null, pierce: = false, hazard: = false) -> void :
	var what: = world.hurt_what
	world.hurt_what = ""
	var sent_by: = world.hurt_mob
	world.hurt_mob = 0





	var order: = world.hurt_sure
	world.hurt_sure = false




	if not hazard and hp > 0.0 and not choosing:
		if world.clock >= _blow_at:
			_blow_at = world.clock + GameData.FAITH_GAP
			run_blows += 1
		if faith_on():
			faith_hit(world)
	if hp <= 0.0 or choosing or GameData.has_meta("tour_god"):
		return



	var touch: = from != null and is_instance_valid(from) and from.touch_dmg > 0.0



	var sure: = order or world.horde and not touch and from != null and is_instance_valid(from) and from.born >= 0.0 and from.rage_dmg(world) >= GameData.HORDE_AGE_SURE
	if _invuln > 0.0 and not order:


		if pierce:
			_defense_pop(world, tr("Inmune"), Color(0.9, 0.9, 0.95), "pressure", -12.0)
		return




	if (_skill_safe > 0.0 or blinking > 0.0) and not pierce and not hazard and not touch\
	and (from == null or not is_instance_valid(from) or not from.is_boss):
		return





	if doom and world.has_meta("doom_tick") and from != null and is_instance_valid(from) and bool(from.def.get("mvp", false)):
		amount *= DOOM_TICK_MULT
	if doom and pierce and not hazard and not touch and not world.has_meta("doom_tick")\
	and from != null and is_instance_valid(from) and bool(from.def.get("mvp", false))\
	and not has_meta("only_skill"):
		_doom_fall(world, from, what)
		return
	if is_immortal():
		_defense_pop(world, tr("Inmortal"), Color(1.0, 0.85, 0.35), "angelus", -10.0)
		return

	if shield > 0.0 and not touch and not sure and World.SoulLinker.kaite_absorb(world, self, from, what, pierce, hazard):

		world.meter_absorb_add("kaite", amount, self)
		_parry_credit(world, from, pierce)
		return





	var over: = 1.0
	if not pierce and not hazard and not touch:
		var kind: = World.mob_hit_kind(from) if from != null and is_instance_valid(from) else sent_by
		if kind == 3 and what != "" and what != "Disparo":
			kind = 0
		var top: = world.mob_hit_cap(kind) * (1.0 - hit_resist()) * max_hp

		if from != null and is_instance_valid(from) and from.born >= 0.0:
			top *= from.rage_dmg(world)
		if amount > top and top > 0.0:
			over = amount / top
			amount = top
	if from != null and is_instance_valid(from):
		var from_el: String = from.element()
		var guard: = float(effects.get(GameData.ELEM_GUARD_KEY.get(from_el, ""), 0.0))
		if from_el in ["undead", "shadow"]:
			guard += float(effects.get("undead_guard", 0.0))

		if from.is_boss:
			guard += float(effects.get("boss_guard", 0.0))
		if guard > 0.0:
			amount *= 1.0 - minf(GameData.ELEM_GUARD_MAX, guard)


	if not hazard:
		amount *= 1.0 - (grade_mech_cut if pierce else grade_hit_cut)


	if (pierce or hazard) and chem_guard_cut > 0.0:
		amount *= 1.0 - chem_guard_cut


	if pierce and not hazard and party_buffs.has("ens_siegfried"):
		amount *= GameData.ENS_SIEG_MECH


	if effects.has("spear_conc"):
		amount *= 1.0 + GameData.SPEAR_CONC_TAKEN * LORD_KNIGHT.spear_stacks(world, self)

	if world.karma != null and world.karma.boon == "hel_pact":
		amount *= 1.0 + GameData.HEL_PACT_TAKEN * world.karma.boons


	if not hazard and uniq.has("orc_n"):
		amount *= 1.0 - minf(GameData.U_ORC_GUARD_MAX, GameData.U_ORC_GUARD * int(uniq.orc_n))

	if not hazard and lull_n > 0:
		amount *= 1.0 - Encore.lull_cut(world, self)


	if not touch and not hazard and not order and effects.has("parry") and LORD_KNIGHT.parry(world, self, from, pierce):
		_invuln = 0.12
		_autocast_when_hit(world)
		aegis_charge(world)
		return



	if not touch and not hazard and not order and not sure and (skills.has("counter_kick") or has_meta("tk_guard_until"))\
	and TK_COUNTER.parry(world, self, from, pierce):
		_invuln = 0.12
		_autocast_when_hit(world)
		aegis_charge(world)
		return
	if not touch and not sure and randf() < perfect_dodge:
		_defense_pop(world, "Lucky", Color(1.0, 0.9, 0.45), "drop_yellow", -8.0)
		_on_dodge(world, from)
		_retaliate_dodge(world)

		Uniques.bulwark_gain(world, self, "lucky")
		_parry_credit(world, from, pierce)
		aegis_charge(world)
		return
	var flee: = dodge
	var mvp: = from != null and is_instance_valid(from) and bool(from.def.get("mvp", false))
	if mvp:
		flee *= 1.0 - GameData.MVP_FLEE_IGNORE
	elif from != null and is_instance_valid(from) and from.is_boss:
		flee *= 1.0 - GameData.BOSS_FLEE_IGNORE

	if from != null and is_instance_valid(from) and from.blind_time > 0.0:
		flee = 1.0 - (1.0 - flee) * (1.0 - (GameData.BLIND_MISS_BOSS if from.is_boss else GameData.BLIND_MISS))
	if not pierce and not touch and not sure and randf() < flee:
		_defense_pop(world, "Miss", Color(0.7, 0.9, 1.0), "wind_blade", -12.0)
		_on_dodge(world, from)
		_retaliate_dodge(world)
		Uniques.bulwark_gain(world, self, "miss")
		_parry_credit(world, from, pierce)
		aegis_charge(world)
		return


	if not pierce and not touch and not hazard and not sure and world.clock < cloak_until and randf() < GameData.CLOAK_EVADE:
		_defense_pop(world, tr("Sombra"), Color(0.72, 0.6, 1.0), "wind_blade", -12.0)
		_on_dodge(world, from)
		_retaliate_dodge(world)
		Uniques.bulwark_gain(world, self, "miss")
		_parry_credit(world, from, pierce)
		aegis_charge(world)
		return


	var kg: = float(effects.get("katar_guard", 0.0))
	if kg > 0.0 and not touch and not sure and randf() < kg * (GameData.HELL_BLOCK_MULT if hazard else (GameData.MECH_BLOCK_MULT if pierce else (GameData.MVP_BLOCK_MULT if mvp else 1.0))):
		_defense_pop(world, tr("Parada"), Color(0.85, 0.65, 1.0))
		world.play_sound("guard_block", 0.15, -6.0)
		_invuln = 0.12
		Uniques.bulwark_gain(world, self, "guard")
		_parry_credit(world, from, pierce)
		aegis_charge(world)
		return

	var shadow: = shadow_cut(0.0 if pierce else flee) if not touch and not hazard else 0.0

	if not touch and not sure and randf() < block_chance() * (GameData.HELL_BLOCK_MULT if hazard else (GameData.MECH_BLOCK_MULT if pierce else (GameData.MVP_BLOCK_MULT if mvp else 1.0))):
		_defense_pop(world, "Guard", Color(0.75, 0.85, 1.0))
		world.sprite_fx("fx_shield", position + Vector3(0, 1.1, 0), 0, 0.8)
		world.play_sound("guard_block", 0.15, -6.0)
		_invuln = 0.12

		if effects.has("block_heal") and world.time >= _block_heal_at:
			_block_heal_at = world.time + 0.5
			heal(max_hp * float(effects.block_heal), world)


		if effects.has("block_burn") and from is Enemy and is_instance_valid(from) and not from.dead:
			world.dots.burn_on(world, from, basic_atk() * float(effects.block_burn), "burn", self)

		PALADIN.charge(world, self)

		if GameData.paladin_v2():
			PALADIN.block_reflect(world, self, from, amount, over, hazard, pierce)
		Uniques.bulwark_gain(world, self, "guard")
		_parry_credit(world, from, pierce)
		_grasshopper_counter(world, from)



		if pacts.has("counter") and not pierce and from != null and is_instance_valid(from) and not from.dead\
		and randf() < float(effects.get("auto_counter", 0.0)) * (GameData.MVP_BLOCK_MULT if mvp else 1.0) and hit_ready("auto_counter"):
			world.auto_counter(self, from)

		if effects.has("lg_masamune"):
			_masamune_iai(world)
		_aegis_flash(world)
		_autocast_when_hit(world)
		aegis_charge(world)
		return

	if not touch and not order and effects.has("aegis") and float(_legend_cd.get("aegis", 0.0)) <= 0.0:
		_legend_cd["aegis"] = float(effects.aegis)
		_defense_pop(world, tr("Égida"), Color(1.0, 0.95, 0.7))
		world.aegis_burst(self)
		Uniques.bulwark_gain(world, self, "aegis")
		_parry_credit(world, from, pierce)
		_invuln = 0.12
		_autocast_when_hit(world)
		aegis_charge(world)
		return
	if not pierce and not touch:
		amount = _ninja_evade(world, from, amount)
		if amount <= 0.0:
			Uniques.bulwark_gain(world, self, "evade")
			_parry_credit(world, from, pierce)
			aegis_charge(world)
			return



	if hazard and pierce and _hazard_strike and not touch and _cicada_shed(world, null, true):
		Uniques.bulwark_gain(world, self, "evade")
		aegis_charge(world)
		return





	if from != null and is_instance_valid(from) and not from.dead and not hazard and ( not pierce or from.is_boss):
		var refl: = float(effects.get("reflect", 0.0)) + float(shield_x().get("reflect", 0.0))

		if shield > 0.0 and shield_src == "pet" and world.clock < pet_shell_until:
			refl += GameData.PET_SHELL_REFLECT
		var back: = hit_bank("reflect", amount * GameData.reflect_over(over) * refl) if refl > 0.0 else 0.0

		if back > 0.0 and PALADIN.on(self) and PALADIN.provoked_by(world, from, self):
			back *= 2.0
		if back > 0.0:
			world.damage_tag = "reflect_shield"
			world.damage_by = self
			world.damage_enemy(from, back, Vector3.ZERO, "skill", "neutral", "reflect_shield")
			world.play_sound("reflect_shield", 0.2, -8.0)
			PALADIN.charge(world, self)
	if from != null and is_instance_valid(from) and not from.dead and not pierce:



		if randf() < float(effects.get("auto_counter", 0.0)) * (GameData.MVP_BLOCK_MULT if mvp else 1.0) and not from.dead and hit_ready("auto_counter"):
			world.auto_counter(self, from)
			_invuln = 0.15
			_autocast_when_hit(world)
			return
	if has_uniq and not touch and not order:
		amount = Uniques.hurt(world, self, amount, from, pierce)

		if amount <= 0.0:
			Uniques.bulwark_gain(world, self, "aegis")
			_parry_credit(world, from, pierce)
			_invuln = 0.12
			_autocast_when_hit(world)
			return
	if not touch:
		lose_coin()
	if powers.has("steel_body"):
		amount *= 1.0 - minf(GameData.STEEL_GUARD_MAX, steel_guard)
	if shadow > 0.0:
		amount *= 1.0 - shadow

	if has_meta("lk_edge"):
		amount *= LORD_KNIGHT.edge_taken(self)


	if not hazard and from != null and is_instance_valid(from) and from.weak_mult > 0.0 and world.clock < from.weak_until:
		amount *= 1.0 - from.weak_mult



	if _moving and not pierce and effects.has("adjust"):
		amount *= 1.0 - minf(GameData.ADJUST_MAX, float(effects.adjust))



	if not pierce and not touch and effects.has("adjust_guard") and not GameData.has_meta("rebel_v1"):
		amount *= 1.0 - minf(GameData.REBEL_CUT_MAX, float(effects.adjust_guard))
		if not hazard and (what == "" or what == "Disparo") and from != null and is_instance_valid(from) and not from.is_boss:
			World.Rebel.recoil(world, self)



	if not touch and not hazard and not pierce and (what == "" or what == "Disparo") and ecoat_cut > 0.0:
		amount *= 1.0 - ecoat_cut

	if arsenal_cut > 0.0 and not touch:
		amount *= 1.0 - arsenal_cut


	if not touch and world.hell_late != null:
		var gz: int = world.hell_late.eyes.gaze()
		if gz > 0:
			amount *= 1.0 + GameData.HELL_EYE_GAZE * gz
	if not pierce:
		amount = maxf(1.0, amount * (1.0 - damage_reduction()) * (1.0 - vit_cut))



		if world.horde and not touch and from != null:
			amount = maxf(amount, max_hp * GameData.horde_hit_floor(world.time))


			if sure:
				amount = maxf(amount, max_hp * GameData.HORDE_AGE_FLOOR * (from.rage_dmg(world) - 1.0))




	if not touch and not hazard and not pierce and str(job2.get("id", "")) == "creator" and (what == "" or what == "Disparo") and not GameData.has_meta("creator_guard_off"):
		var plant_was: = amount
		amount = world.summons.guard_take(world, self, amount, GameData.CREATOR_GUARD_RANGE, "bio_cannibalize")
		if amount < plant_was:
			world.meter_absorb_add("bio_cannibalize", plant_was - amount, self)
		if amount <= 0.0:
			_barrier_pop(world, tr("Absorbido"), -8.0, 0.0)
			_parry_credit(world, from, pierce)
			_invuln = 0.12
			_autocast_when_hit(world)
			return



	if has_uniq and not touch and not hazard and not pierce and effects.has("u_bone") and (what == "" or what == "Disparo"):
		var bone_was: = amount
		amount = Uniques.bone_guard(world, self, amount)
		world.meter_absorb_add("u_bone", bone_was - amount, self)
		if amount <= 0.0:
			_barrier_pop(world, tr("Absorbido"), -8.0, 0.0)
			Uniques.bulwark_gain(world, self, "absorb")
			_parry_credit(world, from, pierce)
			_invuln = 0.12
			_autocast_when_hit(world)
			return


	if not touch and not hazard and not pierce and (what == "" or what == "Disparo") and has_rule("sniper")\
	and world.clock >= _falcon_guard_at and not GameData.has_meta("falcon_guard_off"):
		_falcon_guard_at = world.clock + GameData.FALCON_GUARD_EVERY
		world.meter_absorb_add("falcon_guard", amount, self)
		_barrier_pop(world, tr("¡Halcón!"), -8.0, 0.0)
		world.sprite_fx("fx_shield", position + Vector3(0, 1.1, 0), 0, 0.5)
		_parry_credit(world, from, pierce)
		_invuln = 0.12
		_autocast_when_hit(world)
		return


	# [MOD] apply the ceiling after all mitigation, before shields absorb, so the number the meter and
	# the run log show is the one that can actually kill. The probe reports every mechanics hit at first
	# and then every 8th, with running totals, so the file also proves the cap is engaging (or that the
	# hits were already below it).
	if pierce and from == null and amount < max_hp * MOD_MECH_EXECUTE_OVER:
		var raw: = amount
		var ceiling: = max_hp * MOD_MECH_PCT_CAP
		if raw > ceiling:
			mod_mech_capped += 1
			mod_mech_saved += raw - ceiling
			mod_mech_worst = maxf(mod_mech_worst, raw)
			amount = ceiling
		mod_mech_hits += 1
		if mod_mech_hits == 1 or mod_mech_hits % 8 == 0:
			print("MODPROBE %s mechanics hit #%d '%s': %.0f -> %.0f of max_hp %.0f (was %.2f, cap %.2f) | capped %d, avoided %.0f" % [
				MOD_TAG, mod_mech_hits, what, raw, amount, max_hp, raw / max_hp, MOD_MECH_PCT_CAP, mod_mech_capped, 
				mod_mech_saved])
			var mf: = FileAccess.open("user://mod_probe_player.txt", FileAccess.WRITE)
			if mf != null:
				mf.store_string("%s\nhits=%d\ncapped=%d\navoided_total=%.0f\nworst_hit=%.0f (%.2f of max_hp)\nlast_label=%s\nlast_hit=%.0f -> %.0f\nmax_hp=%.0f\npid=%d\nat=%s\n" % [
					MOD_TAG, mod_mech_hits, mod_mech_capped, mod_mech_saved, mod_mech_worst, mod_mech_worst / max_hp,
					what, raw, amount, max_hp, OS.get_process_id(), Time.get_datetime_string_from_system()])
				mf.close()
	if not touch and not hazard and effects.has("hit_shield") and world.clock >= _gryphon_at:

		_gryphon_at = world.clock + GameData.GRYPHON_GUARD_CD
		var top: = max_hp * GameData.GRYPHON_GUARD_MAX
		if shield < top:

			if shield <= 0.0:
				shield_src = "gryphon_ears"
			shield = minf(top, shield + max_hp * float(effects.hit_shield))
			shield_peak = maxf(shield_peak, shield)
	if touch:
		amount = minf(amount, maxf(0.0, hp - 1.0))
	elif shield > 0.0 and not sure:

		var absorbed: = minf(shield, amount * (1.0 - (GameData.MVP_SHIELD_PIERCE if mvp else (GameData.HELL_SHIELD_PIERCE if hazard else 0.0))))
		var evolved: = shield_x()
		shield -= absorbed
		amount -= absorbed
		world.meter_absorb_add(shield_src, absorbed, self)
		if not evolved.is_empty():
			_shield_stored += absorbed
			if shield <= 0.0:
				_shield_broke(world, evolved)
		if amount <= 0.0:
			_barrier_pop(world, tr("Absorbido"), -8.0, 0.0)
			Uniques.bulwark_gain(world, self, "absorb")
			_parry_credit(world, from, pierce)
			_autocast_when_hit(world)
			return
		_barrier_pop(world, tr("−%d escudo") % roundi(absorbed), -14.0, 0.35)
	_invuln = 0.12

	if not touch and not hazard:
		Uniques.bulwark_gain(world, self, "hit")
	if pacts.has("vengeance"):
		_vengeance_hit(world)
	run_taken += minf(amount, hp)
	if world.meter_stats.has("taken"):
		if self == world.player:
			world.meter_stats.taken += minf(amount, hp)
		world.meter_take(from, minf(amount, hp), pierce, self, amount)





	var boss_hit: = from != null and is_instance_valid(from) and from.is_boss
	var plain: = not pierce and not hazard and ( not boss_hit or what == "" or what == "Disparo")
	if plain and amount >= hp and hp >= max_hp * GameData.SURVIVE_FROM and world.clock >= _survive_at:

		_survive_at = world.clock + GameData.SURVIVE_CD
		amount = hp - max_hp * GameData.SURVIVE_HP
		_invuln = GameData.SURVIVE_GRACE
		_defense_pop(world, tr("¡Aguanta!"), Color(1.0, 0.6, 0.3), "guard_block", -6.0)
		if has_dish("rice_cake"):
			world._rice_cake_burst.call_deferred(self)
	hp -= amount
	hurt_at = world.clock

	if GameData.has_meta("sim_undying"):
		hp = maxf(hp, 1.0)
	if hp <= 0.0:
		var who: = from != null and is_instance_valid(from)
		death_by = {"by": str(from.def.name) if who else "", "what": what if what != "" else ("Golpe cuerpo a cuerpo" if who else ""), 
			"sprite": from.id if who else ""}
	visual.flash()

	if not _moving and _attack_anim <= 0.0:
		visual.play(RoVisual.PC_HURT, false, true)
		_attack_anim = 0.2
	_hurt_sum += amount
	var now: = Time.get_ticks_msec()
	if now - _hurt_shown_at >= int(GameData.HURT_NUMBER_GAP * 1000.0):
		world.number(position, str(roundi(_hurt_sum)), Color(1.0, 0.35, 0.35))
		_hurt_sum = 0.0
		_hurt_shown_at = now
	if self == world.player:
		world.hud.danger.hurt(amount / maxf(1.0, max_hp))


	if ( not world.oaths.is_empty() or world.horde) and not touch:
		world.oath_run.on_hurt(world, self, from, pierce, hazard)

	if world.arcade != null and not touch and self == world.player:
		world.arcade.on_hurt(world, pierce or hazard)
	if hp > 0.0:
		_autocast_when_hit(world)
		_taekwon_hit(world, from, false)
		if has_uniq:
			Uniques.after_hurt(world, self)
	if has_dish("nine_tail_dish"):
		world.nine_tail_reflect(self, hit_bank("nine_tail", amount * float(GameData.RECIPES.nine_tail_dish.reflect)))
	_sweat_cd -= 1.0
	if hp < max_hp * 0.25 and _sweat_cd <= 0.0 and hp > 0.0:
		_sweat_cd = 30.0
		world.emote(self, "sweat")


	if effects.has("last_stand") and hp < max_hp * GameData.LAST_STAND_HP\
	and float(_legend_cd.get("last_stand", 0.0)) <= 0.0:
		_legend_cd["last_stand"] = float(effects.last_stand)
		hp = maxf(hp, 1.0) + max_hp * GameData.LAST_STAND_HP
		add_power("siegfried_token", GameData.LAST_STAND_TIME)
		world.legend_proc(self, tr("¡Einherjar!"), Color(1.0, 0.9, 0.5), "asum")
	if hp <= 0.0:

		if world.encore.siegfried_save(world, self):
			return
		if effects.has("kaizel") and float(_legend_cd.get("kaizel", 0.0)) <= 0.0:
			_kaizel(world)
			return

		if has_uniq and Uniques.try_ankh(world, self):
			return
		if revives > 0:
			_revive(world)
			return


		if world.training and not world.festival_mode:
			hp_free(max_hp)
			world.number(position + Vector3(0, 2.4, 0), tr("¡Caíste! (entrenamiento)"), Color(1.0, 0.45, 0.4), true)
			return
		hp = 0.0
		fell = true
		visual.play(RoVisual.PC_DEAD, false, true)
		died.emit()







func _ninja_evade(world: World, from: Enemy, amount: float) -> float:
	if not _mirrors.is_empty():
		var m: Sprite3D = _mirrors.pop_back()
		world.sprite_fx("fx_kasumikiri", m.global_position + Vector3(0, 0.6, 0), 0, 0.7)
		m.queue_free()
		world.play_sound("mist_slash", 0.1, -10.0)
		if amount > max_hp * GameData.SHADOW_ABSORB_MAX:
			world.number(position + Vector3(0, 2.2, 0), tr("Sombra rota"), Color(0.65, 0.6, 1.0))
			return amount * GameData.SHADOW_ABSORB_CUT
		_invuln = 0.15
		return 0.0
	return 0.0 if _cicada_shed(world, from) else amount







func _cicada_shed(world: World, from: Enemy, leap: = false) -> bool:

	var per_min: = float(effects.get("cicada", 0.0))
	if per_min <= 0.0 or _cicada_t < maxf(2.0, 60.0 / per_min):
		return false
	_cicada_t = 0.0
	world._shadow_clone(self, position)
	if leap:
		var away: = facing * -1.0
		if from != null and is_instance_valid(from):
			away = ((position - from.position) * Vector3(1, 0, 1)).normalized()

		if _last_stick.length() > 0.3:
			away = Vector3(_last_stick.x, 0.0, _last_stick.y).normalized()
		var to: = world.map.slide(position, away * 2.5)
		position = Vector3(to.x, world.map.height_at(to), to.z)
	world.number(position, tr("Utsusemi"), Color(0.75, 0.95, 0.7))
	world.play_sound("mist_slash", 0.1, -6.0)
	_invuln = 0.3
	return true




func mirror_count() -> int:
	return _mirrors.size()



func mirror_nodes() -> Array:
	return _mirrors.filter( func(m): return is_instance_valid(m))


func make_mirrors(world: World, n: int) -> void :
	while _mirrors.size() < n and visual != null:
		var m: = Sprite3D.new()
		m.pixel_size = visual.sprite.pixel_size
		m.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.centered = false
		m.offset = visual.sprite.offset
		m.shaded = false
		m.transparent = true
		m.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		m.modulate = Color(0.6, 0.55, 1.0, 0.42)
		m.render_priority = -1
		add_child(m)
		_mirrors.append(m)
		world.sprite_fx("fx_kasumikiri", position + Vector3(0, 0.6, 0), 0, 0.6)
	_tick_mirrors(0.0)


func _tick_mirrors(delta: float) -> void :
	if _mirrors.is_empty() or visual == null:
		return
	_mirror_spin += delta * 0.9
	var n: = _mirrors.size()
	for i in n:
		var m: = _mirrors[i]
		m.texture = visual.sprite.texture
		m.offset = visual.sprite.offset
		var a: = _mirror_spin + TAU * i / n
		m.position = visual.sprite.position + Vector3(cos(a), 0, sin(a)) * 1.0






func _doom_fall(world: World, from: Enemy, what: String) -> void :
	run_taken += hp
	if world.meter_stats.has("taken"):
		if self == world.player:
			world.meter_stats.taken += hp
		world.meter_take(from, hp, true, self)
	hp = 0.0
	hurt_at = world.clock
	_invuln = 0.12
	death_by = {"by": str(from.def.name), "what": what if what != "" else GameData.DOOM_CAUSE, "sprite": from.id}
	visual.flash()
	_defense_pop(world, tr("¡Sentencia!"), Color(0.95, 0.25, 0.3), "curse", -6.0)
	if self == world.player:
		world.hud.danger.hurt(1.0)
	if effects.has("kaizel") and float(_legend_cd.get("kaizel", 0.0)) <= 0.0:
		_kaizel(world)
		return

	if has_uniq and Uniques.try_ankh(world, self):
		return
	if revives > 0:
		_revive(world)
		return
	fell = true
	visual.play(RoVisual.PC_DEAD, false, true)
	died.emit()


func _revive(world: World) -> void :
	revives -= 1
	falls += 1
	hp = max_hp * 0.5
	_invuln = 2.5
	visual.play(RoVisual.PC_IDLE, true, true)
	if self == world.player:
		world.hud.announce(tr("Yggdrasil Leaf"), Color(0.5, 1.0, 0.5), tr("¡Has resucitado!"))
	else:
		world.label_over(self, tr("Yggdrasil Leaf"), Color(0.5, 1.0, 0.5))


	world.spawn_fx("resurrection", position, 1.3, 1.0, self)
	world.spawn_fx("h_levelup", position, 1.0, 0.8, self)
	Vfx.column(world.fx_root, position, Color(0.55, 1.0, 0.6))
	world.play_sound("resurrection", 0.0, -2.0)
	world.play_sound("heal", 0.0, -6.0)
	world.shake(0.3)
	Vfx.burst(world.fx_root, position, 6.0, Color(0.6, 1.0, 0.6))
	for e in world.enemies_in_radius(position, 6.0):
		var push: = ((e.position - position) * Vector3(1, 0, 1)).normalized() * 12.0
		world.damage_enemy(e, 60.0, push, "skill", "neutral", "yggdrasil")








var hc_frame: = -1
var hc_job: = ""
var hc_combo: = false
var hc_kunai: = false
var hc_forge: = false
var hc_poison_wpn: = false
var hc_lethal_at: = 0.0
var hc_lethal_chance: = 0.0
var hc_assassinate: = 0.0
var hc_lethal_bonus: = 1.0
var hc_assassinate_bonus: = 1.0
var hc_wp: = 0.0





var hc_copies: = {}



var hc_copy_strikes: = {}


var hc_combo_job: = false


var weapon_el: = "neutral"
func hit_cache() -> void :
	var f: = Engine.get_process_frames()
	if f == hc_frame:
		return
	hc_frame = f
	weapon_el = Equipment.weapon_element(equipment.slots.weapon) if equipment != null and equipment.slots.get("weapon") != null else "neutral"
	hc_job = str(job2.get("id", ""))
	hc_combo = combo_on()
	hc_kunai = kunai_on()
	hc_forge = forge_on()
	hc_poison_wpn = poison_weapon()
	hc_lethal_at = GameData.lethal_at(self)
	hc_lethal_chance = GameData.lethal_chance(self)
	hc_assassinate = GameData.assassinate_chance(self)
	hc_lethal_bonus = GameData.lethal_bonus(self)
	hc_assassinate_bonus = GameData.assassinate_bonus(self)
	hc_wp = float(effects.get("weapon_perfection", 0.0))
	hc_copies = {}
	hc_copy_strikes = {}

	for c in ([] if GameData.has_meta("copy3_off") else _copied()):



		if not is_plagiarized(str(c)) or not GameData.SKILLS.has(str(c)) or str(c) in GameData.AUTOCAST_TAGS:
			continue
		var cs: Dictionary = GameData.SKILLS[str(c)]
		if cs.has("damage") and not str(cs.get("type", "")) in ["passive", "buff", "heal", "shield", "summon"]:
			hc_copies[str(c)] = true
			if cs.has("damage") and not cs.get("magic", false) and str(cs.get("type", "")) in ["melee_arc", "boomerang", "bolt", "melee"]:
				hc_copy_strikes[str(c)] = true
	hc_combo_job = hc_job in GameData.COMBO_JOBS
	hc_full_mult = combo_full_mult() if has_rule("high_wizard") else 1.0

	hc_range = GameData.ELITE_RANGE_PER if has_rule("sniper") and not GameData.has_meta("elite_off") else 0.0

	hc_far = pacts.has("horizon")
	hc_near = pacts.has("brawl")
	_rule_cache(f)
var hc_full_mult: = 1.0
var hc_range: = 0.0
var hc_far: = false
var hc_near: = false




func pos_mult(e: Node3D) -> float:
	if not hc_far and not hc_near:
		return 1.0
	var d: = ((e.position - position) * Vector3(1, 0, 1)).length()
	var m: = 1.0
	if hc_far:
		var f: Dictionary = GameData.PACTS.horizon.far
		m *= float(f.close_mult) if d <= float(f.close) else 1.0 + minf(float(f.max), float(f.per) * maxf(0.0, d - float(f.from)))
	if hc_near:
		var n: Dictionary = GameData.PACTS.brawl.near
		if d <= float(n.full):
			m *= 1.0 + float(n.max)
		elif d < float(n.fade):
			m *= 1.0 + float(n.max) * (float(n.fade) - d) / (float(n.fade) - float(n.full))
		elif d > float(n.far):
			m *= float(n.far_mult)
	return m




var bastion_store: = 0.0
var _bastion_t: = 0.0
func _tick_bastion(world: World, delta: float) -> void :
	_bastion_t -= delta
	if _bastion_t > 0.0:
		return
	var b: Dictionary = GameData.PACT_BASTION
	_bastion_t = float(b.every)
	if bastion_store <= 0.0 or downed or hp <= 0.0:
		bastion_store = 0.0
		return
	var k: = minf(float(b.max), float(b.base) + bastion_store / maxf(1.0, max_hp) / float(b.per))
	bastion_store = 0.0
	world.bastion_burst(self, k)















var hc_rule_row: = ""
var hc_rule_all: = 0.0
var hc_rule_tagged: = false
var hc_rule_tags: = {}

const RULE_TAGS_EVERY: = 30
var _rule_tags_at: = -1000
var _rule_all_fixed: = 0.0

var _casts_own: = {}
var _casts_hijutsu: = {}


func _rule_cache(frame: int) -> void :
	var key: = rule_key()
	hc_rule_row = "rule:" + key if key != "" and not GameData.has_meta("rule_rows_off") else ""
	if hc_rule_row == "":
		hc_rule_all = 0.0
		hc_rule_tagged = false
		return
	if frame - _rule_tags_at >= RULE_TAGS_EVERY or frame < _rule_tags_at:
		_rule_tags_at = frame
		_rule_shares()


	var keep: = 1.0 - _rule_all_fixed
	if bis_t > 0.0 and accel > 0 and has_rule("clown"):
		var plain: = maxi(2, GameData.BIS_EVERY - int(effects.get("bis_faster", 0.0)))
		var early: = 1.0 - float(bis_every()) / float(plain)
		if early > 0.0:
			keep *= 1.0 - (1.0 - 1.0 / World.JobEngines.BARD_BIS) * early
	hc_rule_all = 1.0 - keep




func _rule_shares() -> void :
	var all: = 1.0
	if sacraments > 0:
		all *= 1.0 + GameData.SACRAMENT_DMG * sacraments
	if dual_edge_on():
		all *= GameData.DUAL_EDGE_MULT
	if ashura_t > 0.0:
		all *= GameData.ASHURA_MULT

	if has_rule("whitesmith") and equipment != null:

		var ori: = mini(int(skills.oridecon_research.level), GameData.MAX_SKILL_LEVEL) if skills.has("oridecon_research") else 0
		var plain: = GameData.MAX_REFINE + ORI_STEP_BASE * ori
		var past: = 0.0
		for k in equipment.slots:
			var it = equipment.slots[k]
			if it is Dictionary and int(it.get("refine", 0)) > plain:
				var low: = (it as Dictionary).duplicate()
				low["refine"] = plain
				past += float(Equipment.item_mods(it).get("dmg", 0.0)) - float(Equipment.item_mods(low).get("dmg", 0.0))
		var dmg_all: = float(_last_mods.get("dmg", 0.0))
		if past > 0.0 and 1.0 + dmg_all > past:
			all *= (1.0 + dmg_all) / (1.0 + dmg_all - past)
	_rule_all_fixed = 1.0 - 1.0 / all
	var tags: = {}
	if has_rule("high_wizard"):
		var m: = combo_full_mult()
		if m > 1.0:
			tags["wiz_combo"] = 1.0 - 1.0 / m
	for id in skills:
		if Player.is_passive(id):
			continue
		var share: = 0.0
		if has_rule("stalker") and rogue_copy(id):
			share = 1.0 - 1.0 / (1.0 + GameData.ROGUE_COPY_DMG)
		elif has_rule("professor"):
			var cm: = conclave_mult(id)
			if cm > 1.0:
				share = 1.0 - 1.0 / cm
		elif has_rule("kagerou"):
			var hj: = float(_casts_hijutsu.get(id, 0))
			if hj > 0.0:
				share = hj / (hj + float(_casts_own.get(id, 0)))
		elif has_rule("champion") and ashura_t > 0.0 and base_skill(id) == "asura_strike":

			share = 0.5
		if share > 0.0:
			tags[id] = share




	if has_rule("professor") and skills.has("hindsight"):
		var cm_sum: = 0.0
		for b in GameData.HINDSIGHT_SKILLS:
			cm_sum += conclave_mult(str(b))
		var cm_h: = cm_sum / float(GameData.HINDSIGHT_SKILLS.size())
		if cm_h > 1.0:
			tags["hindsight"] = 1.0 - 1.0 / cm_h
	if has_rule("soul_linker"):
		tags["soul_link"] = 1.0
	if wild_bond() and pet2_id != "":
		tags["pet:" + pet2_id] = 1.0



	if has_rule("creator"):
		var n: = homun_cap()
		if n > 1:
			for t in GameData.HOMUNCULI.keys() + ["homun_combo"]:
				tags[str(t)] = 1.0 / n

	if two_weapons():
		var lm: = equipment.offhand_mult(equipment.offhand())
		tags["basic"] = lm / (1.0 + lm)
	hc_rule_tags = tags
	hc_rule_tagged = not tags.is_empty()



func range_mult(e: Node3D) -> float:
	return 1.0 + minf(GameData.ELITE_RANGE_MAX, hc_range * _elite_far(e))


func _elite_far(e: Node3D) -> float:
	return maxf(0.0, ((e.position - position) * Vector3(1, 0, 1)).length() - GameData.ELITE_RANGE_FROM)





var _elite_window: = -1.0
var _elite_used: = 0.0
var elite_refunded: = 0.0


var elite_kills: = 0
var elite_far_sum: = 0.0
func elite_refund(world: World, e: Node3D) -> void :
	if hc_range <= 0.0 or world == null:
		return
	elite_kills += 1
	elite_far_sum += minf(GameData.ELITE_RANGE_MAX, hc_range * _elite_far(e))
	var now: = world.clock
	if now - _elite_window >= 1.0 or now < _elite_window:
		_elite_window = now
		_elite_used = 0.0
	var cut: = minf(GameData.ELITE_REFUND + GameData.ELITE_REFUND_PER * _elite_far(e), GameData.ELITE_REFUND_CAP - _elite_used)
	if cut <= 0.0:
		return
	_elite_used += cut
	elite_refunded += cut
	cut_cooldowns(cut)




var _elite_boss_t: = 0.0
func _elite_boss_tick(world: World, delta: float) -> void :
	_elite_boss_t -= delta
	if _elite_boss_t > 0.0:
		return
	_elite_boss_t = GameData.ELITE_BOSS_EVERY
	var best: Enemy = null
	for e in world.bosses_alive():
		if e.last_hit_by == self and (best == null or _elite_far(e) > _elite_far(best)):
			best = e
	if best != null:
		elite_refund(world, best)




func combo_full_mult() -> float:
	if count_skills(false) < max_skills():
		return 1.0
	return 1.0 + (float(GameData.get_meta("hw_full")) if GameData.has_meta("hw_full") else GameData.HW_FULL_COMBO)




static var _stance_ids: Array = []
func _roll_stance(on_hit: bool) -> String:
	if _stance_ids.is_empty():
		for id in GameData.SKILLS:
			if GameData.is_stance(GameData.SKILLS[id]):
				_stance_ids.append(id)
	var kicks: Array = []
	for id in _stance_ids:
		if skills.has(id) and bool(GameData.SKILLS[id].get("on_hit", false)) == on_hit:
			kicks.append(id)
	if kicks.is_empty():
		return ""
	kicks.shuffle()
	for id in kicks:
		var chance: = GameData.skill_value(id, "stance_chance", int(skills[id].level)) + float(effects.get("stance", 0.0))
		if (powers.has("union") and not on_hit) or randf() < chance:
			return id
	return ""




func stance_over(id: String) -> float:
	if not skills.has(id) or not GameData.is_stance(GameData.SKILLS.get(id, {})):
		return 0.0
	var chance: = GameData.skill_value(id, "stance_chance", int(skills[id].level)) + float(effects.get("stance", 0.0))
	return maxf(0.0, chance - 1.0)




func kick_levels() -> int:
	var n: = 0
	for id in skills:
		if str(GameData.SKILLS.get(id, {}).get("type", "")) in ["kick", "flying_kick"]:
			n += int(skills[id].level)
	return n






func kick_power() -> float:
	var k: = float(effects.get("kick_lv", 0.0)) if not GameData.has_meta("kick_lv_off") else 0.0
	return 1.0 + k * maxi(0, kick_levels() - GameData.KICK_LV_FREE) if k > 0.0 else 1.0




func _taekwon_hit(world: World, from: Enemy, dodged: bool) -> void :
	if not dodged and effects.has("kaahi") and _kaahi_cd <= 0.0 and hp > 0.0:
		_kaahi_cd = GameData.KAAHI_CD
		heal(max_hp * float(effects.kaahi), world)
		world.sprite_fx("fx_sl_3", position, 0, 0.5, self)

		for h in world.heroes:
			if h != self and not h.downed and h.hp > 0.0 and h.position.distance_to(position) <= GameData.SOUL_LINK_RANGE:
				h.heal(h.max_hp * float(effects.kaahi) * GameData.KAAHI_PARTY, world)




func skill_guard(t: float) -> void :
	_skill_safe = maxf(_skill_safe, t)
	if _skill_guard_t > 0.0:
		return
	_skill_guard_t = SKILL_GUARD_EVERY
	_invuln = maxf(_invuln, t)





func start_dash(world: World, to: Vector3, time: float, opts: Dictionary) -> void :

	if world.tower != null and is_instance_valid(world.tower):
		to = world.tower.inside(to)
	dash = opts.duplicate()
	dash["from"] = position
	dash["to"] = to
	dash["time"] = maxf(0.05, time)
	dash["t"] = 0.0
	dash["hit"] = {}
	dash["ghost"] = 0.0
	skill_guard(time + 0.15)
	var dir: = (to - position) * Vector3(1, 0, 1)
	if dir.length_squared() > 0.001:
		facing = dir.normalized()
		visual.face(facing)
	visual.play(int(opts.get("pose", RoVisual.PC_ATTACK)), false, true)
	visual.speed_scale = visual.action_length(int(opts.get("pose", RoVisual.PC_ATTACK))) / maxf(0.1, time)
	_attack_anim = time + 0.1


func _tick_dash(world: World, delta: float) -> void :
	dash.t = float(dash.t) + delta
	var f: = clampf(float(dash.t) / float(dash.time), 0.0, 1.0)
	var from: Vector3 = dash.from
	var to: Vector3 = dash.to
	var at: = from.lerp(to, f)
	var step: = world.map.slide(position, (at - position) * Vector3(1, 0, 1))
	position = Vector3(step.x, world.map.height_at(step), step.z)

	visual.position.y = sin(f * PI) * float(dash.get("height", 0.0))
	dash.ghost = float(dash.ghost) - delta
	if float(dash.ghost) <= 0.0:
		dash.ghost = 0.035
		world.afterimage(self, Color(dash.get("color", Color(1, 0.9, 0.7)), 0.5))
	if float(dash.get("dmg", 0.0)) > 0.0:
		world.damage_tag = str(dash.get("tag", ""))
		world.damage_by = self
		for e in world.enemies_in_radius(position, float(dash.width)):
			if dash.hit.has(e) or e.dead:
				continue
			dash.hit[e] = true
			var away: = ((e.position - position) * Vector3(1, 0, 1)).normalized()
			world.damage_enemy(e, float(dash.dmg), away * float(dash.get("knock", 3.0)), "skill", basic_element())
			world.spawn_fx("hit", e.position + Vector3(0, 0.6, 0), 0.8, 0.9)
			if dash.hit.size() <= 3:
				world.play_sound("hit_fist", 0.04, -6.0)
	if f >= 1.0:
		visual.position.y = 0.0
		var done: = dash
		dash = {}
		world.dash_landed(self, done)





func aura_mult(id: String, level: int, charges: = 0) -> float:
	var dur: = GameData.skill_value(id, "duration", level) * duration_mult
	var cd: = GameData.skill_value(id, "cooldown", level) * cd_for(id)
	var k: = clampf(dur / maxf(0.05, cd), 1.0, GameData.AURA_OVERLAP_MAX)
	if GameData.has_meta("aura_overlap_off"):
		k = 1.0
	return k * halo_mult(charges)



func halo_mult(charges: = 0) -> float:
	if not effects.has("aura_dmg"):
		return 1.0
	return (1.0 + float(effects.aura_dmg)) * (1.0 + float(effects.get("aura_stack", 0.0)) * clampi(charges, 0, GameData.AURA_STACK_MAX))



func halo_area() -> float:
	return 1.0 + float(effects.get("aura_area", 0.0))







func storm_eye_add(world: World, key: String, s: Dictionary, beat: Dictionary, r: float, total: float, life: float, boss: = 0.0) -> void :
	var a: Dictionary = storm_eye.get(key, {})
	if a.is_empty():
		a = {"layers": [], "t": 0.0, "fx_t": 0.0, "charges": -1, "linger": 0.0}
		storm_eye[key] = a
	var up: = not (a.layers as Array).is_empty()
	a.charges = mini(int(a.charges) + 1, GameData.AURA_STACK_MAX) if up else 0
	a["r"] = r
	a["color"] = Color(s.get("color", Color(0.7, 0.85, 1.0)))
	a["fx"] = str(s.get("fx", ""))
	a["fx_size"] = float(s.get("fx_size", 1.0))
	a["fx_int"] = float(s.get("fx_intensity", 1.0))
	var k: = (1.0 + float(effects.get("storm_eye", 0.0))) * halo_mult(int(a.charges))
	var dmg: = total * k
	var extra: = maxf(0.0, boss) * k
	var tag: = world.damage_tag
	var layers: Array = a.layers
	if layers.size() >= GameData.STORM_EYE_LAYERS:


		for l in layers:
			if str(l.tag) == tag:
				var left: = maxf(float(l.left), life)
				l.rate = (float(l.rate) * float(l.left) + dmg) / left
				l.brate = (float(l.brate) * float(l.left) + extra) / left
				l.left = left
				l.sk = beat
				return
	layers.append({"rate": dmg / maxf(0.05, life), "brate": extra / maxf(0.05, life), "left": life, "tag": tag, "sk": beat})





func _storm_eye_status(world: World, beat: Dictionary, r: float) -> void :
	var now: = world.clock
	if _eye_status.size() > 512:
		for id in _eye_status.keys():
			if float(_eye_status[id]) <= now:
				_eye_status.erase(id)
	var chance: = float(beat.eye_chance) + float(effects.get("status_chance", 0.0))
	var t: = float(beat.eye_time) * duration_mult
	for e in world.enemies_in_radius(position, r):
		if e.dead:
			continue
		var id: = e.get_instance_id()
		if float(_eye_status.get(id, 0.0)) > now or randf() >= chance:
			continue
		world.apply_status(e, str(beat.eye_status), t, chance)
		_eye_status[id] = now + t + GameData.STORM_EYE_STATUS_CD





func _tick_aura_focus(world: World, delta: float) -> void :
	var r: = 0.0
	for kind in aura:
		r = maxf(r, float(aura[kind].get("range", 0.0)))
	if powers.has("gospel") and not gospel.is_empty():
		r = maxf(r, float(gospel.get("range", 0.0)))
	for key in storm_eye:
		if not (storm_eye[key].layers as Array).is_empty():
			r = maxf(r, float(storm_eye[key].r))
	if r <= 0.0:
		_focus.clear()
		return
	var seen: = {}
	for e in world.enemies_in_radius(position, r):
		if not e.is_boss or e.dead:
			continue
		var id: = e.get_instance_id()
		var f: Array = _focus.get(id, [0.0, 0])
		f[0] = float(f[0]) + delta
		var top: = roundi((GameData.AURA_FOCUS_MAX - 1.0) / GameData.AURA_FOCUS_STEP)
		var step: = mini(int(float(f[0])), top)
		if step > int(f[1]):
			f[1] = step
			world.number(e.position + Vector3(0, 3.4, 0), tr("Foco del aura x%s") % str(snappedf(1.0 + GameData.AURA_FOCUS_STEP * step, 0.01)), 
				Color(1.0, 0.82, 0.35), step == top)
		_focus[id] = f
		seen[id] = true
	for id in _focus.keys():
		if not seen.has(id):
			_focus.erase(id)




func aura_focus(e: Enemy) -> float:
	if e == null or not e.is_boss or GameData.has_meta("aura_focus_off"):
		return 1.0
	var f = _focus.get(e.get_instance_id())
	if f == null:
		return 1.0
	return 1.0 + minf(float(f[0]) * GameData.AURA_FOCUS_STEP, GameData.AURA_FOCUS_MAX - 1.0)








func _aura_blast(world: World, near: Array, r: float, dmg: float, el: String, sk: = {}, chance: = 0.0, raw: = false, knock: = 0.0) -> bool:
	var bosses: = near.filter( func(e): return e.is_boss and not e.dead and aura_focus(e) > 1.0)
	if not world.aoe_native(position, r, dmg, el, knock, sk, chance, raw):
		return false
	for e in bosses:
		if is_instance_valid(e) and not e.dead:
			world.damage_enemy(e, dmg * (aura_focus(e) - 1.0), Vector3.ZERO, "skill", el)
	return true






func _tick_storm_eye(world: World, delta: float) -> void :
	for key in storm_eye.keys():
		var a: Dictionary = storm_eye[key]
		var layers: Array = a.layers
		var glow = a.get("glow")
		if layers.is_empty():
			a.linger = float(a.linger) - delta
			if float(a.linger) <= 0.0:
				if glow != null and is_instance_valid(glow):
					glow.queue_free()
				storm_eye.erase(key)
				continue
		var r: = float(a.r)
		if glow != null and is_instance_valid(glow) and absf(float(a.get("glow_r", 0.0)) - r) > r * 0.1:
			glow.queue_free()
			glow = null
		if glow == null or not is_instance_valid(glow):
			var col: Color = a.color
			glow = Node3D.new()
			world.fx_root.add_child(glow)
			var was: = Vfx.dim
			Vfx.dim = 1.0
			Vfx.magic_circle(glow, Vector3.ZERO, r, Color(col, 0.34), 0.0, "mvp_rune", 0.6, GameData.HERO_FX_PRIORITY - 1, true)
			Vfx.magic_circle(glow, Vector3.ZERO, r * 0.6, Color(col.lightened(0.3), 0.28), 0.0, "mvp_hexa", -1.2, GameData.HERO_FX_PRIORITY - 1, true)
			Vfx.dim = was
			a["glow"] = glow
			a["glow_r"] = r

		Vfx.hold_dim(glow, Vfx.dim * (clampf(float(a.linger) / GameData.STORM_EYE_LINGER, 0.0, 1.0) if layers.is_empty() else 1.0))
		glow.global_position = Vector3(position.x, position.y + 0.02, position.z)
		if layers.is_empty():
			continue

		a.fx_t = float(a.fx_t) - delta
		if float(a.fx_t) <= 0.0:
			a.fx_t = GameData.STORM_EYE_FX_EVERY
			var spot: = position + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).limit_length(1.0) * r * 0.6
			var look: = minf(r * 0.4, GameData.AOE_FX_MAX) * float(a.fx_size)
			if str(a.fx) == "" or world.spawn_fx(str(a.fx), spot, look, float(a.fx_int)) == null:
				Vfx.ring(world.fx_root, position, r, Color(a.color), 0.3)
		a.t = float(a.t) - delta
		if float(a.t) > 0.0:
			continue
		a.t = GameData.STORM_EYE_TICK
		var by_tag: = {}
		for i in range(layers.size() - 1, -1, -1):
			var l: Dictionary = layers[i]
			var tag: = str(l.tag)
			if not by_tag.has(tag):
				by_tag[tag] = [0.0, l.sk, 0.0]
			var dt: = minf(GameData.STORM_EYE_TICK, float(l.left))
			by_tag[tag][0] += float(l.rate) * dt
			by_tag[tag][2] += float(l.brate) * dt
			l.left = float(l.left) - GameData.STORM_EYE_TICK
			if float(l.left) <= 0.0:
				layers.remove_at(i)
		if layers.is_empty():
			a.linger = GameData.STORM_EYE_LINGER
		if downed or hp <= 0.0:
			continue
		var bosses: Array = []
		for e in world.enemies_in_radius(position, r):
			if e.is_boss and not e.dead:
				bosses.append(e)
		for tag in by_tag:
			world.damage_tag = str(tag)
			world.damage_by = self
			world.delayed_aoe(position, r, float(by_tag[tag][0]), 0.0, by_tag[tag][1], false)


			var crowd: = float(by_tag[tag][0])
			var more: = float(by_tag[tag][2])
			var beat: Dictionary = by_tag[tag][1]
			if beat.has("eye_status"):
				_storm_eye_status(world, beat, r)
			var el: = Skills.element_of(self, beat)
			for e in bosses:
				if is_instance_valid(e) and not e.dead:
					var add: = (crowd + more) * aura_focus(e) - crowd
					if add > 0.0:
						world.damage_enemy(e, add, Vector3.ZERO, "skill", el)
		world.damage_by = null





func _tick_aura(world: World, delta: float) -> void :
	for kind in aura.keys():
		_tick_one_aura(world, delta, str(kind))


func _tick_one_aura(world: World, delta: float, kind: String) -> void :
	var a: Dictionary = aura[kind]
	var glow = a.get("glow")
	if not powers.has("warmth_" + kind):
		if glow != null and is_instance_valid(glow):
			glow.queue_free()
		aura.erase(kind)
		return
	if glow == null or not is_instance_valid(glow):
		var col: Color = a.color
		glow = Node3D.new()
		world.fx_root.add_child(glow)

		var was: = Vfx.dim
		Vfx.dim = 1.0


		if str(a.kind) == "moon":


			var halo: = _glow_quad(3.0, Color(0.45, 0.65, 1.0, 0.55))
			halo.position = Vector3(0, 5.6, 0)
			glow.add_child(halo)
			var disc: = _glow_quad(1.4, Color(0.8, 0.9, 1.0, 0.9))
			disc.position = Vector3(0, 5.6, 0)
			glow.add_child(disc)
			var core: = _glow_quad(0.7, Color(1.0, 1.0, 1.0, 1.0))
			core.position = Vector3(0, 5.6, 0)
			glow.add_child(core)
		elif str(a.kind) == "sun":

			Vfx.magic_circle(glow, Vector3.ZERO, float(a.range), Color(1.0, 0.85, 0.55, 0.5), 0.0, "sun_constellation", 0.25, GameData.HERO_FX_PRIORITY - 1, true)
			Vfx.magic_circle(glow, Vector3.ZERO, float(a.range) * 0.72, Color(1.0, 0.6, 0.2, 0.36), 0.0, "sun_rays", -0.45, GameData.HERO_FX_PRIORITY - 1, true)
		else:
			Vfx.magic_circle(glow, Vector3.ZERO, float(a.range), Color(col, 0.34), 0.0, "mvp_rune", 0.6, GameData.HERO_FX_PRIORITY - 1, true)
			Vfx.magic_circle(glow, Vector3.ZERO, float(a.range) * 0.6, Color(col.lightened(0.3), 0.3), 0.0, "mvp_hexa", -1.2, GameData.HERO_FX_PRIORITY - 1, true)
		Vfx.dim = was
		a["glow"] = glow
	Vfx.hold_dim(glow, Vfx.dim)
	glow.global_position = Vector3(position.x, position.y + 0.02, position.z)
	a.t = float(a.t) - delta
	if float(a.t) > 0.0:
		return
	a.t = float(a.every)
	world.damage_tag = str(a.tag)
	world.damage_by = self
	var r: = float(a.range)
	if str(a.kind) == "moon":
		_moon_tick(world, a, r)
	elif str(a.kind) == "sun":
		var near: = world.enemies_in_radius(position, r)


		var touch: = GameData.SG_SUN_PUSH_NEAR * GameData.SG_SUN_PUSH_NEAR
		if not near.is_empty() and _aura_blast(world, near, r, float(a.dmg), str(a.element)):
			for e in world.enemies_in_radius(position, GameData.SG_SUN_PUSH_NEAR):
				var flat: = (e.position - position) * Vector3(1, 0, 1)
				if not e.dead and flat.length_squared() <= touch:
					e.shove(flat.normalized() * float(a.knock))
		else:
			for e in near:
				var flat: = (e.position - position) * Vector3(1, 0, 1)
				var push: = flat.normalized() * float(a.knock) if flat.length_squared() <= touch else Vector3.ZERO
				world.damage_enemy(e, float(a.dmg) * aura_focus(e), push, "skill", str(a.element))
		if not near.is_empty():
			Vfx.ring(world.fx_root, position, r, Color(1.0, 0.6, 0.25, 0.7), 0.3)
			world.play_sound("fire_hit1", 0.25, -14.0)
	else:

		var near: = world.enemies_in_radius(position, r)
		if near.is_empty():
			return
		var e: Enemy = near.pick_random()
		world.star_fall(self, e.position, float(a.area), float(a.dmg), str(a.element))

		var more: = float(a.dmg) * (aura_focus(e) - 1.0)
		if more > 0.0:
			world.damage_enemy(e, more, Vector3.ZERO, "skill", str(a.element))
	world.damage_by = null





func _moon_tick(world: World, a: Dictionary, r: float) -> void :
	var near: = world.enemies_in_radius(position, r)
	if near.is_empty():
		return
	var n: = 0




	var alive: = 0
	for e in near:
		if not e.dead and e.prop == "":
			alive += 1
	if _aura_blast(world, near, r, float(a.dmg), str(a.element), {"status": "freeze", "status_time": 1.2}, float(a.get("chance", 0.0)), true):
		n = alive
	else:
		for e in near:
			if e.dead or e.prop != "":
				continue
			world.damage_enemy(e, float(a.dmg) * aura_focus(e), Vector3.ZERO, "skill", str(a.element))
			if not e.dead and randf() < float(a.get("chance", 0.0)):
				world.apply_status(e, "freeze", 1.2)
			n += 1
	var struck: = n
	n = mini(n, GameData.MOON_HEAL_MAX)
	if n > 0 and hp > 0.0 and float(a.get("leech", 0.0)) > 0.0:
		var hp0: = hp
		hp = minf(max_hp, hp + max_hp * float(a.leech) * n)
		if hp > hp0:
			run_healed += hp - hp0
			if self == world.player and world.meter_stats.has("healed"):
				world.meter_stats.healed += hp - hp0
			world.meter_heal_add(str(a.tag), hp - hp0, self, self)



	var beams: = 0
	for e in near:
		if beams >= 3 or struck == 0:
			break
		if e.dead or randf() > 3.0 / float(struck):
			continue
		beams += 1
		Vfx.column(world.fx_root, e.position, Color(0.6, 0.8, 1.0, 0.8))
	for i in mini(near.size(), 8):
		var e: Enemy = near[i]
		if not e.dead:
			Vfx.glow(e.position + Vector3(0, randf_range(0.5, 1.2), 0), randf_range(0.35, 0.55), Color(0.75, 0.88, 1.0, 0.85), 0.5, 0.3)
	world.play_sound("frost_hit", 0.25, -16.0)




func _kaizel(world: World) -> void :
	_legend_cd["kaizel"] = float(effects.kaizel)
	hp = max_hp * GameData.KAIZEL_HP
	_invuln = 2.0
	visual.play(RoVisual.PC_IDLE, true, true)
	world.legend_proc(self, tr("¡Kaizel!"), Color(1.0, 0.95, 0.8))
	world.play_sound("sl_soul", 0.0, -2.0)
	world.sprite_fx("fx_sl_3", position, 0, 1.0, self)
	Vfx.burst(world.fx_root, position, 5.0, Color(0.85, 0.8, 1.0))
	for e in world.enemies_in_radius(position, 5.0):
		var push: = ((e.position - position) * Vector3(1, 0, 1)).normalized() * 10.0
		world.damage_enemy(e, 40.0, push, "skill", "neutral", "kaizel")




func _update_falcon() -> void :
	if not job2.get("falcon", false):
		if falcon != null:
			falcon.queue_free()
			falcon = null
		return
	if falcon == null or not is_instance_valid(falcon):

		var spr: = RoAssets.sprite(["falcon_pet_sniper", "falcon_pet"] if reborn else ["falcon_pet"])
		if spr == null:
			return
		falcon = RoVisual.new()
		add_child(falcon)
		falcon.setup(spr, Color.WHITE, 20, 0.0)


		falcon.play(0, true)

	falcon.position = FALCON_SPOT
	falcon.scale = Vector3.ONE * 0.8




func _tick_legend(delta: float, world: World) -> void :
	for k in _legend_cd:
		_legend_cd[k] -= delta
	if thor_stacks > 0:
		_thor_t -= delta
		if _thor_t <= 0.0:
			thor_stacks = 0
	if effects.is_empty() or not world.running:
		return
	if effects.has("valhalla") and float(_legend_cd.get("valhalla", effects.valhalla)) <= 0.0:
		_legend_cd["valhalla"] = float(effects.valhalla)
		add_power("berserk_potion", GameData.VALHALLA_TIME)
		world.emote(self, "anger", 2.0)
		world.legend_proc(self, tr("¡Furia de Valhalla!"), Color(1.0, 0.4, 0.3), "firepillar")
	elif effects.has("valhalla") and not _legend_cd.has("valhalla"):
		_legend_cd["valhalla"] = float(effects.valhalla)
	if effects.has("odin_wind") and float(_legend_cd.get("odin_wind", effects.odin_wind)) <= 0.0:
		_legend_cd["odin_wind"] = float(effects.odin_wind)
		world.pull_all_pickups(Color(0.7, 0.9, 1.0))
	elif effects.has("odin_wind") and not _legend_cd.has("odin_wind"):
		_legend_cd["odin_wind"] = float(effects.odin_wind)
	if effects.has("blood_trail") or not _puddles.is_empty():
		_blood_trail(world, delta)
	if effects.has("aegis_wave"):
		_aegis_tick(world, delta)
	if effects.has("gods_fury"):
		_gods_boss(world, delta)
	_legend_pieces(world)




func _grasshopper_counter(world: World, from: Enemy) -> void :
	if not has_dish("fried_grasshopper") or from == null or not is_instance_valid(from) or from.dead:
		return
	world.damage_tag = "grasshopper"
	world.damage_by = self
	var away: = ((from.position - position) * Vector3(1, 0, 1)).normalized()
	world.damage_enemy(from, basic_atk() * float(GameData.RECIPES.fried_grasshopper.counter), away * 2.0, "basic", basic_element())
	world.spawn_fx("hit", from.position + Vector3(0, 0.7, 0), 0.8)





var _foxfire_t: = 0.0
func _tick_foxfire(world: World, delta: float) -> void :
	_foxfire_t -= delta
	if _foxfire_t > 0.0 or downed or hp <= 0.0:
		return
	var r: Dictionary = GameData.RECIPES.nine_tail_dish
	var near: = world.enemies_in_radius(position, float(r.fox_range)).filter( func(e): return not e.dead and e.prop == "")
	if near.is_empty():
		_foxfire_t = 0.3
		return
	_foxfire_t = float(r.fox_every)
	near.sort_custom( func(a, b): return a.position.distance_squared_to(position) < b.position.distance_squared_to(position))
	world.damage_tag = "nine_tail"
	world.damage_by = self
	for e in near.slice(0, int(r.fox_count)):
		world._bounce_trace(position + Vector3(0, 1.0, 0), e.position + Vector3(0, 0.6, 0), Color(1.0, 0.55, 0.2))
		world.spawn_fx("firehit1", e.position + Vector3(0, 0.5, 0), 0.5, 0.8)
		world.damage_enemy(e, basic_atk() * float(r.fox_mult), Vector3.ZERO, "basic", "fire")





func _parry_credit(world: World, from: Enemy, pierce: bool) -> void :
	if effects.has("parry"):
		LORD_KNIGHT.credit(world, self, from, pierce)





func aegis_charge(world: World) -> void :
	if not effects.has("aegis_wave") or downed or world.clock < _aegis_at:
		return
	_aegis_at = world.clock + GameData.AEGIS_WAVE_GAP
	aegis_charges += 1
	if aegis_charges >= GameData.AEGIS_WAVE_CHARGES:
		_aegis_fire(world)
		return
	var k: = float(aegis_charges) / GameData.AEGIS_WAVE_CHARGES
	Vfx.ring(world.fx_root, position + Vector3(0, 0.06, 0), 0.7 + 1.1 * k, Color(1.0, 0.92, 0.6, 0.35 + 0.5 * k), 0.3)
	world.play_sound("guard_block", 0.1, -17.0, 1.0 + 0.7 * k)




var _aegis_auto: = 0.0
func _aegis_fire(world: World) -> void :
	aegis_charges = 0
	_aegis_auto = 0.0
	world.aegis_wave(self, float(effects.aegis_wave))

	if effects.has("aegis_fury"):
		add_power("aegis_fury", GameData.AEGIS_FURY_TIME)



func _aegis_tick(world: World, delta: float) -> void :
	if downed:
		return
	_aegis_auto += delta
	if _aegis_auto < GameData.AEGIS_WAVE_EVERY:
		return
	var r: = GameData.AEGIS_WAVE_RADIUS * sqrt(area_mult)
	for e in world.enemies_in_radius(position, r):
		if not e.dead:
			_aegis_fire(world)
			return







func _retaliate_dodge(world: World) -> void :
	if pacts.has("retaliation") or effects.has("oath_dodge"):
		_autocast_when_hit(world)







var gods_stacks: = 0
var _gods_shown: = 0
var _gods_t: = 0.0
var _gods_gap: = 0.0
var _gods_thunder_at: = -99.0
func gods_kill(world: World) -> void :
	var cap: = int(effects.get("gods_fury", 0.0))
	if cap <= 0 or downed:
		return
	gods_stacks = mini(cap, gods_stacks + 1)
	_gods_t = GameData.GODS_FURY_TIME
	add_power("gods_fury", GameData.GODS_FURY_TIME)
	if gods_stacks >= cap and effects.has("gods_thunder") and world.clock >= _gods_thunder_at:
		_gods_thunder_at = world.clock + GameData.GODS_THUNDER_CD
		_gods_thunder(world)






var _gods_boss_t: = 0.0
var _gods_boss_hp: = {}



var _gods_main_hp: = -1.0
var _gods_main_at: = -9.0
func _gods_boss(world: World, delta: float) -> void :
	var mb: Enemy = world.boss
	if mb != null and is_instance_valid(mb) and not mb.dead:
		if _gods_main_hp >= 0.0 and mb.hp < _gods_main_hp and mb.last_hit_by == self:
			_gods_main_at = world.clock
		_gods_main_hp = mb.hp
	else:
		_gods_main_hp = -1.0
	_gods_boss_t += delta
	if _gods_boss_t < 1.0:
		return
	_gods_boss_t = 0.0
	var seen: = {}
	var hit: = world.clock - _gods_main_at < 1.0
	for b in world.bosses_alive():
		var id: int = b.get_instance_id()
		seen[id] = b.hp
		if _gods_boss_hp.has(id) and b.hp < float(_gods_boss_hp[id]) and b.last_hit_by == self:
			hit = true
	_gods_boss_hp = seen
	if hit:
		for i in GameData.GODS_BOSS_CHARGES:
			gods_kill(world)


func _gods_tick(delta: float) -> void :
	_gods_t -= delta
	if _gods_t <= 0.0:
		gods_stacks = 0
	_gods_gap -= delta
	if gods_stacks != _gods_shown and (_gods_gap <= 0.0 or gods_stacks == 0):
		_gods_shown = gods_stacks
		_gods_gap = 0.5
		recompute()









func _gods_thunder(world: World) -> void :
	var dps: = legend_dps(world)
	if dps <= 0.0:
		return
	var hit: = dps * GameData.GODS_THUNDER_SECS * legend_unit(world.stagger.THOR_TAG)


	var hit_boss: = dps * GameData.GODS_THUNDER_SECS * legend_unit(world.stagger.THOR_TAG, true)
	var r: = GameData.GODS_THUNDER_RADIUS * sqrt(area_mult)
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = world.stagger.THOR_TAG
	world.damage_by = self
	var fx: = 0
	for e in world.enemies_in_radius(position, r):
		if e.dead or e.prop != "":
			continue
		if fx < 12:
			world.spawn_fx("lightning", e.position, 0.9, 0.8)
			fx += 1

		var keep_crit: = world.dot_can_crit
		world.dot_can_crit = false
		world.damage_enemy(e, hit_boss if e.is_boss else hit, Vector3.ZERO, "poison", "neutral", world.stagger.THOR_TAG)
		world.dot_can_crit = keep_crit

		if e.is_boss and not e.dead and world.stagger.fits(world, e):
			world.stagger.add(world, e, GameData.GODS_THUNDER_POISE, "gods_thunder")
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	var kfx: = world.hero_fx_begin(self)
	Vfx.ring(world.fx_root, position + Vector3(0, 0.06, 0), r, Color(1.0, 0.85, 0.4, 0.7), 0.35)
	world.hero_fx_end(kfx)
	world.label_over(self, tr("¡Trueno de los Dioses!"), Color(1.0, 0.8, 0.35))
	world.play_sound("thunder", 0.1, -4.0)
	world.shake(0.25)







func legend_dps(world: World) -> float:

	var f: = Engine.get_process_frames()
	if f == _ldps_frame:
		return _ldps
	_ldps_frame = f
	world.meter_sync()
	var total: = 0.0
	var rows: Dictionary = world.meter
	if world.heroes.size() > 1 and slot < world.meter_hero.size():
		rows = world.meter_hero[slot]
		for k in rows:
			total += float(rows[k].dmg)
	else:
		total = float(world.meter_stats.get("total", 0.0))



	total -= float(world.meter_stats.get("legend_%d" % slot, 0.0))
	for t in LEGEND_DOTS:
		if rows.has(t):
			total -= float(rows[t].dmg)



	for t in [world.stagger.THOR_TAG, "sg_orbital"]:
		if rows.has(t):
			total -= float(rows[t].dmg)

	_ldps = maxf(0.0, total) / maxf(30.0, world.measure_time() - world.meter_from) if is_finite(total) else 0.0
	return _ldps



func _meter_now(world: World) -> float:





	world.meter_sync()
	if world.heroes.size() > 1 and slot < world.meter_hero.size():
		var sum: = 0.0
		for row in world.meter_hero[slot].values():
			sum += float((row as Dictionary).get("dmg", 0.0))
		return sum
	return float(world.meter_stats.get("total", 0.0))





func _legend_hit(world: World, e: Enemy, dmg: float, push: Vector3, element: String, tag: String) -> void :
	if _volley_on:
		_volley.append([e, dmg, push, element, tag])
		return
	_legend_strike(world, e, dmg, push, element, tag)






var _volley: Array = []
var _volley_on: = false
func _volley_open() -> void :
	_volley_on = true
	_volley.clear()


func _volley_close(world: World) -> void :
	_volley_on = false
	var ids: = {}
	for h in _volley:
		if is_instance_valid(h[0]):
			ids[(h[0] as Enemy).get_instance_id()] = true
	var share: = 1.0 / maxf(1.0, ids.size())
	var hits: = _volley.duplicate()
	_volley.clear()
	for h in hits:
		if is_instance_valid(h[0]) and not (h[0] as Enemy).dead:
			_legend_strike(world, h[0], float(h[1]) * share, h[2], str(h[3]), str(h[4]))


func _legend_strike(world: World, e: Enemy, dmg: float, push: Vector3, element: String, tag: String) -> void :
	var outer: = _strike_depth == 0








	if outer and e.is_boss and not _legend_probing and not e.def.get("dummy", false):
		var key: = "lg_probe_%d" % slot
		if not e.has_meta(key):
			e.set_meta(key, true)
			_legend_probing = true
			_legend_strike(world, e, dmg * LEGEND_PROBE, Vector3.ZERO, element, tag)
			_legend_probing = false
			if not is_instance_valid(e) or e.dead:
				return
	var hp0: = maxf(0.0, e.hp)
	var sent: = dmg * legend_unit(tag, e.is_boss)





	var m0: = _meter_now(world) if outer else 0.0
	_strike_depth += 1
	var keep_crit: = world.dot_can_crit
	world.dot_can_crit = false
	world.damage_enemy(e, sent, push, "poison", element, tag)
	world.dot_can_crit = keep_crit
	_strike_depth -= 1
	var took: = maxf(0.0, hp0 - maxf(0.0, e.hp))
	var metered: = maxf(0.0, _meter_now(world) - m0) if outer else 0.0
	if outer:
		var k: = "legend_%d" % slot
		world.meter_stats[k] = float(world.meter_stats.get(k, 0.0)) + metered






	if outer and e.def.get("dummy", false) and not GameData.has_meta("legend_dummy_off"):
		took = metered
		hp0 = INF


	elif outer and took <= 0.0 and metered > 0.0:
		took = metered
		hp0 = INF






	var el: = GameData.element_mult(element, e.element())
	if sent > 0.0 and took > 0.0 and took >= hp0 and el > 0.01:
		var lo: = log(took / sent / el)
		var g0: = log(maxf(1e-09, dmg_mult * skill_mult_for(tag)))
		if e.is_boss:
			if is_nan(_legend_m_boss) or _legend_m_boss < lo:
				_legend_m_boss = clampf(lo, g0 - LEGEND_M_BELOW, g0 + LEGEND_M_ABOVE)
		elif is_nan(_legend_m) or _legend_m < lo:
			_legend_m = clampf(lo, g0 - LEGEND_M_BELOW, g0 + LEGEND_M_ABOVE)
	elif sent > 0.0 and took > 0.0 and took < hp0 and el > 0.01:
		var m: = log(took / sent / el)





		var g: = log(maxf(1e-09, dmg_mult * skill_mult_for(tag)))





		if e.is_boss:
			_legend_m_boss = m if is_nan(_legend_m_boss) or _legend_probing else lerpf(_legend_m_boss, m, 0.15)
			_legend_m_boss = clampf(_legend_m_boss, g - LEGEND_M_BELOW, g + LEGEND_M_ABOVE)
		else:
			_legend_m = m if is_nan(_legend_m) else lerpf(_legend_m, m, 0.15)
			_legend_m = clampf(_legend_m, g - LEGEND_M_BELOW, g + LEGEND_M_ABOVE)








var _legend_m: = NAN
var _legend_m_boss: = NAN
var _strike_depth: = 0


const LEGEND_PROBE: = 1e-09
var _legend_probing: = false
const DREAM_DEPTH: = 6


const LEGEND_M_BELOW: = 4.6
const LEGEND_M_ABOVE: = 13.8




func legend_unit(tag: String, boss: = false) -> float:
	var g: = maxf(1e-09, dmg_mult * skill_mult_for(tag))
	if boss:
		var mb: = _legend_m_boss if not is_nan(_legend_m_boss) else (_legend_m if not is_nan(_legend_m) else log(g))
		return exp( - maxf(mb, log(g)))
	if is_nan(_legend_m):
		return 1.0 / g
	return exp( - _legend_m)



const LEGEND_ROWS: = {"einherjar": true, "valk_spear": true, "mjolnir": true, "valk_gale": true, "thor_chain": true, 
	"thor_hammers": true, "thor_quake": true, "asprika_mark": true, "thor_echo": true, "dream_burst": true, "nightmare": true, 
	"burn:flame_aura": true, "blood_wave": true, "blood_sword": true, "alch_pop": true, "alch_flora": true, "bradium_burst": true, 
	"vamp_bats": true, "vamp_bite": true, "blood_trail": true, "bleed:vamp_bats": true, "bleed:vamp_bite": true, 
	"bleed:blood_trail": true}
const LEGEND_DOTS: = ["burn:flame_aura", "alch_flora", "bleed:vamp_bats", "bleed:vamp_bite", "bleed:blood_trail"]
var _ldps_frame: = -1
var _ldps: = 0.0


const EINHERJAR_COLOR: = Color(0.75, 0.9, 1.0)
const VALK_SPEAR_COLOR: = Color(1.0, 0.93, 0.65)
const MJOLNIR_COLOR: = Color(0.65, 0.8, 1.0)
const VALK_GALE_COLOR: = Color(0.7, 1.0, 0.85)
const ARCANE_ECHO_COLOR: = Color(0.7, 0.55, 1.0)

var _echo_n: = 0




func _legend_pieces(world: World) -> void :
	if downed:
		return
	if effects.has("flame_aura"):
		_flame_aura(world)
	for k in ["einherjar_charge", "valk_spear", "mjolnir", "alch_flora", "bradium_burst", "vamp_bite"]:
		if not effects.has(k):
			continue
		var every: float = {"einherjar_charge": GameData.EINHERJAR_EVERY, "valk_spear": GameData.VALK_SPEAR_EVERY, 
			"mjolnir": GameData.MJOLNIR_EVERY, "alch_flora": GameData.ALCH_FLORA_EVERY, "bradium_burst": GameData.BRADIUM_EVERY, 
			"vamp_bite": GameData.VAMP_BITE_EVERY}[k]
		if not _legend_cd.has(k):
			_legend_cd[k] = every
		elif float(_legend_cd[k]) <= 0.0:
			_legend_cd[k] = every
			match k:
				"einherjar_charge":
					_einherjar_charge(world)
				"valk_spear":
					_valk_spear(world)
				"mjolnir":
					_mjolnir(world)
				"alch_flora":
					_alch_flora(world)
				"bradium_burst":
					_bradium_burst(world)
				"vamp_bite":
					_vamp_bite(world)




func _legend_band(world: World, from: Vector3, d: Vector3, length: float, width: float, struck: Dictionary) -> Array:
	var out: = []
	for e in world.enemies_in_radius(from + d * length * 0.5, length * 0.5 + width * 0.5 + 1.0):
		if e.dead or e.prop != "" or struck.has(e):
			continue
		var rel: = (e.position - from) * Vector3(1, 0, 1)
		var along: = rel.dot(d)
		if along < -0.5 or along > length or (rel - d * along).length() > width * 0.5 + e.radius:
			continue
		struck[e] = true
		out.append(e)
	return out





func _einherjar_charge(world: World) -> void :
	var dps: = legend_dps(world)
	var near: = world.nearest_enemy(position, GameData.EINHERJAR_LEN * sqrt(area_mult))
	if dps <= 0.0 or near == null:
		return
	var d: = (near.position - position) * Vector3(1, 0, 1)
	if d.length_squared() < 0.0001:
		d = facing * Vector3(1, 0, 1)
	if d.length_squared() < 0.0001:
		return
	d = d.normalized()
	var side: = d.cross(Vector3.UP).normalized()
	var reach: = GameData.EINHERJAR_LEN * sqrt(area_mult)
	var width: = GameData.EINHERJAR_WIDTH * sqrt(area_mult)
	var from: = position - d * 1.0
	var kfx: = world.hero_fx_begin(self)
	for i in 3:
		var off: = (i - 1) * width * 0.35
		Vfx.strike_line(world.fx_root, from + side * off, d, reach, 1.3, EINHERJAR_COLOR, 0.06 * absf(i - 1))
	world.hero_fx_end(kfx)
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "einherjar"
	world.damage_by = self
	_volley_open()
	var dmg: = dps * GameData.EINHERJAR_SECS * float(effects.get("einherjar_charge", 1.0))
	for e in _legend_band(world, from, d, reach, width, {}):
		_legend_hit(world, e, dmg, d * 4.0, "neutral", "einherjar")
	_volley_close(world)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	world.legend_proc(self, tr("¡Carga de los Einherjar!"), EINHERJAR_COLOR)
	world.play_sound("bowling", 0.1, -5.0, 0.8)




func _valk_spear(world: World) -> void :
	var dps: = legend_dps(world)
	if dps <= 0.0:
		return
	var best: Enemy = null
	for e in world.enemies_in_radius(position, GameData.VALK_SPEAR_REACH * sqrt(area_mult)):
		if e.dead or e.prop != "":
			continue
		if best == null or e.max_hp > best.max_hp:
			best = e
	if best == null:
		return
	var at: = best.position
	var r: = GameData.VALK_SPEAR_RADIUS * sqrt(area_mult)
	var kfx: = world.hero_fx_begin(self)
	Vfx.column(world.fx_root, at, VALK_SPEAR_COLOR)
	Vfx.burst(world.fx_root, at + Vector3(0, 0.6, 0), r * 0.6, VALK_SPEAR_COLOR)
	Vfx.ring(world.fx_root, at + Vector3(0, 0.08, 0), r, VALK_SPEAR_COLOR, 0.4)
	world.hero_fx_end(kfx)
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "valk_spear"
	world.damage_by = self
	_volley_open()
	var dmg: = dps * GameData.VALK_SPEAR_SECS * float(effects.get("valk_spear", 1.0))
	for e in world.enemies_in_radius(at, r):
		if e.dead or e.prop != "":
			continue
		_legend_hit(world, e, dmg, Vector3.ZERO, "neutral", "valk_spear")
	_volley_close(world)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	if is_instance_valid(best) and not best.dead and world.stagger.fits(world, best):
		world.stagger.add(world, best, GameData.VALK_SPEAR_POISE, "valk_spear")
	world.label_over(self, tr("¡Elección de la Valquiria!"), VALK_SPEAR_COLOR)
	world.play_sound("reflect_shield", 0.1, -6.0, 1.2)



func _mjolnir(world: World) -> void :
	var dps: = legend_dps(world)
	if dps <= 0.0:
		return
	var r: = GameData.MJOLNIR_RADIUS * sqrt(area_mult)
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "mjolnir"
	world.damage_by = self
	_volley_open()
	var dmg: = dps * GameData.MJOLNIR_SECS * float(effects.get("mjolnir", 1.0))
	var fx: = 0
	for e in world.enemies_in_radius(position, r):
		if e.dead or e.prop != "":
			continue
		if fx < 8:
			world.spawn_fx("lightning", e.position, 0.8, 0.8)
			fx += 1
		_legend_hit(world, e, dmg, Vector3.ZERO, "neutral", "mjolnir")
	_volley_close(world)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	world.spawn_fx("lightning", position, 1.3, 0.8)
	var kfx: = world.hero_fx_begin(self)
	Vfx.ring(world.fx_root, position + Vector3(0, 0.06, 0), r, MJOLNIR_COLOR, 0.35)
	world.hero_fx_end(kfx)
	world.label_over(self, tr("¡Mjolnir!"), MJOLNIR_COLOR)
	world.play_sound("thunder", 0.1, -6.0)
	world.shake(0.15)




func _valk_gale(world: World, from: Enemy) -> void :
	if not effects.has("valk_gale") or downed or float(_legend_cd.get("valk_gale", 0.0)) > 0.0:
		return
	var dps: = legend_dps(world)
	if dps <= 0.0:
		return
	_legend_cd["valk_gale"] = GameData.VALK_GALE_CD
	var d: = facing * Vector3(1, 0, 1)
	if from != null and is_instance_valid(from) and not from.dead:
		d = (from.position - position) * Vector3(1, 0, 1)
	if d.length_squared() < 0.0001:
		return
	d = d.normalized()
	var reach: = GameData.VALK_GALE_LEN * sqrt(area_mult)
	var kfx: = world.hero_fx_begin(self)
	Vfx.strike_line(world.fx_root, position, d, reach, 1.4, VALK_GALE_COLOR)
	world.hero_fx_end(kfx)
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "valk_gale"
	world.damage_by = self
	_volley_open()
	var dmg: = dps * GameData.VALK_GALE_SECS * float(effects.get("valk_gale", 1.0))
	for e in _legend_band(world, position, d, reach, 1.6, {}):
		_legend_hit(world, e, dmg, d * 2.0, "neutral", "valk_gale")
	_volley_close(world)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	world.play_sound("bowling", 0.1, -9.0, 1.5)




func _aegis_flash(world: World) -> void :
	if not effects.has("aegis_flash") or downed or float(_legend_cd.get("aegis_flash", 0.0)) > 0.0:
		return
	_legend_cd["aegis_flash"] = GameData.AEGIS_FLASH_CD
	world.aegis_wave(self, GameData.AEGIS_FLASH_K * float(effects.aegis_flash))




func _arcane_echo(world: World, id: String, lv: int) -> void :
	if not effects.has("arcane_echo"):
		return
	var s: Dictionary = GameData.SKILLS[id]
	if not s.has("damage") or str(s.type) in ["buff", "passive", "shield", "heal", "summon"]:
		return
	_echo_n += 1
	if _echo_n < GameData.ARCANE_ECHO_EVERY:
		return
	_echo_n = 0
	world._own_timer(GameData.INT_DOUBLE_DELAY, _extra_cast.bind(world, 0, id, lv, "", false, tr("¡Eco!"), ARCANE_ECHO_COLOR))





const THOR_CHAIN_COLOR: = Color(0.6, 0.8, 1.0)
const FLAME_AURA_COLOR: = Color(1.0, 0.5, 0.2)
const DREAM_COLOR: = Color(0.75, 0.55, 1.0)
var _thor_kills: = 0
var _status_n: = 0




func legend_kill(world: World, e: Enemy) -> void :
	if effects.has("thor_chain"):
		_thor_kills += 1
		if _thor_kills >= GameData.THOR_CHAIN_KILLS and float(_legend_cd.get("thor_chain", 0.0)) <= 0.0:
			_thor_kills = 0
			_legend_cd["thor_chain"] = GameData.THOR_CHAIN_CD
			_thor_chain(world)
	if effects.has("dream_spread") and e.status != "" and not e.is_boss:
		_dream_spread(world, e)



func _thor_chain(world: World) -> void :
	var dps: = legend_dps(world)
	var at: = world.nearest_enemy(position, GameData.THOR_CHAIN_RANGE * 2.0)
	if dps <= 0.0 or at == null:
		return
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "thor_chain"
	world.damage_by = self
	var dmg: = dps * GameData.THOR_CHAIN_SECS * float(effects.get("thor_chain", 1.0))
	var struck: = {}
	var from: = position
	var kfx: = world.hero_fx_begin(self)
	for i in GameData.THOR_CHAIN_HOPS:
		if at == null:
			break
		struck[at] = true
		world._bounce_trace(from, at.position, THOR_CHAIN_COLOR)
		world.spawn_fx("lightning", at.position, 0.8, 0.8)
		from = at.position
		_legend_hit(world, at, dmg, Vector3.ZERO, "wind", "thor_chain")
		var next: Enemy = null
		var best: = INF
		for o in world.enemies_in_radius(from, GameData.THOR_CHAIN_RANGE):
			if o.dead or o.prop != "" or struck.has(o):
				continue
			var d2: = o.position.distance_squared_to(from)
			if d2 < best:
				best = d2
				next = o
		at = next
	world.hero_fx_end(kfx)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	world.label_over(self, tr("¡Rayo de Thor!"), THOR_CHAIN_COLOR)
	world.play_sound("thunder", 0.1, -8.0, 1.2)




func _dream_spread(world: World, e: Enemy) -> void :


	if _strike_depth >= DREAM_DEPTH:
		return
	var kind: = str(e.status)
	var at: = e.position
	var dps: = legend_dps(world)
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "dream_burst"
	world.damage_by = self
	var n: = 0
	for o in world.nearest_enemies(at, GameData.DREAM_SPREAD_RANGE, GameData.DREAM_SPREAD_N + 2):
		if n >= GameData.DREAM_SPREAD_N:
			break
		if o == e or o.dead or o.prop != "":
			continue
		n += 1
		world._bounce_trace(at, o.position, DREAM_COLOR)
		if dps > 0.0:
			_legend_hit(world, o, dps * GameData.DREAM_SPREAD_SECS * float(effects.get("dream_spread", 1.0)), Vector3.ZERO, "neutral", "dream_burst")
		if not o.dead:
			world.apply_status(o, kind, GameData.DREAM_SPREAD_TIME)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	if n > 0:
		var kfx: = world.hero_fx_begin(self)
		Vfx.burst(world.fx_root, at + Vector3(0, 0.5, 0), 1.4, DREAM_COLOR)
		world.hero_fx_end(kfx)




func nightmare_count(world: World) -> void :
	_status_n += 1
	if _status_n < GameData.NIGHTMARE_EVERY or float(_legend_cd.get("nightmare", 0.0)) > 0.0:
		return
	_status_n = 0
	_legend_cd["nightmare"] = GameData.NIGHTMARE_CD
	var dps: = legend_dps(world)
	if dps <= 0.0:
		return
	var r: = GameData.NIGHTMARE_RADIUS * sqrt(area_mult)
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "nightmare"
	world.damage_by = self
	_volley_open()
	var dmg: = dps * GameData.NIGHTMARE_SECS * float(effects.get("nightmare", 1.0))
	var fx: = 0
	for e in world.enemies_in_radius(position, r):
		if e.dead or e.prop != "":
			continue
		if fx < 8:
			world.spawn_fx("devil", e.position, 0.8, 0.8)
			fx += 1
		_legend_hit(world, e, dmg, Vector3.ZERO, "shadow", "nightmare")
	_volley_close(world)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	var kfx: = world.hero_fx_begin(self)
	Vfx.ring(world.fx_root, position + Vector3(0, 0.06, 0), r, DREAM_COLOR, 0.45)
	world.hero_fx_end(kfx)
	world.label_over(self, tr("¡Lluvia de pesadillas!"), DREAM_COLOR)





func _flame_aura(world: World) -> void :
	if float(_legend_cd.get("flame_aura", 0.0)) > 0.0:
		return
	_legend_cd["flame_aura"] = GameData.FLAME_AURA_GAP
	var near: Array = []
	for e in world.enemies_in_radius(position, radius + GameData.FLAME_AURA_REACH + 1.0):
		if e.dead or e.prop != "":
			continue
		if e.position.distance_to(position) <= radius + e.radius + GameData.FLAME_AURA_REACH:
			near.append(e)
	if near.is_empty():
		return
	var each: = basic_atk() * GameData.FLAME_AURA_HIT * float(effects.get("flame_aura", 1.0)) / near.size()
	for e in near:
		world.dots.burn_on(world, e, each, "flame_aura", self)
	var kfx: = world.hero_fx_begin(self)
	Vfx.ring(world.fx_root, position + Vector3(0, 0.08, 0), radius + GameData.FLAME_AURA_REACH, FLAME_AURA_COLOR, 0.3)
	world.hero_fx_end(kfx)





func on_break(world: World, e: Enemy, stun: float) -> void :
	if not (effects.has("thor_hammers") or effects.has("thor_quake") or effects.has("asprika_mark") or effects.has("thor_echo")):
		return
	var dps: = legend_dps(world)
	if dps <= 0.0 or e == null or not is_instance_valid(e) or e.dead:
		return
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_by = self
	var kfx: = world.hero_fx_begin(self)
	if effects.has("thor_hammers"):
		world.damage_tag = "thor_hammers"
		var spots: Array = [e.position]
		for o in world.nearest_enemies(e.position, GameData.THOR_HAMMER_REACH, GameData.THOR_HAMMERS + 2):
			if spots.size() >= GameData.THOR_HAMMERS:
				break
			if o != e and not o.dead and o.prop == "":
				spots.append(o.position)
		var dmg: = dps * GameData.THOR_HAMMER_SECS * float(effects.thor_hammers)
		var hit: = {}
		for at: Vector3 in spots:
			Vfx.column(world.fx_root, at, THOR_CHAIN_COLOR)
			world.spawn_fx("lightning", at, 1.0, 0.8)
			for o in world.enemies_in_radius(at, GameData.THOR_HAMMER_RADIUS):
				if o.dead or o.prop != "":
					continue

				hit[o] = int(hit.get(o, 0)) + 1
				_legend_hit(world, o, dmg, Vector3.ZERO, "wind", "thor_hammers")
		world.shake(0.2)
	if effects.has("thor_quake"):
		world.damage_tag = "thor_quake"
		var r: = GameData.THOR_QUAKE_RADIUS * sqrt(area_mult)
		Vfx.ring(world.fx_root, e.position + Vector3(0, 0.08, 0), r, Color(1.0, 0.85, 0.45), 0.5)
		world.spawn_fx("quagmire", e.position, 1.2, 0.8)
		var dmg: = dps * GameData.THOR_QUAKE_SECS * float(effects.thor_quake)
		for o in world.enemies_in_radius(e.position, r):
			if o == e or o.dead or o.prop != "":
				continue
			_legend_hit(world, o, dmg, Vector3.ZERO, "earth", "thor_quake")
			if not o.dead and not o.is_boss:
				world.apply_status(o, "stun", GameData.THOR_QUAKE_STUN)
		world.play_sound("bowling", 0.1, -4.0, 0.6)
	if effects.has("asprika_mark"):
		Vfx.ring(world.fx_root, e.position + Vector3(0, 0.1, 0), e.radius + 1.2, Color(1.0, 0.4, 0.35), maxf(0.4, stun))
		world.side_word(e, tr("Marca de Asprika"), Color(1.0, 0.45, 0.4))
		world._own_timer(maxf(0.3, stun), _asprika_pop.bind(world, weakref(e)))
	if effects.has("thor_echo"):
		world._own_timer(GameData.THOR_ECHO_DELAY, _thor_echo.bind(world, weakref(e)))
	world.hero_fx_end(kfx)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]



func _asprika_pop(world: World, ref: WeakRef) -> void :
	var e = ref.get_ref()
	if e == null or downed or not is_instance_valid(world) or not world.running or (e as Enemy).dead:
		return
	var boss: = e as Enemy
	var dps: = legend_dps(world)
	if dps <= 0.0:
		return
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "asprika_mark"
	world.damage_by = self
	var dmg: = dps * GameData.ASPRIKA_SECS * float(effects.get("asprika_mark", 1.0))
	_legend_hit(world, boss, dmg, Vector3.ZERO, "neutral", "asprika_mark")
	for o in world.enemies_in_radius(boss.position, GameData.ASPRIKA_RADIUS):
		if o != boss and not o.dead and o.prop == "":
			_legend_hit(world, o, dmg * 0.5, Vector3.ZERO, "neutral", "asprika_mark")
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	var kfx: = world.hero_fx_begin(self)
	Vfx.burst(world.fx_root, boss.position + Vector3(0, 0.8, 0), boss.radius + 1.5, Color(1.0, 0.4, 0.35))
	world.hero_fx_end(kfx)
	world.play_sound("reflect_shield", 0.1, -5.0, 0.7)




func _thor_echo(world: World, ref: WeakRef) -> void :
	var e = ref.get_ref()
	if e == null or downed or not is_instance_valid(world) or not world.running or (e as Enemy).dead:
		return
	var boss: = e as Enemy
	var dps: = legend_dps(world)
	if dps <= 0.0:
		return
	var around: Array = []
	for o in world.nearest_enemies(boss.position, GameData.THOR_ECHO_RANGE, GameData.THOR_ECHO_HOPS + 1):
		if o != boss and not o.dead and o.prop == "" and around.size() < GameData.THOR_ECHO_HOPS:
			around.append(o)
	var to: Array = around.map( func(o): return o.position)
	world.stagger.thor_fx(world, boss, false, to, 1.0)

	if world.net != null and world.net.recording():
		world.net.record(["sgt", world.net.ref_of(boss), to, 1.0])
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "thor_echo"
	world.damage_by = self
	var dmg: = dps * GameData.THOR_ECHO_SECS * float(effects.get("thor_echo", 1.0))
	_legend_hit(world, boss, dmg, Vector3.ZERO, "wind", "thor_echo")
	for o in around:
		if is_instance_valid(o) and not o.dead:
			_legend_hit(world, o, dmg * 0.5, Vector3.ZERO, "wind", "thor_echo")
	world.damage_tag = keep[0]
	world.damage_by = keep[1]





const BLOOD_COLOR: = Color(0.85, 0.12, 0.15)
const ALCH_COLOR: = Color(0.55, 0.95, 0.45)
const ALCH_FLORA_SK: = {"name": "Flora", "plants": ["flora"], "color": Color(0.55, 0.95, 0.45), "tick": 1.0}
var _oath_hits: = 0

var res_stacks: = 0
var _res_shown: = 0
var _res_t: = 0.0
var _res_gap: = 0.0

var _puddles: Array = []
var _puddle_t: = 0.0




func _oath_hit(world: World) -> void :
	if not effects.has("blood_wave"):
		return
	_oath_hits += 1
	if _oath_hits < GameData.BLOOD_WAVE_HITS or float(_legend_cd.get("blood_wave", 0.0)) > 0.0:
		return
	_oath_hits = 0
	_legend_cd["blood_wave"] = GameData.BLOOD_WAVE_CD
	var dps: = legend_dps(world)
	if dps <= 0.0:
		return
	var r: = GameData.BLOOD_WAVE_RADIUS * sqrt(area_mult)
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "blood_wave"
	world.damage_by = self
	_volley_open()
	var dmg: = dps * GameData.BLOOD_WAVE_SECS * float(effects.blood_wave)
	for e in world.enemies_in_radius(position, r):
		if e.dead or e.prop != "":
			continue
		var away: = ((e.position - position) * Vector3(1, 0, 1)).normalized()
		_legend_hit(world, e, dmg, away * 4.0, "neutral", "blood_wave")
	_volley_close(world)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	var kfx: = world.hero_fx_begin(self)
	Vfx.ring(world.fx_root, position + Vector3(0, 0.08, 0), r, BLOOD_COLOR, 0.45)
	Vfx.burst(world.fx_root, position + Vector3(0, 0.6, 0), 1.6, BLOOD_COLOR)
	world.hero_fx_end(kfx)
	world.label_over(self, tr("¡Onda de sangre!"), BLOOD_COLOR)
	world.play_sound("reflect_shield", 0.1, -6.0, 0.6)




func _oath_card(world: World) -> void :
	if effects.has("resonance"):
		res_stacks = mini(GameData.RESONANCE_MAX, res_stacks + 1)
		_res_t = GameData.RESONANCE_TIME
		add_power("resonance", GameData.RESONANCE_TIME)
	if not effects.has("blood_sword") or float(_legend_cd.get("blood_sword", 0.0)) > 0.0:
		return
	var dps: = legend_dps(world)
	var near: = world.nearest_enemy(position, GameData.BLOOD_SWORD_LEN)
	if dps <= 0.0 or near == null:
		return
	_legend_cd["blood_sword"] = GameData.BLOOD_SWORD_CD
	var d: = (near.position - position) * Vector3(1, 0, 1)
	if d.length_squared() < 0.0001:
		return
	d = d.normalized()
	var reach: = GameData.BLOOD_SWORD_LEN * sqrt(area_mult)
	var kfx: = world.hero_fx_begin(self)
	Vfx.strike_line(world.fx_root, position, d, reach, 1.3, BLOOD_COLOR)
	world.hero_fx_end(kfx)
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "blood_sword"
	world.damage_by = self
	_volley_open()
	var dmg: = dps * GameData.BLOOD_SWORD_SECS * float(effects.blood_sword)
	for e in _legend_band(world, position, d, reach, 1.5, {}):
		_legend_hit(world, e, dmg, d * 2.0, "neutral", "blood_sword")
	_volley_close(world)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]




func _res_tick(delta: float) -> void :
	_res_t -= delta
	if _res_t <= 0.0:
		res_stacks = 0
	_res_gap -= delta
	if res_stacks != _res_shown and (_res_gap <= 0.0 or res_stacks == 0):
		_res_shown = res_stacks
		_res_gap = 0.5
		recompute()




func alch_pop(world: World, at: Vector3) -> void :
	if not effects.has("alch_pop") or downed or float(_legend_cd.get("alch_pop", 0.0)) > 0.0:
		return
	var dps: = legend_dps(world)
	if dps <= 0.0:
		return
	_legend_cd["alch_pop"] = GameData.ALCH_POP_CD
	var r: = GameData.ALCH_POP_RADIUS * sqrt(area_mult)
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "alch_pop"
	world.damage_by = self
	_volley_open()
	var dmg: = dps * GameData.ALCH_POP_SECS * float(effects.alch_pop)
	for e in world.enemies_in_radius(at, r):
		if not e.dead and e.prop == "":
			_legend_hit(world, e, dmg, Vector3.ZERO, "neutral", "alch_pop")
	_volley_close(world)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	var kfx: = world.hero_fx_begin(self)
	Vfx.burst(world.fx_root, at + Vector3(0, 0.4, 0), r * 0.6, ALCH_COLOR)
	world.spawn_fx("venomdust", at, 0.7, 0.8)
	world.hero_fx_end(kfx)






func _alch_flora(world: World) -> void :
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "alch_flora"
	world.damage_by = self
	var bite: = basic_atk() * GameData.ALCH_FLORA_HIT * float(effects.get("alch_flora", 1.0))
	world.summons.plant(world, self, ALCH_FLORA_SK, 1, 1, bite, 6.0, GameData.ALCH_FLORA_TIME)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	world.spawn_fx("h_levelup", position, 0.8, 0.8)




const BRADIUM_ELEMENTS: = ["fire", "water", "wind", "earth", "holy", "shadow", "ghost", "poison"]
const BRADIUM_FX: = {"fire": "firepillar", "water": "icecrash", "wind": "lightning", "earth": "earthhit", 
	"holy": "holyhit", "shadow": "devil", "ghost": "devil", "poison": "venomdust"}
const BRADIUM_COLOR: = {"fire": Color(1.0, 0.45, 0.15), "water": Color(0.5, 0.75, 1.0), "wind": Color(0.8, 1.0, 0.6), 
	"earth": Color(0.8, 0.65, 0.4), "holy": Color(1.0, 0.95, 0.7), "shadow": Color(0.6, 0.4, 0.8), "ghost": Color(0.75, 0.75, 1.0), 
	"poison": Color(0.6, 0.9, 0.4)}
func _bradium_burst(world: World) -> void :
	var dps: = legend_dps(world)
	if dps <= 0.0:
		return
	var r: = GameData.BRADIUM_RADIUS * sqrt(area_mult)
	var near: Array = []
	for e in world.enemies_in_radius(position, r):
		if not e.dead and e.prop == "":
			near.append(e)
	if near.is_empty():
		return
	var best: = "fire"
	var top: = -1.0
	for el in BRADIUM_ELEMENTS:
		var sum: = 0.0
		for e in near:
			sum += GameData.element_mult(el, e.element())
		if sum > top:
			top = sum
			best = el
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "bradium_burst"
	world.damage_by = self
	_volley_open()
	var dmg: = dps * GameData.BRADIUM_SECS * float(effects.get("bradium_burst", 1.0))
	var fx: = 0
	for e in near:
		if fx < 8:
			world.spawn_fx(str(BRADIUM_FX[best]), e.position, 0.8, 0.8)
			fx += 1
		_legend_hit(world, e, dmg, Vector3.ZERO, best, "bradium_burst")
	_volley_close(world)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	var kfx: = world.hero_fx_begin(self)
	Vfx.ring(world.fx_root, position + Vector3(0, 0.08, 0), r, BRADIUM_COLOR[best], 0.4)
	world.hero_fx_end(kfx)




func vamp_bats(world: World, e: Enemy) -> void :
	if not effects.has("vamp_bats") or downed or float(_legend_cd.get("vamp_bats", 0.0)) > 0.0:
		return
	var dps: = legend_dps(world)
	if dps <= 0.0:
		return
	_legend_cd["vamp_bats"] = GameData.VAMP_BATS_CD
	var at: = e.position
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "vamp_bats"
	world.damage_by = self
	_volley_open()
	var dmg: = dps * GameData.VAMP_BATS_SECS * float(effects.vamp_bats)
	var n: = 0
	for o in world.nearest_enemies(at, GameData.VAMP_BATS_RANGE, GameData.VAMP_BATS + 2):
		if n >= GameData.VAMP_BATS:
			break
		if o == e or o.dead or o.prop != "":
			continue
		n += 1
		world._bounce_trace(at, o.position, BLOOD_COLOR)
		var kfx: = world.hero_fx_begin(self)
		Vfx.burst(world.fx_root, o.position + Vector3(0, 0.7, 0), 0.7, BLOOD_COLOR)
		world.hero_fx_end(kfx)
		_legend_hit(world, o, dmg, Vector3.ZERO, "shadow", "vamp_bats")
		if not o.dead:
			world.dots.bleed_on(world, o, basic_atk(), "vamp_bats", self, false, GameData.VAMP_BATS_STACKS)
	_volley_close(world)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]




func _vamp_bite(world: World) -> void :
	var dps: = legend_dps(world)
	var e: = world.nearest_enemy(position, GameData.VAMP_BITE_RANGE)
	if dps <= 0.0 or e == null:
		return
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "vamp_bite"
	world.damage_by = self
	var dmg: = dps * GameData.VAMP_BITE_SECS * float(effects.get("vamp_bite", 1.0))
	world._bounce_trace(position, e.position, BLOOD_COLOR)
	_legend_hit(world, e, dmg, Vector3.ZERO, "shadow", "vamp_bite")
	if not e.dead:
		world.dots.bleed_on(world, e, basic_atk(), "vamp_bite", self, false, GameData.VAMP_BITE_STACKS)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]
	var kfx: = world.hero_fx_begin(self)
	Vfx.burst(world.fx_root, e.position + Vector3(0, 0.7, 0), 0.9, BLOOD_COLOR)
	world.hero_fx_end(kfx)
	heal(max_hp * GameData.VAMP_BITE_HEAL, world)




func _blood_trail(world: World, delta: float) -> void :
	_puddle_t -= delta
	if _moving and _puddle_t <= 0.0:
		_puddle_t = GameData.BLOOD_TRAIL_GAP
		_puddles.append({"at": position, "t": GameData.BLOOD_TRAIL_TIME, "tick": 0.0})
		if _puddles.size() > GameData.BLOOD_TRAIL_MAX:
			_puddles.pop_front()
		var kfx: = world.hero_fx_begin(self)
		Vfx.blood_puddle(world.fx_root, position, GameData.BLOOD_TRAIL_RADIUS)
		world.hero_fx_end(kfx)
	if _puddles.is_empty():
		return
	var cut: = basic_atk() * GameData.BLOOD_TRAIL_HIT * float(effects.get("blood_trail", 1.0))
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "blood_trail"
	world.damage_by = self
	for i in range(_puddles.size() - 1, -1, -1):
		var pd: Dictionary = _puddles[i]
		pd.t = float(pd.t) - delta
		if float(pd.t) <= 0.0:
			_puddles.remove_at(i)
			continue
		pd.tick = float(pd.tick) - delta
		if float(pd.tick) > 0.0:
			continue
		pd.tick = 0.5

		var in_it: Array = []
		for e in world.enemies_in_radius(pd.at, GameData.BLOOD_TRAIL_RADIUS):
			if not e.dead and e.prop == "":
				in_it.append(e)
		for e in in_it:
			world.dots.bleed_on(world, e, cut / in_it.size(), "blood_trail", self)
	world.damage_tag = keep[0]
	world.damage_by = keep[1]



func _on_dodge(world: World, from: Enemy = null) -> void :
	_taekwon_hit(world, from, true)
	_grasshopper_counter(world, from)
	if effects.has("lg_masamune"):
		_masamune_iai(world)
	_valk_gale(world, from)
	_aegis_flash(world)
	if not effects.has("wind_step"):
		return
	add_power("wind_step", 2.0)
	if float(_legend_cd.get("wind_step", 0.0)) <= 0.0:
		_legend_cd["wind_step"] = 0.5
		cut_cooldowns(GameData.WIND_STEP_CD)






func _masamune_iai(world: World) -> void :
	if float(_legend_cd.get("masamune", 0.0)) > 0.0:
		return
	_legend_cd["masamune"] = GameData.MASA_IAI_CD
	var calm: = int(uniq.get("masa_calm", 0))
	if hurt_at > float(uniq.get("masa_at", -99.0)):
		calm = 0
	uniq["masa_at"] = world.clock
	uniq["masa_calm"] = mini(calm + 1, GameData.MASA_CALM_STACKS)
	var mult: = GameData.MASA_IAI * (1.0 + GameData.MASA_CALM * calm)
	var r: = GameData.MASA_IAI_RADIUS * sqrt(area_mult)
	var keep: = [world.damage_tag, world.damage_by]
	world.damage_tag = "lg_masamune"
	world.damage_by = self
	for e in world.enemies_in_radius(position, r):
		if e.dead:
			continue
		var away: = ((e.position - position) * Vector3(1, 0, 1)).normalized()
		world.damage_enemy(e, basic_atk() * mult, away * 1.5, "basic", basic_element())
	world.damage_tag = keep[0]
	world.damage_by = keep[1]

	var col: = Color(0.78, 0.9, 1.0).lerp(Color(1.0, 1.0, 1.0), 0.2 * calm)


	world.spawn_fx("jyumonjikiri", position + Vector3(0, 0.5, 0), 0.9 + 0.12 * calm, 0.9)
	Vfx.ring(world.fx_root, position + Vector3(0, 0.05, 0), r, Color(col, 0.7), 0.25)
	Vfx.air_impact(world.fx_root, position + Vector3(0, 0.8, 0), facing, r * 0.55)
	world.play_sound("mist_slash", 0.1, -6.0, 1.0 + 0.08 * calm)



func on_crit() -> void :
	if effects.has("freya") and float(_legend_cd.get("freya", 0.0)) <= 0.0:
		_legend_cd["freya"] = GameData.FREYA_EVERY
		cut_cooldowns(float(effects.freya), true)




func gain_coin(world: World, chance: float) -> void :
	var cap: = int(effects.get("coins", 0.0))
	if cap <= 0 or coins >= cap or randf() >= chance:
		return
	coins += 1
	refresh_counters()
	world.play_sound("coin_flip", 0.15, -8.0)


func lose_coin() -> void :
	if coins > 0:
		coins -= 1
		refresh_counters()


func _tick_coins() -> void :
	var spin: = RoAssets.sprite(["fx_coin"])
	while _coin_nodes.size() < coins:
		var s: = Sprite3D.new()
		s.texture = spin.get_frame(0, 0) if spin != null else RoAssets.radial(Color(1, 0.85, 0.3), 16)
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.shaded = false
		s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		s.pixel_size = GameData.PIXEL_SIZE * 1.7
		add_child(s)
		_coin_nodes.append(s)
	while _coin_nodes.size() > coins:
		_coin_nodes.pop_back().queue_free()
	var t: = Time.get_ticks_msec() * 0.0018

	var turn: = int(Time.get_ticks_msec() / 90)
	for i in _coin_nodes.size():
		if spin != null:
			_coin_nodes[i].texture = spin.get_frame(0, turn + i)
		var a: = - t + TAU * i / maxf(1.0, _coin_nodes.size())




		var c: = _coin_nodes[i]
		var off: = Vector3(cos(a) * 0.95, visual.height() * 0.55 + sin(a * 2.0 + t) * 0.12, sin(a) * 0.95)
		var front: = sin(a) > 0.0
		if not front:



			var view: = RoVisual.lift.normalized()
			off -= view * maxf(0.0, off.dot(view) + 0.3)
		c.position = RoVisual.lift + off
		if c.no_depth_test != front or c.render_priority < 16:
			c.no_depth_test = front
			c.render_priority = 20 if front else 16





static func stew_hp_of(kills: int) -> float:
	var r: Dictionary = GameData.RECIPES.immortal_stew
	var full: = int(r.get("full_kills", 500))
	var slow: = maxf(1.0, float(r.get("slow_every", 10.0)))
	return float(r.per_kill) * (mini(kills, full) + floori(maxi(0, kills - full) / slow + 1e-06))




func stew_gain() -> void :
	stew_kills += 1
	var add: = Player.stew_hp_of(stew_kills) - stew_hp
	if add > 0.0:
		stew_hp += add
		max_hp += add
		hp += add



func root_level() -> int:
	return mini(int(profile.get("sage_root", 0)), int(GameData.SAGE_UPGRADES.sage_root.max))





func root_hp_of(kills: int) -> float:
	var u: Dictionary = GameData.SAGE_UPGRADES.sage_root
	var full: = root_level() * int(u.per_level)
	return float(mini(kills, full) + floori(maxi(0, kills - full) / maxf(1.0, float(u.slow_every)) + 1e-06))




func on_kill(stew: = true) -> void :

	if stew and has_dish("immortal_stew"):
		stew_gain()


	if root_level() > 0:
		root_kills += 1
		var grow: = root_hp_of(root_kills) - root_hp
		if grow > 0.0:
			root_hp += grow
			max_hp += grow
			hp += grow
	if effects.has("thor"):
		thor_stacks = mini(GameData.THOR_MAX, thor_stacks + 1)
		_thor_t = GameData.THOR_TIME





func cut_cooldowns(seconds: float, capped: = false) -> void :
	for id in skills:
		if GameData.SKILLS[id].type == "passive":
			continue
		var s: Dictionary = skills[id]
		if not capped:
			s.cd -= seconds
			continue
		var room: = sv(id, "cooldown", s.level) * cd_for(id) * GameData.CHAIN_CUT_MAX - float(s.get("cut", 0.0))
		var cut: = minf(seconds, maxf(0.0, room))
		s.cd -= cut
		s["cut"] = float(s.get("cut", 0.0)) + cut



func is_immortal() -> bool:

	return powers.has("siegfried_token") or powers.has("kafra_star") or has_meta("only_skill")





func _tick_provoke(world: World, delta: float) -> void :
	provoke.t = float(provoke.t) - delta
	if float(provoke.t) > 0.0:
		return
	provoke.t = float(provoke.pulse)
	for e in world.enemies_in_radius(position, float(provoke.range)):
		Skills.taunt(world, self, e)
	Vfx.ring(world.fx_root, position, float(provoke.range), Color(1.0, 0.45, 0.3, 0.5), 0.35)


func _tick_gospel(world: World, delta: float) -> void :
	var glow = gospel.get("glow")
	if not powers.has("gospel"):
		if glow != null and is_instance_valid(glow):
			glow.queue_free()
		gospel = {}
		return
	if glow == null or not is_instance_valid(glow):

		var was: = Vfx.dim
		Vfx.dim = 1.0
		glow = Vfx._flat(world.fx_root, Vfx.ring_texture(), position, float(gospel.range), Color(1.0, 0.9, 0.5, 0.55))
		Vfx.dim = was
		gospel["glow"] = glow
	Vfx.hold_dim(glow, Vfx.dim)
	glow.position = Vector3(position.x, position.y + 0.05, position.z)
	gospel.t = float(gospel.t) - delta
	if float(gospel.t) > 0.0:
		return
	gospel.t = float(gospel.every)
	var r: = float(gospel.range)
	var near: = world.enemies_in_radius(position, r)
	var verses: = ["heal", "might", "guard", "haste", "smite", "smite", "slow", "frail"]
	var verse: String = verses.pick_random()
	if verse in ["slow", "frail"] and near.is_empty():
		verse = "smite"



	if verse != "smite" and not near.is_empty():
		world.damage_tag = "gospel"
		world.damage_by = self
		if not _aura_blast(world, near, r, float(gospel.dmg), "holy"):
			for e in near:
				world.damage_enemy(e, float(gospel.dmg) * aura_focus(e), Vector3.ZERO, "skill", "holy", "gospel")
		world.damage_by = null
	var say: = ""

	var gives: = ""

	var party: Array = world.heroes.filter( func(h): return not h.downed and h.position.distance_to(position) <= r)
	match verse:
		"heal":
			for h in party:
				h.heal(h.max_hp * 0.08, world, false, "gospel", self)
			say = TranslationServer.translate("Gospel: curación")
			gives = TranslationServer.translate("+8% de vida")
		"might":
			for h in party:
				h.add_power("gospel_might", 5.0, self)
			say = TranslationServer.translate("Gospel: fuerza")
			gives = TranslationServer.translate("+25% de daño, 5 s")
		"guard":
			for h in party:
				h.add_power("gospel_guard", 5.0, self)
			say = TranslationServer.translate("Gospel: defensa")
			gives = TranslationServer.translate("+6 de defensa, 5 s")
		"haste":
			for h in party:
				h.add_power("gospel_haste", 5.0, self)
			say = TranslationServer.translate("Gospel: prisa")
			gives = TranslationServer.translate("+25% vel. de ataque, +10% al moverte, 5 s")
		"smite":
			world.damage_tag = "gospel"
			world.damage_by = self
			if near.is_empty() or not _aura_blast(world, near, r, float(gospel.dmg), "holy", {}, 0.0, false, 2.0):
				for e in near:
					world.damage_enemy(e, float(gospel.dmg) * aura_focus(e), ((e.position - position) * Vector3(1, 0, 1)).normalized() * 2.0, "skill", "holy", "gospel")
			world.spawn_fx("holyhit", position + Vector3(0, 0.6, 0), 1.8, 0.8)
			say = TranslationServer.translate("Gospel: castigo")
		"slow":
			for e in near:
				e.slow_time = maxf(e.slow_time, 3.0)
			say = TranslationServer.translate("Gospel: lentitud")
		"frail":
			world.signum_crucis(self, near, r, 0.2, 4.0, {"color": Color(1.0, 0.9, 0.55)})
			say = TranslationServer.translate("Gospel: debilidad")
	Vfx.ring(world.fx_root, position, r, Color(1.0, 0.92, 0.6), 0.5)


	var col: = Color(1.0, 0.92, 0.6)
	if gives != "":
		var pc: Color = GameData.LEGEND_POWERS.get("gospel_" + verse, {}).get("color", col)
		for h in party:
			world.number(h.position + Vector3(0, 2.5, 0), say, pc, true)
			world.number(h.position + Vector3(0, 2.15, 0), gives, pc, false)
	else:
		world.number(position + Vector3(0, 2.4, 0), say, col, true)
	world.play_sound("blessing", 0.4, -10.0)



const EFFECT_BONUS: = ["katar_poison", "poison_amp", "katar_lethal", "katar_guard", "altar_dmg", "altar_heal", "miracle_star", "miracle_dmg", "dragon", "shadow_flee", "intimidate", "combo_dmg", "kunai_dmg", "charm_dmg", "forge_basic", "melt", "homun_power", "homun_extra", "aura_blade", "double", "poison_hit", "arrow_dmg", "arrow_skill_dmg", "kill_heal", "vs_undead", "undead_guard", "block", "hit_proc", 
	"proc_chance", "hit_heal", "status_time", "status_vuln", "kick_fury", "aura_stats", "burn_power", "skill_burn", "bleed_hit", "bleed_dmg", "poison_stack", "poison_cap", "poison_dmg", "summon_dmg", "summon_count", "sea_wave", "chain_cast", "weak_bonus", 
	"zeny_discount", "heal_power", "auto_counter", "reflect", "block_heal", "plag_proc", "proc_power", "hindsight", "sage_double", "falcon_dmg", "auto_blitz", "trap_vuln", "trap_dmg", 
	"holy_weapon", "judgment", "weapon_perfection", "triple", "chain_combo", "combo_finish", "coins", "amp", 
	"throw_dmg", "cicada", "offhand", "vs_boss", "stance", "kick_lv", "sprint", "kaizel", "kaahi", "adjust", "adjust_guard", "cleave_extra", "cleave_reach", "cleave_dmg", "parry", "riposte", "spell_focus", "focus_dmg", 
	"th_share", "th_parry", "berserk_aspd", "berserk_dmg", "spear_stack", "spear_bleed", "spear_conc", "spiral_dmg", 

	"druid_wolf", "druid_raptor", "druid_magic", "druid_water", "druid_wind", "druid_earth", "druid_fury", "druid_gale", "bounce"]



func receive_party_buff(id: String, level: int, power: float, t: float) -> void :
	var old: Dictionary = party_buffs.get(id, {})
	party_buffs[id] = {"t": t, "level": level, "power": power}
	if old.is_empty() or int(old.level) != level or absf(float(old.power) - power) > 0.001:
		recompute()






const KAFRA_FIXED: = ["kafra_star", "kafra_emperium"]
func add_power(id: String, duration: = -1.0, from: Player = null) -> void :
	_opm_frame = -1
	hc_frame = -1
	var had: = powers.has(id)


	if dex_power(id):
		var dex: = (from if from != null else self).eff_stat("dex")
		if had and float(power_dex.get(id, 0.0)) != dex:
			had = false
		power_dex[id] = dex




		power_lv[id] = from.level if from != null and from != self else -1




	var t: = (duration if duration >= 0.0 else float(GameData.power_def(id).get("duration", 0.0))) * (1.0 if GameData.HEXES.has(id) or id in KAFRA_FIXED else duration_mult)
	powers[id] = maxf(float(powers.get(id, 0.0)), t)
	if not had:
		recompute()
		_power_look()




static func dex_power(id: String) -> bool:
	return GameData.DEX_POWERS.has(id) or id.begins_with("spirit_")




func power_dex_mult(id: String, key: String) -> float:
	if not dex_power(id) or GameData.has_meta("dexpow_off"):
		return 1.0

	if GameData.buff_v2() and key in GameData.BUFF_POWER_DMG_KEYS:
		var plv: = int(power_lv.get(id, -1))
		return 1.0 + GameData.buff_lv_dmg() * float(level if plv < 0 else plv)
	var share: = GameData.BUFF_DEX_DMG_SHARE if key in GameData.BUFF_POWER_DMG_KEYS else 1.0
	return 1.0 + GameData.DEX_SUPPORT * float(power_dex.get(id, 0.0)) * share









func power_mod_mult(id: String, key: String, val: float) -> float:
	if val <= 0.0 or not (GameData.SKILL_POWERS.has(id) or GameData.LEGEND_POWERS.has(id)):
		return 1.0
	var share: = GameData.BUFF_POWER_DMG_SHARE if key in GameData.BUFF_POWER_DMG_KEYS else 1.0

	var lvk: = 1.0
	if id == "union" and key != "move" and skills.has("union"):
		lvk = GameData.union_lv_mult(int(skills.union.level))
	return (1.0 + (power_boost + grace_buff(id)) * share) * power_dex_mult(id, key) * lvk



func update_glow() -> void :
	if visual == null:
		return
	var on: = shield > 0.5 and base_skill(shield_src) == "assumptio"
	if on != (visual.glow != null):
		visual.set_glow(Color(1.0, 0.97, 0.8, 0.75) if on else null)


func _tick_powers(delta: float) -> void :
	update_glow()
	if gods_stacks > 0 or _gods_shown > 0:
		_gods_tick(delta)
	if res_stacks > 0 or _res_shown > 0:
		_res_tick(delta)
	if not party_buffs.is_empty():
		var gone: = false
		for id in party_buffs.keys():
			party_buffs[id].t = float(party_buffs[id].t) - delta
			if float(party_buffs[id].t) <= 0.0:
				party_buffs.erase(id)
				gone = true
		if gone:
			recompute()
	if powers.is_empty():
		return
	var ended: = false
	var keep_hp: = -1.0
	for id in powers.keys():
		powers[id] -= delta
		if powers[id] <= 0.0:
			powers.erase(id)
			ended = true


			if id == "oath_curse":
				oath_curse = 0.0
				keep_hp = hp

			if id == "lk_frenzy":
				keep_hp = hp
	if ended:
		recompute()
		if keep_hp >= 0.0:
			hp = minf(keep_hp, max_hp)
		_power_look()







const Encore = preload("res://scripts/core/encore.gd")
const LORD_KNIGHT = preload("res://scripts/core/lord_knight.gd")
const DRUID = preload("res://scripts/core/druid.gd")
const PALADIN = preload("res://scripts/core/paladin.gd")



var songs: Array = []
var song: = ""
var beat_t: = 0.0
var beat_n: = 0
var bis_t: = 0.0


var song_book: = -1

var song_cast: = 1.0


var lull_n: = 0
var lull_until: = 0.0

var song_pulse: = false

var pulse_mult: = 1.0



var rhythm: = 0
var rhythm_next: = 0
var rhythm_cur: = 0
var rhythm_last_bis: = -9.0

var rhythm_any_bis: = -9.0
var rhythm_judge: = -1.0
var rhythm_used: = false

var rhythm_misses: = 0


var focus_at: = Vector3.INF

var focus_hit: = 0
var focus_n: = 0

var focus_run: = 0
var focus_rest: = 0

var whip_left: = 0:
	set(v):
		if v != whip_left:
			whip_left = v
			core_rev += CORE_HOT

var bis_count: = 0
var tarot_count: = 0
var _song_linger: = 0.0
var _song_party_t: = 0.0
var _song_aura: Node3D
var _aura_mask: = -1
var _aura_beat: = -1




func book_for_job() -> int:
	if song_book >= 0:
		return song_book
	if not (input is HeroInput.Remote):
		for a in OS.get_cmdline_user_args():
			if str(a).begins_with("--bard-book="):
				return 1 if str(a).ends_with("dances") else 0
	return 1 if female() else 0


func dance_book() -> bool:
	return book_for_job() == 1



func performer() -> String:
	var j: = str(job2.get("id", ""))
	if j != "bard" and j != "clown":
		return ""
	return "dance" if dance_book() else "song"



func owned_songs() -> Array:
	var out: Array = []
	for b in GameData.SONG_ORDER:
		for id in [b + "_x", b]:
			if skills.has(id):
				out.append(id)
				break
	return out



func songs_mask() -> int:
	var m: = 0
	for id in songs:
		var i: = GameData.SONG_ORDER.find(base_skill(str(id)))
		if i >= 0:
			m |= 1 << i
	return m



func dances_playing() -> int:
	return songs.size() if performer() == "dance" else 0



func bis_mult() -> float:
	var m: = GameData.BIS_MULT
	if effects.has("lg_whip"):
		m += GameData.LG_WHIP_BIS * dances_playing()
	return m





func bis_every() -> int:
	return maxi(2, GameData.BIS_EVERY - int(effects.get("bis_faster", 0.0)) - accel)






var accel: = 0
func accel_on() -> bool:
	return rule_open and str(job2.get("id", "")) == "clown" and performer() == "song" and not GameData.has_meta("clown_rule_off")


func set_accel(n: int) -> void :
	var off: = beat_n % bis_every()
	accel = clampi(n, 0, maxi(0, GameData.BIS_EVERY - int(effects.get("bis_faster", 0.0)) - 2))
	var every: = bis_every()
	beat_n = every * maxi(1, beat_n / every) + mini(off, every - 1)



func hypno_on() -> bool:
	return rule_open and str(job2.get("id", "")) == "clown" and performer() == "dance" and not GameData.has_meta("clown_rule_off")





func take_pulse(id: String) -> float:
	if not skills.has(id):
		return 0.0
	var s: Dictionary = skills[id]
	var full: = maxf(0.05, sv(id, "cooldown", int(s.level)) * cd_for(id))
	var frac: = clampf(1.0 - float(s.cd) / full, 0.0, 1.0)
	var n: = float(s.get("bank", 0.0)) + frac - float(s.get("frac", 0.0))
	s["bank"] = 0.0
	s["frac"] = frac
	return maxf(0.0, n)




func rhythm_status() -> float:
	if rhythm <= 0 or not str(job2.get("id", "")) in GameData.RHYTHM_JOBS:
		return 0.0
	return GameData.RHYTHM_STATUS * rhythm


func song_power(id: String) -> float:

	var k: = song_cast * (1.0 + float(effects.get("song_dmg", 0.0)))
	if base_skill(id) in ["dissonance", "scream"]:
		k *= 1.0 + GameData.CHORUS_DMG * maxi(0, songs.size() - 1)
	if base_skill(id) == "dissonance":
		k *= sunset_power()
	return k







func sunset_power() -> float:
	if GameData.has_meta("sunset_v1") or not (songs.has("assassin_cross_sunset") or songs.has("assassin_cross_sunset_x")):
		return 1.0
	return pow(swing_hits(), GameData.SUNSET_SPEED_POW)




func _tick_songs(world: World, delta: float) -> void :
	var owned: = owned_songs()
	_song_linger = GameData.SONG_LINGER if _in_combat else _song_linger - delta
	var want: Array = owned if _song_linger > 0.0 else []
	if want != songs:
		var fresh: = want.filter( func(id): return not songs.has(id))
		songs = want
		song = str(songs[0]) if not songs.is_empty() else ""
		if songs.is_empty():
			bis_t = 0.0
			beat_t = 0.0

			accel = 0
		recompute()
		show_songs(songs_mask())


		if not fresh.is_empty():
			var s: Dictionary = GameData.SKILLS[str(fresh[0])]
			if s.has("tex_fx"):
				world.rising_tex(self, str(s.tex_fx), int(s.get("tex_count", 1)))
			world.play_skill_sound(s)
			world.label_over(self, TranslationServer.translate(str(s.name)), s.color)
	if songs.is_empty():
		return
	if bis_t > 0.0:
		bis_t -= delta
		if bis_t <= 0.0:
			bis_t = 0.0
			_song_party_t = 0.0
			recompute()
	_song_party(world, delta)
	beat_t -= delta
	if beat_t <= 0.0:
		beat_t = maxf(0.05, beat_t + GameData.BEAT_TIME)
		beat_n += 1
		var bis: = beat_n % bis_every() == 0
		if bis:
			bis_t = GameData.BIS_TIME
			_song_party_t = 0.0
			recompute()
			_song_party(world, 0.0)
		set_beat(beat_n)
		Encore.beat(world, self, bis)




func vulcan_songs() -> int:
	var n: = 0
	for id in songs:
		if GameData.AV_SONGS.has(base_skill(str(id))):
			n += 1
	for b in GameData.AV_SONGS:
		if (party_buffs.has(b) or party_buffs.has(b + "_x")) and not songs.any( func(id): return base_skill(str(id)) == b):
			n += 1
	return mini(n, 2)





func _passive_auras(world: World, delta: float) -> void :
	_aura_t -= delta
	if _aura_t > 0.0:
		return
	_aura_t = GameData.BUFF_PASSIVE_AURA_EVERY
	for id in skills:
		if GameData.PARTY_BUFFS.has(id) and is_passive(str(id)) and GameData.buff_scaled(str(id)):
			Skills._party_buff(world, self, str(id), int(skills[id].level), GameData.SKILLS[id])




func _song_party(world: World, delta: float) -> void :
	_song_party_t -= delta
	if _song_party_t > 0.0 or world.heroes.size() < 2:
		return
	_song_party_t = 0.5
	var bis: = bis_mult() if bis_t > 0.0 else 1.0
	for id in songs:
		var b: = base_skill(str(id))
		if not GameData.PARTY_BUFFS.has(b):
			continue
		var power: = float(GameData.PARTY_BUFFS[b]) * (1.0 + float(effects.get("buff_power", 0.0)) + grace_buff(b)) * support_mult * bis

		var reach: = float(GameData.SKILLS[id].get("party_range", GameData.SONG_PARTY_RANGE))
		for h in world.heroes:
			if h == self or h.downed or h.position.distance_to(position) > reach:
				continue
			h.receive_party_buff(str(id), int(skills[id].level), power, 1.0)





func show_songs(mask: int) -> void :
	if mask == _aura_mask and (mask == 0 or (_song_aura != null and is_instance_valid(_song_aura))):
		return
	_aura_mask = mask
	if _song_aura != null and is_instance_valid(_song_aura):
		var old: = _song_aura
		var tw: = old.create_tween()
		tw.tween_property(old, "scale", Vector3.ONE * 0.05, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw.tween_callback(old.queue_free)
	_song_aura = null
	if mask == 0:
		return




	var root: = Node3D.new()
	add_child(root)
	var was: = Vfx.dim
	Vfx.dim = 1.0
	var n: = 0
	for i in GameData.SONG_ORDER.size():
		if mask & (1 << i) == 0:
			continue
		var a: Dictionary = GameData.SONG_AURAS[GameData.SONG_ORDER[i]]
		if n == 0:
			Vfx.ground_glow(root, Vector3.ZERO, 1.9, Color(a.glow, 0.13))
		var ring: = Node3D.new()
		ring.position.y = 0.55 + 0.38 * n
		root.add_child(ring)

		var turn: = ring.create_tween().set_loops()
		turn.tween_property(ring, "rotation:y", TAU * (1.0 if n % 2 == 0 else -1.0), 6.5 - 1.2 * n).as_relative()

		var tex: = Encore.note_tex(str(a.notes), a.color.lightened(0.3))
		var count: = 3
		var reach: = 0.85 + 0.2 * n
		for k in count:
			var s3: = Sprite3D.new()
			s3.texture = tex
			s3.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			s3.shaded = false
			s3.no_depth_test = true
			s3.render_priority = GameData.HERO_FX_PRIORITY
			s3.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			s3.pixel_size = GameData.PIXEL_SIZE
			var ang: = TAU * k / count + 0.6 * n
			s3.position = Vector3(cos(ang), 0.0, sin(ang)) * reach
			ring.add_child(s3)
			var bob: = s3.create_tween().set_loops()
			bob.tween_interval(0.12 * k)
			bob.tween_property(s3, "position:y", 0.1, 0.4).set_trans(Tween.TRANS_SINE)
			bob.tween_property(s3, "position:y", -0.06, 0.4).set_trans(Tween.TRANS_SINE)
		n += 1
	Vfx.dim = was
	Vfx.hold_dim(root, was)
	root.scale = Vector3.ONE * 0.3
	var pop: = root.create_tween()
	pop.tween_property(root, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_song_aura = root




func set_beat(n: int) -> void :
	if n == _aura_beat:
		return
	_aura_beat = n
	if _song_aura == null or not is_instance_valid(_song_aura):
		return
	var big: = n % bis_every() == 0
	var tw: = _song_aura.create_tween()
	tw.tween_property(_song_aura, "scale", Vector3.ONE * (1.22 if big else 1.06), 0.07)
	tw.tween_property(_song_aura, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_SINE)
	if big:
		for ring in _song_aura.get_children():
			for s3 in ring.get_children():
				if s3 is Sprite3D:
					var f: = (s3 as Sprite3D).create_tween()
					f.tween_property(s3, "pixel_size", GameData.PIXEL_SIZE * 1.4, 0.08)
					f.tween_property(s3, "pixel_size", GameData.PIXEL_SIZE, 0.3)



func siegfried_grace() -> void :
	_invuln = 1.2


func set_choosing(on: bool) -> void :
	if on == choosing:
		return
	choosing = on
	_choose_t = 0.0
	if not on:
		if _choosing_sign != null:
			_choosing_sign.queue_free()
			_choosing_sign = null
		return
	var gold: = Color(1.0, 0.85, 0.35)
	_choosing_sign = Node3D.new()
	add_child(_choosing_sign)
	var l: = Label3D.new()
	l.text = "✦ %s ✦" % tr("Mejorando")
	l.font = World.RO_UI_FONT
	l.font_size = 32
	l.pixel_size = 0.015
	l.outline_size = 10
	l.outline_modulate = Color(0.25, 0.12, 0.0, 0.9)
	l.modulate = Color(1.0, 0.9, 0.45)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = 21
	l.outline_render_priority = 20
	l.position = RoVisual.lift + Vector3(0, 4.6, 0)
	_choosing_sign.add_child(l)
	var bob: = l.create_tween().set_loops()
	bob.tween_property(l, "scale", Vector3.ONE * 1.12, 0.45).set_trans(Tween.TRANS_SINE)
	bob.parallel().tween_property(l, "position:y", l.position.y + 0.15, 0.45).set_trans(Tween.TRANS_SINE)
	bob.tween_property(l, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_SINE)
	bob.parallel().tween_property(l, "position:y", l.position.y, 0.45).set_trans(Tween.TRANS_SINE)

	var spin: = Node3D.new()
	spin.position = Vector3(0, 1.1, 0)
	_choosing_sign.add_child(spin)
	for i in 4:
		var spark: = Sprite3D.new()
		spark.texture = RoAssets.radial(Color.WHITE, 64)
		spark.modulate = Color(1.0, 0.95, 0.6)
		spark.pixel_size = 0.75 / 64.0
		spark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		spark.shaded = false
		spark.no_depth_test = true
		spark.render_priority = GameData.HERO_FX_PRIORITY
		var a: = TAU * i / 4.0
		spark.position = Vector3(cos(a), sin(a * 2.0) * 0.25, sin(a)) * 0.95
		spin.add_child(spark)
	var turn: = spin.create_tween().set_loops()
	turn.tween_property(spin, "rotation:y", TAU, 1.6).as_relative()
	var glow: = Vfx.ground_glow(_choosing_sign, Vector3(0, 0.05, 0), 1.8, Color(gold, 0.6))
	var tw: = glow.create_tween().set_loops()
	tw.tween_property(glow, "modulate:a", 0.25, 0.6)
	tw.tween_property(glow, "modulate:a", 0.65, 0.6)


var _choose_t: = 0.0
var _choose_n: = 0




func _tick_choosing(delta: float, world: World) -> void :
	_choose_t -= delta
	if _choose_t > 0.0:
		return
	_choose_t = 0.7
	_choose_n += 1
	Vfx.ring(world.fx_root, position + Vector3(0, 0.08, 0), 1.6, Color(1.0, 0.85, 0.35, 0.85), 0.6)
	if _choose_n % 4 == 1:
		world.emote(self, "idea", 1.6)




func tick_puppet(delta: float, world: World) -> void :
	var stick: = input.move_vector(self, world) if not choosing else Vector2.ZERO
	_last_stick = stick
	var move: = Vector3(stick.x, 0, stick.y)
	_moving = move.length_squared() > 0.0001


	_gallop_hold = (GameData.GALLOP_GRACE if _moving else maxf(0.0, _gallop_hold - delta)) if gallop_bonus > 0.0 else 0.0


	if self == world.player and equipment != null and equipment.ore_due:
		equipment.ore_due = false
		if skills.has("oridecon_research"):
			world.auto_refine(self)
	if choosing:
		_tick_choosing(delta, world)
	if _moving:
		var p: = world.map.walk_step(position, move * (net_speed if net_speed > 0.0 else move_speed) * delta)
		position = Vector3(p.x, world.map.height_at(p), p.z)
		facing = move.normalized()
		visual.face(move)
		visual.play(RoVisual.PC_WALK)
	elif net_action >= 0 and net_action != RoVisual.PC_WALK:
		visual.play(net_action)
	else:
		visual.play(RoVisual.PC_READY if world.any_enemy_near(position, 9.0) else RoVisual.PC_IDLE)
	if cart != null:
		cart.follow(visual, _moving, world.map)

	draw_spheres()
	_tick_coins()
	_tick_mirrors(delta)










func _tick_heat(delta: float, world: World) -> void :
	var sid: = ""
	for id in skills:
		if base_skill(id) == "heat_barrel":
			sid = id
	if sid == "":
		if powers.has("heat_barrel"):
			powers.erase("heat_barrel")
			recompute()
		heat_level = 0.0
		if _heat_glow != null:
			_heat_glow.queue_free()
			_heat_glow = null
			_heat_stage = -1
		if _heat_barrel != null:
			_heat_barrel.queue_free()
			_heat_barrel = null
		return
	var was: = heat_level


	if attack_serial != _heat_serial:
		_heat_serial = attack_serial
		_heat_firing = maxf(GameData.HEAT_FIRE_HOLD, attack_delay() + 0.2)
	_heat_firing -= delta
	if downed:
		_heat_still = 0.0
		heat_level = maxf(0.0, heat_level - delta / GameData.HEAT_COOL_DOWNED)
	elif not _moving and _heat_firing <= 0.0 and _heat_firing > - GameData.HEAT_IDLE_GRACE:

		pass
	elif _moving or _heat_firing <= 0.0:
		_heat_still = 0.0 if _moving else _heat_still
		heat_level = maxf(0.0, heat_level - delta / GameData.HEAT_COOL)

		if _moving and was >= 0.5 and not _heat_steamed:
			_heat_steamed = true
			Vfx.burst(world.fx_root, Uniques.muzzle_of(self, visual._face.normalized() if visual._face.length_squared() > 0.0001 else facing), 0.7, Color(0.85, 0.85, 0.9, 0.7))
			world.play_sound("fire", 0.3, -14.0, 1.6)
	else:
		_heat_still += delta
		if _heat_still >= GameData.HEAT_DELAY:
			heat_level = minf(1.0, heat_level + delta / GameData.HEAT_RAMP)
			_heat_steamed = false

	if heat_level > 0.0 and not powers.has("heat_barrel"):
		powers["heat_barrel"] = 1000000000.0
		_heat_stage = -1
	elif heat_level <= 0.0 and powers.has("heat_barrel"):
		powers.erase("heat_barrel")
		heat = {}
		recompute()
	var stage: = roundi(heat_level * 10.0)
	if stage != _heat_stage and heat_level > 0.0:
		_heat_stage = stage

		var lv: = int(skills[sid].level)
		var sk: Dictionary = GameData.SKILLS[sid]
		var most: = int(effects.get("coins", 0.0))
		heat_base = {"aspd": (GameData.skill_value(sid, "aspd", lv) + float(sk.get("coin_aspd", 0.0)) * most) * buff_boost_dmg(), 
			"dmg": (GameData.skill_value(sid, "dmg", lv) + float(sk.get("coin_dmg", 0.0)) * most) * buff_boost_dmg()}
		var k: = GameData.HEAT_STILL_MAX * stage / 10.0
		heat = {}
		for m in heat_base:
			heat[m] = float(heat_base[m]) * k
		recompute()
	if was < 1.0 and heat_level >= 1.0:
		world.number(position + Vector3(0, 2.4, 0), tr("¡Al rojo vivo!"), Color(1.0, 0.35, 0.1), true)
		world.play_sound("fire", 0.0, -2.0)
		world.spawn_fx("firehit1", position, 0.9, 1.0)

	if heat_level > 0.0:
		if _heat_barrel == null:
			_heat_barrel = Sprite3D.new()
			_heat_barrel.texture = RoAssets.radial(Color.WHITE, 64)
			_heat_barrel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			_heat_barrel.shaded = false
			_heat_barrel.no_depth_test = true
			_heat_barrel.render_priority = 20
			_heat_barrel.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
			_heat_barrel.top_level = true
			add_child(_heat_barrel)
		var flick: = 0.85 + 0.15 * sin(Time.get_ticks_msec() * 0.03)

		_heat_barrel.global_position = Uniques.muzzle_of(self, visual._face.normalized() if visual._face.length_squared() > 0.0001 else facing)
		_heat_barrel.pixel_size = (0.3 + 0.6 * heat_level) * flick / 64.0
		var white: = clampf((heat_level - 0.75) * 4.0, 0.0, 1.0)
		_heat_barrel.modulate = Color(1.0, lerpf(0.55, 0.92, white), lerpf(0.12, 0.6, white), (0.55 + 0.45 * heat_level) * Vfx.dim)
	elif _heat_barrel != null:
		_heat_barrel.queue_free()
		_heat_barrel = null
	if heat_level <= 0.0:
		if _heat_glow != null:
			_heat_glow.queue_free()
			_heat_glow = null
		return
	var col: = Color(1.0, 0.45 - 0.25 * heat_level, 0.1)
	if _heat_glow == null:
		_heat_glow = Vfx.ground_glow(self, Vector3(0, 0.05, 0), 1.0, Color(col, 0.4))
	_heat_glow.modulate = Color(col, (0.35 + 0.55 * heat_level) * Vfx.dim)
	_heat_glow.scale = Vector3.ONE * (0.8 + 1.4 * heat_level)

	_heat_fx_t -= delta
	if _heat_fx_t <= 0.0 and heat_level > 0.15:
		_heat_fx_t = lerpf(0.45, 0.12, heat_level)
		Vfx.ring(world.fx_root, position + Vector3(0, 0.06, 0), 0.6 + 1.2 * heat_level, Color(col, 0.8), 0.3)
		if heat_level > 0.6:
			world.spawn_fx("fire", position + Vector3(randf_range(-0.6, 0.6), 0.2, randf_range(-0.6, 0.6)), 0.35, 0.7)




var _gallop_t: = 0.0
func _gallop(delta: float, world: World) -> void :
	_gallop_t -= delta
	if _gallop_t > 0.0:
		return
	_gallop_t = 0.09
	var col: Color = GameData.LEGEND_POWERS.sleipnir_gallop.color
	Vfx.ring(world.fx_root, position + Vector3(0, 0.08, 0), 0.7, Color(col, 0.75), 0.35)
	var back: = - _vel.normalized() * 0.4 if _vel.length_squared() > 0.01 else Vector3.ZERO
	Vfx.burst(world.fx_root, position + back + Vector3(0, 0.3, 0), 0.35, Color(1, 1, 1, 0.6))




func galloping() -> bool:
	return gallop_bonus > 0.0 and _gallop_hold > 0.0


func _tick_galope(delta: float, world: World) -> void :
	if gallop_bonus <= 0.0:
		_gallop_hold = 0.0
		return
	_gallop_hold = GameData.GALLOP_GRACE if _moving else maxf(0.0, _gallop_hold - delta)
	if not _moving or powers.has("sleipnir_gallop"):
		return
	_gallop_fx -= delta
	if _gallop_fx <= 0.0:
		_gallop_fx = 0.3
		Vfx.ring(world.fx_root, position + Vector3(0, 0.08, 0), 0.6, Color(GameData.LEGEND_POWERS.sleipnir_gallop.color, 0.5 * Vfx.dim), 0.3)



func _power_look() -> void :
	if visual == null:
		return
	var col: = Color.WHITE
	for id in powers:
		if GameData.HEXES.has(id):
			col = Color(0.8, 0.65, 1.0)
	if powers.has("berserk_potion"):
		col = Color(1.0, 0.55, 0.5)
	if powers.has("siegfried_token") or powers.has("kafra_star"):
		col = Color(1.0, 0.92, 0.55)
	if powers.has("steel_body"):

		col = Color(0.62, 0.7, 0.85)
	if powers.has("sleipnir_gallop"):
		col = Color(0.85, 0.95, 1.15)
	visual.tint = col
	visual.sprite.modulate = col

	if powers.has("union") != _union_shown:
		_union_shown = powers.has("union")


		if not _union_shown and effects.has("u_cosmos") and skills.has("union"):
			skills.union.cd = GameData.skill_value("union", "cooldown", int(skills.union.level)) * cd_for("union") * GameData.U_COSMOS_COOLDOWN
		_build_visual()
		if _union_shown:
			visual.set_glow(Color(1.0, 0.85, 0.4, 0.7))






func heal(amount: float, world: World, big: = false, source: = "", healer: Player = null) -> void :
	var cast: = amount * heal_mult * vit_heal * (GameData.HELL_FOG_HEAL if fogged else 1.0)
	var real: = minf(cast, max_hp - hp)


	var by: = healer if healer != null and is_instance_valid(healer) else self
	if by.light_on() and cast > 0.0:
		_light_pool += cast * GameData.LIGHT_SHARE
		_light_by = by


	if has_uniq and world != null:
		Uniques.on_heal(world, self, cast)
	if real <= 0.0:
		return




	var before: = hp
	hp += real
	real = hp - before
	if real <= 0.0:
		return
	run_healed += real
	if world != null and world.meter_stats.has("healed") and self == world.player:
		world.meter_stats.healed += real
	if world != null:
		world.meter_heal_add(source, real, healer if healer != null else self, self)
	if world != null:
		if big:
			world.number(position + Vector3(0, 0.6, 0), str(roundi(real)), Color(0.35, 1.0, 0.4), true)
		else:


			_heal_sum += real
			var now: = Time.get_ticks_msec()
			if now - _heal_shown_at >= int(GameData.HEAL_NUMBER_GAP * 1000.0) and _heal_sum >= 1.0:
				world.number(position, "+%d" % roundi(_heal_sum), Color(0.45, 1.0, 0.5))
				_heal_sum = 0.0
				_heal_shown_at = now




func grant_levels(n: int) -> void :
	var frac: = xp / maxf(1.0, xp_need)
	for i in n:
		xp_gained += xp_need
		level += 1
		gain_level_pick()
		xp_need = GameData.xp_to_next(level)
		leveled_up.emit()
	xp = frac * xp_need
	_own_powers_lv()




func _own_powers_lv() -> void :
	if not GameData.buff_v2():
		return
	for id in powers:
		if dex_power(str(id)) and int(power_lv.get(id, 0)) < 0:
			recompute()
			return




func gain_level_pick() -> void :
	level_bank += 1
	if level_bank < GameData.pick_levels(level):
		return
	_trim_pick_values()
	pick_values.append(level_bank)
	level_bank = 0
	pending_levels += 1





func bank_to_window() -> void :
	if level_bank <= 0:
		return
	_trim_pick_values()
	pick_values.append(level_bank)
	level_bank = 0
	pending_levels += 1





func refund_levels(n: int) -> void :
	if n <= 0:
		return
	level_bank += n
	bank_to_window()




static func potion_heal(worth: int) -> float:
	return minf(1.0, 0.4 * maxi(1, worth))




func _trim_pick_values() -> void :
	while pick_values.size() > maxi(0, pending_levels):
		pick_values.pop_front()



func pick_value() -> int:
	_trim_pick_values()
	if pick_values.is_empty() or pick_values.size() < pending_levels:
		return 1
	return int(pick_values[0])



func unpicked_levels() -> int:
	_trim_pick_values()
	var n: = level_bank + maxi(0, pending_levels - pick_values.size())
	for v in pick_values:
		n += int(v)
	return n


func add_xp(amount: float) -> void :
	amount *= pace_xp
	amount *= MOD_XP_MULT
	xp_gained += amount * xp_mult
	xp += amount * xp_mult
	var lv0: = level
	while xp >= xp_need:
		xp -= xp_need
		level += 1
		gain_level_pick()
		xp_need = GameData.xp_to_next(level)
		leveled_up.emit()
	if level != lv0:
		_own_powers_lv()





func open_chest(count: int, bonus: int, run_time: float, plain: = 0) -> Array:
	var out: = []

	if has_dish("lucky_soup") and randf() < float(GameData.RECIPES.lucky_soup.extra_roll):
		count += 1
	for i in count:
		out.append(equipment.receive(equipment.roll_item(run_time, bonus if i < count - plain else -1)))


	if GameData.has_meta("pickup_recompute") or out.any( func(r): return str(r.result) == "equipped"):
		recompute()
	return out






var offer: Array = []


func offered_choices() -> Array:
	if offer.is_empty():
		offer = build_choices()
	return offer


func build_choices() -> Array:
	var pool: = []

	if has_meta("only_skill"):
		for id in stats:
			pool.append({"kind": "stat", "id": id, "level": stats[id] + 1, "w": 1.0})
		pool.shuffle()
		return pool.slice(0, 3)
	pool = _choice_pool()
	pool = pool.filter( func(o): return not banished.has(_choice_key(o)))

	for o in pool:
		if str(o.kind) in ["skill", "evolve"] and run_favs.has(base_skill(str(o.id))):
			o.w = float(o.w) * GameData.RUN_FAV_WEIGHT
	return _pick_choices(pool)



func _choice_pool() -> Array:
	var pool: = []
	if count_skills(false) < max_skills():
		for id in skill_pool():
			if not skills.has(id) and not evolved_from(id) and has_needs(id) and not sn_mult_full(id):
				pool.append({"kind": "skill", "id": id, "level": 1, "w": 1.3})
	if count_skills(true) < max_passives():
		for id in passive_pool():


			if not skills.has(id) and not evolved_from(id) and has_needs(id) and not sn_mult_full(id):
				pool.append({"kind": "skill", "id": id, "level": 1, "w": 1.0})
	for id in skills:
		if GameData.SKILLS[id].get("evolved", false):
			continue
		if skills[id].level < GameData.MAX_SKILL_LEVEL:
			pool.append({"kind": "skill", "id": id, "level": skills[id].level + 1, "w": 1.5})
		elif can_evolve(id):

			pool.append({"kind": "evolve", "id": id, "to": GameData.EVOLUTIONS[id].to, "level": 10, "w": 6.0})
		elif GameData.grows_past_cap(id):
			pool.append({"kind": "skill", "id": id, "level": skills[id].level + 1, "w": GameData.OVERLEVEL_WEIGHT})

	for id in skills:
		if GameData.SKILLS[id].get("evolved", false) and GameData.grows_past_cap(id):
			pool.append({"kind": "skill", "id": id, "level": skills[id].level + 1, "w": GameData.OVERLEVEL_WEIGHT})
	for id in stats:

		if stats[id] < GameData.STAT_HARD_CAP:
			pool.append({"kind": "stat", "id": id, "level": stats[id] + 1, "w": 0.8 if run_stat(id) < stat_cap else 0.55})
	return pool


func _pick_choices(pool: Array) -> Array:
	var picks: = []
	while picks.size() < 3 + mini(extra_choices, MAX_EXTRA_CHOICES) and not pool.is_empty():
		var total: = 0.0
		for o in pool:
			total += o.w
		var r: = randf() * total
		for i in pool.size():
			r -= pool[i].w
			if r <= 0.0 or i == pool.size() - 1:
				picks.append(pool[i])
				pool.remove_at(i)
				break



	if count_skills(false) < max_skills():
		var is_new: = func(o): return o.kind == "skill" and int(o.level) == 1 and not Player.is_passive(o.id)
		var is_first: = func(o): return is_new.call(o) and (def.skills as Array).has(o.id)
		var want: Callable = is_first if pool.any(is_first) and not picks.any(is_first) else is_new
		if not picks.any(want):
			var fresh: Array = pool.filter(want)
			if not fresh.is_empty():
				var slot: = -1
				for i in range(picks.size() - 1, -1, -1):
					if picks[i].kind != "evolve" and not is_new.call(picks[i]):
						slot = i
						break
				var one: = _weighted(fresh)
				if slot >= 0:
					picks[slot] = one
				else:
					picks.append(one)

	if not picks.any( func(o): return o.kind == "stat"):
		var stats_left: = pool.filter( func(o): return o.kind == "stat")
		if not stats_left.is_empty():
			var slot: = -1
			for i in range(picks.size() - 1, -1, -1):
				if picks[i].kind != "evolve":
					slot = i
					break
			if slot >= 0 and picks.size() >= 3 + mini(extra_choices, MAX_EXTRA_CHOICES):
				picks[slot] = stats_left.pick_random()
			else:
				picks.append(stats_left.pick_random())




	if level <= GameData.EARLY_PASSIVE_LEVEL and count_skills(true) < max_passives():
		var early: = func(o): return o.kind == "skill" and int(o.level) == 1 and bool(GameData.SKILLS[o.id].get("early", false))


		var waiting: Array = []
		for id in passive_pool():
			if GameData.SKILLS[id].get("early", false) and not skills.has(id) and not evolved_from(id) and has_needs(id) and not banished.has(_choice_key({"kind": "skill", "id": id})):
				waiting.append({"kind": "skill", "id": id, "level": 1, "w": 1.0})
		if not waiting.is_empty() and not picks.any(early):
			var stats_in: = picks.filter( func(o): return o.kind == "stat").size()
			var slot: = -1
			for i in range(picks.size() - 1, -1, -1):
				var o: Dictionary = picks[i]
				var fresh_skill: bool = o.kind == "skill" and int(o.level) == 1 and not Player.is_passive(o.id)
				if o.kind != "evolve" and not fresh_skill and not (o.kind == "stat" and stats_in <= 1):
					slot = i
					break
			if slot >= 0:
				picks[slot] = waiting.pick_random()
			else:
				picks.append(waiting.pick_random())
	if picks.is_empty():
		picks.append({"kind": "potion", "id": "potion", "level": 0})
	var worth: = pick_value()
	for o in picks:
		_roll_rarity(o, worth)
	return picks





func _roll_rarity(o: Dictionary, worth: = 1) -> void :
	o["rarity"] = 0
	o["mult"] = worth
	if not o.kind in ["skill", "stat"]:
		return
	var table: Array = GameData.CHOICE_RARITY
	var w: Array[float] = []
	for t in table:
		w.append(float(t.w))
	# [MOD] swap the rarity weights (the roll below and the tier->steps/all_stats lookup keep using the
	# shipped table, so nothing else about the offer changes)
	if MOD_CHOICE_W.size() == w.size():
		for i in w.size():
			w[i] = float(MOD_CHOICE_W[i])
	# [MOD] luck ramps the profile instead of shifting mass out of Comun: the shipped block below
	# hard-floors w[0] at 20.0 (minf(w[0] - 20.0, ...)), hands the freed weight to the other rows
	# divided by the constant 30.0 (so the total is not preserved) and saturates at 32 weight points
	# with MOD_CHOICE_W. Replaced by a linear blend to MOD_CHOICE_W_MAX over MOD_CHOICE_LUK_MAX luck.
	# var shift: = minf(w[0] - 20.0, GameData.CHOICE_LUK_SHIFT * eff_stat("luk"))
	# w[0] -= shift
	# for i in range(1, w.size()):
	# 	w[i] += shift * w[i] / 30.0
	if MOD_CHOICE_W_MAX.size() == w.size():
		var ramp: = clampf(eff_stat("luk") / MOD_CHOICE_LUK_MAX, 0.0, 1.0)
		for i in w.size():
			w[i] = lerpf(w[i], float(MOD_CHOICE_W_MAX[i]), ramp)
	var total: = 0.0
	for x in w:
		total += x
	var r: = randf() * total
	var tier: = 0
	for i in w.size():
		r -= w[i]
		if r <= 0.0:
			tier = i
			break
	var cur: int = int(o.level) - 1
	var steps: = int(table[tier].steps) * worth
	if o.kind == "stat":
		steps = mini(steps, GameData.STAT_HARD_CAP - cur)
	o["rarity"] = tier
	# [MOD] measured odds from the real run, so "is it working?" is a number and not a feeling:
	# user://mod_probe_choices.txt (also printed) shows the distribution over every roll so far.
	mod_choice_n[tier] += 1
	mod_choice_rolls += 1
	if mod_choice_rolls % 64 == 1:
		var txt: = "rolls=%d  Comun=%d  Rara=%d  Epica=%d  Legendaria=%d  P(legend)=%.1f%%  luk=%.1f  weights=%s" % [
			mod_choice_rolls, mod_choice_n[0], mod_choice_n[1], mod_choice_n[2], mod_choice_n[3], 
			100.0 * mod_choice_n[3] / mod_choice_rolls, eff_stat("luk"), str(w)]
		print("MODPROBE choices: ", txt)
		var cf: = FileAccess.open("user://mod_probe_choices.txt", FileAccess.WRITE)
		if cf != null:
			cf.store_string(txt + "\nat=" + Time.get_datetime_string_from_system() + "\n")
			cf.close()
	o["from"] = cur
	o["level"] = cur + steps



static func _weighted(list: Array) -> Dictionary:
	var total: = 0.0
	for o in list:
		total += float(o.get("w", 1.0))
	var r: = randf() * total
	for o in list:
		r -= float(o.get("w", 1.0))
		if r <= 0.0:
			return o
	return list.back()









static func saved_bans(cid: String, path: = -1) -> Array:
	return _saved_pref("run_bans", cid, path).duplicate()




static func saved_favs(cid: String, path: = -1) -> Array:
	return _saved_pref("run_favs", cid, path).slice(0, GameData.RUN_FAV_MAX)


static func _saved_pref(setting: String, cid: String, path: int) -> Array:
	var all = Save.setting(setting, {})
	if not all is Dictionary:
		return []
	var key: = pick_key(cid, path if path >= 0 else pick_target(cid))
	var v = all.get(key) if all.get(key) is Array else all.get(cid)
	return v if v is Array else []






func _prefs_for_path(path: int) -> void :
	var bp = profile.get("run_bans_paths")
	if not (bp is Array and path >= 0 and path < (bp as Array).size() and bp[path] is Array):
		return
	var start: Array = profile.get("run_bans", [])
	var now: Array = bp[path]
	for k in start:
		if not now.has(k) and banished.has(str(k)):
			banished.erase(str(k))
			banishes += 1
	for k in now:
		if banishes > 0 and not banished.has(str(k)):
			banished.append(str(k))
			banishes -= 1
	var fp = profile.get("run_favs_paths")
	if fp is Array and path < (fp as Array).size() and fp[path] is Array:
		run_favs.assign((fp[path] as Array).slice(0, GameData.RUN_FAV_MAX))
	offer = []



static func _choice_key(o: Dictionary) -> String:
	return "%s:%s" % [o.kind, o.id]




func can_banish(_choice: Dictionary) -> bool:
	return true


func banish(choice: Dictionary) -> void :
	banishes -= 1
	banished.append(_choice_key(choice))




func replacement_choice(shown: Array) -> Dictionary:
	var taken: = shown.map( func(o): return _choice_key(o))
	for i in 30:
		for o in build_choices():
			if not taken.has(_choice_key(o)):
				return o
	return {}



func can_evolve(id: String) -> bool:
	if not GameData.EVOLUTIONS.has(id) or not skills.has(id) or skills[id].level < GameData.MAX_SKILL_LEVEL or evolved_from(id):
		return false


	if id == "spear_quicken" and not GameData.paladin_v2():
		return false
	if not GameData.evolves(id):
		return false


	if is_plagiarized(id) and not GameData.has_meta("copy3_off"):
		return true
	return GameData.evo_passives(id).any( func(k): return skills.has(k))


func evolve(id: String) -> void :
	var to: String = GameData.EVOLUTIONS[id].to
	var lv: = evolved_level(id)
	skills.erase(id)

	if not skills.has(to):
		skills[to] = {"level": lv, "cd": 0.3}


	if banished.has("skill:" + id) and not banished.has("skill:" + to):
		banished.append("skill:" + to)





func evolved_level(id: String) -> int:
	return 1 + maxi(0, int(skills[id].level) - GameData.MAX_SKILL_LEVEL) if skills.has(id) else 1



func evolved_from(id: String) -> bool:
	return GameData.EVOLUTIONS.has(id) and skills.has(str(GameData.EVOLUTIONS[id].to))







func choice_stale(choice: Dictionary) -> bool:
	var id: = str(choice.get("id", ""))
	match str(choice.get("kind", "")):
		"evolve":
			return not skills.has(id)
		"skill":
			if banished.has("skill:" + id) and not skills.has(id):
				return true
			return not skills.has(id) and not evolved_from(id) and (sn_mult_full(id)\
			or (count_skills(true) >= max_passives() if is_passive(id) else count_skills(false) >= max_skills()))
	return false


func apply_choice(choice: Dictionary, world: World) -> void :

	_trim_pick_values()
	if not pick_values.is_empty() and pick_values.size() >= pending_levels:
		pick_values.pop_front()
	var worth: = maxi(1, int(choice.get("mult", 1)))
	match choice.kind:
		"evolve":


			if not skills.has(choice.id):
				heal(max_hp * 0.4, world)
				refund_levels(worth)
				return
			evolve(choice.id)




			var to: = str(choice.get("to", ""))
			if worth > 1 and skills.has(to) and GameData.grows_past_cap(to):
				for i in worth - 1:
					add_skill(to)
			elif worth > 1:
				refund_levels(worth - 1)
			recompute()
			world.play_sound("levelup")
			world.spawn_fx("joblvup", position, 1.0, 1.0, self)
		"skill":


			if banished.has("skill:" + str(choice.id)) and not skills.has(choice.id):
				heal(max_hp * 0.4, world)
				refund_levels(worth)
				return



			if choice_stale(choice):
				heal(max_hp * 0.4, world)
				refund_levels(worth)
				return
			for i in int(choice.level) - int(choice.get("from", int(choice.level) - 1)):
				add_skill(choice.id)
			recompute()
		"stat":
			for i in int(choice.level) - int(choice.get("from", int(choice.level) - 1)):
				add_stat(choice.id)
		_:


			heal(max_hp * potion_heal(worth), world)

	var tier: Dictionary = GameData.CHOICE_RARITY[int(choice.get("rarity", 0))]
	if tier.has("all_stats"):
		for id in stats:
			stats[id] = mini(GameData.STAT_HARD_CAP, stats[id] + int(tier.all_stats) * worth)
		recompute()
