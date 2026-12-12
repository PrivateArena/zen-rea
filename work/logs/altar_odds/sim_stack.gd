extends SceneTree

# v38 taken-stack arm sim: replays the Temple.draw() base roll (tier pools, bucket weights via
# mod_altar_weight(), no prayers/recent/fit/mark) against the filter predicate shipped in
# core/altars.gd spawn():  _crowd_near_cap() or mod("spawn") >= MOD_ALTAR_SPAWN_STACK_AT.
# A: threshold boundary (which taken stacks arm).  B: roll table tier 0/3, free vs armed.
# C: run replay - 40 min, offer every U(60,90)s (ALTAR_EVERY), tier-0 pool, player takes everything;
#    v36-effective baseline (no stack arm; the crowd arm almost never arms, section 42.6) vs v38.
# The predicate mirrors the shipped one, epsilon included: three 0.3 stacks accumulate as
# 0.8999999999999998, so altars.gd compares against MOD_ALTAR_SPAWN_STACK_AT - 1e-6 (sim part A caught
# the bare ">=" missing the freyr/eir x3 boundary - fixed in the shipped code the same day).
# Data: altars_data.gd, extracted verbatim from effective_0.3.6.1 by mk_probe.py.
# Exit code is non-zero when any check fails.

const N := 200000
const RUNS := 20000
const RUN_SECS := 2400.0
const EPS := 0.000001

var fails: Array = []

func check(cond: bool, msg: String) -> void:
	if not cond:
		fails.append(msg)
		print("   FAIL: " + msg)

func pool(altars: Dictionary, tier: int) -> Array:
	var ids: Array = []
	for id in altars:
		var d: Dictionary = altars[id]
		if d.has("npc") or d.has("karma") or int(d.get("temple", 0)) > tier:
			continue
		ids.append(str(id))
	return ids

func spawn_of(altars: Dictionary, id: String) -> float:
	return float(altars[id].get("mods", {}).get("spawn", 0.0))

func weight(altars: Dictionary, w: Dictionary, id: String) -> float:
	return float(w.get(id, altars[id].get("w", 1.0)))

func roll_one(ids: Array, altars: Dictionary, w: Dictionary, skip: Array) -> String:
	var total := 0.0
	for id in ids:
		if skip.has(id):
			continue
		total += weight(altars, w, id)
	var r := randf() * total
	for id in ids:
		if skip.has(id):
			continue
		r -= weight(altars, w, id)
		if r <= 0.0:
			return str(id)
	return str(ids.back())

func roll(ids: Array, altars: Dictionary, w: Dictionary, skip: Array, n: int) -> Dictionary:
	var hits := {}
	for i in n:
		var pick := roll_one(ids, altars, w, skip)
		hits[pick] = int(hits.get(pick, 0)) + 1
	return hits

