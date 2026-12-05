class_name DebugMenu
extends CanvasLayer





const W: = 440.0
const SPEEDS: = [0.25, 0.5, 1.0, 2.0, 4.0, 8.0]

var world: World
var _panel: PanelContainer
var _info: Label
var _badge: Label
var _tabs: TabContainer
var _info_t: = 0.0
var _god: = false
var _used: = false
var _oneshot: = false
var _dps_samples: Array = []
var _confirm: = {}

var _run_class: OptionButton
var _run_stage: OptionButton
var _run_danger: SpinBox
var _skill_pick: OptionButton
var _mob_pick: OptionButton
var _mob_count: SpinBox
var _item_pick: OptionButton
var _card_pick: OptionButton
var _danger_now: SpinBox
var _prof_class: OptionButton
var _prof_level: SpinBox
var _prof_info: Label


static func enabled() -> bool:
	return OS.has_feature("editor")


func _init(p_world: World) -> void :
	world = p_world
	layer = 128
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void :

	_badge = UiKit.label("", 13, Color(1, 0.85, 0.4), true)
	_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_badge.anchor_right = 1.0
	_badge.offset_top = 4.0
	add_child(_badge)
	_panel = PanelContainer.new()
	var box: = UiKit.panel_box(UiKit.PANEL, UiKit.GOLD_DIM, 8)
	box.set_content_margin_all(8)
	_panel.add_theme_stylebox_override("panel", box)
	_panel.visible = false
	add_child(_panel)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	_panel.add_child(col)
	col.add_child(UiKit.title_strip("Debug  ·  Alt+F1", 14))
	_info = UiKit.label("", 11, UiKit.TEXT)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.custom_minimum_size = Vector2(W - 20.0, 0)
	col.add_child(_info)
	_tabs = TabContainer.new()
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tabs.add_theme_font_size_override("font_size", 13)
	_style_tabs(_tabs)
	col.add_child(_tabs)
	get_viewport().size_changed.connect(_layout)
	_layout()
	var args: = OS.get_cmdline_user_args()

	if "--buffv2" in args:
		GameData.set_meta("buff_lv", true)




	if "--pact-test" in args:
		GameData.set_meta("pact_test", true)
	if "--lkbuffs" in args:
		GameData.set_meta("lk_buffs", true)
	if "--lkbuffs-off" in args:
		GameData.set_meta("lk_buffs_off", true)
	if "--paladinv1" in args:
		GameData.set_meta("paladin_v1", true)

	if "--text-size" in args:
		Save.set_setting("text_size", float(args[args.find("--text-size") + 1]))

	if "--bulwark-sim" in args:
		_bulwark_sim()

	if "--smithlab" in args:
		var lab: Node = preload("res://scripts/ui/smith_lab.gd").new()
		add_child(lab)
		lab.call("start", world, self, args)
	if "--debug-test" in args:
		_self_test(args[args.find("--debug-test") + 1])
	elif "--pride-test" in args:
		_pride_test(args[args.find("--pride-test") + 1] if args.size() > args.find("--pride-test") + 1 else "")
	elif "--worldchat-test" in args:
		_worldchat_test(args[args.find("--worldchat-test") + 1])
	elif "--hover-test" in args:
		_hover_test(args[args.find("--hover-test") + 1])
	elif "--eternal-test" in args:
		_eternal_test(args[args.find("--eternal-test") + 1])
	elif "--update-test" in args:
		_update_test(args[args.find("--update-test") + 1])
	elif "--petalbum-test" in args:
		_petalbum_test(args[args.find("--petalbum-test") + 1])
	elif "--taekwon-test" in args:
		_taekwon_test(args[args.find("--taekwon-test") + 1])
	elif "--doram-test" in args:
		_doram_test(args[args.find("--doram-test") + 1])
	elif "--arenawalk-test" in args:
		_arenawalk_test()
	elif "--shape-test" in args:
		_shape_test(args[args.find("--shape-test") + 1])
	elif "--startpick-shot" in args:
		_startpick_shot(args[args.find("--startpick-shot") + 1], args)
	elif "--druid-test" in args:
		_druid_test(args[args.find("--druid-test") + 1])
	elif "--lethalboss-test" in args:
		_lethalboss_test()
	elif "--druidweap-test" in args:
		_druidweap_test(args[args.find("--druidweap-test") + 1])
	elif "--wildbond-test" in args:
		_wildbond_test(args[args.find("--wildbond-test") + 1])
	elif "--songs-test" in args:
		_songs_test(args[args.find("--songs-test") + 1])
	elif "--rebirthlv-test" in args:
		_rebirthlv_test(args[args.find("--rebirthlv-test") + 1])
	elif "--procfx-test" in args:
		_procfx_test(args[args.find("--procfx-test") + 1])
	elif "--banishevo-test" in args:
		_banishevo_test()
	elif "--sparecos-test" in args:
		_sparecos_test(args[args.find("--sparecos-test") + 1])
	elif "--gacha-test" in args:
		_gacha_test(args[args.find("--gacha-test") + 1])
	elif "--wings-test" in args:
		_wings_test(args[args.find("--wings-test") + 1])
	elif "--wingbind-test" in args:
		_wingbind_test(args[args.find("--wingbind-test") + 1])
	elif "--combatfix-test" in args:
		_combatfix_test()
	elif "--buyclass-test" in args:
		_buyclass_test(args[args.find("--buyclass-test") + 1])
	elif "--frenzybtn-test" in args:
		_frenzybtn_test(args[args.find("--frenzybtn-test") + 1])
	elif "--navrail-test" in args:
		_navrail_test(args[args.find("--navrail-test") + 1])
	elif "--legends-test" in args:
		_legends_test(args[args.find("--legends-test") + 1])
	elif "--fetch-test" in args:
		_fetch_test(args[args.find("--fetch-test") + 1])
	elif "--tower-test" in args:
		_tower_test(args[args.find("--tower-test") + 1])
	elif "--towersave-test" in args:
		_towersave_test("--tower-hel" in args)
	elif "--heltears-test" in args:
		_heltears_test()
	elif "--face-test" in args:
		_face_test(args[args.find("--face-test") + 1])
	elif "--naght-test" in args:
		_naght_test(args[args.find("--naght-test") + 1], args[args.find("--naght-test") + 2] if args.size() > args.find("--naght-test") + 2 else "")
	elif "--goldporing-test" in args:
		_goldporing_test()
	elif "--heltitle-test" in args:
		_heltitle_test(args[args.find("--heltitle-test") + 1])
	elif "--harmonyui-test" in args:
		_harmonyui_test(args[args.find("--harmonyui-test") + 1])
	elif "--blueline-test" in args:
		_blueline_test(args[args.find("--blueline-test") + 1], args.slice(args.find("--blueline-test") + 2))
	elif "--queenstorm-test" in args:
		_queenstorm_test(args[args.find("--queenstorm-test") + 1], Array(args).slice(args.find("--queenstorm-test") + 2))
	elif "--homfalcon-test" in args:
		_homfalcon_test(args[args.find("--homfalcon-test") + 1], Array(args).slice(args.find("--homfalcon-test") + 2))
	elif "--bestiary-test" in args:
		_bestiary_test(args[args.find("--bestiary-test") + 1])
	elif "--bestmem-test" in args:
		_bestmem_test(args[args.find("--bestmem-test") + 1])
	elif "--menufix-test" in args:
		_menufix_test(args[args.find("--menufix-test") + 1])
	elif "--pickauto-test" in args:
		_pickauto_test(args[args.find("--pickauto-test") + 1])
	elif "--runlock-test" in args:
		_runlock_test(args[args.find("--runlock-test") + 1])
	elif "--autoore-test" in args:
		_autoore_test(args[args.find("--autoore-test") + 1])
	elif "--itemfx-test" in args:
		_itemfx_test(args[args.find("--itemfx-test") + 1])
	elif "--pin-test" in args:
		_pin_test(args[args.find("--pin-test") + 1])
	elif "--tower-art" in args:
		_tower_art(args[args.find("--tower-art") + 1])
	elif "--rushsim" in args:
		_rushsim(args[args.find("--rushsim") + 1], int(args[args.find("--rushsim") + 2]), args)
	elif "--rush-test" in args:
		_rush_test(args[args.find("--rush-test") + 1], args)
	elif "--rushpay-test" in args:
		_rushpay_test(args[args.find("--rushpay-test") + 1])
	elif "--wb-test" in args:
		_wb_test(args[args.find("--wb-test") + 1])
	elif "--wbhud-test" in args:
		_wbhud_test(args[args.find("--wbhud-test") + 1])
	elif "--matdump" in args:
		_matdump(args[args.find("--matdump") + 1])
	elif "--portrait-test" in args:
		_portrait_test(args[args.find("--portrait-test") + 1])
	elif "--wbbuild-test" in args:
		_wbbuild_test()
	elif "--wbfile-test" in args:
		_wbfile_test(args[args.find("--wbfile-test") + 1])
	elif "--trainpicks-test" in args:
		_trainpicks_test()
	elif "--bare-test" in args:
		_bare_test()
	elif "--morrocheavy-test" in args:
		_morrocheavy_test()
	elif "--steeldex-test" in args:
		_steeldex_test()
	elif "--skillcard-shot" in args:


		var ids_at: = args.find("--skillcard-ids")
		var cls_at: = args.find("--skillcard-class")
		var lang_at: = args.find("--skillcard-lang")
		_skillcard_shot(args[args.find("--skillcard-shot") + 1], str(args[cls_at + 1]) if cls_at >= 0 else "swordsman", 
			str(args[ids_at + 1]).split(",") if ids_at >= 0 else PackedStringArray(), str(args[lang_at + 1]) if lang_at >= 0 else "")
	elif "--basesoul-test" in args:
		_basesoul_test()
	elif "--qolshots" in args:
		_qolshots(args[args.find("--qolshots") + 1])
	elif "--ammodot-test" in args:
		_ammodot_test()
	elif "--summonuniq-test" in args:
		_summonuniq_test()
	elif "--wblock-test" in args:
		_wblock_test(args[args.find("--wblock-test") + 1])
	elif "--climb-test" in args:
		_climb_test(args[args.find("--climb-test") + 1])
	elif "--stairhold-test" in args:
		_stairhold_test()
	elif "--souls-test" in args:
		_souls_test(args[args.find("--souls-test") + 1])
	elif "--soulicon-dump" in args:
		_soulicon_dump(args[args.find("--soulicon-dump") + 1])
	elif "--soulsui-test" in args:
		_soulsui_test(args[args.find("--soulsui-test") + 1])
	elif "--tkshield-test" in args:
		_tkshield_test(args[args.find("--tkshield-test") + 1])
	elif "--offhand-test" in args:
		_offhand_test()
	elif "--bulwark-test" in args:
		_bulwark_test(args[args.find("--bulwark-test") + 1])
	elif "--buildsui-test" in args:
		_buildsui_test(args[args.find("--buildsui-test") + 1])
	elif "--reflect-test" in args:
		_reflect_test()
	elif "--calc-test" in args:
		_calc_test(args[args.find("--calc-test") + 1])
	elif "--soulproc-test" in args:
		_soulproc_test()
	elif "--treasure-makeup-test" in args:
		_treasure_makeup_test()
	elif "--bmstore-test" in args:
		_bmstore_test(args[args.find("--bmstore-test") + 1])
	elif "--rlvlook-shot" in args:
		_rlvlook_shot(args[args.find("--rlvlook-shot") + 1])
	elif "--bright-shot" in args:
		_bright_shot(args[args.find("--bright-shot") + 1])
	elif "--storechips-test" in args:
		_storechips_test(args[args.find("--storechips-test") + 1])
	elif "--tradeamount-test" in args:
		_tradeamount_test(args[args.find("--tradeamount-test") + 1])
	elif "--procui-test" in args:
		_procui_test(args[args.find("--procui-test") + 1])
	elif "--steelcap-test" in args:
		_steelcap_test()
	elif "--townbonus-test" in args:
		_townbonus_test(args[args.find("--townbonus-test") + 1])
	elif "--harmony-test" in args:
		_harmony_test(args[args.find("--harmony-test") + 1])
	elif "--reach-test" in args:
		_reach_test()
	elif "--fxsheet-test" in args:
		_fxsheet_test(args[args.find("--fxsheet-test") + 1], args[args.find("--fxsheet-test") + 2])
	elif "--gems-test" in args:
		_gems_test(args[args.find("--gems-test") + 1])
	elif "--camturn-test" in args:
		_camturn_test(args[args.find("--camturn-test") + 1])
	elif "--guns-test" in args:
		_guns_test(args[args.find("--guns-test") + 1])
	elif "--morroc-test" in args:
		_morroc_test(args[args.find("--morroc-test") + 1])
	elif "--finalewait-test" in args:
		_finalewait_test()
	elif "--finaledown-test" in args:
		_finaledown_test()
	elif "--evorefund-test" in args:
		_evorefund_test()
	elif "--taroupoise-test" in args:
		_taroupoise_test()
	elif "--eyes-test" in args:
		_eyes_test(args)
	elif "--edges-shot" in args:
		_edges_shot(str(args[args.find("--edges-shot") + 1]))
	elif "--broadcast-test" in args:
		_broadcast_test(args[args.find("--broadcast-test") + 1])
	elif "--prochit-test" in args:
		_prochit_test(args[args.find("--prochit-test") + 1])
	elif "--claim-test" in args:
		_claim_test(args[args.find("--claim-test") + 1])
	elif "--stone-test" in args:
		_stone_test(args[args.find("--stone-test") + 1])
	elif "--elword-test" in args:
		_elword_test(args[args.find("--elword-test") + 1])
	elif "--townesc-test" in args:
		_townesc_test(args[args.find("--townesc-test") + 1])
	elif "--aura-test" in args:
		_aura_test(args[args.find("--aura-test") + 1])
	elif "--altar-test" in args:
		_altar_test(args[args.find("--altar-test") + 1])
	elif "--facedupe-test" in args:
		_facedupe_test()
	elif "--fuseloot-test" in args:
		_fuseloot_test()
	elif "--angelaura-test" in args:
		_angelaura_test(args[args.find("--angelaura-test") + 1])
	elif "--tgcards-test" in args:
		_tgcards_test()
	elif "--xmastown-test" in args:
		_xmastown_test(args[args.find("--xmastown-test") + 1])
	elif "--ignition-test" in args:
		_ignition_test(args[args.find("--ignition-test") + 1])
	elif "--uifix-test" in args:

		var uifix_test: Node = load("res://scripts/core/uifix_test.gd").new()
		add_child(uifix_test)
		uifix_test.run(world, Array(args))
	elif "--uipass-test" in args:

		var uipass_test: Node = load("res://scripts/core/uipass_test.gd").new()
		add_child(uipass_test)
		uipass_test.run(world, Array(args))
	elif "--temple-test" in args:

		var temple_test: Node = load("res://scripts/core/temple_test.gd").new()
		add_child(temple_test)
		temple_test.run(world, Array(args))
	elif "--aruna-test" in args:
		_aruna_test(args[args.find("--aruna-test") + 1])
	elif "--altarwalk-test" in args:
		_altarwalk_test(args[args.find("--altarwalk-test") + 1])
	elif "--altarmap-test" in args:
		_altarmap_test(args[args.find("--altarmap-test") + 1])
	elif "--atlasdemo-test" in args:
		_atlasdemo_test(args[args.find("--atlasdemo-test") + 1])
	elif "--towerwheel-test" in args:
		_towerwheel_test(args[args.find("--towerwheel-test") + 1])
	elif "--towerevents-test" in args:
		_towerevents_test(args[args.find("--towerevents-test") + 1])
	elif "--towertraps-test" in args:
		_towertraps_test(args[args.find("--towertraps-test") + 1])
	elif "--procrogue-test" in args and "--preserve-test" in args:
		_preserve_test()
	elif "--elemreal-test" in args:
		_elemreal_test(Array(args).slice(args.find("--elemreal-test") + 1))
	elif "--dexpow-test" in args:
		_dexpow_test(Array(args).slice(args.find("--dexpow-test") + 1))
	elif "--spiritdex-test" in args:
		_spiritdex_test()
	elif "--union-test" in args:
		_union_test()
	elif "--cardtweaks-test" in args:
		_cardtweaks_test()
	elif "--einherjar-test" in args:
		_einherjar_test(args[args.find("--einherjar-test") + 1])
	elif "--hitfx-test" in args:
		_hitfx_test()
	elif "--towntour-shot" in args:
		_towntour_shot(args[args.find("--towntour-shot") + 1])
	elif "--horde-test" in args:
		_horde_test(args[args.find("--horde-test") + 1])
	elif "--cardstars-test" in args:
		_cardstars_test(args[args.find("--cardstars-test") + 1])
	elif "--hordearenas-shot" in args:
		_hordearenas_shot(Array(args).slice(args.find("--hordearenas-shot") + 1))
	elif "--mapview-shot" in args:
		_mapview_shot(Array(args).slice(args.find("--mapview-shot") + 1))
	elif "--townmap-shot" in args:
		_townmap_shot(Array(args).slice(args.find("--townmap-shot") + 1))
	elif "--markpool-shot" in args:
		_markpool_shot(args[args.find("--markpool-shot") + 1])
	elif "--tetra-shot" in args:
		_tetra_shot(args[args.find("--tetra-shot") + 1])
	elif "--bashnum-test" in args:
		_bashnum_test(args[args.find("--bashnum-test") + 1])
	elif "--hordehud-shot" in args:
		_hordehud_shot(args[args.find("--hordehud-shot") + 1], "--map" in args)
	elif "--killcost-test" in args:
		_killcost_test(Array(args).slice(args.find("--killcost-test") + 1))
	elif "--elemprocs-test" in args:
		_elemprocs_test()
	elif "--procrogue-test" in args:
		_procrogue_test()
	elif "--itempane-test" in args:
		_itempane_test(args[args.find("--itempane-test") + 1])
	elif "--taunt-test" in args:
		_taunt_test()
	elif "--karmabar-test" in args:
		_karmabar_test(args[args.find("--karmabar-test") + 1])
	elif "--sinhands-test" in args:
		_sinhands_test(args[args.find("--sinhands-test") + 1])
	elif "--stewbuild-test" in args:
		_stewbuild_test()
	elif "--thiefbow-test" in args:
		_thiefbow_test()
	elif "--startammo-test" in args:
		_startammo_test(args[args.find("--startammo-test") + 1])
	elif "--sharegear-test" in args:
		_sharegear_test(args[args.find("--sharegear-test") + 1])
	elif "--elemaster-test" in args:
		_elemaster_test()
	elif "--hordesurvive-test" in args:
		_hordesurvive_test(args.slice(args.find("--hordesurvive-test") + 1))
	elif "--hordearcade-test" in args:
		_hordearcade_test(args[args.find("--hordearcade-test") + 1])
	elif "--elitebrain-test" in args:
		_elitebrain_test()
	elif "--shadowflee-test" in args:
		_shadowflee_test()
	elif "--autostop-test" in args:
		_autostop_test(args[args.find("--autostop-test") + 1])
	elif "--autoroll-test" in args:
		_autoroll_test(args[args.find("--autoroll-test") + 1])
	elif "--endview-test" in args:
		_endview_test(args[args.find("--endview-test") + 1])
	elif "--signumui-test" in args:
		_signumui_test()
	elif "--keepview-test" in args:
		_keepview_test()
	elif "--outfit-poses" in args:
		_outfit_poses(args[args.find("--outfit-poses") + 1], args[args.find("--outfit-poses") + 2])
	elif "--xmasgacha-test" in args:
		_xmasgacha_test(args[args.find("--xmasgacha-test") + 1])
	elif "--xmascos-shot" in args:
		_xmascos_shot(args[args.find("--xmascos-shot") + 1])
	elif "--account-test" in args:
		_account_test(args[args.find("--account-test") + 1])
	elif "--bigstats-shot" in args:
		_bigstats_shot(args[args.find("--bigstats-shot") + 1])
	elif "--pickpaths-test" in args:
		_pickpaths_test(args[args.find("--pickpaths-test") + 1])
	elif "--flicker-test" in args:
		_flicker_test(args[args.find("--flicker-test") + 1])
	elif "--backups-test" in args:
		_backups_test(args[args.find("--backups-test") + 1])
	elif "--picks-test" in args:
		_picks_test()
	elif "--bankwin-test" in args:
		_bankwin_test()
	elif "--moragain-shot" in args:
		_moragain_shot(args[args.find("--moragain-shot") + 1])
	elif "--cell-shot" in args:
		_cell_shot(args.slice(args.find("--cell-shot") + 1))
	elif "--leakprobe-test" in args:
		_leakprobe_test()
	elif "--oathhud-shot" in args:
		_oathhud_shot(args[args.find("--oathhud-shot") + 1])
	elif "--townhud-shot" in args:
		_townhud_shot(args[args.find("--townhud-shot") + 1])
	elif "--town-edit" in args:

		var town_edit: Node = load("res://scripts/core/town_edit.gd").new()
		world.add_child(town_edit)
		town_edit.call("run", world, Array(args))
	elif "--featured-test" in args:
		_featured_test(args[args.find("--featured-test") + 1])
	elif "--mapsets-test" in args:
		_mapsets_test(args[args.find("--mapsets-test") + 1])
	elif "--townmusic-test" in args:
		_townmusic_test(args[args.find("--townmusic-test") + 1])
	elif "--towerlist-shot" in args:
		_towerlist_shot(args[args.find("--towerlist-shot") + 1])
	elif "--keeptower-test" in args:
		_keeptower_test()
	elif "--touchsell-test" in args:
		_touchsell_test(args[args.find("--touchsell-test") + 1])
	elif "--muramasa-test" in args:
		_muramasa_test(args[args.find("--muramasa-test") + 1])
	elif "--lkgospel-test" in args:
		_lkgospel_test()
	elif "--jobtabs-test" in args:
		_jobtabs_test(args[args.find("--jobtabs-test") + 1])
	elif "--kickcast-test" in args:
		_kickcast_test()
	elif "--bmpad-test" in args:
		_bmpad_test(args[args.find("--bmpad-test") + 1])
	elif "--cspad-test" in args:
		_cspad_test(args[args.find("--cspad-test") + 1])
	elif "--trainlv-test" in args:
		_trainlv_test(args[args.find("--trainlv-test") + 1])
	elif "--ignlv-test" in args:
		_ignlv_test()
	elif "--excaltower-test" in args:
		_excaltower_test()
	elif "--facerate-test" in args:
		_facerate_test()
	elif "--trainlab-test" in args:
		_trainlab_test(args[args.find("--trainlab-test") + 1])
	elif "--bmfixed-test" in args:
		_bmfixed_test(args[args.find("--bmfixed-test") + 1])
	elif "--bmv2-test" in args:
		_bmv2_test(args[args.find("--bmv2-test") + 1])
	elif "--buildmgr-test" in args:
		_buildmgr_test(args[args.find("--buildmgr-test") + 1])
	elif "--plag2-test" in args:
		_plag2_test(args[args.find("--plag2-test") + 1])
	elif "--bmsn-test" in args:
		_bmsn_test(args[args.find("--bmsn-test") + 1])
	elif "--petskills-test" in args:
		_petskills_test(args[args.find("--petskills-test") + 1])
	elif "--soul2-test" in args:
		_soul2_test(args[args.find("--soul2-test") + 1])
	elif "--frenzyforge-test" in args:
		_frenzyforge_test(args[args.find("--frenzyforge-test") + 1])
	elif "--touchequip-test" in args:
		_touchequip_test(args[args.find("--touchequip-test") + 1])
	elif "--quake-test" in args:
		_quake_test(args[args.find("--quake-test") + 1])
	elif "--uniquebuff-test" in args:
		_uniquebuff_test(args[args.find("--uniquebuff-test") + 1])
	elif "--champ-test" in args:
		_champ_test(args[args.find("--champ-test") + 1])
	elif "--elite-test" in args:
		_elite_test(args[args.find("--elite-test") + 1])
	elif "--plague-test" in args:
		_plague_test(args[args.find("--plague-test") + 1], args[args.find("--plague-test") + 2])
	elif "--hidpi-test" in args:
		_hidpi_test(args[args.find("--hidpi-test") + 1])
	elif "--records-test" in args:
		_records_test(args[args.find("--records-test") + 1])
	elif "--esc-test" in args:
		_esc_test()
	elif "--upgrades-test" in args:
		_upgrades_test(args[args.find("--upgrades-test") + 1])
	elif "--invfull-test" in args:
		_invfull_test(args[args.find("--invfull-test") + 1])
	elif "--hold-test" in args:
		_hold_test()
	elif "--levels-test" in args:
		_levels_test(args[args.find("--levels-test") + 1])
	elif "--portal-test" in args:
		_portal_test(args[args.find("--portal-test") + 1])
	elif "--aspd-test" in args:
		_aspd_test()
	elif "--arena-map-test" in args:
		_arena_map_test()
	elif "--arenasurvey-test" in args:
		_arena_survey_test()
	elif "--fxgallery-test" in args:
		_fxgallery_test(args[args.find("--fxgallery-test") + 1], Array(str(args[args.find("--fxgallery-test") + 2]).split(",")))
	elif "--stalkerbow-test" in args:
		_stalkerbow_test(Array(str(args[args.find("--stalkerbow-test") + 1]).split(",")), Array(str(args[args.find("--stalkerbow-test") + 2]).split(",")))
	elif "--trio-test" in args:
		_trio_test(args[args.find("--trio-test") + 1], str(args[args.find("--trio-test") + 2]))
	elif "--maya-test" in args:
		_maya_test(args[args.find("--maya-test") + 1], str(args[args.find("--maya-test") + 2]))
	elif "--sealfx-test" in args:
		_sealfx_test(args[args.find("--sealfx-test") + 1], str(args[args.find("--sealfx-test") + 2]))
	elif "--kielbow-test" in args:
		_kielbow_test(args[args.find("--kielbow-test") + 1], str(args[args.find("--kielbow-test") + 2]))
	elif "--worldmap-shot" in args:
		_worldmap_shot(args[args.find("--worldmap-shot") + 1])
	elif "--questrun-test" in args:
		_questrun_test(args[args.find("--questrun-test") + 1], Array(str(args[args.find("--questrun-test") + 2]).split(",")))
	elif "--mechshot-test" in args:
		_mechshot_test(args[args.find("--mechshot-test") + 1], str(args[args.find("--mechshot-test") + 2]), Array(str(args[args.find("--mechshot-test") + 3]).split(",")))
	elif "--stagetour-test" in args:
		_stage_tour_test(args[args.find("--stagetour-test") + 1], Array(str(args[args.find("--stagetour-test") + 2]).split(",")))
	elif "--arenaflat-test" in args:
		_arena_flat_test(str(args[args.find("--arenaflat-test") + 1]), str(args[args.find("--arenaflat-test") + 2]))
	elif "--crusader-test" in args:
		_crusader_test(args[args.find("--crusader-test") + 1])
	elif "--skillbar-test" in args:
		_skillbar_test(args[args.find("--skillbar-test") + 1])
	elif "--title-test" in args:
		_title_test(args[args.find("--title-test") + 1])
	elif "--overcard-test" in args:
		_overcard_test(args[args.find("--overcard-test") + 1])
	elif "--clownpick-test" in args:
		_clownpick_test(args[args.find("--clownpick-test") + 1])
	elif "--banishstat-test" in args:
		_banishstat_test()
	elif "--batch21-test" in args:
		_batch21_test(args[args.find("--batch21-test") + 1])
	elif "--dual-test" in args:
		_dual_test(args[args.find("--dual-test") + 1])
	elif "--buffrow-test" in args:
		_buffrow_test(args[args.find("--buffrow-test") + 1])
	elif "--traps-test" in args:
		_traps_test(args[args.find("--traps-test") + 1])
	elif "--merge-test" in args:
		_merge_test(args[args.find("--merge-test") + 1])
	elif "--invcut-test" in args:
		_invcut_test(args[args.find("--invcut-test") + 1])
	elif "--chestglow-test" in args:
		_chestglow_test(args[args.find("--chestglow-test") + 1])
	elif "--streak-test" in args:
		_streak_test(args[args.find("--streak-test") + 1])
	elif "--questicon-test" in args:
		_questicon_test(args[args.find("--questicon-test") + 1])
	elif "--gallop-test" in args:
		_gallop_test(args[args.find("--gallop-test") + 1])
	elif "--snaremove-test" in args:
		_snaremove_test()
	elif "--snare-test" in args:
		_snare_test(args[args.find("--snare-test") + 1])
	elif "--shiftcmp-test" in args:
		_shiftcmp_test(args[args.find("--shiftcmp-test") + 1])
	elif "--switch-test" in args:
		_switch_test(args[args.find("--switch-test") + 1])
	elif "--togglepop-test" in args:
		_togglepop_test(args[args.find("--togglepop-test") + 1])
	elif "--snbuild-test" in args:
		_snbuild_test(args[args.find("--snbuild-test") + 1])
	elif "--snmult-test" in args:
		_snmult_test(args[args.find("--snmult-test") + 1])
	elif "--pickfix-test" in args:
		_pickfix_test()
	elif "--hypernovice-test" in args:
		_hypernovice_test(args[args.find("--hypernovice-test") + 1])
	elif "--shadowkill-test" in args:
		_shadowkill_test(args[args.find("--shadowkill-test") + 1])
	elif "--kafrapick-test" in args:
		_kafrapick_test(args[args.find("--kafrapick-test") + 1])
	elif "--zonemerge-test" in args:
		_zonemerge_test()
	elif "--ymirgift-test" in args:
		_ymirgift_test()
	elif "--kafrastart-test" in args:
		_kafrastart_test(args[args.find("--kafrastart-test") + 1])
	elif "--kafrawalk-test" in args:
		_kafrawalk_test(args[args.find("--kafrawalk-test") + 1])
	elif "--lkpassives-test" in args:
		_lkpassives_test()
	elif "--pecoride-test" in args:
		_pecoride_test()
	elif "--statrows-test" in args:
		_statrows_test(args[args.find("--statrows-test") + 1])
	elif "--crashnote-test" in args:
		_crashnote_test(args[args.find("--crashnote-test") + 1])
	elif "--simplemap-test" in args:
		_simplemap_test(args[args.find("--simplemap-test") + 1])
	elif "--galope-test" in args:
		_galope_test(args[args.find("--galope-test") + 1])
	elif "--setnet-test" in args:
		_setnet_test(args[args.find("--setnet-test") + 1], Array(args).slice(args.find("--setnet-test") + 2))
	elif "--bardwpn-test" in args:
		_bardwpn_test(args[args.find("--bardwpn-test") + 1])
	elif "--gachatab-test" in args:
		_gachatab_test(args[args.find("--gachatab-test") + 1])
	elif "--sniperreal-test" in args:
		_sniperreal_test(Array(args).slice(args.find("--sniperreal-test") + 1))
	elif "--bardreal-test" in args:
		_bardreal_test(Array(args).slice(args.find("--bardreal-test") + 1))
	elif "--faithreal-test" in args:
		_faithreal_test(Array(args).slice(args.find("--faithreal-test") + 1))
	elif "--mvpreal-test" in args:
		_mvpreal_test(Array(args).slice(args.find("--mvpreal-test") + 1))
	elif "--orbmech-test" in args:
		_orbmech_test()
	elif "--dotreal-test" in args:
		_dotreal_test(args[args.find("--dotreal-test") + 1], args[args.find("--dotreal-test") + 2] if args.size() > args.find("--dotreal-test") + 2 else "")
	elif "--dotcmp-test" in args:
		_dotcmp_test()
	elif "--setdoc-test" in args:
		_setdoc_test()
	elif "--buildsize-test" in args:
		var bs: = args.find("--buildsize-test")
		_buildsize_test(args[bs + 1], int(args[bs + 2]), args[bs + 3])
	elif "--ifritset-test" in args:
		_ifritset_test(args[args.find("--ifritset-test") + 1])
	elif "--dreamaegis-test" in args:
		_dreamaegis_test(args[args.find("--dreamaegis-test") + 1])
	elif "--thorset-test" in args:
		_thorset_test(args[args.find("--thorset-test") + 1])
	elif "--monkcombo-test" in args:
		_monkcombo_test(args[args.find("--monkcombo-test") + 1])
	elif "--pose-test" in args:
		_pose_test(args[args.find("--pose-test") + 1])
	elif "--hypnoui-test" in args:
		_hypnoui_test(args[args.find("--hypnoui-test") + 1])
	elif "--heat-test" in args:
		_heat_test(args[args.find("--heat-test") + 1])
	elif "--hires-test" in args:
		_hires_test(args[args.find("--hires-test") + 1])
	elif "--townsound-test" in args:
		_townsound_test()
	elif "--newmaps-test" in args:
		_newmaps_test(args[args.find("--newmaps-test") + 1])
	elif "--ruwach-test" in args:
		_ruwach_test(args[args.find("--ruwach-test") + 1])
	elif "--monk-test" in args:
		_monk_test(args[args.find("--monk-test") + 1])
	elif "--karma-test" in args:
		var at: = args.find("--karma-test")
		_karma_test(args[at + 1], args[at + 2] if args.size() > at + 2 and not str(args[at + 2]).begins_with("--") else "light")
	elif "--status-test" in args:
		_status_test(args[args.find("--status-test") + 1])
	elif "--occult-test" in args:
		_occult_test(args[args.find("--occult-test") + 1])
	elif "--mvpfx-test" in args:
		var i: = args.find("--mvpfx-test")
		_mvpfx_test(args[i + 1], args[i + 2] if args.size() > i + 2 else "ork_hero")
	elif "--pacts-test" in args:
		_pacts_test(args[args.find("--pacts-test") + 1])
	elif "--helcrowd-test" in args:
		_helcrowd_test(args[args.find("--helcrowd-test") + 1])
	elif "--hordefps-test" in args:
		_hordefps_test()
	elif "--memprobe" in args:
		_memprobe()
	elif "--partyloot-test" in args:
		_partyloot_test()
	elif "--lootpanel-test" in args:
		_lootpanel_test(args[args.find("--lootpanel-test") + 1])
	elif "--stagger-pacts-test" in args:
		_stagger_pacts_test(args[args.find("--stagger-pacts-test") + 1])
	elif "--protect-test" in args:
		_protect_test(args[args.find("--protect-test") + 1])
	elif "--mvphp-test" in args:
		_mvphp_test()
	elif "--rebirthui-test" in args:
		_rebirthui_test(args[args.find("--rebirthui-test") + 1])
	elif "--tank-test" in args:
		_tank_test(args[args.find("--tank-test") + 1], args[args.find("--tank-test") + 2])
	elif "--party-test" in args:
		_party_test(args[args.find("--party-test") + 1])
	elif "--coop-ui-test" in args:
		_coop_ui_test(args[args.find("--coop-ui-test") + 1])
	elif "--partyhud-test" in args:
		_partyhud_test(args[args.find("--partyhud-test") + 1])
	elif "--coopwin-test" in args:
		_coopwin_test(args[args.find("--coopwin-test") + 1])
	elif "--chef-test" in args:
		_chef_test(args[args.find("--chef-test") + 1])
	elif "--prep-test" in args:
		_prep_test(args[args.find("--prep-test") + 1])

	elif "--procs-test" in args:
		_procs_test(args[args.find("--procs-test") + 1])
	elif "--meter-test" in args:
		_meter_test(args[args.find("--meter-test") + 1])
	elif "--unique-test" in args:
		_unique_test(args[args.find("--unique-test") + 1])
	elif "--combo-test" in args:
		_combo_test(args[args.find("--combo-test") + 1])
	elif "--lethal-test" in args:
		_lethal_test(args[args.find("--lethal-test") + 1])
	elif "--cleave-test" in args:
		_cleave_test()
	elif "--job-show-test" in args:
		_job_show_test(args[args.find("--job-show-test") + 1])
	elif "--eos-quit-test" in args:
		_eos_quit_test()
	elif "--coins-test" in args:
		_coins_test(args[args.find("--coins-test") + 1])
	elif "--runopts-test" in args:
		_runopts_test(args[args.find("--runopts-test") + 1])
	elif "--options-test" in args:
		_options_test(args[args.find("--options-test") + 1])
	elif "--goldbox-test" in args:
		_goldbox_test(args[args.find("--goldbox-test") + 1])
	elif "--banish-test" in args:
		_banish_test()
	elif "--statmax-test" in args:
		_statmax_test(args[args.find("--statmax-test") + 1])
	elif "--startpick-test" in args:
		_startpick_test(args[args.find("--startpick-test") + 1])
	elif "--jobpick-test" in args:
		_jobpick_test(args[args.find("--jobpick-test") + 1])
	elif "--mvpchest-test" in args:
		_mvpchest_test()
	elif "--npc-test" in args:
		_npc_test(args[args.find("--npc-test") + 1])
	elif "--crit-test" in args:
		_crit_test(args[args.find("--crit-test") + 1])
	elif "--frenzy-test" in args:
		_frenzy_test(args[args.find("--frenzy-test") + 1])
	elif "--storm-test" in args:
		_storm_test(args[args.find("--storm-test") + 1])
	elif "--guard-test" in args:
		_guard_test(args[args.find("--guard-test") + 1])
	elif "--peco-test" in args:
		_peco_test(args[args.find("--peco-test") + 1])
	elif "--fists-test" in args:
		_fists_test(args[args.find("--fists-test") + 1])
	elif "--charge-test" in args:
		_charge_test(args[args.find("--charge-test") + 1])
	elif "--sig-test" in args:
		_sig_test(args[args.find("--sig-test") + 1])
	elif "--unique-bench" in args:
		_unique_bench()
	elif "--rail-test" in args:
		_rail_test(args[args.find("--rail-test") + 1])
	elif "--sideword-test" in args:
		_sideword_test(args[args.find("--sideword-test") + 1])
	elif "--evodup-test" in args:
		_evodup_test()
	elif "--orbit-test" in args:
		_orbit_test(args[args.find("--orbit-test") + 1])
	elif "--towerhud-test" in args:
		_towerhud_test(args[args.find("--towerhud-test") + 1])
	elif "--trainsafe-test" in args:
		_trainsafe_test()
	elif "--trainreset-test" in args:
		_trainreset_test(args[args.find("--trainreset-test") + 1])
	elif "--festbuff-test" in args:
		_festbuff_test()
	elif "--towerbuff-test" in args:
		_towerbuff_test(args[args.find("--towerbuff-test") + 1])
	elif "--seek-test" in args:
		_seek_test()
	elif "--pottransfer-test" in args:
		_pottransfer_test(args[args.find("--pottransfer-test") + 1])
	elif "--potion-test" in args:
		_potion_test(args[args.find("--potion-test") + 1])
	elif "--critnum-test" in args:
		_critnum_test(args[args.find("--critnum-test") + 1])
	elif "--falcon-test" in args:
		_falcon_test(args[args.find("--falcon-test") + 1])
	elif "--ninja-test" in args:
		_ninja_test(args[args.find("--ninja-test") + 1])
	elif "--filter-test" in args:
		_filter_test(args[args.find("--filter-test") + 1])
	elif "--privacy-test" in args:
		_privacy_test(args[args.find("--privacy-test") + 1])
	elif "--screens-test" in args:
		_screens_test(args[args.find("--screens-test") + 1])


func _layout() -> void :
	var view: = get_viewport().get_visible_rect().size
	_panel.position = Vector2(view.x - W - 8.0, 8.0)
	_panel.size = Vector2(W, view.y - 16.0)


func _input(event: InputEvent) -> void :
	var k: = event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_F1 and k.alt_pressed:
		toggle()
		get_viewport().set_input_as_handled()


func toggle() -> void :
	_used = true
	_panel.visible = not _panel.visible
	if _panel.visible:
		_rebuild()


func _process(delta: float) -> void :
	var p: = world.player if world.running and is_instance_valid(world.player) else null
	if p != null:
		if _god:
			p.hp = p.max_hp

		if _oneshot and p.dmg_mult < 1000.0:
			p.dmg_mult *= 10000.0
	var tags: = []
	if not is_equal_approx(Engine.time_scale, 1.0):
		tags.append("x%s" % str(Engine.time_scale))
	if _god:
		tags.append("GOD")
	if _oneshot:
		tags.append("ONE-SHOT")
	if GameData.has_meta("no_spawn"):
		tags.append("NO SPAWN")

	_badge.text = ("DEBUG  " + "  ".join(tags)) if not tags.is_empty() and _used else ""
	_info_t -= delta
	if _info_t > 0.0:
		return
	_info_t = 0.25
	if world.running:
		_dps_samples.append([world.time, float(world.meter_stats.get("total", 0.0))])
		while _dps_samples.size() > 1 and world.time - float(_dps_samples[0][0]) > 5.0:
			_dps_samples.pop_front()
	if _panel.visible:
		_info.text = _info_text()
		if _prof_info != null and is_instance_valid(_prof_info):
			_prof_info.text = _profile_text()





func _style_tabs(t: TabContainer) -> void :
	var body: = StyleBoxFlat.new()
	body.bg_color = UiKit.PANEL_SOFT
	body.border_color = UiKit.GOLD_DIM
	body.set_border_width_all(1)
	body.set_corner_radius_all(4)
	body.set_content_margin_all(8)
	t.add_theme_stylebox_override("panel", body)
	for k in ["tab_selected", "tab_unselected", "tab_hovered"]:
		var tab: = StyleBoxFlat.new()
		tab.bg_color = UiKit.PANEL_SOFT if k == "tab_selected" else (Color(0.86, 0.88, 0.93) if k == "tab_unselected" else Color(0.95, 0.96, 0.99))
		tab.border_color = UiKit.GOLD if k == "tab_selected" else UiKit.GOLD_DIM
		tab.set_border_width_all(1)
		tab.border_width_top = 3 if k == "tab_selected" else 1
		tab.corner_radius_top_left = 4
		tab.corner_radius_top_right = 4
		tab.content_margin_left = 12
		tab.content_margin_right = 12
		tab.content_margin_top = 4
		tab.content_margin_bottom = 4
		t.add_theme_stylebox_override(k, tab)
	t.add_theme_color_override("font_selected_color", UiKit.TEXT)
	t.add_theme_color_override("font_unselected_color", UiKit.MUTED)
	t.add_theme_color_override("font_hovered_color", UiKit.TEXT)



func _style_button(b: Button) -> void :
	var ref: = UiKit.button("")
	for k in ["normal", "hover", "pressed", "focus"]:
		var sb: = (ref.get_theme_stylebox(k) as StyleBox).duplicate() as StyleBoxFlat
		sb.content_margin_top = 3
		sb.content_margin_bottom = 3
		b.add_theme_stylebox_override(k, sb)
	for c in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		b.add_theme_color_override(c, UiKit.TEXT)
	b.add_theme_font_override("font", UiKit.FONT_BODY)
	ref.free()

func _page(title: String) -> VBoxContainer:
	var scroll: = ScrollContainer.new()
	scroll.name = title
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tabs.add_child(scroll)
	var col: = VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 4)
	scroll.add_child(col)
	return col


func _section(parent: Control, text: String) -> void :
	var l: = UiKit.label(text, 12, UiKit.GOLD, true)
	parent.add_child(l)


func _row(parent: Control) -> HFlowContainer:
	var r: = HFlowContainer.new()
	r.add_theme_constant_override("h_separation", 4)
	r.add_theme_constant_override("v_separation", 4)
	parent.add_child(r)
	return r


func _btn(parent: Control, text: String, fn: Callable, primary: = false) -> Button:
	var b: = UiKit.button(text, primary)
	b.custom_minimum_size = Vector2(0, 26)
	b.add_theme_font_size_override("font_size", 12)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(fn)
	parent.add_child(b)
	return b



func _danger_btn(parent: Control, text: String, fn: Callable) -> void :
	var b: = UiKit.button(text)
	b.custom_minimum_size = Vector2(0, 26)
	b.add_theme_font_size_override("font_size", 12)
	b.focus_mode = Control.FOCUS_NONE
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(c, Color(0.75, 0.1, 0.1))
	parent.add_child(b)
	b.pressed.connect(_confirm_press.bind(b, text, fn))


func _confirm_press(b: Button, text: String, fn: Callable) -> void :
	var now: = Time.get_ticks_msec()
	if now - int(_confirm.get(text, -99999)) < 3000:
		_confirm.erase(text)
		b.text = text
		fn.call()
		return
	_confirm[text] = now
	b.text = "¿Seguro? pulsa otra vez"
	get_tree().create_timer(3.0, true, false, true).timeout.connect( func():
		if is_instance_valid(b):
			b.text = text)


func _pick(parent: Control, items: Array, selected: = "") -> OptionButton:
	var o: = OptionButton.new()
	o.focus_mode = Control.FOCUS_NONE
	o.add_theme_font_size_override("font_size", 12)
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	o.fit_to_longest_item = false
	o.custom_minimum_size = Vector2(160, 0)
	_style_button(o)
	for it in items:
		o.add_item(str(it[1]))
		o.set_item_metadata(o.item_count - 1, it[0])
		if str(it[0]) == selected:
			o.select(o.item_count - 1)
	parent.add_child(o)
	return o


func _picked(o: OptionButton) -> String:
	return str(o.get_item_metadata(o.selected)) if o != null and o.selected >= 0 else ""


func _spin(parent: Control, lo: float, hi: float, value: float) -> SpinBox:
	var s: = SpinBox.new()
	s.min_value = lo
	s.max_value = hi
	s.value = value
	s.rounded = true
	s.focus_mode = Control.FOCUS_NONE
	var edit: = s.get_line_edit()
	edit.add_theme_font_size_override("font_size", 12)
	edit.add_theme_color_override("font_color", UiKit.TEXT)
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color.WHITE
	sb.border_color = Color(0.62, 0.64, 0.7)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(4)
	edit.add_theme_stylebox_override("normal", sb)
	edit.add_theme_stylebox_override("focus", sb)
	parent.add_child(s)
	return s


func _named(dict: Dictionary, filter: = Callable()) -> Array:
	var out: = []
	for id in dict:
		if filter.is_valid() and not filter.call(id):
			continue
		out.append([id, "%s  (%s)" % [str(dict[id].get("name", id)), id]])
	out.sort_custom( func(a, b): return str(a[1]).naturalnocasecmp_to(str(b[1])) < 0)
	return out


func _toast(text: String) -> void :
	print("DEBUG ", text)
	if world.hud != null and world.running:
		world.hud.announce(text, Color(1, 0.85, 0.4))




func _rebuild() -> void :
	var keep: = _tabs.current_tab
	for c in _tabs.get_children():
		_tabs.remove_child(c)
		c.queue_free()
	_prof_info = null
	_build_run()
	_build_hero()
	_build_loot()
	_build_profile()
	if keep >= 0 and keep < _tabs.get_tab_count():
		_tabs.current_tab = keep


func _build_run() -> void :
	var col: = _page("Partida")
	_section(col, "Velocidad del juego (Engine.time_scale)")
	var r: = _row(col)
	for s in SPEEDS:
		_btn(r, "x%s" % str(s), func(): Engine.time_scale = s, is_equal_approx(Engine.time_scale, s))
	r = _row(col)
	_btn(r, "Pausa on/off", func(): get_tree().paused = not get_tree().paused)
	_btn(r, "Spawns on/off", func():
		if GameData.has_meta("no_spawn"):
			GameData.remove_meta("no_spawn")
		else:
			GameData.set_meta("no_spawn", true))
	_section(col, "Empezar una partida")
	r = _row(col)
	var cls: = world.player.class_id if world.running and is_instance_valid(world.player) else "swordsman"
	_run_class = _pick(r, _named(GameData.CLASSES), cls)
	r = _row(col)
	_run_stage = _pick(r, _named(GameData.STAGES), world.stage_id)
	r = _row(col)
	r.add_child(UiKit.label("Peligro", 12))
	_run_danger = _spin(r, 1, GameData.DANGER_MAX, world.danger)
	r = _row(col)
	_btn(r, "Iniciar", func(): _start(false), true)
	_btn(r, "Iniciar en el MVP", func(): _start(true))
	_btn(r, "Torre: pelea del piso 100", _tower_100)
	r = _row(col)
	r.add_child(UiKit.label("Torre de Hel, piso", 12))
	var hel_floor: = _spin(r, 1, 200, 1)
	_btn(r, "Bajar", func(): _hel_tower(int(hel_floor.value)))
	_btn(r, "+2 Lágrimas", func():
		Save.add_material("hel_tear", 2)
		_toast("Lágrimas de Hel: %d" % Save.material("hel_tear")))
	if not world.running:
		return
	_section(col, "Reloj de la partida  (%s)" % UiKit.time_text(world.time))
	r = _row(col)
	for secs in [30, 60, 300]:
		_btn(r, "+%s" % UiKit.time_text(secs), func(): _advance(secs))
	_btn(r, "Saltar al MVP", func(): _to_mvp(false))
	_btn(r, "Entrar al MVP", func(): _to_mvp(true))
	_section(col, "Peligro de esta partida (monstruos nuevos)")
	r = _row(col)
	_danger_now = _spin(r, 1, GameData.DANGER_MAX, world.danger)
	_btn(r, "Aplicar", func(): _set_danger(int(_danger_now.value)))
	_section(col, "Monstruos")
	r = _row(col)
	_mob_pick = _pick(r, _named(GameData.MONSTERS), str(world.stage.mvp))
	r = _row(col)
	_mob_count = _spin(r, 1, 100, 1)
	_btn(r, "Spawn", func(): _spawn(false))
	_btn(r, "Spawn feroz", func(): _spawn(true))
	r = _row(col)
	for kind in GameData.SPECIAL_KINDS:
		if kind != "feroz":
			_btn(r, "Spawn %s" % kind, func(): _spawn(true, kind))
	_btn(r, "Poring Dorado", func(): world.spawn_runner())
	r = _row(col)
	_btn(r, "Matar todo", _kill_all)
	_btn(r, "Matar jefe / MVP", _kill_boss)
	_btn(r, "Elite del mapa", _stage_elite)
	_btn(r, "Satan Morroc", _spawn_morroc)
	_btn(r, "Final de Infinito", _spawn_finale)
	_section(col, "Terminar")
	r = _row(col)
	_btn(r, "Ganar partida", func(): world._end_run(true))
	_btn(r, "Perder partida", func(): world._end_run(false))
	_btn(r, "Modo infinito", func():
		if not world.endless:
			world.continue_endless())


func _build_hero() -> void :
	var col: = _page("Héroe")
	if not world.running or not is_instance_valid(world.player):
		col.add_child(UiKit.label("Empieza una partida para usar esta pestaña.", 12, UiKit.MUTED))
		return
	var p: = world.player


	_section(col, "Héroe de prueba (todo al máximo)")
	var r: = _row(col)
	if p.job2.is_empty():
		var hero_paths: = GameData.job_paths(p.class_id)
		for i in hero_paths.size():
			_btn(r, "Al máximo como %s" % str(hero_paths[i].name), func(): _max_hero(i), i == 0)
		if hero_paths.is_empty():
			_btn(r, "Al máximo", func(): _max_hero(-1), true)
	else:
		_btn(r, "Al máximo (%s)" % p.job_name(), func(): _max_hero(-1), true)
	_btn(r, "Solo el equipo al máximo", func():
		_max_gear(p)
		_toast("Equipo al máximo")
		_rebuild())
	_btn(r, "Potencial perfecto al equipo", func():
		for k in p.equipment.slots:
			if p.equipment.slots[k] != null:
				_max_pot(p.equipment.slots[k])
		p.recompute()
		_toast("Potencial Legendario perfecto en todo")
		_rebuild())
	_section(col, "Supervivencia")
	r = _row(col)
	var god: = func():
		_god = not _god

		if _god:
			GameData.set_meta("tour_god", true)
		else:
			GameData.remove_meta("tour_god")
		_rebuild()
	_btn(r, "Vida infinita: %s" % ("SÍ" if _god else "no"), god, _god)
	_btn(r, "Siguiente fase del MVP", _next_phase)
	var oneshot: = func():
		_oneshot = not _oneshot
		if not _oneshot:
			p.recompute()
		_rebuild()
	_btn(r, "Un golpe mata: %s" % ("SÍ" if _oneshot else "no"), oneshot, _oneshot)
	r = _row(col)
	_btn(r, "Curar", func(): p.hp = p.max_hp)
	_btn(r, "Vida a 10%", func(): p.hp = p.max_hp * 0.1)
	_btn(r, "+1 resurrección", func(): p.revives += 1)
	_btn(r, "Recargar habilidades", func(): p.cut_cooldowns(999.0))
	_section(col, "Nivel  (Lv %d)" % p.level)
	r = _row(col)
	_btn(r, "+1 nivel (elegir)", func(): p.add_xp((p.xp_need - p.xp) / maxf(0.01, p.pace_xp * p.xp_mult) + 0.01))
	_btn(r, "+5 auto", func(): _auto_levels(5))
	_btn(r, "+20 auto", func(): _auto_levels(20))
	r = _row(col)
	if p.job2.is_empty():
		var paths: = GameData.job_paths(p.class_id)
		for i in paths.size():
			_btn(r, "Cambio a %s" % str(paths[i].name), func():
				world.do_job_change(i)
				_rebuild())
	_section(col, "Habilidades")
	r = _row(col)
	var pool: = []
	for id in p.skill_pool() + p.passive_pool():
		if GameData.SKILLS.has(id) and not pool.any( func(x): return x[0] == id):
			var lv: = int(p.skills[id].level) if p.skills.has(id) else 0
			pool.append([id, "%s  Lv %d%s" % [str(GameData.SKILLS[id].name), lv, 
				"  (pasiva)" if GameData.SKILLS[id].type == "passive" else ""]])
	_skill_pick = _pick(r, pool)
	r = _row(col)
	_btn(r, "+1 nivel", func():
		var id: = _picked(_skill_pick)
		if id != "" and ( not p.skills.has(id) or int(p.skills[id].level) < GameData.MAX_SKILL_LEVEL):
			p.add_skill(id)
			p.recompute()
			world.hud.bind(world)
			_rebuild())
	_btn(r, "Todas al máximo", func():
		for id in p.skills:
			if not GameData.SKILLS[id].get("evolved", false):
				p.skills[id].level = GameData.MAX_SKILL_LEVEL
		p.recompute()
		_rebuild())
	_btn(r, "Evolucionar todas", func():
		var n: = 0
		for id in p.skills.keys():
			if GameData.EVOLUTIONS.has(id):
				p.evolve(id)
				n += 1
		p.recompute()
		world.hud.bind(world)
		_toast("%d evoluciones" % n)
		_rebuild())
	_section(col, "Atributos (+5)")
	r = _row(col)
	for st in p.stats:
		var add: = func():
			for i in 5:
				p.add_stat(st)
		_btn(r, str(st).to_upper(), add)
	_section(col, "Poderes")
	r = _row(col)
	for id in GameData.POWER_DROPS:
		_btn(r, str(GameData.POWER_DROPS[id].get("name", id)), func(): p.add_power(id))


func _build_loot() -> void :
	var col: = _page("Botín")
	if not world.running or not is_instance_valid(world.player):
		col.add_child(UiKit.label("Empieza una partida para usar esta pestaña.", 12, UiKit.MUTED))
		return
	var p: = world.player
	_section(col, "Cofres")
	var r: = _row(col)
	_btn(r, "Pequeño", func(): world._drop_chest(_near(), 1, -1))
	_btn(r, "Elite", func(): world._drop_chest(_near(), GameData.CHEST_ROLLS.elite, 0))
	_btn(r, "Jefe", func(): world._drop_chest(_near(), GameData.CHEST_ROLLS.boss, 1))
	_btn(r, "MVP", func(): world._drop_chest(_near(), GameData.CHEST_ROLLS.boss, 2))
	_section(col, "Equipo")
	r = _row(col)
	_item_pick = _pick(r, _named(GameData.ITEMS, func(id): return GameData.ITEMS[id].get("legendary", false)))
	r = _row(col)
	_btn(r, "Dar legendario", func(): _give_item(_picked(_item_pick), 0))
	r = _row(col)
	var all: = _named(GameData.ITEMS, func(id): return not GameData.ITEMS[id].get("legendary", false))
	var common: = _pick(r, all)
	r = _row(col)
	for n in 4:
		_btn(r, "Dar (%d ranuras)" % n, func(): _give_item(_picked(common), n))
	r = _row(col)
	_btn(r, "+10 Oridecon", func(): p.equipment.ores.oridecon = int(p.equipment.ores.oridecon) + 10)
	_btn(r, "+10 Elunium", func(): p.equipment.ores.elunium = int(p.equipment.ores.elunium) + 10)
	_btn(r, "+10000 zeny", func(): world.add_zeny(10000, "debug"))
	_btn(r, "+20 Star Crumbs", func():
		Save.add_material("star_crumb", 20)
		_toast("Star Crumbs: %d" % Save.material("star_crumb")))
	_section(col, "Cartas")
	r = _row(col)
	_card_pick = _pick(r, _named(GameData.CARDS))
	r = _row(col)
	_btn(r, "Dar carta", func():
		var id: = _picked(_card_pick)
		if id != "":
			_toast("Carta: %s → %s" % [id, p.add_card(id)]))
	_btn(r, "Carta al azar", func():
		var id: String = GameData.CARDS.keys().pick_random()
		_toast("Carta: %s → %s" % [id, p.add_card(id)]))


func _build_profile() -> void :
	var col: = _page("Perfil")
	_prof_info = UiKit.label("", 11, UiKit.TEXT)
	_prof_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prof_info.custom_minimum_size = Vector2(W - 40.0, 0)
	_prof_info.text = _profile_text()
	col.add_child(_prof_info)
	_section(col, "Clase")
	var r: = _row(col)
	var cls: = world.player.class_id if world.running and is_instance_valid(world.player) else _picked(_run_class)
	_prof_class = _pick(r, _named(GameData.CLASSES), cls)
	r = _row(col)
	r.add_child(UiKit.label("Nivel de clase", 12))
	_prof_level = _spin(r, 1, GameData.REBIRTH_CLASS_MAX_LEVEL, int(Save.class_progress(_picked(_prof_class)).level))
	_prof_class.item_selected.connect( func(_i):
		_prof_level.value = int(Save.class_progress(_picked(_prof_class)).level)
		_prof_info.text = _profile_text())
	_btn(r, "Aplicar", func(): _set_class_level(_picked(_prof_class), int(_prof_level.value)))
	r = _row(col)
	_btn(r, "Nivel máximo", func():
		var c: = _picked(_prof_class)
		_set_class_level(c, Save.class_max_level(c)))
	_btn(r, "Dar rebirth", func(): _set_reborn(_picked(_prof_class), true))
	_btn(r, "Quitar rebirth", func(): _set_reborn(_picked(_prof_class), false))
	_btn(r, "Desbloquear clase", func(): _unlock_class(_picked(_prof_class)))
	r = _row(col)
	_btn(r, "Personaje de prueba (equipo inicial al máximo)", func(): _test_character(_picked(_prof_class)), true)
	_section(col, "Juramentos (Infierno 10)  ·  %s" % ("Juramento %d" % GameData.oath_points(Save.oaths()) if not Save.oaths().is_empty() else "ninguno"))
	r = _row(col)
	_btn(r, "Todos al máximo", func():
		for o in GameData.OATHS:
			Save.set_oath(str(o.id), (o.pts as Array).size())
		Save.flush()
		_toast("Juramento %d" % GameData.oath_points(Save.oaths()))
		_rebuild())
	_btn(r, "Juramento 10", func():
		for o in GameData.OATHS:
			Save.set_oath(str(o.id), 0)
		var pts: = 0
		for o in GameData.OATHS:
			for rank in range((o.pts as Array).size(), 0, -1):
				if pts + int(o.pts[rank - 1]) <= 10:
					Save.set_oath(str(o.id), rank)
					pts += int(o.pts[rank - 1])
					break
		Save.flush()
		_toast("Juramento %d" % GameData.oath_points(Save.oaths()))
		_rebuild())
	_btn(r, "Ninguno", func():
		for o in GameData.OATHS:
			Save.set_oath(str(o.id), 0)
		Save.flush()
		_rebuild())
	_btn(r, "+50 Star Crumbs", func():
		Save.add_material("star_crumb", 50)
		Save.flush()
		_toast("Star Crumbs: %d" % Save.material("star_crumb")))
	_section(col, "Monedas")
	r = _row(col)
	_btn(r, "+100k zeny", func(): Save.add_zeny(100000))
	_btn(r, "Zeny a 0", func():
		Save.data.zeny = 0
		Save.mark_dirty())
	_btn(r, "+100 Poring Coins", func():
		Save.data.coins = Save.coins() + 100
		Save.mark_dirty())
	_btn(r, "+1 Ymir", func(): Save.add_ymir_fragment(1))
	_btn(r, "+20 Oridecon/Elunium", func():
		Save.add_material("oridecon", 20)
		Save.add_material("elunium", 20))
	_section(col, "Mundo")
	r = _row(col)
	_btn(r, "Todos los MVP vencidos", func():
		for sid in GameData.STAGES:
			Save.clear_stage(sid)
			Save.mark_entered(sid))
	_btn(r, "Peligro máximo", func():
		Save.data["max_danger"] = GameData.DANGER_MAX
		Save.mark_dirty())
	_btn(r, "Peligro a 1", func():
		Save.data["max_danger"] = 1
		Save.mark_dirty())
	_btn(r, "Mapas sin MVP", func():
		Save.data.stages = {}
		Save.data["stages_hard"] = {}
		Save.data["danger_best"] = {}
		Save.mark_dirty())
	_btn(r, "Mapas sin explorar", func():
		Save.data["entered"] = {}
		Save.mark_dirty())
	_section(col, "Colecciones")
	r = _row(col)
	_btn(r, "Todas las cartas", func():
		for id in GameData.CARDS:
			Save.add_card(id))
	_btn(r, "Todas las mascotas", func():
		for id in GameData.PETS:
			Save.add_pet(id))
	_btn(r, "Todas las quests", func():
		for sid in GameData.QUESTS:
			Save.complete_quest(sid))
	_btn(r, "Mejoras Kafra y Sabio al máx.", _max_upgrades)
	_btn(r, "Torre: todos los pisos", func():
		Save.dev_tower_floors()
		_toast("Torre: pisos desbloqueados hasta el %d" % (Save.tower_checkpoints().back())))
	_btn(r, "Logros: comprobar", func(): _toast("%d logros nuevos" % Achievements.check().size()))
	_btn(r, "Logros: borrar", func():
		Save.data.achievements = {}
		Save.data.coins = 0
		Save.mark_dirty())
	_section(col, "Todo el progreso")
	r = _row(col)
	_danger_btn(r, "PROGRESO 100%", _full_progress)
	_danger_btn(r, "BORRAR TODO EL PROGRESO", _wipe)
	r = _row(col)
	_btn(r, "Volver al login (refrescar)", _back_to_login)




func _info_text() -> String:
	var lines: = []
	lines.append("FPS %d  ·  nodos %d  ·  time_scale x%s" % [Engine.get_frames_per_second(), 
		get_tree().get_node_count(), str(Engine.time_scale)])
	if not world.running or not is_instance_valid(world.player):
		lines.append("Sin partida  ·  mapa %s" % world.stage_id)
		return "\n".join(lines)
	var p: = world.player
	var dps: = 0.0
	if _dps_samples.size() > 1:
		var a: Array = _dps_samples[0]
		var b: Array = _dps_samples[-1]
		dps = (float(b[1]) - float(a[1])) / maxf(0.25, float(b[0]) - float(a[0]))
	lines.append("%s  ·  %s  ·  peligro %d%s  ·  ritmo x%s  ·  raid %s" % [world.stage_id, UiKit.time_text(world.time), 
		world.danger, " (día)" if world.featured else "", str(world.pace), world.raid.state])
	lines.append("Monstruos %d  ·  kills %d  ·  DPS 5s %d  ·  total %d  ·  recibido %d" % [world.enemies.size(), world.kills, 
		roundi(dps), roundi(float(world.meter_stats.get("total", 0.0))), roundi(float(world.meter_stats.get("taken", 0.0)))])
	lines.append("%s Lv %d  ·  HP %d/%d  ·  daño x%.2f  ·  recarga x%.2f  ·  área x%.2f  ·  crit %d%%  ·  esquiva %d%%  ·  def %.1f  ·  vel %.1f" % [
		p.job_name(), p.level, roundi(p.hp), roundi(p.max_hp), p.dmg_mult if not _oneshot else p.dmg_mult / 10000.0, 
		p.cd_mult, p.area_mult, roundi(p.crit * 100.0), roundi(p.dodge * 100.0), p.armor, p.move_speed])
	lines.append("Monstruos nuevos: vida x%.2f  ·  daño x%.2f  ·  recompensas x%.2f" % [GameData.danger_hp(world.danger), 
		GameData.danger_dmg(world.danger), p.hard_loot])
	return "\n".join(lines)


func _start(at_mvp: bool) -> void :
	var sid: = _picked(_run_stage)
	var cls: = _picked(_run_class)
	if sid == "" or cls == "":
		return
	var d: = int(_run_danger.value)
	world.menus.close()
	world.set_stage(sid)
	world.danger = d
	world.start_run(cls)

	_set_danger(d)
	_dps_samples.clear()
	if at_mvp:
		await get_tree().process_frame
		_to_mvp(true)
	_rebuild()


func _set_danger(d: int) -> void :
	world.danger = d
	world.hard = d >= GameData.DANGER_HARD
	world.player.hard_loot = GameData.danger_reward(d) * (1.0 + GameData.FEATURED_BONUS if world.featured else 1.0)
	world.player.equipment.legend_bonus = GameData.danger_legend(d) + (GameData.FEATURED_LEGEND if world.featured else 0.0)
	_toast("Peligro %d" % d)




func _advance(secs: float) -> void :
	world.time += secs
	var events: Array = world.stage.events
	while world._event_index < events.size() and float(events[world._event_index].at) < world.time\
	and events[world._event_index].type != "boss":
		world._event_index += 1


func _to_mvp(enter: bool) -> void :
	if not world.running:
		return
	var mvp: = str(world.stage.mvp)
	if world.raid.active():
		if enter and world.raid.state == "portal":
			world.player.position = world.raid.portal_pos
		return
	world.time = maxf(world.time, float(world.stage.mvp_time))
	var events: Array = world.stage.events
	while world._event_index < events.size() and float(events[world._event_index].at) <= world.time + 1.0:
		world._event_index += 1
	if not world.raid.supports(mvp):
		world._run_event({"type": "boss", "mob": mvp})
		return
	world.raid.open_portal(mvp)
	if enter:
		await get_tree().create_timer(0.3, true, false, true).timeout
		world.player.position = world.raid.portal_pos


func _near() -> Vector3:
	var a: = randf() * TAU
	return world.player.position + Vector3(cos(a), 0, sin(a)) * 2.5


func _spawn(feroz: bool, kind: = "") -> void :
	var id: = _picked(_mob_pick)
	if id == "":
		return
	for i in int(_mob_count.value):
		var a: = randf() * TAU
		var at: = world.player.position + Vector3(cos(a), 0, sin(a)) * randf_range(5.0, 9.0)
		world.spawn_enemy(id, at, true, feroz, kind)


func _kill_all() -> void :
	for e in world.enemies.duplicate():
		if is_instance_valid(e) and not e.dead and e.prop == "":
			e.hp = 0.0
			world._kill(e)


func _kill_boss() -> void :
	var target: Enemy = world.raid.boss if world.raid.in_arena() and is_instance_valid(world.raid.boss) else world.boss
	if target != null and is_instance_valid(target) and not target.dead:
		target.hp = 0.0
		world._kill(target)


func _stage_elite() -> void :
	for ev in world.stage.events:
		if ev.type == "elite":
			world._run_event(ev)
			return


func _auto_levels(n: int) -> void :
	var p: = world.player
	for i in n:
		p.level += 1
		p.xp_need = GameData.xp_to_next(p.level)
		var choices: Array = p.build_choices()
		if not choices.is_empty():
			p.apply_choice(choices.pick_random(), world)
	p.recompute()
	world.hud.bind(world)
	_rebuild()





const TEST_LEVEL: = 99


func _max_hero(path: int) -> void :
	var p: = world.player
	p.level = maxi(p.level, TEST_LEVEL)
	p.xp = 0.0
	p.xp_need = GameData.xp_to_next(p.level)
	if p.job2.is_empty() and path >= 0:
		world.do_job_change(path)

	p.skills.clear()
	var actives: Array = (p.job2.get("skills", []) as Array) + (p.def.skills as Array)
	var passives: Array = (p.job2.get("passives", []) as Array) + (p.def.get("passives", []) as Array)
	for id in actives:
		if GameData.SKILLS.has(id) and not p.skills.has(id) and p.count_skills(false) < p.max_skills():
			p.add_skill(str(id))
	for id in passives:
		if GameData.SKILLS.has(id) and not p.skills.has(id) and p.count_skills(true) < p.max_passives():
			p.add_skill(str(id))
	for id in p.skills:
		p.skills[id].level = GameData.MAX_SKILL_LEVEL
	for id in p.skills.keys():
		if GameData.EVOLUTIONS.has(id):
			p.evolve(id)
	for st in p.stats:
		p.stats[st] = maxi(int(p.stats[st]), GameData.MAX_STAT)
	_max_gear(p)
	p.recompute()
	p.hp = p.max_hp
	world.hud.bind(world)
	_toast("Héroe de prueba: %s Lv %d, %d habilidades" % [p.job_name(), p.level, p.skills.size()])
	_rebuild()



func _max_gear(p: Player) -> void :
	var best: = _best_gear(p.class_id, p.equipment)
	for k in best:
		p.equipment.slots[k] = best[k]
	p.equipment.fix_hands()
	p.recompute()
	world.hud.bind(world)




func _best_gear(class_id: String, eq: Equipment) -> Dictionary:
	var out: = {}
	var taken: = {}
	for k in GameData.EQUIP_SLOTS:
		var want: = "acc" if str(k).begins_with("acc") else str(k)
		var pick: = ""
		var top: = -1.0
		for id in GameData.ITEMS:
			var d: Dictionary = GameData.ITEMS[id]
			if str(d.get("slot", "")) != want or d.get("unique", false) or taken.has(id) or d.get("lent", false):
				continue
			if not d.get("legendary", false) and want != "wings":
				continue
			if d.has("class") and str(d["class"]) != class_id:
				continue
			if want == "weapon" and not eq.usable_weapon(str(id)):
				continue
			var sc: = _item_score(d) + (1.0 if d.has("class") else 0.0)
			if sc > top:
				top = sc
				pick = str(id)
		if pick == "":
			continue
		if want == "shield":

			var w = out.get("weapon")
			if w != null:
				eq.slots["weapon"] = w
			if not eq.usable_shield():
				continue
		taken[pick] = true
		out[k] = _max_item(Equipment.make(pick, 0))
	return out



func _item_score(d: Dictionary) -> float:
	var sc: = 0.0
	for src in [d.get("mods", {}), d.get("effects", {})]:
		for key in src:
			var v = src[key]
			if (v is float or v is int) and absf(float(v)) <= 1.0:
				sc += absf(float(v))
	return sc




func _max_item(it: Dictionary) -> Dictionary:
	var d: = Equipment.item_def(it)
	if d.get("wings", false):
		it["refine"] = GameData.WING_REFINE_MAX
	elif Equipment.refinable(it):
		it["refine"] = GameData.MAX_REFINE
	var kind: = Equipment.item_type(it)
	if kind == "weapon":
		it["grade"] = GameData.WEAPON_GRADES.size() - 1
	elif GameData.GEAR_GRADES.has(kind):
		it["grade"] = (GameData.GEAR_GRADES[kind].vals as Array).size() - 1
	it["extra_slots"] = int(it.get("extra_slots", 0)) + Equipment.socket_room(it)
	it["cards"] = []
	var cards: = GameData.CARDS.keys().filter( func(c): return Equipment.card_fits(it, str(c)))
	cards.sort_custom( func(a, b): return _item_score(GameData.CARDS[a]) + (0.5 if GameData.is_mvp_card(a) else 0.0)\
	> _item_score(GameData.CARDS[b]) + (0.5 if GameData.is_mvp_card(b) else 0.0))
	for c in cards:
		if (it.cards as Array).size() >= Equipment.sockets(it):
			break
		it.cards.append(str(c))
	_max_pot(it)
	return it



func _max_pot(it: Dictionary) -> void :
	var t: = GameData.POTENTIAL_TIERS.size()
	var keys: = ["dmg", "skill", "boss"] if Equipment.item_type(it) == "weapon" else ["stats", "dmg", "hp" if Equipment.item_type(it) == "armor" else "skill"]
	var lines: = []
	for k in keys:
		lines.append({"k": k, "t": t, "p": true})
	it["pot"] = {"tier": t, "lines": lines}




func _test_character(c: String) -> void :
	if c == "":
		return
	_unlock_class(c)
	if not GameData.CLASSES[c].get("no_rebirth", false):
		_set_reborn(c, true)
	_set_class_level(c, Save.class_max_level(c))
	var best: = _best_gear(c, Equipment.new(c))
	for k in best:
		var it: Dictionary = best[k]
		var stored: = {"id": str(it.id), "slots": int(it.slots), "extra_slots": int(it.get("extra_slots", 0)), "refine": int(it.refine), 
			"cards": [], "eternal": (it.cards as Array).duplicate(), "pot": (it.pot as Dictionary).duplicate(true), 
			"uid": "test_%s_%s" % [c, k]}
		if it.has("grade"):
			stored["grade"] = int(it.grade)
		Save.remove_from_storage(str(stored.uid))
		Save.storage().append(stored)
		Save.set_loadout_slot(c, str(k), str(stored.uid))
	Save.add_material("star_crumb", 50)
	Save.mark_dirty()
	Save.flush()
	_toast("Personaje de prueba: %s con %d piezas al máximo" % [str(GameData.CLASSES[c].name), best.size()])
	_rebuild()


func _give_item(id: String, slots: int) -> void :
	if id == "":
		return
	var res: Dictionary = world.player.equipment.receive(Equipment.make(id, slots))
	world.player.recompute()
	world.hud.bind(world)
	_toast("%s: %s" % [id, str(res.result)])




func _profile_text() -> String:
	var c: = _picked(_prof_class) if _prof_class != null else ""
	var line: = "Zeny %d  ·  Coins %d  ·  Ymir %d  ·  peligro máx %d  ·  logros %d%%" % [Save.zeny(), Save.coins(), 
		Save.ymir_fragments(), Save.max_danger(), roundi(Achievements.percent() * 100.0)]
	if c != "":
		var prog: = Save.class_progress(c)
		line += "\n%s: nivel %d/%d  ·  %s  ·  %s" % [str(GameData.CLASSES[c].name), int(prog.level), Save.class_max_level(c), 
			"renacida" if Save.is_reborn(c) else "sin rebirth", "desbloqueada" if Save.class_unlocked(c) else "bloqueada"]
	return line


func _set_class_level(c: String, lv: int) -> void :
	if c == "":
		return
	var prog: = Save.class_progress(c)
	prog.level = clampi(lv, 1, Save.class_max_level(c))
	prog.xp = 0
	Save._set_progress(c, prog)
	Save.flush()
	if _prof_level != null and is_instance_valid(_prof_level) and _picked(_prof_class) == c:
		_prof_level.value = int(prog.level)


func _set_reborn(c: String, on: bool) -> void :
	if c == "":
		return
	if on:
		Save.data.rebirths[c] = 1
	else:
		Save.data.rebirths.erase(c)

		var prog: = Save.class_progress(c)
		prog.level = mini(int(prog.level), GameData.CLASS_MAX_LEVEL)
		Save._set_progress(c, prog)
	Save.mark_dirty()
	Save.flush()


func _unlock_class(c: String) -> void :
	if c == "":
		return
	if not Save.data.has("unlocked"):
		Save.data.unlocked = {}
	Save.data.unlocked[c] = true
	Save.mark_dirty()



func _next_phase() -> void :
	var fight = world.morroc if world.morroc.active() else world.raid
	if not fight.active() or fight.boss == null or not is_instance_valid(fight.boss):
		_toast("Sin MVP en combate")
		return
	var phases: Array = fight.data.phases
	if fight.phase + 1 >= phases.size():
		_toast("Ya está en la última fase")
		return
	fight.boss.hp = fight.boss.max_hp * float(phases[fight.phase + 1]) - 1.0
	_toast("Fase %d" % (fight.phase + 2))




func _hel_tower(f: int) -> void :
	if world.running and is_instance_valid(world.player):
		Save.add_tower_build(RunSave.hero_snapshot(world))
	var n: = Save.tower_builds().size()
	if n == 0:
		_toast("Torre: entra a una partida primero (no hay builds guardadas)")
		return
	Save.dev_tower_floors()
	if _panel.visible:
		toggle()
	world.start_tower(n - 1, 1, true)
	if f > 1 and world.tower != null:
		world.tower.floor = f
		world.tower.hel.rules.assign(GameData.HEL_TOWER_RULES.keys())



func _tower_100() -> void :
	if world.running and is_instance_valid(world.player):
		Save.add_tower_build(RunSave.hero_snapshot(world))
	var n: = Save.tower_builds().size()
	if n == 0:
		_toast("Torre: entra a una partida primero (no hay builds guardadas)")
		return
	Save.dev_tower_floors()
	if _panel.visible:
		toggle()
	world.start_tower(n - 1, GameData.TOWER_FLOORS)


func _max_upgrades() -> void :
	for id in GameData.UPGRADES:
		Save.set_upgrade_level(id, int(GameData.UPGRADES[id].max))
	for id in GameData.SAGE_UPGRADES:
		Save.set_upgrade_level(id, int(GameData.SAGE_UPGRADES[id].max))




func _full_progress() -> void :
	var d: Dictionary = Save.data
	for c in GameData.CLASSES:
		_unlock_class(c)
		if not GameData.CLASSES[c].get("no_rebirth", false):
			d.rebirths[c] = 1
		_set_class_level(c, Save.class_max_level(c))
		Save.mark_seen("classes", c)
		for job in GameData.job_paths(c):
			Save.mark_seen("jobs", str(job.get("id", job.get("name", ""))))
	for id in GameData.EVOLUTIONS:
		Save.mark_seen("evos", str(GameData.EVOLUTIONS[id].to))
	if not d.has("stages_hard"):
		d["stages_hard"] = {}
	if not d.has("danger_best"):
		d["danger_best"] = {}
	for sid in GameData.STAGES:
		d.stages[sid] = true
		d.stages_hard[sid] = true
		d.danger_best[sid] = GameData.DANGER_MAX
		Save.mark_entered(sid)
	d["max_danger"] = GameData.DANGER_MAX
	for id in GameData.CARDS:
		Save.add_card(id)
	for id in GameData.PETS:
		Save.add_pet(id)
	for sid in GameData.QUESTS:
		Save.complete_quest(sid)
	_max_upgrades()
	for key in ["kills", "mvp_kills", "boss_kills", "runs", "play_time", "zeny_earned", "zeny_spent", "legendaries", "gold_poring", "altars", 
			"best_dps", "best_hit", "best_refine", "best_stat", "broken", "endless_best", "run_level", "storage_refine"]:
		Save.stat_max(key, 1000000.0)
	d["ymir"] = maxi(Save.ymir_fragments(), GameData.REBIRTH_FRAGMENTS)
	d.zeny = maxi(Save.zeny(), 10000000)
	Save.mark_dirty()
	Achievements.check()

	for id in GameData.ACHIEVEMENTS:
		if not Save.achieved(id):
			Save.complete_achievement(id, int(GameData.ACHIEVEMENTS[id].coins))
	Save.flush()
	_toast("Progreso al 100%")
	_back_to_login()


func _wipe() -> void :
	RunSave.clear()
	Save.reset_profile()
	_toast("Progreso borrado")
	_back_to_login()


func _back_to_login() -> void :
	Engine.time_scale = 1.0
	if world.running:
		world.running = false
		world.clear_battlefield()
	world.menus.show_login()
	_rebuild()






func _self_test(dir: String) -> void :
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, label])
	await wait.call(1.5)
	toggle()
	_run_danger.value = 5
	await _start(false)
	await wait.call(1.0)
	await shot.call("0_run")
	_god = true
	_auto_levels(6)
	_mob_count.value = 15
	_spawn(false)
	_spawn(true)
	await wait.call(1.0)
	await shot.call("1_spawned")
	_kill_all()
	_give_item(_picked(_item_pick), 0)
	world._drop_chest(_near(), GameData.CHEST_ROLLS.boss, 2)
	_card_pick.select(0)
	world.player.add_card(_picked(_card_pick))
	for id in world.player.skills.keys():
		if not GameData.SKILLS[id].get("evolved", false):
			world.player.skills[id].level = GameData.MAX_SKILL_LEVEL
	_tabs.current_tab = 1
	_rebuild()
	await wait.call(0.5)
	await shot.call("2_hero")
	_tabs.current_tab = 2
	await wait.call(0.3)
	await shot.call("3_loot")
	_advance(60)
	Engine.time_scale = 2.0
	await _to_mvp(true)
	await wait.call(4.0)
	await shot.call("4_mvp")
	print("DEBUGTEST raid=%s danger=%d level=%d hp=%d/%d" % [world.raid.state, world.danger, world.player.level, world.player.hp, world.player.max_hp])
	_kill_boss()
	await wait.call(2.0)
	Engine.time_scale = 1.0
	await shot.call("5_boss_dead")
	_full_progress()
	_tabs.current_tab = 3
	await wait.call(0.5)
	await shot.call("6_profile_full")
	print("DEBUGTEST full: danger=%d achievements=%d%% zeny=%d reborn=%s" % [Save.max_danger(), roundi(Achievements.percent() * 100.0), Save.zeny(), Save.is_reborn("swordsman")])
	_set_reborn("swordsman", false)
	print("DEBUGTEST unreborn: reborn=%s level=%d" % [Save.is_reborn("swordsman"), int(Save.class_progress("swordsman").level)])
	_wipe()
	print("DEBUGTEST wiped: danger=%d achievements=%d%% zeny=%d cards=%d" % [Save.max_danger(), roundi(Achievements.percent() * 100.0), Save.zeny(), Save.data.cards.size()])
	get_tree().quit()






func _hover_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	var clone: = Equipment.make("clone_blade", 2)
	var cases: = [
		["item", world.menus._item_hover(Equipment.make("avenger_gatling", 1), ["En el equipo de: Gunslinger"])], 
		["card", world.menus._card_hover("angeling_card", [], ["Clic: quitar"])], 
		["text", {}], 
		["stat", RoCharMake.new()._stat_hover("agi", "Poner punto")], 
		["unique", world.menus._item_hover(clone, [], [tr("Ctrl + clic: vender por %s") % Equipment.price_text(clone), tr("Clic derecho: bloquear")])], 
		["proc_card", world.menus._card_hover("reginleif_card")], 
	]
	await _hover_shots(dir, cases, "")
	Save.set_setting("text_size", UiKit.TEXT_SIZES[-1])
	cases[0][1] = world.menus._item_hover(Equipment.make("avenger_gatling", 1), ["En el equipo de: Gunslinger"])
	cases[4][1] = world.menus._item_hover(clone, [], [tr("Ctrl + clic: vender por %s") % Equipment.price_text(clone), tr("Clic derecho: bloquear")])
	await _hover_shots(dir, [cases[0], cases[4], cases[5]], "xl_")
	Save.set_setting("text_size", 1.0)
	world.menus.auto_pick = true
	world.start_run("mage")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	for sid in ["fire_bolt", "energy_coat"]:
		p.skills[sid] = {"level": 3, "cd": 1.0}
	for size in [1.0, UiKit.TEXT_SIZES[-1]]:
		Save.set_setting("text_size", size)
		var pre: = "" if size == 1.0 else "xl_"
		for sid in ["fire_bolt", "energy_coat"]:
			var b: = Button.new()
			b.text = "  hover  "
			b.position = Vector2(600, 600)
			b.size = Vector2(80, 30)
			world.hud._root.add_child(b)
			world.hud._show_hover(b, world.hud._skill_hover(sid))
			await get_tree().create_timer(0.5, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%sskill_%s.png" % [dir, pre, sid])
			world.hud._hide_hover()
			b.queue_free()

		world.menus.show_equipment("weapon")
		await get_tree().create_timer(0.4, true, false, true).timeout
		var anchor: = Button.new()
		anchor.position = Vector2(300, 200)
		anchor.size = Vector2(40, 40)
		world.menus._root.add_child(anchor)
		world.menus._show_item_hover(clone, anchor)
		await get_tree().create_timer(0.4, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%sequip_card.png" % [dir, pre])
		world.menus._hide_item_hover()
		anchor.queue_free()
		world.menus.close()
		await get_tree().create_timer(0.3, true, false, true).timeout
	get_tree().quit()


func _hover_shots(dir: String, cases: Array, pre: String) -> void :
	for c in cases:
		var b: = Button.new()
		b.text = "  hover  "
		b.position = Vector2(600, 500)
		b.size = Vector2(80, 30)
		if c[1].is_empty():
			b.tooltip_text = "Mapa del día\n+25% de recompensas en este mapa"
		else:
			b.set_meta("hover", c[1])
		add_child(b)
		await get_tree().process_frame
		var hc: = world.get_children().filter( func(n): return n is HoverCard)
		if not hc.is_empty():
			hc[0].test_target = b
		await get_tree().create_timer(0.5, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%shover_%s.png" % [dir, pre, c[0]])
		b.queue_free()
		await get_tree().create_timer(0.2, true, false, true).timeout



func _screens_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.add_zeny(50000)
	for sid in GameData.QUESTS:
		Save.complete_quest(sid)

	for pair in [["head", "valkyrie_helm"], ["shield", "valkyrja_shield"]]:
		Save.add_to_storage(Equipment.make(pair[1], 1))
		Save.set_loadout_slot("swordsman", pair[0], str(Save.storage()[-1].uid))
	world.menus.show_class_select("swordsman")
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/npc_0_select.png" % dir)
	for c in ["poring_card", "lunatic_card", "fabre_card"]:
		Save.add_card(c)
	Save.set_equipped_cards(["poring_card", "lunatic_card", "fabre_card"])
	world.menus._run_class = "swordsman"
	world.menus.show_prep("prontera")
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/npc_0_prep.png" % dir)
	world.enter_town("swordsman")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var m: Menus = world.menus
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/npc_0_town.png" % dir)
	for c in [["chef", func(): m.show_chef()], ["socket", func(): m.show_socket()], ["loadout", func(): m.show_loadout("swordsman")], 
			["kafra", func(): m.show_kafra()], ["sage", func(): m.show_sage()], ["pacts", func(): m.show_pacts("swordsman")], 
			["album", func(): m.show_album()], ["refiner", func(): m.show_refiner()]]:
		c[1].call()
		await get_tree().create_timer(0.5, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/npc_%s.png" % [dir, c[0]])
	get_tree().quit()




func _eternal_test(dir: String) -> void :
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/et_%s.png" % [dir, label])
	await wait.call(1.5)
	Save.add_zeny(50000)
	Save.data.cards["poring_card"] = 7
	Save.data.cards["lunatic_card"] = 3
	Save.data.cards["willow_card"] = 6
	Save.data.cards["angeling_card"] = 10
	Save.add_to_storage(Equipment.make("cotton_shirt", 2))
	var uid: = str(Save.storage()[-1].uid)
	Save.set_loadout_slot("swordsman", "armor", uid)
	var m: Menus = world.menus
	m.show_class_select("swordsman")
	await wait.call(0.8)
	await shot.call("00_select_glow")
	m._album_tab = "cards"
	m.show_album()
	await wait.call(0.6)
	await shot.call("0_album")
	m._start_fusion("poring_card")
	for t in [0.8, 1.8, 2.8, 4.0]:
		await wait.call(t - (0.0 if t == 0.8 else [0.8, 1.8, 2.8, 4.0][[0.8, 1.8, 2.8, 4.0].find(t) - 1]))
		await shot.call("1_fusion_%.1f" % t)
	var fx: = m._root.find_children("*", "CardFusion", true, false)
	if not fx.is_empty():
		fx[0]._close()
	await wait.call(0.5)
	m._album_filter = "eternal"
	m.show_album()
	await wait.call(0.5)
	await shot.call("2_album_eternal")
	print("ETTEST eternal=", Save.eternal("poring_card"), " copies=", Save.card_copies("poring_card"), " has=", Save.has_card("poring_card"))
	m._socket_uid = uid
	m._eternal_sel = 0
	m.show_socket()
	await wait.call(0.5)
	await shot.call("3_socket_pick")
	print("ETTEST set=", Save.set_eternal(uid, "poring_card"), " free=", Save.eternal_free("poring_card"))
	m._eternal_sel = -1
	m.show_socket()
	await wait.call(0.5)
	await shot.call("4_socket_set")
	m._eternal_sel = 0
	m.show_socket()
	await wait.call(0.3)
	await shot.call("5_socket_remove")
	m.close()
	world.set_stage("prontera")
	world.start_run("swordsman")
	await wait.call(1.0)
	var armor = world.player.equipment.slots.armor
	print("ETTEST run armor=", armor.id if armor != null else "-", " cards=", armor.cards if armor != null else [], " eternal_n=", armor.get("eternal_n", 0) if armor != null else 0)
	m.show_equipment("armor")
	await wait.call(0.5)
	await shot.call("6_run_equipment")
	print("ETTEST unsocket=", world.player.equipment.unsocket("armor", 0))



	var want: = 0
	for id in GameData.CARDS:
		Save.data.cards[id] = GameData.fuse_cost(id) * 100 + 2
		want += 100
	var before: = Save.eternal("poring_card")
	var t0: = Time.get_ticks_msec()
	var got: Array = Save.fuse_all_cards()
	var n: = 0
	for f in got:
		n += int(f[1])
	print("ETTEST fuse_all fusions=%d of %d in %d ms  poring eternal +%d copies left=%d  again=%d" % [n, want, Time.get_ticks_msec() - t0, 
		Save.eternal("poring_card") - before, Save.card_copies("poring_card"), Save.fuse_all_cards().size()])
	get_tree().quit()




func _update_test(dir: String) -> void :
	var shot: = func(label: String):
		await get_tree().create_timer(0.6, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/upd_%s.png" % [dir, label])
	await get_tree().create_timer(1.5, true, false, true).timeout
	var notes: Array = JSON.parse_string(FileAccess.get_file_as_string("res://../tools/release_notes.json")).versions\
	if FileAccess.file_exists("res://../tools/release_notes.json") else []
	if notes.is_empty():
		var f: = FileAccess.open(ProjectSettings.globalize_path("res://").path_join("../tools/release_notes.json"), FileAccess.READ)
		notes = JSON.parse_string(f.get_as_text()).versions
	var layer: = CanvasLayer.new()
	layer.layer = 127
	add_child(layer)
	var win: Control = load("res://scripts/ui/update_window.gd").new()
	win.setup(tr("¡Actualización disponible!"), "v0.1.80  →  v0.1.81   ·   12.4 MiB", notes.slice(0, 4), false)

	if "--new-build" in OS.get_cmdline_user_args():
		win.set_meta("new_build", true)
	layer.add_child(win)
	await shot.call("0_offer")
	win._toggle_notes()
	await shot.call("1_notes")
	win.start_progress()
	win.set_progress(42.0, tr("Descargando… %s / %s") % ["5.2 MiB", "12.4 MiB"])
	await shot.call("2_progress")
	win.failed(tr("No se pudo descargar la actualización. Se intentará de nuevo al abrir el juego."))
	await shot.call("2_failed")
	win.queue_free()
	var full: Control = load("res://scripts/ui/update_window.gd").new()
	full.setup(tr("Nueva versión disponible"), "v0.1.80  →  v0.1.81   ·   itch.io", notes.slice(0, 1), true)
	layer.add_child(full)
	await get_tree().process_frame
	full.set_status(tr("Esta versión se descarga desde itch.io (la app de itch la instala sola)."))
	await shot.call("3_full")
	get_tree().quit()








func _facedupe_test() -> void :
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.0)
	GameData.set_meta("no_spawn", true)
	for u in ["dupe_kiss", "dupe_mask"]:
		Save.remove_from_storage(u)
	Save.storage().append({"id": "angel_kiss", "slots": 0, "extra_slots": 0, "refine": 0, "cards": [], "uid": "dupe_kiss", 
		"pot": {"tier": 2, "lines": [["stats", 2], ["stats", 1], ["stats", 2]]}})
	Save.storage().append({"id": "opera_masque", "slots": 3, "extra_slots": 0, "refine": 0, "cards": [], "uid": "dupe_mask", "trait": "hunter"})
	Save.set_loadout_slot("swordsman", "low", "dupe_kiss")
	Save.set_loadout_slot("swordsman", "mid", "dupe_mask")
	var count: = func(uid: String) -> Array:
		var p: Player = world.player
		var n_slots: = 0
		var n_bag: = 0
		for k in p.equipment.slots:
			if p.equipment.slots[k] is Dictionary and str(p.equipment.slots[k].get("uid", "")) == uid:
				n_slots += 1
		for b in p.equipment.bag:
			if str(b.get("uid", "")) == uid:
				n_bag += 1
		var n_store: = Save.storage().filter( func(st): return str(st.get("id", "")) == ("angel_kiss" if uid == "dupe_kiss" else "opera_masque")).size()
		return [n_slots, n_bag, n_store]
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await wait.call(0.5)
	print("FACEDUPE run start kiss=%s mask=%s" % [count.call("dupe_kiss"), count.call("dupe_mask")])
	world.player.equipment.unequip("low")
	world.player.equipment.unequip("mid")
	print("FACEDUPE taken off kiss=%s mask=%s" % [count.call("dupe_kiss"), count.call("dupe_mask")])
	world.player.level = 60
	Save.add_tower_build(RunSave.hero_snapshot(world))
	world.abandon_run()
	await wait.call(0.5)
	world.start_tower(Save.tower_builds().size() - 1, 22)
	await wait.call(1.0)
	print("FACEDUPE climb start kiss=%s mask=%s" % [count.call("dupe_kiss"), count.call("dupe_mask")])
	GameData.set_meta("force_face_legend", true)
	for i in 4:
		world.tower._face_drop(30)
	GameData.remove_meta("force_face_legend")
	for i in 4:
		world.tower._face_drop(30)
	await wait.call(0.3)
	print("FACEDUPE after 8 face drops kiss=%s mask=%s bag=%d storage=%d" % [count.call("dupe_kiss"), count.call("dupe_mask"), 
		world.player.equipment.bag.size(), Save.storage().size()])
	get_tree().quit()






func _fuseloot_test() -> void :
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.0)
	GameData.set_meta("no_spawn", true)
	world.set_stage("glast")
	world.danger = 30
	world.start_run("swordsman")
	world.danger = 30
	world.player.max_hp = 1000000000000.0
	world.player.hp = 1000000000000.0
	await wait.call(0.8)
	var mob: = "raydric"
	for id in GameData.MONSTERS:
		if GameData.LOOT.has(id) and not GameData.MONSTERS[id].has("boss") and not GameData.MONSTERS[id].get("elite", false):
			mob = str(id)
			break
	var run: = func(fuse: int, n: int) -> Dictionary:
		var out: = {"kills": 0, "zeny": 0, "loot": 0, "cards": 0, "chest": 0, "ore": 0, "potion": 0, "crumbs": 0, "other": 0, "xp": 0.0}
		var k0: int = world.kills
		var c0: int = Save.material("star_crumb") if Save.has_method("material") else 0
		for i in n:
			var before: int = world.pickups.size()
			var e: Enemy = world.spawn_enemy(mob, world.player.position + Vector3(6, 0, 0), true)
			if e == null:
				continue
			if fuse > 1:
				e.set_meta("fused", fuse)
				e.xp *= fuse
			out.xp += e.xp
			e.last_hit_by = world.player
			e.hp = 0.0
			world._kill(e)
			for j in range(before, world.pickups.size()):
				var pk: Dictionary = world.pickups[j]
				var kind: = str(pk.get("kind", ""))
				if kind == "loot":
					out.loot += 1
					out.zeny += int(pk.get("value", 0))
				elif kind == "card":
					out.cards += 1
				elif out.has(kind):
					out[kind] += 1
				elif kind != "xp":
					out.other += 1
					if str(pk.get("type", "")) == "card" or str(pk.get("item_kind", "")) == "card":
						out.cards += 1

			for j in range(world.pickups.size() - 1, before - 1, -1):
				var pk: Dictionary = world.pickups[j]
				if is_instance_valid(pk.get("node")):
					(pk.node as Node).queue_free()
				world.pickups.remove_at(j)
		out.kills = world.kills - k0
		if Save.has_method("material"):
			out.crumbs = Save.material("star_crumb") - c0
		return out
	seed(11)
	var plain: Dictionary = await run.call(1, 12000)
	seed(12)
	var fused: Dictionary = await run.call(30, 400)
	print("FUSELOOT mob=%s danger=%d" % [mob, world.danger])
	print("FUSELOOT plain x12000: ", plain)
	print("FUSELOOT fused 30 x400: ", fused)
	get_tree().quit()






func _tgcards_test() -> void :
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.0)
	Save.data["pets"] = {"beelzebub": true, "orc_lord": true}
	Save.set_active_pet("beelzebub")
	Save.data["pet_skin"] = "beelzebub"

	var idx: = _tower_build()
	var build: Dictionary = Save.tower_builds()[idx].duplicate(true)
	build["picks"] = {"pacts": ["frenzy"], "dishes": [], "pet": "orc_lord", "pet_skin": "orc_lord"}
	print("TGCARDS snapshot_has_picks=%s" % Save.tower_builds()[idx].has("picks"))
	for c in ["hydra_card", "doppelganger_card", "andre_card"]:
		Save.data.cards[c] = 1
	world.menus._start_training("swordsman")
	await wait.call(4.0)
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player

	world.menus._arm.src = "cards"
	world.menus.show_armory()
	await wait.call(0.3)
	print("TGCARDS armory_rows=%d count=%s" % [world.menus._arm_list.get_child_count(), world.menus._arm_count.text])
	var args: = OS.get_cmdline_user_args()
	var shot: = str(args[args.find("--tgcards-shot") + 1]) if "--tgcards-shot" in args else ""
	if shot != "":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shot + "/armory_cards.png")
		world.menus._arm.src = "armory"
		world.menus.show_armory()
		await wait.call(0.3)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shot + "/armory_items.png")
		world.menus._arm.src = "cards"
		world.menus.show_armory()
		await wait.call(0.3)
	world.menus._armory_take_card("hydra_card")
	world.menus._armory_take_card("andre_card")
	var w = p.equipment.slots.get("weapon")
	print("TGCARDS weapon=%s cards=%s bag=%s msg=%s" % [w.id if w != null else "-", w.cards if w != null else [], p.equipment.card_bag, world.menus._arm_msg.text])
	var stored: = {"id": "sword", "slots": 3, "refine": 7, "cards": [], "eternal": ["hydra_card", "hydra_card"], "uid": "tgtest1"}
	world.menus._armory_take_own(stored)
	var got = p.equipment.slots.get("weapon")
	print("TGCARDS stored eternal_n=%s cards=%s" % [got.get("eternal_n", "?"), got.get("cards", [])])
	if shot != "":
		world.menus.show_equipment("weapon")
		await wait.call(0.5)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shot + "/equipment.png")
	world.menus._resume()
	get_tree().paused = false

	if w != null and not (w.cards as Array).is_empty():
		var out: = p.equipment.unsocket("weapon", 0)
		print("TGCARDS unsocket=%s bag=%s" % [out, p.equipment.card_bag])

	world.reset_meter()
	var t_reset: = world.time
	await wait.call(1.5)
	world.training_dummies(1)
	while world.meter_wait and world.time - t_reset < 10.0:
		await get_tree().process_frame
	var started: = world.meter_from - t_reset
	await wait.call(3.0)
	world.training_clear()
	var t1: = world.meter_time()
	await wait.call(2.0)
	var t2: = world.meter_time()
	print("TGCARDS clock started_after=%.2f t_stop=%.2f t_later=%.2f stop=%s" % [started, t1, t2, world.meter_stop >= 0.0])
	world.training_dummies(1)
	print("TGCARDS new_test wait=%s stop=%.1f total=%.0f" % [world.meter_wait, world.meter_stop, float(world.meter_stats.total)])

	var old_p: = world.player
	world.training_load_build(build)
	print("TGCARDS loading running=%s training=%s tb=%s" % [world.running, world.training, not world._training_build.is_empty()])
	for k in 20:
		await wait.call(0.5)
		if world.player != null and world.player != old_p and world.player.level > 1:
			break
	await wait.call(1.5)
	var q: Player = world.player
	print("TGCARDS build level=%d/%d tb=%s class=%s/%s new=%s running=%s paused=%s mode=%s" % [q.level, int(build.level), not world._training_build.is_empty(), q.class_id, build.get("class"), q != old_p, world.running, get_tree().paused, world.menus.mode()])
	print("TGCARDS build pacts=%s pet=%s world_pet=%s" % [q.pacts, q.pet_id, world.pet_id])
	Save.data["pets"]["poring"] = true
	Save.set_active_pet("poring")
	await wait.call(1.2)
	print("TGCARDS after_album_pet pacts=%s pet=%s" % [q.pacts, q.pet_id])
	print("TGCARDS result=%s" % ("OK" if q.pacts == ["frenzy"] and q.pet_id == "poring" else "FAIL"))
	get_tree().quit()







func _townmusic_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.0)
	Save.set_setting("town_music", "")
	Leaderboard._flags_read = true
	Leaderboard._flags = {"xmas_town": "on"}
	world.enter_town("swordsman")
	await wait.call(2.5)
	print("TOWNMUSIC start music=%s" % world._music_track)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/town.png" % dir)
	world.menus.show_town_music()
	await wait.call(0.8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/window.png" % dir)
	world.menus.close()
	Save.set_setting("town_music", "geffen")
	world.play_music_map(Town.music_for(Town.map_name()))
	await wait.call(1.5)
	print("TOWNMUSIC picked music=%s playing=%s" % [world._music_track, world._music.playing])
	world.enter_town("swordsman")
	await wait.call(2.5)
	print("TOWNMUSIC again music=%s" % world._music_track)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/town_after.png" % dir)
	Save.set_setting("town_music", "")
	get_tree().quit()


func _xmastown_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	await wait.call(1.0)


	world.board.fetch_flags(true)
	for i in 40:
		await wait.call(0.25)
		if Leaderboard.flag("xmas_town", "") != "":
			break
	print("XMASTOWN server xmas_town=%s file=%s" % [Leaderboard.flag("xmas_town", "-"), FileAccess.file_exists(Leaderboard.FLAGS_FILE)])
	Leaderboard._flags_read = true
	for mode in ["off", "auto", "on"]:
		Leaderboard._flags = {"xmas_town": mode}
		world.enter_town("swordsman")
		await wait.call(1.5)
		await wait.call(1.5)
		print("XMASTOWN flag=%s map=%s season=%s music=%s fps=%d draws=%d prims=%dk vram=%dMB" % [mode, world.map.map_name, Town.xmas_season(), world._music_track, 
			Engine.get_frames_per_second(), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), 
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, 
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576])
	if not "--xmas-town" in OS.get_cmdline_user_args():
		Leaderboard._flags = {}
		world.enter_town("swordsman")
	await wait.call(2.0)
	var cells: = {"hero": Town.HERO_CELL, "portal": Town.PORTAL_CELL, "wb_portal": GameData.WB_PORTAL_CELL}
	for n in GameData.TOWN_NPCS:
		cells[str(n.id)] = n.cell
	for k in cells:
		var c: Vector2i = cells[k]
		if not world.map.cell_walkable(c.x, c.y):
			print("XMASTOWN blocked %s %s" % [k, c])
	get_viewport().warp_mouse(Vector2(4, 700))
	await snap.call("town_normal")

	for k in [[Vector2i(156, 200), 0.0, "north"], [Vector2i(156, 200), PI, "south"], [Vector2i(146, 200), PI / 2.0, "west"], [Vector2i(166, 200), - PI / 2.0, "east"]]:
		world.town.hero.position = world.map.cell_center(k[0].x, k[0].y)
		world.set_view_yaw(k[1])
		world.place_camera(world.town.hero.position)
		await wait.call(1.2)
		await snap.call("town_" + str(k[2]))
	print("XMASTOWN done")
	get_tree().quit()






func _ignition_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.0)
	world.start_run("swordsman")
	await wait.call(0.6)
	var p: Player = world.player
	p.reborn = true
	p.level = 60
	p.job_change(0)
	p.skills.clear()
	p.skills["ignition_break"] = {"level": 5, "cd": 999.0}
	p.recompute()
	p._invuln = 999.0

	for sid in ["ignition_break", "ignition_break_x"]:
		var hb: = Button.new()
		hb.text = "  hover  "
		hb.position = Vector2(600, 600)
		hb.size = Vector2(80, 30)
		world.hud._root.add_child(hb)
		world.hud._show_hover(hb, world.hud._skill_hover(sid))
		await wait.call(0.5)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/card_%s.png" % [dir, sid])
		world.hud._hide_hover()
		hb.queue_free()
	var kb: = Button.new()
	kb.position = Vector2(600, 600)
	kb.size = Vector2(80, 30)
	world.hud._root.add_child(kb)
	world.hud._show_hover(kb, world.menus._card_hover("kasa_card"))
	await wait.call(0.5)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/card_kasa.png" % dir)
	world.hud._hide_hover()
	kb.queue_free()
	for sid in ["ignition_break", "ignition_break_x"]:
		print("IGNITION desc %s: %s" % [sid, world.menus._skill_desc(sid, true)])
	if "--ignition-cards" in OS.get_cmdline_user_args():
		get_tree().quit()
		return
	world._cam_distance = 26.0
	get_viewport().warp_mouse(Vector2(4, 700))
	var mobs: Array = []
	var spawn: = func(r0: float, r1: float, n: int) -> void :
		for i in n:
			var at: Vector3 = p.position + Vector3(randf_range(r0, r1), 0, 0).rotated(Vector3.UP, randf() * TAU)
			var e: Enemy = world.spawn_enemy(["orc_skeleton", "marduk"][i % 2], at, true)
			if e != null:
				e.max_hp = 1000000.0
				e.hp = 1000000.0
				mobs.append(e)
	spawn.call(1.5, 4.2, 26)
	await wait.call(0.8)
	var frames: Array[Image] = []
	var grab: = func(n: int) -> void :
		for i in n:
			await RenderingServer.frame_post_draw
			frames.append(get_viewport().get_texture().get_image())
			await wait.call(0.025)
	var hp_sum: = func() -> float:
		var t: = 0.0
		for e in mobs:
			if is_instance_valid(e) and not e.dead:
				t += e.max_hp - e.hp
		return t
	var before: float = hp_sum.call()
	print("IGNITION cast nv5 %s" % Skills.cast(world, p, "ignition_break", 5, "ignition_break"))
	print("IGNITION nv5 hit dmg=%.0f" % (hp_sum.call() - before))
	var lit: = mobs.filter( func(e): return is_instance_valid(e) and e.burn_time > 0.0)
	print("IGNITION nv5 burning=%d/%d time=%.1f pool_avg=%.0f" % [lit.size(), mobs.size(), 
		lit[0].burn_time if not lit.is_empty() else 0.0, lit.reduce( func(a, e): return a + e.burn_pool, 0.0) / maxf(1, lit.size())])
	await grab.call(45)

	p.skills.erase("ignition_break")
	p.skills["ignition_break_x"] = {"level": 1, "cd": 999.0}
	spawn.call(4.5, 7.5, 22)
	await wait.call(0.5)
	for k in 2:
		var lit0: = mobs.filter( func(e): return is_instance_valid(e) and e.burn_time > 0.0).size()
		before = hp_sum.call()
		var t0: = Time.get_ticks_usec()
		print("IGNITION cast nv10 %s" % Skills.cast(world, p, "ignition_break_x", 1, "ignition_break_x"))
		var lit1: = mobs.filter( func(e): return is_instance_valid(e) and e.burn_time > 0.0)
		print("IGNITION nv10 #%d burst+hit dmg=%.0f burning %d -> %d time=%.1f (%.2f ms)" % [k, hp_sum.call() - before, lit0, lit1.size(), 
			lit1[0].burn_time if not lit1.is_empty() else 0.0, (Time.get_ticks_usec() - t0) / 1000.0])
		await grab.call(50)
	for i in frames.size():
		frames[i].save_png("%s/ign_%03d.png" % [dir, i])
	print("IGNITION done frames=%d" % frames.size())
	get_tree().quit()






func _angelaura_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	await wait.call(1.0)
	Save.set_setting("titles_special", [{"title": "angeling", "proof": "v"}])
	Save.set_setting(world.titles.SUPPORT_KEY, "angeling")
	world.titles.set_angel_aura(true)
	var t0: = Time.get_ticks_usec()
	var AA = load("res://scripts/ro/angel_aura.gd")
	AA._seal_texture()
	AA._feather_texture()
	print("ANGELAURA textures built in %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	world.enter_town("swordsman")
	await wait.call(3.0)
	print("ANGELAURA on hero=%s" % (world.town.hero.get_node_or_null("AngelAura") != null))


	var crowd = world.town.get("_crowd")
	if crowd != null:
		crowd.process_mode = Node.PROCESS_MODE_DISABLED
		for c in crowd.get_children():
			if c is Node3D:
				c.visible = false
	world._cam_distance = 18.0
	await wait.call(1.2)
	for i in 5:
		await snap.call("close_%d" % i)
		await wait.call(0.7)



	var frames: Array[Image] = []

	get_viewport().warp_mouse(Vector2(4, 700))
	await wait.call(0.3)
	var t_anim: = Time.get_ticks_msec()
	for i in 90:
		await RenderingServer.frame_post_draw
		frames.append(get_viewport().get_texture().get_image())
		await wait.call(0.03)
	print("ANGELAURA frames ms_each=%.1f" % (float(Time.get_ticks_msec() - t_anim) / 90.0))
	for i in frames.size():
		frames[i].save_png("%s/anim_%02d.png" % [dir, i])
	world._cam_distance = 42.0
	await wait.call(1.2)
	await snap.call("normal")
	print("ANGELAURA done")
	get_tree().quit()




func _aruna_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	var xmas: = "on" if "--xmas-town" in OS.get_cmdline_user_args() else "off"
	for once in 1:
		world.enter_town("swordsman")
		world.menus.close()
		await wait.call(4.0)
		var town = world.town
		var n: Dictionary = {}
		for x in town._npcs:
			if str(x.def.id) == "aruna":
				n = x
		var cell: Vector2i = n.def.cell
		print("ARUNA xmas=%s walkable=%s at=%s" % [xmas, world.map.cell_walkable(cell.x, cell.y), n.node.position])
		town.hero.position = n.node.position + Vector3(1.5, 0, 1.5)
		await wait.call(1.0)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/aruna_%s.png" % [dir, xmas])
		town._talk(n)
		await wait.call(0.8)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/aruna_talk_%s.png" % [dir, xmas])
		world.menus.close()
		await wait.call(0.5)
	get_tree().quit()







func _altarwalk_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	for sid in ["glast", "pay_cave", "orc_dun", "byalan"]:
		world.set_stage(sid)
		world.start_run("swordsman")
		world.menus.close()
		await wait.call(1.0)
		var p: = world.player
		var old_worst: = 0.0
		var old_far: = 0
		for i in 200:
			var q: = world.map.find_point_around(p.position, GameData.ALTAR_DIST[0], GameData.ALTAR_DIST[1])
			if q == Vector3.INF or not world.map.can_reach(q, p.position):
				continue
			var s: = world.map.walk_steps(q, p.position)
			var straight: = Vector2(q.x - p.position.x, q.z - p.position.z).length()
			old_worst = maxf(old_worst, s / straight)
			if s > straight * GameData.ALTAR_WALK_MULT + GameData.ALTAR_WALK_SLACK:
				old_far += 1
		var new_worst: = 0.0
		var found: = 0
		for i in 60:
			var q: Vector3 = world.altars._free_spot()
			if q == Vector3.INF:
				continue
			found += 1
			var s: = world.map.walk_steps(q, p.position)
			new_worst = maxf(new_worst, s / maxf(1.0, Vector2(q.x - p.position.x, q.z - p.position.z).length()))
		print("ALTARWALK %s old: worst walk/straight %.2f, %d of 200 too far | new: found %d of 60, worst %.2f" % [sid, old_worst, old_far, found, new_worst])
		world.abandon_run()
		await wait.call(0.8)

	world.set_stage("prontera")
	world.start_run("swordsman")
	world.menus.close()
	await wait.call(1.0)
	var h: = world.player
	world.altars.spawn("baldur", h.position)
	var foes: Array = []
	for i in 10:
		var e: = world.spawn_enemy("poring", h.position + Vector3(cos(i * 0.63), 0, sin(i * 0.63)) * 2.0, true)
		if e != null:
			e.max_hp = 1000000000.0
			e.hp = e.max_hp
			foes.append(e)
	await wait.call(1.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/baldur.png" % dir)
	var nearest: = INF
	for e in foes:
		nearest = minf(nearest, Vector2(e.position.x - h.position.x, e.position.z - h.position.z).length())
	await wait.call(2.0)
	print("ALTARWALK baldur nearest poring while praying %.1f (barrier %.1f), taken=%s, still waiting=%d" % [nearest, GameData.BALDUR_BARRIER, world.karma.has_method("take_altar"), world.altars.waiting.size()])
	for id in ["thor", "niflheim", "emperium"]:
		var before: Dictionary = h.altar_mods.duplicate()
		world.altars.take(id)
		var got: = {}
		for k in h.altar_mods:
			var dv: = float(h.altar_mods[k]) - float(before.get(k, 0.0))
			if absf(dv) > 0.0001:
				got[k] = snappedf(dv, 0.01)
		print("ALTARWALK %s gives %s" % [id, got])
	get_tree().quit()





func _altarmap_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	GameData.set_meta("no_spawn", true)
	world.set_stage("prontera")
	world.start_run("swordsman")
	world.player.max_hp = 99999.0
	world.player.hp = 99999.0
	await wait.call(1.0)
	var p: = world.player
	var ids: = ["odin", "thor", "freyja", "emperium", "baldur", "loki", "yggdrasil", "niflheim", "valkyrie", "hel", "hypnotist"]
	for i in ids.size():
		var at: = p.position + Vector3.FORWARD.rotated(Vector3.UP, TAU * i / ids.size()) * 125.0
		world.altars.spawn(ids[i], Vector3(at.x, world.map.height_at(at), at.z))
	print("ALTARMAP waiting=", world.altars.waiting.map( func(a): return a.id))
	var mm = world.hud._minimap
	for z in [1.0, 2.0, 3.0]:
		mm.zoom = z
		await wait.call(0.6)
		await RenderingServer.frame_post_draw
		var img: = get_viewport().get_texture().get_image()
		img.save_png("%s/altarmap_z%d.png" % [dir, int(z)])
		var r: = Rect2i(Vector2i(mm.global_position) - Vector2i(4, 4), Vector2i(mm.size) + Vector2i(8, 8))
		var crop: = img.get_region(r)
		crop.resize(crop.get_width() * 4, crop.get_height() * 4, Image.INTERPOLATE_NEAREST)
		crop.save_png("%s/altarmap_crop_z%d.png" % [dir, int(z)])
	print("ALTARMAP done")
	get_tree().quit()


func _altar_test(dir: String) -> void :
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/alt_%s.png" % [dir, label])
	await wait.call(1.5)
	GameData.set_meta("no_spawn", true)
	world.set_stage("prontera")
	world.start_run("swordsman")
	world.player.max_hp = 99999.0
	world.player.hp = 99999.0
	await wait.call(1.0)
	var p: = world.player
	var spot: = world.map.find_point_around(p.position, 4.0, 5.0)
	world.altars.spawn("thor", spot)
	await wait.call(1.2)
	await shot.call("0_idle_far")
	var near: = world.map.find_point_around(spot, 3.0, 3.5)
	p.position = Vector3(near.x, world.map.height_at(near), near.z)
	await wait.call(0.8)
	await shot.call("1_card")
	p.position = Vector3(spot.x, world.map.height_at(spot), spot.z)
	await wait.call(0.7)
	await shot.call("2_fill_35")
	await wait.call(0.8)
	await shot.call("3_fill_75")
	await wait.call(0.6)
	await shot.call("4_accept")
	await wait.call(1.5)
	for id in ["loki", "valkyrie", "thor", "yggdrasil"]:
		world.altars.taken.append(id)
	world.hud.refresh_altars()
	await wait.call(0.6)
	await shot.call("5_hud")
	var far: = world.map.find_point_around(p.position, 30.0, 35.0)
	world.altars.spawn("emperium", far)
	world.altars.spawn("freyja", world.map.find_point_around(p.position, 6.0, 7.0))
	await wait.call(1.0)
	await shot.call("6_minimap")
	print("ALTTEST mods=", world.altars.mods, " player=", p.altar_mods, " mvp_at=", world.mvp_at())
	get_tree().quit()






func _atlasdemo_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(0.5, true, false, true).timeout
	var frames: = 0
	var unique: = 0
	for id in world.mob_renderer._kinds:
		var kind = world.mob_renderer._kinds[id]
		if kind == null:
			print("ATLASDEMO unbatched ", id)
			continue
		var used: = {}
		for c in kind.cells:
			used[floori(c)] = true
		frames += kind.cells.size()
		unique += used.size()
		var a: = RoVisual.MOB_WALK * RoSprite.DIRS
		print("ATLASDEMO %s frames %d cells %d walk %s" % [id, kind.cells.size(), used.size(), 
			kind.cells.slice(kind.starts[mini(a + 5, kind.starts.size() - 1)], kind.starts[mini(a + 5, kind.starts.size() - 1)] + 3)])
	print("ATLASDEMO total frames %d cells %d, video %d MB" % [frames, unique, 
		int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) / 1048576])
	world.start_run("swordsman")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Node3D = world.player
	var ids: = ["sohee", "high_orc", "marduk", "raydric"]
	for i in 16:
		var at: = p.position + Vector3(7, 0, 0).rotated(Vector3.UP, TAU * i / 16.0)
		world.spawn_enemy(ids[i % ids.size()], at, true)
	for t in 3:
		await get_tree().create_timer(0.35, true, false, true).timeout
		get_viewport().get_texture().get_image().save_png("%s/ring_%d.png" % [dir, t])
	print("ATLASDEMO ok")
	get_tree().quit()




func _towerwheel_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("swordsman")
	var t: Node = TowerRun.new(world, 5)
	world.tower = t
	world.add_child(t)
	world.menus.show_tower_wheel( func(): return "super", func(id: String): t.wheel_take(id), func(): print("WHEEL done"))
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/wheel_0.png" % dir)
	var go: Array = world.menus.find_children("*", "Button", true, false)
	for b in go:
		if str(b.text).contains("GIRAR"):
			world.menus._grace = 0.0
			b.pressed.emit()
	await get_tree().create_timer(1.4, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/wheel_1.png" % dir)
	await get_tree().create_timer(3.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	await get_tree().create_timer(0.9, true, false, true).timeout; await RenderingServer.frame_post_draw;get_viewport().get_texture().get_image().save_png("%s/wheel_2.png" % dir)
	print("WHEEL buffs=%s mods=%s" % [t.wheel_buffs, world.player.tower_mods])

	world.menus._resume()
	t.wheel_take("fury")
	t.wheel_take("fury")
	t.wheel_take("curse_dull")
	await get_tree().create_timer(1.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/wheel_3_hud.png" % dir)
	get_tree().quit()



func _towerevents_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.auto_pick = true
	world.start_run("swordsman")
	var t: Node = TowerRun.new(world, 5)
	world.tower = t
	world.add_child(t)
	world.player.max_hp = 90000.0
	world.player.hp = 90000.0

	t._force_event = "treasure"
	t._start_floor()
	print("EVENTS sign state=%s line=%s" % [t.state, t.hud_state()])
	await get_tree().create_timer(0.9, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/sign.png" % dir)
	print("EVENTS sign t=0.9 state=%s" % t.state)
	await get_tree().create_timer(1.6, true, false, true).timeout
	print("EVENTS sign t=2.5 state=%s line=%s porings=%d" % [t.state, t.hud_state(), world.enemies.size()])
	t._events.cleanup()
	for id in ["emperium", "treasure", "ambush", "survive", "duel"]:
		t._start_event(id)
		for i in 5:
			await get_tree().create_timer(1.5, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [dir, id, i])
			world.player.hp = world.player.max_hp
			print("EVENTS %s t=%d state=%s line=%s foes=%d" % [id, i, t.state, t.hud_state(), world.enemies.size()])
		t._events.cleanup()
		t._events.done = true
		await get_tree().create_timer(0.6, true, false, true).timeout
	get_tree().quit()




func _towertraps_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.auto_pick = true
	world.start_run("swordsman")
	world.tower = TowerRun.new(world, 1)
	var t = world.tower._traps
	var p: Player = world.player
	p.max_hp = 5000.0
	p.hp = 5000.0
	for id in ["bolts", "beam", "spikes", "boulder"]:
		match id:
			"bolts":
				t._bolts(p, 3, 0.05, 1.2)
			"beam":
				t._beams(p, 2, 0.05, 1.2)
			"spikes":
				t._spikes(p, 0.05, 1.2)
			"boulder":
				t._boulder(p, 0.05, 1.2)
		for s in [0.8, 0.6, 0.5, 0.6]:
			await get_tree().create_timer(s, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [dir, id, int(s * 10)])
		print("TRAPS %s hp=%.0f" % [id, p.hp])
		await get_tree().create_timer(2.5, true, false, true).timeout
	get_tree().quit()








func _elemreal_test(rest: Array) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	GameData.set_meta("silent", true)
	Save.data.settings["damage_numbers"] = false
	world.menus.auto_pick = true
	var native: = rest.has("native")
	var cls: = "mage" if rest.has("mage") else "thief"
	if native:
		GameData.remove_meta("core_off")
	else:
		GameData.set_meta("core_off", true)
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(str(rest[0])))
	for bi in list.size():
		var d: Dictionary = list[bi]
		var slots: = {}
		for k in GameData.EQUIP_SLOTS:
			var it = d.gear.get(k)
			slots[k] = it.duplicate(true) if it is Dictionary else null
		var skills: = []
		for id in d.skills:
			skills.append([id, int(d.skills[id])])


		var hows: Array = (["new"] if rest.has("now") else ["old", "fix", "new"]) if rest.has("stalk") else (["once", "nopact"] if native else ["twice", "once", "nopact"])
		for how in hows.filter( func(h): return h != "nopact" or cls != "mage"):
			if how in ["old", "fix"]:
				GameData.set_meta("plag_nocap", true)
			elif GameData.has_meta("plag_nocap"):
				GameData.remove_meta("plag_nocap")
			if how in ["twice", "old"]:
				GameData.set_meta("combo_twice", true)
			elif GameData.has_meta("combo_twice"):
				GameData.remove_meta("combo_twice")
			var snap: = {"stage": "prontera", "danger": 1, "class": cls, "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
				"skills": skills, "stats": d.stats, "base_stats": {}, "cards": d.cards, "book": 0, 
				"job2": true, "job_path": 0 if cls == "mage" else 1, "slots": slots.duplicate(true), "card_bag": [], "ores": {"elunium": 0, "oridecon": 0}, "quiver": [], "arrow": "", 
				"gods": [], "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
			Engine.time_scale = 1.0
			world.start_run(cls)
			world.menus.close()
			get_tree().paused = false
			await get_tree().process_frame
			world.player.reborn = true
			RunSave.apply_hero(world, snap)
			await get_tree().process_frame
			var p: Player = world.player
			p.pacts = (d.pacts as Array).filter( func(x): return x != "elements") if how == "nopact" else d.pacts
			p.dishes = d.get("dishes", [])

			if rest.has("stalk"):
				p.keep_build_copies()
			p.recompute()
			if rest.has("stalk"):
				print("ELEMREAL %d %s skills=%s copied=%s dmg_mult=%.2f bs=%.2f raid=%.2f proc_fb=%.2f basic=%.2f" % [bi, how, ",".join(p.skills.keys()), ",".join(p._copied()), p.dmg_mult, 
					p.skill_mult_for("back_stab_x"), p.skill_mult_for("raid_x"), p.own_proc_mult(false, "fire_bolt"), p.basic_mult])
			if how in ["once", "new"]:
				print("ELEMREAL %d mults combo=%.2f proc_ms=%.2f proc_sg=%.2f skill_ms=%.2f dmg_mult=%.2f" % [bi, p.skill_mult_for("wiz_combo"), p.own_proc_mult(false, "meteor_storm"), p.own_proc_mult(false, "storm_gust"), p.skill_mult_for("meteor_storm"), p.dmg_mult])
			if rest.has("mults"):
				continue
			var foes: Array = []
			for i in 14:
				var e: = world.spawn_enemy("poring", p.position + Vector3(cos(i * 0.45), 0, sin(i * 0.45)) * (6.0 + (i % 3)), true, false)
				e.max_hp = 1e+30
				e.hp = e.max_hp
				e.brain = null
				e.element_override = "neutral"
				foes.append(e)
			Engine.time_scale = 2.0
			await get_tree().create_timer(5.0, true).timeout
			world.meter.clear()
			var t0: = world.clock
			await get_tree().create_timer(14.0, true).timeout
			var span: = maxf(1.0, world.clock - t0)
			var g: = {"combo": 0.0, "proc": 0.0, "dot": 0.0, "own": 0.0}
			for tag in world.meter:
				var dmg: = float(world.meter[tag].get("dmg", 0.0))
				var t: = str(tag)
				if t.contains("wiz_combo"):
					g.combo += dmg
				elif t.begins_with("proc:") or t.begins_with("u_") or t.begins_with("lg_"):
					g.proc += dmg
				elif ":" in t or t in ["bleed", "burn", "poison", "status_combo"]:
					g.dot += dmg
				else:
					g.own += dmg
			var line: = ""
			var tot: = 0.0
			for k in g:
				tot += g[k]
				line += " %s=%s" % [k, String.num_scientific(g[k] / span)]
			print("ELEMREAL %d %s %s job=%s total=%s%s" % [bi, str(d.get("kind", "")), how, str(p.job2.get("id", "")), String.num_scientific(tot / span), line])
			if rest.has("rows"):
				for r in world.meter_sorted().slice(0, 16 if rest.has("stalk") else 8):
					print("ELEMREAL   %s dmg=%s hits=%d max=%s" % [r.tag, String.num_scientific(float(r.dmg) / span), int(r.get("hits", 0) / span), String.num_scientific(float(r.get("max", 0.0)))])
			for e in foes:
				world.enemies.erase(e)
				e.queue_free()
	if GameData.has_meta("combo_twice"):
		GameData.remove_meta("combo_twice")
	if GameData.has_meta("plag_nocap"):
		GameData.remove_meta("plag_nocap")
	get_tree().quit()













func _dexpow_test(rest: Array) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	GameData.set_meta("silent", true)
	Save.data.settings["damage_numbers"] = false
	world.menus.auto_pick = true
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(str(rest[0])))
	for bi in list.size():
		var d: Dictionary = list[bi]
		var cls: = str(d.class_id)
		var path: = 0
		var paths: Array = GameData.job_paths(cls)
		for i in paths.size():
			if str(paths[i].id) == str(d.job) or str((paths[i] as Dictionary).get("trans", {}).get("id", "")) == str(d.job):
				path = i
		var slots: = {}
		for k in GameData.EQUIP_SLOTS:
			var it = d.gear.get(k)
			slots[k] = it.duplicate(true) if it is Dictionary else null
		var skills: = []
		for id in d.skills:
			skills.append([id, int(d.skills[id])])


		var hows: Array = ["twice", "once"] if rest.has("combo") else ["off", "on"]

		if rest.has("once"):
			hows = ["on"]
		if rest.has("buffv2"):
			hows = ["cur", "v2"]


			if rest.has("v2only"):
				hows = ["v2"]
			if rest.has("lvk"):
				GameData.set_meta("buff_lv_k", float(rest[rest.find("lvk") + 1]))
			if rest.has("nosum"):
				GameData.set_meta("buff_v2_mult", true)


			if rest.has("olbuff"):
				GameData.ol_buff_k = float(rest[rest.find("olbuff") + 1])


		if rest.has("paladinv2"):
			hows = ["cur", "pal"] + (["palbuff"] if rest.has("buffv2") else [])
		var var_metas: Array = Array(str(rest[rest.find("var") + 1]).split(",", false)) if rest.has("var") else []
		var_metas.erase("-")
		var both_metas: Array = Array(str(rest[rest.find("both") + 1]).split(",", false)) if rest.has("both") else []
		if rest.has("var"):
			hows = ["cur", "var"]
		for mk in both_metas:
			GameData.set_meta(str(mk), true)
		if rest.has("share"):
			GameData.set_meta("lk_buffs_share", float(rest[rest.find("share") + 1]))
		if rest.has("combo") or rest.has("buffv2") or rest.has("paladinv2") or both_metas.has("buff_lv"):
			GameData.set_meta("core_off", true)
		for how in hows:
			for mk in var_metas:
				if how == "var":
					GameData.set_meta(str(mk), true)
				elif GameData.has_meta(str(mk)):
					GameData.remove_meta(str(mk))
			if how in ["cur", "v2", "pal", "palbuff"] and not rest.has("var"):
				for mk in [["buff_lv", how in ["v2", "palbuff"]], ["paladin_v1", rest.has("paladinv2") and how == "cur"]]:
					if mk[1]:
						GameData.set_meta(str(mk[0]), true)
					elif GameData.has_meta(str(mk[0])):
						GameData.remove_meta(str(mk[0]))
			if how == "off":
				GameData.set_meta("dexpow_off", true)
			elif GameData.has_meta("dexpow_off"):
				GameData.remove_meta("dexpow_off")
			if how == "twice":
				GameData.set_meta("combo_twice", true)
			elif GameData.has_meta("combo_twice"):
				GameData.remove_meta("combo_twice")
			var snap: = {"stage": "prontera", "danger": 1, "class": cls, "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
				"skills": skills, "stats": d.stats, "base_stats": {}, "cards": d.cards, "book": 0, 
				"job2": true, "job_path": path, "slots": slots.duplicate(true), "card_bag": [], "ores": {"elunium": 0, "oridecon": 0}, "quiver": [], "arrow": "", 
				"gods": [], "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
			Engine.time_scale = 1.0
			world.start_run(cls)
			world.menus.close()
			get_tree().paused = false
			await get_tree().process_frame
			world.player.reborn = true
			RunSave.apply_hero(world, snap)
			await get_tree().process_frame
			var p: Player = world.player
			p.pacts = (d.get("pacts", []) as Array).duplicate()


			if rest.has("pet") and (how == "var" or not rest.has("petvar")):
				p.pet_id = str(rest[rest.find("pet") + 1])
				world._spawn_pet()
			if how == "var" and rest.has("swap"):
				var out_p: = str(rest[rest.find("swap") + 1])
				var in_p: = str(rest[rest.find("swap") + 2])
				if p.pacts.has(out_p):
					p.pacts[p.pacts.find(out_p)] = in_p
				elif p.pacts.size() >= GameData.MAX_PACTS:
					p.pacts[p.pacts.size() - 1] = in_p
				else:
					p.pacts.append(in_p)
			p.dishes = d.get("dishes", [])


			if p.equipment.slots.get("soul") != null:
				p.equipment.soul_open = true
			p.recompute()

			if rest.has("evolve"):
				for sid in p.skills.keys():
					if GameData.SKILLS.has(str(sid)) and p.can_evolve(str(sid)):
						print("DEXPOW evolve %s -> %s" % [sid, GameData.EVOLUTIONS[sid].to])
						p.evolve(str(sid))
				p.recompute()
			var foes: Array = []
			var boss: Enemy = null
			for i in 14:
				var mob: = "baphomet" if i == 0 and rest.has("boss") else "poring"

				var ring: = (2.0 + 0.5 * (i % 3)) if rest.has("near") else (5.0 + (i % 3))
				var e: = world.spawn_enemy(mob, p.position + Vector3(cos(i * 0.45), 0, sin(i * 0.45)) * ring, true, false)
				if mob == "baphomet":
					boss = e
				e.max_hp = 1e+30 if e != boss else 1e+24
				e.hp = e.max_hp
				e.brain = null
				e.element_override = "neutral"
				foes.append(e)
			Engine.time_scale = 2.0
			await get_tree().create_timer(6.0, true).timeout
			world.meter.clear()
			var t0: = world.clock
			var armor: = 0.0
			var aspd: = 0.0
			var dmg: = 0.0
			var n: = 0
			var boss0: = boss.hp if boss != null else 0.0
			var secs: = int(rest[rest.find("secs") + 1]) if rest.has("secs") else 14
			for j in secs:
				await get_tree().create_timer(1.0, true).timeout
				armor += p.armor
				aspd += float(p._last_mods.get("aspd", 0.0))
				dmg += float(p._last_mods.get("dmg", 0.0))
				n += 1
			var span: = maxf(1.0, world.clock - t0)
			var tot: = 0.0
			for tag in world.meter:
				tot += float(world.meter[tag].get("dmg", 0.0))
			var dex_of: = {}
			for id in p.power_dex:
				dex_of[id] = p.power_dex[id]
			print("DEXPOW %d %s %s dex=%d total=%s boss=%s avg_dmg_mod=%.2f avg_aspd_mod=%.2f avg_armor=%.0f powers=%s pdex=%s" % [bi, str(d.kind), how, 
				p.eff_stat("dex"), String.num_scientific(tot / span), String.num_scientific((boss0 - boss.hp) / span) if boss != null else "-", dmg / n, aspd / n, armor / n, str(p.powers.keys()), str(dex_of)])


			if rest.has("rows"):
				var mr: Array = world.meter.keys()
				mr.sort_custom( func(x, y): return float(world.meter[x].get("dmg", 0.0)) > float(world.meter[y].get("dmg", 0.0)))
				print("DEXROWS %d %s hp=%d armor=%d haste=%.2f str=%d int=%d atk=%s procs=%s | %s" % [bi, how, roundi(p.max_hp), roundi(p.armor), p._haste, p.eff_stat("str"), p.eff_stat("int"), String.num_scientific(p.basic_atk()), str((p.procs + p.procs_hit).map( func(x): return "%s %.2f" % [str(x.skill), float(x.get("chance", 0.0))])), 
					", ".join(mr.slice(0, 5).map( func(t): return "%s %s" % [t, String.num_scientific(float(world.meter[t].get("dmg", 0.0)) / span)]))])

				print("DEXCRIT %d crit=%.2f crit_dmg=%.2f lethal_at=%.1f lethal=%d assassinate=%d" % [bi, p.crit, p.crit_dmg, GameData.lethal_at(p), 
					int(world.smoke_stats.get("lethal", 0)), int(world.smoke_stats.get("assassinate", 0))])

			if p.has_meta("pal_line_hits"):
				print("DEXPOW %d line_hits=%d" % [bi, int(p.get_meta("pal_line_hits"))])
				p.remove_meta("pal_line_hits")
			for e in foes:
				world.enemies.erase(e)
				e.queue_free()
	if GameData.has_meta("dexpow_off"):
		GameData.remove_meta("dexpow_off")
	if GameData.has_meta("buff_lv"):
		GameData.remove_meta("buff_lv")
	if GameData.has_meta("paladin_v1"):
		GameData.remove_meta("paladin_v1")
	get_tree().quit()












func _spiritdex_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("silent", true)
	world.start_run("taekwon")
	world.menus.close()
	get_tree().paused = false
	await get_tree().process_frame
	var p: Player = world.player
	for dex in [1, 100]:
		p.stats["dex"] = dex
		p.base_stats["dex"] = dex
		for sp in GameData.SOUL_SPIRITS:
			var id: = "spirit_" + str(sp)
			for k in p.powers.keys():
				if str(k).begins_with("spirit_"):
					p.powers.erase(k)
			p.recompute()
			var base: Dictionary = p._last_mods.duplicate()
			p.add_power(id, 10.0, p)
			p.recompute()
			var parts: = []
			for k in GameData.SKILL_POWERS[id].mods:
				parts.append("%s %+.3f -> %+.3f" % [k, float(GameData.SKILL_POWERS[id].mods[k]), float(p._last_mods.get(k, 0.0)) - float(base.get(k, 0.0))])
			var hover: Array = world.hud._buff_now(id, true)
			print("SPIRITDEX dex=%d %s: %s | hover %s" % [p.eff_stat("dex"), sp, ", ".join(parts), str(hover[0][0]) if not hover.is_empty() else "-"])
	get_tree().quit()


func _union_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("silent", true)
	var path: = 0
	var paths: Array = GameData.job_paths("taekwon")
	for i in paths.size():
		if str(paths[i].id) == "star_gladiator":
			path = i
	var slots: = {}
	for k in GameData.EQUIP_SLOTS:
		slots[k] = null
	var snap: = {"stage": "prontera", "danger": 1, "class": "taekwon", "level": 99, "xp": 0.0, "xp_need": 1000000000, 
		"skills": [["union", 5]], "stats": {"str": 1, "agi": 1, "vit": 1, "int": 1, "dex": 50, "luk": 1}, "base_stats": {}, "cards": [], "book": 0, 
		"job2": true, "job_path": path, "slots": slots, "card_bag": [], "ores": {"elunium": 0, "oridecon": 0}, "quiver": [], "arrow": "", 
		"gods": [], "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
	world.start_run("taekwon")
	world.menus.close()
	get_tree().paused = false
	await get_tree().process_frame
	RunSave.apply_hero(world, snap)
	await get_tree().process_frame
	var p: Player = world.player
	p.max_hp = 1000000000.0
	p.hp = 1000000000.0
	var keys: = ["aspd", "dmg", "crit", "move"]

	var measure: = func() -> String:
		p.powers.erase("union")
		p.recompute()
		p.recompute()
		var base: Dictionary = p._last_mods.duplicate()
		p.add_power("union", 10.0)
		p.recompute()
		var parts: = []
		for k in keys:
			parts.append("%s=%+.1f%%" % [k, (float(p._last_mods.get(k, 0.0)) - float(base.get(k, 0.0))) * 100.0])
		var hover: Array = world.hud._buff_now("union", true)
		return "real %s | hover %s" % [" ".join(parts), str(hover[0][0]) if not hover.is_empty() else "-"]
	print("UNION job=%s dex=%d grace_on=%s" % [str(p.job2.get("id", "")), p.eff_stat("dex"), p.grace_on("union")])
	var cap: = GameData.skill_cap("union")
	var step: = float(GameData.SKILLS.union.get("over_step", GameData.OVERLEVEL_STEP)) * 100.0 * GameData.ol_buff_k
	for lv in [1, 2, 3, 4, 5, 6, 7, 8, 10, 15, 30]:
		p.skills.union.level = lv
		var card: = ""
		if lv > cap:
			card = "  card +%s%% de poder" % str(snappedf(step * (GameData.overlevel_steps(lv - cap) - GameData.overlevel_steps(maxi(0, lv - 1 - cap))), 0.1))
		print("UNION lv=%d duration=%.2f s cooldown=%.2f s (x cd_for %.2f s)%s  %s" % [lv, GameData.skill_value("union", "duration", lv), 
			GameData.skill_value("union", "cooldown", lv), GameData.skill_value("union", "cooldown", lv) * p.cd_for("union"), card, measure.call()])
	p.skills.union.level = 5
	print("UNION plain          %s" % measure.call())
	p.album_cards.append("nine_tail_card")
	print("UNION +nine_tail     %s  buff_power=%.2f" % [measure.call(), float(p.effects.get("buff_power", 0.0))])
	p.album_cards.erase("nine_tail_card")
	p.dishes = ["mastela_wine"]
	print("UNION +mastela_wine  %s  buff_power=%.2f" % [measure.call(), float(p.effects.get("buff_power", 0.0))])
	p.dishes = []
	p.pacts = ["grace"]
	print("UNION +grace_pact    %s  grace_buff=%.2f" % [measure.call(), p.grace_buff("union")])
	p.pacts = []
	get_tree().quit()













func _einherjar_test(dir: String) -> void :
	var E = load("res://scripts/core/einherjar.gd")
	world._shot_dir = dir
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)


	var uargs: = OS.get_cmdline_user_args()
	var mode: = str(uargs[uargs.find("--einherjar-test") + 2]) if uargs.find("--einherjar-test") + 2 < uargs.size() else ""
	if mode == "bg":
		await _einherjar_bg(dir, uargs)
		return
	if mode == "hall":
		await _einherjar_hall_shots(uargs)
		return
	GameData.set_meta("no_spawn", true)
	var top: = GameData.REBIRTH_CLASS_MAX_LEVEL
	var set_class: = func(cid: String, rlv: int, lv: int, reborn: = true) -> void :
		if not Save.data.has("classes"):
			Save.data["classes"] = {}
		Save.data.classes[cid] = {"level": lv, "xp": 0, "stats": {}, "rlv": rlv}
		if reborn and not GameData.CLASSES[cid].get("no_rebirth", false):
			Save.data.rebirths[cid] = 1
		else:
			Save.data.rebirths.erase(cid)
	if not Save.data.has("unlocked"):
		Save.data["unlocked"] = {}
	for cid in GameData.CLASSES:
		Save.data.unlocked[cid] = true
	Save.data["classes"] = {}
	Save.data.erase(E.RANKS_KEY)


	for r in [1, 9, 10, 11, 20, 21, 35, 36, 49, 50]:
		set_class.call("swordsman", r, 1)
		var climb: int = Save.class_climb_xp("swordsman")
		var cap: = roundi(climb * GameData.rebirth_run_share(r))
		var runs: = 0
		while int(Save.class_progress("swordsman").level) < top and runs < 50:
			Save.add_class_xp("swordsman", 999999999)
			runs += 1
		print("EINH climb rlv=%d x%.2f share=%.2f climb=%d run_cap=%d runs_to_top=%d" % [r, GameData.rebirth_xp_mult(r), GameData.rebirth_run_share(r), climb, cap, runs])

	set_class.call("swordsman", 10, top)
	E.start()
	var feathers0: int = Save.wing_feathers()
	var steps: = []
	while Save.rebirth_lv_ready("swordsman") and Save.rebirth_lv("swordsman") < GameData.REBIRTH_LV_MAX:
		var r0: int = Save.rebirth_lv("swordsman")
		if not Save.take_rebirth_lv("swordsman"):
			break
		var got: Dictionary = E.check("swordsman")
		var lv1: = int(Save.class_progress("swordsman").level)
		var p1: float = E.progress("swordsman")

		var runs: = 0
		while int(Save.class_progress("swordsman").level) < top and runs < 50:
			Save.add_class_xp("swordsman", 999999999)
			runs += 1
		if r0 + 1 in [11, 12, 15, 20, 21, 25, 30, 36, 40, 45, 49, 50] or not got.is_empty():
			steps.append("%d->%d lv=%d p=%s->%s rank=%s runs=%d" % [r0, Save.rebirth_lv("swordsman"), lv1, E.num(p1), E.num(E.progress("swordsman")), 
				("%s->%s" % [E.roman(int(got.rank_from)), E.roman(int(got.rank_to))]) if not got.is_empty() else E.roman(E.rank(p1)), runs])
	for st in steps:
		print("EINH rebirth %s" % st)
	print("EINH at50 rlv=%d ready=%s progress=%s rank=%s looks=%d feathers %d->%d (+%d) title=%s %s" % [Save.rebirth_lv("swordsman"), Save.rebirth_lv_ready("swordsman"), 
		E.num(E.progress("swordsman")), E.roman(E.rank(E.progress("swordsman"))), Save.rebirth_looks("swordsman").size(), feathers0, Save.wing_feathers(), 
		Save.wing_feathers() - feathers0, world.titles.has("rb50_swordsman"), world.titles.progress("rb50_swordsman")])

	set_class.call("archer", 0, 15, false)
	print("EINH progress archer lv15 not reborn=%s (0.5 x 14/29)" % E.num(E.progress("archer")))
	set_class.call("archer", 0, 30, false)
	print("EINH progress archer lv30 not reborn=%s" % E.num(E.progress("archer")))
	set_class.call("archer", 0, 25, true)
	print("EINH progress archer reborn lv25=%s (0.5 + 0.5 x 24/49)" % E.num(E.progress("archer")))
	set_class.call("archer", 0, top, true)
	print("EINH progress archer reborn top=%s ready=%s" % [E.num(E.progress("archer")), Save.rebirth_lv_ready("archer")])
	set_class.call("gunslinger", 0, 25)
	print("EINH progress gunslinger (never reborn) lv25=%s (24/49) max=%d" % [E.num(E.progress("gunslinger")), Save.class_max_level("gunslinger")])
	set_class.call("gunslinger", 0, top)
	print("EINH progress gunslinger top=%s ready=%s" % [E.num(E.progress("gunslinger")), Save.rebirth_lv_ready("gunslinger")])
	set_class.call("super_novice", 12, 25)
	print("EINH progress super_novice rlv12 lv25=%s rank=%s" % [E.num(E.progress("super_novice")), E.roman(E.rank(E.progress("super_novice")))])

	for pv in [0.0, 0.5, 1.0, 5.0, 10.0, 12.5, 25.0, 37.0, 49.9, 50.0]:
		print("EINH value p=%s rank=%s swordsman=%s mage=%s super_novice=%s" % [E.num(pv), E.roman(E.rank(pv)), E.bonus_text("swordsman", pv), 
			E.bonus_text("mage", pv), E.bonus_text("super_novice", pv)])


	Save.data["classes"] = {}
	set_class.call("mage", 10, top)
	set_class.call("thief", 3, 20)
	Save.data.classes["merchant"] = {"level": 7, "xp": 0, "stats": {}, "rlv": 99}
	Save.data.rebirths["merchant"] = 1
	print("EINH old rlv10 top: rlv=%d ready=%s looks=%d progress=%s need lv1=%d" % [Save.rebirth_lv("mage"), Save.rebirth_lv_ready("mage"), Save.rebirth_looks("mage").size(), 
		E.num(E.progress("mage")), Save.class_xp_need("mage", 1)])
	print("EINH old rlv3 lv20: rlv=%d ready=%s looks=%d progress=%s need lv1=%d" % [Save.rebirth_lv("thief"), Save.rebirth_lv_ready("thief"), Save.rebirth_looks("thief").size(), 
		E.num(E.progress("thief")), Save.class_xp_need("thief", 1)])
	print("EINH forged rlv99: rlv=%d progress=%s feathers=%d" % [Save.rebirth_lv("merchant"), E.num(E.progress("merchant")), Save.wing_feathers()])

	Save.data["classes"] = {}
	for row in [["swordsman", 22, 25], ["mage", 50, 1], ["archer", 12, 40], ["gunslinger", 31, 10], ["ninja", 5, 50], ["taekwon", 9, 30], 
			["doram", 2, 1], ["thief", 17, 49], ["acolyte", 14, 49], ["merchant", 1, 5]]:
		set_class.call(str(row[0]), int(row[1]), int(row[2]))
	E.start()
	print("EINH spread total=%s / %s mods=%s" % [E.num(E.total()), E.num(E.total_max()), E.mods()])
	for id in ["salon_1000", "salon_2500", "salon_5000", "salon_7700", "rb50_mage", "rb50_swordsman"]:
		print("EINH title %s goal=%s has=%s progress=%s" % [id, GameData.TITLES[id].goal, world.titles.has(id), world.titles.progress(id)])

	world.start_run("acolyte")
	world.menus.close()
	get_tree().paused = false
	await wait.call(0.6)
	var p: Player = world.player
	p.recompute()
	var with_ein: = {"max_hp": p.max_hp, "crit_dmg": p.crit_dmg, "cd_mult": p.cd_mult, "move": p.move_speed, "xp": p.xp_mult, "card": p.card_mult, 
		"loot": p.loot_mult, "heal": p.vit_heal, "regen": p.regen, "aspd": p.aspd(), "skill": p.skill_mult}
	var saved_ein = p.profile.get("ein")
	p.profile.erase("ein")
	p.recompute()
	var without: = {"max_hp": p.max_hp, "crit_dmg": p.crit_dmg, "cd_mult": p.cd_mult, "move": p.move_speed, "xp": p.xp_mult, "card": p.card_mult, 
		"loot": p.loot_mult, "heal": p.vit_heal, "regen": p.regen, "aspd": p.aspd(), "skill": p.skill_mult}
	for k in with_ein:
		print("EINH hero %s: without %.4f with %.4f (x%.4f)" % [k, float(without[k]), float(with_ein[k]), float(with_ein[k]) / maxf(0.0001, float(without[k]))])

	p.profile["ein"] = {"max_hp_pct": 50.0, "dmg": 9.0, "xp": -1.0, "skill_dmg": INF}
	print("EINH co-op clean of a forged ein: %s" % E.clean_mods(p.profile.ein))
	print("EINH co-op profile ein=%s" % Player.profile_of("acolyte").get("ein"))
	p.profile["ein"] = saved_ein
	p.recompute()

	world.training = true
	print("EINH training after_run=%s" % E.after_run(world))
	world.training = false
	world.menus.close()


	p.xp_gained = 9000000000000.0
	world._end_run(true)
	print("EINH after the run acolyte rlv=%d lv=%d progress=%s rank=%s told=%s" % [Save.rebirth_lv("acolyte"), int(Save.class_progress("acolyte").level), 
		E.num(E.progress("acolyte")), E.roman(E.rank(E.progress("acolyte"))), Save.data.get(E.RANKS_KEY, {}).get("acolyte")])
	await wait.call(0.25)
	await world._tour_shot("end_pop")
	await wait.call(1.2)
	await world._tour_shot("end")


	set_class.call("swordsman", 19, top)
	Save.data.erase(E.RANKS_KEY)
	E.start()
	world.enter_town("swordsman")
	await wait.call(3.0)
	world.menus.show_rebirth_lv("swordsman")
	await wait.call(0.8)
	await world._tour_shot("valkyrie_19")
	print("EINH valkyrie take=%s rlv=%d" % [Save.take_rebirth_lv("swordsman"), Save.rebirth_lv("swordsman")])
	world.menus._back_to_hub()
	world.menus.close()
	world.town.rebirth_lv_ceremony()
	await wait.call(1.9)
	await world._tour_shot("rebirth_20_banner")
	await wait.call(1.2)
	await world._tour_shot("rebirth_20_banner2")
	await wait.call(5.5)
	for r in [[10, top], [20, 25], [49, top], [50, 3]]:
		set_class.call("swordsman", int(r[0]), int(r[1]))
		world.menus.show_rebirth_lv("swordsman")
		await wait.call(0.8)
		await world._tour_shot("valkyrie_%d" % int(r[0]))



	var keep_cls: Dictionary = (Save.data.classes as Dictionary).duplicate(true)
	Save.data["classes"] = {}
	set_class.call("swordsman", 5, 1)
	var amt5: = 999999999
	var c5: int = Save.class_climb_xp("swordsman")
	Save.add_class_xp("swordsman", roundi(c5 * 0.5))
	print("EINH soft rlv5: half a climb -> lv=%d (share 0.24 + 10%% of the rest = 0.266 of the climb)" % int(Save.class_progress("swordsman").level))
	set_class.call("swordsman", 5, 1)
	Save.add_class_xp("swordsman", amt5)
	print("EINH soft rlv5: huge run -> lv=%d top=%d bank=%d (one whole climb, nothing kept)" % [int(Save.class_progress("swordsman").level), top, Save.rebirth_bank("swordsman")])
	set_class.call("swordsman", 5, 20)
	world.menus.show_rebirth_lv("swordsman")
	await wait.call(0.8)
	await world._tour_shot("valkyrie_5")
	set_class.call("swordsman", 73, top)
	print("EINH rlv73 name=%s ready=%s progress=%s rank=%s x%.2f" % [GameData.rebirth_name(73), Save.rebirth_lv_ready("swordsman"), 
		E.num(E.progress("swordsman")), E.roman(E.rank(E.progress("swordsman"))), GameData.rebirth_xp_mult(73)])
	world.menus.show_rebirth_lv("swordsman")
	await wait.call(0.8)
	await world._tour_shot("valkyrie_73")
	set_class.call("mage", 12, top)
	var cm: int = Save.class_climb_xp("mage")
	print("EINH catchup mage=x%s swordsman=x%s best=%d" % [Save.catchup_mult("mage"), Save.catchup_mult("swordsman"), Save.best_rebirth_lv()])
	Save.add_class_xp("mage", roundi(cm * 1.25))
	print("EINH bank mage: 1.25 climbs x2 at the top -> bank=%d (%.2f climbs)" % [Save.rebirth_bank("mage"), float(Save.rebirth_bank("mage")) / cm])
	world.menus.show_rebirth_lv("mage")
	await wait.call(0.8)
	await world._tour_shot("valkyrie_catchup")
	var takes: = 0
	while Save.rebirth_lv_ready("mage") and takes < 99:
		Save.take_rebirth_lv("mage")
		takes += 1
	print("EINH bank spent: rebirths=%d now rlv=%d lv=%d bank=%d" % [takes, Save.rebirth_lv("mage"), int(Save.class_progress("mage").level), Save.rebirth_bank("mage")])
	world.menus.close()
	Save.data["classes"] = keep_cls

	set_class.call("swordsman", 49, top)
	E.start()
	world.menus.close()
	Save.take_rebirth_lv("swordsman")
	world.town.rebirth_lv_ceremony()
	await wait.call(2.0)
	await world._tour_shot("rebirth_50_banner")
	print("EINH rebirth 50 title=%s" % world.titles.has("rb50_swordsman"))
	await wait.call(6.0)

	world.menus.show_town_menu()
	await wait.call(0.6)
	await world._tour_shot("town_menu")
	world.menus.show_hero_sheet()
	await wait.call(0.8)
	await world._tour_shot("hero_sheet")
	world.menus.show_class_select("swordsman")
	await wait.call(1.0)
	await world._tour_shot("class_select")
	get_tree().quit()






func _einherjar_bg(dir: String, uargs: PackedStringArray) -> void :
	var vec: = func(key: String, def: Vector3) -> Vector3:
		for a in uargs:
			if str(a).begins_with(key + "="):
				var p: = str(a).substr(key.length() + 1).split(",")
				return Vector3(float(p[0]), float(p[1]), float(p[2]))
		return def
	var from: Vector3 = vec.call("from", Vector3(49, 14, 7))
	var to: Vector3 = vec.call("to", Vector3(49, 70, 3))
	var fov: = 50.0
	for a in uargs:
		if str(a).begins_with("fov="):
			fov = float(str(a).substr(4))
	GameData.set_meta("no_spawn", true)
	world.leave_town()
	world.running = false
	world.hud.hide()
	world.menus.close()
	for c in world.run_root.get_children():
		c.queue_free()
	world.player = null
	world._load_map("valkyrie")
	var v = load("res://scripts/core/valhalla.gd").new()
	v.world = world
	v.class_id = "swordsman"
	world.run_root.add_child(v)
	world.valhalla = v
	v._run()
	await wait_s(1.6)
	v.set_process(false)
	v._ui.hide()
	v.hero.hide()
	if not "valk" in uargs:
		v.valkyrie.hide()
	for h in v._heroes:
		(h.node as Node3D).hide()
	for c in v.get_children():
		if c is Node3D and not c is RoVisual and not c is Sprite3D:
			(c as Node3D).hide()
	for c in world.fx_root.get_children():
		c.queue_free()
	var at: = func(p: Vector3) -> Vector3:
		var c: Vector3 = world.map.cell_center(int(p.x), int(p.y))
		return Vector3(c.x, world.map.height_at(c) + p.z, c.z)
	world.camera.fov = fov
	world.camera.position = at.call(from)
	world.camera.look_at(at.call(to))
	await wait_s(0.5)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/hall_bg.png" % dir)
	get_tree().quit()


func wait_s(t: float) -> void :
	await get_tree().create_timer(t, true, false, true).timeout






func _einherjar_hall_shots(uargs: PackedStringArray) -> void :
	var E = load("res://scripts/core/einherjar.gd")
	GameData.set_meta("no_spawn", true)

	var spread: = [["swordsman", 22, 25], ["mage", 50, 1], ["archer", 12, 40], ["gunslinger", 31, 10], ["ninja", 5, 50], ["taekwon", 45, 30], 
		["doram", 2, 1], ["thief", 17, 49], ["acolyte", 14, 49], ["merchant", 1, 5], ["druid", 8, 30]]
	if "low" in uargs:
		spread = [["swordsman", 10, 50], ["mage", 3, 20], ["archer", 0, 30], ["gunslinger", 0, 12], ["ninja", 12, 25], ["acolyte", 1, 1]]
	Save.data["classes"] = {}
	for row in spread:
		Save.data.classes[str(row[0])] = {"level": int(row[2]), "xp": 0, "stats": {}, "rlv": int(row[1])}
		if not GameData.CLASSES[str(row[0])].get("no_rebirth", false) and (int(row[1]) > 0 or str(row[0]) != "archer"):
			Save.data.rebirths[str(row[0])] = 1
	E.start()
	print("EINH hall total=%s" % E.num(E.total()))


	var seen: = {}
	for cid in E.classes():
		seen[cid] = E.rank(E.progress(str(cid)))
	seen["acolyte"] = 1
	Save.data[Menus.EinherjarHall.SEEN_KEY] = seen
	world.enter_town("swordsman")
	await wait_s(3.0)
	world.menus.close()
	Menus.EinherjarHall.forget_portraits()
	var tp: = Time.get_ticks_usec()
	var nf: = 0
	for cid in GameData.EINHERJAR:
		nf += (Menus.EinherjarHall.pose(cid, 0).frames as Array).size()
	print("EINH poses ms=%.1f frames=%d" % [(Time.get_ticks_usec() - tp) / 1000.0, nf])
	Menus.EinherjarHall.forget_portraits()
	tp = Time.get_ticks_usec()
	load(Menus.EinherjarHall.BG_PATH)
	print("EINH bg load ms=%.1f" % ((Time.get_ticks_usec() - tp) / 1000.0))
	var t0: = Time.get_ticks_usec()
	Menus.EinherjarHall.open(world.menus)
	await get_tree().process_frame
	print("EINH hall open ms=%.1f (first, poses made)" % ((Time.get_ticks_usec() - t0) / 1000.0))
	await wait_s(0.35)
	await world._tour_shot("hall_open")
	await wait_s(0.75)
	await world._tour_shot("hall_burst")
	await wait_s(1.4)
	await world._tour_shot("hall")
	print("EINH hall seen after=%s" % Save.data.get(Menus.EinherjarHall.SEEN_KEY))
	var pick: = "gunslinger"
	for a in uargs:
		if GameData.EINHERJAR.has(str(a)):
			pick = str(a)
	var hall: Node = null
	for n in world.menus._root.find_children("*", "", true, false):
		if n.has_method("select_class"):
			hall = n
	if hall != null:
		hall.select_class("super_novice")
		await wait_s(0.5)
		await world._tour_shot("hall_unplayed")
		hall.select_class(pick)
		await wait_s(0.5)
		await world._tour_shot("hall_pick")

	var ev: = InputEventAction.new()
	ev.action = "ui_right"
	ev.pressed = true
	Input.parse_input_event(ev)
	await wait_s(0.5)
	await world._tour_shot("hall_pad")

	if hall != null:
		hall.close()
	await wait_s(0.3)
	var t1: = Time.get_ticks_usec()
	Menus.EinherjarHall.open(world.menus)
	await get_tree().process_frame
	print("EINH hall reopen ms=%.1f" % ((Time.get_ticks_usec() - t1) / 1000.0))
	await wait_s(0.3)
	get_tree().quit()








func _cardtweaks_test() -> void :
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("silent", true)

	var old: = {"rosary": ["blazer_card", "alarm_card"], "silk_robe": ["imp_card"], "muffler": ["kavac_card"]}
	var slot_of: = {"rosary": "acc1", "silk_robe": "armor", "muffler": "garment"}
	if not Save.data.has("eternal"):
		Save.data["eternal"] = {}
	for id in old:
		Save.add_to_storage(Equipment.make(id, 2), true)
		var st: Dictionary = Save.storage()[-1]
		st["eternal"] = old[id]
		for c in old[id]:
			Save.data.eternal[c] = Save.eternal(c) + 1
		Save.set_loadout_slot("taekwon", str(slot_of[id]), str(st.uid))
	world.start_run("taekwon")
	world.menus.close()
	get_tree().paused = false
	await wait.call(0.5)
	var p: Player = world.player
	for id in old:
		var it = p.equipment.slots.get(slot_of[id])
		var cards: Array = it.cards if it is Dictionary else []
		var fits: = cards.map( func(c): return Equipment.card_fits(it, str(c))) if it is Dictionary else []
		print("CARDTW old-save %s on %s: cards=%s fits-now=%s" % [id, slot_of[id], cards, fits])
	print("CARDTW old-save effects burn_power=%.2f double_cast=%.2f elem_guard_fire=%.2f elem_guard_wind=%.2f | mods skill_dmg=%.3f move=%.3f" % [
		float(p.effects.get("burn_power", 0.0)), float(p.effects.get("double_cast", 0.0)), float(p.effects.get("elem_guard_fire", 0.0)), 
		float(p.effects.get("elem_guard_wind", 0.0)), float(p._last_mods.get("skill_dmg", 0.0)), float(p._last_mods.get("move", 0.0))])

	var acc: = Equipment.make("rosary", 2)
	acc.cards.append("green_dimik_card")
	print("CARDTW in-run card on an old slot: item_mods aspd=%.3f" % float(Equipment.item_mods(acc).get("aspd", 0.0)))
	for id in slot_of.values():
		p.equipment.slots[id] = null
	p.recompute()

	print("CARDTW magnet BASE_MAGNET=%.2f hero=%.2f (mods magnet %.2f)" % [Player.BASE_MAGNET, p.magnet, float(p._last_mods.get("magnet", 0.0))])

	var kinds: = {}
	for c in GameData.CARDS:
		var k: = str(GameData.CARDS[c].type)
		kinds[k] = int(kinds.get(k, 0)) + 1
	print("CARDTW slots %s" % kinds)

	for c in ["thara_frog_card", "imp_card", "kavac_card", "armaia_card", "shelter_card", "baphomet_jr_card", "turtle_champion_card", 
			"rawrel_card", "blazer_card", "giant_hornet_card", "green_dimik_card", "kraken_card", "fallen_bishop_card", "alarm_card", "orc_lady_card"]:
		p.album_cards.assign([c])
		p.recompute()
		var d: Dictionary = GameData.CARDS[c]
		var fx: = {}
		for k in d.get("effects", {}):
			fx[k] = snappedf(float(p.effects.get(k, 0.0)), 0.001)
		var mods: = {}
		for k in d.mods:
			mods[k] = snappedf(float(p._last_mods.get(k, 0.0)), 0.001)
		var pr: = p.procs.filter( func(x): return str(x.skill) == str(d.get("proc", {}).get("skill", "-"))).map( func(x): return "%s %.2f" % [x.skill, float(x.chance)])
		print("CARDTW card %s [%s] fx=%s mods=%s procs=%s len=%d" % [c, d.type, fx, mods, pr, str(d.desc).length()])
	p.album_cards.assign([])
	p.recompute()



	p.max_hp = 1000000000000.0
	p.hp = 1000000000000.0
	var guards: = {"fire": "imp", "water": "poring", "wind": "hornet", "earth": "fabre", "neutral": "lunatic"}
	for el in guards:
		var m: Enemy = world.spawn_enemy(str(guards[el]), p.position + Vector3(3.0, 0, 0), true)
		m.max_hp = 1000000000000.0
		m.hp = 1000000000000.0
		m.speed = 0.0
		var lost: = []
		var dealt: = []
		for on in [false, true]:
			for k in ["fire", "water", "wind", "earth"]:
				p.effects.erase(GameData.ELEM_GUARD_KEY[k])
				p.effects.erase(GameData.ELEM_HUNT_KEY[k])
				if on:
					p.effects[GameData.ELEM_GUARD_KEY[k]] = 0.15
					p.effects[GameData.ELEM_HUNT_KEY[k]] = 0.05
			p.dodge = 0.0
			p.perfect_dodge = 0.0
			p._invuln = 0.0
			p._skill_safe = 0.0
			var hp0: = p.hp
			seed(77)
			p.take_damage(1000.0, world, m)
			lost.append(hp0 - p.hp)
			p.crit = 0.0
			var mh: = m.hp
			seed(77)
			world.damage_by = p
			world.damage_enemy(m, 1000.0, Vector3.ZERO, "skill", "neutral", "cardtw")
			world.damage_by = null
			dealt.append(mh - m.hp)
		print("CARDTW elem %s (%s, %s): taken %.1f -> %.1f (x%.3f) dealt %.1f -> %.1f (x%.3f) core=%s" % [el, guards[el], m.element(), 
			lost[0], lost[1], lost[1] / maxf(lost[0], 0.001), dealt[0], dealt[1], dealt[1] / maxf(dealt[0], 0.001), world._core_on])
		world.banish_enemy(m)
	for k in ["fire", "water", "wind", "earth"]:
		p.effects.erase(GameData.ELEM_GUARD_KEY[k])
		p.effects.erase(GameData.ELEM_HUNT_KEY[k])
	await wait.call(0.2)

	var bump: Enemy = world.spawn_enemy("lunatic", p.position + Vector3(3.0, 0, 0), true)
	bump.speed = 0.0
	var by_move: = []
	for moving in [false, true]:
		p.effects["adjust"] = 0.1
		p._moving = moving
		p.dodge = 0.0
		p.perfect_dodge = 0.0
		p._invuln = 0.0
		var hp1: = p.hp
		seed(5)
		p.take_damage(1000.0, world, bump)
		by_move.append(hp1 - p.hp)
	p._moving = false
	p.effects.erase("adjust")
	print("CARDTW green_dimik adjust: still %.1f moving %.1f (x%.3f)" % [by_move[0], by_move[1], by_move[1] / maxf(by_move[0], 0.001)])
	world.banish_enemy(bump)

	p.equipment.slots["shield"] = Equipment.make("guard", 1)
	p.album_cards.assign(["turtle_champion_card"])
	p.recompute()
	p.max_hp = 100000.0
	p.hp = 50000.0
	var shell: Enemy = world.spawn_enemy("lunatic", p.position + Vector3(3.0, 0, 0), true)
	shell.speed = 0.0
	var healed: = 0.0
	for i in 40:
		p.dodge = 0.0
		p.perfect_dodge = 0.0
		p._invuln = 0.0
		p._block_heal_at = -9.0
		var h0: = p.hp
		p.take_damage(10.0, world, shell)
		if p.hp > h0:
			healed = p.hp - h0
			break
	print("CARDTW turtle_champion block=%.3f block_heal=%.3f healed on a block %.1f of %.0f" % [p.block_chance(), float(p.effects.get("block_heal", 0.0)), healed, p.max_hp])

	p.album_cards.assign(["tengu_card", "tengu_card", "tengu_card", "tengu_card", "tengu_card", "tengu_card", "tengu_card", "tengu_card"])
	p.recompute()
	shell.burn_time = 0.0
	var tries: = 0
	for i in 200:
		tries += 1
		p.dodge = 0.0
		p.perfect_dodge = 0.0
		p._invuln = 0.0
		p.take_damage(10.0, world, shell)
		if shell.burn_time > 0.0:
			break
	print("CARDTW tengu block=%.3f block_burn=%.1f burning=%s after %d blows (pool %.0f, basic %.0f)" % [p.block_chance(), float(p.effects.get("block_burn", 0.0)), shell.burn_time > 0.0, tries, shell.burn_pool, p.basic_atk()])
	world.banish_enemy(shell)
	p.equipment.slots["shield"] = null
	p.album_cards.assign([])
	p.recompute()

	var path: = 0
	var paths: Array = GameData.job_paths("taekwon")
	for i in paths.size():
		if str(paths[i].id) == "star_gladiator":
			path = i
	var slots: = {}
	for k in GameData.EQUIP_SLOTS:
		slots[k] = null
	var snap: = {"stage": "prontera", "danger": 1, "class": "taekwon", "level": 99, "xp": 0.0, "xp_need": 1000000000, 
		"skills": [["union", 5], ["heel_drop", 5]], "stats": {"str": 1, "agi": 1, "vit": 1, "int": 1, "dex": 1, "luk": 1}, "base_stats": {}, "cards": [], "book": 0, 
		"job2": true, "job_path": path, "slots": slots, "card_bag": [], "ores": {"elunium": 0, "oridecon": 0}, "quiver": [], "arrow": "", 
		"gods": [], "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
	RunSave.apply_hero(world, snap)
	await wait.call(0.2)
	p = world.player
	p.max_hp = 1000000000000.0
	p.hp = 1000000000000.0
	p.equipment.slots["acc1"] = Equipment.make("star_blessing", 0)
	p.recompute()
	var foe: Enemy = world.spawn_enemy("poring", p.position + Vector3(1.5, 0, 0), true)
	foe.max_hp = 1000000000000.0
	foe.hp = 1000000000000.0
	foe.speed = 0.0

	await get_tree().process_frame
	await get_tree().process_frame
	print("CARDTW sob u_cosmos=%s union cast=%s union=%.2f s (skill %.1f s x3 x duration %.2f) ext_left=%.2f" % [p.effects.has("u_cosmos"), 
		Skills.cast(world, p, "union", 5), float(p.powers.get("union", 0.0)), GameData.skill_value("union", "duration", 5), p.duration_mult, p.union_ext_left])
	var kick: = func() -> float:
		var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(1.2, 0, 0), true)
		e.max_hp = 1000000000000.0
		e.hp = 1000000000000.0
		e.speed = 0.0
		p.set_meta("kick_target", e)
		p.crit = 0.0
		seed(9)
		world.damage_by = p
		world.damage_tag = "heel_drop"
		Skills.cast(world, p, "heel_drop", 5, "stance")
		world.damage_by = null
		p.remove_meta("kick_target")
		var got: float = 1000000000000.0 - e.hp
		world.banish_enemy(e)
		return got
	var u0: = float(p.powers.union)
	var with_sob: float = kick.call()
	var u1: = float(p.powers.union)
	p.effects.erase("u_cosmos")
	var without: float = kick.call()
	p.effects["u_cosmos"] = 1.0
	print("CARDTW sob kick in the Union: %.1f with Star of Blessing, %.1f without (x%.3f); union %.2f -> %.2f (+%.2f)" % [with_sob, without, 
		with_sob / maxf(without, 0.001), u0, u1, u1 - u0])
	var cap: = p.union_ext_left + (u1 - u0)
	var n: = 0
	while p.union_ext_left > 0.0 and n < 200:
		p.cosmos_kick()
		n += 1
	print("CARDTW sob extension total %.2f s after %d kicks (cap %.2f = %.0f%% of the %.2f s cast); union now %.2f" % [float(p.powers.union) - u0, n + 1, cap, 
		GameData.U_COSMOS_EXT_CAP * 100.0, cap / GameData.U_COSMOS_EXT_CAP, float(p.powers.union)])
	p.powers.erase("union")
	p.recompute()
	world.banish_enemy(foe)
	await wait.call(0.2)

	p.add_skill("heat_barrel")
	p.max_hp = 1000000000000.0
	p.hp = 1000000000000.0
	await wait.call(1.5)
	print("CARDTW heat still, nothing to shoot 1.5 s: %.2f" % p.heat_level)
	var target: Enemy = world.spawn_enemy("poring", p.position + Vector3(1.2, 0, 0), true)
	target.max_hp = 1000000000000.0
	target.hp = 1000000000000.0
	target.speed = 0.0
	await wait.call(3.4)
	print("CARDTW heat still and firing 3.4 s: %.2f dmg_mod=%.3f aspd_mod=%.3f" % [p.heat_level, float(p.heat.get("dmg", 0.0)), float(p.heat.get("aspd", 0.0))])
	Input.action_press("move_up")
	await wait.call(1.5)
	Input.action_release("move_up")
	print("CARDTW heat after walking 1.5 s: %.2f (before: 0 after 0.8 s) dmg_mod=%.3f" % [p.heat_level, float(p.heat.get("dmg", 0.0))])
	target.position = p.position + Vector3(1.2, 0, 0)
	await wait.call(1.0)
	print("CARDTW heat standing again 1 s: %.2f" % p.heat_level)
	world.banish_enemy(target)
	await wait.call(3.0)
	print("CARDTW heat still, target gone 3 s: %.2f" % p.heat_level)
	get_tree().quit()





func _hitfx_test() -> void :
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	GameData.set_meta("no_spawn", true)
	world.start_run("mage")
	world.menus.close()
	await wait.call(1.5)
	var p: Player = world.player
	p.procs_hit = [{"skill": "lord_of_vermilion", "chance": 1.0, "level": 1}]
	var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(2.0, 0, 0), true)
	e.max_hp = 1000000000000.0
	e.hp = 1000000000000.0
	for a in [1.0, 0.0, 1.0]:
		world.fx_alpha_run = a
		p.max_hp = 1000000000.0
		p.hp = 1000000000.0
		p._proc_hit_cd.clear()
		await wait.call(0.3)
		var before: Array = world.fx_root.get_children()

		Vfx.dim = 1.0
		Vfx.hero = false
		p.take_damage(10.0, world, e)
		var made: Array = world.fx_root.get_children().filter( func(n): return not before.has(n))
		print("HITFX own_alpha=%.1f new_fx_nodes=%d dim_after=%.2f hero_after=%s damage_by_after=%s" % [a, made.size(), Vfx.dim, Vfx.hero, world.damage_by])
		await wait.call(2.0)
	get_tree().quit()






func _towntour_shot(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	await wait.call(1.0)

	var legacy: = {}
	for id in GameData.QUEST_NPC_UNLOCK:
		legacy[id] = true
	Save.data["legacy_npcs"] = legacy
	world.enter_town("swordsman")
	world.menus.close()
	await wait.call(3.0)
	var town: Town = world.town
	print("TOWNTOUR map=%s layout=%s fps=%d draws=%d prims=%dk vram=%dMB" % [world.map.map_name, not town.layout.is_empty(), Engine.get_frames_per_second(), 
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), 
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, 
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576])
	var cells: = {"hero": town._cell("hero_cell"), "portal": town._cell("portal_cell"), "center": town._cell("center")}
	for n in town.npc_defs():
		cells[str(n.id)] = n.cell
	for k in cells:
		var c: Vector2i = cells[k]
		if not world.map.cell_walkable(c.x, c.y) or not town.inside(world.map.cell_center(c.x, c.y)):
			print("TOWNTOUR blocked %s %s" % [k, c])
	get_viewport().warp_mouse(Vector2(4, 700))
	await snap.call("0_start")
	var spots: Array = [[town._cell("hero_cell"), "1_gate"]]
	for n in town.npc_defs():
		if str(n.id) in ["kafra", "party", "star_smith", "refiner"]:
			spots.append([Vector2i(town._cell("center").x, n.cell.y - 4), "2_" + str(n.id)])
	spots.append([Vector2i(town._cell("center").x, int(town._cell("center").y) + 18), "3_end"])

	var ua: = OS.get_cmdline_user_args()
	if "--tour-at" in ua:
		spots.clear()
		for t in ua.slice(ua.find("--tour-at") + 1):
			if not "," in t:
				break
			spots.append([Vector2i(int(t.get_slice(",", 0)), int(t.get_slice(",", 1))), "at_" + t.replace(",", "_")])
	for k in spots:
		town.hero.position = town._at(k[0])
		world.place_camera(town.hero.position)
		await wait.call(1.2)
		await snap.call(str(k[1]))

	world.set_view_yaw(PI)
	for k in [[Vector2i(town._cell("center").x, int(town._cell("center").y) + 22), "4_back_end"], [town._cell("center"), "4_back_mid"]]:
		town.hero.position = town._at(k[0])
		world.place_camera(town.hero.position)
		await wait.call(1.2)
		await snap.call(str(k[1]))
	print("TOWNTOUR done")
	get_tree().quit()







func _horde_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	Save.set_setting("onboarded", true)


	for st in GameData.STAGES:
		Save.data.stages[st] = true
	if not Save.data.has("danger_best") or not Save.data.danger_best is Dictionary:
		Save.data["danger_best"] = {}
	Save.data.danger_best["niflheim"] = GameData.DANGER_HELL10

	var ua: = OS.get_cmdline_user_args()
	if "--horde-builds" in ua:
		var bl: Array = JSON.parse_string(FileAccess.get_file_as_string(ua[ua.find("--horde-builds") + 1]))
		if not Save.data.get("tower") is Dictionary:
			Save.data["tower"] = {"builds": [], "best": {}, "top": 20, "rewards": []}
		Save.data.tower["builds"] = []
		for i in int(ua[ua.find("--horde-builds") + 2]):
			Save.data.tower.builds.append(bl[0].snap)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	await wait.call(1.5)
	world.enter_town("mage")
	await wait.call(2.0)
	world.menus.show_teleporter("mage")
	await wait.call(0.6)
	await shot.call("1_nearq")
	HordeWindow_show("mage")
	await wait.call(0.8)
	await shot.call("2_window")

	world.menus.HordeWindow._sid2 = "glast"
	world.menus.HordeWindow._frenzy = 3
	world.menus.HordeWindow._bars = {"crowd": 2, "might": 4, "chaos": 1}
	HordeWindow_show("mage")
	await wait.call(0.6)
	await shot.call("2a_two_maps")
	world.menus.HordeWindow._tab = "board"
	HordeWindow_show("mage")
	await wait.call(4.0)
	await shot.call("2b_board")

	var rows: = []
	for i in 3:
		rows.append({"rank": i + 1, "name": ["Lucille", "Brandon", "Heisen"][i], "tag": "#AB1%d" % i, "class": ["mage", "archer", "acolyte"][i], "job": ["wizard", "hunter", "priest"][i], 
			"score": 90000 - i * 12000, "zeny": 70000 - i * 9000, "danger": 9 - i, "look": {"hmap": ["glast", "payon", "abbey"][i]}, "at": int(Time.get_unix_time_from_system()) - i * 86400})
	world.board._cache["all|" + GameData.HORDE_STAGE] = {"top": rows, "total": 57, "me": {"rank": 12, "score": 31234}, "_at": Time.get_ticks_msec()}
	HordeWindow_show("mage")
	await wait.call(1.0)
	await shot.call("2c_board_rows")
	world.menus.HordeWindow._tab = "cards"
	var sid: = "pay_cave"
	var e0: = {}
	for c in GameData.stage_cards(sid):
		e0[c] = Save.eternal(str(c))
	world.start_horde("mage", sid, 5)
	world.menus.auto_pick = true
	world.autopilot = true
	await wait.call(1.0)
	var p: Player = world.player
	p.max_hp = 1000000000.0
	p.hp = 1000000000.0
	print("HORDE start horde=%s stage=%s danger=%d map=%s (arena %s) music=%s walkable=%s" % [world.horde, world.stage_id, world.danger, 
		world.map.map_name, GameData.horde_arena(sid), world._music_track, world.map.is_walkable(p.position)])
	var mvps: = 0
	var elites: = 0
	var merged: = 0
	for t in 12:
		await wait.call(5.0)
		p.hp = p.max_hp
		for e in world.enemies:
			if is_instance_valid(e):
				if e.def.get("mvp", false) or e.def.has("boss"):
					mvps += 1
				if e.get("ferocious") == true:
					elites += 1
				if int(e.get("fused") if e.get("fused") != null else 1) > 1:
					merged += 1
	print("HORDE 60s time=%.0f kills=%d alive=%d copies_so_far=%d bosses_seen=%d elites_seen=%d merged_seen=%d raid=%s" % [world.time, world.kills, world.enemies.size(), 
		GameData.horde_copies(world.kills, world.danger), mvps, elites, merged, world.raid.state])
	await shot.call("3_run")

	world.kills = 60000
	world.time = GameData.HORDE_TIME - 1.0
	await wait.call(3.0)
	print("HORDE end running=%s won=%s" % [world.running, world.horde_won])
	var got: = 0
	for c in e0:
		got += Save.eternal(str(c)) - int(e0[c])
	print("HORDE eternal copies gained=%d (pay says %d) best=%d" % [got, GameData.horde_copies(world.kills, world.danger), int(Save.stat("horde_best_mage"))])
	await wait.call(1.0)
	await shot.call("4_end")
	get_tree().quit()






func _hordearenas_shot(a: Array) -> void :
	var dir: = str(a[0])
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	var sids: = []
	for x in a.slice(1):
		if str(x).begins_with("--"):
			break
		sids.append(str(x))
	if sids.is_empty():
		for arena in GameData.HORDE_ARENAS:
			for sid in GameData.HORDE_ARENA_OF:
				if GameData.HORDE_ARENA_OF[sid] == arena:
					sids.append(sid)
					break
	var cover: = {}
	for sid in GameData.HORDE_ARENA_OF:
		cover[GameData.HORDE_ARENA_OF[sid]] = true
	print("ARENA stages without an arena: %s  arenas unused: %s" % [GameData.STAGES.keys().filter( func(s): return s != GameData.TRAINING_STAGE and not GameData.HORDE_ARENA_OF.has(s)), 
		GameData.HORDE_ARENAS.keys().filter( func(x): return not cover.has(x))])
	for sid in sids:
		world.start_horde("wizard" if GameData.CLASSES.has("wizard") else "mage", sid, 5)
		world.menus.auto_pick = true
		world.autopilot = true
		await wait.call(1.0)
		var p: Player = world.player
		p.max_hp = 1000000000.0
		p.hp = 1000000000.0
		var start: = p.position
		for t in 6:
			await wait.call(2.0)
			p.hp = p.max_hp
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [dir, world.map.map_name, sid])
		print("ARENA %s map=%s start=%s walk=%s alive=%d kills=%d time=%.0f" % [sid, world.map.map_name, start, world.map.is_walkable(start), 
			world.enemies.size(), world.kills, world.time])
		world.autopilot = false
		world.running = false
	get_tree().quit()


func HordeWindow_show(cid: String) -> void :
	world.menus.HordeWindow.show(world.menus, cid)







func _cardstars_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	Save.data["card_stars"] = {}
	if not Save.data.has("eternal"):
		Save.data["eternal"] = {}
	Save.add_zeny(5000000000)
	var cid: = "willow_card"
	Save.data.cards[cid] = 1
	Save.data.eternal[cid] = 200
	var z0: = Save.zeny()
	var e0: = Save.eternal(cid)
	for s in 6:
		var p_def: = Player.profile_of("acolyte")
		print("CSTAR %s star=%d haste_mod_k=%.2f cost=%s" % [cid, Save.card_star(cid), GameData.card_star_mult(Save.card_star(cid)), Save.card_star_cost(cid)])
		var err: = Save.card_star_up(cid)
		if err != "":
			print("CSTAR up refused: %s" % err)
	print("CSTAR spent copies=%d zeny=%d (want %d / %d)" % [e0 - Save.eternal(cid), z0 - Save.zeny(), 3 + 8 + 15 + 30 + 60, 82000000])

	world.enter_town("acolyte")
	await wait.call(2.0)
	Save.data["equipped_cards"] = [cid]
	var prof: = Player.profile_of("acolyte")
	print("CSTAR profile stars=%s" % [prof.get("card_stars", {})])
	var it: = Equipment.make("silk_robe", 1)
	it["cards"] = [cid]
	print("CSTAR item_mods haste local=%.3f none=%.3f" % [float(Equipment.item_mods(it).get("haste", 0.0)), float(Equipment.item_mods(it, true, {}).get("haste", 0.0))])

	Save.data.card_stars["vadon_card"] = 5
	var pl: = Player.new()
	pl.card_stars = Save.card_stars()
	print("CSTAR card_k vadon=%.2f willow=%.2f poring=%.2f" % [pl.card_k("vadon_card"), pl.card_k(cid), pl.card_k("poring_card")])
	pl.free()


	var missing: = []
	for c in GameData.CARDS:
		var t: = GameData.card_tier(str(c))
		if t != "normal" and GameData.card_awaken_line(str(c)).is_empty():
			missing.append(c)
		if t == "normal" and not GameData.card_awaken_line(str(c)).is_empty():
			missing.append("normal:" + str(c))
	print("CSTAR awaken missing=%s eddga=%s golem=%s poring=%s" % [missing, GameData.card_awaken_text("eddga_card"), GameData.card_awaken_text("golem_card"), 
		GameData.card_awaken_line("poring_card")])
	Save.data.cards["fallen_bishop_card"] = 1
	Save.data["equipped_cards"] = ["fallen_bishop_card"]
	for st in [4, 5]:
		Save.data.card_stars["fallen_bishop_card"] = st
		var ph: = Player.new()
		ph.card_stars = Save.card_stars()
		print("CSTAR fallen_bishop star=%d awaken mods=%s fx=%s" % [st, GameData.card_awaken_mods("fallen_bishop_card", st), GameData.card_awaken_fx("eddga_card", st)])
		ph.free()
	var it2: = Equipment.make("silk_robe", 1)
	it2["cards"] = ["golden_bug_card"]
	print("CSTAR golden_bug socket mech at 5=%.3f at 0=%.3f" % [float(Equipment.item_mods(it2, true, {"golden_bug_card": 5}).get("grade_mech", 0.0)), 
		float(Equipment.item_mods(it2, true, {}).get("grade_mech", 0.0))])
	Save.data["equipped_cards"] = [cid]

	var cards: Array = GameData.stage_cards("payon")
	print("CSTAR payon cards=%s" % [cards])
	for t in [1, 3, 5]:
		for c in cards:
			Save.data.card_stars[c] = t
		print("CSTAR payon tier=%d meta move=%.3f album=%s" % [GameData.map_album_tier("payon", Save.card_stars()), float(GameData.meta_mods().get("move", 0.0)), GameData.map_album_mods(Save.card_stars())])
	for c in cards:
		Save.data.card_stars[c] = 2

	var menus: Menus = world.menus
	menus._album_tab = "maps"
	menus.show_album()
	await wait.call(1.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/maps_tab.png" % dir)
	Save.data.card_stars[cid] = 2
	menus._album_tab = "cards"
	menus.show_album()
	await wait.call(0.6)
	menus.show_card_view(cid)
	await wait.call(0.8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/card_view.png" % dir)
	menus.close_options()
	Save.data.cards["eddga_card"] = 1
	Save.data.card_stars["eddga_card"] = 5
	menus.show_card_view("eddga_card")
	await wait.call(0.8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/card_awake.png" % dir)
	menus.close_options()
	menus._album_filter = "eternal"
	menus.show_album()
	await wait.call(1.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/album.png" % dir)


	menus.close_options()
	var i: = 0
	for c in GameData.CARDS:
		Save.data.cards[c] = 1
		Save.data.eternal[c] = 40 + (i % 5) * 30
		Save.data.card_stars[c] = i % 4
		i += 1
	Save.data.cards["willow_card"] = 3
	var t0: = Time.get_ticks_usec()
	var plan: = Save.card_star_plan()
	print("CSTAR plan stars=%d cards=%d copies=%d zeny=%d in %.1f ms (storage %d)" % [int(plan.stars), int(plan.cards), int(plan.copies), int(plan.zeny), 
		(Time.get_ticks_usec() - t0) / 1000.0, Save.storage().size()])
	Save.data["zeny"] = 300000000
	plan = Save.card_star_plan()
	print("CSTAR plan@300M stars=%d cards=%d zeny=%d" % [int(plan.stars), int(plan.cards), int(plan.zeny)])
	menus._album_filter = "all"
	menus.show_album()
	await wait.call(1.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/album_all.png" % dir)
	var badges: = menus.find_children("*", "PanelContainer", true, false).filter( func(n): return n.get_parent() is VBoxContainer and n.get_parent().get_parent() is TextureRect and n.get_child_count() == 1 and n.get_child(0) is HBoxContainer)
	if not badges.is_empty():
		var bg: PanelContainer = badges[0]
		print("CSTAR badge size=%s min=%s labels=%s art=%s" % [bg.size, bg.get_combined_minimum_size(), bg.get_child(0).get_children().map( func(l): return [l.text, l.get_combined_minimum_size(), l.size]), bg.get_parent().get_parent().size])
	menus._card_stars_all_confirm()
	await wait.call(0.8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/up_all.png" % dir)
	if menus._options != null:
		for ch in menus._options.get_children():
			print("CSTAR win child %s pos=%s size=%s scale=%s vis=%s min=%s" % [ch.get_class(), ch.position, ch.size, ch.scale, ch.visible, ch.get_combined_minimum_size()])
	var z1: = Save.zeny()
	t0 = Time.get_ticks_usec()
	var done: = Save.card_star_up_all()
	print("CSTAR up_all stars=%d zeny spent=%d (plan %d) in %.1f ms, left plan=%d" % [int(done.get("stars", 0)), z1 - Save.zeny(), int(plan.zeny), 
		(Time.get_ticks_usec() - t0) / 1000.0, int(Save.card_star_plan().stars)])
	menus.close_options()
	menus._album_note = [tr("%d estrellas en %d cartas") % [int(done.stars), int(done.cards)], true]
	menus.show_album()
	await wait.call(1.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/album_after.png" % dir)
	menus.show_card_view("willow_card")
	await wait.call(0.8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/card_view2.png" % dir)
	menus.close_options()
	Save.data.card_stars["eddga_card"] = 3
	Save.data.eternal["eddga_card"] = 2
	Save.add_zeny(5000000000)
	menus.show_card_view("eddga_card")
	await wait.call(0.8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/card_view_mvp.png" % dir)
	get_tree().quit()






func _mapview_shot(a: Array) -> void :
	var dir: = str(a[0])
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	world.start_run("swordsman")
	world.menus.close()
	await wait.call(2.0)
	for mv in a.slice(1):
		var mname: = str(mv)
		if mname.begins_with("--"):
			break
		world._load_map(mname)
		await wait.call(3.0)
		var m: RoMap = world.map

		var vp: = SubViewport.new()
		var side: = maxi(m.width, m.height)
		vp.size = Vector2i(1024, 1024)
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(vp)
		var cam: = Camera3D.new()
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = float(side)
		cam.far = 600.0
		cam.position = Vector3(0, 250.0, 0)
		cam.rotation_degrees = Vector3(-90, 0, 0)
		var env: = Environment.new()
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.05, 0.05, 0.05)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.8, 0.8, 0.8)
		cam.environment = env
		vp.add_child(cam)
		cam.current = true
		for i in 4:
			await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_png("%s/%s_top.png" % [dir, mname])
		vp.queue_free()

		var walk: = 0
		for y in m.height:
			for x in m.width:
				if m.cell_walkable(x, y):
					walk += 1
		var shots: = 0
		for f in [Vector2(0.5, 0.5), Vector2(0.3, 0.35), Vector2(0.7, 0.65)]:
			var best: = Vector2i(-1, -1)
			var cx: = int(m.width * f.x)
			var cy: = int(m.height * f.y)
			for r in maxi(m.width, m.height):
				for dy in range( - r, r + 1):
					for dx in [ - r, r] if absi(dy) != r else range( - r, r + 1):
						if best.x < 0 and m.cell_walkable(cx + dx, cy + dy):
							best = Vector2i(cx + dx, cy + dy)
				if best.x >= 0:
					break
			if best.x < 0:
				continue
			shots += 1
			world.player.position = m.cell_center(best.x, best.y)
			world.place_camera(world.player.position)
			await wait.call(1.5)
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [dir, mname, shots])
		print("MAPVIEW %s %dx%d walkable=%d (%.0f%%) shots=%d" % [mname, m.width, m.height, walk, 100.0 * walk / maxf(1.0, m.width * m.height), shots])
	get_tree().quit()





func _townmap_shot(a: Array) -> void :
	var file: = str(a[0])
	var r: = [int(a[2]), int(a[3]), int(a[4]), int(a[5])]
	var px: = int(a[6]) if a.size() > 6 else 8
	await get_tree().create_timer(1.0, true, false, true).timeout
	world._load_map(str(a[1]))
	await get_tree().create_timer(2.0, true, false, true).timeout
	var vp: = SubViewport.new()
	vp.size = Vector2i((r[2] - r[0]) * px, (r[3] - r[1]) * px)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var cam: = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = float(r[3] - r[1])
	cam.far = 400.0
	var m: RoMap = world.map
	cam.position = Vector3((r[0] + r[2]) * 0.5 - m.width * 0.5, 150.0, m.height * 0.5 - (r[1] + r[3]) * 0.5)
	cam.rotation_degrees = Vector3(-90, 0, 0)
	var env: = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.05, 0.05)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.8, 0.8, 0.8)
	cam.environment = env
	vp.add_child(cam)
	cam.current = true
	for i in 4:
		await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(file)
	print("TOWNMAP %s %s" % [file, vp.size])
	get_tree().quit()





func _markpool_shot(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	world.start_run("swordsman")
	world.menus.close()
	await wait.call(1.5)
	var p: Player = world.player
	var at: = p.position + Vector3(2.0, 0, 0.5)
	for i in 10:
		var e: Enemy = world.spawn_enemy("poring", at + Vector3(cos(i * 0.63), 0, sin(i * 0.63)) * (0.6 + 0.35 * (i % 3)), true)
		if e != null:
			e.brain = null
			e.max_hp = 1000000000000.0
			e.hp = 1000000000000.0
	await wait.call(0.5)
	world.hell_late._mark_burst_look(at)
	await wait.call(1.5)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/pool.png" % dir)
	get_tree().quit()





func _bashnum_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	Save.set_setting("damage_numbers", "all")
	world.set_stage("payon")
	world.danger = 5
	world.start_run("swordsman")
	world.menus.close()
	await wait.call(1.0)
	var p: Player = world.player
	p.skills["bash"] = {"level": 10, "cd": 0.0}
	p.recompute()
	var foes: = []
	for i in 12:
		var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(1.2 + (i % 3) * 0.5, 0, -1.5 + (i / 3) * 1.0), true)
		if e != null:
			e.brain = null
			e.max_hp = 1000000000.0
			e.hp = 1000000000.0
			foes.append(e)
	await wait.call(0.3)
	for k in 3:
		world.menus.close()
		get_tree().paused = false
		var before: int = world._live_numbers.size()
		Skills.cast(world, p, "bash", 10)
		await wait.call(0.25)
		print("BASHNUM cast %d foes=%d live_before=%d live_after=%d hit=%d" % [k, foes.size(), before, world._live_numbers.size(), foes.filter( func(e): return e.hp < e.max_hp).size()])
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/bash_%d.png" % [dir, k])
		await wait.call(0.6)
	get_tree().quit()





func _hordehud_shot(dir: String, on_map: = false) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	for st in GameData.STAGES:
		Save.data.stages[st] = true
	GameData.set_meta("tour_god", true)

	var uargs: = OS.get_cmdline_user_args()
	if on_map:
		world.set_stage("payon")
		world.danger = 5
		world.start_run("mage")


	elif "--build" in uargs:
		var list: Array = JSON.parse_string(FileAccess.get_file_as_string(uargs[uargs.find("--build") + 1]))
		Save.data.tower.builds = [list[0].snap]
		Save.data["danger_best"] = {"niflheim": GameData.DANGER_HELL10}
		world.start_horde_build(0, "niflheim", {"crowd": 1, "might": 1, "chaos": 1}, 1)
		print("HORDEBUILD horde=%s class=%s lv=%d level=%d builds=%d" % [world.horde, world.player.class_id, world.player.level, world.horde_level(), Save.tower_builds().size()])
	else:
		world.start_horde("mage", "niflheim", 7, 3)
	world.menus.auto_pick = true
	await wait.call(3.0)
	world.menus.close()
	for id in ["bubble_gum", "berserk_potion", "siegfried_token"]:
		world.use_power(id)
		world.player.powers[id] = 60.0
	var a = world.arcade
	if a != null:
		a._next_in = 2.6

	world.hud.log_line("card_slot", tr("Poring Card"), Color(1, 1, 0.3), tr("Nueva"))
	world.hud.log_line("", tr("¡Tesoro!"), Color(1.0, 0.85, 0.3), tr("+%s zeny  ·  racha x%s") % ["48,200", "2.3"])
	world.hud.log_line("elunium", tr("+2 Elunium") + "  ·  " + tr("tienes %d") % 148, Color(0.6, 0.75, 1.0))
	await wait.call(1.2)
	world.menus.close()
	get_tree().paused = false
	await wait.call(0.3)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/hud.png" % dir)
	get_tree().quit()






func _killcost_test(rest: Array) -> void :
	var opt: = func(k: String, dflt: float) -> float: return float(rest[rest.find(k) + 1]) if rest.has(k) else dflt
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	for st in GameData.STAGES:
		Save.data.stages[st] = true
	if rest.has("horde"):
		world.start_horde("mage", "niflheim", 7, 0)
	else:
		world.set_stage("niflheim")
		world.danger = 7
		world.start_run("mage")
	world.menus.auto_pick = true
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	var n: = int(opt.call("n", 300.0))
	for r in int(opt.call("rounds", 4.0)):
		var foes: Array = []
		for i in n:
			var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(3.0 + (i % 20) * 0.3, 0, -3.0 + (i / 20) * 0.4), true)
			if e != null:
				foes.append(e)
		await get_tree().create_timer(0.5, true, false, true).timeout
		world.menus.close()
		get_tree().paused = false
		var t0: = Time.get_ticks_usec()
		for e in foes:
			if is_instance_valid(e) and not e.dead:
				e.last_hit_by = p
				world._kill(e)
		var kill_ms: = (Time.get_ticks_usec() - t0) / 1000.0
		var f0: = Engine.get_process_frames()
		var w0: = Time.get_ticks_usec()
		var worst: = 0.0
		var last: = w0
		while Time.get_ticks_usec() - w0 < 2000000:
			await get_tree().process_frame
			world.menus.close()
			get_tree().paused = false
			var now: = Time.get_ticks_usec()
			worst = maxf(worst, (now - last) / 1000.0)
			last = now
		var frames: = Engine.get_process_frames() - f0
		print("KILLCOST %s n=%d kill=%.1fms (%.3f ms/kill) after: %d frames in 2 s (%.1f ms avg, worst %.1f) pickups=%d fx=%d enemies=%d" % ["horde" if world.horde else "map", foes.size(), kill_ms, 
			kill_ms / maxf(1.0, foes.size()), frames, 2000.0 / maxf(1.0, frames), worst, world.pickups.size(), world.fx_root.get_child_count(), world.enemies.size()])
	get_tree().quit()





func _tetra_shot(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	world.start_run("mage")
	world.menus.close()
	await wait.call(1.0)
	var p: Player = world.player
	p.level = 120
	p.job_change(0)
	p.equipment.slots.weapon = Equipment.make("wizardy_staff", 0)
	p.recompute()
	print("TETRA job=%s combo=%s staff=%s" % [p.job2.get("id", ""), p.combo_on(), p.effects.has("lg_tetra")])
	var at: = p.position + Vector3(2.5, 0, 0.5)
	for i in 12:
		var e: Enemy = world.spawn_enemy("poring", at + Vector3(cos(i * 0.52), 0, sin(i * 0.52)) * (0.5 + 0.4 * (i % 3)), true)
		if e != null:
			e.brain = null
			e.max_hp = 1000000000000.0
			e.hp = 1000000000000.0
	await wait.call(0.5)
	world.meter.clear()
	for kind in ["vapor", "conduct", "blaze", "lava"]:
		Legends.tetra_note(world, p, kind, at, 1000.0)
	for i in 16:
		await wait.call(0.2)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/tetra_%d.png" % [dir, i])
	print("TETRA dmg=%s hits=%s ready_in=%.1f" % [str((world.meter.get("lg_tetra", {}) as Dictionary).get("dmg", 0)), str((world.meter.get("lg_tetra", {}) as Dictionary).get("hits", 0)), 
		p.lg_tetra_ready - World.game_ms() / 1000.0])

	Legends.tetra_note(world, p, "mud", at, 1000.0)
	print("TETRA after kinds=%d" % p.lg_tetra.size())
	get_tree().quit()





func _elemprocs_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.auto_pick = true
	world.start_run("thief")
	var p: Player = world.player
	p.level = 90
	p.job_change(1)
	p.reborn = true
	p.profile["plagiarism"] = ["meteor_storm", "storm_gust", "lord_of_vermilion"]
	p.skills["gangster_paradise"] = {"level": 5, "cd": 0.5}
	p.skills["preserve"] = {"level": 5, "cd": 0.5}
	p.pacts = ["elements"]
	p.max_hp = 1000000000000.0
	p.hp = 1000000000000.0
	p.recompute()
	for st in [{}, {"dex": 520, "luk": 74, "str": 42, "int": 41, "agi": 56, "vit": 73}]:
		for k in st:
			p.stats[k] = st[k]
		p.recompute()
		print("ELEM stats=%s dmg_mult=%.2f combo_mult=%.2f proc_ms=%.2f proc_lov=%.2f skill_ms=%.2f" % [str(st), p.dmg_mult, p.skill_mult_for("wiz_combo"), p.own_proc_mult(false, "meteor_storm"), p.own_proc_mult(false, "lord_of_vermilion"), p.skill_mult_for("meteor_storm")])
	if "--elemprocs-mults" in OS.get_cmdline_user_args():
		get_tree().quit()
		return
	print("ELEM job=%s combo=%s combo_dmg=%.2f" % [p.job2.get("id", ""), p.combo_on(), float(p.effects.get("combo_dmg", 0.0))])
	for pact in [true, true, false, false]:
		p.pacts = ["elements"] if pact else []
		p.recompute()
		seed(1234)
		world.meter.clear()
		var foes: Array = []
		for k in 30:
			var e: Enemy = world.spawn_enemy("high_orc", p.position + Vector3(2.0 + k % 3, 0, 0).rotated(Vector3.UP, k * 0.7), false)
			e.max_hp = 1e+15
			e.hp = 1e+15
			foes.append(e)
		for i in 1500:
			p.max_hp = 1000000000000.0
			p.hp = 1000000000000.0
			p.on_basic_hit(world, foes[i % foes.size()])
			await get_tree().process_frame
		await get_tree().create_timer(1.0, true, false, true).timeout
		var rows: Array = world.meter_sorted()
		var tot: = 0.0
		var combo: = 0.0
		for r in rows:
			tot += float(r.dmg)
			if str(r.tag).contains("wiz_combo"):
				combo += float(r.dmg)
		print("ELEM pact=%s total=%s combo=%s share=%.2f meter=%s" % [pact, String.num_scientific(tot), String.num_scientific(combo), combo / maxf(1.0, tot), str(rows.slice(0, 6).map( func(r): return "%s:%s" % [r.tag, String.num_scientific(float(r.dmg))]))])
		for e in foes:
			if is_instance_valid(e) and not e.dead:
				world.banish_enemy(e)
		await get_tree().create_timer(0.5, true, false, true).timeout
	get_tree().quit()




func _procrogue_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.auto_pick = true
	world.start_run("thief")
	var p: Player = world.player
	p.level = 60
	p.job_change(1)
	p.reborn = true
	p.profile["plagiarism"] = ["meteor_storm", "fire_bolt", "heal"]
	p.skills["gangster_paradise"] = {"level": 5, "cd": 0.5}
	p.skills["preserve"] = {"level": 5, "cd": 0.5}
	p.skills["intimidate"] = {"level": 5, "cd": 0.5}
	p.recompute()
	print("ROGUE job=%s pool=%s proc=%.2f hit=%.2f plag=%.2f" % [p.job2.get("id", ""), p.passive_pool(), float(p.effects.get("proc_chance", 0.0)), float(p.effects.get("hit_proc", 0.0)), float(p.effects.get("plag_proc", 0.0))])
	var foe: Enemy = world.spawn_enemy("baphomet", p.position + Vector3(2, 0, 0), true)
	foe.max_hp = 1000000000.0
	foe.hp = 1000000000.0
	await get_tree().create_timer(0.2, true, false, true).timeout
	for i in 300:
		p.on_basic_hit(world, foe)
		await get_tree().process_frame
	print("ROGUE meter=%s" % str(world.meter_sorted().map( func(r): return "%s:%d" % [r.tag, roundi(float(r.dmg))])))
	get_tree().quit()






func _preserve_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.auto_pick = true
	world.start_run("thief")
	var p: Player = world.player
	p.level = 60
	p.reborn = true
	p.job_change(1)
	p.profile["plagiarism"] = ["increase_agi", "adrenaline_rush", "sonic_blow"]
	for id in ["increase_agi", "adrenaline_rush", "preserve", "gangster_paradise", "sonic_blow"]:
		p.skills[id] = {"level": 10 if id in ["preserve", "increase_agi", "adrenaline_rush"] else 5, "cd": 0.5}
	p.stats["dex"] = 200
	p.max_hp = 1000000000.0
	p.hp = 1000000000.0
	p.recompute()
	var foe: Enemy = world.spawn_enemy("baphomet", p.position + Vector3(2, 0, 0), true)
	foe.max_hp = 1000000000000.0
	foe.hp = 1000000000000.0
	for k in 12:
		world.spawn_enemy("poring", p.position + Vector3(3, 0, 0).rotated(Vector3.UP, k * 0.5), false)
	for str_pts in [0, 600]:
		p.stats["str"] = str_pts
		p.recompute()
		print("PRESERVE job=%s str=%d basic_mult=%.2f move=%.2f aspd=%.3f delay=%.4f plag=%.2f" % [p.job2.get("id", ""), str_pts, p.basic_mult, p.move_speed, p.aspd_bonus, p.attack_delay(), float(p.effects.get("plag_proc", 0.0))])
		var lo: = [p.move_speed, p.aspd_bonus]
		var hi: = [p.move_speed, p.aspd_bonus]
		for t in 16:
			for i in 30:
				p.on_basic_hit(world, foe)
				await get_tree().process_frame
				lo = [minf(lo[0], p.move_speed), minf(lo[1], p.aspd_bonus)]
				hi = [maxf(hi[0], p.move_speed), maxf(hi[1], p.aspd_bonus)]
			p.max_hp = 1000000000.0
			p.hp = 1000000000.0
			print("PRESERVE  t=%d move=%.3f aspd=%.3f powers=%s" % [t, p.move_speed, p.aspd_bonus, str(p.powers.keys())])
		print("PRESERVE range str=%d move %.3f..%.3f aspd %.3f..%.3f" % [str_pts, lo[0], hi[0], lo[1], hi[1]])
	print("PRESERVE meter=%s" % str(world.meter_sorted().map( func(r): return "%s:%d" % [r.tag, roundi(float(r.dmg))])))
	get_tree().quit()




func _itempane_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.auto_pick = true
	world.start_run("swordsman")
	world.player.equipment.slots.weapon = Equipment.make("sucsamad", 0)
	world.player.recompute()
	for loc in ["es", "en"]:
		TranslationServer.set_locale(loc)
		world.menus.show_equipment("weapon")
		await get_tree().create_timer(0.6, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/pane_%s.png" % [dir, loc])
	get_tree().quit()





func _taunt_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.auto_pick = true
	world.start_run("swordsman")
	var p: Player = world.player
	p.level = 60
	p.job_change(1)
	p.equipment.slots.shield = Equipment.make("guard", 0)
	p.skills["shield_mastery"] = {"level": 5, "cd": 0.5}
	p.recompute()
	print("TAUNT job=%s hp=%.0f armor=%.1f block=%.2f heal=%.3f pool=%s" % [p.job2.get("id", ""), p.max_hp, p.armor, p.block_chance(), float(p.effects.get("block_heal", 0.0)), p.skill_pool()])
	print("TAUNT evolutions ", GameData.EVOLUTIONS.provoke, GameData.EVOLUTIONS.gospel, GameData.EVOLUTIONS.martyrs_reckoning, GameData.EVOLUTIONS.magnum_break)
	var boss: Enemy = world.spawn_enemy("baphomet", p.position + Vector3(3, 0, 0), true)
	var mob: Enemy = world.spawn_enemy("willow", p.position + Vector3(-2, 0, 1), true)
	await get_tree().create_timer(0.2, true, false, true).timeout
	print("TAUNT cast %s boss=%.1f mob=%.1f armor=%.1f" % [Skills.cast(world, p, "provoke", 5, "provoke"), boss.taunt_until - world.clock, mob.taunt_until - world.clock, p.armor])
	world.raid.boss = boss
	print("TAUNT raid target ok=%s morroc ok=%s" % [world.raid._target() == p, true])
	world.raid.boss = null
	await get_tree().create_timer(0.3, true, false, true).timeout
	var before: = boss.taunt_until
	print("TAUNT evolved %s hp0=%.0f" % [Skills.cast(world, p, "provoke_x", 1, "provoke_x"), boss.hp])
	print("TAUNT evolved vuln=%.2f pulse=%.1f armor=%.1f" % [boss.taunt_vuln, float(p.provoke.pulse), p.armor])
	for id in ["holy_cross_x", "grand_cross_x", "gospel_x", "martyrs_reckoning_x"]:
		print("TAUNT %s -> %s" % [id, Skills.cast(world, p, id, 1, id)])
	await get_tree().create_timer(2.2, true, false, true).timeout
	print("TAUNT metrics bytes=%d" % JSON.stringify(world.board.metrics_of(world, false, {}, {})).length())
	print("TAUNT pulse renewed=%s vuln=%.2f power=%s martyr=%.3f" % [boss.taunt_until > before, boss.taunt_vuln, p.powers.has("provoke_x"), p.martyr_pct])
	get_tree().quit()




func _karmabar_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("swordsman")
	for k in [0.0, -0.5, 0.5, -1.0, 1.0]:
		world.karma.value = roundi(k * GameData.KARMA_MAX)
		if k == 0.0:
			var at: Vector3 = world.player.position + Vector3(0, 0, -3.5)
			world.raid._spawn_kportal(at, "dark")
			await get_tree().create_timer(0.5, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/portal_dark.png" % dir)
			world.raid._spawn_kportal(at, "light")
			await get_tree().create_timer(0.5, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/portal_light.png" % dir)
			world.raid._clear_kportal()
			print("KARMATIP\n", Karma.Bar.new()._tip(0, ""))
		await get_tree().create_timer(0.3, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/karma_%d.png" % [dir, roundi(k * 100.0)])
	get_tree().quit()





func _sinhands_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var seen: = {}
	for pair in GameData.plagiarism_pairs():
		if seen.has(pair[1]):
			print("SIN repeated skill ", pair[1], " ", seen[pair[1]], " ", pair[0])
		seen[pair[1]] = pair[0]
	print("SIN skills=%d" % seen.size())
	world.start_run("thief")
	var p: Player = world.player
	p.level = 40
	p.job_change(0)
	var eq: Equipment = p.equipment
	for pair in [["blade", ""], ["axe", ""], ["knife", "knife"], ["blade", "blade"], ["knife", "blade"], ["axe", "knife"], ["blade", "axe"], ["axe", "axe"], ["katar", ""]]:
		eq.slots.weapon = Equipment.make(pair[0], 0)
		eq.slots.shield = null
		if pair[1] != "":
			eq.bag.append(Equipment.make(pair[1], 0))
			eq.equip_from_bag(eq.bag.size() - 1, "shield")
		p.recompute()
		p._build_visual()
		print("SIN %s+%s -> %s left=%s" % [pair[0], pair[1], p.weapon_view()[0], eq.offhand().get("id", "")])
		await get_tree().create_timer(0.1, true, false, true).timeout
		p.play_attack(Vector3(1, 0, 0.4).normalized())
		for f in 4:
			await get_tree().create_timer(0.07, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/hand_%s_%s_%d.png" % [dir, pair[0], pair[1], f])
	eq.bag.append(Equipment.make("guard", 0))
	print("SIN shield with katar wearable=%s" % eq.can_wear(eq.bag[-1]))
	eq.slots.weapon = Equipment.make("knife", 0)
	eq.equip_from_bag(eq.bag.size() - 1, "")
	p.recompute()
	p._build_visual()
	print("SIN shield=%s view=%s" % [eq.slots.shield.get("id", "") if eq.slots.shield != null else "", p.shield_view()])
	await get_tree().create_timer(0.1, true, false, true).timeout
	p.play_attack(Vector3(1, 0, 0.4).normalized())
	await get_tree().create_timer(0.12, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/hand_shield.png" % dir)
	eq.slots.weapon = Equipment.make("katar", 0)
	eq.slots.shield = null
	eq.bag.append(Equipment.make("assassin_dagger", 0))
	eq.equip_from_bag(eq.bag.size() - 1, "weapon")
	print("SIN left-only right=%s left=%s" % [eq.slots.weapon, eq.offhand().get("id", "")])
	eq.slots.shield = null
	eq.slots.weapon = Equipment.make("assassin_dagger", 0)
	p.recompute()
	print("SIN old save right=%s left=%s" % [eq.slots.weapon, eq.offhand().get("id", "")])
	world.abandon_run()
	world.start_run("thief")
	p = world.player
	p.level = 40
	p.job_change(1)
	print("SIN job ", p.job2.get("id", ""))
	world.menus.auto_pick = true
	for id in ["freezing_spear", "charge_attack", "gravitation_field", "cross_slash", "sightrasher", "spear_boomerang"]:
		for k in 4:
			world.spawn_enemy("willow", p.position + Vector3(1.5 + k, 0, 1.0 - k), true)
		await get_tree().create_timer(0.2, true, false, true).timeout
		print("SIN cast %s -> %s" % [id, Skills.cast(world, p, id, 5, id)])
		await get_tree().create_timer(0.3, true, false, true).timeout
	world.hud.stolen_skill("spear_boomerang", "randgris_fallen")
	for i in 3:
		await get_tree().create_timer(0.1 if i == 0 else 0.4, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/stolen_%d.png" % [dir, i])
	get_tree().quit()






func _touchsell_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("tour_god", true)
	world.start_run("swordsman")
	await get_tree().create_timer(1.5, true, false, true).timeout
	var eq: Equipment = world.player.equipment
	for id in ["blade", "cotton_shirt", "boots"]:
		eq.bag.append(Equipment.make(id, 1))
	world.menus.show_inventory(-1)
	await get_tree().create_timer(0.4, true, false, true).timeout
	var cells: = world.menus.find_children("*", "Button", true, false).filter( func(b): return (b as Button).icon != null and b.get_signal_connection_list("gui_input").size() > 0)
	print("TOUCHSELL touch=%s bag=%d cells=%d" % [Menus.touch_ui(), eq.bag.size(), cells.size()])
	var tap: = InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = false
	cells[0].gui_input.emit(tap)
	await get_tree().create_timer(0.4, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/tap.png" % dir)
	cells = world.menus.find_children("*", "Button", true, false).filter( func(b): return (b as Button).icon != null and b.get_signal_connection_list("gui_input").size() > 0)
	var hold: = InputEventMouseButton.new()
	hold.button_index = MOUSE_BUTTON_RIGHT
	hold.pressed = true
	var z0: = world.run_zeny
	cells[0].gui_input.emit(hold)
	await get_tree().create_timer(0.3, true, false, true).timeout
	print("TOUCHSELL after long press bag=%d (want 3, nothing sold) zeny+%d card=%s" % [eq.bag.size(), world.run_zeny - z0, world.menus._hover_card != null and is_instance_valid(world.menus._hover_card)])
	get_tree().quit()






func _muramasa_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("tour_god", true)
	world.start_run("swordsman")
	await get_tree().create_timer(1.5, true, false, true).timeout
	if world.menus.mode() != "closed":
		world.menus.close()
		get_tree().paused = false
	var p: = world.player
	p.level = 20
	world.do_job_change(0, true)
	await get_tree().create_timer(0.3, true, false, true).timeout
	p.skills.clear()
	p.skills["parrying"] = {"level": 5, "cd": 0.0}
	for with in [false, true]:
		p.equipment.slots["weapon"] = Equipment.make("muramasa" if with else "two_handed_sword", 0)
		p.equipment.slots["shield"] = null
		p.recompute()
		p.set_meta("lk_edge", 0)
		p.set_meta("lk_parries", 0)
		world.reset_meter()
		var row: Array = []
		for i in 6:
			var en: Enemy = world.spawn_enemy("poring", p.position + Vector3(1.5 + i * 1.2, 0, 0), true)
			en.max_hp = 1e+15
			en.hp = 1e+15
			row.append(en)
		await get_tree().create_timer(0.3, false).timeout
		var rip: = 0
		for k in 12:
			var before: = int(p.get_meta("lk_parries", 0))
			Player.LORD_KNIGHT._parried(world, p, row[0] if is_instance_valid(row[0]) else null, false, false)
			if int(p.get_meta("lk_parries", 0)) < before + 1:
				rip += 1
			if with and k == 3:
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/cut.png" % dir)
		var cut: Dictionary = world.meter.get("lg_muramasa", {})
		var par: Dictionary = world.meter.get("parrying", {})
		print("MURAMASA %s: parry=%.2f filo=%d ripostes=%d riposte_dmg=%s cut_hits=%d cut_dmg=%s max_hp=%.0f" % ["Muramasa" if with else "Two-Handed Sword", 
			Player.LORD_KNIGHT.parry_chance(p, null, false), Player.LORD_KNIGHT.edge(p), rip, DamageMeter.short(float(par.get("dmg", 0.0))), 
			int(cut.get("hits", 0)), DamageMeter.short(float(cut.get("dmg", 0.0))), p.max_hp])
		for e in world.enemies.duplicate():
			if is_instance_valid(e):
				world.banish_enemy(e)
		await get_tree().create_timer(0.3, false).timeout
	get_tree().quit()






func _lkgospel_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("tour_god", true)
	world.start_run("swordsman")
	await get_tree().create_timer(1.5, true, false, true).timeout
	if world.menus.mode() != "closed":
		world.menus.close()
		get_tree().paused = false
	var p: = world.player
	p.level = 20
	world.do_job_change(0, true)
	await get_tree().create_timer(0.3, true, false, true).timeout
	p.skills.clear()
	for id in ["spiral_pierce", "bowling_bash", "spear_mastery", "aura_blade"]:
		p.skills[id] = {"level": 5, "cd": 99.0}
	var lance: = Equipment.make("gigantic_lance", 2)
	lance["refine"] = 10
	p.equipment.slots["weapon"] = lance
	p.equipment.slots["shield"] = null
	p.recompute()
	print("LKGOSPEL job=%s two_handed lance=%s katz=%s kinds=%s/%s" % [p.job_name(), GameData.two_handed("gigantic_lance"), GameData.two_handed("katzbalger"), 
		GameData.weapon_kind("gigantic_lance"), GameData.weapon_kind("katzbalger")])

	var fits: = func() -> String: return "spear_mastery=%s berserk=%s parrying=%s th_mastery=%s" % [p.has_needs("spear_mastery"), p.has_needs("lk_berserk"), p.has_needs("parrying"), p.has_needs("two_hand_mastery")]
	print("LKGOSPEL offers gigantic_lance %s" % fits.call())
	p.equipment.slots["weapon"] = Equipment.make("katzbalger", 2)
	print("LKGOSPEL offers katzbalger %s" % fits.call())
	p.equipment.slots["weapon"] = Equipment.make("partizan", 2)
	print("LKGOSPEL offers partizan %s" % fits.call())
	p.equipment.slots["weapon"] = lance
	print("LKGOSPEL spiral_power=%.2f (want (1+0.06x10)x1.5=2.40) refine=%d spiral_dmg=%.2f" % [p.spiral_power(), p.weapon_refine(), float(p.effects.get("spiral_dmg", 0.0))])
	var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(3, 0, 0), true)
	print("LKGOSPEL no stacks: spiral x%.3f bash x%.3f" % [World.JobEngines.mult(world, p, e, "spiral_pierce", "skill"), World.JobEngines.mult(world, p, e, "bowling_bash", "skill")])
	p.set_meta("lk_spear", 5)
	p.set_meta("lk_spear_at", world.clock)
	print("LKGOSPEL 5 stacks: spiral x%.3f bash x%.3f conc=%.3f aura=%.2f" % [World.JobEngines.mult(world, p, e, "spiral_pierce", "skill"), World.JobEngines.mult(world, p, e, "bowling_bash", "skill"), 
		float(p.effects.get("spear_conc", 0.0)), float(p.effects.get("aura_blade", 0.0))])
	GameData.remove_meta("tour_god")
	p.armor = 0.0
	p.dodge = 0.0
	var hp0: = p.max_hp
	p.hp = hp0
	p._invuln = 0.0
	p.take_damage(100.0, world, e)
	var with_stacks: = hp0 - p.hp
	p.set_meta("lk_spear", 0)
	p.hp = hp0
	p._invuln = 0.0
	p.take_damage(100.0, world, e)
	print("LKGOSPEL taken 100 -> with 5 stacks %.1f, without %.1f (want x1.15)" % [with_stacks, hp0 - p.hp])
	get_tree().quit()






func _jobtabs_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var cid: = "acolyte"
	Save.set_upgrade_level("fly_wing", 5)
	Menus._split_pick_paths(cid)
	var secs: Array = Menus.RunPrefs.sections(cid)
	var path_keys: Array = []
	for sec in secs.slice(2):
		path_keys.append(sec[1])
	print("JOBTABS paths=%d keys0=%d keys1=%d" % [GameData.job_paths(cid).size(), (path_keys[0] as Array).size(), (path_keys[1] as Array).size()])
	var b0: String = path_keys[0][0]
	var b1: String = path_keys[1][0]
	Menus.RunPrefs._store("run_bans", "%s@0" % cid, ["stat:luk", b0])
	Menus.RunPrefs._store("run_bans", "%s@1" % cid, ["stat:luk", b1])
	Menus.RunPrefs._store("run_favs", "%s@1" % cid, [b1.substr(6)])
	Menus._set_pick_path(cid, "target", 0)
	print("JOBTABS saved0=%s saved1=%s target=%s" % [str(Player.saved_bans(cid, 0)), str(Player.saved_bans(cid, 1)), str(Player.saved_bans(cid))])

	Menus._set_pick_path(cid, "target", 1)
	world.menus.show_pick_order(cid)
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/1_priority.png" % dir)


	var water: Texture2D = world.menus._item_icon("fly_wing")
	var bans_btn: Array = world.menus.find_children("*", "Button", true, false).filter( func(b): return (b as Button).icon == water)
	var hl: Button = bans_btn[5]
	var pk: = Player.pick_key(cid, 1)
	var limits: Dictionary = Menus._class_setting("pick_limits", pk, {})
	limits["holy_light"] = 5
	Menus._set_class_setting("pick_limits", pk, limits)
	for k in 3:
		hl.pressed.emit()
		print("JOBTABS click %d: cap=%s start=%s" % [k + 1, (Menus._class_setting("pick_bans", pk, []) as Array).has("holy_light"), 
			(Menus._class_setting("run_bans", pk, []) as Array).has("skill:holy_light")])
	world.menus.close()
	world.menus.close()
	Menus._set_pick_path(cid, "target", 0)

	Menus.RunPrefs.open(world.menus, cid, false, Callable(), 1)
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/2_runprefs.png" % dir)
	world.menus.close()

	world.start_run(cid)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var p: = world.player
	print("JOBTABS start banished=%s banishes=%d" % [str(p.banished), p.banishes])
	p.level = 20
	world.do_job_change(1, true)
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("JOBTABS after job change path=%d banished=%s banishes=%d favs=%s" % [p.job_path, str(p.banished), p.banishes, str(p.run_favs)])
	get_tree().quit()







func _kickcast_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.menus._start_training("taekwon")
	await get_tree().create_timer(2.5, true, false, true).timeout
	if world.menus.mode() != "closed":
		world.menus.close()
		get_tree().paused = false
	var p: = world.player
	world.training_levels_now(30)
	for k in p.skills.keys():
		p.skills.erase(k)
	p.skills["tornado_kick_x"] = {"level": 10, "cd": 0.0}
	p.skills["kihop"] = {"level": 30, "cd": 0.0}
	p.recompute()
	var rolls: = {}
	for i in 4000:
		var k: = p._roll_stance(false)
		rolls[k] = int(rolls.get(k, 0)) + 1
	print("KICKCAST rolls=%s stance_fx=%.2f over=%.2f" % [str(rolls), float(p.effects.get("stance", 0.0)), p.stance_over("tornado_kick_x")])
	for dc in [0.0, 1.0]:
		world.training_clear()
		world.reset_meter()
		world.training_dummies(1, true)
		p.effects["double_cast"] = dc
		await get_tree().create_timer(6.0, false).timeout
		var m: Dictionary = world.meter.get("tornado_kick_x", {})
		print("KICKCAST double_cast=%.1f now=%.2f tornado hits=%d dmg=%s" % [dc, p.double_cast_chance("tornado_kick_x"), int(m.get("hits", 0)), DamageMeter.short(float(m.get("dmg", 0.0)))])
	get_tree().quit()






func _cspad_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var pad: Node = world.get_meta("gamepad")
	pad.set("test_pad", true)
	(pad.get("hints") as Node).set_pad(true, "Steam Deck")
	var press: = func(b: int) -> void :
		for on in [true, false]:
			var e: = InputEventJoypadButton.new()
			e.button_index = b
			e.pressed = on
			Input.parse_input_event(e)
			await get_tree().process_frame
			await get_tree().process_frame
		await get_tree().create_timer(0.2, true, false, true).timeout
	var cs: Node = null
	world.menus.show_class_select()
	await get_tree().create_timer(1.0, true, false, true).timeout
	for c in world.menus.find_children("*", "RoCharSelect", true, false):
		cs = c
	var where: = func() -> String:
		var c = pad.get("_nav_last")
		if c == null or not is_instance_valid(c):
			return "<none>"
		var hits: Array = cs.get("_slot_hits")
		if hits.has(c):
			return "slot %d" % hits.find(c)
		return "%s %s" % [c.get_class(), str(c.get("text")) if c is Button else ""]
	print("CSPAD start selected=%d (%s)" % [cs.selected, RoCharSelect.last_id])
	for b in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_RIGHT]:
		await press.call(b)
		print("CSPAD dpad %d -> on %s, selected=%d" % [b, where.call(), cs.selected])

	var hits: Array = cs.get("_slot_hits")
	var other: int = (int(cs.selected) + 1) % 3
	pad.call("_go_to", hits[other])
	await get_tree().create_timer(0.3, true, false, true).timeout
	var was: int = cs.selected
	await press.call(JOY_BUTTON_A)
	print("CSPAD A on slot %d: selected %d -> %d, mode=%s" % [other, was, cs.selected, world.menus.mode()])
	await get_tree().create_timer(0.3, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir + "/1_slot.png")
	for b in [JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_LEFT_SHOULDER]:
		was = cs.selected
		await press.call(b)
		print("CSPAD %s: selected %d -> %d (%s), on %s" % ["RB" if b == JOY_BUTTON_RIGHT_SHOULDER else "LB", was, cs.selected, RoCharSelect.last_id, where.call()])
	await get_tree().create_timer(0.3, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir + "/2_shoulders.png")
	print("CSPAD end mode=%s" % world.menus.mode())
	get_tree().quit()






func _bmpad_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var pad: Node = world.get_meta("gamepad")
	pad.set("test_pad", true)
	(pad.get("hints") as Node).set_pad(true, "Steam Deck")
	var press: = func(b: int) -> void :
		for on in [true, false]:
			var e: = InputEventJoypadButton.new()
			e.button_index = b
			e.pressed = on
			Input.parse_input_event(e)
			await get_tree().process_frame
			await get_tree().process_frame
		await get_tree().create_timer(0.15, true, false, true).timeout
	var on_name: = func() -> String:
		var c = pad.get("_nav_last")
		if c == null or not is_instance_valid(c):
			return "<none>"
		return "%s %s" % [c.get_class(), str(c.get("text")) if c is Button else str(c.get_path()).get_file()]
	var shot: = func(name: String) -> void :
		await get_tree().create_timer(0.3, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	var cid: = "acolyte"
	for slot in Save.loadout(cid).keys():
		Save.set_loadout_slot(cid, str(slot), "")
	for id in ["stunner", "mace", "rod"]:
		Save.add_to_storage(Equipment.make(id, 1), true)
	world.enter_town(cid)
	await get_tree().create_timer(2.0, true, false, true).timeout
	world.menus.show_build_manager(cid)
	await get_tree().create_timer(0.8, true, false, true).timeout

	for b in [JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT]:
		await press.call(b)
		print("BMPAD step: ", on_name.call())
	var targets: Array = pad.call("_targets")
	var cells: = targets.filter( func(c): return c is PanelContainer and (c as Control).custom_minimum_size.x <= 50.0 and (c as Control).custom_minimum_size.x >= 38.0)
	print("BMPAD targets=%d cells=%d" % [targets.size(), cells.size()])
	if not cells.is_empty():
		pad.call("_go_to", cells[0])
		await get_tree().create_timer(0.3, true, false, true).timeout
		await press.call(JOY_BUTTON_A)
		await shot.call("1_chosen")

		var again: Array = (pad.call("_targets") as Array).filter( func(c): return c is PanelContainer and (c as Control).custom_minimum_size.x <= 50.0 and (c as Control).custom_minimum_size.x >= 38.0)
		pad.call("_go_to", again[0])
		await get_tree().create_timer(0.3, true, false, true).timeout
		await press.call(JOY_BUTTON_A)
		print("BMPAD equipped=%s" % str(Save.loadout(cid).get("weapon", "") != ""))
		await shot.call("2_equipped")
	await press.call(JOY_BUTTON_B)
	print("BMPAD after B mode=%s" % world.menus.mode())

	world.leave_town() if world.has_method("leave_town") else null
	world.menus._start_training("swordsman")
	await get_tree().create_timer(2.5, true, false, true).timeout
	print("BMPAD training mode=%s paused=%s" % [world.menus.mode(), get_tree().paused])
	if world.menus.mode() != "closed":
		world.menus.close()
		get_tree().paused = false
	await get_tree().create_timer(0.3, true, false, true).timeout
	await press.call(JOY_BUTTON_LEFT_STICK)
	print("BMPAD L3 pad_on=%s on=%s" % [pad.call("_training_pad_on"), on_name.call()])
	await shot.call("3_training_pad")
	var plus: Control = null
	for c in (world.hud.get("_training") as Node).find_children("*", "Button", true, false):
		if (c as Button).text == tr("+10"):
			plus = c
	pad.call("_go_to", plus)
	await get_tree().create_timer(0.3, true, false, true).timeout
	await press.call(JOY_BUTTON_A)
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("BMPAD +10 level=%d" % world.player.level)
	await press.call(JOY_BUTTON_B)
	print("BMPAD B paused=%s mode=%s" % [get_tree().paused, world.menus.mode()])
	get_tree().quit()
















func _facerate_test() -> void :
	var args: = OS.get_cmdline_user_args()
	var floors: = int(args[args.find("floors") + 1]) if "floors" in args else 20
	var hel: = "hel" in args
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	Save.add_tower_build(RunSave.hero_snapshot(world))
	world.abandon_run()
	await get_tree().create_timer(0.5, true, false, true).timeout
	world.start_tower(Save.tower_builds().size() - 1, 1, hel)
	world.menus.auto_pick = true
	await get_tree().create_timer(1.5, true, false, true).timeout
	print("FACERATE start tower=%s hel=%s floor=%d autosell purple=%s owned=%s" % [world.tower != null, world.tower != null and world.tower.hel != null, 
		world.tower.floor if world.tower != null else -1, Save.setting("autosell_purple", false), Save.setting("autosell_owned", false)])
	var stored0: = Save.storage().size()
	var zeny0: float = float(Save.data.get("zeny", 0))
	var got: = 0
	for i in floors:
		if world.tower == null or not world.running:
			print("FACERATE stopped at %d (tower=%s running=%s)" % [i, world.tower != null, world.running])
			break
		for h in world.heroes:
			h.max_hp = 1000000000000.0
			h.hp = h.max_hp
		var bag0: int = world.player.equipment.bag.size()
		var mid0 = world.player.equipment.slots.mid
		var low0 = world.player.equipment.slots.low
		world.tower._cleared()
		for k in 8:
			await get_tree().create_timer(0.5, true, false, true).timeout
			if world.menus.mode() != "closed":
				world.menus.close()
				get_tree().paused = false
		var eq: Equipment = world.player.equipment
		var new: bool = eq.bag.size() > bag0 or eq.slots.mid != mid0 or eq.slots.low != low0
		if new:
			got += 1
		print("FACERATE floor %d -> now %d state=%s face=%s" % [i + 1, world.tower.floor if world.tower != null else -1, world.tower.state if world.tower != null else "-", new])
	print("FACERATE done floors=%d face=%d stored=%d zeny+%d" % [floors, got, Save.storage().size() - stored0, int(float(Save.data.get("zeny", 0)) - zeny0)])
	get_tree().quit()









func _excaltower_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	await get_tree().create_timer(0.5, true, false, true).timeout
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	p._attack_timer = 999.0
	p._invuln = 9999.0
	if "nocore" in OS.get_cmdline_user_args():
		GameData.set_meta("core_off", true)
		world._core_on = false
	p.effects["u_excalibur"] = 1.0
	p.has_uniq = true
	p.max_hp = 1e+30
	p.hp = p.max_hp
	var boss: = world.spawn_enemy("orc_lord", p.position + Vector3(30, 0, 0), true, false)
	boss.is_boss = true
	boss.speed = 0.0
	var towers: = []
	for fl in [0, 350]:
		var tw: TowerRun = TowerRun.new(world, fl) if fl > 0 else null
		towers.append(tw)
		world.tower = tw
		for way in ["old", "new"]:
			world.dots.forget(boss)
			boss.max_hp = 1000000000000.0
			boss.hp = boss.max_hp
			p.uniq["ex_peak"] = {}
			world.damage_tag = "bash"
			world.damage_by = p
			var hp0: = boss.hp
			world.damage_enemy(boss, 1000.0, Vector3.ZERO, "skill", "neutral", "bash")
			var hit: = hp0 - boss.hp
			var pk: Array = p.uniq.get("ex_peak", {}).get("bash", [0.0, hit, hit])

			var bare: float = hit if way == "old" else float(pk[2])
			var ex_scale: = maxf(1.0, p.dmg_mult * p.skill_mult_for("u_excalibur"))
			var hp1: = boss.hp
			world.dots.burn_on(world, boss, bare * GameData.U_EX_BURN / ex_scale, "u_excalibur", p)
			await get_tree().create_timer(4.5, false).timeout
			var burn: = hp1 - boss.hp
			print("EXCALTOWER floor=%d %s hero_mult=%.1f hit=%s kept=%s burn/blast=%.3f" % [fl, way, 
				world.tower.hero_mult() if world.tower != null else 1.0, String.num_scientific(hit), String.num_scientific(bare), burn / maxf(1e-09, hit)])
	world.dots.forget(boss)
	world.tower = null
	for tw in towers:
		if tw != null:
			tw.free()
	get_tree().quit()






func _ignlv_test() -> void :
	var args: = OS.get_cmdline_user_args()
	var i: = args.find("--ignlv-test")
	var secs: = float(args[i + 1]) if i + 1 < args.size() and args[i + 1].is_valid_float() else 12.0
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.menus._start_training("swordsman")
	await get_tree().create_timer(2.5, true, false, true).timeout
	for c in world.menus._root.get_children():
		c.queue_free()
	world.menus._mode = "closed"
	get_tree().paused = false
	var p: = world.player
	p.reborn = true
	p.level = 150
	p.job_change(0)
	p.skills.clear()
	p.skills["ignition_break_x"] = {"level": 20, "cd": 0.0}
	p.recompute()
	p._invuln = 9999.0
	print("IGNLV job=%s level=%d" % [p.job_name(), p.level])


	var fire: = float(args[args.find("fire") + 1]) if "fire" in args else 0.0


	if "mb" in args:
		p.skills["magnum_break_x"] = {"level": int(args[args.find("mb") + 1]), "cd": 0.0}
	if "old" in args:
		GameData.set_meta("ign_lv_old", true)
	var measure: = func(lv: int) -> Dictionary:
		p.skills["ignition_break_x"].level = lv
		p.recompute()
		if fire > 0.0:
			p.effects["burn_hit"] = 1.0
			p.basic_mult *= fire
		world.training_clear()
		await get_tree().create_timer(0.3, false).timeout
		world.reset_meter()
		world.training_dummies(GameData.TRAINING_GROUP)

		var c: = Vector3.ZERO
		var n: = 0
		for e in world.enemies:
			if is_instance_valid(e) and e.def.get("dummy", false):
				c += e.position
				n += 1
		p.position = c / maxf(1.0, n)
		for k in int(secs):
			await get_tree().create_timer(1.0, false).timeout
			if "verbose" in args:
				print("IGNLV t=%d running=%s hp=%.0f dead=%s mode=%s" % [k, world.running, p.hp, p.downed, world.menus.mode()])
		var out: = {}
		var t: float = world.meter_time()
		for k in world.meter.keys():
			out[str(k)] = float(world.meter[k].get("dmg", 0.0)) / maxf(0.01, t)
		return out
	var a: Dictionary = await measure.call(20)
	var b: Dictionary = await measure.call(300)
	var ta: = 0.0
	var tb: = 0.0
	var keys: = a.duplicate()
	keys.merge(b)
	for k in keys.keys():
		ta += float(a.get(k, 0.0))
		tb += float(b.get(k, 0.0))
		if a.has(k) and b.has(k):
			print("IGNLV %s Nv20=%s/s Nv300=%s/s x%.2f" % [k, String.num_scientific(a[k]), String.num_scientific(b[k]), b[k] / maxf(1e-09, a[k])])
		elif b.has(k):
			print("IGNLV only Nv300 %s %s/s" % [k, String.num_scientific(b[k])])
		else:
			print("IGNLV only Nv20 %s %s/s" % [k, String.num_scientific(a[k])])
	print("IGNLV total Nv20=%s/s Nv300=%s/s x%.2f (skill_value damage x%.2f)" % [String.num_scientific(ta), String.num_scientific(tb), tb / maxf(1e-09, ta), 
		GameData.skill_value("ignition_break_x", "damage", 300) / GameData.skill_value("ignition_break_x", "damage", 20)])
	get_tree().quit()


func _trainlv_test(cid: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.menus._start_training(cid)
	await get_tree().create_timer(2.5, true, false, true).timeout
	var p: = world.player
	world.training_levels_now(150)
	await get_tree().create_timer(0.5, true, false, true).timeout
	for c in world.menus._root.get_children():
		c.queue_free()
	world.menus._mode = "closed"
	get_tree().paused = false
	var ids: = []
	for id in p.skills.keys():
		if not Player.is_passive(str(id)) and float(GameData.SKILLS[str(id)].get("damage", 0.0)) > 0.0:
			ids.append(str(id))
	print("TRAINLV class=%s job=%s level=%d attack skills=%s" % [cid, p.job_name(), p.level, ids])
	var measure: = func(lv: int) -> Dictionary:
		for id in ids:
			p.skills[id].level = lv
		p.recompute()
		world.training_clear()
		await get_tree().create_timer(0.3, false).timeout
		world.meter.clear()
		world.training_dummies(GameData.TRAINING_GROUP)
		await get_tree().create_timer(6.0, false).timeout
		var out: = {}
		for k in world.meter.keys():
			out[str(k)] = float(world.meter[k].get("dmg", 0.0))
		return out
	var a: Dictionary = await measure.call(10)
	var b: Dictionary = await measure.call(300)
	for k in a.keys() + b.keys():
		if a.has(k) and b.has(k) and a[k] > 0.0:
			print("TRAINLV %s Nv10=%s Nv300=%s x%.2f  (skill_value damage x%.2f)" % [k, String.num_scientific(a[k]), String.num_scientific(b[k]), b[k] / a[k], 
				GameData.skill_value(k, "damage", 300) / maxf(0.001, GameData.skill_value(k, "damage", 10)) if GameData.SKILLS.has(k) else 0.0])
	for k in b.keys():
		if not a.has(k):
			print("TRAINLV only at Nv300: %s %s" % [k, String.num_scientific(b[k])])


	var dps: = func() -> float:
		var t: = 0.0
		for k in world.meter.keys():
			t += float(world.meter[k].get("dmg", 0.0))
		return t / world.meter_time()
	for id in ids:
		p.skills[id].level = 10
	p.recompute()
	world.training_clear()
	await get_tree().create_timer(0.3, false).timeout
	world.reset_meter()
	world.training_dummies(GameData.TRAINING_GROUP)
	await get_tree().create_timer(6.0, false).timeout
	var d10: float = dps.call()
	var panel: TrainingPanel = world.hud.find_children("*", "TrainingPanel", true, false)[0]
	panel._lab("skills")
	await get_tree().create_timer(0.3, true, false, true).timeout
	var lab: Node = world.menus._root.get_child(world.menus._root.get_child_count() - 1)
	for id in ids:
		p.skills[id].level = 300
	lab._changed()
	lab.close()
	await get_tree().create_timer(6.0, false).timeout
	print("TRAINLV meter DPS Nv10=%s -> Nv300 (lab, dummies kept)=%s x%.2f" % [String.num_scientific(d10), String.num_scientific(dps.call()), dps.call() / maxf(1.0, d10)])

	for n in [5, 3, 5, 9, 5]:
		world.training_set_boon("hel_pact", n, p.hel_marks, p.feathers)
		print("TRAINLV hel_pact=%d risk_dmg=%.3f dmg_mult=%.4f" % [n, float(p.altar_mods.get("risk_dmg", 0.0)), p.dmg_mult])
	get_tree().quit()


func _trainlab_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shot: = func(name: String) -> void :
		await get_tree().create_timer(0.4, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	world.menus._start_training("swordsman")
	await get_tree().create_timer(2.5, true, false, true).timeout
	var p: = world.player
	var t0: = Time.get_ticks_msec()
	world.training_levels_now(100)
	print("TRAINLAB +100: level=%d job=%s skills=%d pending=%d in %d ms" % [p.level, p.job_name(), p.skills.size(), p.pending_levels, Time.get_ticks_msec() - t0])
	await shot.call("1_levels")

	var panel: TrainingPanel = world.hud.find_children("*", "TrainingPanel", true, false)[0]
	panel._priority()
	await shot.call("2_priority")
	print("TRAINLAB priority mode=%s" % world.menus.mode())
	for c in world.menus._root.get_children():
		c.queue_free()
	world.menus._mode = "closed"
	get_tree().paused = false

	for tab in ["skills", "stats", "gifts", "presets"]:
		panel._lab(tab)
		await shot.call("3_lab_" + tab)
		var lab: Node = world.menus._root.get_child(world.menus._root.get_child_count() - 1)
		if tab == "gifts":
			world.training_set_gods({"thor": 2, "odin": 1})
			world.training_set_boon("valhalla", 2, 3, 4)
			lab._refresh()
			await shot.call("3_lab_gifts_on")
			print("TRAINLAB gods=%s skill_dmg=%.2f proc=%.2f risk=%.2f marks=%d feathers=%d" % [str(world.altars.taken), float(p.altar_mods.get("skill_dmg", 0.0)), 
				float(p.altar_mods.get("proc_chance", 0.0)), float(p.altar_mods.get("risk_dmg", 0.0)), p.hel_marks, p.feathers])
			world.training_set_gods({"thor": 1})
			world.training_set_boon("", 0, 0, 0)
			print("TRAINLAB undone gods=%s skill_dmg=%.2f proc=%.2f risk=%.2f" % [str(world.altars.taken), float(p.altar_mods.get("skill_dmg", 0.0)), 
				float(p.altar_mods.get("proc_chance", 0.0)), float(p.altar_mods.get("risk_dmg", 0.0))])
		if tab == "stats":
			p.stats["str"] = 150
			lab._changed()
		lab.close()
		await get_tree().create_timer(0.2, true, false, true).timeout

	var lv: = p.level
	Save.save_training_preset({"name": "Prueba", "at": "2026-11-29T10:00:00", "build": RunSave.hero_snapshot(world), 
		"dummy": {"element": "fire", "hit": 10000.0, "poise_inf": true}})
	world.restart_training()
	await get_tree().create_timer(2.0, true, false, true).timeout
	print("TRAINLAB restarted level=%d" % world.player.level)
	panel._lab("presets")
	await get_tree().create_timer(0.4, true, false, true).timeout
	var lab2: Node = world.menus._root.get_child(world.menus._root.get_child_count() - 1)
	lab2._load(0)
	await get_tree().create_timer(3.0, true, false, true).timeout
	print("TRAINLAB preset level=%d (want %d) str=%d element=%s" % [world.player.level, lv, int(world.player.stats.str), world.training_element])

	world.training_dummies(GameData.TRAINING_GROUP)
	await get_tree().create_timer(4.0, false).timeout
	world.meter_details.open("damage")
	world.meter_details._save_report()
	await get_tree().create_timer(2.0, false).timeout
	world.meter_details._save_report()
	world.meter_details._history()
	await shot.call("4_history")
	print("TRAINLAB reports=%d" % Save.meter_reports().size())
	get_tree().quit()







func _bmstore_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var cid: = "acolyte"
	var menus: Menus = world.menus
	for slot in Save.loadout(cid).keys():
		Save.set_loadout_slot(cid, str(slot), "")


	var pool: = ["mace", "boots", "muffler", "silk_robe", "cap", "sunglasses", "rod", "stunner", "guard"]
	var rosaries: = []
	for i in 80:
		var id: = str(pool[i % pool.size()])
		if i % 16 == 3:
			id = "rosary"
		if not GameData.ITEMS.has(id):
			continue
		var it: = Equipment.make(id, 0)
		it["refine"] = 0 if id == "rosary" else i % 4
		Save.add_to_storage(it, true)
		if id == "rosary":
			rosaries.append(str(Save.storage()[-1].uid))
	Save.set_loadout_slot(cid, "armor", str(Save.storage().filter( func(s): return str(s.id) == "silk_robe")[0].uid))
	var shot: = func(name: String) -> void :
		await get_tree().create_timer(0.35, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	var order: = func(list: Array) -> String:
		var out: = []
		for it in list:
			var k: = rosaries.find(str(it.get("uid", "")))
			if k >= 0:
				out.append(str(k + 1))
		return " ".join(out)

	print("BMSTORE town=%s" % str(world.town != null and is_instance_valid(world.town)))
	menus._run_class = cid
	var stage: = str(GameData.STAGES.keys()[0])
	menus.show_prep(stage)
	await get_tree().create_timer(0.6, true, false, true).timeout
	menus.show_build_manager(cid, func(): menus.show_prep(stage))
	await get_tree().create_timer(0.6, true, false, true).timeout
	var find_bm: = func() -> Node:
		return menus.find_children("*", "VBoxContainer", true, false).filter( func(n): return n.get_script() == Menus.BuildManager)[0]
	var bm: Node = find_bm.call()
	bm._away( func():
		menus._refiner_mode = "refine"
		menus.show_refiner())
	await shot.call("1_nakurusa_from_prep")
	var chips: = menus.find_children("*", "Button", true, false).map( func(b): return str(b.text)).filter( func(t): return t.begins_with(tr("Mi build")))
	print("BMSTORE refiner hero=%s mine_chip=%s" % [menus._store_hero(), str(chips)])
	menus._store_group = "mine"
	menus.show_refiner()
	await shot.call("2_nakurusa_mi_build")
	print("BMSTORE mine shown=%d" % menus._store_shown().size())
	menus._store_group = ""
	menus._back_to_hub()
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("BMSTORE back mode=%s" % menus.mode())

	bm = find_bm.call()
	bm._sel = "slot:acc1"
	bm._refresh()
	await get_tree().create_timer(0.3, true, false, true).timeout
	var bm_order: = func() -> String:
		var acc: Array = bm._pieces_for("acc1")
		return order.call(acc)
	print("BMSTORE bm storage before=%s" % bm_order.call())
	var seen: = [_bmstore_grid(bm, rosaries)]
	for k in [0, 1, 2]:
		bm._equip(str(rosaries[k]), "acc1" if k != 1 else "acc2")
		await get_tree().create_timer(0.3, true, false, true).timeout
		bm = find_bm.call()
		seen.append(_bmstore_grid(bm, rosaries))
	print("BMSTORE bm grid after equips=%s" % " | ".join(seen))
	await shot.call("3_bm_rosaries")

	menus._store_sort_by = "type"
	Save.set_setting("store_sort", "type")
	menus.show_loadout(cid)
	await get_tree().create_timer(0.4, true, false, true).timeout
	var rows: = [order.call(Save.storage())]
	for k in [3, 4, 0]:
		Save.set_loadout_slot(cid, "acc1", str(rosaries[k]))
		menus.show_loadout(cid)
		await get_tree().create_timer(0.25, true, false, true).timeout
		rows.append(order.call(Save.storage()))

	for n in 3:
		var other: Array = Save.storage().filter( func(s): return str(s.id) != "rosary" and Save.loadout_owner(str(s.uid)) == "")
		Save.remove_from_storage(str(other[n * 7].uid))
		menus.show_loadout(cid)
		await get_tree().create_timer(0.25, true, false, true).timeout
		rows.append(order.call(Save.storage()))
	await shot.call("4_storage_sorted")
	var same: = rows.all( func(r): return r == rows[0])
	print("BMSTORE sorted storage=%s stable=%s" % [" | ".join(rows), str(same)])
	get_tree().quit()



func _bmstore_grid(bm: Node, rosaries: Array) -> String:
	var out: = []
	for g in bm.find_children("*", "GridContainer", true, false):
		for c in g.get_children():
			if c.has_meta("bm_uid"):
				var k: = rosaries.find(str(c.get_meta("bm_uid")))
				if k >= 0:
					out.append(str(k + 1))
	return " ".join(out)







func _rlvlook_shot(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	GameData.set_meta("no_spawn", true)
	var cid: = "swordsman"
	if not Save.data.has("classes"):
		Save.data["classes"] = {}
	Save.data.classes[cid] = {"level": GameData.REBIRTH_CLASS_MAX_LEVEL, "xp": 0, "stats": {}, "rlv": GameData.REBIRTH_LV_LOOKS.size()}
	Save.data.rebirths[cid] = 1
	Vfx.quality = 1
	var menus: Menus = world.menus
	var shot: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])

	var probe: = func(tag: String) -> void :
		var stages: = menus.find_children("*", "SubViewport", true, false).filter( func(n): return n is LookStage and (n as LookStage).size.x == 150)
		if stages.is_empty():
			print("RLVLOOK %s no stage" % tag)
			return
		var st: LookStage = stages[0]
		var auras: = st.find_children("*", "Node3D", true, false).filter( func(n): return n is RebirthAura).size()
		var flair: = st.find_children("*", "Node3D", true, false).filter( func(n): return n is RebirthFlair)

		var meshes: = st.find_children("*", "MeshInstance3D", true, false).filter( func(n): return not n.get_parent() is RebirthAura).size()
		print("RLVLOOK %s aura=%d looks=%s meshes=%d" % [tag, auras, str((flair[0] as RebirthFlair).looks) if not flair.is_empty() else "[]", meshes])
	var hover_card: = func(id: String) -> void :
		var desc: = tr(str(GameData.REBIRTH_LV_LOOKS.filter( func(l): return str(l.id) == id)[0].desc))
		for c in menus.find_children("*", "PanelContainer", true, false):
			if str(c.tooltip_text) == desc:
				c.mouse_entered.emit()
				return


	world.enter_town(cid)
	await wait.call(3.0)
	menus.show_rebirth_lv(cid)
	await wait.call(0.8)
	await probe.call("valkyrie worn")
	for id in ["rays", "halo", "gold"]:
		hover_card.call(id)
		await wait.call(0.55)
		await probe.call("valkyrie hover " + id)
		await shot.call("valkyrie_" + id)
	menus._back_to_hub()
	menus.close()
	await wait.call(0.4)

	menus.show_closet(cid, "auras")
	await wait.call(0.8)
	await probe.call("closet worn")
	for b in menus.find_children("*", "Button", true, false):
		var labels: = b.find_children("*", "Label", true, false).map( func(l): return str(l.text))
		if labels.has(tr("Rayos de luz")):
			b.mouse_entered.emit()
	await wait.call(0.55)
	await probe.call("closet hover rays")
	await shot.call("closet_rays")
	for b in menus.find_children("*", "Button", true, false):
		var labels: = b.find_children("*", "Label", true, false).map( func(l): return str(l.text))
		if labels.has(tr("Aura de renacido")):
			b.mouse_entered.emit()
	await wait.call(0.4)
	await probe.call("closet hover aura")
	await shot.call("closet_aura")
	get_tree().quit()







func _bmfixed_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var cid: = "acolyte"
	var kind: = "kit:" + cid
	for slot in Save.loadout(cid).keys():
		Save.set_loadout_slot(cid, str(slot), "")
	while not Save.sets(kind).is_empty():
		Save.delete_set(kind, 0)
	for id in ["mace", "rod", "silk_robe", "boots", "stunner", "muffler", "rosary", "sunglasses"]:
		if GameData.ITEMS.has(id):
			var it: = Equipment.make(id, 2)
			it["refine"] = 7
			Save.add_to_storage(it, true)
	for c in GameData.CARDS.keys().slice(0, 120):
		Save.data.cards[c] = 1
	for pet in ["poring", "lunatic", "baphomet", "eddga", "moonlight", "ork_hero"]:
		if GameData.PETS.has(pet):
			Save.add_pet(pet)
	world.enter_town(cid)
	await get_tree().create_timer(2.0, true, false, true).timeout
	var menus: Menus = world.menus
	menus.show_build_manager(cid)
	await get_tree().create_timer(0.8, true, false, true).timeout
	var bm: Node = menus.find_children("*", "VBoxContainer", true, false).filter( func(n): return n.get_script() == Menus.BuildManager)[0]
	var win: Control = bm.get_parent().get_parent()
	var first: = [Rect2()]
	var worst: = [0.0]
	var step: = func(name: String) -> void :
		await get_tree().process_frame
		await get_tree().process_frame
		var r: = win.get_global_rect()
		if first[0] == Rect2():
			first[0] = r
		var d: = maxf(maxf(absf(r.size.x - first[0].size.x), absf(r.size.y - first[0].size.y)), (r.position - first[0].position).length())
		if d > 0.5:
			worst[0] = maxf(worst[0], d)
			print("BMFIXED MOVED %s: %s (first %s)" % [name, r, first[0]])
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/moved_%s.png" % [dir, name.replace(" ", "_").replace(":", "_")])
		else:
			print("BMFIXED ok %s" % name)
		if name in ["open", "slot soul", "view cards", "pacts tab basic", "builds 8", "ask replace"]:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name.replace(" ", "_")])
		print("BMFIXED   sizes top=%s left=%s right=%s" % [bm._top.get_combined_minimum_size(), bm._left.get_combined_minimum_size() if bm._left.visible else Vector2.ZERO, 
			bm._right.get_combined_minimum_size() if bm._right.visible else Vector2.ZERO])
	await step.call("open")

	for k in bm.DOLL_LEFT + bm.DOLL_RIGHT:
		bm._pick("slot:" + str(k))
		await step.call("slot " + str(k))
	bm._pick("slot:weapon")
	for f in ["mine", "plus", "legend", "lock", "all"]:
		bm._filter = f
		bm._refresh()
		await step.call("filter " + f)
	var pieces: Array = bm._pieces_for("weapon")
	for i in mini(3, pieces.size()):
		bm._uid = str(pieces[i].uid)
		bm._refresh()
		await step.call("piece %d" % i)
		for t in ["sockets", "trait", "refine", "grade", "star"]:
			bm._tab = t
			bm._refresh()
			await step.call("piece %d tab %s" % [i, t])
	bm._equip(str(pieces[0].uid), "weapon")
	await step.call("equipped")
	for v in ["cards", "dishes", "pet", "plag", "pacts"]:
		bm._pick(v)
		await step.call("view " + v)
	bm._pick("cards")
	for t in ["normal", "boss", "mvp", "all"]:
		bm._card_tier = t
		bm._refresh()
		await step.call("cards tier " + t)
	for sl in ["weapon", "armor", "shield", "garment", "shoes", "acc", "head", "all"]:
		bm._card_slot = sl
		bm._refresh()
		await step.call("cards slot " + sl)
	bm._card_sort = "tier"
	bm._refresh()
	await step.call("cards sort tier")
	for q in ["proc", "zzzz", ""]:
		bm._card_query = q
		bm._refresh()
		await step.call("cards search '%s'" % q)
	bm._pick("pet")
	for k in ["normal", "mvp", "all"]:
		bm._pet_kind = k
		bm._refresh()
		await step.call("pets " + k)
	bm._pick("pacts")
	for t in GameData.PACT_TABS:
		bm._pact_tab = str(t.id)
		bm._refresh()
		await step.call("pacts tab " + str(t.id))


	bm._pick("slot:weapon")
	for i in 8:
		var nm: = "Build larga nº %d" % i if i % 2 == 0 else "B%d" % i
		Save.save_set(kind, nm, menus._kit_now(cid))
		bm._equip(str(pieces[i % pieces.size()].uid), "weapon")
		bm._refresh()
		await step.call("builds %d" % (i + 1))
	bm._last_worn = 3
	bm._refresh()
	await step.call("target unsaved")
	bm._confirm_save = 3
	bm._refresh()
	await step.call("ask replace")
	bm._confirm_save = -1
	bm._confirm_delete = 3
	bm._refresh()
	await step.call("ask delete")
	bm._confirm_delete = -1
	bm._wear(2)
	await step.call("worn 2")
	bm._say("Una nota muy larga que no debería mover nada de la ventana aunque ocupe mucho más que el ancho de la columna y siga y siga y siga y siga y siga")
	bm._refresh()
	await step.call("long note")
	while not Save.sets(kind).is_empty():
		Save.delete_set(kind, 0)
	bm._last_worn = -1
	bm._refresh()
	await step.call("builds 0")
	print("BMFIXED worst=%.1f px" % worst[0])
	get_tree().quit()







func _bmv2_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var cid: = "acolyte"
	var kind: = "kit:" + cid
	for slot in Save.loadout(cid).keys():
		Save.set_loadout_slot(cid, str(slot), "")
	while not Save.sets(kind).is_empty():
		Save.delete_set(kind, 0)
	for id in ["mace", "rod", "silk_robe", "boots"]:
		Save.add_to_storage(Equipment.make(id, 1), true)
	for c in ["poring_card", "willow_card", "lunatic_card", "fabre_card", "baphomet_card", "osiris_card"]:
		if GameData.CARDS.has(c):
			Save.data.cards[c] = 1
	if not Save.data.has("eternal"):
		Save.data["eternal"] = {}
	Save.data.eternal["poring_card"] = 1
	Save.data.eternal["willow_card"] = 1
	for pet in ["poring", "lunatic", "baphomet", "eddga"]:
		Save.add_pet(pet)
	Save.add_zeny(100000)
	world.enter_town(cid)
	await get_tree().create_timer(2.0, true, false, true).timeout
	var menus: Menus = world.menus
	menus.show_build_manager(cid)
	await get_tree().create_timer(0.8, true, false, true).timeout
	var bm: Node = menus.find_children("*", "VBoxContainer", true, false).filter( func(n): return n.get_script() == Menus.BuildManager)[0]
	var shot: = func(name: String) -> void :
		await get_tree().create_timer(0.35, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	var robe: Dictionary = bm._pieces_for("armor").filter( func(it): return str(it.id) == "silk_robe")[0]
	var robe_uid: = str(robe.uid)

	bm._pick("slot:armor")
	await get_tree().process_frame
	var cell_of: = func(uid: String) -> Control:
		var found: = bm.find_children("*", "PanelContainer", true, false).filter( func(c): return c.has_meta("bm_uid") and str(c.get_meta("bm_uid")) == uid)
		return found[0] if not found.is_empty() else null
	var rc: = InputEventMouseButton.new()
	rc.button_index = MOUSE_BUTTON_RIGHT
	rc.pressed = true
	(cell_of.call(robe_uid) as Control).gui_input.emit(rc)
	await get_tree().process_frame
	print("BMV2 right_click_on worn=%s" % (str(Save.loadout(cid).get("armor", "")) == robe_uid))
	(cell_of.call(robe_uid) as Control).gui_input.emit(rc)
	await get_tree().process_frame
	print("BMV2 right_click_off empty=%s" % (str(Save.loadout(cid).get("armor", "")) == ""))
	bm._equip(robe_uid, "armor")


	robe = Save.storage_item(robe_uid)
	robe["extra_slots"] = 2
	robe["eternal"] = ["poring_card"]
	Save.save_set(kind, "Granja", menus._kit_now(cid))
	Save.save_set(kind, "Torre", menus._kit_now(cid))
	bm._wear(1)
	await shot.call("1_two_same")
	var chips: Array = bm._top.find_children("*", "Button", true, false).map( func(b): return (b as Button).text)
	print("BMV2 chips=%s" % [chips.filter( func(t): return t.contains("Granja") or t.contains("Torre"))])
	print("BMV2 target=%d" % bm._last_worn)


	Save.rename_set(kind, 1, "Torre 2")
	print("BMV2 renamed=%s dup_refused=%s" % [str(Save.sets(kind)[1].name), not Save.rename_set(kind, 1, "Granja")])
	var z0: = Save.zeny()
	Save.unset_eternal(robe_uid, 0)
	Save.set_eternal(robe_uid, "willow_card")
	Save.update_set(kind, 1, menus._kit_now(cid))
	print("BMV2 torre2 sockets=%s" % [Save.sets(kind)[1].value.get("sockets", {})])
	bm._wear(0)
	print("BMV2 wear Granja robe=%s zeny_paid=%d" % [Save.storage_item(robe_uid).get("eternal", []), z0 - Save.zeny()])
	bm._wear(1)
	print("BMV2 wear Torre2 robe=%s" % [Save.storage_item(robe_uid).get("eternal", [])])
	await shot.call("2_after_wear")

	bm._last_worn = 1
	bm._confirm_delete = 1
	Save.delete_set(kind, 1)
	bm._last_worn = -1
	bm._refresh()
	print("BMV2 left=%s" % [Save.sets(kind).map( func(x): return str(x.name))])

	bm._pick("cards")
	bm._card_tier = "mvp"
	bm._refresh()
	await shot.call("3_album_mvp")
	var arts: = func() -> int:
		return bm._right.find_children("*", "PanelContainer", true, false).filter( func(c): return c.has_meta("hover_fn")).size()
	print("BMV2 album mvp=%d" % arts.call())
	bm._card_tier = "all"
	bm._card_slot = "armor"
	bm._card_sort = "tier"
	bm._refresh()
	print("BMV2 album armor=%d" % arts.call())
	bm._card_slot = "all"
	bm._card_query = "proc"
	bm._refresh()
	await shot.call("4_album_search")
	bm._card_query = ""

	bm._pick("pet")
	bm._pet_kind = "mvp"
	bm._refresh()
	await shot.call("5_pets_mvp")

	bm._pick("pacts")
	await shot.call("6_pacts")
	var rows: Array = bm._right.find_children("*", "PanelContainer", true, false).filter( func(c): return (c as Control).mouse_filter == Control.MOUSE_FILTER_STOP and c.get_signal_connection_list("gui_input").size() > 0)
	var lc: = InputEventMouseButton.new()
	lc.button_index = MOUSE_BUTTON_LEFT
	lc.pressed = false
	var before: = Save.pacts(cid).size()
	if not rows.is_empty():
		(rows[0] as Control).gui_input.emit(lc)
		await get_tree().process_frame
	print("BMV2 pacts rows=%d before=%d after=%d" % [rows.size(), before, Save.pacts(cid).size()])
	await shot.call("7_pact_made")

	var b: = Button.new()
	add_child(b)
	var first: = UiKit.confirm_twice(b, "Vaciar")
	var label: = b.text
	var second: = UiKit.confirm_twice(b, "Vaciar")
	print("BMV2 confirm first=%s label=%s second=%s back=%s" % [first, label, second, b.text])
	get_tree().quit()






func _buildmgr_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var cid: = "acolyte"
	for slot in Save.loadout(cid).keys():
		Save.set_loadout_slot(cid, str(slot), "")
	for id in ["stunner", "mace", "rod", "odin_mask" if GameData.ITEMS.has("odin_mask") else "sunglasses", "boots", "rosary", "rosary", "muffler", "silk_robe"]:
		if GameData.ITEMS.has(id):
			var it: = Equipment.make(id, 2)
			it["refine"] = randi_range(0, 10)
			Save.add_to_storage(it, true)
	for c in ["poring_card", "lunatic_card", "drops_card", "fabre_card"]:
		if GameData.CARDS.has(c):
			Save.data.cards[c] = 1


	if "--locked" not in OS.get_cmdline_user_args():
		for st in GameData.QUEST_NPC_UNLOCK.values():
			if not Save.quest_done(str(st)):
				Save.complete_quest(str(st))
		Save.add_to_storage(Equipment.make("stunner", 3), true)
		var best: Dictionary = Save.storage()[-1]
		best["refine"] = 9
		best["grade"] = 2
		best["extra_slots"] = 1
		best["eternal"] = ["poring_card", "lunatic_card"]
		best["trait"] = "vampiric"
		best["pot"] = {"tier": 2, "lines": [{"k": "dmg", "t": 2}, {"k": "crit", "t": 1}, {"k": "aspd", "t": 2}]}
		Save.add_pet("poring")
		Save.set_active_pet("poring")
	world.enter_town(cid)
	await get_tree().create_timer(2.0, true, false, true).timeout
	var menus: Menus = world.menus
	menus.show_build_manager(cid)
	await get_tree().create_timer(0.8, true, false, true).timeout
	var bm: Node = menus.find_children("*", "VBoxContainer", true, false).filter( func(n): return n.get_script() == Menus.BuildManager)[0]
	var shot: = func(name: String) -> void :
		await get_tree().create_timer(0.35, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	await shot.call("1_open")


	var many_at: = OS.get_cmdline_user_args().find("--bm-many")
	if many_at >= 0:
		var many: = int(OS.get_cmdline_user_args()[many_at + 1])
		for i in many:
			Save.add_to_storage(Equipment.make(["stunner", "mace", "rod"][i % 3], 2), true)
		bm._pick("slot:weapon")
		await get_tree().process_frame
		for i in 3:
			var t0: = Time.get_ticks_usec()
			bm._refresh()
			print("BUILDMGR refresh pieces=%d: %.0f ms" % [bm._pieces_for("weapon").size(), (Time.get_ticks_usec() - t0) / 1000.0])
			await get_tree().process_frame

	var pieces: Array = bm._pieces_for("weapon")
	pieces.reverse()
	print("BUILDMGR weapons=%d" % pieces.size())
	bm._uid = str(pieces[0].uid)
	bm._equip(str(pieces[0].uid), "weapon")
	await shot.call("2_equipped")
	print("BUILDMGR worn weapon=%s" % (Save.loadout(cid).get("weapon", "") == str(pieces[0].uid)))

	Save.save_set("kit:" + cid, "Granja", menus._kit_now(cid))
	bm._equip(str(pieces[1].uid), "weapon")
	Save.save_set("kit:" + cid, "Torre", menus._kit_now(cid))
	bm._refresh()
	await shot.call("3_two_builds")
	bm._wear(0)
	print("BUILDMGR wore Granja weapon_back=%s" % (Save.loadout(cid).get("weapon", "") == str(pieces[0].uid)))
	for t in ["sockets", "trait", "refine", "grade", "star"]:
		bm._tab = t
		bm._refresh()
		await shot.call("4_tab_" + t)
	for v in ["cards", "dishes", "pet", "plag"]:
		bm._pick(v)
		await shot.call("5_" + v)
	bm._pick("slot:head")
	await shot.call("6_head")

	bm._pick("slot:weapon")
	bm._tab = "refine"
	bm._away( func():
		menus._refine_uid = str(pieces[0].uid)
		menus._refiner_mode = "refine"
		menus.show_refiner())
	await shot.call("7_nakurusa")
	menus._back_to_hub()
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("BUILDMGR back mode=%s" % menus.mode())
	await shot.call("8_back")

	menus._run_class = cid
	menus.show_prep(str(GameData.STAGES.keys()[0]))
	await shot.call("9_prep")
	print("BUILDMGR prep mode=%s" % menus.mode())
	get_tree().quit()





func _frenzyforge_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("tour_god", true)
	world.start_run("swordsman")
	await get_tree().create_timer(1.5, true, false, true).timeout
	var p: = world.player
	p.equipment.slots["weapon"] = Equipment.make("bastard_sword", 0)
	p.skills["lk_berserk"] = {"level": 5, "cd": 0.0}
	p.recompute()
	p.hp = p.max_hp
	var full: = p.max_hp
	world.spawn_enemy("poring", p.position + Vector3(2, 0, 0), true)
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("FRENZY fx=%s" % p.effects.get("berserk_aspd", "-"))
	print("FRENZY near: k=%.1f max %.0f -> %.0f hp=%.0f aspd+%.2f" % [Player.LORD_KNIGHT.berserk_k(p), full, p.max_hp, p.hp, Player.LORD_KNIGHT.berserk_aspd(p)])
	p.hp = p.max_hp
	await get_tree().create_timer(0.3, true, false, true).timeout
	print("FRENZY healed full: k=%.1f" % Player.LORD_KNIGHT.berserk_k(p))
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/frenzy.png" % dir)
	for e in world.enemies.duplicate():
		if is_instance_valid(e):
			world.banish_enemy(e)
	var hp0: = p.hp
	await get_tree().create_timer(GameData.BERSERK_HOLD + 1.0, true, false, true).timeout
	print("FRENZY after: k=%.1f max=%.0f (want %.0f) hp=%.0f (was %.0f)" % [Player.LORD_KNIGHT.berserk_k(p), p.max_hp, full, p.hp, hp0])

	world.start_run("merchant")
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.do_job_change(0)
	await get_tree().create_timer(0.5, true, false, true).timeout
	p = world.player
	p.forge = 3
	p.temper_el = "fire"
	p.add_power("temper_fire", 12.0)
	p.recompute()
	await get_tree().create_timer(0.6, true, false, true).timeout
	print("FORGE job=%s forge_on=%s basic_el=%s" % [p.job_name(), p.forge_on(), p.basic_element()])
	var slot: Control = world.hud._buff_timers.get("forge", null)
	if slot != null:
		slot = slot.get_parent()
		slot.mouse_entered.emit()
		await get_tree().create_timer(0.4, true, false, true).timeout
	print("FORGE slot=%s corner=%s" % [slot != null, (world.hud._buff_timers.get("forge") as Label).text if slot != null else ""])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/forge.png" % dir)
	get_tree().quit()







func _touchequip_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var cid: = "swordsman"
	for slot in Save.loadout(cid).keys():
		Save.set_loadout_slot(cid, str(slot), "")
	for id in ["blade", "sunglasses", "boots"]:
		Save.add_to_storage(Equipment.make(id, 1), true)
	world.enter_town(cid)
	await get_tree().create_timer(2.0, true, false, true).timeout
	world.menus.show_loadout(cid)
	await get_tree().create_timer(0.6, true, false, true).timeout
	var cells: = func() -> Array:
		return world.menus.find_children("*", "PanelContainer", true, false).filter( func(c):
			return (c as Control).custom_minimum_size == Vector2(38, 38) and (c as Control).mouse_filter == Control.MOUSE_FILTER_STOP and c.get_signal_connection_list("gui_input").size() > 0 and c.is_visible_in_tree())
	var last: = [Vector2.ZERO]
	var finger: = func(at: Vector2, pressed: bool) -> void :
		last[0] = get_tree().root.get_final_transform() * at
		var ev: = InputEventScreenTouch.new()
		ev.index = 0
		ev.pressed = pressed
		ev.position = get_tree().root.get_final_transform() * at
		Input.parse_input_event(ev)
	var move: = func(at: Vector2) -> void :
		var ev: = InputEventScreenDrag.new()
		ev.index = 0
		ev.position = get_tree().root.get_final_transform() * at
		ev.relative = ev.position - last[0]
		last[0] = ev.position
		Input.parse_input_event(ev)
	var frames: = func(n: int) -> void :
		for i in n:
			await get_tree().process_frame

	var cell_of: = func(id: String) -> Control:
		var tex: Texture2D = world.menus._item_icon(str(Equipment.item_def(Equipment.make(id, 0)).icon))
		for c in cells.call():
			for t in (c as Node).find_children("*", "TextureRect", true, false):
				if (t as TextureRect).texture == tex:
					return c
		return null
	var worn: = func() -> int:
		return Save.loadout(cid).values().filter( func(u): return str(u) != "").size()
	var list: Array = cells.call()
	print("TOUCHEQUIP touch=%s cells=%d worn=%d" % [Menus.touch_ui(), list.size(), worn.call()])
	if list.is_empty():
		get_tree().quit()
		return

	var at: Vector2 = (cell_of.call("blade") as Control).get_global_rect().get_center()
	var t0: = Time.get_ticks_msec()
	finger.call(at, true)
	await frames.call(1)
	finger.call(at, false)
	print("TOUCHEQUIP tap took %d ms" % (Time.get_ticks_msec() - t0))
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("TOUCHEQUIP tap worn=%d" % worn.call())
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/1_tap.png" % dir)

	list = cells.call()
	at = (cell_of.call("sunglasses") as Control).get_global_rect().get_center()
	finger.call(at, true)
	await frames.call(1)
	move.call(at + Vector2(6, 5))
	move.call(at + Vector2(12, 7))
	await frames.call(1)
	finger.call(at + Vector2(12, 7), false)
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("TOUCHEQUIP shaky worn=%d dragging=%s" % [worn.call(), get_viewport().gui_is_dragging()])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/2_shaky.png" % dir)

	list = cells.call()
	at = (cell_of.call("boots") as Control).get_global_rect().get_center()
	var to: = at + Vector2(-250, 0)
	for l in world.menus.find_children("*", "Label", true, false):
		if (l as Label).text == tr("Calzado") and (l as Control).is_visible_in_tree():
			to = (l as Control).get_global_rect().get_center() + Vector2(80, 0)
	finger.call(at, true)
	await frames.call(2)
	for i in 12:
		move.call(at.lerp(to, (i + 1) / 12.0))
		await frames.call(1)
	finger.call(to, false)
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("TOUCHEQUIP drag worn=%d dragging=%s lmb=%s to=%s" % [worn.call(), get_viewport().gui_is_dragging(), Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT), to])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/3_drag.png" % dir)
	get_tree().quit()




func _quake_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("tour_god", true)
	world.start_run("merchant")
	await get_tree().create_timer(2.0, true, false, true).timeout
	world.player.equipment.receive(Equipment.make("orcish_axe", 0))
	world.player.recompute()
	Uniques._quake(world, world.player)
	for i in Vfx._crack_tex.size():
		(Vfx._crack_tex[i] as Texture2D).get_image().save_png("%s/crack_%d.png" % [dir, i])
	print("QUAKE time_scale=", Engine.time_scale, " paused=", get_tree().paused)
	for t in [0.08, 0.25, 0.7, 1.1]:
		await get_tree().create_timer(t if t == 0.08 else 0.17 if t == 0.25 else 0.45 if t == 0.7 else 0.4, false).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/quake_%d.png" % [dir, int(t * 100)])
	get_tree().quit()




func _keeptower_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	Save.unlock_tower()
	Save.add_zeny(500000)
	world.start_run("swordsman")
	var p: Player = world.player
	while p.level < GameData.TOWER_BUILD_MIN_LEVEL:
		p.level += 1
	p.equipment.receive(Equipment.make("blade", 2))
	print("KEEPTOWER worn=%s perm=%s" % [p.equipment.slots.weapon.id, Equipment.is_perm(p.equipment.slots.weapon)])
	for id in ["excalibur", "mysteltainn", "grimtooth"]:
		p.equipment.bag.append(Equipment.make(id, 0))
	for id in ["blade", "cotton_shirt", "boots", "guard"]:
		p.equipment.bag.append(Equipment.make(id, 3 if id != "boots" else 1))
	Save.add_to_storage(Equipment.make("excalibur", 0), true)
	world._end_run(true)
	await get_tree().create_timer(1.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("C:/Users/usuario/AppData/Local/Temp/claude/6dd9cc4bf86ba049/b5988a12-6b56-4c3c-bc49-0653b07242d9/scratchpad/keep_tabs.png")
	var keep_btns: = world.menus.find_children("*", "Button", true, false).filter( func(b): return (b as Button).custom_minimum_size == Vector2(58, 62))
	var offer: Array = world.menus._keep_offer
	var wi: = -1
	for i in offer.size():
		if str(offer[i].get("_slot", "")) == "weapon":
			wi = i
	print("KEEPTOWER offer=%d buttons=%d weapon_at=%d snap=%s" % [offer.size(), keep_btns.size(), wi, p.has_meta("tower_snap")])

	for b in keep_btns:
		b.pressed.emit()
	for b in keep_btns:
		if not b.has_meta("kept"):
			continue
		print("KEEPTOWER kept uid=", b.get_meta("kept"))
	var snap: Dictionary = p.get_meta("tower_snap")
	print("KEEPTOWER snap weapon perm=%s uid=%s saved_same=%s" % [snap.slots.weapon.get("perm", false), snap.slots.weapon.get("kept_uid", ""), is_same(Save.tower_builds().back(), snap)])
	var builds: = Save.tower_builds().size()
	world.menus._end_leave( func(): pass)
	world.abandon_run()
	world.start_tower(builds - 1, 1)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var w = world.player.equipment.slots.weapon
	print("KEEPTOWER tower weapon=%s perm=%s sellable=%s" % [w.id, Equipment.is_perm(w), Equipment.can_sell(w)])
	get_tree().quit()





func _towerlist_shot(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save._tower().top = GameData.TOWER_FLOORS
	world.start_run("swordsman")
	var snap: Dictionary = RunSave.hero_snapshot(world)
	world.abandon_run()
	for b in Save.tower_builds().duplicate():
		Save.tower_builds().erase(b)
	for i in 10:
		var b: Dictionary = snap.duplicate(true)
		b["level"] = 100 + i
		Save.add_tower_build(b)
		if i % 3 == 0:
			Save.set_build_locked(Save.tower_builds()[-1], true)
	print("TOWERLIST builds=%d locked=%d" % [Save.tower_builds().size(), Save.locked_builds()])
	for sz in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		get_window().size = sz
		await get_tree().create_timer(0.5, true, false, true).timeout
		for hel in [false, true]:
			world.menus._set_tower_hel(hel)
			world.menus.show_tower()
			await get_tree().create_timer(0.8, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/tower_%s_%d.png" % [dir, "hel" if hel else "et", sz.y])
	world.menus._tower_tab = "locked"
	world.menus._set_tower_hel(false)
	world.menus.show_tower()
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/tower_locked.png" % dir)

	for id in ["knife", "cutter", "main_gauche", "bow", "composite_bow", "sword", "falchion", "blade", "axe", "battle_axe", "mace", "rod", "katar", "jur"]:
		if GameData.ITEMS.has(id):
			Save.add_to_storage(Equipment.make(id, 0), true)
	get_window().size = Vector2i(1280, 720)
	world.menus._endow_uid = ""
	world.menus._endow_scroll = 200
	world.menus.show_endow()
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	print("TOWERLIST endow scroll kept=%d" % world.menus._endow_scroll)
	get_viewport().get_texture().get_image().save_png("%s/endow.png" % dir)
	world.menus._endow_used_only = true
	world.menus.show_endow()
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/endow_used.png" % dir)
	get_tree().quit()






func _sharegear_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var menus: Menus = world.menus
	var shot: = func(name: String) -> void :
		await get_tree().create_timer(0.4, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	Save.storage().clear()
	Save.loadouts().clear()
	var odin: = Equipment.make("odin_blessing", 3)
	odin["refine"] = 10
	Save.add_to_storage(odin, true)
	var uid: = str(Save.storage()[-1].uid)
	Save.set_loadout_slot("swordsman", "armor", uid)
	Save.set_loadout_slot("acolyte", "armor", uid)
	print("SHARE owners=%s sw=%s aco=%s" % [Save.loadout_owners(uid), Save.loadout("swordsman").get("armor", ""), Save.loadout("acolyte").get("armor", "")])
	menus._run_class = "acolyte"
	menus.show_build_manager("acolyte")
	await get_tree().create_timer(0.6, true, false, true).timeout
	var bm: Node = menus.find_children("*", "VBoxContainer", true, false).filter( func(n): return n.get_script() == Menus.BuildManager)[0]
	bm._pick("slot:armor")
	await shot.call("1_bm_shared_armor")
	menus.close()

	for c in ["poring_card", "lunatic_card", "fabre_card", "willow_card"]:
		Save.add_card(c)
	Save.add_pet("poring")
	Save.add_pet("lunatic")
	menus._run_class = "swordsman"
	Save.set_equipped_cards(["poring_card", "lunatic_card"])
	Save.set_active_pet("poring")
	menus._run_class = "mage"
	print("SHARE mage first time: cards=%s pet=%s (kept the Swordsman's)" % [Save.equipped_cards(), Save.active_pet()])
	Save.set_equipped_cards(["fabre_card", "willow_card"])
	Save.set_active_pet("lunatic")
	menus._run_class = "swordsman"
	print("SHARE back to swordsman: cards=%s pet=%s" % [Save.equipped_cards(), Save.active_pet()])
	menus._run_class = "mage"
	print("SHARE back to mage: cards=%s pet=%s" % [Save.equipped_cards(), Save.active_pet()])
	Save.set_setting("class_setup", false)
	menus._run_class = "swordsman"
	print("SHARE option off, to swordsman: cards=%s pet=%s (unchanged)" % [Save.equipped_cards(), Save.active_pet()])
	Save.set_setting("class_setup", true)
	menus.show_options("game")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var sc: ScrollContainer = menus.find_children("OptionsScroll", "ScrollContainer", true, false)[0]

	var card: Control = null
	for l in menus.find_children("*", "Label", true, false):
		if str(l.text) == tr("Cada clase recuerda lo suyo"):
			card = l
	if card != null:
		sc.ensure_control_visible(card)
		await get_tree().process_frame
		sc.scroll_vertical += 120
	await shot.call("2_option")
	get_tree().quit()





func _startammo_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var menus: Menus = world.menus
	var shot: = func(name: String) -> void :
		await get_tree().create_timer(0.4, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	Menus._set_class_setting("start_ammo", "archer", {})
	for cid in ["archer", "gunslinger"]:
		menus._run_class = cid
		menus.show_build_manager(cid)
		await get_tree().create_timer(0.6, true, false, true).timeout
		var bm: Node = menus.find_children("*", "VBoxContainer", true, false).filter( func(n): return n.get_script() == Menus.BuildManager)[0]
		bm._pick("ammo")
		await shot.call("%s_1_default" % cid)

		var rows: Array = bm._right.find_children("*", "PanelContainer", true, false).filter( func(n): return n.get_parent() is VBoxContainer and n.get_parent().get_parent() is ScrollContainer)
		var ev: = InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = false
		rows[4].gui_input.emit(ev)
		await shot.call("%s_2_picked" % cid)
		print("STARTAMMO %s pick=%s kit=%s" % [cid, Player.start_ammo(cid), menus._kit_now(cid).get("ammo")])
		menus.close()

	var kit: Dictionary = menus._kit_now("archer")
	Menus._set_class_setting("start_ammo", "archer", {"arrows": "fire_arrow"})
	menus._kit_apply("archer", kit)
	print("STARTAMMO kit back: %s" % Player.start_ammo("archer"))
	world.start_run("archer")
	world.menus.close()
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("STARTAMMO run archer arrow=%s quiver=%d" % [world.player.arrow_id, world.player.quiver.size()])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/run_archer.png" % dir)
	Menus._set_class_setting("start_ammo", "thief", {"arrows": "silver_arrow"})
	var th: = Player.new()
	th.profile = Player.profile_of("thief")
	th.def = GameData.CLASSES.thief
	th.quiver.clear()
	for a in th.ammo():
		th.quiver.append(str(a))
	print("STARTAMMO thief bow start=%s" % th.start_arrow())
	th.free()
	get_tree().quit()






func _elemaster_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	if "nocore" in OS.get_cmdline_user_args():
		GameData.set_meta("core_off", true)
		world._core_on = false
	GameData.set_meta("no_spawn", true)
	world.start_run("mage")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	var hit: = func(element: String, status: String, slow: bool, fx: Dictionary) -> float:
		var e: = world.spawn_enemy("poring", p.position + Vector3(6, 0, 0), true)
		e.max_hp = 1000000000000.0
		e.hp = e.max_hp
		e.set_physics_process(false)
		if status != "":
			e.status = status
			e.status_time = 99.0
		if slow:
			e.slow_time = 99.0
		for k in ["frost_combo", "stone_combo", "earth_slow"]:
			p.effects.erase(k)
		for k in fx:
			p.effects[k] = fx[k]
		var before: float = e.hp
		world.damage_by = p
		world.damage_enemy(e, 1000.0, Vector3.ZERO, "skill", element)
		var dealt: float = before - e.hp
		world.enemies.erase(e)
		e.queue_free()
		return dealt
	var hw: Dictionary = GameData.ELEMENT_MASTERS.high_wizard
	var pr: Dictionary = GameData.ELEMENT_MASTERS.professor
	var rows: = [["water frozen", "water", "freeze", false, hw], ["wind frozen", "wind", "freeze", false, {}], ["earth stone", "earth", "stone", false, pr], 
		["fire stone", "fire", "stone", false, {}], ["earth slowed", "earth", "", true, pr], ["earth plain", "earth", "", false, pr], ["water plain", "water", "", false, hw]]
	for r in rows:

		var a: = 0.0
		var b: = 0.0
		for i in 40:
			seed(1000 + i)
			a += hit.call(r[1], r[2], r[3], {})
			seed(1000 + i)
			b += hit.call(r[1], r[2], r[3], r[4])
		print("ELEMASTER core=%s %-13s without=%.0f with=%.0f x%.3f" % [world._core_on, r[0], a, b, b / maxf(1.0, a)])
	world.abandon_run()
	get_tree().quit()









func _hordesurvive_test(only: Array) -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	var opt: = func(k: String, dflt: float) -> float: return float(only[only.find(k) + 1]) if only.has(k) else dflt
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(str(only[only.find("build") + 1])))
	var cid: = str(d.class_id)
	var skills: = []
	for id in d.skills:
		skills.append([id, int(d.skills[id])])
	var slots: = {}
	for k in GameData.EQUIP_SLOTS:
		var it = d.gear.get(k)
		slots[k] = (it as Dictionary).duplicate(true) if it is Dictionary else null
	var jpath: = 0
	var jobs: Array = GameData.job_paths(cid)
	for i in jobs.size():
		if str(jobs[i].get("id", "")) == str(d.job) or str((jobs[i].get("trans", {}) as Dictionary).get("id", "")) == str(d.job):
			jpath = i
	var snap: = {"stage": str(d.stage_id), "danger": int(d.danger), "class": cid, "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
		"skills": skills, "stats": d.stats, "base_stats": {}, "cards": d.cards, "job2": str(d.job) != "", "job_path": jpath, "slots": slots, 
		"card_bag": [], "ores": {"oridecon": 0, "elunium": 0}, "quiver": [], "arrow": "", "gods": [], "rerolls": 0, "banishes": 0, 
		"banished": [], "revives": 0, "karma": {}, "stats_v3": true}
	if not Save.data.has("pacts") or not Save.data.pacts is Dictionary:
		Save.data["pacts"] = {}
	Save.data.pacts[cid] = d.pacts
	Save.data["max_danger"] = GameData.DANGER_MAX
	for st in GameData.STAGES:
		Save.data.stages[st] = true
	var sid: = str(d.stage_id) if GameData.STAGES.has(str(d.stage_id)) else "payon"
	var danger: = int(opt.call("danger", float(d.danger)))


	if only.has("map"):
		world.set_stage(sid)
		world.danger = danger
		world.start_run(cid)
	else:


		GameData.set_meta("horde_log", true)
		var hbars: = {"crowd": int(opt.call("crowd", 0.0)), "might": int(opt.call("might", 0.0)), "chaos": int(opt.call("chaos", 0.0))}
		world.start_horde(cid, sid, danger, int(opt.call("frenzy", 0.0)), str(only[only.find("mix") + 1]) if only.has("mix") else "", hbars)
		var mobs: = {}
		for s in world.stage.spawns:
			mobs[str(s.mob)] = float(s.every)
		print("HORDESURV mix=%s spawns=%s cards=%d" % [world.horde_mix, str(mobs), GameData.horde_cards(world.stage_id, world.horde_mix).size()])
	world.menus.auto_pick = true
	world.autopilot = true
	await get_tree().create_timer(0.5, true, false, true).timeout
	RunSave.apply_hero(world, snap, null, false)
	var p: Player = world.player
	p.pacts = d.pacts
	p.dishes = d.get("dishes", [])
	if p.equipment.slots.get("soul") != null:
		p.equipment.soul_open = true
	p.recompute()
	p.hp = p.max_hp
	if only.has("nocap"):
		p.heal_cap = 0.0

	if only.has("bench"):
		world._smoke_seconds = 1000000000000.0
		world._bench_report()


	if only.has("from"):
		world.time = opt.call("from", 0.0) * 60.0
	print("HORDESURV start hp=%.0f / %.0f erode=%.2f cap=%.3f budget=%.0f" % [p.hp, p.max_hp, p.heal_erode, p._cap_now, p._heal_budget])
	var a = world.arcade
	print("HORDESURV %s %s lv=%d hp=%.0f danger=%d (%s) map=%s frenzy=%d" % [cid, d.job, p.level, p.max_hp, world.danger, GameData.danger_name(world.danger), 
		world.map.map_name, world.horde_frenzy])
	var ts: float = opt.call("ts", 3.0)
	var cap: float = opt.call("cap", 60.0) * 60.0
	var next_log: = world.time + 120.0
	var taken0: float = p.run_taken
	var healed0: float = p.run_healed
	var low: = 1.0
	var fails: = 0
	var was_failed: = false
	var dir: = str(only[only.find("shots") + 1]) if only.has("shots") else ""
	while world.running and world.time < cap:
		Engine.time_scale = ts
		world.menus.close()
		get_tree().paused = false
		await get_tree().process_frame
		low = minf(low, p.hp / maxf(1.0, p.max_hp))

		if p.hp <= 0.0 and int(world.time * 1.0) != int(p.get_meta("zero_seen", -1)):
			p.set_meta("zero_seen", int(world.time))
			print("HORDESURV ZERO t=%.1f hp=%.0f fell=%s downed=%s revives=%d invuln=%.2f immortal=%s choosing=%s powers=%s" % [world.time, p.hp, p.fell, p.downed, 
				p.revives, p._invuln, p.is_immortal(), p.choosing, p.powers.keys()])


		if only.has("treasure") and a != null and a._order == "treasure" and a._order_left > 0.0:
			p.position = Vector3(a._spot.x, p.position.y, a._spot.z)
		if a != null and a._failed and not was_failed:
			fails += 1
		was_failed = a != null and a._failed
		if world.time >= next_log:
			next_log += 120.0
			print("HORDESURV t=%s hp=%.0f%% low=%.0f%% kills=%d streak=%d x%.1f pts=%d alive=%d orders_failed=%d taken=%.0f%% healed=%.0f%% (of max HP, 2 min)" % [UiKit.time_text(world.time), 
				100.0 * p.hp / p.max_hp, 100.0 * low, world.kills, a.streak if a != null else 0, a.mult() if a != null else 1.0, 
				a.points(world.danger) if a != null else 0, world.enemies.size(), fails, 
				100.0 * (p.run_taken - taken0) / p.max_hp, 100.0 * (p.run_healed - healed0) / p.max_hp])
			taken0 = p.run_taken
			healed0 = p.run_healed

			var kinds: = {}
			for pk in world.pickups:
				var kk: = str(pk.get("kind", "?")) + ("+pull" if pk.get("pull", false) else "")
				kinds[kk] = int(kinds.get(kk, 0)) + 1
			print("HORDEGROUND t=%s %s" % [UiKit.time_text(world.time), str(kinds)])

			print("HORDEPAY t=%s lv=%d xp=%s zeny=%s cards=%d gear=%d crumbs=%d" % [UiKit.time_text(world.time), p.level, String.num_scientific(p.xp_gained), String.num_scientific(float(world.run_zeny)), 
				world.run_cards.size(), p.equipment.bag.size(), int(world.run_materials.get("star_crumb", 0))])
			low = 1.0
			if dir != "" and int(world.time) % 600 < 120:
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/t%d.png" % [dir, int(world.time / 60.0)])
	Engine.time_scale = 1.0
	print("HORDEPAY END t=%s lv=%d xp=%s zeny=%s cards=%d gear=%d crumbs=%d" % [UiKit.time_text(world.time), p.level, String.num_scientific(p.xp_gained), String.num_scientific(float(world.run_zeny)), 
		world.run_cards.size(), p.equipment.bag.size(), int(world.run_materials.get("star_crumb", 0))])
	print("HORDEPAY MVP cards=%d" % world.run_cards.filter( func(c): return GameData.is_mvp_card(str(c.id))).size())
	print("HORDESURV END t=%s alive=%s kills=%d best_streak=%d pts=%d copies=%d felled_by=%s" % [UiKit.time_text(world.time), world.running, world.kills, 
		a.best if a != null else 0, a.points(world.danger) if a != null else 0, 
		GameData.horde_copies(GameData.horde_copy_kills(world.kills, world.horde_late_kills), world.danger), p.death_by])
	world.abandon_run()
	get_tree().quit()







func _hordearcade_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)

	var wait: = func(t: float, heal: = true, calm: = false) -> void :
		var end: = Time.get_ticks_msec() + int(t * 1000.0)
		while Time.get_ticks_msec() < end:
			world.menus.close()
			get_tree().paused = false
			if heal and world.player != null:
				world.player.hp = world.player.max_hp
			if calm:
				for e in world.enemies:
					if is_instance_valid(e):
						e.damage = 0.0
			await get_tree().process_frame
	var shot: = func(n: String) -> void :
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(dir + "/" + n + ".png")
	await get_tree().create_timer(1.0, true, false, true).timeout

	world.start_horde("mage", "pay_cave", 5, 2)
	world.menus.auto_pick = true
	await wait.call(1.0)
	var p: Player = world.player
	var a = world.arcade
	print("HORDEARC frenzy level=%d time_scale=%.2f points_k=%.2f maps_frenzy=%s" % [world.horde_frenzy, Engine.time_scale, a.frenzy_k, world.frenzy])
	await wait.call(12.0)
	print("HORDEARC start arcade=%s kills=%d streak=%d mult=%.1f score=%.0f points=%d" % [a != null, world.kills, a.streak, a.mult(), a.score, a.points(world.danger)])

	a.streak = 450
	a._next = "move"
	a._next_in = 4.5
	a._blast_in = 999.0
	await wait.call(4.4, true, true)
	print("HORDEARC warned=%s rows=%s dbm_visible=%s title=%s" % [a._warned, a.dbm_entries().map( func(e): return [e.name, snappedf(e.left, 0.1), e.now]), 
		world.hud.alerts._win.visible, world.hud.alerts._title.text])
	await shot.call("1_warn")
	await wait.call(0.3, true, true)
	p.hp = p.max_hp
	var hp0: = p.hp
	await wait.call(2.0, false, true)
	await shot.call("2_move_order")
	print("HORDEARC move order=%s failed=%s streak=%d hp_lost=%.1f%% what=%s" % [a._order, a._failed, a.streak, 100.0 * (hp0 - p.hp) / p.max_hp, p.death_by])
	await wait.call(12.0)
	a.streak = 300
	a._next = "still"
	a._next_in = 0.2
	await wait.call(1.0)
	var during: int = a.streak
	await wait.call(11.0)
	print("HORDEARC still order_was_on=%s streak %d -> %d (perfect +%d) mult=%.1f" % [during > 0, 300, a.streak, a.streak - during, a.mult()])
	a._blast_in = 0.1
	var s0: int = a.streak
	await wait.call(0.5, true, true)
	hp0 = p.hp
	var taken0: float = p.run_taken
	await wait.call(1.5, false, true)
	print("HORDEARC blast streak %d -> %d hp_lost=%.1f%% taken=%.0f shield=%.0f max_hp=%.0f blast_in=%.1f" % [s0, a.streak, 100.0 * (hp0 - p.hp) / p.max_hp, p.run_taken - taken0, p.shield, p.max_hp, a._blast_in])

	a._blast_in = 999.0


	for kind in ["treasure", "out", "tide", "mark", "dark"]:
		a.streak = 250
		a._next = kind
		a._next_in = 0.1
		await wait.call(0.6, true, true)
		if kind == "treasure":
			await shot.call("4_treasure")
		hp0 = p.hp
		var taken_k: float = p.run_taken
		var left: float = a._order_left

		var ts: = Engine.time_scale
		if kind == "tide":
			await wait.call((left - 1.6) / ts, false, true)
			await shot.call("5_tide")
			for step in 6:
				var near: = 999.0
				var running: = 0
				for e in a._tide_mobs:
					if is_instance_valid(e) and not e.dead:
						if e.tide_t > 0.0:
							running += 1
						near = minf(near, Vector2(e.position.x - p.position.x, e.position.z - p.position.z).length())
				print("HORDEARC  tide out=%s mobs=%d running=%d nearest=%.1f left=%.2f" % [a._tide_out, a._tide_mobs.size(), running, near, a._order_left])
				await wait.call(0.3 / ts, false, true)
		elif kind == "mark":
			await wait.call(2.2 / ts, false, true)
			await shot.call("6_mark")
			await wait.call((left - 1.9) / ts, false, true)
		elif kind == "dark":
			await wait.call(1.0 / ts, true, true)
			await shot.call("7_dark")
			await wait.call((left - 0.7) / ts, true, true)
		else:
			await wait.call((left + 0.3) / ts, false, true)
		print("HORDEARC %s order_time=%.1f spot_dist=%.1f taken=%.1f%% streak=%d failed=%s dark_layer=%s" % [kind, left, 
			Vector2(p.position.x - a._spot.x, p.position.z - a._spot.z).length(), 100.0 * (p.run_taken - taken_k) / p.max_hp, a.streak, a._failed, 
			a._dark != null])
		p.hp = p.max_hp
		await wait.call(0.5, true, true)

	a.streak = 250
	var z0: int = world.run_zeny
	a._next = "treasure"
	a._next_in = 0.1
	await wait.call(0.4, true, true)
	p.position = a._spot
	await wait.call(0.3, true, true)
	print("HORDEARC treasure reached order=%s streak 250 -> %d zeny +%d" % [a._order, a.streak, world.run_zeny - z0])

	a._next = "move"
	a._next_in = 0.1
	await wait.call(0.3, true, true)
	var taken1: float = p.run_taken
	var hits: = 0
	var end: = Time.get_ticks_msec() + 5300
	var last_hp: = p.hp
	while Time.get_ticks_msec() < end:
		world.menus.close()
		get_tree().paused = false
		for e in world.enemies:
			if is_instance_valid(e):
				e.damage = 0.0
		await get_tree().process_frame
		if p.hp < last_hp - 0.5:
			hits += 1
		p.hp = p.max_hp
		last_hp = p.hp
	print("HORDEARC move 5s still: hits=%d (of %d ticks) total=%.0f%% of max HP" % [hits, roundi(5.0 / 0.5), 100.0 * (p.run_taken - taken1) / p.max_hp])

	var pace: = func() -> float:

		var mobs: Array = []
		var was: Array = []
		for e in world.enemies:
			if is_instance_valid(e) and not e.dead:
				mobs.append(e)
				was.append(e.position)
		await wait.call(1.0, true, true)
		var sum: = 0.0
		var n: = 0
		for i in mobs.size():
			var e = mobs[i]
			if is_instance_valid(e) and not e.dead:
				sum += Vector2(e.position.x - was[i].x, e.position.z - was[i].z).length()
				n += 1
		return sum / maxf(1.0, n)
	a._next = "rush"
	a._next_in = 0.1
	await wait.call(0.4, true, true)
	var rush_order: String = a._order
	var rush_k: float = a.rush
	var fast: float = await pace.call()
	await wait.call(a._order_left + 0.3, true, true)
	var calm_pace: float = await pace.call()
	print("HORDEARC rush order=%s speed_x=%.2f crowd m/s in it=%.2f after=%.2f rush_after=%.1f" % [rush_order, rush_k, fast, calm_pace, a.rush])
	await shot.call("3_panel")
	world.time = GameData.HORDE_TIME * 0.9
	var skilled: = 0
	var seen: = 0
	await wait.call(6.0)
	for e in world.enemies:
		if is_instance_valid(e) and not e.dead:
			seen += 1
			if not e.affixes.is_empty():
				skilled += 1
	print("HORDEARC late alive=%d with_skills=%d panel=%s | %s" % [seen, skilled, world.hud._boss_title.text, world.hud._boss_elem.text])


	world.time = GameData.HORDE_TIME + 300.0
	var kills0: int = world.kills
	await wait.call(3.0, true, true)
	var fresh: Array = world.enemies.filter( func(e): return is_instance_valid(e) and not e.dead and e.max_hp > 0.0)
	var hp_avg: = 0.0
	for e in fresh:
		hp_avg += e.max_hp
	await shot.call("8_endless")
	print("HORDEARC endless running=%s announced=%s late_kills=%d of %d copy_kills=%d over_min=%.1f header=%s|%s alive=%d avg_hp=%.0f" % [world.running, world._horde_endless, 
		world.horde_late_kills, world.kills - kills0, GameData.horde_copy_kills(world.kills, world.horde_late_kills), GameData.horde_over(world.time), 
		world.hud._horde_head._time.text, world.hud._horde_head._mode.text, fresh.size(), hp_avg / maxf(1.0, fresh.size())])

	p.take_damage(p.max_hp * 50.0, world, null, true)
	var t_end: = Time.get_ticks_msec() + 2500
	while Time.get_ticks_msec() < t_end:
		await get_tree().process_frame
	await shot.call("9_fall")
	print("HORDEARC endless fall running=%s hp=%.0f" % [world.running, p.hp])
	world.abandon_run()
	get_tree().quit()






func _elitebrain_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	for danger in [1, 3]:
		world.start_run("swordsman")
		world.danger = danger
		world.menus.close()
		get_tree().paused = false
		var p: Player = world.player
		var hits: = {}
		var foes: = []
		for k in ["feroz", "gigante", "veloz"]:
			var e: = world.spawn_enemy("poring", p.position + Vector3(8, 0, randf_range(-2, 2)), true, false, k)
			if e != null:
				e.max_hp = 1e+15
				e.hp = e.max_hp
				e.damage = 10.0
				foes.append([k, e])
		var started: = {}
		var t: = 0.0
		while t < 25.0:
			await get_tree().process_frame
			t += get_process_delta_time()
			p.hp = p.max_hp
			world.menus.close()
			get_tree().paused = false
			for f in foes:
				var e: Enemy = f[1]
				if e.brain == null:
					continue
				var st: String = e.brain._state
				var key: String = f[0] + ":" + st
				if st == "chase" and e.get_meta("last_st", "") in ["windup", "slam"] and e.hold > 0.5:
					started[f[0] + ":broken"] = int(started.get(f[0] + ":broken", 0)) + 1
				if st != "chase" and e.get_meta("last_st", "") != st:
					started[key] = int(started.get(key, 0)) + 1
				e.set_meta("last_st", st)
		print("ELITEBRAIN danger=%d brains=%s started=%s" % [danger, foes.map( func(f): return [f[0], f[1].brain != null]), started])

		for how in ["stun", "push"]:
			var e: Enemy = foes[0][1]
			e.position = p.position + Vector3(7, 0, 0)
			e.brain._state = "chase"
			e.brain._timer = 0.0
			e.brain._last = "slam"
			var waited: = 0
			while e.brain._state != "windup" and waited < 200:
				await get_tree().process_frame
				world.menus.close()
				get_tree().paused = false
				waited += 1
			if how == "stun":
				e.status = "stun"
				e.status_time = 0.3
			else:

				world.damage_by = world.player
				world.damage_enemy(e, 1.0, Vector3(4.0, 0, 0), "skill", "neutral")
				print("ELITEBRAIN  pushed knock=%.2f state=%s" % [e.knock.length(), e.brain._state])
			var broke: = false
			for i in 60:
				await get_tree().process_frame
				world.menus.close()
				get_tree().paused = false
				if e.hold > 0.5 and e.brain._state == "chase":
					broke = true
			print("ELITEBRAIN break %s windup_seen=%s broke=%s" % [how, waited < 200, broke])
		world.abandon_run()
	world.danger = 1
	get_tree().quit()






func _shadowflee_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("thief")
	var p: Player = world.player
	var paths: = GameData.job_paths("thief")
	for i in paths.size():
		if str(paths[i].id) == "assassin":
			p.job_change(i)
	p.skills["improve_dodge"] = {"level": 5, "cd": 0.0}
	p.skills["cloaking"] = {"level": 5, "cd": 999.0}
	var mob: = world.spawn_enemy("poring", p.position + Vector3(30, 0, 0), true)
	var mvp: = world.spawn_enemy("golden_bug", p.position + Vector3(-30, 0, 0), true)
	for e in [mob, mvp]:
		e.set_physics_process(false)
		e.set_process(false)
	var trial: = func(from: Enemy, pierce: bool) -> Array:
		var landed: = 0
		var lost: = 0.0
		for i in 3000:
			p.hp = p.max_hp
			p._invuln = 0.0
			var before: = p.hp
			p.take_damage(p.max_hp * 0.01, world, from, pierce)
			if p.hp < before:
				landed += 1
				lost += before - p.hp
		return [snappedf(landed / 3000.0, 0.01), snappedf(lost / maxf(1.0, landed) / p.max_hp * 100.0, 0.001)]
	for agi in [0, 40, 80]:
		for unlucky in [1.0, 0.0]:
			p.stats.agi = agi
			p.luck_mult = unlucky
			p.recompute()
			for on in [true, false]:
				p.effects["shadow_flee"] = GameData.skill_value("improve_dodge", "shadow_flee", 5) if on else 0.0
				print("SHADOWFLEE agi=%d unlucky=%s shadow=%s flee_raw=%.3f dodge=%.3f | mob %s | mvp %s | mech %s" % [agi, unlucky < 1.0, on, 
					p.flee_raw, p.dodge, trial.call(mob, false), trial.call(mvp, false), trial.call(mvp, true)])
	p.luck_mult = 1.0
	p.stats.agi = 40
	p.recompute()
	p.cloak_until = world.clock + 999.0
	print("SHADOWFLEE cloak mob %s | mvp %s | mech %s" % [trial.call(mob, false), trial.call(mvp, false), trial.call(mvp, true)])
	p.cloak_until = -99.0
	print("SHADOWFLEE nocloak mob %s | mvp %s | mech %s" % [trial.call(mob, false), trial.call(mvp, false), trial.call(mvp, true)])
	print("SHADOWFLEE cloak_s lv1=%s lv5=%s desc_ok=%s" % [GameData.skill_value("cloaking", "cloak", 1), GameData.skill_value("cloaking", "cloak", 5), 
		GameData.SKILLS.improve_dodge.desc.length()])
	world.abandon_run()
	get_tree().quit()





func _thiefbow_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	var paths: = GameData.job_paths("thief")
	for target in ["assassin", "rogue"]:
		world.start_run("thief")
		var p: Player = world.player
		p.equipment.slots.weapon = Equipment.make("composite_bow", 0)
		p.recompute()
		print("THIEFBOW thief allowed=%s ranged=%s ammo=%s view=%s" % [GameData.weapon_allowed("thief", "", "composite_bow"), p.def.basic.get("ranged", false), p.def.get("ammo", ""), str(p.weapon_view()[0]) if p.has_method("weapon_view") else "?"])
		for i in paths.size():
			if str(paths[i].id) == target:
				p.job_change(i)
		var w = p.equipment.slots.weapon
		print("THIEFBOW %s weapon=%s in_bag=%s ranged=%s" % [target, w.id if w != null else "-", p.equipment.bag.any( func(it): return str(it.id) == "composite_bow"), p.def.basic.get("ranged", false)])
		world.abandon_run()
	get_tree().quit()




func _featured_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	for sid in GameData.STAGES:
		Save.data.stages[sid] = true
	var now: = GameData.featured_stage()
	world.set_stage("payon")
	world.menus.show_server_select("swordsman")
	await get_tree().create_timer(1.2, true, false, true).timeout
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(dir + "/featured.png")
	for w in world.menus.find_children("*", "WorldSelect", true, false):
		print("FEATURED text=", w._featured_text())
	var run: = func(sid: String, picks: = {}, tower: = 0) -> Array:
		world.set_stage(sid)
		world.resume_picks = picks
		world.tower_start = tower
		world.start_run("swordsman")
		world.tower_start = 0
		return [world.featured, snappedf(world.player.hard_loot, 0.01), world.drop_rate(world.player), snappedf(world.player.equipment.legend_bonus, 0.0001)]
	print("FEATURED now=%s run=%s other=%s resumed_before_its_turn=%s resumed_after=%s tower=%s" % [now, run.call(now), run.call(GameData.featured_stage(2)), 
		run.call(now, {"featured": false}), run.call(GameData.featured_stage(2), {"featured": true}), run.call(now, {}, 5)])
	get_tree().quit()






func _mapsets_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var count: = {}
	for sid in GameData.STAGES:
		for set_id in GameData.stage_sets(sid):
			count[set_id] = int(count.get(set_id, 0)) + 1
	var legend_sets: = GameData.SETS.keys().filter( func(k): return GameData.SETS[k].has("more"))
	var bad: = legend_sets.filter( func(k): return int(count.get(k, 0)) != 2)
	var empty: = GameData.STAGES.keys().filter( func(s): return GameData.stage_sets(s).is_empty())
	print("MAPSETS sets=%d maps=%d not_on_two=%s maps_without=%s" % [legend_sets.size(), GameData.STAGES.size(), bad, empty])
	world.set_stage("payon")
	world.start_run("swordsman")
	print("MAPSETS start_run payon -> %s" % [Equipment.map_sets])
	var eq: Equipment = world.player.equipment
	eq.legend_bonus = 1.0
	var wrong: = 0
	var pieces: = 0
	var other: = 0
	for sid in GameData.STAGES:
		Equipment.map_sets = GameData.stage_sets(sid)
		var seen: = {}
		for i in 400:
			var it: = eq.roll_item(900.0, 2 if i % 2 == 0 else 0)
			var ls: = GameData.legend_set_of(str(it.id))
			if ls != "":
				pieces += 1
				seen[ls] = true
				if not Equipment.map_sets.has(ls):
					wrong += 1
			elif Equipment.is_legendary(it):
				other += 1
		print("MAPSETS %s sets=%s seen=%s" % [sid, Equipment.map_sets, seen.keys()])
	print("MAPSETS rolls: set pieces=%d wrong_map=%d other legendaries=%d" % [pieces, wrong, other])



	var keep_class: = eq.class_id
	var keep_job: = eq.job_id
	for red in [0.0, GameData.LEGENDARY_REDIRECT, 1.0]:
		eq.legend_redirect = red
		var got_n: = 0
		var rolls: = 0
		var own_n: = 0
		var set_n: = 0
		for c in GameData.CLASSES:
			eq.class_id = str(c)
			eq.job_id = ""
			for sid in GameData.STAGES:
				Equipment.map_sets = GameData.stage_sets(sid)
				for i in 60:
					var it: = eq.roll_item(900.0, 2)
					rolls += 1
					if Equipment.is_legendary(it):
						got_n += 1
						if GameData.legend_set_of(str(it.id)) != "":
							set_n += 1
						elif str(GameData.ITEMS[str(it.id)].get("slot", "")) in ["weapon", "shield"]:
							own_n += 1
		print("MAPSETS redirect %.1f: legendaries %d / %d rolls (%.1f%%), set pieces %d, weapons/shields %d" % [red, got_n, rolls, 100.0 * got_n / rolls, set_n, own_n])
	eq.legend_redirect = GameData.LEGENDARY_REDIRECT
	eq.class_id = keep_class
	eq.job_id = keep_job
	Equipment.map_sets = []
	var any: = {}
	for i in 3000:
		var ls: = GameData.legend_set_of(str(eq.roll_item(900.0, 2).id))
		if ls != "":
			any[ls] = true
	print("MAPSETS off the maps: %d sets seen" % any.size())


	for where in [["payon", GameData.stage_sets("payon")], ["off", []], ["prontera", GameData.stage_sets("prontera")]]:
		Equipment.map_sets = where[1]
		var odin_n: = 0
		var legends: = 0
		for i in 20000:
			var it: = eq.roll_item(900.0, 2)
			legends += 1 if Equipment.is_legendary(it) else 0
			odin_n += 1 if GameData.legend_set_of(str(it.id)) == "odin_grace" else 0
		print("MAPSETS rate %s: odin pieces=%d legendaries=%d / 20000" % [where[0], odin_n, legends])

	eq.legend_bonus = 0.0
	Equipment.map_sets = GameData.stage_sets("payon")
	var sure_ok: = 0
	for i in 5:
		world._drop_chest(world.player.position + Vector3(2, 0, 0), 2, 3, "", true)
		var chest: Dictionary = world.pickups.back()
		chest["sure_set"] = true
		var before: = Save.storage().size() + eq.bag.size()
		var had: = eq.legend_found
		world._collect(chest, world.player)
		await get_tree().create_timer(0.3, true, false, true).timeout
		if world.menus._mode == "chest":
			world.menus._close_chest()
		if eq.legend_found > had:
			sure_ok += 1
	var got: = []
	for slot in eq.slots:
		if eq.slots[slot] != null:
			got.append(eq.slots[slot])
	got.append_array(eq.bag)
	var odin: = got.filter( func(it): return it is Dictionary and GameData.legend_set_of(str(it.id)) == "odin_grace").size()
	print("MAPSETS finale chests with a legendary=%d/5, Gracia de Odin pieces in gear+bag=%d" % [sure_ok, odin])

	world.abandon_run()
	await get_tree().create_timer(0.8, true, false, true).timeout
	var info: Dictionary = world.menus._set_info("odin_mask")
	print("MAPSETS card drops=%s" % info.get("drops", ""))
	var card: = HoverCard.set_block(info, true, 260.0)
	var layer: = CanvasLayer.new()
	layer.layer = 120
	add_child(layer)
	var bg: = ColorRect.new()
	bg.color = Color(0.97, 0.97, 1.0)
	bg.size = Vector2(300, 260)
	layer.add_child(bg)
	card.position = Vector2(20, 20)
	layer.add_child(card)
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/set_card.png" % dir)
	layer.queue_free()
	world.menus._picked_stage = "abbey"
	world.menus.show_server_select("swordsman")
	await get_tree().create_timer(1.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/world.png" % dir)
	get_tree().quit()






func _picks_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("mage")
	var p: Player = world.player
	var windows: = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0}
	var worth_sum: = 0
	var steps: = 0
	var start: = p.level
	var bad: = 0
	for lv in 399:
		p.grant_levels(1)
		while p.pending_levels > 0:
			var w: = p.pick_value()
			var choices: = p.build_choices()
			if choices.is_empty():
				p.pending_levels = 0
				break
			var c: Dictionary = choices[0]
			if int(c.get("mult", 1)) != w:
				bad += 1
			windows[w] = int(windows[w]) + 1
			worth_sum += w
			if str(c.kind) in ["skill", "stat"]:
				steps += int(c.level) - int(c.get("from", int(c.level) - 1))
			p.apply_choice(c, world)
			p.pending_levels -= 1
			p.offer = []
		if p.level in [2, 3, 4, 5, 98, 99, 100, 101, 102, 199, 200, 201, 202, 203, 299, 300, 301, 305]:
			print("PICKS lv=%d bank=%d windows=%s" % [p.level, p.level_bank, windows])
	print("PICKS level %d -> %d: windows %s = %d (was %d), worth %d + bank %d = %d levels, steps %d, mult mismatches %d" % [start, p.level, windows, int(windows[1]) + int(windows[2]) + int(windows[3]) + int(windows[4]) + int(windows[5]), p.level - start, worth_sum, p.level_bank, worth_sum + p.level_bank, steps, bad])
	var sk: = 0
	for id in p.skills:
		sk += int(p.skills[id].level)
	var st: = 0
	for id in p.stats:
		st += int(p.stats[id])
	print("PICKS skill levels %d, stat points %d, HUD job lv %d" % [sk, st, maxi(1, p.level - p.unpicked_levels())])

	var i: = OS.get_cmdline_user_args().find("--picks-test")
	if i >= 0 and OS.get_cmdline_user_args().size() > i + 1:
		var dir: = str(OS.get_cmdline_user_args()[i + 1])
		DirAccess.make_dir_recursive_absolute(dir)
		p.grant_levels(3)
		world.menus.show_level_up(world.level_choices())
		await get_tree().create_timer(1.2, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/levelup_x3.png" % dir)
	get_tree().quit()






func _backups_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var cloud: Node = world.cloud
	cloud.set_meta("no_restart", true)
	var stem: = Save.PATH.get_file().get_basename()

	for n in DirAccess.get_files_at(cloud.BACKUP_DIR):
		if str(n).begins_with(stem + "_"):
			DirAccess.remove_absolute(cloud.BACKUP_DIR.path_join(str(n)))
	var put: = func(zeny: int, runs: int, secs: float):
		Save.data.zeny = zeny
		Save.data.stats.runs = runs
		Save.data.stats.play_time = secs
	put.call(12345, 50, 9000.0)
	cloud._keep_local()
	await get_tree().create_timer(1.1, true, false, true).timeout
	put.call(999, 60, 15000.0)
	cloud._keep_local()
	put.call(1, 70, 20000.0)
	var items: Array = cloud.backups()
	print("BACKUPS listed=%d first_zeny=%d" % [items.size(), int(items[0].summary.zeny) if not items.is_empty() else -1])
	world.menus.show_cloud_backups()
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/backups.png" % dir)
	var ok: bool = cloud.restore_backup(str(items.back().path))
	print("BACKUPS restored=%s zeny=%d runs=%d (want 12345, 50) copies now=%d" % [ok, int(Save.data.zeny), int(Save.data.stats.runs), cloud.backups().size()])
	for n in DirAccess.get_files_at(cloud.BACKUP_DIR):
		if str(n).begins_with(stem + "_"):
			DirAccess.remove_absolute(cloud.BACKUP_DIR.path_join(str(n)))
	get_tree().quit()





func _bigstats_shot(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(1.5, true, false, true).timeout
	var p: Player = world.player
	p.dmg_mult = 2200000000.0 / maxf(1.0, p.basic_atk())
	p.armor = 1234567.0
	p.max_hp = 3400000000000.0
	p.hp = p.max_hp
	world.menus.show_status()
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/status.png" % dir)
	print("BIGSTATS atk=%s def=%s hp=%s" % [RoStatusWindow.big(p.basic_atk() * p.dmg_mult), RoStatusWindow.big(p.armor), RoStatusWindow.big(p.max_hp)])
	get_tree().quit()








func _flicker_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	Save.set_setting("onboarded", true)
	world.start_run("swordsman")
	await get_tree().create_timer(1.5, true, false, true).timeout
	var p: Player = world.player
	var v: = RoVisual.new()
	world.add_child(v)
	v.setup(p.visual.ro, Color.WHITE, 44)
	v.sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	v.sprite.render_priority = GameData.HERO_PRIORITY
	v.sprite.modulate = Color(1.0, 0.35, 0.35)
	v.show_through(0.6, 15)
	v.hold_idle = true
	v.dir = 2
	for mode in ["same", "now"]:
		var at: = p.visual.sprite.position if mode == "same" else v.stand
		v.sprite.position = at
		v.ghost.position = at
		var seen: = {}
		var reds: Array[int] = []
		for i in 40:
			v.global_position = p.visual.global_position
			await RenderingServer.frame_post_draw
			var img: = get_viewport().get_texture().get_image()
			var c: = get_viewport().get_camera_3d().unproject_position(p.visual.global_position)
			var crop: = img.get_region(Rect2i(int(c.x) - 60, int(c.y) - 130, 120, 150))

			var red: = 0
			for y in range(0, 150, 2):
				for x in range(0, 120, 2):
					var px: = crop.get_pixel(x, y)
					if px.r > 0.35 and px.r > px.g * 1.8 and px.r > px.b * 1.8:
						red += 1
			var top: = "copy" if red > 120 else "hero"
			if not seen.has(top):
				crop.save_png("%s/%s_%s.png" % [dir, mode, top])
			seen[top] = int(seen.get(top, 0)) + 1
			reds.append(red)
		print("FLICKER %s: on top %s, red pixels %s" % [mode, seen, reds])
	get_tree().quit()








func _pickpaths_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var shot: = func(name: String):
		await get_tree().create_timer(0.6, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	Save.set_setting("pick_order", {"swordsman": ["bash", "magnum_break"]})
	Save.set_setting("pick_paths", {})
	var menus: Menus = world.menus
	for t in 2:
		Menus._set_pick_path("swordsman", "target", t)
		menus.show_pick_order("swordsman")
		await shot.call("prep_tab%d" % t)
		print("PICKPATHS tab %d ids=%s" % [t, menus._prep_pick_ids("swordsman", Player.pick_key("swordsman", t), t)])
		for c in menus._root.get_children().slice(-2):
			c.queue_free()
		menus._mode = "closed"
	print("PICKPATHS split=%s order0=%s order1=%s" % [Player.pick_paths("swordsman"), Save.setting("pick_order", {}).get("swordsman@0"), Save.setting("pick_order", {}).get("swordsman@1")])
	var all: Dictionary = Save.setting("pick_order", {}).duplicate()
	all["swordsman@1"] = ["endure", "bash"]
	Save.set_setting("pick_order", all)
	Menus._set_pick_path("swordsman", "auto_job", true)
	Save.set_setting("onboarded", true)
	world.start_run("swordsman")
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.set_setting("endless_auto_pick", true)
	var p: Player = world.player
	print("PICKPATHS before key=%s order=%s" % [p.pick_cid(), p.pick_order()])
	p.level = GameData.JOB_CHANGE_LEVEL
	await get_tree().create_timer(2.0, true, false, true).timeout
	await shot.call("run_after")
	print("PICKPATHS after job=%s path=%d mode=%s paused=%s key=%s order=%s" % [p.job_name(), p.job_path, menus._mode, get_tree().paused, p.pick_cid(), p.pick_order()])
	menus.show_pick_order()
	await shot.call("run_window")
	get_tree().quit()




func _account_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout

	for t in ["login", "forgot", "recover"]:
		world.menus.show_account(t)
		await get_tree().create_timer(0.8, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/account_%s.png" % [dir, t])
		for c in world.menus.get_children():
			if c is CanvasLayer and c.has_method("close"):
				c.queue_free()
	Save.set_setting("cloud_user", "Tester")
	Save.set_setting("cloud_secret", "test-only")
	for t in ["account", "change_pass", "change_q"]:
		world.menus.show_account(t)
		await get_tree().create_timer(0.8, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/account_%s.png" % [dir, t])
		for c in world.menus.get_children():
			if c is CanvasLayer and c.has_method("close"):
				c.queue_free()
	get_tree().quit()





func _xmascos_shot(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var gp = load("res://scripts/ui/gacha_panel.gd")
	var ids: Array = GameData.COSMETICS.keys().filter( func(id): return gp.in_pool(str(id), "christmas"))

	var only: = OS.get_cmdline_user_args().find("--only")
	var close: = only >= 0
	if close:
		ids = Array(str(OS.get_cmdline_user_args()[only + 1]).split(","))
	var layer: = CanvasLayer.new()
	layer.layer = 120
	add_child(layer)
	var page: = 0
	var i: = 0
	while i < ids.size():
		var bg: = ColorRect.new()
		bg.color = Color(0.85, 0.88, 0.95)
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		layer.add_child(bg)
		var grid: = GridContainer.new()
		grid.columns = 6
		grid.position = Vector2(8, 8)
		bg.add_child(grid)
		for k in 12:
			if i >= ids.size():
				break
			var id: = str(ids[i])
			i += 1
			var d: Dictionary = GameData.COSMETICS[id]
			for g in ["m", "f"]:
				var box: = VBoxContainer.new()
				grid.add_child(box)
				var lp = load("res://scripts/ui/look_preview.gd").new()
				lp.stage_size = Vector2(200, 280) if close else Vector2(200, 140)
				lp.show_controls = false
				var look: = {"gender": g, "hair": 2, "hair_color": 1, "cloth": 0}
				var body: = str(d.view) if str(d.slot) == "body" else "swordsman"
				var v: = Equipment.views_of({}, "swordsman", {} if str(d.slot) == "body" else {str(d.slot): id})
				lp.setup(body, "", look, str(v.head), v.extras)
				lp.dir = (4 if g == "m" else 0) if close else (0 if g == "m" else 2)
				if close:
					lp.scale = Vector2(1.5, 1.5)
				box.add_child(lp)
				box.add_child(UiKit.label("%s (%s %s)" % [id, d.slot, d.rarity], 10, Color.BLACK))
		await get_tree().create_timer(1.0, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/xmas_%d.png" % [dir, page])
		page += 1
		bg.queue_free()
	layer.queue_free()
	get_tree().quit()





func _xmasgacha_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.add_coins(50)
	world.enter_town("swordsman")
	await get_tree().create_timer(4.0, true, false, true).timeout
	world.menus._gacha_season = "xmas"
	world.menus.show_gacha()
	await get_tree().create_timer(1.2, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/gacha_xmas.png" % dir)
	var gp = load("res://scripts/ui/gacha_panel.gd")
	print("XMASGACHA map=%s banner=%s" % [Town.map_name(), gp.banner])
	var by: = {}
	var outside: = 0
	for i in 2000:
		var p: Dictionary = gp.roll()
		by[p.rarity] = int(by.get(p.rarity, 0)) + 1
		if not gp.in_pool(str(p.id), "christmas"):
			outside += 1
	print("XMASGACHA christmas rolls %s, not christmas=%d, pool=%d" % [by, outside, GameData.COSMETICS.keys().filter( func(id): return gp.in_pool(str(id), "christmas")).size()])
	gp.banner = ""
	var leak: = 0
	for i in 2000:
		var p: Dictionary = gp.roll()
		if str(GameData.COSMETICS[p.id].get("event", "")) == "christmas":
			leak += 1
	print("XMASGACHA machine rolls with christmas items=%d" % leak)
	get_tree().quit()





func _outfit_poses(view: String, dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var layer: = CanvasLayer.new()
	layer.layer = 120
	add_child(layer)
	var bg: = ColorRect.new()
	bg.color = Color(0.85, 0.88, 0.95)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var grid: = GridContainer.new()
	grid.columns = 7
	grid.position = Vector2(8, 8)
	bg.add_child(grid)
	var poses = load("res://scripts/ui/look_preview.gd").POSES
	for g in ["m", "f"]:
		for i in poses.size():
			var box: = VBoxContainer.new()
			grid.add_child(box)
			var lp = load("res://scripts/ui/look_preview.gd").new()
			lp.stage_size = Vector2(176, 250)
			lp.show_controls = false
			lp.setup(view, "", {"gender": g, "hair": 2, "hair_color": 1, "cloth": 0}, "", [])
			lp._outfit = false
			lp.pose = i
			lp.dir = 0
			box.add_child(lp)
			box.add_child(UiKit.label("%s  %s" % [tr(str(poses[i][0])), "♂" if g == "m" else "♀"], 12, Color.BLACK, true))
	for k in 3:
		await get_tree().create_timer(0.7 if k == 0 else 0.22, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/pose_%d.png" % [dir, k])
	get_tree().quit()




func _keepview_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("swordsman")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var eq: Equipment = world.player.equipment
	for i in 30:
		eq.bag.append(eq.roll_item(600.0, 1))
	var m: Menus = world.menus
	m.show_equipment()
	await get_tree().create_timer(0.6, true, false, true).timeout
	var scs: Array = m._root.find_children("*", "ScrollContainer", true, false)
	for sc in scs:
		(sc as ScrollContainer).scroll_vertical = 120
	await get_tree().process_frame
	var buttons: = m._focusables()
	var mid: Control = buttons[buttons.size() / 2]
	mid.grab_focus()
	var before: = []
	for sc in scs:
		before.append((sc as ScrollContainer).scroll_vertical)
	print("KEEPVIEW before scrolls=%s focus=%s (%d of %d)" % [before, mid.get("text"), buttons.find(mid), buttons.size()])
	m.show_equipment()
	await get_tree().create_timer(0.4, true, false, true).timeout
	var after: = []
	for sc in m._root.find_children("*", "ScrollContainer", true, false):
		if not sc.is_queued_for_deletion():
			after.append((sc as ScrollContainer).scroll_vertical)
	var f: = get_viewport().gui_get_focus_owner()
	print("KEEPVIEW after scrolls=%s focus=%s (%d)" % [after, f.get("text") if f != null else "-", m._focusables().find(f)])
	get_tree().quit()




func _signumui_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("acolyte")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.add_skill("signum_crucis")
	for dex in [1, 200]:
		p.stats["dex"] = dex
		p.recompute()
		var h: Dictionary = world.hud._skill_hover("signum_crucis")
		print("SIGNUMUI dex=%d hover=%s" % [dex, str(h).left(400)])
		print("SIGNUMUI dex=%d card=%s chips=%d" % [dex, world.menus._skill_numbers("signum_crucis", 1, false).strip_edges(), world.menus._skill_chips_for("signum_crucis").size()])
	get_tree().quit()






func _endview_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("thief")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.level = 555
	var n: = 0
	for sid in GameData.SKILLS:
		if n >= 16:
			break
		if not GameData.SKILLS[sid].get("evolved", false):
			p.add_skill(str(sid))
			n += 1
	p.recompute()
	var eq: Equipment = p.equipment
	var legends: = GameData.ITEMS.keys().filter( func(id): return GameData.ITEMS[id].get("legendary", false) and not GameData.ITEMS[id].get("unique", false) and str(GameData.ITEMS[id].get("slot", "")) != "soul")
	for i in 15:
		eq.bag.append(Equipment.make(str(legends[i * 3]), 0))
	for i in 44:
		eq.bag.append(eq.roll_item(1200.0, 1))
	for c in ["angeling_card", "fabre_card", "poring_card", "lunatic_card", "willow_card", "mastering_card", "eclipse_card", "elder_willow_card"]:
		world.run_cards.append({"id": c, "new": true})
	world._end_run(true)
	for sz in [Vector2i(1280, 720), Vector2i(1000, 560)]:
		get_window().size = sz
		await get_tree().create_timer(1.5, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/end_%d.png" % [dir, sz.y])
	get_tree().quit()







func _autostop_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	Save.add_material("star_crumb", 50000)
	Save.add_to_storage(Equipment.make("muffler", 1), true)
	world.enter_town("swordsman")
	await get_tree().create_timer(3.0, true, false, true).timeout
	world.menus.show_star_smith()
	await get_tree().create_timer(1.0, true, false, true).timeout
	var panel: Node = null
	for n in world.menus.find_children("*", "HBoxContainer", true, false):
		if n.has_method("_auto_run"):
			panel = n



	var it: = Save.storage_item(str(panel._uid))
	it["pot"] = {"tier": 1, "lines": [{"k": "skill", "t": 1}, {"k": "hp", "t": 1}, {"k": "hp", "t": 1}]}
	panel._locks = []
	panel._roll(1)
	while panel._busy:
		await get_tree().create_timer(0.2, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/before_auto.png" % dir)
	for fast in [true, false]:
		var cfg: = {"keys": ["boss"], "min": 4, "need": 3, "lock": false, "tier": 0, "legend": false, "budget": 0, "fast": fast}
		panel.call("_auto_run", cfg)
		await get_tree().process_frame
		var stop: Button = null
		var ids: = {}
		var rects: = {}
		var right_sizes: = {}
		var frames: = 0
		var t_end: = Time.get_ticks_msec() + (2500 if fast else 7000)
		while Time.get_ticks_msec() < t_end and panel._auto:
			await get_tree().process_frame
			var bar = panel._auto_bar
			if bar == null or not is_instance_valid(bar):
				continue
			for c in bar.get_children():
				if c is Button:
					stop = c
			if stop == null or not stop.is_visible_in_tree():
				continue
			frames += 1
			ids[stop.get_instance_id()] = true
			var r: = stop.get_global_rect()
			rects["%d,%d %dx%d" % [roundi(r.position.x), roundi(r.position.y), roundi(r.size.x), roundi(r.size.y)]] = true
			right_sizes["%dx%d" % [roundi(panel._right.size.x), roundi(panel._right.size.y)]] = true
		print("AUTOSTOP %s STILL rolls=%d tier=%d frames=%d button_nodes=%d places=%s right=%s" % ["fast" if fast else "slow", panel._auto_n, 
			load("res://scripts/core/potential.gd").tier(Save.storage_item(str(panel._uid))), frames, ids.size(), rects.keys(), right_sizes.keys()])
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/running_%s.png" % [dir, "fast" if fast else "slow"])


		var at: Vector2 = stop.get_global_transform_with_canvas() * (stop.size * 0.5)
		var down: = InputEventMouseButton.new()
		down.button_index = MOUSE_BUTTON_LEFT
		down.pressed = true
		down.position = at
		down.global_position = at
		var n0: int = panel._auto_n
		get_viewport().push_input(down, true)
		await get_tree().create_timer(0.2, true, false, true).timeout
		var up: = down.duplicate()
		up.pressed = false
		get_viewport().push_input(up, true)
		var stopped_flag: bool = panel._auto_stop
		var t_wait: = Time.get_ticks_msec() + 6000
		while panel._auto and Time.get_ticks_msec() < t_wait:
			await get_tree().process_frame
		print("AUTOSTOP %s ONECLICK stop_flag=%s ended=%s rolls_after_click=%d" % ["fast" if fast else "slow", stopped_flag, not panel._auto, panel._auto_n - n0])
		await get_tree().create_timer(0.5, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/stopped_%s.png" % [dir, "fast" if fast else "slow"])
	get_tree().quit()





func _autoroll_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	Save.add_material("star_crumb", 2000)
	Save.add_to_storage(Equipment.make("muffler", 1), true)
	world.enter_town("swordsman")
	await get_tree().create_timer(3.0, true, false, true).timeout
	world.menus.show_star_smith()
	await get_tree().create_timer(1.0, true, false, true).timeout
	var panel: Node = null
	for n in world.menus.find_children("*", "HBoxContainer", true, false):
		if n.has_method("_auto_run"):
			panel = n


	var press: = func(label: String) -> bool:
		for bt in world.menus.find_children("*", "Button", true, false):
			if str(bt.text) == label and bt.is_visible_in_tree():
				print("AUTOROLL press %s disabled=%s" % [label, bt.disabled])
				bt.pressed.emit()
				return true
		return false
	print("AUTOROLL roll pressed=%s" % press.call(tr("Despertar")))
	await get_tree().create_timer(4.0, true, false, true).timeout
	print("AUTOROLL busy=%s" % panel._busy)
	var wins_before: = world.menus.find_children("*", "PanelContainer", true, false).size()
	print("AUTOROLL auto pressed=%s" % press.call(tr("Automático...")))
	await get_tree().create_timer(0.8, true, false, true).timeout
	print("AUTOROLL window opened=%s" % (world.menus.find_children("*", "PanelContainer", true, false).size() > wins_before))
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/auto_button.png" % dir)
	for c in world.menus.find_children("*", "Button", true, false):
		if str(c.text) == tr("Cancelar") and c.is_visible_in_tree():
			c.pressed.emit()
	await get_tree().create_timer(0.4, true, false, true).timeout



	var mit: = Save.storage_item(str(panel._uid))
	mit["pot"] = {"tier": 3, "lines": [{"k": "skill", "t": 3}, {"k": "hp", "t": 2}, {"k": "hp", "t": 2}]}
	panel._locks = [0]
	var mcfg: = {"keys": [], "min": 2, "need": 1, "lock": true, "tier": 0, "legend": true, "budget": 0, "fast": true}
	panel.call("_auto_run", mcfg)
	await get_tree().create_timer(0.3, true, false, true).timeout
	print("AUTOROLL moon epico: rolls=%d" % panel._auto_n)
	mcfg["min"] = 3
	panel.call("_auto_run", mcfg)
	while panel._auto:
		await get_tree().create_timer(0.2, true, false, true).timeout
	mit = Save.storage_item(str(panel._uid))
	print("AUTOROLL moon legendario: rolls=%d locks=%s lines=%s" % [panel._auto_n, panel._locks, (mit.pot.lines as Array).map( func(l): return "%s t%d" % [l.k, l.t])])
	mit.erase("pot")
	panel._locks = []
	panel._auto_setup()
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/auto_setup.png" % dir)
	var cfg: = {"keys": ["skill"], "min": 2, "need": 1, "lock": true, "tier": 0, "legend": true, "budget": 0, "fast": true}
	var before: = Save.material("star_crumb")
	panel.call("_auto_run", cfg)
	await get_tree().create_timer(1.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/auto_running.png" % dir)
	while panel._auto:
		await get_tree().create_timer(0.2, true, false, true).timeout
	var it: = Save.storage_item(str(panel._uid))
	print("AUTOROLL found: rolls=%d spent=%d (crumbs %d -> %d) lines=%s" % [panel._auto_n, panel._auto_spent, before, Save.material("star_crumb"), 
		load("res://scripts/core/potential.gd").lines(it).map( func(l): return "%s t%d%s" % [l.k, l.t, "p" if l.get("p", false) else ""])])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/auto_done.png" % dir)
	panel._locks = []
	cfg = {"keys": ["boss"], "min": 4, "need": 3, "lock": true, "tier": 0, "legend": false, "budget": 10, "fast": true}
	panel.call("_auto_run", cfg)
	while panel._auto:
		await get_tree().create_timer(0.2, true, false, true).timeout
	print("AUTOROLL budget 10: rolls=%d spent=%d" % [panel._auto_n, panel._auto_spent])



	var pot = load("res://scripts/core/potential.gd")
	it = Save.storage_item(str(panel._uid))
	it["pot"] = {"tier": 3, "lines": [{"k": "skill", "t": 3}, {"k": "skill", "t": 2}, {"k": "skill", "t": 2}]}
	panel._locks = []
	Save.add_material("star_crumb", 20000)
	cfg = {"keys": [], "min": 3, "need": 1, "lock": true, "tier": 0, "legend": false, "budget": 0, "fast": true, 
		"per": [[], ["mats", "zeny"], ["mats", "zeny"]]}
	panel.call("_auto_run", cfg)
	await get_tree().create_timer(1.0, true, false, true).timeout
	while panel._auto:
		await get_tree().create_timer(0.2, true, false, true).timeout
	it = Save.storage_item(str(panel._uid))
	print("AUTOROLL per-line: rolls=%d spent=%d locks=%s lines=%s" % [panel._auto_n, panel._auto_spent, panel._locks, 
		pot.lines(it).map( func(l): return "%s t%d" % [l.k, l.t])])
	panel._auto_setup()
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/auto_setup_per.png" % dir)
	for b in world.menus.find_children("*", "Button", true, false):
		if str(b.text).begins_with(tr("Línea %d") % 2):
			b.pressed.emit()
			break
	await get_tree().create_timer(0.5, true, false, true).timeout
	for m in world.menus.find_children("*", "PopupMenu", true, false):
		m.id_pressed.emit(17)
		m.id_pressed.emit(18)
	await get_tree().create_timer(0.3, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/auto_per_menu.png" % dir)

	var menus_n: = 0
	for m in world.menus.find_children("*", "PopupMenu", true, false):
		menus_n += 1
		m.id_pressed.emit(1000)
	await get_tree().create_timer(0.3, true, false, true).timeout
	for b in world.menus.find_children("*", "Button", true, false):
		if str(b.text).begins_with(tr("Línea %d") % 2):
			print("AUTOROLL skip menus=%d label=%s" % [menus_n, b.text])
	for m in world.menus.find_children("*", "PopupMenu", true, false):
		m.hide()
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/auto_skip_menu.png" % dir)
	for c in world.menus.find_children("*", "Button", true, false):
		if str(c.text) == tr("Cancelar") and c.is_visible_in_tree():
			c.pressed.emit()
	await get_tree().create_timer(0.3, true, false, true).timeout
	Save.add_material("star_crumb", 50000)
	var run: = func(lines: Array, locks: Array, c: Dictionary) -> Dictionary:
		var x: = Save.storage_item(str(panel._uid))
		x["pot"] = {"tier": 3, "lines": lines.duplicate(true)}
		panel._locks = locks.duplicate()
		var t0: = Time.get_ticks_msec()
		panel.call("_auto_run", c)
		await get_tree().process_frame
		while panel._auto:
			await get_tree().process_frame
		x = Save.storage_item(str(panel._uid))
		return {"rolls": panel._auto_n, "ms": Time.get_ticks_msec() - t0, "locks": panel._locks.duplicate(), "said": str(panel._bubble.text), 
			"lines": pot.lines(x).map( func(l): return "%s t%d%s" % [l.k, l.t, "p" if l.get("p", false) else ""])}
	var base: = {"keys": ["zeny"], "min": 2, "need": 1, "lock": true, "tier": 0, "legend": false, "budget": 0, "speed": 1}

	var r: Dictionary = await run.call([{"k": "skill", "t": 3}, {"k": "zeny", "t": 2}, {"k": "hp", "t": 2}], [], base)
	print("AUTOROLL have1: %s" % r)

	var c2: = base.duplicate()
	c2["need"] = 2
	r = await run.call([{"k": "skill", "t": 3}, {"k": "zeny", "t": 2}, {"k": "hp", "t": 2}], [], c2)
	print("AUTOROLL have1 need2: %s" % r)

	var c3: = base.duplicate()
	c3["need"] = 3
	c3["lock"] = false
	r = await run.call([{"k": "skill", "t": 3}, {"k": "hp", "t": 2}, {"k": "hp", "t": 2}], [], c3)
	print("AUTOROLL stop: %s" % r)

	var c4: = base.duplicate()
	c4["keys"] = []
	c4["min"] = 3
	c4["per"] = [[], [], []]
	c4["skip"] = [true, false, false]
	r = await run.call([{"k": "skill", "t": 3}, {"k": "hp", "t": 2}, {"k": "hp", "t": 2}], [], c4)
	print("AUTOROLL skip1: %s" % r)

	var c5: = base.duplicate()
	c5["keys"] = ["boss"]
	c5["min"] = 4
	c5["need"] = 3
	c5["legend"] = true
	for k in 3:
		r = await run.call([{"k": "skill", "t": 3}, {"k": "hp", "t": 2}, {"k": "hp", "t": 2}], [], c5)
		print("AUTOROLL legend: %s" % r)

	var c6: = base.duplicate()
	c6["keys"] = ["boss"]
	c6["min"] = 4
	c6["need"] = 3
	c6["budget"] = 300
	c6["speed"] = 2
	r = await run.call([{"k": "skill", "t": 3}, {"k": "hp", "t": 2}, {"k": "hp", "t": 2}], [], c6)
	print("AUTOROLL instant: %s" % r)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/auto_instant.png" % dir)
	get_tree().quit()


func _stewbuild_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout

	Save.set_upgrade_level("sage_root", 3)
	world.start_run("swordsman")
	var p: Player = world.player
	p.dishes = ["immortal_stew"]
	for i in 1500:
		p.on_kill()
	var before: = p.max_hp
	var build: Dictionary = str_to_var(var_to_str(RunSave.hero_snapshot(world)))
	world.abandon_run()
	world.start_run("swordsman")
	world.player.dishes = []
	RunSave.apply_hero(world, build)
	print("STEWBUILD before=%.0f after=%.0f stew=%.0f kills=%d (1500 kills: 1500 + 0 = 1500) root=%.0f (Nv3, 1500 kills: 750 + 225 = 975)" % [before, world.player.max_hp, world.player.stew_hp, world.player.stew_kills, world.player.root_hp])
	get_tree().quit()




func _hidpi_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	for sz in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2560, 1440)]:
		get_window().size = sz
		await get_tree().create_timer(0.8, true, false, true).timeout
		world.menus.show_sn_build( func(): pass)
		await get_tree().create_timer(0.8, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/sn_%d.png" % [dir, sz.y])
	get_tree().quit()


func _records_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	var names: = ["Ragnar", "Lunatica", "xXSniperXx", "Poring", "Aventurero", "Hela", "Thor", "Ymir", "Kafra", "Merlin"]
	var top: = []
	for i in names.size():
		top.append({"rank": i + 1, "name": names[i], "tag": "#%04X" % (4096 + i * 1337), "score": 98000 - i * 7300, 
			"time": 1900 - i * 90, "zeny": 64000 - i * 4100, "danger": 12 - i / 2, "mvps": 3 - i / 4, "me": i == 6})


	for i in 3:
		top[i].danger = 30
		top[i].oath = 37
		top[i].time = 2400
		top[i].score = Leaderboard.rank_score(int(top[i].score), 67, 3 - i)
		top[i].morroc = 3 - i
	world.board._cache["swordsman|prontera"] = {"month": "2026-10", "days_left": 12, "total": 48, "top": top, 
		"me": null, "_at": Time.get_ticks_msec()}
	var classes: = GameData.CLASSES.keys()
	var all_top: = []
	for r in top:
		var r2: Dictionary = r.duplicate()
		r2["class"] = classes[int(r.rank) % classes.size()]
		all_top.append(r2)
	world.board._cache["all|prontera"] = {"month": "2026-10", "days_left": 12, "total": 131, "top": all_top, 
		"me": null, "_at": Time.get_ticks_msec()}
	world.menus._run_class = "swordsman"
	world.menus.show_server_select("swordsman")
	for sz in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		get_window().size = sz
		await get_tree().create_timer(0.8, true, false, true).timeout
		world.menus.show_server_select("swordsman")
		await get_tree().create_timer(0.8, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/rec_%d.png" % [dir, sz.x])
	var ws: WorldSelect = world.menus.find_children("*", "WorldSelect", true, false)[0]
	ws._switch_class(["all"] + GameData.CLASSES.keys(), -1)
	ws._switch_class(["all"] + GameData.CLASSES.keys(), -1)
	ws._board_class = "all"
	if ws._side_tab != "records":
		ws._toggle_records()
	ws._fill_records()
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/rec_all.png" % dir)
	ws._toggle_records()
	await get_tree().create_timer(0.4, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/rec_closed.png" % dir)
	ws._toggle_records()

	await get_tree().create_timer(0.4, true, false, true).timeout
	for b in ws.find_children("*", "Button", true, false):
		if (b as Button).text == "?":
			(b as Button).pressed.emit()
			break
	await get_tree().create_timer(0.4, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/rec_help.png" % dir)
	for b in ws.find_children("*", "Button", true, false):
		if (b as Button).text == "?":
			(b as Button).pressed.emit()
			break
	await get_tree().create_timer(2.0, true, false, true).timeout
	for sc in ws.find_children("*", "ScrollContainer", true, false):
		(sc as ScrollContainer).scroll_vertical = 0
	await get_tree().create_timer(0.3, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/rec_rows.png" % dir)

	world.menus.show_morroc_again(3)
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/morroc_again.png" % dir)
	get_tree().quit()




func _esc_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	var m: Node = world.menus
	var esc: = func():
		var ev: = InputEventKey.new()
		ev.keycode = KEY_ESCAPE
		ev.physical_keycode = KEY_ESCAPE
		ev.pressed = true
		Input.parse_input_event(ev)
		await get_tree().create_timer(0.3, true, false, true).timeout
		var up: = ev.duplicate()
		up.pressed = false
		Input.parse_input_event(up)
		await get_tree().create_timer(0.3, true, false, true).timeout
	m.show_class_select()
	await get_tree().create_timer(0.5, true, false, true).timeout
	m.show_album()
	await get_tree().create_timer(0.5, true, false, true).timeout
	await esc.call()
	print("ESC album -> ", m._mode)
	m.show_loadout("swordsman")
	await get_tree().create_timer(0.5, true, false, true).timeout
	await esc.call()
	print("ESC loadout -> ", m._mode)
	m.show_char_make("swordsman")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var cm: RoCharMake = m.find_children("*", "RoCharMake", true, false)[0]
	cm._name_edit.grab_focus()
	await get_tree().create_timer(0.3, true, false, true).timeout
	await esc.call()
	print("ESC profile -> ", m._mode)
	get_tree().quit()





func _upgrades_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shot: = func(label: String):
		await get_tree().create_timer(0.6, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/up_%s.png" % [dir, label])
	Save.add_zeny(200000)
	for id in ["blessing", "fury", "hp_recovery", "memorize", "bloody_branch", "magnifier"]:
		Save.set_upgrade_level(id, 2)
	Save.set_upgrade_on("bloody_branch", false)
	Save.set_upgrade_on("magnifier", false)
	print("meta: ", GameData.meta_mods())
	world.menus.show_kafra()
	await shot.call("0_kafra")
	world.menus.show_sage()
	await shot.call("1_sage")
	Save.set_upgrade_on("bloody_branch", true)
	print("meta with curse: ", GameData.meta_mods())
	_set_class_level("gunslinger", 50)
	world.menus.show_char_make("gunslinger")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var cm: RoCharMake = world.menus.find_children("*", "RoCharMake", true, false)[0]
	for i in 80:
		cm._place("agi", 1)
	print("points left: ", cm._points_left(), "  agi pending: ", cm._pending.get("agi", 0))
	await shot.call("2_all_agi")
	cm._accept()
	await get_tree().create_timer(0.3, true, false, true).timeout
	world.start_run("gunslinger")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	print("run agi=", p.stats.agi, " base=", p.base_stats.agi, " run=", p.run_stat("agi"), " eff=", p.eff_stat("agi"))
	p.add_stat("agi")
	p.add_stat("agi")
	print("after 2 picks: run=", p.run_stat("agi"), " eff=", p.eff_stat("agi"))
	world.menus.show_level_up([{"kind": "stat", "id": "agi", "from": p.stats.agi, "level": p.stats.agi + 2, "rarity": 1}, 
		{"kind": "stat", "id": "vit", "from": p.stats.vit, "level": p.stats.vit + 1, "rarity": 0}])
	await shot.call("3_levelup")
	get_tree().quit()




func _invfull_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shot: = func(label: String):
		await get_tree().create_timer(0.7, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/inv_%s.png" % [dir, label])
	world.danger = 4
	world.start_run("swordsman")
	await get_tree().create_timer(1.5, true, false, true).timeout
	await shot.call("0_hud")
	var eq: Equipment = world.player.equipment
	while eq.bag.size() < GameData.INVENTORY_MAX:
		eq.bag.append(eq.roll_item(60.0, 0))
	world.menus.show_equipment()
	await shot.call("1_full_hint")
	world.menus.show_equipment()
	await shot.call("2_second_time")
	world.menus._resume()
	await get_tree().create_timer(0.3, true, false, true).timeout
	for i in 3:
		world._sale_feedback(world.player.position + Vector3(1.5, 0, 0), 84)
		await get_tree().create_timer(0.15, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/inv_3_sale.png" % dir)
	get_tree().quit()





func _runlock_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shot: = func(label: String):
		await get_tree().create_timer(0.7, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/lock_%s.png" % [dir, label])
	world.start_run("swordsman")
	await get_tree().create_timer(1.5, true, false, true).timeout
	var eq: Equipment = world.player.equipment
	eq.bag.clear()

	for pair in [["blade", 2], ["blade", 1], ["cap", 0], ["cotton_shirt", 3], ["boots", 2], ["cap", 0]]:
		eq.bag.append(Equipment.make(str(pair[0]), int(pair[1])))
	world.menus.show_inventory()
	await get_tree().create_timer(0.5, true, false, true).timeout

	var cells: = world.menus.find_children("*", "Button", true, false).filter( func(b):
		return (b as Button).custom_minimum_size == Vector2(32, 32) and not (b as Button).disabled)
	var at: Vector2 = (cells[0] as Control).get_global_rect().get_center()
	for down in [true, false]:
		var ev: = InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_RIGHT
		ev.pressed = down
		ev.position = at
		ev.global_position = at
		Input.parse_input_event(ev)
		await get_tree().process_frame
	await get_tree().create_timer(0.3, true, false, true).timeout
	var blade: Dictionary = eq.bag[0]
	print("RUNLOCK right click locked=%s" % Equipment.is_locked(blade))

	world.menus._inv_lock(2)
	world.menus._inv_lock(3)
	var shirt: Dictionary = eq.bag[3]
	var cap: Dictionary = eq.bag[2]
	await shot.call("1_inventory")
	cells = world.menus.find_children("*", "Button", true, false).filter( func(b):
		return (b as Button).custom_minimum_size == Vector2(32, 32) and not (b as Button).disabled)
	world.menus._show_item_hover(blade, cells[0])
	await shot.call("2_hover")
	world.menus._hide_item_hover()

	var ticks = Save.setting("autosell", [])
	var purple = Save.setting("autosell_purple", false)
	Save.set_setting("autosell", [0, 1, 2])
	Save.set_setting("autosell_purple", true)
	var r: = eq.sell_filtered()
	print("RUNLOCK filter sold=%d left=%d blade=%s cap=%s shirt=%s" % [int(r.count), eq.bag.size(), 
		eq.bag.has(blade), eq.bag.has(cap), eq.bag.has(shirt)])
	Save.set_setting("autosell", ticks)
	Save.set_setting("autosell_purple", purple)

	eq.bag.append(Equipment.make("blade", 3))
	eq.bag.append(Equipment.make("cap", 0))
	var d: = eq.sell_duplicates()
	print("RUNLOCK duplicates sold=%d blade=%s cap=%s" % [int(d.count), eq.bag.any( func(b): return is_same(b, blade)), eq.bag.any( func(b): return is_same(b, cap))])

	world.menus._inv_sell(eq.bag.find(blade))
	print("RUNLOCK ctrl-click kept=%s" % eq.bag.any( func(b): return is_same(b, blade)))

	while eq.bag.size() < eq.bag_max:
		eq.bag.append(Equipment.make("cap", 0))
	for i in 10:
		eq.receive(Equipment.make("cap", 0))
	print("RUNLOCK full bag size=%d/%d blade=%s cap=%s shirt=%s" % [eq.bag.size(), eq.bag_max, 
		eq.bag.any( func(b): return is_same(b, blade)), eq.bag.any( func(b): return is_same(b, cap)), eq.bag.any( func(b): return is_same(b, shirt))])

	eq.bag = eq.bag.filter( func(b): return Equipment.is_locked(b))
	eq.bag.append(Equipment.make("boots", 1))
	world.menus._resume()
	var saved: = RunSave.save(world)
	var snap: = RunSave.info()
	var locked_saved: = (snap.get("bag", []) as Array).filter( func(b): return bool(b.get("lock", false))).size()
	RunSave.resume(world)
	await get_tree().create_timer(1.0, true, false, true).timeout
	eq = world.player.equipment
	print("RUNLOCK runsave saved=%s locked in file=%d after resume=%d of %d" % [saved, locked_saved, 
		eq.bag.filter( func(b): return Equipment.is_locked(b)).size(), eq.bag.size()])
	RunSave.clear()

	world._end_run(true)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var keep_btns: = world.menus.find_children("*", "Button", true, false).filter( func(b): return (b as Button).custom_minimum_size == Vector2(58, 62))
	var first_locks: = []
	for b in keep_btns:
		first_locks.append(b.get_children().any( func(c): return c is Control and c.size == Vector2(11, 12)))
	print("RUNLOCK report padlocks in order=%s" % [first_locks])
	await shot.call("3_report")
	get_tree().quit()





func _autoore_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var m: = world.menus
	Save.add_zeny(50000000)
	for mat in ["oridecon", "elunium", "enriched_oridecon", "enriched_elunium", "hd_oridecon", "hd_elunium"]:
		Save.add_material(mat, 100 - Save.material(mat))
	Save.set_setting("refine_auto", true)
	var items: = [Equipment.make("sword", 1), Equipment.make("blade", 1), Equipment.make("cotton_shirt", 1)]
	for it in items:
		Save.add_to_storage(it)
		var st: Dictionary = Save.storage().back()
		var line: = []
		for lv in GameData.MAX_REFINE:
			st["refine"] = lv
			var pick: Array = m._auto_refine_mat(st)
			line.append("+%d:%s(%d%%)" % [lv, str(pick[0]).replace("_oridecon", "").replace("_elunium", "").replace("oridecon", "n").replace("elunium", "n"), 
				roundi(m._ore_chance(Equipment.refine_chance(st), str(GameData.MATERIALS[pick[0]].kind)) * 100.0)])
		print("AUTOORE %s %s: %s" % [st.id, Equipment._rate_key(st), " ".join(line)])

	var armor: Dictionary = Save.storage().back()
	armor["refine"] = 8
	Save.add_material("hd_elunium", - Save.material("hd_elunium"))
	print("AUTOORE no HD at +8: %s" % [m._auto_refine_mat(armor)])
	armor["refine"] = 2
	Save.add_material("elunium", - Save.material("elunium"))
	print("AUTOORE no Elunium at +2: %s" % [m._auto_refine_mat(armor)])

	Save.add_material("elunium", 100)
	Save.add_material("hd_elunium", 100)
	Save.set_setting("refine_protect", true)
	armor["refine"] = 0
	m._refine_uid = str(armor.uid)
	var used: = {}
	for i in 80:
		var before: = {}
		for mat in ["elunium", "enriched_elunium", "hd_elunium"]:
			before[mat] = Save.material(mat)
		var lv: = int(armor.refine)
		if lv >= GameData.MAX_REFINE:
			break
		m._do_refine()
		for mat in before:
			if Save.material(mat) < int(before[mat]):
				used["+%d" % lv] = str(mat)
	print("AUTOORE attempts reached +%d, ore by level: %s" % [int(armor.refine), used])


	armor.erase("lock")
	for lv in [3, 5, 8]:
		armor["refine"] = lv
		m._refine_mat = ""
		m._refine_uid = str(armor.uid)
		m.show_refiner()
		await get_tree().create_timer(0.6, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/autoore_%d.png" % [dir, lv])
	Save.add_material("hd_elunium", - Save.material("hd_elunium"))
	m.show_refiner()
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/autoore_8_nohd.png" % dir)
	get_tree().quit()



func _hold_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	_set_class_level("gunslinger", 50)
	world.menus.show_char_make("gunslinger")
	await get_tree().create_timer(0.6, true, false, true).timeout
	var cm: RoCharMake = world.menus.find_children("*", "RoCharMake", true, false)[0]
	var arrow: TextureButton = null
	for c in cm.get_children():
		if c is TextureButton and not c.flip_h and c.tooltip_text == tr("Poner punto"):
			arrow = c
			break
	var at: = arrow.get_global_rect().get_center()
	var down: = InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = at
	down.global_position = at
	Input.parse_input_event(down)
	await get_tree().create_timer(1.2, true, false, true).timeout
	var up: = down.duplicate()
	up.pressed = false
	Input.parse_input_event(up)
	await get_tree().create_timer(0.3, true, false, true).timeout
	print("HOLD placed: ", cm._pending, " left ", cm._points_left())
	get_tree().quit()




func _levels_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("mage")
	await get_tree().create_timer(1.5, true, false, true).timeout
	var p: Player = world.player
	var need: = float(p.xp_need) + GameData.xp_to_next(p.level + 1) + 1.0
	p.add_xp(need / (p.pace_xp * p.xp_mult))

	world._drop_xp(p.position + Vector3(2.5, 0, 0), int(GameData.xp_to_next(p.level + 2) * 1.2 / (p.pace_xp * p.xp_mult)))
	for pk in world.pickups:
		pk.pull = true
	var shot: = func(label: String):
		await get_tree().create_timer(0.8, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/lv_%s.png" % [dir, label])
	await shot.call("0")
	print("LEVELS mode=", world.menus._mode, " pending=", p.pending_levels, " level=", p.level)
	for i in 4:
		world.menus._grace = 0.0
		world.menus._pick(0)
		await get_tree().create_timer(0.1, true, false, true).timeout
		print("  after pick ", i, ": mode=", world.menus._mode, " pending=", p.pending_levels)
		await shot.call(str(i + 1))
		if p.pending_levels <= 0:
			break
	get_tree().quit()



func _portal_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("mage")
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.raid.open_portal("baphomet")
	await get_tree().create_timer(0.5, true, false, true).timeout
	get_tree().paused = false
	world.menus.close()
	world.player.position = world.raid.portal_pos + Vector3(-16.0, 0, -10.0)
	for i in 2:
		await get_tree().create_timer(0.8, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/portal_%d.png" % [dir, i])
	get_tree().quit()



func _aspd_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	for cls in ["thief", "archer", "gunslinger"]:
		world.start_run(cls)
		await get_tree().create_timer(0.5, true, false, true).timeout
		var p: Player = world.player
		for agi in [10, 40, 70, 120]:
			p.stats.agi = agi
			p.recompute()
			print("%s agi=%d aspd=%.1f delay=%.3f hits/swing=%.2f" % [cls, agi, p.aspd(), p.attack_delay(), p.swing_hits()])
		var e: = world.spawn_enemy("poring", p.position + Vector3(1.2, 0, 0), true, true)
		if e != null:
			e.speed = 0.0
			e.max_hp = 1000000000.0
			e.hp = e.max_hp
		await get_tree().create_timer(2.0, true, false, true).timeout
		print("  %s dealt basic=%s in 2 s" % [cls, str(world.meter.get("basic", 0.0))])
	get_tree().quit()





func _arena_survey_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	var raid = world.raid
	var keep: Dictionary = raid.data

	var tries: Array = []
	for pair in OS.get_environment("ARENA_TRY").split(",", false):
		tries.append([pair.get_slice(":", 0), pair.get_slice(":", 1)])
	if tries.is_empty():
		for id in GameData.RAIDS:
			tries.append([id, str(GameData.RAIDS[id].get("arena", ""))])
	for tr_pair in tries:
		var id: String = tr_pair[0]
		var d: Dictionary = GameData.RAIDS[id].duplicate()
		d["arena"] = tr_pair[1]
		if str(d.arena) == "" or str(d.arena).begins_with("6@"):
			continue
		var m: = RoMap.new()
		world.add_child(m)
		m.load_map(str(d.arena))
		var line: = "ARENASURVEY %-20s %-12s" % [id, d.arena]
		for flat in [false, d.get("flat", false)]:
			var dd: = d.duplicate()
			dd["flat"] = flat
			raid.data = dd
			raid._open_cache.clear()
			var open: Array = raid._find_open(m, float(d.get("radius", 13.0)))
			var c: Vector3 = open[0]
			var r: float = open[1]
			var h0: = m.height_at(c)
			var lo: = h0
			var hi: = h0
			for ring in range(2, int(r) + 1, 2):
				for k in 24:
					var at: = c + Vector3(cos(TAU * k / 24.0), 0, sin(TAU * k / 24.0)) * float(ring)
					if m.is_walkable(at):
						lo = minf(lo, m.height_at(at))
						hi = maxf(hi, m.height_at(at))
			line += "  %s r=%.0f/%.0f spread=%.2f" % [str(flat), r, float(d.get("radius", 13.0)), hi - lo]
		print(line)
		m.queue_free()
		await get_tree().process_frame
	raid.data = keep
	raid._open_cache.clear()
	get_tree().quit()







func _fxgallery_test(dir: String, fxs: Array) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	Save.set_setting("onboarded", true)
	GameData.set_meta("no_spawn", true)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.set_stage("kiel")
	world.start_run("swordsman")
	world.menus.close()
	world.get_tree().paused = false
	await get_tree().create_timer(1.5, true, false, true).timeout
	var at: = world.player.position + Vector3(2.5, 0, 0)


	var size: = float(OS.get_cmdline_user_args()[OS.get_cmdline_user_args().find("--fx-size") + 1]) if "--fx-size" in OS.get_cmdline_user_args() else 1.0
	Engine.time_scale = 0.2
	for n in fxs.size():
		for one in str(fxs[n]).split("+"):
			world.spawn_fx(one, at, size, 1.0)
		for f in 30:
			await get_tree().create_timer(0.05, true, false, true).timeout
			await RenderingServer.frame_post_draw
			var img: = get_viewport().get_texture().get_image()
			img.crop(1280, 720)
			img.save_png("%s/%d_%02d.png" % [dir, n, f])
		await get_tree().create_timer(0.6, true, false, true).timeout
	get_tree().quit()







func _stalkerbow_test(bows: Array, modes: Array) -> void :
	Save.set_setting("onboarded", true)
	await get_tree().create_timer(1.5, true, false, true).timeout
	for bow in bows:
		for mode in modes:
			var old: bool = str(mode) == "before"
			if old:
				GameData.set_meta("stalker_v0", true)
			elif GameData.has_meta("stalker_v0"):
				GameData.remove_meta("stalker_v0")
			GameData.set_meta("no_spawn", true)
			world.set_stage("prontera")
			world.start_run("thief")
			world.menus.close()
			world.get_tree().paused = false
			world.menus.auto_pick = true
			world.autopilot = true
			var p: Player = world.player
			p.reborn = true
			p.job_change(1)
			for id in ["double_strafe_x", "full_strip_x", "intimidate", "double_attack", "snatcher"]:
				for k in (30 if id == "double_strafe_x" else 10):
					p.add_skill(id)
			p.equipment.slots.weapon = Equipment.make(str(bow), 0)
			p.level = 120
			p.recompute()
			world.training = true
			world.training_dummies(1, true)
			await get_tree().create_timer(3.0, true, false, true).timeout
			var all0: = 0.0
			for tag in world.meter:
				all0 += float(world.meter[tag].dmg)
			var ds0: = float(world.meter.get("double_strafe_x", {}).get("dmg", 0.0))
			var max_loot: = 0
			for t in 60:
				max_loot = maxi(max_loot, World.JobEngines.THIEF.loot_now(world, p))
				await get_tree().create_timer(0.5, true, false, true).timeout
			var all1: = 0.0
			for tag in world.meter:
				all1 += float(world.meter[tag].dmg)
			print("STALKERBOW %s %s job=%s total=%s ds=%s botin_max=%d" % [bow, mode, p.job2.get("id", "?"), String.num_scientific(all1 - all0), 
				String.num_scientific(float(world.meter.get("double_strafe_x", {}).get("dmg", 0.0)) - ds0), max_loot])
			world.training = false
			world._end_run(false)
			GameData.remove_meta("no_spawn")
			await get_tree().create_timer(2.0, true, false, true).timeout
			world.menus.close()
	get_tree().quit()


func _kielbow_test(dir: String, cls: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	Save.set_setting("onboarded", true)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.set_stage("kiel")
	world.start_run(cls)
	world.menus.auto_pick = true
	world.autopilot = true
	var p: Player = world.player
	if cls == "thief":
		p.job_change(1)
	p.equipment.slots.weapon = Equipment.make("kiel_bow", 0)
	p.recompute()
	p.max_hp = 10000000.0
	p.hp = 10000000.0
	print("KIELBOW cannon=%s bow=%s" % [Uniques.cannon(p), p.holding_bow()])
	await get_tree().create_timer(25.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_25s.png" % [dir, cls])
	print("KIELBOW after 25 s stage=%d steps=%.1f energy=%s text=%s" % [p.ov_stage, float(p.uniq.get("ov_t", 0.0)), p.uniq.get("ov_energy", 0.0), p.ov_text])
	_to_mvp(true)
	for i in 60:
		if world.raid.in_arena():
			break
		_to_mvp(true)
		if world.raid.state == "portal":
			world.player.position = world.raid.portal_pos
		world.get_tree().paused = false
		world.menus.close()
		await get_tree().create_timer(0.5, true, false, true).timeout
	p.max_hp = 10000000.0
	p.hp = 10000000.0
	await get_tree().create_timer(10.0, true, false, true).timeout
	p.uniq["ov_t"] = 400.0
	await get_tree().create_timer(0.3, true, false, true).timeout
	var b: Enemy = world.raid.boss
	var before: = b.hp if b != null else 0.0
	print("KIELBOW fire stage=%d power=%s boss=%s" % [p.ov_stage, p.ov_text, b.id if b != null else "-"])
	Uniques.overload_fire(world, p)
	await get_tree().create_timer(0.45, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_bombs.png" % [dir, cls])
	await get_tree().create_timer(1.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_after.png" % [dir, cls])
	print("KIELBOW boss hp %.0f -> %.0f, meter u_kiel=%s" % [before, b.hp if b != null and is_instance_valid(b) else 0.0, world.meter.get("u_kiel", {}).get("dmg", 0)])
	get_tree().quit()








func _sealfx_test(dir: String, cls: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	Save.set_setting("onboarded", true)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var ninja: = cls == "ninja"
	world.set_stage("amatsu" if ninja else "gonryun")
	world.start_run(cls)
	world.menus.auto_pick = true
	world.autopilot = true
	var p: Player = world.player
	p.job_change(1)
	if ninja:
		p.equipment.slots.weapon = Equipment.make("crimson_huuma", 0)
	else:
		p.equipment.slots.acc1 = Equipment.make("spirit_talisman", 0)
	p.recompute()
	p.max_hp = 10000000.0
	p.hp = 10000000.0
	print("SEALFX cannon=%s job=%s" % [Uniques.cannon(p), str(p.job2.get("id", ""))])
	for t in 6:
		await get_tree().create_timer(5.0, true, false, true).timeout
		print("SEALFX %ds stage=%d steps=%.1f held=%s text=%s" % [5 * (t + 1), p.ov_stage, float(p.uniq.get("ov_t", 0.0)), p.uniq.get("sl_held", {}), p.ov_text])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_charge.png" % [dir, cls])


	var b: Enemy = null
	var mvp: = str(GameData.STAGES[world.stage_id].get("mvp", ""))
	if "--arena" in OS.get_cmdline_user_args():
		_to_mvp(true)
		for i in 60:
			if world.raid.in_arena():
				break
			_to_mvp(true)
			if world.raid.state == "portal":
				world.player.position = world.raid.portal_pos
			world.get_tree().paused = false
			world.menus.close()
			await get_tree().create_timer(0.5, true, false, true).timeout
		await get_tree().create_timer(8.0, true, false, true).timeout
		b = world.raid.boss
	else:
		b = world.spawn_enemy(mvp, p.position + Vector3(4.0, 0, -1.5), true)
		if b != null:
			b.is_boss = true
			b.max_hp = 50000000.0
			b.hp = b.max_hp
		await get_tree().create_timer(1.0, true, false, true).timeout
	p.max_hp = 10000000.0
	p.hp = 10000000.0
	world.autopilot = false
	if b != null:

		b.position = p.position + Vector3(5.0, 0, -1.5)
		b.speed = 0.0
	p.uniq["ov_t"] = 400.0
	if not "--natural" in OS.get_cmdline_user_args():
		var held: Dictionary = p.uniq.get("sl_held", {})
		var sum: = 0.0
		for k in held:
			sum += float(held[k])
		var each: = maxf(sum, p.basic_atk() * 40.0) / (5.0 if ninja else 3.0)
		for k in (GameData.U_SEALS if ninja else GameData.U_SPIRITS):
			held[k] = maxf(float(held.get(k, 0.0)), each)
		p.uniq["sl_held"] = held
		p.uniq["ks_awake"] = true
	await get_tree().create_timer(0.3, true, false, true).timeout
	var before: = b.hp if b != null else 0.0
	print("SEALFX fire stage=%d power=%s boss=%s held=%s" % [p.ov_stage, p.ov_text, b.id if b != null else "-", p.uniq.get("sl_held", {})])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_ready.png" % [dir, cls])
	Engine.time_scale = 0.35
	Uniques.overload_fire(world, p)
	for f in 70:
		await get_tree().create_timer(0.05, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s_fire_%02d.png" % [dir, cls, f])
	Engine.time_scale = 1.0
	await get_tree().create_timer(2.0, true, false, true).timeout
	var tag: = "u_seals" if ninja else "u_spirits"
	print("SEALFX boss hp %.0f -> %.0f, meter %s=%s" % [before, b.hp if b != null and is_instance_valid(b) else 0.0, tag, world.meter.get(tag, {}).get("dmg", 0)])
	get_tree().quit()







func _maya_test(dir: String, cls: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	Save.set_setting("onboarded", true)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.set_stage("anthell")
	world.start_run(cls)
	world.menus.auto_pick = true
	world.autopilot = true
	var p: Player = world.player
	p.equipment.slots.head = Equipment.make("maya_crown", 0)
	p.recompute()
	p.max_hp = 10000000.0
	p.hp = 10000000.0
	var shot: = false
	for t in 18:
		await get_tree().create_timer(5.0, true, false, true).timeout
		var eggs: Array = p.uniq.get("maya_eggs", [])
		print("MAYA %ds ants=%d eggs=%d jelly=%d rank=%d meter=%s" % [5 * (t + 1), world.summons.count("u_maya", p), eggs.size(), 
			int(p.uniq.get("maya_jelly", 0)), Uniques.maya_rank(p), world.meter.get("u_maya", {}).get("dmg", 0)])
		if not shot and eggs.size() >= 2:
			shot = true
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/maya_eggs.png" % dir)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/maya_colony.png" % dir)


	world.autopilot = false
	for i in 3:
		Uniques._maya_lay(world, p, p.position + Vector3(2.2, 0, -1.2 + 1.2 * i))
	Engine.time_scale = 0.35
	for f in 30:
		if f == 6:
			p.position += Vector3(2.2, 0, 0)
		await get_tree().create_timer(0.05, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/maya_hatch_%02d.png" % [dir, f])
	Engine.time_scale = 1.0
	var mvp: = "golden_bug" if "--other-mvp" in OS.get_cmdline_user_args() else str(GameData.STAGES[world.stage_id].get("mvp", ""))
	var b: = world.spawn_enemy(mvp, p.position + Vector3(4.0, 0, -1.5), true)
	b.is_boss = true
	b.max_hp = 500000000.0
	b.hp = b.max_hp
	b.speed = 0.0
	var m0: = float(world.meter.get("u_maya", {}).get("dmg", 0.0))
	for t in 4:
		await get_tree().create_timer(5.0, true, false, true).timeout
		print("MAYA boss %ds bites=%d acid=%.3f (until %.1f, clock %.1f) hp=%s" % [5 * (t + 1), int(p.uniq.get("maya_bites", 0)), b.acid_frail, 
			b.acid_until, world.clock, String.num_scientific(b.hp)])
	p.uniq["maya_bites"] = GameData.U_MAYA_QUEEN_BITES - 1
	p.uniq["maya_queen_at"] = -1.0
	world.autopilot = false
	Engine.time_scale = 0.35
	for f in 50:
		await get_tree().create_timer(0.05, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/maya_queen_%02d.png" % [dir, f])
	Engine.time_scale = 1.0
	print("MAYA after: ants meter on boss fight %s, bites=%d" % [String.num_scientific(float(world.meter.get("u_maya", {}).get("dmg", 0.0)) - m0), int(p.uniq.get("maya_bites", 0))])
	get_tree().quit()







func _trio_test(dir: String, kind: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	Save.set_setting("onboarded", true)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var cls: String = {"kraken": "ninja", "queen": "archer", "ifrit": "mage"}[kind]
	world.set_stage({"kraken": "byalan", "queen": "mjolnir", "ifrit": "thor"}.get(kind, "prontera") if "--home" in OS.get_cmdline_user_args() else "prontera")
	world.start_run(cls)
	world.menus.auto_pick = true
	world.autopilot = true
	var p: Player = world.player
	p.job_change(1)
	match kind:
		"kraken":
			p.equipment.slots.weapon = Equipment.make("huuma_kraken", 0)
		"queen":
			p.equipment.slots.garment = Equipment.make("queen_wings", 0)
		_:
			p.equipment.slots.head = Equipment.make("ifrit_mask", 0)
	p.recompute()
	p.max_hp = 10000000.0
	p.hp = 10000000.0
	var tag: String = {"kraken": "u_kraken", "queen": "u_queen", "ifrit": "u_volcano"}[kind]
	await get_tree().create_timer(40.0, true, false, true).timeout
	var all0: = 0.0
	for t in world.meter:
		all0 += float(world.meter[t].dmg)
	print("TRIO %s 40s: %s=%s of %s" % [kind, tag, String.num_scientific(float(world.meter.get(tag, {}).get("dmg", 0.0))), String.num_scientific(all0)])
	var b: = world.spawn_enemy("golden_bug", p.position + Vector3(4.0, 0, -1.5), true)
	b.is_boss = true
	b.max_hp = 5000000000.0
	b.hp = b.max_hp
	b.speed = 0.0
	world.autopilot = false
	var u0: = float(world.meter.get(tag, {}).get("dmg", 0.0))
	match kind:
		"queen":
			p.uniq["queen_charge"] = GameData.U_QUEEN_CHARGE
		"ifrit":
			p.uniq["heat"] = int(p.effects.u_volcano) - 1
		_:

			p.uniq["kr_rise_at"] = world.clock + 7.0
			await get_tree().create_timer(5.5, true, false, true).timeout
	Engine.time_scale = 0.35
	for f in 70:
		await get_tree().create_timer(0.05, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s_%02d.png" % [dir, kind, f])
	Engine.time_scale = 1.0
	await get_tree().create_timer(10.0, true, false, true).timeout
	var all1: = 0.0
	for t in world.meter:
		all1 += float(world.meter[t].dmg)
	var u1: = float(world.meter.get(tag, {}).get("dmg", 0.0))
	print("TRIO %s boss: %s=%s of %s (%.0f%%), boss hp lost %s, legs=%d" % [kind, tag, String.num_scientific(u1 - u0), String.num_scientific(all1 - all0), 
		100.0 * (u1 - u0) / maxf(1.0, all1 - all0), String.num_scientific(b.max_hp - b.hp), (p.uniq.get("kr_legs", []) as Array).size()])
	get_tree().quit()



func _worldmap_shot(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	Save.set_setting("onboarded", true)
	await get_tree().create_timer(1.5, true, false, true).timeout
	for sid in GameData.STAGES:
		Save.data.max_danger = 30

		Save.data.stages[sid] = true
	world.menus.show_server_select("swordsman")
	await get_tree().create_timer(1.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/worldmap.png" % dir)

	var args: = OS.get_cmdline_user_args()
	if args.has("--worldmap-regions"):
		var win: Node = null
		for c in world.menus._root.get_children():
			if c is WorldSelect:
				win = c
		for rid in str(args[args.find("--worldmap-regions") + 1]).split(",", false):
			if win != null and GameData.REGIONS.has(rid):
				win._select_region(rid)
				await get_tree().create_timer(0.6, true, false, true).timeout
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/worldmap_%s.png" % [dir, rid])
	get_tree().quit()





func _questrun_test(dir: String, stages: Array) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	Save.set_setting("onboarded", true)
	GameData.set_meta("quest_at", 1.0)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shot: = func(name: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	for stage in stages:
		world.set_stage(str(stage))
		world.start_run("swordsman")
		world.menus.auto_pick = true
		world.player.max_hp = 1000000.0
		world.player.hp = 1000000.0
		for i in 20:
			await get_tree().create_timer(0.5, true, false, true).timeout
			world.menus.close()
			world.get_tree().paused = false
			if world.quest.shows():
				break
		print("QUESTRUN %s state=%s" % [stage, world.quest.state])
		if not world.quest.shows():
			continue
		world.player.position = world.quest.pos + Vector3(2.5, 0, 1.5)
		world.snap_camera()
		await get_tree().create_timer(0.8, true, false, true).timeout
		await shot.call("%s_offer" % stage)
		world.menus._resume()
		world.quest.accept()
		await get_tree().create_timer(6.0, true, false, true).timeout
		await shot.call("%s_active" % stage)
		print("QUESTRUN %s active state=%s type=%s" % [stage, world.quest.state, world.quest.data.type])
		world.quest._succeed()
		await get_tree().create_timer(1.0, true, false, true).timeout
		world.menus._resume()
		await shot.call("%s_done" % stage)
		print("QUESTRUN %s done=%s pets=%s" % [stage, Save.quest_done(str(stage)), Save.data.get("pets", {}).keys() if Save.data.get("pets") is Dictionary else Save.data.get("pets")])
		world._end_run(false)
		await get_tree().create_timer(2.0, true, false, true).timeout
		world.menus.close()
	get_tree().quit()





func _mechshot_test(dir: String, stage: String, ids: Array) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	Save.set_setting("onboarded", true)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.set_stage(stage)
	world.start_run("swordsman")
	world.menus.auto_pick = true
	world.player.max_hp = 10000000.0
	world.player.hp = 10000000.0
	await get_tree().create_timer(1.0, true, false, true).timeout
	for i in 60:
		if world.raid.in_arena():
			break
		_to_mvp(true)
		if world.raid.state == "portal":
			world.player.position = world.raid.portal_pos
		world.get_tree().paused = false
		world.menus.close()
		await get_tree().create_timer(0.5, true, false, true).timeout
	await get_tree().create_timer(9.0, true, false, true).timeout
	for id in ids:
		var ab: = {}
		for a in world.raid.data.abilities:
			if str(a.id) == str(id):
				ab = a
		if ab.is_empty():
			print("MECHSHOT no ability ", id)
			continue
		world.player.hp = world.player.max_hp
		world.raid._start(ab)
		var n: = 0
		for t in [0.7, 1.0, 1.0, 1.3]:
			await get_tree().create_timer(t, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [dir, id, n])
			n += 1
		await get_tree().create_timer(3.0, true, false, true).timeout
		print("MECHSHOT %s hp=%.0f/%.0f" % [id, world.player.hp, world.player.max_hp])
	get_tree().quit()





func _stage_tour_test(dir: String, stages: Array) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	Save.set_setting("onboarded", true)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shot: = func(name: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	for stage in stages:
		world.set_stage(str(stage))
		world.start_run("knight" if GameData.CLASSES.has("knight") else "swordsman")
		world.menus.auto_pick = true
		world.autopilot = true
		world.player.max_hp = 10000000.0
		world.player.hp = 10000000.0
		await get_tree().create_timer(20.0, true, false, true).timeout
		await shot.call("%s_field" % stage)
		var kinds: = {}
		for e in world.enemies:
			kinds[str(e.id)] = int(kinds.get(str(e.id), 0)) + 1
		print("STAGETOUR %s field map=%s mobs=%s" % [stage, world.map.map_name, kinds])
		_to_mvp(true)
		for i in 60:
			if world.raid.in_arena():
				break
			_to_mvp(true)
			if world.raid.state == "portal":
				world.player.position = world.raid.portal_pos
			world.get_tree().paused = false
			world.menus.close()
			await get_tree().create_timer(0.5, true, false, true).timeout
		world.player.max_hp = 10000000.0
		world.player.hp = 10000000.0
		await get_tree().create_timer(12.0, true, false, true).timeout
		await shot.call("%s_mvp" % stage)
		var b: Enemy = world.raid.boss
		print("STAGETOUR %s mvp map=%s state=%s boss=%s hp=%.0f/%.0f" % [stage, world.map.map_name, world.raid.state, 
			b.id if b != null else "-", b.hp if b != null else 0.0, b.max_hp if b != null else 0.0])
		world._end_run(false)
		await get_tree().create_timer(2.0, true, false, true).timeout
		world.menus.close()
	get_tree().quit()


func _arena_flat_test(stage: String, dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.set_stage(stage)
	world.start_run("mage")
	world.player.max_hp = 10000000.0
	world.player.hp = 10000000.0
	await get_tree().create_timer(1.0, true, false, true).timeout
	_to_mvp(true)
	for i in 60:
		if world.raid.in_arena():
			break
		_to_mvp(true)
		if world.raid.state == "portal":
			world.player.position = world.raid.portal_pos
		world.get_tree().paused = false
		world.menus.close()
		await get_tree().create_timer(0.5, true, false, true).timeout
	await get_tree().create_timer(3.0, true, false, true).timeout
	var c: Vector3 = world.raid.center
	var r: float = world.raid.radius
	var lo: = 1000000000.0
	var hi: = -1000000000.0
	for ring in range(0, int(r) + 1, 2):
		for k in 24:
			var at: = c + Vector3(cos(TAU * k / 24.0), 0, sin(TAU * k / 24.0)) * float(ring)
			var h: = world.map.height_at(at)
			lo = minf(lo, h)
			hi = maxf(hi, h)
	print("ARENAFLAT stage=%s state=%s map=%s center=%s radius=%.1f height %.2f..%.2f (spread %.2f)" % [stage, world.raid.state, world.map.map_name, c, r, lo, hi, hi - lo])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, stage])
	get_tree().quit()




func _arena_map_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.set_stage("juperos")
	world.start_run("mage")
	await get_tree().create_timer(1.0, true, false, true).timeout
	_to_mvp(true)
	await get_tree().create_timer(4.0, true, false, true).timeout
	print("ARENA in_arena=", world.raid.in_arena(), " map=", world.map.map_name)
	world._end_run(false)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.set_stage("pay_cave")
	world.start_run("mage")
	await get_tree().create_timer(1.5, true, false, true).timeout
	print("ARENA next run stage=", world.stage_id, " map=", world.map.map_name, " (want pay_dun04)")
	get_tree().quit()




func _crusader_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	p.job_change(1)
	p.equipment.slots["shield"] = {"id": "mirror_shield", "refine": 0, "slots": 0, "cards": []}
	print("CRUSADER boomerang sprite=", Skills._proj_sprite(p, GameData.SKILLS.shield_boomerang))
	for e in world.enemies.duplicate():
		world.banish_enemy(e)
	var foes: = []
	for i in 3:
		var e: = world.spawn_enemy("poring", p.position + Vector3(6.0 + i * 0.6, 0, 0.3 * i), true, true)
		if e != null:
			e.speed = 0.0
			e.max_hp = 1000000.0
			e.hp = e.max_hp
			foes.append(e)
	await get_tree().create_timer(0.3, true, false, true).timeout
	var hp0: float = foes[0].hp
	print("CRUSADER holy cross cast=", Skills.cast(world, p, "holy_cross", 3))
	await get_tree().create_timer(0.3, true, false, true).timeout
	print("CRUSADER holy cross damage on far poring=", hp0 - foes[0].hp)
	Skills.cast(world, p, "shield_boomerang", 3)
	await get_tree().create_timer(0.25, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/crusader.png" % dir)
	get_tree().quit()




func _skillbar_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	p.job_change(1)
	var ids: = ["bash_x", "magnum_break", "grand_cross", "holy_cross", "shield_boomerang", "endure", "provoke"]
	for id in ids:
		if GameData.SKILLS.has(id):
			for k in 3:
				p.add_skill(id)
				await get_tree().create_timer(0.15, true, false, true).timeout
			print("SKILLBAR %d skills: window w=%.0f" % [world.hud._skill_slots.size(), world.hud._skill_window.size.x])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/skillbar.png" % dir)
	get_tree().quit()




func _title_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var longest: = GameData.EVOLUTIONS.keys()
	longest.sort_custom( func(a, b): return tr(str(GameData.SKILLS[GameData.EVOLUTIONS[a].to].name)).length() > tr(str(GameData.SKILLS[GameData.EVOLUTIONS[b].to].name)).length())
	var choices: = []
	for id in longest.slice(0, 4):
		choices.append({"kind": "evolve", "id": id, "to": GameData.EVOLUTIONS[id].to, "level": 10, "rarity": 0})
	print("TITLE longest: ", choices.map( func(c): return GameData.SKILLS[c.to].name))
	world.menus.show_level_up(choices)
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/titles.png" % dir)
	get_tree().quit()





func _overcard_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	for id in ["bash", "endure", "sword_mastery"]:
		p.skills[id] = {"level": 40, "cd": 0.0}
	var choices: = ["bash", "endure", "sword_mastery"].map( func(id): return {"kind": "skill", "id": id, "from": 40, "level": 41, "rarity": 0})
	for k in [[1.0, 1.0, "old"], [GameData.OVERLEVEL_DMG_K, GameData.OVERLEVEL_BUFF_K, "new"]]:
		GameData.ol_dmg_k = k[0]
		GameData.ol_buff_k = k[1]
		world.menus.show_level_up(choices.duplicate(true))
		await get_tree().create_timer(0.8, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, k[2]])
		world.menus.close()
	get_tree().quit()




func _jobpick_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("mage")
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.do_job_change(0)
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/jobpick.png" % dir)
	print("JOBPICK mode=", world.menus._mode, " options=", world.menus._choices)
	world.menus._grace = 0.0
	world.menus._pick_start(1)
	await get_tree().create_timer(0.6, true, false, true).timeout
	print("JOBPICK skills=", world.player.skills.keys(), " paused=", get_tree().paused, " mode=", world.menus._mode)
	get_tree().quit()




func _mvpchest_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("mage")
	await get_tree().create_timer(1.0, true, false, true).timeout
	_to_mvp(true)
	await get_tree().create_timer(5.0, true, false, true).timeout
	var b: Enemy = world.raid.boss
	if b == null:
		print("MVPCHEST no boss")
		get_tree().quit()
		return
	world._drop_chest(b.position + Vector3(4, 0, 0), 2, 1)
	world.player.position = b.position + Vector3(-6, 0, 0)
	world.damage_enemy(b, 1000000000.0, Vector3.ZERO, "skill", "neutral")
	for i in 30:
		await get_tree().create_timer(0.5, true, false, true).timeout
		if world.menus._mode == "chest":
			world.menus._close_chest()
		if world.menus._mode == "level_up":
			world.menus._grace = 0.0
			world.menus._pick(0)
		var chests: = world.pickups.filter( func(p): return p.kind == "chest").size()
		if world.menus._mode == "victory" or i % 4 == 0:
			print("MVPCHEST t=%.1f chests=%d mode=%s" % [i * 0.5, chests, world.menus._mode])
		if world.menus._mode == "victory":
			break
	get_tree().quit()




func _npc_test(dir: String) -> void :
	var shot: = func(label: String):
		await get_tree().create_timer(0.6, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/npc_%s.png" % [dir, label])
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.add_zeny(500000)
	var m: Menus = world.menus
	m.show_kafra()
	await shot.call("0_kafra")
	var sc: ScrollContainer = m._root.find_children("*", "ScrollContainer", true, false)[0]
	sc.scroll_vertical = 120
	await get_tree().create_timer(0.2, true, false, true).timeout
	var before: = sc.scroll_vertical
	m._buy_upgrade("hp_recovery")
	await get_tree().create_timer(0.4, true, false, true).timeout
	var sc2: ScrollContainer = m._root.find_children("*", "ScrollContainer", true, false)[0]
	print("NPC kafra scroll before=", before, " after buy=", sc2.scroll_vertical)
	await shot.call("1_kafra_after_buy")
	m._kafra_tab = 1
	m.show_kafra()
	await shot.call("2_kafra_tab_skills")
	for c in GameData.CARDS:
		Save.data.cards[c] = 1
	m._album_tab = "cards"
	m._album_slot = "head"
	m.show_album()
	await shot.call("3_album_head")
	for pid in ["poring", "lunatic", "drainliar", "isis"]:
		Save.add_pet(pid)
	Save.set_active_pet("drainliar")
	Save.set_pet_skin("poring")
	m._album_tab = "pets"
	m.show_album()
	await shot.call("4_album_pets")
	Save.add_to_storage(Equipment.make("cotton_shirt", 2))
	var it: Dictionary = Save.storage()[-1]
	it["extra_slots"] = 1
	Save.set_setting("socket_hint_done", false)
	m._socket_uid = str(it.uid)
	m._eternal_sel = -1
	m.show_socket(tr("«¡Hecho! %s, con un hueco más. Haz clic en el hueco «+» para ponerle una Carta Eterna.»") % Equipment.item_name(it))
	await shot.call("5_socket_hint")
	world.start_run("mage")
	await get_tree().create_timer(1.0, true, false, true).timeout
	print("NPC pet bonus=", world.player.pet_id, " lifesteal=", world.player.effects.get("lifesteal", 0.0), " follower=", Save.pet_skin())
	get_tree().quit()




func _crit_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("thief")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	for luk in [5, 20, 40, 70]:
		p.stats.luk = luk
		p.recompute()
		print("CRIT luk=%d crit=%.2f over=%.2f crit_dmg=%.2f" % [luk, p.crit, p.crit_over, p.crit_dmg])
	p.meta["crit_dmg"] = 0.5
	p.recompute()
	print("CRIT ultra=", p.ultra_crit, " crit_dmg=", p.crit_dmg)
	var foe: = world.spawn_enemy("poring", p.position + Vector3(2.0, 0, 0), true, true)
	foe.speed = 0.0
	foe.max_hp = 10000000.0
	foe.hp = foe.max_hp
	await get_tree().create_timer(0.4, true, false, true).timeout
	for i in 3:
		world.damage_enemy(foe, 50.0, Vector3.ZERO, "skill", "neutral")
		await get_tree().create_timer(0.15, true, false, true).timeout
	await get_tree().create_timer(0.05, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/crit_ultra.png" % dir)
	world.menus.show_equipment()
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/crit_status.png" % dir)
	world.menus._resume()
	world.menus.show_level_up([{"kind": "stat", "id": "luk", "from": p.stats.luk, "level": p.stats.luk + 1, "rarity": 0}])
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/crit_card.png" % dir)
	get_tree().quit()




func _frenzy_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.clear_stage("prontera")
	world.set_stage("prontera")
	world.speed = 2
	world.menus.show_server_select("swordsman")
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/frenzy_select.png" % dir)
	world.start_run("swordsman")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var t0: float = world.time
	await get_tree().create_timer(2.0, true, false, true).timeout
	print("FRENZY run: scale=%.2f clock advanced %.2f s in 2 real s, loot_mult=%.2f" % [Engine.time_scale, world.time - t0, world.player.loot_mult])
	world.player.pending_levels = 1
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("FRENZY level-up open: paused=", get_tree().paused, " scale=", Engine.time_scale)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/frenzy_hud.png" % dir)
	get_tree().quit()




func _storm_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shot: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/st_%s.png" % [dir, label])
	Save.clear_stage("prontera")
	world.set_stage("prontera")
	world.speed = 2
	world.danger = 10
	world.menus.auto_pick = true
	world.start_run("swordsman")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	for kind in ["feroz", "veloz", "maldito", "gigante"]:
		var e: = world.spawn_enemy("poring", p.position + Vector3(randf_range(-4, 4), 0, randf_range(-3, -1)), true, false, kind)
		if e != null:
			e.speed = 0.0
	world._storm_strike()
	await get_tree().create_timer(0.7, true, false, true).timeout
	await shot.call("0_storm")
	var hp0: = p.hp
	await get_tree().create_timer(1.5, true, false, true).timeout
	print("STORM hp %d -> %d (max %d)" % [hp0, p.hp, p.max_hp])
	world._drop_chest(p.position + Vector3(3.0, 0, 0), 1, -1)
	await get_tree().create_timer(1.5, true, false, true).timeout
	print("STORM chests left on the ground: ", world.pickups.filter( func(x): return x.kind == "chest").size(), " mode=", world.menus._mode)
	if world.menus._mode == "chest":
		world.menus._close_chest()
	print("STORM frenzy scale before MVP: ", Engine.time_scale, " paused=", get_tree().paused)
	world.raid.open_portal(str(world.stage.mvp))
	world.get_tree().paused = false
	world.menus.close()
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("STORM frenzy scale with MVP portal: ", Engine.time_scale)
	get_tree().quit()



func _guard_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.menus.auto_pick = true
	world.start_run("swordsman")
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.altars._call_guardians(world.player.position + Vector3(0, 0, -2.0))
	for i in 2:
		await get_tree().create_timer(0.5 + i, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/guard_%d.png" % [dir, i])
	get_tree().quit()




func _peco_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.menus.auto_pick = true
	for path in [0, 1]:
		world.start_run("swordsman")
		await get_tree().create_timer(0.8, true, false, true).timeout
		var p: Player = world.player
		p.job_change(path)
		p.add_skill("peco_riding")
		print("PECO path %d mount=%s" % [path, p.mount()])
		await get_tree().create_timer(1.2, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/peco_%d.png" % [dir, path])
	world.start_run("archer")
	await get_tree().create_timer(0.8, true, false, true).timeout
	world.player.job_change(1)
	for i in 6:
		Skills.cast(world, world.player, "poem_of_bragi", 1)
		Skills.cast(world, world.player, "dissonance", 1)
		await get_tree().create_timer(0.3, true, false, true).timeout
	print("PECO song playing=", world._song_player != null and world._song_player.playing)
	get_tree().quit()




func _sig_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.menus.auto_pick = true
	var shot: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/sig_%s.png" % [dir, label])

	var cases: = [["swordsman", 0, ["auto_counter"], 6.0], ["swordsman", 1, ["reflect_shield"], 6.0], 
		["mage", 1, ["hindsight"], 6.0], ["archer", 0, ["steel_crow"], 6.0], ["thief", 0, ["enchant_poison"], 6.0], 
		["acolyte", 0, ["aspersio"], 4.0], ["acolyte", 1, ["triple_attack", "chain_combo", "combo_finish"], 8.0], 
		["merchant", 0, ["weapon_perfection"], 4.0], ["merchant", 1, ["call_homunculus"], 8.0], 
		["gunslinger", 0, ["coin_flip"], 8.0], ["archer", 1, ["assassin_cross_sunset"], 4.0], ["mage", 0, ["mystical_amplification"], 6.0]]
	for c in cases:
		world.start_run(str(c[0]))
		await get_tree().create_timer(0.5, true, false, true).timeout
		var p: Player = world.player
		p.job_change(int(c[1]))
		if c[0] == "swordsman" and int(c[1]) == 1:
			p.equipment.slots["shield"] = {"id": "buckler", "refine": 0, "slots": 0, "cards": []}
		for sid in c[2]:
			for k in 5:
				p.add_skill(sid)
		p.recompute()
		if sid_has(c[2], "call_homunculus"):
			p.homun_type = "homun_vanilmirth"
			world.spawn_homun()
		if sid_has(c[2], "triple_attack"):
			p.effects["triple"] = 1.0
		for i in 8:
			var e: = world.spawn_enemy("poring", p.position + Vector3(1.0 + i * 0.4, 0, 0.5 * (i % 3)), true, false)
			if e != null:
				e.speed = 0.6
				e.max_hp = 1000000.0
				e.hp = e.max_hp
		await get_tree().create_timer(float(c[3]) * 0.5, true, false, true).timeout
		if c[0] == "acolyte" and int(c[1]) == 1:
			await shot.call("monk")
		if sid_has(c[2], "call_homunculus"):
			var h: Homunculus = world.homun
			print("SIG homun valid=", is_instance_valid(h), " pos=", h.position if is_instance_valid(h) else Vector3.ZERO, " hero=", p.position, 
				" ro=", h.visual.ro != null if is_instance_valid(h) else false, " vis=", h.visible if is_instance_valid(h) else false, " inside=", h.is_inside_tree() if is_instance_valid(h) else false)
			await shot.call("homun")
		await get_tree().create_timer(float(c[3]) * 0.5, true, false, true).timeout
		var lines: = []
		for tag in world.meter:
			lines.append("%s=%d" % [tag, int(world.meter[tag].dmg)])
		print("SIG %s/%d %s coins=%d el=%s aspd_bonus=%.2f amp=%s meter: %s" % [c[0], c[1], c[2], p.coins, p.basic_element(), p.aspd_bonus, str(p.effects.get("amp", 0)), ", ".join(lines)])

	world.start_run("swordsman")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var kp: Player = world.player
	kp.job_change(0)
	for k in 5:
		kp.add_skill("auto_counter")
	kp.recompute()
	var foe: = world.spawn_enemy("poring", kp.position + Vector3(1, 0, 0), true, false)
	foe.max_hp = 1000000.0
	foe.hp = foe.max_hp
	var hp0: = kp.hp
	for i in 40:
		kp._invuln = 0.0
		kp.take_damage(5.0, world, foe)
	print("SIG auto counter: hp lost %d of 200 (counters avoid hits), meter=%s" % [hp0 - kp.hp, world.meter.get("auto_counter", {}).get("dmg", 0)])
	world.start_run("gunslinger")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var gp: Player = world.player
	for k in 5:
		gp.add_skill("coin_flip")
	gp.recompute()
	for i in 30:
		gp.gain_coin(world, 1.0)
	print("SIG coins: %d (cap %s) dmg_mult=%.2f" % [gp.coins, str(gp.effects.get("coins")), gp.dmg_mult])
	await get_tree().create_timer(0.6, true, false, true).timeout
	await shot.call("coins")

	world.start_run("thief")
	await get_tree().create_timer(0.5, true, false, true).timeout
	world.player.job_change(1)
	var b: = world.spawn_enemy("eddga", world.player.position + Vector3(2, 0, 0), true, false)
	b.hp = 1.0
	world.damage_enemy(b, 100.0)
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("SIG plagiarized: ", Save.plagiarized(), " pool has magnum_break: ", world.player.skill_pool().has("magnum_break"))
	world.menus._album_tab = "plagio"
	world.menus.show_album()
	await get_tree().create_timer(0.6, true, false, true).timeout
	await shot.call("plagio")
	get_tree().quit()


func sid_has(list: Array, id: String) -> bool:
	return list.has(id)




func _filter_test(dir: String) -> void :
	var bad: = ["Nigger", "n1gg3r", "N i g g a", "niiiiggggaaa", "Faggot", "puta", "PUTO", "hijo de puta", "Culiao", 
		"weon", "Hitler88", "fuck you", "p.u.t.a", "Perrra", "ass", "KKK", "Maricón", "conchetumare", "sh1t", "Negro"]
	var good: = ["Ragnar", "Computadora", "Peacock", "Dickens", "Pera", "Crisis", "Pedro", "Cassandra", "Assassin", 
		"Lunatica", "Aventurero", "Vergara", "Scunthorp", "Nigel", "Classic", "Kakashi", "Asuna", "Puttin", "Mar"]
	for n in bad:
		print("BAD  %-16s %s" % [n, "ok" if not NameFilter.allowed(n) else "MISSED"])
	for n in good:
		print("GOOD %-16s %s" % [n, "ok" if NameFilter.allowed(n) else "BLOCKED"])
	print("CLEAN ", NameFilter.clean("hola puta que tal"))
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.menus.show_char_make("swordsman")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var cm: RoCharMake = world.menus.find_children("*", "RoCharMake", true, false)[0]
	cm._name_edit.text = "Nigger"
	cm._accept()
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/name_refused.png" % dir)
	print("MODE after refused name: ", world.menus._mode)
	world.menus.show_loading( func(): world.enter_town("swordsman"))
	await get_tree().create_timer(6.0, true, false, true).timeout
	var crowd = world.town._crowd
	crowd._chat_bar.visible = true
	crowd._chat_box.grab_focus()
	await get_tree().create_timer(0.4, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/chat_empty.png" % dir)
	crowd._chat_box.text = "hola a todos, busco party"
	await get_tree().create_timer(0.3, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/chat_text.png" % dir)
	get_tree().quit()


func _privacy_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shot: = func(label: String):
		await get_tree().create_timer(0.6, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/priv_%s.png" % [dir, label])
	world.menus.show_privacy_notice()
	await shot.call("0_notice")
	world.menus.show_privacy()
	await shot.call("1_policy")
	world.menus.show_options()
	await shot.call("2_options")
	get_tree().quit()




func _aura_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.data.rebirths["swordsman"] = 1
	Save.data["classes"] = {"swordsman": {"level": GameData.REBIRTH_CLASS_MAX_LEVEL, "xp": 0, "stats": {}}}
	world.menus.show_class_select("swordsman")
	for i in 3:
		await get_tree().create_timer(0.6, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/aura_%d.png" % [dir, i])
	world.enter_town("swordsman")
	await get_tree().create_timer(3.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/aura_town.png" % dir)
	world.start_run("swordsman")
	await get_tree().create_timer(2.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/aura_run.png" % dir)
	get_tree().quit()




func _townesc_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.enter_town("swordsman")
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var esc: = func():
		var ev: = InputEventAction.new()
		ev.action = "pause"
		ev.pressed = true
		Input.parse_input_event(ev)
	await wait.call(1.5)
	esc.call()
	await wait.call(0.6)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/town_leave.png" % dir)
	print("TOWNESC after esc: ", world.menus.mode())
	esc.call()
	await wait.call(0.4)
	print("TOWNESC after 2nd esc: ", world.menus.mode())
	for w in ["kafra", "sage", "refiner"]:
		world.menus.call("show_" + w)
		await wait.call(0.4)
		esc.call()
		await wait.call(0.4)
		print("TOWNESC %s + esc: %s" % [w, world.menus.mode()])
	get_tree().quit()




func _elword_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("acolyte")
	world.player.max_hp = 99999.0
	world.player.hp = 99999.0
	var mobs: Array = []
	for i in 3:
		var e: Enemy = world.spawn_enemy("zombie", world.player.position + Vector3(-2.5 + 2.5 * i, 0, 2.0), true)
		e.max_hp = 99999.0
		e.hp = 99999.0
		e.speed = 0.0
		mobs.append(e)
	await get_tree().create_timer(0.5, true, false, true).timeout
	for e in mobs:
		world.damage_enemy(e, 60.0, Vector3.ZERO, "skill", "holy")
	await get_tree().create_timer(0.15, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/elword.png" % dir)
	get_tree().quit()




func _petalbum_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	for id in GameData.PETS:
		Save.add_pet(id)
	Save.set_active_pet("poring")
	world.menus._album_tab = "pets"
	world.menus.show_album()
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/pets.png" % dir)
	get_tree().quit()





func _ninja_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.menus.auto_pick = true
	var shot: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/ninja_%s.png" % [dir, label])
	world.menus.show_class_select("ninja")
	await get_tree().create_timer(1.0, true, false, true).timeout
	await shot.call("select")
	if "--only-select" in OS.get_cmdline_user_args():
		get_tree().quit()
		return
	var job_skills: Array = GameData.CLASSES.ninja.job2.skills
	var ids: Array = (GameData.CLASSES.ninja.skills as Array).filter( func(id): return id != "first_aid") + job_skills
	for id in ids.duplicate():
		if GameData.EVOLUTIONS.has(id):
			ids.append(GameData.EVOLUTIONS[id].to)
	for id in ids:
		world.start_run("ninja")
		await get_tree().create_timer(0.4, true, false, true).timeout
		var p: Player = world.player
		if job_skills.has(str(id).trim_suffix("_x")):
			p.job_change(0)
		p.skills.clear()
		for k in 5:
			p.add_skill(id)
		p.recompute()
		world.run_zeny = 5000
		for i in 8:
			var e: = world.spawn_enemy("poring", p.position + Vector3(2.0 + i * 0.5, 0, 0.6 * (i % 3) - 0.6), true, false)
			if e != null:
				e.speed = 0.4
				e.max_hp = 10000000.0
				e.hp = e.max_hp
		await get_tree().create_timer(1.2, true, false, true).timeout
		await shot.call(id)
		await get_tree().create_timer(1.8, true, false, true).timeout
		print("NINJA %s lv=%d dmg=%d mirrors=%d hp=%d/%d" % [id, p.skills[id].level, int(world.meter.get(id, {}).get("dmg", 0)), 
			p.mirror_count(), p.hp, p.max_hp])

	world.start_run("ninja")
	await get_tree().create_timer(0.4, true, false, true).timeout
	var np: Player = world.player
	for k in 5:
		np.add_skill("mirror_image")
		np.add_skill("cicada_skin_shed")
	np.recompute()
	var foe: = world.spawn_enemy("poring", np.position + Vector3(1, 0, 0), true, false)
	foe.max_hp = 10000000.0
	foe.hp = foe.max_hp
	await get_tree().create_timer(0.8, true, false, true).timeout
	print("NINJA mirrors after cast: %d (cicada %.1f/min)" % [np.mirror_count(), float(np.effects.get("cicada", 0))])
	await shot.call("mirrors")
	var hp0: = np.hp
	for i in 8:
		np._invuln = 0.0
		np.take_damage(10.0, world, foe)
	print("NINJA after 8 hits: mirrors=%d hp lost=%d" % [np.mirror_count(), hp0 - np.hp])

	for a in GameData.KUNAI:
		np.add_arrow(a)
	np.cycle_arrow(1)
	print("NINJA kunai=%s element=%s switch=%s quiver=%d" % [np.arrow_id, np.arrow_element(), np.can_switch_ammo(), np.quiver.size()])

	world.start_run("ninja")
	await get_tree().create_timer(0.4, true, false, true).timeout
	var op: Player = world.player
	op.appearance["gender"] = "f"
	op.job_change(0)
	print("NINJA female job: %s" % op.job_name())
	for k in 5:
		op.add_skill("mirror_image")
	await get_tree().create_timer(1.0, true, false, true).timeout
	await shot.call("oboro")
	get_tree().quit()






func _unique_bench() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.menus.auto_pick = true
	var ids: Array = GameData.ITEMS.keys().filter( func(id): return GameData.ITEMS[id].get("unique", false) and not GameData.ITEMS[id].get("face", false))
	var only: Array = Array(OS.get_cmdline_user_args()).filter( func(x): return GameData.ITEMS.has(x))
	if not only.is_empty():
		ids = only
	Engine.time_scale = 2.0
	for id in ids:
		var d: Dictionary = GameData.ITEMS[id]
		world.start_run(str(d.get("class", "archer")))
		await get_tree().create_timer(0.4, true, false, true).timeout
		var p: Player = world.player
		p.level = 120
		p.stats["agi"] = int(p.stats.get("agi", 0)) + 40
		p.stats["str"] = int(p.stats.get("str", 0)) + 40
		p.equipment.slots["acc1" if str(d.slot) == "acc" else str(d.slot)] = Equipment.make(id, 0)
		p.recompute()
		var foes: Array = []
		for t in 28:
			foes = foes.filter( func(e): return is_instance_valid(e) and not e.dead)
			while foes.size() < 30:
				var a: = randf() * TAU
				var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(1.0, 3.0), true)
				if e == null:
					break
				e.max_hp = 100000000000.0
				e.hp = 100000000000.0
				e.speed = 0.0
				e.damage = 0.0
				foes.append(e)
			for k in 3:
				if not foes.is_empty():
					world._kill(foes.pop_back())
			await get_tree().create_timer(0.25, true, false, true).timeout
		var total: = 0.0
		var mine: = 0.0
		for tag in world.meter:
			total += float(world.meter[tag].dmg)
			if str(tag).begins_with("u_"):
				mine += float(world.meter[tag].dmg)
		var secs: = maxf(1.0, world.time)
		print("UB %-20s %-12s total/s=%10.0f unique/s=%10.0f share=%5.1f%%" % [id, str(d.get("class", "-")), total / secs, mine / secs, 100.0 * mine / maxf(1.0, total)])
		world.abandon_run()
		await get_tree().create_timer(0.4, true, false, true).timeout
	get_tree().quit()




func _rail_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("gunslinger")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	var foes: Array = []
	for i in 6:
		var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(2.0 + i * 1.5, 0, 0), true)
		e.max_hp = 1000000000.0
		e.hp = e.max_hp
		foes.append(e)
	await get_tree().create_timer(0.3, true, false, true).timeout

	Engine.time_scale = 0.1
	Uniques._rail(world, p, foes[0], 1.5)
	for i in 3:
		await get_tree().create_timer(0.12, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/rail_%d.png" % [dir, i])
	print("RAIL basic=", p.basic_atk(), " hit=", foes.filter( func(e): return e.hp < e.max_hp).size(), "/6 dealt=", 1000000000.0 - foes[0].hp)
	get_tree().quit()




func _sideword_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var e: Enemy = world.spawn_enemy("poring", world.player.position + Vector3(4, 0, -3), true)
	e.max_hp = 1000000000.0
	e.hp = 1000000000.0
	for i in 10:
		world.damage_enemy(e, 500.0 + i, Vector3.ZERO, "basic", "neutral", "basic")
	world.side_word(e, "Coma", Color(0.75, 0.45, 1.0))
	await get_tree().create_timer(0.25, true, false, true).timeout
	world.side_word(e, "Lex Aeterna!", Color(1.0, 0.95, 0.65))
	await get_tree().create_timer(0.2, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/side.png" % dir)
	get_tree().quit()



func _evodup_ninja() -> void :
	var dir: String = OS.get_cmdline_user_args()[-1]
	world.start_run("ninja")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(4, 0, 0), true)
	e.max_hp = 1000000000.0
	e.hp = 1000000000.0
	await get_tree().create_timer(0.2, true, false, true).timeout
	for id in ["throw_shuriken_x", "flaming_petals_x"]:
		var was: float = e.hp
		print("EVODUP ninja ", id, " cast=", Skills.cast(world, p, id, 1))
		await get_tree().create_timer(0.8, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, id])
		print("EVODUP ninja ", id, " dealt=", was - e.hp, " streak=", p._hunt_streak)
	p.equipment.slots["weapon"] = Equipment.make("huuma_blaze", 0)
	p.recompute()
	print("EVODUP huuma on=", p.huuma_on(), " el=", p.huuma_element(), " dual=", p.equipment.dual_ok())
	var strike_at: = e.position
	for id in ["throw_huuma_x", "kunai_splash", "moonlight_fantasy", "huuma_storm", "killing_strike", "kunai_explosion"]:
		var was: float = e.hp
		p.hp = p.max_hp
		print("EVODUP ninja ", id, " cast=", Skills.cast(world, p, id, 5))
		await get_tree().create_timer(0.26 if id == "killing_strike" else 0.55, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, id])
		await get_tree().create_timer(0.8, true, false, true).timeout
		print("EVODUP ninja ", id, " dealt=", was - e.hp)
	for id in ["throw_shuriken", "flaming_petals", "mirror_image", "shuriken_training"]:
		p.skills[id] = {"level": 2, "cd": 0.0}
	print("EVODUP order pick=", AutoPick.choose([{"kind": "skill", "id": "mirror_image", "rarity": 0}, {"kind": "skill", "id": "flaming_petals", "rarity": 3}], ["mirror_image"]).id)
	var s0: float = p.eff_stat("str")
	p.skills["ninja_aura_x"] = {"level": 1, "cd": 0.0}
	p.recompute()
	print("EVODUP aura str ", s0, " -> ", p.eff_stat("str"), " int ", p.eff_stat("int"), " agi ", p.eff_stat("agi"))
	p.skills.erase("ninja_aura_x")
	p.recompute()
	var bug: Enemy = world.spawn_enemy("thief_bug_male", p.position + Vector3(-3, 0, 2), true)
	print("EVODUP bug boss=", bug.is_boss, " hp=", bug.max_hp, " dead=", bug.dead, " look=", RoAssets.has_sprite("thief_bug_male"))
	var mvp: Enemy = world.spawn_enemy("osiris", p.position + Vector3(3, 0, 0), true)
	mvp.max_hp = 1000000000.0
	mvp.hp = 1000000000.0
	world.boss = mvp
	StatusMarks.set_mark(mvp, "poison", 7, 20)
	StatusMarks.set_mark(mvp, "burn", 4, 6)
	StatusMarks.set_mark(mvp, "bleed", 3, 5)
	mvp.lex_until = world.time + 50.0
	mvp.slow_time = 50.0
	mvp.kunai_stuck = 8
	await get_tree().create_timer(0.3, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/bossmarks.png" % dir)
	p.job2 = {"id": "kagerou", "name": "Kagerou"}
	p.charms = ["fire", "fire", "fire"]
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/charms.png" % dir)
	world.menus.show_pick_order()
	await get_tree().create_timer(0.3, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/order.png" % dir)
	world.menus.close()
	world.menus.auto_pick = false
	Save.set_setting("hold_levels", true)
	var kinds: Array[Dictionary] = []
	for kid in ["flaming_petals", "cross_slash", "throw_shuriken"]:
		kinds.append({"kind": "skill", "id": kid, "level": 2, "rarity": 1})
	world.menus.show_level_up(kinds)
	await get_tree().create_timer(0.4, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/levelup.png" % dir)
	world.menus.close()
	get_tree().paused = false
	p.equipment.slots["weapon"] = Equipment.make("huuma_blaze", 0)
	world.menus.close()
	world.menus.show_equipment("shield")
	await get_tree().create_timer(0.3, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/equip.png" % dir)
	world.menus.close()
	for id in ["increase_agi", "blessing", "edp", "assassin_cross_sunset", "poem_of_bragi", "chemical_protection"]:
		p.skills[id] = {"level": 1, "cd": 0.0}
		print("EVODUP plag cast ", id, " ", Skills.cast(world, p, id, 1))
		p.skills.erase(id)
	print("EVODUP plag pairs ", GameData.plagiarism_pairs().size())
	p.skills["venom_splasher"] = {"level": 5, "cd": 0.0}
	p.recompute()
	print("EVODUP splasher ", p.effects.get("poison_dmg"), " ", p.effects.get("bleed_dmg"), " ", p.effects.get("burn_power"))
	p.skills.erase("venom_splasher")
	p.recompute()
	p.skills["mammonite_x"] = {"level": 10, "cd": 0.0}
	print("EVODUP proc ", world.meter_label("proc:mammonite"), " | ", world.meter_label("burn:proc:mammonite"), " | ", world.meter_label("proc:bowling_bash@hit"))
	p.skills.erase("mammonite_x")
	print("EVODUP proc plain ", world.meter_label("proc:mammonite"))

	var kept: = p.skills.duplicate(true)
	p.skills.clear()
	p.skills["hammer_fall_x"] = {"level": 1, "cd": 0.0}
	for on in [true, false, true]:
		p.skills.hammer_fall_x.cd = 0.0
		world.spawn_enemy("orc_skeleton", p.position + Vector3(1, 0, 0), true)
		world._rebuild_grid()
		p.tick(0.02, world)
		print("EVODUP hammer F on=%s off=%s cast=%s f=%s" % [on, p.is_off("hammer_fall_x"), p.skills.hammer_fall_x.cd > 0.5, p.f_skill()])
		world.skill_switch(p.f_skill(), true)
	p.skill_off.clear()
	p.skills = kept
	print("EVODUP meter ", world.meter_label("bleed:cross_slash_x"), " | ", world.meter_label("poison:envenom"), " | ", world.meter_label("burn:fire_bolt"), " | ", world.meter_label("bleed"))
	p.profile["plagiarism_any"] = ["auto_guard"]
	print("EVODUP plag pool ", p.passive_pool().has("auto_guard"), " copied=", p.is_plagiarized("auto_guard"), " skills=", p.skill_pool().has("auto_guard"), " req=", world.menus._skill_desc("auto_guard"))
	p.profile["plagiarism_any"] = []
	world.menus.close()
	Save.add_plagiarism("blessing")
	Save.set_plagiarism_pick("blessing")
	world.menus._run_class = "acolyte"
	world.menus.show_prep("prontera")
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/prep.png" % dir)
	world.menus.close()
	var t0: = Time.get_ticks_msec()
	world.menus.show_album()
	print("EVODUP album open ms=", Time.get_ticks_msec() - t0)
	world.menus._album_tab = "gear"
	world.menus.show_album()
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/album.png" % dir)
	world.menus._gear_tab = "unique"
	world.menus.show_album()
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/album2.png" % dir)
	world.menus._album_tab = "cards"
	world.menus.close()
	p = world.player
	world.tower = TowerRun.new(world, 100)
	var lord: Enemy = world.spawn_enemy(GameData.TOWER_LORD, p.position + Vector3(3, 0, 0), true)
	lord.hp = 1.0
	world.boss = lord
	var before: = world.pickups.size()
	world.damage_enemy(lord, 1000000000.0)
	await get_tree().create_timer(0.3, true, false, true).timeout
	print("EVODUP treasure chests ", world.pickups.filter( func(q): return q.kind == "chest" and q.has("treasure")).size(), " uniques ", world.pickups.filter( func(q): return q.kind == "chest" and q.has("unique")).size(), " from ", before)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/treasure.png" % dir)
	p.equipment.receive(Equipment.make(GameData.TOWER_WINGS, 0))
	p.recompute()
	p._build_visual()
	print("EVODUP wings slot ", p.equipment.slots.wings != null, " count=", p.extra_count, " dmg=", p.dmg_mult)
	world.menus.show_equipment("wings")
	await get_tree().create_timer(0.3, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/wings_eq.png" % dir)
	world.menus.close()
	await get_tree().create_timer(0.3, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/wings_hero.png" % dir)
	p.equipment.chest_legend = 1.0
	var legends: = 0
	for i in 5:
		if Equipment.is_legendary(p.equipment.roll_item(5.0, 3)):
			legends += 1
	p.equipment.chest_legend = 0.0
	print("EVODUP treasure legends ", legends, " of 5")
	world.start_run("ninja")
	await get_tree().create_timer(0.5, true, false, true).timeout
	_tower_100()
	await get_tree().create_timer(2.0, true, false, true).timeout
	GameData.set_meta("tour_god", true)
	for i in 40:
		if world.raid.state == "portal":
			break
		await get_tree().create_timer(0.25, true, false, true).timeout
	world.raid._enter()
	for i in 40:
		await get_tree().create_timer(0.25, true, false, true).timeout
		if world.raid.state == "fight":
			break
	print("EVODUP raid state ", world.raid.state, " boss ", world.raid.boss != null)
	_next_phase()
	await get_tree().create_timer(4.0, true, false, true).timeout
	world.raid._timers["inferno"] = 0.0
	await get_tree().create_timer(1.2, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/naght.png" % dir)
	print("EVODUP brand ", world.raid._objects.filter( func(o): return str(o.kind) == "brand").size())
	world.raid._timers["starfall"] = 0.0
	await get_tree().create_timer(3.0, true, false, true).timeout
	print("EVODUP starfall objects ", world.raid._objects.filter( func(o): return str(o.kind) == "starfall").size())
	world.raid.to_center()
	print("EVODUP center ", world.raid._flat(world.raid.boss.position, world.raid.center))
	await get_tree().create_timer(4.0, true, false, true).timeout
	print("EVODUP phase ", world.raid.phase, " god ", GameData.has_meta("tour_god"))
	print("EVODUP tower100 floor=", world.tower.floor if world.tower != null else -1, " state=", world.tower.state if world.tower != null else "", " boss=", world.boss.id if world.boss != null else "-", " raid=", world.raid.active())
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/tower100.png" % dir)
	var seen: = 0
	for i in 25:
		TownCrowd._baby_gap = 0
		world.enter_town("ninja")
		await get_tree().create_timer(0.1, true, false, true).timeout
		if is_instance_valid(world.town) and world.town._crowd._people.any( func(q): return q.role == "baby"):
			seen += 1
	print("EVODUP babies ", seen, " of 25")
	GameData.set_meta("force_baby", true)
	world.enter_town("ninja")
	await get_tree().create_timer(5.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/baby.png" % dir)
	get_tree().quit()
	return
	await get_tree().create_timer(0.4, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/job.png" % dir)




func _evodup_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.auto_pick = true
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	get_tree().paused = false
	print("EVODUP upgrades ", GameData.UPGRADES.kafra_summon.name, " ", GameData.UPGRADE_EFFECTS)
	print("EVODUP spirit ", GameData.skill_value("spirit_of_life", "summon_count", 5), " ", GameData.skill_value("spirit_of_life", "summon_count", 7))
	p.skills["provoke_x"] = {"level": 10, "cd": 0.0}
	p.add_skill("provoke")
	print("EVODUP added level=%d base=%s" % [p.skills.provoke_x.level, p.skills.has("provoke")])
	p.skills["provoke"] = {"level": 5, "cd": 0.0}
	p.recompute()

	var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(1.5, 0, 0), true)
	e.max_hp = 1000000000.0
	e.hp = 1000000000.0
	p.skills["endure_x"] = {"level": 1, "cd": 0.0}
	print("EVODUP endure cast=", Skills.cast(world, p, "endure_x", 1), " shield=", p.shield, " x=", p.shield_x())
	var hurt: = p.shield * 0.6
	for i in 3:
		p._invuln = 0.0
		p.take_damage(hurt, world, e, false)
	print("EVODUP after shield=", p.shield, " stored=", p._shield_stored, " dealt=", 1000000000.0 - e.hp, " hp=", p.hp)
	for id in ["scar_of_tarou_x", "arclouse_dash_x", "lunatic_carrot_beat_x", "silvervine_stem_spear_x", "silvervine_root_twist_x", "bunch_of_shrimp_x", "picky_peck_x"]:
		e.position = p.position + Vector3(4, 0, 0)
		await get_tree().create_timer(0.1, true, false, true).timeout
		var was: float = e.hp
		print("EVODUP doram ", id, " cast=", Skills.cast(world, p, id, 1), " evolves_from=", GameData.EVOLUTIONS.has(id.trim_suffix("_x")))
		await get_tree().create_timer(0.7, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [OS.get_cmdline_user_args()[-1], id])
		await get_tree().create_timer(1.5, true, false, true).timeout
		print("EVODUP doram ", id, " dealt=", was - e.hp)
	world.summons.plant(world, p, Uniques.BONE_SK, 1, 2, 20.0, 2.0, 3.0, p.position + Vector3(-2, 0, 0))
	world.summons.plant(world, p, GameData.SKILLS.bio_cannibalize, 5, 2, 20.0, 4.0, 3.0)
	await get_tree().create_timer(1.2, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/plants.png" % OS.get_cmdline_user_args()[-1])
	for id in GameData.SHIELD_X:
		p.shield = 0.0
		var cast: bool = Skills.cast(world, p, str(id), 1)
		var has: = not p.shield_x().is_empty()
		p.shield = 1.0
		p._invuln = 0.0
		p.hp = p.max_hp * 0.5
		p.take_damage(50.0, world, e, false)
		p._invuln = 0.0
		print("EVODUP ", id, " cast=", cast, " x=", has, " hp=", p.hp, "/", p.max_hp, " evolves_from=", GameData.EVOLUTIONS.has(str(id).trim_suffix("_x")))
	print("EVODUP saved base=%s offered=%s" % [p.skills.has("provoke"), p._choice_pool().filter( func(o): return str(o.id).begins_with("provoke")).map( func(o): return o.id)])
	await _evodup_ninja()
	get_tree().quit()




func _orbit_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var f = load("res://scripts/ro/rebirth_flair.gd").new()
	f.looks = ["orbs", "biolab"]
	world.player.add_child(f)
	for i in 12:
		await get_tree().create_timer(0.25, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/orbit_%d.png" % [dir, i])
	get_tree().quit()



func _towerhud_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.level = 60
	p.recompute()
	for i in 5:
		Save.add_tower_build(RunSave.hero_snapshot(world))
	world.abandon_run()
	await get_tree().create_timer(0.5, true, false, true).timeout
	world.menus.show_tower()
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/towerhud.png" % dir)
	world.menus.show_tower_camp(10, "", func(): pass)
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/camp_claimed.png" % dir)
	world.enter_town("archer", "prontera")
	await get_tree().create_timer(3.0, true, false, true).timeout
	world.menus.show_kafra_talk()
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/kafra.png" % dir)
	get_tree().quit()




func _towerbuff_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	world.player.job_change(0)
	world.player.level = 60
	world.player.recompute()
	Save.add_tower_build(RunSave.hero_snapshot(world))
	world.abandon_run()
	await get_tree().create_timer(0.5, true, false, true).timeout
	world.start_tower(Save.tower_builds().size() - 1, 1)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.tower.floor = 31
	world.player.pending_levels = 0
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.6, true, false, true).timeout
	print("TOWERBUFF mult=%.3f row=%s" % [world.tower.hero_mult(), str(world.hud._buffs_now())])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/towerbuff_row.png" % dir)
	world.menus.show_equipment()
	await get_tree().create_timer(0.3, true, false, true).timeout
	for b in world.menus.find_children("*", "Button", true, false):
		if (b as Button).text.begins_with("Ver detalles"):
			(b as Button).pressed.emit()
			break
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/towerbuff_sheet.png" % dir)
	get_tree().quit()





func _festbuff_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	world.player.job_change(0)
	world.player.hel_marks = 31
	world.player.feathers = 24
	Save.add_tower_build(RunSave.hero_snapshot(world))
	var idx: = Save.tower_builds().size() - 1
	world.abandon_run()
	await get_tree().create_timer(0.5, true, false, true).timeout
	for attempt in 3:
		world.start_festival(idx)
		await get_tree().create_timer(0.8, true, false, true).timeout
		var drawn: = 0
		for c in world.hud._pact_row.get_children():
			if not c.is_queued_for_deletion():
				drawn += 1
		print("FESTBUFF attempt %d marks=%d feathers=%d drawn=%d sig_has_mark=%s" % [attempt, world.player.hel_marks, world.player.feathers, drawn, 
			str("hel_mark" in world.hud._buff_sig)])
	Save.take_tower_build(idx)
	get_tree().quit()





func _trainreset_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.menus._start_training("swordsman")
	await get_tree().create_timer(4.0, true, false, true).timeout
	world.menus.close()
	get_tree().paused = false
	world.training_levels(10)
	world.player.pending_levels = 0
	world.training_dummies(1)
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/train_panel.png" % dir)
	for what in ["pacts", "dishes", "album", "gear"]:
		world.menus.show_training_setup(what)
		await get_tree().create_timer(0.8, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/train_%s.png" % [dir, what])
		world.menus._back_to_hub()
		await get_tree().create_timer(0.3, true, false, true).timeout
		print("TRAINRESET %s closed: mode=%s paused=%s running=%s" % [what, world.menus._mode, get_tree().paused, world.running])
	print("TRAINRESET before level=%d dummies=%d" % [world.player.level, world.enemies.filter( func(e): return is_instance_valid(e) and e.id == "training_dummy").size()])
	var panel = world.hud.find_children("*", "TrainingPanel", true, false)
	var tp: TrainingPanel = panel[0] if not panel.is_empty() else null
	if tp == null:
		for n in world.find_children("*", "", true, false):
			if n is TrainingPanel:
				tp = n
				break
	tp._restart()
	print("TRAINRESET armed text=%s running=%s" % [tp._restart_btn.text if is_instance_valid(tp._restart_btn) else "?", world.running])
	tp._restart()
	await get_tree().create_timer(4.0, true, false, true).timeout
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("TRAINRESET after level=%d running=%s training=%s dummies=%d" % [world.player.level, world.running, world.training, 
		world.enemies.filter( func(e): return is_instance_valid(e) and e.id == "training_dummy").size()])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/train_after.png" % dir)
	get_tree().quit()





func _trainsafe_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.menus._start_training("swordsman")
	await get_tree().create_timer(4.0, true, false, true).timeout
	world.menus.close()
	get_tree().paused = false
	world.training_dummies(1)
	world.training_dummies(1, true)
	await get_tree().create_timer(0.3, true, false, true).timeout
	var before: = [Save.zeny(), Save.coins(), Save.material("oridecon"), Save.data.cards.duplicate(), Save.stat("best_hit")]
	world.add_zeny(5000, "loot")
	world.found_coin()
	world.gain_material("oridecon", 3)
	world._take_card("poring_card", world.player.position)
	world._track_achievements()
	world._collect({"kind": "chest", "value": 3, "node": null})
	var spent: = world.spend_run_zeny(100)
	var dummies: Array = world.enemies.filter( func(e): return is_instance_valid(e) and e.def.get("dummy", false))
	for e in dummies:
		e.hurt(e.max_hp * 10.0, Vector3.ZERO)
		world._kill(e)
	await get_tree().create_timer(0.3, true, false, true).timeout
	var alive: Array = world.enemies.filter( func(e): return is_instance_valid(e) and e.def.get("dummy", false) and not e.dead)
	var mvp_boss: = alive.filter( func(e): return e.id == "training_dummy_mvp" and e.is_boss).size()
	var after: = [Save.zeny(), Save.coins(), Save.material("oridecon"), Save.data.cards.duplicate(), Save.stat("best_hit")]
	print("TRAINSAFE same=%s dummies=%d/%d mvp_boss=%d run_zeny=%d spent=%s" % [str(before == after), alive.size(), dummies.size(), mvp_boss, world.run_zeny, str(spent)])
	if before != after:
		print("TRAINSAFE before=%s after=%s" % [str(before), str(after)])


	world.training_next_element()
	world.training_next_element()
	var els: Array = world.enemies.filter( func(e): return is_instance_valid(e) and e.def.get("dummy", false)).map( func(e): return e.element())
	world.training_dummies(1, false, true)
	for i in 2:
		world.training_next_hit()
	var p: Player = world.player
	p.position = world.enemies.filter( func(e): return is_instance_valid(e) and e.has_meta("training_hitter"))[0].position + Vector3(1.0, 0, 0)
	var hp0: = p.hp
	var seen: Array = []
	for i in 30:
		await get_tree().create_timer(0.2, true, false, true).timeout
		seen.append(int(p.hp))
	print("TRAINHIT hp over time=%s" % str(seen))
	print("TRAINHIT element=%s els=%s hit=%d hp0=%d hp=%d max=%d fell=%s running=%s taken=%d" % [world.training_element, str(els), int(world.training_hit), 
		int(hp0), int(p.hp), int(p.max_hp), str(p.fell), str(world.running), int(world.meter_stats.get("taken", 0.0))])
	get_tree().quit()




func _seek_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(4, 0, 0), true)
	e.max_hp = 1000000000000.0
	e.hp = e.max_hp
	world.spawn_projectile({"pos": e.position + Vector3(1, 0.5, 0), "dir": Vector3.LEFT, "speed": 20.0, "damage": 1.0, "pierce": 0, "delay": 0.0, 
		"size": 0.22, "color": Color.WHITE, "slow": 0.0, "knock": 0.0, "arrow": true, "hit_fx": "", "basic": true, "tag": "basic", "bounces": 3, "seek": e})
	var q: Dictionary = world.projectiles[-1]
	q.hit[e] = true
	q.life = 0.4
	await get_tree().create_timer(2.5, true, false, true).timeout
	print("SEEK left=", world.projectiles.filter( func(x): return x.has("seek") and x.get("seek") == e).size(), " alive=", is_instance_valid(e) and not e.dead)
	get_tree().quit()




func _potion_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	for i in 60:
		world._drop_item(p.position + Vector3(4.0 + randf() * 8.0, 0, -6.0 + randf() * 10.0), "potion", "")
	for i in 5:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/potion_0.png" % dir)
	await get_tree().create_timer(1.3, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/potion_1.png" % dir)
	var kinds: = {}
	for q in world.pickups:
		if q.kind == "potion":
			kinds["%s x%d pull=%s" % [q.spr, q.value, q.pull]] = int(kinds.get("%s x%d pull=%s" % [q.spr, q.value, q.pull], 0)) + 1
	print("POTIONS ", kinds)
	await get_tree().create_timer(1.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/potion_2.png" % dir)
	print("POTIONS left=", world.pickups.filter( func(q): return q.kind == "potion").size(), " hp=", p.hp, "/", p.max_hp)
	get_tree().quit()




func _critnum_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.data.rebirths["archer"] = 1
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	var gold: = Color(1, 0.85, 0.3)
	for a in [[-5.0, false, false, true], [-2.5, true, false, false], [0.0, true, true, false], [2.5, true, false, true], [5.0, true, true, true]]:
		world.number(p.position + Vector3(a[0], 1.5, -4.0), "123456", gold, true, a[1], a[2], 1.2, false, a[3])
	for i in 3:
		await get_tree().create_timer(0.14, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/critnum_%d.png" % [dir, i])
	await get_tree().create_timer(1.5, true, false, true).timeout
	var prey: = Node3D.new()
	world.fx_root.add_child(prey)
	prey.position = p.position + Vector3(3.0, 0, -2.5)

	Engine.time_scale = 0.12
	world.falcon_strike(p, [prey], 1.0, 2.0, GameData.SKILLS.falcon_assault_x)
	for i in 16:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/dive_%d.png" % [dir, i])
	get_tree().quit()


func _falcon_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout

	if "--reborn" in OS.get_cmdline_user_args():
		Save.data.rebirths["archer"] = 1
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.job_change(0)
	for i in 4:
		p.visual.face(Vector3(sin(i * PI / 2.0), 0, cos(i * PI / 2.0)))
		await get_tree().create_timer(0.7, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/falcon_%d.png" % [dir, i])
	get_tree().quit()




func _clownpick_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.data.rebirths["archer"] = 1
	world.start_run("archer")
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.show_job_change()
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/clown_change.png" % dir)
	world.menus._grace = 0.0
	world.do_job_change(1)
	await get_tree().create_timer(1.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/clown_pick.png" % dir)
	print("CLOWN options=", world.menus._choices)
	get_tree().quit()





func _startpick_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	for c in ["taekwon", "ninja", "mage"]:
		world.start_run(c)
		await get_tree().create_timer(0.6, true, false, true).timeout
		var p: Player = world.player
		world.menus.show_start_skill(p.start_options(), func(id: String):
			p.set_start_skill(id), "", "", "", p.start_passive_options())
		await get_tree().create_timer(1.2, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/start_%s.png" % [dir, c])

		world.menus._grace = 0.0
		world.menus._pick_start(p.start_options().size())
		await get_tree().create_timer(0.6, true, false, true).timeout
		print("STARTPICK %s skills=%s" % [c, p.skills.keys()])
	world.start_run("acolyte")
	await get_tree().create_timer(0.6, true, false, true).timeout
	world.menus.close()
	get_tree().paused = false
	world.do_job_change(1)
	await get_tree().create_timer(1.2, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/job_monk.png" % dir)
	world.menus._grace = 0.0
	world.menus._pick_start(world.player.job_start_options().size() + 1)
	await get_tree().create_timer(0.6, true, false, true).timeout
	print("STARTPICK monk skills=%s" % [world.player.skills.keys()])
	get_tree().quit()




func _statmax_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(0.6, true, false, true).timeout
	var p: Player = world.player
	p.stats.dex = 40
	p.stats.agi = 50
	p.stats.luk = 30
	p.recompute()
	world.menus.show_level_up([{"kind": "stat", "id": "dex", "level": 41, "from": 40, "rarity": 0, "w": 1.0}, 
		{"kind": "stat", "id": "agi", "level": 51, "from": 50, "rarity": 0, "w": 1.0}, 
		{"kind": "stat", "id": "luk", "level": 31, "from": 30, "rarity": 0, "w": 1.0}])
	await get_tree().create_timer(1.2, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/statmax.png" % dir)
	print("STATMAX move=%.2f proj=%.2f dodge=%.2f pd=%.2f" % [p.move_speed, p.proj_mult, p.dodge, p.perfect_dodge])
	get_tree().quit()




func _banish_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("mage")
	await get_tree().create_timer(0.6, true, false, true).timeout
	world.player.banishes = 2
	world.menus.auto_pick = false
	world.menus.show_level_up(world.player.build_choices())
	await get_tree().create_timer(1.0, true, false, true).timeout
	var before: Array = world.menus._choices.duplicate()
	world.menus._banish(before[1])
	await get_tree().create_timer(0.5, true, false, true).timeout
	var after: Array = world.menus._choices
	print("BANISH before=%s" % [before.map( func(o): return "%s:%s" % [o.kind, o.id])])
	print("BANISH after =%s same0=%s same2=%s changed1=%s" % [after.map( func(o): return "%s:%s" % [o.kind, o.id]), 
		after[0] == before[0], after[2] == before[2], after[1] != before[1]])
	get_tree().quit()




func _stone_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("thief")
	world.menus.close()
	get_tree().paused = false
	world.player.max_hp = 99999.0
	world.player.hp = 99999.0
	for id in ["envenom_x", "throw_stone", "throw_stone_x", "throw_huuma_x", "freezing_spear_x", "charge_arrow_x"]:
		for e in world.enemies:
			e.queue_free()
		world.enemies.clear()
		for i in 8:
			var a: = TAU * i / 8.0
			var e: Enemy = world.spawn_enemy("poring", world.player.position + Vector3(cos(a) * 3.5 + 1.5, 0, sin(a) * 2.5), true)
			if e != null:
				e.max_hp = 99999.0
				e.hp = 99999.0
				e.speed = 0.0
		await get_tree().create_timer(0.3, true, false, true).timeout
		world.player.skills.clear()
		world.player.skills[id] = {"level": 5, "cd": 999.0}
		Skills.cast(world, world.player, id, 5)
		for k in 3:
			await get_tree().create_timer(0.12, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [dir, id, k])
		await get_tree().create_timer(0.8, true, false, true).timeout
	print("STONETEST stunned=", world.smoke_stats.get("status", 0))
	get_tree().quit()







func _goldporing_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	await get_tree().create_timer(0.6, true, false, true).timeout
	var crumbs0: = Save.material("star_crumb")
	var coins0: = Save.coins()
	var ores: = 0
	for i in 200:
		world.spawn_runner()
		var e: Enemy = null
		for x in world.enemies:
			if is_instance_valid(x) and x.special == "runner" and not x.dead:
				e = x
		if e == null:
			print("GOLDPORING no runner")
			break
		var before: = world.pickups.filter( func(pk): return str(pk.get("kind", "")) == "ore").size()
		world.damage_by = world.player
		e.hp = 1.0
		world.damage_enemy(e, 1000000000000.0, Vector3.ZERO, "basic", "neutral")
		world.damage_by = null
		ores += world.pickups.filter( func(pk): return str(pk.get("kind", "")) == "ore").size() - before
		await get_tree().process_frame
	print("GOLDPORING 200 catches: ores=%d crumbs=%d coins=%d" % [ores, Save.material("star_crumb") - crumbs0, Save.coins() - coins0])
	get_tree().quit()


func _goldbox_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	await get_tree().create_timer(0.6, true, false, true).timeout
	var p: Player = world.player
	world._drop_chest(p.position + Vector3(4.0, 0, 0), GameData.CHEST_ROLLS.golden_poring, 3)
	world._drop_chest(p.position + Vector3(-4.0, 0, 0), GameData.CHEST_ROLLS.boss, 2)
	await get_tree().create_timer(1.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/goldbox_ground.png" % dir)
	p.position += Vector3(4.0, 0, 0)
	await get_tree().create_timer(1.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/goldbox_open.png" % dir)
	get_tree().quit()




func _claim_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var ids: Array = GameData.ACHIEVEMENTS.keys().slice(0, 6)
	for id in ids:
		Save.complete_achievement(id)
	var shot: = func(n: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	world.menus.show_class_select()
	await wait.call(0.8)
	await shot.call("0_select")
	world.menus._album_tab = "cards"
	world.menus.show_album()
	await wait.call(0.6)
	await shot.call("1_album_cards")
	world.menus._album_tab = "ach"
	world.menus.show_album()
	await wait.call(0.6)
	await shot.call("2_ach")
	var c0: = Save.coins()
	world.menus._claim_achievement(ids[0])
	await wait.call(0.15)
	await shot.call("3_claim_one")
	world.menus._claim_all_achievements()
	await wait.call(0.15)
	await shot.call("4_claim_all_mid")
	await wait.call(0.8)
	await shot.call("5_claim_all_done")
	print("CLAIMTEST coins %d -> %d unclaimed=%d" % [c0, Save.coins(), Save.unclaimed_achievements().size()])
	get_tree().quit()




func _options_test(dir: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	var m: Menus = world.menus
	m.show_options()
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/options.png" % dir)

	m._reopen_options("game")
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/options_game.png" % dir)
	var shot: = func(name: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])

	world.toggle_fullscreen()
	await get_tree().create_timer(1.0, true, false, true).timeout
	print("OPT fullscreen on: mode=%d" % DisplayServer.window_get_mode())
	await shot.call("options_full")
	world.toggle_fullscreen()
	await get_tree().create_timer(1.0, true, false, true).timeout
	print("OPT fullscreen off: mode=%d" % DisplayServer.window_get_mode())
	Save.set_setting("vsync", false)
	Save.set_setting("max_fps", 30)
	Save.set_setting("show_fps", true)
	world.apply_video_settings()
	await get_tree().create_timer(2.0, true, false, true).timeout
	print("OPT vsync=%d max_fps=%d fps=%d label=%s" % [DisplayServer.window_get_vsync_mode(), Engine.max_fps, 
		Engine.get_frames_per_second(), world._fps_label.text if world._fps_label != null else "-"])
	Save.set_setting("master", 0.5)
	Save.set_setting("mute_unfocused", true)
	world.apply_audio_settings()
	var mi: = AudioServer.get_bus_index("Master")
	print("OPT master_db=%.1f muted=%s" % [AudioServer.get_bus_volume_db(mi), AudioServer.is_bus_mute(mi)])
	world._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	print("OPT unfocused muted=%s" % AudioServer.is_bus_mute(mi))
	world._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	print("OPT focused muted=%s" % AudioServer.is_bus_mute(mi))
	m.close_options()
	world.start_run("swordsman")
	await get_tree().create_timer(0.5, true, false, true).timeout
	Save.set_setting("damage_numbers", false)
	Save.set_setting("screen_shake", false)
	var n = world.number(world.player.position, "123", Color.WHITE)
	var t = world.number(world.player.position, "Miss", Color.WHITE)
	world.shake(1.0)
	print("OPT damage number hidden=%s other text shown=%s shake=%.1f" % [n == null, t != null, world._shake])
	Save.set_setting("damage_numbers", true)
	Save.set_setting("screen_shake", true)
	Save.set_setting("show_fps", false)
	Save.set_setting("max_fps", 0)
	Save.set_setting("vsync", true)
	world.apply_video_settings()
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("OPT reset label=%s max_fps=%d" % [world._fps_label != null, Engine.max_fps])
	get_tree().quit()




func _banishstat_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("mage")
	await get_tree().create_timer(0.6, true, false, true).timeout
	var p: Player = world.player
	p.banish({"kind": "stat", "id": "dex", "level": 1})
	var seen: = 0
	for i in 400:
		for o in p.build_choices():
			if o.kind == "stat" and o.id == "dex":
				seen += 1
	print("BANISHSTAT dex seen=%d banished=%s" % [seen, p.banished])
	get_tree().quit()




func _prochit_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	p.max_hp = 99999.0
	p.hp = 99999.0
	p.album_cards.clear()
	for c in GameData.CARDS:
		if GameData.CARDS[c].has("proc_hit"):
			p.album_cards.append(str(c))
	p.recompute()
	p.max_hp = 99999.0
	p.hp = 99999.0
	var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(2, 0, 0), true)
	e.max_hp = 99999.0
	e.hp = 99999.0
	e.speed = 0.0
	var casts: = {}
	for i in 400:
		p._invuln = 0.0
		p.dodge = 0.0
		p.perfect_dodge = 0.0
		var before: = p._proc_hit_cd.duplicate()
		p.take_damage(5.0, world, e)
		for k in p._proc_hit_cd:
			if float(p._proc_hit_cd[k]) != float(before.get(k, -1.0)):
				casts[k] = int(casts.get(k, 0)) + 1
		if i % 100 == 50:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/hit_%d.png" % [dir, i])
		await get_tree().create_timer(0.03, true, false, true).timeout
	print("PROCHIT cards=%d casts=%s" % [p.procs_hit.size(), casts])
	get_tree().quit()





func _batch21_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shot: = func(name: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	print("BATCH danger range prontera=%s geffen=%s" % [GameData.stage_danger_range("prontera", 1), GameData.stage_danger_range("orc", 1)])

	world.start_run("gunslinger")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	for k in 5:
		p.add_skill("coin_flip")
	p.recompute()
	for i in 6:
		p.gain_coin(world, 1.0)
	await get_tree().create_timer(0.8, true, false, true).timeout
	await shot.call("coins")

	world.altars.spawn("odin", p.position + Vector3(4, 0, 0))
	world.altars.spawn("hypnotist", p.position + Vector3(-12, 0, 3))
	await get_tree().create_timer(1.5, true, false, true).timeout
	await shot.call("altar_hypno")

	Save.set_setting("hold_levels", true)
	p.pending_levels = 3
	await get_tree().create_timer(0.8, true, false, true).timeout
	print("BATCH held: mode=%s pending=%d" % [world.menus.mode(), p.pending_levels])
	await shot.call("held_button")
	world.open_held_levels()
	await get_tree().create_timer(0.8, true, false, true).timeout
	print("BATCH opened: mode=%s" % world.menus.mode())
	world.menus.hide_level_up()
	get_tree().paused = false
	p.pending_levels = 0
	Save.set_setting("hold_levels", false)
	world.menus.show_pause()
	await get_tree().create_timer(0.6, true, false, true).timeout
	await shot.call("pause")
	world.menus._resume()
	await get_tree().create_timer(0.3, true, false, true).timeout
	for pet_id in ["poring", "smokie", "isis"]:
		world.menus.show_taming(pet_id, true, func(): pass)
		await get_tree().create_timer(3.2, true, false, true).timeout
		await shot.call("taming_" + pet_id)
		await get_tree().create_timer(2.0, true, false, true).timeout
	await get_tree().create_timer(2.0, true, false, true).timeout

	world.menus.show_job_change()
	await get_tree().create_timer(0.2, true, false, true).timeout
	world.menus.close()
	get_tree().paused = false
	var pal: = RoAssets.cloth_palette("priest", 4)
	print("BATCH priest dye4 palette=%s" % pal)
	get_tree().quit()





func _dual_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shot: = func(name: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	world.start_run("thief")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.job_change(0)
	var eq: = p.equipment
	print("DUAL assassin katar: dual_ok=%s weapon=%s" % [eq.dual_ok(), eq.slots.weapon.id])
	eq.bag.append(Equipment.make("stiletto", 1))
	eq.equip_from_bag(eq.bag.size() - 1, "weapon")
	eq.bag.append(Equipment.make("damascus", 2))
	eq.equip_from_bag(eq.bag.size() - 1)
	for k in 5:
		p.add_skill("left_hand_mastery")
	p.recompute()
	print("DUAL daggers: dual_ok=%s right=%s left=%s share=%.2f view=%s" % [eq.dual_ok(), eq.slots.weapon.id, 
		eq.offhand().get("id", "-"), eq.offhand_share, p.weapon_view()])
	for i in 6:
		var e: = world.spawn_enemy("poring", p.position + Vector3(1.2, 0, 0.3 * i), true, false)
		if e != null:
			e.max_hp = 1000000.0
			e.hp = e.max_hp
			e.speed = 0.2
	await get_tree().create_timer(2.0, true, false, true).timeout
	await shot.call("assassin_dual")
	world.menus.show_equipment("shield")
	await get_tree().create_timer(0.6, true, false, true).timeout
	await shot.call("assassin_equip")
	world.menus.close()
	get_tree().paused = false

	eq.bag.append(Equipment.make("jur", 1))
	eq.equip_from_bag(eq.bag.size() - 1, "weapon")
	p.recompute()
	print("DUAL katar again: dual_ok=%s left=%s bag_has_damascus=%s view=%s" % [eq.dual_ok(), eq.offhand().get("id", "-"), 
		eq.bag.any( func(it): return it.id == "damascus"), p.weapon_view()])

	world.start_run("ninja")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var n: Player = world.player
	n.job_change(0)
	var r: = n.equipment.receive(Equipment.make("kagekiri", 1))
	n.recompute()
	print("DUAL kagerou receive: result=%s slot=%s left=%s" % [r.result, r.slot, n.equipment.offhand().get("id", "-")])
	get_tree().quit()




func _broadcast_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	var b = world.get_children().filter( func(n): return n.get_script() == preload("res://scripts/ui/broadcast.gd"))[0]
	b.set_process(true)
	b.say(tr("[Aviso] Hay una actualización nueva (v%s). Por favor reinicia el juego para instalarla.") % "0.1.110")
	b.say("[GM] Servidor de prueba: ¡gracias por jugar!")
	for i in 3:
		await get_tree().create_timer(1.6, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/bc_%d.png" % [dir, i])
	get_tree().quit()




func _runopts_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shot: = func(name: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	world.start_run("swordsman")
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.use_power("berserk_potion")
	await get_tree().create_timer(0.5, true, false, true).timeout
	await shot.call("1_berserk")
	world.menus.show_pause()
	await get_tree().create_timer(0.5, true, false, true).timeout
	await shot.call("2_pause")
	world.menus.show_options()
	await get_tree().create_timer(0.5, true, false, true).timeout
	await shot.call("3_options")
	world.menus.close_options()
	await get_tree().create_timer(0.5, true, false, true).timeout
	await shot.call("4_closed")
	get_tree().quit()




func _job_show_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("acolyte")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.max_hp = 99999.0
	p.hp = p.max_hp
	var shot: = func(name: String):
		await RenderingServer.frame_post_draw
		var img: = get_viewport().get_texture().get_image()
		img.get_region(Rect2i(img.get_width() / 2 - 260, img.get_height() / 2 - 300, 520, 440)).save_png("%s/%s.png" % [dir, name])
	p.job_change(0)
	world.job_change_show(p)
	for k in 4:
		await get_tree().create_timer(0.25, true, false, true).timeout
		await shot.call("job_%d" % k)
	await get_tree().create_timer(1.5, true, false, true).timeout
	Skills.cast(world, p, "increase_agi", 3)
	await get_tree().create_timer(0.3, true, false, true).timeout
	await shot.call("agi")
	p.shield = 0.0
	Skills.cast(world, p, "assumptio", 3)
	await get_tree().create_timer(0.4, true, false, true).timeout
	await shot.call("assumptio")
	await get_tree().create_timer(1.0, true, false, true).timeout
	p.hp = p.max_hp * 0.4
	Skills.cast(world, p, "heal", 5)
	await get_tree().create_timer(0.15, true, false, true).timeout
	await shot.call("heal")
	await get_tree().create_timer(0.3, true, false, true).timeout
	await shot.call("heal_b")
	await get_tree().create_timer(2.5, true, false, true).timeout
	await shot.call("glow")
	get_tree().quit()





func _eos_quit_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	var eos: Node = world.net.eos()
	print("EOSQUIT setup=", await eos.setup_async())
	await get_tree().create_timer(2.0, true, false, true).timeout
	print("EOSQUIT closing")
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	get_tree().quit()




func _coins_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("gunslinger")
	await get_tree().create_timer(0.5, true, false, true).timeout
	world.player.coins = 5
	world.get_tree().paused = false
	for k in 6:
		await get_tree().create_timer(0.35, true, false, true).timeout
		await RenderingServer.frame_post_draw
		var img: = get_viewport().get_texture().get_image()
		img.get_region(Rect2i(img.get_width() / 2 - 120, img.get_height() / 2 - 170, 240, 240)).save_png("%s/coins_%d.png" % [dir, k])
	get_tree().quit()






func _cleave_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.skills.clear()
	var agi: = 10
	var sm: = 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--cleave-agi="):
			agi = int(a.get_slice("=", 1))
		elif a.begins_with("--cleave-sm="):
			sm = int(a.get_slice("=", 1))
	if sm > 0:
		p.skills["sword_mastery"] = {"level": sm}
	p.base_stats["agi"] = int(p.base_stats.get("agi", 0)) + agi
	p.recompute()
	var mobs: Array = []
	for i in 16:
		var a: = TAU * i / 16.0
		var e: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * (1.5 + 3.5 * float(i % 4) / 3.0), true, false)
		if e != null:
			e.max_hp = 10000000.0
			e.hp = e.max_hp
			e.speed = 0.0
			mobs.append(e)
	p._attack_timer = 99.0
	await get_tree().create_timer(0.3, true, false, true).timeout
	for e in mobs:
		e.hp = e.max_hp
	p._attack_timer = 0.0
	p._basic_attack(0.0, world)
	var hit: = mobs.filter( func(e): return e.hp < e.max_hp).size()
	var dmg: Array = mobs.map( func(e): return roundi(e.max_hp - e.hp)).filter( func(d): return d > 0)
	dmg.sort()
	print("CLEAVE agi_extra=%d sm=%d hit=%d of %d dmg=%s" % [p.agi_extra(), sm, hit, mobs.size(), str(dmg)])
	get_tree().quit()




func _lethal_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.set_upgrade_level("telescope", 3)
	world.start_run("swordsman")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.skills.clear()
	p.recompute()
	p.crit = 1.0
	p.crit_dmg = 5.5
	p.ultra_crit = true
	print("LETHAL meta reach=", p.meta.get("reach", 0.0))
	for i in 24:
		var a: = TAU * i / 24.0
		var e: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * (1.5 + float(i % 3)), true, false)
		if e != null:
			e.max_hp = 10000000.0
			e.hp = e.max_hp
			e.speed = 0.0
	for k in 8:
		await get_tree().create_timer(0.25, true, false, true).timeout
		p.crit = 1.0
		p.crit_dmg = 5.5
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/l_%d.png" % [dir, k])
	print("LETHAL count=", world.smoke_stats.get("lethal", 0))
	get_tree().quit()




func _combo_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("mage")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.skills.clear()
	p.recompute()
	p._attack_timer = 999.0
	print("COMBO frost: ", world.menus._skill_desc("frost_diver"))
	print("COMBO jupitel: ", world.menus._skill_desc("jupitel_thunder"))
	print("COMBO fire: ", world.menus._skill_desc("fire_bolt"))
	var mobs: Array = []
	for i in 4:
		var e: = world.spawn_enemy("poring", p.position + Vector3(-2.5 + i * 1.7, 0, -1.5), true, false)
		e.max_hp = 1000000.0
		e.hp = e.max_hp
		e.speed = 0.0
		world.apply_status(e, "freeze" if i < 2 else "stone", 30.0)
		mobs.append(e)
	await get_tree().create_timer(0.2, true, false, true).timeout
	for i in 4:
		world.damage_tag = "test"
		world.damage_enemy(mobs[i], 50.0, Vector3.ZERO, "skill", "wind" if i < 2 else "fire")
	await get_tree().create_timer(0.15, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/combo.png" % dir)
	print("COMBO meter test=%.0f status_combo=%.0f" % [float(world.meter.get("test", {}).get("dmg", 0.0)), float(world.meter.get("status_combo", {}).get("dmg", 0.0))])


	p.job_change(0)
	var lone: Array = []
	for i in 3:
		var m: = world.spawn_enemy("poring", p.position + Vector3(-4.0 + i * 4.0, 0, 3.0), true, false)
		m.max_hp = 10000000.0
		m.hp = m.max_hp
		m.speed = 0.0
		lone.append(m)
	var clock: = world.time
	for k in 15:
		world.time = clock
		for i in 3:
			world.damage_enemy(lone[i], 50.0, Vector3.ZERO, "skill", "earth", "quagmire")
			world.damage_enemy(lone[i], 50.0, Vector3.ZERO, "skill", ["fire", "water", "wind"][i], ["fire_bolt", "frost_diver", "jupitel_thunder"][i])
		await get_tree().create_timer(0.15, true, false, true).timeout
	print("COMBO earth clock_held=%s wiz_combo dmg=%.0f hits=%d job=%s" % [world.time == clock, float(world.meter.get("wiz_combo", {}).get("dmg", 0.0)), int(world.meter.get("wiz_combo", {}).get("hits", 0)), p.job2.get("id", "")])
	get_tree().quit()




func _unique_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shot: = func(name: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])

	for look in [["swordsman", ["orc_hero_helm", "beelzebub_wing", "queen_wings", "golden_bug_shell"]], 
			["acolyte", ["maya_crown", "beelzebub_wing", "queen_wings"]], ["thief", ["bone_helm", "queen_wings"]]]:
		world.start_run(look[0])
		await get_tree().create_timer(0.5, true, false, true).timeout
		for id in look[1]:
			var it: = Equipment.make(id, 0)
			var slot: = str(Equipment.item_def(it).slot)
			world.player.equipment.slots["acc1" if slot == "acc" else slot] = it
		world.player.recompute()
		world._cam_distance = 12.0
		for k in 4:
			world.player.visual.face(Vector3(cos(TAU * k / 4.0 + 0.4), 0, sin(TAU * k / 4.0 + 0.4)))
			await get_tree().create_timer(0.4, true, false, true).timeout
			await shot.call("look_%s_%d" % [look[0], k])
		world.abandon_run()
		get_tree().paused = false
		await get_tree().create_timer(0.3, true, false, true).timeout
	world._cam_distance = 42.0
	world.start_run("merchant")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.max_hp = 99999.0
	p.hp = 99999.0
	for id in ["orcish_axe", "maya_crown", "beelzebub_wing"]:
		var it: = Equipment.make(id, 0)
		var slot: = str(Equipment.item_def(it).slot)
		p.equipment.slots["acc1" if slot == "acc" else slot] = it
	p.recompute()
	for i in 30:
		var a: = TAU * i / 30.0
		var e: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * (2.0 + float(i % 4)), true, false)
		if e != null:
			e.max_hp = 3000.0
			e.hp = e.max_hp
	for k in 6:
		await get_tree().create_timer(1.2, true, false, true).timeout
		await shot.call("run_%d" % k)
	print("UNIQ meter: ", world.meter)

	GameData.set_meta("force_unique", true)
	world._drop_chest(p.position + Vector3(0.5, 0, 0.5), 1, 1)
	for k in 5:
		await get_tree().create_timer(0.7, true, false, true).timeout
		await shot.call("reveal_%d" % k)
	print("UNIQ storage: ", Save.storage().map( func(x): return x.id))
	world.abandon_run()
	get_tree().paused = false
	world.menus.show_server_select("swordsman")
	await get_tree().create_timer(1.0, true, false, true).timeout
	await shot.call("maps")
	world.menus.show_loadout("swordsman")
	await get_tree().create_timer(0.8, true, false, true).timeout
	await shot.call("loadout")
	get_tree().quit()




func _meter_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shot: = func(name: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	world.start_run("swordsman")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.max_hp = 99999.0
	p.hp = 99999.0
	world.autopilot = true
	Engine.time_scale = 3.0
	var boss: = world.spawn_enemy("vagabond_wolf", p.position + Vector3(3, 0, 0), true, false)
	await get_tree().create_timer(12.0, true, false, true).timeout
	Engine.time_scale = 1.0
	await shot.call("hud")
	for m in ["damage", "boss", "taken", "summary"]:
		world.meter_details.open(m)
		await get_tree().create_timer(0.7, true, false, true).timeout
		await shot.call("details_" + m)
	print("METER boss=", world.meter_boss.keys(), " taken=", world.meter_taken.keys())
	print("METER short=", [DamageMeter.short(9999.0), DamageMeter.short(2500000.0), DamageMeter.short(45000000000.0), DamageMeter.short(1519215100000.0), DamageMeter.short(3.1e+15)])
	var big: = ["2450000", "45200000000", "14370000000000", "3100000000000000"]
	print("METER numbers=", big.map( func(n): return RoAssets.shown_digits(n)), " atlas=", RoAssets.glyph_atlas().rects.keys())
	for i in big.size():
		RoAssets.damage_text(big[i]).get_image().save_png("%s/number_%d.png" % [dir, i])
	get_tree().quit()




func _tank_test(dir: String, who: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var cls: = "swordsman" if who == "paladin" else "acolyte"
	Save.data.rebirths[cls] = 1
	world.start_run(cls)
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.reborn = true
	p.job_change(1)
	print("TANK job=", p.job2.get("id", ""))
	p.skills.clear()
	var kit: = ["gospel", "martyrs_reckoning", "faith", "reflect_shield", "auto_guard"] if who == "paladin" else ["steel_body", "call_spirits", "triple_attack"]
	for id in kit:
		for k in 5:
			p.add_skill(id)
	p.album_cards = ["dark_lord_card", "marine_sphere_card", "banshee_card"]
	p.base_stats["vit"] = int(p.base_stats.get("vit", 0)) + 30
	p.recompute()
	p.spheres = p.sphere_max
	p.max_hp = 99999.0
	p.hp = 99999.0
	world.autopilot = true
	for i in 40:
		var a: = TAU * i / 40.0
		var e: = world.spawn_enemy("high_orc" if GameData.MONSTERS.has("orc_warrior") else "poring", p.position + Vector3(cos(a), 0, sin(a)) * (2.0 + float(i % 4)), true, false)
		if e != null:
			e.max_hp = 20000.0
			e.hp = e.max_hp
	var seen: = {}
	for k in 30:
		await get_tree().create_timer(0.5, true, false, true).timeout
		p.hp = maxf(p.hp, 50000.0)
		for pw in p.powers:
			seen[pw] = true
		if k in [8, 16, 24]:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [dir, who, k])
	print("TANK powers seen=", seen.keys(), " max_hp=", p.max_hp, " basic_atk=", p.basic_atk())
	print("TANK meter=", world.meter_sorted().map( func(r): return "%s=%d" % [r.tag, roundi(r.dmg)]))
	get_tree().quit()




func _rebirthui_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.menus.show_rebirth("swordsman")
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/book.png" % dir)
	world.menus._rebirth_reveal("swordsman", ColorRect.new())
	await get_tree().create_timer(3.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/reveal.png" % dir)
	get_tree().quit()




func _mvphp_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	for sid in ["prontera", "payon", "juperos"]:
		for d in [1, 15, 16]:
			world.set_stage(sid)
			world.start_run("swordsman")
			Save.data["max_danger"] = GameData.DANGER_MAX
			world.danger = d
			world.time = float(world.stage.mvp_time)
			var e: = world.spawn_enemy(str(world.stage.mvp), world.player.position + Vector3(8, 0, 0), true, false)
			var hp: = e.max_hp * GameData.RAID_HP_BASE * GameData.MVP_RAID_HP
			print("MVPHP %s %s d=%d hp=%d" % [sid, world.stage.mvp, d, roundi(hp)])
			world.abandon_run()
	get_tree().quit()




func _protect_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.add_zeny(5000000)
	Save.add_material("oridecon", 200)
	Save.add_material("hd_oridecon", 200)
	Save.add_to_storage(Equipment.make("sword", 1))
	var it: Dictionary = Save.storage().back()
	it["refine"] = 7
	var m: = world.menus
	m._refine_uid = str(it.uid)
	Save.set_setting("refine_protect", true)
	for mat in ["oridecon", "hd_oridecon"]:
		m._refine_mat = mat
		var low: = int(it.refine)
		var broke: = false
		var dropped: = false
		var before: = Save.zeny()
		for i in 40:
			var lv: = int(it.refine)
			m._do_refine()
			if Save.storage_item(str(it.uid)).is_empty():
				broke = true
				break
			if int(it.refine) < lv:
				dropped = true
		print("PROTECT %s: refine %d -> %d broke=%s dropped=%s zeny spent=%d" % [mat, low, int(it.refine), broke, dropped, before - Save.zeny()])
		it["refine"] = 7
	m.show_refiner()
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/refiner.png" % dir)
	get_tree().quit()






func _newmaps_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var pics: = {}
	var snap: = func(name: String):
		await RenderingServer.frame_post_draw
		pics[name] = get_viewport().get_texture().get_image()


	Save.data["max_danger"] = 13
	for sid in GameData.STAGES:
		if not sid in ["ice_dun", "ra_san", "thor"]:
			Save.clear_stage(sid)
	world.menus.show_server_select("swordsman")
	await get_tree().create_timer(1.0, true, false, true).timeout
	await snap.call("worldmap")
	var ws: Node = null
	var stack: Array = [get_tree().root]
	while not stack.is_empty() and ws == null:
		var n: Node = stack.pop_back()
		if n is WorldSelect:
			ws = n
		stack.append_array(n.get_children())
	if ws != null:
		ws.call("_select_region", "rachel")
		await get_tree().create_timer(0.6, true, false, true).timeout
		await snap.call("worldmap_rachel")
	world.menus.close()
	if "--newmaps-only-map" in OS.get_cmdline_user_args():
		for k in pics:
			pics[k].save_png("%s/%s.png" % [dir, k])
		get_tree().quit()
		return
	for st in [["ice_dun", "mage", "glacial_heart", "cold_bolt"], ["ra_san", "swordsman", "dark_rune", ""], ["thor", "mage", "ifrit_mask", "fire_wall"], ["ice_dun", "swordsman", "dark_rune", ""]]:
		world.set_stage(str(st[0]))
		world.start_run(str(st[1]))
		world.menus.close()
		get_tree().paused = false
		await get_tree().create_timer(0.5, true, false, true).timeout
		var p: Player = world.player
		var it: = Equipment.make(str(st[2]), 0)
		var slot: = str(Equipment.item_def(it).slot)
		p.equipment.slots["acc1" if slot == "acc" else slot] = it
		if str(st[3]) != "":
			p.add_skill(str(st[3]))
		p.recompute()
		p.max_hp = 99999.0
		p.hp = 20000.0
		world.time = 300.0
		var stage: Dictionary = GameData.STAGES[st[0]]
		for ev in stage.events:
			if ev.type in ["elite", "boss"] and float(ev.at) < 300.0:
				world.spawn_enemy(str(ev.mob), p.position + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)), true)
		for i in 24:
			var sp: Dictionary = stage.spawns[i % stage.spawns.size()]
			var a: = TAU * i / 24.0
			world.spawn_enemy(str(sp.mob), p.position + Vector3(cos(a), 0, sin(a)) * (3.0 + float(i % 3) * 1.5), true)

		if st[0] == "thor":
			p.uniq["heat"] = 11
		for k in 3:
			await get_tree().create_timer(2.0, true, false, true).timeout
			p.hp = minf(p.hp, 20000.0)
			await snap.call("%s_%s_%d" % [st[0], st[2], k])
		print("NEWMAPS %s enemies=%d meter=%s uniq=%s" % [st[0], world.enemies.size(), world.meter.keys(), 
			p.uniq.keys().filter( func(k): return not str(k).ends_with("_nodes"))])
		world.abandon_run()
		get_tree().paused = false
		await get_tree().create_timer(0.5, true, false, true).timeout
	for k in pics:
		pics[k].save_png("%s/%s.png" % [dir, k])
	get_tree().quit()




func _ruwach_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	GameData.set_meta("no_spawn", true)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("acolyte")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.3, true, false, true).timeout
	var p: Player = world.player
	for k in 5:
		p.add_skill("ruwach")
	world._cam_distance = 24.0
	var pics: = {}
	for step in 3:
		p.stats["int"] = 0 if step == 0 else 10
		p.recompute()
		if step == 2:
			p.extra_count = 2
		Skills.cast(world, p, "ruwach", 5, "ruwach")
		await get_tree().create_timer(0.6, true, false, true).timeout
		await RenderingServer.frame_post_draw
		pics["ruwach_%d" % step] = get_viewport().get_texture().get_image()
		print("RUWACH step %d area=%.2f flames=%d" % [step, p.area_mult, world._orbits[0].nodes.size() if not world._orbits.is_empty() else 0])
	for k in pics:
		pics[k].save_png("%s/%s.png" % [dir, k])
	get_tree().quit()





func _monk_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	GameData.set_meta("no_spawn", true)
	await get_tree().create_timer(1.0, true, false, true).timeout
	Save.data.rebirths["acolyte"] = 1
	world.start_run("acolyte")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.3, true, false, true).timeout
	var p: Player = world.player
	p.level = 30
	p.job_change(1)
	for id in ["call_spirits", "critical_explosion"]:
		for k in 5:
			p.add_skill(id)
	p.recompute()
	p.max_hp = 99999.0
	p.hp = p.max_hp
	world._cam_distance = 22.0
	print("MONK job=%s spheres max=%d power=%.2f" % [p.job2.get("id", ""), p.sphere_max, p.sphere_power])
	for i in 18:
		var a: = TAU * i / 18.0
		var e: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * (1.6 + (i % 3) * 0.9), true)
		if e != null:
			e.speed = 0.0
			e.max_hp = 999999.0
			e.hp = e.max_hp
	var pics: = {}
	for k in 16:
		await get_tree().create_timer(0.5, true, false, true).timeout
		p.hp = p.max_hp
		print("MONK t=%.1f spheres=%d fury=%s crit=%.2f basic=%.2f aspd_bonus=%.2f" % [k * 0.5, p.spheres, p.powers.has("critical_explosion"), 
			p.crit, p.basic_mult, p.aspd_bonus])
		await RenderingServer.frame_post_draw
		pics["t%02d" % k] = get_viewport().get_texture().get_image()
	p.add_skill("asura_strike")
	p.spheres = p.sphere_max
	Skills.cast(world, p, "asura_strike", 1, "asura_strike")
	for k in 4:
		await get_tree().create_timer(0.2, true, false, true).timeout
		await RenderingServer.frame_post_draw
		pics["asura_%d" % k] = get_viewport().get_texture().get_image()
	for k in pics:
		pics[k].save_png("%s/%s.png" % [dir, k])
	get_tree().quit()






func _karma_test(dir: String, side: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("karma_test", true)
	GameData.set_meta("tour_god", true)
	var pics: = {}
	var shot: = func(key: String):
		await RenderingServer.frame_post_draw
		pics[key] = get_viewport().get_texture().get_image()

	var wait: = func(t: float):
		await get_tree().create_timer(t, true, false, true).timeout
		if world.menus.mode() != "corrupt":
			world.menus.close()
			get_tree().paused = false
	await wait.call(1.0)
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await wait.call(0.5)
	var p: Player = world.player
	world._cam_distance = 16.0
	var k: Karma = world.karma

	var d: = world.spawn_enemy("dark_priest", p.position + Vector3(3.5, 0, 2.0), true, false, "corrupto")
	d.speed = 0.0
	await wait.call(1.2)
	await shot.call("1_demon")
	world.damage_by = p
	world.damage_enemy(d, d.max_hp * 2.0, Vector3.ZERO)
	await wait.call(0.8)
	await shot.call("2_corrupt_chest")
	k.chest_choice(p.position, p)
	await wait.call(0.6)
	await shot.call("3_choice")
	world.menus.close()
	get_tree().paused = false

	k.path = "dark"
	k.chest_choice(p.position, p)
	await wait.call(0.6)
	await shot.call("3a_choice_path")
	world.menus.close()
	get_tree().paused = false
	k.path = ""

	world.menus.auto_pick = true
	var lv: = p.level
	k.purify_chest(p.position, p)
	print("KARMA purify level %d -> %d karma=%d" % [lv, p.level, k.value])
	var hp0: = p.hp
	k.open_chest(p.position, p)
	print("KARMA open hp %.0f -> %.0f karma=%d level=%d marks=%d feathers=%d foe=%d/%d dmg_mult=%.3f max_hp=%.0f" % [hp0, p.hp, k.value, p.level, p.hel_marks, p.feathers, k.hel_marks, k.feathers, p.dmg_mult, p.max_hp])
	var foe: = world.spawn_enemy("poring", p.position + Vector3(6, 0, 6), true)
	if foe != null:
		print("KARMA foe price: poring hp=%.0f dmg=%.1f (base %.0f / %.1f)" % [foe.max_hp, foe.damage, float(GameData.MONSTERS.poring.get("hp", 0.0)), float(GameData.MONSTERS.poring.get("damage", 0.0))])


	world.menus.auto_pick = false
	var res: = []
	for id in ["excalibur", "sleipnir", "cotton_shirt"]:
		if not GameData.ITEMS.has(id):
			continue
		var it: = Equipment.make(id, 2)
		p.equipment.bag.append(it)
		res.append({"item": it, "result": "bagged", "slot": str(GameData.ITEMS[id].slot), "zeny": 0})
	var bag0: = p.equipment.bag.size()
	world.menus.show_chest(res, 2, "", "chest_corrupt")
	await get_tree().create_timer(1.8, true, false, true).timeout
	await shot.call("3b_open_chest")
	for b in world.menus.find_children("*", "Button", true, false):
		if (b as Button).text.begins_with("Vender todo"):
			(b as Button).pressed.emit()
			print("KARMA sell all: %s" % (b as Button).text)
	print("KARMA sell all bag %d -> %d" % [bag0, p.equipment.bag.size()])
	await get_tree().create_timer(0.3, true, false, true).timeout
	await shot.call("3c_sold")
	world.menus.close()
	get_tree().paused = false
	world.menus.auto_pick = true
	await wait.call(1.0)
	world.menus.close()
	get_tree().paused = false

	world.altars.spawn("baldur", p.position + Vector3(-4, 0, 1))
	world.altars.spawn("hel", p.position + Vector3(4, 0, 1))
	p.position += Vector3(-2.5, 0, 0.6)
	await wait.call(1.2)
	await shot.call("4_altars")
	p.hurt_at = world.clock
	p.position = world.altars.waiting[0].pos
	await wait.call(GameData.ALTAR_CHANNEL + 0.6)
	print("KARMA baldur while hurt: waiting=%d fill=%.2f dist=%.2f hurt_at=%.1f time=%.1f" % [world.altars.waiting.size(), float(world.altars.waiting[0].fill), p.position.distance_to(world.altars.waiting[0].pos), p.hurt_at, world.time])
	p.hurt_at = world.clock - 10.0
	await wait.call(GameData.ALTAR_CHANNEL + 0.6)
	print("KARMA baldur calm: waiting=%d karma=%d max_hp=%.0f" % [world.altars.waiting.size(), k.value, p.max_hp])

	k.add(-80 - k.value)
	await wait.call(0.5)
	await shot.call("5_veil_dark")
	k.add(80 - k.value)
	await wait.call(0.5)
	await shot.call("6_veil_light")
	k.add((60 if side == "light" else -60) - k.value)

	world.raid.open_portal(world.stage.mvp)
	p.position = world.raid.portal_pos
	for i in 120:
		await wait.call(0.25)
		if world.raid.state == "fight" and world.raid.boss != null:
			break
	await wait.call(1.0)
	var b: Enemy = world.raid.boss
	world.damage_by = p
	world.damage_enemy(b, b.max_hp * 2.0, Vector3.ZERO)
	for i in 60:
		await wait.call(0.25)
		if world.raid._kportal_pos != Vector3.INF:
			break
	p.position = world.raid.center + Vector3(0, 0, 3.0)
	await wait.call(1.0)
	await shot.call("7_exits")
	print("KARMA exits: exit=%s route=%s side=%s" % [world.raid.portal_pos != Vector3.INF, world.raid._kportal_pos != Vector3.INF, world.raid._kside])

	p.position = world.raid._kportal_pos
	for i in 120:
		await wait.call(0.25)
		if world.raid.state == "fight" and world.raid.boss != null:
			break
	await wait.call(1.5)
	if world.raid.boss != null:
		world.raid.boss.speed = 0.0
		p.position = world.raid.boss.position + Vector3(1.5, 0, 3.0)
	await wait.call(0.4)
	await shot.call("8_route")
	b = world.raid.boss
	print("KARMA route boss=%s hp=%.0f karma.route=%s map=%s" % [b.id if b != null else "-", b.max_hp if b != null else 0.0, k.route, world.map.map_name])
	world.damage_enemy(b, b.max_hp * 2.0, Vector3.ZERO)
	for i in 60:
		await wait.call(0.25)
		if world.raid.portal_pos != Vector3.INF and world.raid._return_portal:
			break
	await wait.call(1.0)
	await shot.call("9_route_won")
	print("KARMA won boon=%s x%d revives=%d dmg_altar=%.2f path=%s kportal=%s" % [k.boon, k.boons, p.revives, float(p.altar_mods.get("dmg", 0.0)), k.path, world.raid._kportal_pos != Vector3.INF])


	world.raid.leave()
	k.add((-60 if side == "light" else 60) - k.value)
	await wait.call(0.5)
	world.raid.open_portal(world.stage.mvp)
	p.position = world.raid.portal_pos
	for i in 120:
		await wait.call(0.25)
		if world.raid.state == "fight" and world.raid.boss != null:
			break
	await wait.call(1.0)
	world.damage_enemy(world.raid.boss, world.raid.boss.max_hp * 2.0, Vector3.ZERO)
	for i in 60:
		await wait.call(0.25)
		if world.raid._kportal_pos != Vector3.INF:
			break
	print("KARMA again: route portal=%s side=%s (karma %d)" % [world.raid._kportal_pos != Vector3.INF, world.raid._kside, k.value])
	p.position = world.raid._kportal_pos
	for i in 120:
		await wait.call(0.25)
		if world.raid.state == "fight" and world.raid.boss != null:
			break
	await wait.call(1.0)
	world.damage_enemy(world.raid.boss, world.raid.boss.max_hp * 2.0, Vector3.ZERO)
	await wait.call(4.0)
	print("KARMA stacked boon=%s x%d revives=%d dmg_altar=%.2f" % [k.boon, k.boons, p.revives, float(p.altar_mods.get("dmg", 0.0))])
	for key in pics:
		pics[key].save_png("%s/%s.png" % [dir, key])
	get_tree().quit()




func _status_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	GameData.set_meta("no_spawn", true)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("thief")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.3, true, false, true).timeout
	var p: Player = world.player
	p.max_hp = 99999.0
	p.hp = p.max_hp
	p.set_physics_process(false)
	world._cam_distance = 16.0
	var mobs: = []
	for i in 6:
		var e: = world.spawn_enemy("orc_zombie" if i < 5 else "orc_lord", p.position + Vector3(-5.0 + i * 2.2, 0, 3.0), true)
		e.speed = 0.0
		e.max_hp = 9999999.0
		e.hp = e.max_hp
		mobs.append(e)
	await get_tree().create_timer(0.3, true, false, true).timeout
	world.damage_by = p

	for k in 7:
		world.apply_poison(mobs[0], 1.0, 60.0)
	world.dots.burn_on(world, mobs[1], 10.0, "burn", p)
	for k in 3:
		world.dots.bleed_on(world, mobs[2], 1.0, "bleed", p)
	for e in [mobs[3], mobs[5]]:
		for k in 12:
			world.apply_poison(e, 1.0, 60.0)
		world.dots.burn_on(world, e, 10.0, "burn", p)
		for k in 2:
			world.dots.bleed_on(world, e, 1.0, "bleed", p)
	for k in 40:
		world.apply_poison(mobs[4], 1.0, 60.0)
	for k in 4:
		world.dots.bleed_on(world, mobs[4], 1.0, "bleed", p)
	for e in mobs:
		e.blood_time = 999.0
	await get_tree().create_timer(0.2, true, false, true).timeout
	await RenderingServer.frame_post_draw
	var img: = get_viewport().get_texture().get_image()
	img.save_png(dir + "/status.png")
	await get_tree().create_timer(1.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir + "/status_later.png")
	get_tree().quit()




func _occult_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	GameData.set_meta("no_spawn", true)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("acolyte")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.3, true, false, true).timeout
	var p: Player = world.player
	p.level = 30
	p.job_change(1)
	for k in 5:
		p.add_skill("investigate")
	p.recompute()
	p.max_hp = 99999.0
	p.hp = p.max_hp
	world._cam_distance = 18.0
	print("OCCULT offered finger? ", GameData.CLASSES.acolyte.job2_alt.skills.has("finger_offensive"))
	var pics: = {}
	for side in 4:
		for e in world.enemies.duplicate():
			e.queue_free()
		world.enemies.clear()
		var d: = Vector3(1, 0, 0).rotated(Vector3.UP, PI * 0.25 + PI * 0.5 * side)
		for i in 5:
			var e: = world.spawn_enemy("poring", p.position + d * (2.2 + i * 1.3), true)
			if e != null:
				e.speed = 0.0
				e.max_hp = 99999.0
				e.hp = e.max_hp
		await get_tree().create_timer(0.4, true, false, true).timeout
		world.meter.clear()
		Skills.cast(world, p, "investigate", 5, "investigate")
		for k in 3:
			await get_tree().create_timer(0.08, true, false, true).timeout
			await RenderingServer.frame_post_draw
			pics["side%d_%d" % [side, k]] = get_viewport().get_texture().get_image()
		var m: Dictionary = world.meter.get("investigate", {})
		print("OCCULT side %d hits=%d dmg=%d" % [side, int(m.get("hits", 0)), int(m.get("dmg", 0))])
	for k in pics:
		pics[k].save_png("%s/%s.png" % [dir, k])
	get_tree().quit()





func _mvpfx_test(dir: String, mvp: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	world.raid.open_portal(mvp)
	await get_tree().create_timer(0.3, true, false, true).timeout
	get_tree().paused = false
	world.menus.close()
	p.position = world.raid.portal_pos

	for i in 40:
		await get_tree().create_timer(0.5, true, false, true).timeout
		if world.raid.boss != null:
			break
	await get_tree().create_timer(1.0, true, false, true).timeout
	var raid: = world.raid
	if raid.boss == null:
		print("MVPFX no boss")
		get_tree().quit()
		return


	var pics: = {}
	var shot: = func(name: String):
		await RenderingServer.frame_post_draw
		pics[name] = get_viewport().get_texture().get_image()
	var keep: = func():
		for id in raid._timers:
			raid._timers[id] = 999.0
		p.max_hp = 999999.0
		p.hp = p.max_hp
	keep.call()
	for ab in raid.data.abilities:
		if not str(ab.mech) in ["cone", "charge", "slam", "rain", "spokes", "volley", "puddles", "sweep", "clock", "leap"]:
			continue
		keep.call()
		raid.boss.position = raid.center
		p.position = raid.center + Vector3(4.0, 0, 3.0)
		await get_tree().create_timer(0.6, true, false, true).timeout
		world.fx_layer(GameData.MVP_FX_PRIORITY)
		raid._start(ab)
		world.fx_layer(0)
		var cast: = float(ab.get("cast", 1.0))
		var name: = "%s_%s" % [mvp, ab.id]
		var t0: = Time.get_ticks_msec()
		var left: = cast
		var steps: = [[cast * 0.5, "a_tell"], [cast * 0.45, "b_before"], [0.1, "c_hit"], [0.1, "d_after"], [0.15, "e_late"], [0.35, "f_end"]]

		if str(ab.mech) == "leap":
			steps = [[0.35, "a_rise"], [1.5, "b_hunt"], [1.6, "c_lock"], [0.55, "d_crash"], [0.5, "e_rift"], [0.9, "f_rift2"]]
		for k in steps:
			await get_tree().create_timer(float(k[0]), true, false, true).timeout
			keep.call()
			await shot.call("%s_%s" % [name, k[1]])
			print("MVPFX   %s at %.2f s, cast left %s fps %d frames %d" % [k[1], (Time.get_ticks_msec() - t0) / 1000.0, raid._cast.get("t", "-"), Engine.get_frames_per_second(), Engine.get_process_frames()])
		await get_tree().create_timer(2.5, true, false, true).timeout
		print("MVPFX ", name, " done")
	for k in pics:
		pics[k].save_png("%s/%s.png" % [dir, k])
	get_tree().quit()




func _pacts_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.data["max_danger"] = 4
	world.menus.show_pacts("swordsman")
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/pacts.png" % dir)
	print("PACTS open=", GameData.PACTS.keys().filter( func(k): return GameData.pact_unlocked(k)))


	Save.data["max_danger"] = 12
	world.menus.show_pacts("swordsman")
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/pacts_all.png" % dir)
	for with_pact in [false, true]:
		Save.data.pacts["swordsman"] = ["retaliation"] if with_pact else []
		world.start_run("swordsman")
		await get_tree().create_timer(0.5, true, false, true).timeout
		var p: Player = world.player
		p.equipment.slots.armor = Equipment.make("turtle_shell", 0)
		p.recompute()
		p.max_hp = 2500.0
		p.hp = 2500.0
		for i in 20:
			var a: = TAU * i / 20.0
			var e: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * 1.5, true, false)
			if e != null:
				e.max_hp = 1000000.0
				e.hp = e.max_hp
		for k in 60:
			p._invuln = 0.0
			p.hp = p.max_hp
			p.take_damage(1.0, world, world.nearest_enemy(p.position, 9.0))
			await get_tree().create_timer(0.1, true, false, true).timeout
		var m: Dictionary = world.meter.get("proc:magnum_break", {})
		print("PACTS retaliation=%s magnum hits=%d dmg=%d" % [with_pact, int(m.get("hits", 0)), int(m.get("dmg", 0))])
		world.abandon_run()
		get_tree().paused = false
	get_tree().quit()




func _memprobe() -> void :
	var line: = func(at: String):
		print("MEMPROBE %-14s static=%dMB video=%dMB objects=%d resources=%d nodes=%d" % [at, OS.get_static_memory_usage() / 1048576, 
			int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) / 1048576, int(Performance.get_monitor(Performance.OBJECT_COUNT)), 
			int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])


	var census: = func(at: String):
		var seen: = {}
		var groups: = {}
		var top: = []
		var add: = func(tex: Texture2D):
			if tex == null or seen.has(tex.get_rid()):
				return
			seen[tex.get_rid()] = true
			var bytes: = tex.get_width() * tex.get_height() * 4
			var path: = tex.resource_path
			var g: = "runtime" if path == "" else path.get_base_dir().trim_prefix("res://")
			for pre in ["assets/ro/maps", "assets/ro/sprites", "assets/ro/ui", "assets/ro/fx", "assets/ro/models", "assets/ro/textures", "assets/ro/effects"]:
				if g.begins_with(pre):
					g = pre
			if path.contains("::"):
				g = "embedded:" + path.get_slice("::", 0).get_base_dir().trim_prefix("res://")
			groups[g] = int(groups.get(g, 0)) + bytes
			top.append([bytes, "%s %dx%d %s" % [path if path != "" else "(runtime)", tex.get_width(), tex.get_height(), tex.get_class()]])
		var mat_tex: = func(m: Material):
			if m is BaseMaterial3D:
				for prop in ["albedo_texture", "normal_texture", "emission_texture", "roughness_texture", "metallic_texture", "detail_albedo"]:
					add.call(m.get(prop))
			elif m is ShaderMaterial:
				for u in RenderingServer.get_shader_parameter_list((m as ShaderMaterial).shader.get_rid()) if (m as ShaderMaterial).shader != null else []:
					var v = m.get_shader_parameter(str(u.name))
					if v is Texture2D:
						add.call(v)
		var stack: Array[Node] = [get_tree().root]
		while not stack.is_empty():
			var n: Node = stack.pop_back()
			stack.append_array(n.get_children())
			for prop in ["texture", "icon", "texture_normal"]:
				if prop in n:
					var v = n.get(prop)
					if v is Texture2D:
						add.call(v)
			if n is GeometryInstance3D and (n as GeometryInstance3D).material_override != null:
				mat_tex.call((n as GeometryInstance3D).material_override)
			var mesh: Mesh = null
			if n is MeshInstance3D:
				mesh = (n as MeshInstance3D).mesh
				for si in (n as MeshInstance3D).get_surface_override_material_count():
					mat_tex.call((n as MeshInstance3D).get_surface_override_material(si))
			elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
				mesh = (n as MultiMeshInstance3D).multimesh.mesh
			if mesh != null:
				for si in mesh.get_surface_count():
					mat_tex.call(mesh.surface_get_material(si))
		var total: = 0
		for g in groups:
			total += int(groups[g])
		top.sort_custom( func(x, y): return x[0] > y[0])
		var gl: = groups.keys()
		gl.sort_custom( func(x, y): return groups[x] > groups[y])
		print("TEXCENSUS %s seen=%dMB textures=%d (video monitor %dMB)" % [at, total / 1048576, top.size(), int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) / 1048576])
		for g in gl.slice(0, 14):
			print("TEXCENSUS   group %s %.1fMB" % [g, int(groups[g]) / 1048576.0])
		for x in top.slice(0, 15):
			print("TEXCENSUS   top %.1fMB %s" % [x[0] / 1048576.0, x[1]])
	line.call("boot")
	await get_tree().create_timer(3.0, true, false, true).timeout
	line.call("title")
	census.call("title")
	world.enter_town("swordsman")
	await get_tree().create_timer(8.0, true, false, true).timeout
	line.call("town")
	census.call("town")
	world.start_run("swordsman")
	world.autopilot = true
	GameData.set_meta("tour_god", true)
	for i in 6:
		await get_tree().create_timer(20.0, true, false, true).timeout
		line.call("run %ds" % [int(world.time)])
	census.call("run")
	get_tree().quit()





func _lootpanel_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var snap: = func(label: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, label])
	for case in [["one", ["vampire_fang"], []], ["three", ["excalibur", "staff_of_destruction", "rudra_bow"], [0, 2]]]:
		var items: = (case[1] as Array).map( func(id): return Equipment.make(str(id), 1))
		world.loot_queue.append(LootRoll.make(items, 2, world.player.position))
		world._next_loot()
		var offer: LootRoll = world._loot
		offer.picks = {}
		offer.ready = {}
		for h in world.heroes:
			if h != world.player:
				offer.picks[h.slot] = [0]
		await get_tree().create_timer(0.6, true, false, true).timeout
		await snap.call("%s_choose" % case[0])
		offer.picks[world.player.slot] = case[2]
		world._loot_panel._confirm()
		await get_tree().create_timer(0.6, true, false, true).timeout
		await snap.call("%s_folded" % case[0])
		world._loot_panel.queue_free()
		world._loot = null
		await get_tree().create_timer(0.3, true, false, true).timeout
	get_tree().quit()







func _helcrowd_test(build: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(build))
	var snap: = {"stage": str(d.stage_id), "danger": int(d.danger), "class": str(d.class_id), "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
		"skills": [], "stats": d.stats, "base_stats": {}, "cards": [], "job2": str(d.job) != "", "job_path": 0, "slots": {}, "card_bag": [], "ores": {}, 
		"quiver": [], "arrow": "", "gods": [], "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
	Save.add_tower_build(snap)
	Save.unlock_tower()
	world.start_tower(Save.tower_builds().size() - 1, 1, true)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var tw = world.tower
	tw.floor = 82
	GameData.set_meta("no_spawn", true)
	for e in world.enemies.duplicate():
		world.banish_enemy(e)
	var p: Player = world.player

	tw._mobs = ["solace"]
	for pass_ in ["apart", "held"]:
		for e in world.enemies.duplicate():
			world.banish_enemy(e)
		if pass_ == "apart":
			world.set_meta("hel_apart", true)
		else:
			world.remove_meta("hel_apart")
		seed(42)
		var made: = 0
		var hp: = 0.0
		var xp: = 0
		var bodies: = 0
		var k0: int = world.kills
		var cards0: = world.pickups.size()
		for round in 5:
			var tries: = 0
			while tw.crowd_held() < 80 and tries < 200:
				tries += 1
				tw.spawn_held(4, func() -> Vector3: return world.map.random_point_around(p.position, 9.0))
			made += tw.crowd_held()
			bodies += world.enemies.size()
			for e in world.enemies.duplicate():
				hp += e.max_hp
				xp += e.xp
				e.hp = 0.0
				world._kill(e)
		print("HELCROWD %s held=%d bodies=%d hp=%s xp=%d kills=+%d pickups=+%d" % [pass_, made, bodies, String.num_scientific(hp), xp, world.kills - k0, world.pickups.size() - cards0])
	get_tree().quit()






func _hordefps_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	GameData.set_meta("mvp_at", 1000000000.0)
	GameData.set_meta("morroc_at", 1000000000.0)
	var only: = OS.get_cmdline_user_args().slice(OS.get_cmdline_user_args().find("--hordefps-test") + 1)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0



	if only.has("chests"):
		world.start_run("swordsman")
		await get_tree().create_timer(0.5, true, false, true).timeout
		var pc: Player = world.player
		pc.pet_fetch = false
		for count in [0, int(only[only.find("chests") + 1])]:

			world._chests_held = Time.get_ticks_msec() + 120000
			for i in int(count):
				var a: float = TAU * i / 37.0
				var at: Vector3 = world.map.find_point_around(pc.position + Vector3(cos(a), 0, sin(a)) * (9.0 + (i % 29) * 1.1), 0.5, 10.0)
				if at != Vector3.INF and at.distance_to(pc.position) > 7.0:
					world._drop_chest(at, 1)
			await get_tree().create_timer(2.0, true, false, true).timeout
			var nf: = 0
			var t1: = Time.get_ticks_usec()
			var pr: = 0.0
			while Time.get_ticks_usec() - t1 < 5000000:
				await get_tree().process_frame
				nf += 1
				pr += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
			print("HORDEFPS chests=%d frame=%.2fms process=%.2fms fps=%.0f draws=%d" % [world.pickups.filter( func(p): return p.kind == "chest").size(), 
				(Time.get_ticks_usec() - t1) / 1000.0 / nf, pr / nf, nf / 5.0, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
		get_tree().quit()
		return






	if only.has("build"):
		await _hordefps_build(only)
		get_tree().quit()
		return




	var full_sk: = ["meltdown", "coin_flip", "sp_recovery", "increase_agi", "ninja_aura_x", "energy_coat_x", "ninja_mastery", 
		"single_action", "mirror_image_x", "divine_judgment", "signum_crucis_x", "cicada_skin_shed"]
	var variants: = [["basic", [], []], ["solitude", [], ["solitude"]], ["mirror", ["mirror_image_x"], []], 
		["ills", [], ["blood", "agony"]], ["skills", full_sk, []], ["full", full_sk, ["blood", "agony", "solitude"]]]
	var opt: = func(k: String, d: float) -> float: return float(only[only.find(k) + 1]) if only.has(k) else d
	var secs: float = opt.call("secs", 30.0)
	var mhp: float = opt.call("hp", 1e+18)
	if only.has("nonum"):
		Save.data.settings["damage_numbers"] = false
	for v in variants:
		if not only.is_empty() and not str(only[0]).begins_with("--") and not only.has(v[0]):
			continue
		world.start_run("super_novice")
		await get_tree().create_timer(0.5, true, false, true).timeout
		var p: Player = world.player
		p._invuln = 1000000000.0
		for k in ["str", "agi", "luk", "dex", "vit", "int"]:
			p.stats[k] = 400
		p.skills.clear()
		for sid in v[1]:
			p.skills[sid] = {"level": 1 if GameData.SKILLS[sid].get("evolved", false) else GameData.MAX_SKILL_LEVEL, "cd": 0.0}
		p.pacts = v[2]
		p.recompute()
		for i in 30:
			var a: = TAU * i / 30.0
			var e: = world.spawn_enemy("orc_skeleton" if GameData.MONSTERS.has("orc_skeleton") else "lunatic", p.position + Vector3(cos(a), 0, sin(a)) * (1.5 + (i % 3) * 1.5), true)
			if e != null:
				e.max_hp = mhp
				e.hp = e.max_hp
		await get_tree().create_timer(1.0, true, false, true).timeout
		world.meter.clear()
		var t0: = Time.get_ticks_usec()
		var tw: = t0
		var n: = 0
		var nw: = 0
		var proc: = 0.0
		var procw: = 0.0
		var hitsw: = 0
		while Time.get_ticks_usec() - t0 < secs * 1000000.0:
			await get_tree().process_frame
			n += 1
			nw += 1
			var pm: = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
			proc += pm
			procw += pm
			if Time.get_ticks_usec() - tw >= 3000000:
				var hits: = 0
				for r in world.meter_sorted():
					hits += int(r.get("hits", 0))
				print("HORDEFPS %s t=%.0fs frame=%.1fms process=%.1fms hits/s=%d nodes=%d objs=%d paused=%s" % [v[0], (Time.get_ticks_usec() - t0) / 1000000.0, 
					(Time.get_ticks_usec() - tw) / 1000.0 / nw, procw / nw, (hits - hitsw) / ((Time.get_ticks_usec() - tw) / 1000000.0), 
					Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_COUNT), get_tree().paused])
				hitsw = hits
				tw = Time.get_ticks_usec()
				nw = 0
				procw = 0.0
		var top: = []
		for r in world.meter_sorted().slice(0, 8):
			top.append("%s:%d" % [r.tag, int(r.hits)])
		print("HORDEFPS %s AVG frame=%.1fms process=%.1fms fps=%.0f enemies=%d top=%s" % [v[0], (Time.get_ticks_usec() - t0) / 1000.0 / n, proc / n, 
			n / secs, world.enemies.size(), top])
		world.abandon_run()
		get_tree().paused = false
	get_tree().quit()






func _shatter_bench(p: Player, only: Array) -> void :
	await get_tree().create_timer(0.5, true, false, true).timeout
	for e in world.enemies.duplicate():
		world.banish_enemy(e)
	var foes: Array = []
	for i in 100:
		var a: = TAU * i / 100.0
		var e: = world.spawn_enemy("orc_skeleton", p.position + Vector3(cos(a), 0, sin(a)) * (1.5 + (i % 5) * 0.6), true)
		if e != null:
			e.max_hp = 1e+18
			e.hp = 1e+18
			e.speed = 0.0
			foes.append(e)
	p.powers.clear()
	p.recompute()
	world._rebuild_grid()
	get_tree().paused = true
	Save.data.settings["damage_numbers"] = false
	GameData.set_meta("silent", true)
	world.meter.clear()
	var us: = 0
	var hits0: = 0
	for rep in 30:
		seed(20261126 + rep)
		for i in foes.size():
			var e: Enemy = foes[i]
			e.clear_status()
			e.status_cd = 0.0
			e.hp = 1e+18
			if i % 2 == 0:
				world.apply_status(e, "freeze", 2.0)
		p.uniq["freeze_gap"] = 0.0
		world.damage_by = p
		world.damage_tag = "frost_diver"
		var t: = Time.get_ticks_usec()
		world.damage_enemy(foes[0], 1000.0, Vector3.ZERO, "skill", "water", "frost_diver")

		for f in 40:
			if world._lethal_acc.is_empty() and world._lethal_meta.is_empty() and world._shatter_acc.is_empty() and (world._core == null or not world._core.has_method("shatter_pending") or world._core.shatter_pending() == 0):
				break
			world._flush_lethal()
			world._flush_shatter()
		us += Time.get_ticks_usec() - t
	var rows: = []
	var hits: = 0
	for tag in world.meter:
		rows.append([tag, float(world.meter[tag].dmg), int(world.meter[tag].hits)])
		hits += int(world.meter[tag].hits)
	rows.sort_custom( func(x, y): return str(x[0]) < str(y[0]))
	var mobs: = []
	for e in foes:
		mobs.append([e.hp, e.status])
	print("SHATTERBENCH ms=%.1f hits=%d us/hit=%.1f rows=%s hash=%d mobs=%d" % [us / 1000.0, hits, float(us) / maxf(1, hits), rows, hash(var_to_bytes(rows)), hash(var_to_bytes(mobs))])






func _rofx_bench(p: Player) -> void :
	await get_tree().create_timer(0.5, true, false, true).timeout
	for e in world.enemies.duplicate():
		world.banish_enemy(e)
	GameData.set_meta("no_spawn", true)
	world._mob_bench = 0
	var vp: = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	World.bench = true
	var names: = ["icecrash", "firehit1", "joblvup", "sonicblow"]
	for rep in 3:
		for old in [false, true]:
			if old:
				GameData.set_meta("rofx_old", true)
			elif GameData.has_meta("rofx_old"):
				GameData.remove_meta("rofx_old")
			var fx: Array = []
			for i in 120:
				var a: = TAU * i / 120.0
				var e: = RoEffect.spawn(world.fx_root, names[i % names.size()], p.position + Vector3(cos(a), 0.3, sin(a)) * (2.0 + (i % 7)), 1.0)
				if e != null:
					e.loop = true
					fx.append(e)
			for f in 30:
				await get_tree().process_frame
			World.bench_fx = 0
			var render: = 0.0
			var t: = Time.get_ticks_usec()
			for f in 240:
				await get_tree().process_frame
				render += RenderingServer.viewport_get_measured_render_time_cpu(vp)
			var frame: = (Time.get_ticks_usec() - t) / 240000.0
			print("ROFXBENCH %s n=%d fx=%.3f frame=%.2f render_cpu=%.2f" % ["old" if old else "bb", fx.size(), World.bench_fx / 240000.0, frame, render / 240.0])
			for e in fx:
				if is_instance_valid(e):
					e.queue_free()
			await get_tree().process_frame











func _dmg_bench(p: Player, only: Array) -> void :
	await get_tree().create_timer(0.5, true, false, true).timeout
	for e in world.enemies.duplicate():
		world.banish_enemy(e)
	var foes: Array = []
	for i in 100:
		var a: = TAU * i / 100.0
		var e: = world.spawn_enemy("orc_skeleton", p.position + Vector3(cos(a), 0, sin(a)) * (5.0 + (i % 6)), true)
		if e != null:
			e.max_hp = 1e+18
			e.hp = 1e+18
			e.speed = 0.0
			foes.append(e)

	p.powers.clear()
	p.recompute()
	world._rebuild_grid()
	get_tree().paused = true
	var n: = int(only[only.find("n") + 1]) if only.has("n") else 4000
	var kinds: Array = [["proc:meteor_storm", "skill", "fire"], ["proc:lord_of_vermilion", "skill", "wind"], ["basic", "basic", p.basic_element()], ["bleed", "poison", "neutral"]]
	var own: = 0
	for id in p.skills:
		var sd: Dictionary = GameData.SKILLS.get(id, {})
		if sd.has("damage") and own < 3:
			own += 1
			kinds.insert(own - 1, [str(id), "skill", str(sd.get("element", "neutral"))])
	var hit: = func(k: Array, e: Enemy) -> void :
		world.damage_by = p
		world.damage_tag = k[0]
		world.dot_can_crit = k[0] == "bleed"
		world.damage_enemy(e, 1000.0, Vector3.ZERO, k[1], k[2], k[0] if k[1] != "basic" else "")
		world.dot_can_crit = false



	var keep_nums = Save.data.settings.get("damage_numbers", true)
	Save.data.settings["damage_numbers"] = false
	GameData.set_meta("silent", true)



	world._hit_sound_at = 1 << 60
	world._mob_sound_at = 1 << 60
	if "_nmode_frame" in world:
		world.set("_nmode_frame", -1)
	for k in kinds:
		world.meter.clear()
		for e in foes:
			e.hp = 1e+18
		for i in n:

			seed(20261124 + i)




			if i % (3 * foes.size()) == 0:
				p.attack_serial += 1
			hit.call(k, foes[i % foes.size()])
		world._flush_basic()
		world._flush_shadows()
		world._flush_lethal()
		world._flush_shatter()
		var rows: = []
		for tag in world.meter:
			var m: Dictionary = world.meter[tag]
			rows.append([tag, float(m.dmg), int(m.hits), int(m.get("crits", 0)), float(m.max)])
		rows.sort_custom( func(x, y): return str(x[0]) < str(y[0]))
		var mobs: = []
		for e in foes:
			mobs.append([e.hp, e.burn_pool, e.burn_heat, e.blood, e.blood_stacks, e.poison_stacks])
		var total: = 0.0
		for r in rows:
			total += float(r[1])
		print("DMGDIGEST %s rows=%d total=%s hash=%d mobs=%d" % [k[0], rows.size(), String.num_scientific(total), hash(var_to_bytes(rows)), hash(var_to_bytes(mobs))])


		var uq: = {}
		for key in ["kl_peak", "sl_peak", "ex_peak", "ov_t", "ov_energy", "kl_at", "sl_at"]:
			if p.uniq.has(key):
				uq[key] = p.uniq[key]
		if not uq.is_empty():
			print("DMGUNIQ %s %s" % [k[0], JSON.stringify(uq)])

		if only.has("dmgrows"):
			for r in rows:
				print("DMGROW %s %s" % [k[0], r])



	if only.has("layers"):
		for id in p.skills:
			var sd: Dictionary = GameData.SKILLS[id]
			if not sd.get("magic", false) or not sd.has("damage"):
				continue
			var rows: = []
			for together in [false, true]:
				if together:
					GameData.remove_meta("blast_merge_off")
				else:
					GameData.set_meta("blast_merge_off", true)
				world.meter.clear()
				world._sched.clear()
				for e in foes:
					e.max_hp = 9.999999999999999e+31
					e.hp = 9.999999999999999e+31
				var us: = 0
				for i in 120:
					seed(5000 + i)
					for e in foes:
						e.combo_mark = ["fire", "water", "wind", "earth", ""][(i + foes.find(e)) % 5]
						e.combo_until = world.time + 5.0
					world.damage_by = p
					world.damage_tag = str(id)
					world._echo_frame = -1
					world._combo_window = -1.0
					var t: = Time.get_ticks_usec()
					for e in foes:
						world.layered_hit(e, 1000.0, 5, str(sd.get("element", "neutral")), str(id))
					us += Time.get_ticks_usec() - t
					for k in 40:
						if world._sched.is_empty():
							break
						world._run_sched(0.05)
				var total: = 0.0
				for r in world.meter_sorted():
					total += float(r.dmg)
				var own_row: Dictionary = world.meter.get(id, {"dmg": 0.0, "hits": 0})
				rows.append([total, float(own_row.dmg), int(own_row.hits), us / 120000.0, world.meter_sorted().map( func(r): return "%s:%s" % [r.tag, String.num_scientific(float(r.dmg))]).slice(0, 5)])
			print("LAYERS %s together/one by one: all=%.4f own=%.4f hits=%d/%d ms=%.2f/%.2f %s %s" % [id, rows[1][0] / rows[0][0], rows[1][1] / maxf(1.0, rows[0][1]), rows[1][2], rows[0][2], rows[1][3], rows[0][3], rows[0][4], rows[1][4]])
	Save.data.settings["damage_numbers"] = keep_nums
	GameData.remove_meta("silent")

	var line: = []
	for k in kinds:
		var best: = INF
		for rep in 3:
			var t: = Time.get_ticks_usec()
			for i in n:
				hit.call(k, foes[i % foes.size()])
			best = minf(best, float(Time.get_ticks_usec() - t) / n)
		line.append("%s=%.1f" % [k[0], best])
	print("DMGBENCH us/hit " + " ".join(line))
	get_tree().paused = false


func _hordefps_hammer(count: int, only: Array) -> void :
	var was_on: bool = world._core_on



	if only.has("hamkill"):
		for round in 4:
			for on in [true, false]:
				if on:
					GameData.remove_meta("core_off")
				else:
					GameData.set_meta("core_off", true)
				await get_tree().process_frame
				var m0: = OS.get_static_memory_usage()
				var kills: = 0
				for f in count:
					world._core_on = on
					for e in world.enemies.duplicate():
						if is_instance_valid(e) and not e.dead and not e.is_boss:
							world.damage_enemy(e, 1e+30, Vector3.ZERO, "skill", "neutral", "back_stab_x")
							kills += 1
					await get_tree().process_frame
				print("HAMMER kill r%d %s: +%.2f MB, %d kills, %.0f B/kill" % [round, "C++" if on else "GD ", (OS.get_static_memory_usage() - m0) / 1048576.0, 
					kills, (OS.get_static_memory_usage() - m0) / maxf(1.0, kills)])
		GameData.remove_meta("core_off")
		return
	var crowd: Array = world.enemies.filter( func(e): return is_instance_valid(e) and not e.dead)
	for e in crowd:
		e.max_hp = 1e+300
		e.hp = 1e+300
	var kinds: = [["basic", "neutral", "basic"], ["skill", "neutral", "back_stab_x"], ["poison", "poison", ""], ["skill", "fire", ""]]

	if only.has("hamreal"):
		kinds = []
		for row in world.meter:
			var r: String = row
			if r.begins_with("burn") or r.begins_with("bleed") or r.begins_with("poison") or r in ["lex_aeterna", "status_combo"]:
				continue
			var el: = str(world.meter[row].get("el", "neutral"))
			kinds.append(["basic" if r == "basic" else "skill", el, "" if r == "basic" else r])


	if only.has("hamvar"):
		kinds = [["skill", "neutral", "back_stab_x", "push"], ["basic", "neutral", "", "pool"], ["skill", "neutral", "back_stab_x", "by"], 
			["skill", "neutral", "back_stab_x", "layers"]]
	if only.has("hamtag"):
		var t: = str(only[only.find("hamtag") + 1]).split(":")
		kinds = [[t[0], t[1], t[2] if t.size() > 2 else ""]]
	print("HAMMER crowd=%d native=%s" % [crowd.size(), str(was_on)])



	if only.has("hamcut"):
		var ca: = int(only[only.find("hamcut") + 1])
		var cb: = int(only[only.find("hamcut") + 2])
		for k in kinds:
			for c in range(ca, cb + 1):
				GameData.set_meta("core_cut", c)
				for e in crowd:
					if is_instance_valid(e):
						e.hp = 1e+300
				await get_tree().process_frame
				world._core_on = true
				var m0: = OS.get_static_memory_usage()
				var i: = 0
				while i < count:
					for e in crowd:
						if i >= count:
							break
						if is_instance_valid(e) and not e.dead:
							world.damage_enemy(e, 100.0, Vector3.ZERO, k[0], k[1], k[2])
						i += 1
				print("HAMMER cut %d %s/%s/%s: %.0f B/hit" % [c, k[0], k[1], k[2], float(OS.get_static_memory_usage() - m0) / count])
		GameData.remove_meta("core_cut")
		return
	for round in 2:
		for k in kinds:
			for on in [true, false]:
				if on and world._core == null:
					continue
				world._core_on = on
				for e in crowd:
					if is_instance_valid(e):
						e.hp = 1e+300

				if on:
					GameData.remove_meta("core_off")
				else:
					GameData.set_meta("core_off", true)
				await get_tree().process_frame
				world._core_on = on
				var m0: = OS.get_static_memory_usage()
				var o0: = Performance.get_monitor(Performance.OBJECT_COUNT)


				var frames: = int(only[only.find("hamframes") + 1]) if only.has("hamframes") else 1
				if frames > 1:
					get_tree().paused = true
				var i: = 0
				for f in frames:
					var upto: = count * (f + 1) / frames
					while i < upto:
						for e in crowd:
							if i >= upto:
								break
							if is_instance_valid(e) and not e.dead:
								var how: String = k[3] if k.size() > 3 else ""
								if how == "pool":
									world.pool_basic(e, 100.0, Vector3(0.3, 0, 0.2), k[1], world.player)
								else:
									if how == "by":
										world.damage_by = world.player
									if how == "layers":
										world.hit_layers = 3
									world.damage_enemy(e, 100.0, Vector3(0.3, 0, 0.2) if how == "push" else Vector3.ZERO, k[0], k[1], k[2])
									world.damage_by = null
							i += 1
							if i % 200 == 0 and k.size() > 3 and k[3] == "pool":
								world._flush_basic()
					if frames > 1:
						await get_tree().process_frame
						world._core_on = on
				get_tree().paused = false
				GameData.remove_meta("core_off")
				var m1: = OS.get_static_memory_usage()
				await get_tree().process_frame
				await get_tree().process_frame
				print("HAMMER r%d %s/%s/%s %s: +%.2f MB (+%.2f after 2 frames) objects %+d" % [round, k[0], k[1], k[2], "C++" if on else "GD ", 
					(m1 - m0) / 1048576.0, (OS.get_static_memory_usage() - m0) / 1048576.0, Performance.get_monitor(Performance.OBJECT_COUNT) - o0])
	world._core_on = was_on


func _hordefps_build(only: Array) -> void :
	if only.has("seed"):
		seed(int(only[only.find("seed") + 1]))
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(str(only[only.find("build") + 1])))
	var drop: Array = Array(str(only[only.find("drop") + 1]).split(",", false)) if only.has("drop") else []
	var secs: = float(only[only.find("secs") + 1]) if only.has("secs") else 30.0
	if only.has("nopool"):
		GameData.set_meta("hit_pool_off", true)



	if only.has("fxq"):
		Vfx.quality = int(only[only.find("fxq") + 1])
	if only.has("noflash"):
		Save.session_over["no_flash"] = true

	if only.has("icegd"):
		GameData.set_meta("ice_gd", true)




	if only.has("numk"):
		GameData.set_meta("num_k", float(only[only.find("numk") + 1]))
		Save.data.settings["damage_numbers"] = "all"


	if only.has("nummode"):
		Save.data.settings["damage_numbers"] = str(only[only.find("nummode") + 1])
	if only.has("reducedold"):
		GameData.set_meta("reduced_old", true)

	if only.has("rofxold"):
		GameData.set_meta("rofx_old", true)
	if only.has("zonegd"):
		GameData.set_meta("zone_native_off", true)

	if only.has("fxgd"):
		GameData.set_meta("fx_native_off", true)
	if only.has("noshpool"):
		GameData.set_meta("shatter_pool_off", true)

	if only.has("nogridmobs") or only.has("nativecheck"):
		GameData.set_meta("grid_mobs_off", true)

	if only.has("nogridlist"):
		GameData.set_meta("grid_list_off", true)

	if only.has("noglow"):
		GameData.set_meta("glow_off", true)

	if only.has("pulseold"):
		GameData.set_meta("pulse_old", true)
	if only.has("nocore"):
		GameData.set_meta("core_off", true)
		world._core_on = false

	if only.has("nofold"):
		GameData.set_meta("bounce_fold_off", true)

	if only.has("noblast"):
		GameData.set_meta("blast_merge_off", true)
	if only.has("nomerge"):
		GameData.set_meta("zone_merge_off", true)
	if only.has("nonum"):
		Save.data.settings["damage_numbers"] = false






	if only.has("olbuff"):
		GameData.ol_buff_k = float(only[only.find("olbuff") + 1])
	if only.has("oldmg"):
		GameData.ol_dmg_k = float(only[only.find("oldmg") + 1])
	if only.has("oldmgfull"):
		GameData.ol_dmg_full = int(only[only.find("oldmgfull") + 1])
	if only.has("oldmghalf"):
		GameData.ol_dmg_half = int(only[only.find("oldmghalf") + 1])
	var cid: = str(d.class_id)
	var skills: = []
	var lv_of: = {}
	for id in d.skills:
		if not drop.has(id):
			lv_of[id] = int(d.skills[id])
	if only.has("realloc"):
		var share: = float(only[only.find("realloc") + 1])
		var moved: = 0
		var att: = {}
		for id in lv_of:
			var sd: Dictionary = GameData.SKILLS.get(id, {})
			var top: = GameData.skill_cap(id)
			if sd.has("damage"):
				att[id] = lv_of[id]
			elif lv_of[id] > top and not sd.has("heal_amount") and id != "heal":
				var m: = int((lv_of[id] - top) * share)
				lv_of[id] -= m
				moved += m
		var att_sum: = 0
		for id in att:
			att_sum += int(att[id])
		for id in att:
			lv_of[id] += int(round(moved * float(att[id]) / maxf(1.0, att_sum)))
		print("REALLOC moved=%d to=%s" % [moved, att.keys()])
	for id in lv_of:
		skills.append([id, lv_of[id]])
	var slots: = {}
	for k in GameData.EQUIP_SLOTS:
		var it = d.gear.get(k)
		if it is Dictionary and not drop.has(k):
			var c: Dictionary = it.duplicate(true)
			c["cards"] = (c.cards as Array).filter( func(x): return not drop.has(x))
			slots[k] = c
		else:
			slots[k] = null


	var jpath: = 0
	var jobs: Array = GameData.job_paths(cid)
	for i in jobs.size():
		if str(jobs[i].get("id", "")) == str(d.job) or str((jobs[i].get("trans", {}) as Dictionary).get("id", "")) == str(d.job):
			jpath = i
	var snap: = {"stage": str(d.stage_id), "danger": int(d.danger), "class": cid, "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
		"skills": skills, "stats": d.stats, "base_stats": {}, "cards": [] if drop.has("runcards") else (d.cards as Array).filter( func(x): return not drop.has(x)), 
		"job2": str(d.job) != "", "job_path": jpath, "slots": slots, "card_bag": [], "ores": {"oridecon": 0, "elunium": 0}, "quiver": [], "arrow": "", 
		"gods": d.get("gods", []), "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
	var pacts: Array = (d.pacts as Array).filter( func(x): return not drop.has(x))
	if not Save.data.has("pacts") or not Save.data.pacts is Dictionary:
		Save.data["pacts"] = {}
	Save.data.pacts[cid] = pacts
	var tower_at: = int(only[only.find("tower") + 1]) if only.has("tower") else 0

	var hel_at: = int(only[only.find("hel") + 1]) if only.has("hel") else 0
	if tower_at > 0 or hel_at > 0:
		GameData.remove_meta("no_spawn")
		Save.add_tower_build(snap)
		Save.unlock_tower()
		world.start_tower(Save.tower_builds().size() - 1, maxi(1, tower_at), hel_at > 0)
		if hel_at > 0 and world.tower != null:
			world.tower.floor = hel_at
			var rl: Array = Array(str(only[only.find("rules") + 1]).split(",", false)) if only.has("rules") else []
			world.tower.hel.rules.assign(rl.filter( func(x): return x != "none"))
			world.tower.hel.floor_start(hel_at, true)
	else:

		if only.has("run"):
			Save.data["max_danger"] = GameData.DANGER_MAX
			world.danger = int(d.danger)
			world.oaths_next = (d.get("oaths", {}) as Dictionary).duplicate() if d.get("oaths") is Dictionary else {}

			if only.has("stage") and GameData.STAGES.has(str(d.get("stage_id", ""))):
				world.set_stage(str(d.stage_id))
		world.start_run(cid)
		await get_tree().create_timer(0.3, true, false, true).timeout
		RunSave.apply_hero(world, snap)
		if only.has("run"):
			world.danger = int(d.danger)
			world._hell_setup()
	await get_tree().create_timer(0.3, true, false, true).timeout
	var p: Player = world.player
	p.pacts = pacts
	p.dishes = (d.get("dishes", []) as Array).filter( func(x): return not drop.has(x))


	if p.equipment.slots.get("soul") != null:
		p.equipment.soul_open = true

	if only.has("plag"):
		p.profile["plagiarism_any"] = Array(str(only[only.find("plag") + 1]).split(",", false))
		p.recompute()
		print("HORDEFPS plag %s preserve=%s procs=%s" % [p._copied(), p.effects.get("plag_proc", 0.0), p.procs.map( func(x): return "%s:%s" % [x.skill, x.chance])])
	p.recompute()
	p.hp = p.max_hp
	world.menus.auto_pick = true
	print("HORDEFPS build lv=%d skills=%d cards=%d pacts=%s aspd=%.1f swing=%.2f crit=%.2f dmg=x%.2f tower=%s" % [p.level, p.skills.size(), p.cards.size(), 
		p.pacts, p.aspd(), p.swing_hits(), p.crit, p.dmg_mult, world.tower.floor if world.tower != null else 0])

	if only.has("dmgbench"):
		await _dmg_bench(p, only)
		get_tree().quit()
		return
	if only.has("shatterbench"):
		await _shatter_bench(p, only)
		get_tree().quit()
		return
	if only.has("rofxbench"):
		await _rofx_bench(p)
		get_tree().quit()
		return


	if only.has("run"):
		GameData.remove_meta("no_spawn")
		world.autopilot = true


		if only.has("mvps"):
			GameData.remove_meta("mvp_at")
			GameData.remove_meta("morroc_at")

			if only.has("mvpat"):
				GameData.set_meta("mvp_at", float(only[only.find("mvpat") + 1]))


		if only.has("endless"):
			world.endless = true
			world._event_index = world.stage.events.size()
			world._endless_start = world.time
			world._endless_next = world.time + 5.0
		if only.has("speed"):
			Engine.time_scale = float(only[only.find("speed") + 1])
	if tower_at <= 0 and not only.has("run"):


		if only.has("burnsun"):
			for id in ["warmth_sun", "warmth_sun_x"]:
				var bsk: Dictionary = GameData.SKILLS[id].duplicate()
				bsk["burn_chance"] = float(only[only.find("burnsun") + 1])
				Dots._skill_of[id] = bsk

		var count: = 1 if only.has("lone") else (int(only[only.find("mobs") + 1]) if only.has("mobs") else 30)
		for i in count:
			var a: = TAU * i / 30.0

			var e: = world.spawn_enemy(str(only[only.find("mob") + 1]) if only.has("mob") else "orc_skeleton", p.position + Vector3(cos(a), 0, sin(a)) * (1.5 + (i / 30) * 1.2 + (i % 3) * 0.4), true)
			if e != null:
				e.is_boss = only.has("lone")
				e.max_hp = float(only[only.find("hp") + 1]) if only.has("hp") else 9.999999999999999e+29
				e.hp = e.max_hp
	if only.has("bench"):
		world._smoke_seconds = 1000000000000.0
		world._bench_report()

	if only.has("dmgmore"):
		p.job2 = p.job2.duplicate()
		p.job2["dmg_more"] = float(p.job2.get("dmg_more", 1.0)) * float(only[only.find("dmgmore") + 1])
		p.recompute()
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.meter.clear()



	if only.has("swing"):
		get_tree().paused = true
		if only.has("nolethal"):
			p.crit_dmg = minf(p.crit_dmg, GameData.LETHAL_CRIT_AT - 0.01)
		if only.has("nocleave"):
			p.effects["cleave_extra"] = -100000.0
		world._rebuild_grid()
		var near: = world.enemies_in_radius(p.position, 2.5).size()
		var us: = 0
		var nh: = 0
		var dots_us: = 0
		for k in 20:
			var h0: = 0
			for r in world.meter_sorted():
				h0 += int(r.hits)
			p._attack_timer = 0.0
			var t: = Time.get_ticks_usec()
			p._basic_attack(0.0, world)
			us += Time.get_ticks_usec() - t
			t = Time.get_ticks_usec()
			world.dots.update(world, 0.05)
			dots_us += Time.get_ticks_usec() - t
			var h1: = 0
			for r in world.meter_sorted():
				h1 += int(r.hits)
			nh += h1 - h0
			if k == 0 or k == 19:
				print("HORDEFPS SWING #%d hits=%d alive=%d" % [k, h1 - h0, world.enemies.filter( func(o): return not o.dead).size()])
		print("HORDEFPS SWING drop=%s lethal=%s cleave=%d near2.5=%d swing=%.1fms hits/swing=%.0f us/hit=%.0f dots=%.1fms" % [drop, p.crit_dmg >= GameData.LETHAL_CRIT_AT, 
			p.agi_extra() + p.free_slot_bonus() + int(p.effects.get("cleave_extra", 0.0)), near, us / 1000.0 / 20, nh / 20.0, float(us + dots_us) / maxf(1, nh), dots_us / 1000.0 / 20])
		return


	var census: = {}
	var on_added: = func(nd: Node) -> void :
		if not nd is GeometryInstance3D:
			return
		var bt: = Engine.capture_script_backtraces()
		if bt.is_empty():
			return
		var b: ScriptBacktrace = bt[0]
		var key: = ""
		for i in mini(3, b.get_frame_count()):
			key += "%s:%d %s < " % [b.get_frame_file(i).get_file(), b.get_frame_line(i), b.get_frame_function(i)]
		census[key] = int(census.get(key, 0)) + 1
	if only.has("fxcensus"):
		get_tree().node_added.connect(on_added)
	if world._core != null and world._core.has_method("take_stats"):
		world._core.take_stats()


	var cprof: bool = only.has("coreprof") and world._core != null and world._core.has_method("prof_set")
	if cprof:
		world._core.prof_set(true)
	var t0: = Time.get_ticks_usec()

	var g0: float = world.time
	var d0: = 0.0
	for r in world.meter_sorted():
		d0 += float(r.dmg)
	var tw: = t0
	var nw: = 0
	var n: = 0
	var hitsw: = 0
	var worst: = 0
	var tf: = t0



	var alt: = [[0.0, 0, 0.0, 0, 0.0], [0.0, 0, 0.0, 0, 0.0]]
	var alt_last: = []
	var check_n: = [0, 0, 0]
	var check_bad: = [0, 0, 0]

	var alt_meta: = "bounce_fold_off" if only.has("altfold") else ("native_off" if only.has("altnative") else "blast_merge_off")


	var game_secs: = float(only[only.find("gamesecs") + 1]) if only.has("gamesecs") else -1.0
	if only.has("seed"):
		seed(int(only[only.find("seed") + 1]))
	var hammered: = false
	while (Time.get_ticks_usec() - t0 < secs * 1000000.0) if game_secs < 0.0 else (world.time - g0 < game_secs and Time.get_ticks_usec() - t0 < 1800000000):
		await get_tree().process_frame
		n += 1
		nw += 1
		var now: = Time.get_ticks_usec()



		if only.has("hammer") and not hammered and now - t0 > 15000000:
			hammered = true
			await _hordefps_hammer(int(only[only.find("hammer") + 1]), only)







		if only.has("coreat") and world._core != null:
			var ca: = float(only[only.find("coreat") + 1]) * 1000000.0
			var cb: = float(only[only.find("coreat") + 2]) * 1000000.0

			if now - t0 >= ca and now - t0 < cb:
				GameData.remove_meta("core_off")
			else:
				GameData.set_meta("core_off", true)
			world._core_on = not GameData.has_meta("core_off")
		if (only.has("altcore") or only.has("altskip")) and now - t0 > 15000000:
			var mem: = OS.get_static_memory_usage()
			if _alt_mem_at >= 0:
				_alt_mem[_alt_side] += mem - _alt_mem_at
				_alt_hits[_alt_side] += int(world.meter_stats.get("hits", 0)) - _alt_hits_at
			_alt_mem_at = mem
			_alt_hits_at = int(world.meter_stats.get("hits", 0))
			if n % 120 == 0:
				_alt_side = (n / 120) % 2
				if only.has("altskip"):
					if _alt_side == 1:
						GameData.set_meta("core_skip", str(only[only.find("altskip") + 1]).replace(",", " "))
					else:
						GameData.remove_meta("core_skip")
				else:
					if _alt_side == 0:
						GameData.remove_meta("core_off")
					else:
						GameData.set_meta("core_off", true)
					world._core_on = world._core != null and _alt_side == 0


		if only.has("nativecheck") and world.mob_grid.native != null:
			var g = world.mob_grid
			world._rebuild_grid()
			for q in 60:
				var c: Vector3 = world.player.position + Vector3(randf_range(-10, 10), 0, randf_range(-10, 10))
				var rad: float = [1.5, 4.0, 10.0, 25.0][q % 4]
				var cnt: int = [1, 3, 8][q % 3]
				var ref: Enemy = g.mobs[randi() % g.mobs.size()] if not g.mobs.is_empty() else null
				var hit: = {}
				for k in 3:
					if not g.mobs.is_empty():
						hit[g.mobs[randi() % g.mobs.size()]] = true
				var res: = []
				for on in [true, false]:
					g._native_on = on
					res.append([g.in_radius(c, rad), g.nearest(c, rad, cnt), g.nearest_unhit(c, rad, ref, hit, - INF) if ref != null else null])
				g._native_on = true
				for part in 3:
					check_n[part] += 1
					if res[0][part] != res[1][part]:
						check_bad[part] += 1


		if only.has("pushcheck"):
			var g = world.mob_grid
			var sample: Array = world.enemies.filter( func(o): return not o.dead).slice(0, 60)
			var res: = []
			for way in [true, false]:
				if way:
					GameData.set_meta("grid_mobs_off", true)
				else:
					GameData.remove_meta("grid_mobs_off")
				world._rebuild_grid()
				var out: = []
				for e in sample:
					out.append(g.push_of(e, e.position.x, e.position.z, e.radius))
					out.append(g.nearest_unhit(e.position, 6.0, e, {}, - INF))
					out.append(g.any_near(e.position, 1.0))
				res.append(out)
			for k in res[0].size():
				check_n[k % 3] += 1
				var a0 = res[0][k]
				var a1 = res[1][k]
				if (a0 is Vector3 and not (a0 as Vector3).is_equal_approx(a1)) or ( not a0 is Vector3 and a0 != a1):
					check_bad[k % 3] += 1
		if only.has("altblast") or only.has("altfold") or only.has("altnative"):
			var at_now: = [world.clock, 0, 0.0]
			for r in world.meter.values():
				at_now[1] += int(r.hits)
				at_now[2] += float(r.dmg)
			if n % 40 > 8 and not alt_last.is_empty():
				var m: Array = alt[(n / 40) % 2]
				m[0] += (now - tf) / 1000.0
				m[1] += 1
				m[2] += at_now[0] - alt_last[0]
				m[3] += at_now[1] - alt_last[1]
				m[4] += at_now[2] - alt_last[2]
			alt_last = at_now
			if n % 40 == 39:
				if ((n + 1) / 40) % 2 == 1:
					GameData.set_meta(alt_meta, true)
				else:
					GameData.remove_meta(alt_meta)
		worst = maxi(worst, now - tf)
		tf = now


		if only.has("shot") and n in [60, 90, 120]:
			get_viewport().get_texture().get_image().save_png("%s_%d.png" % [only[only.find("shot") + 1], n])
		if now - tw >= 3000000:
			var hits: = 0
			for r in world.meter_sorted():
				hits += int(r.get("hits", 0))
			var hp_left: = 0.0
			for e in world.enemies:
				hp_left += e.hp / maxf(1.0, e.max_hp)
			print("HORDEFPS t=%.0fs frame=%.1fms worst=%.0fms hits/s=%d enemies=%d hp_left=%.2f nodes=%d floor=%s paused=%s mode=%s state=%s" % [(now - t0) / 1000000.0, 
				(now - tw) / 1000.0 / nw, worst / 1000.0, (hits - hitsw) / ((now - tw) / 1000000.0), world.enemies.size(), 
				hp_left / maxf(1.0, world.enemies.size()), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), 
				world.tower.floor if world.tower != null else 0, get_tree().paused, world.menus._mode, world.tower.state if world.tower != null else "-"])

			if only.has("mem"):
				print("HORDEFPS MEM t=%.0f game=%.0f static=%dMB objects=%d resources=%d orphans=%d video=%dMB sched=%d timers=%d meter=%d poisoned=%d judged=%d" % [
					(now - t0) / 1000000.0, world.time, OS.get_static_memory_usage() / 1048576, Performance.get_monitor(Performance.OBJECT_COUNT), 
					Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), 
					int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) / 1048576, 
					world._sched.reduce( func(acc, s): return acc + (s as Array).size(), 0) if world.get("_sched") is Array else -1, 
					world.get("_timers").size() if world.get("_timers") is Array or world.get("_timers") is Dictionary else -1, 
					world.meter_stats.size(), world.poisoned.size(), world.judged.size()])
				if world._core != null and world._core.has_method("debug_sizes"):
					print("HORDEFPS CORESZ %s" % world._core.debug_sizes())
				if only.has("altcore") or only.has("altskip"):
					var names: = ["C++", "GD"] if only.has("altcore") else ["C++", "skip"]
					print("HORDEFPS ALTMEM %s +%.1f MB (%d hits, %.0f B/hit) | %s +%.1f MB (%d hits, %.0f B/hit)" % [names[0], _alt_mem[0] / 1048576.0, _alt_hits[0], 
						_alt_mem[0] / maxf(1.0, _alt_hits[0]), names[1], _alt_mem[1] / 1048576.0, _alt_hits[1], _alt_mem[1] / maxf(1.0, _alt_hits[1])])


				var sizes: = {}
				for holder in [["w", world], ["dots", world.dots], ["net", world.net], ["mob_grid", world.mob_grid]]:
					if holder[1] == null:
						continue
					for prop in (holder[1] as Object).get_property_list():
						var v = (holder[1] as Object).get(prop.name)
						if v is Array or v is Dictionary or v is PackedFloat32Array or v is PackedInt64Array or v is PackedVector3Array:
							sizes["%s.%s" % [holder[0], prop.name]] = v.size()
				sizes["StatusMarks._dirty"] = StatusMarks._dirty.size() if "_dirty" in StatusMarks else -1
				for sv in [["StatusMarks", StatusMarks, ["_tex", "_icons", "_imgs", "_rows"]], ["Vfx", Vfx, ["_arc_meshes", "_ray_quads", "_strike_texs", "_flats", "_glows", "_comets"]], 
						["Dots", Dots, ["_skill_of", "_int_shares"]], ["RoEffect", RoEffect, ["_mats", "_ground_shaders"]]]:
					for nm in sv[2]:
						var vv = (sv[1] as Object).get(nm)
						if vv is Array or vv is Dictionary:
							sizes["%s.%s" % [sv[0], nm]] = vv.size()


				for who in [["e", world.enemies], ["p", [world.player]]]:
					for o in who[1]:
						if o == null or not is_instance_valid(o):
							continue
						for prop in (o as Object).get_property_list():
							var v = (o as Object).get(prop.name)
							if v is Array or v is Dictionary or v is String or v is PackedFloat32Array or v is PackedInt64Array:
								var key: String = "%s.%s" % [who[0], prop.name]
								sizes[key] = int(sizes.get(key, 0)) + (v.length() if v is String else v.size())
						for m in (o as Object).get_meta_list():
							var mv = (o as Object).get_meta(m)
							if mv is Array or mv is Dictionary:
								var mk: String = "%s.meta.%s" % [who[0], m]
								sizes[mk] = int(sizes.get(mk, 0)) + mv.size()
				var grew: = []
				for k in sizes:
					var was: = int(_mem_sizes.get(k, 0))
					if int(sizes[k]) > was + 20:
						grew.append("%s %d->%d" % [k, was, sizes[k]])
				_mem_sizes = sizes
				if not grew.is_empty():
					print("HORDEFPS GREW " + ", ".join(grew))
			hitsw = hits
			tw = now
			nw = 0
			worst = 0
	if only.has("pushcheck"):
		print("HORDEFPS PUSHCHECK push %d/%d differ, nearest_unhit %d/%d, any_near %d/%d" % [check_bad[0], check_n[0], check_bad[1], check_n[1], check_bad[2], check_n[2]])
	if only.has("nativecheck"):
		print("HORDEFPS NATIVECHECK in_radius %d/%d differ, nearest %d/%d, nearest_unhit %d/%d" % [check_bad[0], check_n[0], check_bad[1], check_n[1], check_bad[2], check_n[2]])
	for k in 2:
		if only.has("altblast") or only.has("altfold") or only.has("altnative"):
			print("HORDEFPS ALT %s frame=%.1fms n=%d hits/game s=%.0f dmg/game s=%s" % [["together", "one by one"][k], alt[k][0] / maxi(1, alt[k][1]), alt[k][1], 
				alt[k][3] / maxf(0.01, alt[k][2]), String.num_scientific(alt[k][4] / maxf(0.01, alt[k][2]))])
	var top: = []
	for r in world.meter_sorted().slice(0, 10):
		top.append("%s:%d" % [r.tag, int(r.hits)])
	var d1: = 0.0
	var by_row: = []
	for r in world.meter_sorted():
		d1 += float(r.dmg)
		by_row.append("%s:%s" % [r.tag, String.num_scientific(float(r.dmg))])
	print("HORDEFPS AVG frame=%.1fms fps=%.0f drop=%s top=%s" % [(Time.get_ticks_usec() - t0) / 1000.0 / n, n / secs, drop, top])
	if cprof:
		var pd: Dictionary = world._core.prof_take()
		world._core.prof_set(false)
		var pk: = pd.keys()
		pk.sort_custom( func(x, y): return pd[x][1] > pd[y][1])
		var gets: = [0, 0]
		for k in pk:
			if str(k).begins_with("get "):
				gets[0] += pd[k][0]
				gets[1] += pd[k][1]
		print("COREPROF gets/frame=%.0f ms/frame=%.2f" % [gets[0] / float(n), gets[1] / 1000000.0 / n])
		for k in pk.slice(0, 30):
			print("COREPROF %8.1f/frame %6.3f ms/frame %6.2f us  %s" % [pd[k][0] / float(n), pd[k][1] / 1000000.0 / n, pd[k][1] / 1000.0 / maxf(1, pd[k][0]), k])
	if only.has("fxcensus"):
		get_tree().node_added.disconnect(on_added)


		var by_class: = {}
		for nd in world.find_children("*", "", true, false):
			by_class[nd.get_class()] = int(by_class.get(nd.get_class(), 0)) + 1
		var ck: = by_class.keys()
		ck.sort_custom( func(x, y): return by_class[x] > by_class[y])
		print("FXALIVE tweens=%d %s" % [get_tree().get_processed_tweens().size(), ck.slice(0, 12).map( func(c): return "%s=%d" % [c, by_class[c]])])
		var keys: = census.keys()
		keys.sort_custom( func(x, y): return census[x] > census[y])
		for k in keys.slice(0, 25):
			print("FXCENSUS %6.1f/frame %s" % [census[k] / float(n), k])

	if world._core != null and world._core.has_method("take_stats"):
		var cs: Dictionary = world._core.take_stats()
		print("HORDEFPS CORE ms/frame=%.2f hits/frame=%.0f us/hit=%.2f" % [cs.usec / 1000.0 / n, float(cs.calls) / n, float(cs.usec) / maxf(1.0, cs.calls)])
	var fr_a: = 0.0
	var fr_s: = 0.0
	for e in world.enemies:
		fr_a = maxf(fr_a, e.acid_frail if e.acid_until > world.clock else 0.0)
		fr_s = maxf(fr_s, e.signum_frail if e.signum_until > world.time else 0.0)
	print("HORDEFPS FRAIL acid=%.2f signum=%.2f" % [fr_a, fr_s])
	print("HORDEFPS DPS game=%s over %.1f game s  rows=%s" % [String.num_scientific((d1 - d0) / maxf(0.01, world.time - g0)), world.time - g0, by_row.slice(0, 8)])
	var hp: Player = world.player
	print("HORDEFPS MULT basic=%.1f skill=%.1f skill_int=%.1f base=%.2f amp=%.2f proc_bonus=%.1f proc_k=%.1f proc_power=%.2f lvmult=%.2f basic_dmg=%.2f str=%.0f basic_stat=%.0f dmg_mult=%s" % [hp.basic_mult, hp.skill_mult, hp.skill_mult_int, hp._skill_base, hp._skill_amp, hp.proc_dmg_bonus, hp.proc_kind_mult(false), float(hp.effects.get("proc_power", 0.0)), GameData.proc_level_mult(hp.level), float(hp._last_mods.get("basic_dmg", 0.0)), hp.eff_stat("str"), hp.basic_stat(), String.num_scientific(hp.dmg_mult)])
	print("HORDEFPS CRIT crit=%.2f crit_dmg=%.1f ultra=%s atk=%.0f max_hp=%.0f armor=%.0f" % [hp.crit, hp.crit_dmg, hp.ultra_crit, hp.basic_atk(), hp.max_hp, hp.armor])
	print("HORDEFPS STATS best=%s hits=%d crits=%d total=%s" % [String.num_scientific(float(world.meter_stats.get("best", 0.0))), int(world.meter_stats.get("hits", 0)), int(world.meter_stats.get("crits", 0)), String.num_scientific(float(world.meter_stats.get("total", 0.0)))])


	var mrows: = world.meter.keys()
	mrows.sort_custom( func(x, y): return float(world.meter[x].dmg) > float(world.meter[y].dmg))
	for k in mrows.slice(0, 10):
		var m: Dictionary = world.meter[k]
		print("HORDEFPS ROW %s dmg=%s hits=%d crits=%d avg=%s max=%s" % [k, String.num_scientific(float(m.dmg)), int(m.hits), int(m.get("crits", 0)), String.num_scientific(float(m.dmg) / maxf(1.0, m.hits)), String.num_scientific(float(m.max))])





func _stagger_pacts_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.data["max_danger"] = 15
	for tab in ["stagger", "support"]:
		world.menus._pact_tab = tab
		world.menus.show_pacts("swordsman")
		await get_tree().create_timer(0.6, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/pacts_%s.png" % [dir, tab])
	world.menus._pact_tab = "basic"
	for set in [[], ["hammer"], ["yoke"], ["rupture", "hammer"], ["grace"], ["grace", "sn"], ["chorus"]]:

		var cid: = "super_novice" if set.has("sn") else "acolyte"
		Save.data.pacts[cid] = set.filter( func(x): return x != "sn")
		world.start_run(cid)
		await get_tree().create_timer(0.5, true, false, true).timeout
		var p: Player = world.player
		p._invuln = 99.0
		var e: = world.spawn_enemy("mastering", p.position + Vector3(3, 0, 0), true, false)
		e.max_hp = 1000000000.0
		e.hp = e.max_hp
		e.speed = 0.0
		p.skills["heal"] = {"level": 1, "cd": 5.0}
		var broke: = -1.0
		var t0: float = world.clock
		for k in 40:
			world.damage_by = p
			for tag in ["bash", "magnum_break", "holy_light", "heal_dmg"]:
				world.damage_enemy(e, 1.0, Vector3.ZERO, "skill", "neutral", tag)
			if set.has("yoke"):
				world.signum_crucis(p, [e], 0.0, 0.1, 4.0, GameData.SKILLS.signum_crucis)
			if e.status == "stun" and broke < 0.0:
				broke = world.clock - t0
				print("SPT %s break at %.1fs stun %.2fs heal cd %.2f" % [set, broke, e.status_time, float(p.skills.heal.cd)])
			await get_tree().create_timer(0.3, true, false, true).timeout
		var g: Dictionary = world.stagger.gauge(world, e)
		print("SPT %s gauge k=%.2f broke=%.1f elite_on=%s dbm=%.2f bis=%d song=%.2f buff=%.2f shield=%.2f" % [set, float(g.k), broke, 
			world.stagger.elite(world, e), p.debuff_mult("signum_crucis"), p.bis_every(), p.song_power("musical_strike"), p.buff_mult("blessing"), p.grace_power("kyrie_eleison", "grace_shield")])
		world.abandon_run()
		get_tree().paused = false
	get_tree().quit()




func _townsound_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("sound_log", true)
	world.enter_town("swordsman")
	await get_tree().create_timer(90.0, true, false, true).timeout
	get_tree().quit()




func _hires_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	world.player.add_xp(world.player.xp_need)
	await get_tree().create_timer(2.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/levelup.png" % dir)
	get_tree().quit()




func _buffrow_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.add_skill("improve_concentration")
	p.add_power("tiger_rush", 8.0)
	p.add_power("berserk_potion", 12.0)
	p.recompute()
	await get_tree().create_timer(1.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	var img: = get_viewport().get_texture().get_image()
	img.get_region(Rect2i(0, 0, 420, 240)).save_png("%s/row.png" % dir)
	get_tree().quit()




func _traps_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	for i in 8:
		var a: = TAU * i / 8.0
		var id: String = ["land_mine", "sandman", "ankle_snare"][i % 3]
		world.place_trap(p.position + Vector3(cos(a), 0, sin(a)) * 3.0, 2.0, 100.0, GameData.SKILLS[id])
	await get_tree().create_timer(0.4, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/traps.png" % dir)
	for i in 6:
		world.spawn_enemy("poring", p.position + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)))
	await get_tree().create_timer(4.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/after.png" % dir)
	print("TRAPS left=%d" % world._traps.size())
	get_tree().quit()




func _merge_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.magnet = 0.0
	p.position += Vector3(40, 0, 0)
	var sum: = func(kind: String) -> Array:
		var n: = 0
		var v: = 0
		for q in world.pickups:
			if q.kind == kind:
				n += 1
				v += int(q.value)
		return [n, v]
	for i in 3000:
		world._drop_xp(p.position + Vector3(randf_range(-60, -20), 0, randf_range(-20, 20)), randi_range(1, 12))
	print("MERGE before xp=%s loot=%s fps=%d" % [sum.call("xp"), sum.call("loot"), Engine.get_frames_per_second()])
	await get_tree().create_timer(3.0, true, false, true).timeout
	print("MERGE after xp=%s loot=%s fps=%d" % [sum.call("xp"), sum.call("loot"), Engine.get_frames_per_second()])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/merge.png" % dir)
	get_tree().quit()




func _invcut_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var eq: Equipment = world.player.equipment
	var armor: = Equipment.make("valkyrian_armor", 0)
	armor.refine = 6
	eq.slots.armor = armor
	var bow: = Equipment.make("composite_bow", 1)
	bow.refine = 5
	eq.slots.weapon = bow
	while eq.bag.size() < GameData.INVENTORY_MAX + 10:
		eq.bag.append(eq.roll_item(60.0, 0))
	print("INVCUT bag before=%d" % eq.bag.size())
	await get_tree().create_timer(1.0, true, false, true).timeout
	print("INVCUT bag after=%d" % eq.bag.size())
	world.menus.show_equipment()
	await get_tree().create_timer(0.7, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/eq.png" % dir)
	get_tree().quit()




func _chestglow_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var results: = []
	for id in ["lord_kaho_horn", "composite_bow"]:
		var it: = Equipment.make(id, 1)
		results.append({"item": it, "result": "bagged", "slot": str(Equipment.item_def(it).slot), "zeny": 0})
	world.menus.show_chest(results, 2)
	await get_tree().create_timer(2.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/chest.png" % dir)
	get_tree().quit()





func _streak_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.max_hp = 99999.0
	p.hp = p.max_hp
	for i in 6:
		var e: = world.spawn_enemy("poring", p.position + Vector3(7.0, 0, -3.0 + i * 1.2), true)
		if e != null:
			e.max_hp = 99999.0
			e.hp = e.max_hp
			e.speed = 0.0
	var k: = 0
	for id in ["double_strafe", "charge_arrow", "sharp_shooting"]:
		Skills.cast(world, p, id, 3)
		await get_tree().create_timer(0.2 if id == "double_strafe" else 0.09, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/streak_%d.png" % [dir, k])
		k += 1
		await get_tree().create_timer(0.6, true, false, true).timeout
	get_tree().quit()




func _questicon_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.menus.show_server_select("swordsman")
	await get_tree().create_timer(1.2, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/maps.png" % dir)
	get_tree().quit()




func _gallop_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	var before: = p.move_speed
	world.raid.open_portal("baphomet")
	await get_tree().create_timer(0.3, true, false, true).timeout
	get_tree().paused = false
	world.menus.close()
	print("GALLOP speed %.2f -> %.2f magnet %.2f" % [before, p.move_speed, p.magnet])
	Input.action_press("move_left")
	for i in 3:
		await get_tree().create_timer(1.2, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/gallop_%d.png" % [dir, i])
	Input.action_release("move_left")
	world.raid._enter()
	await get_tree().create_timer(0.2, true, false, true).timeout
	print("GALLOP after portal: ", world.player.powers.has("sleipnir_gallop"))
	get_tree().quit()








func _snaremove_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	world.start_run("archer")
	world.menus.close()
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.skills.clear()
	p.skills["ankle_snare"] = {"level": 2, "cd": 0.0}
	p.recompute()
	var foes: Array = []
	for i in 6:
		var e: = world.spawn_enemy("poring", p.position + Vector3(7.0, 0, -2.5 + i), true)
		if e != null:
			e.max_hp = 1000000000.0
			e.hp = e.max_hp
			foes.append(e)
	var seen: = {}
	for step in 40:
		await get_tree().create_timer(0.1, true, false, true).timeout
		for e in foes:
			if not is_instance_valid(e):
				continue
			if e.snare_time > 0.0:
				if not seen.has(e):
					seen[e] = [e.position, e.snare_time]
				else:
					var moved: float = (e.position - (seen[e][0] as Vector3)).length()

					if step == 15:
						e.knock = Vector3(8.0, 0, 0)
					if step % 5 == 0:
						print("SNAREMOVE t=%.1f id=%d snare=%.2f moved_since_caught=%.2f knock=%.2f status=%s" % [step * 0.1, e.get_instance_id() % 1000, e.snare_time, moved, e.knock.length(), e.status])
	print("SNAREMOVE caught=%d of %d" % [seen.size(), foes.size()])

	for sid in ["sandman", "sandman_x"]:
		var e: = world.spawn_enemy("poring", p.position + Vector3(4.0, 0, 4.0), true)
		e.max_hp = 1000000000.0
		e.hp = e.max_hp
		world.place_trap(e.position, 2.0, 10.0, GameData.SKILLS[sid])
		await get_tree().create_timer(0.4, true, false, true).timeout
		print("SNAREMOVE %s slow=%.1f status=%s" % [sid, e.slow_time, e.status])
		await get_tree().create_timer(0.2, true, false, true).timeout
	get_tree().quit()


func _snare_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.max_hp = 99999.0
	p.hp = p.max_hp
	p.job_change(0)
	p.add_skill("beast_bane")
	p.recompute()
	print("SNARE trap_vuln=%.2f" % float(p.effects.get("trap_vuln", 0.0)))
	var foes: Array = []
	for i in 4:
		var e: = world.spawn_enemy("poring", p.position + Vector3(6.0, 0, -1.5 + i), true)
		if e != null:
			e.max_hp = 99999.0
			e.hp = e.max_hp
			foes.append(e)
	world.place_trap(p.position + Vector3(3.0, 0, 0), 1.4, 40.0, Skills._trap_sk("ankle_snare", 3))
	await get_tree().create_timer(2.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/snare.png" % dir)
	for e in foes:
		if is_instance_valid(e):
			print("SNARE poring snare=%.1f bleed=%d trapped=%s hp_lost=%.0f" % [e.snare_time, e.blood_stacks, e.trapped_until > world.time, e.max_hp - e.hp])
	var boss: = world.spawn_enemy("baphomet", p.position + Vector3(-5.0, 0, 0), true)
	world.place_trap(p.position + Vector3(-2.5, 0, 0), 2.6, 150.0, GameData.SKILLS.ankle_snare_x)
	await get_tree().create_timer(2.5, true, false, true).timeout
	if boss != null and is_instance_valid(boss):
		print("SNARE boss snare=%.1f bleed=%d" % [boss.snare_time, boss.blood_stacks])

		var shares: = []
		for i in 4:
			shares.append(world.cc_scale(boss, "root"))
		world.time += GameData.CC_DR_RESET + 0.1
		shares.append(world.cc_scale(boss, "root"))
		print("SNARE dr=%s" % str(shares))
	get_tree().quit()




func _shiftcmp_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var eq: Equipment = world.player.equipment
	eq.bag.append(Equipment.make("composite_bow", 2))
	world.menus.show_equipment()
	await get_tree().create_timer(0.6, true, false, true).timeout
	for k in 2:
		if k == 1:
			var ev: = InputEventKey.new()
			ev.keycode = KEY_SHIFT
			ev.pressed = true
			Input.parse_input_event(ev)
			await get_tree().process_frame
		world.menus._show_item_hover(eq.bag[0], world.menus._root)
		await get_tree().create_timer(0.4, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/cmp_%d.png" % [dir, k])
	get_tree().quit()




func _hypnoui_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	for cls in ["ninja", "archer", "mage", "merchant"]:
		Save.data.rebirths[cls] = 1
		world.start_run(cls)
		await get_tree().create_timer(0.5, true, false, true).timeout
		var p: Player = world.player
		p.job_change(0)
		for id in GameData.CLASSES[cls].skills:
			if p.count_skills(false) < p.max_skills():
				p.add_skill(id)
		for id in p.passive_pool():
			if GameData.SKILLS.has(id) and not p.skills.has(id):
				p.add_skill(id)
				break
		p.recompute()
		var opts: = world.altars.forgettable().filter( func(id): return not world.altars.hypno_offer(id).is_empty())
		print("HYPNO %s forget=%d offer=%d" % [cls, opts.size(), world.altars.hypno_offer(opts[0]).size() if not opts.is_empty() else 0])
		for id in world.altars.forgettable().filter( func(id): return p.is_passive(id)):
			print("HYPNO passive %s -> %s" % [id, world.altars.hypno_offer(id)])
		world.altars._hypnotize({"pos": p.position, "node": Node3D.new()}, GameData.ALTARS.hypnotist)
		await get_tree().create_timer(0.8, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s_1.png" % [dir, cls])

		if cls == "merchant":
			var before: = p.banishes
			world.menus._cancel_start()
			print("HYPNO pass banishes %d -> %d" % [before, p.banishes])
		elif not opts.is_empty():
			world.altars._hypno_pick_new(opts[0])
			await get_tree().create_timer(0.8, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_2.png" % [dir, cls])
		world.abandon_run()
		get_tree().paused = false
		await get_tree().create_timer(0.5, true, false, true).timeout
	get_tree().quit()




func _party_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.enter_town("swordsman")
	await get_tree().create_timer(1.5, true, false, true).timeout
	var npc: Node3D = world.town.npc_node("party")
	if npc != null and not "--party-shot" in OS.get_cmdline_user_args():
		world.town.hero.position = npc.position + Vector3(0, 0, 2.0)
	elif npc != null and "--party-cat" in OS.get_cmdline_user_args():
		world.town.hero.position = world.town._at(Vector2i(143, 181))
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/1_town.png" % dir)
	if "--party-cells" in OS.get_cmdline_user_args():
		for y in range(186, 170, -1):
			var row: = "%d " % y
			for x in range(130, 148):
				row += "#" if not world.map.cell_walkable(x, y) else ("P" if Vector2i(x, y) == Vector2i(142, 178) else ".")
			print("CELLS ", row)
		get_tree().quit()
		return
	if "--party-shot" in OS.get_cmdline_user_args():
		world.menus.show_class_select()
		await get_tree().create_timer(1.0, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/4_class.png" % dir)
		world.menus.show_server_select("swordsman")
		await get_tree().create_timer(1.0, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/5_maps.png" % dir)
		world.menus.show_prep(world.stage_id)
		await get_tree().create_timer(1.0, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/6_prep.png" % dir)
		get_tree().quit()
		return
	world.menus.show_coop()
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/2_window.png" % dir)
	var eos = world.net.eos()
	print("PARTY eos available=%s" % [eos != null])
	if eos != null:
		var peer = await eos.host_async()
		print("PARTY host peer=%s code=%s error=%s puid=%s" % [peer != null, eos.code, eos.error, get_node("/root/HAuth").product_user_id])
		if peer != null:
			world.net.host(0, peer)
			world.menus.show_coop()
			await get_tree().create_timer(1.0, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/3_room.png" % dir)
			var hl = get_node("/root/HLobbies")
			print("PARTY lobby attrs=%s" % [eos.lobby.attributes])
			for i in 3:
				await get_tree().create_timer(2.0, true, false, true).timeout
				var found = await hl.search_by_attribute_async({"key": "CODE", "value": eos.code})
				var by_bucket = await hl.search_by_bucket_id_async("midgard:coop")
				print("PARTY search %d: by code=%d by bucket=%d" % [i, found.size() if found != null else -1, by_bucket.size() if by_bucket != null else -1])
			world.net.leave()
			await get_tree().create_timer(2.0, true, false, true).timeout
	get_tree().quit()




func _procs_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	GameData.set_meta("no_spawn", true)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("mage")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: = world.player
	p.album_cards.append_array(["hornet_card", "argiope_card", "dark_priest_card", "steel_chocho_card"])
	p.stats["int"] = 30
	p.recompute()
	world.menus._stat_more = true
	world.menus._stat_more_slot = "weapon"
	world.menus.show_equipment()
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/details.png" % dir)
	get_tree().quit()




func _prep_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	for st in GameData.QUESTS:
		Save.complete_quest(st)
	Save.data["cook_level"] = 3
	Save.set_dishes(["immortal_stew", "lucky_soup", "fried_grasshopper"])
	for id in GameData.UPGRADES:
		Save.set_upgrade_level(id, int(GameData.UPGRADES[id].max))
	for id in GameData.SAGE_UPGRADES:
		Save.set_upgrade_level(id, int(GameData.SAGE_UPGRADES[id].max))
	Save.data.card_slots = ["poring_card", "lunatic_card", "fabre_card", "drops_card"]
	for c in Save.data.card_slots:
		Save.data.cards[c] = 1
	for id in ["cap", "angel_wing_ears", "pipe", "sword", "ribbon"]:
		if Save.add_to_storage(Equipment.make(id, 3)):
			Save.set_loadout_slot("swordsman", str(GameData.ITEMS[id].slot), str(Save.storage().back().uid))
	world.menus.show_class_select()
	await get_tree().create_timer(1.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/class_select.png" % dir)
	world.menus._run_class = "swordsman"
	world.menus.show_prep("prontera")
	await get_tree().create_timer(1.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/prep.png" % dir)
	var last: Control = world.menus._root.find_children("*", "Button", true, false).back()
	print("PREP view=%s last_button=%s" % [get_viewport().get_visible_rect().size, last.get_global_rect()])

	Save.save_set("sn", "Magia", Save.sn_build().duplicate(true))
	world.menus.show_sn_build( func(): pass)
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/sets.png" % dir)

	Save.set_sn_build({"skills": [], "passives": []})
	world.menus.show_sn_build( func(): pass)
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/sn_empty.png" % dir)


	world.start_run("thief")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: = world.player
	world.menus.close()
	for id in ["blade", "cap", "manteau"]:
		p.equipment.bag.append(Equipment.make(id, 3))
	world.menus.show_equipment("weapon", "", true, 0)
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/equip_bag.png" % dir)
	world.menus._stat_view = "fx"
	world.menus.show_equipment("weapon")
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/equip_fx.png" % dir)
	world.menus._stat_view = ""
	world.menus.close()
	get_tree().paused = false
	for i in 6:
		var foe: Enemy = world.spawn_enemy("poring", p.position + Vector3(cos(i * 0.6) * 2.0, 0, sin(i * 0.6) * 2.0), true)
		foe.max_hp = 100000.0
		foe.hp = foe.max_hp
	await get_tree().create_timer(0.1, true, false, true).timeout
	world.damage_by = p
	Skills.cast(world, p, "envenom", 5)
	await get_tree().create_timer(0.16, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/envenom.png" % dir)
	get_tree().quit()




func _chef_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	for st in ["prontera", "pay_cave", "orc", "glast", "mjolnir", "niflheim", "pyramid", "byalan"]:
		Save.complete_quest(st)
	Save.data["cook_level"] = 2
	Save.set_dishes(["immortal_stew"])
	Save.add_zeny(5000000)
	world.enter_town("swordsman")
	await get_tree().create_timer(1.5, true, false, true).timeout
	var snap: = func(key: String):
		await get_tree().create_timer(2.0, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, key])
	world.menus.show_chef()
	await snap.call("1_kitchen")
	world.menus._cook("twin_skewer")
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/2_cooking.png" % dir)
	await snap.call("3_served")
	Save.cook_upgrade()
	world.menus.show_chef()
	await snap.call("4_level3")
	print("CHEF level=%d dishes=%s zeny=%d" % [Save.cook_level(), Save.dishes(), Save.zeny()])
	get_tree().quit()






func _partyloot_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("tour_god", true)
	GameData.set_meta("silent", true)
	Save.data.settings["damage_numbers"] = false
	Save.set_setting("onboarded", true)
	world.menus.auto_pick = true
	for n in [1, 3]:
		world.danger = 10
		world.start_run("swordsman")
		world.menus.close()
		get_tree().paused = false
		await get_tree().create_timer(0.5, true, false, true).timeout
		var p: Player = world.player
		for i in n - 1:
			world._add_party_hero("mage" if i == 0 else "archer", p.position + Vector3(1.5 + i, 0, 0))
		world.menus.close()
		get_tree().paused = false
		Engine.time_scale = 4.0
		await get_tree().create_timer(40.0, true).timeout
		Engine.time_scale = 1.0
		var row: = []
		for h in world.heroes:
			row.append("%s lv=%d zeny=%d cards=%d" % [h.class_id, h.level, world.run_zeny if h == world.player else h.purse, h.cards.size()])
		print("PARTYLOOT heroes=%d kills=%d coop_xp=%.2f paused=%s mode=%s time=%.0f | %s" % [world.heroes.size(), world.kills, GameData.coop_xp(world.heroes.size()), get_tree().paused, world.menus.mode(), world.time, " | ".join(row)])
		world.abandon_run()
		await get_tree().create_timer(0.5, true, false, true).timeout
	get_tree().quit()




func _coopwin_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.enter_town("swordsman")
	await get_tree().create_timer(1.5, true, false, true).timeout
	var snap: = func(key: String):
		await get_tree().create_timer(2.0, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, key])
	world.menus.show_coop()
	await snap.call("1_lobby")
	world.net.host()
	world.net.roster = [{"id": 1, "name": "", "class": "swordsman"}, {"id": 7, "name": "Sakura145", "class": "acolyte"}, 
		{"id": 9, "name": "xXPr0StormXx", "class": "mage"}]
	world.menus.show_coop()
	await snap.call("2_room")
	world.net.leave()
	get_tree().quit()




func _partyhud_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	GameData.set_meta("no_spawn", true)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	await get_tree().create_timer(1.5, true, false, true).timeout
	var snap: = func(key: String):
		await RenderingServer.frame_post_draw
		var img: = get_viewport().get_texture().get_image()
		img.save_png("%s/%s.png" % [dir, key])
		var f: Control = world.hud._party
		var r: = Rect2i(Vector2i(0, maxi(0, int(f.position.y) - 8)), Vector2i(int(f.size.x * f.scale.x) + 24, int(f.size.y * f.scale.y) + 16))
		img.get_region(r.intersection(Rect2i(Vector2i.ZERO, img.get_size()))).save_png("%s/%s_crop.png" % [dir, key])
	for h in world.heroes:
		h.max_hp = 4000.0
		h.hp = h.max_hp
	await get_tree().create_timer(0.4, true, false, true).timeout
	await snap.call("1_full")
	var hs: Array = world.heroes
	if hs.size() > 1:
		hs[1].hp = 2600.0
		hs[1].appearance["name"] = "Lydia"
		hs[1].level = 34
		hs[1].position = world.player.position + Vector3(30, 0, -20)
	if hs.size() > 2:
		hs[2].hp = 700.0
		hs[2].shield = 1500.0
	if hs.size() > 3:
		hs[3].downed = true
		hs[3].hp = 0.0
		hs[3].revive_t = GameData.COOP_REVIVE_TIME * 0.4
	await get_tree().create_timer(0.4, true, false, true).timeout
	await snap.call("2_states")
	print("PARTYHUD heroes=%d frames=%s" % [world.heroes.size(), world.hud._party.size])
	if hs.size() > 3:
		hs[3].downed = false
		hs[3].hp = hs[3].max_hp

	var items: = [Equipment.make("excalibur", 2), Equipment.make("staff_of_destruction", 1), Equipment.make("rudra_bow", 1)]
	world.loot_queue.append(LootRoll.make(items, 2, world.player.position))
	world._next_loot()
	var offer: LootRoll = world._loot
	offer.picks = {}
	offer.ready = {}
	var wish: = [[0, 2], [0], [1], [0]]
	for i in hs.size():
		offer.picks[i] = wish[i % wish.size()]
		if i > 0:
			offer.ready[i] = true
	offer.picks[0] = [0]
	await get_tree().create_timer(0.8, true, false, true).timeout
	await snap.call("3_roll_pick")
	world._loot_panel._confirm()
	for t in [0.6, 1.4, 1.6, 2.0]:
		await get_tree().create_timer(t, true, false, true).timeout
		await snap.call("4_dice_%.1f" % world.time)
	get_tree().quit()




func _coop_ui_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("archer")
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	p.max_hp = 99999.0
	p.hp = p.max_hp
	p.add_xp(p.xp_need + 1.0)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var t0: = world.time
	print("COOPUI heroes=%d level_up_open=%s mode=%s paused=%s" % [world.heroes.size(), world.menus.is_open(), world.menus._mode, get_tree().paused])
	await get_tree().create_timer(1.5, true, false, true).timeout
	print("COOPUI time ran %.2f s with the window open (paused=%s)" % [world.time - t0, get_tree().paused])
	var hp0: = p.hp
	p.take_damage(500.0, world)
	var chasing: = world.enemies.filter( func(e): return e.hero_target == p).size()
	print("COOPUI choosing=%s hurt=%s enemies after him=%d of %d" % [p.choosing, p.hp < hp0, chasing, world.enemies.size()])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/levelup.png" % dir)
	var esc: = InputEventAction.new()
	esc.action = "pause"
	esc.pressed = true
	Input.parse_input_event(esc)
	await get_tree().create_timer(0.5, true, false, true).timeout
	var t1: = world.time
	await get_tree().create_timer(1.0, true, false, true).timeout
	print("COOPUI after Esc mode=%s paused=%s time ran %.2f" % [world.menus._mode, get_tree().paused, world.time - t1])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/pause.png" % dir)
	get_tree().quit()




func _heat_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("gunslinger")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.max_hp = 99999.0
	p.hp = p.max_hp
	var e: = world.spawn_enemy("poring", p.position + Vector3(5, 0, 0), true)
	e.max_hp = 1000000000.0
	e.hp = e.max_hp
	e.speed = 0.0
	p.add_skill("heat_barrel")
	print("HEAT cast=", Skills.cast(world, p, "heat_barrel", 1))
	for t in [0.2, 1.4, 2.6]:
		await get_tree().create_timer(t if t < 1.0 else 1.2, true, false, true).timeout
		print("HEAT still level=%.2f aspd_mod=%.2f dmg_mod=%.2f" % [p.heat_level, float(p.heat.get("aspd", 0)), float(p.heat.get("dmg", 0))])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/heat_hot.png" % dir)
	world.hud._show_hover(world.hud._pact_row, {"icon": null, "title": "Heat Barrel", "color": Color.ORANGE, "tag": "", "desc": "", "foot": world.hud._buff_now("heat_barrel", true)})
	await get_tree().create_timer(0.3, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/heat_hover.png" % dir)
	Input.action_press("move_up")
	await get_tree().create_timer(0.7, true, false, true).timeout
	Input.action_release("move_up")
	print("HEAT moved level=%.2f aspd_mod=%.2f" % [p.heat_level, float(p.heat.get("aspd", 0))])
	get_tree().quit()




func _spawn_morroc() -> void :
	var ev: MorrocEvent = world.morroc
	if not world.running or ev.active():
		_toast("Morroc: no hay partida o ya está en curso")
		return
	var spot: = ev._find_arena()
	if spot.is_empty():
		_toast("Morroc: no hay sitio abierto cerca, muévete a un claro")
		return
	ev._begin_omen(spot[0], spot[1])
	_toast("Satan Morroc invocado")




func _spawn_finale() -> void :
	var ev: MorrocEvent = world.morroc
	if not world.running or ev.active():
		_toast("Morroc: no hay partida o ya está en curso")
		return
	if not world.endless:
		world.continue_endless()
	ev._use(GameData.MORROC_FINALE, true)
	var spot: = ev._find_arena()
	if spot.is_empty():
		ev._use(GameData.MORROC, false)
		_toast("Morroc: no hay sitio abierto cerca, muévete a un claro")
		return
	ev._finale_done = true
	ev._begin_omen(spot[0], spot[1])
	_toast("Final de Infinito invocado")





func _finalewait_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	var p: = world.player
	world.menus.auto_pick = "--autopick" in OS.get_cmdline_user_args()
	Save.set_setting("hold_levels", "--hold" in OS.get_cmdline_user_args())
	get_tree().process_frame.connect( func():
		if is_instance_valid(p):
			p.hp = p.max_hp)
	world.time = 2400.0
	var ev: MorrocEvent = world.morroc
	ev._use(GameData.MORROC_FINALE, true)
	var spot: = ev._find_arena()
	if spot.is_empty():
		print("FINALEWAIT no arena")
		get_tree().quit()
		return
	ev._begin_omen(spot[0], spot[1])

	var guide: = func():
		if world.menus.mode() == "onboarding":
			world.menus.close()
			get_tree().paused = false
	for i in 4000:
		guide.call()
		if ev.state == "fight":
			break
		await get_tree().process_frame
	print("FINALEWAIT fight")
	for i in 4000:
		guide.call()
		if ev.state == "won":
			break
		if ev.boss != null and is_instance_valid(ev.boss) and not ev.boss.dead:
			world.damage_by = p
			world.damage_enemy(ev.boss, ev.boss.max_hp * 0.05, Vector3.ZERO, "skill", "neutral", "bash")
			world.damage_by = null
		await get_tree().process_frame
	var t0: = Time.get_ticks_msec()
	print("FINALEWAIT won pending=%d chests=%d" % [p.pending_levels, world.pickups.filter( func(q): return q.kind in ["chest", "card"]).size()])
	var last: = -1
	for i in 6000:
		guide.call()
		var now: = Time.get_ticks_msec() - t0
		if world.menus.mode() == "morroc_again":
			print("FINALEWAIT window after %.1f s" % (now / 1000.0))
			break
		if now / 500 != last:
			last = now / 500
			print("FINALEWAIT t=%.1f busy=%s paused=%s mode=%s pending=%d chests=%d loot=%s queue=%d" % [now / 1000.0, world.busy(), get_tree().paused, world.menus.mode(), 
				p.pending_levels, world.pickups.filter( func(q): return q.kind in ["chest", "card"]).size(), world._loot != null, world.loot_queue.size()])
		await get_tree().process_frame
	get_tree().quit()





func _taroupoise_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	for sk in [["scar_of_tarou", 1], ["scar_of_tarou", 10], ["scar_of_tarou_x", 1]]:
		world.start_run("doram")
		world.menus.close()
		get_tree().paused = false
		await get_tree().create_timer(0.4, true, false, true).timeout
		var p: Player = world.player
		p._invuln = 999.0
		p.max_hp = 1000000000.0
		p.hp = 1000000000.0
		var e: = world.spawn_enemy("baphomet", p.position + Vector3(4, 0, 0), true, false)
		e.max_hp = 1e+15
		e.hp = e.max_hp
		e.speed = 0.0
		for id in p.skills.keys():
			p.skills.erase(id)
		p.skills[str(sk[0])] = {"level": int(sk[1]), "cd": 0.0}
		p.recompute()
		var broke: = -1.0
		var t0: float = world.clock
		for k in 120:
			p.hp = p.max_hp
			if world.menus.is_open():
				world.menus.close()
			get_tree().paused = false
			var g: Dictionary = world.stagger.gauge(world, e)
			if (bool(g.broken) or e.status == "stun") and broke < 0.0:
				broke = world.clock - t0
			await get_tree().create_timer(0.5, true, false, true).timeout
		var g2: Dictionary = world.stagger.gauge(world, e)
		print("TAROU %s Nv%d boss=%s game s %.1f first break at %.1f s, gauge %s" % [sk[0], sk[1], e.is_boss, world.clock - t0, broke, str(world.stagger._of.get(e.get_instance_id(), {}))])
		world.abandon_run()
		await get_tree().create_timer(0.5, true, false, true).timeout
	get_tree().quit()






func _eyes_test(args: Array) -> void :
	var at: = args.find("--eyes-test")
	var dir: = str(args[at + 1]) if args.size() > at + 1 and not str(args[at + 1]).begins_with("--") else ""
	world._shot_dir = dir
	var wait: = func(s: float):
		var end: = Time.get_ticks_msec() + int(s * 1000.0)
		while Time.get_ticks_msec() < end:
			if world.menus.is_open():
				world.menus.close()
			get_tree().paused = false
			await get_tree().create_timer(0.05, true, false, true).timeout
	await wait.call(1.0)
	Save.data["max_danger"] = GameData.DANGER_MAX
	world.danger = GameData.DANGER_MAX
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await wait.call(0.5)
	var p: Player = world.player
	p._invuln = 9999.0
	var hl = world.hell_late
	var ey = hl.eyes
	print("EYES level=%d danger=%d feature=%s" % [hl.level(), world.danger, GameData.HELL_FEATURES[15].name])
	ey._t = 0.5
	for k in 40:
		if not ey.eyes.is_empty():
			break
		await wait.call(0.25)
	print("EYES opened n=%d fog_on=%s fog_in=%.1f dist=%.1f" % [ey.eyes.size(), hl.fog_on, hl._fog_t, GameHelpers_flat(p.position, ey.eyes[0].at) if not ey.eyes.is_empty() else -1.0])
	await wait.call(0.6)
	if dir != "":
		await world._tour_shot("eyes_open")

	if not ey.eyes.is_empty():
		p.position = ey.eyes[0].at
		await wait.call(GameData.HELL_EYE_BREAK + 0.6)
		print("EYES broke left=%d haste=%.2f" % [ey.eyes.size(), ey.haste])
		if dir != "":
			await world._tour_shot("eyes_broke")

	ey._t = 0.3
	for k in 40:
		if not ey.eyes.is_empty():
			break
		await wait.call(0.25)
	var far: Vector3 = p.position
	await wait.call(GameData.HELL_EYE_TIME - 1.0)
	if dir != "":
		var e0: Vector3 = ey.eyes[0].at if not ey.eyes.is_empty() else far
		p.position = e0 + Vector3(4, 0, 0)
		await wait.call(0.3)
		await world._tour_shot("eyes_late")

		world._hell_meteor_fall()
		await wait.call(GameData.HELL_METEOR_CAST * 0.6)
		await world._tour_shot("eyes_tele")
		await wait.call(GameData.HELL_METEOR_CAST * 0.4 + 0.08)
		await world._tour_shot("eyes_meteor")
	await wait.call(1.6)
	print("EYES burst left=%d haste=%.2f stacks=%d rage=%.1f" % [ey.eyes.size(), ey.haste, ey.haste_n, ey.haste_t])
	if dir != "":
		await world._tour_shot("eyes_burst")

	ey._t = 0.3
	for k in 40:
		if not ey.eyes.is_empty():
			break
		await wait.call(0.25)
	var before: int = ey.eyes.size()
	hl._fog_t = 0.05
	await wait.call(0.5)
	print("EYES fog open_before=%d after=%d fog_on=%s stacks=%d" % [before, ey.eyes.size(), hl.fog_on, ey.haste_n])

	ey._t = 0.1
	await wait.call(2.0)
	print("EYES under_fog n=%d" % ey.eyes.size())
	get_tree().quit()






func _edges_shot(dir: String) -> void :
	var wait: = func(s: float):
		var end: = Time.get_ticks_msec() + int(s * 1000.0)
		while Time.get_ticks_msec() < end:
			if world.menus.is_open():
				world.menus.close()
			get_tree().paused = false
			await get_tree().create_timer(0.05, true, false, true).timeout
	world._shot_dir = dir
	await wait.call(1.0)
	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	await wait.call(1.0)
	var p: Player = world.player
	p._invuln = 9999.0
	var at: = p.position
	var root: Node3D = world.fx_root
	Vfx.telegraph_line(root, at + Vector3(-9, 0, 4), Vector3(1, 0, -0.3).normalized(), 9.0, 1.6, 3.0)
	Vfx.telegraph_cone(root, at + Vector3(5, 0, 3), Vector3(0.5, 0, 1).normalized(), 5.0, 1.2, 3.0)
	Vfx.telegraph_cone(root, at + Vector3(-6, 0, -4), Vector3(0, 0, -1), 3.5, PI, 3.0)
	for k in 3:
		Vfx.column(root, at + Vector3(-3 + k * 1.2, 0, -6), Color(0.6, 0.8, 1.0))
	Vfx.beam(root, at + Vector3(8, 0, -5), Color(1.0, 0.85, 0.4), 6.0)
	var cover = world.raid._cover_shadow(at + Vector3(2, 0, -3), Vector3(1, 0, 0))
	var bm = world.raid._make_beam(at + Vector3(-2, 0, 7), 0.4, 10.0, 1.4, Color(1.0, 0.4, 0.3))
	await wait.call(1.6)
	Vfx.arc(root, at + Vector3(3, 0, 0), Vector3(1, 0, 0), 2.5, 1.6, Color(1, 0.9, 0.6))
	world.stagger.arc_fx(world, at + Vector3(-4, 0, 1), at + Vector3(1, 0, 5))
	Vfx.strike_line(root, at + Vector3(-9, 0, -1), Vector3(1, 0, 0.2).normalized(), 12.0, 1.4, Color(1.0, 0.45, 0.1))
	await wait.call(0.12)
	await world._tour_shot("edges_a")
	await wait.call(1.5)
	Vfx.strike_cone(root, at + Vector3(5, 0, 3), Vector3(0.5, 0, 1).normalized(), 5.0, 1.2, Color(1.0, 0.5, 0.2))
	await wait.call(0.1)
	await world._tour_shot("edges_b")
	if is_instance_valid(cover):
		cover.queue_free()
	if is_instance_valid(bm):
		bm.queue_free()
	get_tree().quit()


static func GameHelpers_flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()






func _evorefund_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.3, true, false, true).timeout
	var p: = world.player
	var flat: = ""
	var grows: = ""
	for id in GameData.EVOLUTIONS:
		var to: = str(GameData.EVOLUTIONS[id].to)
		if GameData.SKILLS.has(id) and GameData.SKILLS.has(to):
			if flat == "" and not GameData.grows_past_cap(to):
				flat = str(id)
			elif grows == "" and GameData.grows_past_cap(to):
				grows = str(id)
	for id in [flat, grows]:
		if id == "":
			continue
		p.level = 150
		p.level_bank = 0
		p.pending_levels = 2
		p.pick_values = [3, 3]
		p.skills[id] = {"level": GameData.MAX_SKILL_LEVEL, "cd": 0.3}
		var to: = str(GameData.EVOLUTIONS[id].to)
		var before: = p.unpicked_levels()
		p.apply_choice({"kind": "evolve", "id": id, "to": to, "level": 10, "mult": 3, "rarity": 0}, world)
		p.pending_levels -= 1
		print("EVOREFUND %s -> %s grows=%s lv=%d unpicked %d -> %d (want %d) pending=%d values=%s bank=%d" % [id, to, GameData.grows_past_cap(to), 
			int(p.skills.get(to, {}).get("level", 0)), before, p.unpicked_levels(), before - (1 if not GameData.grows_past_cap(to) else 3), p.pending_levels, p.pick_values, p.level_bank])
		p.skills.erase(to)
	p.level_bank = 0
	p.pending_levels = 1
	p.pick_values = [3]
	var b2: = p.unpicked_levels()
	p.banished.append("skill:bash")
	p.skills.erase("bash")
	p.apply_choice({"kind": "skill", "id": "bash", "level": 1, "from": 0, "mult": 3, "rarity": 0}, world)
	p.pending_levels -= 1
	print("EVOREFUND stale unpicked %d -> %d (want %d)" % [b2, p.unpicked_levels(), b2])
	p.hp = 1.0
	p.pending_levels = 1
	p.pick_values = [3]
	p.apply_choice({"kind": "potion", "id": "potion", "level": 0, "mult": 3}, world)
	print("EVOREFUND potion x3 hp %.0f / %.0f (%.0f%%)" % [p.hp, p.max_hp, 100.0 * p.hp / p.max_hp])
	get_tree().quit()





func _finaledown_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	if world.heroes.size() < 2:
		print("FINALEDOWN needs --coop")
		get_tree().quit()
		return
	world.continue_endless()
	world.player.max_hp = 1000000000.0
	world.player.hp = 1000000000.0
	var ally: Player = world.heroes[1]
	ally.position = world.player.position + Vector3(25, 0, 0)
	ally.revives = 0
	for i in 50:
		if not ally.downed:
			ally._invuln = 0.0
			ally.take_damage(1000000000000.0, world, null, true)
	var ev: MorrocEvent = world.morroc
	world.time = ev.finale_at() + 1.0
	for i in 300:
		if world.menus.mode() == "onboarding":
			world.menus.close()
			get_tree().paused = false
		world.time = maxf(world.time, ev.finale_at() + (1.0 if i < 120 else 30.0))
		if i % 30 == 0:
			print("FINALEDOWN t=%d ally_down=%s state=%s why=%s" % [roundi(world.time), ally.downed, ev.state, ev._wait_reason()])
		if ev.state != "idle":
			break
		await get_tree().create_timer(0.05, true, false, true).timeout
	print("FINALEDOWN end ally_down=%s state=%s finale=%s" % [ally.downed, ev.state, ev.finale])
	get_tree().quit()





func _morroc_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	var p: = world.player
	world.menus.auto_pick = true

	get_tree().process_frame.connect( func():
		if is_instance_valid(p):
			p.hp = p.max_hp)
	world.time = 200.0
	for i in 40:
		var a: = TAU * i / 40.0
		world.spawn_enemy("poring" if i % 2 == 0 else "lunatic", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(6.0, 20.0), true)
	var ev: MorrocEvent = world.morroc
	var spot: = ev._find_arena()
	print("MORROC spot=", spot)
	if spot.is_empty():
		get_tree().quit()
		return
	ev._begin_omen(spot[0], spot[1])
	var snap: = func(name: String) -> void :
		p.hp = p.max_hp
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])

	var until: = func(cond: Callable) -> void :
		for i in 2000:
			if cond.call():
				return
			await get_tree().process_frame
	await until.call( func(): return ev._omen < 19.4)
	await snap.call("omen_start")
	await until.call( func(): return ev._omen < 9.0)
	await snap.call("omen_dark")
	await until.call( func(): return ev._omen < 1.5)
	await snap.call("omen_impact")
	await until.call( func(): return ev.state == "fall" and ev._fall < 0.4)
	await snap.call("fall")
	await until.call( func(): return ev.state == "fight")
	await get_tree().create_timer(0.3, true, false, true).timeout
	await snap.call("landed")
	await get_tree().create_timer(2.0, true, false, true).timeout
	await snap.call("fight")
	ev._arena.visible = false
	await snap.call("fight_noarena")
	ev._arena.visible = true
	for a in ev.boss.get_children():
		if a is MvpAura:
			a.visible = false
	await snap.call("fight_noaura")
	print("MORROC state=%s boss=%s hp=%d enemies=%d" % [ev.state, ev.boss != null, ev.boss.max_hp if ev.boss != null else 0, world.enemies.size()])
	for ab in GameData.MORROC.abilities:
		if ev.state != "fight":
			break
		ev._cast = {}
		ev._start(ab)
		await get_tree().create_timer(0.7, true, false, true).timeout
		await snap.call("ab_" + str(ab.id))
		await get_tree().create_timer(2.6, true, false, true).timeout

	ev.boss.hp = ev.boss.max_hp * 0.6
	await get_tree().create_timer(2.0, true, false, true).timeout
	p.hp = p.max_hp
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/incarnations.png" % dir)
	for e in world.enemies.duplicate():
		if e.id.begins_with("morroc_incarnation"):
			world.damage_enemy(e, e.max_hp * 10.0)
	await get_tree().create_timer(1.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/stunned.png" % dir)
	ev._judge_in = false
	ev._start(GameData.MORROC.abilities[2])
	await get_tree().create_timer(1.0, true, false, true).timeout
	p.hp = p.max_hp
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/ab_embrace.png" % dir)
	await get_tree().create_timer(2.5, true, false, true).timeout
	world.damage_enemy(ev.boss, ev.boss.max_hp * 10.0)
	await get_tree().create_timer(2.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/won.png" % dir)
	print("MORROC end state=%s time=%.1f won=%s" % [ev.state, world.time, ev.stats.won])
	get_tree().quit()




func _guns_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	for g in ["m", "f"]:
		for job in [false, true]:
			var look: Dictionary = Save.look("gunslinger").duplicate()
			look["gender"] = g
			Save.data.looks["gunslinger"] = look
			world.start_run("gunslinger")
			world.menus.close()
			get_tree().paused = false
			var p: = world.player
			if job:
				p.job_change(0)
			for gun in ["six_shooter", "rifle", "single_shotgun", "avenger_gatling", "destroyer"]:
				p.equipment.slots.weapon = Equipment.make(gun, 0)
				p.recompute()

				p.coins = 8
				for e in world.enemies.duplicate():
					world.banish_enemy(e)
				world.menus.auto_pick = true
				var dummy: = world.spawn_enemy("poring", p.position + Vector3(4, 0, 1.5), true)
				dummy.max_hp = 1000000000.0
				dummy.hp = 1000000000.0
				dummy.speed = 0.0
				await get_tree().create_timer(0.4, true, false, true).timeout

				var shot: = int(p.weapon_view()[2])
				for i in 300:
					if p.visual.base_action == shot and p.visual._frame >= 2:
						break
					await get_tree().process_frame
				await RenderingServer.frame_post_draw
				var img: = get_viewport().get_texture().get_image()
				var c: = img.get_size() / 2
				img.get_region(Rect2i(c.x - 160, c.y - 150, 320, 230)).save_png("%s/%s_%s_%s.png" % [dir, g, "rebellion" if job else "gs", gun])
	get_tree().quit()






func _camturn_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	Save.set_setting("camera_turn", true)
	world.start_run("swordsman")
	world.menus.close()
	world.menus.auto_pick = true
	get_tree().paused = false
	var p: = world.player
	get_tree().process_frame.connect( func():
		if is_instance_valid(p):
			p.hp = p.max_hp)
	for i in 10:
		var a: = TAU * i / 10.0
		var e: = world.spawn_enemy("poring" if i % 2 == 0 else "willow", p.position + Vector3(cos(a), 0, sin(a)) * 6.0, true)
		e.speed = 0.0
	for deg in [0, 90, 180, -135]:
		world.set_view_yaw(deg_to_rad(deg))
		Input.action_press("move_up")
		await get_tree().create_timer(0.8, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/yaw_%d_up.png" % [dir, deg])
		Input.action_release("move_up")
		Input.action_press("move_right")
		await get_tree().create_timer(0.6, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/yaw_%d_right.png" % [dir, deg])
		Input.action_release("move_right")
		print("CAMTURN yaw=%d hero_dir=%d shown=%d" % [deg, p.visual.dir, p.visual.shown_dir()])

	var spr: = RoAssets.sprite(["cursors"])
	if spr != null:
		for a in [0, 1, 2, 4, 5, 7, 9]:
			spr.compose_image(a, 0).save_png("%s/cursor_%d.png" % [dir, a])

	var cur: RoCursor = world.get_node("RoCursor")
	var e: Enemy = world.enemies[0]
	world._drop_chest(p.position + Vector3(2.5, 0, 2.5), 1, 0)
	for t in [["monster", e.position + RoVisual.world_lift() + World.view_up() * e.visual.height() * 0.5], 
			["chest", p.position + Vector3(2.5, 0, 2.5)], ["ground", p.position + Vector3(-3.0, 0, -4.0)]]:
		get_viewport().warp_mouse(world.camera.unproject_position(t[1]))
		await get_tree().create_timer(0.3, true, false, true).timeout
		print("CAMTURN over %s cursor=%d hot0=%s gui=%s paused=%s mouse=%s ground=%s" % [t[0], cur.mode, cur._frames_of(0)[0][1], 
			get_viewport().gui_get_hovered_control(), get_tree().paused, get_viewport().get_mouse_position(), world.mouse_walk._ground_under_mouse()])
	get_tree().quit()






func _gems_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("sound_log", true)
	world.start_run("swordsman")
	world.menus.close()
	world.menus.auto_pick = true
	get_tree().paused = false
	var p: = world.player
	p.magnet = 0.1
	var values: = [1, 10, 40, 100]
	for i in 24:
		var a: = TAU * i / 24.0
		world._drop_xp(p.position + Vector3(cos(a), 0, sin(a)) * (3.0 + (i % 3)), values[i % 4])
	for k in 4:
		await get_tree().create_timer(0.6, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/lying_%d.png" % [dir, k])
	print("GEMS drop big")
	world._drop_xp(p.position + Vector3(1.5, 0, 0), 120)
	await get_tree().create_timer(0.5, true, false, true).timeout
	p.magnet = 30.0
	for k in 3:
		await get_tree().create_timer(0.12, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/flying_%d.png" % [dir, k])
	await get_tree().create_timer(1.5, true, false, true).timeout
	print("GEMS left=%d level=%d" % [world.pickups.filter( func(q): return q.kind == "xp").size(), p.level])
	get_tree().quit()




func _pose_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	GameData.set_meta("no_spawn", true)
	await get_tree().create_timer(1.0, true, false, true).timeout
	for job in [["acolyte", -1, false], ["acolyte", 1, false], ["acolyte", 1, true]]:
		if job[2]:
			Save.data.rebirths["acolyte"] = 1
		world.set_stage("prontera")
		world.start_run(job[0])
		await get_tree().create_timer(0.4, true, false, true).timeout
		var p: Player = world.player
		if int(job[1]) >= 0:
			p.job_change(int(job[1]))
		world._cam_distance = 12.0
		p.visual.face(Vector3(1, 0, 1))
		for act in [5, 10, 11, 12]:
			var n: = p.visual.action_length(act)
			print("POSE %s/%d act=%d len=%.2f" % [job[0], job[1], act, n])
			for k in 4:
				p.visual.play(act, false, true)
				p._attack_anim = 99.0
				p.visual.speed_scale = 1.0
				await get_tree().create_timer(n * k / 4.0 + 0.01, true, false, true).timeout
				p.visual.speed_scale = 0.0
				await get_tree().create_timer(0.15, true, false, true).timeout
				await RenderingServer.frame_post_draw
				var img: = get_viewport().get_texture().get_image()
				var sp: = world.camera.unproject_position(p.position + Vector3(0, 0.8, 0))
				var c: = Vector2i(clampi(int(sp.x), 160, img.get_width() - 160), clampi(int(sp.y), 160, img.get_height() - 160))
				print("POS ", p.position, " sp=", sp, " vis=", p.visual.visible)
				img.get_region(Rect2i(c.x - 150, c.y - 150, 300, 300)).save_png("%s/%s%d_%s_a%02d_%d.png" % [dir, job[0], job[1], "r" if job[2] else "", act, k])
		world.abandon_run()
		get_tree().paused = false
		await get_tree().create_timer(0.4, true, false, true).timeout
	get_tree().quit()





func _switch_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	GameData.set_meta("no_spawn", true)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var cases: = [["thief", 0, "back_stab"], ["ninja", 0, "shadow_slash"], ["acolyte", 1, "asura_strike"], ["gunslinger", 0, "heat_barrel"]]
	for c in cases:
		world.set_stage("prontera")
		world.start_run(c[0])
		world.menus.close()
		get_tree().paused = false
		await get_tree().create_timer(0.3, true, false, true).timeout
		var p: Player = world.player
		p.level = 30
		p.job_change(int(c[1]))
		p.skills.clear()
		p.add_skill(c[2])
		if c[2] == "asura_strike":
			p.add_skill("call_spirits")
			p.add_skill("steel_body")
		p.recompute()
		p.spheres = p.sphere_max
		p.max_hp = 99999.0
		p.hp = p.max_hp
		world.hud.bind(world)
		world._cam_distance = 26.0
		for i in 14:
			var at: = p.position + Vector3(2.0 + (i % 7) * 1.3, 0, -2.0 + int(i / 7) * 4.0)
			var e: = world.spawn_enemy("poring", at, true)
			if e != null:
				e.speed = 0.0
				e.max_hp = 999999.0
				e.hp = e.max_hp
		await get_tree().create_timer(0.3, true, false, true).timeout
		p._last_stick = Vector2(1, 0)
		var before: = p.position
		if c[2] == "heat_barrel":
			world.skill_switch("heat_barrel")
			await get_tree().create_timer(1.2, true, false, true).timeout
		else:
			Skills.cast(world, p, c[2], 5)
			await get_tree().create_timer(0.2, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, c[2]])
		await get_tree().create_timer(0.6, true, false, true).timeout
		print("SWITCH %s moved=%.1f powers=%s f=%s" % [c[2], p.position.distance_to(before), p.powers.keys(), p.f_skill()])
		if c[2] == "asura_strike":
			world.skill_switch("steel_body")
			print("SWITCH steel powers=%s spheres=%d" % [p.powers.keys(), p.spheres])
		world.abandon_run()
		get_tree().paused = false
		await get_tree().create_timer(0.3, true, false, true).timeout
	get_tree().quit()




func _togglepop_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("taekwon")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.3, true, false, true).timeout
	world._cam_distance = 24.0
	for on in [true, false, true]:
		world.toggle_pop(world.player, "flying_kick", on)
		await get_tree().create_timer(0.3, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/pop_%s_%d.png" % [dir, "on" if on else "off", Time.get_ticks_msec()])
		await get_tree().create_timer(1.2, true, false, true).timeout
	world.player.add_skill("flying_kick")
	world.menus.show_onboarding()
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/onboarding.png" % dir)
	get_tree().quit()





func _snmult_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.data["sn_build"] = {"skills": ["gatling_fever", "improve_concentration", "signum_crucis", "tornado_kick", "increase_agi", "mirror_image"], 
		"passives": ["vultures_eye", "peaceful_break", "chain_action", "divine_judgment", "cicada_skin_shed"]}
	print("SNMULT old set -> ", Save.sn_build())
	print("SNMULT def passives ", GameData.sn_def(Save.sn_build()).passives)
	world.menus._run_class = "super_novice"
	world.menus._sn_tab = "passives"
	world.menus.show_sn_build( func(): pass)
	world.menus._sn_toggle("double_attack", true)
	print("SNMULT after a third -> ", Save.sn_build())
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/snmult.png" % dir)
	for i in 4:
		var r: Dictionary = world.menus._sn_random()
		print("SNMULT random mults=", GameData.sn_mult_count(r.skills + r.passives))
	get_tree().quit()







func _pickfix_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	var evo: = {"kind": "evolve", "id": "blitz_beat", "to": "blitz_beat_x", "level": 10, "rarity": 0}
	var rare: = {"kind": "stat", "id": "luk", "level": 3, "rarity": 2}
	print("PICKFIX order: ", AutoPick.choose([rare, evo], ["luk", "blitz_beat"]).kind, " none: ", AutoPick.choose([rare, evo]).kind)
	world.start_run("archer")
	world.menus.close()
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.job_change(0)
	p.skills["blitz_beat"] = {"level": 5, "cd": 0.0}
	p.skills["steel_crow"] = {"level": 1, "cd": 0.0}
	p.stats["luk"] = 60
	p.recompute()
	var order: Array = ["luk", "agi", "dex", "str", "vit", "int", "falcon_assault", "steel_crow", "blitz_beat"]
	var offered: = 0
	var taken: = 0
	for i in 200:
		var choices: = p.build_choices()
		if choices.any( func(c): return c.kind == "evolve"):
			offered += 1
			if AutoPick.choose(choices, order).kind == "evolve":
				taken += 1
	print("PICKFIX blitz evolve offered=%d taken=%d" % [offered, taken])

	var fresh: = ""
	for id in p.skill_pool():
		if not p.skills.has(id) and not Player.is_passive(id):
			fresh = id
	while p.count_skills(false) < p.max_skills():
		var add: = ""
		for id in p.skill_pool():
			if not p.skills.has(id) and id != fresh and not Player.is_passive(id):
				add = id
		if add == "":
			break
		p.add_skill(add)
	var before: = p.count_skills(false)
	p.apply_choice({"kind": "skill", "id": fresh, "level": 1, "from": 0, "rarity": 0}, world)
	print("PICKFIX slots full %d/%d, stale new skill %s -> %d/%d" % [before, p.max_skills(), fresh, p.count_skills(false), p.max_skills()])

	Save.set_sn_build({"skills": ["signum_crucis", "bash", "fire_bolt"], "passives": ["double_attack", "owls_eye"]})
	world._xp_batch = 999999
	world.start_run("super_novice")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	p = world.player
	print("PICKFIX new run level=%d pending=%d (1 / 0)" % [p.level, p.pending_levels])
	p.profile["plagiarism_any"] = ["meltdown"]
	p.skills["signum_crucis"] = {"level": 5, "cd": 0.0}
	p.skills["double_attack"] = {"level": 1, "cd": 0.0}
	p.skills["bash"] = {"level": 3, "cd": 0.0}
	var melt: = p._choice_pool().any( func(o): return str(o.id) == "meltdown")
	print("PICKFIX sn pool=%s meltdown offered=%s hypno(bash)=%s hypno(signum)=%s" % [p.skill_pool(), melt, 
		world.altars.hypno_offer("bash", p).has("meltdown"), world.altars.hypno_offer("signum_crucis", p).has("meltdown")])
	get_tree().quit()





func _shadowkill_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.stage_id = "anthell"
	world.danger = 26
	world.start_run("acolyte")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.player.max_hp = 1000000000.0
	world.player.hp = 1000000000.0
	world.hell_late._shadow_spawn("maya")
	var e: Enemy = world.hell_late._shadows.back() if not world.hell_late._shadows.is_empty() else null
	print("SHADOW spawned=%s" % (e != null))
	if e == null:
		get_tree().quit()
		return
	e.position = world.player.position + Vector3(3, 0, 0)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.damage_by = world.player
	world.damage_tag = "test"
	world.menus.auto_pick = true
	world.damage_enemy(e, e.max_hp * 10.0, Vector3.ZERO, "skill", "neutral", "test")
	print("SHADOW dead=%s hp=%.0f paused=%s" % [e.dead, e.hp, get_tree().paused])
	for t in [0.5, 1.5, 3.0]:
		await get_tree().create_timer(t, true, false, true).timeout
		var alive: = is_instance_valid(e)
		print("SHADOW +%.1fs valid=%s in_tree=%s done=%s alpha=%s action=%s" % [t, alive, alive and e.is_inside_tree(), 
			(e.visual as RoVisual)._done if alive and e.visual is RoVisual else "-", (e.visual as RoVisual).sprite.modulate.a if alive and e.visual is RoVisual else "-", 
			(e.visual as RoVisual).base_action if alive and e.visual is RoVisual else "-"])
		if alive and e.visual is RoVisual:
			var v: RoVisual = e.visual
			var act: = v.base_action * RoSprite.DIRS + v._shown
			print("SHADOW   frame=%d count=%d delay=%.3f speed=%.2f processing=%s paused=%s menu=%s" % [v._frame, v.ro.frame_count(act), v.ro.frame_delay(act), v.speed_scale, v.is_processing(), get_tree().paused, world.menus.mode()])

	world.hell_late._shadow_spawn("maya")
	var s2: Enemy = world.hell_late._shadows.back()
	world.raid.open_portal("maya")
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("SHADOW at portal: gone=%s shadows=%d" % [ not is_instance_valid(s2) or s2.dead, world.hell_late._shadows.size()])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/shadow_after.png" % dir)
	get_tree().quit()




func _kafrapick_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.set_setting("kafra", "npc_kafra9")
	world.menus.show_kafra_pick()
	await get_tree().create_timer(1.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/pick.png" % dir)

	world.menus._kafra_prev = "npc_kafra9"
	Save.set_setting("kafra", "npc_kafra_goth")
	world.menus.show_kafra_talk()
	await get_tree().create_timer(1.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/arrive.png" % dir)
	Save.set_upgrade_level("kafra_walk", 2)
	GameData.set_meta("kafra_walk_test", true)
	world.menus.close()
	world.start_run("mage")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	var kw = world.kafra_walk
	kw._next = 0.05
	await get_tree().create_timer(0.5, true, false, true).timeout
	(kw.kafra.node as Node).queue_free()

	kw.kafra.opts = ["emperium", "mvp_half", "ymir", "sweep"]
	kw.kafra.look = "npc_kafra_goth"
	kw.kafra["sister_before"] = true
	world.menus.show_kafra_walk(kw.kafra.opts)
	await get_tree().create_timer(1.4, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/walk5.png" % dir)
	Save.set_upgrade_level("kafra_walk", 0)
	Save.set_setting("kafra", "npc_kafra")
	get_tree().quit()






func _lkpassives_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.8, true, false, true).timeout
	var p: Player = world.player
	p.job_change(0)
	p.max_hp = 1000000.0
	p.hp = p.max_hp
	var lk = Player.LORD_KNIGHT
	var learn: = func(id: String) -> void :
		for i in 5:
			p.add_skill(id)
	var dummy: = func() -> Enemy:
		var e: = world.spawn_enemy("poring", p.position + Vector3(1.2, 0, 0), true)
		e.max_hp = 1e+15
		e.hp = e.max_hp
		e.hold = 999.0
		return e

	p.equipment.slots.weapon = Equipment.make("two_handed_sword", 0)
	learn.call("two_hand_mastery")
	learn.call("parrying")
	p.recompute()
	print("LKP job=%s th_share=%.2f th_parry=%.2f parry=%.2f" % [p.job_line_id(), float(p.effects.get("th_share", 0.0)), float(p.effects.get("th_parry", 0.0)), float(p.effects.get("parry", 0.0))])
	var e: Enemy = dummy.call()
	var plain: = 0.0
	var extra: = 0.0
	for i in 200:
		var h0: = e.hp
		world.damage_tag = "basic"
		world.damage_by = p
		world.damage_enemy(e, p.basic_atk(), Vector3.ZERO, "basic", p.basic_element())
		plain += h0 - e.hp
		var h1: = e.hp
		p.set_meta("lk_th_parry_at", 1000000000.0)
		lk.two_hand_swing(world, p, e, 1.0)
		extra += h1 - e.hp
	print("LKP extra hit share=%.3f (want 0.70)" % (extra / plain))
	p.remove_meta("lk_th_parry_at")
	var n0: = int(p.get_meta("lk_parry_n", 0))
	for i in 300:
		lk.two_hand_swing(world, p, e, 1.0)
	print("LKP parries in one instant=%d (cap 1)" % (int(p.get_meta("lk_parry_n", 0)) - n0))
	var c0: = world.clock
	n0 = int(p.get_meta("lk_parry_n", 0))
	for i in 400:
		world.clock += 0.05
		lk.two_hand_swing(world, p, e, 1.0)
	print("LKP parries over %.0f s at 20 swings/s=%d (cap %d)" % [world.clock - c0, int(p.get_meta("lk_parry_n", 0)) - n0, int((world.clock - c0) / GameData.TH_PARRY_GAP)])
	p.equipment.slots.weapon = Equipment.make("pike", 0)
	p.recompute()
	print("LKP with a spear th_share=%.2f (want 0)" % float(p.effects.get("th_share", 0.0)))

	learn.call("lk_berserk")
	p.recompute()
	print("LKP berserk with a spear aspd=%.2f (want 0)" % float(p.effects.get("berserk_aspd", 0.0)))
	p.equipment.slots.weapon = Equipment.make("two_handed_sword", 0)
	p.recompute()
	for f in [1.0, 0.75, 0.5, 0.3]:
		p.hp = p.max_hp * f
		print("LKP berserk hp=%d%% k=%.2f aspd=+%.3f dmg=+%.3f" % [roundi(f * 100.0), lk.berserk_k(p), lk.berserk_aspd(p), float(p.effects.get("berserk_dmg", 0.0)) * lk.berserk_k(p)])
	p.hp = p.max_hp
	var a_full: = p.aspd()
	p.hp = p.max_hp * 0.5
	print("LKP berserk aspd full=%.1f half=%.1f" % [a_full, p.aspd()])
	await get_tree().create_timer(0.3, true, false, true).timeout
	p.hp = p.max_hp
	print("LKP berserk conds running=%s training=%s town=%s near=%s downed=%s" % [world.running, world.training, world.town != null, world.any_enemy_near(p.position, GameData.BERSERK_RANGE), p.downed])
	for i in 40:
		lk.berserk_tick(world, p, 0.5)
	print("LKP berserk drain 20 s near a monster: hp=%.1f%% (floor 50)" % (p.hp / p.max_hp * 100.0))
	world.banish_enemy(e)
	await get_tree().create_timer(0.3, true, false, true).timeout
	p.hp = p.max_hp
	var lone: = not world.any_enemy_near(p.position, GameData.BERSERK_RANGE)
	for i in 10:
		lk.berserk_tick(world, p, 0.5)
	print("LKP berserk with no monster near (%s): hp=%.1f%%" % [lone, p.hp / p.max_hp * 100.0])

	p.equipment.slots.weapon = Equipment.make("pike", 0)
	p.recompute()
	print("LKP bleed_dmg before Spear Mastery=%.2f" % float(p.effects.get("bleed_dmg", 0.0)))
	learn.call("spear_mastery")
	p.recompute()
	print("LKP spear stack=%.2f bleed=%.2f bleed_dmg=%.2f" % [float(p.effects.get("spear_stack", 0.0)), float(p.effects.get("spear_bleed", 0.0)), float(p.effects.get("bleed_dmg", 0.0))])
	for i in 7:
		lk.spear_cast(world, p)
	print("LKP spear stacks after 7 casts=%d mult charge=%.2f bash=%.2f" % [lk.spear_stacks(world, p), lk.spear_mult(world, p, "charge_attack"), lk.spear_mult(world, p, "bash")])
	world.clock += GameData.SPEAR_STACK_TIME + 0.1
	print("LKP spear stacks after %.0f s=%d" % [GameData.SPEAR_STACK_TIME, lk.spear_stacks(world, p)])
	var e2: Enemy = dummy.call()
	var cuts: = 0
	for i in 1000:
		e2.blood_stacks = 0
		e2.blood = 0.0
		world.dots.on_hit(world, p, e2, 100.0, "skill", "charge_attack")
		if e2.blood_stacks > 0:
			cuts += 1
	print("LKP charge_attack bleeds %d / 1000 (want ~%d)" % [cuts, roundi(minf(1.0, float(GameData.SKILLS.charge_attack.get("bleed_chance", 0.0)) + float(p.effects.spear_bleed)) * 1000.0)])
	get_tree().quit()




func _pecoride_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	for path in [0, 1]:
		world.start_run("swordsman")
		world.menus.close()
		get_tree().paused = false
		await get_tree().create_timer(0.8, true, false, true).timeout
		var p: Player = world.player
		p.job_change(path)
		p.recompute()
		var a0: = p.aspd_bonus
		var d0: = p.armor
		p.add_skill("peco_riding")
		for i in 4:
			p.add_skill("peco_riding")
		p.recompute()
		print("PECO job=%s lv=%d aspd +%.2f armor +%.2f mounted=%s card=%s" % [p.job_line_id(), int(p.skills.peco_riding.level), p.aspd_bonus - a0, p.armor - d0, 
			not p.mount().is_empty(), world.menus._skill_diff("peco_riding", 5, 4).replace("""
""", " | ")])

		p.skills["cavalier_mastery"] = {"level": 5}
		var snap = RunSave.hero_snapshot(world, p)
		RunSave.apply_hero(world, snap, p, false)
		print("PECO saved build cavalier=%s" % p.skills.has("cavalier_mastery"))
		await get_tree().create_timer(0.5, true, false, true).timeout
	get_tree().quit()




func _statrows_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("mage")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	p.base_stats["int"] = 60
	p.base_stats["str"] = 10
	p.altar_mods["skill_dmg"] = 1.4
	p.recompute()
	for r in world.menus.stat_rows(p):
		if str(r[0]) in [tr("Daño físico (FUE)"), tr("Daño mágico (INT)"), tr("Daño de habilidades"), tr("Daño")]:
			print("STATROWS %s = %s" % [r[0], r[1]])
	print("STATROWS mult str=%.3f int=%.3f amp=%.3f base=%.3f" % [p.skill_mult_str, p.skill_mult_int, p._skill_amp, p._skill_base])
	world.menus.show_equipment()
	await get_tree().create_timer(1.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/stats.png" % dir)
	get_tree().quit()





func _crashnote_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	GameData.set_meta("crash_test", true)
	var cr = load("res://scripts/core/crash_report.gd")

	var ev: = []
	OS.execute("wevtutil.exe", ["qe", "Application", "/q:*[System[Provider[@Name='Application Error']]]", "/c:12", "/rd:true", "/f:xml"], ev)
	var exe: = "MidgardSurvivors.exe"
	var at: = 0.0
	var one: = RegEx.create_from_string("SystemTime=['\"](\\d{4}-\\d\\d-\\d\\dT\\d\\d:\\d\\d:\\d\\d)[\\s\\S]*?<Data[^>]*>([^<]*)</Data>").search(str(ev[0]) if not ev.is_empty() else "")
	if one != null:
		at = Time.get_unix_time_from_datetime_string(one.get_string(1)) - 20.0
		exe = one.get_string(2)
	print("CRASHNOTE log: %s at %d" % [exe, at])
	await get_tree().create_timer(2.0, true, false, true).timeout
	var f: = FileAccess.open(cr.FILE, FileAccess.WRITE)
	f.store_string(JSON.stringify({"pid": 1, "exe": "MidgardSurvivors.exe", "at": Time.get_unix_time_from_system() - 60.0, "v": "0.2.12", "lv": 300}))
	f.close()
	world.crash.queue_free()
	var c = cr.new()
	c.world = world
	world.crash = c
	world.add_child(c)
	print("CRASHNOTE prev=%s note written=%s pid=%s" % [c.prev.get("lv", 0), FileAccess.file_exists(cr.FILE), int(cr._read().get("pid", 0)) == OS.get_process_id()])
	Save.data.settings.erase("share_crashes")
	c.at_login(world.menus)
	await get_tree().create_timer(1.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/1_notice.png" % dir)
	print("CRASHNOTE before the answer sent=%s" % GameData.has_meta("crash_sent"))
	c.prev["at"] = at
	c.prev["exe"] = exe
	c.choose(true)
	await get_tree().create_timer(2.5, true, false, true).timeout
	print("CRASHNOTE after yes: %s  setting=%s" % [JSON.stringify(GameData.get_meta("crash_sent", {})), Save.setting("share_crashes", null)])
	GameData.remove_meta("crash_sent")
	c.prev = {"lv": 2}
	c._sent = false
	Save.set_setting("share_crashes", false)
	c.at_login(world.menus)
	print("CRASHNOTE with no: sent=%s" % GameData.has_meta("crash_sent"))
	world.start_run("mage")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.5, true, false, true).timeout
	var t: = Time.get_ticks_usec()
	c._write()
	print("CRASHNOTE write=%d us note=%s" % [Time.get_ticks_usec() - t, FileAccess.get_file_as_string(cr.FILE)])
	c.free()
	print("CRASHNOTE after the exit: left=%s" % FileAccess.file_exists(cr.FILE))
	get_tree().quit()





func _simplemap_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var was = Save.setting("simple_map", false)
	Save.set_setting("simple_map", true)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(2.0, true, false, true).timeout

	world.map.set_simple(true)
	var grid = world.map.get_node_or_null("Grid")
	print("SIMPLEMAP map=%s grid=%s pieces=%d scene=%s fps=%d" % [world.map.map_name, grid != null, grid.get_child_count() if grid != null else 0, 
		world.map.get_node_or_null("Scene") != null, Engine.get_frames_per_second()])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/1_run_grid.png" % dir)
	Save.set_setting("simple_map", false)
	var t0: = Time.get_ticks_msec()
	world.map.set_simple(false)
	print("SIMPLEMAP off in %d ms scene=%s grid_visible=%s" % [Time.get_ticks_msec() - t0, world.map.get_node_or_null("Scene") != null, (world.map.get_node("Grid") as Node3D).visible])
	await get_tree().create_timer(1.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/2_run_model.png" % dir)
	Save.set_setting("simple_map", true)
	world.map.set_simple(true)
	print("SIMPLEMAP on again scene_visible=%s grid_visible=%s" % [(world.map.get_node("Scene") as Node3D).visible, (world.map.get_node("Grid") as Node3D).visible])

	var was_dark = Save.setting("simple_map_dark", false)
	Save.set_setting("simple_map_dark", true)
	world.map.set_simple(true)
	print("SIMPLEMAP dark grids=%d dark=%s" % [world.map.find_children("Grid", "Node3D", false, false).size(), world.map._grid_dark])
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/2b_run_dark.png" % dir)
	Save.set_setting("simple_map_dark", was_dark)
	world.map.set_simple(true)


	var was_where = Save.setting("simple_map_where", "field")
	var was_key = Save.setting("key_simple_map", KEY_K)
	Save.set_setting("key_simple_map", KEY_K)
	world.menus.show_pause()
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/4_pause_quick.png" % dir)
	var press: = func(code: Key):
		var ev: = InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = true
		Input.parse_input_event(ev)
		var up: = ev.duplicate() as InputEventKey
		up.pressed = false
		Input.parse_input_event(up)
	press.call(KEY_K)
	await get_tree().create_timer(0.3, true, false, true).timeout
	print("SIMPLEMAP key in pause: on=%s grid_visible=%s pick=%d" % [RoMap.simple_on(), (world.map.get_node("Grid") as Node3D).visible, 
		world.menus._simple_pick.selected if is_instance_valid(world.menus._simple_pick) else -1])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/5_pause_key_off.png" % dir)
	world.menus.close()
	get_tree().paused = false
	press.call(KEY_K)
	await get_tree().create_timer(0.3, true, false, true).timeout
	print("SIMPLEMAP key in run: on=%s grid_visible=%s" % [RoMap.simple_on(), (world.map.get_node("Grid") as Node3D).visible])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/6_run_key_on_toast.png" % dir)

	world.menus.show_options("controls")
	await get_tree().create_timer(0.4, true, false, true).timeout
	world.menus._rebind_action = "toggle_simple_map"
	press.call(KEY_J)
	await get_tree().create_timer(0.2, true, false, true).timeout
	print("SIMPLEMAP rebound key=%d (J=%d) label=%s on=%s" % [GameData.action_key("toggle_simple_map"), KEY_J, 
		GameData.key_label(GameData.action_key("toggle_simple_map")), RoMap.simple_on()])


	world.menus.show_options("controls")
	await get_tree().create_timer(0.4, true, false, true).timeout
	for b in world.menus._options.find_children("*", "Button", true, false):
		if (b as Button).text == GameData.key_label(KEY_J):
			(b as Button).pressed.emit()
			break
	press.call(KEY_F)
	await get_tree().create_timer(0.2, true, false, true).timeout
	print("SIMPLEMAP taken F: key=%d (J=%d) still_waiting=%s taken=%d" % [GameData.action_key("toggle_simple_map"), KEY_J, 
		world.menus._rebind_action != "", world.menus._rebind_taken])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/7b_controls_taken.png" % dir)
	world.menus.show_options("sound")
	press.call(KEY_L)
	await get_tree().create_timer(0.2, true, false, true).timeout
	print("SIMPLEMAP tab change: waiting=%s key=%d (J=%d)" % [world.menus._rebind_action != "", GameData.action_key("toggle_simple_map"), KEY_J])
	world.menus.show_options("controls")
	await get_tree().create_timer(0.4, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/7_controls_rebound.png" % dir)
	world.menus.close_options()
	get_tree().paused = false
	press.call(KEY_K)
	await get_tree().create_timer(0.2, true, false, true).timeout
	var after_k: = RoMap.simple_on()
	press.call(KEY_J)
	await get_tree().create_timer(0.2, true, false, true).timeout
	print("SIMPLEMAP after K on=%s, after J on=%s" % [after_k, RoMap.simple_on()])
	Save.set_setting("key_simple_map", was_key)

	Save.set_setting("simple_map", true)
	Save.set_setting("simple_map_where", "field")
	world.enter_town("swordsman")
	await get_tree().create_timer(3.0, true, false, true).timeout
	world.menus.close()
	await get_tree().create_timer(1.0, true, false, true).timeout
	var g = world.map.get_node_or_null("Grid")
	print("SIMPLEMAP field-only town=%s town_flag=%s grid_shown=%s scene=%s" % [world.map.map_name, world.map.town, 
		g != null and (g as Node3D).visible, world.map.get_node_or_null("Scene") != null])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/3_town_field_only.png" % dir)

	Save.set_setting("simple_map_where", "all")
	world.map.set_simple(world.map.simple_here())
	g = world.map.get_node_or_null("Grid")
	print("SIMPLEMAP everywhere town grid_shown=%s" % [g != null and (g as Node3D).visible])
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/3b_town_grid.png" % dir)
	Save.set_setting("simple_map_where", was_where)
	Save.set_setting("simple_map", was)
	get_tree().quit()






func _zonemerge_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("acolyte")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	world.set_process(false)
	p.set_process(false)
	p.crit = 0.0
	for e in world.enemies.duplicate():
		world.banish_enemy(e)
	var vanil: = {"name": "Vanilmirth", "shape": "square", "tick": 0.5, "element": "wind", "color": Color.WHITE, "fx": "lightning", "fx_size": 0.35}
	for kind in ["magnus_exorcismus_x", "sanctuary_x", "volcano_x", "grand_cross_x", "quagmire_x", "demonstration_x", "acid_demonstration_x", 
			"venom_dust", "fire_wall_x", "puddle", "molten_metal", "gravity", "powder", "u_blood", "u_volcano", "lex"]:
		for mode in ["off", "on"]:
			if mode == "off":
				GameData.set_meta("zone_merge_off", true)
			else:
				GameData.remove_meta("zone_merge_off")
			world._zones.clear()
			world._fields.clear()
			world._sched.clear()
			world._zone_looks.clear()
			for e in world.enemies.duplicate():
				world.banish_enemy(e)
			await get_tree().process_frame
			p.max_hp = 1000000000.0
			p.hp = 1.0
			p.effects["u_volcano"] = 99.0
			var rng: = RandomNumberGenerator.new()
			rng.seed = 77
			var c: Vector3 = p.position
			var mobs: = []
			for i in 48:
				var at: = c + Vector3(rng.randfn(0.0, 2.2), 0, rng.randfn(0.0, 2.2))
				var e: = world.spawn_enemy("poring", at, true)
				e.position = at
				e.max_hp = 9.999999999999999e+29
				e.hp = e.max_hp
				e.set_process(false)
				mobs.append(e)
			world._rebuild_grid()
			world.meter.clear()
			seed(4242)
			var sk: Dictionary = GameData.SKILLS.get(kind, GameData.SKILLS.magnus_exorcismus_x)
			var peak: = 0
			var alive: = 0.0
			var us: = 0
			var n: = 0
			var us_max: = 0
			for step in 600:
				world.time += 1.0 / 30.0
				world.clock += 1.0 / 30.0
				if step < 360 and step % 6 == 0:
					world.damage_by = p
					world.damage_tag = kind
					var aim: Vector3 = mobs[rng.randi() % mobs.size()].position
					var d: = float(sk.get("duration", sk.get("cloud", 4.0)))
					match kind:
						"puddle":
							world.ground_zone(aim, vanil, 1.4, 30.0, 0.0, 2.5)
						"molten_metal":
							world.ground_zone(c, sk, 3.0, 100.0, 0.0, GameData.MOLTEN_TIME)
						"gravity":
							world.gravitation(p, aim, 3.0, 100.0, 3.0, GameData.SKILLS.gravitation_field)
						"powder":
							world.doram.catnip_powder(world, p, aim, 3.0, 1000.0, 0.1)
						"u_blood":
							load("res://scripts/core/uniques.gd")._blood_pool(world, p, aim)
						"u_volcano":
							load("res://scripts/core/uniques.gd")._eruption(world, p)
						"lex":
							for e in mobs:
								e.lex_until = world.time + 99.0
								e.lex_mult = 2.0
							world.ground_zone(aim, sk, 4.8, 100.0, 0.0, 4.5)
						_:
							var zs: = sk
							if sk.has("acid"):
								zs = sk.duplicate()
								zs["acid_now"] = float(sk.acid)
							world.ground_zone(c if sk.get("on_self", false) else aim, zs, float(sk.area), 100.0, 10.0 if kind.begins_with("sanct") else 0.0, d)
				for e in mobs:
					e.position = e.position
					e.knock = Vector3.ZERO
				var t0: = Time.get_ticks_usec()
				world._update_zones(1.0 / 30.0)
				world._run_sched(1.0 / 30.0)
				var took: = Time.get_ticks_usec() - t0
				us += took
				us_max = maxi(us_max, took)
				n += 1
				var live: int = world._zones.size() + world._fields.size()
				peak = maxi(peak, live)
				alive += live
				if step % 30 == 0:
					await get_tree().process_frame
			var sum: = 0.0
			var hits: = 0
			for r in world.meter_sorted():
				sum += float(r.dmg)
				hits += int(r.hits)
			var lost: = 0.0
			var acid: = 0.0
			var doses: = 0
			for e in mobs:
				if is_instance_valid(e):
					acid += e.acid_frail
					doses += e.poison_stacks
			print("ZONEMERGE %s %s peak=%d avg=%.1f update=%.0f us max=%d us dmg=%s hits=%d healed=%s acid=%.3f doses=%d" % [kind, mode, peak, alive / n, 
				float(us) / n, us_max, String.num(sum, 0), hits, String.num(p.hp - 1.0, 0), acid, doses])
	GameData.remove_meta("zone_merge_off")
	get_tree().quit()







func _ymirgift_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	Save.set_upgrade_level("kafra_walk", 1)
	world.menus.auto_pick = true
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	var kw = world.kafra_walk
	var raid: = world.raid
	print("YMIRGIFT desc=%s" % kw.opt_desc("ymir"))
	kw.pick("ymir")
	print("YMIRGIFT bought ymir=%.0f for=%s" % [kw.ymir, kw.ymir_for])

	var st: Dictionary = kw.save_state()
	kw.reset()
	kw.restore_state(st)
	print("YMIRGIFT resumed ymir=%.0f for=%s" % [kw.ymir, kw.ymir_for])
	raid.open_portal(str(world.stage.mvp))
	await get_tree().create_timer(0.3, true, false, true).timeout
	get_tree().paused = false
	world.menus.close()
	world.player.position = raid.portal_pos
	for i in 80:
		await get_tree().create_timer(0.5, true, false, true).timeout
		if raid.boss != null and raid.state == "fight":
			break
	await get_tree().create_timer(0.5, true, false, true).timeout
	if raid.boss == null:
		print("YMIRGIFT no boss state=%s" % raid.state)
		get_tree().quit()
		return
	var boss: Enemy = raid.boss
	boss.hold = 999.0
	var p: Player = world.player
	var hit: = func() -> float:
		boss.hp = boss.max_hp
		world.damage_by = p
		world.damage_tag = "test"
		world.damage_enemy(boss, 1000.0, Vector3.ZERO, "skill", "neutral", "test")
		return boss.max_hp - boss.hp

	var line: = func(tag: String) -> void :
		var gifted: float = hit.call()
		var gx: = raid.ymir_hero_mult()
		var gcd: = raid.ymir_hero_cd()
		var gift: float = raid.ymir_gift
		raid.ymir_gift = 0.0
		var plain: float = hit.call()
		var px: = raid.ymir_hero_mult()
		var pcd: = raid.ymir_hero_cd()
		raid.ymir_gift = gift
		var hud_line: = str(world.hud._boss_fury.text) if world.hud._boss_fury.visible else "(hidden)"
		print("YMIRGIFT %s t=%.1f gift=%.0f heart=%.1f hero_x=%.1f (no gift %.1f) cd_x=%.2f (no gift %.2f) mvp_x=%.2f hit_ratio=%.2f line=%s hud=%s" % [tag, 
			raid._fight_t, raid.ymir_gift, raid.ymir, gx, px, gcd, pcd, raid.ymir_mvp_mult(), gifted / maxf(1.0, plain), raid.ymir_text(), hud_line])
	print("YMIRGIFT fight mvp=%s ymir_at=%.0f left_for=%s" % [raid.mvp, raid.ymir_at, kw.ymir_for])
	line.call("start")

	raid._fight_t = maxf(raid._fight_t, raid.ymir_at)
	for i in 20:
		raid._tick_ymir(0.5)
	line.call("awake10s")
	for i in 100:
		raid._tick_ymir(0.5)
	line.call("awake60s")

	kw.ymir_for.clear()
	kw.ymir = 0.0
	var mvp_was = world.stage.get("mvp")
	world.stage = world.stage.duplicate()
	world.stage["mvp"] = "poring"
	var offered: = false
	for i in 40:
		if kw.offer().has("ymir"):
			offered = true
	world.stage["mvp"] = mvp_was
	var offered_ok: = false
	for i in 40:
		if kw.offer().has("ymir"):
			offered_ok = true
	print("YMIRGIFT offer no_arena=%s with_arena=%s" % [offered, offered_ok])
	Save.set_upgrade_level("kafra_walk", 0)
	get_tree().quit()






func _kafrastart_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	GameData.set_meta("kafra_walk_test", true)
	await get_tree().create_timer(1.5, true, false, true).timeout
	for lv in [5, 4]:
		Save.set_upgrade_level("kafra_walk", lv)
		world.start_run("merchant")
		world.menus.close()
		get_tree().paused = false
		var p: Player = world.player
		p.max_hp = 1000000000.0
		p.hp = p.max_hp
		var kw = world.kafra_walk
		var t0: float = world.clock
		while kw.kafra.is_empty() and world.clock - t0 < 9.0:
			await get_tree().create_timer(0.1, true, false, true).timeout
		print("KAFRASTART lv=%d up=%s at=%.1fs opts=%s dist=%.1f life=%.0f next=%.0f" % [lv, not kw.kafra.is_empty(), world.clock - t0, 
			kw.kafra.get("opts", []), (kw.kafra.get("pos", p.position) - p.position).length(), float(kw.kafra.get("life", 0.0)), kw._next])
		if lv == 5 and not kw.kafra.is_empty():
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/1_start.png" % dir)
			p.position = kw.kafra.pos + Vector3(1.0, 0, 0)
			world.snap_camera()
			await get_tree().create_timer(1.4, true, false, true).timeout
			print("KAFRASTART window=%s" % world.menus._mode)
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/2_window.png" % dir)
			get_tree().paused = false
			world.menus.close()
			kw.pick("star")
			await get_tree().create_timer(0.5, true, false, true).timeout
			print("KAFRASTART star=%s gone=%s" % [p.powers.has("kafra_star"), kw.kafra.is_empty()])

			kw._next = 0.05
			await get_tree().create_timer(0.5, true, false, true).timeout
			print("KAFRASTART second opts=%s life=%.0f" % [kw.kafra.get("opts", []), float(kw.kafra.get("life", 0.0))])
		world.abandon_run()
		await get_tree().create_timer(1.0, true, false, true).timeout
	Save.set_upgrade_level("kafra_walk", 0)
	get_tree().quit()








func _kafrawalk_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	Save.set_upgrade_level("kafra_walk", 5)
	GameData.set_meta("kafra_walk_test", true)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("mage")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	p.max_hp = 1000000000.0
	p.hp = p.max_hp
	var kw = world.kafra_walk
	kw._next = 0.05
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("KAFRAWALK up=%s look=%s opts=%s dist=%.1f" % [ not kw.kafra.is_empty(), kw.kafra.get("look", ""), kw.kafra.get("opts", []), 
		(kw.kafra.get("pos", p.position) - p.position).length()])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/1_away.png" % dir)
	p.position = kw.kafra.pos + Vector3(1.0, 0, 0)
	world.snap_camera()
	await get_tree().create_timer(1.4, true, false, true).timeout
	print("KAFRAWALK window=%s" % world.menus._mode)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/2_window.png" % dir)
	for id in GameData.KAFRA_WALK_OPTS:
		print("KAFRAWALK opt %s: %s" % [id, kw.opt_desc(id)])
	get_tree().paused = false
	world.menus.close()

	var e: = world.spawn_enemy("poring", p.position + Vector3(3, 0, 0), true)
	e.max_hp = 1000000000000.0
	e.hp = e.max_hp
	e.hold = 999.0
	var hit: = func() -> float:
		var h0: = e.hp
		world.damage_by = p
		world.damage_tag = "test"
		world.damage_enemy(e, 1000.0, Vector3.ZERO, "skill", "neutral", "test")
		return h0 - e.hp
	var plain: = 0.0
	for i in 20:
		plain += hit.call()
	kw.pick("emperium")
	var blessed: = 0.0
	for i in 20:
		blessed += hit.call()
	print("KAFRAWALK emperium power=%s ratio=%.2f kafra_gone=%s" % [p.powers.has("kafra_emperium"), blessed / plain, kw.kafra.is_empty()])
	world.banish_enemy(e)


	kw.pick("star")
	var xp0: = world.pickups.filter( func(q): return q.kind == "xp").size()
	var exp0: = p.xp_gained + p.xp
	var commons: = []
	for i in 6:
		var c: = world.spawn_enemy("poring", p.position + Vector3(cos(i), 0, sin(i)) * 0.6, true)
		commons.append(c)
	var elite: = world.spawn_enemy("poring", p.position + Vector3(0.5, 0, 0.3), true)
	elite.def = elite.def.duplicate()
	elite.def["elite"] = true
	elite.max_hp = 1000000000000.0
	elite.hp = elite.max_hp
	elite.hold = 999.0
	p.hp = p.max_hp
	var hp0: = p.hp
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/3_star.png" % dir)
	var dead: = commons.filter( func(c): return not is_instance_valid(c) or c.dead).size()
	var xp1: = world.pickups.filter( func(q): return q.kind == "xp").size()
	var exp1: = p.xp_gained + p.xp
	print("KAFRAWALK star dead=%d/6 xp_gems=+%d exp=+%.0f elite_hit=%s immortal=%s hp_kept=%s" % [dead, xp1 - xp0, exp1 - exp0, 
		elite.hp < elite.max_hp, p.is_immortal(), p.hp >= hp0])
	world.banish_enemy(elite)
	p.powers.erase("kafra_star")

	for i in 12:
		world.spawn_enemy("poring", p.position + Vector3(8 + i, 0, 4), true)
	var before: = world.enemies.filter( func(x): return is_instance_valid(x) and not x.dead).size()
	kw.pick("sweep")
	await get_tree().create_timer(0.3, true, false, true).timeout
	var after: = world.enemies.filter( func(x): return is_instance_valid(x) and not x.dead).size()
	print("KAFRAWALK sweep before=%d after=%d" % [before, after])
	kw.pick("golden")
	print("KAFRAWALK golden runner=%s" % (world.runner != null and is_instance_valid(world.runner)))
	kw.pick("mvp_half")
	kw.pick("valk_half")
	kw.pick("ymir")

	print("KAFRAWALK cuts mvp=%.2f valk=%.2f ymir_mvp=%.0f ymir_valk=%.0f" % [kw.boss_hp_cut(str(world.stage.mvp)), kw.boss_hp_cut("reginleif"), 
		kw.take_ymir(str(world.stage.mvp)), kw.take_ymir("reginleif")])
	print("KAFRAWALK after spend mvp=%.2f ymir_mvp=%.0f ymir_valk=%.0f" % [kw.boss_hp_cut(str(world.stage.mvp)), 
		kw.take_ymir(str(world.stage.mvp)), kw.take_ymir("reginleif")])


	kw._next = 0.05
	await get_tree().create_timer(0.4, true, false, true).timeout
	p.add_power("kafra_emperium", 60.0)
	p.add_power("kafra_star", 30.0)
	p.add_power("sleipnir_gallop", 30.0)
	var life0: = float(kw.kafra.get("life", -1.0))
	world.morroc.state = "fight"
	await get_tree().create_timer(1.0, true, false, true).timeout
	print("KAFRAWALK fight kafra_kept=%s hidden=%s shown=%s life_same=%s star=%s emperium=%s other=%s" % [ not kw.kafra.is_empty(), 
		not kw.kafra.is_empty() and not (kw.kafra.node as Node3D).visible, kw.shown(), is_equal_approx(float(kw.kafra.get("life", -2.0)), life0), 
		p.powers.has("kafra_star"), p.powers.has("kafra_emperium"), p.powers.has("sleipnir_gallop")])
	world.morroc.state = "idle"

	print("KAFRAWALK after fight paused=%s mode=%s" % [get_tree().paused, world.menus._mode])
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("KAFRAWALK after fight visible=%s shown=%s" % [ not kw.kafra.is_empty() and (kw.kafra.node as Node3D).visible, kw.shown()])


	kw._clear()
	world.menus.auto_pick = true
	world.karma.path = "light"
	kw.pick("valk_half")
	var ev: MorrocEvent = world.morroc
	var spot: = ev._find_arena()
	if not spot.is_empty():
		ev._begin_omen(spot[0], spot[1])
		for i in 6000:
			if ev.state == "fight" and ev.boss != null:
				break
			p.hp = p.max_hp
			if get_tree().paused:
				world.menus.close()
				get_tree().paused = false
			await get_tree().process_frame
		var mb = ev.boss
		print("KAFRAWALK morroc fight=%s valk_hp=%.2f" % [mb != null, kw.valk_hp])
		if mb != null:
			world._kill(mb)
		await get_tree().create_timer(2.0, true, false, true).timeout
		world.menus.close()
		get_tree().paused = false
	print("KAFRAWALK after morroc state=%s valk_hp=%.2f" % [ev.state, kw.valk_hp])
	var valk_hp: = []
	for cut in [true, false]:
		world.raid.start_route("reginleif")
		for i in 1500:
			if world.raid.state == "fight" and world.raid.boss != null:
				break
			p.hp = p.max_hp
			if get_tree().paused:
				world.menus.close()
				get_tree().paused = false
			await get_tree().process_frame
		var vb = world.raid.boss
		if cut:
			await get_tree().create_timer(0.4, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/5_valk_cut.png" % dir)
		valk_hp.append(vb.max_hp if vb != null else -1.0)
		print("KAFRAWALK valkyrie cut=%s max_hp=%.0f hp=%.0f bar=%d%% kw.valk_hp=%.2f said=[%s]" % [cut, valk_hp.back(), vb.hp if vb != null else -1.0, 
			roundi(100.0 * vb.hp / vb.max_hp) if vb != null else -1, kw.valk_hp, world.raid.kafra_cut_text()])
		if vb != null:
			world.banish_enemy(vb)
		world.raid.state = "won"
		world.raid.leave()
		world.raid.state = "idle"
		world.menus.close()
		get_tree().paused = false
		await get_tree().create_timer(0.5, true, false, true).timeout
	print("KAFRAWALK valkyrie ratio=%.2f" % (valk_hp[0] / maxf(1.0, valk_hp[1])))
	Save.set_upgrade_level("kafra_walk", 0)
	get_tree().quit()





func _galope_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	for pieces in [[], ["sleipnir"], ["sleipnir", "megingjard"], ["sleipnir", "megingjard", "jarngreipr", "thor_helm"]]:
		for slot in ["acc1", "acc2", "shoes", "head"]:
			p.equipment.slots[slot] = null
		var accs: = ["acc1", "acc2"]
		for id in pieces:
			var slot: String = GameData.ITEMS[id].slot
			if slot == "acc":
				slot = accs.pop_front()
			p.equipment.slots[slot] = Equipment.make(id, 0)
		for agi in [20, 84, 158]:
			p.stats["agi"] = agi
			p.recompute()
			print("GALOPE pieces=%s agi=%d move=%.2f galope=+%d%% magnet=%.2f area=%.3f over=%.3f" % [pieces, agi, p.move_speed, 
				roundi(p.gallop_bonus * 100.0), p.magnet / Player.BASE_MAGNET - 1.0, p.area_mult, p.area_over])

	p.stats["agi"] = 84
	p.recompute()
	Input.action_press("move_right")
	await get_tree().create_timer(1.0, true, false, true).timeout
	print("GALOPE moving=%s galloping=%s" % [p._moving, p.galloping()])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/galope.png" % dir)
	Input.action_release("move_right")
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("GALOPE stopped 0.5s galloping=%s" % p.galloping())
	await get_tree().create_timer(1.0, true, false, true).timeout
	print("GALOPE stopped 1.5s galloping=%s" % p.galloping())
	get_tree().quit()







func _setnet_test(dir: String, rest: Array) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var sets: = ["thor_wrath", "morpheus_dream", "aegis_set", "ifrit_flames"]
	if str(rest[0]) == "nethost":
		var port: = int(rest[1]) if rest.size() > 1 else NetSync.PORT
		GameData.set_meta("tour_god", true)
		GameData.set_meta("no_spawn", true)
		world.menus.auto_pick = true
		if not await world._net_test_host(["--net-port=%d" % port]):
			print("SETNET host failed")
			get_tree().quit()
			return
		for i in 120:
			if world.net.ready_peers().size() >= 1:
				break
			await get_tree().create_timer(0.5).timeout
		print("SETNET host peers=%d" % world.net.ready_peers().size())
		world.start_run("swordsman")
		await get_tree().create_timer(5.0).timeout
		var boss: = world.spawn_enemy(GameData.STAGES[world.stage_id].mvp, world.player.position + Vector3(4, 0, 0), true)
		boss.max_hp = 1e+15
		boss.hp = boss.max_hp
		boss.hold = 9999.0
		boss.brain = null
		var crowd: Array = []
		for i in 5:
			var m: = world.spawn_enemy("poring", boss.position + Vector3(cos(i * 1.25), 0, sin(i * 1.25)) * 3.0, true, false)
			if m != null:
				m.max_hp = 1e+15
				m.hp = m.max_hp
				m.hold = 9999.0
				crowd.append(m)
		await get_tree().create_timer(2.0).timeout
		for turn in 2:
			for id in sets:
				for h in world.heroes:
					if not is_instance_valid(h) or not world.running:
						continue
					for slot in ["acc1", "acc2", "shoes", "garment", "head", "shield", "armor"]:
						h.equipment.slots[slot] = null
					var accs: = ["acc1", "acc2"]
					for pid in GameData.set_pieces(id):
						var slot: String = GameData.ITEMS[pid].slot
						h.equipment.slots[accs.pop_front() if slot == "acc" else slot] = Equipment.make(pid, 0)
					h.recompute()
					boss.position = h.position + Vector3(3, 0, 0)
					for i in crowd.size():
						crowd[i].position = boss.position + Vector3(cos(i * 1.25), 0, sin(i * 1.25)) * 3.0
					boss.clear_status()
					world.stagger._of.erase(boss.get_instance_id())
					world.dots.forget(boss)
					await get_tree().create_timer(0.4).timeout
					var hp0: float = boss.hp
					var cr0: = 0.0
					for m in crowd:
						cr0 += m.hp
					world.damage_by = h
					world.damage_tag = "bash"
					match id:
						"thor_wrath":
							world.damage_enemy(boss, 5000.0, Vector3.ZERO, "skill", "neutral", "bash")
							world.damage_by = h
							world.stagger.add(world, boss, 1000000.0, "setnet", true)
						"morpheus_dream":
							world.stagger.add(world, boss, 40.0, "setnet", true)
						"aegis_set":
							for i in GameData.AEGIS_WAVE_CHARGES:
								h._aegis_at = 0.0
								h.aegis_charge(world)
						"ifrit_flames":
							world.dots.burn_on(world, boss, 100.0, "fire_bolt", h)
							boss.burn_heat = 9
							boss.burn_tick = 0.0
							world.dots.update(world, 0.02)
							var step0: = int(boss.get_meta("burn_core", -9))
							boss.burn_heat = 20
							boss.burn_tick = 0.0
							var b0: float = boss.hp
							world.dots.update(world, 0.02)
							print("SETNET   ifrit hero=%d core=%.0f by=%s step %d -> %d dps=%.1f dealt=%.0f said=%s" % [h.slot, float(h.effects.get("burn_core", 0.0)), 
								str(boss.burn_by == h), step0, int(boss.get_meta("burn_core", -9)), boss.burn_dps, b0 - boss.hp, str(world._side_said.get(tr("Llamas de Ifrit"), -1.0))])
					world.damage_by = null
					await get_tree().create_timer(2.6).timeout
					var cr1: = 0.0
					for m in crowd:
						cr1 += m.hp
					var g: = world.stagger.gauge(world, boss)
					print("SETNET host turn=%d %s hero=%d%s boss=-%.0f crowd=-%.0f gauge=%.2f broken=%s" % [turn, id, h.slot, " (guest)" if h != world.player else "", 
						hp0 - boss.hp, cr0 - cr1, float(g.k), str(g.broken)])
		world.net.send_end(true)
		await get_tree().create_timer(2.0).timeout
		get_tree().quit()
		return
	for i in 120:
		if world.running and world.heroes.size() > 1:
			break
		await get_tree().create_timer(0.5).timeout
	print("SETNET guest running=%s client=%s window=%d" % [str(world.running), str(world.net.is_client()), DisplayServer.window_get_mode()])
	var words: = {}
	var arcs: = {}
	var top_gauge: = 0.0
	var broke: = 0
	var was_broken: = false
	var shots: = {}
	var names: = []
	for k in ["Ira de Thor", "Sueño de Morfeo", "Égida", "Llamas de Ifrit"]:
		names.append(tr(k))
	var t0: = Time.get_ticks_msec()
	while world.running and Time.get_ticks_msec() - t0 < 100000:
		await get_tree().process_frame
		for n in world.find_children("*", "Label3D", true, false):
			for w in names:
				if (n as Label3D).visible and (n as Label3D).text.begins_with(w) and not words.has("%s#%d" % [w, n.get_instance_id()]):
					words["%s#%d" % [w, n.get_instance_id()]] = true
					if not shots.has(w):
						shots[w] = true
						await RenderingServer.frame_post_draw
						get_viewport().get_texture().get_image().save_png("%s/guest_%d.png" % [dir, names.find(w)])
		for c in world.fx_root.get_children():
			if c.has_meta("thor_arc"):
				arcs[c.get_instance_id()] = true
		for e in world.enemies:
			if is_instance_valid(e) and e.is_boss:
				var g: = world.stagger.gauge(world, e)
				top_gauge = maxf(top_gauge, float(g.k))
				if bool(g.broken) and not was_broken:
					broke += 1
				was_broken = bool(g.broken)
	var count: = {}
	for k in words:
		var w: String = str(k).get_slice("#", 0)
		count[w] = int(count.get(w, 0)) + 1
	print("SETNET guest words=%s arcs=%d top_gauge=%.2f breaks=%d" % [str(count), arcs.size(), top_gauge, broke])
	get_tree().quit()





func _bardwpn_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	world.menus.auto_pick = true
	world.start_run("archer")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.8, true, false, true).timeout
	var p: Player = world.player
	for id in ["mandolin", "lute", "rante_whip", "tail_whip"]:
		print("BARDWPN archer alone holds %s: %s" % [id, GameData.weapon_allowed("archer", "", id)])
	for book in [0, 1]:
		p.song_book = book
		p.job_change(1)
		p.song_book = book
		p.equipment.book = p.performer()
		p.equipment.slots.weapon = null
		p.recompute()
		p.skills["dissonance_x"] = {"level": 1, "cd": 99.0}
		var base: = p.song_power("dissonance_x")
		for id in ["mandolin", "lute", "rante_whip", "tail_whip"]:
			var can: = p.equipment.usable_weapon(id)
			if can:
				p.equipment.slots.weapon = Equipment.make(id, 0)
				p.equipment.slots.shield = null
				p.recompute()
				print("BARDWPN book=%s job=%s %s kind=%s hands=%s song x%.2f -> x%.2f icon=%s shield=%s" % [p.performer(), str(p.job2.get("id", "")), id, GameData.weapon_kind(id), 
					"2" if GameData.two_handed(id) else "1", base, p.song_power("dissonance_x"), ResourceLoader.exists("res://assets/ro/ui/skin/item_icons/%s.png" % id), p.equipment.usable_shield()])
				await get_tree().create_timer(0.8, true, false, true).timeout
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, id])
			else:
				print("BARDWPN book=%s %s: not for it" % [p.performer(), id])
		var drops: = {}
		for i in 4000:
			var it = p.equipment.roll_item(1800.0, 3)
			if it is Dictionary and str(it.get("id", "")) in ["mandolin", "lute", "rante_whip", "tail_whip"]:
				drops[it.id] = int(drops.get(it.id, 0)) + 1
		print("BARDWPN book=%s in 4000 rolls: %s" % [p.performer(), drops])
	get_tree().quit()






func _gachatab_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)

	world.enter_town("swordsman")
	await wait.call(4.0)
	print("GACHATAB profile=%s town=%s" % [Save.PATH.get_file(), Town.map_name()])
	Save.add_coins(5000)
	var find: = func() -> Node:
		for n in world.menus.find_children("*", "HBoxContainer", true, false):
			if n.has_method("_spin") and n.has_method("_tier") and not n.is_queued_for_deletion():
				return n
		return null
	var lost: = 0
	for k in 12:
		var from: String = "set1" if k % 2 == 0 else "xmas"
		var how: String = ["tab", "close"][(k / 2) % 2]
		var n: int = 5 if k % 3 == 0 else 1
		world.menus._gacha_season = from
		world.menus.show_gacha()
		await wait.call(0.5)
		var panel: Node = find.call()
		if panel == null:
			print("GACHATAB %d no panel (%s, town %s)" % [k, from, Town.map_name()])
			continue
		var coins0: = Save.coins()
		var own0: Array = Save.owned_cosmetics()
		var spins0: = int(Save.data.stats.get("gacha_spins", 0))
		panel.call("_spin", "coins", n)
		await wait.call([0.05, 0.6, 1.4][k % 3])
		if how == "tab":
			world.menus._gacha_season = "xmas" if from == "set1" else "set1"
			world.menus.show_gacha()
		else:
			world.menus.close()
		await wait.call(0.6)
		var got: Array = Save.owned_cosmetics().filter( func(id): return not own0.has(id))
		var refund: = Save.coins() - coins0 + int(GameData.GACHA.coins) * n

		var fresh: = got.size()
		var repeats: = n - fresh
		var ok: = spins0 + n == int(Save.data.stats.get("gacha_spins", 0)) and (repeats == 0 or refund > 0)
		lost += 0 if ok else 1
		if how == "close":
			world.menus._gacha_season = from
			world.menus.show_gacha()
			await wait.call(0.4)
		var next: Node = find.call()
		var shown: int = next.get("_result_box").get_child_count() if next != null else -1
		print("GACHATAB %d %s x%d from=%s new=%d repeats=%d refund=%d kept=%s next window shows the prizes=%s" % [k, how, n, from, fresh, repeats, refund, ok, shown > 0])
		if k in [0, 1]:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/after_%d.png" % [dir, k])
		world.menus.close()
		await wait.call(0.3)

	world.menus._gacha_season = "set1"
	world.menus.show_gacha()
	await wait.call(0.5)
	var last: Node = find.call()
	last.call("_spin", "coins", 1)
	await wait.call(0.2)
	last.set("_skip", true)
	await wait.call(3.0)
	var here: int = last.get("_result_box").get_child_count()
	world.menus.close()
	await wait.call(0.3)
	world.menus.show_gacha()
	await wait.call(0.4)
	print("GACHATAB lost=%d  seen to its end: shown=%s, again in the next window=%s" % [lost, here > 0, (find.call() as Node).get("_result_box").get_child_count() > 0])
	get_tree().quit()










func _sniperreal_test(rest: Array) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	GameData.set_meta("silent", true)
	Save.data.settings["damage_numbers"] = false
	world.menus.auto_pick = true
	var new_script = load("res://scripts/core/sniper.gd") if ResourceLoader.exists("res://scripts/core/sniper.gd") else null
	var how: String = str(rest[1]) if rest.size() > 1 else "crowd"
	var kits: = {"asis": {}, 
		"falcon": {"steel_crow": 80, "blitz_beat_x": 80, "vultures_eye": 40, "falcon_assault_x": 40}, 
		"assault": {"steel_crow": 80, "falcon_assault_x": 80, "vultures_eye": 40, "blitz_beat_x": 40}, 
		"sharp": {"owls_eye": 80, "sharp_shooting_x": 80, "vultures_eye": 40, "steel_crow": 40}, 
		"trap": {"beast_bane": 80, "land_mine_x": 80, "ankle_snare_x": 40, "sandman_x": 40}, 
		"trapsharp": {"beast_bane": 80, "land_mine_x": 70, "sandman_x": 40, "sharp_shooting_x": 50}}
	for k in kits.keys():
		if rest.slice(2).any( func(a): return kits.has(a)) and not rest.slice(2).has(k):
			kits.erase(k)
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(str(rest[0])))
	for bi in list.size():
		var d: Dictionary = list[bi]
		var slots: = {}
		for k in GameData.EQUIP_SLOTS:
			var it = d.gear.get(k)
			slots[k] = it.duplicate(true) if it is Dictionary else null
		for kit in kits:
			var lv: Dictionary = d.skills if kit == "asis" else kits[kit]
			var skills: = []
			for id in lv:
				skills.append([id, int(lv[id])])
			var line: = ""
			for on in ([false, true] if new_script != null else [false]):
				if new_script != null:
					new_script.set("on", on)
				var snap: = {"stage": "prontera", "danger": 1, "class": "archer", "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
					"skills": skills, "stats": d.stats, "base_stats": {}, "cards": d.cards, "book": 0, 
					"job2": true, "job_path": 0, "slots": slots.duplicate(true), "card_bag": [], "ores": {"elunium": 0, "oridecon": 0}, "quiver": [], "arrow": "", 
					"gods": [], "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
				Engine.time_scale = 1.0
				world.start_run("archer")
				world.menus.close()
				get_tree().paused = false
				await get_tree().process_frame
				world.player.reborn = true
				RunSave.apply_hero(world, snap)
				await get_tree().process_frame
				var p: Player = world.player
				p.pacts = d.pacts
				p.dishes = d.get("dishes", [])
				p.recompute()
				if how == "route":
					line += " %s=%.4f amp=%.3f skill=%.3f" % ["NEW" if on else "OLD", p.own_auto_mult("blitz_beat"), p._skill_amp, p.skill_mult_for("blitz_beat")]
					continue
				var foes: Array = []
				for i in (14 if how == "crowd" else 1):
					var e: = world.spawn_enemy("poring" if how == "crowd" else GameData.STAGES[world.stage_id].mvp, 
						p.position + Vector3(cos(i * 0.45), 0, sin(i * 0.45)) * (6.0 + (i % 3)), true, false)
					e.max_hp = 1e+30
					e.hp = e.max_hp
					e.hold = 9999.0 if how == "far" else 0.0
					e.brain = null
					e.element_override = "neutral"
					foes.append(e)
				Engine.time_scale = 2.0
				await get_tree().create_timer(5.0, true).timeout
				world.meter.clear()
				var t0: = world.clock
				await get_tree().create_timer(14.0, true).timeout
				var span: = maxf(1.0, world.clock - t0)
				var g: = {"blitz": 0.0, "assault": 0.0, "sharp": 0.0, "trap": 0.0, "bow": 0.0, "proc": 0.0, "dot": 0.0}
				for tag in world.meter:
					var dmg: = float(world.meter[tag].get("dmg", 0.0))
					var t: = str(tag)
					var of: = Player.base_skill(t.get_slice(":", 1) if ":" in t and not t.begins_with("proc:") else t)
					if t.begins_with("proc:") or t.begins_with("u_") or t.begins_with("lg_"):
						g.proc += dmg
					elif of == "blitz_beat":
						g.blitz += dmg
					elif of == "falcon_assault":
						g.assault += dmg
					elif of == "sharp_shooting":
						g.sharp += dmg
					elif of in ["land_mine", "ankle_snare", "sandman"]:
						g.trap += dmg
					elif ":" in t or t in ["bleed", "burn", "poison", "status_combo"]:
						g.dot += dmg
					else:
						g.bow += dmg
				line += " %s" % ["NEW" if on else "OLD"]
				for k in g:
					line += " %s=%s" % [k, String.num_scientific(g[k] / span)]
				line += " d=%.1f" % (foes[0].position.distance_to(p.position))
				line += " routes=%.3f" % (p.own_auto_mult("blitz_beat") / maxf(0.001, p.skill_mult_for("blitz_beat"))) + " amp=%.2f;" % p._skill_amp
				for e in foes:
					world.enemies.erase(e)
					e.queue_free()
			print("SNIPER %d %s kit=%s job=%s%s" % [bi, str(d.get("kind", "")), kit, str(world.player.job2.get("id", "")), line])
	get_tree().quit()












func _faithreal_test(rest: Array) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("tour_god", true)
	GameData.set_meta("silent", true)
	GameData.set_meta("morroc_at", 1000000000.0)
	Save.data.settings["damage_numbers"] = false
	var opt: = func(k: String, dflt: float) -> float: return float(rest[rest.find(k) + 1]) if rest.has(k) else dflt
	var secs: float = opt.call("secs", 60.0)
	var from: float = opt.call("from", 15.0) * 60.0
	var still: = rest.has("still")
	var mvp_mode: = rest.has("mvp")
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(str(rest[0])))
	Save.data["max_danger"] = GameData.DANGER_MAX
	for st in GameData.STAGES:
		Save.data.stages[st] = true
	if not Save.data.has("pacts") or not Save.data.pacts is Dictionary:
		Save.data["pacts"] = {}
	for bi in list.size():
		var d: Dictionary = list[bi]
		var cid: = str(d.class_id)
		var skills: = []
		for id in d.skills:
			if GameData.SKILLS.has(id):
				skills.append([id, int(d.skills[id])])
		var slots: = {}
		for k in GameData.EQUIP_SLOTS:
			var it = d.gear.get(k)
			slots[k] = (it as Dictionary).duplicate(true) if it is Dictionary and GameData.ITEMS.has(str(it.get("id", ""))) else null
		for variant in (["on", "off"] if rest.has("off") else ["on"]):
			seed(9100 + bi)
			if variant == "off":
				GameData.set_meta("faith_off", true)
			elif GameData.has_meta("faith_off"):
				GameData.remove_meta("faith_off")
			GameData.set_meta("mvp_at", 1000000000.0)
			Save.data.pacts[cid] = d.get("pacts", [])
			Save.data.rebirths[cid] = maxi(1, int(Save.data.rebirths.get(cid, 0)))
			var sid: = str(d.stage_id) if GameData.STAGES.has(str(d.stage_id)) else "payon"
			world.set_stage(sid)
			world.danger = int(d.danger)
			Engine.time_scale = 1.0
			world.start_run(cid)
			world.menus.auto_pick = true
			world.autopilot = not still
			await get_tree().create_timer(0.5, true, false, true).timeout
			var snap: = {"stage": sid, "danger": int(d.danger), "class": cid, "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
				"skills": skills, "stats": d.stats, "base_stats": {}, "cards": (d.get("cards", []) as Array).filter( func(x): return GameData.CARDS.has(str(x))), 
				"job2": true, "job_path": _bench_path(cid, str(d.job)), "slots": slots.duplicate(true), "card_bag": [], "ores": {"oridecon": 0, "elunium": 0}, 
				"quiver": [], "arrow": "", "gods": [], "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
			RunSave.apply_hero(world, snap, null, false)
			var p: Player = world.player
			p.pacts = d.get("pacts", [])
			p.dishes = d.get("dishes", [])
			p.equipment.reborn = true
			p.rule_open = true
			p.recompute()
			p.hp = p.max_hp
			world.time = from


			var c0: = world.clock
			while world.running and world.clock - c0 < 8.0:
				Engine.time_scale = 3.0
				world.menus.close()
				get_tree().paused = false
				await get_tree().process_frame
			var boss: Enemy = null
			if mvp_mode:
				boss = world.spawn_enemy(str(GameData.STAGES[sid].mvp), p.position + Vector3(3.0, 0, 0), true)
				if boss != null:
					boss.max_hp = 1e+30
					boss.hp = boss.max_hp
			world.meter.clear()
			p.glory_count = 0
			var f0: = p.faith
			var b0: = p.run_blows
			var taken0: = p.run_taken
			c0 = world.clock
			var k0: = world.kills
			var crowd: = 0.0
			var n: = 0
			while world.running and world.clock - c0 < secs:
				Engine.time_scale = 3.0
				world.menus.close()
				get_tree().paused = false
				await get_tree().process_frame
				p.hp = p.max_hp
				n += 1
				crowd += world.enemies_in_radius(p.position, GameData.GLORY_RADIUS * sqrt(p.area_mult)).size()
				if boss != null and ( not is_instance_valid(boss) or boss.dead):
					break
			Engine.time_scale = 1.0
			var span: = maxf(0.01, world.clock - c0)
			var total: = 0.0
			for r in world.meter_sorted():
				total += float(r.dmg)
			var g: Dictionary = world.meter.get("pal_glory", {})
			var faith: = p.glory_count * GameData.FAITH_HITS + p.faith - f0
			var top: = []
			for r in world.meter_sorted().slice(0, 4):
				top.append("%s:%.0f%%" % [r.tag, 100.0 * float(r.dmg) / maxf(1.0, total)])

			if rest.has("tag"):
				var tg: = str(rest[rest.find("tag") + 1])
				var td: = float((world.meter.get(tg, {}) as Dictionary).get("dmg", 0.0))
				var th: = float((world.meter.get(tg, {}) as Dictionary).get("hits", 0.0))
				var bd: = float((world.meter.get("basic", {}) as Dictionary).get("dmg", 0.0))
				var bh: = float((world.meter.get("basic", {}) as Dictionary).get("hits", 0.0))
				print("TAGSHARE %d %s %s share=%.2f%% dps=%s all=%s move=%.1f hits/s=%.1f per_hit=%s basic_per_hit=%s basic_hits/s=%.1f" % [bi, str(d.get("job", "")), tg, 100.0 * td / maxf(1.0, total), String.num_scientific(td / span), String.num_scientific(total / span), p.move_speed, th / span, String.num_scientific(td / maxf(1.0, th)), String.num_scientific(bd / maxf(1.0, bh)), bh / span])
			print("FAITH %d %s %s %s %s map=%s dg=%d lv=%d hp=%.0f def=%.0f block=%.2f flee=%.2f faith/s=%.2f blows/s=%.2f gloria/min=%.1f per_gloria=%s caught=%.1f near=%.1f dps=%s glory_dps=%s share=%.1f%% kills/s=%.1f taken/s=%s span=%.0fs real_x=%.1f top=%s" % [
				bi, str(d.get("kind", "")), "mvp" if mvp_mode else "horde", "still" if still else "auto", variant, sid, world.danger, p.level, p.max_hp, p.armor, 
				p.block_chance(), p.dodge, faith / span, (p.run_blows - b0) / span, p.glory_count * 60.0 / span, 
				String.num_scientific(float(g.get("dmg", 0.0)) / maxf(1.0, p.glory_count)), float(g.get("hits", 0)) / maxf(1.0, p.glory_count), 
				crowd / maxi(1, n), String.num_scientific(total / span), String.num_scientific(float(g.get("dmg", 0.0)) / span), 
				100.0 * float(g.get("dmg", 0.0)) / maxf(1.0, total), (world.kills - k0) / span, String.num_scientific((p.run_taken - taken0) / span), span, 
				(GameData.GLORY_HP * float(d.get("max_hp", 0)) + GameData.GLORY_DEF * float(d.get("armor", 0))) / maxf(1.0, GameData.GLORY_HP * p.scaling_hp() + GameData.GLORY_DEF * p.armor), top])
			_rule_rows_print(bi, p)
			world.abandon_run()
			get_tree().paused = false
			await get_tree().create_timer(0.4, true, false, true).timeout
	get_tree().quit()














func _rule_rows_print(bi: int, p: Player) -> void :
	var total: = 0.0
	var boss: = 0.0
	for t in world.meter:
		total += float(world.meter[t].get("dmg", 0.0))
		boss += float(world.meter[t].get("boss", 0.0))
	var rows: = []
	for t in world.meter:
		if str(t).begins_with("rule:") or World.RULE_OWN_TAGS.has(t):
			var m: Dictionary = world.meter[t]
			rows.append("%s=%.1f%%(boss %.1f%%)" % [world.meter_label(str(t)), 100.0 * float(m.get("dmg", 0.0)) / maxf(1.0, total), 
				100.0 * float(m.get("boss", 0.0)) / maxf(1.0, boss)])
	var ab: = []
	for t in world.meter_absorb:
		ab.append("%s=%s" % [world.absorb_label(str(t)), String.num_scientific(float(world.meter_absorb[t].dmg))])
	print("RULEROWS %d job=%s rule=%s row=%s all=%.3f tags=%s | %s" % [bi, str(p.job2.get("id", "")), p.rule_key(), p.hc_rule_row, p.hc_rule_all, 
		str(p.hc_rule_tags), ", ".join(rows) if not rows.is_empty() else "NONE"])
	print("ABSORB %d %s" % [bi, ", ".join(ab) if not ab.is_empty() else "none"])
	print("RULECARD %d %s" % [bi, str(preload("res://scripts/core/rule_stats.gd").lines(world, p))])


func _mvpreal_test(rest: Array) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("tour_god", true)
	GameData.set_meta("silent", true)
	GameData.set_meta("morroc_at", 1000000000.0)
	GameData.set_meta("mvp_at", 1000000000.0)
	GameData.set_meta("no_spawn", true)
	Save.data.settings["damage_numbers"] = false
	var opt: = func(k: String, dflt: float) -> float: return float(rest[rest.find(k) + 1]) if rest.has(k) else dflt
	var secs: float = opt.call("secs", 40.0)
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(str(rest[0])))
	var from_i: = int(opt.call("from", 0.0))
	var to_i: = mini(list.size() - 1, int(opt.call("to", 1000000.0)))
	Save.data["max_danger"] = GameData.DANGER_MAX


	if rest.has("bank"):
		Save.data["zeny"] = int(float(rest[rest.find("bank") + 1]))
	if rest.has("nofortune"):
		GameData.set_meta("fortune_off", true)

	if rest.has("notetra"):
		GameData.set_meta("tetra_off", true)
	for st in GameData.STAGES:
		Save.data.stages[st] = true
	if not Save.data.has("pacts") or not Save.data.pacts is Dictionary:
		Save.data["pacts"] = {}
	for bi in range(from_i, to_i + 1):
		var d: Dictionary = list[bi]
		var cid: = str(d.class_id)
		var skills: = []
		for id in d.skills:
			if GameData.SKILLS.has(id):
				skills.append([id, int(d.skills[id])])
		var slots: = {}
		for k in GameData.EQUIP_SLOTS:
			var it = d.gear.get(k)
			slots[k] = (it as Dictionary).duplicate(true) if it is Dictionary and GameData.ITEMS.has(str(it.get("id", ""))) else null
		for rule_on in ([false, true] if rest.has("ab") else [true]):
			seed(9300 + bi)
			Save.data.pacts[cid] = d.get("pacts", [])
			Save.data.rebirths[cid] = maxi(1, int(Save.data.rebirths.get(cid, 0)))
			var sid: = str(d.stage_id) if GameData.STAGES.has(str(d.stage_id)) else "payon"

			if not Save.data.has("pets") or not Save.data.pets is Dictionary:
				Save.data["pets"] = {}
			if str(d.get("pet", "")) != "":
				Save.data.pets[str(d.pet)] = true
			Save.data["pet"] = str(d.get("pet", ""))
			world.set_stage(sid)
			world.danger = GameData.DANGER_MAX if rest.has("max") else int(d.danger)

			if rest.has("max"):
				var all_oaths: = {}
				for o in GameData.OATHS:
					all_oaths[str(o.id)] = (o.pts as Array).size()
				world.oaths_next = all_oaths
			Engine.time_scale = 1.0
			world.start_run(cid)
			world.menus.auto_pick = true
			world.autopilot = true
			await get_tree().create_timer(0.5, true, false, true).timeout
			var snap: = {"stage": sid, "danger": int(d.danger), "class": cid, "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
				"skills": skills, "stats": d.stats, "base_stats": {}, "cards": (d.get("cards", []) as Array).filter( func(x): return GameData.CARDS.has(str(x))), 
				"job2": str(d.get("job", "")) != "", "job_path": _bench_path(cid, str(d.get("job", ""))), "slots": slots.duplicate(true), "card_bag": [], "ores": {"oridecon": 0, "elunium": 0}, 
				"quiver": [], "arrow": "", "gods": [], "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
			RunSave.apply_hero(world, snap, null, false)
			var p: Player = world.player

			for lid in (d.get("lvup", {}) as Dictionary):
				if p.skills.has(str(lid)):
					p.skills[str(lid)].level = int(p.skills[str(lid)].level) + int(d.lvup[lid])
			p.pacts = d.get("pacts", [])
			p.dishes = d.get("dishes", [])
			p.reborn = true
			p.equipment.reborn = true
			p.rule_open = rule_on


			for g in d.get("gods", []):
				if GameData.ALTARS.has(str(g)):
					world.altars.take(str(g), true)
			world.run_zeny = int(d.get("zeny", 0))
			p.recompute()
			p.hp = p.max_hp
			world.time = 15.0 * 60.0
			var boss: Enemy = null
			for off in [Vector3(3, 0, 0), Vector3(-3, 0, 0), Vector3(0, 0, 3), Vector3(0, 0, -3), Vector3(1.5, 0, 0), Vector3.ZERO]:
				boss = world.spawn_enemy(str(GameData.STAGES[sid].mvp), p.position + off, true)
				if boss != null:
					break
			if boss == null:
				print("MVPREAL %d rule=%s %s none" % [bi, "on" if rule_on else "off", str(d.get("job", ""))])
				world.abandon_run()
				continue
			boss.max_hp = 1e+22
			boss.hp = boss.max_hp

			var c0: = world.clock
			while world.running and world.clock - c0 < 5.0:
				Engine.time_scale = 3.0
				world.menus.close()
				get_tree().paused = false
				await get_tree().process_frame
				p.hp = p.max_hp
			world.meter.clear()
			var hp0: = boss.hp
			c0 = world.clock
			while world.running and world.clock - c0 < secs and is_instance_valid(boss) and not boss.dead:
				Engine.time_scale = 3.0
				world.menus.close()
				get_tree().paused = false
				await get_tree().process_frame
				p.hp = p.max_hp
			Engine.time_scale = 1.0
			var span: = maxf(0.01, world.clock - c0)
			var on_boss: = hp0 - (boss.hp if is_instance_valid(boss) else 0.0)
			var total: = 0.0
			for r in world.meter_sorted():
				total += float(r.dmg)
			var top: = []
			for r in world.meter_sorted().slice(0, 3):
				top.append("%s:%.0f%%" % [r.tag, 100.0 * float(r.dmg) / maxf(1.0, total)])
			var own: = []
			for tg in rest.slice(rest.find("tags") + 1) if rest.has("tags") else []:
				own.append("%s:%.2f%%" % [tg, 100.0 * float((world.meter.get(str(tg), {}) as Dictionary).get("dmg", 0.0)) / maxf(1.0, total)])
			print("MVPREAL %d rule=%s job=%s class=%s map=%s mvp=%s dg=%d lv=%d boss_dps=%s all_dps=%s span=%.0f top=%s own=%s" % [bi, "on" if rule_on else "off", str(d.get("job", "")), cid, sid, 
				str(GameData.STAGES[sid].mvp), world.danger, p.level, String.num_scientific(on_boss / span), String.num_scientific(total / span), span, ",".join(top), ",".join(own)])
			_rule_rows_print(bi, p)
			world.abandon_run()
			get_tree().paused = false
			await get_tree().create_timer(0.4, true, false, true).timeout
	get_tree().quit()







func _bardreal_test(rest: Array) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	GameData.set_meta("silent", true)
	Save.data.settings["damage_numbers"] = false
	world.menus.auto_pick = true
	var encore: GDScript = load("res://scripts/core/encore.gd")
	var own: = ["musical_strike", "dissonance", "arrow_vulcan", "scream", "lg_dance_step"]
	var crowd: = rest.has("crowd")
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(str(rest[0])))
	for bi in list.size():
		var d: Dictionary = list[bi]
		var skills: = []
		for id in d.skills:
			skills.append([id, int(d.skills[id])])
		var slots: = {}
		for k in GameData.EQUIP_SLOTS:
			var it = d.gear.get(k)
			slots[k] = it.duplicate(true) if it is Dictionary else null
		var line: = ""
		for on in [false, true]:
			encore.synergy = on
			var snap: = {"stage": "prontera", "danger": 1, "class": "archer", "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
				"skills": skills, "stats": d.stats, "base_stats": {}, "cards": d.cards, "book": 1 if d.skills.has("scream_x") or d.skills.has("scream") or d.skills.has("service_for_you_x") or d.skills.has("service_for_you") else 0, 
				"job2": true, "job_path": 1, "slots": slots.duplicate(true), "card_bag": [], "ores": {"elunium": 0, "oridecon": 0}, "quiver": [], "arrow": "", 
				"gods": [], "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
			Engine.time_scale = 1.0
			world.start_run("archer")
			world.menus.close()
			get_tree().paused = false
			await get_tree().process_frame
			RunSave.apply_hero(world, snap)
			await get_tree().process_frame
			var p: Player = world.player
			p.pacts = d.pacts
			p.dishes = d.get("dishes", [])
			p.recompute()
			var foes: Array = []
			for i in (14 if crowd else 1):
				var e: = world.spawn_enemy("poring" if crowd else GameData.STAGES[world.stage_id].mvp, 
					p.position + Vector3(cos(i * 0.45), 0, sin(i * 0.45)) * (2.5 + (i % 3)), true, false)
				e.max_hp = 1e+30
				e.hp = e.max_hp
				e.hold = 9999.0
				e.brain = null
				e.element_override = "neutral"
				foes.append(e)
			Engine.time_scale = 2.0
			await get_tree().create_timer(4.0, true).timeout
			world.meter.clear()
			var t0: = world.clock
			await get_tree().create_timer(15.0, true).timeout
			var span: = maxf(1.0, world.clock - t0)
			var g: = {"own": 0.0, "arch": 0.0, "proc": 0.0, "dot": 0.0}
			for tag in world.meter:
				var dmg: = float(world.meter[tag].get("dmg", 0.0))
				var t: = str(tag)
				var base: = Player.base_skill(t)
				if base in own:
					g.own += dmg
				elif t.begins_with("proc:") or t.begins_with("u_") or t.begins_with("lg_"):
					g.proc += dmg
				elif ":" in t or t in ["bleed", "burn", "poison", "status_combo"]:
					g.dot += dmg
				else:
					g.arch += dmg
			line += " %s[own=%s arch=%s proc=%s dot=%s songs=%d bis=%d]" % ["NEW" if on else "OLD", String.num_scientific(g.own / span), String.num_scientific(g.arch / span), 
				String.num_scientific(g.proc / span), String.num_scientific(g.dot / span), p.songs.size(), p.bis_count]
			for e in foes:
				world.enemies.erase(e)
				e.queue_free()
		print("BARDREAL %d weapon=%s job=%s%s" % [bi, str(d.gear.weapon.id) if d.gear.get("weapon") is Dictionary else "-", str(world.player.job2.get("id", "")), line])
	get_tree().quit()






func _orbmech_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	world.menus.auto_pick = true
	world.set_stage("glast")
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	var raid: = world.raid
	raid.open_portal(str(world.stage.mvp))
	await get_tree().create_timer(0.3, true, false, true).timeout
	get_tree().paused = false
	world.menus.close()
	world.player.position = raid.portal_pos
	for i in 80:
		await get_tree().create_timer(0.5, true, false, true).timeout
		if raid.boss != null:
			break
	await get_tree().create_timer(1.0, true, false, true).timeout
	print("ORBMECH state=%s mvp=%s" % [raid.state, raid.mvp])
	if raid.boss == null:
		get_tree().quit()
		return
	get_tree().paused = true
	var boss: Enemy = raid.boss
	var ab: Dictionary = {}
	for x in raid.data.abilities:
		if str(x.mech) == "orb":
			ab = x
	for how in ["asleep", "first step", "late", "stood on", "stood on, let go"]:
		raid._clear_mechanics()
		boss.hold = 0.0
		boss.mark_until = 0.0
		var home: Vector3 = boss.position
		world.player.position = home + Vector3(9, 0, 0)
		raid._start(ab)
		var orb: Dictionary = {}
		for i in 400:
			for o in raid._objects:
				if o.kind == "orb":
					orb = o
			if not orb.is_empty():
				break
			raid.tick(0.02)
		if orb.is_empty():
			print("ORBMECH %s: no orb" % how)
			continue
		var far: = home + Vector3(6, 0, 4)
		var hit_at: = -1.0
		for step in 200:
			var t: = step * 0.02
			if not raid._objects.has(orb):
				break
			boss.position = home
			boss.hold = 0.0

			var on: = false
			match how:
				"asleep": on = t < GameData.RAID_ORB_WAKE - 0.1
				"first step": on = t >= GameData.RAID_ORB_WAKE + 0.06
				"late": on = t >= GameData.RAID_ORB_WAKE + 1.2
				"stood on": on = true
				"stood on, let go": on = t < GameData.RAID_ORB_WAKE + 0.1 or t >= GameData.RAID_ORB_WAKE + 0.3
			orb.node.global_position = home if on else far
			raid._update_objects(0.02)
			if boss.hold > 1.0:
				hit_at = t
				break
		print("ORBMECH %s: %s" % [how, "stunned %.2f s after it appeared (it wakes at %.2f)" % [hit_at, GameData.RAID_ORB_WAKE] if hit_at >= 0.0 else "never stunned"])
	get_tree().quit()








func _dotreal_test(file: String, how: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	GameData.set_meta("silent", true)
	Save.data.settings["damage_numbers"] = false
	world.menus.auto_pick = true
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(file))
	for bi in list.size():
		var d: Dictionary = list[bi]
		var cid: = str(d.class_id)
		var skills: = []
		for id in d.skills:
			skills.append([id, int(d.skills[id])])
		var slots: = {}
		for k in GameData.EQUIP_SLOTS:
			var it = d.gear.get(k)
			slots[k] = it.duplicate(true) if it is Dictionary else null
		var snap: = {"stage": "prontera", "danger": 1, "class": cid, "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
			"skills": skills, "stats": d.stats, "base_stats": {}, "cards": d.cards, 
			"job2": str(d.job) != "", "job_path": 0, "slots": slots, "card_bag": [], "ores": {"elunium": 0, "oridecon": 0}, "quiver": [], "arrow": "", 
			"gods": d.get("gods", []), "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
		world.start_run(cid)
		world.menus.close()
		get_tree().paused = false
		await get_tree().process_frame
		RunSave.apply_hero(world, snap)
		await get_tree().process_frame
		var p: Player = world.player
		p.dishes = d.get("dishes", [])
		var out: = {}
		for pact in ["venom", "blood", "ashes"]:
			p.pacts = [pact]
			p.recompute()
			world.dots.clear()
			world.poisoned.clear()
			var foes: Array = []
			for i in (12 if how == "crowd" else 1):
				var e: = world.spawn_enemy("poring" if how == "crowd" else GameData.STAGES[world.stage_id].mvp, 
					p.position + Vector3(5 + (i % 4) * 1.3, 0, (i / 4) * 1.3), true, false)
				e.max_hp = 1e+30
				e.hp = e.max_hp
				e.hold = 9999.0
				e.brain = null
				e.element_override = "neutral"
				foes.append(e)
			await get_tree().process_frame
			await get_tree().process_frame
			world.meter.clear()
			var delay: = p.attack_delay()
			var flow: = p.swing_hits()
			var due: = 0.0
			for step in 600:
				world.clock += 0.1
				due += 0.1 / delay
				while due >= 1.0:
					due -= 1.0
					p.attack_serial += 1
					var hits: = int(flow) + (1 if randf() < flow - int(flow) else 0)
					var power: = 1.0
					if hits > GameData.MAX_SWING_HITS:
						power = float(hits) / GameData.MAX_SWING_HITS
						hits = GameData.MAX_SWING_HITS
					p._hit_power = power
					for h in hits:
						for fi in foes.size():
							var e: Enemy = foes[fi]
							world.damage_tag = "basic"
							world.damage_by = p
							world.dots.on_hit(world, p, e, p.basic_atk() * power, "basic", "basic")

							var poison: = float(p.effects.get("poison_hit", 0.0))
							if fi == p.attack_serial % foes.size() and poison > 0.0:
								world.damage_tag = "poison"
								world.damage_by = p
								if randf() < p.swing_dot_weight(e, "poison"):
									world.apply_poison(e, p.basic_atk() * poison * (p.poison_speed() if p.has_method("poison_speed") else 1.0), GameData.POISON_HIT_TIME)
				world.dots.update(world, 0.1)
				world._update_poison(0.1)
			var want: String = {"venom": "poison", "blood": "bleed", "ashes": "burn"}[pact]
			var got: = 0.0
			for tag in world.meter:
				if str(tag) == want or str(tag).begins_with(want + ":"):
					got += float(world.meter[tag].get("dmg", 0.0))
			out[want] = got / 60.0
			if pact == "venom":
				out["rate"] = flow / delay
				out["stacks"] = (foes[0] as Enemy).poison_stacks
			for e in foes:
				world.enemies.erase(e)
				e.queue_free()
			await get_tree().process_frame
		print("DOTREAL %d %s/%s pact=%s lv=%d rate=%.1f aspd=%.2f crit=%.2f x%.2f stacks=%d poison=%s bleed=%s burn=%s flow=%.2f delay=%.3f dur_over=%.2f skill_base=%.2f str=%.1f int=%.1f amp=%.2f basic=%s fire=%.2f" % [bi, cid, str(d.job), str(d.get("_pact", "")), 
			p.level, out.rate, p.aspd(), p.crit, p.crit_dmg, int(out.stacks), String.num_scientific(out.poison), String.num_scientific(out.bleed), String.num_scientific(out.burn), 
			p.swing_hits(), p.attack_delay(), maxf(0.0, GameData.DEX_DURATION * p.eff_stat("dex") + float(p._last_mods.get("duration", 0.0)) - GameData.DURATION_MAX), 
			p._skill_base, p.eff_stat("str"), p.eff_stat("int"), p._skill_amp, 
			String.num_scientific(p.basic_atk() * p.basic_mult * p.dmg_mult * p.swing_hits() / p.attack_delay() * (1.0 + p.crit * (p.crit_dmg - 1.0))), p.burn_crit()])
	get_tree().quit()







func _dotcmp_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	world.menus.auto_pick = true
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	p.pacts = []
	var kinds: = {"poison": ["venom", "diabolus_venom"], "bleed": ["blood", "vampire_blood"], "burn": ["ashes", "ifrit_flames"]}


	for setup in [[1, "pact", 6, false], [1, "pact", 20, false], [1, "pact", 6, true], [1, "pact", 20, true], 
			[1, "pact+set", 6, true], [1, "pact+set", 20, true], [1, "skill", 6, true], 
			[15, "pact+set", 6, true], [15, "pact+set", 20, true], [15, "skill", 6, true]]:
		for once in 1:
			for again in 1:
				var crowd: int = setup[0]
				var mode: String = setup[1]
				var rate: int = setup[2]
				var line: = ""
				for kind in kinds:
					for slot in ["acc1", "acc2", "shoes", "garment", "head", "shield", "armor", "weapon"]:
						p.equipment.slots[slot] = null
					if mode == "pact+set":
						var accs: = ["acc1", "acc2"]
						for pid in GameData.set_pieces(kinds[kind][1]):
							var slot: String = GameData.ITEMS[pid].slot
							p.equipment.slots[accs.pop_front() if slot == "acc" else slot] = Equipment.make(pid, 0)
					p.pacts = [] if mode == "skill" else [kinds[kind][0]]
					p.recompute()
					if setup[3]:
						p.crit = 1.0
						p.crit_dmg = 5.0
					world.dots.clear()
					world._poison_clear_all() if world.has_method("_poison_clear_all") else world.poisoned.clear()
					var list: Array = []
					for i in crowd:
						var e: = world.spawn_enemy(GameData.STAGES[world.stage_id].mvp if crowd == 1 else "poring", 
							p.position + Vector3(5 + (i % 5) * 1.2, 0, (i / 5) * 1.2), true, false)
						e.max_hp = 1e+18
						e.hp = e.max_hp
						e.hold = 9999.0
						e.brain = null
						e.element_override = "neutral"
						list.append(e)
					await get_tree().process_frame
					await get_tree().process_frame
					for e in list:
						e.hp = e.max_hp
					world.meter.clear()
					var atk: = p.basic_atk()
					var due: = 0.0
					for step in 1800:
						world.clock += 0.1
						due += rate * 0.1
						while due >= 1.0:
							due -= 1.0
							p.attack_serial += 1
							for e in list:
								world.damage_by = p
								if mode == "skill":
									world.damage_tag = "bash"
									match kind:
										"poison": world.apply_poison(e, 100.0 * GameData.POISON_DPS, GameData.POISON_HIT_TIME)
										"bleed": world.dots.bleed_on(world, e, 100.0, "bash", p)
										"burn": world.dots.burn_on(world, e, 100.0, "bash", p)
								else:

									match kind:
										"poison":
											world.damage_tag = "poison"
											if p.effects.has("poison_hit"):
												world.apply_poison(e, atk * float(p.effects.poison_hit), GameData.POISON_HIT_TIME)
										"bleed":
											if randf() < float(p.effects.get("bleed_hit", 0.0)):
												world.dots.bleed_on(world, e, atk, "bleed", p)
										"burn":
											if randf() < float(p.effects.get("burn_hit", 0.0)):
												world.dots.burn_on(world, e, atk, "burn", p)
						world.dots.update(world, 0.1)
						world._update_poison(0.1)
					var got: = 0.0
					for e in list:
						got += e.max_hp - e.hp
					line += "  %s=%.0f/s" % [kind, got / 180.0]
					for e in list:
						world.enemies.erase(e)
						e.queue_free()
					world.poisoned.clear()
					world.dots.clear()
				print("DOTCMP %s %s %d blows/s crit=%s x%.1f:%s" % ["boss" if crowd == 1 else "crowd15", mode, rate, str(p.crit), p.crit_dmg, line])
	get_tree().quit()






func _ifritset_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("mage")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	var ids: Array = GameData.set_pieces("ifrit_flames")


	for id in ids:
		var sl: String = GameData.ITEMS[id].slot
		p.equipment.slots["acc1" if sl == "acc" else sl] = Equipment.make(id, 0)
	p.recompute()
	var b: = world.spawn_enemy(GameData.STAGES[world.stage_id].mvp, p.position + Vector3(4, 0, 0), true, false)
	b.max_hp = 1e+18
	b.hp = b.max_hp
	b.hold = 999.0
	b.brain = null
	world.dots.burn_on(world, b, 100.0, "fire_bolt", p)
	b.burn_heat = 9
	world.dots.update(world, 0.5)
	await get_tree().create_timer(0.5, true, false, true).timeout
	world.dots.burn_on(world, b, 100.0, "fire_bolt", p)
	b.burn_heat = 20
	print("IFRIT   look: paused=%s running=%s meta=%s tick=%.2f time=%.2f" % [get_tree().paused, world.running, b.get_meta("burn_core", "-"), b.burn_tick, b.burn_time])

	print("IFRIT   look: own_fx_alpha=%.2f" % world.own_fx_alpha)
	world.own_fx_alpha = 1.0
	world.dots.update(world, 0.5)
	print("IFRIT   look: meta=%s" % b.get_meta("burn_core", "-"))
	for i in 5:
		await get_tree().create_timer(0.12, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/ifrit_%d.png" % [dir, i])
	world.enemies.erase(b)
	b.queue_free()
	for n in [0, 2, 4]:
		for slot in ["acc1", "acc2", "shoes", "garment", "head", "shield", "armor"]:
			p.equipment.slots[slot] = null
		for id in ids.slice(0, n):
			var slot: String = GameData.ITEMS[id].slot
			p.equipment.slots["acc1" if slot == "acc" else slot] = Equipment.make(id, 0)
		p.recompute()
		for kind in ["boss", "common"]:
			var got: = {}
			for on in [false, true]:
				var core: = float(p.effects.get("burn_core", 0.0))
				if not on:
					p.effects["burn_core"] = 0.0
				world.dots.clear()
				var e: = world.spawn_enemy(GameData.STAGES[world.stage_id].mvp if kind == "boss" else "poring", p.position + Vector3(6, 0, 0), true, false)
				e.max_hp = 1e+18
				e.hp = e.max_hp
				var bumps: = 0
				var was: = -1
				for i in 1800:
					world.clock += 0.1
					if i % 5 == 0:
						world.dots.burn_on(world, e, 100.0, "fire_bolt", p)
					world.dots.update(world, 0.1)
					var now: = int(e.get_meta("burn_core", -1))
					if was >= 0 and now > was:
						bumps += 1
					was = now
				got[on] = e.max_hp - e.hp
				print("IFRIT pieces=%d %s core=%.0f calor=%d steps=%d dealt=%.0f" % [n, kind, core if on else 0.0, e.burn_heat, bumps, got[on]])
				p.effects["burn_core"] = core
				world.enemies.erase(e)
				e.queue_free()
			print("IFRIT   pieces=%d %s: x%.3f with the eruptions" % [n, kind, float(got[true]) / maxf(1.0, float(got[false]))])
	get_tree().quit()






func _dreamaegis_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	var wear: = func(ids: Array):
		var accs: = ["acc1", "acc2"]
		for slot in ["acc1", "acc2", "shoes", "garment", "head", "shield", "armor", "weapon"]:
			p.equipment.slots[slot] = null
		for id in ids:
			var slot: String = GameData.ITEMS[id].slot
			if slot == "acc":
				slot = accs.pop_front()
			p.equipment.slots[slot] = Equipment.make(id, 0)
		p.recompute()
	var spawn: = func() -> Enemy:
		var e: = world.spawn_enemy(GameData.STAGES[world.stage_id].mvp, p.position + Vector3(4, 0, 0))
		e.max_hp = 1e+15
		e.hp = e.max_hp
		e.hold = 999.0
		e.brain = null
		return e
	var dream: Array = GameData.set_pieces("morpheus_dream")
	for n in [0, 2, 4]:
		wear.call(dream.slice(0, n))
		var boss: Enemy = spawn.call()
		var base: = 0.0
		for k in [0.0, 0.49, 0.5, 0.9]:

			world.damage_by = p
			world.stagger._of[boss.get_instance_id()] = {"v": 40.0 * k, "max": 40.0, "breaks": 0, "lock": 0.0, "gaps": {}}
			var hp: = boss.hp
			for i in 600:
				world.damage_by = p
				world.damage_tag = "bash"

				world.stagger._of[boss.get_instance_id()].v = 40.0 * k
				world.damage_enemy(boss, 100.0, Vector3.ZERO, "poison", "neutral", "bash")
			var got: = hp - boss.hp
			if k == 0.0:
				base = got
			print("DREAM pieces=%d gauge=%.2f dream=%.2f x%.3f" % [n, k, float(p.effects.get("dream_vuln", 0.0)), got / maxf(base, 1.0)])
		world.enemies.erase(boss)
		boss.queue_free()
	var aegis: Array = GameData.set_pieces("aegis_set")
	for n in [0, 2, 4]:
		wear.call(aegis.slice(0, n))
		for how in ["lucky", "guard", "taken"]:
			var boss: Enemy = spawn.call()
			var mob: = world.spawn_enemy("poring", p.position + Vector3(2, 0, 2), true, false)
			mob.max_hp = 1e+15
			mob.hp = mob.max_hp
			mob.hold = 999.0
			world.stagger.clear()
			world.meter.clear()
			p.aegis_charges = 0
			p._legend_cd["aegis"] = 1000000000.0

			await get_tree().process_frame
			await get_tree().process_frame
			var had: = float(p.effects.get("block", 0.0))
			var counted: = 0
			var at0: = mob.position
			for i in 40:
				world.clock += 0.3
				p._invuln = 0.0


				p.perfect_dodge = 1.0 if how == "lucky" else 0.0
				p.dodge = 0.0
				p.max_hp = 1000000000.0
				p.hp = p.max_hp
				p.effects["block"] = 50.0 if how == "guard" else 0.0
				var before: = p.aegis_charges
				p.take_damage(10.0, world, boss)
				if how == "guard" and i == 0:
					print("AEGIS   block chance=%.2f on an MVP x%.2f" % [p.block_chance(), GameData.MVP_BLOCK_MULT])
				counted += 1 if p.aegis_charges != before else 0
			p.effects["block"] = had
			var gz: = world.stagger.gauge(world, boss)
			print("AEGIS pieces=%d %s wave=%.1f charged=%d/40 left=%d meter=%.0f mob_hit=%s boss_gauge=%.2f" % [n, how, 
				float(p.effects.get("aegis_wave", 0.0)), counted, p.aegis_charges, float(world.meter.get("aegis", {}).get("dmg", 0.0)), 
				mob.hp < mob.max_hp, float(gz.k)])
			print("AEGIS   in reach=%d mob at %.1f m" % [world.enemies_in_radius(p.position, GameData.AEGIS_WAVE_RADIUS).size(), at0.distance_to(p.position)])
			for e in [boss, mob]:
				world.enemies.erase(e)
				e.queue_free()

	wear.call(aegis)
	for i in 16:
		var m: = world.spawn_enemy("poring", p.position + Vector3(cos(i * 0.7), 0, sin(i * 0.7)) * 3.0, true, false)
		m.max_hp = 1e+15
		m.hp = m.max_hp
	p.aegis_charges = GameData.AEGIS_WAVE_CHARGES - 1
	p._aegis_at = 0.0
	p.aegis_charge(world)
	await get_tree().create_timer(0.14, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/wave.png" % dir)
	get_tree().quit()





func _thorset_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	for pieces in [[], ["executioner_gloves", "punishment_shoes"], ["executioner_gloves", "punishment_shoes", "asprika", "imperial_ring"]]:
		for slot in ["acc1", "acc2", "shoes", "garment"]:
			p.equipment.slots[slot] = null
		var accs: = ["acc1", "acc2"]
		for id in pieces:
			var slot: String = GameData.ITEMS[id].slot
			if slot == "acc":
				slot = accs.pop_front()
			p.equipment.slots[slot] = Equipment.make(id, 0)
		p.recompute()
		world.stagger.clear()
		var boss: = world.spawn_enemy(GameData.STAGES[world.stage_id].mvp, p.position + Vector3(4, 0, 0))
		boss.max_hp = 1e+15
		boss.hp = boss.max_hp

		var near: Array = []
		for i in 3:
			var m: = world.spawn_enemy("poring", boss.position + Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * 2.0, true, false)
			if m != null:
				m.max_hp = 1e+15
				m.hp = m.max_hp
				m.hold = 999.0
				near.append(m)
		world.meter.clear()
		var breaks: = 0
		var was: = ""

		for step in 360:
			world.clock += 0.5
			world.damage_by = p
			for tag in ["basic", "bash", "magnum_break"]:
				world.damage_tag = tag
				world.damage_enemy(boss, 1000.0, Vector3.ZERO, "basic" if tag == "basic" else "skill", "neutral", tag)
			if boss.status == "stun" and was != "stun":
				breaks += 1
			was = boss.status
			if boss.status == "stun":
				boss.status_time = maxf(0.0, boss.status_time - 0.5)
				if boss.status_time <= 0.0:
					boss.clear_status()
		var bolt: = float(world.meter.get("thor_bolt", {}).get("dmg", 0.0))
		var total: = 0.0
		for k in world.meter:
			total += float(world.meter[k].get("dmg", 0.0))
		print("THORSET pieces=%d sets=%s breaks=%d bolt=%.0f total=%.0f bolt_share=%.1f%% stagger_hit=%.2f fill=%.2f thor=%.0f" % [pieces.size(), 
			p.equipment.active_sets([]), breaks, bolt, total, 100.0 * bolt / maxf(total, 1.0), 
			float(p.effects.get("stagger_hit", 0.0)), float(p.effects.get("wing_fill", 0.0)), float(p.effects.get("thor_bolt", 0.0))])
		var jumped: = 0.0
		for m in near:
			if is_instance_valid(m):
				jumped += m.max_hp - m.hp
				world.enemies.erase(m)
				m.queue_free()
		var elite: = world.spawn_enemy("poring", p.position + Vector3(-6, 0, 0), true, false)
		var elite_gauge: = false
		if elite != null:
			elite.def = (elite.def as Dictionary).duplicate()
			elite.def["elite"] = true
			elite_gauge = world.stagger.elite(world, elite)
			world.enemies.erase(elite)
			elite.queue_free()
		print("THORSET   bolt on the 3 around=%.0f (%.0f%% of the boss's)  elites on the gauge=%s" % [jumped, 100.0 * jumped / maxf(bolt * 3.0, 1.0), elite_gauge])
		world.enemies.erase(boss)
		boss.queue_free()



	var boss2: = world.spawn_enemy(GameData.STAGES[world.stage_id].mvp, p.position + Vector3(5, 0, 0))
	boss2.max_hp = 1e+15
	boss2.hp = boss2.max_hp
	boss2.hold = 999.0
	var crowd: Array = []
	for i in 8:
		var m: = world.spawn_enemy("poring", boss2.position + Vector3(cos(i * 0.8), 0, sin(i * 0.8)) * (2.5 + i * 0.5), true, false)
		if m != null:
			m.max_hp = 1e+15
			m.hp = m.max_hp
			m.hold = 999.0
			crowd.append(m)
	for brk in 3:
		world.damage_by = p
		world.damage_tag = "bash"
		world.damage_enemy(boss2, 5000.0, Vector3.ZERO, "skill", "neutral", "bash")
		boss2.clear_status()
		world.stagger._of[boss2.get_instance_id()]["lock"] = 0.0
		world.meter.clear()
		world.stagger.add(world, boss2, 1000000.0, "test", true)
		await get_tree().create_timer(0.15, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/storm_%d_a.png" % [dir, brk])
		await get_tree().create_timer(0.9, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/storm_%d_b.png" % [dir, brk])
		await get_tree().create_timer(2.5, true, false, true).timeout
		var on_crowd: = 0.0
		for m in crowd:
			if is_instance_valid(m):
				on_crowd += m.max_hp - m.hp
				m.hp = m.max_hp
		var st: Dictionary = world.stagger._of.get(boss2.get_instance_id(), {})
		print("THORSTORM break=%d bolts=%d gauge_max=%.0f stun=%s bolt=%.0f crowd=%.0f" % [brk + 1, int(st.get("thor", 0)), float(st.get("max", 0.0)), 
			boss2.status, float(world.meter.get("thor_bolt", {}).get("dmg", 0.0)), on_crowd])
	get_tree().quit()





func _hypernovice_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shot: = func(n: String):
		await get_tree().create_timer(0.6, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	if not Save.data.has("unlocked"):
		Save.data["unlocked"] = {}
	Save.data.unlocked["super_novice"] = true
	var lk: = Save.look("super_novice")
	lk["show"] = "hyper_novice"
	Save.set_look("super_novice", lk)
	print("HYPER looks=", GameData.job_looks("super_novice").map( func(e): return e.body), " shown=", GameData.shown_job("super_novice", lk).body)
	world.menus.show_char_make("super_novice")
	await shot.call("profile")
	world.menus.close()
	world.enter_town("super_novice")
	await shot.call("town")
	world.start_run("super_novice")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	world._cam_distance = 14.0
	print("HYPER lv%d body=%s" % [p.level, p.look.body])
	await shot.call("run_lv1")
	p.level = 19
	print("HYPER lv%d body=%s" % [p.level, p.look.body])
	p.level = 20
	print("HYPER lv%d body=%s weapon=%s" % [p.level, p.look.body, p.weapon_view()])
	await shot.call("run_lv20")
	get_tree().quit()




func _snbuild_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.set_sn_build({"skills": ["fire_bolt", "double_strafe", "heal", "mammonite"], "passives": ["owls_eye", "sword_mastery", "pushcart"]})
	var shot: = func(n: String):
		await get_tree().create_timer(0.5, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	world.menus._run_class = "super_novice"
	world.menus.show_sn_build( func(): world.menus.show_prep("prontera"))
	await shot.call("1_build")
	var sc: ScrollContainer = world.menus._root.find_children("*", "ScrollContainer", true, false)[0]
	sc.scroll_vertical = 300
	await get_tree().create_timer(0.3, true, false, true).timeout
	print("SNSCROLL before: ", sc.scroll_vertical)
	world.menus._sn_toggle("blessing", false)
	await get_tree().create_timer(0.4, true, false, true).timeout
	sc = world.menus._root.find_children("*", "ScrollContainer", true, false)[0]
	print("SNSCROLL after toggle: ", sc.scroll_vertical, " (was 300)")
	world.menus._sn_toggle("tracking", false)
	await shot.call("2_conflict")
	for i in 3:
		var r: Dictionary = world.menus._sn_random()
		print("SNRANDOM ", r.skills.size(), "/", r.passives.size(), " ammo=", GameData.sn_ammo(r.skills + r.passives), " ", r)
	Save.set_sn_build(world.menus._sn_random())
	world.menus.show_sn_build( func(): world.menus.show_prep("prontera"))
	await shot.call("2b_random")
	world.menus.show_prep("prontera")
	await shot.call("3_prep")

	world.menus.show_prep("prontera")
	world.start_run("super_novice")
	await get_tree().create_timer(0.8, true, false, true).timeout
	world.menus.close()
	world.player.pending_levels = 1
	world.menus.show_level_up(world.player.offered_choices())
	await get_tree().create_timer(1.0, true, false, true).timeout
	var hcs: = world.get_children().filter( func(n): return n is HoverCard)
	for c in world.menus._cards:
		var icons: Array = c.find_children("*", "TextureRect", true, false).filter( func(t): return t.has_meta("hover"))
		if not icons.is_empty() and not hcs.is_empty():
			hcs[0].test_target = icons[0]
			break
	await shot.call("7_levelup_hover")
	if not hcs.is_empty():
		hcs[0].test_target = null
	world.menus._grace = 0.0
	world.menus._pick(0)
	await get_tree().create_timer(0.1, true, false, true).timeout
	await shot.call("8_pick")
	world.abandon_run()
	get_tree().paused = false
	world.menus.show_char_make("super_novice")
	await shot.call("4_make")
	var look: = Save.look("super_novice").duplicate()
	look["cloth"] = 12
	look["gender"] = "f"
	Save.set_look("super_novice", look)
	world.menus.show_char_make("super_novice")
	await shot.call("5_make_dye")
	world.menus.show_class_select("super_novice")
	await shot.call("6_select")
	get_tree().quit()





func _monkcombo_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	GameData.set_meta("no_spawn", true)
	await get_tree().create_timer(1.0, true, false, true).timeout
	Save.data.rebirths["acolyte"] = 1
	world.set_stage("prontera")
	world.start_run("acolyte")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.3, true, false, true).timeout
	var p: Player = world.player
	p.level = 30
	p.job_change(1)
	print("COMBO job=%s skills=%s spheres_max=%d" % [p.job2.id, p.skills.keys(), p.sphere_max])
	var offered: = []
	for i in 30:
		p.offer = []
		for c in p.build_choices():
			if not offered.has(c.id):
				offered.append(c.id)
	print("COMBO offered without the steps: chain_combo=%s combo_finish=%s chain_crush=%s asura=%s call_spirits=%s" % [
		offered.has("chain_combo"), offered.has("combo_finish"), offered.has("chain_crush"), offered.has("asura_strike"), offered.has("call_spirits")])
	for id in ["chain_combo", "combo_finish", "chain_crush"]:
		for k in 5:
			p.add_skill(id)
	for k in 4:
		p.add_skill("triple_attack")
	p.recompute()
	p.max_hp = 99999.0
	p.hp = p.max_hp
	world._cam_distance = 16.0

	for i in 24:
		var a: = TAU * i / 24.0
		var e: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * (1.4 + (i % 3) * 0.8), true)
		if e != null:
			e.speed = 0.0
			e.max_hp = 30.0
			e.hp = e.max_hp
	await get_tree().create_timer(0.3, true, false, true).timeout
	var tgt: = world.nearest_enemy(p.position, 5.0)
	print("COMBO target=%s running=%s valid=%s busy=%s" % [tgt, world.running, world.hero_valid(p), p._combo_busy])
	world.monk_combo(p, tgt)
	for i in 16:
		await get_tree().create_timer(0.2, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/combo_%02d.png" % [dir, i])
	var top: = []
	for r in world.meter_sorted().slice(0, 8):
		top.append("%s=%d" % [r.tag, roundi(r.dmg)])
	print("COMBO meter=%s" % [top])
	get_tree().quit()




func _fxsheet_test(dir: String, list: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.8, true, false, true).timeout
	var p: Player = world.player
	for fx in list.split(","):
		var e: = RoEffect.spawn(world.fx_root, fx, p.position, 1.0, p)
		if e != null:
			e.loop = true
		for k in 3:
			await get_tree().create_timer(0.35, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [dir, fx, k])
		if e != null and is_instance_valid(e):
			e.queue_free()
	get_tree().quit()









func _towersave_test(hel: bool) -> void :
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	GameData.set_meta("no_spawn", true)
	world.start_run("archer")
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	p.job_change(0)
	for k in 5:
		p.add_skill("double_strafe")
	p.level = 80
	p.recompute()
	Save.add_tower_build(RunSave.hero_snapshot(world))
	world.abandon_run()
	var n: = Save.tower_builds().size()
	world.start_tower(n - 1, 1, hel)
	await wait.call(0.5)
	var t: TowerRun = world.tower
	p = world.player
	t.floor = 37
	t.best = 36
	t.blessings.append(str(GameData.TOWER_BLESSINGS.keys()[0]))
	t.wheel_buffs.append("fury")
	t.wheel_curses.append({"id": "curse_dull", "left": 2})
	if hel:
		t.hel.rules.assign(["fog", "portals"])
	var found: = p.equipment.roll_item(300.0, 1)
	p.equipment.bag.append(found)
	p.revives = 4
	world.time = 1234.0
	world.kills = 999
	world.run_mvps = 3
	var before: = [p.class_id, p.level, p.skills.keys(), t.floor, t.best, Array(t.blessings), t.wheel_buffs, str(t.wheel_curses), 
		Array(t.hel.rules) if hel else [], p.revives, p.equipment.bag.size(), world.time, world.kills, world.run_mvps]
	print("TOWERSAVE saved=%s builds=%d" % [RunSave.save(world), Save.tower_builds().size()])

	world.running = false
	print("TOWERSAVE resumed=%s" % RunSave.resume(world))
	t = world.tower
	p = world.player
	var bag_has: = p.equipment.bag.any( func(it): return it is Dictionary and str(it.id) == str(found.id) and str(it.get("trait", "")) == str(found.get("trait", "")) and int(it.get("slots", 0)) == int(found.get("slots", 0)) and not it.get("lent", false))
	var after: = [p.class_id, p.level, p.skills.keys(), t.floor, t.best, Array(t.blessings), t.wheel_buffs, str(t.wheel_curses), 
		Array(t.hel.rules) if hel else [], p.revives, p.equipment.bag.size(), world.time, world.kills, world.run_mvps]
	print("TOWERSAVE before=%s" % [before])
	print("TOWERSAVE after =%s" % [after])
	print("TOWERSAVE match=%s found_back=%s builds=%d (was %d) hel=%s file_tower=%s" % [str(before) == str(after), bag_has, 
		Save.tower_builds().size(), n - 1, t.hel != null, RunSave.info().get("tower") is Dictionary])
	for i in 40:
		if t.state != "rest":
			break
		await wait.call(0.5)
	print("TOWERSAVE floor_started state=%s floor=%d map=%s running=%s paused=%s menu=%s" % [t.state, t.floor, world.map.map_name, world.running, get_tree().paused, world.menus.mode()])
	world.abandon_run()
	print("TOWERSAVE cleared=%s" % ( not RunSave.exists()))
	get_tree().quit()







func _heltears_test() -> void :
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	GameData.set_meta("no_spawn", true)
	Save._tower()["top"] = maxi(Save.tower_top(), GameData.TOWER_FLOORS)
	print("HELTEARS hel_open=%s" % Save.hel_open())
	world.start_run("archer")
	world.menus.close()
	get_tree().paused = false
	Save.add_tower_build(RunSave.hero_snapshot(world))
	world.abandon_run()
	world.start_tower(Save.tower_builds().size() - 1, 1, true)
	await wait.call(0.5)
	var t: TowerRun = world.tower
	var had: = Save.material("hel_tear")
	var crumbs: = Save.material("star_crumb")
	for f in [40, 50, 100]:
		t._floor_done(f)
	print("HELTEARS profile tears +%d crumbs +%d  run tears %d crumbs %d coins %d" % [Save.material("hel_tear") - had, Save.material("star_crumb") - crumbs, 
		int(world.run_materials.get("hel_tear", 0)), int(world.run_materials.get("star_crumb", 0)), world.run_coins])
	t.best = 100
	world.time = 600.0
	world._end_run(false)
	await wait.call(1.0)
	var h: Dictionary = Save.history()[0] if not Save.history().is_empty() else {}
	print("HELTEARS history tower=%d hel=%s" % [int(h.get("tower", 0)), h.get("hel", null)])
	world.menus.close()

	world.menus._set_tower_hel(true)
	world.menus.tower_hel = false
	world.menus.show_tower()
	print("HELTEARS reopened hel=%s" % world.menus.tower_hel)
	world.menus._set_tower_hel(false)
	world.menus.tower_hel = false
	world.menus.show_tower()
	print("HELTEARS reopened after endless hel=%s" % world.menus.tower_hel)
	get_tree().quit()


func _tower_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])

	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	p.job_change(0)
	for id in ["bash", "magnum_break", "bowling_bash", "brandish_spear"]:
		for k in 5:
			p.add_skill(id)
	p.level = 60
	p.recompute()
	Save.add_tower_build(RunSave.hero_snapshot(world))
	print("TOWERTEST builds=%d" % Save.tower_builds().size())
	world.abandon_run()
	GameData.remove_meta("no_spawn")
	await wait.call(0.5)
	world.menus.show_server_select()
	await wait.call(1.5)
	await snap.call("00_worldmap")
	world.enter_town("swordsman", "tower_gate")
	await wait.call(4.0)
	await snap.call("01_gate")
	var guide: = world.town.npc_node("tower")
	if guide != null:
		world.town.hero.position = guide.position + Vector3(-1.5, 0, 1.0)
		world.place_camera(world.town.hero.position)
	await wait.call(1.0)
	await snap.call("01_gate_npc")


	var top0: = Save.tower_top()
	Save._tower()["top"] = 45
	world.menus.show_tower()
	await wait.call(0.8)
	await snap.call("02_lucile")
	world.menus._tower_confirm(Save.tower_builds()[0], 0, 41)
	print("TOWERTEST prompt checkpoints=%s" % str(Save.tower_checkpoints()))
	await wait.call(0.8)
	await snap.call("02b_confirm")
	Save._tower()["top"] = top0
	world.start_tower(0, 1)
	world.menus.auto_pick = true
	await wait.call(3.0)
	await snap.call("03_floor1")
	print("TOWERTEST floor=%d state=%s builds_left=%d map=%s" % [world.tower.floor, world.tower.state, Save.tower_builds().size(), world.map.map_name])

	var t: = world.tower
	var stairs_shot: = false
	for k in 60:
		await wait.call(0.5)

		if t.state == "climb" and t._stairs_at != Vector3.INF:
			if not stairs_shot:
				stairs_shot = true
				await wait.call(0.6)
				await snap.call("03b_stairs")
			world.player.position = t._stairs_at
		if t.state == "fight":
			t.need = 1
			for e in world.enemies.duplicate():
				if not e.is_boss:
					world.damage_enemy(e, 1000000000.0)
					break
		if world.player != null:
			world.player.hp = world.player.max_hp
		if t.floor == 4 and t.state in ["rest", "climb"]:
			t.floor = 10
		if t.floor >= 10 and t.state == "boss":
			break
	print("TOWERTEST reached floor=%d state=%s raid=%s top=%d power=%.2f checkpoints=%s" % [t.floor, t.state, world.raid.state, Save.tower_top(), Save.tower_power(), Save.tower_checkpoints()])
	await wait.call(1.0)
	await snap.call("04_floor10")

	world.raid.leave()
	await wait.call(0.5)
	world.menus.auto_pick = false
	t.floor = 20
	t.state = "boss"
	t._cleared()
	await wait.call(1.2)
	await snap.call("05_camp")
	if t._lucile != null:
		world.player.position = t._lucile.position + Vector3(1.0, 0, 0)
	await wait.call(1.0)
	await snap.call("06_camp_talk")
	print("TOWERTEST camp state=%s mode=%s" % [t.state, world.menus.mode()])

	world.menus.close()
	get_tree().paused = false
	world.altars.spawn("emperium", world.player.position + Vector3(2, 0, 0))
	await wait.call(0.3)
	var emp: Dictionary = world.altars.waiting.back()
	world.altars.waiting.erase(emp)
	world.altars._accept(emp)
	await wait.call(1.0)
	print("TOWERTEST emperium enemies=%d" % world.enemies.size())
	await snap.call("07_emperium")
	get_tree().quit()




func _pin_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	world.enter_town("swordsman")
	await wait.call(2.0)
	world.town.hero.position = world.town._at(Vector2i(156, 180))
	world.place_camera(world.town.hero.position)
	await wait.call(0.8)
	await snap.call("00_town")

	var shows: = {"01_sage": world.menus.show_sage, "02_refiner": world.menus.show_refiner, "03_kafra": world.menus.show_kafra, 
		"04_chef": world.menus.show_chef, "05_pacts": world.menus.show_pacts.bind("swordsman"), "06_socket": world.menus.show_socket, 
		"07_tower": world.menus.show_tower}
	for key in shows:
		shows[key].call()
		await wait.call(0.8)
		await snap.call(key)
		world.menus.close()

	var find_pin: = func() -> Button:
		for b in world.menus.find_children("*", "Button", true, false):
			if b.has_meta("tower_pin") and b.is_inside_tree() and not b.is_queued_for_deletion():
				return b
		return null
	Save.set_setting("tower_unlocked", false)
	var had: int = Save.max_danger()
	Save.data["max_danger"] = 1
	world.menus.show_server_select("swordsman")
	await wait.call(1.5)
	var pin: Button = find_pin.call()
	pin.pressed.emit()
	await wait.call(0.4)
	await snap.call("09_pin_locked")
	print("PINTEST locked open=%s" % Save.tower_open())
	Save.data["max_danger"] = maxi(had, GameData.TOWER_UNLOCK_DANGER)
	world.menus.show_server_select("swordsman")
	await wait.call(1.5)
	await snap.call("10_pin_ready")
	pin = find_pin.call()
	pin.pressed.emit()
	await wait.call(0.5)
	await snap.call("11_pin_opened")
	print("PINTEST opened open=%s" % Save.tower_open())
	await wait.call(1.0)
	pin = find_pin.call()
	print("PINTEST pin=%s" % (pin != null))

	pin.pressed.emit()
	await wait.call(0.8)
	await snap.call("12_tower_side")
	var ws: WorldSelect = null
	for n in world.menus.find_children("*", "", true, false):
		if n is WorldSelect:
			ws = n
	print("PINTEST side region=%s" % ws.region)
	ws._toggle_records()
	await wait.call(2.5)
	await snap.call("13_tower_board")
	ws._go_tower()
	await wait.call(5.0)
	print("PINTEST town=%s place=%s map=%s mode=%s" % [world.town != null, world.town.place if world.town != null else "-", 
		world.map.map_name, world.menus._mode])

	for y in range(84, 112, 2):
		var row: = ""
		for x in range(66, 88):
			row += "#" if world.map.is_walkable(world.map.cell_center(x, y)) else "."
		print("PINTEST y=%d %s" % [y, row])
	await snap.call("08_gate")
	get_tree().quit()




func _tower_art(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.close()
	world.hud.hide()
	for m in ["6@tower", "1@tower", "e_tower"]:
		world._load_map(m)
		var at: Vector3 = world.raid._find_open(world.map, 14.0)[0]
		at.y = world.map.height_at(at)
		for d in [22.0, 34.0]:
			world.place_camera(at, d)
			await get_tree().create_timer(1.2, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [dir, m, int(d)])
	get_tree().quit()



func _tower_build() -> int:
	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	p.job_change(0)
	for id in ["bash", "magnum_break", "bowling_bash", "brandish_spear"]:
		for k in 5:
			p.add_skill(id)
	p.level = 80
	p.recompute()
	Save.add_tower_build(RunSave.hero_snapshot(world))
	world.abandon_run()
	GameData.remove_meta("no_spawn")
	return Save.tower_builds().size() - 1










func _rushpay_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.set_setting("onboarded", true)
	Save.data.erase("rush_paid")
	Save.data["danger_best"] = {"payon": GameData.DANGER_HELL10}
	var rw = world.menus.RushWindow
	var mvps: = ["baphomet", "osiris", "mistress"]
	var week: String = rw.week_now()
	for step in [[50, week], [100, week], [100, week], [80, week], [150, week], [100, "1999-01"]]:
		var z0: = int(Save.data.zeny)
		var got: Dictionary = rw.pay(int(step[0]), mvps, str(step[1]))
		print("RUSHPAY lv=%d week=%s paid_level=%d zeny+%d got=%s" % [step[0], step[1], rw.paid_level(week), int(Save.data.zeny) - z0, JSON.stringify(got)])

	Save.data.rush_paid = {"week": week, "level": 150}
	world.enter_town("swordsman")
	await get_tree().create_timer(2.5, true, false, true).timeout
	world.board._cache["rush"] = {"week": week, "top": [], "me": {}, "players": 0, "now": 0, "ends": 302400, "_at": Time.get_ticks_msec()}

	var now: = int(Time.get_unix_time_from_system())
	var names: = ["Regret", "Nyx", "Lucille", "Brandon", "Heisenberg", "Yee", "Kibou", "Dan", "Corio", "Moonbathers"]
	var jobs: = ["lord_knight", "sniper", "high_wizard", "champion", "whitesmith", "paladin", "assassin_cross", "high_priest", "stalker", "clown"]
	var classes: = ["swordsman", "archer", "mage", "acolyte", "merchant", "swordsman", "thief", "acolyte", "thief", "archer"]
	var top: = []
	for i in names.size():
		top.append({"rank": i + 1, "name": names[i], "tag": "#A%d1F" % i, "class": classes[i], "job": jobs[i], "score": (150 - i * 9) * 100000, 
			"danger": 150 - i * 9, "mvps": 9 + i, "time": 380 + i * 23, "at": now - i * 40000, "title": "horde_champ" if i == 2 else "", "champ": i == 0, "me": false})
	for k in rw.JobBoard.keys():
		world.board._cache[str(k) + "|" + GameData.RUSH_STAGE] = {"month": week, "days_left": 3, "total": 412, "top": top, 
			"me": {"rank": 23, "class": "swordsman", "job": "lord_knight", "score": 6100000, "danger": 61, "mvps": 7, "time": 402, "at": now - 3600}, "_at": Time.get_ticks_msec() + 600000}
	_tower_build()
	rw.show(world.menus, "swordsman")
	await get_tree().create_timer(3.0, true, false, true).timeout
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(dir + "/rush_prizes.png")
		world.menus._wb_look(top[0], "#1  ·  Nv 150  ·  6:20")
		await get_tree().create_timer(0.8, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(dir + "/rush_look.png")
	get_tree().quit()


func _rush_test(dir: String, args: PackedStringArray) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	var boost: = float(args[args.find("--rush-boost") + 1]) if args.has("--rush-boost") else 1.0
	var secs: = float(args[args.find("--rush-secs") + 1]) if args.has("--rush-secs") else 150.0
	Save.set_setting("onboarded", true)

	Save.set_setting("hud_map", not args.has("--rush-nomap"))
	for st in GameData.STAGES:
		Save.data.stages[st] = true
	Save.data["danger_best"] = {"payon": 12}
	var idx: = _tower_build()

	if args.has("--rush-build"):
		var list: Array = JSON.parse_string(FileAccess.get_file_as_string(str(args[args.find("--rush-build") + 1])))
		Save.data.tower.builds = [list[int(args[args.find("--rush-build") + 2])].snap]
		idx = 0
	world.enter_town("swordsman")
	await wait.call(2.5)
	world.menus.show_teleporter("swordsman")
	await wait.call(1.0)
	await snap.call("01_nearq_locked")
	Save.data["danger_best"] = {"payon": GameData.DANGER_HELL10}
	world.menus.show_teleporter("swordsman")
	await wait.call(1.0)
	await snap.call("01_nearq")
	var week: = Player.iso_week(int(Time.get_unix_time_from_system()))
	var rows: = []
	for i in 16:
		rows.append({"rank": i + 1, "name": ["Regret", "Nyx", "Lucille", "Brandon", "Heisen", "Yee", "Kibou", "Dan", "Corio"][i % 9], "tag": "#A%d1F" % i, 
			"class": "archer", "job": "sniper", "level": 140 - i * 11, "score": (140 - i * 11) * 100000})
	world.board._cache["rush"] = {"week": week, "top": rows, "me": {"rank": 23, "level": 61}, "players": 412, 
		"now": 0, "ends": 302400, "_at": Time.get_ticks_msec()}
	Save.set_rush_best(week, 61)
	world.menus.RushWindow.show(world.menus, "swordsman")
	await wait.call(1.2)
	await snap.call("02_rush")

	var hc: Array = world.get_children().filter( func(n): return n is HoverCard)
	var judge_card: Array = world.menus.find_children("*", "PanelContainer", true, false).filter( func(c): return c.has_meta("hover") and str((c.get_meta("hover") as Dictionary).get("title", "")) == tr("Furioso y juicio"))
	if not hc.is_empty() and not judge_card.is_empty():
		hc[0].test_target = judge_card[0]
		await wait.call(1.0)
		await snap.call("02c_judge_hover")
		hc[0].test_target = null
	print("RUSH judge card=%d" % judge_card.size())
	if args.has("--rush-window-only"):
		get_tree().quit()
		return
	world.menus.close()
	world.start_boss_rush(idx)
	world.autopilot = true
	world.menus.auto_pick = true
	var r = world.boss_rush
	for k in 30:
		await wait.call(0.5)
		if r.state == "fight":
			break
	world.player.altar_mods["risk_dmg"] = float(world.player.altar_mods.get("risk_dmg", 0.0)) + boost - 1.0
	world.player.recompute()
	GameData.set_meta("tour_god", true)
	await wait.call(2.0)
	await snap.call("03_fight")

	for id in ["bubble_gum", "berserk_potion", "siegfried_token"]:
		world.use_power(id)
		world.player.powers[id] = 60.0
	await wait.call(0.6)
	await snap.call("03b_powers")

	if args.has("--rush-judge"):
		for k in 40:
			if r.state == "fight" and world.raid.boss != null:
				break
			await wait.call(0.25)

		if world.raid.boss != null:
			world.raid.boss.max_hp = 1e+30
			world.raid.boss.hp = 1e+30
		r._go_fury()
		r.t = GameData.RUSH_LIMIT + GameData.RUSH_JUDGE - 0.3
		GameData.set_meta("rush_judge_log", true)
		for i in 16:
			await wait.call(0.12)
			await snap.call("07_judge_%02d" % i)
			print("JUDGE frame %d at %d ms" % [i, Time.get_ticks_msec()])
		get_tree().quit()
		return

	if args.has("--rush-kill") and world.raid.boss != null:
		world.raid.boss.hp = 1.0
	var shots: = 0
	var last_level: = -1
	var t0: = Time.get_ticks_msec()
	var beats: = 0
	while r != null and is_instance_valid(r) and r.state != "done":
		await wait.call(0.25)


		beats += 1
		if beats % 8 == 0 and r.state == "fight":
			print("RUSHDEALT t=%.1f dealt=%s meter=%s core=%s fps=%d nodes=%d fx=%d" % [r.t, String.num_scientific(r.dealt), 
				String.num_scientific(world.party_dealt() - r._meter0), world._core_on, Engine.get_frames_per_second(), 
				Performance.get_monitor(Performance.OBJECT_NODE_COUNT), world.fx_root.get_child_count()])
		if r.level != last_level:
			last_level = r.level
			print("RUSH level=%d beaten=%d fights=%d mvp=%s t=%.1f run=%.0f jump=%d" % [r.level, r.beaten, r.fights, r.mvp, r.t, r.run_t, r.best_jump])
			if shots < 2 and r.state == "break":
				shots += 1
				await snap.call("04_break_%d" % shots)
		if r.fury and not GameData.has_meta("rush_fury_shot"):
			GameData.set_meta("rush_fury_shot", true)
			await snap.call("05_fury")
		if (Time.get_ticks_msec() - t0) / 1000.0 > secs and GameData.has_meta("tour_god"):
			GameData.remove_meta("tour_god")
			print("RUSH mortal now")
	await wait.call(2.5)
	await snap.call("06_result")
	print("RUSH END level=%d fights=%d time=%.0f" % [r.beaten if r != null else -1, r.fights if r != null else -1, r.run_t if r != null else -1.0])


	var n0: = Save.tower_builds().size()
	var rank_b: Button = null
	for b in world.menus.find_children("*", "Button", true, false):
		if b.text == tr("Rankear") and b.is_visible_in_tree():
			rank_b = b
	print("RUSH ASK rank_button=%s builds=%d" % [rank_b != null, n0])
	if rank_b != null:
		rank_b.pressed.emit()
		await wait.call(0.1)
		print("RUSH SPENT builds=%d" % Save.tower_builds().size())
		await wait.call(1.5)
		await snap.call("07_ranked")
		print("RUSH AFTER builds=%d" % Save.tower_builds().size())
	get_tree().quit()






func _rushsim(file: String, i: int, args: PackedStringArray) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("silent", true)
	Save.data.settings["damage_numbers"] = false
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(file))
	var d: Dictionary = list[i]
	for st in GameData.STAGES:
		Save.data.stages[st] = true
	Save.data["danger_best"] = {"payon": GameData.DANGER_HELL10}
	Save.data.tower.builds = [d.snap]
	world.start_boss_rush(0, false)
	world.autopilot = true
	world.menus.auto_pick = true
	Engine.time_scale = float(args[args.find("--rush-ts") + 1]) if args.has("--rush-ts") else 1.0
	var r = world.boss_rush
	var seen: = -1
	var fights: = 0
	var real_t: = Time.get_ticks_msec()
	while r != null and is_instance_valid(r) and r.state != "done":
		await get_tree().create_timer(0.2, true, false, true).timeout
		if r.fights != fights:
			fights = r.fights
			print("RUSHSIM q=%s fight=%d beat=%d in %ss dps=%s -> next=%d mvp=%s" % [str(d.q), r.fights, r.beaten, str(snappedf(r.t, 0.1)), String.num_scientific(r.dealt / maxf(0.25, r.t)), r.level, r.mvps.back()])
		if r.state == "fight" and r.level != seen:
			seen = r.level
		if (Time.get_ticks_msec() - real_t) > 900000:
			break
	print("RUSHSIM END q=%s wb_dps=%s job=%s class=%s lv=%s level=%d fights=%d time=%d jump=%d last_t=%s fury=%s" % [str(d.q), String.num_scientific(float(d.dps)), str(d.job), 
		str(d.snap.get("class", "")), str(d.snap.get("level", "")), r.beaten, r.fights, roundi(r.run_t), r.best_jump, str(snappedf(r.t, 0.1)), str(r.fury)])
	get_tree().quit()





func _climb_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	GameData.set_meta("tour_god", true)
	world.start_tower(_tower_build(), 22)
	world.menus.auto_pick = true
	var t: = world.tower
	var shot: = {}
	for k in 160:
		await wait.call(0.25)
		if t.state == "fight":
			if t.rule != "" and not shot.has("rule"):
				shot["rule"] = true
				await wait.call(0.6)
				print("CLIMBTEST floor=%d rule=%s need=%d" % [t.floor, t.rule, t.need])
				await snap.call("01_rule_%s" % t.rule)
			t.need = 1
			for e in world.enemies.duplicate():
				if not e.is_boss:
					world.damage_enemy(e, 1000000000000.0)
					break

		if t.floor == 26 and not shot.has("bless"):
			shot["bless"] = true
			world.menus.auto_pick = false
			await wait.call(1.4)
			await snap.call("02_blessing")
			print("CLIMBTEST blessing mode=%s" % world.menus._mode)
			if world.menus._mode == "tower_bless":
				world.menus._grace = 0.0
				world.menus._resume()
				t.take_blessing(world.player, "might")
			world.menus.auto_pick = true
		if t.floor == 27 and t.state == "fight" and not shot.has("map"):
			shot["map"] = true
			await wait.call(0.8)
			print("CLIMBTEST floor=%d map=%s blessings=%s dmg_mods=%s" % [t.floor, world.map.map_name, t.blessings, world.player.tower_mods])
			await snap.call("03_map2")
			break
	get_tree().quit()







func _reach_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	GameData.set_meta("tour_god", true)
	GameData.set_meta("no_spawn", true)
	for sid in ["thor", "ra_san", "culvert", "glast"]:
		world.set_stage(sid)
		world.start_run("thief")
		await wait.call(1.0)
		var m: RoMap = world.map
		var home: Vector3 = world.player.position
		var ok_portal: = 0
		var old_bad: = 0
		var trials: = 0
		for i in 40:
			var q: = m.find_point_around(home, 3.0, 30.0)
			if q == Vector3.INF:
				continue
			var t: = m.tile_of(q)
			var wall: = Vector2i(-1, -1)
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1)]:
				if not m.cell_walkable(t.x + d.x, t.y + d.y):
					wall = t + d
					break
			if wall.x < 0:
				continue
			trials += 1
			var inside: = m.cell_center(wall.x, wall.y)
			world.player.position = inside
			if not m.is_walkable(inside + Vector3(1.5, 0, 0)):
				old_bad += 1
			var p: Vector3 = world.raid._portal_point(inside)
			if m.is_walkable(p) and m.can_reach(p, q) and m._pocket_ok(m.tile_of(p)):
				ok_portal += 1
			if trials >= 15:
				break
		var ok_altar: = 0
		await wait.call(0.1)
		var us: = Time.get_ticks_usec()
		m.reachable_point(home, world.player.position)
		print("REACH %s reach built in %d us" % [sid, Time.get_ticks_usec() - us])
		for i in 5:
			world.altars.spawn("thor")
		var gap: = INF
		for a in world.altars.waiting:
			if m.is_walkable(a.pos) and m.can_reach(a.pos, world.player.position):
				ok_altar += 1
			for b in world.altars.waiting:
				if a != b:
					gap = minf(gap, Vector2(a.pos.x - b.pos.x, a.pos.z - b.pos.z).length())
		print("REACH %s field: portal ok %d/%d (old fallback in a wall %d) altars ok %d/%d min_gap %.1f" % [sid, ok_portal, trials, old_bad, ok_altar, world.altars.waiting.size(), gap])
		world.player.position = home
		_to_mvp(true)
		await wait.call(5.0)
		var raid = world.raid
		if raid.in_arena():
			var ok_exit: = 0
			for i in 12:
				raid._clear_portal()
				raid._return_portal = false
				raid.state = "won"
				var a: = TAU * i / 12.0
				raid._fell_at = raid.center + Vector3(cos(a), 0, sin(a)) * raid.radius * 0.5
				raid.offer_exits()
				var e: Vector3 = raid.portal_pos
				var far: = 99.0
				for pl in raid._pillars:
					far = minf(far, Vector2(pl.pos.x - e.x, pl.pos.z - e.z).length())
				var inside_ok: bool = Vector2(e.x - raid.center.x, e.z - raid.center.z).length() <= raid.radius - 0.9
				if world.map.is_walkable(e) and inside_ok and far >= 1.8 and world.map.can_reach(e, raid.center + Vector3(0, 0, raid.radius * 0.6)):
					ok_exit += 1
			print("REACH %s arena %s: exit ok %d/12 pillars %d" % [sid, world.map.map_name, ok_exit, raid._pillars.size()])
		else:
			print("REACH %s arena not entered (state %s)" % [sid, world.raid.state])
		world._end_run(false)
		await wait.call(1.0)
	get_tree().quit()






func _souls_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var Souls = load("res://scripts/core/souls.gd")
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	print("SOULS defs=%d excalibur=%s fx=%s" % [GameData.ITEMS.keys().filter( func(i): return GameData.ITEMS[i].has("soul_of")).size(), 
		Souls.soul_id("sacred_excalibur"), Equipment.item_effects({"id": "soul_sacred_excalibur"})])

	var uid: = "souls_test_1"
	var card: = "hydra_card"
	Save.data["eternal"] = {card: 1}
	Save.storage().append({"id": "sacred_excalibur", "slots": 0, "extra_slots": 1, "refine": 7, "cards": [], "grade": 2, "uid": uid, 
		"eternal": [card], "pot": {"tier": 3, "lines": [{"k": "dmg", "t": 3, "p": false}, {"k": "boss", "t": 2}, {"k": "hp", "t": 2}]}})
	Save.storage().append({"id": "infiltrator", "slots": 0, "extra_slots": 0, "refine": 0, "cards": [], "uid": "souls_test_2"})
	Save.storage().append({"id": "orc_hero_helm", "slots": 0, "extra_slots": 0, "refine": 0, "cards": [], "uid": "souls_test_3"})
	Save.set_loadout_slot("swordsman", "weapon", uid)
	for rc in ["swordsman", "thief", "archer"]:
		Save.data.rebirths[rc] = 1
	print("SOULS refund=%s eternal_free_before=%d" % [Souls.refund(Save.storage_item(uid)), Save.eternal_free(card)])
	var z0: = Save.zeny()
	var ori0: = Save.material("oridecon")
	var crumb0: = Save.material("star_crumb")
	var r: Dictionary = Souls.turn(uid)
	var lo: = Save.loadout("swordsman")
	print("SOULS turned ok=%s zeny+%d oridecon+%d crumbs+%d eternal_free=%d piece_gone=%s loadout=%s soul_in=%s" % [r.ok, Save.zeny() - z0, 
		Save.material("oridecon") - ori0, Save.material("star_crumb") - crumb0, Save.eternal_free(card), Save.storage_item(uid).is_empty(), 
		lo, str(lo.get("soul", "")) == str(r.soul.uid)])
	print("SOULS turn again=%s" % Souls.turn(uid).ok)

	print("SOULS block piece=%s" % world.menus._loadout_block("swordsman", Save.storage_item("souls_test_3"), "head"))

	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	var worn = p.equipment.slots.get("soul")
	print("SOULS run soul=%s fx_excalibur=%s splash=%s weapon=%s" % [worn.id if worn != null else "none", p.effects.get("u_excalibur", 0.0), 
		p.effects.get("splash", 0.0), p.equipment.slots.weapon.id])
	var found: = Equipment.make("orc_hero_helm", 0)
	print("SOULS found unique blocked=%s" % p.equipment.unique_blocked(found, "head"))
	world.menus.show_equipment("soul")
	await get_tree().create_timer(0.4, true, false, true).timeout
	await snap.call("01_equipment")
	world.menus.close()

	Souls.turn("souls_test_2")
	var isoul: = Save.storage().filter( func(s): return str(s.id) == "soul_infiltrator")
	Save.set_loadout_slot("thief", "soul", str(isoul[0].uid))
	world.start_run("thief")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	p = world.player
	var before: = p.effects.has("u_sonic")
	p.level = GameData.JOB_CHANGE_LEVEL
	p.job_change(0)
	p.recompute()
	print("SOULS thief job=%s u_sonic before=%s after=%s" % [p.equipment.job_id, before, p.effects.get("u_sonic", 0.0)])

	world.menus.show_altair_talk()
	await get_tree().create_timer(0.3, true, false, true).timeout
	await snap.call("02_altair")
	Save.storage().append({"id": "orc_hero_helm", "slots": 0, "extra_slots": 0, "refine": 4, "cards": [], "uid": "souls_test_4", 
		"pot": {"tier": 2, "lines": [{"k": "dmg", "t": 2}, {"k": "hp", "t": 1}, {"k": "hp", "t": 1}]}})
	world.menus._soul_pick = "souls_test_4"
	world.menus.show_souls()
	await get_tree().create_timer(0.3, true, false, true).timeout
	await snap.call("03_souls")
	world.menus.show_loadout("swordsman")
	await get_tree().create_timer(0.3, true, false, true).timeout
	await snap.call("04_loadout")

	var shop: Array = Souls.legend_shop("archer")
	Save.add_material("legend_coin", 20)
	var fb: = "soul_falken_blitz" if GameData.ITEMS.has("soul_falken_blitz") else str(shop[0])
	var coins0: = Save.material("legend_coin")
	print("SOULS shop archer=%d merchant=%d has_fb=%s buy=%s coins-%d" % [shop.size(), Souls.legend_shop("merchant").size(), shop.has(fb), 
		Souls.buy(fb), coins0 - Save.material("legend_coin")])
	var lsoul: = Save.storage().filter( func(s): return str(s.id) == fb)
	Save.set_loadout_slot("archer", "soul", str(lsoul[0].uid))
	print("SOULS legend block same piece=%s" % world.menus._loadout_block("archer", Equipment.make(str(GameData.ITEMS[fb].soul_of), 0), "weapon"))
	world.start_run("archer")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("SOULS archer soul=%s fx=%s" % [world.player.equipment.slots.get("soul").id if world.player.equipment.slots.get("soul") != null else "none", 
		Equipment.item_effects(world.player.equipment.slots.soul) if world.player.equipment.slots.get("soul") != null else {}])
	world.menus.show_legend_souls()
	await get_tree().create_timer(0.3, true, false, true).timeout
	await snap.call("05_legend_shop")
	world.menus._gear_tab = "souls"
	world.menus._album_tab = "gear"
	world.menus.show_album()
	await get_tree().create_timer(0.3, true, false, true).timeout
	await snap.call("06_album")

	Save.set_loadout_slot("mage", "soul", str(lsoul[0].uid))
	print("SOULS mage open=%s block=%s" % [GameData.soul_slot_open("mage"), world.menus._loadout_block("mage", lsoul[0], "soul")])
	world.start_run("mage")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("SOULS mage run soul=%s" % [world.player.equipment.slots.get("soul")])
	world.menus.show_equipment("weapon")
	await get_tree().create_timer(0.4, true, false, true).timeout
	await snap.call("07_equipment_shut")
	world.menus.close()
	world.menus.show_loadout("mage")
	await get_tree().create_timer(0.3, true, false, true).timeout
	await snap.call("08_loadout_shut")
	world.menus.close()

	var SoulIcon = load("res://scripts/core/soul_icon.gd")
	for sid in GameData.ITEMS:
		if GameData.ITEMS[sid].has("soul_of"):
			var st: Texture2D = SoulIcon.texture(str(GameData.ITEMS[sid].soul_of))
			if st != null:
				st.get_image().save_png("%s/icon_%s.png" % [dir, sid])
	print("SOULS done")
	get_tree().quit()













func _reflect_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	world.danger = 25
	world.time = 600.0
	var e: Enemy = world.spawn_enemy("poring", world.player.position + Vector3(6, 0, 0), true)
	var blow: = e.damage
	var hp: = e.max_hp
	var cap: = world.mob_hit_cap(1)
	print("REFLECT Infierno10 10:00 crowd blow=%.0f hp=%.0f cap_share=%.2f" % [blow, hp, cap])
	for f in [1, 50, 100, 150, 200, 250]:
		var b: = blow * pow(GameData.TOWER_DMG_STEP, f - 1)
		var h: = hp * pow(GameData.TOWER_HP_STEP, f - 1)
		var row: = []
		for mhp in [50000.0, 500000.0, 10000000.0]:
			var ov: = maxf(1.0, b / mhp)
			row.append("%.1fx->%.2fx" % [ov, GameData.reflect_over(ov)])
		print("REFLECT tower eff floor %d: blow=%d crowd_hp=%d  over->reflected (50k/500k/10M HP)=%s" % [f, int(b), int(h), row])
	get_tree().quit()




func _buildsui_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var made: = []
	for spec in [["swordsman", 0, 60], ["archer", 1, 75], ["mage", 0, 90], ["acolyte", 1, 99]]:
		world.start_run(str(spec[0]))
		world.menus.close()
		get_tree().paused = false
		await get_tree().create_timer(0.4, true, false, true).timeout
		var p: Player = world.player
		p.level = int(spec[2])
		p.job_change(int(spec[1]))
		p.pending_levels = 0
		await get_tree().create_timer(0.3, true, false, true).timeout
		world.menus.close()
		get_tree().paused = false
		var snap: = RunSave.hero_snapshot(world)
		Save.add_tower_build(snap)
		made.append(snap)
		world.abandon_run()
		world.menus.close()
		await get_tree().create_timer(0.3, true, false, true).timeout
	Save.set_build_label(made[1], "Mi sniper de Hel")
	Save.set_build_locked(made[3], true)
	world.menus.show_album()
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/album.png" % dir)
	world.menus._builds_manager(world.menus.show_album)
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/builds.png" % dir)
	world.menus._confirm_build_delete(made[0], func(): pass)
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/delete.png" % dir)
	for snap in made:
		Save.set_build_locked(snap, false)
	print("BUILDSUI builds=%d" % Save.tower_builds().size())
	get_tree().quit()






func _bulwark_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.8, true, false, true).timeout
	var p: Player = world.player
	p.equipment.slots["shield"] = Equipment.make("imperial_guard", 0)
	p.recompute()
	p.hp = p.max_hp
	print("BULWARK cannon=%s block=%.2f max_hp=%d floor_power=%s" % [Uniques.cannon(p), p.block_chance(), int(p.max_hp), 
		str([1, 3, 6].map( func(s): return int(Uniques.bulwark_power(p, s))))])
	var foes: Array[Enemy] = []
	for i in 14:
		var a: = TAU * i / 14.0
		var d: = 1.8 if i % 2 == 0 else 4.2
		var e: Enemy = world.spawn_enemy("poring" if i % 3 else "lunatic", p.position + Vector3(cos(a), 0, sin(a)) * d, true)
		e.max_hp = 1000000000.0
		e.hp = 1000000000.0
		e.speed = 0.0
		foes.append(e)
	var shot: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		var img: = get_viewport().get_texture().get_image()
		img.save_png("%s/%s.png" % [dir, name])
		var at: = world.camera.unproject_position(p.position)
		var w: = 220
		var h: = 110
		var r: = Rect2i(clampi(int(at.x) - w / 2, 0, img.get_width() - w), clampi(int(at.y) - 40, 0, img.get_height() - h), w, h)
		var z: = img.get_region(r)
		z.resize(w * 4, h * 4, Image.INTERPOLATE_NEAREST)
		z.save_png("%s/%s_zoom.png" % [dir, name])
	var kinds: = ["guard", "miss", "lucky", "guard", "evade", "aegis"]
	for i in 3:
		Uniques.bulwark_gain(world, p, kinds[i])
		await get_tree().create_timer(0.3, true, false, true).timeout
	print("BULWARK after 3 stops: ov_t=%.1f stage=%d energy=%d" % [float(p.uniq.get("ov_t", 0.0)), p.ov_stage, int(p.uniq.get("ov_energy", 0.0))])
	await get_tree().create_timer(0.2, true, false, true).timeout
	await shot.call("gauge_part")

	p.uniq["ov_t"] = 5.0 + 6.0 + 7.0 + 3.0
	Uniques.bulwark_gain(world, p, "guard")
	await get_tree().create_timer(0.7, true, false, true).timeout
	print("BULWARK stage=%d text=%s" % [p.ov_stage, p.ov_text])
	await shot.call("gauge_l3")
	p.uniq["ov_t"] = 60.0
	Uniques.bulwark_gain(world, p, "aegis")
	await get_tree().create_timer(0.15, true, false, true).timeout
	await shot.call("gauge_top_flash")
	await get_tree().create_timer(0.8, true, false, true).timeout
	print("BULWARK stage=%d text=%s" % [p.ov_stage, p.ov_text])
	await shot.call("gauge_top")
	var at0: = p.position
	var was_pos: = foes.map( func(e): return e.position.distance_to(at0))
	Engine.time_scale = 0.12
	Uniques.overload_fire(world, p)
	var marks: = [0.6, 1.6, 2.6, 3.3, 3.6, 4.0, 4.5, 5.2]
	var last: = 0.0
	for i in marks.size():
		await get_tree().create_timer(marks[i] - last, true, false, true).timeout
		last = marks[i]
		await shot.call("fire_%d" % i)
	Engine.time_scale = 1.0
	await get_tree().create_timer(1.0, true, false, true).timeout
	var hit: = 0
	var dealt: = 0.0
	var moved: = []
	for i in foes.size():
		var e: Enemy = foes[i]
		if e.hp < e.max_hp:
			hit += 1
			dealt += e.max_hp - e.hp
		moved.append("%.1f>%.1f" % [was_pos[i], e.position.distance_to(at0)])
	print("BULWARK fired: hit=%d/%d dealt=%d stage_after=%d energy=%d" % [hit, foes.size(), int(dealt), p.ov_stage, int(p.uniq.get("ov_energy", 0.0))])
	print("BULWARK moved ", moved)
	print("BULWARK calc ", world.meter_label("u_bulwark"))
	get_tree().quit()






func _bulwark_sim() -> void :
	while world.player == null or not world.running:
		await get_tree().create_timer(0.2, true, false, true).timeout
	var last: = world.time
	var fires: = 0
	var killed_all: = 0
	var caught_all: = 0
	while is_instance_valid(world) and world.running:
		await get_tree().create_timer(0.05, true, false, true).timeout
		var p: Player = world.player
		if p == null or not is_instance_valid(p):
			continue
		var sh = p.equipment.slots.get("shield")
		if sh == null or str(sh.id) != "imperial_guard":
			if p.equipment.usable_shield() or sh == null:
				p.equipment.slots["shield"] = Equipment.make("imperial_guard", 0)
				p.recompute()
		if int(world.time / 30.0) > int(p.get_meta("bw_min", -1)):
			p.set_meta("bw_min", int(world.time / 30.0))
			print("BWSIM t=%d lv=%d job=%s ov_t=%.1f stage=%d block=%.2f flee=%.2f lucky=%.2f hp=%d/%d alive=%d" % [world.time, p.level, 
				str(p.job2.get("id", p.class_id)), float(p.uniq.get("ov_t", 0.0)), p.ov_stage, p.block_chance(), p.dodge, p.perfect_dodge, 
				p.hp, p.max_hp, world.enemies.size()])
		if p.ov_stage < GameData.U_BW_STAGES or world.busy() or p.downed:
			continue
		var radius: = (GameData.U_BW_RADIUS + GameData.U_BW_RADIUS_STAGE * p.ov_stage) * sqrt(p.area_mult)
		var near: Array[Enemy] = []
		var hp: = []
		for e in world.enemies_in_radius(p.position, radius):
			if not e.dead and e.prop == "":
				near.append(e)
				hp.append(e.hp)
		var text: = p.ov_text
		var took: = world.time - last
		Uniques.overload_fire(world, p)
		await get_tree().create_timer(2.0, true, false, true).timeout
		var dead: = near.filter( func(e): return not is_instance_valid(e) or e.dead).size()
		var left: = []
		for i in near.size():
			if is_instance_valid(near[i]) and not near[i].dead:
				left.append(near[i].hp / maxf(1.0, hp[i]))
		hp.sort()
		fires += 1
		killed_all += dead
		caught_all += near.size()
		print("BWSIM t=%d lv=%d job=%s danger=%d took=%.0fs hit=%s caught=%d killed=%d (%.0f%%) crowd_hp_med=%s left_med=%s" % [
			world.time, p.level, str(p.job2.get("id", p.class_id)), world.danger, took, text.trim_prefix("b:"), near.size(), dead, 
			100.0 * dead / maxf(1.0, near.size()), str(int(hp[hp.size() / 2])) if not hp.is_empty() else "-", 
			"%.2f" % (left[left.size() / 2]) if not left.is_empty() else "-"])
		last = world.time
	print("BWSIM total fires=%d caught=%d killed=%d" % [fires, caught_all, killed_all])









func _offhand_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	var shield_id: = ""
	for id in GameData.ITEMS:
		if str(GameData.ITEMS[id].get("slot", "")) == "shield" and not GameData.ITEMS[id].get("legendary", false):
			shield_id = str(id)
			break
	var ok: = true
	for path in [0, 1]:
		world.start_run("thief")
		world.menus.close()
		get_tree().paused = false
		await get_tree().create_timer(0.3, true, false, true).timeout
		var p: Player = world.player
		var eq: = p.equipment
		eq.auto_upgrade = false


		var right: = "ginnungagap" if path == 1 else "damascus"
		eq.slots.weapon = Equipment.make(right, 1)
		eq.slots.shield = Equipment.make("grimtooth", 0)
		eq.fix_hands()
		var waiting: = str(eq.left_waiting.id) if eq.left_waiting is Dictionary else "-"
		var r: = eq.receive(Equipment.make(shield_id, 3))
		print("OFFHAND thief waiting=%s shield_pickup=%s left=%s" % [waiting, r.result, eq.slots.shield.id if eq.slots.shield != null else "-"])
		p.job_change(path)
		p.recompute()
		var job: = str(eq.job_id)
		var left: = str(eq.slots.shield.id) if eq.slots.shield != null else "-"
		print("OFFHAND %s after job: right=%s left=%s bag=%s" % [job, eq.slots.weapon.id, left, eq.bag.map( func(b): return str(b.id))])
		if job == "assassin":
			ok = ok and left == "grimtooth"
			if left != "grimtooth":
				continue


			eq.auto_upgrade = true
			r = eq.receive(Equipment.make(shield_id, 3))
			eq.equip_upgrades()
			p.recompute()
			print("OFFHAND assassin second shield=%s left=%s" % [r.result, eq.slots.shield.id])
			ok = ok and str(eq.slots.shield.id) == "grimtooth"

			var si: = eq.bag.find(eq.bag.filter( func(b): return str(b.id) == shield_id)[0])
			eq.equip_from_bag(si, "shield")
			p.recompute()
			var mid: = str(eq.slots.shield.id)
			var di: = eq.bag.find(eq.bag.filter( func(b): return str(b.id) == "grimtooth")[0])
			eq.equip_from_bag(di, "shield")
			p.recompute()
			print("OFFHAND assassin shield on=%s, dagger back=%s right=%s" % [mid, eq.slots.shield.id, eq.slots.weapon.id])
			ok = ok and mid == shield_id and str(eq.slots.shield.id) == "grimtooth" and str(eq.slots.weapon.id) == right
		else:

			var gi: = -1
			for i in eq.bag.size():
				if str(eq.bag[i].id) == "grimtooth":
					gi = i
			print("OFFHAND %s dagger in bag=%s offhand_fits=%s" % [job, gi >= 0, eq.offhand_fits(eq.bag[gi]) if gi >= 0 else false])
			ok = ok and gi >= 0 and not eq.offhand_fits(eq.bag[gi]) and str(eq.slots.weapon.id) == right
	print("OFFHAND result=%s" % ("OK" if ok else "FAIL"))
	get_tree().quit()


func _tkshield_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var shield_id: = ""
	for id in GameData.ITEMS:
		if str(GameData.ITEMS[id].get("slot", "")) == "shield" and not GameData.ITEMS[id].get("legendary", false):
			shield_id = str(id)
			break
	Save.remove_from_storage("tk_shield")
	Save.storage().append({"id": shield_id, "slots": 1, "extra_slots": 0, "refine": 7, "cards": [], "uid": "tk_shield"})
	Save.set_loadout_slot("taekwon", "shield", "tk_shield")
	world.menus.show_loadout("taekwon")
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/loadout.png" % dir)
	world.menus.close()
	world.start_run("taekwon")
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	await get_tree().create_timer(1.0, true, false, true).timeout

	p.effects["kick_fury"] = 0.02
	for i in 40:
		p.kick_landed(world)
	print("TKSHIELD kick_streak=%d (cap %d)" % [p.kick_streak, GameData.KICK_FURY_MAX + int(p.effects.get("kick_cap", 0.0))])
	print("TKSHIELD start weapon=%s shield=%s usable=%s block=%s" % [str(p.equipment.slots.weapon.id if p.equipment.slots.weapon != null else ""), 
		str(p.equipment.slots.shield.id if p.equipment.slots.get("shield") != null else ""), str(p.equipment.usable_shield()), str(p.block_chance())])
	for j in [0, 1]:
		var w: = p
		w.equipment.job_id = ""
		w.job_change(j)
		await get_tree().create_timer(0.5, true, false, true).timeout
		world.menus.close()
		get_tree().paused = false
		print("TKSHIELD job=%s weapon=%s shield=%s" % [str(w.job2.get("id", "")), str(w.equipment.slots.weapon.id if w.equipment.slots.weapon != null else ""), 
			str(w.equipment.slots.shield.id if w.equipment.slots.get("shield") != null else "")])
		if j == 0:
			world.menus.show_equipment("shield")
			await get_tree().create_timer(0.5, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/run_equipment.png" % dir)
			world.menus.close()
			get_tree().paused = false
		break

	world.abandon_run()
	world.menus.close()
	world.start_run("taekwon")
	world.menus.close()
	get_tree().paused = false
	var sl: Player = world.player
	sl.job_change(1)
	world.menus.close()
	get_tree().paused = false
	sl.effects["kick_fury"] = 0.02
	for i in 40:
		sl.kick_landed(world)
	print("TKSHIELD soul_linker job=%s weapon=%s kick_streak=%d" % [str(sl.job2.get("id", "")), str(sl.equipment.slots.weapon.id if sl.equipment.slots.weapon != null else ""), sl.kick_streak])
	Save.set_loadout_slot("taekwon", "shield", "")
	print("TKSHIELD done")
	get_tree().quit()





func _calc_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)

	if "--en" in OS.get_cmdline_user_args():
		TranslationServer.set_locale("en")
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("thief")
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	get_tree().process_frame.connect( func():
		if is_instance_valid(p):
			p.hp = p.max_hp)
	p.job_change(0)
	p.level = 150
	p.stats["str"] = 250
	p.stats["agi"] = 80
	p.skills["envenom"] = {"level": 10, "cd": 0.0}
	p.album_cards.append("hornet_card")
	p.recompute()
	world.menus.auto_pick = true
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.close()
	get_tree().paused = false

	GameData.set_meta("no_spawn", true)
	for e in world.enemies.duplicate():
		world.damage_enemy(e, 1e+15)
	var dummy: Enemy = world.spawn_enemy("training_dummy", p.position + Vector3(1.5, 0, 0), true)
	if dummy != null:
		dummy.max_hp = 1e+18
		dummy.hp = 1e+18
	await get_tree().create_timer(12.0, true, false, true).timeout



	var specials: = [["u_owl", "wind"], ["hindsight", "fire"], ["reflect_shield", "neutral"], ["homun_lif", "neutral"]]
	for i in 6:
		for sp in specials:
			world.damage_tag = str(sp[0])
			world.damage_by = p
			world.damage_enemy(dummy, 120.0, Vector3.ZERO, "skill", str(sp[1]), str(sp[0]))
		world._meter_add("lex_aeterna", 900.0, "holy", false, dummy)
		await get_tree().process_frame
	world.damage_tag = "basic"
	print("CALC rows %s" % str(world.meter.keys()))
	world.menus.close()
	get_tree().paused = false
	var md = world.meter_details
	md.open("damage")
	for row in ["basic", "envenom", "proc:envenom", "poison:envenom", "u_owl", "hindsight", "reflect_shield", "homun_lif", "lex_aeterna"]:
		if not world.meter.has(row):
			print("CALC no row %s (rows: %s)" % [row, str(world.meter.keys())])
			continue
		md._sel = row
		world.calc_watch = row
		world.calc_last = {}

		if row in ["u_owl", "hindsight", "reflect_shield", "homun_lif"]:
			world.damage_tag = row
			world.damage_by = p
			world.damage_enemy(dummy, 120.0, Vector3.ZERO, "skill", "neutral", row)
			world.damage_tag = "basic"
		await get_tree().create_timer(4.0 if row.begins_with("proc") else 1.5, true, false, true).timeout
		md._rebuild()
		await get_tree().create_timer(0.3, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/calc_%s.png" % [dir, row.replace(":", "_")])
		print("CALC %s last=%s" % [row, str(world.calc_last.get("final", -1))])
	print("CALC done")
	get_tree().quit()





func _storechips_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var snap: = func(name: String) -> void :
		await get_tree().create_timer(0.5, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	var pool: = GameData.ITEMS.keys().filter( func(id): return str(GameData.ITEMS[id].get("slot", "")) in ["weapon", "armor", "garment", "shoes", "head", "acc", "shield", "mid", "low"] and not GameData.ITEMS[id].has("soul_of"))
	for i in 120:
		Save.storage().append({"id": str(pool[(i * 7) % pool.size()]), "slots": 0, "extra_slots": 0, "refine": i % 11, "cards": [], "uid": "sc_%d" % i})
	for chips in [false, true]:
		Save.set_setting("store_slot_chips", chips)
		world.menus.close()
		world.menus.show_loadout("swordsman")
		await snap.call("loadout_%s" % ("chips" if chips else "list"))
		world.menus.close()
		world.menus._refiner_mode = "refine"
		world.menus.show_refiner()
		await snap.call("nakurusa_%s" % ("chips" if chips else "list"))
	Save.set_setting("store_slot_chips", false)
	print("STORECHIPS done")
	get_tree().quit()




func _tradeamount_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus._trade_amount(4243, func(n: int): print("TRADEAMOUNT put %d" % n))
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/amount.png" % dir)
	var spins: = world.menus._root.find_children("*", "SpinBox", true, false)
	if not spins.is_empty():
		var le: LineEdit = (spins[0] as SpinBox).get_line_edit()
		le.text = "100"
		le.text_submitted.emit("100")
	await get_tree().create_timer(0.3, true, false, true).timeout
	print("TRADEAMOUNT done spins=%d" % spins.size())
	get_tree().quit()






func _procui_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	get_tree().process_frame.connect( func():
		if is_instance_valid(p):
			p.hp = p.max_hp)
	p.album_cards.append("dark_lord_card")
	p.album_cards.append("owl_baron_card")

	p.job_change(0)
	p.level = 200
	p.stats["str"] = 300
	p.stats["vit"] = 120
	p.recompute()
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.close()
	get_tree().paused = false
	var hcs: = world.get_children().filter( func(n): return n is HoverCard)
	var hc: HoverCard = hcs[0] if not hcs.is_empty() else null
	for cid in ["dark_lord_card", "owl_baron_card"]:
		for l in world.menus._proc_live(GameData.CARDS[cid]):
			print("PROCUI %s %s" % [cid, str(l[0])])
		var b: = Button.new()
		b.text = "  hover  "
		b.position = get_viewport().get_visible_rect().size * Vector2(0.3, 0.7)
		b.size = Vector2(80, 30)
		b.set_meta("hover", world.menus._card_hover(cid))
		add_child(b)
		await get_tree().process_frame
		if hc != null:
			hc.test_target = b
		await get_tree().create_timer(0.8, true, false, true).timeout
		await snap.call("card_" + cid)
		if hc != null:
			hc.test_target = null
		b.queue_free()
		await get_tree().create_timer(0.2, true, false, true).timeout

	p.add_power("steel_body", 30.0)
	for l in world.menus._proc_live(GameData.CARDS["dark_lord_card"]):
		print("PROCUI steel %s" % str(l[0]))

	Save.set_setting("hold_levels", true)
	p.pending_levels = 2
	for i in 2:
		world.held_chests.append({"results": [], "tier": 1, "title": "Cofre", "sprite": ""})
	await get_tree().create_timer(0.6, true, false, true).timeout
	await snap.call("pills_both")
	print("PROCUI pills held=%s chest=%s" % [str(world.hud._held_button.visible), str(world.hud._chest_button.visible)])
	var ev: = InputEventKey.new()
	ev.keycode = KEY_TAB
	ev.shift_pressed = true
	ev.pressed = true
	world._unhandled_input(ev)
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("PROCUI shift_tab chests_left=%d mode=%s pending=%d" % [world.held_chests.size(), str(world.menus._mode), p.pending_levels])
	await snap.call("after_shift_tab")
	Save.set_setting("hold_levels", false)
	print("PROCUI done")
	get_tree().quit()





func _steelcap_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("acolyte")
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	p.skills["steel_body"] = {"level": 5, "cd": 99.0}
	for dex in [0, 3, 50]:
		p.stats["dex"] = dex
		p.recompute()
		print("STEELCAP dex=%d mult=%.2f card=%s" % [dex, p.buff_mult_for("guard", "steel_body"), 
			world.menus._skill_diff("steel_body", 5, 5, true).replace("""
""", " | ")])
	print("STEELCAP done")
	get_tree().quit()




func _townbonus_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.show_loading( func(): world.enter_town("swordsman"), [Town.MAP])
	for i in 600:
		if world.town != null:
			break
		await get_tree().process_frame
	await get_tree().create_timer(2.0, true, false, true).timeout
	world.menus.show_town_menu()
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/1_menu.png" % dir)
	world.menus.BonusSummary.open(world.menus, world.menus.BonusSummary.of_class("swordsman"))
	await get_tree().create_timer(0.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/2_summary.png" % dir)
	print("TOWNBONUS done")
	get_tree().quit()




func _soulicon_dump(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(0.5, true, false, true).timeout
	var SoulIcon = load("res://scripts/core/soul_icon.gd")
	for id in ["juperos_railgun", "crescent_scythe"]:
		var t: Texture2D = SoulIcon.texture(id)
		if t != null:
			var img: = t.get_image()
			img.resize(img.get_width() * 4, img.get_height() * 4, Image.INTERPOLATE_NEAREST)
			img.save_png("%s/soul_%s.png" % [dir, id])
			print("SOULICON ", id)
	get_tree().quit()


func _soulsui_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var Souls = load("res://scripts/core/souls.gd")
	var m: Menus = world.menus
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	for rc in ["swordsman", "thief", "archer"]:
		Save.data.rebirths[rc] = 1


	var shop: Array = Souls.legend_shop("swordsman")
	var seen_ids: = []
	for i in shop.size():
		var src: = str(GameData.ITEMS[shop[i]].soul_of)
		if i % 2 == 0:
			Save.mark_seen("items", src)
			seen_ids.append(shop[i])
	var stored_src: = str(GameData.ITEMS[shop[1]].soul_of) if shop.size() > 1 else ""
	if stored_src != "":
		Save.storage().append({"id": stored_src, "slots": 0, "extra_slots": 0, "refine": 0, "cards": [], "uid": "soulsui_leg"})
		Save._seen_stored()
	print("SOULSUI shop swordsman=%d seen=%d stored_seen=%s" % [shop.size(), seen_ids.size(), Save.has_seen("items", stored_src)])

	Save.storage().append({"id": "orc_hero_helm", "slots": 0, "extra_slots": 0, "refine": 4, "cards": [], "uid": "soulsui_1", 
		"pot": {"tier": 2, "lines": [{"k": "dmg", "t": 2}, {"k": "hp", "t": 1}, {"k": "hp", "t": 1}]}})
	Save.storage().append({"id": "sacred_excalibur", "slots": 0, "extra_slots": 1, "refine": 7, "cards": [], "grade": 2, "uid": "soulsui_2"})
	Save.storage().append({"id": "infiltrator", "slots": 0, "extra_slots": 0, "refine": 0, "cards": [], "uid": "soulsui_3"})
	Save.storage().append({"id": "moonlight_dagger", "slots": 0, "extra_slots": 0, "refine": 0, "cards": [], "uid": "soulsui_4"})
	Save.set_loadout_slot("swordsman", "head", "soulsui_1")
	Souls.turn("soulsui_3")
	Save.add_zeny(5000000)
	if "--soulsui-ref" in OS.get_cmdline_user_args():
		m.show_star_smith()
		await wait.call(0.6)
		await snap.call("00_ref_star")
		m.show_gacha()
		await wait.call(0.6)
		await snap.call("00_ref_gacha")
		m._album_tab = "gear"
		m._gear_tab = "unique"
		m.show_album()
		await wait.call(0.4)
		await snap.call("00_ref_album_uniques")

	m.show_altair_talk()
	await wait.call(0.4)
	await snap.call("01_altair")
	m._soul_pick = "soulsui_1"
	m._soul_armed = ""
	m.show_souls()
	await wait.call(0.4)
	await snap.call("02_souls_pick")
	m._soul_armed = "soulsui_1"
	m.show_souls()
	await wait.call(0.3)
	await snap.call("03_souls_armed")
	m._soul_pick = "soulsui_2"
	m._soul_armed = ""
	m.show_souls()
	await wait.call(0.3)
	await snap.call("04_souls_weapon")

	Save.add_material("legend_coin", 25)
	m._ls_slot = ""
	m._ls_query = ""
	m.show_legend_souls()
	await wait.call(0.4)
	await snap.call("05_shop_all")

	if m._ls_list != null and m._ls_list.get_child_count() > 0:
		var row: Control = m._ls_list.get_child(0)
		m._touch_now = true
		row.mouse_entered.emit()
		m._touch_now = false
		await wait.call(0.3)
		await snap.call("06_shop_hover")
		m._hide_item_hover()
	m._ls_slot = "weapon"
	m.show_legend_souls()
	await wait.call(0.3)
	await snap.call("07_shop_weapon")
	m._ls_slot = ""
	m._ls_query = "crit"
	m.show_legend_souls()
	await wait.call(0.3)
	await snap.call("08_shop_search")
	m._ls_query = ""

	var unseen: = ""
	for sid in shop:
		if not seen_ids.has(sid) and str(GameData.ITEMS[sid].soul_of) != stored_src:
			unseen = str(sid)
			break
	var c0: = Save.material("legend_coin")
	print("SOULSUI buy unseen %s=%s coins-%d" % [unseen, Souls.buy(unseen) if unseen != "" else "-", c0 - Save.material("legend_coin")])
	var bought: = str(seen_ids[0]) if not seen_ids.is_empty() else ""
	print("SOULSUI buy seen %s=%s" % [bought, Souls.buy(bought) if bought != "" else "-"])
	m.show_legend_souls(tr("%s está en tu almacén. Póntela en el hueco de alma del equipo inicial.") % tr(str(GameData.ITEMS[bought].name)) if bought != "" else "", true)
	await wait.call(0.3)
	await snap.call("09_shop_bought")

	while Save.material("legend_coin") > 3:
		Save.use_material("legend_coin")
	m.show_legend_souls()
	await wait.call(0.3)
	await snap.call("10_shop_poor")

	m._album_tab = "gear"
	m._gear_tab = "souls"
	m.show_album()
	await wait.call(0.4)
	await snap.call("11_album_souls")

	var us: = Save.storage().filter( func(s): return str(s.id) == "soul_infiltrator")
	if not us.is_empty():
		Save.set_loadout_slot("thief", "soul", str(us[0].uid))
	var ls: = Save.storage().filter( func(s): return str(s.id) == bought)
	if not ls.is_empty():
		Save.set_loadout_slot("swordsman", "head", "")
		Save.set_loadout_slot("swordsman", "soul", str(ls[0].uid))
	m.show_loadout("swordsman")
	await wait.call(0.4)
	await snap.call("12_loadout")
	world.start_run("swordsman")
	m.close()
	get_tree().paused = false
	await wait.call(0.6)
	m.show_equipment("soul")
	await wait.call(0.4)
	await snap.call("13_equipment_soul")
	m.close()
	world._end_run(false)
	await wait.call(0.8)

	for uid in ["soulsui_1", "soulsui_2", "soulsui_4"]:
		Save.remove_from_storage(uid)
	m.show_souls()
	await wait.call(0.3)
	await snap.call("14_souls_none")
	print("SOULSUI done")
	get_tree().quit()









func _harmonyui_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	var hcs: = world.get_children().filter( func(n): return n is HoverCard)
	var hc: HoverCard = hcs[0] if not hcs.is_empty() else null

	var hover: = func(name: String, ctrl: Control, info: Dictionary) -> void :
		var b: Button = null
		if ctrl == null:
			b = Button.new()
			b.text = "  hover  "
			b.position = get_viewport().get_visible_rect().size * Vector2(0.5, 0.78)
			b.size = Vector2(80, 30)
			b.set_meta("hover", info)
			add_child(b)
			ctrl = b
		await get_tree().process_frame
		if hc != null:
			hc.test_target = ctrl
		await wait.call(0.45)
		await snap.call(name)
		if hc != null:
			hc.test_target = null
		if b != null:
			b.queue_free()
		await wait.call(0.15)


	var harmony_ctrl: = func() -> Control:
		for n in world.menus._root.find_children("*", "Control", true, false):
			var c: = n as Control
			if c.is_visible_in_tree() and (c.has_meta("harmony_ui") or "rmon" in c.tooltip_text):
				return c
		return null
	var pick: = func(slot: String) -> String:
		for id in GameData.ITEMS:
			var d: Dictionary = GameData.ITEMS[id]
			if str(d.slot) == slot and not d.get("legendary", false) and not d.get("unique", false) and not d.get("face", false)\
			and not d.get("fixed", false) and not d.get("wings", false) and not d.has("soul_of")\
			and (slot != "weapon" or str(d.get("class", "")) == "swordsman"):
				return str(id)
		return ""
	var kinds: = {"weapon": "weapon", "armor": "armor", "shield": "shield", "garment": "garment", "shoes": "shoes", "head": "head", "acc1": "acc", "acc2": "acc"}
	Save.add_material("elunium", 200000)
	Save.add_material("oridecon", 200000)
	Save.add_material("hd_elunium", 500)
	Save.add_material("hd_oridecon", 500)
	Save.add_zeny(2000000000)


	var pool: = GameData.ITEMS.keys().filter( func(id): return str(GameData.ITEMS[id].get("slot", "")) in ["armor", "garment", "shoes", "head", "acc", "shield"] and not GameData.ITEMS[id].has("soul_of"))
	for i in 490:
		Save.storage().append({"id": str(pool[i % pool.size()]), "slots": 0, "extra_slots": 0, "refine": i % 11, "cards": [], "grade": i % 4, "uid": "hui_fill_%d" % i})

	Save.remove_from_storage("hui_spare")
	Save.storage().append({"id": pick.call("armor"), "slots": 2, "extra_slots": 0, "refine": 10, "cards": [], "grade": 2, "uid": "hui_spare"})
	var cases: = [["1_none", {"weapon": 3, "armor": 3, "shield": 2, "garment": 2, "shoes": 0, "head": 1, "acc1": 2, "acc2": 2}, "shoes"], 
		["2_C", {"weapon": 4, "armor": 4, "shield": 3, "garment": 2, "shoes": 3, "head": 3, "acc1": 4, "acc2": 3}, "garment"], 
		["3_B", {"weapon": 5, "armor": 5, "shield": 4, "garment": 4, "shoes": 3, "head": 4, "acc1": 4, "acc2": 4}, "shoes"]]
	for c in cases:
		var grades: Dictionary = c[1]
		for k in kinds:
			var uid: = "hui_%s" % k
			Save.remove_from_storage(uid)
			Save.storage().append({"id": pick.call(kinds[k]), "slots": 1, "extra_slots": 0, "refine": 10, "cards": [], "grade": int(grades[k]), "uid": uid})
			Save.set_loadout_slot("swordsman", k, uid)
		print("HARMONYUI %s loadout=%s" % [c[0], Equipment.loadout_harmony("swordsman")])

		world.menus.close()
		world.menus._refiner_mode = "grade"
		world.menus._refine_uid = "hui_%s" % c[2]
		world.menus.show_refiner()
		await wait.call(0.4)
		await snap.call("%s_nakurusa" % c[0])
		if c[0] == "2_C":
			world.menus._refine_uid = "hui_spare"
			world.menus.show_refiner()
			await wait.call(0.3)
			await snap.call("%s_nakurusa_unworn" % c[0])
			world.menus._refine_uid = "hui_weapon"
			world.menus.show_refiner()
			await wait.call(0.3)
			await snap.call("%s_nakurusa_weapon" % c[0])

		world.menus.close()
		world.menus.show_loadout("swordsman")
		await wait.call(0.4)
		await snap.call("%s_loadout" % c[0])
		var hctrl: Control = harmony_ctrl.call()
		print("HARMONYUI %s loadout harmony control=%s" % [c[0], hctrl])
		if hctrl != null:
			await hover.call("%s_loadout_hover" % c[0], hctrl, {})

		var arm: = Save.storage_item("hui_armor")
		await hover.call("%s_item_hover" % c[0], null, world.menus._item_hover(arm, world.menus._owner_feet("hui_armor")))

	var HV = load("res://scripts/ui/harmony_view.gd")
	var few: = {}
	var two: = {}
	var tops: = {}
	for k in ["armor", "garment", "shoes", "head"]:
		few[k] = {"id": pick.call(kinds[k]), "slots": 0, "refine": 10, "cards": [], "grade": 3}
	for k in GameData.HARMONY_SLOTS:
		two[k] = {"id": pick.call(kinds[k]), "slots": 0, "refine": 10, "cards": [], "grade": 2 if k in ["shoes", "acc2"] else 4}
		tops[k] = {"id": pick.call(kinds[k]), "slots": 0, "refine": 10, "cards": [], "grade": 5}
	for pair in [["few", few], ["two_lag", two], ["all_S", tops]]:
		var hst: Dictionary = HV.state(pair[1])
		print("HARMONYUI hint %s level=%d lag=%d: %s" % [pair[0], hst.level, hst.lag, HV.hint_text(hst)])

	world.menus.close()
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await wait.call(0.8)
	var p: Player = world.player
	print("HARMONYUI run harmony=%d of %s" % [p.harmony, Equipment.harmony_of(p.equipment.slots)])
	world.menus.show_equipment("armor")
	await wait.call(0.5)
	await snap.call("4_run_equipment")
	await hover.call("4_run_item_hover", null, world.menus._item_hover(p.equipment.slots.armor))
	world.menus.close()
	print("HARMONYUI done")
	get_tree().quit()









func _harmony_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])

	var pick: = func(slot: String) -> String:
		for id in GameData.ITEMS:
			var d: Dictionary = GameData.ITEMS[id]
			if str(d.slot) == slot and not d.get("legendary", false) and not d.get("unique", false) and not d.get("face", false)\
			and not d.get("fixed", false) and not d.get("wings", false) and not d.has("soul_of") and (slot != "weapon" or str(d.get("class", "")) == "swordsman"):
				return str(id)
		return ""
	var kinds: = {"armor": "armor", "shield": "shield", "garment": "garment", "shoes": "shoes", "head": "head", "acc1": "acc", "acc2": "acc"}
	var set_of: = func(grades: Dictionary) -> Dictionary:
		var out: = {}
		for k in grades:
			out[k] = {"id": pick.call(kinds[k]), "slots": 0, "refine": 10, "cards": [], "grade": int(grades[k])}
		return out
	var show: = func(label: String, items: Dictionary) -> void :
		var h: = Equipment.harmony_of(items)
		var hm: = Equipment.harmony_mods(items)
		var txt: = []
		for k in hm:
			txt.append("%s+%.4f" % [k, float(hm[k])])
		print("HARMONY %s level=%d pieces=%d graded=%d low=%s adds={%s}" % [label, h.level, h.pieces, h.graded, h.low, ", ".join(txt)])
	show.call("all_S", set_of.call({"armor": 5, "shield": 5, "garment": 5, "shoes": 5, "head": 5, "acc1": 5, "acc2": 5}))
	var mixed: Dictionary = set_of.call({"armor": 5, "shield": 4, "garment": 3, "shoes": 3, "head": 2, "acc1": 3, "acc2": 5})
	show.call("mixed_lowC", mixed)
	show.call("four_pieces", set_of.call({"armor": 5, "garment": 5, "shoes": 5, "head": 5}))
	show.call("five_no_shield", set_of.call({"armor": 3, "garment": 3, "shoes": 3, "head": 3, "acc1": 3}))
	show.call("one_ungraded", set_of.call({"armor": 5, "shield": 5, "garment": 5, "shoes": 0, "head": 5, "acc1": 5}))
	var lefty: Dictionary = set_of.call({"armor": 4, "garment": 4, "shoes": 4, "head": 4})
	lefty["shield"] = {"id": pick.call("weapon"), "slots": 0, "refine": 10, "cards": [], "grade": 5}
	show.call("lefthand_weapon_4", lefty)

	var eq: = Equipment.new("swordsman")
	for k in GameData.HARMONY_SLOTS:
		eq.slots[k] = null
	eq.slots.armor = {"id": pick.call("armor"), "slots": 0, "refine": 10, "cards": [], "grade": 5}
	print("HARMONY armor_S_alone grade_hp=%.3f" % float(eq.mods().get("grade_hp", 0.0)))
	var all_s: Dictionary = set_of.call({"armor": 5, "shield": 5, "garment": 5, "shoes": 5, "head": 5, "acc1": 5, "acc2": 5})
	for k in all_s:
		eq.slots[k] = all_s[k]
	var em: = eq.mods()
	print("HARMONY armor_S_harmS grade_hp=%.3f grade_mech=%.3f grade_hit=%.3f move=%.3f grade_haste=%.3f xp=%.3f text=%s" % [float(em.get("grade_hp", 0.0)), 
		float(em.get("grade_mech", 0.0)), float(em.get("grade_hit", 0.0)), float(em.get("move", 0.0)), float(em.get("grade_haste", 0.0)), float(em.get("xp", 0.0)), 
		GameData.grade_total_text("armor", float(em.get("grade_hp", 0.0)))])
	for g in range(1, 6):
		print("HARMONY step weapon %s | armor %s | shield %s" % [GameData.grade_step_text("weapon", g), GameData.grade_step_text("armor", g), GameData.grade_step_text("shield", g)])


	var curve: = []
	for n in [0, 1, 4, 10, 19, 20, 21, 40, 99]:
		curve.append("%d:%.3f" % [n, GameData.grade_chance(5, n)])
	print("HARMONY pity S chance by fails ", " ".join(curve), "  D(0.9) with 10 fails=%.3f" % GameData.grade_chance(1, 10))

	var uids: = {}
	for k in kinds:
		var uid: = "harm_%s" % k
		Save.remove_from_storage(uid)
		Save.storage().append({"id": pick.call(kinds[k]), "slots": 1, "extra_slots": 0, "refine": 10, "cards": [], "grade": 4 if k == "armor" else 3, "uid": uid})
		Save.set_loadout_slot("swordsman", k, uid)
		uids[k] = uid
	print("HARMONY loadout swordsman ", Equipment.loadout_harmony("swordsman"))
	Save.add_material("elunium", 200000)
	Save.add_material("hd_elunium", 500)
	Save.add_zeny(2000000000)
	var it: = Save.storage_item(str(uids.armor))
	world.menus._refiner_mode = "grade"
	world.menus._refine_uid = str(it.uid)
	world.menus.show_refiner()
	await wait.call(0.4)
	await snap.call("01_grade_before")
	seed(7)
	var tries: = []
	for i in 40:
		if world.menus._grade_fx != null and is_instance_valid(world.menus._grade_fx):
			world.menus._grade_fx.finish()
		var before: = Equipment.grade_pity(it)
		var ch: = GameData.grade_chance(5, before)
		world.menus._do_grade()
		it = Save.storage_item(str(uids.armor))
		var won: = Equipment.grade(it) == 5
		tries.append("%d:p%d/%.3f/%s" % [i, before, ch, "OK" if won else "x"])
		if won:

			it["grade"] = 4
	print("HARMONY attempts ", " ".join(tries))

	it["grade_pity"] = 35
	print("HARMONY pity35 chance=%.3f (cap %.2f)" % [GameData.grade_chance(5, Equipment.grade_pity(it)), GameData.GRADE_CHANCE_MAX])

	if world.menus._grade_fx != null and is_instance_valid(world.menus._grade_fx):
		world.menus._grade_fx.finish()
	it["grade"] = 4
	it["grade_pity"] = 6
	world.menus.show_refiner()
	await wait.call(0.3)
	await snap.call("02_grade_with_pity")

	for i in 60:
		if world.menus._grade_fx != null and is_instance_valid(world.menus._grade_fx):
			world.menus._grade_fx.finish()
		it["grade"] = 4
		world.menus._do_grade()
		it = Save.storage_item(str(uids.armor))
		if Equipment.grade(it) == 5:
			break
	await wait.call(0.75)
	await snap.call("03_grade_success_fx")
	await wait.call(1.2)
	await snap.call("04_grade_after_success")
	it = Save.storage_item(str(uids.armor))
	print("HARMONY after success grade=%d pity=%d loadout=%s" % [Equipment.grade(it), Equipment.grade_pity(it), Equipment.loadout_harmony("swordsman")])

	it["grade_pity"] = 999
	Save._clamp_refines()
	print("HARMONY clamp edited pity -> %d gear_edit=%s" % [int(it.grade_pity), Save.data.get("gear_edit", false)])
	it.erase("grade_pity")
	Save.data.erase("gear_edit")


	it["refine"] = 15
	Save._clamp_refines()
	print("HARMONY clamp +15 -> %d gear_edit=%s" % [int(it.refine), Save.data.get("gear_edit", false)])
	it["refine"] = 999
	Save._clamp_refines()
	print("HARMONY clamp +999 -> %d gear_edit=%s" % [int(it.refine), Save.data.get("gear_edit", false)])
	it["refine"] = 0
	Save.data.erase("gear_edit")
	var ch_node = world.channel
	ch_node._set_member(900, {"name": "Harm", "class": "mage", "hg": 9})
	ch_node._set_member(901, {"name": "Bad", "class": "mage", "hg": "x"})
	print("HARMONY channel hg clean 9->%d 'x'->%d entry=%d" % [int(ch_node.members[900].hg), int(ch_node.members[901].hg), int(ch_node._entry(900, ch_node.members[900]).hg)])
	ch_node._set_member(902, {"name": "Reb", "class": "mage", "rl": 99})
	ch_node._set_member(903, {"name": "Reb2", "class": "mage", "rl": [3]})
	print("HARMONY channel rl clean 99->%d [3]->%d entry=%d" % [int(ch_node.members[902].rl), int(ch_node.members[903].rl), int(ch_node._entry(902, ch_node.members[902]).rl)])
	for mid in [900, 901, 902, 903]:
		ch_node.members.erase(mid)

	world.menus.close()
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await wait.call(0.6)
	var p: Player = world.player
	print("HARMONY run harmony=%d aura=%s grade_hp=%.3f max_hp=%.0f" % [p.harmony, p.get_node_or_null("HarmonyAura") != null, 
		float(p.equipment.mods().get("grade_hp", 0.0)), p.max_hp])



	var mprof: = Player.profile_of("mage")
	mprof["gear"] = set_of.call({"armor": 5, "garment": 5, "shoes": 5, "head": 5, "acc1": 5})
	var before_n: = world.heroes.size()
	world._add_party_hero("mage", p.position + Vector3(1.5, 0, 0), mprof)
	var mate: Player = world.heroes[world.heroes.size() - 1] if world.heroes.size() > before_n else null
	if mate != null:
		var worn: = {}
		for k in mate.equipment.slots:
			var wi = mate.equipment.slots[k]
			if wi != null:
				worn[k] = {"id": wi.id, "refine": int(wi.get("refine", 0)), "slots": int(wi.get("slots", 0)), "cards": []}
				if Equipment.grade(wi) > 0:
					worn[k]["grade"] = Equipment.grade(wi)
		print("HARMONY coop mate harmony=%d (own profile, host's is %d) worn_copy=%d grade_hp=%.3f aura=%s" % [mate.harmony, p.harmony, 
			int(Equipment.harmony_of(worn).level), float(mate.equipment.mods().get("grade_hp", 0.0)), mate.get_node_or_null("HarmonyAura") != null])
	var hov: Dictionary = world.menus._item_hover(p.equipment.slots.armor)
	print("HARMONY hover armor feet: ", (hov.foot as Array).map( func(f): return str(f[0])))
	world.menus.show_equipment("armor")
	await wait.call(0.4)
	await snap.call("05_equipment_line")
	world.menus.close()
	var BS = load("res://scripts/ui/bonus_summary.gd")
	BS.open(world.menus, BS.of_player(p))
	await wait.call(0.4)
	await snap.call("06_bonus_summary")
	world.menus.close()
	get_tree().paused = false
	await wait.call(1.5)
	await snap.call("07_aura_run")
	world._end_run(false)
	await wait.call(1.0)
	world.menus.close()


	var cls_all: Dictionary = Save.data.get("classes", {})
	var sw: Dictionary = cls_all.get("swordsman", {}) if cls_all.get("swordsman") is Dictionary else {}
	sw["rlv"] = 4
	cls_all["swordsman"] = sw
	Save.data["classes"] = cls_all
	world.enter_town("swordsman")
	await wait.call(3.0)
	var town = world.town


	var who: = [["Ambos", 7, 5, "mage", "cm", ["crown"], {}], ["SoloReb", 2, 0, "archer", "", [], {"head": "hat_c_bunny_band"}], 
		["SoloArm", 0, 3, "acolyte", "tower_150", [], {}], ["Nada", 0, 0, "thief", "", [], {}]]
	var mlist: = []
	for i in who.size():
		mlist.append({"id": - (77 + i), "name": who[i][0], "class": who[i][3], "look": {}, "views": who[i][6], "party": false, 
			"at": town.hero.position + Vector3(-5.1 + 3.4 * i, 0, 2.4 + (i % 2) * 1.8), "rb": who[i][5], "ra": false, "pet": "", "title": who[i][4], "sup": "", "sup_i": true, 
			"sup_a": true, "hw": false, "hg": who[i][2], "rl": who[i][1], "ang": false})
	town.sync_channel(mlist)
	await wait.call(2.5)
	var auras: = 0
	for n in town.find_children("HarmonyAura*", "", true, false):
		auras += 1
	var rows: = []
	for i in who.size():
		var pm: Dictionary = town._party.get( - (77 + i), {})
		rows.append("%s rl=%d hg=%d" % [who[i][0], int(pm.get("rl", -1)), int(pm.get("hg", -1))])
	print("HARMONY town hero rlv=%d harmony=%d | %s | aura nodes=%d" % [town.own_rlv, town.own_harmony, ", ".join(rows), auras])
	await snap.call("08_line_prontera")
	world._cam_distance = 18.0
	await wait.call(1.2)
	await snap.call("09_line_prontera_close")


	town._crowd.chat(town._party[-79].node, "SoloArm : hola a todos")
	world.emote(town._party[-77].node, "heh", 3.0)
	await wait.call(0.6)
	await snap.call("10_line_chat_emote")
	world._cam_distance = 42.0

	town._crowd.chat(town._party[-80].node, "Nada : alguien para la torre de Hel?")
	town._crowd.chat(town.hero, "%s : voy, espérenme en el portal que me falta comprar pociones" % "Tester")
	await wait.call(1.4)
	await snap.call("11_chat_normal_zoom")
	print("HARMONY done")
	get_tree().quit()





func _stairhold_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	GameData.set_meta("tour_god", true)
	world.start_tower(_tower_build(), 22)
	world.menus.auto_pick = true
	var t: = world.tower
	for altar in [true, false]:
		var f0: = -1
		for k in 120:
			await wait.call(0.25)
			if t.state == "fight":
				t.need = 1
				for e in world.enemies.duplicate():
					if not e.is_boss:
						world.damage_enemy(e, 1000000000000.0)
						break
			if t.state == "climb" and t._stairs_at != Vector3.INF:
				f0 = t.floor
				break
		if altar:
			world.altars.spawn("thor", world.map.find_point_around(world.player.position, 15.0, 20.0))
		await wait.call(0.3)
		world.player.position = t._stairs_at
		await wait.call(0.6)
		var mid: = t.state
		await wait.call(1.6)
		print("STAIRHOLD altar=%s floor=%d state_at_0.6s=%s state_at_2.2s=%s altars=%d" % [altar, f0, mid, t.state, world.altars.waiting.size()])
		world.altars.floor_over()
	get_tree().quit()




func _fists_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	print("FISTS scaling ", [GameData.skill_scaling("tornado_kick"), GameData.skill_scaling("gospel"), GameData.skill_scaling("mammonite"), 
		GameData.support_scaling("kaite"), GameData.support_scaling("kaite_x"), GameData.gear_scaling(GameData.ITEMS.fists), 
		GameData.gear_scaling(GameData.ITEMS.star_blessing), GameData.gear_scaling(GameData.ITEMS.santa_hat), GameData.gear_scaling(GameData.ITEMS.sword)])
	for path in [-1, 0, 1]:
		world.start_run("taekwon")
		world.menus.close()
		get_tree().paused = false
		var p: Player = world.player
		p.level = 60
		if path >= 0:
			p.job_change(path)
		p.recompute()
		var eq: Equipment = p.equipment
		var w: Dictionary = eq.slots.weapon
		var drops: = {}
		for i in 800:
			var it: = eq.roll_item(1800.0, 2)
			if Equipment.item_type(it) == "weapon":
				drops[str(it.id)] = int(it.slots)
		print("FISTS job=%s weapon=%s slots=%d legendary=%s perm=%s sell=%s dmg=%.2f weapons=%s unique=%s" % [eq.job_id, w.id, Equipment.sockets(w), 
			Equipment.is_legendary(w), Equipment.is_perm(w), Equipment.can_sell(w), p.dmg_mult, drops, GameData.unique_of_stage("thanatos", eq.job_id)])
		eq.slots.weapon = Equipment.make("club", 1)
		p.recompute()
		print("FISTS old club -> %s bag=%s" % [eq.slots.weapon.id, eq.bag.map( func(b): return b.id)])
		eq.bag.clear()
		world.menus.show_equipment("weapon")
		await get_tree().create_timer(0.7, true, false, true).timeout
		await snap.call("equip_%d" % (path + 1))
		world.menus.close()
		get_tree().paused = false
		if path == 1:

			var mob: Enemy = world.spawn_enemy("poring", p.position + Vector3(2.0, 0, 0), true)
			mob.max_hp = 1000000000.0
			mob.hp = 1000000000.0
			var crowd: Enemy = world.spawn_enemy("poring", p.position + Vector3(2.4, 0, 1.0), false)
			crowd.max_hp = 1000000000.0
			crowd.hp = 1000000000.0
			crowd.speed = 0.0
			var twin: Enemy = world.spawn_enemy("poring", p.position + Vector3(2.4, 0, -1.8), false)
			twin.max_hp = 1000000000.0
			twin.hp = 1000000000.0
			twin.speed = 0.0
			await get_tree().create_timer(0.4, true, false, true).timeout
			Skills.cast(world, p, "eswoo", 5)
			await get_tree().create_timer(0.8, true, false, true).timeout
			print("FISTS eswoo sizes ", [crowd.visual.size if crowd.visual is MobAnim else "own", twin.visual.size if twin.visual is MobAnim else "own"])
			await snap.call("eswoo")
			for id in ["book_gust", "book_earth", "book_sun", "book_dragon", "book_billows"]:
				eq.slots.weapon = Equipment.make(id, 0)
				p.recompute()
				for k in p.powers.keys():
					if str(k).begins_with("spirit_"):
						p.powers.erase(k)
				p.shield = 0.0
				mob.taunt_vuln = 0.0
				for skill in ["soul_link", "kaite", "eswoo", "esma"]:
					Skills.cast(world, p, skill, 5)
				await get_tree().create_timer(0.3, true, false, true).timeout
				await snap.call("sl_" + id)
				await get_tree().create_timer(0.6, true, false, true).timeout
				var spirits: Array = p.powers.keys().filter( func(k): return str(k).begins_with("spirit_"))
				print("FISTS %s spirits=%d time=%.1f shield=%d vuln=%.2f seek=%s" % [id, spirits.size(), float(p.powers[spirits[0]]) if not spirits.is_empty() else 0.0, 
					p.shield, mob.taunt_vuln, Skills.best_element([mob])])
		world.abandon_run()
		await get_tree().create_timer(0.4, true, false, true).timeout
	get_tree().quit()




func _charge_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	p.job_change()
	p.add_skill("charge_attack")
	GameData.set_meta("tour_god", true)
	await get_tree().create_timer(0.5, true, false, true).timeout
	var at: Vector3 = p.position + Vector3(8.0, 0, 0)
	var e: Enemy = world.spawn_enemy("poring", at, true)
	e.max_hp = 1000000000.0
	e.hp = 1000000000.0
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	Engine.time_scale = 0.2
	Skills.cast(world, p, "charge_attack", 5)
	await get_tree().create_timer(0.1, true, false, true).timeout
	await snap.call("charge_0")
	for i in 8:
		await get_tree().create_timer(0.3, true, false, true).timeout
		await snap.call("charge_%d" % (i + 1))
	Engine.time_scale = 1.0
	world.skill_switch(p.f_skill(), true)
	print("CHARGETEST f=%s off=%s" % [p.f_skill(), p.is_off("charge_attack")])
	get_tree().quit()








func _heltitle_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	world.start_tower(_tower_build(), 1, true)
	await get_tree().create_timer(3.0, true, false, true).timeout
	print("HELTITLE hel=%s title=%s" % [str(world.tower != null and world.tower.hel != null), world.hud._time_title.text])
	await snap.call("01_hud")
	world.menus.show_pause()
	await get_tree().create_timer(0.5, true, false, true).timeout
	await snap.call("02_pause")
	var finish: Button = null
	for b in world.menus.find_children("*", "Button", true, false):
		if (b as Button).text == tr("Terminar la Torre de Hel"):
			finish = b
	print("HELTITLE finish=%s tip=%s" % [str(finish != null), finish.tooltip_text if finish != null else ""])
	if finish != null:
		finish.pressed.emit()
		await get_tree().create_timer(0.3, true, false, true).timeout
		print("HELTITLE after one press: text=%s running=%s" % [finish.text, str(world.running)])
		await snap.call("03_sure")
	get_tree().quit()









func _blueline_test(dir: String, rest: Array) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float) -> void :
		await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	GameData.set_meta("no_spawn", true)
	world.start_run("super_novice")
	await wait.call(3.0)
	var hits: = [0]
	var shot: = func(label: String, keep: bool) -> void :
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var img: = get_viewport().get_texture().get_image()
		var n: = 0
		for y in range(0, 6):
			for x in range(0, mini(img.get_width(), 460)):
				var c: = img.get_pixel(x, y)
				if c.b > 0.75 and c.b - c.r > 0.25 and c.g > 0.45:
					n += 1
		if n > 0 or keep:
			img.save_png("%s/%s.png" % [dir, label])
		if n > 0:
			hits[0] += 1
		print("BLUE %s img=%dx%d win=%s scale=%.3f oversampling=%.7f q3d=%.2f mode=%d top_blue=%d" % [label, img.get_width(), img.get_height(), 
			str(DisplayServer.window_get_size()), get_window().content_scale_factor, get_viewport().get_oversampling(), 
			get_viewport().scaling_3d_scale, get_viewport().scaling_3d_mode, n])
	await shot.call("00_start", true)
	var sizes: = [Vector2i(1280, 720), Vector2i(909, 645), Vector2i(1152, 648), Vector2i(1024, 576), Vector2i(960, 540), 
		Vector2i(800, 600), Vector2i(1366, 768), Vector2i(1600, 900), Vector2i(1000, 1000)]
	if "quick" in rest:
		sizes = [Vector2i(1280, 720), Vector2i(909, 645), Vector2i(800, 600)]

	var picks: = rest.filter( func(a): return "@" in str(a))


	if "full" in rest:
		for ui in [1.0, 0.9, 0.8]:
			for q in [2, 1, 0]:
				Save.set_setting("ui_size", ui)
				Save.set_setting("quality", q)
				Save.set_setting("fsr", true)
				world.apply_video_settings()
				await wait.call(0.3)
				world.toggle_fullscreen()
				await wait.call(1.0)
				await shot.call("f11_ui%d_q%d_in" % [roundi(ui * 100), q], true)
				world.toggle_fullscreen()
				await wait.call(1.0)
				await shot.call("f11_ui%d_q%d_out" % [roundi(ui * 100), q], false)
		print("BLUE done hits=%d" % hits[0])
		get_tree().quit()
		return
	if not picks.is_empty():
		for pk in picks:
			var parts: = str(pk).split("@")
			var wh: = parts[0].split("x")
			var sz: = Vector2i(int(wh[0]), int(wh[1]))
			DisplayServer.window_set_size(sz)
			await wait.call(0.6)
			Save.set_setting("ui_size", float(parts[1]))
			Save.set_setting("quality", 2)
			world.apply_video_settings()
			await wait.call(0.4)
			print("BLUE pick %s win=%s oversampling=%s" % [pk, str(DisplayServer.window_get_size()), 
				str(get_viewport().get_oversampling()) if get_viewport().has_method("get_oversampling") else "?"])
			await shot.call("pick_%s" % str(pk).replace("@", "_ui"), true)
		print("BLUE done hits=%d" % hits[0])
		get_tree().quit()
		return
	for sz in sizes:
		get_window().size = sz
		await wait.call(0.5)
		for ui in [1.0, 0.85, 0.7]:
			Save.set_setting("ui_size", ui)
			for q in [2, 1, 0]:
				for fsr in ([true] if q == 2 else [true, false]):
					Save.set_setting("quality", q)
					Save.set_setting("fsr", fsr)
					world.apply_video_settings()
					await wait.call(0.15)
					await shot.call("%dx%d_ui%d_q%d_fsr%d" % [sz.x, sz.y, roundi(ui * 100), q, int(fsr)], ui == 1.0 and q == 2)

	Save.set_setting("ui_size", 1.0)
	for q in [2, 0]:
		Save.set_setting("quality", q)
		Save.set_setting("fsr", true)
		world.toggle_fullscreen()
		await wait.call(1.0)
		await shot.call("full_q%d" % q, true)
		world.toggle_fullscreen()
		await wait.call(1.0)
		await shot.call("unfull_q%d" % q, true)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
	await wait.call(1.0)
	await shot.call("maximized", true)
	print("BLUE done hits=%d" % hits[0])
	get_tree().quit()









class _QueenWalk extends HeroInput:
	var v: = Vector2.ZERO

	var spin: = false
	func move_vector(_hero: Player, _world: World) -> Vector2:
		return Vector2.from_angle(Time.get_ticks_msec() * 0.0006) if spin else v


func _queenstorm_test(dir: String, rest: Array) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	if not rest.is_empty() and str(rest[0]) == "bench":
		await _queenstorm_bench(rest)
		get_tree().quit()
		return
	if not rest.is_empty() and str(rest[0]) in ["nethost", "netclient"]:
		await _queenstorm_net(dir, rest)
		get_tree().quit()
		return
	var wait: = func(t: float) -> void :
		await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)

	world.menus.auto_pick = true
	world.start_run("archer")
	await wait.call(0.8)
	var p: Player = world.player
	for e in world.enemies.duplicate():
		world._kill(e)
	p.equipment.slots["garment"] = Equipment.make("queen_wings", 0)
	p.recompute()
	var walk: = _QueenWalk.new()
	p.input = walk
	var charge: = func() -> int: return int(p.uniq.get("queen_charge", 0))
	print("QS worn u_queen=%s move_speed=%.2f" % [str(p.effects.get("u_queen", "-")), p.move_speed])

	p.uniq["queen_charge"] = 0
	await wait.call(3.0)
	print("QS still 3s charge=%d (want 0)" % charge.call())

	var t0: = world.clock
	walk.spin = true
	await wait.call(3.0)
	print("QS walk %.1fs charge=%d (want ~6)" % [world.clock - t0, charge.call()])
	await snap.call("01_charge_6")

	walk.spin = false
	await get_tree().process_frame
	var dummy: Enemy = world.spawn_enemy("poring", p.position + Vector3(14, 0, 0), true)
	dummy.max_hp = 1000000000000.0
	dummy.hp = dummy.max_hp
	dummy.speed = 0.0
	dummy.damage = 0.0
	var c0: int = charge.call()
	t0 = world.clock
	while world.clock - t0 < 2.0:
		world.damage_by = p
		world.damage_enemy(dummy, 10.0, Vector3.ZERO, "skill", "wind", "storm_gust")
		world.damage_by = null
		await get_tree().process_frame
	print("QS still+wind 2s gained=%d (want ~4)" % [charge.call() - c0])

	c0 = charge.call()
	for i in 30:
		world.damage_by = p
		world.damage_enemy(dummy, 10.0, Vector3.ZERO, "skill", "neutral", "arrow_shower")
		world.damage_by = null
	print("QS neutral hits gained=%d (want 0)" % [charge.call() - c0])
	world._kill(dummy)

	walk.spin = true
	var dummy2: Enemy = world.spawn_enemy("poring", p.position + Vector3(14, 0, 0), true)
	dummy2.max_hp = 1000000000000.0
	dummy2.hp = dummy2.max_hp
	dummy2.speed = 0.0
	dummy2.damage = 0.0
	p.uniq["queen_charge"] = 0
	t0 = world.clock
	while world.clock - t0 < 2.0:
		world.damage_by = p
		world.damage_enemy(dummy2, 10.0, Vector3.ZERO, "basic", "wind", "basic")
		world.damage_by = null
		await get_tree().process_frame
	print("QS walk+wind 2s charge=%d (want ~8)" % charge.call())
	world._kill(dummy2)
	walk.spin = false

	p.uniq["queen_charge"] = GameData.U_QUEEN_CHARGE
	await wait.call(1.0)
	print("QS full alone: charge=%d strikes=%d (want 20, 0)" % [charge.call(), int(p.uniq.get("queen_strikes", 0))])
	await snap.call("02_charge_full")
	world.fx_alpha_run = 0.2
	await wait.call(0.2)
	await snap.call("03_charge_full_fx20")
	world.fx_alpha_run = 1.0

	var garment = p.equipment.slots["garment"]
	p.equipment.slots["garment"] = null
	p.equipment.soul_open = true
	p.equipment.slots["soul"] = Equipment.make("soul_queen_wings", 0)
	p.recompute()
	print("QS soul u_queen=%s" % str(p.effects.get("u_queen", "-")))
	p.equipment.slots["soul"] = null
	p.equipment.slots["garment"] = garment
	p.recompute()

	var foes: = []
	for i in 30:
		var a: = TAU * i / 30.0
		var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(1.5, 4.0), true)
		e.max_hp = 1000000000000.0
		e.hp = e.max_hp
		e.speed = 0.0
		e.damage = 0.0
		foes.append(e)
	p.uniq["queen_charge"] = GameData.U_QUEEN_CHARGE
	var m0: = float(world.meter.get("u_queen", {}).get("dmg", 0.0))
	var b0: = 0.0
	for tag in world.meter:
		if tag != "u_queen":
			b0 += float(world.meter[tag].dmg)
	var shot: = false
	t0 = world.clock
	var strikes_seen: = 0
	var last: = 0
	while world.clock - t0 < 3.6:
		var s: = int(p.uniq.get("queen_strikes", 0))
		if s < last:
			strikes_seen += last - s
		last = s
		if not shot and world.clock - t0 > 0.9:
			shot = true
			await snap.call("04_storm")
		await get_tree().process_frame
	var hit: = foes.filter( func(e): return e.hp < e.max_hp).size()
	var m1: = float(world.meter.get("u_queen", {}).get("dmg", 0.0))
	var b1: = 0.0
	for tag in world.meter:
		if tag != "u_queen":
			b1 += float(world.meter[tag].dmg)
	print("QS storm crowd30: strikes=%d hit=%d/30 dmg=%.0f per_hit=%.0f basic_etc=%.0f charge_after=%d" % [strikes_seen, hit, m1 - m0, 
		(m1 - m0) / maxf(1.0, strikes_seen * 30.0), b1 - b0, charge.call()])

	world.fx_alpha_run = 0.2
	p.uniq["queen_charge"] = GameData.U_QUEEN_CHARGE
	await wait.call(0.9)
	await snap.call("05_storm_fx20")
	await wait.call(2.5)
	world.fx_alpha_run = 1.0

	for i in 170:
		var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(randf_range(-9, 9), 0, randf_range(-9, 9)), true)
		if e == null:
			break
		e.max_hp = 1000000000000.0
		e.hp = e.max_hp
		e.speed = 0.0
		e.damage = 0.0
	var frame_ms: = func(secs: float, storms: bool) -> Array:
		var n: = 0
		var sum: = 0.0
		var worst: = 0.0
		var t1: = Time.get_ticks_usec()
		var tt: = world.clock
		while world.clock - tt < secs:
			if storms and int(p.uniq.get("queen_strikes", 0)) <= 0:
				p.uniq["queen_charge"] = GameData.U_QUEEN_CHARGE
			await get_tree().process_frame
			var t2: = Time.get_ticks_usec()
			var ms: = (t2 - t1) / 1000.0
			t1 = t2
			n += 1
			sum += ms
			worst = maxf(worst, ms)
		return [sum / maxi(1, n), worst, n]

	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var fps_was: = Engine.max_fps
	Engine.max_fps = 0
	await wait.call(1.0)
	var off: Array = await frame_ms.call(4.0, false)
	var on: Array = await frame_ms.call(6.0, true)
	Engine.max_fps = fps_was
	print("QS frame 200 mobs: no storm avg=%.2fms worst=%.1f | storms avg=%.2fms worst=%.1f (enemies=%d)" % [off[0], off[1], on[0], on[1], world.enemies.size()])
	await snap.call("06_storm_200")
	await wait.call(3.5)

	for e in world.enemies.duplicate():
		world._kill(e)
	await wait.call(0.5)

	var mvp: Enemy = world.spawn_enemy("eddga", p.position + Vector3(2.5, 0, 0), true)
	mvp.max_hp = 10000000000000.0
	mvp.hp = mvp.max_hp
	mvp.speed = 0.0
	mvp.damage = 0.0
	await wait.call(1.0)
	print("QS mvp in=%s near=%s nearest=%d running=%s prop=%s dead=%s" % [str(world.enemies.has(mvp)), str(world.any_enemy_near(p.position, 5.0)), 
		world.nearest_enemies(p.position, 5.0, 40).size(), str(world.running), mvp.prop, str(mvp.dead)])
	var q0: = float(world.meter.get("u_queen", {}).get("dmg", 0.0))
	var o0: = 0.0
	for tag in world.meter:
		if tag != "u_queen":
			o0 += float(world.meter[tag].dmg)
	p.uniq["queen_charge"] = GameData.U_QUEEN_CHARGE
	await wait.call(1.0)
	await snap.call("07_storm_mvp")
	await wait.call(2.5)
	var q1: = float(world.meter.get("u_queen", {}).get("dmg", 0.0))
	var o1: = 0.0
	for tag in world.meter:
		if tag != "u_queen":
			o1 += float(world.meter[tag].dmg)
	print("QS mvp: %s boss=%s dist=%.1f lost=%.0f storm dmg=%.0f | the hero's other damage in the same 3.5 s=%.0f (x%.2f)" % [mvp.id, str(mvp.is_boss), 
		mvp.position.distance_to(p.position), mvp.max_hp - mvp.hp, q1 - q0, o1 - o0, (q1 - q0) / maxf(1.0, o1 - o0)])
	get_tree().quit()










func _homfalcon_test(dir: String, rest: Array) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	if not rest.is_empty() and str(rest[0]) == "nethost":
		await _homfalcon_host(int(rest[1]) if rest.size() > 1 else NetSync.PORT)
	else:
		await _homfalcon_guest(dir)
	get_tree().quit()


func _homfalcon_host(port: int) -> void :
	GameData.set_meta("tour_god", true)
	world.autopilot = true
	world.menus.auto_pick = true
	if not await world._net_test_host(["--net-port=%d" % port]):
		print("HOMFAL host failed")
		return
	for i in 120:
		if world.net.ready_peers().size() >= 1:
			break
		await get_tree().create_timer(0.5).timeout
	print("HOMFAL host peers=%d" % world.net.ready_peers().size())
	world.start_run("archer")
	await get_tree().create_timer(3.0).timeout
	var kinds: = ["homun_filir", "homun_amistr"]
	for h in world.heroes:
		h.homun_type = kinds[h.slot % kinds.size()]
		world.spawn_homun(h)
	var dives: = {}
	var t0: = Time.get_ticks_msec()
	var next_dive: = 0
	var next_log: = 0
	while world.running and Time.get_ticks_msec() - t0 < 40000:
		await get_tree().process_frame
		if Time.get_ticks_msec() - t0 >= next_dive:
			next_dive += 2000
			for h in world.heroes:
				var near: Array = world.enemies_in_radius(h.position, 14.0).filter( func(e): return not e.dead and e.prop == "")
				if near.is_empty():
					continue
				var n: = int(dives.get(h.slot, 0))

				world.damage_by = h
				world.falcon_strike(h, near.slice(0, 2 if n % 2 == 0 else 1), 1.0, 2.0, 
					GameData.SKILLS.blitz_beat if n % 2 == 0 else GameData.SKILLS.falcon_assault)
				world.damage_by = null
				dives[h.slot] = n + 1
		if Time.get_ticks_msec() - t0 >= next_log:
			next_log += 10000
			for h in world.heroes:
				var hn = h.homun_node
				print("HOMFAL host t=%.0f hero=%d homun=%s keys=%s gap=%.1f dives=%d" % [world.time, h.slot, str(is_instance_valid(hn)), 
					str(Homunculus.net_keys(h)), (hn.position - h.position).length() if is_instance_valid(hn) else -1.0, int(dives.get(h.slot, 0))])
	world.net.send_end(true)
	await get_tree().create_timer(2.0).timeout


func _homfalcon_guest(dir: String) -> void :
	for i in 120:
		if world.running and world.heroes.size() > 1:
			break
		await get_tree().create_timer(0.5).timeout
	print("HOMFAL guest running=%s client=%s slot=%d heroes=%d window_mode=%d" % [str(world.running), str(world.net.is_client()), world.net.my_slot, world.heroes.size(), DisplayServer.window_get_mode()])
	var headless: = DisplayServer.get_name() == "headless"
	var birds: = {}
	var seen: = {}
	var swings: = {}
	var prev_act: = {}
	var gap: = {}
	var path: = {}
	var hero_path: = {}
	var last: = {}
	var hero_last: = {}
	var puppets: = {}
	var stray: = 0
	var shots: = 0
	var t0: = Time.get_ticks_msec()
	var next_log: = 10000
	while world.running and Time.get_ticks_msec() - t0 < 45000:
		await get_tree().process_frame
		for c in world.fx_root.get_children():
			if c.has_meta("falcon_of") and not seen.has(c.get_instance_id()):
				seen[c.get_instance_id()] = true
				var s: = int(c.get_meta("falcon_of"))
				birds[s] = int(birds.get(s, 0)) + 1
				if not headless and shots < 4:
					shots += 1
					await get_tree().create_timer(0.2).timeout
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png("%s/guest_falcon_%d.png" % [dir, shots])
		for h in world.heroes:
			if not is_instance_valid(h):
				continue
			if hero_last.has(h.slot):
				hero_path[h.slot] = float(hero_path.get(h.slot, 0.0)) + (h.position - hero_last[h.slot]).length()
			hero_last[h.slot] = h.position
			for n in [h.homun_node] + h.homun_extra_nodes:
				if not (is_instance_valid(n) and n is Homunculus):
					continue
				var hm: = n as Homunculus
				if not hm.puppet:
					stray += 1
					continue
				var key: = "%d/%d" % [h.slot, hm.slot]
				puppets[key] = hm.kind
				if hm._act_t > float(prev_act.get(key, 0.0)) + 0.01:
					swings[key] = int(swings.get(key, 0)) + 1
					if not headless and shots < 8 and int(swings[key]) == 3:
						shots += 1
						await RenderingServer.frame_post_draw
						get_viewport().get_texture().get_image().save_png("%s/guest_homun_%s.png" % [dir, key.replace("/", "_")])
				prev_act[key] = hm._act_t
				var g: = ((hm.position - h.position) * Vector3(1, 0, 1)).length()
				gap[key] = maxf(float(gap.get(key, 0.0)), g)
				if last.has(key):
					path[key] = float(path.get(key, 0.0)) + (hm.position - last[key]).length()
				last[key] = hm.position
		if Time.get_ticks_msec() - t0 >= next_log:
			next_log += 10000
			print("HOMFAL guest t=%.0f birds=%s puppets=%s swings=%s max_gap=%s path=%s hero_path=%s stray=%d" % [world.time, str(birds), str(puppets), 
				str(swings), str(gap), str(path), str(hero_path), stray])
	var ok: = true
	for h in world.heroes:
		var key: = "%d/0" % h.slot
		var fine: bool = int(birds.get(h.slot, 0)) > 0 and puppets.has(key) and int(swings.get(key, 0)) > 0\
		and float(gap.get(key, 99.0)) < 6.0 and float(path.get(key, 0.0)) > 3.0
		print("HOMFAL guest hero=%d mine=%s birds=%d puppet=%s swings=%d max_gap=%.1f path=%.1f hero_path=%.1f -> %s" % [h.slot, str(h == world.player), 
			int(birds.get(h.slot, 0)), str(puppets.get(key, "-")), int(swings.get(key, 0)), float(gap.get(key, -1.0)), float(path.get(key, 0.0)), 
			float(hero_path.get(h.slot, 0.0)), "ok" if fine else "FAIL"])
		ok = ok and fine
	print("HOMFAL %s (stray local Homunculi seen: %d)" % ["OK" if ok else "FAIL", stray])









func _queenstorm_net(dir: String, rest: Array) -> void :
	var host: = str(rest[0]) == "nethost"
	if host:
		var port: = int(rest[1]) if rest.size() > 1 else NetSync.PORT
		GameData.set_meta("tour_god", true)
		world.autopilot = true
		world.menus.auto_pick = true
		if not await world._net_test_host(["--net-port=%d" % port]):
			print("QSNET host failed")
			return
		for i in 120:
			if world.net.ready_peers().size() >= 1:
				break
			await get_tree().create_timer(0.5).timeout
		print("QSNET host peers=%d" % world.net.ready_peers().size())
		world.start_run("archer")
		await get_tree().create_timer(2.0).timeout
		for h in world.heroes:
			h.equipment.slots["garment"] = Equipment.make("queen_wings", 0)
			h.recompute()
		var storms: = {}
		var last: = {}
		var t0: = Time.get_ticks_msec()
		var next_log: = 0
		while world.running and Time.get_ticks_msec() - t0 < 70000:
			await get_tree().process_frame
			for h in world.heroes:

				if not h.effects.has("u_queen"):
					h.equipment.slots["garment"] = Equipment.make("queen_wings", 0)
					h.recompute()
				var s: = int(h.uniq.get("queen_strikes", 0))
				if s > int(last.get(h.slot, 0)):
					storms[h.slot] = int(storms.get(h.slot, 0)) + 1
				last[h.slot] = s
			if Time.get_ticks_msec() - t0 >= next_log:
				next_log += 10000
				for h in world.heroes:
					var mine: Dictionary = world.meter_hero[h.slot] if h.slot < world.meter_hero.size() else {}
					print("QSNET host t=%.0f hero=%d u_queen=%s charge=%d moving=%s storms=%d dmg=%.0f" % [world.time, h.slot, str(h.effects.has("u_queen")), 
						int(h.uniq.get("queen_charge", 0)), str(h._moving), int(storms.get(h.slot, 0)), 
						float(mine.u_queen.dmg) if mine.has("u_queen") else 0.0])
		world.net.send_end(true)
		await get_tree().create_timer(2.0).timeout
		return

	for i in 120:
		if world.running and world.heroes.size() > 1:
			break
		await get_tree().create_timer(0.5).timeout
	var t0: = Time.get_ticks_msec()
	var shots: = 0
	var next_log: = 0
	var seen_storm: = {}
	while world.running and Time.get_ticks_msec() - t0 < 75000:
		await get_tree().process_frame
		for h in world.heroes:
			var qs: = Uniques.queen_state(h)
			if qs.size() > 1 and bool(qs[1]):
				seen_storm[h.slot] = true
		var me: = Uniques.queen_state(world.player)
		var other: = Uniques.queen_state(world.heroes[0]) if world.heroes[0] != world.player else []
		if shots < 4 and ((shots == 0 and me.size() > 1 and int(me[0]) >= 10) or (shots == 1 and me.size() > 1 and bool(me[1]))
				or (shots == 2 and other.size() > 1 and int(other[0]) >= 12) or (shots == 3 and other.size() > 1 and bool(other[1]))):
			await get_tree().create_timer(0.3).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/guest_%d.png" % [dir, shots])
			shots += 1
		if Time.get_ticks_msec() - t0 >= next_log:
			next_log += 10000
			for h in world.heroes:
				print("QSNET guest hero=%d mine=%s state=%s sparks=%d" % [h.slot, str(h == world.player), str(Uniques.queen_state(h)), 
					(h.uniq.get("net_queen", []) as Array).size()])
			print("QSNET guest buff_slot=%s storms_seen=%s" % [str(world.hud._buff_timers.has("queen")), str(seen_storm.keys())])





func _queenstorm_bench(rest: Array) -> void :
	var cls: = str(rest[1]) if rest.size() > 1 else "archer"
	var secs: = float(rest[2]) if rest.size() > 2 else 600.0
	var item: = str(rest[3]) if rest.size() > 3 else "queen_wings"
	GameData.set_meta("tour_god", true)
	world.autopilot = true
	world.menus.auto_pick = true
	world.start_run(cls)
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	if item != "none":
		var it: = Equipment.make(item, 0)
		var slot: = str(Equipment.item_def(it).slot)
		p.equipment.slots["acc1" if slot == "acc" else slot] = it
		p.recompute()
	Engine.time_scale = 4.0
	var moving: = 0.0
	var total_t: = 0.0
	var storms: = 0
	var last: = 0
	while world.running and world.time < secs:
		await get_tree().process_frame
		var d: = get_process_delta_time()
		total_t += d
		if p._moving:
			moving += d
		var s: = int(p.uniq.get("queen_strikes", 0))
		if s > last:
			storms += 1
		last = s
	Engine.time_scale = 1.0
	var total: = 0.0
	for tag in world.meter:
		total += float(world.meter[tag].dmg)
	var parts: = []
	for tag in world.meter:
		if str(tag).begins_with("u_") or str(tag).begins_with("lg_"):
			parts.append("%s=%.1f%%" % [tag, 100.0 * float(world.meter[tag].dmg) / maxf(1.0, total)])
	var top: = []
	for r in world.meter_sorted().slice(0, 5):
		top.append("%s=%.1f%%" % [r.tag, 100.0 * float(r.dmg) / maxf(1.0, total)])
	print("QSB class=%s job=%s item=%s time=%.0f level=%d dps=%.0f walked=%.0f%% storms=%d uniques=%s top=%s" % [cls, str(p.job2.get("id", "")), item, 
		world.time, p.level, total / maxf(1.0, world.time), 100.0 * moving / maxf(0.01, total_t), storms, parts, top])






func _bestiary_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var snap: = func(name: String) -> void :
		await get_tree().create_timer(0.4, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	var B = load("res://scripts/ui/bestiary.gd")
	var t0: = Time.get_ticks_usec()
	var idx: Array = B.index()
	print("BESTIARY index=%d in %d us" % [idx.size(), Time.get_ticks_usec() - t0])
	var kinds: = {}
	for e in idx:
		kinds[e.kind] = int(kinds.get(e.kind, 0)) + 1
		if (e.places as Array).is_empty():
			print("BESTIARY no place: %s" % e.id)
	print("BESTIARY kinds=%s" % str(kinds))
	var missing: = []
	for id in GameData.MONSTERS:
		if not idx.any( func(e): return e.id == id) and not B.SKIP.has(id):
			missing.append(id)
	print("BESTIARY not listed=%s" % str(missing))
	var old_entered = (Save.data.get("entered", {}) as Dictionary).duplicate()

	world.menus._guide_tab = "basics"
	t0 = Time.get_ticks_usec()
	world.menus.show_guide()
	print("BESTIARY open basics tab %d us" % (Time.get_ticks_usec() - t0))
	await get_tree().create_timer(0.3, true, false, true).timeout
	world.menus._guide_tab = "bestiary"
	B.picked = "baphomet"
	t0 = Time.get_ticks_usec()
	world.menus.show_guide()
	print("BESTIARY open (fresh) %d us" % (Time.get_ticks_usec() - t0))
	await snap.call("01_fresh")
	for sid in GameData.STAGES:
		Save.mark_entered(sid)
	var open: = func(id: String, name: String) -> void :
		B.picked = id
		var t1: = Time.get_ticks_usec()
		world.menus.show_guide()
		print("BESTIARY open %s %d us" % [id, Time.get_ticks_usec() - t1])
		await snap.call(name)
	for pair in [["baphomet", "02_baphomet"], ["dark_lord", "03_dark_lord"], ["angeling", "04_angeling"], ["eclipse", "05_eclipse"], 
			["poring", "06_poring"], ["item_emperium", "07_emperium"], ["bomb_poring", "08_bomb_poring"], ["satan_morroc", "09_morroc"], 
			["reginleif", "10_reginleif"], ["l_seyren", "11_seyren"]]:
		await open.call(pair[0], pair[1])

	B.picked = "baphomet"
	world.menus.show_guide()
	await get_tree().create_timer(0.3, true, false, true).timeout
	for s in world.menus.find_children("*", "ScrollContainer", true, false):
		(s as ScrollContainer).scroll_vertical = 100000
	await snap.call("12_baphomet_drops")

	var find: LineEdit = null
	for l in world.menus.find_children("*", "LineEdit", true, false):
		if (l as LineEdit).placeholder_text == tr("Buscar...") and (l as LineEdit).is_visible_in_tree():
			find = l
	print("BESTIARY search box=%s" % str(find != null))
	if find != null:
		find.text = tr("Fuego")
		find.text_changed.emit(find.text)
		await snap.call("13_search_fire")
		find.text = ""
		find.text_changed.emit("")

	for o in world.menus.find_children("*", "OptionButton", true, false):
		var ob: = o as OptionButton
		if ob.is_visible_in_tree() and ob.item_count > 1 and ob.get_item_text(1) == "MVP":
			ob.select(1)
			ob.item_selected.emit(1)
	print("BESTIARY type pick -> %s" % str(B.kind_filter))
	B.kind_filter = "mvp"
	world.menus.show_guide()
	await snap.call("14_filter_mvp")
	B.kind_filter = ""
	B.map_filter = "glast"
	world.menus.show_guide()
	await snap.call("15_filter_glast")
	B.map_filter = "tower"
	world.menus.show_guide()
	await snap.call("16_filter_tower")
	B.map_filter = ""
	Save.data["entered"] = old_entered
	Save.mark_dirty()
	get_tree().quit()






func _itemfx_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	GameData.set_meta("no_spawn", true)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])


	var count: = func() -> String:
		var n: = 0
		var lit: = 0.0
		var seen: = {}
		var stack: Array = [world.fx_root]
		while not stack.is_empty():
			var nd: Node = stack.pop_back()
			if nd is RoEffect:
				n += 1
				lit += float((nd as RoEffect).intensity)
				if float((nd as RoEffect).intensity) > 0.01:
					seen["fx:" + str((nd as RoEffect).get("fx_name") if (nd as RoEffect).get("fx_name") != null else nd.name)] = true
				continue
			if nd is Sprite3D and (nd as Sprite3D).visible:
				n += 1
				lit += (nd as Sprite3D).modulate.a
				if (nd as Sprite3D).modulate.a > 0.01:
					seen["spr:%s@%s" % [nd.name, nd.get_parent().name]] = true
			stack.append_array(nd.get_children())
		for f in Vfx._flats:
			n += 1
			lit += (f[3] as Color).a
			if (f[3] as Color).a > 0.01:
				seen["flat%d" % int(f[0])] = true
		return "nodes=%d alpha_sum=%.2f %s" % [n, lit, seen.keys()]
	var crowd: = func(p: Player) -> void :
		for i in 30:
			var a: = TAU * i / 30.0
			var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * (3.0 + float(i % 3) * 2.0), true)
			if e != null:
				e.speed = 0.0
				e.max_hp = 999999.0
				e.hp = 999999.0
	for mode in ["1.0", "0.2", "0.0", "old0.2"]:
		var alpha: = float(mode.trim_prefix("old"))
		Save.set_setting("fx_alpha", alpha)
		world.apply_audio_settings()

		world.start_run("swordsman")
		world.menus.close()
		get_tree().paused = false
		await wait.call(0.5)
		var p: Player = world.player
		p.skills.clear()
		p.max_hp = 99999.0
		p.hp = 99999.0
		world._cam_distance = 20.0
		crowd.call(p)
		await wait.call(0.6)
		print("ITEMFX %s rose before %s" % [mode, count.call()])
		if mode.begins_with("old"):

			Vfx.dim = 1.0
			world._power_fx("frozen_rose", GameData.POWER_DROPS.frozen_rose, p)
		else:
			world.use_power("frozen_rose", p)
		await wait.call(0.5)
		print("ITEMFX %s rose 0.5s %s frozen=%d" % [mode, count.call(), world.enemies.filter( func(e): return e.status == "freeze").size()])
		await snap.call("rose_%s_a" % mode)
		await wait.call(1.5)
		print("ITEMFX %s rose 2s %s" % [mode, count.call()])
		await snap.call("rose_%s_b" % mode)
		world.abandon_run()
		get_tree().paused = false
		await wait.call(0.5)
		if mode.begins_with("old"):
			continue

		world.start_run("mage")
		world.menus.close()
		get_tree().paused = false
		await wait.call(0.5)
		p = world.player
		p.equipment.slots["acc1"] = Equipment.make("glacial_heart", 0)
		for k in 5:
			p.add_skill("cold_bolt")
		p.recompute()
		p.max_hp = 99999.0
		p.hp = 99999.0
		world._cam_distance = 20.0
		crowd.call(p)
		for k in 3:
			await wait.call(1.5)
			print("ITEMFX %s glacial %d %s frozen=%d" % [mode, k, count.call(), world.enemies.filter( func(e): return e.status == "freeze").size()])
			await snap.call("glacial_%s_%d" % [mode, k])
		world.abandon_run()
		get_tree().paused = false
		await wait.call(0.5)
	Save.set_setting("fx_alpha", 1.0)
	world.apply_audio_settings()

	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await wait.call(0.5)
	var hero: Player = world.player
	var traits: = ["lucky", "lucky", "lucky", "lucky", "ember", "serrated", "resonant", "vampiric", "venom", "echo"]
	var ti: = 0
	for k in hero.equipment.slots.keys():
		if ti >= traits.size() or k == "weapon":
			continue
		var want: = "acc" if str(k).begins_with("acc") else str(k)
		for id in GameData.ITEMS:
			var d: Dictionary = GameData.ITEMS[id]
			if str(d.get("slot", "")) == want and not d.get("fixed", false) and not d.get("unique", false) and not d.get("legendary", false) and not d.get("wings", false) and not d.has("soul_of"):
				var it: = Equipment.make(id, 3)
				it["trait"] = traits[ti]
				hero.equipment.slots[k] = it
				print("ITEMFX trait %s: %s %s" % [k, id, Equipment.trait_of(it).text])
				ti += 1
				break
	hero.recompute()
	print("ITEMFX effects drop_find=%.3f proc_chance=%.3f skill_burn=%.3f bleed_hit=%.3f kill_heal=%.4f" % [float(hero.effects.get("drop_find", 0.0)), 
		float(hero.effects.get("proc_chance", 0.0)), float(hero.effects.get("skill_burn", 0.0)), float(hero.effects.get("bleed_hit", 0.0)), float(hero.effects.get("kill_heal", 0.0))])
	var BS = load("res://scripts/ui/bonus_summary.gd")
	var src: Array = BS.of_player(hero)
	var gear: Dictionary = src[0][1]
	print("ITEMFX summary gear: ", BS.ROWS.filter( func(r): return absf(float(gear.get(r[0], 0.0))) >= 0.0005).map( func(r): return "%s=%s" % [r[0], BS._value(r, float(gear[r[0]]))]))
	BS.open(world.menus, src)
	await wait.call(0.5)
	await snap.call("summary")
	get_tree().quit()










func _menufix_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var view: = get_viewport().get_visible_rect().size
	var anchor: = Button.new()
	anchor.position = Vector2(300, view.y - 120)
	anchor.size = Vector2(40, 40)
	world.menus._root.add_child(anchor)
	for words in [60, 100, 160, 900]:
		var panel: = PanelContainer.new()
		var l: = Label.new()
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 260
		l.text = " ".join(range(words).map( func(i): return "palabra%d" % i))
		panel.add_child(l)
		world.menus._root.add_child(panel)
		world.menus._place_item_card.call_deferred(panel, anchor)
		await get_tree().create_timer(1.5, true, false, true).timeout
		print("TALLCARD words=%d view=%s pos=%s size=%s scale=%.2f alpha=%.1f" % [words, str(view), str(panel.global_position), 
			str(panel.size), panel.scale.x, panel.modulate.a])
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/card_%d.png" % [dir, words])
		panel.queue_free()
	anchor.queue_free()

	Save.set_setting("text_size", UiKit.TEXT_SIZES[-1])
	world.menus.auto_pick = true
	world.start_run("mage")
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.show_equipment("weapon")
	await get_tree().create_timer(0.4, true, false, true).timeout
	var slot: = Button.new()
	slot.position = Vector2(300, view.y - 60)
	slot.size = Vector2(40, 40)
	world.menus._root.add_child(slot)
	world.menus._show_item_hover(Equipment.make("clone_blade", 2), slot)
	await get_tree().create_timer(0.5, true, false, true).timeout

	var card = world.menus._hover_card
	if card != null and is_instance_valid(card):
		print("TALLCARD real pos=%s size=%s scale=%.2f" % [str(card.global_position), str(card.size), card.scale.x])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/real_card.png" % dir)
	Save.set_setting("text_size", 1.0)
	world.menus._hide_item_hover()
	slot.queue_free()
	world.menus.close()


	var eq: Equipment = world.player.equipment
	eq.bag.clear()
	var locked: = Equipment.make("knife", 0)
	locked["lock"] = true
	for it in [Equipment.make("clone_blade", 2), Equipment.make("excalibur", 0), Equipment.make("knife", 1), locked]:
		eq.bag.append(it)
	var coins0: = Save.material("legend_coin")
	print("MENUFIX unlocked_value=%s" % str(eq.unlocked_value()))
	world.menus.show_inventory()
	await get_tree().create_timer(0.3, true, false, true).timeout
	for b in world.menus.find_children("*", "Button", true, false):
		if (b as Button).text.begins_with(tr("Sin candado (%d)").get_slice("(", 0)) and (b as Button).is_visible_in_tree():
			(b as Button).pressed.emit()
			await get_tree().process_frame
			print("MENUFIX ask=%s" % (b as Button).text)
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/sell_ask.png" % dir)
			(b as Button).pressed.emit()
			break
	await get_tree().create_timer(0.3, true, false, true).timeout
	print("MENUFIX bag after=%s coins+%d" % [str(eq.bag.map( func(it): return str(it.id))), Save.material("legend_coin") - coins0])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/sold.png" % dir)
	world.menus.close()


	Save.set_setting("pick_limit_typed", true)
	world.menus.show_pick_order()
	await get_tree().create_timer(0.4, true, false, true).timeout
	var field: LineEdit = null
	for l in world.menus.find_children("*", "LineEdit", true, false):
		if (l as LineEdit).is_visible_in_tree():
			field = l
			break
	if field != null:
		field.grab_focus()
		field.text = "7"
		for b in world.menus.find_children("*", "Button", true, false):
			if (b as Button).text == tr("Lista"):
				(b as Button).pressed.emit()
				break
	await get_tree().create_timer(0.4, true, false, true).timeout
	print("MENUFIX typed limits=%s typed=%s" % [str(Save.setting("pick_limits", {})), str(Save.setting("pick_limit_typed", false))])
	world.menus.close()

	world.menus.show_legend_souls()
	await get_tree().create_timer(0.3, true, false, true).timeout
	var focus: = get_viewport().gui_get_focus_owner()
	print("MENUFIX souls focus=%s touch=%s" % [focus.get_class() if focus != null else "none", str(MouseWalk.touch())])
	get_tree().quit()







func _bestmem_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var B = load("res://scripts/ui/bestiary.gd")
	var old_entered = (Save.data.get("entered", {}) as Dictionary).duplicate()
	for sid in GameData.STAGES:
		Save.mark_entered(sid)
	var mem: = func() -> String:
		return "static=%.1fMB tex=%.1fMB sprites=%d crops=%d" % [OS.get_static_memory_usage() / 1048576.0, 
			Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, RoAssets._sprites.size(), 
			StagePreview._crops.size()]

	var frames: = func(secs: float, each: = Callable()) -> int:
		var worst: = 0
		var last: = Time.get_ticks_usec()
		var end: = last + int(secs * 1000000.0)
		var n: = 0
		while Time.get_ticks_usec() < end:
			await get_tree().process_frame
			var now: = Time.get_ticks_usec()
			worst = maxi(worst, now - last)
			n += 1
			if now - last > 34000:
				print("BESTMEM slow frame %d: %.1fms" % [n, (now - last) / 1000.0])
			last = now
			if each.is_valid():
				each.call()
		return worst
	print("BESTMEM before %s" % mem.call())
	world.menus._guide_tab = "bestiary"
	B.picked = ""
	world.menus.show_guide()
	var worst: int = await frames.call(12.0)
	print("BESTMEM open 12s %s worst=%.1fms" % [mem.call(), worst / 1000.0])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/01_open.png" % dir)
	var list: ScrollContainer = null
	for s in world.menus.find_children("*", "ScrollContainer", true, false):
		if (s as ScrollContainer).custom_minimum_size == Vector2(B.LIST_W, B.LIST_H):
			list = s
	print("BESTMEM list=%s" % str(list != null))
	if list != null:
		worst = await frames.call(14.0, func(): list.scroll_vertical += 12)
		print("BESTMEM scrolled %s worst=%.1fms at=%d" % [mem.call(), worst / 1000.0, list.scroll_vertical])
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/02_bottom.png" % dir)
		worst = await frames.call(3.0)
		print("BESTMEM settled %s worst=%.1fms" % [mem.call(), worst / 1000.0])


	StagePreview._crops.clear()
	B.picked = "l_seyren"
	world.menus.show_guide()
	for wait in [0.4, 0.6, 1.0]:
		await get_tree().create_timer(wait, true, false, true).timeout
		var shown: = 0
		var lit: = 0
		for s in world.menus.find_children("*", "ScrollContainer", true, false):
			var sc: = s as ScrollContainer
			if sc.custom_minimum_size != Vector2(B.LIST_W, B.LIST_H) or sc.get_child_count() == 0:
				continue
			for b in sc.get_child(0).get_children():
				if b is Button and (b as Button).visible and b.position.y + b.size.y >= sc.scroll_vertical and b.position.y <= sc.scroll_vertical + sc.size.y:
					shown += 1
					var pics: Array = b.find_children("*", "TextureRect", true, false)
					if not pics.is_empty() and (pics[0] as TextureRect).texture != null:
						lit += 1
		print("BESTMEM reopen +%.1fs portraits in sight %d/%d crops=%d" % [wait, lit, shown, StagePreview._crops.size()])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/03_reopen.png" % dir)
	world.menus._guide_tab = "basics"
	world.menus.show_guide()
	await frames.call(1.0)
	print("BESTMEM closed %s" % mem.call())
	Save.data["entered"] = old_entered
	Save.mark_dirty()
	get_tree().quit()









func _pickauto_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	AutoPick.log_picks = true
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	var prefs: = func(cid: String, order: Array, limits: Dictionary, bans: Array) -> void :
		Save.set_setting("pick_order", {cid: order})
		Save.set_setting("pick_limits", {cid: limits})
		Save.set_setting("pick_bans", {cid: bans})
		Save.set_setting("endless_auto_pick", true)
	var press: = func(text: String) -> bool:
		for b in world.menus.find_children("*", "BaseButton", true, false):
			if b is Button and (b as Button).text == text and (b as Button).is_visible_in_tree():
				(b as Button).pressed.emit()
				return true
		return false
	if Array(OS.get_cmdline_user_args()).any( func(a): return str(a).begins_with("--net-join=")):
		await _pickauto_guest(dir, wait, snap, prefs, press)
		return
	await wait.call(1.5)

	var fresh: = {"kind": "skill", "id": "arrow_shower", "level": 1, "rarity": 0}
	var evo: = {"kind": "evolve", "id": "double_strafe", "to": "double_strafe_x", "level": 10, "rarity": 0}
	var up: = {"kind": "skill", "id": "charge_arrow", "level": 4, "rarity": 2}
	var dex: = {"kind": "stat", "id": "dex", "level": 9, "rarity": 1}
	var order: = ["charge_arrow", "dex"]
	var label: = func(c: Dictionary) -> String: return "%s:%s" % [c.kind, c.id]
	print("AUTOPICK rule fill=on  [new, evo, up, dex] -> ", label.call(AutoPick.choose([up, dex, fresh, evo], order, {}, true)))
	print("AUTOPICK rule fill=on  [evo, up, dex] -> ", label.call(AutoPick.choose([up, dex, evo], order, {}, true)))
	print("AUTOPICK rule fill=on  [up, dex] -> ", label.call(AutoPick.choose([up, dex], order, {}, true)))
	print("AUTOPICK rule fill=off [new, evo, up, dex] -> ", label.call(AutoPick.choose([up, dex, fresh, evo], order, {}, false)))
	var fresh2: = {"kind": "skill", "id": "improve_concentration", "level": 1, "rarity": 1}
	print("AUTOPICK rule fill=on two new, order has improve_concentration -> ", label.call(AutoPick.choose([fresh, fresh2, up], ["improve_concentration"], {}, true)))
	var lv2: = {"kind": "skill", "id": "arrow_shower", "level": 2, "rarity": 3}
	print("AUTOPICK rule limit Nv1 [arrow_shower Nv2 (rare), dex] -> ", label.call(AutoPick.choose([lv2, dex], [], {"arrow_shower": 1}, true)))
	print("AUTOPICK rule limit Nv1 alone [arrow_shower Nv2] -> ", label.call(AutoPick.choose([lv2], [], {"arrow_shower": 1}, true)))
	var rare_new: = {"kind": "skill", "id": "arrow_shower", "from": 0, "level": 2, "rarity": 1}
	print("AUTOPICK rule limit Nv1, a rare new card [arrow_shower 0->2, dex] -> ", label.call(AutoPick.choose([dex, rare_new], ["dex"], {"arrow_shower": 1}, true)))

	world.menus._run_class = "archer"
	if world.net.host():
		world.menus.show_coop()
		await wait.call(0.8)
		await snap.call("01_coop_room")
		print("AUTOPICK room priority button pressed=", press.call(tr("Prioridad de mejoras")))
		await wait.call(0.5)
		await snap.call("02_room_priority")
		press.call(tr("Listo"))
		world.net.leave()
		world.menus.close()


	prefs.call("archer", ["double_strafe", "agi", "dex"], {"double_strafe": 5, "arrow_shower": 1, "agi": 5, "luk": 1}, ["double_strafe", "arrow_shower"])
	world.start_run("archer")
	world.menus.close()
	get_tree().paused = false
	await wait.call(0.6)
	var p: Player = world.player
	p.banishes = 2
	GameData.set_meta("tour_god", true)

	Save.set_setting("endless_auto_pick", true)
	print("AUTOPICK run start skills=%s stats=%s holy_water=%d slots=%d/%d" % [p.skills.keys(), p.stats, p.banishes, p.count_skills(false), p.max_skills()])
	world.menus.show_pick_order()
	await wait.call(0.5)
	await snap.call("03_window_run")
	var limit_pick: OptionButton = null
	for o in world.menus.find_children("*", "OptionButton", true, false):
		if (o as OptionButton).is_visible_in_tree():
			limit_pick = o
	if limit_pick != null:
		limit_pick.show_popup()
		await wait.call(0.3)
		await snap.call("04_limit_popup")
		limit_pick.get_popup().hide()
	press.call(tr("Listo"))
	await wait.call(0.3)
	p.pending_levels = 24
	var t: = 0.0
	while p.pending_levels > 0 and t < 30.0:
		await wait.call(0.2)
		t += 0.2
		if world.menus.is_open():
			print("AUTOPICK window open: ", world.menus.mode())
			world.menus.close()
			get_tree().paused = false
	await snap.call("05_after_picks")
	var levels: = {}
	for id in p.skills:
		levels[id] = int(p.skills[id].level)
	print("AUTOPICK end skills=%s stats=%s banished=%s holy_water=%d" % [levels, p.stats, p.banished, p.banishes])
	var stale: = 0
	for i in 200:
		if p.build_choices().any( func(c): return p.banished.has("%s:%s" % [c.kind, c.id])):
			stale += 1
	print("AUTOPICK end offers with a banished option: %d of 200" % stale)
	world.menus.show_pick_order()
	await wait.call(0.5)
	await snap.call("06_window_after")
	press.call(tr("Listo"))

	p.banishes = 0
	Save.set_setting("pick_limits", {"archer": {"dex": 1}})
	Save.set_setting("pick_bans", {"archer": ["dex"]})
	p.pending_levels = 3
	t = 0.0
	while p.pending_levels > 0 and t < 10.0:
		await wait.call(0.2)
		t += 0.2
	print("AUTOPICK no holy water: banished=%s holy_water=%d" % [p.banished, p.banishes])
	get_tree().quit()




func _pickauto_guest(_dir: String, wait: Callable, snap: Callable, prefs: Callable, press: Callable) -> void :
	var cid: = ""
	for a in OS.get_cmdline_user_args():
		if str(a).begins_with("--net-class="):
			cid = str(a).substr(12)
	prefs.call(cid, ["agi", "dex"], {"agi": 5, "dex": 1}, ["agi", "dex"])

	Save.data.upgrades["fly_wing"] = 3
	var t: = 0.0
	while not (world.running and world.player != null) and t < 60.0:
		await wait.call(0.5)
		t += 0.5
	await wait.call(1.0)


	world.menus.auto_pick = false
	Save.set_setting("endless_auto_pick", true)
	print("AUTOPICK guest running class=%s client=%s holy_water=%d" % [cid, str(world.net.is_client()), world.player.banishes])
	var shot: = false
	t = 0.0
	var said: = -1
	while world.running and t < 90.0:
		await wait.call(0.2)
		t += 0.2
		var m: String = world.menus.mode()
		if m.begins_with("job"):
			world.do_job_change(0)
		elif m == "level_up" and not world.net.offered.is_empty():

			world.menus.hide_level_up()
			get_tree().paused = false
			world.auto_choose_client(world.net.offered)
		if not shot and world.player.level >= 3:
			shot = true
			world.menus.show_pick_order()
			await wait.call(0.5)
			await snap.call("guest_window")
			press.call(tr("Listo"))
		if int(t) % 10 == 0 and int(t) != said:
			said = int(t)
			print("AUTOPICK guest t=%.0f lv=%d stats=%s banished=%s holy_water=%d" % [world.time, world.player.level, world.player.stats, world.player.banished, world.player.banishes])
	get_tree().quit()


func _naght_test(dir: String, mode: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])


	var auto: = mode.begins_with("auto")
	if mode != "auto":
		GameData.set_meta("tour_god", true)

	world.start_tower(_tower_build(), 100, mode == "hel")
	if mode == "hel" and world.tower != null:
		world.tower.floor = 100
	world.menus.auto_pick = true
	var raid: = world.raid
	while raid.state != "portal":
		await wait.call(0.2)
	await wait.call(1.0)
	await snap.call("00_portal")
	world.player.position = raid.portal_pos
	var talk_t0: = Time.get_ticks_msec()
	await wait.call(3.5)
	await snap.call("00_talk")
	await wait.call(3.5)
	await snap.call("00_talk2")
	print("NAGHTTEST on the portal sealed=%s state=%s" % [raid.portal_sealed, raid.state])
	while raid.state != "intro" and raid.state != "fight":
		await wait.call(0.2)
	print("NAGHTTEST let in after %.1f s" % ((Time.get_ticks_msec() - talk_t0) / 1000.0))
	await wait.call(1.0)
	await snap.call("01_hall")
	while raid.state != "fight":
		await wait.call(0.2)
	await wait.call(1.2)
	await snap.call("02_naght")
	var boss: = raid.boss
	print("NAGHTTEST boss hp=%d dmg=%d radius=%.1f" % [boss.max_hp, boss.damage, raid.radius])
	if auto:
		world.autopilot = true
		if mode == "autogod":

			boss.max_hp /= 3000.0
			boss.hp = boss.max_hp
		var t0: = 0.0
		while raid.state == "fight" and world.running and t0 < 900.0:
			await wait.call(1.0)
			t0 += 1.0
		print("NAGHTTEST auto t=%d state=%s boss=%d%% hp=%d/%d fails=%d phase=%d" % [t0, raid.state, 
			roundi(100.0 * boss.hp / boss.max_hp) if is_instance_valid(boss) else -1, world.player.hp, world.player.max_hp, 
			raid.stats.fails, raid.phase + 1])
		get_tree().quit()
		return

	await wait.call(4.0)
	await snap.call("03_p1")
	for ab_id in ["starfall"]:
		raid._cast = {}
		world.fx_layer(GameData.MVP_FX_PRIORITY)
		raid._start(_ab(raid, ab_id))
		world.fx_layer(0)
		await wait.call(1.6)
		await snap.call("04_%s" % ab_id)
		await wait.call(3.0)
	boss.hp = boss.max_hp * 0.74
	await wait.call(4.0)
	await snap.call("05_p2_ice")
	raid._cast = {}
	world.fx_layer(GameData.MVP_FX_PRIORITY)
	raid._start(_ab(raid, "lances"))
	world.fx_layer(0)
	await wait.call(1.0)
	await snap.call("06_lances")
	await wait.call(4.0)
	boss.hp = boss.max_hp * 0.49
	await wait.call(3.0)
	await snap.call("07_intermission")
	print("NAGHTTEST inter state=%s echoes=%d" % [raid.epic.state, raid.epic._echoes.size()])
	for e in raid.epic._echoes.duplicate():
		world.damage_enemy(e, 1e+15)
	await wait.call(2.5)
	await snap.call("08_crash")
	print("NAGHTTEST after inter state=%s vuln=%.1f in_enemies=%s" % [raid.epic.state, raid.epic.vuln, world.enemies.has(boss)])
	await wait.call(2.0)
	for ab_id in ["twin_sweep", "brand"]:
		raid._cast = {}
		raid._objects = raid._objects.filter( func(o): return not o.get("solo", false))
		world.fx_layer(GameData.MVP_FX_PRIORITY)
		raid._start(_ab(raid, ab_id))
		world.fx_layer(0)
		await wait.call(2.4)
		await snap.call("09_%s" % ab_id)
		await wait.call(5.0)
	boss.hp = boss.max_hp * 0.24
	await wait.call(6.0)
	await snap.call("10_p4_night")
	print("NAGHTTEST p4 radius=%.1f phase=%d" % [raid.radius, raid.phase])
	world.damage_enemy(boss, 1e+18)
	await wait.call(2.5)
	await snap.call("11_won")
	print("NAGHTTEST won state=%s mvps=%d" % [raid.state, world.run_mvps])
	await wait.call(4.0)
	await snap.call("12_won_b")

	var cls: = world.player.class_id
	world.player.equipment.bag.clear()
	print("NAGHTTEST wings chest=%s due=%s" % [world.pickups.any( func(p): return str(p.get("unique", "")) == GameData.TOWER_WINGS), world._wings_due(world.player)])
	world._wings_got(world.player)
	print("NAGHTTEST wings again due=%s classes=%s" % [world._wings_due(world.player), Save.tower_wings()])
	Save.tower_wings().erase(cls)
	print("NAGHTTEST wings other class due=%s" % world._wings_due(world.player))
	get_tree().quit()


func _ab(raid: MvpRaid, id: String) -> Dictionary:
	for ab in raid.data.abilities:
		if ab.id == id:
			return ab
	return {}






func _face_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	for pair in [["sunglasses", 3, "mid"], ["angel_kiss", 0, "low"]]:
		Save.add_to_storage(Equipment.make(pair[0], pair[1]))
		Save.set_loadout_slot("swordsman", pair[2], str(Save.storage().back().uid))
	print("FACETEST pieces=%d of %d slots" % [Save.loadout_pieces("swordsman"), Save.loadout("swordsman").size()])
	world.menus.show_loadout("swordsman")
	await wait.call(0.8)
	await snap.call("00_loadout")
	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	print("FACETEST run revives=%d str_pct=%.2f all=%.2f vs_mvp=%.2f mid=%s low=%s" % [p.revives, float(p.stat_pct.str), float(p.stat_pct.luk), 
		p.vs_mvp, p.equipment.slots.mid.id if p.equipment.slots.mid != null else "-", p.equipment.slots.low.id if p.equipment.slots.low != null else "-"])
	world.place_camera(p.position)
	await wait.call(1.0)
	await snap.call("01_hero")
	world.menus.show_equipment("mid")
	await wait.call(0.8)
	await snap.call("02_equip")
	world.menus.close()
	get_tree().paused = false
	Save.add_tower_build(RunSave.hero_snapshot(world))
	world.abandon_run()
	GameData.remove_meta("no_spawn")
	await wait.call(0.5)
	world.start_tower(Save.tower_builds().size() - 1, 1)
	world.menus.auto_pick = true
	await wait.call(1.0)
	p = world.player
	print("FACETEST tower revives=%d mid=%s low=%s" % [p.revives, p.equipment.slots.mid.id if p.equipment.slots.mid != null else "-", 
		p.equipment.slots.low.id if p.equipment.slots.low != null else "-"])

	var before: = Save.storage().size()
	world.menus.auto_pick = false
	world.tower._face_drop(7)
	await wait.call(1.6)
	await snap.call("03_drop")
	print("FACETEST drop stored=%d" % (Save.storage().size() - before))


	var eq: Equipment = world.player.equipment
	for i in range(eq.bag.size() - 1, -1, -1):
		if Equipment.found_face(eq.bag[i]):
			print("FACETEST sold z=%d left in storage=%d" % [eq.sell_from_bag(i), Save.storage().size() - before])
	print("FACETEST worn can_sell=", Equipment.can_sell(eq.slots.mid))
	get_tree().quit()




func _fetch_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	Save.add_pet("poring")
	Save.set_active_pet("poring")
	Save.set_pet_skin("poring")
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	for on in [true, false]:
		Save.set_setting("pet_fetch", on)
		world.start_run("swordsman")
		world.menus.close()
		get_tree().paused = false
		var p: Player = world.player
		await get_tree().create_timer(0.6, true, false, true).timeout
		var at: = world.map.find_point_around(p.position, 34.0, 38.0)
		world._drop_chest(at, 1, 0)
		var chest: Dictionary = world.pickups.back()
		print("FETCH on=%s pet=%s dist=%.1f" % [on, world.pet_of(p) != null, at.distance_to(p.position)])
		for k in 24:
			await get_tree().create_timer(0.25, true, false, true).timeout
			if k == 3 and on:
				await snap.call("fetch_mid")
			print("FETCH t=%.2f phase=%s left=%s mode=%s" % [k * 0.25, str(chest.get("fetch", "-")), world.pickups.has(chest), world.menus.mode()])
		world.menus.close()
		world.abandon_run()
		get_tree().paused = false
		await get_tree().create_timer(0.3, true, false, true).timeout
	get_tree().quit()





func _legends_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	var shots: = [0]
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [dir, shots[0], name])
		shots[0] += 1

	var cases: = [["swordsman", -1, "mysteltainn", "bash", false], ["mage", -1, "mighty_staff", "fire_wall", false], 
		["archer", -1, "ballista", "double_strafe", true], ["acolyte", -1, "quadrille", "heal", false], 
		["merchant", -1, "golden_axe", "mammonite", false], ["thief", 1, "ginnungagap", "back_stab", true], 
		["thief", 1, "ginnungagap", "back_stab_x", true], 
		["ninja", -1, "murasame", "throw_shuriken", false], ["gunslinger", -1, "crimson_bolt", "tracking", false], 
		["taekwon", -1, "survivors_rod", "flying_kick", false], ["acolyte", 1, "berserk_knuckle", "triple_attack", false]]
	for c in cases:
		var out: = []
		for armed in [false, true]:
			world.start_run(str(c[0]))
			world.menus.close()
			world.menus.auto_pick = true
			get_tree().paused = false
			var p: Player = world.player
			if int(c[1]) >= 0:
				p.job_change(int(c[1]))
			for id in p.skills.keys():
				p.skills.erase(id)
			var sid: String = c[3]
			for k in GameData.skill_cap(sid):
				p.add_skill(sid)
			if sid == "throw_shuriken":
				p.add_skill("mirror_image")
				p.make_mirrors(world, 3)

			if sid == "triple_attack":
				for cid in ["chain_combo", "combo_finish"]:
					for k in GameData.skill_cap(cid):
						p.add_skill(cid)
			if armed:
				p.equipment.slots["weapon"] = Equipment.make(str(c[2]), 0)
			p.recompute()
			get_tree().process_frame.connect( func():
				if is_instance_valid(p):
					p.hp = p.max_hp
					p.spheres = 5)
			world.meter.clear()
			if bool(c[4]):
				var e: = world.spawn_enemy("poring", p.position + Vector3(3.0, 0, 0.5), true)
				if e != null:
					e.max_hp = 100000000.0
					e.hp = 100000000.0
					e.speed = 0.0
			else:
				for i in 24:
					var a: = TAU * i / 24.0
					var e: = world.spawn_enemy("poring" if i % 2 == 0 else "lunatic", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(1.5, 6.0), true)
					if e != null:
						e.speed = 0.0
						e.max_hp = 400.0
						e.hp = 400.0
				if sid == "heal":
					p.hp = p.max_hp
			world.run_zeny = 3000
			var t0: = world.time
			for k in 8:
				await get_tree().create_timer(0.5, true, false, true).timeout
				if k == 5 and armed:
					await snap.call(str(c[2]))
			var dmg: = 0.0
			var kills: = 0
			for m in world.meter_sorted():
				dmg += float(m.dmg)
				kills += int(m.get("kills", 0))
			out.append("%s dmg=%d kills=%d" % ["CON" if armed else "sin", roundi(dmg), kills])
			world.abandon_run()
			get_tree().paused = false
			await get_tree().create_timer(0.3, true, false, true).timeout
		print("LGTEST %s %s: %s" % [c[2], c[3], " | ".join(out)])
	get_tree().quit()





func _navrail_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var n: = [0]
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [dir, n[0], name])
		n[0] += 1
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var m = world.menus
	m.show_class_select("swordsman")
	await wait.call(1.0)
	print("RAILTEST select mode=%s rail=%s key=%s town=%s running=%s" % [m._mode, m._rail != null and is_instance_valid(m._rail), m._rail_key, world.town, world.running])
	if m._rail != null and is_instance_valid(m._rail):
		print("RAILTEST rail pos=%s size=%s vis=%s idx=%d root_idx=%d" % [m._rail.position, m._rail.size, m._rail.is_visible_in_tree(), m._rail.get_index(), m._root.get_index()])
		for c in m.get_children():
			print("RAILTEST child %s %s" % [c.name, c.get_class()])
		for cl in get_tree().root.find_children("*", "CanvasLayer", true, false):
			print("RAILTEST layer %s %d vis=%s" % [cl.get_path(), cl.layer, cl.visible])
	await snap.call("select")
	m.show_album()
	await wait.call(1.0)
	await snap.call("album")
	m.show_char_make("swordsman")
	await wait.call(1.0)
	await snap.call("profile")
	m.show_loadout("swordsman")
	await wait.call(1.0)
	await snap.call("gear")
	print("RAILTEST mode=%s rail=%s" % [m._mode, m._rail != null and is_instance_valid(m._rail)])
	get_tree().quit()




func _frenzybtn_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var n: = [0]
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [dir, n[0], name])
		n[0] += 1
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	for sp in [1, 2, 3]:
		world.speed = sp
		world.menus.show_server_select("swordsman")
		await wait.call(0.8)
		await snap.call("map_%d" % sp)
	var ws = world.menus.find_children("*", "WorldSelect", true, false)
	if not ws.is_empty():
		ws[0]._select_region(ws[0].TOWER)
		await wait.call(0.8)
		await snap.call("tower")
	get_tree().quit()





func _buyclass_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var n: = [0]
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [dir, n[0], name])
		n[0] += 1
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var locked: Array = GameData.CLASSES.keys().filter( func(id): return not Save.class_unlocked(id))
	if locked.is_empty():
		print("BUYTEST no locked class")
		get_tree().quit()
		return
	var id: String = locked[0]

	var uargs: = OS.get_cmdline_user_args()
	if "--buy-class" in uargs and str(uargs[uargs.find("--buy-class") + 1]) in locked:
		id = str(uargs[uargs.find("--buy-class") + 1])
	Save.add_zeny(int(GameData.CLASSES[id].unlock_cost) * 2)
	world.menus.show_class_select(id)
	await wait.call(1.0)
	await snap.call("locked")
	var cs = world.menus.find_children("*", "RoCharSelect", true, false)
	var sel = cs[0] if not cs.is_empty() else null
	if sel != null:
		sel._try_play(id)
		await wait.call(0.4)
		await snap.call("asked")

		sel._close_buy()
		sel._buy_selected()
		await wait.call(0.4)
		await snap.call("bought")
	print("BUYTEST %s unlocked=%s" % [id, Save.class_unlocked(id)])
	get_tree().quit()







func _wingbind_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	Save.set_setting("onboarded", true)
	Save.data["classes"] = {"swordsman": {"level": 20, "xp": 0, "stats": {}, "rlv": 3}, 
		"archer": {"level": 7, "xp": 0, "stats": {}, "rlv": 10}, "mage": {"level": 5, "xp": 0, "stats": {}, "rlv": 1}, 
		"thief": {"level": 5, "xp": 0, "stats": {}, "rlv": 0}}
	for c in Save.data.classes:
		Save.unlock_class(c)



	Save.data["wing_feathers_spent"] = 16
	Save.data["wings_bound"] = false
	Save.data.storage = Save.storage().filter( func(st): return str(st.get("id", "")) != GameData.TOWER_WINGS)
	Save._tower()["wings"] = ["swordsman", "archer"]
	Save.add_to_storage({"id": GameData.TOWER_WINGS, "slots": 0, "cls": "swordsman", "refine": 10}, true)
	Save.add_to_storage({"id": GameData.TOWER_WINGS, "slots": 0, "cls": "archer", "refine": 2}, true)
	Save.add_to_storage({"id": GameData.TOWER_WINGS, "slots": 0, "refine": 4}, true)
	var w: Array = Save.storage().filter( func(st): return str(st.get("id", "")) == GameData.TOWER_WINGS)
	var sw: = str(w[0].uid)
	var ar: = str(w[1].uid)
	var bare: = str(w[2].uid)

	w[0]["refine"] = 10
	w[1]["refine"] = 2
	w[2]["refine"] = 4
	w[2].erase("cls")
	Save.loadouts()["swordsman"] = {"wings": sw}
	Save.loadouts()["archer"] = {"wings": sw}
	Save.loadouts()["mage"] = {"wings": bare}
	Save._bind_wings()
	print("WINGBIND sword pair +%d (3 expected) archer pair +%d (2) bare cls=%s +%d (mage, 1 expected)" % [int(Save.storage_item(sw).refine), 
		int(Save.storage_item(ar).refine), str(Save.storage_item(bare).get("cls", "")), int(Save.storage_item(bare).refine)])
	print("WINGBIND loadouts sword=%s (kept) archer=%s (none) mage=%s (kept)" % [Save.loadout("swordsman").get("wings", "-") == sw, 
		Save.loadout("archer").get("wings", "-"), Save.loadout("mage").get("wings", "-") == bare])
	print("WINGBIND feathers sword=%d (0) archer=%d (8) mage=%d (0) thief=%d (0) lowered=%s" % [Save.wing_feathers("swordsman"), 
		Save.wing_feathers("archer"), Save.wing_feathers("mage"), Save.wing_feathers("thief"), Save.data.get("wings_lowered", false)])
	Save.set_loadout_slot("archer", "wings", sw)
	print("WINGBIND archer can't wear the swordsman's: %s | block=%s | thief slot open=%s archer open=%s" % [Save.loadout("archer").get("wings", "-") != sw, 
		Menus._loadout_block("archer", Save.storage_item(sw), "wings"), GameData.wings_slot_open("thief"), GameData.wings_slot_open("archer")])
	var e: = Equipment.new("archer")
	print("WINGBIND equipment can_wear sword pair on archer=%s own=%s" % [e.can_wear(Save.storage_item(sw)), e.can_wear(Save.storage_item(ar))])
	var n: = 0
	while Save.refine_wings(ar):
		n += 1
	print("WINGBIND archer refined %d times to +%d (10 expected), sword refine=%s (false)" % [n, int(Save.storage_item(ar).refine), Save.refine_wings(sw)])
	Save.set_loadout_slot("archer", "wings", ar)
	world.enter_town("archer")
	await wait.call(4.0)
	world.menus.show_valkyrie_wings()
	await wait.call(0.8)
	await snap.call("archer_wings")
	world.menus._back_to_hub()
	world.menus._wing_pick = ""
	world.enter_town("thief")
	await wait.call(4.0)
	world.menus.show_valkyrie_talk()
	await wait.call(0.6)
	await snap.call("thief_talk")
	world.menus.show_valkyrie_wings()
	await wait.call(0.8)
	await snap.call("thief_wings")
	get_tree().quit()





func _wings_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shots: = [0]
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [dir, shots[0], name])
		shots[0] += 1
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	Save.data.rebirths["swordsman"] = 1
	Save.data["classes"] = {"swordsman": {"level": 20, "xp": 0, "stats": {}, "rlv": 10}, 
		"archer": {"level": 7, "xp": 0, "stats": {}, "rlv": 3}}
	Save.data.erase("wing_feathers_spent")

	Save.add_to_storage({"id": GameData.TOWER_WINGS, "slots": 0, "cls": "swordsman"}, true)
	Save.add_to_storage({"id": GameData.TOWER_WINGS, "slots": 0, "cls": "archer"}, true)
	var wings: Array = Save.storage().filter( func(st): return str(st.id) == GameData.TOWER_WINGS)
	var uid: = str(wings[0].uid)
	wings[0]["extra_slots"] = 1
	wings[0]["cards"] = ["baphomet_card"]
	Save.set_loadout_slot("swordsman", "wings", uid)
	print("WINGTEST feathers=%d (10 expected; all classes %d, 13 expected)" % [Save.wing_feathers("swordsman"), Save.wing_feathers()])
	world.enter_town("swordsman")
	await wait.call(4.0)
	world.menus.show_valkyrie_talk()
	await wait.call(0.6)
	await snap.call("talk")
	world.menus.show_valkyrie_wings()
	await wait.call(0.6)
	await snap.call("wings_0")

	Save.refine_wings(uid)
	world.menus._back_to_hub()
	world.town.wings_ceremony(1)
	for t in [0.4, 0.5, 0.4, 0.5]:
		await wait.call(t)
		await snap.call("ceremony")
	await wait.call(1.6)
	await snap.call("wings_1_back")
	var ok: = 1
	for i in 12:
		if Save.refine_wings(uid):
			ok += 1
	world.menus._wing_pick = ""
	print("WINGTEST refined=%d refine=%d feathers=%d" % [ok, int(Save.storage_item(uid).refine), Save.wing_feathers("swordsman")])
	world.menus.show_valkyrie_wings()
	await wait.call(0.6)
	await snap.call("wings_10")
	world.menus._back_to_hub()
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await wait.call(1.0)
	var p: Player = world.player
	var w = p.equipment.slots.get("wings")
	p.stats["str"] = int(p.base_stats.get("str", 0)) + 19
	if w != null:
		w.cards = ["baphomet_card"]
	p.recompute()
	var area: = float(Equipment.item_mods(w).get("area", 0.0)) if w != null else -1.0
	print("WINGTEST run wings=%s refine=%d sockets=%d cap=%.0f str_eff=%.1f (19 full) baph_area=%.4f (0.25 x1.3) fx=%s" % [w != null, 
		int(w.refine) if w != null else -1, Equipment.sockets(w) if w != null else -1, p.stat_cap, p.eff_stat("str"), area, 
		GameData.wing_fx(10)])

	var boss: = world.spawn_enemy(GameData.STAGES[world.stage_id].mvp, p.position + Vector3(4, 0, 0)) if world.has_method("spawn_enemy") else null
	if boss != null:
		boss.is_boss = true
		for id in p.skills:
			p.skills[id].cd = 10.0
		world.damage_by = p
		for i in 40:
			world.stagger.add(world, boss, 5.0)
			if boss.status == "stun":
				break
			world.clock += 0.6
		var cds: = []
		for id in p.skills:
			if GameData.SKILLS[id].type != "passive":
				cds.append("%s=%.1f" % [id, float(p.skills[id].cd)])
		print("WINGTEST break status=%s stun_left=%.2f (3.5 expected) cds=%s" % [boss.status, boss.status_time, ", ".join(cds)])
	await wait.call(0.5)
	await snap.call("run")
	get_tree().quit()






func _rebirthlv_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shots: = [0]
	var snap: = func(name: String) -> void :

		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [dir, shots[0], name])
		shots[0] += 1
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var top: = GameData.REBIRTH_CLASS_MAX_LEVEL
	Save.data.rebirths["swordsman"] = 1
	Save.data["classes"] = {
		"swordsman": {"level": top, "xp": 0, "stats": {"str": 20}, "rlv": 3}, 
		"gunslinger": {"level": 12, "xp": 0, "stats": {}, "rlv": 10}, 
		"archer": {"level": 7, "xp": 0, "stats": {}}}
	Save.data.rebirths["archer"] = 1
	Save.data.classes.archer["rlv"] = 6
	if not Save.data.has("unlocked"):
		Save.data["unlocked"] = {}
	Save.data.unlocked["gunslinger"] = true
	print("RLVTEST ready sw=%s gs=%s points sw=%d need sw lv1=%d climb=%d" % [Save.rebirth_lv_ready("swordsman"), Save.rebirth_lv_ready("gunslinger"), 
		Save.free_points("swordsman"), Save.class_xp_need("swordsman", 1), Save.class_climb_xp("swordsman")])
	world.menus.show_class_select("swordsman")
	for i in 2:
		await wait.call(0.7)
		await snap.call("select")
	world.menus.show_class_select("gunslinger")
	await wait.call(0.8)
	await snap.call("select_gs")

	world.enter_town("swordsman")
	await wait.call(5.0)
	await snap.call("town_call")
	await wait.call(0.8)
	await snap.call("town_call")
	world.menus.show_rebirth_lv("swordsman")
	await wait.call(0.8)
	await snap.call("valkyrie")
	print("RLVTEST take=%s rlv=%d lv=%d points=%d" % [Save.take_rebirth_lv("swordsman"), Save.rebirth_lv("swordsman"), 
		int(Save.class_progress("swordsman").level), Save.free_points("swordsman")])
	world.menus._back_to_hub()
	world.town.rebirth_lv_ceremony()
	for i in 4:
		await wait.call(0.55)
		await snap.call("ceremony")
	world.menus.show_rebirth_lv("swordsman")
	await wait.call(0.6)
	await snap.call("valkyrie_after")
	world.menus.show_loadout("swordsman")
	await wait.call(0.4)
	await snap.call("loadout")

	world.start_run("gunslinger")
	world.menus.close()
	get_tree().paused = false
	GameData.set_meta("no_spawn", true)
	await wait.call(1.0)
	await snap.call("run_still")
	Input.action_press("move_right")
	for i in 5:
		await wait.call(0.5)
		await snap.call("run_walk")
	Input.action_release("move_right")
	await wait.call(1.5)
	await snap.call("run_rays")
	var before: = int(Save.class_progress("gunslinger").level)
	var ups: = Save.add_class_xp("gunslinger", 99999999)
	print("RLVTEST cap: lv %d -> %d (+%d) share=%d" % [before, int(Save.class_progress("gunslinger").level), ups, 
		roundi(Save.class_climb_xp("gunslinger") * GameData.rebirth_run_share(Save.rebirth_lv("gunslinger")))])
	get_tree().quit()








func _songs_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("archer")
	world.menus.close()
	world.menus.auto_pick = true
	get_tree().paused = false
	var p: = world.player
	p.job_change(1)
	for id in ["dissonance", "poem_of_bragi", "assassin_cross_sunset"]:
		for k in 5:
			p.add_skill(id)
	p.recompute()
	for i in 14:
		var a: = TAU * i / 14.0
		var e: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(2.0, 4.5), true)
		if e != null:
			e.max_hp = 10000000.0
			e.hp = 10000000.0
			e.speed = 0.0
	var last: = "-"
	for k in 48:
		await get_tree().create_timer(0.5, true, false, true).timeout
		if p.song != last:
			last = p.song
			print("SONG t=%.1f now=%s haste=%.2f aspd_bonus=%.2f" % [k * 0.5, p.song, p.cd_mult, p.aspd_bonus])
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/song_%02d_%s.png" % [dir, k, p.song])
	print("SONG meter dissonance=", roundi(float(world.meter.get("dissonance", {}).get("dmg", 0.0))))
	get_tree().quit()





func _doram_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	var shots: = [0]
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [dir, shots[0], name])
		shots[0] += 1
	for stage in [["base", ["picky_peck", "scar_of_tarou", "silvervine_stem_spear", "catnip_meteor", "tuna_belly"], 
			["power_of_life", "power_of_land", "power_of_sea"]], 
			["job", ["arclouse_dash", "lunatic_carrot_beat", "silvervine_root_twist", "tuna_party", "bunch_of_shrimp", "picky_peck"], 
			["spirit_of_life", "spirit_of_land", "spirit_of_sea"]]]:
		world.start_run("doram")
		world.menus.close()
		world.menus.auto_pick = true
		get_tree().paused = false
		var p: = world.player
		if stage[0] == "job":
			p.job_change(0)
		for id in stage[1] + stage[2]:
			for k in 5:
				p.add_skill(id)
		p.recompute()
		get_tree().process_frame.connect( func():
			if is_instance_valid(p):
				p.hp = maxf(p.hp, p.max_hp * 0.5))
		for i in 18:
			var a: = TAU * i / 18.0
			var e: = world.spawn_enemy("poring" if i % 2 == 0 else "fabre", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(2.5, 6.0), true)
			if e != null:
				e.max_hp = 10000000.0
				e.hp = 10000000.0
				e.speed = 0.4
		var boss: = world.spawn_enemy("poring", p.position + Vector3(5, 0, 0), true)
		if boss != null:
			boss.max_hp = 100000000.0
			boss.hp = 100000000.0
			boss.speed = 0.0
		p.hp = p.max_hp * 0.5
		for k in 14:
			await get_tree().create_timer(0.9, true, false, true).timeout
			await snap.call(str(stage[0]))
		print("DORAMTEST %s job=%s effects=%s" % [stage[0], p.job2.get("id", ""), p.effects])
		var top: = []
		for r in world.meter_sorted().slice(0, 10):
			top.append("%s=%d" % [r.tag, roundi(r.dmg)])
		print("DORAMTEST meter=", top)
	get_tree().quit()





func _arenawalk_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("silent", true)
	for id in GameData.RAIDS:
		for rush in [true, false]:
			var data: Dictionary = load("res://scripts/core/boss_rush.gd").arena_data(id) if rush else (GameData.RAIDS[id] as Dictionary)
			var raid = load("res://scripts/core/mvp_raid.gd").new(world)
			raid.data = data
			var m: = RoMap.new()
			world.add_child(m)
			m.load_map(str(data.arena))
			var open: Array = raid._find_open(m, float(data.radius))
			var c: Vector3 = open[0]
			var r: float = open[1]
			var count: = func() -> int:
				var n: = 0
				for ty in m.height:
					for tx in m.width:
						var at: = m.cell_center(tx, ty)
						if Vector2(at.x - c.x, at.z - c.z).length() <= r and not m.cell_walkable(tx, ty):
							n += 1
				return n
			var before: int = count.call()
			m.open_cells(c, r)
			print("ARENAWALK %s %s map=%s r=%.0f shut_before=%d after=%d" % [id, "rush" if rush else "own", data.arena, r, before, count.call()])
			m.queue_free()
			if not rush and str(data.arena) == GameData.WB_ARENA:
				break
	get_tree().quit()






func _shape_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.set_setting("onboarded", true)
	Save.unlock_class("druid")
	var shot: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/shape_%s.png" % [dir, name])
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	for road in [["human", 0], ["wolf", 1], ["raptor", 2]]:
		world.menus.auto_pick = false
		world.start_run("druid", true)
		for i in 40:
			await wait.call(0.25)
			if world.menus._mode == "start_skill":
				break
		await wait.call(1.0)
		print("SHAPE window mode=%s" % world.menus._mode)
		await shot.call("pick_" + str(road[0]))
		var cards: Array = world.menus._root.find_children("*", "Button", true, false).filter( func(b): return b.custom_minimum_size.y >= 240.0)
		print("SHAPE cards=%d" % cards.size())
		if cards.size() > int(road[1]):
			(cards[int(road[1])] as Button).pressed.emit()
		await wait.call(1.6)
		var p = world.player
		print("SHAPE %s -> shape=%s skills=%s start_options=%s passives=%s wolf_ok=%s raptor_ok=%s mode=%s" % [road[0], p.druid_shape, p.skills.keys(), 
			p.start_options(), p.start_passive_options(), p.has_needs("werewolf"), p.has_needs("wereraptor"), world.menus._mode])
		await shot.call("skills_" + str(road[0]))
		world.menus.close()
		world.abandon_run()
		await wait.call(1.0)
	get_tree().quit()





func _startpick_shot(dir: String, args: PackedStringArray) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	Save.set_setting("onboarded", true)
	var list: = (str(args[args.find("--classes") + 1]) if args.has("--classes") else "druid,mage,ninja").split(",")
	for cid in list:
		Save.unlock_class(cid)
		world.menus.auto_pick = true
		world.start_run(cid)
		await get_tree().create_timer(2.0, true, false, true).timeout
		world.menus.close()
		world.menus.auto_pick = false
		var p = world.player
		world.menus.show_start_skill(p.start_options(), func(_id: String): pass, "", "", "", p.start_passive_options())
		await get_tree().create_timer(1.8, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/start_%s.png" % [dir, cid])
		print("STARTPICK %s skills=%d passives=%d" % [cid, p.start_options().size(), p.start_passive_options().size()])
		world.menus.close()


	if args.has("--heal-cards"):
		world.menus.auto_pick = true
		world.start_run("druid")
		await get_tree().create_timer(2.0, true, false, true).timeout
		world.menus.close()
		world.menus.auto_pick = false
		world.menus.show_level_up([{"kind": "skill", "id": "nature_shield", "level": 4, "from": 0, "rarity": 1, "w": 1.0}, 
			{"kind": "skill", "id": "heal", "level": 2, "from": 0, "rarity": 0, "w": 1.0}, 
			{"kind": "skill", "id": "kyrie_eleison", "level": 1, "from": 0, "rarity": 0, "w": 1.0}])
		await get_tree().create_timer(1.8, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/heal_cards.png" % dir)
		print("STARTPICK heal numbers: %s | chips %s" % [world.menus._skill_numbers("nature_shield", 4, true).strip_edges(), world.menus._skill_chips_for("nature_shield").map( func(c): return c[0])])
	get_tree().quit()






func _druid_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	var shots: = [0]
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [dir, shots[0], name])
		shots[0] += 1
	var stages: = [
		["human", false, ["ice_totem", "ice_cloud", "cutting_wind", "wind_bomb", "earth_flower", "nature_shield"], ["nature_logic", "truth_of_ice", "truth_of_wind", "truth_of_earth"]], 
		["wolf", false, ["nomercy_claw", "cruel_bite", "ice_totem"], ["werewolf", "beasty_nose", "truth_of_ice"]], 
		["raptor", false, ["shooting_feather", "flicking_tornado", "cutting_wind"], ["wereraptor", "sharp_eyes", "truth_of_wind"]], 
		["karnos_human", true, ["thundering_call", "ice_pillar", "earth_stamp", "earth_flower", "cutting_wind", "wind_bomb"], ["earth_bud", "nature_logic", "truth_of_earth"]], 
		["karnos_wolf", true, ["thundering_call", "double_slash", "claw_wave", "nomercy_claw"], ["werewolf", "wolf_instinct", "beasty_nose"]], 
		["karnos_raptor", true, ["thundering_call", "sharpen_hail", "typhoon_wing", "shooting_feather"], ["wereraptor", "raptorial_instinct", "sharp_eyes"]], 
		["ex_human", true, ["ice_totem_x", "cutting_wind_x", "earth_flower_x", "thundering_call_x", "earth_stamp_x"], ["earth_bud", "nature_logic"]], 
		["ex_human2", true, ["ice_pillar_x", "wind_bomb_x", "ice_cloud_x"], ["nature_logic"]], 
		["ex_wolf", true, ["nomercy_claw_x", "double_slash_x", "cruel_bite_x", "claw_wave_x"], ["werewolf", "wolf_instinct"]], 
		["ex_raptor", true, ["shooting_feather_x", "typhoon_wing_x", "flicking_tornado_x", "sharpen_hail_x"], ["wereraptor", "raptorial_instinct"]], 

		["basic_wolf", true, [], ["werewolf", "beasty_nose", "blood_howling", "iron_howling"]], 
		["basic_raptor", true, [], ["wereraptor", "sharp_eyes", "preening", "wind_veil"]], 

		["legend_magic", false, ["ice_totem", "cutting_wind", "earth_flower"], ["nature_logic"]], 
		["legend_beast", false, ["nomercy_claw", "cruel_bite"], ["werewolf"]], 

		["legend_feast", true, ["cruel_bite"], ["werewolf", "blood_howling", "iron_howling"]], 
		["legend_dive", true, [], ["wereraptor", "preening", "wind_veil"]], 
	]
	var only: = ""
	var args: = OS.get_cmdline_user_args()
	if "--only" in args:
		only = str(args[args.find("--only") + 1])
	for stage in stages:
		if only != "" and not str(stage[0]).contains(only):
			continue
		world.start_run("druid")
		world.menus.close()
		world.menus.auto_pick = true
		get_tree().paused = false
		var p: = world.player
		if stage[1]:
			p.job_change(0)
		for id in stage[3] + stage[2]:
			for k in 5:
				p.add_skill(id)
		p.recompute()
		if stage[0] in ["legend_feast", "legend_dive"]:
			p.equipment.slots.weapon = Equipment.make("dimensions_knife" if stage[0] == "legend_feast" else "frontier_axe", 0)
			p.recompute()
		if stage[0] == "legend_magic":
			p.effects["lg_nature_cycle"] = 0.5
		elif stage[0] == "legend_beast":
			p.effects["lg_beast_wind"] = 0.5
		get_tree().process_frame.connect( func():
			if is_instance_valid(p):
				p.hp = maxf(p.hp, p.max_hp * 0.5))
		for i in 18:
			var a: = TAU * i / 18.0
			var e: = world.spawn_enemy("poring" if i % 2 == 0 else "fabre", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(2.5, 6.0), true)
			if e != null:
				e.max_hp = 10000000.0
				e.hp = 10000000.0
				e.speed = 0.4
		var boss: = world.spawn_enemy("poring", p.position + Vector3(5, 0, 0), true)
		if boss != null:
			boss.max_hp = 100000000.0
			boss.hp = 100000000.0
			boss.speed = 0.0
		p.hp = p.max_hp * 0.5
		for k in 10:
			await get_tree().create_timer(0.8, true, false, true).timeout
			await snap.call(str(stage[0]))
		print("DRUIDTEST %s job=%s shape=%s mount=%s basic=%s charge=%s growth=%s skills=%s" % [stage[0], p.job2.get("id", ""), 
			Player.DRUID.form(p), p.mount().get("body", ""), p.def.basic, p.get_meta("druid_charge", 0), p.get_meta("druid_growth", 0), p.skills.keys()])
		print("DRUIDTEST %s stacks=%s aspd=%.1f basic_atk=%.1f bounces=%d proc=%.2f bleed_dmg=%.2f status=%.2f" % [stage[0], p.get_meta("druid_fury_n", 0), p.aspd(), p.basic_atk(), p.basic_bounces(), 
			float(p.effects.get("proc_chance", 0.0)), float(p.effects.get("bleed_dmg", 0.0)), float(p.effects.get("status_chance", 0.0))])
		print("DRUIDTEST %s weapon=%s lg=%s" % [stage[0], str(p.equipment.slots.weapon.id) if p.equipment.slots.weapon != null else "-", p.effects.keys().filter( func(k): return str(k).begins_with("lg_"))])
		var top: = []
		for r in world.meter_sorted().slice(0, 12):
			top.append("%s=%d" % [r.tag, roundi(r.dmg)])
		print("DRUIDTEST meter=", top)
	get_tree().quit()






func _lethalboss_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p._attack_timer = 999.0
	if "nocore" in OS.get_cmdline_user_args():
		GameData.set_meta("core_off", true)
		world._core_on = false
	for frail in [0.0, 9.0]:
		var boss: = world.spawn_enemy("dark_lord", p.position + Vector3(6, 0, 8.0 * frail / 9.0), true, false)
		var tomb: = world.spawn_enemy("poring", boss.position + Vector3(1.0, 0, 0), true, false)
		for e in [boss, tomb]:
			e.max_hp = 1e+18
			e.hp = e.max_hp
			e.speed = 0.0
		boss.is_boss = true
		var before: = boss.hp
		var l0: = int(world.smoke_stats.get("lethal", 0))
		for i in 40:
			p.crit = 1.0
			p.crit_dmg = 5.5
			p.hc_lethal_at = 1.0
			p.hc_lethal_chance = 1.0
			p.hc_assassinate = 0.0
			tomb.acid_frail = frail
			p._attack_timer = 999.0
			world.damage_tag = "test"
			world.damage_by = p
			world.damage_enemy(tomb, 100.0, Vector3.ZERO, "skill", "neutral")
			await get_tree().process_frame
		await get_tree().process_frame
		var nl: = maxi(1, int(world.smoke_stats.get("lethal", 0)) - l0)
		print("LETHALBOSS frail=%d boss_took=%s lethals=%d per_lethal=%s core=%s" % [int(frail), String.num_scientific(before - boss.hp), nl, String.num_scientific((before - boss.hp) / nl), world._core_on])


	var wb = load("res://scripts/core/world_boss.gd").new(world, {"conds": ["no_basic"], "boss": "dark_lord"})
	wb.state = "fight"
	var dummy: = world.spawn_enemy("poring", p.position + Vector3(0, 0, 9), true, false)
	dummy.max_hp = 1e+18
	dummy.hp = dummy.max_hp
	world.damage_tag = "basic"
	var from_basic: float = wb.on_hit(dummy, 100.0, "lethal", "neutral", p)
	var basic: float = wb.on_hit(dummy, 100.0, "basic", "neutral", p)
	world.damage_tag = "bash"
	var from_skill: float = wb.on_hit(dummy, 100.0, "lethal", "neutral", p)
	print("LETHALBOSS no_basic lethal_from_basic=%s basic=%s lethal_from_skill=%s" % [from_basic, basic, from_skill])
	wb.free()
	get_tree().quit()





func _druidweap_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	for g in ["m", "f"]:
		var lk: = Save.look("druid")
		lk["gender"] = g
		Save.set_look("druid", lk)
		for job in [false, true]:
			world.start_run("druid")
			world.menus.close()
			get_tree().paused = false
			await get_tree().create_timer(0.5, true, false, true).timeout
			var p: Player = world.player
			world._cam_distance = 9.0
			if job:
				p.job_change(0)
			var eq: Equipment = p.equipment


			if "stance" in OS.get_cmdline_user_args():
				get_tree().paused = true
				for d in 8:
					p.visual.hold_idle = false
					p.visual.play(RoVisual.PC_READY, true, true)
					p.visual.dir = d
					p.visual._refresh()
					await get_tree().create_timer(0.12, true, false, true).timeout
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png("%s/%s_%s_ready%d.png" % [dir, g, "karnos" if job else "druid", d])
				get_tree().paused = false
				continue
			for w in ["axe", "knife", "club", "buster"]:
				eq.slots.weapon = Equipment.make(w, 0)
				eq.slots.shield = Equipment.make("guard", 0) if w in ["axe", "knife"] else null
				p.recompute()
				p._build_visual()
				var name: = "%s_%s_%s" % [g, "karnos" if job else "druid", w]
				print("DRUIDWEAP %s view=%s shield=%s" % [name, p.weapon_view(), p.shield_view()])

				await get_tree().create_timer(0.9, true, false, true).timeout
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/%s_rest.png" % [dir, name])
				p.play_attack(Vector3(1, 0, 0.4).normalized())
				for f in 4:
					await get_tree().create_timer(0.07, true, false, true).timeout
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png("%s/%s_hit%d.png" % [dir, name, f])
	get_tree().quit()





func _wildbond_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	if not Save.data.has("unlocked"):
		Save.data["unlocked"] = {}
	Save.data.unlocked["druid"] = true
	for id in ["poring", "lunatic", "baphomet"]:
		Save.add_pet(id)
	Save.set_active_pet("poring")
	Save.set_pet_skin("poring")
	for row in [["druid", "lunatic"], ["swordsman", "lunatic"], ["druid", "baphomet"]]:
		Save.set_second_pet(str(row[1]))
		world.start_run(str(row[0]))
		world.menus.close()
		get_tree().paused = false
		var p: = world.player
		world._cam_distance = 11.0
		for i in 14:
			var a: = TAU * i / 14.0
			var e: = world.spawn_enemy("poring", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(3.0, 6.0), true)
			if e != null:
				e.max_hp = 10000000.0
				e.hp = 10000000.0
				e.speed = 0.2
		for k in 12:
			await get_tree().create_timer(0.5, true, false, true).timeout
			p.hp = p.max_hp
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/run_%s_%s.png" % [dir, row[0], row[1]])
		var top: = []
		for r in world.meter_sorted().slice(0, 6):
			top.append("%s=%d" % [r.tag, roundi(r.dmg)])
		print("WILDBOND %s pet=%s pet2=%s card=%.2f loot=%.2f pet2_visual=%s meter=%s" % [row[0], p.pet_id, p.pet2_id, 
			float(p._last_mods.get("card", 0.0)), float(p._last_mods.get("loot", 0.0)), 
			world.pet2 != null and is_instance_valid(world.pet2), top])
	world.enter_town("druid")
	await get_tree().create_timer(2.0, true, false, true).timeout
	world.menus._album_tab = "pets"
	world.menus.show_album()
	await get_tree().create_timer(0.6, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/album_pets.png" % dir)

	Save.set_second_pet("lunatic")
	var kit: = world.menus._kit_now("druid")
	Save.set_second_pet("baphomet")
	world.menus._kit_apply("druid", kit)
	var sw: = world.menus._kit_now("swordsman")
	print("WILDBOND kit pet2=%s restored=%s swordsman_kit_pet2=%s core_has_pet2=%s" % [kit.get("pet2", "?"), Save.second_pet(), 
		sw.get("pet2", "?"), Menus.BuildManager.core_of(kit).contains("pet2")])
	get_tree().quit()


func _taekwon_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	var shots: = [0]
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [dir, shots[0], name])
		shots[0] += 1
	var crowd: = func(p: Player, n: int) -> void :
		for i in n:
			var a: = TAU * i / n
			var e: = world.spawn_enemy("poring" if i % 2 == 0 else "lunatic", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(1.3, 3.2), true)
			if e != null:
				e.max_hp = 10000000.0
				e.hp = 10000000.0
				e.speed = 0.0
	for path in [-1, 0, 1]:
		world.start_run("taekwon")
		world.menus.close()
		world.menus.auto_pick = true
		get_tree().paused = false
		var p: = world.player
		get_tree().process_frame.connect( func():
			if is_instance_valid(p):
				p.hp = p.max_hp)
		crowd.call(p, 16)
		if path < 0:
			for id in ["tornado_kick", "heel_drop", "roundhouse_kick", "counter_kick", "flying_kick", "mild_wind"]:
				for k in 5:
					p.add_skill(id)
			p.recompute()
			for k in 16:
				await get_tree().create_timer(0.17, true, false, true).timeout
				await snap.call("kicks")
			var far: = world.spawn_enemy("poring", p.position + Vector3(7.5, 0, 1.0), true)
			if far != null:
				far.max_hp = 10000000.0
				far.hp = 10000000.0
				far.speed = 0.0
			p.skills.flying_kick.cd = 0.0
			for k in 4:
				await get_tree().create_timer(0.1, true, false, true).timeout
				await snap.call("flying")
			print("TKTEST base element=%s stance_rest=%.2f" % [p.basic_element(), p._stance_rest])
		else:
			for k in 2:
				p.add_skill("tornado_kick")
			p.job_change(path)
			var ids: = ["warmth_sun", "warmth_stars", "union"] if path == 0 else ["estin", "esma", "eswoo", "kaite", "soul_link", "mild_wind"]
			for id in ids:
				for k in 5:
					p.add_skill(id)
			p.recompute()
			for k in 12:
				await get_tree().create_timer(0.4, true, false, true).timeout
				await snap.call("sg" if path == 0 else "sl")
			print("TKTEST job=%s powers=%s" % [p.job2.get("id", ""), p.powers.keys()])
	var top: = []
	for r in world.meter_sorted().slice(0, 8):
		top.append("%s=%d" % [r.tag, roundi(r.dmg)])
	print("TKTEST meter=", top)
	get_tree().quit()





func _procfx_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	await wait.call(1.5)
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	world.start_run("mage")
	world.menus.close()
	await wait.call(1.5)
	var p: Player = world.player
	for c in [["proc_100", 1.0, true], ["proc_0", 0.0, true], ["own_at_proc_0", 0.0, false]]:
		Save.set_setting("fx_alpha_proc", c[1])
		world.apply_audio_settings()
		for i in 8:
			var e: Enemy = world.spawn_enemy("poring", p.position + Vector3(cos(i * 0.8) * 3.0, 0, sin(i * 0.8) * 3.0), true)
			if e != null:
				e.max_hp = 1000000000000.0
				e.hp = 1000000000000.0
		await wait.call(0.3)
		var before: Array = world.fx_root.get_children()
		p._proc_next.clear()
		var dim0: = Vfx.dim
		if c[2]:
			p._proc_cast(world, "lord_of_vermilion", 1)
		else:
			Vfx.hero = true
			Vfx.dim = world.own_fx_alpha
			Skills.cast(world, p, "lord_of_vermilion", 1)
			Vfx.hero = false
			Vfx.dim = 1.0
		await wait.call(0.5)
		var made: Array = world.fx_root.get_children().filter( func(n): return not before.has(n))
		print("PROCFX %s alpha=%.1f new_fx_nodes=%d dim_after=%.2f proc_flag_after=%s" % [c[0], c[1], made.size(), Vfx.dim, Vfx.proc])
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, c[0]])
		await wait.call(3.0)
	Save.set_setting("fx_alpha_proc", 1.0)
	world.menus.show_options("video")
	await wait.call(0.6)
	for sc in world.menus.find_children("*", "ScrollContainer", true, false):
		(sc as ScrollContainer).scroll_vertical = 100000
	await wait.call(0.6)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/options.png" % dir)
	world.menus.close()
	world.menus.show_pause()
	await wait.call(0.8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/pause.png" % dir)
	get_tree().quit()





func _banishevo_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player if world.player != null else Player.new()
	if p.get_parent() == null:
		add_child(p)
	p.skills["blitz_beat"] = {"level": 5, "cd": 0.3}
	p.banishes = 3
	p.banished.clear()
	var limits: = {"blitz_beat": 5}
	var bans: = ["blitz_beat"]
	var first: = AutoPick.cap_bans(p, limits, bans)
	for k in first:
		p.banishes -= 1
		p.banished.append(k)
	p.evolve("blitz_beat")
	var second: = AutoPick.cap_bans(p, limits, bans)
	print("BANISHEVO first=%s second=%s banished=%s holy_water=%d" % [first, second, p.banished, p.banishes])
	get_tree().quit()






func _sparecos_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var shot: = func(name: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	await wait.call(1.5)
	Save._cosmetics().spare.erase("poring_hat")
	Save.add_cosmetic("poring_hat")
	Save.add_coins(100)
	world.enter_town("swordsman")
	await wait.call(4.0)
	world.menus.show_gacha()
	await wait.call(1.0)
	var panel: Node = null
	for n in world.menus.find_children("*", "HBoxContainer", true, false):
		if n.has_method("_spin") and n.has_method("_tier"):
			panel = n
	var gs: GDScript = panel.get_script()
	var real_roll = null
	var coins0: = Save.coins()
	gs.force_rarity = "common"

	var ids: Array = GameData.COSMETICS.keys().filter( func(id): return str(GameData.COSMETICS[id].rarity) == "common" and str(id) != "poring_hat")
	for id in ids:
		Save.add_cosmetic(str(id))
	panel.call("_spin", "coins", 10)
	var t0: = Time.get_ticks_msec()
	while panel.get("_busy") and Time.get_ticks_msec() - t0 < 30000:
		await wait.call(0.3)
	await wait.call(0.8)
	await shot.call("1_gacha_after")
	var all_spares: = 0
	for id in GameData.COSMETICS:
		all_spares += Save.spares(str(id))
	print("SPARECOS spins=10 coins %d -> %d (paid 50) spares now %d" % [coins0, Save.coins(), all_spares])
	world.menus.close()
	await wait.call(0.5)

	Save.add_spare("poring_hat", 3)
	all_spares += 3
	world.menus.show_wardrobe("swordsman")
	await wait.call(1.2)
	await shot.call("2_wardrobe")
	var sells: Array = world.menus.find_children("*", "PanelContainer", true, false).filter( func(b): return b.has_meta("sell_spare"))
	print("SPARECOS wardrobe sell buttons=%d" % sells.size())
	if not sells.is_empty():
		var c1: = Save.coins()
		var before: = all_spares
		var click: = InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		(sells[0] as Control).gui_input.emit(click)
		await wait.call(0.5)
		var after: = 0
		for id in GameData.COSMETICS:
			after += Save.spares(str(id))
		print("SPARECOS sold one: coins +%d spares %d -> %d" % [Save.coins() - c1, before, after])
		await shot.call("3_wardrobe_sold")

	var c2: = Save.coins()
	for b in world.menus.find_children("*", "Button", true, false):
		if str(b.text).begins_with(tr("Cambiar %d repuestos (+%d PC)").get_slice("%d", 0)) and b.is_visible_in_tree():
			b.pressed.emit()
			break
	await wait.call(0.8)
	var left: = 0
	for id in GameData.COSMETICS:
		left += Save.spares(str(id))
	print("SPARECOS sold all: coins +%d spares left %d" % [Save.coins() - c2, left])
	await shot.call("4_wardrobe_all_sold")
	world.menus.close()
	await wait.call(0.5)

	Save.set_setting("gacha_auto_coins", true)
	world.menus.show_gacha()
	await wait.call(1.0)
	for n in world.menus.find_children("*", "HBoxContainer", true, false):
		if n.has_method("_spin") and n.has_method("_tier"):
			panel = n
	var c3: = Save.coins()
	panel.call("_spin", "coins", 5)
	t0 = Time.get_ticks_msec()
	while panel.get("_busy") and Time.get_ticks_msec() - t0 < 30000:
		await wait.call(0.3)
	await wait.call(0.8)
	left = 0
	for id in GameData.COSMETICS:
		left += Save.spares(str(id))
	print("SPARECOS auto coins: 5 spins paid 25, coins %d -> %d (+5 back expected), spares %d" % [c3, Save.coins(), left])
	await shot.call("5_gacha_auto_coins")
	Save.set_setting("gacha_auto_coins", false)
	get_tree().quit()





func _gacha_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout

	var pics: = {}
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		pics[name] = get_viewport().get_texture().get_image()
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	Save.add_coins(200)
	world.enter_town("swordsman")
	await wait.call(4.0)
	world.menus.show_gacha()
	await wait.call(1.0)
	await snap.call("00_idle")
	var panel: Node = null
	for n in world.menus.find_children("*", "HBoxContainer", true, false):
		if n.has_method("_spin") and n.has_method("_tier"):
			panel = n
	if panel == null:
		print("GACHATEST no panel")
		get_tree().quit()
		return
	var size_before: Vector2 = panel.size
	for rar in ["legendary", "rare", "common"]:
		var gs: GDScript = panel.get_script()
		gs.force_rarity = rar
		panel.call("_spin", "coins")
		var t0: = Time.get_ticks_msec()
		var k: = 0
		while panel.get("_busy") and Time.get_ticks_msec() - t0 < 20000:
			await wait.call(0.15)
			await snap.call("%s_%02d" % [rar, k])
			k += 1
		await wait.call(0.6)
		await snap.call("%s_end" % rar)
		print("GACHATEST %s frames=%d time=%.1fs size %s -> %s" % [rar, k, (Time.get_ticks_msec() - t0) / 1000.0, size_before, panel.size])
	(panel.get_script() as GDScript).force_rarity = ""
	for n in pics:
		pics[n].save_png("%s/%s.png" % [dir, n])
	get_tree().quit()






func _combatfix_test() -> void :
	GameData.set_meta("no_spawn", true)
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.3, true, false, true).timeout
	var p: Player = world.player
	p.max_hp = 1000000000.0
	p.hp = p.max_hp
	var e: = world.spawn_enemy("orc_zombie", p.position + Vector3(6.0, 0, 0), true)
	e.speed = 0.0
	e.max_hp = 1e+15
	e.hp = e.max_hp
	world.damage_by = p
	world.dots.burn_on(world, e, 1000000.0, "u_excalibur", p)
	var tags: = [e.burn_tag]

	for s in 12:
		world.dots.burn_on(world, e, 10.0, "magnum_break_x", p)
		await get_tree().create_timer(1.0, false).timeout
		tags.append(e.burn_tag)
	var rows: = []
	for k in world.meter:
		if "magnum" in str(k) or "excalibur" in str(k):
			rows.append("%s=%.0f" % [k, float(world.meter[k].get("dmg", 0.0))])
	print("COMBATFIX burn tags=%s rest=%s lit=%s rows=%s (Magnum Break's row grows under the big fire)" % [tags, 
		e.burn_rest_tag, e.burn_time > 0.0, rows])
	var b: = world.spawn_enemy("orc_lord", p.position + Vector3(-5.0, 0, 0), true)
	var brain_ok: = b != null and b.brain != null
	var state: = ""
	var after: = ""
	if brain_ok:
		b.speed = 0.0
		b.is_boss = true
		for i in 10:
			b.brain._start_attack(world)
			if b.brain._state == "slam" or b.brain._state == "windup":
				break
		state = b.brain._state
		var tells: int = b.brain._tells.size()
		for i in 40:
			world.stagger.add(world, b, 5.0)
			if b.status == "stun":
				break
			world.clock += 0.6
		after = "%s tells=%d->%d stun=%s" % [b.brain._state, tells, b.brain._tells.size(), b.status]
	print("COMBATFIX stagger brain=%s before=%s after=%s (chase, 0 tells, stun)" % [brain_ok, state, after])
	get_tree().quit()








const _UBUFF_CASES: = {
	"axe_sn": ["sn_axe", "u_quake", "still"], "axe_sn_mvp": ["sn_axe", "u_quake", "mvp"], 
	"axe_ws": ["ws_axe", "u_quake", "crowd"], "axe_ws_mvp": ["ws_axe", "u_quake", "mvp"], 
	"tiger_pala": ["pala_tiger", "u_tiger", "brawl"], "tiger_sniper": ["sniper_tiger", "u_tiger", "brawl"], 
	"tiger_pala_mvp": ["pala_tiger", "u_tiger", "mvpbrawl"], 
	"flies_stalker": ["stalker_flies", "u_flies", "crowd"], "flies_sniper": ["sniper_flies", "u_flies", "crowd"], "flies_stalker_mvp": ["stalker_flies", "u_flies", "mvp"], 
	"ankh_hw": ["hw_ankh", "u_ankh", "survive"], 
}


func _uniquebuff_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("mvp_at", 1000000000.0)
	GameData.set_meta("morroc_at", 1000000000.0)
	var args: = OS.get_cmdline_user_args()
	var rest: Array = Array(args).slice(args.find("--uniquebuff-test") + 2)
	var secs: = float(rest[rest.find("secs") + 1]) if rest.has("secs") else 16.0
	var cases: Array = rest.filter( func(c): return _UBUFF_CASES.has(c))
	if cases.is_empty():
		cases = _UBUFF_CASES.keys()
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	for c in cases:
		var spec: Array = _UBUFF_CASES[c]
		var res: = {}
		for variant in (["off"] if rest.has("offonly") else ["on"] if rest.has("ononly") else ["on", "off"]):
			seed(4242)
			var p: Player = await _ubuff_hero("%s/%s.json" % [dir, spec[0]])
			if p == null:
				print("UBUFF %s no build" % c)
				break
			var tag: String = spec[1]
			var mode: String = spec[2]
			p.revives = 0
			var foes: Array = []
			var want: = 0 if mode in ["mvp", "mvpbrawl"] else 30
			if mode in ["mvp", "mvpbrawl"]:
				var mvp: Enemy = world.spawn_enemy("eddga", p.position + Vector3(2.2, 0, 0), true)
				mvp.max_hp = 1e+30
				mvp.hp = mvp.max_hp
				mvp.speed = 0.0
				mvp.damage = p.max_hp * 0.06 if mode == "mvpbrawl" else 0.0
			var hits_hero: bool = mode in ["brawl", "survive", "mvpbrawl"]
			var refill: bool = mode in ["brawl", "mvpbrawl"]
			var dying: bool = mode == "crowd"

			var spawn: = func() -> void :
				var alive: = 0
				for o in foes:
					if is_instance_valid(o) and not o.dead:
						alive += 1
				while alive < want:
					alive += 1
					var a: = randf() * TAU
					var e: Enemy = world.spawn_enemy("orc_skeleton", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(1.5, 4.5), true)
					if e == null:
						break
					e.max_hp = 1e+30
					e.hp = e.max_hp
					if hits_hero:
						e.damage = p.max_hp * (0.035 if mode == "survive" else 0.03)
					else:
						e.damage = 0.0
						e.speed = 0.0
					foes.append(e)
			spawn.call()
			await get_tree().create_timer(0.5, true, false, true).timeout
			world.meter.clear()
			Engine.time_scale = 2.0
			var c0: = world.clock
			var kill_t: = 0.0
			var alive: = -1.0
			var stacks_seen: = 0
			var ankh_shots: = 0
			while world.clock - c0 < (240.0 if mode == "survive" else secs):
				await get_tree().process_frame
				if variant == "off":
					p.effects.erase(tag)
					p.powers.erase("tiger_rush")
				if refill:
					p.hp = p.max_hp

					if world.clock >= kill_t:
						kill_t = world.clock + 0.4
						var by: = world.nearest_enemy(p.position, 9.0)
						p._invuln = 0.0
						p.take_damage(p.max_hp * 0.06, world, by)
				stacks_seen = maxi(stacks_seen, int(p.uniq.get("tiger_n", 0)) if p.powers.has("tiger_rush") else 0)
				if mode == "survive" and int(p.uniq.get("ankh_count", 0)) > ankh_shots and not rest.has("noshots"):
					ankh_shots += 1
					await get_tree().create_timer(0.6, true, false, true).timeout
					await snap.call("%s_risen_%d" % [c, ankh_shots])
				if mode == "survive" and (p.fell or p.hp <= 0.0 or not world.running):
					alive = world.clock - c0
					break
				if dying and world.clock >= kill_t:
					kill_t = world.clock + 0.25
					var n_killed: = 0
					while n_killed < 3 and not foes.is_empty():
						var e = foes.pop_front()
						if not is_instance_valid(e) or e.dead:
							continue
						e.last_hit_by = p
						world._kill(e)
						n_killed += 1
					spawn.call()
			Engine.time_scale = 1.0
			var span: = maxf(0.01, world.clock - c0)
			var total: = 0.0
			var mine: = 0.0
			var rows: = []
			for r in world.meter_sorted():
				total += float(r.dmg)
				if str(r.tag) == tag or str(r.tag).ends_with(":" + tag):
					mine += float(r.dmg)
			for r in world.meter_sorted().slice(0, 6):
				rows.append("%s:%.1f%%" % [r.tag, 100.0 * float(r.dmg) / maxf(1.0, total)])
			res[variant] = total / span
			var revived: = int(p.uniq.get("ankh_count", 1 if p.uniq.get("ankh_used", false) else 0))
			var urow: Dictionary = world.meter.get(tag, {})
			print("UBUFF %s %s row hits=%d avg=%s quake_kind old=%.1f new=%.1f fury_mult=%.2f flies=%d brood=%d enemies=%d" % [c, variant, int(urow.get("hits", 0)), 
				String.num_scientific(float(urow.get("dmg", 0.0)) / maxf(1.0, float(urow.get("hits", 0)))), p.proc_mult * GameData.proc_level_mult(p.level), 
				p.proc_kind_mult(false) * 1.5, Uniques.tiger_mult(p), (p.uniq.get("flies", []) as Array).size(), (p.uniq.get("fly_brood", []) as Array).size(), world.enemies.size()])
			print("UBUFF %s kills=%d" % [c, world.kills])
			print("UBUFF %s %s dps=%s unique=%s share=%.1f%% span=%.1fs alive=%s revived=%d tiger_max=%d gains=%d taken=%.0f dmult=%.2f lv=%d basic_atk=%.0f basic_mult=%.2f proc=%.2f lvmult=%.2f top=%s" % [c, variant, 
				String.num_scientific(total / span), String.num_scientific(mine / span), 100.0 * mine / maxf(1.0, total), span, 
				("%.1f" % alive) if alive >= 0.0 else "-", revived, stacks_seen, int(p.uniq.get("tiger_gain", 0)), p.run_taken, p.duration_mult, p.level, p.basic_atk(), p.basic_mult, p.proc_mult, 
				GameData.proc_level_mult(p.level), rows])
			if variant == "on" and not rest.has("noshots"):
				await _ubuff_shots(c, p, tag, snap)
			world.abandon_run()
			get_tree().paused = false
			await get_tree().create_timer(0.4, true, false, true).timeout
		if res.has("on") and res.has("off"):
			print("UBUFF %s gain=x%.3f (on %s / off %s)" % [c, float(res.on) / maxf(1.0, float(res.off)), String.num_scientific(float(res.on)), String.num_scientific(float(res.off))])
	get_tree().quit()





func _bench_path(cid: String, job: String) -> int:
	var paths: = GameData.job_paths(cid)
	for i in paths.size():
		if str(paths[i].get("id", "")) == job or str((paths[i] as Dictionary).get("trans", {}).get("id", "")) == job:
			return i
	return 0


func _ubuff_hero(path: String) -> Player:
	if not FileAccess.file_exists(path):
		return null
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var cid: = str(d.class_id)
	var skills: = []
	for id in d.skills:
		if GameData.SKILLS.has(id):
			skills.append([id, int(d.skills[id])])
	var slots: = {}
	for k in GameData.EQUIP_SLOTS:
		var it = d.gear.get(k)
		slots[k] = (it as Dictionary).duplicate(true) if it is Dictionary and GameData.ITEMS.has(str(it.get("id", ""))) else null
	var snap: = {"stage": str(d.stage_id), "danger": int(d.danger), "class": cid, "level": int(d.level), "xp": 0.0, "xp_need": 1000000000, 
		"skills": skills, "stats": d.stats, "base_stats": {}, "cards": (d.get("cards", []) as Array).filter( func(x): return GameData.CARDS.has(str(x))), 
		"job2": str(d.job) != "", "job_path": _bench_path(cid, str(d.job)), "slots": slots, "card_bag": [], "ores": {"oridecon": 0, "elunium": 0}, "quiver": [], "arrow": "", 
		"gods": d.get("gods", []), "rerolls": 0, "banishes": 0, "banished": [], "revives": 0, "karma": {}, "stats_v3": true}
	if not Save.data.has("pacts") or not Save.data.pacts is Dictionary:
		Save.data["pacts"] = {}
	Save.data.pacts[cid] = d.get("pacts", [])
	world.start_run(cid)
	await get_tree().create_timer(0.3, true, false, true).timeout
	RunSave.apply_hero(world, snap)
	await get_tree().create_timer(0.3, true, false, true).timeout
	var p: Player = world.player
	p.pacts = d.get("pacts", [])
	p.dishes = []
	p.recompute()
	p.hp = p.max_hp
	world.menus.auto_pick = true
	world.menus.close()
	get_tree().paused = false
	for e in world.enemies.duplicate():
		world._kill(e)
	return p



func _ubuff_shots(c: String, p: Player, tag: String, snap: Callable) -> void :
	var wait: = func(t: float) -> void :
		await get_tree().create_timer(t, true, false, true).timeout
	match tag:
		"u_quake":
			p.uniq["rage"] = 1
			Uniques._quake(world, p)
			await wait.call(0.18)
			await snap.call("%s_quake" % c)
			await wait.call(1.2)
			p.uniq["rage"] = GameData.U_QUAKE_RAGE - 1
			Uniques._quake(world, p)
			await wait.call(0.2)
			await snap.call("%s_great" % c)
		"u_tiger", "u_flies":
			await snap.call("%s_a" % c)
			await wait.call(0.5)
			await snap.call("%s_b" % c)











func _plague_test(builds: String, shots: String) -> void :
	DirAccess.make_dir_recursive_absolute(shots)
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("mvp_at", 1000000000.0)
	GameData.set_meta("morroc_at", 1000000000.0)
	var args: = OS.get_cmdline_user_args()
	var rest: Array = Array(args).slice(args.find("--plague-test") + 3)
	var secs: = float(rest[rest.find("secs") + 1]) if rest.has("secs") else 20.0
	if rest.has("kps"):
		GameData.set_meta("plague_kps", float(rest[rest.find("kps") + 1]))
	if rest.has("bench"):
		for b in ["sniper_flies", "stalker_flies"]:
			var hh: = [-1.0]
			for variant in ["on", "off"]:
				await _plague_bench(builds, b, variant, "horde", hh, secs)
			await _plague_bench(builds, b, "on", "mvp", hh, secs * 0.6)
			await _plague_bench(builds, b, "off", "mvp", hh, secs * 0.6)
	if rest.has("fps"):
		for variant in ["on", "off"]:
			await _plague_fps(builds, variant)
	if rest.has("shots"):
		await _plague_shots(builds, shots)
	get_tree().quit()








func _elite_test(builds: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("mvp_at", 1000000000.0)
	GameData.set_meta("morroc_at", 1000000000.0)
	var args: = OS.get_cmdline_user_args()
	var rest: Array = Array(args).slice(args.find("--elite-test") + 2)
	var secs: = float(rest[rest.find("secs") + 1]) if rest.has("secs") else 16.0
	for b in ["sniper", "crash01_sniper_biolab", "crash06_sniper_biolab"]:
		var hh: = [-1.0]
		for mode in ["horde", "mvp", "fps"]:
			for variant in ["off", "on"]:
				await _elite_bench(builds, b, variant, mode, hh, secs)
	get_tree().quit()


func _elite_bench(builds: String, b: String, variant: String, mode: String, hh: Array, secs: float) -> void :
	seed(777)
	if variant == "off":
		GameData.set_meta("elite_off", true)
	elif GameData.has_meta("elite_off"):
		GameData.remove_meta("elite_off")
	var p: Player = await _ubuff_hero("%s/%s.json" % [builds, b])
	if p == null:
		print("ELITE no build ", b)
		return
	p.revives = 0
	GameData.set_meta("tour_god", true)
	var mobs: = 40
	var hp: = 0.0
	var mvp: Enemy = null
	if mode == "mvp":
		mvp = world.spawn_enemy("eddga", p.position + Vector3(7.0, 0, 0), true)
		mvp.max_hp = 1e+30
		mvp.hp = mvp.max_hp
		mvp.speed = 0.0
		mvp.damage = 0.0
	else:
		if mode == "fps":
			mobs = 200
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			Engine.max_fps = 0


		if float(hh[0]) < 0.0:
			_plague_horde(p, 40, 1e+30, 2.0, 7.0)
			await get_tree().create_timer(0.5, true, false, true).timeout
			world.meter.clear()
			var c1: = world.clock
			while world.clock - c1 < 2.0:
				await get_tree().process_frame
			var d: = 0.0
			for r in world.meter_sorted():
				d += float(r.dmg)
			hh[0] = d / maxf(0.01, world.clock - c1) / 25.0
			for e in world.enemies.duplicate():
				e.max_hp = float(hh[0])
				e.hp = minf(e.hp, e.max_hp)
		else:
			_plague_horde(p, mobs, float(hh[0]), 2.0, 9.0 if mobs > 40 else 7.0)
		hp = float(hh[0])
	await get_tree().create_timer(0.3, true, false, true).timeout
	world.meter.clear()
	p.elite_refunded = 0.0
	Engine.time_scale = 1.0 if mode == "fps" else 2.0
	var c0: = world.clock
	var k0: = world.kills
	var t0: = Time.get_ticks_usec()
	var tf: = t0
	var n: = 0
	var worst: = 0
	while world.clock - c0 < secs:
		await get_tree().process_frame
		n += 1
		var now: = Time.get_ticks_usec()
		worst = maxi(worst, now - tf)
		tf = now
		if mvp != null and is_instance_valid(mvp):
			mvp.position = p.position + Vector3(7.0, 0, 0)
		if mode != "mvp":
			var alive: = world.enemies.filter( func(o): return not o.dead and o.prop == "").size()
			if alive < mobs:
				_plague_horde(p, mobs - alive, hp, 5.0, 9.0 if mobs <= 40 else 14.0)
	Engine.time_scale = 1.0
	var span: = maxf(0.01, world.clock - c0)
	var total: = 0.0
	for r in world.meter_sorted():
		total += float(r.dmg)
	var top: = []
	for r in world.meter_sorted().slice(0, 4):
		top.append("%s:%.0f%%" % [r.tag, 100.0 * float(r.dmg) / maxf(1.0, total)])
	print("ELITE %s %s %s dps=%s kills/s=%.1f refund/s=%.2f frame=%.1fms worst=%.0fms range=%.2f top=%s" % [b, mode, variant, 
		String.num_scientific(total / span), (world.kills - k0) / span, p.elite_refunded / span, 
		(Time.get_ticks_usec() - t0) / 1000.0 / maxi(1, n), worst / 1000.0, p.hc_range, top])
	GameData.remove_meta("tour_god")
	world.abandon_run()
	get_tree().paused = false
	await get_tree().create_timer(0.4, true, false, true).timeout






var _rb_off: = "champ_off"
var _rb_cls: = "acolyte"
var _rb_mvp: = 2.2
var _rb_right: = ""
var _rb_left: = ""


func _champ_test(builds: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("mvp_at", 1000000000.0)
	GameData.set_meta("morroc_at", 1000000000.0)
	var args: = OS.get_cmdline_user_args()
	var rest: Array = Array(args).slice(args.find("--champ-test") + 2)
	var secs: = float(rest[rest.find("secs") + 1]) if rest.has("secs") else 16.0

	var names: Array = str(rest[rest.find("builds") + 1]).split(",") if rest.has("builds") else ["champ_basic", "champ_asura", "champ_combo"]
	_rb_off = str(rest[rest.find("off") + 1]) if rest.has("off") else "champ_off"
	_rb_cls = str(rest[rest.find("cls") + 1]) if rest.has("cls") else "acolyte"
	_rb_mvp = float(rest[rest.find("mvp") + 1]) if rest.has("mvp") else 2.2


	_rb_right = str(rest[rest.find("right") + 1]) if rest.has("right") else ""
	_rb_left = str(rest[rest.find("left") + 1]) if rest.has("left") else ""

	var modes: Array = str(rest[rest.find("modes") + 1]).split(",") if rest.has("modes") else ["horde", "mvp", "fps"]
	for b in names:
		var hh: = [-1.0]
		for mode in modes:
			for variant in ["off", "on"]:
				await _champ_bench(builds, b, variant, mode, hh, secs)
	get_tree().quit()


func _champ_bench(builds: String, b: String, variant: String, mode: String, hh: Array, secs: float) -> void :
	seed(777)
	if variant == "off":
		GameData.set_meta(_rb_off, true)
	elif GameData.has_meta(_rb_off):
		GameData.remove_meta(_rb_off)

	Save.data.rebirths[_rb_cls] = maxi(1, int(Save.data.rebirths.get(_rb_cls, 0)))
	var p: Player = await _ubuff_hero("%s/%s.json" % [builds, b])
	if p == null:
		print("CHAMP no build ", b)
		return
	p.revives = 0
	p.rule_open = true
	p.light_dealt_bursts = 0
	p.conclave_ghost_count = 0
	p.glory_count = 0
	p.ashura_count = 0
	p.equipment.reborn = true
	if _rb_right != "":
		p.equipment.slots.weapon = Equipment.make(_rb_right, 0)
	if _rb_left != "":
		p.equipment.slots["shield"] = Equipment.make(_rb_left, 0) if variant == "on" else null
	p.recompute()
	GameData.set_meta("tour_god", true)
	var mobs: = 40
	var hp: = 0.0
	var mvp: Enemy = null
	if mode == "mvp":
		mvp = world.spawn_enemy("eddga", p.position + Vector3(_rb_mvp, 0, 0), true)
		mvp.max_hp = 1e+30
		mvp.hp = mvp.max_hp
		mvp.speed = 0.0
		mvp.damage = 0.0
	else:
		if mode == "fps":
			mobs = 200
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			Engine.max_fps = 0


		if float(hh[0]) < 0.0:
			_plague_horde(p, 40, 1e+30, 2.0, 7.0)
			await get_tree().create_timer(0.5, true, false, true).timeout
			world.meter.clear()
			var c1: = world.clock
			while world.clock - c1 < 2.0:
				await get_tree().process_frame
			var d: = 0.0
			for r in world.meter_sorted():
				d += float(r.dmg)
			hh[0] = d / maxf(0.01, world.clock - c1) / 25.0
			for e in world.enemies.duplicate():
				e.max_hp = float(hh[0])
				e.hp = minf(e.hp, e.max_hp)
		else:
			_plague_horde(p, mobs, float(hh[0]), 2.0, 9.0 if mobs > 40 else 7.0)
		hp = float(hh[0])
	await get_tree().create_timer(0.3, true, false, true).timeout
	world.meter.clear()
	p.spheres = 0
	Engine.time_scale = 1.0 if mode == "fps" else 2.0
	var c0: = world.clock
	var k0: = world.kills
	var t0: = Time.get_ticks_usec()
	var tf: = t0
	var n: = 0
	var worst: = 0
	while world.clock - c0 < secs:
		await get_tree().process_frame
		n += 1
		var now: = Time.get_ticks_usec()
		worst = maxi(worst, now - tf)
		tf = now
		if mvp != null and is_instance_valid(mvp):
			mvp.position = p.position + Vector3(_rb_mvp, 0, 0)
		if mode != "mvp":
			var alive: = world.enemies.filter( func(o): return not o.dead and o.prop == "").size()
			if alive < mobs:
				_plague_horde(p, mobs - alive, hp, 5.0, 9.0 if mobs <= 40 else 14.0)
	Engine.time_scale = 1.0
	var span: = maxf(0.01, world.clock - c0)
	var total: = 0.0
	for r in world.meter_sorted():
		total += float(r.dmg)
	var top: = []
	for r in world.meter_sorted().slice(0, 4):
		top.append("%s:%.0f%%" % [r.tag, 100.0 * float(r.dmg) / maxf(1.0, total)])


	var dc_top: = 0.0
	for sid in p.skills:
		if not Player.is_passive(sid):
			dc_top = maxf(dc_top, p.double_cast_chance(sid))
	print("CHAMP dc=%.2f conclave=%.2f" % [dc_top, 1.0 + GameData.CONCLAVE_OVER * dc_top])
	print("CHAMP %s %s %s dps=%s kills/s=%.1f spheres=%d/%d light=%d ghosts=%d glory=%d frame=%.1fms worst=%.0fms charges=%d job=%s hands=%s/%s top=%s" % [b, mode, variant, 
		String.num_scientific(total / span), (world.kills - k0) / span, p.spheres, p.sphere_max, p.light_dealt_bursts, p.conclave_ghost_count, p.glory_count + 100 * p.ashura_count, 
		(Time.get_ticks_usec() - t0) / 1000.0 / maxi(1, n), worst / 1000.0, p.combo_charges, p.job2.get("id", ""), 
		p.equipment.slots.weapon.id if p.equipment.slots.weapon != null else "-", p.equipment.offhand().get("id", "-"), top])
	GameData.remove_meta("tour_god")
	world.abandon_run()
	get_tree().paused = false
	await get_tree().create_timer(0.4, true, false, true).timeout


func _plague_horde(p: Player, n: int, hp: float, r0: float, r1: float, still: = false) -> Array:
	var out: = []
	for i in n:
		var a: = randf() * TAU
		var e: Enemy = world.spawn_enemy("orc_skeleton", p.position + Vector3(cos(a), 0, sin(a)) * randf_range(r0, r1), true)
		if e == null:
			break

		e.kin = 0
		e.max_hp = hp
		e.hp = hp
		e.damage = 0.0
		if still:
			e.speed = 0.0
		out.append(e)
	return out


func _plague_bench(builds: String, b: String, variant: String, mode: String, hh: Array, secs: float) -> void :
	seed(777)
	var p: Player = await _ubuff_hero("%s/%s.json" % [builds, b])
	if p == null:
		print("PLAGUE no build ", b)
		return
	p.revives = 0
	GameData.set_meta("tour_god", true)
	if mode == "mvp":
		var mvp: Enemy = world.spawn_enemy("eddga", p.position + Vector3(2.2, 0, 0), true)
		mvp.max_hp = 1e+30
		mvp.hp = mvp.max_hp
		mvp.speed = 0.0
		mvp.damage = 0.0
	else:


		if float(hh[0]) < 0.0:
			_plague_horde(p, 40, 1e+30, 2.0, 7.0)
			await get_tree().create_timer(0.5, true, false, true).timeout
			world.meter.clear()
			var c1: = world.clock
			while world.clock - c1 < 2.0:
				await get_tree().process_frame
			var d: = 0.0
			for r in world.meter_sorted():
				d += float(r.dmg)
			hh[0] = d / maxf(0.01, world.clock - c1) / float(GameData.get_meta("plague_kps", 25.0))
			for e in world.enemies.duplicate():
				e.max_hp = float(hh[0])
				e.hp = minf(e.hp, e.max_hp)
		else:
			_plague_horde(p, 40, float(hh[0]), 2.0, 7.0)
	await get_tree().create_timer(0.3, true, false, true).timeout
	world.meter.clear()
	Engine.time_scale = 2.0
	var c0: = world.clock
	var k0: = world.kills
	var max_flies: = 0
	while world.clock - c0 < secs:
		await get_tree().process_frame
		if variant == "off":
			p.effects.erase("u_flies")
		max_flies = maxi(max_flies, (p.uniq.get("flies", []) as Array).size())
		if mode == "horde":
			var alive: = world.enemies.filter( func(o): return not o.dead and o.prop == "").size()
			if alive < 40:
				_plague_horde(p, 40 - alive, float(hh[0]), 5.0, 9.0)
	Engine.time_scale = 1.0
	var span: = maxf(0.01, world.clock - c0)
	var total: = 0.0
	var mine: = 0.0
	for r in world.meter_sorted():
		total += float(r.dmg)
		if str(r.tag) == "u_flies":
			mine += float(r.dmg)
	var top: = []
	for r in world.meter_sorted().slice(0, 5):
		top.append("%s:%.1f%%" % [r.tag, 100.0 * float(r.dmg) / maxf(1.0, total)])
	print("PLAGUE %s %s %s dps=%s flies_dps=%s share=%.1f%% kills/s=%.1f bursts=%d max_flies=%d hp=%s top=%s" % [b, mode, variant, 
		String.num_scientific(total / span), String.num_scientific(mine / span), 100.0 * mine / maxf(1.0, total), 
		(world.kills - k0) / span, int(p.uniq.get("plague_n", 0)), max_flies, String.num_scientific(float(hh[0])), top])
	GameData.remove_meta("tour_god")
	world.abandon_run()
	get_tree().paused = false
	await get_tree().create_timer(0.4, true, false, true).timeout



func _plague_fps(builds: String, variant: String) -> void :
	seed(778)
	var p: Player = await _ubuff_hero("%s/sniper_flies.json" % builds)
	GameData.set_meta("tour_god", true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var hp: = 20000000.0
	_plague_horde(p, 200, hp, 2.0, 14.0)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var t0: = Time.get_ticks_usec()
	var n: = 0
	var worst: = 0
	var tf: = t0
	var marks: = 0
	while Time.get_ticks_usec() - t0 < 8000000:
		await get_tree().process_frame
		n += 1
		var now: = Time.get_ticks_usec()
		worst = maxi(worst, now - tf)
		tf = now
		if variant == "off":
			p.effects.erase("u_flies")
		marks = maxi(marks, (p.uniq.get("plague_nodes", []) as Array).size())
		var alive: = world.enemies.filter( func(o): return not o.dead and o.prop == "").size()
		if alive < 200:
			_plague_horde(p, 200 - alive, hp, 8.0, 14.0)
	print("PLAGUE fps %s frame=%.1fms worst=%.0fms fps=%.0f enemies=%d bursts=%d marks=%d" % [variant, (Time.get_ticks_usec() - t0) / 1000.0 / n, 
		worst / 1000.0, n / 8.0, world.enemies.size(), int(p.uniq.get("plague_n", 0)), marks])
	GameData.remove_meta("tour_god")
	world.abandon_run()
	get_tree().paused = false
	await get_tree().create_timer(0.4, true, false, true).timeout


func _plague_shots(_builds: String, shots: String) -> void :
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [shots, name])


	var wait: = func(t: float) -> void :
		await get_tree().create_timer(t, false).timeout
	var clear: = func() -> void :
		for e in world.enemies.duplicate():
			if is_instance_valid(e) and not e.dead:
				e.remove_meta("plague_until")
				world._kill(e)
	get_window().size = Vector2i(1280, 720)
	seed(779)


	var nums = Save.setting("damage_numbers", true)
	Save.data.settings["damage_numbers"] = false
	GameData.set_meta("tour_god", true)
	world.start_run("swordsman")
	await wait.call(0.6)
	world.menus.auto_pick = true
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	p.equipment.slots["acc1"] = Equipment.make("beelzebub_wing", 0)
	p.recompute()

	p.xp_need = 1e+15
	clear.call()
	await wait.call(1.2)
	await snap.call("01_swarm")

	_plague_horde(p, 8, 1e+30, 2.5, 5.0, true)
	await wait.call(3.0)
	await snap.call("02_infested")
	clear.call()
	await wait.call(1.0)

	var chain: = func(tag: String) -> void :
		var horde: = []
		for i in 50:
			var at: = p.position + Vector3(3.0 + randf() * 13.0, 0, randf_range(-5.5, 5.5))
			var e: Enemy = world.spawn_enemy("orc_skeleton", at, true)
			if e == null:
				continue
			e.kin = 0
			e.max_hp = 1.0
			e.hp = 1.0
			e.damage = 0.0
			e.speed = 0.0
			horde.append(e)
		await wait.call(0.2)
		horde.sort_custom( func(a, b): return a.position.x < b.position.x)
		var first: Enemy = horde[0]
		Uniques._infest(world, p, first, 0)
		world._kill(first)
		var n0: = int(p.uniq.get("plague_n", 0))
		await wait.call(0.3)
		await snap.call("%s_a" % tag)
		await wait.call(0.3)
		await snap.call("%s_b" % tag)
		await wait.call(0.4)
		await snap.call("%s_c" % tag)
		print("PLAGUE chain %s bursts=%d alive=%d/50" % [tag, int(p.uniq.get("plague_n", 0)) - n0, horde.filter( func(o): return is_instance_valid(o) and not o.dead).size()])
		await wait.call(1.5)
		clear.call()
		await wait.call(0.5)
	await chain.call("03_chain")
	var brood: = []
	for i in GameData.U_FLY_MAX:
		brood.append(world.clock + 30.0)
	p.uniq["fly_brood"] = brood
	await wait.call(0.8)
	await snap.call("04_swarm12")
	p.uniq["fly_brood"] = []
	var mvp: Enemy = world.spawn_enemy("eddga", p.position + Vector3(2.6, 0, 0.6), true)
	mvp.max_hp = 1e+30
	mvp.hp = mvp.max_hp
	mvp.speed = 0.0
	mvp.damage = 0.0
	await wait.call(1.6)
	await snap.call("05_mvp")
	clear.call()
	await wait.call(0.5)
	var was: float = world.fx_alpha_run
	world.fx_alpha_run = 0.2
	await chain.call("06_chain_fx20")
	world.fx_alpha_run = was
	Save.data.settings["damage_numbers"] = nums
	print("PLAGUE shots done bursts=%d" % int(p.uniq.get("plague_n", 0)))
	GameData.remove_meta("tour_god")
	world.abandon_run()







func _pride_test(dir: = "") -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	var had: = Save.upgrade_level("mvp_pride")
	Save.data.upgrades["mvp_pride"] = 1
	world.start_run("swordsman")
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	print("PRIDE hero pride=", p.pride, " drop_find=", p.effects.get("drop_find", 0.0))

	world.meter_stats["focus_dmg"] = 60000000.0
	world.meter_stats["focus_s"] = 60.0
	world.meter_stats["best"] = 2000000.0
	world.run_mvps = 0
	print("PRIDE first MVP on=", world.pride_on(), " keep=", snappedf(world.pride_resist(5000000.0), 0.0001))
	world.run_mvps = 1
	print("PRIDE second MVP on=", world.pride_on(), " keep(5M)=", snappedf(world.pride_resist(5000000.0), 0.0001), 
		" keep(500M)=", world.pride_resist(500000000.0), " expected(5M)=", snappedf(5000000.0 / (1000000.0 * GameData.PRIDE_TIME), 0.0001))
	world.raid.start_route("reginleif")
	var b: Enemy = null
	for i in 60:
		await get_tree().create_timer(0.25, true, false, true).timeout
		get_tree().paused = false
		world.menus.close()
		if world.raid.boss != null and is_instance_valid(world.raid.boss):
			b = world.raid.boss
			break
	if b == null:
		print("PRIDE no boss: state=", world.raid.state)
	else:
		var keep: = float(b.get_meta("pride", 1.0))
		print("PRIDE boss=", b.id, " max_hp=", roundi(b.max_hp), " meta keep=", snappedf(keep, 0.0001), 
			" expected=", snappedf(world.pride_resist(b.max_hp), 0.0001), " ymir_at=", world.raid.ymir_at)
		p.crit = 0.0
		world.damage_by = p
		var hp0: = b.hp
		world.damage_enemy(b, 50000.0, Vector3.ZERO, "skill", "neutral", "test")
		var with_curse: = hp0 - b.hp
		b.remove_meta("pride")
		var hp1: = b.hp
		world.damage_enemy(b, 50000.0, Vector3.ZERO, "skill", "neutral", "test")
		var without: = hp1 - b.hp
		world.damage_by = null
		print("PRIDE hit with=", roundi(with_curse), " without=", roundi(without), " ratio=", snappedf(with_curse / maxf(1.0, without), 0.0001))
		b.set_meta("pride", keep)
		if dir != "":
			await get_tree().create_timer(0.6, true, false, true).timeout
			var slot: Control = null
			var stack: Array = [world.hud]
			while not stack.is_empty() and slot == null:
				var n: Node = stack.pop_back()
				if n is Control and n.has_meta("pride_slot"):
					slot = n
				stack.append_array(n.get_children())
			print("PRIDE slot in the buff row=", slot != null)
			var hc: = world.get_children().filter( func(x): return x is HoverCard)
			if slot != null and not hc.is_empty():
				hc[0].test_target = slot
			await get_tree().create_timer(0.6, true, false, true).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/pride_slot.png" % dir)
	if had > 0:
		Save.data.upgrades["mvp_pride"] = had
	else:
		Save.data.upgrades.erase("mvp_pride")
	get_tree().quit()






func _worldchat_test(dir: String) -> void :
	GameData.set_meta("world_chat_url", "ws://127.0.0.1:8788/chat/")
	GameData.set_meta("world_chat_secret", "dev:worldchat_test")
	var feats_before = Save.setting("world_feats", [])
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.enter_town("swordsman")
	var wc: Node = world.channel.world_chat
	for i in 40:
		await get_tree().create_timer(0.25, true, false, true).timeout
		if str(wc.get("state")) == "in" and bool(wc.get("can_say")):
			break
	print("WORLDCHAT state=", wc.get("state"), " can_say=", wc.get("can_say"), " room=", wc.call("_room"))
	var crowd = world.town._crowd
	var was_min: = bool(Save.setting("chat_min", false))
	crowd._log.restore()
	crowd._set_target("world")
	crowd._send_chat("hola Mundo desde la prueba")
	wc.feat("hel_tower")
	await get_tree().create_timer(1.2, true, false, true).timeout
	var said: = world.channel.lines.filter( func(l): return str(l[0]) == "world")
	var feats: = world.channel.lines.filter( func(l): return str(l[0]) == "wfeat")
	print("WORLDCHAT world lines=", said.size(), " ", said.map( func(l): return str(l[1])), " feats=", feats.size())
	crowd._send_chat("otra")
	await get_tree().create_timer(0.5, true, false, true).timeout
	print("WORLDCHAT too soon -> ", str(world.channel.lines[-1][1]))
	crowd._set_target("channel")
	crowd._log._seen_t = 0.0
	await get_tree().create_timer(0.4, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/worldchat.png" % dir)
	Save.set_setting("chat_min", was_min)
	Save.set_setting("world_feats", feats_before)
	get_tree().quit()















func _morrocheavy_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	var p: = world.player
	world.menus.auto_pick = true
	get_tree().process_frame.connect( func():
		if is_instance_valid(p):
			p.hp = p.max_hp)
	world.time = 900.0
	var ev: MorrocEvent = world.morroc
	var spot: = ev._find_arena()
	if spot.is_empty():
		print("MHEAVY no spot")
		get_tree().quit()
		return
	var c: Vector3 = spot[0]
	p.position = c + Vector3(3, 0, 0)
	for i in 300:
		var a: = TAU * randf()
		var e: = world.spawn_enemy(["poring", "lunatic", "fabre", "poring"][i % 4], c + Vector3(cos(a), 0, sin(a)) * randf_range(2.0, 14.0), true)
		if e != null:
			e.set_meta("fused", 30)
	print("MHEAVY before enemies=%d pickups=%d mem=%dMB" % [world.enemies.size(), world.pickups.size(), OS.get_static_memory_usage() / 1048576])
	ev._begin_omen(c, spot[1])
	var worst: = 0.0
	var t0: = Time.get_ticks_msec()
	var last: = Time.get_ticks_usec()
	var landed_at: = -1
	for i in 2400:
		await get_tree().process_frame
		var now: = Time.get_ticks_usec()
		var ft: = (now - last) / 1000.0
		last = now
		if ev.state == "fight" and landed_at < 0:
			landed_at = i
		if landed_at >= 0:
			worst = maxf(worst, ft)
			if i - landed_at == 1 or i - landed_at == 30 or i - landed_at == 120:
				print("MHEAVY +%d frames: ft=%.1fms worst=%.1fms enemies=%d pickups=%d mem=%dMB nodes=%d" % [i - landed_at, ft, worst, world.enemies.size(), world.pickups.size(), 
					OS.get_static_memory_usage() / 1048576, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])
			if i - landed_at > 120:
				break
	print("MHEAVY done state=%s worst=%.1fms secs=%.1f" % [ev.state, worst, (Time.get_ticks_msec() - t0) / 1000.0])
	get_tree().quit()





func _steeldex_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("acolyte")
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	p.job_change(1)
	p.add_skill("steel_body")
	for k in 4:
		p.add_skill("steel_body")
	for dex in [1, 300]:
		p.stats["dex"] = dex
		p.recompute()
		p.powers.erase("steel_body")
		var s: Dictionary = GameData.SKILLS.steel_body
		world.spawn_enemy("poring", p.position + Vector3(2, 0, 0), true)
		world._rebuild_grid()
		Skills.cast(world, p, "steel_body", 5)
		var hit: = p.proc_breakdown(true, "bowling_bash")
		var basic: = p.proc_breakdown(false, "bowling_bash")
		print("STEELDEX dex=%d steel=%s proc=%.3f guard=%.3f when_hit=%.3f on_basic=%.3f parts=%s" % [dex, p.powers.has("steel_body"), p.steel_proc, p.steel_guard, 
			float(hit.total), float(basic.total), str(hit.parts)])
	get_tree().quit()





func _skillcard_shot(dir: String, cls: = "swordsman", ids: = PackedStringArray(), lang: = "") -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	if lang != "":
		TranslationServer.set_locale(lang)
	world.start_run(cls)
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.8, true, false, true).timeout
	var choices: = [{"kind": "skill", "id": "parrying", "level": 1, "from": 0, "rarity": 0}, 
		{"kind": "skill", "id": "triple_attack", "level": 1, "from": 0, "rarity": 1}, 
		{"kind": "skill", "id": "auto_counter", "level": 3, "from": 2, "rarity": 0}]


	var job_at: = OS.get_cmdline_user_args().find("--skillcard-job")
	if job_at >= 0:
		world.player.job_change(int(OS.get_cmdline_user_args()[job_at + 1]))
	var learn_at: = OS.get_cmdline_user_args().find("--skillcard-learn")
	if learn_at >= 0:
		for id in str(OS.get_cmdline_user_args()[learn_at + 1]).split(","):
			world.player.add_skill(id)
		world.player.recompute()
		world.menus.close()
		get_tree().paused = false
		await get_tree().create_timer(0.3, true, false, true).timeout
	if not ids.is_empty():
		choices = []
		for id in ids:
			choices.append({"kind": "skill", "id": id, "level": 1, "from": 0, "rarity": 0})
	world.menus.show_level_up(choices)
	await get_tree().create_timer(1.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/levelup.png" % dir)
	world.menus.hide_level_up()
	get_tree().paused = false
	var it: = Equipment.make("imperial_guard", 0)
	world.player.equipment.bag.append(it)
	world.menus.show_equipment()
	await get_tree().create_timer(1.0, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/equipment.png" % dir)
	get_tree().quit()


var _mem_sizes: = {}

var _alt_mem: = [0, 0]
var _alt_hits: = [0, 0]
var _alt_mem_at: = -1
var _alt_hits_at: = 0
var _alt_side: = 0
var _probe_dict: = {"a": 1, "b": [1, 2, 3], "c": "texto"}
func _probe_ret() -> Dictionary:
	return {"a": 1, "b": [1, 2, 3], "c": "texto"}
func _probe_nil() -> void :
	pass
func _probe_args(_o: Object, _s: String, _f: float) -> void :
	pass





func _leakprobe_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	var core = load("res://scripts/core/native.gd").make("CombatCore")
	if core == null or not core.has_method("leak_probe"):
		print("LEAKPROBE no probe build")
		get_tree().quit()
		return
	for kind in [0, 1, 2, 3, 4, 5]:
		var m0: = OS.get_static_memory_usage()
		core.leak_probe(self, 200000, kind)
		print("LEAKPROBE kind=%d static +%.1f MB" % [kind, (OS.get_static_memory_usage() - m0) / 1048576.0])
	get_tree().quit()





func _cell_shot(a: Array) -> void :
	var dir: = str(a[0])
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	GameData.set_meta("tour_god", true)
	world.set_stage(str(a[1]))
	world.start_run("mage")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.5, true, false, true).timeout
	var at: Vector3 = world.map.cell_center(int(a[2]), int(a[3]))
	at.y = world.map.height_at(at)
	world.player.position = at
	await get_tree().create_timer(1.5, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/cell_%s_%s_%s.png" % [dir, a[1], a[2], a[3]])
	print("CELLSHOT map=%s at=%s" % [world.map.map_name, world.player.position])

	for m: MeshInstance3D in world.map.find_children("*", "MeshInstance3D", true, false):
		var o: = m.global_position
		if Vector2(o.x - at.x, o.z - at.z).length() < 9.0 and m.name != "terrain":
			print("CELLSHOT mesh %s %s at %s aabb=%s" % [m.name, m.mesh.resource_name if m.mesh else "-", o, m.get_aabb().size])
	var near: = AABB(at - Vector3(14, 20, 10), Vector3(14, 40, 14))
	for mi: MultiMeshInstance3D in world.map.find_children("*", "MultiMeshInstance3D", true, false):
		for i in mi.multimesh.instance_count:
			var tf: = mi.multimesh.get_instance_transform(i)
			var box: AABB = tf * mi.multimesh.mesh.get_aabb()
			if box.intersects(near):
				print("CELLSHOT multi %s #%d box=%s verts=%d" % [mi.multimesh.mesh.resource_name, i, box, (mi.multimesh.mesh as ArrayMesh).surface_get_array_len(0) if mi.multimesh.mesh is ArrayMesh else -1])
	for m: MeshInstance3D in world.map.find_children("*", "MeshInstance3D", true, false):
		if m.name == "terrain" or m.mesh == null:
			continue
		var box: AABB = m.global_transform * m.mesh.get_aabb()
		if box.intersects(near):
			print("CELLSHOT node %s %s box=%s" % [m.name, m.mesh.resource_name, box])
	for k in 3:
		await get_tree().create_timer(0.4, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/cell_%s_%d.png" % [dir, a[1], k])
	get_tree().quit()




func _oathhud_shot(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	Save.data["max_danger"] = GameData.DANGER_MAX
	world.danger = 30
	world.oaths_next = {"lex": 2, "hunt": 3, "curse": 2, "elite": 3, "kyrie": 3, "tough": 3, "wounds": 2, "unlucky": 2, "hellfire": 3, "mvp_fury": 2}
	world.set_stage("payon")
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.5, true, false, true).timeout
	var tw: Control = world.hud._time_window
	for i in 6:
		await get_tree().process_frame
		print("OATHHUD frame %d size=%s at=%s min=%s" % [i, tw.size, tw.position, tw.get_combined_minimum_size()])
	print("OATHHUD oaths=%d window=%s at=%s scale=%s view=%s row=%s" % [world.hud._oath_row.get_child_count(), tw.size, tw.position, tw.scale, 
		get_viewport().get_visible_rect().size, world.hud._oath_row.size])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/oathhud.png" % dir)
	get_tree().quit()




func _moragain_shot(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.show_morroc_again(2)
	await get_tree().create_timer(0.8, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/morroc_again.png" % dir)
	get_tree().quit()






func _townhud_shot(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	await wait.call(1.0)
	Save.set_setting("show_fps", true)
	world._show_fps(true)
	world.enter_town("swordsman")
	world.menus.enter_town_mode()
	await wait.call(3.0)
	print("TOWNHUD mode=%s town=%s fps_top=%.0f" % [world.menus.mode(), Town.chosen(), world._fps_label.offset_top if world._fps_label != null else -1.0])
	await snap.call("hud")
	world.menus.show_kafra_talk()
	await wait.call(0.6)
	await snap.call("kafra")
	world.menus.show_town_pick()
	await wait.call(0.6)
	await snap.call("pick")


	if world.friends != null:
		world.friends.list = [{"id": 1, "name": "Nyx", "tag": "#A1B2", "online": true, "place": "town", "channel": Town.channel_code("payon", 2)}]
	world.menus._coop_channels(true)
	await wait.call(8.0)
	await snap.call("channels")
	world.menus._coop_channels(true, "payon")
	await wait.call(8.0)
	await snap.call("channels_payon")
	world.menus.enter_town_mode()
	await wait.call(0.5)
	world.menus.show_artist_shop()
	await wait.call(0.8)
	await snap.call("shop")
	world.menus.enter_town_mode()
	world.menus._shop_tab = "head"
	world.menus.show_artist_shop()
	await wait.call(0.8)
	await snap.call("shop_head")
	get_tree().quit()





func _bankwin_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	GameData.set_meta("no_spawn", true)
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player
	p.job_change(0)
	p.level = 120
	p.pending_levels = 0
	p.level_bank = 1
	var lv_skills: = 0
	for id in p.skills:
		lv_skills += int(p.skills[id].level)

	if "auto" in OS.get_cmdline_user_args():
		world.menus.auto_pick = true
	world._victory_when_collected(0)
	await get_tree().create_timer(1.5, true, false, true).timeout
	print("BANKWIN after=%.1fs bank=%d pending=%d menu=%s value=%d" % [1.5, p.level_bank, p.pending_levels, world.menus.mode(), p.pick_value()])
	await get_tree().create_timer(3.0, true, false, true).timeout
	var lv2: = 0
	for id in p.skills:
		lv2 += int(p.skills[id].level)
	print("BANKWIN end bank=%d pending=%d menu=%s skill_levels %d -> %d" % [p.level_bank, p.pending_levels, world.menus.mode(), lv_skills, lv2])
	get_tree().quit()






func _basesoul_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	var ok: = true
	for path in [-1, 0, 1]:
		world.start_run("merchant")
		world.menus.close()
		get_tree().paused = false
		await get_tree().create_timer(0.3, true, false, true).timeout
		var p: Player = world.player
		p.equipment.soul_open = true
		p.equipment.slots["soul"] = Equipment.make("soul_golden_mace", 0)
		if path >= 0:
			p.job_change(path)
		p.recompute()
		var on: = p.equipment.soul_active(p.equipment.slots.soul)
		var demo: = p.procs.any( func(pr): return str(pr.get("skill", "")) == "demonstration")
		var want: bool = path != 0
		ok = ok and on == want and demo == want
		print("BASESOUL job=%s active=%s demonstration_proc=%s" % [p.equipment.job_id if p.equipment.job_id != "" else "merchant", on, demo])
		world.abandon_run()
		await get_tree().create_timer(0.5, true, false, true).timeout
	print("BASESOUL result=%s" % ("OK" if ok else "FAIL"))
	get_tree().quit()





func _bmsn_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var shot: = func(name: String) -> void :
		await get_tree().create_timer(0.4, true, false, true).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	var cid: = "super_novice"
	var set_a: = {"skills": ["fire_bolt", "bash", "heal"], "passives": ["double_attack", "owls_eye"]}
	Save.set_sn_build(set_a)
	world.enter_town(cid)
	await get_tree().create_timer(2.0, true, false, true).timeout
	world.menus.show_build_manager(cid)
	await shot.call("1_bm")
	var hint: = tr("Elegir qué habilidades y pasivas pueden salirte al subir de nivel")
	var card: Control = null
	for n in world.menus.find_children("*", "PanelContainer", true, false):
		if (n as Control).tooltip_text == hint:
			card = n
	print("BMSN card=%s" % [card != null])
	var ok: = card != null
	if card != null:
		var ev: = InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = false
		card.gui_input.emit(ev)
		await shot.call("2_sn")
		print("BMSN mode after click=%s" % world.menus._mode)
		ok = ok and world.menus._mode == "sn_build"
		world.menus._sn_done.call()
		await shot.call("3_back")
		print("BMSN mode after Listo=%s" % world.menus._mode)
		ok = ok and world.menus._mode == "build_manager"

	var kit: Dictionary = world.menus._kit_now(cid)
	Save.set_sn_build({"skills": ["sonic_blow"], "passives": []})
	world.menus._kit_apply(cid, kit)
	print("BMSN kit sn=%s after apply=%s" % [kit.get("sn"), Save.sn_build()])
	ok = ok and Save.sn_build().get("skills") == set_a.skills
	print("BMSN result=%s" % ("OK" if ok else "FAIL"))
	get_tree().quit()






func _plag2_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var args: = OS.get_cmdline_user_args()
	var only: Array = []
	for a in args:
		if str(a).begins_with("only="):
			only = Array(str(a).substr(5).split(",", false))
	var ok: = true
	for id in ["fire_wall", "blessing", "meltdown", "stone_curse"]:
		Save.add_plagiarism(id)

	Save.data["plagiarism_pick"] = "blessing"
	Save.data["plagiarism_support"] = ""
	var moved: = Save.plagiarism_pick() == "" and Save.plagiarism_support() == "blessing"
	Save.set_plagiarism_pick("fire_wall")
	Save.set_plagiarism_pick("meltdown")
	var picks: = Save.plagiarism_picks()
	print("SIG picks=%s moved_old_support=%s" % [picks, moved])
	ok = ok and moved and picks == ["fire_wall", "meltdown"]
	world.start_run("mage")
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	print("SIG profile_any=%s copied=%s signature(fire_wall)=%s signature(meltdown)=%s" % [p.profile.get("plagiarism_any", []), p._copied(), p.signature("fire_wall"), p.signature("meltdown")])
	ok = ok and p.signature("fire_wall") and not p.signature("meltdown")



	for id in ["mammonite", "increase_agi", "auto_guard"]:
		Save.add_plagiarism(id)
	Save.data["plagiarism_on"] = ["blessing", "increase_agi", "auto_guard"]
	var old3: = Save.plagiarism_active()
	Save.data["plagiarism_on"] = []
	var tog: = []
	for id in ["fire_wall", "stone_curse", "mammonite", "increase_agi", "auto_guard", "blessing"]:
		tog.append("%s:%s" % [id, Save.toggle_plagiarism(id)])
	var keep_job: = p.job2
	var keep_prof: = p.profile.duplicate()
	p.job2 = {"id": "stalker"}
	p.profile["plagiarism"] = ["fire_wall", "stone_curse", "auto_guard"]
	p.profile["plagiarism_any"] = ["mammonite", "meltdown"]
	var st: = p._copied_now()
	p.job2 = {"id": "assassin"}
	var other: = p._copied_now()
	p.job2 = keep_job
	p.profile = keep_prof
	p._copied_frame = -1
	print("SIG rogue old3=%s toggles=%s active=%s stalker=%s assassin=%s" % [old3, tog, Save.plagiarism_active(), st, other])
	ok = ok and old3 == ["blessing", "increase_agi"] and Save.plagiarism_active() == ["fire_wall", "stone_curse", "increase_agi"]\
	and st == ["fire_wall", "stone_curse", "auto_guard", "meltdown"] and other == ["mammonite", "meltdown"]
	Save.data["plagiarism_on"] = []

	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.close()
	get_tree().paused = false
	for id in GameData.PLAGIARISM_SIGNATURES:
		if not only.is_empty() and not only.has(id):
			continue
		for e in world.enemies.duplicate():
			if is_instance_valid(e):
				e.queue_free()
		world.enemies.clear()
		for i in 12:
			var e: Enemy = world.spawn_enemy("lunatic" if i % 3 else "poring", p.position + Vector3(cos(i * 0.52), 0, sin(i * 0.52)) * (2.5 + 1.2 * (i % 3)), true, false)
			e.max_hp = 1000000000000.0
			e.hp = e.max_hp
			e.brain = null
		p.profile["plagiarism_any"] = [id]
		p._copied_frame = -1
		world.menus.close()
		get_tree().paused = false
		await get_tree().create_timer(0.4, true, false, true).timeout
		world.meter.clear()
		p.set_meta("sig_at", {})
		var sig_on: = p.signature(str(id))
		world.signature_cast(p, str(id), 5)
		await get_tree().create_timer(0.12, true, false, true).timeout
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, id])
			var icon: = UiKit.hero_skill_icon(p, str(id))
			if icon != null:
				var im: = icon.get_image()
				im.resize(im.get_width() * 4, im.get_height() * 4, Image.INTERPOLATE_NEAREST)
				im.save_png("%s/icon_%s.png" % [dir, id])
		var dmg: = float(world.meter.get(str(id), {}).get("dmg", 0.0))
		print("SIG %s on=%s dmg=%s rows=%s" % [id, sig_on, String.num_scientific(dmg), world.meter.keys()])
		ok = ok and sig_on and dmg > 0.0
		await get_tree().create_timer(0.5, true, false, true).timeout
	print("SIG result=%s" % ("OK" if ok else "FAIL"))
	get_tree().quit()





func _petskills_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var args: = OS.get_cmdline_user_args()
	var only: Array = []
	for a in args:
		if str(a).begins_with("only="):
			only = Array(str(a).substr(5).split(",", false))
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(0.5, true, false, true).timeout
	var p: Player = world.player

	await get_tree().create_timer(1.0, true, false, true).timeout
	world.menus.close()
	get_tree().paused = false
	for id in GameData.PETS:
		if not GameData.PETS[id].get("mvp", false) or ( not only.is_empty() and not only.has(id)):
			continue
		for e in world.enemies.duplicate():
			if is_instance_valid(e):
				e.queue_free()
		world.enemies.clear()
		for i in 12:
			var e: Enemy = world.spawn_enemy("lunatic" if i % 3 else "poring", p.position + Vector3(cos(i * 0.52), 0, sin(i * 0.52)) * (2.5 + 1.2 * (i % 3)), true, false)
			e.max_hp = 1000000000000.0
			e.hp = e.max_hp
			e.brain = null
		p.pet_id = str(id)
		world._spawn_pet()
		p.recompute()

		world.menus.close()
		get_tree().paused = false
		await get_tree().create_timer(0.4, true, false, true).timeout
		world.meter.clear()
		var v = world.pet_of(p)
		var ok: bool = world._pet_skill(p, GameData.PETS[id].skill, v.position if v != null else p.position)
		await get_tree().create_timer(0.12, true, false, true).timeout
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, id])
		var tot: = 0.0
		for tag in world.meter:
			tot += float(world.meter[tag].get("dmg", 0.0))
		print("PETSKILL %s ok=%s dmg=%s (mobs %d, near %d, paused %s, running %s)" % [id, ok, String.num_scientific(tot), world.enemies.size(), world.enemies_in_radius(p.position, 9.0).size(), get_tree().paused, world.running])
		await get_tree().create_timer(0.6, true, false, true).timeout
	print("PETSKILL done")
	get_tree().quit()







func _soul2_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	var ok: = true
	Save.data.rebirths["merchant"] = 1
	var uid: = {}
	for id in ["orcish_axe", "soul_golden_bug_shell", "soul_paracelsus_mace", "soul_diabolus_ring", "soul_diabolus_ring"]:
		var it: = Equipment.make(id, 0)
		Save.add_to_storage(it, true)
		uid[id if not uid.has(id) else id + "_2"] = str(Save.storage()[-1].uid)
	for slot in Save.loadout("merchant").keys():
		Save.set_loadout_slot("merchant", str(slot), "")
	Save.set_loadout_slot("merchant", "weapon", uid.orcish_axe)
	Save.set_loadout_slot("merchant", "soul", uid.soul_paracelsus_mace)
	var st: = func(k: String) -> Dictionary: return Save.storage_item(str(uid[k]))

	var in2: String = Menus._loadout_block("merchant", st.call("soul_golden_bug_shell"), "soul2")
	var in1: String = Menus._loadout_block("merchant", st.call("soul_golden_bug_shell"), "soul")
	var twin: String = Menus._loadout_block("merchant", st.call("soul_paracelsus_mace"), "soul2")
	var other: String = Menus._loadout_block("swordsman", st.call("soul_diabolus_ring"), "soul2")
	print("SOUL2 loadout unique_in_2='%s' unique_in_1='%s' twin='%s' swordsman='%s'" % [in2, in1, twin, other])
	ok = ok and in2 == "" and in1 != "" and twin != "" and other != ""
	Save.set_loadout_slot("merchant", "soul2", uid.soul_golden_bug_shell)
	print("SOUL2 legend_count=%d (weapon + first soul)" % Menus.BuildManager._legend_count(Save.loadout("merchant")))
	ok = ok and Menus.BuildManager._legend_count(Save.loadout("merchant")) == 2

	for path in [0, 1]:
		world.start_run("merchant")
		world.menus.close()
		get_tree().paused = false
		await wait.call(0.4)
		var p: Player = world.player
		var before: = p.equipment.soul2_shown()
		p.job_change(path)
		p.recompute()
		var eq: = p.equipment
		var s2 = eq.slots.get("soul2")
		var on: = s2 != null and eq.soul_active(s2)
		var fx: = eq.effects()
		var gold: = fx.keys().any( func(k): return Equipment.item_effects(Equipment.make("golden_bug_shell", 0)).has(k))
		var mace: = fx.keys().any( func(k): return Equipment.item_effects(Equipment.make("paracelsus_mace", 0)).has(k))
		print("SOUL2 run job=%s shown_before=%s shown=%s soul2=%s active=%s gold_fx=%s mace_fx=%s" % [eq.job_id, before, eq.soul2_shown(), 
			str(s2.id) if s2 != null else "-", on, gold, mace])
		var want: bool = path == 1
		ok = ok and before and on == want and gold == want and mace == want
		if path == 1:

			eq.bag.append(Equipment.make("soul_paracelsus_mace", 0))
			var r: = eq.equip_from_bag(eq.bag.size() - 1, "soul2")
			print("SOUL2 twin_from_bag=%d unique_blocked_soul2=%s" % [r, eq.unique_blocked(Equipment.make("soul_diabolus_ring", 0), "soul2")])
			ok = ok and r == -2
			world.menus.show_equipment("soul2")
			await wait.call(0.6)
			await snap.call("1_run_equipment_creator")
			world.menus.close()
		world.abandon_run()
		await wait.call(0.5)
	world.enter_town("merchant")
	await wait.call(2.5)
	world.menus.show_loadout("merchant")
	await wait.call(0.6)
	await snap.call("2_kafra_loadout")
	world.menus.close()
	world.menus.show_build_manager("merchant")
	await wait.call(0.8)
	var bms: Array = world.menus.find_children("*", "VBoxContainer", true, false).filter( func(n): return n.get_script() == Menus.BuildManager)
	if not bms.is_empty():
		bms[0]._pick("slot:soul2")
		await wait.call(0.5)
	await snap.call("3_build_manager")
	print("SOUL2 result=%s" % ("OK" if ok else "FAIL"))
	get_tree().quit()





func _qolshots(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	Save.set_upgrade_level("bloody_branch", 5)
	Save.set_upgrade_level("doom", 1)
	Save.set_upgrade_level("mvp_pride", 1)
	Save.set_upgrade_on("bloody_branch", true)
	Save.set_upgrade_on("doom", true)
	Save.set_upgrade_on("mvp_pride", false)
	world.menus.show_server_select("swordsman")
	await wait.call(1.0)
	await snap.call("01_map_curses")
	var ws = world.menus.find_children("*", "WorldSelect", true, false)
	if not ws.is_empty():
		var btns: Array = ws[0].find_children("*", "Button", true, false).filter( func(x): return x.icon != null and x.text == "")
		if btns.size() >= 3:
			btns[2].pressed.emit()
			await wait.call(0.6)
			await snap.call("02_map_pride_on")
	world.menus.close()
	world.enter_town("swordsman")
	await wait.call(3.0)
	world.menus.show_album()
	await wait.call(1.2)
	var frames: Array = world.menus.find_children("*", "PanelContainer", true, false).filter( func(f): return f.has_meta("hover_fn"))
	var unknown: Control = null
	for f in frames:
		var h: Dictionary = f.get_meta("hover_fn").call()
		if str(h.get("title", "")) == "???":
			unknown = f
			break
	if unknown != null:
		var r: = unknown.get_global_rect()
		get_viewport().warp_mouse(r.get_center())
		Input.parse_input_event(_motion(r.get_center()))
		await wait.call(1.0)
		await snap.call("03_album_unknown")
	world.menus.close()
	world.menus.show_loadout("swordsman")
	await wait.call(1.0)
	await snap.call("04_loadout")
	world.menus._store_slot = "wings"
	world.menus.show_loadout("swordsman")
	await wait.call(1.0)
	await snap.call("05_loadout_wings")
	get_tree().quit()


func _motion(at: Vector2) -> InputEventMouseMotion:
	var ev: = InputEventMouseMotion.new()
	ev.position = at
	ev.global_position = at
	return ev





func _ammodot_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	for cid in ["archer", "gunslinger", "ninja"]:
		world.menus._start_training(cid)
		await wait.call(4.0)
		world.menus.auto_pick = true
		world.menus.close()
		get_tree().paused = false
		world.training_levels(30, true)
		await wait.call(8.0)
		world.menus.close()
		get_tree().paused = false
		var p: Player = world.player
		p.position = p.position + Vector3(0, 0, 0)
		world.training_dummies(1)
		await wait.call(1.0)
		var plain: = ""
		for a in p.quiver:
			if str(p.ammo()[a].element) == "neutral" and not p.ammo()[a].has("dot"):
				plain = a
				break
		var line: = []
		var base: = 0.0
		for a in [plain] + p.quiver.filter( func(x): return p.ammo()[x].has("dot")):
			p.set_arrow(a)
			p.max_hp = 1000000000000.0
			p.hp = 1000000000000.0

			world.training_clear()
			await wait.call(0.5)
			world.training_dummies(1)
			await wait.call(0.5)
			world.reset_meter()
			await wait.call(15.0)
			var tot: = 0.0
			var rows: = []
			for tag in world.meter:
				tot += float(world.meter[tag].dmg)
				if str(tag) in ["bleed", "burn", "poison"] or str(tag).begins_with("bleed:") or str(tag).begins_with("burn:"):
					rows.append("%s=%d" % [tag, roundi(float(world.meter[tag].dmg))])
			if a == plain:
				base = tot
			line.append("%s %.0f (x%.2f) %s" % [a, tot, tot / maxf(1.0, base), rows])
		print("AMMODOT %s lv=%d skills=%s" % [cid, p.level, p.skills.keys()])
		for l in line:
			print("AMMODOT   ", l)
		world.leave_training()
		await wait.call(2.0)
	get_tree().quit()






func _summonuniq_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	world.menus._start_training("swordsman")
	await wait.call(4.0)
	world.menus.auto_pick = true
	world.menus.close()
	get_tree().paused = false
	world.training_levels(40, true)
	await wait.call(10.0)
	world.menus.close()
	get_tree().paused = false
	var p: Player = world.player
	for fx in [{"u_maya": 8.0}, {"u_flies": 4.0}, {"u_clones": 1.5}]:
		world.training_clear()
		await wait.call(0.5)
		world.training_dummies(GameData.TRAINING_GROUP)
		await wait.call(0.5)
		world.reset_meter()
		var t0: float = world.clock
		while world.clock - t0 < 20.0:
			for k in fx:
				p.effects[k] = fx[k]
			p.has_uniq = true
			p.max_hp = 1000000000000.0
			p.hp = 1000000000000.0
			await get_tree().process_frame
		var tot: = 0.0
		var mine: = 0.0
		for tag in world.meter:
			tot += float(world.meter[tag].dmg)
			if str(tag) == str(fx.keys()[0]):
				mine += float(world.meter[tag].dmg)
		var rows: = []
		for tag in world.meter:
			rows.append([float(world.meter[tag].dmg), str(tag)])
		rows.sort()
		rows.reverse()
		print("SUMMONUNIQ %s %d of %d (%.1f%%) top=%s" % [fx.keys()[0], roundi(mine), roundi(tot), 100.0 * mine / maxf(1.0, tot), rows.slice(0, 4)])
		for k in fx:
			p.effects.erase(k)
	get_tree().quit()





func _wblock_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	var idx: = _tower_build()
	var now: = GameData.WB_OPENS - 42 * 3600
	var st: = {"week": "2026-47", "boss": "knight_of_windstorm", "conds": ["no_skills", "immune:poison"], "kills": 0, "need": 300000000.0, "into": 0.0, 
		"players": 0, "ends": GameData.WB_OPENS, "now": now, "top": [], "me": null, 
		"next": {"week": "2026-48", "boss": "baphomet", "conds": ["weak:ghost", "favor:acolyte"]}}
	world.enter_town("swordsman")
	await wait.call(3.0)
	world.menus.enter_town_mode()
	for c in world.town.get_children():
		if c.has_method("show_state"):
			c.show_state(st)
	var pp: Vector3 = world.town._at(GameData.WB_PORTAL_CELL)
	world.town.hero.position = pp + Vector3(-4.0, 0, -2.0)
	world.place_camera(world.town.hero.position)
	await wait.call(1.5)
	await snap.call("01_portal")
	world.menus.show_world_boss("swordsman", st)
	await wait.call(1.0)
	await snap.call("02_window")
	world.start_world_boss(idx, st)
	await wait.call(1.0)
	print("WBLOCK locked=%s wb_started=%s boss_now=%s" % [GameData.wb_locked(st), world.world_boss != null, GameData.get_meta("wb_boss_now", "-")])
	get_tree().quit()






func _bare_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var ok: = true
	for cid in ["swordsman", "archer", "taekwon", "mage", "gunslinger"]:
		world.start_run(cid)
		world.menus.close()
		get_tree().paused = false
		world.autopilot = true
		world.menus.auto_pick = true
		await wait.call(0.5)
		var p: Player = world.player
		var eq: = p.equipment
		var off: = eq.unequip("weapon")
		p.recompute()
		var found: = eq.receive(Equipment.make(eq.class_weapon(), 0))
		p.max_hp = 1000000000.0
		p.hp = 1000000000.0
		for k in 6:
			var e: = world.spawn_enemy("poring", p.position + Vector3(1.2 + 0.3 * k, 0, 0.5 * (k - 3)), true)
			if e != null:
				e.speed = 0.0
				e.max_hp = 10000000.0
				e.hp = 10000000.0
		await wait.call(6.0)
		var basic: = float(world.meter.get("basic", {}).get("dmg", 0.0))
		p.job_change(0)
		p.recompute()
		var after_job = eq.slots.weapon
		var i: = eq.bag.find(eq.bag.filter( func(x): return Equipment.item_type(x) == "weapon")[0]) if eq.bag.any( func(x): return Equipment.item_type(x) == "weapon") else -1
		if i >= 0:
			eq.equip_from_bag(i, "weapon")
			p.recompute()
		var line_ok: bool = off and found.result != "equipped" and after_job == null and basic > 0.0 and eq.slots.weapon != null and not eq.bare
		ok = ok and line_ok
		print("BARE %s off=%s found=%s basic=%.0f after_job=%s rewear=%s %s" % [cid, off, found.result, basic, 
			"-" if after_job == null else str(after_job.id), eq.slots.weapon.id if eq.slots.weapon != null else "-", "OK" if line_ok else "FAIL"])
		world.autopilot = false
		world.abandon_run()
		await wait.call(0.8)
	print("BARE result=%s" % ("OK" if ok else "FAIL"))
	get_tree().quit()




func _trainpicks_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	Save.data["pets"] = {"beelzebub": true, "orc_lord": true}
	Save.set_active_pet("beelzebub")
	Save.data["pet_skin"] = "beelzebub"
	world.menus._start_training("swordsman")
	await wait.call(4.0)
	var p: Player = world.player
	print("TRAINPICKS start pet=%s world_pet=%s pacts=%s level=%d" % [p.pet_id, world.pet_id, p.pacts, p.level])
	world.menus.auto_pick = true
	world.training_levels(3, true)
	await wait.call(1.5)
	world.menus.close()
	get_tree().paused = false
	var lv: = p.level
	Save.set_active_pet("orc_lord")
	Save.data["pet_skin"] = "orc_lord"
	Save.toggle_pact("swordsman", "frenzy")
	await wait.call(1.2)
	print("TRAINPICKS paused=%s running=%s mode=%s" % [get_tree().paused, world.running, world.menus.mode()])
	print("TRAINPICKS after pet=%s world_pet=%s skin_node=%s pacts=%s level=%d->%d" % [p.pet_id, world.pet_id, 
		world.pet != null and is_instance_valid(world.pet), p.pacts, lv, p.level])
	print("TRAINPICKS result=%s" % ("OK" if p.pet_id == "orc_lord" and world.pet_id == "orc_lord" and p.pacts.has("frenzy") and p.level == lv else "FAIL"))

	world.leave_training()
	await wait.call(2.0)
	var idx: = _tower_build()
	var build: Dictionary = Save.tower_builds()[idx]
	world.menus._start_training("archer")
	await wait.call(4.0)
	world.menus.close()
	get_tree().paused = false
	world.training_load_build(build)
	for k in 20:
		await wait.call(0.5)
		if world.running and world.player != null and world.player.class_id == "swordsman" and world.player.level > 1:
			break
	await wait.call(1.0)
	var q: Player = world.player
	print("TRAINPICKS build class=%s level=%d skills=%s training=%s pet=%s builds=%d" % [q.class_id, q.level, q.skills.keys(), world.training, q.pet_id, Save.tower_builds().size()])
	print("TRAINPICKS build_result=%s" % ("OK" if q.class_id == "swordsman" and q.level == int(build.level) and q.skills.has("brandish_spear") and world.training and Save.tower_builds().size() == idx + 1 else "FAIL"))


	world.leave_training()
	await wait.call(2.0)
	(Save.tower_builds()[idx] as Dictionary)["picks"] = {"cards": [], "pet": "beelzebub", "pet_skin": "beelzebub", 
		"dishes": ["lutie_pancake"], "pacts": ["might"]}
	Save.set_dishes([])
	Save.set_active_pet("orc_lord")
	Save.data["pet_skin"] = "orc_lord"
	for mode in ["fest", "wb"]:
		if mode == "fest":
			world.start_festival(idx)
		else:
			world.start_world_boss(idx, {"boss": "baphomet", "conds": [], "kills": 0, "need": 400000000.0, "into": 0.0, "players": 1, 
				"ends": 140000, "now": 0, "week": "2026-48", "top": [], "me": {}})
		await wait.call(3.0)
		var f: Player = world.player
		print("TRAINPICKS %s dishes=%s pacts=%s pet=%s world_pet=%s atk=%d" % [mode, f.dishes, f.pacts, f.pet_id, world.pet_id, roundi(f.basic_atk() * f.dmg_mult)])
		print("TRAINPICKS %s_result=%s" % [mode, "OK" if f.dishes == ["lutie_pancake"] and f.pacts == ["might"] and f.pet_id == "beelzebub" and world.pet_id == "beelzebub" else "FAIL"])
		world.abandon_run()
		await wait.call(1.5)
	get_tree().quit()


func _wbbuild_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var idx: = _tower_build()
	var build: Dictionary = Save.tower_builds()[idx]
	var fx: = {"burn_hit": 0.6, "bleed_hit": 0.6, "poison_hit": 0.5, "stun_hit": 0.3, "skill_burn": 0.5, 
		"stagger_hit": 0.4, "wing_fill": 0.25, "thor_bolt": 6.0, "status_chance": 0.3}
	var out: = {}
	for mode in ["map", "wb"]:
		GameData.set_meta("no_spawn", true)
		if mode == "map":
			world.start_run("swordsman")
			world.menus.close()
			get_tree().paused = false
			world._festival_hero(world.player, build)
			world.raid.open_portal("baphomet")
			await wait.call(0.3)
			get_tree().paused = false
			world.menus.close()
			world.player.position = world.raid.portal_pos
		else:
			GameData.set_meta("wb_fake", {"boss": "baphomet", "conds": [], "kills": 0, "need": 400000000.0, "into": 0.0, "players": 1, 
				"ends": 140000, "now": 0, "week": "2026-48", "top": [], "me": {}})
			GameData.set_meta("wb_time", 40.0)
			world.enter_town("swordsman")
			await wait.call(3.0)
			world.start_world_boss(idx, GameData.get_meta("wb_fake"))
		world.autopilot = true
		world.menus.auto_pick = true
		for k in 60:
			await wait.call(0.5)
			if world.raid.boss != null and str(world.raid.state) == "fight":
				break
		var boss: Enemy = world.raid.boss
		print("WBBUILD %s running=%s raid=%s boss=%s wb=%s heroes=%d map=%s" % [mode, world.running, world.raid.state, boss.id if boss != null else "-", 
			world.world_boss != null, world.heroes.size(), world.map.map_name if world.map != null else "-"])
		if boss == null:
			print("WBBUILD %s no boss" % mode)
			continue
		boss.max_hp = 400000000.0
		boss.hp = boss.max_hp
		if world.world_boss != null:
			world.world_boss.need = boss.max_hp
		world.smoke_stats.status = 0
		var p: Player = world.player
		var statuses: = {}
		var dots: = {}
		var rows: = {}
		for k in 50:
			p.max_hp = 1000000000000.0
			p.hp = 1000000000000.0
			for key in fx:
				p.effects[key] = fx[key]
			if boss.status != "":
				statuses[boss.status] = true
			if world.dots.burning.has(boss):
				dots["burn"] = true
			if world.dots.bleeding.has(boss):
				dots["bleed"] = true
			if world.poisoned.has(boss):
				dots["poison"] = true
			await wait.call(0.4)
			for tag in world.meter:
				rows[str(tag)] = roundi(float(world.meter[tag].dmg))
			if world.raid.boss == null or boss.dead:
				break
		print("WBBUILD %s boss hp=%.0f/%.0f dead=%s meter_slots=%d boss_rows=%s" % [mode, boss.hp, boss.max_hp, boss.dead, world.meter_hero.size(), world.meter_boss_hero.keys()])
		var gauge = world.stagger._of.get(boss.get_instance_id(), {})
		out[mode] = rows
		print("WBBUILD %s rows=%s" % [mode, rows])
		print("WBBUILD %s statuses=%s dots=%s status_calls=%d breaks=%s dealt=%s" % [mode, statuses.keys(), dots.keys(), world.smoke_stats.status, 
			gauge.get("breaks", "-") if gauge is Dictionary else "-", str(world.world_boss.dealt) if world.world_boss != null else "-"])
		world.autopilot = false
		world.abandon_run()
		await wait.call(1.0)
		GameData.remove_meta("no_spawn")
	if out.has("map") and out.has("wb"):
		var missing: = []
		for tag in out.map:
			if not out.wb.has(tag):
				missing.append(tag)
		print("WBBUILD missing_in_wb=%s extra_in_wb=%s" % [missing, (out.wb.keys() as Array).filter( func(t): return not out.map.has(t))])
	get_tree().quit()








func _wbfile_test(file: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	var args: = OS.get_cmdline_user_args()
	var data = JSON.parse_string(FileAccess.get_file_as_string(file))
	var builds: Array = data.tower.builds
	var pick: Array = Array(str(args[args.find("--wb-builds") + 1]).split(",")) if args.has("--wb-builds") else range(builds.size()).map( func(i): return str(i))
	var secs: = float(args[args.find("--wb-secs") + 1]) if args.has("--wb-secs") else 60.0
	var boss: = str(args[args.find("--wb-boss") + 1]) if args.has("--wb-boss") else "baphomet"
	var conds: Array = Array(str(args[args.find("--wb-cond") + 1]).split(",")) if args.has("--wb-cond") else ["weak:ghost", "favor:acolyte"]


	if args.has("--wb-profile"):
		for k in data:
			if k != "settings":
				Save.data[k] = data[k]
	elif data.has("plagiarism"):
		Save.data.plagiarism = data.plagiarism
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	Save.set_setting("onboarded", true)
	for b in pick:
		var build: Dictionary = builds[int(b)]
		var idx: = int(b)
		if not args.has("--wb-profile"):
			Save.add_tower_build(build)
			idx = Save.tower_builds().size() - 1
		var fake: = {"boss": boss, "conds": conds, "kills": int(args[args.find("--wb-kills") + 1]) if args.has("--wb-kills") else 0, "need": float(args[args.find("--wb-need") + 1]) if args.has("--wb-need") else 5e+21, "into": 0.0, "players": 1, 
			"ends": 999999999, "now": 0, "week": "2026-48", "next": {}, "top": [], "me": {}}
		GameData.set_meta("wb_fake", fake)
		GameData.set_meta("wb_time", secs)
		world.start_world_boss(idx, fake)
		world.autopilot = true
		world.menus.auto_pick = true
		for k in 60:
			await wait.call(0.5)
			if world.world_boss != null and str(world.world_boss.state) == "fight":
				break
		var t0: = world.time
		for k in int(secs * 2.0) + 40:
			await wait.call(0.5)
			if world.world_boss == null or str(world.world_boss.state) == "done":
				break


			if args.has("--wb-blast") and Uniques.overload_ready(world.player) and world.player.ov_stage >= GameData.U_OV_STAGES:
				Uniques.overload_fire(world, world.player)

			if args.has("--wb-sample") and k % 30 == 29:
				var hp: Player = world.player
				var bo: Enemy = world.raid.boss
				var gc: Dictionary = hp.skills.get("grand_cross_x", {})
				var top: = {}
				for tag in world.meter:
					if float(world.meter[tag].dmg) > float(world.world_boss.dealt) * 0.02:
						top[str(tag)] = String.num_scientific(snappedf(float(world.meter[tag].dmg), 1.0))
				print("WBSAMPLE t=%d dealt=%s kills=%d lv=%d gcx=%d dmg_mult=%s max_hp=%s armor=%s frail=%s until=%s tvuln=%s bossdist=%s bossmax=%s top=%s" % [roundi(world.time - t0), 
					String.num_scientific(world.world_boss.dealt), world.world_boss.kills, hp.level, int(gc.get("level", 0)), 
					String.num_scientific(hp.dmg_mult), String.num_scientific(hp.max_hp), String.num_scientific(hp.armor), 
					String.num_scientific(bo.signum_frail) if bo != null else "-", String.num_scientific(bo.signum_until - world.time) if bo != null else "-", 
					String.num_scientific(bo.taunt_vuln) if bo != null else "-", 
					String.num_scientific((bo.position - hp.position).length()) if bo != null else "-", String.num_scientific(bo.max_hp) if bo != null else "-", top])
		var rows: = {}
		for tag in world.meter:
			rows[str(tag)] = String.num_scientific(snappedf(float(world.meter[tag].dmg), 1.0))
		var p: Player = world.player
		print("WBFILE %s (%s Lv %d) dealt=%s kills=%d hp=%s/%s" % [build.get("name", "?"), build.get("class", "?"), int(build.get("level", 0)), 
			String.num_scientific(world.world_boss.dealt if world.world_boss != null else -1.0), world.world_boss.kills if world.world_boss != null else -1, 
			String.num_scientific(p.hp if p != null else 0.0), String.num_scientific(p.max_hp if p != null else 0.0)])
		print("WBFILE   sources %s" % rows)
		print("WBFILE   vs_undead=%s boss_element=%s" % [p.effects.get("vs_undead", 0.0) if p != null else -1.0, world.raid.boss.element() if world.raid.boss != null else "-"])
		world.autopilot = false
		world.abandon_run()
		await wait.call(2.0)
	get_tree().quit()


func _wb_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var args: = OS.get_cmdline_user_args()
	var boss: = str(args[args.find("--wb-boss") + 1]) if args.has("--wb-boss") else "baphomet"
	var conds: Array = Array(str(args[args.find("--wb-cond") + 1]).split(",")) if args.has("--wb-cond") else ["weak:fire", "favor:swordsman"]
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	var idx: = _tower_build()
	GameData.set_meta("wb_fake", {"boss": boss, "conds": conds, "kills": 2, "need": 30000.0, "into": 12000.0, "players": 37, 
		"ends": 140000, "now": 0, "week": "2026-48", "next": {"week": "2026-49", "boss": "dark_lord", "conds": ["no_basic", "favor:merchant"]}, 
		"top": [{"name": "Regret", "tag": "#A6EB", "class": "archer", "score": 3200000.0}, {"name": "Nyx", "tag": "#19D7", "class": "archer", "score": 2100000.0}], 
		"me": {"best": 1000000.0, "score": 1200000.0, "rank": 4, "attempts": 3}})
	GameData.set_meta("wb_time", 40.0)
	GameData.set_meta("wb_fake_claim", {"ok": true, "tier": "valhalla", "kills": 5, "boss": "dark_lord", "rank": 2, "players": 412})
	world.enter_town("swordsman")


	await wait.call(3.2)
	await snap.call("00_notice")
	await wait.call(2.2)
	await snap.call("00_chest")
	print("WBTEST chest coins=%d tears=%d" % [Save.coins(), Save.material("hel_tear")])
	world.menus.enter_town_mode()
	var pp: Vector3 = world.town._at(GameData.WB_PORTAL_CELL)
	world.town.hero.position = pp + Vector3(-4.0, 0, -2.0)
	world.place_camera(world.town.hero.position)
	await wait.call(1.5)
	await snap.call("00b_portal")
	print("WBTEST chat: %s | %s" % [world.channel.world_chat._wb_line("Regret", "wb_fell_baphomet_3"), world.channel.world_chat._wb_line("Nyx", "wb_low_knight_of_windstorm_2")])
	world.menus.show_teleporter("swordsman")
	await wait.call(1.0)
	await snap.call("01_nearq")
	world.menus.show_world_boss("swordsman")
	await wait.call(1.5)
	await snap.call("02_window")
	world.menus._wb_rewards(5)
	await wait.call(0.8)
	await snap.call("02b_rewards")
	world.menus.close()
	world.start_world_boss(idx, GameData.get_meta("wb_fake"))
	world.autopilot = true
	world.menus.auto_pick = true

	world.player.max_hp = 1000000000000.0
	world.player.hp = 1000000000000.0
	for k in 30:
		await wait.call(0.5)
		if world.world_boss != null and str(world.world_boss.state) == "fight":
			break
	await wait.call(2.5)
	await snap.call("03_fight")
	print("WBTEST fight boss=%s hp=%.0f/%.0f scale=%s kills=%d" % [world.raid.boss.id if world.raid.boss != null else "-", 
		world.raid.boss.hp if world.raid.boss != null else 0.0, world.raid.boss.max_hp if world.raid.boss != null else 0.0, 
		world.raid.boss.visual.scale if world.raid.boss != null else Vector3.ZERO, world.world_boss.kills])
	for k in 80:
		await wait.call(0.5)
		if k == 24:
			await snap.call("04_mid")
		if world.world_boss == null or str(world.world_boss.state) == "done":
			break
	print("WBTEST end dealt=%.0f kills=%d->%d" % [world.world_boss.dealt, world.world_boss.kills0, world.world_boss.kills])
	await wait.call(2.5)
	await snap.call("05_result")
	get_tree().quit()








func _matdump(out: String) -> void :
	Save.set_setting("onboarded", true)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var tiny: = ImageTexture.create_from_image(Image.create(4, 4, false, Image.FORMAT_RGBA8))
	var root: = Node3D.new()
	root.name = "WarmMaterials"
	var shaders: = {}
	var sprites: = {}
	var seen_mat: = {}
	var add_mat: = func(m: Material) -> void :
		if not (m is BaseMaterial3D) or seen_mat.has(m.get_instance_id()):
			return
		seen_mat[m.get_instance_id()] = true


		var parts: Array[String] = [m.get_class()]
		for prop in m.get_property_list():
			if int(prop.usage) & PROPERTY_USAGE_STORAGE == 0:
				continue
			var t: = int(prop.type)
			if t == TYPE_BOOL or t == TYPE_INT:
				parts.append("%s=%s" % [prop.name, str(m.get(prop.name))])
			elif t == TYPE_OBJECT:
				parts.append("%s=%s" % [prop.name, str(m.get(prop.name) != null)])
		var sh: = "|".join(parts)
		if shaders.has(sh):
			return
		var dup: = (m as BaseMaterial3D).duplicate() as BaseMaterial3D
		for prop in dup.get_property_list():
			if int(prop.type) == TYPE_OBJECT and dup.get(prop.name) is Texture2D:
				dup.set(prop.name, tiny)
		var mi: = MeshInstance3D.new()
		var q: = QuadMesh.new()
		q.size = Vector2(0.4, 0.4)
		mi.mesh = q
		mi.material_override = dup
		root.add_child(mi)
		shaders[sh] = true
	var seen_node: = {}
	var sample: = func() -> void :
		for n in world.find_children("*", "GeometryInstance3D", true, false):
			var g: = n as GeometryInstance3D
			if seen_node.has(g.get_instance_id()) or not g.is_visible_in_tree():
				continue
			seen_node[g.get_instance_id()] = true
			if g.material_override != null:
				add_mat.call(g.material_override)
			if g is SpriteBase3D:
				var sp: = g as SpriteBase3D
				var key: = "%s|%s|%s|%s|%s|%s|%s|%s|%s" % [sp.billboard, sp.transparent, sp.shaded, sp.double_sided, sp.no_depth_test, 
					sp.fixed_size, sp.alpha_cut, sp.texture_filter, sp.render_priority]
				if not sprites.has(key) and g.material_override == null:
					sprites[key] = true
					var copy: = Sprite3D.new()
					copy.texture = tiny
					for prop in ["billboard", "transparent", "shaded", "double_sided", "no_depth_test", "fixed_size", "alpha_cut", 
							"texture_filter", "render_priority", "alpha_scissor_threshold", "alpha_hash_scale", "alpha_antialiasing_mode"]:
						copy.set(prop, sp.get(prop))
					root.add_child(copy)
			elif g is MeshInstance3D:
				var mi: = g as MeshInstance3D
				if mi.mesh != null:
					for i in mi.mesh.get_surface_count():
						add_mat.call(mi.get_surface_override_material(i))
						add_mat.call(mi.mesh.surface_get_material(i))
			elif g is MultiMeshInstance3D:
				var mmi: = g as MultiMeshInstance3D
				if mmi.multimesh != null and mmi.multimesh.mesh != null:
					for i in mmi.multimesh.mesh.get_surface_count():
						add_mat.call(mmi.multimesh.mesh.surface_get_material(i))
	for cls in ["swordsman", "mage", "archer", "acolyte", "thief", "merchant"]:
		world.set_stage("payon")
		world.start_run(cls)
		world.menus.auto_pick = true
		world.autopilot = true
		world.player.max_hp = 1000000000.0
		world.player.hp = 1000000000.0
		for i in 160:
			await get_tree().create_timer(0.25, true, false, true).timeout
			if is_instance_valid(world.player):
				world.player.hp = world.player.max_hp
			sample.call()
		print("MATDUMP %s shaders=%d sprite_kinds=%d" % [cls, shaders.size(), sprites.size()])
		world.abandon_run()
		await get_tree().create_timer(1.0, true, false, true).timeout
	for c in root.get_children():
		c.owner = root
	var scene: = PackedScene.new()
	scene.pack(root)
	print("MATDUMP saved=%s nodes=%d" % [ResourceSaver.save(scene, out), root.get_child_count()])
	get_tree().quit()






func _portrait_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var view: = get_viewport().get_visible_rect().size
	var inside: = func(name: String, c: Control) -> void :
		var r: = Rect2(c.global_position, c.size * c.get_global_transform().get_scale())
		print("PORTRAIT %s rect=%s view=%s inside=%s" % [name, r, view, Rect2(Vector2.ZERO, view).encloses(r.grow(-1.0))])
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	world.menus.close()
	world.start_run("swordsman")
	world.menus.auto_pick = true
	world.player.max_hp = 1000000000.0
	world.player.hp = 1000000000.0
	await wait.call(4.0)
	print("PORTRAIT view=%s whole_k=%s touch=%s" % [view, UiKit.whole_k(view), MouseWalk.touch()])
	await snap.call("01_hud")
	world.meter_details.open("dmg")
	await wait.call(0.5)
	inside.call("meter_details", world.meter_details.get("_win"))
	await snap.call("02_meter_details")
	world.meter_details.close_window()
	world.menus.show_status()
	await wait.call(0.5)
	for c in world.menus.find_children("*", "Control", true, false):
		if c is RoStatusWindow:
			inside.call("status", c)
	await snap.call("03_status")
	world.menus.close()
	print("PORTRAIT done")
	get_tree().quit()









func _wbhud_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var args: = OS.get_cmdline_user_args()
	var boss: = str(args[args.find("--wb-boss") + 1]) if args.has("--wb-boss") else "dark_lord"
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	var idx: = _tower_build()
	GameData.set_meta("wb_fake", {"boss": boss, "conds": ["weak:fire", "favor:acolyte"], "kills": 2, "need": 1000000000.0, "into": 100000000.0, 
		"players": 37, "ends": 140000, "now": 0, "week": "2026-49", "top": [], "me": {}})
	GameData.set_meta("wb_time", 120.0)
	GameData.set_meta("tour_god", true)
	Save.set_setting("hud_mvp_mechs", true)
	world.menus.close()
	world.start_world_boss(idx, GameData.get_meta("wb_fake"))
	world.menus.auto_pick = true
	world.player.max_hp = 1000000000000.0
	world.player.hp = 1000000000000.0
	for k in 40:
		await wait.call(0.5)
		if world.world_boss != null and str(world.world_boss.state) == "fight" and world.raid._immune <= 0.0:
			break
	var raid: MvpRaid = world.raid
	var b: Enemy = raid.boss
	print("WBHUD boss=%s scale=%s radius=%.2f touch=%s arena=%.1f" % [b.id, b.visual.scale, b.radius, MouseWalk.touch(), raid.radius])


	var edge: Vector3 = raid.center + Vector3(raid.radius - 3.0, 0, 2.0)
	world.player.position = Vector3(edge.x, world.map.height_at(edge), edge.z)
	await wait.call(1.5)
	await snap.call("01_fight")
	var hud_win: Control = world.hud.alerts.get("_win")
	print("WBHUD mechs window at=%s size=%s visible=%s view=%s" % [hud_win.position, hud_win.size * hud_win.scale, hud_win.visible, get_viewport().get_visible_rect().size])


	var drag_at: Vector2 = hud_win.position + Vector2(20, 10)
	var ev_down: = InputEventMouseButton.new()
	ev_down.button_index = MOUSE_BUTTON_LEFT
	ev_down.pressed = true
	ev_down.global_position = drag_at
	world.hud._on_mech_input(ev_down, hud_win)
	var ev_move: = InputEventMouseMotion.new()
	ev_move.global_position = drag_at + Vector2(400, 150)
	world.hud._on_mech_input(ev_move, hud_win)
	var ev_up: = InputEventMouseButton.new()
	ev_up.button_index = MOUSE_BUTTON_LEFT
	ev_up.global_position = ev_move.global_position
	world.hud._on_mech_input(ev_up, hud_win)
	await wait.call(0.3)
	print("WBHUD mechs dragged to=%s saved=%s" % [hud_win.position, Save.setting("mech_pos", [])])
	await snap.call("01b_dragged")
	var ev_mid: = InputEventMouseButton.new()
	ev_mid.button_index = MOUSE_BUTTON_MIDDLE
	ev_mid.pressed = true
	world.hud._on_mech_input(ev_mid, hud_win)
	await wait.call(0.3)
	print("WBHUD mechs reset to=%s" % [hud_win.position])

	var pact_ids: Array = GameData.PACTS.keys().slice(0, 12)
	for pid in pact_ids:
		world.player.pacts.append(pid)
	world.hud._refresh_pacts()
	await wait.call(0.5)
	var row: Control = world.hud.get("_pact_row")
	print("WBHUD mechs with buffs at=%s buffs_end=%s" % [hud_win.position, row.position.y + row.size.y * row.scale.y])
	await snap.call("01c_buffs")
	for pid in pact_ids:
		world.player.pacts.erase(pid)
	world.hud._refresh_pacts()
	var tests: = {"baphomet": ["lov", "towers"], "dark_lord": ["soul", "meteor", "twilight"]}
	for ab_id in tests.get(boss, []):
		for ab in raid.data.abilities:
			raid._timers[ab.id] = 0.2 if ab.id == ab_id else 999.0
			if ab.id == ab_id and not (ab.phases as Array).has(raid.phase):
				raid.phase = int(ab.phases[0])
		raid._cast = {}
		await wait.call(0.9)
		var cam: = world.camera
		for g in get_tree().get_nodes_in_group(MvpRaid.GOAL_GROUP):
			var gp: Vector3 = (g as Node3D).global_position
			var sp: = cam.unproject_position(gp)
			print("WBHUD %s goal=%s dist_to_hero=%.1f screen=%s on_screen=%s" % [ab_id, g.get_meta("goal_label"), 
				Vector2(gp.x - world.player.position.x, gp.z - world.player.position.z).length(), sp.round(), 
				get_viewport().get_visible_rect().has_point(sp) and not cam.is_position_behind(gp)])
		await snap.call("02_%s_a" % ab_id)

		var goals: = get_tree().get_nodes_in_group(MvpRaid.GOAL_GROUP)
		if not goals.is_empty():
			var gp: Vector3 = (goals[0] as Node3D).global_position
			var away: = raid.center + raid._dir(gp, raid.center) * (raid.radius - 2.0)
			world.player.position = Vector3(away.x, world.map.height_at(away), away.z)
			await wait.call(0.3)
			await snap.call("02_%s_off" % ab_id)
		await wait.call(1.3)
		await snap.call("02_%s_b" % ab_id)

		raid._clear_mechanics()
		world.player.position = Vector3(edge.x, world.map.height_at(edge), edge.z)
		await wait.call(1.0)
	world.menus.show_pause()
	await wait.call(0.8)
	await snap.call("03_pause")
	world.menus.close()
	get_tree().paused = false
	Save.set_setting("hud_mvp_mechs", false)
	Save.set_setting("hud_map", false)
	Save.set_setting("hud_wb_info", false)
	await wait.call(0.8)
	print("WBHUD hidden: mechs visible=%s" % hud_win.visible)
	await snap.call("04_hidden")
	Save.set_setting("hud_mvp_mechs", true)
	Save.set_setting("hud_map", true)
	Save.set_setting("hud_wb_info", true)
	world.menus.show_options("video")
	await wait.call(0.6)
	var scroll: ScrollContainer = world.menus._options.find_child("OptionsScroll", true, false)
	if scroll != null:
		scroll.scroll_vertical = 640
	await wait.call(0.4)
	await snap.call("05_options")
	get_tree().quit()







func _pottransfer_test(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().create_timer(1.0, true, false, true).timeout
	var Potential = load("res://scripts/core/potential.gd")
	var m: Menus = world.menus
	var wait: = func(t: float): await get_tree().create_timer(t, true, false, true).timeout
	var snap: = func(name: String) -> void :
		if DisplayServer.get_name() == "headless":
			return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
	var weapons: Array = GameData.ITEMS.keys().filter( func(id): return str(GameData.ITEMS[id].get("slot", "")) == "weapon" and not GameData.ITEMS[id].get("soul_of") and str(GameData.ITEMS[id].get("rarity", "")) in ["", "common", "normal", "rare"])
	var accs: Array = GameData.ITEMS.keys().filter( func(id): return str(GameData.ITEMS[id].get("slot", "")) == "acc")

	var store: Array = Save.storage()
	for i in range(store.size() - 1, -1, -1):
		if str(store[i].get("uid", "")).begins_with("pt_"):
			store.remove_at(i)
	Save.storage().append({"id": weapons[0], "slots": 2, "extra_slots": 0, "refine": 7, "cards": [], "uid": "pt_src", 
		"pot": {"tier": 3, "lines": [{"k": "skill", "t": 3, "p": true}, {"k": "boss", "t": 3}, {"k": "dmg", "t": 2}]}})
	Save.storage().append({"id": weapons[1], "slots": 3, "extra_slots": 0, "refine": 9, "cards": [], "uid": "pt_dst", 
		"pot": {"tier": 2, "lines": [{"k": "stats", "t": 2}, {"k": "dmg", "t": 1}, {"k": "dmg", "t": 1}]}})
	Save.storage().append({"id": accs[0], "slots": 1, "extra_slots": 0, "refine": 0, "cards": [], "uid": "pt_acc"})
	Save.add_material("star_crumb", 60)
	Save.add_zeny(120000000)
	var src: Dictionary = Save.storage_item("pt_src")
	var dst: Dictionary = Save.storage_item("pt_dst")
	var cost: Dictionary = Potential.transfer_cost(src)
	print("POTTRANSFER cost=%s ring_ok=%s self_ok=%s" % [cost, Potential.can_receive(src, Save.storage_item("pt_acc")), Potential.can_receive(src, src)])
	m.show_altair_talk()
	await wait.call(0.4)
	await snap.call("01_altair")
	m.show_pot_transfer()
	await wait.call(0.5)
	await snap.call("02_window_src")
	var panel = m._ro_window_root.find_children("*", "HBoxContainer", true, false).filter( func(n): return n.get_script() != null and str(n.get_script().resource_path).ends_with("pot_transfer_panel.gd"))
	if panel.is_empty():
		print("POTTRANSFER no panel")
		get_tree().quit()
		return
	var pn = panel[0]
	pn._src_uid = "pt_src"
	pn._pick_item("pt_dst")
	await wait.call(0.4)
	await snap.call("03_window_ready")
	var crumbs0: = Save.material("star_crumb")
	var zeny0: = Save.zeny()
	pn._go_b.pressed.emit()
	await wait.call(0.2)
	await snap.call("04_confirm")
	pn._go_b.pressed.emit()
	for k in 8:
		await wait.call(0.35)
		await snap.call("05_show_%d" % k)
	await wait.call(6.0)
	await snap.call("06_after")
	src = Save.storage_item("pt_src")
	dst = Save.storage_item("pt_dst")
	print("POTTRANSFER paid crumbs=%d zeny=%d src_has=%s dst=%s" % [crumbs0 - Save.material("star_crumb"), zeny0 - Save.zeny(), Potential.has(src), dst.get("pot", {})])

	var tr_test: = Trade.new(world)
	tr_test.add_item("pt_dst")
	print("POTTRANSFER the receiver in trade=%s" % tr_test.mine.items.has("pt_dst"))
	get_tree().quit()




func _soulproc_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: = world.player
	p.equipment.soul_open = true
	p.equipment.slots["soul"] = Equipment.make("soul_turtle_shell", 0)
	p.recompute()
	print("SOULPROC active=", p.equipment.soul_active(p.equipment.slots.soul), " slots=", p.equipment.slots.keys(), " job=", p.equipment.job_id)
	print("SOULPROC summary=", p.proc_summary().map( func(e): return [e.source, e.skill, snappedf(float(e.get("chance", 0.0)), 0.001)]))
	print("SOULPROC card=", world.menus._proc_live(GameData.ITEMS.soul_turtle_shell).size())
	get_tree().quit()






func _treasure_makeup_test() -> void :
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("merchant")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: = world.player
	p.job_change(0)
	p.equipment.slots.weapon = Equipment.make("axe", 0)
	var one: = p.equipment.usable_shield()
	p.equipment.slots.weapon = Equipment.make("buster", 0)
	var two: = p.equipment.usable_shield()
	print("TREASURE shield job=%s one_hand=%s two_hand=%s wear_buckler=%s" % [p.equipment.job_id, one, two, p.equipment.can_wear(Equipment.make("buckler", 0))])
	p.equipment.slots.weapon = Equipment.make("axe", 0)

	var st: Array = Save.storage()
	var n0: = st.size()
	for id in GameData.ITEMS:
		if Equipment.is_legendary(Equipment.make(id, 0)):
			st.append(Equipment.make(id, 0))
	var c0: = Save.material("legend_coin")
	var k0: = Save.material("star_crumb")
	world.tower = TowerRun.new(world, 100)
	p.equipment.chest_legend = 1.0
	var legends: = 0
	for i in 5:
		if Equipment.is_legendary(p.equipment.roll_item(5.0, 3)):
			legends += 1
	p.equipment.chest_legend = 0.0
	var node: = Node3D.new()
	world.add_child(node)
	world._collect({"node": node, "kind": "chest", "value": GameData.MAX_CHEST_ROLLS, "bonus": 3, "tier": 4, "treasure": true})
	print("TREASURE all stored: legends %d of 5, coins +%d, crumbs +%d" % [legends, Save.material("legend_coin") - c0, Save.material("star_crumb") - k0])


	for i in range(st.size() - 1, n0 - 1, -1):
		if str(st[i].id) == "morpheus_shawl":
			st.remove_at(i)
	c0 = Save.material("legend_coin")
	k0 = Save.material("star_crumb")
	var bag0: = p.equipment.bag.size()

	Equipment.map_sets = []
	var node1: = Node3D.new()
	world.add_child(node1)
	world._collect({"node": node1, "kind": "chest", "value": GameData.MAX_CHEST_ROLLS, "bonus": 3, "tier": 4, "treasure": true})
	var shawls: = p.equipment.bag.slice(bag0).filter( func(b): return str(b.id) == "morpheus_shawl").size()
	if str(p.equipment.slots.get("garment", {}).get("id", "") if p.equipment.slots.get("garment") is Dictionary else "") == "morpheus_shawl":
		shawls += 1
	print("TREASURE one missing: shawls %d (want 1), coins +%d, crumbs +%d" % [shawls, Save.material("legend_coin") - c0, Save.material("star_crumb") - k0])

	c0 = Save.material("legend_coin")
	var node1b: = Node3D.new()
	world.add_child(node1b)
	world._collect({"node": node1b, "kind": "chest", "value": GameData.MAX_CHEST_ROLLS, "bonus": 3, "tier": 4, "treasure": true})
	var shawls2: = p.equipment.bag.filter( func(b): return str(b.id) == "morpheus_shawl").size()
	print("TREASURE shawl owned: shawls in bag %d (want <=1), coins +%d" % [shawls2, Save.material("legend_coin") - c0])
	st.resize(n0)
	c0 = Save.material("legend_coin")
	k0 = Save.material("star_crumb")
	var node2: = Node3D.new()
	world.add_child(node2)
	world._collect({"node": node2, "kind": "chest", "value": GameData.MAX_CHEST_ROLLS, "bonus": 3, "tier": 4, "treasure": true})
	print("TREASURE normal: coins +%d (sold legendaries count too), crumbs +%d" % [Save.material("legend_coin") - c0, Save.material("star_crumb") - k0])
	get_tree().quit()




func _bright_shot(dir: String) -> void :
	DirAccess.make_dir_recursive_absolute(dir)
	world._shot_dir = dir
	await get_tree().create_timer(1.0, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(2.5, true, false, true).timeout
	for b in [1.0, 1.5, 0.8]:
		Save.data.settings["brightness"] = b
		world.apply_audio_settings()
		await get_tree().create_timer(0.3, true, false, true).timeout
		await world._tour_shot("bright_%d" % roundi(b * 100.0))
		print("BRIGHT %.2f enabled=%s value=%.2f" % [b, world.world_env.adjustment_enabled, world.world_env.adjustment_brightness])
	get_tree().quit()







func _setdoc_test() -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run("swordsman")
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	for id in ["odin_blessing", "odin_mask", "odin_mantle", "odin_boots"]:
		p.equipment.slots[str(GameData.ITEMS[id].slot)] = Equipment.make(id, 0)
	p.equipment.slots["acc1"] = Equipment.make("ring_flame_lord", 0)
	p.equipment.slots["acc2"] = Equipment.make("phoenix_ring", 0)
	p.recompute()
	world.running = false
	var doc: Dictionary = Leaderboard.BuildCard.make(world, true)
	var ok: = not world.running

	var out_run: Dictionary = world.menus._item_hover(p.equipment.slots["armor"]).get("set", {})
	print("SETDOC out of the run: active=%s %s" % [out_run.get("active"), out_run.get("pieces", []).map( func(pc): return pc.have)])
	for g in doc.get("gear", []):
		var s: Dictionary = g.item.get("set", {})
		if s.is_empty():
			continue
		var have: = []
		for pc in s.pieces:
			if pc.have:
				have.append(str(pc.id))
		print("SETDOC %s: %s %d/%d active=%s active4=%s %s" % [g.slot, s.name, have.size(), s.pieces.size(), s.active, s.active4, have])
		var want: = 4 if str(s.name) == tr("Gracia de Odín") else 2
		ok = ok and have.size() == want and bool(s.active) and bool(s.active4) == (want == 4)
	print("SETDOC running after=%s  %s" % [world.running, "OK" if ok else "FAIL"])
	get_tree().quit()








func _buildsize_test(cls: String, n_cards: int, out: String) -> void :
	await get_tree().create_timer(1.5, true, false, true).timeout
	world.start_run(cls)
	world.menus.close()
	get_tree().paused = false
	await get_tree().create_timer(1.0, true, false, true).timeout
	var p: Player = world.player
	World.Encore.test_build(world, [])
	var cards: Array = GameData.CARDS.keys()
	for slot in p.equipment.slots:
		var best: = ""
		for id in GameData.ITEMS:
			if str(GameData.ITEMS[id].get("slot", "")) == str(slot) and (best == "" or str(GameData.ITEMS[id].get("desc", "")).length() > str(GameData.ITEMS[best].get("desc", "")).length()):
				best = str(id)
		if best != "":
			var it: = Equipment.make(best, 4)
			it.refine = 10
			it.cards = cards.slice(0, 4)
			p.equipment.slots[slot] = it
	for i in mini(n_cards, cards.size()):
		for k in 3:
			p.cards.append(str(cards[i]))
	p.album_cards.assign(cards.slice(0, GameData.card_slots()))
	p.recompute()
	world.time = 2400.0
	var doc: Dictionary = Leaderboard.BuildCard.make(world, false)
	for k in doc:
		print("BUILDSIZE part %s %d" % [k, JSON.stringify(doc[k]).to_utf8_buffer().size()])
	var packed: String = Leaderboard.BuildCard.pack(doc)
	print("BUILDSIZE raw=%d packed=%d skills=%d gear=%d cards=%d" % [JSON.stringify(doc).to_utf8_buffer().size(), packed.length(), 
		(doc.skills as Array).size(), (doc.gear as Array).size(), (doc.cards as Array).size()])
	var f: = FileAccess.open(out, FileAccess.WRITE)
	if f != null:
		f.store_string(packed)
	f = null

	var got: = [null]
	Leaderboard.BuildCard.upload(world.menus, packed, func(code: String): got[0] = code)
	for i in 80:
		if got[0] != null:
			break
		await get_tree().create_timer(0.5, true, false, true).timeout
	print("BUILDSIZE upload code=%s tls_step=%d" % [got[0], Leaderboard.BuildCard._tls_step])



	Leaderboard.BuildCard._codes.clear()
	world.menus.show_build_share(packed)
	var hit: = 0
	for b in world.menus.find_children("*", "Button", true, false):
		if (b as Button).text == tr("Copiar enlace"):
			(b as Button).pressed.emit()
			hit += 1
	var done: = tr("Enlace copiado. Pégalo donde quieras (Discord, un chat...).")
	var said: = func() -> String:
		var lines: = []
		for l in world.menus.find_children("*", "Control", true, false):
			var t: = str(l.get("text")) if "text" in l else ""
			if not l is Button and (t == done or "/build/#" in t):
				lines.append(t.left(70))
		return " | ".join(lines)
	var early: String = said.call()
	for i in 60:
		if done in said.call():
			break
		await get_tree().create_timer(0.5, true, false, true).timeout
	print("BUILDSIZE copy at once (buttons %d): right away [%s] then [%s]" % [hit, early, said.call()])
	get_tree().quit()
