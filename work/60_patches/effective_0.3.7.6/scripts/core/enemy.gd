class_name Enemy
extends Node3D


var id: = "":
	set(v):
		id = v
		if _ms >= 0:
			_store.mv(_ms, 8, v)

var nid: = 0
var def: = {}:
	set(v):
		def = v
		if _ms >= 0:
			_store.mv(_ms, 7, v)
var b_hp: = 1.0
var hp: float:
	get:
		return _store.gm(_ms, 0) if _ms >= 0 else b_hp
	set(v):
		if _ms >= 0:
			_store.sm(_ms, 0, float(v))
		else:
			b_hp = v
var max_hp: = 1.0:
	set(v):
		max_hp = v
		if _ms >= 0:
			_store.mv(_ms, 17, v)
var speed: = 1.0:
	set(v):
		speed = v
		if _ms >= 0:
			_store.m(_ms, 0, v)
var damage: = 1.0
var radius: = 0.4:
	set(v):
		radius = v
		if _ms >= 0:
			_store.m(_ms, 1, v)
var xp: = 1
var dead: = false:
	set(v):
		dead = v
		if _ms >= 0:
			_store.mv(_ms, 3, v)
var is_boss: = false:
	set(v):
		is_boss = v
		if _ms >= 0:
			_store.mv(_ms, 5, v)


var mvp_pace: = 0.0:
	set(v):
		mvp_pace = v
		if _ms >= 0:
			_store.m(_ms, 4, v)


var visual:
	set(v):
		visual = v
		if _ms >= 0:
			_store.mv(_ms, 29, v)
var _renderer: MobRenderer
var brain: BossBrain:
	set(v):
		brain = v
		if _ms >= 0:
			_store.m(_ms, 11, v)
var b_knock: = Vector3.ZERO
var knock: Vector3:
	get:
		return _store.gv(_ms, 0) if _ms >= 0 else b_knock
	set(v):
		if _ms >= 0:
			_store.sv(_ms, 0, v)
		else:
			b_knock = v
var b_slow_time: = 0.0
var slow_time: float:
	get:
		return _store.gf(_ms, 1) if _ms >= 0 else b_slow_time
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 1, float(v))
		else:
			b_slow_time = v

var poison_time: = 0.0:
	set(v):
		poison_time = v
		if _ms >= 0:
			_store.mv(_ms, 18, v)
var poison_dps: = 0.0

var poison_stacks: = 0:
	set(v):
		poison_stacks = v
		if _ms >= 0:
			_store.mv(_ms, 19, v)
var poison_tick: = 0.5

var poison_tag: = ""


var poison_by: Player:
	set(v):
		poison_by = v
		if _ms >= 0:
			_store.mv(_ms, 20, v)



var b_burn_dps: = 0.0
var burn_dps: float:
	get:
		return _store.go(_ms, 14) if _ms >= 0 else b_burn_dps
	set(v):
		if _ms >= 0:
			_store.so(_ms, 14, float(v))
		else:
			b_burn_dps = v

var b_burn_pool: = 0.0
var burn_pool: float:
	get:
		return _store.go(_ms, 8) if _ms >= 0 else b_burn_pool
	set(v):
		if _ms >= 0:
			_store.so(_ms, 8, float(v))
		else:
			b_burn_pool = v



var b_burn_own: = 0.0
var burn_own: float:
	get:
		return _store.go(_ms, 9) if _ms >= 0 else b_burn_own
	set(v):
		if _ms >= 0:
			_store.so(_ms, 9, float(v))
		else:
			b_burn_own = v
var b_burn_heat: = 0
var burn_heat: int:
	get:
		return _store.go(_ms, 13) if _ms >= 0 else b_burn_heat
	set(v):
		if _ms >= 0:
			_store.so(_ms, 13, int(v))
		else:
			b_burn_heat = v
var b_burn_time: = 0.0
var burn_time: float:
	get:
		return _store.go(_ms, 6) if _ms >= 0 else b_burn_time
	set(v):
		if _ms >= 0:
			_store.so(_ms, 6, float(v))
		else:
			b_burn_time = v
var b_burn_tick: = 0.5
var burn_tick: float:
	get:
		return _store.go(_ms, 7) if _ms >= 0 else b_burn_tick
	set(v):
		if _ms >= 0:
			_store.so(_ms, 7, float(v))
		else:
			b_burn_tick = v
var b_burn_tag: = ""
var burn_tag: String:
	get:
		return _store.go(_ms, 16) if _ms >= 0 else b_burn_tag
	set(v):
		if _ms >= 0:
			_store.so(_ms, 16, v)
		else:
			b_burn_tag = v
var b_burn_by: Player
var burn_by: Player:
	get:
		if _ms < 0:
			return b_burn_by
		var o = _store.go(_ms, 15)
		return o if is_instance_valid(o) else null
	set(v):
		if _ms >= 0:
			_store.so(_ms, 15, v)
		else:
			b_burn_by = v





var b_burn_top: = 0.0
var burn_top: float:
	get:
		return _store.go(_ms, 10) if _ms >= 0 else b_burn_top
	set(v):
		if _ms >= 0:
			_store.so(_ms, 10, float(v))
		else:
			b_burn_top = v
var b_burn_rest_tag: = ""
var burn_rest_tag: String:
	get:
		return _store.go(_ms, 11) if _ms >= 0 else b_burn_rest_tag
	set(v):
		if _ms >= 0:
			_store.so(_ms, 11, v)
		else:
			b_burn_rest_tag = v
var b_burn_rest_by: Player
var burn_rest_by: Player:
	get:
		if _ms < 0:
			return b_burn_rest_by
		var o = _store.go(_ms, 12)
		return o if is_instance_valid(o) else null
	set(v):
		if _ms >= 0:
			_store.so(_ms, 12, v)
		else:
			b_burn_rest_by = v
var b_burn_heat_at: = 0.0
var burn_heat_at: float:
	get:
		return _store.go(_ms, 18) if _ms >= 0 else b_burn_heat_at
	set(v):
		if _ms >= 0:
			_store.so(_ms, 18, float(v))
		else:
			b_burn_heat_at = v
var b_burn_heat_from: = -1.0
var burn_heat_from: float:
	get:
		return _store.go(_ms, 19) if _ms >= 0 else b_burn_heat_from
	set(v):
		if _ms >= 0:
			_store.so(_ms, 19, float(v))
		else:
			b_burn_heat_from = v
var b_burn_full: = 0.0
var burn_full: float:
	get:
		return _store.go(_ms, 20) if _ms >= 0 else b_burn_full
	set(v):
		if _ms >= 0:
			_store.so(_ms, 20, float(v))
		else:
			b_burn_full = v

var b_burn_mark: = Vector2i(-1, -1)
var burn_mark: Vector2i:
	get:
		return _store.go(_ms, 17) if _ms >= 0 else b_burn_mark
	set(v):
		if _ms >= 0:
			_store.so(_ms, 17, v)
		else:
			b_burn_mark = v

var b_blood_chained: = false
var blood_chained: bool:
	get:
		return _store.go(_ms, 5) if _ms >= 0 else b_blood_chained
	set(v):
		if _ms >= 0:
			_store.so(_ms, 5, v)
		else:
			b_blood_chained = v


var dot_swing_poison: = PackedInt64Array([0, 0, 0, 0])
var dot_swing_bleed: = PackedInt64Array([0, 0, 0, 0])

