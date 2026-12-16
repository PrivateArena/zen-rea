extends RefCounted













const WEIGHTS: = {"normal": 1.0, "boss": 0.35, "mvp": 0.12}



static func roll(cards: Array) -> String:
	if cards.is_empty():
		return ""
	var total: = 0.0
	var w: = []
	for c in cards:
		var x: = float(WEIGHTS.get(GameData.card_tier(str(c)), 1.0))
		w.append(x)
		total += x
	var r: = randf() * total
	var at: = 0
	while at < cards.size() - 1 and r > float(w[at]):
		r -= float(w[at])
		at += 1
	return str(cards[at])



static func total(won: Dictionary) -> int:
	var n: = 0
	for c in won:
		n += int(won[c])
	return n





static func progress(id: String, extra: = 0) -> Dictionary:
	var st: = Save.card_star(id)
	var have: = Save.eternal_free(id) + extra
	var cost: = Save.card_star_cost(id)
	if cost.is_empty():
		return {"star": st, "next": st, "have": have, "need": 0, "ready": false, "zeny": 0, "max": true}
	return {"star": st, "next": st + 1, "have": have, "need": int(cost[0]), "ready": have >= int(cost[0]), "zeny": int(cost[1]), "max": false}



static func progress_text(pr: Dictionary) -> String:
	if bool(pr.max):
		return TranslationServer.translate("★%d (máx.)") % int(pr.star)
	return TranslationServer.translate("★%d → ★%d: %d/%d copias") % [int(pr.star), int(pr.next), int(pr.have), int(pr.need)]




static func tick(w) -> void :
	if w.training or w.time < GameData.HORDE_MIN_TIME:
		return
	var n: = GameData.horde_copies(GameData.horde_copy_kills(w.kills + w.kafra_walk.harvest_kills(), w.horde_late_kills + w.kafra_walk.harvest_late()), w.horde_level())
	var have: int = w.horde_rolls
	if n <= have:
		return
	var cards: Array = GameData.horde_cards(w.stage_id, w.horde_mix)
	if cards.is_empty():
		return
	var fresh: = []
	for i in n - have:
		var c: = roll(cards)
		w.horde_rolls += 1


		if not Save.has_card(c):
			continue
		w.horde_won[c] = int(w.horde_won.get(c, 0)) + 1
		if not fresh.has(c):
			fresh.append(c)
	for c in fresh:
		var pr: = progress(c, int(w.horde_won[c]))


		w.hud.log_line("card_slot", TranslationServer.translate(str(GameData.CARDS[c].name)), GameData.ETERNAL_COLOR, 
			progress_text(pr), "eternal\n" + c)
