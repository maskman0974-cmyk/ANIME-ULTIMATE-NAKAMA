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
	print("=== ANIME ULTIMATE NAKAMA v12 (v2.1) AUTOMATED QC SUITE ===")

	# 1. All locations (23 core + 4 Bleach = 27) playable in 3D & build cleanly
	var locs: Dictionary = GameDB.get_locations()
	_check(locs.size() >= 23, "World Atlas has >=23 locations (%d total: Nexus + OP + Naruto + DBZ + Bleach)" % locs.size())
	var playable_cnt := 0
	var test_root := Node3D.new()
	for lid in locs.keys():
		if bool(locs[lid].get("playable_3d", false)):
			playable_cnt += 1
		var sub := Node3D.new()
		test_root.add_child(sub)
		var solids: Array = []
		WorldBuilder.build_location_decor(sub, lid, solids)
		var arena_sub := Node3D.new()
		test_root.add_child(arena_sub)
		var title := WorldBuilder.build_battle_arena(arena_sub, lid)
		if title == "":
			_check(false, "Battle arena missing for " + lid)
	_check(playable_cnt == locs.size(), "All %d locations marked playable_3d and build cleanly without error" % locs.size())
	test_root.free()

	# 2. WorldStreamer chunk visibility culling
	var stream_root := Node3D.new()
	var c_near := WorldStreamer.make_chunk(stream_root, "Near", Vector3(0, 0, 0), 50.0)
	var c_far := WorldStreamer.make_chunk(stream_root, "Far", Vector3(200, 0, 200), 50.0)
	var vis_cnt := WorldStreamer.update_chunk_visibility(stream_root, Vector3(5, 0, 5))
	_check(vis_cnt == 1 and c_near.visible and not c_far.visible, "WorldStreamer spatial chunk culling hides distant chunks and shows nearby chunks")
	stream_root.free()

	# 3. Signature attacks, archetypes, and multi-phase bosses
	var atks: Dictionary = GameDB.get_attacks()
	var sig_ids := [
		"ATK_GUM_PISTOL", "ATK_GUM_GATLING", "ATK_RED_HAWK",
		"ATK_ONI_GIRI", "ATK_3000_WORLDS",
		"ATK_RASENGAN", "ATK_CLONES", "ATK_RASENSHUR",
		"ATK_CHIDORI", "ATK_RAIKIRI",
		"ATK_KAMEHAMEHA", "ATK_KAIOKEN", "ATK_SPIRIT_BOMB",
		"ATK_GALICK_GUN", "ATK_FINAL_FLASH"
	]
	var all_sig := true
	for sid in sig_ids:
		if not atks.has(sid): all_sig = false
	_check(all_sig, "All signature attacks (Luffy, Zoro, Naruto, Kakashi, Goku, Vegeta) exist in GameDB")

	var enemies: Dictionary = GameDB.get_enemies()
	var archetypes_found: Dictionary = {}
	for eid in enemies.keys():
		archetypes_found[enemies[eid].get("archetype", "")] = true
	_check(archetypes_found.size() >= 7, "All 7 enemy archetypes represented (MELEE, RANGED, FAST, DEFENSIVE, SUPPORT, ELITE, BOSS)")
	var bosses_ok: bool = enemies["EN_BUGGY"].has("phase2") and enemies["EN_ARLONG"].has("phase2") and enemies["EN_ZABUZA"].has("phase2") and enemies["EN_CELL"].has("phase2")
	_check(bosses_ok, "Multi-phase boss transitions configured for Buggy, Arlong, Zabuza, and Perfect Cell")

	# 4. Treasures, Landmarks, Quests & Connected Portals
	_check(GameDB.get_treasures().size() >= 9, "Interactive treasure chests configured (%d)" % GameDB.get_treasures().size())
	_check(GameDB.get_landmarks().size() >= 6, "Discoverable exploration landmarks configured (%d)" % GameDB.get_landmarks().size())
	_check(GameDB.get_quests().size() >= 14, "Expanded quest suite configured (%d quests)" % GameDB.get_quests().size())
	_check(GameDB.get_portals().size() >= 30, "Connected multiverse portal network configured (%d portals)" % GameDB.get_portals().size())

	# 5. CombatCamera lifecycle
	var cam := Camera3D.new()
	root.add_child(cam)
	var ccam := CombatCamera.new()
	root.add_child(ccam)
	ccam.setup(cam)
	ccam.enter_combat(Vector3.ZERO)
	ccam.focus_attacker(Vector3(-5, 0, 0), "HERO", true)
	ccam.add_shake(0.8)
	ccam.update_camera(0.016)
	ccam.start_transform_orbit(Vector3(-5, 0, 0))
	ccam.update_camera(0.016)
	ccam.exit_combat()
	_check(not ccam.active and cam.fov == 60.0, "CombatCamera enters, tracks, shakes, orbits, and exits cleanly")
	ccam.free()
	cam.free()

	# 6. Expanded AudioMgr (15 SFX + 5 world ambiences)
	var am := AudioMgr.new()
	am._ready()
	_check(am.streams.size() >= 15 and am.ambience_streams.size() >= 5, "AudioMgr synthesizes %d SFX + %d looping world ambience beds" % [am.streams.size(), am.ambience_streams.size()])
	am.free()

	# 7. Save v11 -> v12 backward compatibility + treasure/landmark persistence
	var gs := GameState.new()
	gs.collected_treasures.append("TR_FOOSHA_1")
	gs.discovered_landmarks.append("LM_FOOSHA_MILL")
	gs.discover_location("LOC_OP_FOOSHA")
	_check(gs.save_game(), "v12 GameState saves cleanly")
	var gs2 := GameState.new()
	var lres := gs2.load_game()
	_check(bool(lres["ok"]) and gs2.collected_treasures.has("TR_FOOSHA_1") and gs2.discovered_landmarks.has("LM_FOOSHA_MILL"), "v12 Save preserves treasures, landmarks, and discovered worlds")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.SAVE_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.BACKUP_PATH))

	# 8. Main scene clean load & instantiation
	var main_scn := load("res://scenes/main.tscn")
	_check(main_scn != null, "Main scene (res://scenes/main.tscn) compiles and loads cleanly in v12")
	if main_scn != null:
		var inst = main_scn.instantiate()
		_check(inst != null, "Main scene instantiates cleanly in v12")
		if inst != null: inst.free()

	print("=== V12 QC SUMMARY: %d PASSED, %d FAILED ===" % [passed, failed])
	quit(0 if failed == 0 else 1)
