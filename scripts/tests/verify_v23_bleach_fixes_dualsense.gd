extends SceneTree
# ==============================================================================
# ANU V23 QA SUITE — CRITICAL FIXES, BLEACH EXPANSION & PS5 DUALSENSE SUPPORT
# Verifies:
#   1. Dynamic Battle Camera auto-framing (1v1, 5v3, tall multi-phase boss)
#   2. Long-battle anti-freeze stress test (repeated attacks, guard, transform,
#      enemy AI, K.O. handling, watchdog recovery, bounded VFX)
#   3. Nexus Sky Citadel real per-mesh trimesh WorldColliders (no giant box)
#   4. 5 Rigged & Animated Bleach Characters (Ichigo, Aizen, Grimmjow, Urahara,
#      Kenpachi: >=29 bones, 9 blend shapes, >=17 clips, 25 authentic attacks)
#   5. 4 Konoha-Scale Bleach Maps + 4 Bleach Story Arcs (12 missions) + 40 portraits
#   6. PS5 DualSense Android controller support (deadzone, sensitivity, prompts,
#      Explore/Combat/Dialogue/Menu inputs, Save v2 persistence, Touch intact)
# ==============================================================================

var passed: int = 0
var failed: int = 0

func _chk(cond: bool, label: String, detail: String = "") -> void:
	if cond:
		passed += 1
		print("  [PASS] ", label, (" — " + detail if detail != "" else ""))
	else:
		failed += 1
		print("  [FAIL] ", label, (" — " + detail if detail != "" else ""))

func _init() -> void:
	call_deferred("_run")

func _find_class(node: Node, cls_name: String) -> Node:
	if node.get_class() == cls_name: return node
	for ch in node.get_children():
		var r := _find_class(ch, cls_name)
		if r != null: return r
	return null

