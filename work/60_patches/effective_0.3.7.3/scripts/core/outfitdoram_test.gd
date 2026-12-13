extends Node






var world: World


func run(w: World, _args: Array) -> void :
	world = w
	await get_tree().create_timer(0.5, true, false, true).timeout
	for id in ["outfit_wedding", "outfit_summer", "outfit_hanbok", "outfit_tuxedo", "outfit_santa"]:
		for cid in ["doram", "swordsman"]:
			var lk: = {"gender": "f", "hair": 3, "show": id, "show_prev": ""}
			var s: Dictionary = GameData.shown_job(cid, lk)
			var ro = RoAssets.styled_character(str(s.body), "", "", [], "", lk)
			var frames: = 0
			if ro != null:
				for a in [0, 8, 16, 24]:
					if ro.get_frame(a, 0) != null:
						frames += 1
			var dir: = ""
			for i in _args.size() - 1:
				if str(_args[i]) == "--outfitdoram-test":
					dir = str(_args[i + 1])
			if dir != "" and ro != null and cid == "doram":
				for a in [0, 8, 16]:
					var t: Texture2D = ro.get_frame(a, 0)
					if t != null:
						t.get_image().save_png("%s/%s_%d.png" % [dir, id, a])
			print("OUTFITDORAM %s %s body=%s head_doram=%s frames=%d" % [cid, id, str(s.body), GameData.is_doram_body(str(s.body)), frames])

	var prev: Dictionary = GameData.shown_job("doram", {"show": "outfit_tuxedo", "show_prev": "spirit_handler"})
	print("OUTFITDORAM prev body=%s" % str(prev.body))
	get_tree().quit()
