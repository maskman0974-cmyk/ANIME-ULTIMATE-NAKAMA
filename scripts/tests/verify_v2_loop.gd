extends SceneTree

var passed: int = 0
var failed: int = 0

func _check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
		print("[PASS] " + label)
	else:
		failed += 1
		push_error("[FAIL] " + label)
		print("[FAIL] " + label)

func _initialize() -> void:
	print("=== ANIME ULTIMATE NAKAMA v2.0 AUTOMATED QC SUITE ===")

	# 1. Central GameDB integrity
	var chars: Array = GameDB.get_characters()
	var attacks: Dictionary = GameDB.get_attacks()
	var enemies: Dictionary = GameDB.get_enemies()
	var locs: Dictionary = GameDB.get_locations()
	var quests: Array = GameDB.get_quests()

	_check(chars.size() == 21, "GameDB has 21 characters (7 OP + 7 Naruto + 7 DBZ)")
	_check(locs.size() == 23, "GameDB has 23 locations in World Atlas (1 Nexus + 10 OP + 6 Naruto + 6 DBZ)")
	var playable_count := 0
	for lid in locs.keys():
		if bool(locs[lid].get("playable_3d", false)):
			playable_count += 1
	_check(playable_count == 5, "GameDB has 5 playable 3D locations (Nexus, Konoha, Land of Waves, Arlong Park, West City)")

	var all_atks_valid := true
	for c in chars:
		for aid in c["attacks"]:
			if not attacks.has(aid):
				all_atks_valid = false
	_check(all_atks_valid, "All character attack IDs resolve cleanly in GameDB.attacks")

	var zabuza_q: Dictionary = {}
	for q in quests:
		if q["id"] == "QST_NAR_WAVES":
			zabuza_q = q
	_check(not zabuza_q.is_empty() and zabuza_q["location"] == "LOC_NAR_WAVES", "Lore fix verified: Zabuza quest is in Land of Waves (LOC_NAR_WAVES)")

	# 2. GameState runtime init & Lv 1-50 progression formula
	var gs := GameState.new()
	_check(gs.party.size() == 1 and gs.party[0] == "CHAR_LUFFY", "New game starts with Luffy as party leader")
	_check(gs.current_location == "LOC_NEXUS", "New game starts in The Nexus (LOC_NEXUS)")

	var luffy_def: Dictionary = gs.chars_by_id["CHAR_LUFFY"]
	for test_lv in [1, 10, 20, 30, 40, 50]:
		var m := 0
		for thr in [10, 20, 30, 40, 50]:
			if test_lv >= thr: m += 1
		var expected_hp := int(luffy_def["base_hp"]) + int(floor(float(test_lv - 1) * float(luffy_def["growth_hp"]))) + m * 35
		var actual_hp := gs.get_stat_for_level("CHAR_LUFFY", "hp", test_lv)
		_check(actual_hp == expected_hp, "Exact Lv.%d HP formula verified (%d == %d)" % [test_lv, actual_hp, expected_hp])

	var xp_res := gs.grant_xp("CHAR_LUFFY", 500000)
	_check(xp_res["leveled_up"] and int(xp_res["new_lv"]) == 50, "XP progression reaches and caps at Level 50")

	# 3. Party management (up to 5 members) & live leader switching
	gs.reset_new_game()
	gs.recruit_character("CHAR_ZORO")
	gs.recruit_character("CHAR_NARUTO")
	gs.recruit_character("CHAR_KAKASHI")
	gs.recruit_character("CHAR_GOKU")
	gs.recruit_character("CHAR_NAMI")
	_check(gs.party.size() == 5, "Active party fills up to maximum 5 members")
	_check(gs.get_recruited_count() == 6, "Recruited roster tracks 6 heroes while active party caps at 5")
	var next_leader := gs.cycle_leader()
	_check(next_leader == "CHAR_ZORO" and gs.party[0] == "CHAR_ZORO", "Live leader switching cycles to Zoro")
	gs.set_leader("CHAR_GOKU")
	_check(gs.party[0] == "CHAR_GOKU", "Explicit set_leader promotes Goku to index 0")

	# 4. Combat damage calculation
	var d_norm := GameState.calc_damage(40.0, 1.5, 20.0, false, 0.0)
	var d_guard := GameState.calc_damage(40.0, 1.5, 20.0, true, 0.0)
	var d_crit := GameState.calc_damage(40.0, 1.5, 20.0, false, 1.0)
	_check(int(d_norm["dmg"]) > 0 and int(d_guard["dmg"]) < int(d_norm["dmg"]), "Combat damage calculation valid and guarding reduces damage")
	_check(bool(d_crit["crit"]) and int(d_crit["dmg"]) > int(d_norm["dmg"]), "Critical hits deal boosted damage")

	# 5. Versioned Save/Load v2 + Atomic Backup Corruption Recovery
	gs.current_location = "LOC_NAR_WAVES"
	gs.completed_quests.append("QST_NAR_BELL")
	gs.collected_dbs.append("DB_1")
	gs.discover_location("LOC_NAR_WAVES")
	gs.grant_xp("CHAR_LUFFY", 450)
	var saved_lv: int = int(gs.char_runtime["CHAR_LUFFY"]["level"])
	var ok1 := gs.save_game()
	var ok2 := gs.save_game() # ensures .bak is written
	_check(ok1 and ok2, "Save v2 primary and backup files written successfully")

	var gs2 := GameState.new()
	var res_primary := gs2.load_game()
	_check(bool(res_primary["ok"]) and res_primary["source"] == "primary", "Primary Save v2 loads cleanly")
	_check(gs2.current_location == "LOC_NAR_WAVES" and gs2.party.size() == 5 and int(gs2.char_runtime["CHAR_LUFFY"]["level"]) == saved_lv, "Loaded Save v2 preserves location, 5-member party, and character levels")

	# Corrupt primary file and verify automatic backup recovery
	var cf := FileAccess.open(GameState.SAVE_PATH, FileAccess.WRITE)
	if cf:
		cf.store_string("{CORRUPTED_JSON_DATA!!!")
		cf.flush()
		cf.close()
	var gs3 := GameState.new()
	var res_bak := gs3.load_game()
	_check(bool(res_bak["ok"]) and res_bak["source"] == "backup_recovered", "Corrupted primary save automatically recovers from .bak")
	_check(gs3.completed_quests.has("QST_NAR_BELL") and gs3.collected_dbs.has("DB_1"), "Backup recovery preserves quests and Dragon Balls")

	# Clean up test save files
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.SAVE_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.BACKUP_PATH))

	# 6. Procedural AudioMgr check
	var am := AudioMgr.new()
	am._ready()
	_check(am.streams.size() >= 9, "AudioMgr synthesizes %d original procedural WAV effects" % am.streams.size())
	am.free()

	# 7. Main scene load check
	var main_scn := load("res://scenes/main.tscn")
	_check(main_scn != null, "Main scene (res://scenes/main.tscn) loads cleanly without script errors")
	if main_scn != null:
		var inst = main_scn.instantiate()
		_check(inst != null, "Main scene instantiates cleanly")
		if inst != null:
			inst.free()

	print("=== QC SUMMARY: %d PASSED, %d FAILED ===" % [passed, failed])
	quit(0 if failed == 0 else 1)
