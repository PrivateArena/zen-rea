extends SceneTree

# v39 altar-bucket sim: what MOD_ALTAR_TIER / MOD_ALTAR_TIER_W / MOD_ALTAR_BAD_MAX actually deal out.
#
# A. the static table, straight out of the game's own GameData.mod_altar_odds() (one line per temple tier),
#    including the warnings mod_altar_problems() raises for unplaced ids and typos.
# B. raw share vs REALISED share: whole 30-minute battles (one offer every U(60,90) s = ALTAR_EVERY), with the
#    shipped history multipliers ALTAR_REPEAT_K ^ times_drawn and ALTAR_LAST_K. A bucket weight is only the
#    FIRST roll of the battle: every altar that HAS come up loses 40% of its weight per appearance, so a
#    never-drawn altar rises relatively no matter how small its weight was. That is the effect this file
#    exists to measure - at 12 vs 0.3 the bad bucket is 1.2% of the first roll and several times that over a
#    battle, which is why the weight alone cannot deliver "you almost never see one".
# C. the cap per battle: how many bad altars a run is offered, how many runs see one at all, and the maximum
#    (which must equal MOD_ALTAR_BAD_MAX exactly).
# D. both skip arms on at once (the v36/v38 spawn filter and the v39 cap) at every tier: the pool must not empty.
# E. the karma coin (MOD_KARMA_BALDUR): a forced spawn with no bucket, no pity and no fit, so it needs its own
#    line - Baldur vs Hel per battle at the shipped KARMA_ALTAR_FROM / KARMA_ALTAR_EVERY cadence.
# F. the sweep: the same battle replay at several weights for ONE bucket, so "what does my number do" is a
#    measurement instead of an intuition. Run it after moving ids between buckets.
# G. the v40 script: MOD_ALTAR_SCRIPTED read back through mod_altar_scripted() slot by slot (exact order, the
#    slot past the array is random, a typo slot degrades to random) - the check the in-game probe cannot do.
#
# The weight and the pool are the game's own functions (mk_probe.py cuts mod_altar_weight()/mod_altar_pool()
# verbatim into altars_data.gd), so this file cannot drift from the build it measures. Only the two repeat
# multipliers and the skip arms are re-expressed here, from core/temple.gd weight() and core/altars.gd spawn():
#   w    = mod_altar_weight(id) x fit x REPEAT_K^count_in_drawn x LAST_K(if drawn last) x kind_w(mark)
#   skip = once-flag drawn | spawn-mod ids (crowd arm or taken-stack arm) | the capped bucket past its cap
# fit (build-dependent) and the prayer marks/pity (player choice) are left out on purpose: they multiply or
# narrow, they do not change what a bucket weight buys you.
#
#   cd work/logs/altar_odds
#   python3 mk_probe.py 0.3.6.1 && /media/jang/home/PortableApp/re/bin/godot --headless --path . -s res://sim_tier.gd

const RUNS := 5000
const RUN_SECS := 1800.0
const EPS := 0.000001
# part F: the bucket under the sweep and the weights to try (0 keeps the shipped one)
const SWEEP_BUCKET: = "bad"
const SWEEP_W: = [0.0, 0.1, 0.05, 0.02, 0.006]

var fails: Array = []
# part F scales one bucket's weight by this; every other entry of the table is untouched
var scale_bucket: = ""
var scale_w: = 1.0


func check(cond: bool, msg: String) -> void:
	if not cond:
		fails.append(msg)
		print("   FAIL: " + msg)


# core/temple.gd weight() without fit and without the prayer mark
func w(d, id: String, recent: Array) -> float:
	var out: float = float(d.mod_altar_weight(id))
	if str(d.mod_altar_tier(id)) == scale_bucket and scale_bucket != "":
		out = scale_w
	out *= pow(float(d.ALTAR_REPEAT_K), recent.count(id))
	if not recent.is_empty() and str(recent.back()) == id:
		out *= float(d.ALTAR_LAST_K)
	return out


# the skip list of core/altars.gd spawn(): once-flag, then the v36/v38 spawn arm, then the v39 bucket cap
func skip_of(d, ids: Array, drawn: Array, stack_armed: bool, cap: int) -> Array:
	var skip: Array = []
	for id in ids:
		if bool(d.ALTARS[id].get("once", false)) and drawn.has(str(id)):
			skip.append(str(id))
	if stack_armed:
		for id in ids:
			if float(d.ALTARS[id].get("mods", {}).get("spawn", 0.0)) > 0.0 and not skip.has(str(id)):
				skip.append(str(id))
	if cap > 0 and capped_count(d, drawn) >= cap:
		for id in d.mod_altar_ids(capped_bucket(d)):
			if not skip.has(str(id)):
				skip.append(str(id))
	return skip


