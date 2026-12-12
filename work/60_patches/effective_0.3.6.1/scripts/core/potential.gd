extends RefCounted









const LINES: = 3

# [MOD] Star Potential odds. Shipped values: POTENTIAL_UP = [0.1, 0.04] (a reroll climbs one tier only
# that often, so Raro -> Legendario needs two successes: ~35 rerolls expected), POTENTIAL_SAME = 0.2
# (each of lines 2 and 3 keeps the item's tier with that probability, else it drops one - even a
# Legendario item therefore shows only 1.4 legendary lines of 3), POTENTIAL_PERFECT = 0.2. The mod reads
# the same table shape and keeps everything else as shipped - INCLUDING POTENTIAL_LOCK_COST = 3, so the
# price per reroll is still 1 / 4 / 7 / 10 crumbs: locking stays exactly as the developers priced it, and
# the only reason a full grind is cheaper now is that it takes fewer rolls.
const MOD_POT_UP: = [0.3, 0.18]
const MOD_POT_SAME: = 0.85
const MOD_POT_PERFECT: = 0.8
# [MOD] Weighted line choice - junk suppression (v35; replaces the old stats x12 boost, which died with
# the dev's STAT_PCT_CAP = 0.60 nerf: player.gd's stat calc sums per-stat pct + all_pct and runs it
# through GameData.stat_pct_soft(), so stacking all-stats lines past the cap adds nothing). The shipped
# pick is uniform over the 20 kinds in POTENTIAL_LINES. Instead of pushing one kind up, v35 pushes the
# dead kinds DOWN (player verdict 2026-12-11): def (defence is near-worthless), heal (no healing build),
# broken + stagger (the Aguante stun loop - fill the boss poise, then hit the stunned boss - is too slow
# to spend a line on), hp (%HP is dwarfed by gear), haste (cooldowns are hard-capped, a 4 s skill never
# reaches 0.5 s) and mech (mechanic damage reduction is a niche comfort). Each junk kind weighs
# MOD_POT_JUNK_W = 0.2: total = 13 + 7*0.2 = 14.4, so every useful kind is 6.9% of a line (shipped
# 5.0%) and the seven junk kinds together are 9.7% (shipped 35%). Junk still rolls - locks, transfers
# and collections keep working - just ~3.6x rarer. Retune by editing MOD_POT_JUNK / MOD_POT_JUNK_W,
# never _pot_key.
const MOD_POT_JUNK: = ["def", "heal", "broken", "stagger", "hp", "haste", "mech"]
const MOD_POT_JUNK_W: = 0.2
static var mod_pot_rolls: = 0


static func _pot_w(k: String) -> float:
	return MOD_POT_JUNK_W if MOD_POT_JUNK.has(k) else 1.0


static func _pot_key(keys: Array) -> String:
	var total: = 0.0
	for k in keys:
		total += _pot_w(str(k))
	var r: = randf() * total
	for k in keys:
		r -= _pot_w(str(k))
		if r <= 0.0:
			return str(k)
	return str(keys[0])


static func has(it) -> bool:
	return it is Dictionary and (it as Dictionary).get("pot") is Dictionary and not (it.pot.get("lines", []) as Array).is_empty()



static func tier(it) -> int:
	return clampi(int(it.pot.get("tier", 1)), 1, GameData.POTENTIAL_TIERS.size()) if has(it) else 0


static func lines(it) -> Array:
	if not has(it):
		return []


	return (it.pot.lines as Array).filter( func(l): return l is Dictionary and GameData.POTENTIAL_LINES.has(str(l.get("k", "")))).slice(0, LINES)




static func clean(p) -> Dictionary:
	if not p is Dictionary:
		return {}
	var top: = GameData.POTENTIAL_TIERS.size()
	var out: = []
	for l in (p.get("lines", []) as Array if p.get("lines") is Array else []):
		if out.size() >= LINES:
			break
		if l is Dictionary and GameData.POTENTIAL_LINES.has(str(l.get("k", ""))):
			var line: = {"k": str(l.k), "t": clampi(int(l.get("t", 1)), 1, top)}
			if bool(l.get("p", false)):
				line["p"] = true
			out.append(line)
	if out.is_empty():
		return {}
	return {"tier": clampi(int(p.get("tier", 1)), 1, top), "lines": out}



static func edited(p) -> bool:
	if not p is Dictionary:
		return false
	var ls = p.get("lines", [])
	if not ls is Array or (ls as Array).size() > LINES:
		return true
	return int(p.get("tier", 1)) > GameData.POTENTIAL_TIERS.size()




static func value(k: String, t: int, perfect: = false) -> float:
	var vals: Array = GameData.POTENTIAL_LINES[k].vals
	var i: = clampi(t, 1, GameData.POTENTIAL_TIERS.size()) - 1
	if i >= GameData.POTENTIAL_TIERS.size() - 1 and perfect:
		i += 1
	return float(vals[mini(i, vals.size() - 1)])



static func is_perfect(l: Dictionary) -> bool:
	return int(l.get("t", 0)) >= GameData.POTENTIAL_TIERS.size() and bool(l.get("p", false))


static func line_value(l: Dictionary) -> float:
	return value(str(l.k), int(l.t), is_perfect(l))



static func mods(it) -> Dictionary:
	var out: = {}
	for l in lines(it):
		var d: Dictionary = GameData.POTENTIAL_LINES[str(l.k)]
		if d.has("mod"):
			out[str(d.mod)] = float(out.get(str(d.mod), 0.0)) + line_value(l)
	return out



