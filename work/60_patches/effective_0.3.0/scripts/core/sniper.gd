extends RefCounted








const BLITZ_SKILL: = 0.5

const SHARP_FOCUS: = 2.5



const STACK_MAX: = 10
const STACK_TIME: = 6.0
const STACK_DMG: = 0.08
const TRAPS: = ["land_mine", "land_mine_x", "ankle_snare", "ankle_snare_x", "sandman", "sandman_x"]
const COLOR: = Color(0.95, 0.75, 0.4)

static var on: = true



static func blitz_amp(amp: float) -> float:
	return 1.0 + BLITZ_SKILL * maxf(0.0, amp - 1.0) if on else 1.0



static func sharp(world: World) -> bool:
	return on and world.damage_tag in ["sharp_shooting", "sharp_shooting_x"]





const REPEAT: = 0.6


static func dives(targets: Array, n: int) -> Array:
	var out: = targets.slice(0, n)
	if on and not out.is_empty():
		var first: = out.size()
		while out.size() < n:
			out.append(out[out.size() - first])
	return out




static func trap_prey(world: World, p: Player, reach: float) -> Enemy:
	if not on or p.class_id != "archer":
		return null
	var e: = Skills.strongest(world, p.position, reach)
	return e if e != null and (e.is_boss or bool(e.def.get("elite", false))) else null





static func corner(world: World, p: Player, e: Enemy) -> void :
	if not on or e.dead or e.prop != "" or not GameData.sniper_trapper(p):
		return
	var all: Dictionary = e.get_meta("cornered", {})
	var was: = stacks(world, p, e)
	var n: = mini(STACK_MAX, was + 1)
	all[p.get_instance_id()] = [n, world.clock + STACK_TIME]
	e.set_meta("cornered", all)
	if n == STACK_MAX and was < STACK_MAX and (e.is_boss or bool(e.def.get("elite", false))):
		Vfx.ring(world.fx_root, e.position + Vector3(0, 0.3, 0), e.radius + 1.0, COLOR, 0.35)
		world.side_word(e, TranslationServer.translate("¡Acorralado!"), COLOR)


static func stacks(world: World, p: Player, e: Enemy) -> int:
	if not e.has_meta("cornered"):
		return 0
	var s = (e.get_meta("cornered") as Dictionary).get(p.get_instance_id())
	return int(s[0]) if s != null and float(s[1]) > world.clock else 0




static func corner_mult(world: World, p: Player, e: Enemy, tag: String) -> float:
	if not on or p == null or not tag in TRAPS:
		return 1.0
	return 1.0 + STACK_DMG * stacks(world, p, e)




static func rearms(t: Dictionary) -> bool:
	if t.get("rearm", false):
		return true
	return on and not t.get("rearmed", false) and not t.sk.has("snare") and GameData.sniper_trapper(t.get("by"))
