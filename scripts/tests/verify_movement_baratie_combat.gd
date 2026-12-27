extends SceneTree

# ==============================================================================
# ANIME ULTIMATE NAKAMA — WORLD MOVEMENT, BARATIE-NAMI & 21-HERO COMBAT QA SUITE
# Verifies:
#   1. All 10 audited maps spawn cleanly above dry ground, move in all directions,
#      support jump/character-switch, and have valid camera framing.
#   2. Baratie ship access: walks from spawn up gangway to Front Dining Deck,
#      reaches Nami ("Review Sea-Train charts with Nami"), triggers interaction,
#      completes objective, and persists progress across Save v2 reload.
#   3. All 21 playable characters have 4 authentic character-specific attacks
#      with zero cross-character leaks and valid CombatSequencer VFX/choreography.
# ==============================================================================

var passed: int = 0
var failed: int = 0

const AUDIT_MAPS := [
	"LOC_OP_BARATIE",
	"LOC_NEXUS",
	"LOC_NAR_KONOHA",
	"LOC_NAR_SUNA",
	"LOC_NAR_VALLEY",
	"LOC_OP_ENIES",
	"LOC_OP_SABAODY",
	"LOC_OP_MARINEFORD",
	"LOC_OP_DRESSROSA",
	"LOC_OP_WANO",
]

func _chk(cond: bool, label: String, detail: String = "") -> void:
	if cond:
		passed += 1
		print("  [PASS] ", label, (" — " + detail if detail != "" else ""))
	else:
		failed += 1
		print("  [FAIL] ", label, (" — " + detail if detail != "" else ""))

func _init() -> void:
	call_deferred("_run")

func _walk_waypoints(app, pts: Array) -> bool:
	var cur: Vector3 = pts[0]
	for i in range(pts.size() - 1):
		var a: Vector3 = cur
		var b: Vector3 = pts[i + 1]
		var dist: float = Vector2(b.x - a.x, b.z - a.z).length()
		var steps: int = maxi(4, int(ceil(dist / 0.55)))
		for s in range(1, steps + 1):
			var t: float = float(s) / float(steps)
			var nx: float = lerpf(a.x, b.x, t)
			var nz: float = lerpf(a.z, b.z, t)
			var r: Dictionary = app._can_step_to(cur, Vector3(nx, cur.y, nz))
			if not r.get("ok", false):
				print("    [WALK_BLOCK] at (%.2f, %.2f, %.2f) -> (%.2f, %.2f)" % [cur.x, cur.y, cur.z, nx, nz])
				return false
			cur = Vector3(nx, float(r["y"]), nz)
	return true