func capped_bucket(d) -> String:
	return str(d.MOD_ALTAR_BAD_TIER)


# how many offers of the capped bucket so far (the same count core/altars.gd makes from _drawn)
func capped_count(d, drawn: Array) -> int:
	var n: int = 0
	for id in drawn:
		if str(d.mod_altar_tier(str(id))) == capped_bucket(d):
			n += 1
	return n


func roll_one(d, ids: Array, skip: Array, recent: Array) -> String:
	var live: Array = []
	for id in ids:
		if not skip.has(str(id)):
			live.append(str(id))
	if live.is_empty():
		return ""
	var total: float = 0.0
	for id in live:
		total += w(d, str(id), recent)
	var r: float = randf() * total
	for id in live:
		r -= w(d, str(id), recent)
		if r <= 0.0:
			return str(id)
	return str(live.back())


# one battle: returns {hits, offers, capped, empty}
func battle(d, tier: int, cap: int) -> Dictionary:
	var ids: Array = d.mod_altar_pool(tier)
	var drawn: Array = []
	var hits: Dictionary = {}
	var stack: float = 0.0
	var stack_armed: bool = false
	var empty: int = 0
	var t: float = 0.0
	# bounded, never `while true`: a const that did not make it into the cut throws on the increment, and an
	# unadvanced timer inside an unbounded loop is how this sim hung the first time it was run
	for step in 500:
		t += randf_range(float(d.ALTAR_EVERY[0]), float(d.ALTAR_EVERY[1]))
		if t > RUN_SECS:
			break
		var pick: String = roll_one(d, ids, skip_of(d, ids, drawn, stack_armed, cap), drawn)
		if pick == "":
			empty += 1
			continue
		drawn.append(pick)
		hits[pick] = int(hits.get(pick, 0)) + 1
		stack += float(d.ALTARS[pick].get("mods", {}).get("spawn", 0.0))
		stack_armed = stack >= float(d.MOD_ALTAR_SPAWN_STACK_AT) - EPS
	return {"hits": hits, "offers": drawn.size(), "capped": capped_count(d, drawn), "empty": empty}


# one column: RUNS battles, print the summary, return {hits, offers, with, per, worst}
func replay(d, tier: int, cap: int, tag: String, detail: bool) -> Dictionary:
	var hits: Dictionary = {}
	var offers: int = 0
	var with_capped: int = 0
	var capped_total: int = 0
	var worst: int = 0
	var empty: int = 0
	var hist: Dictionary = {}
	for run in RUNS:
		var b: Dictionary = battle(d, tier, cap)
		offers += int(b.offers)
		empty += int(b.empty)
		capped_total += int(b.capped)
		worst = maxi(worst, int(b.capped))
		with_capped += 1 if int(b.capped) > 0 else 0
		hist[int(b.capped)] = int(hist.get(int(b.capped), 0)) + 1
		for id in b.hits:
			hits[str(id)] = int(hits.get(str(id), 0)) + int(b.hits[id])
	print("   %-26s %5.1f offers/battle | \"%s\" in %5.1f%% of battles, %4.2f per battle, max %d | %d empty rolls" % [
		tag, float(offers) / RUNS, capped_bucket(d), 100.0 * with_capped / RUNS, float(capped_total) / RUNS,
		worst, empty])
	if detail:
		var s: String = "     battles with "
		for k in hist.keys():
			s += "%s capped: %.1f%%  " % [str(k), 100.0 * int(hist[k]) / RUNS]
		print(s)
	return {"hits": hits, "offers": offers, "with": with_capped, "per": float(capped_total) / RUNS, "worst": worst}


func raw_weight(d, ids: Array) -> float:
	var total: float = 0.0
	for id in ids:
		total += w(d, str(id), [])
	return total




func bucket_share(d, ids: Array, bucket: String) -> float:
	var total: float = 0.0
	var part: float = 0.0
	for id in ids:
		var wgt: float = w(d, str(id), [])
		total += wgt
		if str(d.mod_altar_tier(str(id))) == bucket:
			part += wgt
	return 100.0 * part / maxf(total, 0.000001)