# [MOD] ceiling for the time-in-round scaling curve (see Enemy.setup): at most 3x the monster table
# HP/damage from the round clock. Tower-floor and hell-level growth are separate and stay as designed.
const MOD_TIME_SCALE_CAP: = 3.0
# [MOD] one-shot proof that this (patch-layer) script is the one the running process loaded.
# Enemy.setup() fires on every spawn in every mode, so the probe lands within seconds of a run start.
const MOD_TAG: = "mod-v47 on 0.3.7.6 caps: clock=3.0 tower_floor=90 trap_pct=0.10 mechanics_pct=0.15 choice_w=[52,27,15,6]@luk42->[0.01,20,47.5,32.5] xp=1.5 crumb=1.25 crumb_sites=2 pot_up=[30,18] pot_same=0.85 perfect=0.80 pot_junk=[def,heal,broken,stagger,hp,haste,mech]@0.2 refine=x2 grade=[1,1.15,1.5,2,2.6] altar_bucket=[good12,mid3,bad0.05] altar_bad_max=1 altar_script=[thor,emp,emp,emp,thor,thor] karma_baldur=0.5 gacha_odds=[40,30,15,10,5] event_w=emperium9 emp_every=9 emp_grow=1.4 emp_time=15 emp_prizes=[5,7,9,12,16] mvp_card=2.4 morroc_spawn=2.0 power_w=[49,49,1,1] power_rate=1.0 wings=free+transfer+sell+reaward card_batch=1 card_stack=1 probe_ms=1000 drop_glow=1,max8 death_vanish=1,boss=0 altar_dist=[7,10]min=4.0 stagger_quiet=1 focus_circle=on_me karma_altar=150 oath_null=[kyrie,wounds] altar_every=min kafra_dist=[7,10]"
static var mod_probe_done: = false
static var mod_probe_spawns: = 0
static var mod_clock_capped: = 0
# [MOD] mod-v27 death cosmetics (PATCH_SYSTEM §33). A killed monster is normally kept in the scene for the
# length of its MOB_DEAD frames plus a 0.3 s alpha fade (Enemy.die -> _fade_out), only to be freed then:
# every logic owner has already released it (World._kill / _break_prop / net / banish all do enemies.erase
# + mob_grid.gone BEFORE calling die), so the body left on screen is pure cosmetics that hides the mob
# behind it and keeps one MultiMesh instance (or a whole Sprite3D, for props and boss-look mobs) plus one
# Tween alive per kill. MOD_NO_DEATH_ANIM false -> the shipped animation exactly as the developer wrote it.
const MOD_NO_DEATH_ANIM: = true
# [MOD] false = a boss/MVP still plays its death animation (one body, and it is the run's punctuation mark).
const MOD_NO_DEATH_ANIM_BOSS: = false
# [MOD] corpses alive right now / worst since launch, counted on BOTH sides of the knob so the A/B is real.
static var mod_corpses: = 0
static var mod_corpses_peak: = 0
var mod_corpse_counted: = false

var num_last: Node3D = null:
	set(v):
		num_last = v
		if _ms >= 0:
			_store.mv(_ms, 22, v)


var b_num_total: = 0.0
var num_total: float:
	get:
		return float(_store.gm(_ms, 23)) if _ms >= 0 else b_num_total
	set(v):
		b_num_total = v
		if _ms >= 0:
			_store.mv(_ms, 23, v)
var b_num_at: = 0
var num_at: int:
	get:
		return int(_store.gm(_ms, 24)) if _ms >= 0 else b_num_at
	set(v):
		b_num_at = v
		if _ms >= 0:
			_store.mv(_ms, 24, v)
var num_color: = Color.WHITE:
	set(v):
		num_color = v
		if _ms >= 0:
			_store.mv(_ms, 25, v)
var num_crit: = false:
	set(v):
		num_crit = v
		if _ms >= 0:
			_store.mv(_ms, 26, v)
var num_tag: = "":
	set(v):
		num_tag = v
		if _ms >= 0:
			_store.mv(_ms, 27, v)
var b_blood: = 0.0
var blood: float:
	get:
		return _store.go(_ms, 0) if _ms >= 0 else b_blood
	set(v):
		if _ms >= 0:
			_store.so(_ms, 0, float(v))
		else:
			b_blood = v
var b_blood_stacks: = 0
var blood_stacks: int:
	get:
		return _store.go(_ms, 1) if _ms >= 0 else b_blood_stacks
	set(v):
		if _ms >= 0:
			_store.so(_ms, 1, int(v))
		else:
			b_blood_stacks = v
var b_blood_time: = 0.0
var blood_time: float:
	get:
		return _store.go(_ms, 2) if _ms >= 0 else b_blood_time
	set(v):
		if _ms >= 0:
			_store.so(_ms, 2, float(v))
		else:
			b_blood_time = v
var b_blood_tag: = ""
var blood_tag: String:
	get:
		return _store.go(_ms, 3) if _ms >= 0 else b_blood_tag
	set(v):
		if _ms >= 0:
			_store.so(_ms, 3, v)
		else:
			b_blood_tag = v
var b_blood_by: Player
var blood_by: Player:
	get:
		if _ms < 0:
			return b_blood_by
		var o = _store.go(_ms, 4)
		return o if is_instance_valid(o) else null
	set(v):
		if _ms >= 0:
			_store.so(_ms, 4, v)
		else:
			b_blood_by = v
var b_last_hit_by: Player
var last_hit_by: Player:
	get:
		if _ms < 0:
			return b_last_hit_by
		var o = _store.gm(_ms, 1)
		return o if is_instance_valid(o) else null
	set(v):
		if _ms >= 0:
			_store.sm(_ms, 1, v)
		else:
			b_last_hit_by = v

var status: = "":
	set(v):
		status = v
		if _ms >= 0:
			_store.mv(_ms, 4, v)
var b_status_time: = 0.0
var status_time: float:
	get:
		return _store.gf(_ms, 17) if _ms >= 0 else b_status_time
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 17, float(v))
		else:
			b_status_time = v


var b_far_dt: = 0.0
var far_dt: float:
	get:
		return _store.gf(_ms, 11) if _ms >= 0 else b_far_dt
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 11, float(v))
		else:
			b_far_dt = v
var b_far_skip: = false
var far_skip: bool:
	get:
		return _store.gi(_ms, 0) != 0 if _ms >= 0 else b_far_skip
	set(v):
		if _ms >= 0:
			_store.si(_ms, 0, 1 if v else 0)
		else:
			b_far_skip = v

var b_far_t: = 0.0
var far_t: float:
	get:
		return _store.gf(_ms, 10) if _ms >= 0 else b_far_t
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 10, float(v))
		else:
			b_far_t = v


var b_snare_time: = 0.0
var snare_time: float:
	get:
		return _store.gf(_ms, 2) if _ms >= 0 else b_snare_time
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 2, float(v))
		else:
			b_snare_time = v


var rare_on: = false:
	set(v):
		rare_on = v
		if _ms >= 0:
			_store.mv(_ms, 21, v)
var b_trapped_until: = 0.0
var trapped_until: float:
	get:
		return _store.go(_ms, 21) if _ms >= 0 else b_trapped_until
	set(v):
		if _ms >= 0:
			_store.so(_ms, 21, float(v))
		else:
			b_trapped_until = v
		if v > 0.0:
			rare_on = true

var b_trap_vuln: = 0.0
var trap_vuln: float:
	get:
		return _store.go(_ms, 30) if _ms >= 0 else b_trap_vuln
	set(v):
		if _ms >= 0:
			_store.so(_ms, 30, float(v))
		else:
			b_trap_vuln = v

var sleep_hits: = 0:
	set(v):
		sleep_hits = v
		if _ms >= 0:
			_store.mv(_ms, 28, v)


var b_status_cd: = 0.0
var status_cd: float:
	get:
		return _store.gf(_ms, 5) if _ms >= 0 else b_status_cd
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 5, float(v))
		else:
			b_status_cd = v

var status_cd_kind: = ""


var cc_dr: = {}

var b_blind_time: = 0.0
var blind_time: float:
	get:
		return _store.gf(_ms, 3) if _ms >= 0 else b_blind_time
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 3, float(v))
		else:
			b_blind_time = v

var b_signum_until: = 0.0
var signum_until: float:
	get:
		return _store.go(_ms, 25) if _ms >= 0 else b_signum_until
	set(v):
		if _ms >= 0:
			_store.so(_ms, 25, float(v))
		else:
			b_signum_until = v
		if v > 0.0:
			rare_on = true
var b_signum_frail: = 0.0
var signum_frail: float:
	get:
		return _store.go(_ms, 35) if _ms >= 0 else b_signum_frail
	set(v):
		if _ms >= 0:
			_store.so(_ms, 35, float(v))
		else:
			b_signum_frail = v



var b_signum_by: = 0
var signum_by: int:
	get:
		return _store.go(_ms, 36) if _ms >= 0 else b_signum_by
	set(v):
		if _ms >= 0:
			_store.so(_ms, 36, int(v))
		else:
			b_signum_by = v
var b_acid_by: = 0
var acid_by: int:
	get:
		return _store.go(_ms, 32) if _ms >= 0 else b_acid_by
	set(v):
		if _ms >= 0:
			_store.so(_ms, 32, int(v))
		else:
			b_acid_by = v