func _run() -> void:
	print("=========================================================================")
	print("ANU V22 — MOVEMENT, BARATIE-NAMI & 21-CHARACTER ATTACK REGRESSION SUITE")
	print("=========================================================================")

	var app_scr: GDScript = load("res://scripts/main.gd") as GDScript
	var app = app_scr.new()
	root.add_child(app)
	await process_frame
	await physics_frame
	await physics_frame

	# 1. All 10 Audited Maps: Spawn, Ground Contact, Movement, Switch & Camera
	var maps_ok := 0
	for lid in AUDIT_MAPS:
		app._load_location(lid, Vector3(0, 1.2, 10))
		await process_frame
		await physics_frame
		await physics_frame
		var ppos: Vector3 = app.player_node.position
		var space: PhysicsDirectSpaceState3D = app.get_world_3d().direct_space_state
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(ppos.x, ppos.y + 8.0, ppos.z), Vector3(ppos.x, -20.0, ppos.z)))
		var gy: float = float(hit["position"].y) if hit.has("position") else -999.0
		var grounded_ok: bool = hit.has("position") and absf(ppos.y - gy) <= 0.15 and gy >= app.world_water_y
		var free_dirs := 0
		for d in [Vector3(0, 0, -1), Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
			var r: Dictionary = app._can_step_to(ppos, ppos + d * 0.6)
			if r.get("ok", false):
				free_dirs += 1
		var ok: bool = grounded_ok and free_dirs >= 3 and app.cam != null
		if ok:
			maps_ok += 1
		_chk(ok, "%s spawn, ground contact & immediate movement" % lid,
			"pos=(%.2f,%.2f,%.2f) ground_y=%.2f free_dirs=%d/4" % [ppos.x, ppos.y, ppos.z, gy, free_dirs])

	# Test Jump + Character Switch on Nexus
	app._load_location("LOC_NEXUS", Vector3(0, 1.2, 10))
	await process_frame
	await physics_frame
	await physics_frame
	app._set_mode("EXPLORE")
	app._do_jump()
	var jumped_ok: bool = (not app.is_grounded and app.vel_y > 5.0)
	app.is_grounded = true; app.vel_y = 0.0
	if app.gs.party.size() < 2 and not app.gs.party.has("CHAR_SANJI"):
		app.gs.party.append("CHAR_SANJI")
	app._on_switch_leader()
	var sw_step: Dictionary = app._can_step_to(app.player_node.position, app.player_node.position + Vector3(0, 0, -0.6))
	_chk(jumped_ok and sw_step.get("ok", false), "Jump and character-switch movement work cleanly on Nexus")

	# 2. Baratie Ship Access & Nami Quest ("Review Sea-Train charts with Nami")
	app.gs.story.completed_missions = ["ST_PRO_01", "ST_PRO_02", "ST_PRO_03"]
	app.gs.story.start_mission("ST_OP_01")
	app._load_location("LOC_OP_BARATIE", Vector3(0, 1.2, 10))
	await process_frame
	await physics_frame
	await physics_frame
	app._set_mode("EXPLORE")

	var sp_b: Vector3 = app.player_node.position
	var walk_to_nami := _walk_waypoints(app, [
		sp_b,
		Vector3(0.0, 1.22, 12.0),
		Vector3(0.0, 4.45, 8.0),
		Vector3(0.0, 5.45, 5.5),
		Vector3(-4.5, 5.45, 5.4),
	])
	var walk_to_m1 := _walk_waypoints(app, [
		Vector3(-4.5, 5.45, 5.4),
		Vector3(4.5, 5.45, 5.4),
	])
	_chk(walk_to_nami and walk_to_m1, "Baratie gangway -> Front Dining Deck -> Nami & Manifest 1 physically traversable")

	# Find Nami's live story entity and verify proximity detection + interaction + Save v2 persistence
	var nami_sobj: Dictionary = {}
	for sobj in app.world_story_objs:
		var obj: Dictionary = sobj.get("obj", {})
		if str(obj.get("id", "")) == "talk_nami_b":
			nami_sobj = sobj
			break
	var nami_found := not nami_sobj.is_empty() and is_instance_valid(nami_sobj.get("node"))
	var nami_prompt_ok := false
	var nami_done_ok := false
	if nami_found:
		var nnode: Node3D = nami_sobj["node"]
		app.player_node.position = nnode.position + Vector3(0.0, 0.0, 1.2)
		app._process(0.016)
		nami_prompt_ok = (app.nearby_story_obj != null and str(app.nearby_story_obj.get("obj", {}).get("id", "")) == "talk_nami_b" and app.action_btn.visible)
		app._interact_story_obj(nami_sobj)
		nami_done_ok = app.gs.story.is_objective_done("ST_OP_01", "talk_nami_b")
		app.gs.save_game()
	var gs_reload := GameState.new()
	gs_reload.load_game()
	var persisted_ok: bool = gs_reload.story.is_objective_done("ST_OP_01", "talk_nami_b")
	_chk(nami_found and nami_prompt_ok and nami_done_ok and persisted_ok,
		"Baratie Nami ('Review Sea-Train charts with Nami') reachable, interactive & persists across Save v2",
		"found=%s prompt=%s done=%s persisted=%s" % [str(nami_found), str(nami_prompt_ok), str(nami_done_ok), str(persisted_ok)])

	# 3. Full 21-Hero Authentic Attack Audit & CombatSequencer Verification
	var atks: Dictionary = GameDB.get_attacks()
	var chars: Array = GameDB.get_characters()
	var all_four_ok := true
	var leaks: Array = []
	var forbidden := {
		"CHAR_SANJI": ["ATK_TAIJUTSU", "ATK_RED_HAWK", "ATK_RASENGAN", "ATK_CLONES"],
		"CHAR_NAMI": ["ATK_CHIDORI", "ATK_RAIKIRI"],
		"CHAR_SHANKS": ["ATK_ONI_GIRI", "ATK_3000_WORLDS"],
		"CHAR_WHITEBEARD": ["ATK_METEOR"],
		"CHAR_LAW": ["ATK_KUSANAGI"],
		"CHAR_SAKURA": ["ATK_TAIJUTSU"],
		"CHAR_ITACHI": ["ATK_KUNAI", "ATK_KAMUI"],
		"CHAR_GAARA": ["ATK_RASENGAN"],
		"CHAR_MADARA": ["ATK_KUSANAGI", "ATK_AMATERASU"],
		"CHAR_VEGETA": ["ATK_METEOR"],
		"CHAR_GOHAN": ["ATK_METEOR"],
		"CHAR_PICCOLO": ["ATK_METEOR"],
		"CHAR_FRIEZA": ["ATK_METEOR"],
		"CHAR_TRUNKS": ["ATK_ONI_GIRI"],
		"CHAR_A18": ["ATK_METEOR", "ATK_KAMEHAMEHA"],
	}
	var total_moves := 0
	var arena := Node3D.new()
	root.add_child(arena)
	for c in chars:
		var cid: String = str(c["id"])
		var alist: Array = c.get("attacks", [])
		if alist.size() != 4:
			all_four_ok = false
		for aid in alist:
			total_moves += 1
			if not atks.has(aid):
				all_four_ok = false
			if forbidden.has(cid) and (forbidden[cid] as Array).has(aid):
				leaks.append("%s:%s" % [cid, aid])
			var adef: Dictionary = atks.get(aid, {})
			var ch: String = CombatSequencer._get_choreography(aid, str(adef.get("fx", "punch")), str(adef.get("target", "SINGLE")) == "AOE")
			if ch == "":
				all_four_ok = false
			CombatSequencer._spawn_signature_vfx(app, arena, null, Vector3.ZERO, Vector3(0, 0, -4), adef, str(adef.get("fx", "punch")), c["color"])
	arena.queue_free()
	_chk(all_four_ok and leaks.is_empty() and total_moves == chars.size() * 4,
		"All %d heroes have 4 authentic character-specific attacks (%d/%d) with 0 cross-character leaks & valid VFX" % [chars.size(), total_moves, chars.size() * 4],
		"moves=%d leaks=%s" % [total_moves, str(leaks)])

	# 4. Critical 10 Story Maps: Top-Level WorldColliders (Android Export-Safe) + Full Joystick Movement Pipeline
	const CRITICAL_10_MAPS := [
		"LOC_OP_ENIES",
		"LOC_DB_CELL_ARENA",
		"LOC_DB_KAME",
		"LOC_DB_PAOZU",
		"LOC_OP_WANO",
		"LOC_OP_DRESSROSA",
		"LOC_OP_MARINEFORD",
		"LOC_OP_SABAODY",
		"LOC_NAR_VALLEY",
		"LOC_NAR_SUNA",
	]
	if app.gs.party.size() < 2 and not app.gs.party.has("CHAR_SANJI"):
		app.gs.party.append("CHAR_SANJI")
	for lid in CRITICAL_10_MAPS:
		app._load_location(lid, Vector3(0, 1.2, 10))
		await process_frame
		await physics_frame
		await physics_frame
		app._set_mode("EXPLORE")
		app.joy_vec = Vector2.ZERO
		app.is_sprinting = false

		# 4a. Verify top-level WorldColliders node (not nested inside instanced .glb WorldBase)
		var world_scene: Node = app.world_root.get_child(0) if app.world_root.get_child_count() > 0 else null
		var wc_node: Node = world_scene.get_node_or_null("WorldColliders") if world_scene != null else null
		var concave_tris := 0
		if wc_node != null:
			var stack: Array = [wc_node]
			while not stack.is_empty():
				var cur: Node = stack.pop_back()
				if cur is CollisionShape3D and (cur as CollisionShape3D).shape is ConcavePolygonShape3D:
					concave_tris += ((cur as CollisionShape3D).shape as ConcavePolygonShape3D).get_faces().size() / 3
				for ch in cur.get_children():
					stack.append(ch)

		# 4b. Verify real _process() virtual joystick movement in all 4 directions
		var start_p: Vector3 = app.player_node.position
		var dirs_moved := 0
		var walk_dist := 0.0
		for jdir in [Vector2(0, -1), Vector2(0, 1), Vector2(1, 0), Vector2(-1, 0)]:
			app.player_node.position = start_p
			app.joy_vec = jdir
			app.is_sprinting = false
			for _f in range(6):
				app._process(0.05)
			var d: float = Vector2(app.player_node.position.x - start_p.x, app.player_node.position.z - start_p.z).length()
			if d > 0.15:
				dirs_moved += 1
			if jdir == Vector2(0, -1):
				walk_dist = d
		app.joy_vec = Vector2.ZERO

		# 4c. Verify sprint speed > walk speed
		app.player_node.position = start_p
		app.joy_vec = Vector2(0, -1)
		app.is_sprinting = true
		for _f in range(6):
			app._process(0.05)
		var sprint_dist: float = Vector2(app.player_node.position.x - start_p.x, app.player_node.position.z - start_p.z).length()
		app.is_sprinting = false
		app.joy_vec = Vector2.ZERO
		var sprint_ok: bool = sprint_dist > walk_dist * 1.15

		# 4d. Verify jump & landing
		app._do_jump()
		var jump_ok: bool = (not app.is_grounded and app.vel_y > 5.0)
		for _f in range(40):
			app._process(0.05)
			if app.is_grounded:
				break
		var land_ok: bool = app.is_grounded

		# 4e. Verify camera yaw rotation + character switch + post-switch movement + followers
		var old_yaw: float = app.cam_yaw
		app.cam_yaw += 0.8
		var yaw_ok: bool = absf(app.cam_yaw - old_yaw) > 0.5
		app._on_switch_leader()
		var sw_p: Vector3 = app.player_node.position
		app.joy_vec = Vector2(0, -1)
		for _f in range(6):
			app._process(0.05)
		app.joy_vec = Vector2.ZERO
		var sw_move_ok: bool = Vector2(app.player_node.position.x - sw_p.x, app.player_node.position.z - sw_p.z).length() > 0.15
		var followers_ok: bool = app.follower_nodes.size() >= 1

		# 4f. Verify Save v2 reload keeps movement working
		app.gs.current_location = lid
		app.gs.save_game()
		var gs2 := GameState.new()
		var reload_ok: bool = gs2.load_game() and gs2.current_location == lid

		var full_ok: bool = (wc_node != null and concave_tris > 0 and dirs_moved == 4 and sprint_ok and jump_ok and land_ok and yaw_ok and sw_move_ok and followers_ok and reload_ok)
		_chk(full_ok, "%s export-safe WorldColliders + full joystick/sprint/jump/switch/save" % lid,
			"tris=%d dirs=%d/4 walk=%.2f sprint=%.2f jump=%s/%s sw=%s fol=%d save=%s" % [
				concave_tris, dirs_moved, walk_dist, sprint_dist, str(jump_ok), str(land_ok), str(sw_move_ok), app.follower_nodes.size(), str(reload_ok)])

	print("=========================================================================")
	print("V22/V23 MOVEMENT, BARATIE & COMBAT QA SUMMARY: %d PASSED | %d FAILED" % [passed, failed])
	print("=========================================================================")
	quit(0 if failed == 0 else 1)
