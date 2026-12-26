extends SceneTree
## Headless Godot 4.3 World Builder & NavMesh Baker for ANU World Upgrade v4.0 + v5.0 + v6.0 + v7.0
## Builds all 8 playable .tscn scenes into res://anu_worlds_v7/scenes/

const ASSETS_DIR := "res://assets/worlds/"
const V5_TEX_DIR := "res://assets/worlds/textures/"
const V3_TEX_DIR := "res://assets/worlds/anu_v3/textures/"
const WATER_SHADER_PATH := "res://anu_worlds_v7/anu_stylized_water.gdshader"
const OUTPUT_DIR := "res://anu_worlds_v7/scenes/"

var WORLD_DEFS: Array[Dictionary] = [
	{
		"id": "Nexus_Hub", "loc_id": "LOC_NEXUS", "tex": "nexus", "size": 68.0,
		"water": false, "water_y": -2.0, "water_size": Vector2(1, 1),
		"water_deep": Color(0.02, 0.16, 0.28), "water_shallow": Color(0.08, 0.48, 0.60),
		"sun": Color(0.76, 0.70, 1.0), "energy": 1.25,
		"sky_top": Color(0.14, 0.10, 0.36), "sky_hor": Color(0.62, 0.44, 0.82),
		"fog": Color(0.14, 0.11, 0.28), "fog_density": 0.004,
		"spawn": Vector3(0.0, 0.25, 16.0),
	},
	{
		"id": "Land_of_Waves", "loc_id": "LOC_NAR_WAVES", "tex": "waves", "size": 76.0,
		"water": true, "water_y": -0.25, "water_size": Vector2(78, 78),
		"water_deep": Color(0.04, 0.22, 0.32), "water_shallow": Color(0.16, 0.48, 0.56),
		"sun": Color(1.0, 0.90, 0.74), "energy": 1.25,
		"sky_top": Color(0.32, 0.50, 0.66), "sky_hor": Color(0.76, 0.86, 0.92),
		"fog": Color(0.54, 0.68, 0.74), "fog_density": 0.006,
		"spawn": Vector3(0.0, 0.25, 18.0),
	},
	{
		"id": "Arlong_Park", "loc_id": "LOC_OP_ARLONG", "tex": "arlong", "size": 68.0,
		"water": true, "water_y": -0.18, "water_size": Vector2(70, 70),
		"water_deep": Color(0.02, 0.28, 0.54), "water_shallow": Color(0.08, 0.68, 0.84),
		"sun": Color(1.0, 0.86, 0.66), "energy": 1.35,
		"sky_top": Color(0.08, 0.54, 0.94), "sky_hor": Color(0.78, 0.94, 1.0),
		"fog": Color(0.34, 0.62, 0.78), "fog_density": 0.0035,
		"spawn": Vector3(0.0, 0.25, 19.0),
	},
	{
		"id": "West_City", "loc_id": "LOC_DB_WESTCITY", "tex": "west_city", "size": 76.0,
		"water": false, "water_y": -2.0, "water_size": Vector2(1, 1),
		"water_deep": Color(0.02, 0.16, 0.28), "water_shallow": Color(0.08, 0.48, 0.60),
		"sun": Color(0.86, 0.93, 1.0), "energy": 1.38,
		"sky_top": Color(0.12, 0.56, 0.94), "sky_hor": Color(0.86, 0.95, 1.0),
		"fog": Color(0.46, 0.64, 0.78), "fog_density": 0.0035,
		"spawn": Vector3(0.0, 0.25, 14.0),
	},
	{
		"id": "Foosha_Village", "loc_id": "LOC_OP_FOOSHA", "tex": "foosha", "size": 60.0,
		"water": true, "water_y": -0.35, "water_size": Vector2(64, 64),
		"water_deep": Color(0.03, 0.30, 0.58), "water_shallow": Color(0.10, 0.66, 0.86),
		"sun": Color(1.0, 0.90, 0.70), "energy": 1.28,
		"sky_top": Color(0.14, 0.58, 0.96), "sky_hor": Color(0.86, 0.96, 1.0),
		"fog": Color(0.58, 0.76, 0.86), "fog_density": 0.0035,
		"spawn": Vector3(0.0, 0.25, 12.0),
	},
	{
		"id": "Alabasta_Desert_City", "loc_id": "LOC_OP_ALABASTA", "tex": "alabasta", "size": 76.0,
		"water": false, "water_y": -2.0, "water_size": Vector2(1, 1),
		"water_deep": Color(0.02, 0.16, 0.28), "water_shallow": Color(0.08, 0.48, 0.60),
		"sun": Color(1.0, 0.82, 0.54), "energy": 1.48,
		"sky_top": Color(0.82, 0.56, 0.26), "sky_hor": Color(0.98, 0.86, 0.62),
		"fog": Color(0.82, 0.66, 0.42), "fog_density": 0.0045,
		"spawn": Vector3(0.0, 0.25, 16.0),
	},
	{
		"id": "Namek_Landscape", "loc_id": "LOC_DB_NAMEK", "tex": "namek", "size": 80.0,
		"water": true, "water_y": -0.35, "water_size": Vector2(82, 82),
		"water_deep": Color(0.03, 0.38, 0.36), "water_shallow": Color(0.14, 0.80, 0.68),
		"sun": Color(0.70, 0.96, 0.78), "energy": 1.35,
		"sky_top": Color(0.12, 0.64, 0.42), "sky_hor": Color(0.60, 0.94, 0.72),
		"fog": Color(0.32, 0.64, 0.54), "fog_density": 0.0045,
		"spawn": Vector3(0.0, 0.25, 14.0),
	},
	{
		"id": "Baratie_Floating_Restaurant", "loc_id": "LOC_OP_BARATIE", "tex": "baratie", "size": 80.0,
		"water": true, "water_y": -0.10, "water_size": Vector2(86, 86),
		"water_deep": Color(0.02, 0.22, 0.48), "water_shallow": Color(0.08, 0.58, 0.82),
		"sun": Color(0.82, 0.91, 1.0), "energy": 1.30,
		"sky_top": Color(0.08, 0.54, 0.96), "sky_hor": Color(0.80, 0.95, 1.0),
		"fog": Color(0.24, 0.52, 0.74), "fog_density": 0.0035,
		"spawn": Vector3(0.0, 2.65, 6.0),
	},
]

