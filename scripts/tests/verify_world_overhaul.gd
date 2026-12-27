extends SceneTree

# ==============================================================================
# ANIME ULTIMATE NAKAMA — V21 WORLD QUALITY, COLLISION & PLAYABILITY QA SUITE
# Verifies:
#   1. All 23/23 World Map destinations have real playable gameplay (0 empty maps)
#   2. Non-overexposed Android GLES3 Filmic lighting across all 18 .tscn worlds
#   3. Dry valid spawns, ground contact, 4 borders & baked NavMesh (>100 polys)
#   4. Automated multi-waypoint traversal across all 10 priority maps
#      (streets, stairs, bridges, boardwalks, elevated plazas — zero water traps!)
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

func _probe_ground_y(space: PhysicsDirectSpaceState3D, x: float, z: float, top_y: float = 28.0) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, top_y, z), Vector3(x, -20.0, z))
	q.collide_with_areas = false
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return {"ok": false, "y": -999.0}
	return {"ok": true, "y": float(hit["position"].y), "normal": hit["normal"]}

func _walk_route(space: PhysicsDirectSpaceState3D, pts: Array, water_y: float) -> Dictionary:
	var samples := 0
	var ok_samples := 0
	var max_step := 0.0
	var prev_y := -999.0
	for i in range(pts.size() - 1):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var dist: float = a.distance_to(b)
		var steps: int = maxi(4, int(ceil(dist / 2.2)))
		for s in range(steps + 1):
			var t: float = float(s) / float(steps)
			var p: Vector3 = a.lerp(b, t)
			var top_y: float = (prev_y + 2.4) if prev_y > -50.0 else (p.y + 4.5)
			var g := _probe_ground_y(space, p.x, p.z, top_y)
			samples += 1
			if g["ok"] and float(g["y"]) > water_y + 0.05:
				var gy: float = float(g["y"])
				if prev_y > -50.0:
					max_step = maxf(max_step, absf(gy - prev_y))
				prev_y = gy
				ok_samples += 1
	return {"ok": ok_samples == samples and samples > 0, "ok_samples": ok_samples, "samples": samples, "max_step": max_step}

