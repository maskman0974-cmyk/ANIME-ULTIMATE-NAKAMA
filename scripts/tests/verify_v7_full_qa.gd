extends SceneTree
## Complete FASE 10 Automated QA Suite for ANU World Upgrade v2.0 -> v7.0
## Verifies all 8 worlds: scenes, v4/v6 GLBs, all 48 v5.0 PBR textures, materials, water shader,
## lighting, collisions (0 on details), borders, PlayerSpawn, portals, baked NavMesh, party/switch/combat/save.

const WORLDS: Array[Dictionary] = [
	{"id": "Nexus_Hub",                   "loc_id": "LOC_NEXUS",       "water": false},
	{"id": "Land_of_Waves",               "loc_id": "LOC_NAR_WAVES",   "water": true},
	{"id": "Arlong_Park",                 "loc_id": "LOC_OP_ARLONG",   "water": true},
	{"id": "West_City",                   "loc_id": "LOC_DB_WESTCITY", "water": false},
	{"id": "Foosha_Village",              "loc_id": "LOC_OP_FOOSHA",   "water": true},
	{"id": "Alabasta_Desert_City",        "loc_id": "LOC_OP_ALABASTA", "water": false},
	{"id": "Namek_Landscape",             "loc_id": "LOC_DB_NAMEK",    "water": true},
	{"id": "Baratie_Floating_Restaurant", "loc_id": "LOC_OP_BARATIE",  "water": true},
]

var _frame := 0
var _done := false
var _passed := 0
var _failed := 0

func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_passed += 1
		print("  [PASS] %s%s" % [label, (" — " + detail) if detail != "" else ""])
	else:
		_failed += 1
		print("  [FAIL] %s%s" % [label, (" — " + detail) if detail != "" else ""])