var _done := false

func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	var shader := load(WATER_SHADER_PATH) as Shader
	if shader == null:
		push_error("Missing water shader: " + WATER_SHADER_PATH)
		quit(1)
		return true
	var ok_count := 0
	for cfg: Dictionary in WORLD_DEFS:
		if _build_world(cfg, shader):
			ok_count += 1
	print("ANU v7 BUILD COMPLETE: %d / %d worlds generated." % [ok_count, WORLD_DEFS.size()])
	quit(0 if ok_count == WORLD_DEFS.size() else 1)
	return true

func _build_terrain_material(wid: String, tex_prefix: String) -> Dictionary:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/worlds/materials/"))
	var sm := StandardMaterial3D.new()
	sm.resource_name = wid + "_v5_PBR"
	sm.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	sm.specular_mode = BaseMaterial3D.SPECULAR_TOON
	sm.uv1_triplanar = true
	sm.uv1_world_triplanar = true
	sm.uv1_scale = Vector3(0.09, 0.09, 0.09)
	sm.roughness = 0.92

	var v5_dir: String = V5_TEX_DIR + wid + "/"
	var maps_bound: Array[String] = []

	var p_alb4k: String = v5_dir + "T_" + wid + "_Albedo_4K.png"
	var p_alb2k: String = v5_dir + "T_" + wid + "_Albedo_2K.png"
	var p_nrm2k: String = v5_dir + "T_" + wid + "_Normal_2K.png"
	var p_rgh2k: String = v5_dir + "T_" + wid + "_Roughness_2K.png"
	var p_hgt2k: String = v5_dir + "T_" + wid + "_Height_2K.png"
	var p_msk2k: String = v5_dir + "T_" + wid + "_DetailMask_2K.png"

	if ResourceLoader.exists(p_alb4k):
		sm.albedo_texture = load(p_alb4k)
		maps_bound.append("4K_Albedo")
	if ResourceLoader.exists(p_nrm2k):
		sm.normal_enabled = true
		sm.normal_texture = load(p_nrm2k)
		sm.normal_scale = 0.92
		maps_bound.append("2K_Normal")
	if ResourceLoader.exists(p_rgh2k):
		sm.roughness_texture = load(p_rgh2k)
		maps_bound.append("2K_Roughness")
	if ResourceLoader.exists(p_hgt2k):
		sm.heightmap_enabled = true
		sm.heightmap_texture = load(p_hgt2k)
		sm.heightmap_scale = 2.4
		sm.heightmap_deep_parallax = true
		sm.heightmap_min_layers = 4
		sm.heightmap_max_layers = 12
		maps_bound.append("2K_Height")
	if ResourceLoader.exists(p_msk2k):
		sm.detail_enabled = true
		sm.detail_mask = load(p_msk2k)
		maps_bound.append("2K_DetailMask")
	if ResourceLoader.exists(p_alb2k):
		sm.detail_enabled = true
		sm.detail_albedo = load(p_alb2k)
		sm.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MIX
		maps_bound.append("2K_Albedo_Detail")

	var mat_path: String = "res://assets/worlds/materials/" + wid + "_v5_PBR.tres"
	ResourceSaver.save(sm, mat_path)
	var saved_mat := load(mat_path) as StandardMaterial3D
	return {"mat": saved_mat if saved_mat != null else sm, "used_v5": maps_bound.size() == 6, "maps": maps_bound}