static func fx(it) -> Dictionary:
	var out: = {}
	for l in lines(it):
		var d: Dictionary = GameData.POTENTIAL_LINES[str(l.k)]
		for e in d.get("fx", []):
			out[str(e)] = float(out.get(str(e), 0.0)) + line_value(l)
	return out



static func line_text(l: Dictionary) -> String:
	var d: Dictionary = GameData.POTENTIAL_LINES[str(l.k)]
	return TranslationServer.translate(str(d.text)) % str(roundi(line_value(l) * 100.0)) + tag(str(d.get("mod", "")))







static func tag(_mod: String) -> String:
	return ""


static func tier_name(t: int) -> String:
	return TranslationServer.translate(str(GameData.POTENTIAL_TIERS[clampi(t, 1, GameData.POTENTIAL_TIERS.size()) - 1].name))


static func tier_color(t: int) -> Color:
	return GameData.POTENTIAL_TIERS[clampi(t, 1, GameData.POTENTIAL_TIERS.size()) - 1].color



static func cost(locked: int) -> int:
	return 1 + GameData.POTENTIAL_LOCK_COST * locked







static func roll(it: Dictionary, locked: Array) -> bool:

	if Equipment.is_soul(it):
		return false
	var old: = lines(it)
	var t: = tier(it)
	var up: = false
	if t == 0:
		t = 1
	elif t < GameData.POTENTIAL_TIERS.size() and randf() < float(MOD_POT_UP[t - 1]):
		t += 1
		up = true
	var keys: Array = GameData.POTENTIAL_LINES.keys()
	var out: = []
	for i in LINES:
		if locked.has(i) and i < old.size():
			out.append((old[i] as Dictionary).duplicate())
			continue
		var lt: = t if i == 0 or randf() < MOD_POT_SAME else maxi(1, t - 1)
		var line: = {"k": _pot_key(keys), "t": lt}

		if lt >= GameData.POTENTIAL_TIERS.size():
			line["p"] = randf() < MOD_POT_PERFECT
		out.append(line)
	it["pot"] = {"tier": t, "lines": out}

	Save.bump("pot_rolls")
	for i in out.size():
		if locked.has(i):
			continue
		if int(out[i].t) >= GameData.POTENTIAL_TIERS.size():
			Save.bump("pot_legend")
			if bool(out[i].get("p", false)):
				Save.bump("pot_perfect")
	# [MOD] measured outcome -> user://mod_probe_potential.txt (every 8th roll): rolls spent, the tier the
	# item is on now, how many of the three lines came out Legendary / perfect, and how many were junk kinds.
	mod_pot_rolls += 1
	if mod_pot_rolls % 8 == 1:
		var leg: = 0
		var perf: = 0
		var junk: = 0
		for l in out:
			if int((l as Dictionary).get("t", 0)) >= GameData.POTENTIAL_TIERS.size():
				leg += 1
				if bool((l as Dictionary).get("p", false)):
					perf += 1
			if MOD_POT_JUNK.has(str((l as Dictionary).get("k", ""))):
				junk += 1
		var s: = "rolls=%d  tier=%d  legendary_lines=%d/3  perfect=%d  junk_lines=%d/3  (up=%s same=%.2f perfect_p=%.2f junk_w=%.2f)" % [
			mod_pot_rolls, t, leg, perf, junk, str(MOD_POT_UP), MOD_POT_SAME, MOD_POT_PERFECT, MOD_POT_JUNK_W]
		print("MODPROBE potential: ", s)
		var f: = FileAccess.open("user://mod_probe_potential.txt", FileAccess.WRITE)
		if f != null:
			f.store_string(s + "\nat=" + Time.get_datetime_string_from_system() + "\n")
			f.close()
	return up




static func is_semi(l: Dictionary) -> bool:
	return int(l.get("t", 0)) >= GameData.POTENTIAL_TIERS.size() and not bool(l.get("p", false))




static func tear(it: Dictionary, i: int) -> bool:
	var ls: = lines(it)
	if i < 0 or i >= ls.size() or not is_semi(ls[i]):
		return false

	(ls[i] as Dictionary)["p"] = true
	return true




static func transfer_cost(it) -> Dictionary:
	if not has(it):
		return {}
	var c: Dictionary = GameData.POT_TRANSFER_COST[clampi(tier(it), 1, GameData.POT_TRANSFER_COST.size()) - 1]
	var perfect: = lines(it).filter( func(l): return is_perfect(l)).size()
	return {"crumbs": int(c.crumbs) + GameData.POT_TRANSFER_PERFECT * perfect, "zeny": int(c.zeny)}




static func can_receive(src: Dictionary, dst: Dictionary) -> bool:
	if src.is_empty() or dst.is_empty() or not has(src) or Equipment.is_soul(src) or Equipment.is_soul(dst):
		return false
	if str(src.get("uid", "")) == str(dst.get("uid", "")):
		return false
	return str(Equipment.item_def(src).get("slot", "")) == str(Equipment.item_def(dst).get("slot", ""))




static func transfer(src: Dictionary, dst: Dictionary) -> bool:
	if not can_receive(src, dst):
		return false
	var pot: = clean(src.get("pot"))
	if pot.is_empty():
		return false
	dst["pot"] = pot
	src.erase("pot")
	Save.bump("pot_transfers")
	return true