func realised_share(d, ids: Array, hits: Dictionary, offers: int, bucket: String) -> float:
	var part: int = 0
	for id in ids:
		if str(d.mod_altar_tier(str(id))) == bucket:
			part += int(hits.get(str(id), 0))
	return 100.0 * float(part) / float(maxi(offers, 1))


func print_table(d, ids: Array, hits: Dictionary, offers: int) -> void:
	print("     %-10s %-6s %7s %7s" % ["altar", "bucket", "raw%", "real%"])
	var total: float = 0.0
	for id in ids:
		total += float(d.mod_altar_weight(str(id)))
	for id in ids:
		var note: = ""
		if bool(d.ALTARS[id].get("once", false)):
			note = "  <- skipped once drawn (shipped \"once\")"
		print("     %-10s %-6s %7.2f %7.2f%s" % [str(id), str(d.mod_altar_tier(str(id))),
			100.0 * float(d.mod_altar_weight(str(id))) / total,
			100.0 * int(hits.get(str(id), 0)) / float(maxi(offers, 1)), note])
	for bucket in d.MOD_ALTAR_TIER.keys():
		var part_raw: float = 0.0
		var part_real: int = 0
		for id in ids:
			if str(d.mod_altar_tier(str(id))) == str(bucket):
				part_raw += float(d.mod_altar_weight(str(id)))
				part_real += int(hits.get(str(id), 0))
		print("     bucket %-6s raw %6.2f%% -> realised %6.2f%%" % [
			str(bucket), 100.0 * part_raw / total, 100.0 * float(part_real) / float(maxi(offers, 1))])