func _build_world(cfg: Dictionary, shader: Shader) -> bool:
	var wid: String = str(cfg["id"])
	var sz: float = float(cfg["size"])
	var tex_prefix: String = str(cfg["tex"])
	var base_path: String = ASSETS_DIR + wid + ".glb"
	var detail_path: String = ASSETS_DIR + wid + "_Detail.glb"

	var base_pack := load(base_path) as PackedScene
	var detail_pack := load(detail_path) as PackedScene
	if base_pack == null or detail_pack == null:
		push_error("Missing v4/v6 GLB for " + wid)
		return false

	var scene := Node3D.new()
	scene.name = wid
	scene.set_meta("anu_world_id", wid)
	scene.set_meta("anu_world_version", "7.0")

	# 1. WorldEnvironment (Sky, Ambient, Filmic Tonemap, Fog & Glow)
	var env_node := WorldEnvironment.new()
	env_node.name = "WorldEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = cfg["sky_top"]
	sky_mat.sky_horizon_color = cfg["sky_hor"]
	sky_mat.ground_bottom_color = (cfg["fog"] as Color).darkened(0.32)
	sky_mat.ground_horizon_color = cfg["sky_hor"]
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = (cfg["sun"] as Color).lightened(0.18)
	env.ambient_light_energy = 0.58
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.36
	env.fog_enabled = true
	env.fog_light_color = cfg["fog"]
	env.fog_density = float(cfg["fog_density"])
	env_node.environment = env
	scene.add_child(env_node)
	env_node.owner = scene

	# 2. KeyLight (Android 65m shadow cap) + SoftFill
	var sun := DirectionalLight3D.new()
	sun.name = "KeyLight"
	sun.rotation_degrees = Vector3(-46.0, -32.0, 0.0)
	sun.light_color = cfg["sun"]
	sun.light_energy = float(cfg["energy"])
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 65.0
	sun.shadow_bias = 0.06
	scene.add_child(sun)
	sun.owner = scene

	var fill := OmniLight3D.new()
	fill.name = "SoftFill"
	fill.position = Vector3(0.0, 14.0, 16.0)
	fill.light_color = (cfg["sun"] as Color).lightened(0.30)
	fill.light_energy = 0.52
	fill.omni_range = 46.0
	fill.shadow_enabled = false
	scene.add_child(fill)
	fill.owner = scene

	# 3. PBR Terrain Material (v5.0 auto-bind with v3.0 fallback)
	var mat_info := _build_terrain_material(wid, tex_prefix)
	var terrain_mat: StandardMaterial3D = mat_info["mat"]

	# 4. Instantiate v4.0 Base Geometry (rotate -90 deg X: Z-up -> Y-up)
	var base := base_pack.instantiate() as Node3D
	base.name = "WorldGeometry"
	base.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	scene.add_child(base)
	base.owner = scene
	_set_owner_recursive(base, scene)
	var base_stats := _process_base_meshes(base, scene, wid, terrain_mat)

	# 5. Instantiate v6.0 Detail Pass (rotate -90 deg X, NO unnecessary collisions, Android cull distance)
	var details := detail_pack.instantiate() as Node3D
	details.name = "EnvironmentDetails"
	details.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	scene.add_child(details)
	details.owner = scene
	_set_owner_recursive(details, scene)
	var det_count := _optimize_detail_meshes(details)

	# 6. Stylized Water Shader (v7.0) with per-world height, size & anime colors
	if bool(cfg["water"]):
		var water := MeshInstance3D.new()
		water.name = "StylizedWater"
		var plane := PlaneMesh.new()
		plane.size = cfg["water_size"]
		plane.subdivide_width = 36
		plane.subdivide_depth = 36
		water.mesh = plane
		water.position = Vector3(0.0, float(cfg["water_y"]), 0.0)
		water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var wmat := ShaderMaterial.new()
		wmat.shader = shader
		wmat.set_shader_parameter("deep_color", cfg["water_deep"])
		wmat.set_shader_parameter("shallow_color", cfg["water_shallow"])
		wmat.set_shader_parameter("wave_speed", 0.55)
		wmat.set_shader_parameter("wave_height", 0.045)
		wmat.set_shader_parameter("foam_strength", 0.30)
		water.material_override = wmat
		scene.add_child(water)
		water.owner = scene

	# 7. Ground safety collider + 4 WorldBorders
	var ground_body := StaticBody3D.new()
	ground_body.name = "GroundCollision"
	ground_body.collision_layer = 1
	ground_body.collision_mask = 1
	var gshape := CollisionShape3D.new()
	gshape.name = "GroundShape"
	var gbox := BoxShape3D.new()
	gbox.size = Vector3(sz + 4.0, 0.6, sz + 4.0)
	gshape.shape = gbox
	ground_body.position = Vector3(0.0, -0.35, 0.0)
	ground_body.add_child(gshape)
	scene.add_child(ground_body)
	ground_body.owner = scene
	gshape.owner = scene

	var borders := Node3D.new()
	borders.name = "WorldBorders"
	scene.add_child(borders)
	borders.owner = scene
	var half: float = (sz * 0.5) - 0.8
	for wd in [
		["NorthBorder", Vector3(0.0, 6.0, -half), Vector3(sz, 16.0, 1.2)],
		["SouthBorder", Vector3(0.0, 6.0, half), Vector3(sz, 16.0, 1.2)],
		["WestBorder", Vector3(-half, 6.0, 0.0), Vector3(1.2, 16.0, sz)],
		["EastBorder", Vector3(half, 6.0, 0.0), Vector3(1.2, 16.0, sz)],
	]:
		var wb := StaticBody3D.new()
		wb.name = wd[0]
		wb.position = wd[1]
		wb.collision_layer = 1
		wb.collision_mask = 1
		var ws := CollisionShape3D.new()
		ws.name = "Shape"
		var wbox := BoxShape3D.new()
		wbox.size = wd[2]
		ws.shape = wbox
		wb.add_child(ws)
		borders.add_child(wb)
		wb.owner = scene
		ws.owner = scene

	# 8. PlayerSpawn & PortalMarkers
	var spawn := Marker3D.new()
	spawn.name = "PlayerSpawn"
	spawn.position = cfg["spawn"]
	scene.add_child(spawn)
	spawn.owner = scene

	var portal_root := Node3D.new()
	portal_root.name = "PortalMarkers"
	scene.add_child(portal_root)
	portal_root.owner = scene
	for i in range(4):
		var mk := Marker3D.new()
		mk.name = "Portal_" + str(i + 1)
		var ang: float = TAU * float(i) / 4.0
		var r: float = minf(18.0, half - 4.0)
		mk.position = Vector3(cos(ang) * r, 0.4, sin(ang) * r)
		mk.set_meta("anu_portal_slot", i + 1)
		portal_root.add_child(mk)
		mk.owner = scene

	# 9. NavigationRegion3D + Real Baked NavigationMesh
	var nav := NavigationRegion3D.new()
	nav.name = "NavigationRegion3D"
	var navmesh := NavigationMesh.new()
	navmesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	navmesh.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	navmesh.geometry_collision_mask = 1
	navmesh.agent_height = 1.8
	navmesh.agent_radius = 0.50
	navmesh.agent_max_climb = 0.60
	navmesh.agent_max_slope = 45.0
	navmesh.cell_size = 0.25
	navmesh.cell_height = 0.20
	navmesh.filter_walkable_low_height_spans = true
	navmesh.filter_ledge_spans = true
	navmesh.filter_low_hanging_obstacles = true
	nav.navigation_mesh = navmesh
	scene.add_child(nav)
	nav.owner = scene

	root.add_child(scene)
	var src_data := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(navmesh, src_data, scene)
	NavigationServer3D.bake_from_source_geometry_data(navmesh, src_data)
	var poly_count: int = navmesh.get_polygon_count()

	var packed := PackedScene.new()
	var err: Error = packed.pack(scene)
	root.remove_child(scene)
	scene.free()

	if err != OK:
		push_error("Pack failed for " + wid)
		return false
	var out_path: String = OUTPUT_DIR + wid + ".tscn"
	var serr: Error = ResourceSaver.save(packed, out_path)
	if serr != OK:
		push_error("Save failed for " + out_path)
		return false

	print("BUILT v7 %-28s | base=%3d | detail=%3d | colliders=%3d | nav_polys=%4d | tex=%s" % [
		wid, base_stats["meshes"], det_count, base_stats["colliders"], poly_count, ",".join(mat_info["maps"])
	])
	return poly_count > 0

