extends SceneTree
# headless harness: the modded wings block, extracted verbatim from the shipped-and-modded save.gd,
# run against fake storage. gen.sh writes wings_test.gd from this template (edit THIS file, then
# ./run.sh). The extracted blocks are the ones between `static func wings_of_class` and
# `func _restore_lost_wings`, and between `func wing_feathers(` and `func _tower()`.
const GameData = preload("res://fake_gd.gd")

var _storage: = []
var _loadouts: = {}
var _rebirth: = {}


func storage() -> Array:
	return _storage


func loadouts() -> Dictionary:
	return _loadouts


func storage_item(uid: String) -> Dictionary:
	for it in _storage:
		if str(it.get("uid", "")) == uid:
			return it
	return {}


func rebirth_lv(cid: String) -> int:
	return int(_rebirth.get(cid, 0))


func mark_dirty() -> void :
	pass


func flush() -> void :
	pass


# >>> begin extracted from autoload/save.gd (wings_of_class .. wings_give) <<<
@@SAVE_BLOCK_1@@
# >>> begin extracted from autoload/save.gd (wing_feathers .. refine_wings) <<<
@@SAVE_BLOCK_2@@


var _fails: = 0


func ck(what: String, got, want) -> void :
	if str(got) != str(want):
		_fails += 1
		print("  FAIL %-52s got %s  want %s" % [what, got, want])
	else:
		print("  ok   %-52s %s" % [what, got])


func mk(uid: String, cls: String, refine: int) -> Dictionary:
	var it: = {"id": GameData.TOWER_WINGS, "uid": uid, "slots": 0, "refine": refine}
	if cls != "":
		it["cls"] = cls
	return it


func setup() -> void :
	# Thief paid 7 feathers for A and wears it; Warrior paid 3 for B; C is a loose bug-made slots=3 pair
	_storage = [mk("A", "thief", 7), mk("B", "warrior", 3), mk("C", "", 0)]
	_loadouts = {"thief": {"wings": "A"}, "warrior": {"wings": "B"}}
	_rebirth = {"thief": 10, "warrior": 10, "summoner": 4, "archer": 0}


func _init() -> void :
	# --- 1. the shipped lock is gone ---
	setup()
	ck("free swap: thief can wear warrior's pair", wings_of_class(storage_item("B"), "thief"), true)

	# --- 2. feather level rides to the newly assigned pair, nothing is created or spent ---
	ck("thief pool before the swap", wing_feathers("thief"), 3)
	wings_give("thief", "B")
	ck("B now carries thief's 7 levels", storage_item("B").refine, 7)
	ck("B claims the pool of thief", storage_item("B").get("cls", ""), "thief")
	ck("A is back to +0 and unclaimed", storage_item("A").refine, 0)
	ck("A lost its claim", storage_item("A").has("cls"), false)
	ck("thief spent is unchanged (10-7)", wing_feathers("thief"), 3)
	ck("warrior is refunded its 3", wing_feathers("warrior"), 10)
	ck("warrior's own level is gone from B", wings_level("warrior"), 0)

	# --- 3. the level belongs to the class: warrior moves ITS OWN 3 levels from B onto A ---
	setup()
	wings_give("warrior", "A")
	ck("A carries warrior's 3, not thief's 7", storage_item("A").refine, 3)
	ck("A now drains warrior", storage_item("A").get("cls", ""), "warrior")
	ck("B is back to +0", storage_item("B").refine, 0)
	ck("B is unclaimed (sellable/givable)", storage_item("B").has("cls"), false)
	ck("thief refunded its 7", wing_feathers("thief"), 10)
	ck("warrior still spends its 3", wing_feathers("warrior"), 7)

	# --- 4. the cap is the class's own Rebirth count, not the item's ---
	setup()
	_rebirth.summoner = 4
	wings_give("summoner", "A")
	ck("summoner (Rebirth IV) has no level of its own", storage_item("A").refine, 0)
	ck("summoner keeps its 4 unused feathers", wing_feathers("summoner"), 4)
	ck("summoner can now purify the pair it wears", refine_wings("A"), true)
	ck("A is +1 and drains summoner", storage_item("A").refine, 1)
	ck("summoner pool is 3", wing_feathers("summoner"), 3)

	# --- 5. refine pays with the wearer's pool when the pair is unclaimed ---
	setup()
	_storage.append(mk("D", "", 0))
	_loadouts.archer = {"wings": "D"}
	ck("wearer of D is archer", wings_worn_by("D"), "archer")
	ck("pool of an unclaimed worn pair", wings_pool(storage_item("D")), "archer")
	ck("archer has 0 feathers (Rebirth 0) -> no purify", refine_wings("D"), false)
	_rebirth.archer = 2
	ck("archer purifies its own pair", refine_wings("D"), true)
	ck("D is +1", storage_item("D").refine, 1)
	ck("archer pool is now 1", wing_feathers("archer"), 1)
	ck("D claimed by archer", storage_item("D").get("cls", ""), "archer")
	# a loose pair nobody wears must NOT be purifiable on the global pool (the shipped bug)
	_storage.append(mk("E", "", 0))
	ck("loose pair has no pool", wings_pool(storage_item("E")), "")
	ck("nobody wears E -> no purify", refine_wings("E"), false)
	ck("E is still +0", storage_item("E").refine, 0)

	# --- 6. ownership for the re-award gate ---
	setup()
	ck("thief owns its pair", wings_owned_by("thief"), true)
	ck("summoner owns nothing", wings_owned_by("summoner"), false)
	wings_give("summoner", "A")
	ck("summoner now owns the pair it wears", wings_owned_by("summoner"), true)
	ck("thief owns nothing after the hand-over", wings_owned_by("thief"), false)

	print("wings_test: %d failure(s)" % _fails)
	quit(1 if _fails > 0 else 0)
