extends Node









signal changed

const LEGACY_RECORDS: = "user://records.json"
const VERSION: = 1

const DEBOUNCE: = 2.0



var _name: = "profile"
var PATH: = "user://profile.json"
var TMP_PATH: = "user://profile.tmp"
var BACKUP_PATH: = "user://profile.bak.json"
var data: Dictionary = {}
var _dirty: = false
var _timer: = 0.0



const CARD_FLUSH_GAP_MS: = 10000
var _flushed_at: = - CARD_FLUSH_GAP_MS
var _flush_pending: = false




const TEST_RUNS: = ["--orphanaudit-test", "--bmsoak-test", "--aimreach-test", "--obsess-test", "--olate-test", "--zonesplit-test", "--asuradc-test", "--hordesurvive-test", "--hordecards-shot", "--plagalbum-test", "--druidbuild-test", "--heltears-test", "--elaudit-test", "--oboro-test", "--skillfx-shots", "--pacts2-test", "--plagsim-test", "--runlog-shot", "--metronome-test", "--sllone-test", "--twinpact-test", "--ignlv-test", "--excaltower-test", "--facerate-test", "--setdoc-test", "--autostop-test", "--buffv2-test", "--fbfix-test", "--townshots", "--town-edit", "--dreamaegis-test", "--ifritset-test", "--dotcmp-test", "--dotreal-test", "--setnet-test", "--orbmech-test", 
	"--bardreal-test", "--bright-shot", "--treasure-makeup-test", "--bmstore-test", "--rlvlook-shot", "--soulproc-test", "--spiritdex-test", "--memcycle-test", "--hang-test", "--bardwpn-test", "--gachatab-test", "--sniperreal-test", "--sparecos-test", "--procfx-test", "--snaremove-test", "--altarwalk-test", "--aruna-test", "--temple-test", "--banishevo-test", "--elemprocs-test", "--dexpow-test", "--hitfx-test", "--markpool-shot", "--townmap-shot", "--towntour-shot", "--bankwin-test", "--townhud-shot", "--moragain-shot", "--oathhud-shot", "--cell-shot", "--elemreal-test", "--chatroom-test", "--towns-test", "--bulksell-test", "--endview-test", "--signumui-test", "--union-test", "--cardtweaks-test", "--einherjar-test", "--horde-test", "--cardstars-test", "--hordearenas-shot", 


	"--rules-test", "--hwfull-test", "--clownrule-shot", "--metrokiel-shot", "--orbital-test", "--ashura-test", "--conclave-test", "--snrule-test", 
	"--glory-test", "--stampede-test", "--hijutsu-test", "--lkdual-test", "--rulechips-shot", "--rulehover-shot", "--akimbo-test", "--drum-test", "--cspad-test", "--doramarea-test", "--absorb-test", "--iconaudit-test", 
	"--faithreal-test", "--mvpreal-test", "--worldmap-shot", "--updbtn-test", 

	"--rush-test", "--rushsim", "--rushpay-test", 

	"--gearlock-test", "--numkeys-test", "--tyrset-test", "--legendfx-test", "--setcmp-test", "--keepsell-test", "--coindupe-test", "--wpfix-test", "--stalefix-test", "--tipfix-test", "--summoncards-test", "--petlove-test", "--petduo-test", "--helgale-test", "--wardhover-test", "--pethud-test", "--petlook2-test", "--petui-test", "--lullaby-test", "--songex-test", "--railgap-test", "--hudclash-test", "--outfitdye-test", "--safearea-test", "--classkit-test", "--temper-test", "--dangerhp-test", "--partyfx-test", "--partyfx-join", "--cardtier-test", 

	"--uifix-test", "--uipass-test", "--soul2-test", 

	"--uic-test", 

	"--wingbind-test", 

	"--hordearena-test", "--hoverside-test", 

	"--uia-test", 

	"--titlepush-test", "--blinkcam-test", 

	"--uie-test", 

	"--uid-test", 

	"--joinask-test", 


	"--dark-test"]





const TEST_MENU_HASH: = "8e5aff7f6c32aefedd1429f1daa0f350520dae88443d1c6ad94303f6f692b4cd"


static func test_menu_ok() -> bool:
	for a in OS.get_cmdline_user_args():
		var s: = str(a)
		if s.begins_with("--test-menu=") and s.substr(12).sha256_text() == TEST_MENU_HASH:
			return true
	return false


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args: = OS.get_cmdline_user_args()
	if "--towersave-test" in args or "--muramasa-test" in args or "--lkgospel-test" in args or "--jobtabs-test" in args or "--kickcast-test" in args or "--bmpad-test" in args or "--trainlab-test" in args or "--buildmgr-test" in args or "--frenzyforge-test" in args or "--touchequip-test" in args or "--crashnote-test" in args or "--kafrawalk-test" in args or "--ymirgift-test" in args or "--kafrapick-test" in args or "--simplemap-test" in args or "--pottransfer-test" in args or "--featured-test" in args or "--smoke" in args or "--ignition-test" in args or "--tgcards-test" in args or "--xmastown-test" in args or "--towerbuff-test" in args or "--festbuff-test" in args or "--trainreset-test" in args or "--trainsafe-test" in args or "--snmult-test" in args or "--pickfix-test" in args or "--hypernovice-test" in args or "--thorset-test" in args or "--gacha-test" in args or "--web-tour" in args or "--evodup-test" in args or "--sideword-test" in args or "--unique-bench" in args or "--rail-test" in args or "--orbit-test" in args or "--towerhud-test" in args or "--seek-test" in args or "--potion-test" in args or "--critnum-test" in args or "--status-test" in args or "--karma-test" in args or "--showcase" in args or "--itch-art" in args or "--clip" in args or "--ui-tour" in args or "--album-tour" in args or "--levelup-tour" in args or "--picks-tour" in args or "--hud-tour" in args or "--menus-tour" in args or "--intro-tour" in args or "--dump-chars" in args or "--save-test" in args or "--clutter-shots" in args or "--quest-tour" in args or "--devname-test" in args or "--debug-test" in args or "--hover-test" in args or "--aura-test" in args or "--townesc-test" in args or "--elword-test" in args or "--stone-test" in args or "--claim-test" in args or "--prochit-test" in args or "--broadcast-test" in args or "--morroc-test" in args or "--guns-test" in args or "--camturn-test" in args or "--gems-test" in args or "--taekwon-test" in args or "--rebirthlv-test" in args or "--wings-test" in args or "--combatfix-test" in args or "--buyclass-test" in args or "--frenzybtn-test" in args or "--navrail-test" in args or "--legends-test" in args or "--fetch-test" in args or "--tower-test" in args or "--face-test" in args or "--naght-test" in args or "--climb-test" in args or "--stairhold-test" in args or "--souls-test" in args or "--uniquebuff-test" in args or "--plague-test" in args or "--harmony-test" in args or "--reach-test" in args or "--heltitle-test" in args or "--harmonyui-test" in args or "--goldporing-test" in args or "--soulsui-test" in args or "--soulicon-dump" in args or "--townbonus-test" in args or "--steelcap-test" in args or "--wb-test" in args or "--wbhud-test" in args or "--wbbuild-test" in args or "--trainpicks-test" in args or "--bare-test" in args or "--wblock-test" in args or "--summonuniq-test" in args or "--ammodot-test" in args or "--qolshots" in args or "--basesoul-test" in args or "--skillcard-shot" in args or "--steeldex-test" in args or "--morrocheavy-test" in args or "--procui-test" in args or "--tradeamount-test" in args or "--storechips-test" in args or "--calc-test" in args or "--tkshield-test" in args or "--offhand-test" in args or "--bulwark-test" in args or "--bulwark-sim" in args or "--buildsui-test" in args or "--reflect-test" in args or "--blueline-test" in args or "--bestmem-test" in args or "--menufix-test" in args or "--queenstorm-test" in args or "--homfalcon-test" in args or "--bestiary-test" in args or "--pickauto-test" in args or "--runlock-test" in args or "--autoore-test" in args or "--itemfx-test" in args or "--downmark-test" in args or "--pin-test" in args or "--tower-art" in args or "--fxsheet-test" in args or "--petalbum-test" in args or "--screens-test" in args or "--eternal-test" in args or "--altar-test" in args or "--altarmap-test" in args or "--angelaura-test" in args or "--fuseloot-test" in args or "--facedupe-test" in args or "--records-test" in args or "--hidpi-test" in args or "--stewbuild-test" in args or "--thiefbow-test" in args or "--mapsets-test" in args or "--picks-test" in args or "--backups-test" in args or "--account-test" in args or "--xmascos-shot" in args or "--dirlook-shot" in args or "--mapcell-shot" in args or "--valenv-test" in args or "--xmasgacha-test" in args or "--keepview-test" in args or "--autoroll-test" in args or "--update-test" in args or "--towerlist-shot" in args or "--townmusic-test" in args or "--keeptower-test" in args or "--quake-test" in args or "--touchsell-test" in args or "--festival-test" in args or "--festskills-test" in args or "--tips-test" in args or "--autoequip-test" in args or "--titles-test" in args or "--padhints-test" in args or "--padnav-test" in args or "--sagebench" in args or "--skillbench" in args or "--prey-shot" in args or "--feat-test" in args or "--towerpace-test" in args or "--sinhands-test" in args or "--karmabar-test" in args or "--taunt-test" in args or "--itempane-test" in args or "--procrogue-test" in args or "--towertraps-test" in args or "--towerevents-test" in args or "--towerwheel-test" in args or "--atlasdemo-test" in args or "--privacy-test" in args or "--esc-test" in args or "--filter-test" in args or "--upgrades-test" in args or "--invfull-test" in args or "--hold-test" in args or "--levels-test" in args or "--portal-test" in args or "--aspd-test" in args or "--arena-map-test" in args or "--arenaflat-test" in args or "--arenasurvey-test" in args or "--crusader-test" in args or "--skillbar-test" in args or "--title-test" in args or "--jobpick-test" in args or "--mvpchest-test" in args or "--npc-test" in args or "--crit-test" in args or "--frenzy-test" in args or "--storm-test" in args or "--guard-test" in args or "--peco-test" in args or "--sig-test" in args or "--charge-test" in args or "--fists-test" in args or "--ninja-test" in args or "--falcon-test" in args or "--clownpick-test" in args or "--startpick-test" in args or "--statmax-test" in args or "--banish-test" in args or "--goldbox-test" in args or "--options-test" in args or "--banishstat-test" in args or "--batch21-test" in args or "--dual-test" in args or "--runopts-test" in args or "--coins-test" in args or "--cleave-test" in args or "--lethal-test" in args or "--combo-test" in args or "--unique-test" in args or "--meter-test" in args or "--tank-test" in args or "--rebirthui-test" in args or "--mvphp-test" in args or "--protect-test" in args or "--pacts-test" in args or "--stagger-pacts-test" in args or "--hordefps-test" in args or "--townsound-test" in args or "--hires-test" in args or "--buffrow-test" in args or "--traps-test" in args or "--merge-test" in args or "--invcut-test" in args or "--chestglow-test" in args or "--streak-test" in args or "--questicon-test" in args or "--gallop-test" in args or "--snare-test" in args or "--shiftcmp-test" in args or "--hypnoui-test" in args or "--heat-test" in args or "--mvpfx-test" in args or "--occult-test" in args or "--monk-test" in args or "--ruwach-test" in args or "--newmaps-test" in args or "--dmg-test" in args or "--diff-test" in args or "--quests-test" in args or "--alch-test" in args or "--smith-test" in args or "--wiz-test" in args or "--hell-test" in args or "--weather-test" in args or "--mvp-icons" in args or "--revive-test" in args or "--raid-mech" in args or "--fxprobe-test" in args or "--train-test" in args or "--asura-test" in args or "--doram-test" in args or "--druid-test" in args or "--lethalboss-test" in args or "--druidweap-test" in args or "--wildbond-test" in args or "--songs-test" in args or "--kage-test" in args or "--partyhud-test" in args or "--coopwin-test" in args or "--chef-test" in args or "--prep-test" in args or "--trailer" in args or "--procs-test" in args or "--selectfps-test" in args or "--inspect-test" in args or "--emotepick-test" in args or "--zoom-test" in args or "--opttabs-test" in args or "--loadart-test" in args or "--charpage-test" in args or "--closeup-test" in args or "--beam-test" in args or "--npcline-test" in args or "--touch-test" in args or "--hordefps-test" in args or "--chanstress" in args or Array(args).any( func(a): return str(a).begins_with("--towernet=")) or Array(args).any( func(a): return str(a).begins_with("--festnet=")) or Array(args).any( func(a): return str(a).begins_with("--chantest=")) or Array(args).any( func(a): return str(a).begins_with("--hotest=")) or Array(args).any( func(a): return str(a).begins_with("--presence=")) or Array(args).any( func(a): return str(a).begins_with("--kicktest=")) or Array(args).any( func(a): return str(a).begins_with("--tradenet=")) or Array(args).any( func(a): return str(a).begins_with("--coop")):
		_name = "profile_test"
	elif TEST_RUNS.any( func(t): return t in args) or Array(args).any( func(a): return str(a).begins_with("--net-sig")):


		_name = "profile_test"
	elif Array(args).any( func(a): return str(a).begins_with("--test-menu")):



		_name = "profile_test"
	elif "--dev-profile" in args:



		_name = "profile_dev"
	elif NetSync.coop_preview():


		_name = "profile_coop"
		if not FileAccess.file_exists("user://profile_coop.json") and FileAccess.file_exists("user://profile.json"):
			DirAccess.copy_absolute(ProjectSettings.globalize_path("user://profile.json"), 
				ProjectSettings.globalize_path("user://profile_coop.json"))
	elif OS.has_feature("editor"):



		_name = "profile_dev"
		if not FileAccess.file_exists("user://profile_dev.json") and FileAccess.file_exists("user://profile.json"):
			DirAccess.copy_absolute(ProjectSettings.globalize_path("user://profile.json"), 
				ProjectSettings.globalize_path("user://profile_dev.json"))
	PATH = "user://%s.json" % _name
	TMP_PATH = "user://%s.tmp" % _name
	BACKUP_PATH = "user://%s.bak.json" % _name
	if _name == "profile_test":

		data = defaults()

		data.settings["onboarded"] = true


		if "--simple-on" in OS.get_cmdline_user_args():
			data.settings["simple_map"] = true
	else:
		load_profile()
	Lang.apply_saved()


func _process(delta: float) -> void :
	if _dirty:

		_timer -= delta * (4.0 if OS.has_feature("web") else 1.0)
		if _timer <= 0.0:
			flush()
	if _flush_pending and Time.get_ticks_msec() - _flushed_at >= CARD_FLUSH_GAP_MS:
		flush()


func _notification(what: int) -> void :
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_EXIT_TREE\
	or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		flush()