func _set_owner_recursive(node: Node, owner_root: Node) -> void:
	for child in node.get_children():
		child.owner = owner_root
		_set_owner_recursive(child, owner_root)

func _process_base_meshes(node: Node, owner_root: Node, wid: String, terrain_mat: Material) -> Dictionary:
	var meshes := 0
	var colliders := 0
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			meshes += 1
			var aabb := mi.mesh.get_aabb()
			var is_base_ground: bool = (mi.name == "obj_0") or (aabb.size.x > 36.0 and aabb.size.y > 36.0 and aabb.size.z < 3.0)
			if is_base_ground:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if wid != "Baratie_Floating_Restaurant":
					mi.material_override = terrain_mat
			elif wid == "Baratie_Floating_Restaurant" and aabb.size.x > 10.0 and aabb.size.y > 8.0 and aabb.size.z < 3.0:
				mi.material_override = terrain_mat

			var sb := StaticBody3D.new()
			sb.name = mi.name + "_StaticBody"
			sb.collision_layer = 1
			sb.collision_mask = 1
			var cs := CollisionShape3D.new()
			cs.name = "Shape"
			cs.shape = mi.mesh.create_trimesh_shape()
			sb.add_child(cs)
			mi.add_child(sb)
			sb.owner = owner_root
			cs.owner = owner_root
			colliders += 1
	for c in node.get_children():
		var sub := _process_base_meshes(c, owner_root, wid, terrain_mat)
		meshes += sub["meshes"]
		colliders += sub["colliders"]
	return {"meshes": meshes, "colliders": colliders}

func _optimize_detail_meshes(node: Node) -> int:
	var cnt := 0
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			cnt += 1
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 62.0
			mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	for c in node.get_children():
		cnt += _optimize_detail_meshes(c)
	return cnt