func _init():
	randomize()
	var d = load("res://altars_data.gd").new()
	# every const the replay reads must be in the cut, or a check below measures nothing
	var every: Array = d.ALTAR_EVERY
	check(every.size() == 2 and float(every[0]) > 0.0, "ALTAR_EVERY is in the probe cut (mk_probe.py)")
	check(float(d.ALTAR_REPEAT_K) > 0.0 and float(d.ALTAR_LAST_K) > 0.0, "the repeat multipliers are in the cut")
	check(float(d.KARMA_ALTAR_FROM) > 0.0, "KARMA_ALTAR_FROM/_EVERY are in the cut")
	check(d.has_method("mod_altar_weight") and d.has_method("mod_altar_pool"),
		"the game's own weight/pool helpers are in the cut - this sim must not fall back to its own copy")
	if not fails.is_empty():
		print("aborted: the probe data is incomplete, rerun mk_probe.py")
		quit(1)

	var bad_ids: Array = d.mod_altar_ids(capped_bucket(d))
	var cap: int = int(d.MOD_ALTAR_BAD_MAX)

	print("== A. the tables as the game reads them (GameData.mod_altar_odds() = the probe file at battle start)")
	print("   MOD_ALTAR_TIER_W = %s | MOD_ALTAR_BAD_MAX = %d on bucket \"%s\" | MOD_KARMA_BALDUR = %.2f" % [
		str(d.MOD_ALTAR_TIER_W), cap, capped_bucket(d), float(d.MOD_KARMA_BALDUR)])
	for line in str(d.mod_altar_odds()).split("\n"):
		if line.strip_edges() != "":
			print("   " + line)

	for tier in [0, 3, 5]:
		var ids: Array = d.mod_altar_pool(tier)
		print("")
		print("== B/C temple tier %d (%d ids), %d battles of %.0f min; cap 0 = weight only, cap %d = shipped" % [
			tier, ids.size(), RUNS, RUN_SECS / 60.0, cap])
		var u: Dictionary = replay(d, tier, 0, "no cap (uncapped)", tier == 0)
		var c: Dictionary = replay(d, tier, cap, "cap %d (shipped)" % cap, true)
		print_table(d, ids, c.hits, int(c.offers))
		if cap >= 1:
			check(int(c.worst) <= cap, "temple %d: no battle is offered more than %d capped altars (got %d)" % [
				tier, cap, int(c.worst)])
			for id in ids:
				if str(d.mod_altar_tier(str(id))) == capped_bucket(d):
					check(int(c.hits.get(str(id), 0)) <= RUNS,
						"temple %d: %s offered at most once per battle" % [tier, str(id)])
		check(int(u.offers) > 0, "temple %d: the pool rolled at all" % tier)

	print("")
	print("== D. both skip arms on at once: what is left when the spawn filter and the bucket cap are armed")
	for tier in [0, 3, 5, 6]:
		var ids: Array = d.mod_altar_pool(tier)
		var spawn_ids: Array = ids.filter(func(id): return float(d.ALTARS[id].get("mods", {}).get("spawn", 0.0)) > 0.0)
		var left: Array = ids.filter(func(id): return not spawn_ids.has(id) and not bad_ids.has(id))
		print("   temple %d: %2d ids | spawn arm removes %s | cap removes %s | %d left %s" % [
			tier, ids.size(), str(spawn_ids), str(bad_ids.filter(func(x): return ids.has(x))), left.size(), str(left)])
		check(not left.is_empty(), "temple %d: at least one altar survives both filters" % tier)

	print("")
	print("== E. the karma coin: KARMA_ALTAR_FROM %.0f s then every U(%.0f,%.0f) s, forced past the roll" % [
		float(d.KARMA_ALTAR_FROM), float(d.KARMA_ALTAR_EVERY[0]), float(d.KARMA_ALTAR_EVERY[1])])
	var n: int = 0
	var baldur: int = 0
	var hel: int = 0
	for run in RUNS:
		var next_at: float = float(d.KARMA_ALTAR_FROM) + randf_range(float(d.KARMA_ALTAR_EVERY[0]), float(d.KARMA_ALTAR_EVERY[1]))
		for step in 100:
			if next_at > RUN_SECS:
				break
			n += 1
			if randf() < float(d.MOD_KARMA_BALDUR):
				baldur += 1
			else:
				hel += 1
			next_at += randf_range(float(d.KARMA_ALTAR_EVERY[0]), float(d.KARMA_ALTAR_EVERY[1]))
	print("   %.2f karma altars/battle -> %.2f Baldur / %.2f Hel (MOD_KARMA_BALDUR = %.2f)" % [
		float(n) / RUNS, float(baldur) / RUNS, float(hel) / RUNS, float(d.MOD_KARMA_BALDUR)])
	check(absf(float(baldur) / maxf(1.0, float(baldur + hel)) - float(d.MOD_KARMA_BALDUR)) < 0.02,
		"the karma coin pays MOD_KARMA_BALDUR")

	print("")
	print("== F. sweep: bucket \"%s\" at several weights, temple tier 3 (the widest capped pool), cap %d" % [
		SWEEP_BUCKET, cap])
	scale_bucket = SWEEP_BUCKET
	var base_ids: Array = d.mod_altar_pool(3)
	for tw in SWEEP_W:
		var shown: float = float(tw)
		if shown <= 0.0:
			shown = float(d.MOD_ALTAR_TIER_W[SWEEP_BUCKET])
		scale_w = shown
		var r: Dictionary = replay(d, 3, cap, "%s = %.3f" % [SWEEP_BUCKET, shown], false)
		var raw: float = bucket_share(d, base_ids, SWEEP_BUCKET)
		var real: float = realised_share(d, base_ids, r.hits, int(r.offers), SWEEP_BUCKET)
		print("       %37s raw %5.2f%% -> realised %5.2f%% of the offers" % ["", raw, real])
		if shown == float(d.MOD_ALTAR_TIER_W[SWEEP_BUCKET]):
			print("       ^ the shipped number")
	scale_bucket = ""

	print("")
	print("== G. MOD_ALTAR_SCRIPTED: the opening the game will really offer, slot by slot")
	var scripted: Array = d.MOD_ALTAR_SCRIPTED
	if scripted.is_empty():
		print("   empty -> every offer rolls at random (the v39 game)")
	else:
		var slots: = ""
		for i in scripted.size():
			var got: String = d.mod_altar_scripted(i)
			var want: String = str(scripted[i])
			if got == "":
				slots += "%d:%s(typo->random) " % [i + 1, want]
			else:
				slots += "%d:%s " % [i + 1, got]
			check(got == (want if d.ALTARS.has(want) else ""), "slot %d deals what the array says" % (i + 1))
		print("   " + slots)
		print("   offer %d onward: random" % (scripted.size() + 1))
		check(d.mod_altar_scripted(scripted.size()) == "", "the first offer past the array rolls at random")
		check(d.mod_altar_scripted(-1) == "", "a negative index rolls at random")

	print("")
	print("checks: %s" % ["ALL PASS" if fails.is_empty() else "%d FAILED" % fails.size()])
	quit(0 if fails.is_empty() else 1)