var b_lex_until: = 0.0
var lex_until: float:
	get:
		return _store.go(_ms, 27) if _ms >= 0 else b_lex_until
	set(v):
		if _ms >= 0:
			_store.so(_ms, 27, float(v))
		else:
			b_lex_until = v
		if v > 0.0:
			rare_on = true
var b_lex_mult: = 1.0
var lex_mult: float:
	get:
		return _store.go(_ms, 38) if _ms >= 0 else b_lex_mult
	set(v):
		if _ms >= 0:
			_store.so(_ms, 38, float(v))
		else:
			b_lex_mult = v

var b_acid_until: = 0.0
var acid_until: float:
	get:
		return _store.go(_ms, 22) if _ms >= 0 else b_acid_until
	set(v):
		if _ms >= 0:
			_store.so(_ms, 22, float(v))
		else:
			b_acid_until = v
		if v > 0.0:
			rare_on = true


var b_night_until: = 0.0
var night_until: float:
	get:
		return _store.go(_ms, 26) if _ms >= 0 else b_night_until
	set(v):
		if _ms >= 0:
			_store.so(_ms, 26, float(v))
		else:
			b_night_until = v
		if v > 0.0:
			rare_on = true

var b_fear_until: = 0.0
var fear_until: float:
	get:
		return _store.go(_ms, 24) if _ms >= 0 else b_fear_until
	set(v):
		if _ms >= 0:
			_store.so(_ms, 24, float(v))
		else:
			b_fear_until = v
		if v > 0.0:
			rare_on = true
var b_fear_vuln: = 0.0
var fear_vuln: float:
	get:
		return _store.go(_ms, 34) if _ms >= 0 else b_fear_vuln
	set(v):
		if _ms >= 0:
			_store.so(_ms, 34, float(v))
		else:
			b_fear_vuln = v

var b_web_until: = 0.0
var web_until: float:
	get:
		return _store.go(_ms, 29) if _ms >= 0 else b_web_until
	set(v):
		if _ms >= 0:
			_store.so(_ms, 29, float(v))
		else:
			b_web_until = v
		if v > 0.0:
			rare_on = true

var b_web_k: = 2.0
var web_k: float:
	get:
		return _store.go(_ms, 37) if _ms >= 0 else b_web_k
	set(v):
		if _ms >= 0:
			_store.so(_ms, 37, float(v))
		else:
			b_web_k = v


var coma_ready: = 0.0
var b_coma_until: = 0.0
var coma_until: float:
	get:
		return _store.go(_ms, 28) if _ms >= 0 else b_coma_until
	set(v):
		if _ms >= 0:
			_store.so(_ms, 28, float(v))
		else:
			b_coma_until = v
		if v > 0.0:
			rare_on = true


var b_judgment: = 0
var judgment: int:
	get:
		return _store.go(_ms, 43) if _ms >= 0 else b_judgment
	set(v):
		if _ms >= 0:
			_store.so(_ms, 43, int(v))
		else:
			b_judgment = v
var judgment_at: = -99.0
var b_judgment_seen: = -99.0
var judgment_seen: float:
	get:
		return _store.go(_ms, 44) if _ms >= 0 else b_judgment_seen
	set(v):
		if _ms >= 0:
			_store.so(_ms, 44, float(v))
		else:
			b_judgment_seen = v
var b_acid_frail: = 0.0
var acid_frail: float:
	get:
		return _store.go(_ms, 31) if _ms >= 0 else b_acid_frail
	set(v):
		if _ms >= 0:
			_store.so(_ms, 31, float(v))
		else:
			b_acid_frail = v



var b_hypno_until: = 0.0
var hypno_until: float:
	get:
		return _store.go(_ms, 23) if _ms >= 0 else b_hypno_until
	set(v):
		if _ms >= 0:
			_store.so(_ms, 23, float(v))
		else:
			b_hypno_until = v
		if v > 0.0:
			rare_on = true
var b_hypno_frail: = 0.0
var hypno_frail: float:
	get:
		return _store.go(_ms, 33) if _ms >= 0 else b_hypno_frail
	set(v):
		if _ms >= 0:
			_store.so(_ms, 33, float(v))
		else:
			b_hypno_frail = v


var charmed: = false:
	set(v):
		charmed = v
		if _ms >= 0:
			_store.m(_ms, 9, v)
var charm_until: = 0.0

var combo_mark: = ""
var combo_until: = 0.0


var reso: = 0
var reso_until: = 0.0



var boss_mark: = "":
	set(v):
		boss_mark = v
		if _ms >= 0:
			_store.mv(_ms, 30, v)
var boss_mark_until: = 0.0:
	set(v):
		boss_mark_until = v
		if _ms >= 0:
			_store.mv(_ms, 31, v)

var kunai_stuck: = 0
var kunai_until: = 0.0
var kunai_el: = "neutral"

var summoned: = false:
	set(v):
		summoned = v
		if _ms >= 0:
			_store.m(_ms, 16, v)

var b_shoot_cd: = 1.5
var shoot_cd: float:
	get:
		return _store.gf(_ms, 7) if _ms >= 0 else b_shoot_cd
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 7, float(v))
		else:
			b_shoot_cd = v
var b_hit_cd: = 0.0
var hit_cd: float:
	get:
		return _store.gf(_ms, 0) if _ms >= 0 else b_hit_cd
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 0, float(v))
		else:
			b_hit_cd = v


var b_hold: = 0.0
var hold: float:
	get:
		return _store.gf(_ms, 6) if _ms >= 0 else b_hold
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 6, float(v))
		else:
			b_hold = v
var target: Node3D:
	set(v):
		target = v
		if _ms >= 0:
			_store.m(_ms, 12, v)


var hero_target: Player



var taunt_by: Player
var b_taunt_until: = 0.0
var taunt_until: float:
	get:
		return _store.go(_ms, 39) if _ms >= 0 else b_taunt_until
	set(v):
		if _ms >= 0:
			_store.so(_ms, 39, float(v))
		else:
			b_taunt_until = v
var b_taunt_vuln: = 0.0
var taunt_vuln: float:
	get:
		return _store.go(_ms, 40) if _ms >= 0 else b_taunt_vuln
	set(v):
		if _ms >= 0:
			_store.so(_ms, 40, float(v))
		else:
			b_taunt_vuln = v





var b_mark_vuln: = 0.0
var mark_vuln: float:
	get:
		return _store.go(_ms, 42) if _ms >= 0 else b_mark_vuln
	set(v):
		if _ms >= 0:
			_store.so(_ms, 42, float(v))
		else:
			b_mark_vuln = v
var b_mark_until: = 0.0
var mark_until: float:
	get:
		return _store.go(_ms, 41) if _ms >= 0 else b_mark_until
	set(v):
		if _ms >= 0:
			_store.so(_ms, 41, float(v))
		else:
			b_mark_until = v

var weak_mult: = 0.0
var weak_until: = 0.0
var _retarget: = 0.0
const RETARGET: = 0.5
var b_attack_anim: = 0.0
var attack_anim: float:
	get:
		return _store.gf(_ms, 4) if _ms >= 0 else b_attack_anim
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 4, float(v))
		else:
			b_attack_anim = v

var b_push: = Vector3.ZERO
var _push: Vector3:
	get:
		return _store.gv(_ms, 2) if _ms >= 0 else b_push
	set(v):
		if _ms >= 0:
			_store.sv(_ms, 2, v)
		else:
			b_push = v

var b_flow: = Vector3.ZERO
var _flow: Vector3:
	get:
		return _store.gv(_ms, 1) if _ms >= 0 else b_flow
	set(v):
		if _ms >= 0:
			_store.sv(_ms, 1, v)
		else:
			b_flow = v
var _phase: = randi() % World.REFRESH_EVERY:
	set(v):
		_phase = v
		if _ms >= 0:
			_store.m(_ms, 6, v)




const MobTraits = preload("res://scripts/core/mob_traits.gd")
var kin: = 0:
	set(v):
		kin = v
		if _ms >= 0:
			_store.mv(_ms, 14, v)
var b_kin_t: = 0.0
var kin_t: float:
	get:
		return _store.gf(_ms, 8) if _ms >= 0 else b_kin_t
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 8, float(v))
		else:
			b_kin_t = v
var kin_on: = 0:
	set(v):
		kin_on = v
		if _ms >= 0:
			_store.m(_ms, 15, v)
var kin_c: = 0:
	set(v):
		kin_c = v
		if _ms >= 0:
			_store.mv(_ms, 15, v)
