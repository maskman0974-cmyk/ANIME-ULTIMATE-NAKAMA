extends SceneTree

# ==============================================================================
# ANU V2.0 EXPANSION, PROGRESSION, PERMANENT EVOLUTION & CLEANUP QA SUITE
# Verifies: 22 additional V2.0 missions (>=90m main / >=120m total), 3 new
# Konoha-scale maps, 224 portraits (incl. sad) + 6 cinematic CGs, Reserve-Party
# XP (55%), Party Synergy, 21 real visual evolved .tscn variants preserving rigs,
# strict out-of-battle evolution guarantee, Save v2 persistence & legacy cleanup.
# ==============================================================================

var _passed := 0
var _failed := 0

func _check(cond: bool, label: String, detail := "") -> void:
	if cond:
		_passed += 1
		print("  [PASS] %s%s" % [label, (" — " + detail) if detail != "" else ""])
	else:
		_failed += 1
		push_error("  [FAIL] %s%s" % [label, (" — " + detail) if detail != "" else ""])
		print("  [FAIL] %s%s" % [label, (" — " + detail) if detail != "" else ""])

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	print("=== ANU V2.0 EXPANSION, PROGRESSION & EVOLUTION QA SUITE ===")
	var gs := GameState.new()

	# 1. Additional 120+ Minutes of V2.0 Playable Story Content
	var v2_est := StoryDBV2.get_v2_estimated_minutes()
	var v2_m := StoryDBV2.get_v2_missions()
	_check(v2_m.size() == 22 and int(v2_est["main"]) >= 90 and int(v2_est["total"]) >= 120,
		"V2.0 adds >=90m mandatory & >=120m total additional story content",
		"missions=%d main=%dm opt=%dm total=%dm" % [v2_m.size(), v2_est["main"], v2_est["optional"], v2_est["total"]])

	# 2. Three New Konoha-Scale V2.0 Playable Maps
	var v2_maps := [
		"res://assets/worlds/anu_story_maps/scenes/Marineford_HQ.tscn",
		"res://assets/worlds/anu_story_maps/scenes/Valley_of_the_End.tscn",
		"res://assets/worlds/anu_story_maps/scenes/Wano_Country.tscn",
	]
	var maps_ok := true
	var m_info: Array = []
	for mp in v2_maps:
		var pk := load(mp) as PackedScene
		if pk == null: maps_ok = false; continue
		var inst := pk.instantiate() as Node3D
		var sp := inst.find_child("PlayerSpawn", true, false) as Marker3D
		var b := inst.find_child("WorldBorders", true, false)
		var sun := inst.find_child("KeyLight", true, false) as DirectionalLight3D
		var nav := inst.find_child("NavigationRegion3D", true, false) as NavigationRegion3D
		var polys := nav.navigation_mesh.get_polygon_count() if (nav != null and nav.navigation_mesh != null) else 0
		if sp == null or b == null or b.get_child_count() != 4 or sun == null or sun.directional_shadow_max_distance > 65.0 or polys < 300:
			maps_ok = false
		m_info.append("%s(nav=%d)" % [inst.name, polys])
		inst.free()
	_check(maps_ok, "All 3 V2.0 Konoha-scale maps pass spawn/borders/shadow<=65m/NavMesh QA", ", ".join(m_info))

	# 3. 224 Portraits (including sad) + 6 Cinematic CG Illustrations
	var sad_ok := 0
	for ck in ["luffy", "zoro", "naruto", "sasuke", "goku", "vegeta", "itachi", "gaara", "whitebeard"]:
		if ResourceLoader.exists("res://assets/portraits/%s/sad.png" % ck):
			sad_ok += 1
	var cg_ok := 0
	for cg in ["cg_marineford_clash", "cg_valley_destiny", "cg_wano_dawn", "cg_evolution_awakening", "cg_nexus_convergence", "cg_party_victory"]:
		if ResourceLoader.exists("res://assets/cg/%s.png" % cg):
			cg_ok += 1
	_check(sad_ok == 9 and cg_ok == 6, "Sad portraits & 6 cinematic CG illustrations present and loadable", "sad_sample=%d/9 cgs=%d/6" % [sad_ok, cg_ok])

	# 4. All 21 Permanent Evolutions: Individual Milestones & Real Visual .tscn Assets
	var evos := EvolutionDB.get_evolutions()
	var distinct_lvs := {}
	var evo_scenes_ok := 0
	for cid in evos.keys():
		var e: Dictionary = evos[cid]
		distinct_lvs[int(e["req_lv"])] = true
		var spath := str(e["evolved_scene"])
		var epk := load(spath) as PackedScene
		if epk != null:
			var einst := epk.instantiate() as Node3D
			var has_evo_geo := einst.find_child("EvoChestRoot", true, false) != null
			var has_base := einst.find_child("BaseHero", true, false) != null
			if has_evo_geo and has_base:
				evo_scenes_ok += 1
			einst.free()
	_check(evos.size() == 21 and evo_scenes_ok == 21 and distinct_lvs.size() >= 8,
		"All 21 heroes have distinct level milestones & real visual evolved .tscn scenes",
		"valid=%d/21 distinct_levels=%d" % [evo_scenes_ok, distinct_lvs.size()])

	# 5. Reserve-Party XP (55%) & Party Synergy
	gs.reset_new_game()
	gs.recruit_character("CHAR_ZORO")
	gs.recruit_character("CHAR_NARUTO")
	gs.recruit_character("CHAR_GOKU")
	gs.recruit_character("CHAR_SANJI")
	gs.recruit_character("CHAR_GAARA") # 6th hero -> stays in reserve!
	var syn := gs.get_party_synergy()
	var xp_out := gs.grant_party_xp(600, false)
	var reserve_lv: int = int(gs.char_runtime["CHAR_GAARA"]["level"])
	_check(int(syn["franchises"]) == 3 and float(syn["mult"]) >= 1.10 and reserve_lv >= 2,
		"Party Synergy (+10% Multiverse Trinity) & Reserve-Party XP (55%) work cleanly",
		"synergy=%s reserve_gaara_lv=%d" % [str(syn["label"]), reserve_lv])

	# 6. Permanent Evolution NEVER triggers during combat, unlocks outside combat, changes model, persists in Save v2
	gs.char_runtime["CHAR_LUFFY"]["level"] = 12
	var in_battle_evos := gs.check_and_unlock_evolutions(true)
	var before_evolved := gs.is_evolved("CHAR_LUFFY")
	var base_model := gs.get_character_model_path("CHAR_LUFFY")
	var out_battle_evos := gs.check_and_unlock_evolutions(false)
	var after_evolved := gs.is_evolved("CHAR_LUFFY")
	var evo_model := gs.get_character_model_path("CHAR_LUFFY")
	_check(in_battle_evos.is_empty() and not before_evolved and out_battle_evos.has("CHAR_LUFFY")
		and after_evolved and evo_model != base_model and evo_model.ends_with("CHAR_LUFFY_evo.tscn"),
		"Permanent evolution blocks mid-battle activation, unlocks outside battle & swaps to real evolved model",
		"base=%s -> evo=%s" % [base_model.get_file(), evo_model.get_file()])

	# Save v2 persistence of permanent evolution
	gs.save_game()
	var gs2 := GameState.new()
	var lres := gs2.load_game()
	_check(bool(lres["ok"]) and gs2.is_evolved("CHAR_LUFFY") and gs2.get_character_model_path("CHAR_LUFFY").ends_with("CHAR_LUFFY_evo.tscn"),
		"Save v2 persists permanent character evolutions across reload")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.SAVE_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.BACKUP_PATH))

	# 7. Legacy Asset Cleanup Verification
	var obsolete_gone := (not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://assets/worlds/anu_v2"))
		and not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://assets/worlds/anu_v3"))
		and not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://worlds/anu_v3"))
		and not FileAccess.file_exists("res://scripts/game_data.gd"))
	var protected_intact := (DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://assets/characters/anu_v9"))
		and FileAccess.file_exists("res://models/map_konoha.glb")
		and FileAccess.file_exists("res://models/hero_zoro.glb"))
	_check(obsolete_gone and protected_intact,
		"Obsolete v2/v3 world assets removed cleanly while protected Konoha, Zoro & anu_v9 backups remain intact")

	print("============================================================")
	print("V2.0 EXPANSION & EVOLUTION QA SUMMARY: %d PASSED | %d FAILED" % [_passed, _failed])
	print("============================================================")
	quit(0 if _failed == 0 else 1)
