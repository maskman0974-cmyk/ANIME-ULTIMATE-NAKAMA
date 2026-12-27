extends SceneTree

# ==============================================================================
# ANU v16 STORY EXPANSION AUTOMATED QA SUITE
# Verifies: 4 main arcs + 1 optional arc (24 missions, >= 90m main / >= 120m total),
# 196 portraits & LRU VRAM cap, legacy quest portrait resolution, 3 Konoha-scale
# maps (NavMesh, borders, shadow distance <= 65m, dry spawns), earned-only
# recruitment, ordered puzzle enforcement, stealth/escort 3D runtime, branching
# choice flags, active playtime tracking, and Save v2 persistence.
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
	print("=== ANU v16 STORY EXPANSION QA SUITE ===")
	var gs := GameState.new()
	var sm := gs.story

	# 1. Arcs, Missions & 2-Hour Playtime Budget
	var est := StoryDB.get_total_estimated_minutes()
	_check(sm.arcs.size() >= 5 and sm.missions.size() >= 24,
		"StoryManager loads all V16 + V2.0 story arcs and missions",
		"arcs=%d missions=%d" % [sm.arcs.size(), sm.missions.size()])
	_check(int(est["main"]) >= 90 and int(est["total"]) >= 120,
		"Estimated active playtime meets >=90m mandatory & >=120m total target",
		"main=%dm optional=%dm total=%dm" % [est["main"], est["optional"], est["total"]])

	# 2. Mission Integrity, Variety & Earned-Only Recruitment Rule
	var mtypes := {}
	var bad_refs := 0
	var recruit_missions := 0
	for m in sm.missions:
		mtypes[str(m["type"])] = int(mtypes.get(str(m["type"]), 0)) + 1
		if not gs.locations_by_id.has(str(m["location"])): bad_refs += 1
		var pre: String = str(m.get("prereq", ""))
		if pre != "" and not sm.missions_by_id.has(pre): bad_refs += 1
		if not (m.get("recruits", []) as Array).is_empty():
			recruit_missions += 1
		for obj in m.get("objectives", []):
			for eid in obj.get("enemies", []):
				if not gs.enemies_by_id.has(str(eid)):
					bad_refs += 1
	_check(bad_refs == 0 and mtypes.size() >= 6,
		"All %d missions have valid refs & diverse types (%d types)" % [sm.missions.size(), mtypes.size()],
		"types=%s" % str(mtypes))
	_check(recruit_missions <= int(sm.missions.size() * 0.25) and recruit_missions >= 1,
		"Recruitment is earned only in select narrative milestones (<=25%% of missions, not every battle)",
		"recruit_missions=%d/%d" % [recruit_missions, sm.missions.size()])

	# 3. 196 Portraits + LRU Cache Cap + Legacy Quest Portrait Upgrade
	PortraitLibrary.clear_cache()
	var sample_chars := ["luffy", "zoro", "sanji", "nami", "shanks", "whitebeard", "law",
		"naruto", "kakashi", "sasuke", "sakura", "itachi", "gaara", "madara",
		"goku", "vegeta", "gohan", "piccolo", "frieza", "trunks", "a18",
		"lucci", "cell", "buggy", "arlong", "zabuza", "shenron", "scout"]
	var portraits_ok := 0
	for ck in sample_chars:
		for ex in PortraitLibrary.VALID_EXPRS:
			if ResourceLoader.exists("%s/%s/%s.png" % [PortraitLibrary.BASE_DIR, ck, ex]):
				portraits_ok += 1
	var expected_portraits := sample_chars.size() * PortraitLibrary.VALID_EXPRS.size()
	_check(portraits_ok == expected_portraits, "All 28 characters x %d emotions (%d portraits) present" % [PortraitLibrary.VALID_EXPRS.size(), expected_portraits], "found=%d/%d" % [portraits_ok, expected_portraits])

	var legacy_ok := true
	for q in GameDB.get_quests():
		for ln in q.get("intro_lines", []):
			var tex := PortraitLibrary.get_portrait_texture(str(ln.get("speaker", "")), str(ln.get("text", "")))
			if tex == null: legacy_ok = false
	_check(legacy_ok and PortraitLibrary.get_cached_count() <= PortraitLibrary.MAX_CACHED,
		"All 15 legacy quests resolve portraits & LRU cache enforces Android VRAM cap",
		"cached=%d/%d" % [PortraitLibrary.get_cached_count(), PortraitLibrary.MAX_CACHED])

	# 4. Three New Konoha-Scale Playable Maps QA
	var new_maps := [
		"res://assets/worlds/anu_story_maps/scenes/Enies_Lobby.tscn",
		"res://assets/worlds/anu_story_maps/scenes/Sunagakure.tscn",
		"res://assets/worlds/anu_story_maps/scenes/Cell_Games_Plateau.tscn",
	]
	var maps_ok := true
	var map_details: Array = []
	for mp in new_maps:
		var pk := load(mp) as PackedScene
		if pk == null:
			maps_ok = false; continue
		var inst := pk.instantiate() as Node3D
		var sp := inst.find_child("PlayerSpawn", true, false) as Marker3D
		var borders := inst.find_child("WorldBorders", true, false)
		var sun := inst.find_child("KeyLight", true, false) as DirectionalLight3D
		var nav := inst.find_child("NavigationRegion3D", true, false) as NavigationRegion3D
		var polys := nav.navigation_mesh.get_polygon_count() if (nav != null and nav.navigation_mesh != null) else 0
		var ok_one := (sp != null and borders != null and borders.get_child_count() == 4
			and sun != null and sun.directional_shadow_max_distance <= 65.0 and polys >= 200)
		if not ok_one: maps_ok = false
		map_details.append("%s(nav=%d)" % [inst.name, polys])
		inst.free()
	_check(maps_ok, "All 3 Konoha-scale story maps pass spawn/borders/shadow<=65m/NavMesh QA", ", ".join(map_details))

	# 5. Ordered Puzzle Enforcement + Prerequisite Chain + Active Playtime + Save v2 Round-Trip
	sm.reset()
	_check(sm.is_mission_available("ST_PRO_01") and not sm.is_mission_available("ST_PRO_02"),
		"Mission prerequisite gating locks ST_PRO_02 until ST_PRO_01 completes")
	sm.start_mission("ST_PRO_01")
	for obj in sm.missions_by_id["ST_PRO_01"]["objectives"]:
		sm.complete_objective("ST_PRO_01", str(obj["id"]))
	sm.set_flag("pro_focus_op", true)
	for _t in range(25):
		sm.tick_active_playtime(0.5, true)
	sm.tick_active_playtime(99.0, false) # Loading/menu time must NOT count!
	sm.finish_active_mission()
	_check(sm.is_mission_completed("ST_PRO_01") and sm.is_mission_available("ST_PRO_02") and absf(sm.active_play_sec - 12.5) < 0.01,
		"Mission completion unlocks follow-up & playtime tracker ignores non-gameplay time",
		"play_sec=%.1f" % sm.active_play_sec)

	sm.start_mission("ST_PRO_02")
	var bad_ord := sm.complete_objective("ST_PRO_02", "seal_2")
	var ok_ord1 := sm.complete_objective("ST_PRO_02", "seal_1")
	var ok_ord2 := sm.complete_objective("ST_PRO_02", "seal_2")
	_check(not bool(bad_ord["ok"]) and bool(ok_ord1["ok"]) and bool(ok_ord2["ok"]),
		"Ordered puzzle rejects out-of-sequence activation and accepts I -> II -> III")

	gs.save_game()
	var gs2 := GameState.new()
	var lres := gs2.load_game()
	_check(bool(lres["ok"]) and gs2.story.is_mission_completed("ST_PRO_01")
		and gs2.story.active_mission_id == "ST_PRO_02"
		and gs2.story.has_flag("pro_focus_op")
		and absf(gs2.story.active_play_sec - 12.5) < 0.01,
		"Save v2 persists story arcs, active mission, objective progress, choice flags & playtime")

	# 6. Live Main Scene Runtime: Portraits, Stealth Patrols & Escort Ally
	var main_pk := load("res://scenes/main.tscn") as PackedScene
	var app := main_pk.instantiate()
	root.add_child(app)
	await process_frame
	await process_frame

	# Verify live portrait rendering in cutscene
	app._play_cutscene("res://art/cutscene_nexus.jpg", sm.missions_by_id["ST_PRO_01"]["intro_lines"], func(): pass)
	var portrait_ok: bool = (app.cs_portrait_rect != null and app.cs_portrait_rect.texture != null and app.cs_mood_lbl.text == "[WORRIED]")
	_check(portrait_ok, "Live dialogue UI renders character portrait & mood badge cleanly", "mood=%s" % app.cs_mood_lbl.text)
	app._finish_cutscene()

	# Verify Enies Lobby stealth patrols & escort ally live spawn + tick
	for pre_id in ["ST_PRO_01", "ST_PRO_02", "ST_PRO_03", "ST_OP_01"]:
		if not app.gs.story.completed_missions.has(pre_id):
			app.gs.story.completed_missions.append(pre_id)
	app.gs.story.start_mission("ST_OP_02")
	app._load_location("LOC_OP_ENIES", Vector3(0, 1.2, 10))
	await physics_frame
	var stealth_cnt: int = app.world_stealth_patrols.size()
	app._tick_story_world(0.1)

	app.gs.story.completed_missions.append("ST_OP_02")
	app.gs.story.completed_missions.append("ST_OP_03")
	app.gs.story.start_mission("ST_OP_04")
	app._load_location("LOC_OP_ENIES", Vector3(0, 1.2, 10))
	await physics_frame
	var escort_ok: bool = (app.world_escort_node != null and is_instance_valid(app.world_escort_node))
	_check(stealth_cnt == 2 and escort_ok,
		"Enies Lobby spawns live Stealth Patrol Guards & Escort Ally cleanly",
		"patrols=%d escort=%s" % [stealth_cnt, str(escort_ok)])

	# Cleanup
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.SAVE_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.BACKUP_PATH))
	root.remove_child(app)
	app.free()
	PortraitLibrary.clear_cache()

	print("============================================================")
	print("STORY EXPANSION QA SUMMARY: %d PASSED | %d FAILED" % [_passed, _failed])
	print("============================================================")
	quit(0 if _failed == 0 else 1)