var kin_n: = 0.0
var kin_v: = Vector3.ZERO
var kin_ref



var _ghost: = false:
	set(v):
		_ghost = v
		if _ms >= 0:
			_store.m(_ms, 13, v)






var b_stuck_at: = Vector3.INF
var _stuck_at: Vector3:
	get:
		return _store.gv(_ms, 3) if _ms >= 0 else b_stuck_at
	set(v):
		if _ms >= 0:
			_store.sv(_ms, 3, v)
		else:
			b_stuck_at = v
var b_stuck_clock: = 0.0
var _stuck_clock: float:
	get:
		return _store.gf(_ms, 12) if _ms >= 0 else b_stuck_clock
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 12, float(v))
		else:
			b_stuck_clock = v
var b_stuck_want: = 0.0
var _stuck_want: float:
	get:
		return _store.gf(_ms, 13) if _ms >= 0 else b_stuck_want
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 13, float(v))
		else:
			b_stuck_want = v
var b_stuck_n: = 0
var _stuck_n: int:
	get:
		return _store.gi(_ms, 1) if _ms >= 0 else b_stuck_n
	set(v):
		if _ms >= 0:
			_store.si(_ms, 1, v)
		else:
			b_stuck_n = v
var b_unstick: = 0.0
var _unstick: float:
	get:
		return _store.gf(_ms, 14) if _ms >= 0 else b_unstick
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 14, float(v))
		else:
			b_unstick = v
var _rooted: = false:
	set(v):
		_rooted = v
		if _ms >= 0:
			_store.m(_ms, 19, v)
var _weave: = 0.0:
	set(v):
		_weave = v
		if _ms >= 0:
			_store.m(_ms, 5, v)
var knock_k: = 1.0:
	set(v):
		knock_k = v
		if _ms >= 0:
			_store.mv(_ms, 13, v)
var b_float_y: = 0.0
var _float_y: float:
	get:
		return _store.gf(_ms, 15) if _ms >= 0 else b_float_y
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 15, float(v))
		else:
			b_float_y = v

var b_hit_el: = ""
var hit_el: String:
	get:
		return _store.gm(_ms, 2) if _ms >= 0 else b_hit_el
	set(v):
		if _ms >= 0:
			_store.sm(_ms, 2, v)
		else:
			b_hit_el = v

var prop: = "":
	set(v):
		prop = v
		if _ms >= 0:
			_store.mv(_ms, 6, v)



var feroz: = false:
	set(v):
		feroz = v
		if _ms >= 0:
			_store.mv(_ms, 11, v)
var special: = "":
	set(v):
		special = v
		if _ms >= 0:
			_store.mv(_ms, 10, v)


var title_label: Label3D



var kyrie: = 0.0:
	set(v):
		kyrie = v
		if _ms >= 0:
			_store.mv(_ms, 16, v)
var affixes: = PackedStringArray()
var affix_t: = {}

var _look_k: = 0
var _kyrie_on: = false


var runner_life: = 0.0
var runner_dmg: = 0.0

var runner_calm: = true
var _flee: = Vector3.ZERO
var _flee_t: = 0.0
var _stuck_t: = 0.0

var _gaze: = Vector3.ZERO
var _gaze_t: = 0.0







static var _store: Object = null

static var _store_on: = true
var _ms: = -1








func _store_push() -> void :
	_store.mv(_ms, 7, def)
	_store.mv(_ms, 8, id)
	_store.mv(_ms, 9, element_override)
	_store.mv(_ms, 13, knock_k)
	_store.mv(_ms, 15, kin_c)
	_store.mv(_ms, 16, kyrie)
	_store.mv(_ms, 17, max_hp)
	_store.mv(_ms, 18, poison_time)
	_store.mv(_ms, 19, poison_stacks)
	_store.mv(_ms, 20, poison_by)
	_store.mv(_ms, 21, rare_on)
	_store.mv(_ms, 22, num_last)
	_store.mv(_ms, 23, num_total)
	_store.mv(_ms, 24, num_at)
	_store.mv(_ms, 25, num_color)
	_store.mv(_ms, 26, num_crit)
	_store.mv(_ms, 27, num_tag)
	_store.mv(_ms, 28, sleep_hits)
	_store.mv(_ms, 30, boss_mark)
	_store.mv(_ms, 31, boss_mark_until)
	_store.m(_ms, 0, speed)
	_store.m(_ms, 1, radius)
	_store.mv(_ms, 5, is_boss)
	_store.m(_ms, 3, born)
	_store.m(_ms, 4, mvp_pace)
	_store.m(_ms, 5, _weave)
	_store.m(_ms, 6, _phase)
	_store.mv(_ms, 4, status)
	_store.m(_ms, 8, _static)
	_store.m(_ms, 9, charmed)
	_store.m(_ms, 10, touch_dmg)
	_store.m(_ms, 11, brain)
	_store.m(_ms, 12, target)
	_store.m(_ms, 13, _ghost)
	_store.mv(_ms, 14, kin)
	_store.m(_ms, 15, kin_on)
	_store.m(_ms, 16, summoned)
	_store.mv(_ms, 10, special)
	_store.mv(_ms, 12, _immovable)
	_store.m(_ms, 19, _rooted)
	_store.mv(_ms, 11, feroz)
	_store.mv(_ms, 6, prop)
	_store.m(_ms, 22, _ranged)
	_store.m(_ms, 25, shots_missed)
	_store.mv(_ms, 3, dead)
	_store.mv(_ms, 29, visual)



func _store_out() -> void :
	if _ms < 0:
		return
	b_hit_cd = _store.gf(_ms, 0)
	b_slow_time = _store.gf(_ms, 1)
	b_snare_time = _store.gf(_ms, 2)
	b_blind_time = _store.gf(_ms, 3)
	b_attack_anim = _store.gf(_ms, 4)
	b_status_cd = _store.gf(_ms, 5)
	b_hold = _store.gf(_ms, 6)
	b_shoot_cd = _store.gf(_ms, 7)
	b_kin_t = _store.gf(_ms, 8)
	b_rage_t = _store.gf(_ms, 9)
	b_far_t = _store.gf(_ms, 10)
	b_far_dt = _store.gf(_ms, 11)
	b_stuck_clock = _store.gf(_ms, 12)
	b_stuck_want = _store.gf(_ms, 13)
	b_unstick = _store.gf(_ms, 14)
	b_float_y = _store.gf(_ms, 15)
	b_tide_t = _store.gf(_ms, 16)
	b_knock = _store.gv(_ms, 0)
	b_flow = _store.gv(_ms, 1)
	b_push = _store.gv(_ms, 2)
	b_stuck_at = _store.gv(_ms, 3)
	b_far_skip = _store.gi(_ms, 0) != 0
	b_stuck_n = _store.gi(_ms, 1)
	b_hp = _store.gm(_ms, 0)
	var lh = _store.gm(_ms, 1)
	b_last_hit_by = lh if is_instance_valid(lh) else null
	b_hit_el = _store.gm(_ms, 2)
	b_num_total = float(_store.gm(_ms, 23))
	b_num_at = int(_store.gm(_ms, 24))
	b_blood = _store.go(_ms, 0)
	b_blood_stacks = _store.go(_ms, 1)
	b_blood_time = _store.go(_ms, 2)
	b_blood_tag = _store.go(_ms, 3)
	var o4 = _store.go(_ms, 4)
	b_blood_by = o4 if is_instance_valid(o4) else null
	b_blood_chained = _store.go(_ms, 5)
	b_burn_time = _store.go(_ms, 6)
	b_burn_tick = _store.go(_ms, 7)
	b_burn_pool = _store.go(_ms, 8)
	b_burn_own = _store.go(_ms, 9)
	b_burn_top = _store.go(_ms, 10)
	b_burn_rest_tag = _store.go(_ms, 11)
	var o12 = _store.go(_ms, 12)
	b_burn_rest_by = o12 if is_instance_valid(o12) else null
	b_burn_heat = _store.go(_ms, 13)
	b_burn_dps = _store.go(_ms, 14)
	var o15 = _store.go(_ms, 15)
	b_burn_by = o15 if is_instance_valid(o15) else null
	b_burn_tag = _store.go(_ms, 16)
	b_burn_mark = _store.go(_ms, 17)
	b_burn_heat_at = _store.go(_ms, 18)
	b_burn_heat_from = _store.go(_ms, 19)
	b_burn_full = _store.go(_ms, 20)
	b_trapped_until = _store.go(_ms, 21)
	b_acid_until = _store.go(_ms, 22)
	b_hypno_until = _store.go(_ms, 23)
	b_fear_until = _store.go(_ms, 24)
	b_signum_until = _store.go(_ms, 25)
	b_night_until = _store.go(_ms, 26)
	b_lex_until = _store.go(_ms, 27)
	b_coma_until = _store.go(_ms, 28)
	b_web_until = _store.go(_ms, 29)
	b_trap_vuln = _store.go(_ms, 30)
	b_acid_frail = _store.go(_ms, 31)
	b_acid_by = _store.go(_ms, 32)
	b_hypno_frail = _store.go(_ms, 33)
	b_fear_vuln = _store.go(_ms, 34)
	b_signum_frail = _store.go(_ms, 35)
	b_signum_by = _store.go(_ms, 36)
	b_web_k = _store.go(_ms, 37)
	b_lex_mult = _store.go(_ms, 38)
	b_taunt_until = _store.go(_ms, 39)
	b_taunt_vuln = _store.go(_ms, 40)
	b_mark_until = _store.go(_ms, 41)
	b_mark_vuln = _store.go(_ms, 42)
	b_judgment = _store.go(_ms, 43)
	b_judgment_seen = _store.go(_ms, 44)
	b_status_time = _store.gf(_ms, 17)
	_store.remove(_ms)
	_ms = -1