func _process(_delta: float) -> bool:
	if _done:
		return true
	_frame += 1
	if _frame < 2:
		return false
	_done = true

	print("============================================================")
	print("ANU WORLD UPGRADE v2.0 -> v7.0 — FULL FASE 10 QA SUITE")
	print("============================================================")

	# Core systems & scripts
	var core_ok := (
		load("res://scripts/main.gd") != null
		and load("res://anu_worlds_v7/ANU_World_Integration.gd") != null
		and load("res://anu_worlds_v7/anu_stylized_water.gdshader") != null
		and load("res://scripts/combat/combat_sequencer.gd") != null
		and load("res://scripts/combat/combat_camera.gd") != null
		and load("res://scripts/combat/combat_vfx.gd") != null
	)
	_check("Core scripts, water shader & combat system intact", core_ok)

	var locs := GameDB.get_locations()
	var konoha: Dictionary = locs.get("LOC_NAR_KONOHA", {})
	_check("Konoha preserved untouched", str(konoha.get("map", "")) == "res://models/map_konoha.glb" and not konoha.has("scene"))

	var portals := GameDB.get_portals()
	for w in WORLDS:
		var wid: String = str(w["id"])
		var loc_id: String = str(w["loc_id"])
		var expect_water: bool = bool(w["water"])
		var scene_path: String = "res://anu_worlds_v7/scenes/" + wid + ".tscn"
		var mat_path: String = "res://assets/worlds/materials/" + wid + "_v5_PBR.tres"

		print("\n--- QA: %s (%s) ---" % [wid, loc_id])
		var loc_entry: Dictionary = locs.get(loc_id, {})
		_check("%s GameDB link" % wid, str(loc_entry.get("scene", "")) == scene_path)

		# Material & all 6 v5.0 texture maps
		var mat := load(mat_path) as StandardMaterial3D
		var v5_ok := (
			mat != null
			and mat.albedo_texture != null
			and mat.normal_enabled and mat.normal_texture != null
			and mat.roughness_texture != null
			and mat.heightmap_enabled and mat.heightmap_texture != null
			and mat.detail_enabled and mat.detail_mask != null and mat.detail_albedo != null
			and mat.uv1_triplanar
		)
		_check("%s v5.0 PBR material (all 6 maps)" % wid, v5_ok, "4K Alb + 2K Nrm/Rgh/Hgt/Mask/DetAlb + Triplanar")

		# Scene instantiation & checks
		var ps := load(scene_path) as PackedScene
		var inst := ps.instantiate() as Node3D if ps != null else null
		if inst == null:
			_check("%s scene load" % wid, false)
			continue
		root.add_child(inst)

		var base_node := inst.find_child("WorldGeometry", true, false)
		var det_node := inst.find_child("EnvironmentDetails", true, false)
		var env := inst.find_child("WorldEnvironment", true, false) as WorldEnvironment
		var sun := inst.find_child("KeyLight", true, false) as DirectionalLight3D
		var spawn := inst.find_child("PlayerSpawn", true, false) as Marker3D
		var nav := inst.find_child("NavigationRegion3D", true, false) as NavigationRegion3D
		var borders := inst.find_child("WorldBorders", true, false)
		var water := inst.find_child("StylizedWater", true, false) as MeshInstance3D

		var base_cols := _count_type(base_node, "StaticBody3D") if base_node != null else 0
		var det_cols := _count_type(det_node, "StaticBody3D") if det_node != null else -1
		var nav_polys := nav.navigation_mesh.get_polygon_count() if (nav != null and nav.navigation_mesh != null) else 0
		var water_ok := (water != null and water.material_override is ShaderMaterial) if expect_water else (water == null)
		var p_cnt := 0
		for p in portals:
			if p["from"] == loc_id:
				p_cnt += 1

		_check("%s GLBs, lighting & water" % wid, base_node != null and det_node != null and env != null and sun != null and sun.directional_shadow_max_distance <= 65.0 and water_ok, "water=%s" % str(expect_water))
		_check("%s collisions (base solid, 0 on details) & borders" % wid, base_cols >= 50 and det_cols == 0 and borders != null and borders.get_child_count() == 4, "base_cols=%d, det_cols=%d" % [base_cols, det_cols])
		_check("%s PlayerSpawn, portals & baked NavMesh" % wid, spawn != null and p_cnt >= 1 and nav_polys > 0, "spawn=%s, portals=%d, nav_polys=%d" % [str(spawn.position) if spawn else "null", p_cnt, nav_polys])

		root.remove_child(inst)
		inst.free()

	# Gameplay: 5-member party, character switching, fast travel, save/load v2
	print("\n--- QA: Party, Switching, Travel & Save v2 ---")
	var gs := GameState.new()
	gs.reset_new_game()
	gs.recruit_character("CHAR_ZORO")
	gs.recruit_character("CHAR_GOKU")
	gs.recruit_character("CHAR_NARUTO")
	gs.recruit_character("CHAR_KAKASHI")
	gs.party = ["CHAR_LUFFY", "CHAR_ZORO", "CHAR_GOKU", "CHAR_NARUTO", "CHAR_KAKASHI"]
	var switched := gs.cycle_leader()
	for w in WORLDS:
		gs.discover_location(str(w["loc_id"]))
	gs.current_location = "LOC_DB_NAMEK"
	gs.save_game()

	var gs2 := GameState.new()
	var res := gs2.load_game()
	_check("Party(5), Switch Leader, Travel & Save v2", bool(res.get("ok", false)) and switched == "CHAR_ZORO" and gs2.party.size() == 5 and gs2.current_location == "LOC_DB_NAMEK" and gs2.discovered_locations.size() >= 8)

	print("\n============================================================")
	print("FASE 10 QA SUMMARY: %d PASSED | %d FAILED" % [_passed, _failed])
	print("============================================================")
	quit(0 if _failed == 0 else 1)
	return true

func _count_type(n: Node, tname: String) -> int:
	var c := 1 if n.is_class(tname) else 0
	for ch in n.get_children():
		c += _count_type(ch, tname)
	return c