static func defaults() -> Dictionary:
	return {
		"version": VERSION, 
		"zeny": 0, 
		"upgrades": {}, 

		"cards": {}, 

		"card_slots": [], 

		"stages": {}, 

		"rebirths": {}, 

		"looks": {}, 

		"unlocked": {}, 

		"classes": {}, 

		"pets": {}, 
		"pet": "", 
		"records": {}, 
		"stats": {"runs": 0, "kills": 0, "mvp_kills": 0, "boss_kills": 0, "play_time": 0.0, 
			"zeny_earned": 0, "cards_found": 0}, 


		"achievements": {}, 

		"ach_claimed": {}, 
		"coins": 0, 

		"seen": {}, 
		"settings": {"music": 0.8, "sfx": 0.8}, 

		"pacts": {}, 
	}




func load_profile() -> void :
	_web_rescue_read()
	var loaded: = _read(PATH)
	if loaded.is_empty():






		loaded = _rescue()
	data = _merge(defaults(), loaded)
	data.version = VERSION
	_remove_iceicle_card()
	_migrate_quests(loaded)
	_migrate_claims(loaded)
	_refund_removed_upgrades()
	_drop_removed_pacts()
	_reset_stats_v2()
	_halve_class_stats()
	_reset_stats_v3()
	_restore_lost_wings()
	_owed_hel_wings()
	_owed_tower_wings()
	_tag_wings()
	_bind_wings()
	_hel_wings_to_waker()
	_one_wings_per_class()
	_hel_requiems_owed()
	own_fists()
	_migrate_quest_eternals()
	_pay_randgris()
	_lock_refined()
	_clamp_refines()
	_seen_stored()
	_drop_lost_gear()
	_reslot_eternals()
	_notes_out()
	_retire_long_builds()
	_rlv_curve_v2()
	_dome_refund()
	if loaded.is_empty() and _name == "profile":
		_import_legacy_records()











func _rlv_curve_v2() -> void :
	if int(data.get("rlv_curve", 0)) >= 2:
		return
	data["rlv_curve"] = 2
	mark_dirty()
	var n: int = GameData.REBIRTH_LV_CLIMBS.size()
	var old_mult: = float(GameData.REBIRTH_LV_CLIMBS[n - 1][0])
	for cid in (data.get("classes", {}) as Dictionary).keys():
		if not GameData.CLASSES.has(str(cid)) or not data.classes[cid] is Dictionary:
			continue
		var prog: = class_progress(str(cid))
		var rlv: = rebirth_lv(str(cid))
		if rlv <= n:
			continue
		var top: = class_max_level(str(cid))
		var climb_at: = func(mult: float, upto: int) -> float:
			var t: = 0.0
			for lv in range(1, upto):
				t += roundi(GameData.class_xp_to_next(lv, 1) * mult)
			return t

		var pool: float = climb_at.call(old_mult, top) * (rlv - n - 1)
		pool += climb_at.call(old_mult, clampi(int(prog.get("level", 1)), 1, top))
		pool += maxf(0.0, float(prog.get("xp", 0))) + maxf(0.0, float(prog.get("rlv_bank", 0)))
		var r: = n + 1
		while r < rlv:
			var c: float = climb_at.call(GameData.rebirth_xp_mult(r), top)
			if pool < c:
				break
			pool -= c
			r += 1
		prog["rlv"] = r
		prog["level"] = 1
		prog["xp"] = 0
		prog.erase("rlv_bank")
		_set_progress(str(cid), prog)
		_climb_class(str(cid), prog, int(pool))
		if r != rlv:
			if not data.get("rlv_recalc") is Dictionary:
				data["rlv_recalc"] = {}
			data.rlv_recalc[str(cid)] = [rlv, r]
			print("Save: %s Rebirth %d -> %d (the new climbs past %d)" % [cid, rlv, r, n])









const DOME_OLD_COINS: = 8000

func _dome_refund() -> void :
	if int(data.get("dome_4k", 0)) >= 1:
		return
	data["dome_4k"] = 1
	mark_dirty()
	var tiers: Array = GameData.TEMPLE_TIERS
	var tp = data.get("temple")
	var tier: = 0
	if tp is Dictionary:
		var tv = (tp as Dictionary).get("tier", 0)
		tier = int(tv) if (tv is int or tv is float) else 0
	if tier < tiers.size():
		return
	var back: = DOME_OLD_COINS - int(tiers[tiers.size() - 1].cost.get("legend_coin", DOME_OLD_COINS))
	if back <= 0:
		return
	add_material("legend_coin", back)
	data["dome_refund"] = back
	print("Save: the dome cost %d Legendary Coins less, %d back" % [back, back])







func _drop_lost_gear() -> void :
	var have: = {}
	for it in storage():
		if it is Dictionary and GameData.ITEMS.has(str(it.get("id", ""))):
			have[str(it.get("uid", ""))] = true
	for cid in loadouts():
		if not loadouts()[cid] is Dictionary:
			continue
		var lo: Dictionary = loadouts()[cid]
		for k in lo.keys():
			if not have.has(str(lo[k])):
				print("Save: %s's starting gear named a piece that is gone (%s), slot cleared" % [cid, k])
				lo.erase(k)
				mark_dirty()






func _notes_out() -> void :
	var s: Dictionary = data.get("settings", {})
	if not s.has("notes_cache"):
		return
	var path: = "user://notes_cache.json"
	if s.notes_cache is Array and not FileAccess.file_exists(path):
		var f: = FileAccess.open(path, FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify(s.notes_cache))
			f.close()
	s.erase("notes_cache")
	mark_dirty()






func _seen_stored() -> void :
	for it in storage():
		if it is Dictionary and GameData.ITEMS.has(str(it.get("id", ""))):
			mark_seen("items", str(it.id))
			if GameData.ITEMS[str(it.id)].get("unique", false):
				mark_seen("uniques", str(it.id))




func _remove_iceicle_card() -> void :
	if _purge_iceicle_card(data):
		mark_dirty()


func _purge_iceicle_card(value: Variant) -> bool:
	var changed: = false
	if value is Dictionary:
		if value.erase("iceicle_card"):
			changed = true
		for key in value.keys():
			var child = value[key]
			if child is Array:
				for i in range(child.size() - 1, -1, -1):
					if str(child[i]) == "iceicle_card":
						child.remove_at(i)
						changed = true
					elif _purge_iceicle_card(child[i]):
						changed = true
			elif _purge_iceicle_card(child):
				changed = true
	elif value is Array:
		for i in range(value.size() - 1, -1, -1):
			if str(value[i]) == "iceicle_card":
				value.remove_at(i)
				changed = true
			elif _purge_iceicle_card(value[i]):
				changed = true
	return changed







const SAVE_KEY: = "Mdg-sv7#Kq2Lz9pXw4Rt"


func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var text: = ""
	var raw: = FileAccess.get_file_as_bytes(path)
	if raw.size() >= 4 and raw.slice(0, 4).get_string_from_ascii() == "GDEC":
		var f: = FileAccess.open_encrypted_with_pass(path, FileAccess.READ, SAVE_KEY)
		if f == null:

			push_warning("Save: %s does not open (edited?)" % path)
			return {}
		text = f.get_as_text()
		f.close()
	else:

		text = raw.get_string_from_utf8()
	var parsed = JSON.parse_string(text)
	return parsed if parsed is Dictionary else {}







func _clamp_refines() -> void :
	var found: = [0, []]
	_clamp_walk(data, found)


	var classes = data.get("classes", {})
	if classes is Dictionary:
		for cid in classes:
			var prog = classes[cid]
			if not prog is Dictionary or not prog.get("stats") is Dictionary or not GameData.CLASSES.has(cid):
				continue
			var used: = 0
			for k in prog.stats:
				var v = prog.stats[k]
				used += int(v) if (v is int or v is float) else 999999
			if used > stat_points(str(cid)) + 10:
				_edit_found(found, "stats %s %d/%d" % [cid, used, stat_points(str(cid))])
	if found[0] > 0:
		push_warning("Save: edited save: %s" % str(found[1]))
		data["gear_edit"] = true

		data["gear_edit_why"] = {"v": str(Updater.version), "why": (found[1] as Array).slice(0, 6)}
		mark_dirty()





	elif bool(data.get("gear_edit", false)) and ( not data.has("gear_edit_why") or _ori_only_mark()):
		data.erase("gear_edit")
		data.erase("gear_edit_why")
		mark_dirty()






func _ori_only_mark() -> bool:
	var w = data.get("gear_edit_why")
	if not w is Dictionary or not w.get("why") is Array or (w.why as Array).is_empty():
		return false
	var rx: = RegEx.create_from_string("^refine \\S+ \\+(\\d+)$")
	for r in w.why:
		var m: = rx.search(str(r))
		if m == null or int(m.get_string(1)) > GameData.MAX_REFINE + GameData.ORI_REFINE_STEP * GameData.MAX_SKILL_LEVEL:
			return false
	return true


func _edit_found(found: Array, why: String) -> void :
	found[0] = int(found[0]) + 1
	if (found[1] as Array).size() < 12:
		(found[1] as Array).append(why)







func _clamp_walk(o, found: Array, cap: int = GameData.MAX_REFINE) -> void :
	if o is Dictionary:


		if o.has("slots") and o.has("card_bag") and not o.has("id") and not o.has("uid"):
			cap = GameData.MAX_REFINE + 2 * GameData.MAX_SKILL_LEVEL
		if o.has("refine") and o.has("id") and (o.refine is int or o.refine is float) and float(o.refine) > cap:









			if float(o.refine) > GameData.MAX_REFINE + GameData.ORI_REFINE_STEP * GameData.MAX_SKILL_LEVEL:
				_edit_found(found, "refine %s +%d" % [str(o.id), int(o.refine)])
				o["refine"] = cap
			elif cap == GameData.SAVED_REFINE_MAX and not o.has("ori_x"):
				o["ori_x"] = int(o.refine) - cap
				o["refine"] = cap
			else:
				o["refine"] = cap


		if o.has("ori_x") and o.has("id"):
			var most: = GameData.ORI_REFINE_STEP * GameData.MAX_SKILL_LEVEL - (GameData.SAVED_REFINE_MAX - GameData.MAX_REFINE)
			o["ori_x"] = clampi(int(o.ori_x) if (o.ori_x is int or o.ori_x is float) else 0, 0, most)


		if o.has("pot") and o.has("id") and (load("res://scripts/core/potential.gd") as GDScript).edited(o.pot):
			_edit_found(found, "pot %s %s" % [str(o.id), JSON.stringify(o.pot).left(80)])

		if o.has("grade_pity") and o.has("id"):
			var gp = o.grade_pity
			if not (gp is int or gp is float) or float(gp) < 0.0 or float(gp) > GameData.GRADE_PITY_MAX:
				o["grade_pity"] = clampi(int(gp) if (gp is int or gp is float) else 0, 0, GameData.GRADE_PITY_MAX)
				_edit_found(found, "grade_pity %s %s" % [str(o.id), str(gp)])
		for k in o:
			if k != "settings":
				_clamp_walk(o[k], found, cap)
	elif o is Array:
		for v in o:
			_clamp_walk(v, found, cap)



func _merge(base: Dictionary, stored: Dictionary) -> Dictionary:
	var out: = base.duplicate(true)
	for k in stored:
		if out.has(k) and out[k] is Dictionary and stored[k] is Dictionary and not out[k].is_empty():
			out[k] = _merge(out[k], stored[k])
		else:
			out[k] = stored[k]
	return out




func _owed_hel_wings() -> void :
	if not data.get("tower") is Dictionary or not (data.tower.get("hel") is Dictionary):
		return
	for cid in (_hel().get("best", {}) as Dictionary):
		if GameData.CLASSES.has(str(cid)) and hel_best(str(cid)) >= GameData.TOWER_FLOORS and not hel_wings().has(str(cid)):
			give_hel_rose(str(cid), false)






func _owed_tower_wings() -> void :



	if data.get("wings_owed_done", false) or not data.get("tower") is Dictionary:
		return
	data["wings_owed_done"] = true
	mark_dirty()
	var due: = {}
	for cid in (_tower().get("best", {}) as Dictionary):
		if tower_best(str(cid)) >= GameData.TOWER_FLOORS:
			due[str(cid)] = true
	if data.tower.get("hel") is Dictionary:
		for cid in (_hel().get("best", {}) as Dictionary):
			if hel_best(str(cid)) >= GameData.TOWER_FLOORS:
				due[str(cid)] = true
	for cid in due:
		if not GameData.CLASSES.has(cid) or tower_wings().has(cid):
			continue
		if not _tower().has("wings"):
			_tower()["wings"] = []
		_tower().wings.append(cid)
		add_to_storage({"id": GameData.TOWER_WINGS, "slots": 0, "cls": cid}, true)
		mark_dirty()





func _tag_wings() -> void :
	var left: Array = tower_wings().duplicate()
	var bare: Array = []
	for it in storage():
		if str(it.get("id", "")) != GameData.TOWER_WINGS:
			continue
		if str(it.get("cls", "")) != "":
			left.erase(str(it.cls))
		else:
			bare.append(it)
	for it in bare:
		if left.is_empty():
			break
		it["cls"] = str(left.pop_front())
		mark_dirty()







func _bind_wings() -> void :
	if data.get("wings_bound", false):
		return
	data["wings_bound"] = true
	data.erase("wing_feathers_spent")
	var pairs: Array = storage().filter( func(st): return str(st.get("id", "")) == GameData.TOWER_WINGS)


	for it in pairs:
		if str(it.get("cls", "")) == "":
			_home_wings(it, pairs)
	for it in pairs:
		var cap: = wing_feathers_earned(str(it.get("cls", "")))
		if int(it.get("refine", 0)) > cap:
			it["refine"] = cap
			data["wings_lowered"] = true
	for cid in loadouts():
		var lo: Dictionary = loadouts()[cid]
		var w: = storage_item(str(lo.get("wings", "")))
		if lo.has("wings") and (w.is_empty() or not wings_of_class(w, str(cid))):
			lo.erase("wings")
	mark_dirty()






func _home_wings(it: Dictionary, pairs: Array) -> String:
	var owned: = pairs.map( func(x): return str(x.get("cls", "")))
	var to: = ""
	for cid in loadouts():
		if to == "" and GameData.CLASSES.has(str(cid)) and class_unlocked(str(cid)) and not owned.has(str(cid)) and str((loadouts()[cid] as Dictionary).get("wings", "")) == str(it.get("uid", "")):
			to = str(cid)
	if to == "":
		for cid in GameData.CLASSES:
			if class_unlocked(cid) and not owned.has(cid) and (to == "" or rebirth_lv(cid) > rebirth_lv(to)):
				to = cid
	if to != "":
		it["cls"] = to
		if not _tower().has("wings"):
			_tower()["wings"] = []
		if not (_tower().wings as Array).has(to):
			_tower().wings.append(to)
	return to