func _init() -> void :

	add_to_group(RoVisual.VIEW_GROUP)
	rotation.y = RoVisual.view_yaw




const NO_RANGED: = {}
var _ranged: Dictionary = NO_RANGED:
	set(v):
		_ranged = v
		if _ms >= 0:
			_store.m(_ms, 22, v)


var shots_missed: = 0:
	set(v):
		shots_missed = v
		if _ms >= 0:
			_store.m(_ms, 25, v)
var _static: = false:
	set(v):
		_static = v
		if _ms >= 0:
			_store.m(_ms, 8, v)

var _immovable: = false:
	set(v):
		_immovable = v
		if _ms >= 0:
			_store.mv(_ms, 12, v)


var touch_dmg: = 0.0:
	set(v):
		touch_dmg = v
		if _ms >= 0:
			_store.m(_ms, 10, v)


var b_tide_t: = 0.0
var tide_t: float:
	get:
		return _store.gf(_ms, 16) if _ms >= 0 else b_tide_t
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 16, float(v))
		else:
			b_tide_t = v
var tide_dir: = Vector3.ZERO
var tide_speed: = 0.0


var born: = -1.0:
	set(v):
		born = v
		if _ms >= 0:
			_store.m(_ms, 3, v)
var rage_look: = 0.0
var _touch_wait: = {}


func setup(p_id: String, hp_scale: float, renderer: MobRenderer = null, time_scale: = -1.0, own_sprite: = false) -> void :
	if time_scale < 0.0:
		time_scale = hp_scale
	# [MOD] cap the time-in-round curve only (scale_hp = 1 + t/150 reaches 9.9x at 20 min, and on tower
	# floors scale_time() = 5 s per floor so it is already at 9.9x around floor 267). hp_scale also
	# carries the danger/hell/coop/karma multipliers, so those are kept: the excess time factor is
	# divided out instead of clamping the whole product, and the same cap then bounds contact damage.
	if time_scale > MOD_TIME_SCALE_CAP:
		hp_scale /= time_scale / MOD_TIME_SCALE_CAP
		time_scale = MOD_TIME_SCALE_CAP
		mod_clock_capped += 1
	id = p_id
	# [MOD] mount + effect probe: Enemy.setup() runs for every spawn in every mode, so the file appears
	# a second after a run starts, and is rewritten every 512 spawns with the running counters.
	mod_probe_spawns += 1
	if not mod_probe_done or mod_probe_spawns % 512 == 0:
		mod_probe_done = true
		print("MODPROBE enemy.gd mounted: %s pid=%d spawns=%d clock_capped=%d corpses=%d peak=%d" % [
			MOD_TAG, OS.get_process_id(), mod_probe_spawns, mod_clock_capped, mod_corpses, mod_corpses_peak])
		var mf: = FileAccess.open("user://mod_probe_enemy.txt", FileAccess.WRITE)
		if mf != null:
			mf.store_string("%s\nmonster=%s\nspawns=%d\nclock_capped=%d (%.1f%%)\ncorpses=%d peak=%d\npid=%d\nat=%s\n" % [
				MOD_TAG, p_id, mod_probe_spawns, mod_clock_capped, 100.0 * mod_clock_capped / mod_probe_spawns,
				mod_corpses, mod_corpses_peak, OS.get_process_id(), Time.get_datetime_string_from_system()])
			mf.close()
	def = GameData.MONSTERS[id]
	cc_dr = {}

	_ranged = def.get("ranged", NO_RANGED)
	shots_missed = 0
	_static = bool(def.get("static", false))
	_immovable = bool(def.get("dummy", false))
	touch_dmg = float(def.get("touch", 0.0))
	_touch_wait = {}
	max_hp = def.hp * hp_scale
	hp = max_hp
	speed = def.speed * randf_range(0.9, 1.1)
	damage = def.damage * (1.0 + (time_scale - 1.0) * 0.6) * 1.25
	radius = def.radius
	xp = def.xp
	prop = str(def.get("prop", ""))

	var look_id: = str(def.get("sprite_of", id))
	if not def.has("boss") and prop == "" and not own_sprite and renderer != null and renderer.prepare(look_id):
		_renderer = renderer
		visual = renderer.new_anim(look_id, self)
	else:
		var v: = RoVisual.new()
		add_child(v)

		v.setup(RoAssets.sprite([look_id]), def.color, def.size_px, 0.0)
		if prop != "":
			v.show_through(0.6)
		visual = v
		if def.has("model"):
			_model_look(v, str(def.model), float(def.get("model_h", 1.0)))
	visual.play(RoVisual.MOB_WALK)

	if not _static and prop == "" and not def.has("boss") and not def.get("elite", false):
		kin = MobTraits.OF.get(id, 0)
		if kin != 0:
			MobTraits.dress(self)
	if def.has("boss"):
		is_boss = true
		brain = BossBrain.new(self, def.boss)


		if not def.get("mvp", false) and visual is RoVisual:
			if def.has("look_scale"):
				(visual as RoVisual).scale = Vector3.ONE * float(def.look_scale)
			if def.has("tint"):
				(visual as RoVisual).tint = def.tint
				(visual as RoVisual).sprite.modulate = def.tint
	elif def.get("elite", false) and not _static and prop == "":

		brain = BossBrain.new(self, "elite")
	elif def.get("dummy", false) and def.get("mvp", false):



		is_boss = true
	if def.get("mvp", false):
		_mvp_look()




func _mvp_look() -> void :
	radius *= GameData.MVP_RADIUS
	if visual is RoVisual:
		var v: RoVisual = visual
		v.scale = Vector3.ONE * GameData.MVP_SCALE




		v.sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		v.sprite.render_priority = GameData.MVP_PRIORITY
	var aura: = MvpAura.new()
	aura.setup(GameData.RAIDS.get(id, {}).get("color", def.color), radius)
	add_child(aura)

	if def.has("tint") and visual is RoVisual:
		(visual as RoVisual).tint = def.tint
		(visual as RoVisual).sprite.modulate = def.tint
	if def.get("corrupt_aura", false):
		_corrupt_aura(1.8)


func make_ferocious() -> void :
	make_special("feroz")




func make_special(kind: String) -> void :
	var k: Dictionary = GameData.SPECIAL_KINDS.get(kind, GameData.SPECIAL_KINDS.feroz)
	feroz = true
	special = kind
	max_hp *= float(k.hp)
	hp = max_hp
	damage *= float(k.dmg)
	speed *= float(k.speed)
	xp *= int(GameData.FEROCIOUS.xp)
	_dress(float(k.scale), k.tint, k.glow, TranslationServer.translate(str(k.label)) % TranslationServer.translate(str(def.name)), k.text)
	if kind == "corrupto":
		_corrupt_aura(float(k.scale))

	if brain == null and not is_boss and not kind in GameData.ELITE_BRAIN.no_brain:
		brain = BossBrain.new(self, "elite")



func _corrupt_aura(size: float) -> void :
	var aura: = RebirthAura.new()
	aura.corrupt = true
	aura.scale = Vector3.ONE * size
	add_child(aura)



