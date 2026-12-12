extends SceneTree

# v36 crowd-capped altar filter: replays the Temple.draw() base roll (Tier 0/3 pools, bucket weights, the
# same base sim.gd measures) with and without the Altars.spawn() filter that drops positive-"spawn" altars
# (thor/freyr/eir) while the crowd is at MOD_ALTAR_SPAWN_CROWD_AT of cap.
# Data: altars_data.gd, extracted verbatim from the live effective_<ver> tree by mk_probe.py.

const N := 200000

func pool(altars: Dictionary, tier: int) -> Array:
	var ids: Array = []
	for id in altars:
		var d: Dictionary = altars[id]
		if d.has("npc") or d.has("karma") or int(d.get("temple", 0)) > tier:
			continue
		ids.append(str(id))
	return ids

func roll(ids: Array, altars: Dictionary, w: Dictionary, skip: Array, n: int) -> Dictionary:
	var hits := {}
	for i in n:
		var total := 0.0
		for id in ids:
			if skip.has(id):
				continue
			total += float(w.get(id, altars[id].get("w", 1.0)))
		var r := randf() * total
		var pick := ""
		for id in ids:
			if skip.has(id):
				continue
			r -= float(w.get(id, altars[id].get("w", 1.0)))
			if r <= 0.0:
				pick = id
				break
		if pick == "":
			pick = ids[0]
		hits[pick] = int(hits.get(pick, 0)) + 1
	return hits

func _init():
	randomize()
	var d = load("res://altars_data.gd").new()
	var altars: Dictionary = d.ALTARS
	var w: Dictionary = load("res://probe_util.gd").weights(d)  # {id: base weight} via the game's mod_altar_weight()
	var crowd_at: float = d.MOD_ALTAR_SPAWN_CROWD_AT
	for tier in [0, 3]:
		var ids: Array = pool(altars, tier)
		var spawn_ids: Array = ids.filter(func(id): return float(altars[id].get("mods", {}).get("spawn", 0.0)) > 0.0)
		var base = roll(ids, altars, w, [], N)
		var filt = roll(ids, altars, w, spawn_ids, N)
		print("")
		print("== temple tier %d: pool %d  %s" % [tier, ids.size(), ids])
		print("   spawn-increasing (filtered while crowd >= %d%% of cap): %s" % [int(crowd_at * 100), spawn_ids])
		print("%-10s %8s %8s" % ["altar", "free%", "capped%"])
		for id in ids:
			print("%-10s %7.2f  %7.2f" % [id, 100.0 * int(base.get(id, 0)) / N, 100.0 * int(filt.get(id, 0)) / N])
		var ok: bool = true
		for id in spawn_ids:
			if int(filt.get(id, 0)) != 0:
				ok = false
		print("   filter holds (spawn altars 0%% when capped): %s   pool never empty: %s" % [ok, filt.size() > 0])
	quit()
