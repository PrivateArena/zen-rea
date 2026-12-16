extends RefCounted









const GAP: = 0.8

const SHOW: = {

	"cross_slash": [
		{"fx": "shinkiro_shiranui/ss_kagegissen/new_kagegissen/new_kagegissen", "at": "hero", "size": 1.3}, 
		{"circle": "mvp_hexa", "color": Color(0.7, 0.45, 1.0, 0.9), "r": 3.6, "t": 0.9, "at": "hero"}, 
		{"fx": "abyss_chaser/abc_abyss_flame/abyss_flame/abyss_flame", "at": "hero", "size": 1.0, "delay": 0.1}, 
		{"shake": 0.15}], 
	"meteor_storm": [
		{"fx": "su_cn_meteor/su_cn_meteor0", "at": "foe", "size": 1.3}, 
		{"fx": "new_dragonbreath/new_dragonbreath_bomb_bottom/new_dragonbreath_bomb_bottom", "at": "foe", "size": 1.0, "delay": 0.5}, 
		{"quake": Color(1.0, 0.45, 0.15), "r": 3.5, "at": "foe", "delay": 0.5}, 
		{"shake": 0.2, "delay": 0.5}], 

	"storm_gust": [
		{"fx": "new_dragonbreath_water/new_dragonbreath_water_bomb_bottom/new_dragonbreath_water_bomb_bottom", "at": "foe", "size": 1.2}, 
		{"fx": "druid/at_glacier_nova/glacier_nova/glacier_nova", "at": "foe", "size": 1.0, "delay": 0.15}, 
		{"circle": "mvp_rune", "color": Color(0.5, 0.8, 1.0, 0.9), "r": 3.8, "t": 1.2, "at": "foe"}], 
	"venom_dust": [
		{"fx": "helltree/hell_dusty/hell_dusty", "at": "foe", "size": 1.1}, 
		{"circle": "mvp_hexa", "color": Color(0.55, 0.85, 0.35, 0.9), "r": 3.0, "t": 1.2, "at": "foe"}], 
	"bash": [
		{"fx": "new_ignitionbreak/new_ignitionbreak_bottom/new_ignitionbreak_bottom", "at": "hero", "size": 0.9}, 
		{"fx": "spirit_handler/sh_chul_ho_battering/chul_ho_battering_hit/chul_ho_battering_hit", "at": "hero", "size": 1.0, "delay": 0.05}, 
		{"ring": Color(1.0, 0.35, 0.3), "r": 3.6, "at": "hero"}, 
		{"shake": 0.15}], 
	"sonic_blow": [
		{"fx": "shinkiro_shiranui/ss_kagegissen/new_kagegissen_hit/new_kagegissen_hit", "at": "hero", "size": 1.1}, 
		{"fx": "abyss_strike/abyss_strike_hit/abyss_strike_hit", "at": "foe", "size": 1.0, "delay": 0.1}, 
		{"burst": Color(0.85, 0.82, 0.75), "r": 2.4, "at": "foe"}], 
	"spear_boomerang": [
		{"fx": "4ig_secondfalth/secondfalth_aura/secondfalth_aura", "at": "hero", "size": 1.0, "follow": true}, 
		{"column": Color(0.9, 0.3, 0.35), "at": "foe"}], 
	"gravitation_field": [
		{"fx": "hyper_novice/hn_ground_gravitation/ground_gravitation_bottom_start", "at": "foe", "size": 1.2}, 
		{"circle": "mvp_hexa", "color": Color(0.65, 0.45, 0.95, 0.9), "r": 4.2, "t": 1.5, "at": "foe"}, 
		{"fx": "from_the_abyss/from_the_abyss_shadowball_die/from_the_abyss_shadowball_die", "at": "foe", "size": 1.2, "delay": 0.3}], 
	"stone_curse": [
		{"fx": "tetravortex/tetra_03_earth_explosion/tetra_03_earth_expn", "at": "foe", "size": 1.0}, 
		{"quake": Color(0.75, 0.65, 0.5), "r": 3.0, "at": "foe"}, 
		{"circle": "mvp_rune", "color": Color(0.8, 0.72, 0.55, 0.9), "r": 3.0, "t": 1.0, "at": "foe"}], 
	"magnum_break": [
		{"fx": "4ig_thirdexorflame/thirdexorflame_aura/thirdexorflame_aura", "at": "hero", "size": 1.0, "follow": true}, 
		{"ring": Color(1.0, 0.55, 0.2), "r": 4.0, "at": "hero"}], 

	"mammonite": [
		{"fx": "efst_gold_shower/coin2", "at": "foe", "size": 1.0}, 
		{"fx": "steal_coin", "at": "foe", "size": 1.2, "delay": 0.1}, 
		{"burst": Color(1.0, 0.85, 0.3), "r": 2.4, "at": "foe"}], 

	"envenom": [
		{"fx": "druid/at_frenzy_fang/frenzy_fang/frenzy_fang", "at": "hero", "size": 1.0}, 
		{"circle": "mvp_hexa", "color": Color(0.5, 0.85, 0.4, 0.9), "r": 3.3, "t": 0.9, "at": "hero"}, 
		{"ring": Color(0.5, 0.9, 0.35), "r": 3.5, "at": "hero"}], 

	"fire_wall": [
		{"fx": "c_swirling_flame/vortexf", "at": "hero", "size": 0.9, "follow": true}, 
		{"fx": "elemental_buster/elemental_buster/elemental_buster_fire_bottom/elemental_buster_fire_bottom", "at": "foe", "size": 1.0}], 

	"fire_bolt": [
		{"fx": "elemental_buster/elemental_buster_hit/elemental_buster_fire_hit/elemental_buster_fire_hit", "at": "foe", "size": 0.9}, 
		{"circle": "mvp_rune", "color": Color(1.0, 0.7, 0.85, 0.9), "r": 2.6, "t": 0.9, "at": "hero"}], 

	"soul_strike": [
		{"fx": "soul_ascetic/soa_soul_gathering/soul_gathering", "at": "hero", "size": 0.8, "follow": true}, 
		{"fx": "from_the_abyss/from_the_abyss_shadowball_die/from_the_abyss_shadowball_die", "at": "foe", "size": 0.9, "delay": 0.2}], 

	"endure": [
		{"fx": "4ig_judge/judge_aura/judge_aura", "at": "hero", "size": 0.9, "follow": true}], 
	"heal": [
		{"fx": "new_secrament/new_secrament_aura/new_secrament_aura", "at": "hero", "size": 1.0, "follow": true}, 
		{"column": Color(0.85, 1.0, 0.85), "at": "hero"}, 
		{"ring": Color(0.55, 1.0, 0.6), "r": 3.2, "at": "hero"}], 
	"sanctuary": [
		{"circle": "mvp_rune", "color": Color(1.0, 0.97, 0.8, 0.9), "r": 4.2, "t": 1.6, "at": "hero"}, 
		{"fx": "spirit_handler/sh_blessing_of_mystical_creatures/blessing_of_mystical_creatures", "at": "hero", "size": 1.0}], 
	"energy_coat": [
		{"fx": "efst_ros_bluespirit/kiaura2", "at": "hero", "size": 1.0, "follow": true}], 
	"lex_aeterna": [
		{"fx": "holyflame/holyflame", "at": "foe", "size": 1.0}, 
		{"column": Color(1.0, 0.95, 0.7), "at": "foe"}], 
	"over_thrust": [
		{"fx": "4ig_firstbrand/firstbrand_aura/firstbrand_aura", "at": "hero", "size": 1.1, "follow": true}, 
		{"ring": Color(1.0, 0.4, 0.2), "r": 3.0, "at": "hero"}, 
		{"shake": 0.1}], 
	"adrenaline_rush": [
		{"fx": "efst_ros_redspirit/kiaura1", "at": "hero", "size": 1.0, "follow": true}], 
	"chemical_protection": [
		{"circle": "mvp_rune", "color": Color(0.6, 0.9, 1.0, 0.9), "r": 3.0, "t": 1.2, "at": "hero"}, 
		{"column": Color(0.6, 0.9, 1.0), "at": "hero"}], 
	"magnificat": [
		{"column": Color(1.0, 0.95, 0.8), "at": "hero"}, 
		{"ring": Color(1.0, 0.9, 0.55), "r": 3.4, "at": "hero"}], 
}