func make_runner(life: float) -> void :
	special = "runner"
	runner_life = life
	damage = 0.0
	radius *= float(GameData.RUNNER.scale) * 0.8
	_dress(float(GameData.RUNNER.scale), Color(1.0, 0.95, 0.7), Color(1.0, 0.8, 0.2, 0.6), TranslationServer.translate(str(def.name)), GameData.RUNNER.color)


func _dress(size: float, tint: Color, glow_color: Color, title: String, title_color: Color) -> void :
	if visual is RoVisual:
		var v: RoVisual = visual
		v.scale = Vector3.ONE * size
		v.sprite.modulate = tint
	var glow: = Vfx.ground_glow(self, Vector3(0, 0.04, 0), radius * 3.0, Color(glow_color, 0.9))
	var tw: = glow.create_tween().set_loops()
	tw.tween_property(glow, "modulate:a", 0.45, 0.45).set_trans(Tween.TRANS_SINE)
	tw.tween_property(glow, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE)


	var ring: = Vfx._flat(self, Vfx.ring_texture(), Vector3(0, 0.06, 0), radius * 2.4, Color(title_color, 0.95))
	var spin: = ring.create_tween().set_loops()
	spin.tween_property(ring, "rotation:y", TAU, 2.4).as_relative()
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
	p.amount = 10
	p.lifetime = 1.1
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_radius = radius * 1.1
	p.emission_ring_inner_radius = radius * 0.6
	p.emission_ring_height = 0.0
	p.direction = Vector3.UP
	p.spread = 8.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 1.8
	var ramp: = Gradient.new()
	ramp.set_color(0, Color(title_color, 0.0))
	ramp.add_point(0.2, Color(title_color, 1.0))
	ramp.set_color(ramp.get_point_count() - 1, Color(title_color, 0.0))
	p.color_ramp = ramp
	p.position = Vector3(0, 0.2, 0)
	add_child(p)
	var l: = Label3D.new()
	l.text = title
	l.font = World.RO_UI_FONT
	l.font_size = 28
	l.pixel_size = 0.012
	l.outline_size = 8
	l.outline_modulate = Color(0, 0, 0, 0.9)
	l.modulate = title_color
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = 20
	l.outline_render_priority = 19

	var up: = Vector3(0, cos(World.CAMERA_PITCH), - sin(World.CAMERA_PITCH))
	l.position = RoVisual.lift + up * (visual.height() * size + 0.45)
	add_child(l)
	title_label = l




func set_look(k: int) -> void :
	_look_k = clampi(k, 0, MobTraits.LOOK_TINT.size() - 1)
	_show_look()



func set_kyrie(on: bool) -> void :
	if on == _kyrie_on:
		return
	_kyrie_on = on
	_show_look()



func _show_look() -> void :
	if visual is MobAnim:
		visual.look = (_look_k + (4 if _kyrie_on else 0)) * 2.0
	elif visual is RoVisual:
		var v: RoVisual = visual
		v.tint = MobTraits.LOOK_TINT[_look_k] * (Color(0.85, 0.95, 1.25) if _kyrie_on else Color.WHITE)
		v.sprite.modulate = v.tint




func net_special() -> String:
	var extra: = Array(affixes)
	if kyrie > 0.0:
		extra.append("kyrie")

	if has_meta("training_hitter"):
		extra.append("hitter")


	if has_meta("mvp_shadow"):
		extra.append("shadow")
	if has_meta("profane"):
		extra.append("profane")
	return special if extra.is_empty() else "%s|%s" % [special, ",".join(extra)]



func add_title_line(text: String) -> void :
	if text == "":
		return
	for c in get_children():
		if c is Label3D:
			(c as Label3D).text += "\n" + text
			return



func element() -> String:
	if status != "" and GameData.STATUS_ELEMENT.has(status):
		return GameData.STATUS_ELEMENT[status]
	return own_element()




var element_override: = "":
	set(v):
		element_override = v
		if _ms >= 0:
			_store.mv(_ms, 9, v)
func own_element() -> String:
	return element_override if element_override != "" else GameData.monster_element(id)


func set_status(kind: String, duration: float) -> void :
	sleep_hits = 0
	status = kind
	status_time = duration
	_update_tint()






func acid_take(frail: float, by: int, now: float) -> void :
	if acid_until <= now:
		acid_frail = 0.0
		acid_by = 0
	if frail > acid_frail:
		acid_frail = frail
		acid_by = by




func _model_look(v: RoVisual, model: String, h: float) -> void :
	var path: = RoAssets.model_path(model)
	if path == "":
		return

	var pivot: = Node3D.new()
	v.add_child(pivot)
	var m: = (load(path) as PackedScene).instantiate() as Node3D
	pivot.add_child(m)
	Altars._fit_height(m, h)
	v.sprite.visible = false
	var tw: = pivot.create_tween().set_loops()
	tw.tween_property(pivot, "rotation:y", TAU, 6.0).from(0.0)




func shrink(seconds: float) -> void :
	if visual is MobAnim:
		visual.shrink = seconds


func clear_status() -> void :
	status_cd_kind = status
	status = ""
	status_time = 0.0
	status_cd = GameData.STATUS_RESIST_TIME
	_update_tint()




func _update_tint() -> void :
	var t: = 0.0
	match status:
		"freeze":
			t = 1.0
		"stone":
			t = 2.0
		"sleep":
			t = 3.0
	if t == 0.0 and burn_time > 0.0:
		t = 6.0
	elif t == 0.0 and poison_time > 0.0:

		t = 5.0 + 0.45 * clampf(float(poison_stacks) / float(GameData.POISON_MAX_STACKS), 0.0, 1.0)
	elif t == 0.0 and blood_stacks > 0:
		t = 7.0

	if t == 0.0 and rage_look > 0.0:
		t = 8.0 + minf(0.99, rage_look)
	if visual is MobAnim:
		visual.tint = t
		visual.speed_scale = 0.0 if status in ["freeze", "stone"] else 1.0
	elif visual is RoVisual:
		visual.speed_scale = 0.0 if status in ["freeze", "stone"] else 1.0





func rage_dmg(world: World) -> float:
	if born < 0.0:
		return 1.0
	return 1.0 + GameData.HORDE_AGE_DMG * maxf(0.0, rage_past())






var b_rage_t: = 0.0
var rage_t: float:
	get:
		return _store.gf(_ms, 9) if _ms >= 0 else b_rage_t
	set(v):
		if _ms >= 0:
			_store.sf(_ms, 9, float(v))
		else:
			b_rage_t = v

func rage_past() -> float:
	return rage_t - GameData.HORDE_AGE_FROM




func _rage_show(past: float, world: World) -> void :
	var k: = floorf(minf(1.0, past / GameData.HORDE_AGE_TINT) * 20.0) / 20.0
	if k == rage_look:
		return
	rage_look = k
	_update_tint()
	if k >= 0.25 and world.arcade != null:
		world.arcade.rage_seen(world)








func frame(delta: float, world: World, hx: float, hz: float, far2: float, lost2: float, party: bool) -> void :
	var ep: = position
	var d2: = (ep.x - hx) * (ep.x - hx) + (ep.z - hz) * (ep.z - hz)

	if born >= 0.0 and world.time >= born:
		var near2: = GameData.HORDE_AGE_NEAR * GameData.HORDE_AGE_NEAR
		if not world.horde_calm and (d2 <= near2 or (party and not world._far_from_party(ep, near2))):
			rage_t += delta



	if is_boss and not summoned and prop == "" and not bool(def.get("mvp", false)):
		if d2 > lost2 and ( not party or world._far_from_party(ep, lost2)):
			far_t += delta
			if far_t > GameData.RECYCLE_AFTER * 2.0:
				far_t = 0.0
				var home: = world._offscreen_point()
				if home != Vector3.INF:
					position = Vector3(home.x, world.map.height_at(home), home.z)
					knock = Vector3.ZERO
					world._grid_fresh = false
		else:
			far_t = 0.0
	if not is_boss and d2 > far2 and ( not party or world._far_from_party(ep, far2)):
		if d2 > lost2 and not feroz and not summoned and prop == "" and ( not party or world._far_from_party(ep, lost2)):
			far_t += delta
			if far_t > GameData.RECYCLE_AFTER:
				_recycle(world)
		else:
			far_t = 0.0
		far_dt += delta
		if far_skip:
			far_skip = false
			return
		far_skip = true
		tick(far_dt, world)
		far_dt = 0.0
		return
	if far_dt > 0.0:

		delta += far_dt
		far_dt = 0.0
		far_skip = false
	tick(delta, world)




