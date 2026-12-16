extends RefCounted



















const REWORK: = {

	"magnum_break": {
		"look": {"fx": "4iq_thirdflamebomb/thirdflamebomb/thirdflamebomb", "fx_size": 1.2, "color": Color(1.0, 0.45, 0.15)}, 
		"show": [
			{"fx": "4iq_thirdflamebomb/thirdflamebomb_bottom/thirdflamebomb_bottom", "at": "hero", "size": 1.3}, 
			{"fx": "tetravortex/tetra_01_fire_explosion/tetra_01_fire_expn", "at": "hero", "size": 1.0, "delay": 0.1}, 
			{"quake": Color(1.0, 0.4, 0.1), "r": 3.4, "at": "hero"}, 
			{"circle": "mvp_hexa", "color": Color(1.0, 0.5, 0.2, 0.9), "r": 3.4, "t": 1.0, "at": "hero"}, 
			{"shake": 0.22}]}, 

	"cold_bolt": {
		"look": {"bolt_tex": "bolt_ice", "bolt_blend": "add", "bolt_axis": Vector2(0, -1), "bolt_scale": 0.5, "bolt_stretch": 1.35, 
			"color": Color(0.45, 0.75, 1.0)}, 
		"show": [
			{"fx": "elemental_buster/elemental_buster/elemental_buster_water_bottom/elemental_buster_water_bottom", "at": "foe", "size": 0.9}, 
			{"fx": "elemental_buster/elemental_buster_hit/elemental_buster_water_hit/elemental_buster_water_hit", "at": "foe", "size": 0.9, "delay": 0.25}]}, 

	"arrow_shower": {
		"look": {"bolt_tex": "druid_feather", "bolt_scale": 0.9, "color": Color(1.0, 0.93, 0.7)}, 
		"show": [
			{"fx": "c_spot_light/spotlight", "at": "foe", "size": 1.4}, 
			{"circle": "mvp_rune", "color": Color(1.0, 0.88, 0.5, 0.9), "r": 3.2, "t": 1.3, "at": "foe"}, 
			{"column": Color(1.0, 0.92, 0.6), "at": "foe"}]}, 

	"steal": {"every": 2, "echo": "sonic_blow", "echo_lv": 3, 
		"look": {"fx": "shinkiro_shiranui/ss_kagegissen/new_kagegissen_hit/new_kagegissen_hit"}, 
		"show": [
			{"fx": "shinkiro_shiranui/ss_ankokuryuuakumu/ankokuryuuakumu_00/ankokuryuuakumu_00", "at": "foe", "size": 0.9}, 
			{"fx": "shinkiro_shiranui/ss_kagegissen/new_kagegissen_moon_bottom/new_kagegissen_moon_bottom", "at": "foe", "size": 1.2}, 
			{"burst": Color(0.45, 0.2, 0.7), "r": 2.2, "at": "foe"}]}, 

	"ruwach": {
		"look": {"raw_frames": true, "tint": Color(1.0, 0.6, 0.75), "color": Color(1.0, 0.5, 0.65)}, 
		"show": [
			{"fx": "soul_curse/soul_curse", "at": "hero", "size": 1.2, "follow": true}, 
			{"ring": Color(1.0, 0.45, 0.6), "r": 3.0, "at": "hero"}, 
			{"circle": "mvp_rune", "color": Color(1.0, 0.45, 0.6, 0.8), "r": 2.6, "t": 1.0, "at": "hero"}]}, 

	"cart_revolution": {
		"look": {"fx": "mineffect/new_axetornado/new_axetornado/new_axetornado", "fx_size": 1.1, "color": Color(1.0, 0.5, 0.2), "burn_chance": 0.6}, 
		"show": [
			{"fx": "mineffect/new_axetornado/new_axetornado_bottom/new_axetornado_bottom", "at": "hero", "size": 1.1}, 
			{"fx": "blast_forge/blast_forge/blast_forge_bottom", "at": "hero", "size": 1.0, "delay": 0.2}, 
			{"fx": "soul_ascetic/soa_exorcism_of_malicious_soul/exorcism_of_malicuous_soul", "at": "hero", "size": 1.0, "delay": 0.3}, 
			{"shake": 0.15}]}, 


	"flying_kick": {
		"look": {"color": Color(1.0, 0.55, 0.15), "knock": 0.0}, 
		"show": [
			{"fx": "new_ignitionbreak/new_ignitionbreak_cast/new_ignitionbreak_cast", "at": "hero", "size": 0.9, "follow": true}, 
			{"fx": "new_ignitionbreak/new_ignitionbreak/new_ignitionbreak", "at": "hero", "size": 1.0, "delay": 0.35}, 
			{"fx": "soul_ascetic/soa_exorcism_of_malicious_soul/exorcism_of_malicuous_soul", "at": "hero", "size": 0.9, "delay": 0.35}, 
			{"fx": "new_ignitionbreak/new_ignitionbreak_bottom/new_ignitionbreak_bottom", "at": "hero", "size": 1.0, "delay": 0.35}, 
			{"shake": 0.2, "delay": 0.35}]}, 

	"throw_huuma": {
		"look": {"trail_tint": Color(1.0, 0.3, 0.3), "color": Color(1.0, 0.35, 0.3), "sprite_scale": 2.8, "flair": {"ring": 3.0}, 
			"hit_fx": "4iq_thirdflamebomb/thirdflamebomb/thirdflamebomb"}, 
		"show": [
			{"fx": "c_swirling_flame/vortexf", "at": "hero", "size": 0.8, "follow": true}]}, 

	"spread_attack": {
		"look": {"hit_sprite": "fx_kaensin", "fx": "tetravortex/tetra_01_fire_explosion/tetra_01_fire_expn", "color": Color(1.0, 0.5, 0.2)}, 
		"show": [
			{"fx": "mineffect/new_cart_cannon/new_cart_cannon_cast/new_cart_cannon_cast", "at": "hero", "size": 0.8, "follow": true}, 
			{"fx": "4iq_thirdflamebomb/thirdflamebomb_bottom/thirdflamebomb_bottom", "at": "foe", "size": 1.0}]}, 

	"catnip_meteor": {
		"look": {"fx": "efst_gold_shower/coin2", "color": Color(1.0, 0.85, 0.3)}, 
		"show": [
			{"fx": "c_spot_light/spotlight", "at": "foe", "size": 1.4}, 
			{"fx": "soul_ascetic/soa_exorcism_of_malicious_soul/exorcism_of_malicuous_soul", "at": "foe", "size": 1.1, "delay": 0.3}, 
			{"circle": "mvp_rune", "color": Color(1.0, 0.82, 0.3, 0.9), "r": 3.0, "t": 1.2, "at": "foe"}]}, 

	"flicking_tornado": {
		"look": {"color": Color(1.0, 0.5, 0.2)}, 
		"show": [
			{"fx": "new_tornadostorm/new_tornadostorm_bottom/new_tornadostorm_bottom", "at": "foe", "size": 1.1}, 
			{"fx": "c_swirling_flame/vortexf", "at": "foe", "size": 1.2, "delay": 0.1}, 
			{"fx": "soul_ascetic/soa_exorcism_of_malicious_soul/exorcism_of_malicuous_soul", "at": "foe", "size": 1.0, "delay": 0.3}]}, 
}