static func after_cast(world: World, p: Player, id: String) -> void :
	var b: = id.trim_suffix("_x")
	if not SHOW.has(b) or Vfx.hidden():
		return
	var key: = "plag_show_" + b
	if world.clock - float(p.uniq.get(key, -99.0)) < GAP:
		return
	p.uniq[key] = world.clock
	var lv: = GameData.MAX_SKILL_LEVEL if p.skills.has(b + "_x") else (int(p.skills[b].level) if p.skills.has(b) else 1)
	var reach: = maxf(6.0, p.sv(id, "range", lv) * p.area_mult)
	var foe: = world.nearest_enemy(p.position, reach)
	var at: Vector3 = foe.position if foe != null else p.position
	var layers: Array = SHOW[b]
	for i in layers.size():
		var d: = float((layers[i] as Dictionary).get("delay", 0.0))
		if d > 0.0:
			world.get_tree().create_timer(d, false).timeout.connect(Callable(p, "plag_show").bind(world, b, i, at))
		else:
			show_layer(world, p, b, i, at)


static func show_layer(world: World, p: Player, b: String, i: int, foe_at: Vector3) -> void :
	var layers: Array = SHOW.get(b, [])
	if not world.running or i >= layers.size() or not is_instance_valid(p):
		return
	var l: Dictionary = layers[i]
	var at: Vector3 = foe_at if str(l.get("at", "hero")) == "foe" else p.position
	var k: = sqrt(p.area_mult)
	if l.has("fx"):
		var follow: Node3D = p if bool(l.get("follow", false)) and str(l.get("at", "hero")) == "hero" else null
		world.spawn_fx(str(l.fx), at, float(l.get("size", 1.0)) * k, 1.0, follow)
	if l.has("circle"):
		Vfx.magic_circle(world.fx_root, at, float(l.get("r", 3.0)) * k, l.color, float(l.get("t", 1.0)), str(l.circle), 1.2)
	if l.has("quake"):
		Vfx.quake(world.fx_root, at, float(l.get("r", 3.0)) * k, l.quake)
	if l.has("burst"):
		Vfx.burst(world.fx_root, at, float(l.get("r", 2.5)) * k, l.burst)
	if l.has("column"):
		Vfx.column(world.fx_root, at, l.column)
	if l.has("ring"):
		Vfx.ring(world.fx_root, at, float(l.get("r", 2.5)) * k, l.ring, 0.5)
	if l.has("shake"):
		world.shake(float(l.shake))
