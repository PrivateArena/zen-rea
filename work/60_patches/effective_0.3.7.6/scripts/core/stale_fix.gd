extends Node
















const CloudSave = preload("res://scripts/core/cloud_save.gd")

const CHECK_EVERY: = 1800.0
const RETRY_AFTER: = 60.0


const UNTIL_PAD: = 900

const SINCE_MIN: = 1797129257




const BASE_MAX_AGE: = 86400

var world: World
var _t: = 0.0

var _told: = false


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	if Leaderboard.enabled() and Save._name == "profile":
		_t = CHECK_EVERY - 12.0

	_tell.call_deferred()


func _process(delta: float) -> void :
	if world == null:
		return
	_t += delta
	if _t >= CHECK_EVERY:
		_t = 0.0
		if not world.running and Leaderboard.enabled() and Save._name == "profile":
			check()


func check() -> void :
	if world == null or world.board == null:
		return

	var cs = world.get("cloud")
	if cs != null and is_instance_valid(cs) and cs.linked() and (bool(cs.get("_start_pending")) or bool(cs.get("_busy"))):
		_t = CHECK_EVERY - 5.0
		return
	world.board._call("stale_check", {"p_player": Leaderboard.player_id(), "p_key": Trade.ledger_key(), 
		"p_secret": str(Save.setting("cloud_secret", ""))}, func(ok: bool, d):
		if not ok or not d is Dictionary or not bool(d.get("ok", false)):
			_t = CHECK_EVERY - RETRY_AFTER
			return
		if not bool(d.get("stale", false)) or world.running:
			return
		var until: = int(d.get("until", 0))

		if int(d.get("since", 0)) < SINCE_MIN or until < int(d.get("since", 0))\
		or until <= int(Save.data.get("stale_fix", 0)):
			return
		var out: = apply(int(d.get("since", 0)), until, usable_base(d))
		Save.data["stale_fix"] = until
		if int(out.pieces) + int(out.copies) + int(out.coins) + int(out.stars) > 0:
			var note: Dictionary = Save.data.get("stale_note", {}) if Save.data.get("stale_note") is Dictionary else {}
			for k in out:
				note[k] = int(note.get(k, 0)) + int(out[k])
			Save.data["stale_note"] = note
		Save.mark_dirty()
		Save.flush()
		_tell())




static func usable_base(d: Dictionary) -> Dictionary:
	var base_at: = int(d.get("base_at", 0)) if (d.get("base_at") is int or d.get("base_at") is float) else 0
	if not d.get("base") is String or str(d.base) == "" or base_at < int(d.get("since", 0)) - BASE_MAX_AGE:
		return {}
	return CloudSave.unpack(str(d.base))



static func apply(since: int, until: int, base: Dictionary) -> Dictionary:
	var out: = {"pieces": 0, "copies": 0, "stars": 0, "coins": 0}

	var gone: Array = []
	for it in Save.storage():
		if not (it is Dictionary) or not (Equipment.is_legendary(it) or Equipment.is_unique(it)):
			continue



		var uid: = str(it.get("uid", ""))
		if uid.get_slice_count("_") >= 3 and uid.get_slice("_", 2).begins_with("t")\
		or GameData.ITEMS.get(str(it.get("id", "")), {}).has("soul_of") or bool(it.get("gift", false)):
			continue
		var at: = int(uid.get_slice("_", 0))
		if at >= since and at <= until + UNTIL_PAD:
			gone.append(str(it.uid))
	for uid in gone:
		Save.remove_from_storage(uid)
	out.pieces = gone.size()
	if base.is_empty():
		return out

	var ete: Dictionary = Save.data.get("eternal", {}) if Save.data.get("eternal") is Dictionary else {}
	var old_ete: Dictionary = base.get("eternal", {}) if base.get("eternal") is Dictionary else {}
	for id in ete.keys():
		var cap: = int(old_ete.get(id, 0))
		if int(ete[id]) > cap:
			out.copies += int(ete[id]) - cap
			ete[id] = cap


	var used: = {}
	for it in Save.storage():
		var et: Array = it.get("eternal", []) if it is Dictionary and it.get("eternal") is Array else []
		if et.is_empty():
			continue
		var keep: Array = []
		for c in et:
			if int(used.get(c, 0)) < int(ete.get(str(c), 0)):
				used[c] = int(used.get(c, 0)) + 1
				keep.append(c)
		if keep.size() != et.size():
			it["eternal"] = keep
	var stars: Dictionary = Save.data.get("card_stars", {}) if Save.data.get("card_stars") is Dictionary else {}
	var old_stars: Dictionary = base.get("card_stars", {}) if base.get("card_stars") is Dictionary else {}
	for id in stars.keys():
		var cap: = int(old_stars.get(id, 0))
		if int(stars[id]) > cap:
			out.stars += int(stars[id]) - cap
			stars[id] = cap
	var old_mats: Dictionary = base.get("materials", {}) if base.get("materials") is Dictionary else {}
	var coins: = Save.material("legend_coin")
	var cap_coins: = int(old_mats.get("legend_coin", 0))
	if coins > cap_coins:
		out.coins = coins - cap_coins
		Save.materials()["legend_coin"] = cap_coins
	return out



func _tell() -> void :
	var note = Save.data.get("stale_note")
	if not note is Dictionary or _told or get_parent() == null:
		return
	var nt: Node = null
	for c in get_parent().get_children():
		if str(c.get_script().resource_path).ends_with("notices.gd"):
			nt = c
	if nt == null:
		return
	_told = true
	var lines: Array = []
	lines.append(tr("Jugaste en una versión vieja del juego después de que salió la 0.3.7. Lo que se consiguió así se quitó de tu cuenta:"))
	if int(note.get("pieces", 0)) > 0:
		lines.append("- " + tr("Piezas legendarias y únicas: %d") % int(note.pieces))
	if int(note.get("copies", 0)) > 0:
		lines.append("- " + tr("Copias Eternas: %d") % int(note.copies))
	if int(note.get("stars", 0)) > 0:
		lines.append("- " + tr("Estrellas de cartas: %d") % int(note.stars))
	if int(note.get("coins", 0)) > 0:
		lines.append("- " + tr("Monedas legendarias: %d") % int(note.coins))
	lines.append(tr("Actualiza siempre el juego para no perder progreso."))
	nt.call("push_local", tr("Aviso"), "\n".join(lines), 10, func():
		_told = false
		Save.data.erase("stale_note")
		Save.mark_dirty()
		Save.flush())