static func base(id: String) -> String:
	return id.trim_suffix("_x")



static func look(id: String, s: Dictionary) -> Dictionary:
	var r: Dictionary = REWORK.get(base(id), {})
	if not r.has("look"):
		return s
	var out: = s.duplicate()
	out.merge(r.look, true)
	return out



static func after_cast(world: World, p: Player, id: String) -> void :
	var b: = base(id)
	var r: Dictionary = REWORK.get(b, {})
	if r.is_empty():
		return
	_show(world, p, b, id)
	if not r.has("echo"):
		return
	var key: = "rework_" + b
	var n: = int(p.uniq.get(key, 0)) + 1
	p.uniq[key] = n
	if n % int(r.every) != 0:
		return
	var echo: = str(r.echo)
	var lv: = maxi(int(r.get("echo_lv", 1)), _level_of(p, echo))

	world.get_tree().create_timer(0.06, false).timeout.connect(Callable(p, "rework_echo").bind(world, echo, lv))



static func echo_now(world: World, p: Player, echo: String, lv: int) -> void :
	if p.downed or not world.running:
		return
	var tag_was: String = world.damage_tag
	var by_was = world.damage_by
	Skills.cast(world, p, echo, lv, "proc:" + echo)
	world.damage_tag = tag_was
	world.damage_by = by_was


static func _show(world: World, p: Player, b: String, id: String) -> void :
	if Vfx.hidden():
		return
	var reach: = maxf(6.0, GameData.skill_value(id, "range", _level_of(p, b)) * p.area_mult)
	var foe: = world.nearest_enemy(p.position, reach)
	var at: Vector3 = foe.position if foe != null else p.position
	var layers: Array = REWORK[b].get("show", [])
	for i in layers.size():
		var d: = float((layers[i] as Dictionary).get("delay", 0.0))
		if d > 0.0:
			world.get_tree().create_timer(d, false).timeout.connect(Callable(p, "rework_show").bind(world, b, i, at))
		else:
			show_layer(world, p, b, i, at)


static func show_layer(world: World, p: Player, b: String, i: int, foe_at: Vector3) -> void :
	var layers: Array = REWORK.get(b, {}).get("show", [])
	if not world.running or i >= layers.size():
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



static func _level_of(p: Player, id: String) -> int:
	if p.skills.has(id + "_x"):
		return GameData.MAX_SKILL_LEVEL
	if p.skills.has(id):
		return mini(GameData.MAX_SKILL_LEVEL, int(p.skills[id].level))
	return 0