func _hel_wings_to_waker() -> void :
	var t = data.get("tower")
	if not t is Dictionary or not t.get("hel") is Dictionary or not t.hel.get("wings") is Array:
		return
	var wakers: Array = (t.hel.wings as Array).map( func(c): return str(c))
	for it in storage().filter( func(st): return str(st.get("id", "")) == GameData.TOWER_WINGS and bool(st.get("hel", false))):
		var old: = str(it.get("cls", ""))
		if wakers.has(old):
			continue
		var to: = ""
		for cid in wakers:
			if GameData.CLASSES.has(cid) and own_wings(cid).is_empty() and (to == "" or hel_best(cid) > hel_best(to)):
				to = cid
		if to == "":






			var plain: = ""
			for cid in wakers:
				var own: = own_wings(cid)
				if GameData.CLASSES.has(cid) and not own.is_empty() and not bool(own.get("hel", false))\
				and (plain == "" or hel_best(cid) > hel_best(plain)):
					plain = cid
			if plain != "":
				own_wings(plain)["hel"] = true
				it.erase("hel")
				mark_dirty()
			continue
		var uid: = str(it.get("uid", ""))
		it["cls"] = to
		it["refine"] = mini(int(it.get("refine", 0)), wing_feathers_earned(to))
		if not _tower().has("wings"):
			_tower()["wings"] = []
		if not (_tower().wings as Array).has(to):
			_tower().wings.append(to)


		var fresh: = ""
		if GameData.CLASSES.has(old) and own_wings(old).is_empty() and (class_unlocked(old) or _won_wings(old)):
			add_to_storage({"id": GameData.TOWER_WINGS, "slots": 0, "cls": old}, true)
			fresh = str(storage().back().get("uid", ""))
			if not (_tower().wings as Array).has(old):
				_tower().wings.append(old)
		for cid in loadouts():
			var lo: Dictionary = loadouts()[cid]
			if str(lo.get("wings", "")) == uid and str(cid) != to:
				lo.erase("wings")
				if str(cid) == old and fresh != "":
					lo["wings"] = fresh

		if not loadout(to).has("wings"):
			loadout(to)["wings"] = uid
		_unmark_wingless([old])
		mark_dirty()










func _hel_requiems_owed() -> void :
	var wakers: = 0
	for cid in hel_wings():
		if GameData.CLASSES.has(str(cid)):
			wakers += 1
	if wakers <= 0:
		return
	var awake: = storage().filter( func(st): return str(st.get("id", "")) == GameData.TOWER_WINGS and bool(st.get("hel", false))).size()
	var owed: = wakers - awake - material(GameData.HEL_WINGS_ITEM)
	if owed > 0:
		add_material(GameData.HEL_WINGS_ITEM, owed)
		mark_dirty()















func _one_wings_per_class() -> void :
	var pairs: Array = storage().filter( func(st): return str(st.get("id", "")) == GameData.TOWER_WINGS)
	var spare: Array = []
	for it in pairs:
		var cls: = str(it.get("cls", ""))
		if not GameData.CLASSES.has(cls) or ( not class_unlocked(cls) and not _won_wings(cls)) or str(own_wings(cls).get("uid", "")) != str(it.get("uid", "")):
			spare.append(it)
	if spare.is_empty():
		return
	var gone: = {"pairs": 0, "tears": 0, "cards": 0}
	var left: Array = []
	for it in spare:
		left.append(str(it.get("cls", "")))
		var to: = _home_wings(it, pairs)
		if to != "":
			it["refine"] = mini(int(it.get("refine", 0)), wing_feathers_earned(to))
			continue



		var tears: = 0
		var pot = it.get("pot")
		if pot is Dictionary and pot.get("lines") is Array:
			for l in (pot.lines as Array).slice(0, 3):
				if l is Dictionary and int(l.get("t", 0)) >= GameData.POTENTIAL_TIERS.size() and bool(l.get("p", false)):
					tears += 1
		if tears > 0:
			add_material("hel_tear", tears)
		for c in (it.get("cards", []) as Array if it.get("cards") is Array else []):
			if GameData.CARDS.has(str(c)):
				data.cards[str(c)] = int(data.cards.get(str(c), 0)) + 1
				gone.cards += 1
		gone.pairs += 1
		gone.tears += tears
		pairs.erase(it)
		remove_from_storage(str(it.get("uid", "")))
	if gone.pairs > 0:
		var note: Dictionary = data.get("wings_retired", {}) if data.get("wings_retired") is Dictionary else {}
		for k in gone:
			note[k] = int(note.get(k, 0)) + int(gone[k])
		data["wings_retired"] = note
	_unmark_wingless(left)

	for cid in loadouts():
		var lo: Dictionary = loadouts()[cid]
		var w: = storage_item(str(lo.get("wings", "")))
		if lo.has("wings") and (w.is_empty() or not wings_of_class(w, str(cid))):
			lo.erase("wings")
			var own: = own_wings(str(cid))
			if not own.is_empty():
				lo["wings"] = str(own.uid)
	mark_dirty()






func _unmark_wingless(classes: Array) -> void :
	var t = data.get("tower")
	if not t is Dictionary or not t.get("wings") is Array:
		return
	for c in classes:
		var cid: = str(c)
		if cid != "" and (t.wings as Array).has(cid) and not _won_wings(cid) and own_wings(cid).is_empty():
			(t.wings as Array).erase(cid)
			mark_dirty()




func _won_wings(class_id: String) -> bool:
	var t = data.get("tower")
	if not t is Dictionary:
		return false
	if t.get("best") is Dictionary and int(t.best.get(class_id, 0)) >= GameData.TOWER_FLOORS:
		return true
	return t.get("hel") is Dictionary and t.hel.get("best") is Dictionary and int(t.hel.best.get(class_id, 0)) >= GameData.TOWER_FLOORS







func own_wings(class_id: String) -> Dictionary:
	var best: = {}
	var top: = -1
	var worn: = str((loadouts().get(class_id, {}) as Dictionary).get("wings", ""))
	for it in storage():
		if class_id == "" or str(it.get("id", "")) != GameData.TOWER_WINGS or str(it.get("cls", "")) != class_id:
			continue
		var score: = (1000 if bool(it.get("hel", false)) else 0) + int(it.get("refine", 0)) * 4 + (1 if str(it.get("uid", "")) == worn else 0)
		if score > top:
			top = score
			best = it
	return best



static func wings_of_class(it: Dictionary, class_id: String) -> bool:
	if GameData.MOD_WINGS_FREE:
		return true
	var cls: = str(it.get("cls", ""))
	return cls == "" or cls == class_id


# [MOD] The class whose Rebirth feathers this pair drains: its `cls`, or, for a pair nobody claimed, the
# class that has it in its Equipo inicial. "" = loose pair in a box, no pool to pay with.
func wings_pool(it: Dictionary) -> String:
	var cls: = str(it.get("cls", ""))
	if GameData.CLASSES.has(cls):
		return cls
	return wings_worn_by(str(it.get("uid", "")))



# The class that wears this stored pair in its Equipo inicial, "" when nobody does.
func wings_worn_by(uid: String) -> String:
	if uid == "":
		return ""
	for cid in loadouts():
		if str((loadouts()[cid] as Dictionary).get("wings", "")) == uid:
			return str(cid)
	return ""



# The feather level `class_id` has bought with its own Rebirths (it sits on whichever pair it claims).
func wings_level(class_id: String) -> int:
	var lv: = 0
	for it in storage():
		if str(it.get("id", "")) == GameData.TOWER_WINGS and str(it.get("cls", "")) == class_id:
			lv = maxi(lv, int(it.get("refine", 0)))
	return lv



func wings_owned_by(class_id: String) -> bool:
	for it in storage():
		if str(it.get("id", "")) == GameData.TOWER_WINGS and wings_pool(it) == class_id:
			return true
	return false



# [MOD] Put `uid` on `class_id` and carry the class's whole feather level onto it. The pair it came from
# goes back to +0 and loses its claim, so `wing_feathers(class_id)` (earned - spent) is unchanged: no
# feather is created or destroyed, it only moves to the wings the class actually wears.
func wings_give(class_id: String, uid: String) -> void :
	var it: = storage_item(uid)
	if it.is_empty() or str(it.get("id", "")) != GameData.TOWER_WINGS:
		return
	var lv: = mini(wings_level(class_id), wing_feathers_earned(class_id))
	for o in storage():
		if str(o.get("id", "")) != GameData.TOWER_WINGS or str(o.get("cls", "")) != class_id or str(o.get("uid", "")) == uid:
			continue
		o["refine"] = 0
		o.erase("cls")
	it["refine"] = lv
	it["cls"] = class_id
	mark_dirty()





func _restore_lost_wings() -> void :
	if data.get("wings_restored", false) or not data.get("tower") is Dictionary:
		return
	data["wings_restored"] = true
	var owed: = (data.tower.get("wings", []) as Array).size() - storage().filter( func(st): return str(st.get("id", "")) == GameData.TOWER_WINGS).size()
	for i in owed:
		add_to_storage({"id": GameData.TOWER_WINGS, "slots": 0}, true)
	mark_dirty()


func _import_legacy_records() -> void :
	var legacy: = _read(LEGACY_RECORDS)
	if legacy.is_empty():
		return
	data.records = legacy
	mark_dirty()


func mark_dirty() -> void :
	_dirty = true
	_timer = DEBOUNCE
	changed.emit()






func flush() -> void :
	_flush_pending = false
	if not _dirty:
		return
	_dirty = false
	_flushed_at = Time.get_ticks_msec()
	if OS.has_feature("web") and data.get("settings") is Dictionary:

		data.settings["save_seq"] = int(data.settings.get("save_seq", 0)) + 1
	var file: = FileAccess.open_encrypted_with_pass(TMP_PATH, FileAccess.WRITE, SAVE_KEY)
	if file == null:
		push_error("Save: cannot write %s (%s)" % [TMP_PATH, error_string(FileAccess.get_open_error())])
		return
	file.store_string(JSON.stringify(data))
	file.close()
	if FileAccess.file_exists(PATH) and DirAccess.rename_absolute(PATH, BACKUP_PATH) != OK:
		DirAccess.copy_absolute(PATH, BACKUP_PATH)
	var err: = DirAccess.rename_absolute(TMP_PATH, PATH)
	if err != OK:
		push_error("Save: rename failed (%s)" % error_string(err))
		return
	_snapshot()





func _rescue() -> Dictionary:
	for path in [TMP_PATH, BACKUP_PATH]:
		var d: = _read(path)
		if not d.is_empty():
			push_warning("Save: %s missing or unreadable, loaded %s" % [PATH, path])
			mark_dirty()
			return d
	for f in _snapshots(true):
		var d: = _read(SNAP_DIR.path_join(f))
		if not d.is_empty():
			push_warning("Save: %s missing or unreadable, loaded the snapshot %s" % [PATH, f])
			mark_dirty()
			return d
	return {}







const SNAP_DIR: = "user://save_snapshots"
const SNAP_EVERY_MS: = 20 * 60 * 1000
const SNAPS_KEPT: = 10
var _snap_at: = -1


func _snapshot() -> void :
	if _name == "profile_test":
		return
	var now: = Time.get_ticks_msec()
	if _snap_at >= 0 and now - _snap_at < SNAP_EVERY_MS:
		return
	var stats: Dictionary = data.get("stats", {}) if data.get("stats") is Dictionary else {}
	var played: = int(float(stats.get("play_time", 0.0)))

	if int(stats.get("runs", 0)) == 0 and played < 120:
		return
	_snap_at = now
	DirAccess.make_dir_recursive_absolute(SNAP_DIR)
	var dest: = SNAP_DIR.path_join("%s_%d_%d.json" % [_name, int(Time.get_unix_time_from_system()), played])
	if DirAccess.copy_absolute(PATH, dest) != OK:
		push_warning("Save: no snapshot (%s)" % dest)
		return
	var files: = _snapshots(false)
	var best: = ""
	var most: = -1
	for f in files:
		var p: = _snap_played(f)
		if p > most:
			most = p
			best = f
	var extra: = files.size() - SNAPS_KEPT
	for f in files:
		if extra <= 0:
			break
		if f != best:
			DirAccess.remove_absolute(SNAP_DIR.path_join(f))
			extra -= 1



func _snapshots(newest_first: bool) -> Array:
	var files: = Array(DirAccess.get_files_at(SNAP_DIR)).filter( func(n): return _snap_of(str(n)) == _name)
	files.sort_custom( func(a, b): return _snap_time(a) < _snap_time(b))
	if newest_first:
		files.reverse()
	return files




static func _snap_of(f: String) -> String:
	if f.get_extension() != "json":
		return ""
	var parts: = f.get_basename().split("_")
	if parts.size() < 3 or not parts[parts.size() - 1].is_valid_int() or not parts[parts.size() - 2].is_valid_int():
		return ""
	return "_".join(parts.slice(0, parts.size() - 2))


static func _snap_time(f: String) -> int:
	var parts: = f.get_basename().split("_")
	return int(parts[parts.size() - 2]) if parts.size() >= 3 else 0


static func _snap_played(f: String) -> int:
	var parts: = f.get_basename().split("_")
	return int(parts[parts.size() - 1]) if parts.size() >= 3 else 0







const WEB_RESCUE: = "midgard_rescue_"
func web_rescue_write() -> void :
	if not OS.has_feature("web") or not FileAccess.file_exists(PATH):
		return
	var win: = JavaScriptBridge.get_interface("window")
	if win == null:
		return
	JavaScriptBridge.eval("window.__midgard_put = window.__midgard_put || function(k, v) { try { localStorage.setItem(k, v); return true; } catch (e) { return false; } };", true)
	win.__midgard_put(WEB_RESCUE + _name, Marshalls.raw_to_base64(FileAccess.get_file_as_bytes(PATH)))


func _web_rescue_read() -> void :
	if not OS.has_feature("web"):
		return
	var b64: = str(JavaScriptBridge.eval("(function() { try { return localStorage.getItem('%s') || ''; } catch (e) { return ''; } })()" % (WEB_RESCUE + _name), true))
	if b64 == "" or b64 == "<null>":
		return
	var tmp: = "user://%s.rescue" % _name
	var f: = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_buffer(Marshalls.base64_to_raw(b64))
	f.close()
	var rescued: = _read(tmp)
	var mine: = _read(PATH)
	var seq: = func(d: Dictionary) -> int:
		return int((d.get("settings", {}) as Dictionary).get("save_seq", 0)) if d.get("settings") is Dictionary else 0
	if not rescued.is_empty() and int(seq.call(rescued)) > int(seq.call(mine)):
		print("Save: newer copy from the last closed tab (seq %d over %d)" % [int(seq.call(rescued)), int(seq.call(mine))])
		DirAccess.copy_absolute(tmp, PATH)
	DirAccess.remove_absolute(tmp)


func reset_profile() -> void :
	data = defaults()
	mark_dirty()
	flush()