func _recycle(world: World) -> void :
	far_t = 0.0
	var back: = world._offscreen_point()
	if back != Vector3.INF:
		position = Vector3(back.x, world.map.height_at(back), back.z)
		knock = Vector3.ZERO
		world._grid_fresh = false


func tick(delta: float, world: World) -> void :
	if _immovable:

		knock = Vector3.ZERO



	if born >= 0.0 and rage_past() >= (GameData.HORDE_AGE_SURE - 1.0) / GameData.HORDE_AGE_DMG:
		knock = Vector3.ZERO
		if status != "":
			clear_status()
	hit_cd -= delta
	slow_time -= delta
	snare_time -= delta
	blind_time -= delta
	attack_anim -= delta
	status_cd -= delta

	if touch_dmg > 0.0:
		_touch_heroes(delta, world)
	if has_meta("training_hit"):
		_training_hits(delta, world)


	if charmed and (world.clock >= charm_until or not world.hero_valid(get_meta("charm_by", null))):
		World.Encore.uncharm(self)
	if status != "":


		if brain != null and not is_boss:
			brain.break_off()
		status_time -= delta
		if status_time <= 0.0:
			clear_status()
		else:
			if kin_on != 0:
				world.traits.broken(self)
			knock = knock.move_toward(Vector3.ZERO, delta * 30.0)
			if knock.length_squared() > 0.0:
				position = world.map.step(position, knock * delta)
			return
	if _static:

		return


	if tide_t > 0.0:
		tide_t -= delta

		if tide_t <= 0.0 and kyrie > 0.0:
			kyrie = 0.0
			set_kyrie(false)
		position = world.map.step(position, tide_dir * tide_speed * delta)
		visual.face(tide_dir)
		visual.play(RoVisual.MOB_WALK)
		return
	if special == "runner":
		if runner_calm:
			visual.play(RoVisual.MOB_IDLE)
			return
		_run_away(delta, world)
		return
	if world.morroc_fight and world.morroc.dazes(self):
		_look_around(delta, world)
		return


	if charmed:
		World.Encore.charm_tick(world, self)


		if charmed and (target == null or not is_instance_valid(target)):
			if attack_anim <= 0.0:
				visual.play(RoVisual.MOB_IDLE)
			return

	var player: Player = world.player if world.heroes.size() <= 1 else _hero(world, delta)
	if player == null:

		if attack_anim <= 0.0:
			visual.play(RoVisual.MOB_IDLE)
		return
	var goal: Node3D = player if target == null or not is_instance_valid(target) else target
	var to_player: = goal.position - position
	to_player.y = 0
	var dist: = to_player.length()
	hold -= delta
	var controlled: = (brain != null and brain.tick(delta, world)) or hold > 0.0

	var here: = position



	var turn: = _phase == world.frame_parity


	if kin != 0:
		kin_t -= delta
		if summoned or goal != player:

			if kin_on != 0:
				world.traits.broken(self)
			MobTraits.plain(self)
		elif kin_on != 0 or kin_t <= 0.0:
			if controlled:
				if kin_on != 0:
					world.traits.broken(self)
			elif world.traits.think(self, delta, world, player, to_player, dist):
				return
	var move: = Vector3.ZERO
	if not controlled:
		var spd: = speed * (0.45 if slow_time > 0.0 else 1.0)

		if world.arcade != null and not is_boss:
			spd *= world.arcade.rush





		if not is_boss and (world.endless_over <= 0 if world.tower == null and not world.horde else world.frenzy):
			spd = minf(spd, player.move_speed * GameData.FRENZY_MOB_SPEED)
		if mvp_pace > 0.0:
			spd = minf(spd, maxf(mvp_pace, player.move_speed * GameData.MVP_SPEED_MAX))

		var outrun: = false
		if born >= 0.0:
			var past: = rage_past()
			if past > 0.0:
				spd *= minf(GameData.HORDE_AGE_SPEED_MAX, 1.0 + GameData.HORDE_AGE_SPEED * past)

				if past >= (GameData.HORDE_AGE_SURE - 1.0) / GameData.HORDE_AGE_DMG:
					spd = maxf(spd, player.move_speed * GameData.HORDE_AGE_OUTRUN)
					outrun = true
				if turn:
					_rage_show(past, world)



		spd = minf(spd, GameData.MOB_SPEED_MAX)




		if not is_boss and not outrun and player != null:
			spd = minf(spd, player.move_speed * GameData.MOB_HERO_SPEED_MAX)



		if not is_boss and world.hell_late.eyes.haste > 1.0:
			spd *= world.hell_late.eyes.haste
		if dist > 0.01:
			move = to_player / dist * spd
			if goal == player and not _ghost and _unstick <= 0.0:
				if turn:
					_flow = world.flow_of(player).direction(here)
				if _flow != Vector3.ZERO:
					move = _flow * spd
			if _weave != 0.0:

				move += Vector3( - move.z, 0.0, move.x) * (sin(world.clock * MobTraits.WEAVE_RATE + _weave) * MobTraits.WEAVE)


		var rng: Dictionary = _ranged
		if not rng.is_empty() and dist < float(rng.range) * 0.7 and shots_missed < GameData.RANGED_MISS_WALK:
			move = Vector3.ZERO
		if turn:
			_push = world.mob_grid.push_of(self, here.x, here.z, radius)


		var sep: = _push * 2.2
		if move != Vector3.ZERO:
			var fwd: = move.normalized()
			var back: = sep.dot(fwd)
			if back < 0.0:
				sep -= fwd * back * GameData.SEP_BACK_CUT
		move += sep.limit_length(spd * GameData.SEP_MAX_SHARE + 0.5)



	if snare_time > 0.0 or _rooted:
		move = Vector3.ZERO
		if snare_time > 0.0:
			knock = Vector3.ZERO
	if not _ghost and not is_boss:
		_check_stuck(delta, world, here, move, dist)
	move += knock
	knock = knock.move_toward(Vector3.ZERO, delta * 30.0)
	if move.length_squared() > 0.0:
		if _ghost or _unstick > 0.0:


			here.x += move.x * delta
			here.z += move.z * delta
			if turn:
				_float_y = world.map.height_at(here)
			here.y = lerpf(here.y, _float_y, minf(1.0, delta * 8.0))
		else:
			here = world.map.step(here, move * delta)
		position = here

	if dist > 0.01 and (turn or attack_anim > 0.0):
		visual.face(to_player)


	if attack_anim <= 0.0 and (visual.base_action != RoVisual.MOB_WALK or visual._done):
		visual.play(RoVisual.MOB_WALK)
	var ranged: Dictionary = _ranged



	if not ranged.is_empty() and not controlled and not charmed and not (world.morroc_fight and world.morroc.walled(self)):
		shoot_cd -= delta
		if shoot_cd <= 0.0 and dist <= float(ranged.range):
			shoot_cd = float(ranged.every) * randf_range(0.85, 1.15)
			attack_anim = 0.5
			visual.play(RoVisual.MOB_ATTACK, false, true)
			world.play_mob_sound(id, "attack")
			world.enemy_attack(self, ranged)
	if hit_cd > 0.0:
		return
	_bite(world, goal, player, dist, here)




func _bite(world: World, goal: Node3D, player: Player, dist: float, here: Vector3) -> void :

	var bitten: Node3D = null
	if goal != player or world.heroes.size() <= 1:
		if dist < radius + player.radius:
			bitten = goal
	else:
		for h in world.heroes:
			if not h.downed and not h.choosing and Vector2(h.position.x - here.x, h.position.z - here.z).length() < radius + h.radius:
				bitten = h
				break
	if bitten == null:
		return

	if charmed and bitten is Player:
		return
	hit_cd = 0.9
	attack_anim = 0.5
	visual.play(RoVisual.MOB_ATTACK, false, true)
	world.play_mob_sound(id, "attack")
	if bitten is Player:
		bitten.take_damage(damage * rage_dmg(world), world, self)
		if GameData.SPECIAL_KINDS.get(special, {}).get("hex", false):
			world.hex_player(self, bitten)
	elif bitten is Enemy and charmed:
		World.Encore.charm_bite(world, self, bitten)
	else:
		world.npc_hit(goal)





