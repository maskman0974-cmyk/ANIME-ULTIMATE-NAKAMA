extends SceneTree
## Automated Verification Suite for ANU World Integration v3.0
## Tests all 14 checklist items across all 8 upgraded worlds + Konoha/character preservation + save v2.

const TARGET_WORLDS: Array[Dictionary] = [
	{"loc_id": "LOC_NEXUS",       "scene": "res://anu_worlds_v7/scenes/Nexus_Hub.tscn",                   "tex": "nexus"},
	{"loc_id": "LOC_NAR_WAVES",   "scene": "res://anu_worlds_v7/scenes/Land_of_Waves.tscn",               "tex": "waves"},
	{"loc_id": "LOC_OP_ARLONG",   "scene": "res://anu_worlds_v7/scenes/Arlong_Park.tscn",                 "tex": "arlong"},
	{"loc_id": "LOC_DB_WESTCITY", "scene": "res://anu_worlds_v7/scenes/West_City.tscn",                   "tex": "west_city"},
	{"loc_id": "LOC_OP_FOOSHA",   "scene": "res://anu_worlds_v7/scenes/Foosha_Village.tscn",              "tex": "foosha"},
	{"loc_id": "LOC_OP_ALABASTA", "scene": "res://anu_worlds_v7/scenes/Alabasta_Desert_City.tscn",        "tex": "alabasta"},
	{"loc_id": "LOC_DB_NAMEK",    "scene": "res://anu_worlds_v7/scenes/Namek_Landscape.tscn",             "tex": "namek"},
	{"loc_id": "LOC_OP_BARATIE",  "scene": "res://anu_worlds_v7/scenes/Baratie_Floating_Restaurant.tscn", "tex": "baratie"},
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
	_frame += 1
	if _done:
		return true
	if _frame < 2:
		return false
	_done = true

	print("============================================================")
	print("ANU WORLD UPGRADE v4+v6+v7 (PRE-v5 TEXTURE CHECK) — AUTOMATED VERIFICATION SUITE")
	print("============================================================")

	# 1. Core scripts & EditorScript load check (zero parse errors)
	var main_scr := load("res://scripts/main.gd")
	var tool_scr := load("res://anu_worlds_v7/ANU_World_Integration.gd")
	_check("Core scripts & EditorScript compile cleanly", main_scr != null and tool_scr != null)

	# 2. Konoha untouched & Core 4 heroes unchanged
	var locs := GameDB.get_locations()
	var konoha: Dictionary = locs.get("LOC_NAR_KONOHA", {})
	_check("Konoha skipped & untouched", str(konoha.get("map", "")) == "res://models/map_konoha.glb" and not konoha.has("scene"))

	var chars := GameDB.get_characters()
	var hero_ok := true
	var expected_heroes := {
		"CHAR_LUFFY": "hero_luffy",
		"CHAR_ZORO": "hero_zoro",
		"CHAR_GOKU": "hero_goku",
		"CHAR_NARUTO": "hero_naruto",
	}
	for hid in expected_heroes.keys():
		var found := false
		for c in chars:
			if c["id"] == hid and c["model"] == expected_heroes[hid] and ResourceLoader.exists("res://models/%s.glb" % c["model"]):
				found = true
				break
		if not found:
			hero_ok = false
	_check("Luffy, Zoro, Goku & Naruto unchanged", hero_ok, "4/4 models & IDs intact")

	# 3. All 24 textures exist and load cleanly
	var tex_ok := 0
	for w in TARGET_WORLDS:
		var tp: String = str(w["tex"])
		for suffix in ["_painted_albedo.png", "_painted_normal.png", "_roughness.png"]:
			var p: String = "res://assets/worlds/anu_v3/textures/" + tp + str(suffix)
			if ResourceLoader.exists(p) and load(p) != null:
				tex_ok += 1
	_check("All 24 terrain textures valid", tex_ok == 24, "%d/24 loaded" % tex_ok)

	# 4. Per-world deep verification across all 8 worlds
	var portals := GameDB.get_portals()
	var npcs := GameDB.get_npcs()
	var all_worlds_ok := true

	for w in TARGET_WORLDS:
		var loc_id: String = str(w["loc_id"])
		var scene_path: String = str(w["scene"])
		print("\n--- Testing %s (%s) ---" % [loc_id, scene_path])

		var loc_entry: Dictionary = locs.get(loc_id, {})
		var linked_ok: bool = str(loc_entry.get("scene", "")) == scene_path
		_check("%s linked in GameDB" % loc_id, linked_ok)

		var ps := load(scene_path) as PackedScene
		if ps == null:
			_check("%s loads cleanly" % loc_id, false, "PackedScene null")
			all_worlds_ok = false
			continue
		var inst := ps.instantiate() as Node3D
		root.add_child(inst)

		var env := inst.find_child("WorldEnvironment", true, false) as WorldEnvironment
		var sun := inst.find_child("KeyLight", true, false) as DirectionalLight3D
		var spawn := inst.find_child("PlayerSpawn", true, false) as Marker3D
		var nav := inst.find_child("NavigationRegion3D", true, false) as NavigationRegion3D
		var borders := inst.find_child("WorldBorders", true, false) as Node3D
		var ground_col := inst.find_child("GroundCollision", true, false) as StaticBody3D

		var static_bodies := _count_type(inst, "StaticBody3D")
		var col_shapes := _count_type(inst, "CollisionShape3D")
		var meshes := _count_type(inst, "MeshInstance3D")
		var nav_polys: int = nav.navigation_mesh.get_polygon_count() if (nav != null and nav.navigation_mesh != null) else 0
		var shadow_dist_ok: bool = (sun != null and sun.directional_shadow_max_distance <= 70.0)

		var bx: float = float(loc_entry.get("bx", 25.0))
		var bz: float = float(loc_entry.get("bz", 25.0))
		var spawn_in_bounds: bool = (spawn != null and absf(spawn.position.x) <= bx and absf(spawn.position.z) <= bz)

		# Portal & NPC check
		var p_count := 0
		var p_in_bounds := true
		for p in portals:
			if p["from"] == loc_id:
				p_count += 1
				var pp: Vector3 = p["pos"]
				if absf(pp.x) > bx + 2.0 or absf(pp.z) > bz + 2.0:
					p_in_bounds = false
		var n_count := 0
		for n in npcs:
			if n["location"] == loc_id:
				n_count += 1

		_check("%s scene structure & lighting" % loc_id, env != null and env.environment != null and sun != null and shadow_dist_ok, "meshes=%d, shadow_dist=%.0fm" % [meshes, sun.directional_shadow_max_distance if sun else -1.0])
		_check("%s collisions & borders" % loc_id, static_bodies >= 15 and col_shapes >= 15 and borders != null and ground_col != null, "StaticBodies=%d, Borders=%d" % [static_bodies, borders.get_child_count() if borders else 0])
		_check("%s PlayerSpawn & NavMesh" % loc_id, spawn_in_bounds and nav != null and nav_polys > 0, "spawn=%s, nav_polys=%d" % [str(spawn.position) if spawn else "null", nav_polys])
		_check("%s portals & gameplay links" % loc_id, p_count >= 1 and p_in_bounds, "portals=%d, npcs=%d" % [p_count, n_count])

		if not (linked_ok and env != null and sun != null and spawn_in_bounds and nav_polys > 0 and static_bodies >= 15 and p_count >= 1 and p_in_bounds):
			all_worlds_ok = false

		root.remove_child(inst)
		inst.free()

	# 5. GameState 5-member party + Fast Travel + Save v2 round-trip compatibility
	print("\n--- Testing GameState, 5-Member Party, Fast Travel & Save v2 ---")
	var gs := GameState.new()
	gs.reset_new_game()
	gs.recruit_character("CHAR_ZORO")
	gs.recruit_character("CHAR_GOKU")
	gs.recruit_character("CHAR_NARUTO")
	gs.recruit_character("CHAR_KAKASHI")
	gs.party = ["CHAR_LUFFY", "CHAR_ZORO", "CHAR_GOKU", "CHAR_NARUTO", "CHAR_KAKASHI"]
	for w in TARGET_WORLDS:
		gs.discover_location(str(w["loc_id"]))
	gs.current_location = "LOC_OP_BARATIE"
	gs.save_game()

	var gs2 := GameState.new()
	var loaded: Dictionary = gs2.load_game()
	var save_ok: bool = bool(loaded.get("ok", false)) and gs2.party.size() == 5 and gs2.current_location == "LOC_OP_BARATIE" and gs2.discovered_locations.size() >= 8
	_check("5-member party, Fast Travel & Save v2 compatibility", save_ok, "party=%d, discovered=%d, loc=%s" % [gs2.party.size(), gs2.discovered_locations.size(), gs2.current_location])

	print("\n============================================================")
	print("SUMMARY: %d PASSED | %d FAILED | ALL_WORLDS=%s" % [_passed, _failed, str(all_worlds_ok)])
	print("============================================================")
	quit(0 if _failed == 0 else 1)
	return true

func _count_type(n: Node, tname: String) -> int:
	var c := 1 if n.is_class(tname) else 0
	for ch in n.get_children():
		c += _count_type(ch, tname)
	return c
