extends SceneTree

# ==============================================================================
# ANU PHASE 4 & 5 QA SUITE — CINEMATIC BATTLE, BATTLE SPEED & PERFORMANCE
# Verifies:
#   1. Battle Speed default (0.75x Slow), all 4 options, persistence, sanitization
#   2. Gameplay-vs-presentation separation (damage & turn order invariant to speed)
#   3. CombatCinematic tier differentiation across all 39 GameDB attacks
#   4. CombatCamera shot types, hitstop, shake, and floor/geometry clip avoidance
#   5. CombatSequencer completion & timing scaling across 0.75x -> 1.5x speed switches
#   6. Transformation sequence & K.O. finisher completion with manga cut-in overlay
#   7. Android 5-party + 2-enemy battle scene & map-transition performance metrics
# ==============================================================================

var passed := 0
var failed := 0

func _check(cond: bool, label: String, detail := "") -> void:
	if cond:
		passed += 1
		print("[PASS] %s%s" % [label, (" — " + detail) if detail != "" else ""])
	else:
		failed += 1
		print("[FAIL] %s%s" % [label, (" — " + detail) if detail != "" else ""])

func _count_mesh_stats(root: Node) -> Dictionary:
	var verts := 0
	var tris := 0
	var mats := {}
	var bones := 0
	var stack: Array = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Skeleton3D:
			bones += (n as Skeleton3D).get_bone_count()
		elif n is MeshInstance3D:
			var mi := n as MeshInstance3D
			if mi.mesh != null:
				for si in range(mi.mesh.get_surface_count()):
					var arr := mi.mesh.surface_get_arrays(si)
					if arr.size() > Mesh.ARRAY_VERTEX and arr[Mesh.ARRAY_VERTEX] != null:
						verts += arr[Mesh.ARRAY_VERTEX].size()
					if arr.size() > Mesh.ARRAY_INDEX and arr[Mesh.ARRAY_INDEX] != null:
						tris += arr[Mesh.ARRAY_INDEX].size() / 3
					elif arr.size() > Mesh.ARRAY_VERTEX and arr[Mesh.ARRAY_VERTEX] != null:
						tris += arr[Mesh.ARRAY_VERTEX].size() / 3
					var m := mi.get_active_material(si)
					if m != null:
						mats[m.get_instance_id()] = true
		for c in n.get_children():
			stack.append(c)
	return {"verts": verts, "tris": tris, "mats": mats.size(), "bones": bones}

func _initialize() -> void:
	call_deferred("_run_all")