func reset_progress() -> void :
	var settings: Dictionary = data.get("settings", {}).duplicate(true)
	data = defaults()
	data.settings = settings
	mark_dirty()
	flush()




func record(class_id: String, run_time: float, victory: bool) -> Dictionary:
	var previous: Dictionary = data.records.get(class_id, {})
	var best_time: = maxf(run_time, float(previous.get("time", 0.0)))
	var best_victory: = victory or bool(previous.get("victory", false))
	data.records[class_id] = {"time": best_time, "victory": best_victory, 
		"runs": int(previous.get("runs", 0)) + 1}
	data.stats.runs += 1
	data.stats.play_time += run_time
	mark_dirty()
	flush()
	return {"time": best_time, "victory": best_victory}


func best(class_id: String) -> Dictionary:
	var r: Dictionary = data.records.get(class_id, {})
	return {"time": float(r.get("time", 0.0)), "victory": bool(r.get("victory", false))}




func zeny() -> int:
	return int(data.zeny)


func add_zeny(amount: int) -> void :
	if amount <= 0:
		return
	data.zeny = int(data.zeny) + amount
	data.stats.zeny_earned += amount
	mark_dirty()


func spend(amount: int) -> bool:
	if amount > zeny():
		return false
	data.zeny = zeny() - amount
	data.stats["zeny_spent"] = int(data.stats.get("zeny_spent", 0)) + amount
	mark_dirty()
	flush()
	return true




func pay(amount: int) -> bool:
	if amount > zeny():
		return false
	data.zeny = zeny() - amount
	mark_dirty()
	return true





func stat(key: String) -> float:
	return float(data.stats.get(key, 0))


func bump(key: String, n: = 1.0) -> void :
	data.stats[key] = float(data.stats.get(key, 0)) + n
	mark_dirty()





func card_misses(card: String) -> int:
	var d = data.get("card_pity", {})
	return int(d.get(card, 0)) if d is Dictionary else 0


func set_card_misses(card: String, n: int) -> void :
	if not data.get("card_pity", null) is Dictionary:
		data["card_pity"] = {}
	if n <= 0:
		(data.card_pity as Dictionary).erase(card)
	else:
		data.card_pity[card] = n
	mark_dirty()



func stat_max(key: String, v: float) -> void :
	if v > stat(key):
		data.stats[key] = v
		mark_dirty()



func mark_seen(set_name: String, id: String) -> void :
	if not data.seen.has(set_name):
		data.seen[set_name] = {}
	if not data.seen[set_name].has(id):
		data.seen[set_name][id] = true
		mark_dirty()


func has_seen(set_name: String, id: String) -> bool:
	return (data.seen.get(set_name, {}) as Dictionary).has(id)


func seen_count(set_name: String) -> int:
	return (data.seen.get(set_name, {}) as Dictionary).size()


func achieved(id: String) -> bool:
	return bool(data.achievements.get(id, false))



func complete_achievement(id: String, _coins: = 0) -> void :
	data.achievements[id] = true
	mark_dirty()


func claimed(id: String) -> bool:
	return bool(data.get("ach_claimed", {}).get(id, false))



func unclaimed_achievements() -> Array:
	return GameData.ACHIEVEMENTS.keys().filter( func(id): return achieved(id) and not claimed(id))




func claim_achievement(id: String) -> int:
	if not achieved(id) or claimed(id) or not GameData.ACHIEVEMENTS.has(id):
		return 0
	if not data.has("ach_claimed"):
		data["ach_claimed"] = {}
	data.ach_claimed[id] = true
	var c: = int(GameData.ACHIEVEMENTS[id].coins)
	data.coins = int(data.coins) + c
	mark_dirty()
	return c



func _migrate_claims(loaded: Dictionary) -> void :
	if loaded.has("ach_claimed"):
		return
	data["ach_claimed"] = {}
	for id in (data.achievements as Dictionary):
		if bool(data.achievements[id]):
			data.ach_claimed[id] = true



func coins() -> int:
	return int(data.get("coins", 0))



func add_coins(n: int) -> void :
	if n <= 0:
		return
	data["coins"] = coins() + n
	mark_dirty()



func spend_coins(n: int) -> bool:
	if n < 0 or coins() < n:
		return false
	data["coins"] = coins() - n
	mark_dirty()
	return true


func add_kills(n: int) -> void :
	data.stats.kills += n
	mark_dirty()


func add_boss_kill() -> void :
	data.stats.boss_kills += 1
	mark_dirty()




func upgrade_level(id: String) -> int:
	return int(data.upgrades.get(id, 0))



func upgrade_active(id: String) -> int:
	return upgrade_level(id) if upgrade_on(id) else 0


func upgrade_on(id: String) -> bool:
	return not (setting("upgrades_off", []) as Array).has(id)



func set_upgrade_on(id: String, on: bool) -> void :
	var off: Array = (setting("upgrades_off", []) as Array).duplicate()
	off.erase(id)
	if not on:
		off.append(id)
	set_setting("upgrades_off", off)


func set_upgrade_level(id: String, level: int) -> void :
	data.upgrades[id] = level
	mark_dirty()
	flush()




func has_card(id: String) -> bool:



	return int(data.cards.get(id, 0)) > 0 or eternal(id) > 0 or card_star(id) > 0





func eternal(id: String) -> int:
	return int(data.get("eternal", {}).get(id, 0))



func eternal_used(id: String) -> int:
	var n: = 0
	for it in storage():
		n += (it.get("eternal", []) as Array).count(id)
	return n


func eternal_free(id: String) -> int:
	return eternal(id) - eternal_used(id)



func card_copies(id: String) -> int:
	return int(data.cards.get(id, 0))



func fusible_count() -> int:
	return GameData.CARDS.keys().filter( func(c): return can_fuse(c)).size()


func can_fuse(id: String) -> bool:
	return card_copies(id) >= GameData.fuse_cost(id)



func daily_bonus_ready() -> bool:
	return str(setting("daily_run", "")) != Time.get_date_string_from_system()




func new_fusible() -> int:
	var seen: Array = setting("fuse_seen", [])
	return GameData.CARDS.keys().filter( func(c): return can_fuse(c) and not seen.has(c)).size()



func see_fusible() -> void :
	set_setting("fuse_seen", GameData.CARDS.keys().filter( func(c): return can_fuse(c)))



func fuse_card(id: String) -> bool:
	if not can_fuse(id):
		return false
	data.cards[id] = card_copies(id) - GameData.fuse_cost(id)
	if not data.has("eternal"):
		data["eternal"] = {}
	data.eternal[id] = eternal(id) + 1
	mark_dirty()
	flush()
	return true






func fuse_all_cards() -> Array:
	var out: Array = []
	for id in GameData.CARDS:
		var cost: = GameData.fuse_cost(id)
		var times: = card_copies(id) / cost if cost > 0 else 0
		if times <= 0:
			continue
		data.cards[id] = card_copies(id) - times * cost
		if not data.has("eternal"):
			data["eternal"] = {}
		data.eternal[id] = eternal(id) + times
		out.append([id, times])
	if not out.is_empty():
		mark_dirty()
		flush()
	return out



func card_star(id: String) -> int:
	return int(data.get("card_stars", {}).get(id, 0))


func card_stars() -> Dictionary:
	return data.get("card_stars", {})



func card_star_cost(id: String) -> Array:
	var s: = card_star(id)
	if s >= GameData.CARD_STAR_MAX or not GameData.CARDS.has(id):
		return []
	var tier: = GameData.card_tier(id)
	return [int(GameData.CARD_STAR_COPIES[tier][s]), int(GameData.CARD_STAR_ZENY[tier][s])]




func card_star_up(id: String) -> String:
	var cost: = card_star_cost(id)
	if cost.is_empty():
		return "max"
	if eternal_free(id) < int(cost[0]):
		return "copies"
	if zeny() < int(cost[1]):
		return "zeny"
	if not spend(int(cost[1])):
		return "zeny"
	data.eternal[id] = eternal(id) - int(cost[0])
	if not data.has("card_stars"):
		data["card_stars"] = {}
	data.card_stars[id] = card_star(id) + 1
	mark_dirty()
	flush()
	return ""