func _check_stuck(delta: float, world: World, here: Vector3, move: Vector3, dist: float) -> void :
	if _unstick > 0.0:
		_unstick -= delta

		if _unstick <= 0.0 and not world.map.is_walkable(here):
			_unstick = 0.25
		return
	if _stuck_at == Vector3.INF:
		_stuck_at = here
	_stuck_clock += delta
	if move.length_squared() > 0.01 and dist > GameData.STUCK_NEAR and status == "" and hold <= 0.0:
		_stuck_want += delta
	if _stuck_clock < GameData.STUCK_WINDOW:
		return
	var moved: = Vector2(here.x - _stuck_at.x, here.z - _stuck_at.z).length()
	if _stuck_want >= _stuck_clock * 0.8 and moved < GameData.STUCK_MOVE:
		_stuck_n += 1
	else:
		_stuck_n = 0
	_stuck_at = here
	_stuck_clock = 0.0
	_stuck_want = 0.0

	if _stuck_n >= GameData.STUCK_WINDOWS and not GameData.has_meta("stuck_off"):
		_stuck_n = 0
		_unstick = GameData.STUCK_GHOST
		_float_y = here.y






func _touch_heroes(delta: float, world: World) -> void :
	var reach: = radius * float(get_meta("big", 1.0))
	for h in world.heroes:
		var key: = h.get_instance_id()
		var wait: = maxf(0.0, float(_touch_wait.get(key, 0.0)) - delta)
		_touch_wait[key] = wait
		if wait > 0.0 or h.downed or h.choosing or h.hp <= 0.0:
			continue
		if Vector2(h.position.x - position.x, h.position.z - position.z).length() >= reach + h.radius:
			continue
		_touch_wait[key] = GameData.TOUCH_EVERY
		h.take_damage(touch_dmg, world, self)






var _train_wait: = 0.0
func _training_hits(delta: float, world: World) -> void :
	_train_wait -= delta
	if _train_wait > 0.0:
		return
	_train_wait = World.TRAINING_HIT_EVERY
	var struck: = false
	for h in world.heroes:
		if h.downed or h.choosing or h.hp <= 0.0:
			continue
		if Vector2(h.position.x - position.x, h.position.z - position.z).length() > World.TRAINING_HIT_REACH + h.radius:
			continue
		h.take_damage(float(get_meta("training_hit")), world, self)
		struck = true
	if struck:
		visual.flash()



func taunt(p: Player, until: float, vuln: float) -> void :
	taunt_by = p
	taunt_until = maxf(taunt_until, until)
	taunt_vuln = vuln
	hero_target = p
	_flow = Vector3.ZERO



func taunter(world: World) -> Player:
	return taunt_by if world.clock < taunt_until and world.targetable(taunt_by) else null




func _hero(world: World, delta: float) -> Player:
	if world.heroes.size() <= 1:
		return world.player
	var taunted: = taunter(world)
	if taunted != null:
		hero_target = taunted
		return taunted
	_retarget -= delta
	if _retarget > 0.0 and world.targetable(hero_target):
		return hero_target
	_retarget = RETARGET * randf_range(0.8, 1.2)
	var best: = world.nearest_hero(position)
	if best != hero_target and (best == null or not world.targetable(hero_target)\
	or position.distance_squared_to(best.position) < 0.5625 * position.distance_squared_to(hero_target.position)):
		hero_target = best
		_flow = Vector3.ZERO
	return hero_target





func _run_away(delta: float, world: World) -> void :
	var p: = world.nearest_hero(position) if world.heroes.size() > 1 else world.player
	if p == null:
		p = world.player
	var away: = (position - p.position) * Vector3(1, 0, 1)
	var dist: = away.length()
	away = away / dist if dist > 0.01 else Vector3(1, 0, 0)
	_flee_t -= delta
	if _flee_t <= 0.0 or _flee == Vector3.ZERO:
		_flee_t = 0.35
		var best: = - INF
		for i in 16:
			var a: = TAU * i / 16.0
			var d: = Vector3(cos(a), 0, sin(a))
			var score: = d.dot(away) * (1.0 if dist < 14.0 else 0.3) + randf() * 0.25

			var open: = 0
			for step in [1.0, 2.2, 3.6]:
				if world.map.is_walkable(position + d * step):
					open += 1
			if open < 3:
				score -= 2.0 + (3 - open)

			score += d.dot(_flee) * 0.35
			if score > best:
				best = score
				_flee = d
	var spd: = speed * (0.45 if slow_time > 0.0 else 1.0)
	var before: = position
	var move: = _flee * spd + knock
	knock = knock.move_toward(Vector3.ZERO, delta * 30.0)
	position = world.map.step(position, move * delta)

	if (position - before).length() < spd * delta * 0.3:
		_stuck_t += delta
		if _stuck_t > 0.2:
			_stuck_t = 0.0
			_flee_t = 0.0
			_flee = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
	else:
		_stuck_t = 0.0
	visual.face(_flee)
	if attack_anim <= 0.0:
		visual.play(RoVisual.MOB_WALK)




func _look_around(delta: float, world: World) -> void :
	knock = knock.move_toward(Vector3.ZERO, delta * 30.0)
	if knock.length_squared() > 0.0:
		position = world.map.step(position, knock * delta)
	_gaze_t -= delta
	if _gaze_t <= 0.0:
		_gaze_t = randf_range(0.8, 2.4)
		var a: = randf() * TAU
		_gaze = Vector3(cos(a), 0, sin(a))
		visual.face(_gaze)
	if attack_anim <= 0.0:
		visual.play(RoVisual.MOB_IDLE)


func hurt(amount: float, push: Vector3) -> void :
	hp -= amount
	shove(push)
	visual.flash()



func shove(push: Vector3) -> void :

	if brain != null and not is_boss and push.length_squared() >= GameData.ELITE_BRAIN_KNOCK2:
		brain.break_off()

	if not is_boss and not _immovable and not has_meta("steady"):
		var k: Dictionary = GameData.SPECIAL_KINDS.get(special, NO_RANGED) if special != "" else NO_RANGED
		var shoved: = push * (0.0 if k.get("no_knock", false) else (float(GameData.FEROCIOUS.knock) if feroz else 1.0)) * knock_k

		knock = (knock + shoved).limit_length(maxf(maxf(GameData.KNOCK_MIN_CAP, shoved.length() * GameData.KNOCK_STACK), knock.length() if shoved == Vector3.ZERO else 0.0))


func die() -> void :
	dead = true


	status = ""
	status_time = 0.0
	_update_tint()


	# [MOD] mod-v27 (PATCH_SYSTEM §33): counted whatever the knob says, then the vanish gate. Freeing here is
	# the shipped `banish_enemy()` behaviour (main.gd:7103 does enemies.erase + mob_grid.gone + queue_free),
	# and queue_free is deferred to the end of the frame, so the ~260 lines of World._kill that still read
	# e.position / e.id / e.xp after this call all still see a live object. _exit_tree untracks the visual.
	if not mod_corpse_counted:
		mod_corpse_counted = true
		mod_corpses += 1
		mod_corpses_peak = maxi(mod_corpses_peak, mod_corpses)
	if MOD_NO_DEATH_ANIM and (not is_boss or MOD_NO_DEATH_ANIM_BOSS):
		queue_free()
		return
	if not visual.finished.is_connected(_fade_out):
		visual.finished.connect(_fade_out, CONNECT_ONE_SHOT)
	visual.play(RoVisual.MOB_DEAD, false, true)



	if is_inside_tree() and not has_meta("death_timer"):
		set_meta("death_timer", true)
		get_tree().create_timer(4.0, false).timeout.connect(queue_free)


func _fade_out() -> void :
	var tw: = create_tween()
	if visual is RoVisual:
		tw.tween_property(visual.sprite, "modulate:a", 0.0, 0.3)
	else:
		tw.tween_property(visual, "alpha", 0.0, 0.3)
	tw.tween_callback(queue_free)


func _exit_tree() -> void :
	# [MOD] mod-v27: the corpse leaves the counter when the tree does (the flag is the once-only guard).
	if mod_corpse_counted:
		mod_corpse_counted = false
		mod_corpses -= 1

	if is_queued_for_deletion() and _ms >= 0:
		_store.remove(_ms)
		_ms = -1
	else:
		_store_out()
	if _renderer != null:
		_renderer.untrack(str(def.get("sprite_of", id)), visual, not is_queued_for_deletion())
		_renderer = null