func _init():
	randomize()
	var d = load("res://altars_data.gd").new()
	var altars: Dictionary = d.ALTARS
	var w: Dictionary = load("res://probe_util.gd").weights(d)  # {id: base weight} via the game's mod_altar_weight()
	var stack_at: float = d.MOD_ALTAR_SPAWN_STACK_AT
	var crowd_at: float = d.MOD_ALTAR_SPAWN_CROWD_AT

	print("== A. threshold: MOD_ALTAR_SPAWN_STACK_AT = %.2f  (crowd arm MOD_ALTAR_SPAWN_CROWD_AT = %.2f)" % [stack_at, crowd_at])
	var combos := [
		["thor", "thor"],
		["thor", "thor", "thor"],
		["freyr", "freyr"],
		["freyr", "freyr", "freyr"],
		["eir", "eir", "eir"],
		["thor", "thor", "freyr"],
		["thor", "freyr", "eir"],
	]
	for c in combos:
		var s := 0.0
		for id in c:
			s += spawn_of(altars, id)
		print("   %-26s spawn=%.2f  armed=%s" % [str(c), s, s >= stack_at - EPS])
	check(spawn_of(altars, "thor") * 2.0 < stack_at - EPS, "two Thor (%.2f) must NOT arm" % [spawn_of(altars, "thor") * 2.0])
	check(spawn_of(altars, "thor") * 3.0 >= stack_at - EPS, "three Thor (%.2f) must arm" % [spawn_of(altars, "thor") * 3.0])
	check(spawn_of(altars, "freyr") * 3.0 >= stack_at - EPS, "three Freyr/Eir (%.2f raw %.17f) must arm at the boundary" % [spawn_of(altars, "freyr") * 3.0, spawn_of(altars, "freyr") * 3.0])

	for tier in [0, 3]:
		var ids: Array = pool(altars, tier)
		var spawn_ids: Array = ids.filter(func(id): return spawn_of(altars, id) > 0.0)
		var base = roll(ids, altars, w, [], N)
		var filt = roll(ids, altars, w, spawn_ids, N)
		print("")
		print("== B. temple tier %d: pool %d  %s" % [tier, ids.size(), ids])
		print("   spawn-increasing (skipped once the taken stack >= %.2f): %s" % [stack_at, spawn_ids])
		print("   %-10s %8s %8s" % ["altar", "free%", "armed%"])
		for id in ids:
			print("   %-10s %7.2f  %7.2f" % [id, 100.0 * int(base.get(id, 0)) / N, 100.0 * int(filt.get(id, 0)) / N])
		for id in spawn_ids:
			check(int(filt.get(id, 0)) == 0, "tier %d: %s must be 0%% when armed" % [tier, id])
		check(filt.size() == ids.size() - spawn_ids.size(), "tier %d: pool must never empty (%d ids remain)" % [tier, ids.size() - spawn_ids.size()])
		var share_b := 0.0
		var share_f := 0.0
		for id in ids:
			if spawn_ids.has(id):
				continue
			share_b += float(base.get(id, 0))
			share_f += float(filt.get(id, 0))
		print("   reward share: %.2f%% -> %.2f%%  (x%.3f)" % [100.0 * share_b / N, 100.0 * share_f / N, share_f / maxf(share_b, 0.0001)])

	print("")
	print("== C. run replay: %d runs x %.0f min, offer every U(60,90)s, tier-0 pool, player takes everything" % [RUNS, RUN_SECS / 60.0])
	var ids0: Array = pool(altars, 0)
	var spawn_ids0: Array = ids0.filter(func(id): return spawn_of(altars, id) > 0.0)
	print("   tier-0 spawn-increasing ids: %s" % [spawn_ids0])
	var n_armed := 0
	var arm_times: Array = []
	var spawn_takes_v38 := 0
	var spawn_takes_v36 := 0
	var post_spawn_offers := 0
	var max_spawn_takes := 0
	var offers_total := 0
	for run in RUNS:
		# v38: stack arm active
		var t := 0.0
		var stack := 0.0
		var armed := false
		var spawn_takes := 0
		while true:
			t += randf_range(60.0, 90.0)
			if t > RUN_SECS:
				break
			offers_total += 1
			var pick: String = roll_one(ids0, altars, w, spawn_ids0 if armed else [])
			if not spawn_ids0.has(pick):
				continue
			if armed:
				post_spawn_offers += 1
			else:
				stack += spawn_of(altars, pick)
				spawn_takes += 1
				if stack >= stack_at - EPS:
					armed = true
					arm_times.append(t)
		n_armed += 1 if armed else 0
		spawn_takes_v38 += spawn_takes
		max_spawn_takes = maxi(max_spawn_takes, spawn_takes)
		# v36-effective baseline: no stack arm (the crowd arm almost never arms, section 42.6)
		var t2 := 0.0
		var spawn_takes2 := 0
		while true:
			t2 += randf_range(60.0, 90.0)
			if t2 > RUN_SECS:
				break
			var pick2: String = roll_one(ids0, altars, w, [])
			if spawn_ids0.has(pick2):
				spawn_takes2 += 1
		spawn_takes_v36 += spawn_takes2
	arm_times.sort()
	var p50: float = float(arm_times[arm_times.size() / 2]) if not arm_times.is_empty() else -1.0
	print("   runs where the filter armed:        %d/%d (%.1f%%)" % [n_armed, RUNS, 100.0 * n_armed / RUNS])
	print("   arm time (3rd spawn take), p50:     %.0f s (%.1f min)" % [p50, p50 / 60.0])
	print("   spawn-altar TAKES per run:          v36-effective %.2f   v38 %.2f   (max in one v38 run: %d)" % [float(spawn_takes_v36) / RUNS, float(spawn_takes_v38) / RUNS, max_spawn_takes])
	print("   spawn offers AFTER arming (v38):    %d  (must be 0 - the skip list holds)" % post_spawn_offers)
	check(post_spawn_offers == 0, "no spawn altar may be offered after arming")
	check(max_spawn_takes <= 3, "at most 3 spawn takes per run (got %d)" % [max_spawn_takes])
	# ~1.5% of runs are never offered 3 spawn altars in 40 min (binomial tail) - nothing to filter, not a bug.
	check(float(n_armed) / RUNS > 0.95, "the filter must arm in runs offered 3+ spawn altars (got %d/%d armed)" % [n_armed, RUNS])
	check(float(spawn_takes_v38) / RUNS < float(spawn_takes_v36) / RUNS, "v38 must take fewer spawn altars than the v36-effective baseline")

	print("")
	if fails.is_empty():
		print("ALL CHECKS PASS (%d rolls/part B, %d runs/part C)" % [N, RUNS])
		quit(0)
	else:
		print("FAILURES (%d):" % fails.size())
		for f in fails:
			print("  - " + f)
		quit(1)
