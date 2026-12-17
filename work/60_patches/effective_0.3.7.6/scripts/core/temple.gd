extends RefCounted
























const KEY: = "temple"
const PREFER: = "p"
const FAVOR: = "f"
const DEFY: = "d"
const KINDS: = [PREFER, FAVOR, DEFY]





const OFF: = "x"


static func _data() -> Dictionary:
	if not Save.data.get(KEY) is Dictionary:
		Save.data[KEY] = {}
	var d: Dictionary = Save.data[KEY]
	if not d.get("paid") is Dictionary:
		d["paid"] = {}
	if not d.get("prayers") is Dictionary:
		d["prayers"] = {}
	if not d.get("prayers_by_class") is Dictionary:
		d["prayers_by_class"] = {}
	return d



static func tier() -> int:
	var d = Save.data.get(KEY)
	if not d is Dictionary:
		return 0
	var t = (d as Dictionary).get("tier", 0)
	return clampi(int(t) if (t is int or t is float) else 0, 0, GameData.TEMPLE_TIERS.size())


static func maxed() -> bool:
	return tier() >= GameData.TEMPLE_TIERS.size()



static func building() -> Dictionary:
	return {} if maxed() else GameData.TEMPLE_TIERS[tier()]



static func paid(mat: String) -> int:
	var p = _data().paid.get(mat, 0)
	return maxi(0, int(p) if (p is int or p is float) else 0)


static func need(mat: String) -> int:
	return int(building().get("cost", {}).get(mat, 0))



static func mats() -> Array:
	return (building().get("cost", {}) as Dictionary).keys()



static func have(mat: String) -> int:
	match mat:
		"zeny":
			return Save.zeny()
		"unique":
			return spare_uniques().size()
	return Save.material(mat)



static func progress() -> float:
	var ms: = mats()
	if ms.is_empty():
		return 1.0
	var s: = 0.0
	for m in ms:
		s += clampf(float(paid(str(m))) / maxf(1.0, float(need(str(m)))), 0.0, 1.0)
	return s / ms.size()


static func tier_full() -> bool:
	if maxed():
		return false
	for m in mats():
		if paid(str(m)) < need(str(m)):
			return false
	return true




static func donate(mat: String, amount: int) -> int:
	if maxed() or not mats().has(mat):
		return 0
	var n: = mini(mini(amount, need(mat) - paid(mat)), have(mat))
	if n <= 0:
		return 0
	match mat:
		"zeny":
			if not Save.spend(n):
				return 0
		"unique":
			var gone: = 0
			for it in spare_uniques().slice(0, n):
				Save.remove_from_storage(str(it.uid))
				gone += 1
			n = gone
		_:
			Save.materials()[mat] = Save.material(mat) - n
	var d: = _data()
	d.paid[mat] = paid(mat) + n
	Save.bump("temple_given_" + mat, n)
	Save.mark_dirty()
	return n





static func refund_excess() -> int:
	if maxed():
		return 0
	var d: = _data()
	var back: = 0
	for m in d.paid.keys():
		var mat: = str(m)
		if mat == "zeny" or mat == "unique":
			continue
		var extra: = paid(mat) - need(mat)
		if extra <= 0:
			continue
		d.paid[mat] = need(mat)
		Save.add_material(mat, extra)
		back += extra
	if back > 0:
		Save.flush()
	return back




static func complete() -> bool:
	if not tier_full():
		return false
	var d: = _data()
	d["tier"] = tier() + 1
	d["paid"] = {}
	_fit_prayers()
	Save.mark_dirty()
	Save.flush()
	return true





static func _unique_key(it) -> String:
	if not it is Dictionary:
		return ""
	var id: = str((it as Dictionary).get("id", ""))
	var def: Dictionary = GameData.ITEMS.get(id, {})
	if def.has("soul_of"):
		var src: = str(def.soul_of)
		return src if GameData.ITEMS.get(src, {}).get("unique", false) else ""
	return id if def.get("unique", false) else ""