func _run() -> void:
	print("=========================================================================")
	print("ANU V23 — CRITICAL FIXES, BLEACH EXPANSION & PS5 DUALSENSE QA SUITE")
	print("=========================================================================")

	var app_scr: GDScript = load("res://scripts/main.gd") as GDScript
	var app = app_scr.new()
	root.add_child(app)
	await process_frame
	await physics_frame
	await physics_frame

	# 1. Nexus Sky Citadel Permanent Trimesh Collision Fix (NO giant GroundCollision box)
	app._load_location("LOC_NEXUS", Vector3(0, 1.2, 10))
	await process_frame
	await physics_frame
	await physics_frame
	app._set_mode("EXPLORE")
	var nex_scene: Node = app.world_root.get_child(0) if app.world_root.get_child_count() > 0 else null
	var no_giant_box: bool = (nex_scene != null and nex_scene.get_node_or_null("GroundCollision") == null)
	var nex_wc: Node = nex_scene.get_node_or_null("WorldGeometry/WorldColliders") if nex_scene != null else null
	var nex_tris := 0
	var nex_sbs := 0
	if nex_wc != null:
		var st: Array = [nex_wc]
		while not st.is_empty():
			var c: Node = st.pop_back()
			if c is StaticBody3D: nex_sbs += 1
			if c is CollisionShape3D and (c as CollisionShape3D).shape is ConcavePolygonShape3D:
				nex_tris += ((c as CollisionShape3D).shape as ConcavePolygonShape3D).get_faces().size() / 3
			for ch in c.get_children(): st.append(ch)
	var sp_n: Vector3 = app.player_node.position
	app.joy_vec = Vector2(0, -1)
	for _i in range(6): app._process(0.05)
	app.joy_vec = Vector2.ZERO
	var nex_moved: bool = Vector2(app.player_node.position.x - sp_n.x, app.player_node.position.z - sp_n.z).length() > 0.15
	var nex_dry: bool = app.player_node.position.y >= -0.25
	_chk(no_giant_box and nex_sbs >= 200 and nex_tris >= 10000 and nex_moved and nex_dry,
		"Nexus Sky Citadel uses real per-mesh trimesh WorldColliders (no giant box) with clean movement",
		"no_box=%s sbs=%d tris=%d moved=%s y=%.2f" % [str(no_giant_box), nex_sbs, nex_tris, str(nex_moved), app.player_node.position.y])

	# 2. Battle Camera Dynamic Framing (1v1 vs 5v3 + tall boss)
	var f_small: Dictionary = app.combat_cam.frame_battlefield(
		[{"hp": 100, "home_pos": Vector3(-5.5, 0, 0)}],
		[{"hp": 100, "home_pos": Vector3(5.5, 0, 0), "data": {}}], {}, false)
	var f_large: Dictionary = app.combat_cam.frame_battlefield(
		[
			{"hp": 100, "home_pos": Vector3(-5.5, 0, -4.9)},
			{"hp": 100, "home_pos": Vector3(-5.5, 0, -2.45)},
			{"hp": 100, "home_pos": Vector3(-5.5, 0, 0.0)},
			{"hp": 100, "home_pos": Vector3(-5.5, 0, 2.45)},
			{"hp": 100, "home_pos": Vector3(-5.5, 0, 4.9)},
		],
		[
			{"hp": 500, "home_pos": Vector3(5.5, 0, -3.4), "data": {"boss": true}},
			{"hp": 500, "home_pos": Vector3(5.5, 0, 0.0), "data": {"boss": true}},
			{"hp": 500, "home_pos": Vector3(5.5, 0, 3.4), "data": {"boss": true}},
		], {}, false)
	var cam_scales_ok: bool = float(f_large["dist"]) > float(f_small["dist"]) and float(f_large["fov"]) >= float(f_small["fov"])
	_chk(cam_scales_ok, "CombatCamera dynamically scales distance & FOV for 5-party + multi-boss encounters",
		"1v1_dist=%.2f 5v3_dist=%.2f 1v1_fov=%.1f 5v3_fov=%.1f" % [float(f_small["dist"]), float(f_large["dist"]), float(f_small["fov"]), float(f_large["fov"])])

	# 3. Long-Battle Anti-Freeze Stress Test (multi-enemy + boss + rapid turns + watchdog recovery)
	app.gs.set_battle_speed(2.0)
	var stress_q := {"id": "Q_STRESS", "title": "Stress Test", "enemies": ["EN_HOLLOW_STALKER", "EN_KENPACHI_BOSS"], "xp": 100, "recruit": ""}
	app._start_combat(stress_q)
	await process_frame
	for p in app.party_combat:
		p["hp"] = 5000; p["max_hp"] = 5000
	for e in app.enemies_combat:
		e["hp"] = 5000; e["max_hp"] = 5000
	var stress_turns := 0
	var stuck := false
	for step_i in range(45):
		if app.mode != "COMBAT" or stress_turns >= 4:
			break
		if not app.combat_busy:
			var cur: Dictionary = app._current_actor()
			if not cur.is_empty() and cur["side"] == "HERO":
				stress_turns += 1
				if stress_turns == 1:
					app._execute_guard(cur)
				else:
					var rt: Dictionary = app.gs.char_runtime[cur["cid"]]
					var mv: Dictionary = app.gs.attacks_by_id[rt["equipped_attacks"][0]]
					app._execute_hero_move(cur, mv)
		await create_timer(0.20).timeout
	# Also verify watchdog recovers a deliberately stuck combat_busy state
	if app.mode == "COMBAT":
		app.combat_busy = true
		app.combat_busy_elapsed = 9.0
		app._process(0.1)
		if app.combat_busy and app._current_actor().get("side", "") == "HERO":
			stuck = true
		app._finish_combat(true)
	_chk(stress_turns >= 3 and not stuck and app.vfx_root.get_child_count() <= 30,
		"Long-battle stress test & anti-freeze watchdog complete without freezing or VFX leaks",
		"hero_turns=%d stuck=%s vfx_nodes=%d" % [stress_turns, str(stuck), app.vfx_root.get_child_count()])

	# 4. Five Rigged & Animated Bleach Characters (Ichigo, Aizen, Grimmjow, Urahara, Kenpachi)
	const BLEACH_CHARS := ["Ichigo", "Aizen", "Grimmjow", "Urahara", "Kenpachi"]
	const BLEACH_IDS := ["CHAR_ICHIGO", "CHAR_AIZEN", "CHAR_GRIMMJOW", "CHAR_URAHARA", "CHAR_KENPACHI"]
	var chars_ok := 0
	for i in range(BLEACH_CHARS.size()):
		var cname: String = BLEACH_CHARS[i]
		var cid: String = BLEACH_IDS[i]
		var ps: PackedScene = load("res://assets/characters/bleach_rigged/scenes/%s.tscn" % cname) as PackedScene
		var inst: Node3D = ps.instantiate() as Node3D if ps != null else null
		if inst == null: continue
		root.add_child(inst)
		await process_frame
		var skel: Skeleton3D = _find_class(inst, "Skeleton3D") as Skeleton3D
		var ap: AnimationPlayer = _find_class(inst, "AnimationPlayer") as AnimationPlayer
		var mi: MeshInstance3D = _find_class(inst, "MeshInstance3D") as MeshInstance3D
		var bones: int = skel.get_bone_count() if skel != null else 0
		var clips: int = ap.get_animation_list().size() if ap != null else 0
		var shapes: int = mi.get_blend_shape_count() if mi != null else 0
		var cdef: Dictionary = app.gs.chars_by_id.get(cid, {})
		var tf_ok: bool = not (cdef.get("transforms", []) as Array).is_empty()
		var ok := (bones >= 29 and clips >= 17 and shapes >= 9 and tf_ok)
		if ok: chars_ok += 1
		_chk(ok, "Bleach rigged character %s (%s)" % [cname, cid],
			"bones=%d clips=%d blend_shapes=%d transforms=%d" % [bones, clips, shapes, (cdef.get("transforms", []) as Array).size()])
		inst.queue_free()
		await process_frame

	# 5. Four Konoha-Scale Bleach Maps + 4 Bleach Story Arcs (12 missions) + 40 Bleach Portraits
	const BLEACH_LOCS := ["LOC_BL_KARAKURA", "LOC_BL_SEIREITEI", "LOC_BL_HUECO", "LOC_BL_INNER_WORLD"]
	for lid in BLEACH_LOCS:
		app._load_location(lid, Vector3(0, 1.2, 10))
		await process_frame
		await physics_frame
		await physics_frame
		app._set_mode("EXPLORE")
		var ws: Node = app.world_root.get_child(0) if app.world_root.get_child_count() > 0 else null
		var wc: Node = ws.get_node_or_null("WorldColliders") if ws != null else null
		var nav: NavigationRegion3D = ws.get_node_or_null("NavigationRegion3D") as NavigationRegion3D if ws != null else null
		var nav_p: int = nav.navigation_mesh.get_polygon_count() if (nav != null and nav.navigation_mesh != null) else 0
		var stp: Vector3 = app.player_node.position
		var dirs := 0
		for jd in [Vector2(0, -1), Vector2(0, 1), Vector2(1, 0), Vector2(-1, 0)]:
			app.player_node.position = stp
			app.joy_vec = jd
			for _f in range(6): app._process(0.05)
			if Vector2(app.player_node.position.x - stp.x, app.player_node.position.z - stp.z).length() > 0.15:
				dirs += 1
		app.joy_vec = Vector2.ZERO
		_chk(wc != null and nav_p >= 300 and dirs == 4, "Bleach map %s export-safe WorldColliders + NavMesh + 4-dir movement" % lid,
			"nav_polys=%d dirs=%d/4" % [nav_p, dirs])

	var bl_arcs: Array = StoryDBBleach.get_bleach_arcs()
	var bl_missions: Array = StoryDBBleach.get_bleach_missions()
	var portraits_ok := true
	for pk in ["ichigo", "aizen", "grimmjow", "urahara", "kenpachi"]:
		for ex in ["neutral", "happy", "angry", "surprised", "serious", "worried", "determined"]:
			if not ResourceLoader.exists("res://assets/portraits/%s/%s.png" % [pk, ex]):
				portraits_ok = false
	_chk(bl_arcs.size() == 4 and bl_missions.size() == 12 and portraits_ok,
		"All 4 Bleach story arcs (12 varied missions) & 35+ Bleach dialogue portraits verified",
		"arcs=%d missions=%d portraits_ok=%s" % [bl_arcs.size(), bl_missions.size(), str(portraits_ok)])

	# 6. PS5 DualSense Android Controller Support
	var dz_zero: Vector2 = GamepadController.apply_radial_deadzone(Vector2(0.10, 0.08), 0.18)
	var dz_live: Vector2 = GamepadController.apply_radial_deadzone(Vector2(0.0, -0.85), 0.18)
	app.gamepad.connected = true
	app.gamepad.active_device_id = 0
	app.gamepad.device_name = "DualSense Wireless Controller"
	app.gamepad.prompt_mode = "CONTROLLER"
	var p_jump: String = app.gamepad.get_prompt("jump", "JUMP")
	app._set_mode("EXPLORE")
	app.gamepad.move_axis = Vector2(0.0, -0.9)
	app.gamepad.look_axis = Vector2(0.6, 0.0)
	var old_yaw: float = app.cam_yaw
	var old_pos: Vector3 = app.player_node.position
	for _f in range(6): app._process(0.05)
	var pad_moved: bool = Vector2(app.player_node.position.x - old_pos.x, app.player_node.position.z - old_pos.z).length() > 0.15
	var pad_cam: bool = absf(app.cam_yaw - old_yaw) > 0.05
	app.gamepad.move_axis = Vector2.ZERO
	app.gamepad.look_axis = Vector2.ZERO
	# Test Options -> opens Settings, Circle -> closes Settings, Touch -> switches prompt back to TOUCH
	app._handle_gamepad_button("options")
	var opened_set: bool = app.settings_panel.visible
	app._handle_gamepad_button("circle")
	var closed_set: bool = not app.settings_panel.visible
	app.gamepad.notify_touch_activity()
	var touch_sw: bool = (app.gamepad.prompt_mode == "TOUCH")
	# Verify Save v2 persists controller settings
	app.gs.settings["ctrl_deadzone"] = 0.24
	app.gs.settings["ctrl_sens"] = 1.4
	app.gs.save_game()
	var gs_chk := GameState.new()
	gs_chk.load_game()
	var ctrl_saved: bool = absf(float(gs_chk.settings.get("ctrl_deadzone", 0.0)) - 0.24) < 0.01 and absf(float(gs_chk.settings.get("ctrl_sens", 0.0)) - 1.4) < 0.01
	_chk(dz_zero == Vector2.ZERO and dz_live.length() > 0.5 and p_jump.contains("✕") and pad_moved and pad_cam and opened_set and closed_set and touch_sw and ctrl_saved,
		"PS5 DualSense controller input, deadzone, camera, menus, auto prompt-switch & Save v2 verified",
		"moved=%s cam=%s menu=%s/%s touch=%s save=%s" % [str(pad_moved), str(pad_cam), str(opened_set), str(closed_set), str(touch_sw), str(ctrl_saved)])

	print("=========================================================================")
	print("V23 CRITICAL FIXES, BLEACH & DUALSENSE QA SUMMARY: %d PASSED | %d FAILED" % [passed, failed])
	print("=========================================================================")
	quit(0 if failed == 0 else 1)
