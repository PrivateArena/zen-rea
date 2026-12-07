extends RefCounted























const RANKS_KEY: = "einherjar_ranks"

const OLD_KEYS: = ["einherjar", "einherjar_srv"]
const ROMAN: = ["", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]


static func classes() -> Array:
	return GameData.EINHERJAR.keys()




static func progress(cid: String) -> float:
	if not GameData.CLASSES.has(cid):
		return 0.0
	var top: = float(GameData.EINHERJAR_MAX)
	var rlv: = Save.rebirth_lv(cid)
	if rlv >= GameData.EINHERJAR_MAX:
		return top
	var lv: = int(Save.class_progress(cid).level)
	var max_lv: = Save.class_max_level(cid)
	var climb: = clampf(float(lv - 1) / float(maxi(1, max_lv - 1)), 0.0, 1.0)
	if rlv <= 0 and not bool(GameData.CLASSES[cid].get("no_rebirth", false)):

		climb = 0.5 * climb + (0.5 if Save.is_reborn(cid) else 0.0)
	return clampf(float(rlv) + climb, 0.0, top)



static func total() -> float:
	var n: = 0.0
	for cid in classes():
		n += progress(str(cid))
	return n


static func total_max() -> float:
	return float(GameData.EINHERJAR_MAX * classes().size())




static func num(p: float) -> String:
	var v: = floorf(maxf(0.0, p) * 10.0 + 0.001) / 10.0
	return str(int(v)) if is_equal_approx(v, roundf(v)) else "%.1f" % v



static func rank(p: float) -> int:
	return clampi(int(floorf(p + 0.0001)) / GameData.EINHERJAR_RANK_EVERY, 0, GameData.EINHERJAR_MAX / GameData.EINHERJAR_RANK_EVERY)


static func rank_max() -> int:
	return GameData.EINHERJAR_MAX / GameData.EINHERJAR_RANK_EVERY



static func rank_rebirth(r: int) -> int:
	return r * GameData.EINHERJAR_RANK_EVERY


static func roman(r: int) -> String:
	return ROMAN[clampi(r, 0, ROMAN.size() - 1)]



static func value(cid: String, p: float) -> float:
	var d: Dictionary = GameData.EINHERJAR.get(cid, {})
	if d.is_empty() or p <= 0.0:
		return 0.0
	var u: = clampf(p / float(GameData.EINHERJAR_MAX), 0.0, 1.0)
	return float(d.max) * pow(u, GameData.EINHERJAR_CURVE)



static func mods() -> Dictionary:
	var out: = {}
	for cid in classes():
		var v: = value(str(cid), progress(str(cid)))
		if v > 0.0:
			var k: = str(GameData.EINHERJAR[cid].key)
			out[k] = float(out.get(k, 0.0)) + v
	return out





static func clean_mods(ein) -> Dictionary:
	var out: = {}
	if not ein is Dictionary:
		return out
	for cid in classes():
		var k: = str(GameData.EINHERJAR[cid].key)
		var v = (ein as Dictionary).get(k, 0.0)
		if (v is float or v is int) and is_finite(float(v)) and float(v) > 0.0:
			out[k] = minf(float(v), float(GameData.EINHERJAR[cid].max))
	return out



static func bonus_text(cid: String, p: float) -> String:
	var d: Dictionary = GameData.EINHERJAR.get(cid, {})
	if d.is_empty():
		return ""



	return UiKit.tag_text(TranslationServer.translate(str(d.fmt)) % pct(value(cid, p) * float(d.get("show_k", 1.0))))




static func pct(v: float) -> String:
	if v > 0.0 and v < 0.01:
		return "%.2f" % (v * 100.0)
	var p: = snappedf(v * 100.0, 0.1)
	return str(int(p)) if is_equal_approx(p, roundf(p)) else "%.1f" % p


static func name_of_class(cid: String) -> String:
	return TranslationServer.translate(str(GameData.CLASSES.get(cid, {}).get("name", cid)))



static func class_title(cid: String) -> String:
	for id in GameData.TITLES:
		var d: Dictionary = GameData.TITLES[id]
		if str(d.get("check", "")) == "einherjar" and str(d.get("class", "")) == cid:
			return str(id)
	return ""




static func _told() -> Dictionary:
	if not Save.data.get(RANKS_KEY) is Dictionary:
		Save.data[RANKS_KEY] = {}
	return Save.data[RANKS_KEY]





static func check(cid: String) -> Dictionary:
	if not GameData.EINHERJAR.has(cid):
		return {}
	var p: = progress(cid)
	var r: = rank(p)
	var told: = _told()
	var was: = int(told.get(cid, 0)) if (told.get(cid) is int or told.get(cid) is float) else 0
	if r <= was:
		if r < was:
			told[cid] = r
			Save.mark_dirty()
		return {}
	told[cid] = r
	Save.mark_dirty()
	return {"cid": cid, "rank_from": was, "rank_to": r, "rlv": Save.rebirth_lv(cid), "to": p}





static func after_run(w) -> Dictionary:
	if w == null or w.player == null or w.training:
		return {}
	var got: = check(str(w.player.class_id))
	if not got.is_empty():
		Save.flush()
		print("EINHERJAR %s rank %d -> %d (progress %.2f) total=%.2f" % [got.cid, got.rank_from, got.rank_to, float(got.to), total()])
	return got




static func start(_world = null) -> void :
	var changed: = false
	for k in OLD_KEYS:
		if Save.data.has(k):
			Save.data.erase(k)
			changed = true
	var told: = _told()
	for cid in classes():
		if not told.has(cid):
			told[cid] = rank(progress(str(cid)))
			changed = true
	if changed:
		Save.mark_dirty()