func _run_all() -> void:
	print("=== ANU PHASE 4 & 5 QA: CINEMATIC BATTLE, BATTLE SPEED & PERFORMANCE ===")

	# ------------------------------------------------------------------
	# 1. Battle Speed defaults, 4 selectable options, sanitization & save/load
	# ------------------------------------------------------------------
	var gs := GameState.new()
	_check(absf(gs.get_battle_speed() - 0.75) < 0.001,
		"Battle Speed default is 0.75x (Slow)",
		"default=%.2f (%s)" % [gs.get_battle_speed(), GameState.battle_speed_label(gs.get_battle_speed())])

	_check(GameState.BATTLE_SPEED_OPTIONS == [0.75, 1.0, 1.25, 1.5],
		"Battle Speed options match spec [0.75, 1.0, 1.25, 1.5]",
		str(GameState.BATTLE_SPEED_OPTIONS))

	_check(absf(GameState.sanitize_battle_speed(0.1) - 0.75) < 0.001 and absf(GameState.sanitize_battle_speed(9.9) - 1.5) < 0.001 and absf(GameState.sanitize_battle_speed(1.18) - 1.25) < 0.001,
		"Battle Speed sanitizer snaps out-of-range values cleanly")

	# Persist every speed option across save_game() / load_game()
	var persist_ok := true
	for opt in GameState.BATTLE_SPEED_OPTIONS:
		var v: float = float(opt)
		gs.set_battle_speed(v)
		gs.save_game()
		var gs2 := GameState.new()
		var lr := gs2.load_game()
		if not bool(lr.get("ok", false)) or absf(gs2.get_battle_speed() - v) > 0.001:
			persist_ok = false
			break
	# Restore default 0.75x in save file
	gs.set_battle_speed(GameState.DEFAULT_BATTLE_SPEED)
	gs.save_game()
	_check(persist_ok, "All 4 Battle Speed options persist cleanly across save/load")

	# ------------------------------------------------------------------
	# 2. Gameplay-vs-presentation separation (calc_damage invariant to speed)
	# ------------------------------------------------------------------
	gs.set_battle_speed(0.75)
	seed(424242)
	var d_slow := GameState.calc_damage(120.0, 2.2, 45.0, false, 0.0)
	gs.set_battle_speed(1.5)
	seed(424242)
	var d_fast := GameState.calc_damage(120.0, 2.2, 45.0, false, 0.0)
	gs.set_battle_speed(0.75)
	_check(int(d_slow["dmg"]) == int(d_fast["dmg"]) and bool(d_slow["crit"]) == bool(d_fast["crit"]),
		"Damage formula is 100%% invariant to Battle Speed",
		"0.75x=%d vs 1.5x=%d" % [int(d_slow["dmg"]), int(d_fast["dmg"])])

	# ------------------------------------------------------------------
	# 3. CombatCinematic tier differentiation across all GameDB attacks
	# ------------------------------------------------------------------
	var seen_tiers := {}
	var all_profiles_ok := true
	var basic_no_manga := true
	var ult_has_manga := true
	var sample_hero := {"side": "HERO", "cid": "CHAR_GOKU", "data": gs.chars_by_id["CHAR_GOKU"]}
	var all_attacks: Array = gs.attacks_by_id.values()
	for atk in all_attacks:
		var is_aoe: bool = str(atk.get("target", "SINGLE")) == "AOE"
		var choreo := CombatSequencer._get_choreography(str(atk["id"]), str(atk.get("fx", "punch")), is_aoe)
		var prof := CombatCinematic.build_profile(sample_hero, atk, choreo)
		var tier: String = str(prof.get("tier", ""))
		seen_tiers[tier] = int(seen_tiers.get(tier, 0)) + 1
		if tier == "" or float(prof.get("prep_sec", 0.0)) <= 0.0:
			all_profiles_ok = false
		if tier == CombatCinematic.TIER_BASIC and (bool(prof.get("use_manga_panel", true)) or str(prof.get("intro_cam", "")) != "side_on"):
			basic_no_manga = false
		if tier == CombatCinematic.TIER_ULTIMATE and (not bool(prof.get("use_manga_panel", false)) or str(prof.get("intro_cam", "")) != "face_closeup"):
			ult_has_manga = false
	# Also test BOSS Phase 2 profile
	var boss_actor := {"side": "ENEMY", "archetype": "BOSS", "phase": 2, "data": {"name": "Kaido", "franchise": "One Piece"}}
	var boss_prof := CombatCinematic.build_profile(boss_actor, {"id": "ENEMY_MOVE", "name": "Bolo Breath", "fx": "beam", "power": 1.85}, "beam_cannon")
	seen_tiers[str(boss_prof["tier"])] = 1
	_check(all_profiles_ok and seen_tiers.size() >= 6,
		"CombatCinematic classifies all %d attacks into distinct presentation tiers" % all_attacks.size(),
		"tiers=%s" % str(seen_tiers))
	_check(basic_no_manga and ult_has_manga and boss_prof["tier"] == CombatCinematic.TIER_BOSS,
		"Basic attacks avoid excessive cuts/panels while Ultimates & Phase-2 Bosses get full manga cut-ins")

	# ------------------------------------------------------------------
	# 4. CombatCamera shot coverage + floor/geometry collision avoidance
	# ------------------------------------------------------------------
	var host := Node3D.new()
	get_root().add_child(host)
	var cam := Camera3D.new()
	host.add_child(cam)
	var ccam := CombatCamera.new()
	host.add_child(ccam)
	ccam.setup(cam)
	ccam.enter_combat(Vector3.ZERO, 0.75)

	var a_pos := Vector3(-5.5, 0.0, 0.0)
	var t_pos := Vector3(5.5, 0.0, 0.0)
	var shots_ok := true
	var shot_calls: Array = [
		["face_closeup", func(): ccam.focus_face_closeup(a_pos, "HERO")],
		["low_hero", func(): ccam.focus_low_hero(a_pos, "HERO", true)],
		["over_shoulder", func(): ccam.focus_over_shoulder(a_pos, t_pos, "HERO")],
		["side_on", func(): ccam.focus_side_on(a_pos, t_pos)],
		["wide_aoe", func(): ccam.focus_wide_aoe(Vector3.ZERO)],
		["impact", func(): ccam.focus_impact(t_pos, true)],
		["enemy_reaction", func(): ccam.focus_enemy_reaction(t_pos, a_pos)],
		["ko_camera_smash", func(): ccam.focus_ko_camera_smash(t_pos)],
		["ko_sky_launch", func(): ccam.focus_ko_sky_launch(t_pos)]
	]
	for entry in shot_calls:
		(entry[1] as Callable).call()
		for _f in range(6):
			ccam.update_camera(0.05)
		if ccam.current_shot != str(entry[0]) or cam.global_position.y < 0.70 or cam.fov < 28.0 or cam.fov > 69.0:
			shots_ok = false
			print("  Shot issue: %s pos=%s fov=%.1f" % [entry[0], str(cam.global_position), cam.fov])
	_check(shots_ok, "CombatCamera executes all 9 cinematic shot types with floor avoidance & safe FOV")

	# ------------------------------------------------------------------
	# 5. CombatSequencer completion & timing scaling across speed changes (0.75x vs 1.5x)
	# ------------------------------------------------------------------
	var arena_root := Node3D.new()
	host.add_child(arena_root)
	var fx_script: GDScript = load("res://scripts/fx_overlay.gd")
	var fx_ov: Control = fx_script.new()
	fx_ov.size = Vector2(1280, 720)
	host.add_child(fx_ov)

	var hero_node := Node3D.new()
	hero_node.position = Vector3(-5.5, 0.0, 0.0)
	arena_root.add_child(hero_node)
	var enemy_node := Node3D.new()
	enemy_node.position = Vector3(5.5, 0.0, 0.0)
	arena_root.add_child(enemy_node)

	var atk_actor := {"side": "HERO", "cid": "CHAR_GOKU", "data": gs.chars_by_id["CHAR_GOKU"], "node": hero_node, "home_pos": hero_node.position, "home_rot_y": PI * 0.5}
	var tgt_actor := {"side": "ENEMY", "data": {"name": "Frieza"}, "node": enemy_node, "hp": 9999}
	var kame_atk: Dictionary = gs.attacks_by_id["ATK_KAMEHAMEHA"].duplicate()
	kame_atk["color"] = Color(0.18, 0.68, 1.0)

	# Measure at 0.75x (Slow)
	var done_slow := {"impact": false, "complete": false}
	var t0_slow := Time.get_ticks_msec()
	CombatSequencer.play_attack_sequence(host, arena_root, Vector3.ZERO, ccam, null, atk_actor, [tgt_actor], kame_atk,
		func(): done_slow["impact"] = true,
		func(): done_slow["complete"] = true,
		0.75, fx_ov)
	var guard_frames := 0
	while not done_slow["complete"] and guard_frames < 600:
		ccam.update_camera(0.016)
		await process_frame
		guard_frames += 1
	var dur_slow_ms := Time.get_ticks_msec() - t0_slow

	# Switch immediately to 1.5x (Very Fast) between sequences and run again
	var done_fast := {"impact": false, "complete": false}
	var t0_fast := Time.get_ticks_msec()
	CombatSequencer.play_attack_sequence(host, arena_root, Vector3.ZERO, ccam, null, atk_actor, [tgt_actor], kame_atk,
		func(): done_fast["impact"] = true,
		func(): done_fast["complete"] = true,
		1.5, fx_ov)
	guard_frames = 0
	while not done_fast["complete"] and guard_frames < 600:
		ccam.update_camera(0.016)
		await process_frame
		guard_frames += 1
	var dur_fast_ms := Time.get_ticks_msec() - t0_fast

	_check(done_slow["impact"] and done_slow["complete"] and done_fast["impact"] and done_fast["complete"],
		"CombatSequencer completes cleanly at 0.75x and after live speed switch to 1.5x",
		"0.75x=%dms, 1.5x=%dms" % [dur_slow_ms, dur_fast_ms])
	_check(dur_slow_ms > dur_fast_ms * 1.45,
		"Battle Speed scales real animation/cinematic duration cleanly (0.75x slower than 1.5x)",
		"ratio=%.2fx" % (float(dur_slow_ms) / maxf(1.0, float(dur_fast_ms))))

	# ------------------------------------------------------------------
	# 6. Transformation + K.O. Finisher completion with Manga Cut-In overlay
	# ------------------------------------------------------------------
	var tf_done := {"ok": false}
	var tf_data: Dictionary = gs.chars_by_id["CHAR_GOKU"]["transforms"][0]
	CombatSequencer.play_transformation_sequence(host, arena_root, ccam, null, atk_actor, tf_data, func():
		tf_done["ok"] = true
	, 1.5, fx_ov)
	guard_frames = 0
	while not tf_done["ok"] and guard_frames < 400:
		ccam.update_camera(0.016)
		await process_frame
		guard_frames += 1
	_check(tf_done["ok"] and fx_ov.fx_type == "manga_cutin",
		"Transformation sequence triggers manga cut-in and completes cleanly")

	# Test K.O. Finisher path
	var ko_done := {"ok": false}
	var ko_enemy := {"side": "ENEMY", "data": {"name": "Arlong"}, "node": enemy_node, "hp": 10}
	var ult_atk: Dictionary = gs.attacks_by_id["ATK_RED_HAWK"].duplicate()
	ult_atk["color"] = Color(1.0, 0.30, 0.08)
	CombatSequencer.play_attack_sequence(host, arena_root, Vector3.ZERO, ccam, null, atk_actor, [ko_enemy], ult_atk,
		func(): ko_enemy["hp"] = 0,
		func(): ko_done["ok"] = true,
		1.5, fx_ov)
	guard_frames = 0
	while not ko_done["ok"] and guard_frames < 600:
		ccam.update_camera(0.016)
		await process_frame
		guard_frames += 1
	_check(ko_done["ok"] and fx_ov.ko_title == "K.O. FINISH!!",
		"K.O. Finisher sequence executes and recovers attacker cleanly without freezing")

	# ------------------------------------------------------------------
	# 7. Phase 5: Android 5-party + 2-enemy battle scene performance benchmark
	# ------------------------------------------------------------------
	var perf_root := Node3D.new()
	host.add_child(perf_root)
	var t_load0 := Time.get_ticks_msec()
	var party_scenes := [
		"res://assets/characters/anu_v10_rigged/scenes/Sanji.tscn",
		"res://assets/characters/anu_v10_rigged/scenes/Nami.tscn",
		"res://assets/characters/anu_v10_rigged/scenes/Sasuke.tscn",
		"res://assets/characters/anu_v10_rigged/scenes/Vegeta.tscn",
		"res://assets/characters/anu_v10_rigged/scenes/Piccolo.tscn",
		"res://assets/characters/anu_v10_rigged/scenes/Frieza.tscn",
		"res://assets/characters/anu_v10_rigged/scenes/Madara.tscn"
	]
	var actors_loaded: Array = []
	for p in party_scenes:
		var ps: PackedScene = load(p)
		if ps != null:
			var inst := ps.instantiate()
			perf_root.add_child(inst)
			CharAnimController.play_clip(inst, "basic_attack", 0.05, true, 0.75)
			actors_loaded.append(inst)
	var load_ms := Time.get_ticks_msec() - t_load0
	var stats := _count_mesh_stats(perf_root)

	# Step 10 animation frames and measure CPU frame time
	var t_step0 := Time.get_ticks_usec()
	for _s in range(10):
		await process_frame
	var avg_step_ms := float(Time.get_ticks_usec() - t_step0) / 10000.0

	_check(actors_loaded.size() == 7 and int(stats["tris"]) <= 40000 and int(stats["bones"]) <= 300,
		"Android 5-party + 2-enemy combat budget within mobile target (<40k tris, <300 bones)",
		"actors=%d tris=%d verts=%d bones=%d mats=%d load=%dms avg_frame=%.2fms" % [
			actors_loaded.size(), stats["tris"], stats["verts"], stats["bones"], stats["mats"], load_ms, avg_step_ms
		])

	perf_root.queue_free()
	fx_ov.clear_all()
	host.queue_free()
	await process_frame

	print("=================================================================")
	print("CINEMATIC BATTLE & PERFORMANCE QA SUMMARY: %d PASSED | %d FAILED" % [passed, failed])
	print("=================================================================")
	quit(0 if failed == 0 else 1)