static func _worth(it: Dictionary) -> float:
	var w: = float(it.get("refine", 0)) + 3.0 * float(it.get("extra_slots", 0)) + 20.0 * (it.get("eternal", []) as Array).size()
	if it.get("pot") is Dictionary:
		w += 10.0 * (1.0 + float((it.pot as Dictionary).get("tier", 0)))
	if GameData.ITEMS.get(str(it.get("id", "")), {}).has("soul_of"):
		w += 50.0
	return w + 2.0 * float(it.get("grade", 0))





static func spare_uniques() -> Array:
	var by: = {}
	for it in Save.storage():
		var k: = _unique_key(it)
		if k == "" or bool(it.get("lent", false)) or str(it.get("uid", "")) == Save.FISTS_UID:
			continue

		if Equipment.is_locked(it):
			continue
		if not by.has(k):
			by[k] = []
		(by[k] as Array).append(it)
	var out: = []
	for k in by:
		var list: Array = by[k]
		if list.size() < 2:
			continue

		list.sort_custom( func(a, b):
			var wa: = Save.loadout_owner(str(a.uid)) != ""
			var wb: = Save.loadout_owner(str(b.uid)) != ""
			if wa != wb:
				return wa
			return _worth(a) > _worth(b))
		for i in range(1, list.size()):
			if Save.loadout_owner(str(list[i].uid)) == "":
				out.append(list[i])
	out.sort_custom( func(a, b): return _worth(a) < _worth(b))
	return out






static func gods(t: = -1) -> Array:
	if t < 0:
		t = tier()
	var out: = []
	for id in GameData.ALTARS:
		var d: Dictionary = GameData.ALTARS[id]
		if d.has("npc") or d.has("karma") or int(d.get("temple", 0)) > t:
			continue
		out.append(str(id))
	return out




static func kind_w(kind: String, t: = -1) -> float:
	var table: Array = GameData.TEMPLE_PREFER_W if kind == PREFER else (GameData.TEMPLE_FAVOR_W if kind == FAVOR else GameData.TEMPLE_DEFY_W)
	return float(table[clampi(tier() if t < 0 else t, 0, table.size() - 1)])


static func is_open(kind: String, t: = -1) -> bool:
	return kind in KINDS and kind_w(kind, t) != 0.0




static func god_of(kind: String, cid: = "") -> String:
	var pr: = prayers(cid)
	for id in pr:
		if pr[id] == kind:
			return str(id)
	return ""



static func has_own(cid: String) -> bool:
	var d = Save.data.get(KEY)
	return cid != "" and d is Dictionary and (d as Dictionary).get("prayers_by_class") is Dictionary\
	and (d.prayers_by_class as Dictionary).get(cid) is Dictionary




static func _raw(cid: String) -> Dictionary:
	var d = Save.data.get(KEY)
	if not d is Dictionary:
		return {}
	if has_own(cid):
		return d.prayers_by_class[cid]
	return d.prayers if (d as Dictionary).get("prayers") is Dictionary else {}




static func _writable(cid: String) -> Dictionary:
	var d: = _data()
	if cid == "":
		return d.prayers
	if not has_own(cid):
		d.prayers_by_class[cid] = (d.prayers as Dictionary).duplicate()
	return d.prayers_by_class[cid]



static func can_off(id: String) -> bool:
	return GameData.ALTARS.has(id) and int(GameData.ALTARS[id].get("temple", 0)) > 0




static func prayers(cid: = "") -> Dictionary:
	var raw: = _raw(cid)
	var out: = {}
	var ok: = gods()
	for id in raw:
		var v: = str(raw[id])
		if ok.has(str(id)) and (v in KINDS or (v == OFF and can_off(str(id)))):
			out[str(id)] = v
	return out


static func state(id: String, cid: = "") -> String:
	return str(prayers(cid).get(id, ""))


static func count(kind: String, cid: = "") -> int:
	return prayers(cid).values().filter( func(v): return v == kind).size()




static func cycle(id: String, cid: = "") -> String:
	if not gods().has(id):
		return ""
	var now: = state(id, cid)
	var order: = ["", PREFER, FAVOR, DEFY]
	for step in range(1, 4):
		var next: String = order[(order.find(now) + step) % 4]
		if set_state(id, next, cid):
			return next
	return now




