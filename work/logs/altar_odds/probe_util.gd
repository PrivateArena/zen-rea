extends RefCounted

# Shared view for the altar sims. The old MOD_ALTAR_W const (a map of id -> base weight) is gone: v39 put the
# numbers in MOD_ALTAR_TIER_W behind the bucket lists in MOD_ALTAR_TIER, and GameData.mod_altar_weight(id) is
# the only definition of "base weight" - mk_probe.py cuts it verbatim into altars_data.gd, so the game and the
# probe share it. Every sim reads the weights through this one function instead of naming the const, so a
# future change to the helper cannot leave a sim quietly measuring the table the game no longer runs.
static func weights(d) -> Dictionary:
	var out: Dictionary = {}
	for id in d.ALTARS:
		out[str(id)] = float(d.mod_altar_weight(str(id)))
	return out
