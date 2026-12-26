extends SceneTree

# ==============================================================================
# ANU PHASE 1 QA SUITE — NEW GAME SPAWN, ITEM PICKUP MOVEMENT RECOVERY,
# KONOHA BIDIRECTIONAL STAIRS, BARATIE BOARDING & ALL 23 MAPS NAVIGATION
# ==============================================================================
var passed := 0
var failed := 0

func _check(cond: bool, label: String, detail := "") -> void:
	if cond:
		passed += 1
		print("  [PASS] " + label + ("" if detail == "" else " — " + detail))
	else:
		failed += 1
		print("  [FAIL] " + label + ("" if detail == "" else " — " + detail))

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	print("============================================================")
	print("ANU GAMEPLAY REPAIR QA SUITE (SPAWN, PICKUPS & 23 MAPS)")
	print("============================================================")

	var main_scene := load("res://scenes/main.tscn") as PackedScene
	var app := main_scene.instantiate() as Node3D
	get_root().add_child(app)
	await physics_frame
	await physics_frame

	# ------------------------------------------------------------------
	# 1. NEW GAME INITIAL SPAWN & REPEATED NEW GAME / LOAD SAVE
	# ------------------------------------------------------------------
	print("\n--- 1. New Game Initial Spawn & Initialization Order ---")
	app._start_new_game()
	await physics_frame
	_check(app.mode == "CUTSCENE", "New Game enters intro cutscene cleanly")
	app._finish_cutscene()
	await physics_frame
	await physics_frame

	var p0: Vector3 = app.player_node.position if app.player_node else Vector3.ZERO
	var pr0: Dictionary = app._probe_ground(p0, p0.y)
	var cam_dist_to_p0: float = app.cam.position.distance_to(p0)
	_check(
		app.mode == "EXPLORE" and app.explore_hud.visible and app.player_node != null and pr0["ok"] and cam_dist_to_p0 < 20.0,
		"New Game first playable frame ready",
		"mode=%s hud=%s pos=%s ground=%s cam_dist=%.1f" % [app.mode, str(app.explore_hud.visible), str(p0), str(pr0["ok"]), cam_dist_to_p0]
	)

	# Simulate movement immediately after New Game
	var before_mv: Vector3 = app.player_node.position
	app.joy_vec = Vector2(0.0, -1.0)
	for _i in range(12):
		app._process(0.05)
	app.joy_vec = Vector2.ZERO
	var moved_dist := before_mv.distance_to(app.player_node.position)
	_check(moved_dist > 1.0, "Player walks immediately after New Game spawn", "moved=%.2fm" % moved_dist)

	# Repeated New Game + Save/Load cycle
	app._start_new_game()
	app._finish_cutscene()
	await physics_frame
	var saved_ok: bool = app.gs.save_game()
	app._enter_explore(app.gs.current_location, app.gs.player_pos)
	await physics_frame
	_check(
		saved_ok and app.mode == "EXPLORE" and app.explore_hud.visible and app.player_node != null,
		"Repeated New Game + Continue save/load stays responsive",
		"mode=%s pos=%s" % [app.mode, str(app.player_node.position)]
	)

	# ------------------------------------------------------------------
	# 2. ITEM COLLECTION & INTERACTION MOVEMENT RECOVERY
	# ------------------------------------------------------------------
	print("\n--- 2. Item Pickup & Interaction Movement Recovery ---")
	_check(
		app.banner_panel.mouse_filter == Control.MOUSE_FILTER_IGNORE and app.banner_lbl.mouse_filter == Control.MOUSE_FILTER_IGNORE,
		"Banner HUD ignores pointer events (never swallows touch release)"
	)

	# 2a. Dragon Ball pickup (DB_1 in Nexus)
	var db_before: int = app.gs.collected_dbs.size()
	var db_pos: Vector3 = app.world_dbs[0]["node"].position
	app.player_node.position = db_pos + Vector3(0.5, 0.0, 0.0)
	app._process(0.05)
	await physics_frame
	await physics_frame
	var db_collected: bool = (app.gs.collected_dbs.size() == db_before + 1)
	var pos_after_db: Vector3 = app.player_node.position
	app.joy_vec = Vector2(1.0, 0.0)
	for _i in range(10):
		app._process(0.05)
	app.joy_vec = Vector2.ZERO
	var move_after_db := pos_after_db.distance_to(app.player_node.position)
	_check(
		db_collected and app.mode == "EXPLORE" and not app._interaction_busy and move_after_db > 1.0,
		"Collecting Dragon Ball restores immediate movement (post queue_free)",
		"collected=%s mode=%s moved=%.2fm" % [str(db_collected), app.mode, move_after_db]
	)

	# 2b. Treasure chest pickup (ordinary item)
	var tr_before: int = app.gs.collected_treasures.size()
	var tr_pos: Vector3 = app.world_treasures[0]["node"].position
	app.player_node.position = tr_pos + Vector3(0.4, 0.0, 0.0)
	app._process(0.05)
	await physics_frame
	await physics_frame
	var tr_collected: bool = (app.gs.collected_treasures.size() == tr_before + 1)
	var pos_after_tr: Vector3 = app.player_node.position
	app.joy_vec = Vector2(-1.0, 0.0)
	for _i in range(10):
		app._process(0.05)
	app.joy_vec = Vector2.ZERO
	var move_after_tr := pos_after_tr.distance_to(app.player_node.position)
	_check(
		tr_collected and app.mode == "EXPLORE" and not app._interaction_busy and move_after_tr > 1.0,
		"Collecting Treasure Chest restores immediate movement (post queue_free)",
		"collected=%s moved=%.2fm" % [str(tr_collected), move_after_tr]
	)

	# 2c. Landmark interaction + Minigame start & cancel recovery
	app.player_node.position = Vector3(-8.0, 0.85, 8.0)
	app._process(0.05)
	app._start_minigame("MINIGAME_QUIZ")
	app.cancel_active_interaction()
	await physics_frame
	var pos_after_cancel: Vector3 = app.player_node.position
	app.joy_vec = Vector2(1.0, 0.0)
	for _i in range(10):
		app._process(0.05)
	app.joy_vec = Vector2.ZERO
	var move_after_cancel := pos_after_cancel.distance_to(app.player_node.position)
	_check(
		app.mode == "EXPLORE" and not app.minigame_panel.visible and move_after_cancel > 1.0,
		"Cancelling/interrupting interaction restores movement",
		"mode=%s moved=%.2fm" % [app.mode, move_after_cancel]
	)

	# 2d. Touch release during modal + repeated pickup simulation
	var ev_down := InputEventScreenTouch.new()
	ev_down.index = 0; ev_down.pressed = true; ev_down.position = Vector2(120, 400)
	app._input(ev_down)
	app.settings_panel.visible = true
	var ev_up := InputEventScreenTouch.new()
	ev_up.index = 0; ev_up.pressed = false; ev_up.position = Vector2(120, 400)
	app._input(ev_up)
	app.settings_panel.visible = false
	_check(app.joy_touch_id == -1 and app.joy_vec == Vector2.ZERO, "Touch release during open modal unlocks joy_touch_id")

	# ------------------------------------------------------------------
	# 3. KONOHA BIDIRECTIONAL STAIR TRAVERSAL
	# ------------------------------------------------------------------
	print("\n--- 3. Konoha Bidirectional Stair Traversal ---")
	app._load_location("LOC_NAR_KONOHA", Vector3(0, 1.2, 10))
	await physics_frame
	await physics_frame
	var kon_down_ok := true
	var cur := Vector3(-10.0, 0.77, 9.5)
	for step_i in range(1, 30):
		var nxt := Vector3(-10.0, cur.y, 9.5 + float(step_i) * 0.45)
		var r: Dictionary = app._can_step_to(cur, nxt)
		if not r["ok"]:
			kon_down_ok = false
			print("    Konoha DOWN blocked at z=%.2f curY=%.2f" % [nxt.z, cur.y])
			break
		cur = Vector3(nxt.x, float(r["y"]), nxt.z)
	var bottom_y := cur.y
	var kon_up_ok := true
	for step_i in range(1, 30):
		var nxt := Vector3(-10.0, cur.y, cur.z - 0.45)
		var r: Dictionary = app._can_step_to(cur, nxt)
		if not r["ok"]:
			kon_up_ok = false
			print("    Konoha UP blocked at z=%.2f curY=%.2f" % [nxt.z, cur.y])
			break
		cur = Vector3(nxt.x, float(r["y"]), nxt.z)
	_check(
		kon_down_ok and kon_up_ok and bottom_y < 0.0 and cur.y > 0.5,
		"Konoha central stairs traversable in both directions",
		"down=%s up=%s bottomY=%.2f topY=%.2f" % [str(kon_down_ok), str(kon_up_ok), bottom_y, cur.y]
	)

	# ------------------------------------------------------------------
	# 4. BARATIE DRY SPAWN & SHIP BOARDING ACCESS
	# ------------------------------------------------------------------
	print("\n--- 4. Baratie Spawn & Ship Boarding ---")
	app._load_location("LOC_OP_BARATIE", Vector3(0, 1.2, 10))
	await physics_frame
	await physics_frame
	var bspawn: Vector3 = app.player_node.position
	var sea_probe: Dictionary = app._probe_ground(Vector3(16.0, 0.5, 16.0), 0.5)
	_check(
		bspawn.y > 1.0 and bspawn.y > app.world_water_y and not sea_probe["ok"],
		"Baratie spawns dry on Boarding Pier while surrounding ocean is unwalkable",
		"spawn=%s water_y=%.2f sea_walkable=%s" % [str(bspawn), app.world_water_y, str(sea_probe["ok"])]
	)

	# Walk straight from Boarding Pier (z=14.8) up gangplank & deck bridge onto Main Dining Deck (z=4.0), traverse deck laterally, and walk back!
	var bcur := bspawn
	var board_up_ok := true
	var peak_y := bcur.y
	for step_i in range(1, 28):
		var nxt := Vector3(0.0, bcur.y, bspawn.z - float(step_i) * 0.40)
		var r: Dictionary = app._can_step_to(bcur, nxt)
		if not r["ok"]:
			board_up_ok = false
			print("    Baratie boarding blocked at z=%.2f curY=%.2f" % [nxt.z, bcur.y])
			break
		bcur = Vector3(nxt.x, float(r["y"]), nxt.z)
		peak_y = maxf(peak_y, bcur.y)
	var deck_y := bcur.y
	# Walk laterally across the ship's dining deck (x=0 -> x=6 -> x=0)
	var deck_walk_ok := true
	for sx in range(1, 16):
		var nxt := Vector3(float(sx) * 0.40, bcur.y, bcur.z)
		var r: Dictionary = app._can_step_to(bcur, nxt)
		if not r["ok"]: deck_walk_ok = false; break
		bcur = Vector3(nxt.x, float(r["y"]), nxt.z)
	for sx in range(1, 16):
		var nxt := Vector3(bcur.x - 0.40, bcur.y, bcur.z)
		var r: Dictionary = app._can_step_to(bcur, nxt)
		if not r["ok"]: deck_walk_ok = false; break
		bcur = Vector3(nxt.x, float(r["y"]), nxt.z)
	var board_back_ok := true
	for step_i in range(1, 28):
		var nxt := Vector3(0.0, bcur.y, bcur.z + 0.40)
		var r: Dictionary = app._can_step_to(bcur, nxt)
		if not r["ok"]:
			board_back_ok = false
			print("    Baratie return blocked at z=%.2f curY=%.2f" % [nxt.z, bcur.y])
			break
		bcur = Vector3(nxt.x, float(r["y"]), nxt.z)
	_check(
		board_up_ok and deck_walk_ok and board_back_ok and deck_y > 4.4 and peak_y > 5.3,
		"Baratie ship boarding route walkable onto Main Dining Deck & back",
		"up=%s deck_lat=%s back=%s deckY=%.2f peakY=%.2f" % [str(board_up_ok), str(deck_walk_ok), str(board_back_ok), deck_y, peak_y]
	)

	# ------------------------------------------------------------------
	# 5. ALL 23 PLAYABLE MAPS SPAWN & WALKABILITY AUDIT
	# ------------------------------------------------------------------
	print("\n--- 5. All 23 Playable Maps Spawn & Walkability ---")
	var locs := GameDB.get_locations()
	var bad_maps := []
	for lid in locs.keys():
		app._load_location(lid, Vector3(0, 1.2, 10))
		await physics_frame
		await physics_frame
		var sp: Vector3 = app.player_node.position
		var spr: Dictionary = app._probe_ground(sp, sp.y)
		var dirs_ok := 0
		for d in [Vector3(0.8, 0, 0), Vector3(-0.8, 0, 0), Vector3(0, 0, 0.8), Vector3(0, 0, -0.8)]:
			var sr: Dictionary = app._can_step_to(sp, Vector3(sp.x + d.x, sp.y, sp.z + d.z))
			if sr["ok"]: dirs_ok += 1
		if not spr["ok"] or sp.y < app.world_water_y or dirs_ok < 3:
			bad_maps.append("%s(y=%.2f,ok=%s,dirs=%d/4)" % [lid, sp.y, str(spr["ok"]), dirs_ok])
	_check(
		bad_maps.is_empty(),
		"All 23 playable maps have valid dry spawns with immediate movement",
		"23/23 OK" if bad_maps.is_empty() else "BAD: " + ", ".join(bad_maps)
	)

	# Clean up save changes from test run
	app.gs.reset_new_game()
	app.gs.save_game()
	app.queue_free()

	print("\n============================================================")
	print("GAMEPLAY REPAIR QA SUMMARY: %d PASSED | %d FAILED" % [passed, failed])
	print("============================================================")
	quit(0 if failed == 0 else 1)