static func set_prayers(cid: String, pr: Dictionary) -> void :
	if cid == "":
		return
	var p: = {}
	var ok: = gods()
	for id in pr:
		var v: = str(pr[id])
		if ok.has(str(id)) and ((v == OFF and can_off(str(id))) or (is_open(v) and not p.values().has(v))):
			p[str(id)] = v
	_data().prayers_by_class[cid] = p
	Save.mark_dirty()





static func set_state(id: String, kind: String, cid: = "") -> bool:
	if not gods().has(id):
		return false
	if kind == OFF and not can_off(id):
		return false
	if kind != "" and kind != OFF and not is_open(kind):
		return false
	var p: = _writable(cid)
	if kind == "" or kind == OFF:
		if kind == OFF:
			p[id] = OFF
		else:
			p.erase(id)
		Save.mark_dirty()
		return true
	for other in p.keys():
		if str(p[other]) == kind and str(other) != id:
			p.erase(other)
	p[id] = kind
	Save.mark_dirty()
	return true




static func _fit_prayers() -> void :
	var d: = _data()
	_fit(d.prayers)
	for cid in d.prayers_by_class:
		if d.prayers_by_class[cid] is Dictionary:
			_fit(d.prayers_by_class[cid])


static func _fit(p: Dictionary) -> void :
	var seen: = {}
	for id in p.keys():
		var v: = str(p[id])
		if v == OFF and can_off(str(id)) and gods().has(str(id)):
			continue
		if not is_open(v) or not gods().has(str(id)) or seen.has(v):
			p.erase(id)
			continue
		seen[v] = true


static func constancy(t: = -1) -> bool:
	return (tier() if t < 0 else t) >= GameData.TEMPLE_CONSTANCY



static func altar_every(t: = -1) -> Array:
	return GameData.TEMPLE_ALTAR_EVERY if constancy(t) else GameData.ALTAR_EVERY





static func weight(id: String, pr: Dictionary, t: int, fit: = {}, recent: Array = []) -> float:
	# [MOD v39] GameData.mod_altar_weight(): the base comes from the bucket tables GameData.MOD_ALTAR_TIER +
	# MOD_ALTAR_TIER_W instead of the shipped "w", and falls back to ALTARS[id]["w"] for any id no bucket lists
	# (so a god a future patch adds still rolls at the developer's frequency - the stale MOD_ALTAR_W map of
	# v11-v38 is what taught us that; see game_data.gd). Everything the dev added on top stays: x fit
	# (0.45-1.9 by build), x the mark-based repeat K (PREFER/FAVOR/plain ALTAR_REPEAT_K), x ALTAR_LAST_K, x the
	# kind bonus (kind_w) - the mark lines below are the dev's.
	var w: = float(GameData.mod_altar_weight(id)) * float(fit.get(id, 1.0))
	var mark: = str(pr.get(id, ""))


	var rk: = GameData.TEMPLE_PREFER_REPEAT_K if mark == PREFER else (GameData.TEMPLE_FAVOR_REPEAT_K if mark == FAVOR else GameData.ALTAR_REPEAT_K)
	w *= pow(rk, recent.count(id))
	if not recent.is_empty() and str(recent.back()) == id:
		w *= GameData.ALTAR_LAST_K
	if mark in KINDS:
		w *= maxf(0.05, 1.0 + kind_w(mark, t))
	return w











static func draw(t: int, pr: Dictionary, recent: Array, skip: Array = [], fit: = {}) -> String:

	var ids: = gods(t).filter( func(id): return not skip.has(id) and str(pr.get(id, "")) != OFF)
	if ids.is_empty():
		return ""
	var fav: = ids.filter( func(id): return str(pr.get(id, "")) == PREFER)
	if constancy(t) and not fav.is_empty() and recent.size() >= GameData.TEMPLE_PITY:
		var tail: = recent.slice(recent.size() - GameData.TEMPLE_PITY)
		if not tail.any( func(id): return fav.has(id)):
			ids = fav
	var total: = 0.0
	for id in ids:
		total += weight(str(id), pr, t, fit, recent)
	var r: = randf() * total
	for id in ids:
		r -= weight(str(id), pr, t, fit, recent)
		if r <= 0.0:
			return str(id)
	return str(ids.back())
