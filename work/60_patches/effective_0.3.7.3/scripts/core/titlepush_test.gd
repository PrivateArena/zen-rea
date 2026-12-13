extends Node









var ok: = true


func run(world: World) -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	var t: Node = world.titles
	_check("boards off in tests", not Leaderboard.enabled())
	for id in ["lightning", "untouchable"]:
		Save.mark_seen("titles", id)
	Save.set_setting("title", "lightning")
	Save.set_setting(t.WORN_KEY, {})
	Save.set_setting(t.WORN_SENT, "")
	Save.set_setting("title_sent", "")
	t.set_active("untouchable", "mage")

	var worn: Dictionary = (Save.setting(t.WORN_KEY, {}) as Dictionary).duplicate()
	worn["archer"] = "cm"
	Save.set_setting(t.WORN_KEY, worn)
	var map: Dictionary = t.worn_map()
	print("TPUSH map %s" % JSON.stringify(map, "", true))
	_check("every class in the map", map.size() == GameData.CLASSES.size())
	_check("mage wears its own", str(map.get("mage", "")) == "untouchable")
	_check("others the account's old one", str(map.get("swordsman", "")) == "lightning" and str(map.get("thief", "")) == "lightning")
	_check("a special not had is none", str(map.get("archer", "?")) == "")
	_check("map agrees with active()", GameData.CLASSES.keys().all( func(c): return str(map[c]) == t.active(str(c))))


	var calls: = []
	var no_rpc: = func(fn: String, body: Dictionary, done: Callable):
		calls.append([fn, body.duplicate(true)])
		done.call(fn == "set_title", {"ok": true} if fn == "set_title" else null)
	t._push_with(no_rpc)
	print("TPUSH no-rpc calls %s" % str(calls.map( func(c): return c[0])))
	_check("tries set_class_titles first", calls.size() >= 1 and calls[0][0] == "set_class_titles")
	_check("sends every class", calls.size() >= 1 and (calls[0][1].p_titles as Dictionary).size() == GameData.CLASSES.size())
	_check("falls back to set_title", calls.size() == 2 and calls[1][0] == "set_title" and str(calls[1][1].p_title) == t.active())
	_check("fallback marked", not t._per_class and str(Save.setting("title_sent", "?")) == t.active())
	_check("class set not marked sent", str(Save.setting(t.WORN_SENT, "")) == "")


	calls.clear()
	var with_rpc: = func(fn: String, body: Dictionary, done: Callable):
		calls.append([fn, body.duplicate(true)])
		done.call(true, {"ok": true, "classes": (body.get("p_titles", {}) as Dictionary).size(), "refused": []})
	t._push_with(with_rpc)
	print("TPUSH rpc calls %s" % str(calls.map( func(c): return c[0])))
	_check("only set_class_titles", calls.size() == 1 and calls[0][0] == "set_class_titles")
	var sig: String = t._worn_sig(t.worn_map())
	_check("sent marked", t._per_class and str(Save.setting(t.WORN_SENT, "")) == sig)
	_check("signature carries this install", sig.begins_with(Leaderboard.player_id() + "|"))


	_check("same set after a character change", t._worn_sig(t.worn_map()) == sig)

	t.set_active("lightning", "mage")
	_check("set changes with a title", t._worn_sig(t.worn_map()) != sig)


	Save.set_setting(t.WORN_SENT, "")
	calls.clear()
	var refuse: = func(fn: String, body: Dictionary, done: Callable):
		calls.append([fn, body.duplicate(true)])
		done.call(true, {"ok": false})
	t._push_with(refuse)
	_check("a refusal is not a fallback", calls.size() == 1 and t._per_class and str(Save.setting(t.WORN_SENT, "")) == "")

	print("TPUSH done ok=%s" % ok)
	get_tree().quit()


func _check(what: String, cond: bool) -> void :
	print("TPUSH %s %s" % ["ok" if cond else "FAIL", what])
	if not cond:
		ok = false