func card_star_plan() -> Dictionary:
	var used: = {}
	for it in storage():
		for c in it.get("eternal", []):
			used[c] = int(used.get(c, 0)) + 1
	var steps: Array = []
	var ete: Dictionary = data.get("eternal", {})
	for id in ete:
		if not GameData.CARDS.has(id):
			continue
		var free: = int(ete[id]) - int(used.get(id, 0))
		var tier: = GameData.card_tier(id)
		for s in range(card_star(id), GameData.CARD_STAR_MAX):
			var copies: = int(GameData.CARD_STAR_COPIES[tier][s])
			if free < copies:
				break
			free -= copies
			steps.append([int(GameData.CARD_STAR_ZENY[tier][s]), s, str(id), copies])


	steps.sort_custom( func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var left: = zeny()
	var up: = {}
	var n_copies: = 0
	var n_zeny: = 0
	for st in steps:
		if int(st[0]) > left:
			break
		left -= int(st[0])
		n_zeny += int(st[0])
		n_copies += int(st[3])
		up[st[2]] = int(up.get(st[2], 0)) + 1
	var stars: = 0
	for id in up:
		stars += int(up[id])
	return {"up": up, "stars": stars, "cards": up.size(), "copies": n_copies, "zeny": n_zeny}




func card_star_up_all() -> Dictionary:
	var plan: = card_star_plan()
	if int(plan.stars) <= 0 or not spend(int(plan.zeny)):
		return {}
	if not data.has("card_stars"):
		data["card_stars"] = {}
	for id in plan.up:
		var tier: = GameData.card_tier(str(id))
		var s0: = card_star(str(id))
		var spent: = 0
		for k in int(plan.up[id]):
			spent += int(GameData.CARD_STAR_COPIES[tier][s0 + k])
		data.eternal[id] = eternal(str(id)) - spent
		data.card_stars[id] = s0 + int(plan.up[id])
	mark_dirty()
	flush()
	return plan



func eternal_room(it: Dictionary) -> int:
	return Equipment.sockets(it) - (it.get("eternal", []) as Array).size()


func can_set_eternal(uid: String, id: String) -> bool:



	if eternal(id) <= 0:
		return false
	var it: = storage_item(uid)
	return not it.is_empty() and eternal_room(it) > 0 and Equipment.card_fits(it, id)\
	and eternal_free(id) > 0




func eternal_used_all() -> Dictionary:
	var out: = {}
	for it in storage():
		for c in it.get("eternal", []):
			out[c] = int(out.get(c, 0)) + 1
	return out


func set_eternal(uid: String, id: String) -> bool:
	if not can_set_eternal(uid, id):
		return false
	var it: = storage_item(uid)
	if not it.has("eternal"):
		it["eternal"] = []
	it.eternal.append(id)
	mark_dirty()
	flush()
	return true


func unset_eternal_price(id: String) -> int:
	return int(GameData.ETERNAL_UNSOCKET_ZENY[GameData.card_tier(id)])





func unset_eternal(uid: String, index: int, free: = false) -> bool:
	var it: = storage_item(uid)
	if it.is_empty() or index < 0 or index >= (it.get("eternal", []) as Array).size():
		return false
	if not free and not spend(unset_eternal_price(str(it.eternal[index]))):
		return false
	it.eternal.remove_at(index)
	mark_dirty()
	flush()
	return true



func add_card(id: String) -> bool:
	if id == "":
		return false
	var count: = int(data.cards.get(id, 0))



	var was_owned: = has_card(id)
	data.cards[id] = count + 1
	data.stats.cards_found += 1
	mark_dirty()
	if GameData.has_meta("card_flush_v1"):
		flush()
	else:
		flush_soon()
	return not was_owned




func flush_soon() -> void :
	if Time.get_ticks_msec() - _flushed_at >= CARD_FLUSH_GAP_MS:
		flush()
	else:
		_flush_pending = true



# [MOD] mod-v25: the same bookkeeping for n copies at once - one dirty flag and, unlike add_card() above,
# NO immediate flush(). A horde run collects tens of thousands of copies (the v24 probe said 40 372 rows in
# one run) and this profile is ~1 MB, so a write per copy is tens of GB of JSON + AES per run.
# `add_zeny()` - the hottest counter in the game - already uses the mark_dirty()-only pattern for the same
# reason. Nothing is lost: Save._process() flushes the flag within DEBOUNCE (2 s) and _notification() flushes
# on window close, pause, focus-out and exit, so the worst case is the last 2 s of cards - the shipped
# exposure for zeny, ore, xp and every other hot counter.
func add_cards(id: String, n: int) -> bool:
	if id == "" or n <= 0:
		return false
	var was_owned: = has_card(id)
	data.cards[id] = int(data.cards.get(id, 0)) + n
	data.stats.cards_found += n
	mark_dirty()
	return not was_owned


func equipped_cards() -> Array:
	return data.card_slots.duplicate()


func set_equipped_cards(ids: Array) -> void :
	data.card_slots = ids.duplicate()
	mark_dirty()
	flush()




func class_unlocked(class_id: String) -> bool:
	return not GameData.CLASSES[class_id].has("unlock_cost") or bool(data.get("unlocked", {}).get(class_id, false))


func unlock_class(class_id: String) -> bool:
	if class_unlocked(class_id) or not spend(int(GameData.CLASSES[class_id].unlock_cost)):
		return false
	if not data.has("unlocked"):
		data.unlocked = {}
	data.unlocked[class_id] = true
	own_fists()
	mark_dirty()
	flush()
	return true




func class_progress(class_id: String) -> Dictionary:
	var out: = {"level": 1, "xp": 0, "stats": {}}
	var stored = data.get("classes", {}).get(class_id, {})
	if stored is Dictionary:
		for k in stored:
			out[k] = stored[k]
	return out


func _set_progress(class_id: String, prog: Dictionary) -> void :
	if not data.has("classes"):
		data.classes = {}
	data.classes[class_id] = prog
	mark_dirty()





func add_class_xp(class_id: String, amount: int, k: = 1.0) -> int:
	var prog: = class_progress(class_id)
	var gained: = 0

	var catchup: = catchup_mult(class_id)
	amount = roundi(amount * catchup * k)







	var rlv: = rebirth_lv(class_id)
	var keep: = false
	if rlv > 0 and rlv < GameData.REBIRTH_LV_REWARDS:
		var climb: = class_climb_xp(class_id)
		var share: = roundi(climb * GameData.rebirth_run_share(rlv) * catchup * k)
		if amount > share:
			amount = mini(roundi(climb * catchup), share + roundi((amount - share) * GameData.REBIRTH_SOFT_OVER))
		keep = catchup > 1.0
	gained = _climb_class(class_id, prog, amount, keep)
	flush()
	return gained










func _climb_class(class_id: String, prog: Dictionary, amount: int, keep: = false) -> int:
	var gained: = 0
	prog.xp = int(prog.xp) + amount
	while int(prog.level) < class_max_level(class_id) and int(prog.xp) >= class_xp_need(class_id, int(prog.level)):
		prog.xp = int(prog.xp) - class_xp_need(class_id, int(prog.level))
		prog.level = int(prog.level) + 1
		gained += 1
	if int(prog.level) >= class_max_level(class_id):
		if (keep or rebirth_lv(class_id) >= GameData.REBIRTH_LV_REWARDS) and int(prog.xp) > 0:
			prog["rlv_bank"] = int(prog.get("rlv_bank", 0)) + int(prog.xp)
		prog.xp = 0
	_set_progress(class_id, prog)
	return gained



func rebirth_bank(class_id: String) -> int:
	return maxi(0, int(class_progress(class_id).get("rlv_bank", 0)))



func class_stats(class_id: String) -> Dictionary:
	return class_progress(class_id).stats


func free_points(class_id: String) -> int:
	var prog: = class_progress(class_id)
	var used: = 0
	for k in prog.stats:
		used += int(prog.stats[k])
	return stat_points(class_id) - used




func stat_points(class_id: String) -> int:
	return (points_level(class_id) - 1) / GameData.CLASS_LEVELS_PER_POINT + pact_value(class_id, "points")




func points_level(class_id: String) -> int:
	var lv: = int(class_progress(class_id).level)
	return maxi(lv, class_max_level(class_id)) if rebirth_lv(class_id) > 0 else lv




func rebirth_lv(class_id: String) -> int:
	return clampi(int(class_progress(class_id).get("rlv", 0)), 0, GameData.REBIRTH_LV_CAP)



func best_rebirth_lv() -> int:
	var best: = 0
	for cid in data.get("classes", {}):
		if GameData.CLASSES.has(cid):
			best = maxi(best, rebirth_lv(str(cid)))
	return best




func catchup_mult(class_id: String) -> float:
	return GameData.REBIRTH_CATCHUP if GameData.CLASSES.has(class_id) and rebirth_lv(class_id) < best_rebirth_lv() else 1.0



func class_xp_need(class_id: String, level: int) -> int:
	var rlv: = rebirth_lv(class_id)
	return roundi(GameData.class_xp_to_next(level, rlv) * GameData.rebirth_xp_mult(rlv))



func class_climb_xp(class_id: String) -> int:
	var total: = 0
	for lv in range(1, class_max_level(class_id)):
		total += class_xp_need(class_id, lv)
	return total




func rebirth_lv_ready(class_id: String) -> bool:
	var top: bool = is_reborn(class_id) or GameData.CLASSES[class_id].get("no_rebirth", false)
	return top and rebirth_lv(class_id) < GameData.REBIRTH_LV_CAP\
	and int(class_progress(class_id).level) >= class_max_level(class_id)






func rebirth_lv_ready_with(class_id: String, amount: int, k: = 1.0) -> bool:
	if not GameData.CLASSES.has(class_id):
		return false
	if rebirth_lv_ready(class_id):
		return true
	var top: bool = is_reborn(class_id) or GameData.CLASSES[class_id].get("no_rebirth", false)
	if not top or rebirth_lv(class_id) >= GameData.REBIRTH_LV_CAP:
		return false
	var catchup: = catchup_mult(class_id)
	amount = roundi(amount * catchup * k)
	var rlv: = rebirth_lv(class_id)
	if rlv > 0 and rlv < GameData.REBIRTH_LV_REWARDS:
		var climb: = class_climb_xp(class_id)
		var share: = roundi(climb * GameData.rebirth_run_share(rlv) * catchup * k)
		if amount > share:
			amount = mini(roundi(climb * catchup), share + roundi((amount - share) * GameData.REBIRTH_SOFT_OVER))
	var lv: = int(class_progress(class_id).level)
	var xp: = int(class_progress(class_id).xp) + amount
	var top_lv: = class_max_level(class_id)
	while lv < top_lv and xp >= class_xp_need(class_id, lv):
		xp -= class_xp_need(class_id, lv)
		lv += 1
	return lv >= top_lv








func wing_feathers(class_id: = "") -> int:
	if class_id == "":
		var all: = 0
		for cid in GameData.CLASSES:
			all += wing_feathers(cid)
		return all

	var used: = int(own_wings(class_id).get("refine", 0))
	return maxi(0, wing_feathers_earned(class_id) - used)



func wing_feathers_earned(class_id: String) -> int:
	return mini(rebirth_lv(class_id), GameData.REBIRTH_LV_REWARDS) if GameData.CLASSES.has(class_id) else 0





func refine_wings(uid: String) -> bool:
	var it: = storage_item(uid)
	# [MOD] a claimed pair pays with its own class's feathers; an unclaimed one pays with the wearer's, and a
	# pair nobody wears has no pool - the shipped check would have asked wing_feathers("") = the GLOBAL sum.
	if GameData.MOD_WINGS_TRANSFER and not it.is_empty() and str(it.get("id", "")) == GameData.TOWER_WINGS:
		var pool: = wings_pool(it)
		if pool == "":
			return false
		if pool != str(it.get("cls", "")):
			it["cls"] = pool
	var cls: = str(it.get("cls", ""))
	if it.is_empty() or str(it.get("id", "")) != GameData.TOWER_WINGS or not GameData.CLASSES.has(cls) or str(own_wings(cls).get("uid", "")) != uid or wing_feathers(cls) <= 0:
		return false
	if int(it.get("refine", 0)) >= GameData.WING_REFINE_MAX:
		return false
	it["refine"] = int(it.get("refine", 0)) + 1
	mark_dirty()
	flush()
	return true







func _tower() -> Dictionary:
	if not data.has("tower"):
		data["tower"] = {"builds": [], "best": {}, "top": 0, "rewards": []}
	return data.tower



func tower_builds() -> Array:
	return _tower().builds







func retired_builds() -> Array:
	var t: = _tower()
	if not t.get("retired") is Array:
		t["retired"] = []
	return t.retired


func _retire_long_builds() -> void :
	var b: Array = _tower().builds
	var moved: = 0
	for i in range(b.size() - 1, -1, -1):
		if b[i] is Dictionary and int((b[i] as Dictionary).get("cut", 0)) < GameData.BUILD_CUT_AT:
			retired_builds().push_front(b[i])
			b.remove_at(i)
			moved += 1
	if moved > 0:
		mark_dirty()


func drop_retired_build(snap: Dictionary) -> void :
	var r: = retired_builds()
	for i in range(r.size() - 1, -1, -1):
		if is_same(r[i], snap):
			r.remove_at(i)
			mark_dirty()
			flush()
			return





const TOWER_BUILDS_MAX: = 10




const TOWER_LOCKED_MAX: = 10


func add_tower_build(snap: Dictionary) -> void :
	var b: Array = _tower().builds
	b.append(snap)

	while b.filter( func(x): return not build_locked(x)).size() > TOWER_BUILDS_MAX:
		for i in b.size():
			if not build_locked(b[i]):
				b.remove_at(i)
				break
	mark_dirty()
	flush()


func build_locked(snap: Dictionary) -> bool:
	return bool(snap.get("locked", false))


func locked_builds() -> int:
	return _tower().builds.filter( func(x): return build_locked(x)).size()



func set_build_locked(snap: Dictionary, on: bool) -> bool:
	if on and not build_locked(snap) and locked_builds() >= TOWER_LOCKED_MAX:
		return false
	if on:
		snap["locked"] = true
	else:
		snap.erase("locked")

	var b: Array = _tower().builds
	while b.filter( func(x): return not build_locked(x)).size() > TOWER_BUILDS_MAX:
		for i in b.size():
			if not build_locked(b[i]):
				b.remove_at(i)
				break
	mark_dirty()
	flush()
	return true





const BUILD_LABEL_MAX: = 24


func build_label(snap: Dictionary) -> String:
	return str(snap.get("label", ""))



func set_build_label(snap: Dictionary, text: String) -> void :
	text = text.strip_edges().left(BUILD_LABEL_MAX)
	if text == build_label(snap):
		return
	if text == "":
		snap.erase("label")
	else:
		snap["label"] = text
	mark_dirty()
	flush()



func drop_tower_build(snap: Dictionary) -> void :
	var b: Array = _tower().builds
	for i in range(b.size() - 1, -1, -1):
		if is_same(b[i], snap):
			b.remove_at(i)
			mark_dirty()
			flush()
			return






func tower_climb() -> String:
	return str(data.get("tower_climb", ""))


func tower_climb_new() -> void :
	data["tower_climb"] = "%08x%08x" % [randi(), randi()]
	mark_dirty()
	flush()



func tower_climb_end() -> void :
	if data.has("tower_climb"):
		data.erase("tower_climb")
		mark_dirty()
		flush()



func take_tower_build(i: int) -> Dictionary:
	var b: Array = _tower().builds
	if i < 0 or i >= b.size():
		return {}
	var out: Dictionary = b[i]
	b.remove_at(i)
	mark_dirty()
	flush()
	return out






func tower_open() -> bool:
	return bool(setting("tower_unlocked", false)) or tower_top() > 0



func tower_ready() -> bool:
	return max_danger() >= GameData.TOWER_UNLOCK_DANGER


func unlock_tower() -> void :
	set_setting("tower_unlocked", true)


func tower_top() -> int:
	return int(_tower().top)


func tower_best(class_id: String) -> int:
	return int(_tower().best.get(class_id, 0))



func dev_tower_floors() -> void :
	unlock_tower()
	_tower().top = maxi(int(_tower().top), GameData.TOWER_FLOORS)
	mark_dirty()
	flush()




func tower_checkpoints() -> Array:
	var out: = [1]
	var f: = GameData.TOWER_TIER_FLOORS
	while f <= tower_top():
		if f < GameData.TOWER_FLOORS or f % 50 == 0:
			out.append(f + 1)
		f += GameData.TOWER_TIER_FLOORS
	return out




func tower_cleared(class_id: String, floor: int) -> String:
	var t: = _tower()
	if floor > int(t.best.get(class_id, 0)):
		t.best[class_id] = floor
	t.top = maxi(int(t.top), floor)
	var reward: = ""


	if GameData.TOWER_REWARDS.has(floor) and not _tower_floors().has(floor):
		t.rewards.append(floor)
		reward = str(GameData.TOWER_REWARDS[floor])
	mark_dirty()
	flush()
	return reward



func _tower_floors() -> Array:
	var out: = []
	for f in _tower().rewards:
		if not out.has(int(f)):
			out.append(int(f))
	return out


func _tower_rewards_of(kind: String) -> int:
	return _tower_floors().filter( func(f): return str(GameData.TOWER_REWARDS.get(f, "")) == kind).size()



func tower_wings() -> Array:
	return _tower().get("wings", [])


func add_tower_wings(class_id: String) -> void :
	var t: = _tower()
	if not t.has("wings"):
		t["wings"] = []
	if not (t.wings as Array).has(class_id):
		t.wings.append(class_id)
	mark_dirty()
	flush()



func tower_legend_slots() -> int:
	return _tower_rewards_of("legend")



func tower_power() -> float:
	return GameData.TOWER_POWER * _tower_rewards_of("power")





func _hel() -> Dictionary:
	var t: = _tower()
	if not (t.get("hel") is Dictionary):
		t["hel"] = {"best": {}, "top": 0, "rewards": []}
	return t.hel


func hel_open() -> bool:
	return hel_earned() and hel_released()



func hel_earned() -> bool:
	return tower_top() >= GameData.TOWER_FLOORS



func hel_wait() -> int:
	if is_dev():
		return 0
	return maxi(0, GameData.HEL_TOWER_OPENS_AT - int(Time.get_unix_time_from_system()))


func hel_released() -> bool:
	return hel_wait() <= 0


func hel_top() -> int:
	return int(_hel().get("top", 0))




func hel_wings() -> Array:
	return _hel().get("wings", [])




func give_hel_rose(class_id: String, now: = true) -> bool:
	var h: = _hel()
	if not h.has("wings"):
		h["wings"] = []
	if (h.wings as Array).has(class_id):
		return false
	h.wings.append(class_id)
	add_material(GameData.HEL_WINGS_ITEM, 1)
	if now:
		flush()
	return true




func awaken_wings(uid: String) -> bool:
	var it: = storage_item(uid)
	if not can_awaken(it) or not use_material(GameData.HEL_WINGS_ITEM):
		return false
	it["hel"] = true
	mark_dirty()
	flush()
	return true





func can_awaken(it: Dictionary) -> bool:
	return not it.is_empty() and str(it.get("id", "")) == GameData.TOWER_WINGS and not bool(it.get("hel", false))\
	and hel_wings().has(str(it.get("cls", ""))) and material(GameData.HEL_WINGS_ITEM) > 0


func hel_best(class_id: String) -> int:
	return int((_hel().get("best", {}) as Dictionary).get(class_id, 0))



func hel_rewarded() -> Array:
	var out: = []
	for f in _hel().get("rewards", []):
		if not out.has(int(f)):
			out.append(int(f))
	return out







func hel_cleared(class_id: String, floor: int) -> Dictionary:
	var h: = _hel()
	if floor > hel_best(class_id):
		h.best[class_id] = floor
	h.top = maxi(hel_top(), floor)
	var out: = {}
	var due: = false
	if GameData.HEL_TOWER_REWARDS.has(floor) and not hel_rewarded().has(floor):
		h.rewards.append(floor)
		out = (GameData.HEL_TOWER_REWARDS[floor] as Dictionary).duplicate()
		due = true
	elif GameData.HEL_TOWER_REPEAT.has(floor):
		out = (GameData.HEL_TOWER_REPEAT[floor] as Dictionary).duplicate()
		if out.has("tears_chance"):
			if randf() < float(out.tears_chance):
				out["tears"] = 1
			out.erase("tears_chance")
		if not out.is_empty():
			out["again"] = true
			due = true
	if due:
		if out.has("crumbs"):
			add_material("star_crumb", int(out.crumbs))
		if out.has("coins"):
			add_coins(int(out.coins))
		if out.has("cosmetic"):


			var smith = load("res://scripts/ui/gacha_panel.gd")
			var lack: Array = GameData.COSMETICS.keys().filter( func(id): return not has_cosmetic(str(id)) and smith.has_art(str(id)))

			var ranks: Array = GameData.COSMETIC_RARITY.keys()
			var best_rank: = -1
			for id in lack:
				best_rank = maxi(best_rank, ranks.find(str(GameData.COSMETICS[id].get("rarity", "common"))))
			lack = lack.filter( func(id): return ranks.find(str(GameData.COSMETICS[id].get("rarity", "common"))) == best_rank)
			out.erase("cosmetic")
			if lack.is_empty():
				out["tears"] = int(out.get("tears", 0)) + GameData.HEL_TOWER_COSMETIC_TEARS
			else:
				var id: = str(lack.pick_random())
				add_cosmetic(id)
				out["cosmetic"] = id
		if out.has("tears"):
			add_material("hel_tear", int(out.tears))
		if out.has("title"):
			mark_seen("titles", str(out.title))
	mark_dirty()
	flush()
	return out




func rebirth_lv_called(class_id: String) -> bool:
	return int(class_progress(class_id).get("rlv_called", -1)) == rebirth_lv(class_id)


func mark_rebirth_lv_called(class_id: String) -> void :
	if rebirth_lv_ready(class_id) and not rebirth_lv_called(class_id):
		var prog: = class_progress(class_id)
		prog["rlv_called"] = rebirth_lv(class_id)
		_set_progress(class_id, prog)
		flush()



func take_rebirth_lv(class_id: String) -> bool:
	if not rebirth_lv_ready(class_id):
		return false
	var prog: = class_progress(class_id)
	prog["rlv"] = rebirth_lv(class_id) + 1
	prog.level = 1
	prog.xp = 0

	var bank: = int(prog.get("rlv_bank", 0))
	prog.erase("rlv_bank")
	_set_progress(class_id, prog)
	_pay_randgris()
	if bank > 0:
		_climb_class(class_id, prog, bank)
	flush()
	return true



func rebirth_looks(class_id: String) -> Array:
	var off: Array = class_progress(class_id).get("looks_off", [])
	var out: = []
	var rlv: = rebirth_lv(class_id)
	for i in GameData.REBIRTH_LV_LOOKS.size():
		if GameData.look_at(i) > rlv:
			continue
		var id: = str(GameData.REBIRTH_LV_LOOKS[i].id)
		if not off.has(id):
			out.append(id)
	return out


func set_rebirth_look_shown(class_id: String, id: String, on: bool) -> void :
	var prog: = class_progress(class_id)
	var off: Array = (prog.get("looks_off", []) as Array).duplicate()
	if on:
		off.erase(id)
	elif not off.has(id):
		off.append(id)
	prog["looks_off"] = off
	_set_progress(class_id, prog)




func perm_stat_max(_class_id: String) -> int:
	return GameData.STAT_HARD_CAP


func pacts(class_id: String) -> Array:



	return (data.pacts.get(class_id, []) as Array).filter( func(id): return GameData.PACTS.has(id) and GameData.pact_unlocked(str(id))).slice(0, GameData.MAX_PACTS)




func toggle_pact(class_id: String, id: String) -> void :


	var list: Array = []
	var open: = 0
	for p in (data.pacts.get(class_id, []) as Array):
		if not GameData.PACTS.has(p):
			continue
		if GameData.pact_unlocked(str(p)):
			if open >= GameData.MAX_PACTS:
				continue
			open += 1
		list.append(p)
	if list.has(id):
		list.erase(id)
		if GameData.PACTS[id].has("points"):
			set_class_stats(class_id, {})
	elif open < GameData.MAX_PACTS:
		list.append(id)
	data.pacts[class_id] = list
	mark_dirty()


func pact_value(class_id: String, key: String) -> int:
	var n: = 0
	for id in pacts(class_id):
		n += int(GameData.PACTS[id].get(key, 0))
	return n


func set_class_stats(class_id: String, stats: Dictionary) -> void :
	var prog: = class_progress(class_id)
	prog.stats = stats.duplicate()
	_set_progress(class_id, prog)


func stat_reset_cost(class_id: String) -> int:
	return 0 if free_stat_reset(class_id) else GameData.STAT_RESET_COST * points_level(class_id)







func free_stat_reset(class_id: String) -> bool:
	return GameData.BUFF_V2_LIVE and not bool((data.get("free_reset_v2", {}) as Dictionary).get(class_id, false))



func reset_class_stats(class_id: String) -> bool:
	if free_stat_reset(class_id):
		if not data.get("free_reset_v2") is Dictionary:
			data["free_reset_v2"] = {}
		data.free_reset_v2[class_id] = true
	elif not spend(stat_reset_cost(class_id)):
		return false
	set_class_stats(class_id, {})
	flush()
	return true




func has_pet(id: String) -> bool:
	return bool(data.get("pets", {}).get(id, false))


func add_pet(id: String) -> void :
	if not data.has("pets"):
		data.pets = {}
	data.pets[id] = true
	if str(data.get("pet", "")) == "":
		data.pet = id
	mark_dirty()
	flush()


func active_pet() -> String:
	var id: = str(data.get("pet", ""))
	return id if has_pet(id) else ""



func plagiarized() -> Array:
	_swap_plagiarism()
	return (data.get("plagiarism", []) as Array).filter( func(id): return GameData.SKILLS.has(id))



func _swap_plagiarism() -> void :
	for key in ["plagiarism", "plagiarism_on"]:
		var ids: Array = data.get(key, [])
		for i in ids.size():
			if GameData.PLAGIARISM_SWAPS.has(ids[i]):
				var now: String = GameData.PLAGIARISM_SWAPS[ids[i]]
				ids[i] = now if not ids.has(now) else ids[i]
				mark_dirty()
	if GameData.PLAGIARISM_SWAPS.has(data.get("plagiarism_pick", "")):
		data.plagiarism_pick = GameData.PLAGIARISM_SWAPS[data.plagiarism_pick]
		mark_dirty()



func add_plagiarism(id: String) -> bool:
	if not data.has("plagiarism"):
		data.plagiarism = []
	if (data.plagiarism as Array).has(id):
		return false
	data.plagiarism.append(id)

	mark_dirty()
	return true




func plagiarism_active() -> Array:
	var have: = plagiarized()
	if not data.has("plagiarism_on"):
		return []


	return GameData.plag_mult_trim(GameData.plag_rogue_trim((data.plagiarism_on as Array).filter( func(id): return have.has(id))))






func plagiarism_pick() -> String:
	var id: = str(data.get("plagiarism_pick", ""))
	if id != "" and GameData.plag_support(id):
		if str(data.get("plagiarism_support", "")) == "":
			data["plagiarism_support"] = id
		data.plagiarism_pick = ""
		mark_dirty()
		return ""
	return id if plagiarized().has(id) else ""



func plagiarism_support() -> String:
	plagiarism_pick()
	var id: = str(data.get("plagiarism_support", ""))
	return id if plagiarized().has(id) and GameData.plag_support(id) else ""



func plagiarism_picks() -> Array:
	return [plagiarism_pick(), plagiarism_support()].filter( func(id): return id != "")




func set_plagiarism_pick(id: String) -> void :
	if id != "" and GameData.plag_support(id):
		data["plagiarism_support"] = "" if plagiarism_support() == id else id
	else:
		data.plagiarism_pick = "" if plagiarism_pick() == id else id
	mark_dirty()





func toggle_plagiarism(id: String) -> bool:
	var on: = plagiarism_active()
	if on.has(id):
		on.erase(id)
	elif on.size() >= GameData.PLAGIARISM_ACTIVE or not GameData.plag_rogue_trim(on + [id]).has(id)\
	or not GameData.plag_mult_trim(on + [id]).has(id):
		return false
	else:
		on.append(id)
	data.plagiarism_on = on
	mark_dirty()
	return true


func set_active_pet(id: String) -> void :
	data.pet = id

	if str(data.get("pet2", "")) == id:
		data.pet2 = ""
	mark_dirty()





func second_pet() -> String:
	var id: = str(data.get("pet2", ""))
	return id if has_pet(id) and id != active_pet() else ""


func set_second_pet(id: String) -> void :
	data.pet2 = id
	mark_dirty()





func pet2_skin() -> String:
	var id: = str(data.get("pet2_skin", ""))
	return id if second_pet() != "" and has_pet(id) else second_pet()


func set_pet2_skin(id: String) -> void :
	data.pet2_skin = id
	mark_dirty()






func companions() -> Array:
	var out: = _companions_normal() if companion_unlocked() else []
	if wild_bond_here():
		var w: = wild_companion()
		if w != "" and not out.has(w):
			out.append(w)
	return out



func _companions_normal() -> Array:
	var out: = []
	var raw: Variant = data.get("pet_comp", [])
	for v in (raw as Array if raw is Array else []):
		var id: = str(v)
		if _companion_ok(id) and not out.has(id):
			out.append(id)
	return out.slice(0, GameData.PET_COMPANIONS)




func _companion_ok(id: String) -> bool:
	return GameData.PETS.has(id) and has_pet(id) and not GameData.PETS[id].get("mvp", false)\
	and id != active_pet() and not (wild_bond_here() and id == second_pet())





func wild_companion() -> String:
	var id: = ""
	if data.has("pet_comp_w"):
		id = str(data.pet_comp_w)
	elif data.get("pet_comp") is Array and (data.pet_comp as Array).size() > GameData.PET_COMPANIONS:
		id = str(data.pet_comp[GameData.PET_COMPANIONS])
	return id if _companion_ok(id) and not _companions_normal().has(id) else ""




func companion_slots() -> int:
	return (GameData.PET_COMPANIONS if companion_unlocked() else 0) + (1 if wild_bond_here() else 0)






func companion_unlocked() -> bool:
	return upgrade_active("pet_companion") > 0




func toggle_companion(id: String) -> bool:
	if not companion_unlocked():
		return false
	var wild: = wild_companion()
	var now: = _companions_normal()
	if now.has(id):
		now.erase(id)
	elif not GameData.PETS.has(id) or GameData.PETS[id].get("mvp", false) or not has_pet(id):
		return false
	else:
		while now.size() >= GameData.PET_COMPANIONS and not now.is_empty():
			now.pop_front()
		now.append(id)
		if wild == id:
			wild = ""
	data["pet_comp"] = now
	data["pet_comp_w"] = wild
	mark_dirty()
	return true



func toggle_wild_companion(id: String) -> bool:
	if not GameData.PETS.has(id) or GameData.PETS[id].get("mvp", false) or not has_pet(id):
		return false
	var now: = _companions_normal()
	var wild: = wild_companion()
	now.erase(id)
	data["pet_comp"] = now
	data["pet_comp_w"] = "" if wild == id else id
	mark_dirty()
	return true




func set_companions(ids: Array) -> void :
	var all: Array = ids.map( func(x): return str(x))

	if not companion_unlocked():
		data["pet_comp_w"] = str(all.back()) if not all.is_empty() else ""
		mark_dirty()
		return
	data["pet_comp"] = all.slice(0, GameData.PET_COMPANIONS)
	data["pet_comp_w"] = str(all[GameData.PET_COMPANIONS]) if all.size() > GameData.PET_COMPANIONS else ""
	mark_dirty()



func pet_love(id: String) -> float:
	var d: Variant = data.get("pet_love", {})
	return float((d as Dictionary).get(id, 0.0)) if d is Dictionary else 0.0



func pet_love_level(id: String) -> int:
	var m: = pet_love(id)
	var lv: = 0
	for i in GameData.PET_LOVE_STEPS.size():
		if m >= float(GameData.PET_LOVE_STEPS[i]):
			lv = i
	return lv




func add_pet_love(ids: Array, minutes: float) -> Array:
	if minutes <= 0.0:
		return []
	if not data.get("pet_love") is Dictionary:
		data["pet_love"] = {}
	var up: = []
	var seen: = {}
	for v in ids:
		var id: = str(v)
		if id == "" or seen.has(id) or not GameData.PETS.has(id) or not has_pet(id):
			continue
		seen[id] = true
		var before: = pet_love_level(id)
		var top: = float(GameData.PET_LOVE_STEPS.back())
		data.pet_love[id] = minf(top, pet_love(id) + minutes)
		if pet_love_level(id) > before:
			up.append(id)
	mark_dirty()
	return up




func pet_skin() -> String:
	var id: = str(data.get("pet_skin", ""))
	return id if has_pet(id) else active_pet()


func set_pet_skin(id: String) -> void :
	data.pet_skin = id
	mark_dirty()






func _cosmetics() -> Dictionary:
	if not data.get("cosmetics") is Dictionary:
		data["cosmetics"] = {"own": {}, "wear": {}, "spare": {}}
	var c: Dictionary = data.cosmetics
	if not c.get("own") is Dictionary:
		c["own"] = {}
	if not c.get("wear") is Dictionary:
		c["wear"] = {}
	if not c.get("spare") is Dictionary:
		c["spare"] = {}
	return c







const SPARE_MAX: = 99


func spares(id: String) -> int:
	if not GameData.COSMETICS.has(id):
		return 0
	return clampi(int(_cosmetics().spare.get(id, 0)), 0, SPARE_MAX)


func add_spare(id: String, n: = 1) -> void :
	if not GameData.COSMETICS.has(id) or n <= 0:
		return
	_cosmetics().spare[id] = mini(SPARE_MAX, spares(id) + n)
	mark_dirty()



func take_spare(id: String) -> bool:
	var n: = spares(id)
	if n <= 0:
		return false
	if n == 1:
		_cosmetics().spare.erase(id)
	else:
		_cosmetics().spare[id] = n - 1
	mark_dirty()
	return true



func sell_spare(id: String) -> int:
	if not take_spare(id):
		return 0
	var coins: = GameData.gacha_refund(str(GameData.COSMETICS[id].get("rarity", "common")))
	add_coins(coins)
	flush()
	return coins




func sell_all_spares() -> Array:
	var n: = 0
	var coins: = 0
	for id in _cosmetics().spare.keys():
		var k: = spares(str(id))
		if k <= 0 or not GameData.COSMETICS.has(id):
			continue
		coins += k * GameData.gacha_refund(str(GameData.COSMETICS[id].get("rarity", "common")))
		n += k
		_cosmetics().spare.erase(id)
	if n > 0:
		add_coins(coins)
		mark_dirty()
		flush()
	return [n, coins]




func give_cosmetic(id: String) -> bool:
	if add_cosmetic(id):
		return true
	add_spare(id)
	return false


func has_cosmetic(id: String) -> bool:
	return GameData.COSMETICS.has(id) and bool(_cosmetics().own.get(id, false))



func add_cosmetic(id: String) -> bool:
	if not GameData.COSMETICS.has(id) or has_cosmetic(id):
		return false
	_cosmetics().own[id] = true
	mark_dirty()
	flush()
	return true





func remove_cosmetic(id: String) -> void :
	if not has_cosmetic(id):
		return
	_cosmetics().own.erase(id)
	for c in _cosmetics().wear:
		var mine = _cosmetics().wear[c]
		if mine is Dictionary:
			for slot in mine.keys():
				if str(mine[slot]) == id:
					mine.erase(slot)
	for c in GameData.CLASSES:
		var lk: = look(c)
		if str(lk.get("show", "")) == id:
			lk.erase("show")
			set_look(c, lk)
	mark_dirty()


func owned_cosmetics() -> Array:
	return GameData.COSMETICS.keys().filter( func(id): return has_cosmetic(str(id)))





func worn_cosmetics(class_id: String) -> Dictionary:
	var out: = {}
	var wear: Dictionary = (_cosmetics().wear as Dictionary).get(class_id, {})
	for slot in wear:
		var id: = str(wear[slot])
		if id == GameData.COSMETIC_HIDE and GameData.COSMETIC_SLOTS.has(str(slot)):
			out[str(slot)] = id
		elif has_cosmetic(id) and str(GameData.COSMETICS[id].slot) == str(slot):
			out[str(slot)] = id
	return out




func wear_cosmetic(class_id: String, slot: String, id: String) -> void :
	var wear: Dictionary = _cosmetics().wear
	var mine: Dictionary = wear.get(class_id, {})
	if id == "":
		mine.erase(slot)
	elif id == GameData.COSMETIC_HIDE and GameData.COSMETIC_SLOTS.has(slot):
		mine[slot] = id
	elif has_cosmetic(id):
		mine[str(GameData.COSMETICS[id].slot)] = id
	wear[class_id] = mine
	mark_dirty()
	flush()





func look(class_id: String) -> Dictionary:
	var out: Dictionary = GameData.DEFAULT_LOOK.duplicate()
	var stored = data.get("looks", {}).get(class_id, {})
	if stored is Dictionary:
		for k in stored:
			out[k] = stored[k]
	return out


func set_look(class_id: String, value: Dictionary) -> void :
	if not data.has("looks"):
		data.looks = {}
	data.looks[class_id] = value.duplicate()
	mark_dirty()




const RENAME_EVERY: = 8 * 3600


func rename_wait(class_id: String) -> int:
	var at: = int(data.get("renamed", {}).get(class_id, 0))
	return maxi(0, at + RENAME_EVERY - int(Time.get_unix_time_from_system())) if at > 0 else 0


func mark_renamed(class_id: String) -> void :
	if not data.has("renamed"):
		data["renamed"] = {}
	data.renamed[class_id] = int(Time.get_unix_time_from_system())
	mark_dirty()







const DEV_PUBLIC: = "-----BEGIN PUBLIC KEY-----\nMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAybnzEfbMK8LKW1PAxPFQ\n0Y+OZ5dNDG3pYmrr8QW2+6xuh+NYq88mnru4wIer6xK30NQYtJ2tc7Vm3I1T+T1P\nkfu8GZ/x4p0Xv55Vdbb047uAm31Ae8fyoxD8h3QXY/sgD46cGk0yif6yg1tsV96v\nivRTngtjrcspJI+/5XfIFVK1rEwHl9t2DP8ieUvCWC2rjKOUr0SjQJxyAv/krTf9\nhFSoIXYBouZbzva0muRHExqoYDSM4LmYYLeRXODpNOFlJG8ouFCVH+keh3K0v8yp\nuGEzxwzTdQwLNedxe1THau3VfiO4/2ak0Qd3yAjyvAN02Nq1sM/mVS4KOTmcP3HZ\nFwIDAQAB\n-----END PUBLIC KEY-----"








var _dev: = -1
var _dev_key: CryptoKey
var _dev_pub: CryptoKey


func is_dev() -> bool:
	if _dev < 0:
		_dev = 0
		var f: = FileAccess.open("user://dev.key", FileAccess.READ)
		if f != null:
			var k: = CryptoKey.new()
			if k.load_from_string(f.get_as_text()) == OK and _pem(k.save_to_string(true)) == _pem(DEV_PUBLIC):
				_dev_key = k
				_dev = 1
	return _dev == 1



static func _pem(text: String) -> String:
	return text.replace(char(13), "").replace(char(10), "").strip_edges()



func dev_sign(msg: String) -> String:
	if not is_dev():
		return ""
	return Marshalls.raw_to_base64(Crypto.new().sign(HashingContext.HASH_SHA256, msg.sha256_buffer(), _dev_key))



func dev_verify(msg: String, sig: String) -> bool:

	if sig.length() != 344:
		return false
	if _dev_pub == null:
		_dev_pub = CryptoKey.new()
		if _dev_pub.load_from_string(DEV_PUBLIC.replace(char(13), ""), true) != OK:
			return false
	var raw: = Marshalls.base64_to_raw(sig)
	return raw.size() > 0 and Crypto.new().verify(HashingContext.HASH_SHA256, msg.sha256_buffer(), raw, _dev_pub)





var _name_ok: = {}
func char_name(class_id: String) -> String:
	var n: = str(look(class_id).name).strip_edges()

	if n == "":
		return tr("Aventurero")
	if not _name_ok.has(n):

		_name_ok[n] = NameFilter.allowed(n) and ( not NameFilter.reserved(n) or (NameFilter.dev_name(n) and is_dev()))
	return n if _name_ok[n] else tr("Aventurero")




func is_reborn(class_id: String) -> bool:
	return int(data.rebirths.get(class_id, 0)) > 0






func rule_open(class_id: String) -> bool:
	if not GameData.CLASSES.has(class_id):
		return false
	if GameData.CLASSES[class_id].get("no_rebirth", false):
		return rebirth_lv(class_id) > 0
	return is_reborn(class_id)





func reborn_count() -> int:
	var n: = 0
	for cid in GameData.CLASSES:
		if is_reborn(cid) or (GameData.CLASSES[cid].get("no_rebirth", false) and rebirth_lv(cid) > 0):
			n += 1
	return n




func rebirth_stats(class_id: String) -> int:
	return GameData.REBIRTH_STAT_BONUS if is_reborn(class_id) or GameData.CLASSES[class_id].get("no_rebirth", false) else 0



func rebirth_open(class_id: String) -> bool:
	return not GameData.CLASSES[class_id].get("no_rebirth", false) and not is_reborn(class_id)


func can_rebirth(class_id: String) -> bool:
	return rebirth_open(class_id) and ymir_fragments() >= GameData.REBIRTH_FRAGMENTS\
	and int(class_progress(class_id).level) >= GameData.REBIRTH_CLASS_LEVEL



func ymir_fragments() -> int:
	return int(data.get("ymir", 0))


func add_ymir_fragment(n: = 1) -> void :
	data["ymir"] = ymir_fragments() + n
	mark_dirty()
	flush()





func rebirth(class_id: String) -> bool:
	if not can_rebirth(class_id):
		return false
	data["ymir"] = ymir_fragments() - GameData.REBIRTH_FRAGMENTS
	data.rebirths[class_id] = 1
	_set_progress(class_id, {"level": 1, "xp": 0, "stats": {}})
	add_card(GameData.REBIRTH_CARD)
	_pay_randgris()
	mark_dirty()
	flush()
	return true




func class_max_level(class_id: String) -> int:
	return GameData.REBIRTH_CLASS_MAX_LEVEL if is_reborn(class_id) or GameData.CLASSES[class_id].get("no_rebirth", false) else GameData.CLASS_MAX_LEVEL




func is_stage_cleared(id: String) -> bool:
	return bool(data.stages.get(id, false))



func is_stage_hard_cleared(id: String) -> bool:
	return bool(data.get("stages_hard", {}).get(id, false))


func clear_stage_hard(id: String) -> void :
	if is_stage_hard_cleared(id):
		return
	if not data.has("stages_hard"):
		data["stages_hard"] = {}
	data.stages_hard[id] = true
	mark_dirty()
	flush()






func max_danger() -> int:
	if not data.has("max_danger"):
		var n: = 1
		for sid in GameData.STAGES:
			if is_stage_cleared(sid):
				n += 1
			if is_stage_hard_cleared(sid):
				n += 1
		data["max_danger"] = clampi(n, 1, GameData.DANGER_MAX)
	return int(data.max_danger)




func beat_danger(stage_id: String, d: int) -> bool:
	if not data.has("danger_best"):
		data["danger_best"] = {}
	data.danger_best[stage_id] = maxi(int(data.danger_best.get(stage_id, 0)), d)
	var opened: = false
	if d >= max_danger() and d < GameData.DANGER_MAX:
		data.max_danger = GameData.next_danger_unlock(d)
		opened = true
	mark_dirty()
	flush()
	return opened




func stage_danger(stage_id: String) -> int:
	return int(data.get("stage_danger", {}).get(stage_id, 0))


func set_stage_danger(stage_id: String, d: int) -> void :
	if not data.has("stage_danger"):
		data["stage_danger"] = {}
	data.stage_danger[stage_id] = d
	mark_dirty()




func oaths() -> Dictionary:
	var out: = {}
	var raw: Variant = data.get("oaths", {})
	if raw is Dictionary:
		for id in raw:
			var o: Dictionary = GameData.oath_def(str(id))
			var r: = int(raw[id])
			if not o.is_empty() and r > 0:
				out[str(id)] = mini(r, (o.pts as Array).size())
	return out


func set_oath(id: String, rank: int) -> void :
	if not data.has("oaths") or not (data.oaths is Dictionary):
		data["oaths"] = {}
	if rank <= 0:
		data.oaths.erase(id)
	else:
		data.oaths[id] = rank
	mark_dirty()



func oath_best(stage_id: String) -> int:
	return int(data.get("oath_best", {}).get(stage_id, 0))



func oath_top() -> int:
	var top: = 0
	for sid in data.get("oath_best", {}):
		top = maxi(top, int(data.oath_best[sid]))
	return top




func oath_beat(stage_id: String, points: int) -> bool:
	if points <= oath_best(stage_id):
		return false
	if not data.has("oath_best") or not (data.oath_best is Dictionary):
		data["oath_best"] = {}
	data.oath_best[stage_id] = points
	mark_dirty()
	return true




func hell10_done() -> bool:
	return danger_done(GameData.DANGER_HELL10)




func danger_done(d: int) -> bool:
	for sid in data.get("danger_best", {}):
		if int(data.danger_best[sid]) >= d:
			return true
	return false




func rush_best(week: String) -> int:
	var d = data.get("rush_best", {})
	return int(d.get(week, 0)) if d is Dictionary else 0


func set_rush_best(week: String, level: int) -> void :
	if level <= rush_best(week):
		return

	var keep: = {week: level}
	data["rush_best"] = keep
	mark_dirty()
	flush()



func danger_best(stage_id: String) -> int:
	var best: = int(data.get("danger_best", {}).get(stage_id, 0))
	return maxi(best, 1) if best == 0 and is_stage_cleared(stage_id) else best



func entered(stage_id: String) -> bool:
	return bool(data.get("entered", {}).get(stage_id, false)) or is_stage_cleared(stage_id)


func mark_entered(stage_id: String) -> void :
	if not data.has("entered"):
		data["entered"] = {}
	if not bool(data.entered.get(stage_id, false)):
		data.entered[stage_id] = true
		mark_dirty()



func region_unlocked(region_id: String) -> bool:
	var need: = str(GameData.REGIONS[region_id].get("unlock", ""))
	if need == "":
		return true
	for sid in GameData.REGIONS[need].stages:
		if is_stage_cleared(sid):
			return true
	return false


func clear_stage(id: String) -> void :
	if is_stage_cleared(id):
		return
	data.stages[id] = true
	mark_dirty()
	flush()





func quest_done(stage_id: String) -> bool:
	return bool(data.get("quests", {}).get(stage_id, false))


func complete_quest(stage_id: String) -> void :
	if quest_done(stage_id):
		return
	if not data.has("quests"):
		data["quests"] = {}
	data.quests[stage_id] = true
	_quest_eternal(stage_id)
	mark_dirty()
	flush()




func _quest_eternal(stage_id: String) -> void :
	var rw: Dictionary = GameData.QUESTS.get(stage_id, {}).get("reward", {})
	if not rw.has("card"):
		return
	var given: Array = data.get("quest_eternals", [])
	if given.has(stage_id):
		return
	given.append(stage_id)
	data["quest_eternals"] = given
	if not data.has("eternal"):
		data["eternal"] = {}
	data.eternal[str(rw.card)] = eternal(str(rw.card)) + 1
	mark_dirty()




func _lock_refined() -> void :
	if bool(setting("lock10_done", false)):
		return
	for it in storage():
		if int(it.get("refine", 0)) >= GameData.MAX_REFINE:
			it["lock"] = true
	set_setting("lock10_done", true)







func randgris_earned() -> int:
	var n: = 0
	for cid in GameData.CLASSES:
		n += rebirth_lv(str(cid)) + (1 if is_reborn(str(cid)) else 0)
	return n


func _pay_randgris() -> void :
	var earned: = randgris_earned()
	var given: = int(data.get("randgris_given", 0))
	if earned <= given:
		return
	var id: = GameData.REBIRTH_CARD

	if not has_card(id):
		add_card(id)
	if not data.has("eternal"):
		data["eternal"] = {}
	data.eternal[id] = eternal(id) + earned - given
	data["randgris_given"] = earned
	mark_dirty()



func _migrate_quest_eternals() -> void :
	for stage_id in (data.get("quests", {}) as Dictionary):
		if bool(data.quests[stage_id]):
			_quest_eternal(str(stage_id))







const REMOVED_UPGRADES: = {"skill_slot": [25000]}








func _reslot_eternals() -> void :
	var n: = 0
	for it in storage():
		var et: Array = it.get("eternal", [])
		if et.is_empty():
			continue

		if not GameData.ITEMS.has(str(it.get("id", ""))):
			continue
		var keep: = et.filter( func(c): return Equipment.card_fits(it, str(c)))
		if keep.size() != et.size():
			n += et.size() - keep.size()
			it["eternal"] = keep
	if n > 0:
		data["reslot_note"] = int(data.get("reslot_note", 0)) + n
		mark_dirty()


func _refund_removed_upgrades() -> void :
	for id in REMOVED_UPGRADES:
		var lv: = int(data.upgrades.get(id, 0))
		if lv <= 0:
			continue
		var paid: = 0
		for i in mini(lv, (REMOVED_UPGRADES[id] as Array).size()):
			paid += int(REMOVED_UPGRADES[id][i])
		data.upgrades.erase(id)
		data.zeny = int(data.zeny) + paid
		mark_dirty()






func _reset_stats_v2() -> void :
	if data.get("stats_v2", false):
		return
	data["stats_v2"] = true
	for class_id in data.get("classes", {}):
		var prog = data.classes[class_id]
		if prog is Dictionary and not (prog.get("stats", {}) as Dictionary).is_empty():
			prog["stats"] = {}
	mark_dirty()




func _reset_stats_v3() -> void :
	if data.get("stats_v3", false):
		return
	data["stats_v3"] = true
	for class_id in data.get("classes", {}):
		var prog = data.classes[class_id]
		if prog is Dictionary and not (prog.get("stats", {}) as Dictionary).is_empty():
			prog["stats"] = {}
	mark_dirty()










func _halve_class_stats() -> void :
	if data.get("stats_half", false):
		return
	data["stats_half"] = true
	for class_id in data.get("classes", {}):
		var prog = data.classes[class_id]
		if not (prog is Dictionary) or not GameData.CLASSES.has(str(class_id)):
			continue
		var st: Dictionary = prog.get("stats", {})
		if st.is_empty():
			continue
		var half: = {}
		var used: = 0
		for k in st:
			half[k] = int(st[k]) / 2
			used += int(half[k])
		var room: = stat_points(str(class_id))
		while used > room and used > 0:
			var top: = ""
			for k in half:
				if top == "" or int(half[k]) > int(half[top]):
					top = k
			half[top] = int(half[top]) - 1
			used -= 1
		for k in half.keys():
			if int(half[k]) <= 0:
				half.erase(k)
		prog["stats"] = half
	mark_dirty()


func _drop_removed_pacts() -> void :
	for class_id in data.pacts:
		var list: Array = data.pacts[class_id]
		if list.has("discipline"):
			list.erase("discipline")
			set_class_stats(str(class_id), {})
			mark_dirty()


func _migrate_quests(_loaded: Dictionary) -> void :
	if not data.has("quests"):
		data["quests"] = {}
	if not data.has("legacy_npcs"):
		data["legacy_npcs"] = {}
	var legacy: Dictionary = data.legacy_npcs
	var changed: = false
	for npc in GameData.QUEST_NPC_UNLOCK:
		if not legacy.has(npc):
			legacy[npc] = is_stage_cleared(str(GameData.QUEST_NPC_UNLOCK[npc]))
			changed = true
	if changed:
		mark_dirty()




func kafra() -> String:
	var k: = str(setting("kafra", GameData.KAFRAS[0]))
	return k if GameData.KAFRAS.has(k) else GameData.KAFRAS[0]


func npc_unlocked(npc_id: String) -> bool:
	if not GameData.QUEST_NPC_UNLOCK.has(npc_id):
		return true
	return quest_done(str(GameData.QUEST_NPC_UNLOCK[npc_id])) or bool(data.get("legacy_npcs", {}).get(npc_id, false))




func recipe_known(id: String) -> bool:
	var stage: = str(GameData.RECIPES[id].quest)
	if quest_done(stage):
		return true
	for npc in GameData.QUEST_NPC_UNLOCK:
		if str(GameData.QUEST_NPC_UNLOCK[npc]) == stage and bool(data.get("legacy_npcs", {}).get(npc, false)):
			return true
	return false



func cook_level() -> int:
	return clampi(int(data.get("cook_level", 1)), 1, GameData.CHEF_MAX_LEVEL)



func cook_next_cost() -> int:
	return int(GameData.CHEF_LEVEL_COST.get(cook_level() + 1, 0))



func cook_upgrade() -> bool:
	var cost: = cook_next_cost()
	if cost <= 0 or not spend(cost):
		return false
	data["cook_level"] = cook_level() + 1
	mark_dirty()
	flush()
	return true




func dishes() -> Array:
	var raw: Array = data.get("dishes", [data.get("dish", "")] if str(data.get("dish", "")) != "" else [])
	var out: = []
	for id in raw.map( func(x): return GameData.RECIPE_RENAMED.get(str(x), str(x))):
		if GameData.RECIPES.has(str(id)) and recipe_known(str(id)) and not out.has(str(id)):
			out.append(str(id))
	return out.slice(0, cook_level())


func set_dishes(ids: Array) -> void :
	data["dishes"] = ids.slice(0, cook_level())
	data.erase("dish")
	mark_dirty()



func dish() -> String:
	var d: = dishes()
	return str(d[0]) if not d.is_empty() else ""



func set_dish(id: String) -> void :
	set_dishes([id])






func storage() -> Array:
	if not data.has("storage"):
		data["storage"] = []
	return data.storage





func storage_used() -> int:
	var n: = 0
	for it in storage():
		if Equipment.shelf_of(it) == "":
			n += 1
	return n


func storage_cap() -> int:

	var own: = 1 if not storage_item(FISTS_UID).is_empty() else 0
	return GameData.STORAGE_BASE + GameData.STORAGE_PER_LEVEL * upgrade_level("kafra_storage") + own








const FISTS_UID: = "fists"


func own_fists() -> Dictionary:
	var it: = storage_item(FISTS_UID)
	if it.is_empty() and class_unlocked("taekwon"):
		it = {"id": "fists", "slots": int(GameData.ITEMS.fists.fixed_slots), "extra_slots": 0, "refine": 0, "cards": [], "uid": FISTS_UID}
		storage().append(it)
		mark_dirty()

	elif not it.is_empty() and int(it.get("slots", 0)) < int(GameData.ITEMS.fists.fixed_slots):
		it["slots"] = int(GameData.ITEMS.fists.fixed_slots)
		mark_dirty()
	return it


func storage_item(uid: String) -> Dictionary:
	for it in storage():
		if str(it.get("uid", "")) == uid:
			return it
	return {}





func add_to_storage(it: Dictionary, over_cap: = false) -> bool:

	if bool(it.get("lent", false)):
		return false
	if storage_used() >= storage_cap() and not over_cap and Equipment.shelf_of(it) == "":
		return false
	var copy: = {"id": str(it.id), "slots": int(it.slots), "extra_slots": int(it.get("extra_slots", 0)), "refine": 0, "cards": [], 
		"uid": "%d_%d" % [Time.get_unix_time_from_system(), randi() % 100000]}

	if GameData.PURPLE_TRAITS.has(str(it.get("trait", ""))):
		copy["trait"] = str(it. trait )

	if str(it.get("cls", "")) != "":
		copy["cls"] = str(it.cls)
	storage().append(copy)
	mark_dirty()
	flush()
	return true




func roll_trait(uid: String) -> String:
	var it: = storage_item(uid)
	if it.is_empty() or not Equipment.can_trait(it):
		return ""
	var pool: Array = GameData.PURPLE_TRAITS.keys().filter( func(k): return str(k) != str(it.get("trait", "")))
	if not spend(Equipment.trait_price(it)):
		return ""
	it["trait"] = str(pool.pick_random())
	it["trait_rolls"] = int(it.get("trait_rolls", 0)) + 1
	mark_dirty()
	flush()
	return str(it. trait )



func remove_from_storage(uid: String) -> void :
	var list: = storage()
	for i in range(list.size() - 1, -1, -1):
		if str(list[i].get("uid", "")) == uid:
			list.remove_at(i)
	for cid in loadouts():
		var lo: Dictionary = loadouts()[cid]
		for k in lo.keys():
			if str(lo[k]) == uid:
				lo.erase(k)
	mark_dirty()
	flush()




func sn_build() -> Dictionary:
	if not data.get("sn_build") is Dictionary:
		data["sn_build"] = {"skills": ["bash"], "passives": []}




	var b: Dictionary = data.sn_build
	var acts: Array = b.get("skills", []) if b.get("skills") is Array else []
	var moved: = acts.filter( func(id): return GameData.SKILLS.has(id) and str(GameData.SKILLS[id].get("type", "")) == "passive")
	if not moved.is_empty():
		var pas: Array = (b.get("passives", []) as Array).duplicate() if b.get("passives") is Array else []
		for id in moved:
			if not pas.has(id) and pas.size() < int(GameData.CLASSES.super_novice.max_passives) and GameData.sn_pool(true).has(id):
				pas.append(id)
		data["sn_build"] = {"skills": acts.filter( func(id): return not moved.has(id)), "passives": pas}
		for k in b:
			if not k in ["skills", "passives"]:
				data.sn_build[k] = b[k]
		mark_dirty()

	var fit: = GameData.sn_trim(data.sn_build)
	if fit != data.sn_build:
		data["sn_build"] = fit
		mark_dirty()
	return data.sn_build




func sn_rule() -> String:
	var k: = str(data.get("sn_rule", ""))
	return k if k in GameData.SN_RULE_PICKS else ""




func wild_bond_open() -> bool:
	return rule_open("druid") or (rule_open("super_novice") and sn_rule() == "druid")




func wild_bond_for(cid: String) -> bool:
	return (cid in GameData.DRUID_PET2_CLASSES and rule_open(cid))\
	or (cid == "super_novice" and rule_open("super_novice") and sn_rule() == "druid")




func wild_bond_here() -> bool:
	return wild_bond_for(setup_class())


func set_sn_rule(k: String) -> void :
	data["sn_rule"] = k if k in GameData.SN_RULE_PICKS else ""


	if data.sn_rule != "creator" and loadout("super_novice").has("soul2"):
		set_loadout_slot("super_novice", "soul2", "")

	set_sn_build(sn_build())



func sn_max_skills() -> int:
	return GameData.sn_max_skills(rule_open("super_novice") and sn_rule() == "high_wizard")


func set_sn_build(build: Dictionary) -> void :
	data["sn_build"] = GameData.sn_trim({"skills": (build.get("skills", []) as Array).slice(0, sn_max_skills()), "passives": (build.get("passives", []) as Array).duplicate()})
	mark_dirty()
	flush()


func loadouts() -> Dictionary:
	if not data.has("loadouts"):
		data["loadouts"] = {}
	return data.loadouts



func loadout(class_id: String) -> Dictionary:
	if not loadouts().has(class_id):
		loadouts()[class_id] = {}
	return loadouts()[class_id]




func loadout_pieces(class_id: String) -> int:
	return loadout(class_id).keys().filter( func(k): return not k in GameData.LOADOUT_FREE_SLOTS).size()


func loadout_cap() -> int:
	return GameData.LOADOUT_BASE + upgrade_level("kafra_cart")








func set_loadout_slot(class_id: String, slot: String, uid: String) -> void :
	# [MOD] swapping the wings slot moves the class's feather level to the new pair (save.gd:wings_give)
	if GameData.MOD_WINGS_TRANSFER and slot == "wings" and uid != "":
		wings_give(class_id, uid)

	if uid != "" and slot == "wings" and not wings_of_class(storage_item(uid), class_id):
		return
	if uid != "":
		var lo: Dictionary = loadout(class_id)
		for k in lo.keys():
			if str(lo[k]) == uid:
				lo.erase(k)
		lo[slot] = uid
	else:
		loadout(class_id).erase(slot)
	mark_dirty()
	flush()




const SETS_MAX: = 8


func sets(kind: String) -> Array:
	if not data.has("sets"):
		data["sets"] = {}
	if not data.sets.has(kind):
		data.sets[kind] = []
	return data.sets[kind]




func save_set(kind: String, set_name: String, value: Variant) -> bool:
	var list: = sets(kind)
	for s in list:
		if str(s.name) == set_name:
			s.value = value
			mark_dirty()
			flush()
			return true
	if list.size() >= SETS_MAX:
		return false
	list.append({"name": set_name, "value": value})
	mark_dirty()
	flush()
	return true


func delete_set(kind: String, index: int) -> void :
	var list: = sets(kind)
	if index >= 0 and index < list.size():
		list.remove_at(index)
		mark_dirty()
		flush()




func update_set(kind: String, index: int, value: Variant) -> void :
	var list: = sets(kind)
	if index >= 0 and index < list.size():
		list[index].value = value
		mark_dirty()
		flush()



func rename_set(kind: String, index: int, set_name: String) -> bool:
	var list: = sets(kind)
	if index < 0 or index >= list.size() or set_name == "":
		return false
	for i in list.size():
		if i != index and str(list[i].name) == set_name:
			return false
	list[index].name = set_name
	mark_dirty()
	flush()
	return true





const TRAINING_PRESETS_MAX: = 8


func training_presets() -> Array:
	if not data.get("training_presets") is Array:
		data["training_presets"] = []
	return data.training_presets



func save_training_preset(preset: Dictionary) -> bool:
	var list: = training_presets()
	for i in list.size():
		if str(list[i].get("name", "")) == str(preset.get("name", "")):
			list.remove_at(i)
			break
	if list.size() >= TRAINING_PRESETS_MAX:
		return false
	list.push_front(preset)
	mark_dirty()
	flush()
	return true


func delete_training_preset(index: int) -> void :
	var list: = training_presets()
	if index >= 0 and index < list.size():
		list.remove_at(index)
		mark_dirty()
		flush()





const METER_REPORTS_MAX: = 20


func meter_reports() -> Array:
	if not data.get("meter_reports") is Array:
		data["meter_reports"] = []
	return data.meter_reports


func add_meter_report(r: Dictionary) -> void :
	var list: = meter_reports()
	list.push_front(r)
	while list.size() > METER_REPORTS_MAX:
		list.pop_back()
	mark_dirty()
	flush()


func set_meter_report_label(index: int, label: String) -> void :
	var list: = meter_reports()
	if index >= 0 and index < list.size():
		list[index]["label"] = label
		mark_dirty()
		flush()


func delete_meter_report(index: int) -> void :
	var list: = meter_reports()
	if index >= 0 and index < list.size():
		list.remove_at(index)
		mark_dirty()
		flush()



const HISTORY_MAX: = 50


func history() -> Array:
	return data.get("history", [])


func add_history(entry: Dictionary) -> void :
	if not data.get("history") is Array:
		data["history"] = []
	data.history.push_front(entry)
	if data.history.size() > HISTORY_MAX:
		data.history.resize(HISTORY_MAX)
	mark_dirty()



func loadout_owners(uid: String) -> Array:
	var out: = []
	for cid in loadouts():
		for k in loadouts()[cid]:
			if str(loadouts()[cid][k]) == uid:
				out.append(str(cid))
				break
	return out








func class_setup(cid: String) -> Dictionary:
	if not data.has("class_setup") or not data.class_setup is Dictionary:
		data["class_setup"] = {}
	var s = data.class_setup.get(cid)
	return s if s is Dictionary else {}


func setup_class() -> String:
	return str(data.get("setup_class", ""))


func keep_class_setup(cid: String, kit: Dictionary) -> void :
	class_setup(cid)
	data.class_setup[cid] = kit
	data["setup_class"] = cid
	mark_dirty()



func loadout_owner(uid: String) -> String:



	var h: = loadouts().hash()
	if h != _owner_hash:
		_owner_hash = h
		_owner_map = {}
		for cid in loadouts():
			for k in loadouts()[cid]:
				var u: = str(loadouts()[cid][k])
				if not _owner_map.has(u):
					_owner_map[u] = str(cid)
	return str(_owner_map.get(uid, ""))
var _owner_hash: = 0
var _owner_map: = {}


func materials() -> Dictionary:
	if not data.has("materials"):
		data["materials"] = {}
	return data.materials


func material(id: String) -> int:
	return int(materials().get(id, 0))





func festival_daily_ready() -> bool:
	return str(data.get("festival_daily", "")) != Time.get_date_string_from_system(true)


func take_festival_daily(day: = "") -> void :
	data["festival_daily"] = day if day != "" else Time.get_date_string_from_system(true)
	mark_dirty()
	flush()


func add_material(id: String, n: = 1) -> void :
	materials()[id] = material(id) + n
	mark_dirty()


func use_material(id: String) -> bool:
	if material(id) <= 0:
		return false
	materials()[id] = material(id) - 1
	mark_dirty()
	return true





var session_over: = {}
var session_chosen: = {}


func setting(key: String, fallback: Variant = null) -> Variant:
	if session_over.has(key):
		return session_over[key]
	return data.settings.get(key, fallback)


func set_setting(key: String, value: Variant) -> void :
	session_over.erase(key)
	session_chosen[key] = true
	data.settings[key] = value
	mark_dirty()