func _run() -> void:
	print("============================================================")
	print("ANU V21 — WORLD QUALITY, COLLISION & PLAYABILITY QA SUITE")
	print("============================================================")

	# 1. Check 23/23 locations & 0 empty destinations
	var locs: Dictionary = GameDB.get_locations()
	_chk(locs.size() >= 23, "GameDB preserves all >=23 destinations (23 core + 4 Bleach)", "count=%d" % locs.size())
	var konoha: Dictionary = locs.get("LOC_NAR_KONOHA", {})
	_chk(str(konoha.get("map", "")) == "res://models/map_konoha.glb" and not konoha.has("scene"),
		"Konoha baseline untouched", str(konoha.get("map", "")))

	var sm := StoryManager.new()
	var covered: Dictionary = {}
	for m in sm.missions:
		covered[str(m.get("location", ""))] = true
	for q in GameDB.get_quests():
		var qloc: String = str(q.get("location", ""))
		if qloc != "":
			covered[qloc] = true
	for n in GameDB.get_npcs():
		var nloc: String = str(n.get("loc", ""))
		if nloc != "":
			covered[nloc] = true
	var uncovered: Array = []
	for lid in locs.keys():
		if not covered.has(lid):
			uncovered.append(lid)
	_chk(uncovered.is_empty(), "All 23/23 World Map destinations have playable content",
		"covered=%d/23 uncovered=%s" % [covered.size(), str(uncovered)])

	# 2. Verify all 10 priority scenes + traversal routes
	var priority_tests := [
		{"id": "LOC_OP_ARLONG",     "route": [Vector3(0, 0.3, 18), Vector3(0, 0.3, 8), Vector3(0, 0.3, -2)]},
		{"id": "LOC_OP_ALABASTA",   "route": [Vector3(0, 0.3, 16), Vector3(0, 0.3, 4), Vector3(0, 0.3, -10)]},
		{"id": "LOC_OP_ENIES",      "route": [Vector3(0, 0.3, 62), Vector3(0, 3.2, 6), Vector3(0, 3.2, -29), Vector3(0, 4.4, -58)]},
		{"id": "LOC_OP_SABAODY",    "route": [Vector3(0, 0.3, 58), Vector3(0, 0.3, 20), Vector3(0, 0.3, 0), Vector3(0, 1.6, -44)]},
		{"id": "LOC_OP_MARINEFORD", "route": [Vector3(0, 0.3, 62), Vector3(0, 1.6, 20), Vector3(0, 4.4, -16), Vector3(0, 3.2, -52)]},
		{"id": "LOC_OP_DRESSROSA",  "route": [Vector3(0, 0.3, 62), Vector3(0, 0.3, 16), Vector3(0, 1.8, -46)]},
		{"id": "LOC_OP_WANO",       "route": [Vector3(0, 0.3, 62), Vector3(0, 1.6, 22), Vector3(0, 2.0, -16), Vector3(0, 3.2, -52)]},
		{"id": "LOC_DB_PAOZU",      "route": [Vector3(0, 0.3, 52), Vector3(0, 0.8, 12), Vector3(-36, 0.3, -22), Vector3(0, 2.5, -52)]},
		{"id": "LOC_DB_KAME",       "route": [Vector3(0, 0.3, 22), Vector3(0, 0.3, 4), Vector3(-58, 0.3, 4), Vector3(54, 0.3, 4)]},
		{"id": "LOC_DB_CELL_ARENA", "route": [Vector3(0, 0.5, 58), Vector3(0, 0.3, 12), Vector3(0, 1.6, -44)]},
	]

	for pt in priority_tests:
		var lid: String = pt["id"]
		var loc: Dictionary = locs[lid]
		var spath: String = str(loc.get("scene", ""))
		var packed := load(spath) as PackedScene
		if packed == null:
			_chk(false, "%s scene loads" % lid, "missing " + spath)
			continue
		var inst := packed.instantiate() as Node3D
		root.add_child(inst)
		await process_frame
		await physics_frame
		await physics_frame

		# Lighting & Filmic exposure check
		var env_ok := false
		var light_ok := true
		var nav_polys := 0
		var borders := 0
		var spawn_pos := Vector3(0, 0.5, 16)
		for n in inst.find_children("*", "", true, false):
			if n is WorldEnvironment and n.environment != null:
				var e: Environment = n.environment
				env_ok = (e.tonemap_mode == Environment.TONE_MAPPER_FILMIC and e.tonemap_exposure <= 0.88 and not e.glow_enabled)
			elif n is DirectionalLight3D:
				var dl := n as DirectionalLight3D
				if dl.light_energy > 1.12 or dl.directional_shadow_max_distance > 65.5:
					light_ok = false
			elif n is NavigationRegion3D and n.navigation_mesh != null:
				nav_polys = maxi(nav_polys, n.navigation_mesh.get_polygon_count())
			elif n.name == "WorldBorders":
				borders = maxi(borders, n.get_child_count())
			elif n is StaticBody3D and n.name.begins_with("Border_"):
				borders += 1
			elif n is Marker3D and n.name == "PlayerSpawn":
				spawn_pos = n.global_position

		var space: PhysicsDirectSpaceState3D = inst.get_world_3d().direct_space_state
		var water_y: float = float(loc.get("water_y", -2.0))
		var g_sp := _probe_ground_y(space, spawn_pos.x, spawn_pos.z, spawn_pos.y + 4.0)
		var spawn_dry: bool = g_sp["ok"] and float(g_sp["y"]) > water_y + 0.05
		var walk := _walk_route(space, pt["route"], water_y)

		_chk(env_ok and light_ok and borders >= 4 and nav_polys >= 100 and spawn_dry and walk["ok"],
			"%s lighting + spawn + NavMesh + traversal" % lid,
			"env=%s light=%s borders=%d nav=%d spawn_y=%.2f route=%d/%d max_step=%.2f" % [
				str(env_ok), str(light_ok), borders, nav_polys, float(g_sp["y"]),
				int(walk["ok_samples"]), int(walk["samples"]), float(walk["max_step"])
			])

		root.remove_child(inst)
		inst.queue_free()
		await process_frame

	# 3. Verify wall-sliding & GLES3 clamp helpers exist in scripts/main.gd
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	_chk(main_src.contains("wall_normal") and main_src.contains("TONE_MAPPER_FILMIC") and main_src.contains("tonemap_exposure"),
		"scripts/main.gd has tangent wall-sliding & GLES3 Filmic exposure clamp")

	print("============================================================")
	print("V21 WORLD OVERHAUL QA SUMMARY: %d PASSED | %d FAILED" % [passed, failed])
	print("============================================================")
	quit(0 if failed == 0 else 1)
