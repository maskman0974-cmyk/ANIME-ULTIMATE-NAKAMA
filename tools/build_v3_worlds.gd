extends SceneTree
## Headless Godot 4.3 World Builder & NavMesh Baker for ANU World Integration v3.0
## Builds all 8 playable .tscn world scenes into res://worlds/anu_v3/

const ROOT := "res://assets/worlds/anu_v2/"
const OUT := "res://worlds/anu_v3/"
const TEX := "res://assets/worlds/anu_v3/textures/"

var configs: Array[Dictionary] = [
	{
		"id": "Nexus_Hub",
		"loc_id": "LOC_NEXUS",
		"size": 52.0,
		"tex": "nexus",
		"sun": Color(0.72, 0.66, 0.98),
		"sky_top": Color(0.14, 0.10, 0.36),
		"sky_hor": Color(0.62, 0.44, 0.82),
		"energy": 1.25,
		"fog": Color(0.14, 0.11, 0.28),
		"fog_density": 0.005,
		"spawn": Vector3(0.0, 0.15, 13.5),
		"water_objs": [],
		"deck_objs": [],
		"links": [
			[Vector3(0.0, 0.05, 11.5), Vector3(0.0, 0.60, 8.5)],
			[Vector3(0.0, 0.05, -11.5), Vector3(0.0, 0.60, -8.5)],
			[Vector3(11.5, 0.05, 0.0), Vector3(8.5, 0.60, 0.0)],
			[Vector3(-11.5, 0.05, 0.0), Vector3(-8.5, 0.60, 0.0)],
		],
	},
	{
		"id": "Land_of_Waves",
		"loc_id": "LOC_NAR_WAVES",
		"size": 64.0,
		"tex": "waves",
		"sun": Color(1.0, 0.90, 0.74),
		"sky_top": Color(0.32, 0.50, 0.66),
		"sky_hor": Color(0.76, 0.86, 0.92),
		"energy": 1.25,
		"fog": Color(0.56, 0.70, 0.76),
		"fog_density": 0.007,
		"spawn": Vector3(0.0, 0.15, 16.0),
		"water_objs": ["obj_15"],
		"deck_objs": [],
		"links": [
			[Vector3(-16.0, 0.08, 0.0), Vector3(-8.0, 0.50, 0.0)],
			[Vector3(16.0, 0.08, 0.0), Vector3(8.0, 0.50, 0.0)],
		],
	},
	{
		"id": "Arlong_Park",
		"loc_id": "LOC_OP_ARLONG",
		"size": 58.0,
		"tex": "arlong",
		"sun": Color(1.0, 0.86, 0.66),
		"sky_top": Color(0.08, 0.54, 0.94),
		"sky_hor": Color(0.78, 0.94, 1.0),
		"energy": 1.35,
		"fog": Color(0.34, 0.62, 0.78),
		"fog_density": 0.004,
		"spawn": Vector3(0.0, 0.15, 18.0),
		"water_objs": ["obj_7"],
		"deck_objs": [],
		"links": [
			[Vector3(0.0, 0.05, 16.5), Vector3(0.0, 1.25, 9.5)],
			[Vector3(0.0, 0.05, -16.5), Vector3(0.0, 1.25, -9.5)],
		],
	},
	{
		"id": "West_City",
		"loc_id": "LOC_DB_WESTCITY",
		"size": 64.0,
		"tex": "west_city",
		"sun": Color(0.84, 0.92, 1.0),
		"sky_top": Color(0.12, 0.56, 0.94),
		"sky_hor": Color(0.86, 0.95, 1.0),
		"energy": 1.40,
		"fog": Color(0.46, 0.64, 0.78),
		"fog_density": 0.004,
		"spawn": Vector3(0.0, 0.15, 12.0),
		"water_objs": [],
		"deck_objs": [],
		"links": [],
	},
	{
		"id": "Foosha_Village",
		"loc_id": "LOC_OP_FOOSHA",
		"size": 48.0,
		"tex": "foosha",
		"sun": Color(1.0, 0.90, 0.70),
		"sky_top": Color(0.14, 0.58, 0.96),
		"sky_hor": Color(0.86, 0.96, 1.0),
		"energy": 1.28,
		"fog": Color(0.58, 0.76, 0.86),
		"fog_density": 0.004,
		"spawn": Vector3(0.0, 0.15, 11.0),
		"water_objs": [],
		"deck_objs": [],
		"links": [],
	},
	{
		"id": "Alabasta_Desert_City",
		"loc_id": "LOC_OP_ALABASTA",
		"size": 60.0,
		"tex": "alabasta",
		"sun": Color(1.0, 0.82, 0.54),
		"sky_top": Color(0.82, 0.56, 0.26),
		"sky_hor": Color(0.98, 0.86, 0.62),
		"energy": 1.48,
		"fog": Color(0.82, 0.66, 0.42),
		"fog_density": 0.005,
		"spawn": Vector3(0.0, 0.15, 15.0),
		"water_objs": [],
		"deck_objs": [],
		"links": [
			[Vector3(0.0, 0.05, 10.0), Vector3(0.0, 0.85, 4.0)],
		],
	},
	{
		"id": "Namek_Landscape",
		"loc_id": "LOC_DB_NAMEK",
		"size": 64.0,
		"tex": "namek",
		"sun": Color(0.70, 0.96, 0.78),
		"sky_top": Color(0.12, 0.64, 0.42),
		"sky_hor": Color(0.60, 0.94, 0.72),
		"energy": 1.35,
		"fog": Color(0.32, 0.64, 0.54),
		"fog_density": 0.005,
		"spawn": Vector3(0.0, 0.15, 12.0),
		"water_objs": [],
		"deck_objs": [],
		"links": [],
	},
	{
		"id": "Baratie_Floating_Restaurant",
		"loc_id": "LOC_OP_BARATIE",
		"size": 54.0,
		"tex": "baratie",
		"sun": Color(0.80, 0.90, 1.0),
		"sky_top": Color(0.08, 0.54, 0.96),
		"sky_hor": Color(0.80, 0.95, 1.0),
		"energy": 1.30,
		"fog": Color(0.24, 0.52, 0.74),
		"fog_density": 0.004,
		"spawn": Vector3(0.0, 2.55, 5.5),
		"water_objs": ["obj_0"],
		"deck_objs": ["obj_1", "obj_2", "obj_4"],
		"links": [
			[Vector3(-7.0, 1.85, 0.0), Vector3(-4.0, 2.45, 0.0)],
			[Vector3(7.0, 1.85, 0.0), Vector3(4.0, 2.45, 0.0)],
		],
	},
]

var _shared_mats: Dictionary = {}

var _done := false

func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var ok_count := 0
	for cfg: Dictionary in configs:
		if _build_world(cfg):
			ok_count += 1
	print("ANU v3 BUILD COMPLETE: %d / %d worlds generated." % [ok_count, configs.size()])
	quit(0 if ok_count == configs.size() else 1)
	return true

func _build_world(cfg: Dictionary) -> bool:
	var wid: String = str(cfg["id"])
	var sz: float = float(cfg["size"])
	var tex_prefix: String = str(cfg["tex"])
	var map_path: String = ROOT + wid + ".glb"
	if not ResourceLoader.exists(map_path):
		push_error("Missing map GLB: " + map_path)
		return false

	var scene := Node3D.new()
	scene.name = wid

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
	env.glow_intensity = 0.38
	env.glow_bloom = 0.12
	env.fog_enabled = true
	env.fog_light_color = cfg["fog"]
	env.fog_density = float(cfg.get("fog_density", 0.005))
	env_node.environment = env
	scene.add_child(env_node)
	env_node.owner = scene

	# 2. Directional KeyLight (Android-tuned shadow distance) + Warm SoftFill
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
	fill.position = Vector3(0.0, 12.0, 14.0)
	fill.light_color = (cfg["sun"] as Color).lightened(0.32)
	fill.light_energy = 0.55
	fill.omni_range = 42.0
	fill.shadow_enabled = false
	scene.add_child(fill)
	fill.owner = scene

	# 3. Painted Terrain PBR Material (albedo + normal + roughness)
	var terrain_mat := StandardMaterial3D.new()
	terrain_mat.resource_name = tex_prefix + "_terrain_pbr"
	var alb_path: String = TEX + tex_prefix + "_painted_albedo.png"
	var nrm_path: String = TEX + tex_prefix + "_painted_normal.png"
	var rgh_path: String = TEX + tex_prefix + "_roughness.png"
	if ResourceLoader.exists(alb_path):
		terrain_mat.albedo_texture = load(alb_path)
	if ResourceLoader.exists(nrm_path):
		terrain_mat.normal_enabled = true
		terrain_mat.normal_texture = load(nrm_path)
		terrain_mat.normal_scale = 0.85
	if ResourceLoader.exists(rgh_path):
		terrain_mat.roughness = 0.90
		terrain_mat.roughness_texture = load(rgh_path)
	terrain_mat.uv1_triplanar = true
	terrain_mat.uv1_world_triplanar = true
	terrain_mat.uv1_scale = Vector3(0.14, 0.14, 0.14)

	var water_mat := StandardMaterial3D.new()
	water_mat.resource_name = tex_prefix + "_stylized_water"
	water_mat.albedo_color = Color(0.10, 0.54, 0.80, 0.88) if wid != "Namek_Landscape" else Color(0.14, 0.72, 0.66, 0.88)
	water_mat.roughness = 0.16
	water_mat.metallic = 0.18
	water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	# 4. Instantiate GLB & Fix Z-up -> Y-up (-90 deg X)
	var imported := load(map_path) as PackedScene
	var map_instance := imported.instantiate()
	map_instance.name = "EnvironmentGeometry"
	if map_instance is Node3D:
		(map_instance as Node3D).rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	scene.add_child(map_instance)
	map_instance.owner = scene
	_set_owner_recursive(map_instance, scene)

	var water_objs: Array = cfg.get("water_objs", [])
	var deck_objs: Array = cfg.get("deck_objs", [])
	var mesh_count := _process_glb_meshes(map_instance, scene, wid, terrain_mat, water_mat, water_objs, deck_objs)

	# 5. Safety Ground Collision Slab (prevents any fall-through at y=0)
	var ground_body := StaticBody3D.new()
	ground_body.name = "GroundCollision"
	ground_body.collision_layer = 1
	ground_body.collision_mask = 1
	var ground_shape := CollisionShape3D.new()
	ground_shape.name = "GroundShape"
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(sz + 4.0, 0.6, sz + 4.0)
	ground_shape.shape = box_shape
	ground_body.position = Vector3(0.0, -0.32, 0.0)
	ground_body.add_child(ground_shape)
	scene.add_child(ground_body)
	ground_body.owner = scene
	ground_shape.owner = scene

	# 6. Playable World Borders (4 invisible perimeter walls)
	var borders := Node3D.new()
	borders.name = "WorldBorders"
	scene.add_child(borders)
	borders.owner = scene
	var half: float = (sz * 0.5) - 0.6
	var wall_defs := [
		["NorthBorder", Vector3(0.0, 6.0, -half), Vector3(sz, 14.0, 1.2)],
		["SouthBorder", Vector3(0.0, 6.0, half), Vector3(sz, 14.0, 1.2)],
		["WestBorder", Vector3(-half, 6.0, 0.0), Vector3(1.2, 14.0, sz)],
		["EastBorder", Vector3(half, 6.0, 0.0), Vector3(1.2, 14.0, sz)],
	]
	for wd in wall_defs:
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

	# 7. Modular Visual Dressing (anime landmarks, vegetation, lights, street details)
	var dressing := Node3D.new()
	dressing.name = "WorldDressing"
	scene.add_child(dressing)
	dressing.owner = scene
	_add_world_dressing(dressing, scene, wid, sz)

	# 8. PlayerSpawn Marker3D
	var spawn_marker := Marker3D.new()
	spawn_marker.name = "PlayerSpawn"
	spawn_marker.position = cfg["spawn"]
	scene.add_child(spawn_marker)
	spawn_marker.owner = scene

	# 9. NavigationRegion3D + Real Baked NavigationMesh + NavigationLink3D
	var nav := NavigationRegion3D.new()
	nav.name = "NavigationRegion3D"
	var navmesh := NavigationMesh.new()
	navmesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	navmesh.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	navmesh.geometry_collision_mask = 1
	navmesh.agent_height = 1.8
	navmesh.agent_radius = 0.45
	navmesh.agent_max_climb = 0.55
	navmesh.agent_max_slope = 45.0
	navmesh.cell_size = 0.35
	navmesh.cell_height = 0.20
	navmesh.filter_walkable_low_height_spans = true
	navmesh.filter_ledge_spans = true
	navmesh.filter_low_hanging_obstacles = true
	nav.navigation_mesh = navmesh
	scene.add_child(nav)
	nav.owner = scene

	# Add NavigationLink3D connectors for bridges/dais/decks
	var links: Array = cfg.get("links", [])
	for li in range(links.size()):
		var lpair: Array = links[li]
		var link := NavigationLink3D.new()
		link.name = "NavLink_%d" % li
		link.start_position = lpair[0]
		link.end_position = lpair[1]
		link.bidirectional = true
		scene.add_child(link)
		link.owner = scene

	# Temporarily mount in SceneTree so NavigationServer3D can parse & bake real polygons
	root.add_child(scene)
	var src_data := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(navmesh, src_data, scene)
	NavigationServer3D.bake_from_source_geometry_data(navmesh, src_data)
	var poly_count: int = navmesh.get_polygon_count()
	var vert_count: int = navmesh.get_vertices().size()

	# Save packed scene
	var packed := PackedScene.new()
	var err: Error = packed.pack(scene)
	root.remove_child(scene)
	scene.free()

	if err != OK:
		push_error("Failed to pack " + wid + " err=" + str(err))
		return false
	var out_path: String = OUT + wid + ".tscn"
	var serr: Error = ResourceSaver.save(packed, out_path)
	if serr != OK:
		push_error("Failed to save " + out_path + " err=" + str(serr))
		return false

	print("BUILT %-28s | meshes=%2d | nav_polys=%4d | nav_verts=%4d | saved=%s" % [wid, mesh_count, poly_count, vert_count, out_path])
	return poly_count > 0

func _set_owner_recursive(node: Node, owner_root: Node) -> void:
	for child in node.get_children():
		child.owner = owner_root
		_set_owner_recursive(child, owner_root)

func _process_glb_meshes(node: Node, owner_root: Node, wid: String, terrain_mat: Material, water_mat: Material, water_objs: Array, deck_objs: Array) -> int:
	var count := 0
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			count += 1
			var mname: String = mi.name
			# Apply painted terrain PBR material directly to base ground (zero duplicate plane, zero Z-fighting!)
			if mname == "obj_0":
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if water_objs.has(mname):
					mi.material_override = water_mat
				else:
					mi.material_override = terrain_mat
			elif water_objs.has(mname):
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.material_override = water_mat
				# Nudge slightly up along local Z (which is world +Y after -90 X rot) to guarantee zero Z-fighting
				mi.position.z += 0.03
			elif deck_objs.has(mname):
				mi.material_override = terrain_mat
			else:
				# Ensure existing GLB materials look crisp and vibrant in GL Compatibility
				for s in range(mi.mesh.get_surface_count()):
					var m: Material = mi.get_active_material(s)
					if m is StandardMaterial3D:
						var sm := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
						sm.roughness = clampf(sm.roughness, 0.35, 0.92)
						mi.set_surface_override_material(s, sm)

			# Add static trimesh collision on layer 1 (skip thin water sheets so water isn't walkable rock)
			if not water_objs.has(mname) or mname == "obj_0":
				var body := StaticBody3D.new()
				body.name = mname + "_StaticBody"
				body.collision_layer = 1
				body.collision_mask = 1
				var shape_node := CollisionShape3D.new()
				shape_node.name = "TrimeshShape"
				shape_node.shape = mi.mesh.create_trimesh_shape()
				body.add_child(shape_node)
				mi.add_child(body)
				body.owner = owner_root
				shape_node.owner = owner_root
	for child in node.get_children():
		count += _process_glb_meshes(child, owner_root, wid, terrain_mat, water_mat, water_objs, deck_objs)
	return count

func _get_mat(col: Color, emissive: bool = false, rough: float = 0.78) -> StandardMaterial3D:
	var key := "%s_%s_%.2f" % [col.to_html(false), str(emissive), rough]
	if _shared_mats.has(key):
		return _shared_mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	if emissive:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = 1.65
	_shared_mats[key] = m
	return m

func _add_prop_box(parent: Node3D, owner_root: Node, pos: Vector3, sz: Vector3, col: Color, emissive: bool = false, solid: bool = false, cull_dist: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = sz
	mi.mesh = b
	mi.position = pos
	mi.material_override = _get_mat(col, emissive)
	if cull_dist > 0.0:
		mi.visibility_range_end = cull_dist
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.owner = owner_root
	if solid:
		var sb := StaticBody3D.new()
		sb.collision_layer = 1
		sb.collision_mask = 1
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = sz
		cs.shape = bs
		sb.add_child(cs)
		mi.add_child(sb)
		sb.owner = owner_root
		cs.owner = owner_root
	return mi

func _add_prop_cyl(parent: Node3D, owner_root: Node, pos: Vector3, rad: float, h: float, col: Color, emissive: bool = false, solid: bool = false, cull_dist: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = rad
	c.bottom_radius = rad
	c.height = h
	c.radial_segments = 10
	mi.mesh = c
	mi.position = pos
	mi.material_override = _get_mat(col, emissive)
	if cull_dist > 0.0:
		mi.visibility_range_end = cull_dist
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.owner = owner_root
	if solid:
		var sb := StaticBody3D.new()
		sb.collision_layer = 1
		sb.collision_mask = 1
		var cs := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = rad
		cyl.height = h
		cs.shape = cyl
		sb.add_child(cs)
		mi.add_child(sb)
		sb.owner = owner_root
		cs.owner = owner_root
	return mi

func _add_prop_sphere(parent: Node3D, owner_root: Node, pos: Vector3, rad: float, col: Color, emissive: bool = false, cull_dist: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = rad
	s.height = rad * 2.0
	s.radial_segments = 10
	s.rings = 6
	mi.mesh = s
	mi.position = pos
	mi.material_override = _get_mat(col, emissive)
	if cull_dist > 0.0:
		mi.visibility_range_end = cull_dist
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.owner = owner_root
	return mi

func _add_tree(parent: Node3D, owner_root: Node, pos: Vector3, trunk_col: Color, leaf_col: Color, height: float = 4.2) -> void:
	_add_prop_cyl(parent, owner_root, pos + Vector3(0, height * 0.35, 0), 0.24, height * 0.7, trunk_col, false, true, 58.0)
	_add_prop_sphere(parent, owner_root, pos + Vector3(0, height * 0.85, 0), height * 0.34, leaf_col, false, 62.0)

func _add_lantern(parent: Node3D, owner_root: Node, pos: Vector3, glow_col: Color) -> void:
	_add_prop_cyl(parent, owner_root, pos + Vector3(0, 1.4, 0), 0.10, 2.8, Color(0.22, 0.20, 0.24), false, false, 48.0)
	_add_prop_sphere(parent, owner_root, pos + Vector3(0, 2.95, 0), 0.28, glow_col, true, 52.0)

func _add_world_dressing(parent: Node3D, owner_root: Node, wid: String, sz: float) -> void:
	var half: float = sz * 0.5 - 4.0
	match wid:
		"Nexus_Hub":
			# Glowing dimensional crystals & floating beacon rings around the perimeter
			var cols := [Color(0.22, 0.82, 1.0), Color(1.0, 0.58, 0.18), Color(0.95, 0.28, 0.72), Color(0.32, 0.96, 0.56)]
			for i in range(8):
				var ang: float = float(i) * TAU / 8.0
				var p := Vector3(cos(ang) * 19.5, 0.0, sin(ang) * 19.5)
				var c: Color = cols[i % cols.size()]
				_add_prop_cyl(parent, owner_root, p + Vector3(0, 2.2, 0), 0.55, 4.4, Color(0.18, 0.18, 0.32), false, true)
				_add_prop_sphere(parent, owner_root, p + Vector3(0, 5.1, 0), 0.65, c, true)
		"Land_of_Waves":
			# Misty coastal pine trees + Great Bridge lanterns
			for x in [-22.0, -14.0, 14.0, 22.0]:
				_add_tree(parent, owner_root, Vector3(x, 0.0, -22.0), Color(0.34, 0.24, 0.16), Color(0.14, 0.36, 0.22), 5.2)
				_add_tree(parent, owner_root, Vector3(x, 0.0, 22.0), Color(0.34, 0.24, 0.16), Color(0.16, 0.40, 0.24), 4.8)
			for x in [-12.0, -4.0, 4.0, 12.0]:
				_add_lantern(parent, owner_root, Vector3(x, 0.0, 12.5), Color(1.0, 0.86, 0.48))
		"Arlong_Park":
			# Tropical palm trees & shark-pirate torch sconces
			for p in [Vector3(-21, 0, -21), Vector3(21, 0, -21), Vector3(-21, 0, 20), Vector3(21, 0, 20), Vector3(-22, 0, 0), Vector3(22, 0, 0)]:
				_add_tree(parent, owner_root, p, Color(0.46, 0.32, 0.18), Color(0.14, 0.58, 0.24), 5.4)
			for x in [-8.0, 8.0]:
				_add_lantern(parent, owner_root, Vector3(x, 0.0, 19.5), Color(1.0, 0.52, 0.16))
		"West_City":
			# Futuristic Capsule Corp boulevard lamps & manicured city trees
			for x in [-16.0, -6.0, 6.0, 16.0]:
				_add_lantern(parent, owner_root, Vector3(x, 0.0, 14.5), Color(0.32, 0.86, 1.0))
				_add_lantern(parent, owner_root, Vector3(x, 0.0, -14.5), Color(0.32, 0.86, 1.0))
			for p in [Vector3(-24, 0, -24), Vector3(24, 0, -24), Vector3(-24, 0, 24), Vector3(24, 0, 24)]:
				_add_tree(parent, owner_root, p, Color(0.38, 0.28, 0.18), Color(0.20, 0.62, 0.28), 4.4)
		"Foosha_Village":
			# East Blue village oak trees, wooden barrels & warm coastal lanterns
			for p in [Vector3(-17, 0, -17), Vector3(17, 0, -17), Vector3(-18, 0, 14), Vector3(18, 0, 14)]:
				_add_tree(parent, owner_root, p, Color(0.42, 0.28, 0.16), Color(0.18, 0.62, 0.24), 4.6)
			for x in [-6.5, 6.5]:
				_add_lantern(parent, owner_root, Vector3(x, 0.0, 9.0), Color(1.0, 0.84, 0.42))
			_add_prop_cyl(parent, owner_root, Vector3(-4.5, 0.45, 13.0), 0.42, 0.9, Color(0.54, 0.34, 0.18), false, true, 42.0)
			_add_prop_cyl(parent, owner_root, Vector3(-3.6, 0.45, 13.4), 0.42, 0.9, Color(0.50, 0.30, 0.16), false, true, 42.0)
		"Alabasta_Desert_City":
			# Desert oasis date palms, market canopies & sandstone torches
			for p in [Vector3(-21, 0, -20), Vector3(21, 0, -20), Vector3(-21, 0, 19), Vector3(21, 0, 19)]:
				_add_tree(parent, owner_root, p, Color(0.54, 0.38, 0.22), Color(0.24, 0.56, 0.22), 5.0)
			for x in [-9.0, 9.0]:
				_add_lantern(parent, owner_root, Vector3(x, 0.0, 14.0), Color(1.0, 0.72, 0.28))
			_add_prop_box(parent, owner_root, Vector3(-11.0, 2.4, 8.0), Vector3(3.6, 0.22, 2.4), Color(0.86, 0.24, 0.22), false, false, 52.0)
			_add_prop_box(parent, owner_root, Vector3(11.0, 2.4, 8.0), Vector3(3.6, 0.22, 2.4), Color(0.18, 0.48, 0.84), false, false, 52.0)
		"Namek_Landscape":
			# Iconic blue-foliage Ajisa trees & emerald Dragon Ball beacons
			for p in [Vector3(-22, 0, -20), Vector3(22, 0, -20), Vector3(-22, 0, 18), Vector3(22, 0, 18), Vector3(-16, 0, 2), Vector3(16, 0, -4)]:
				_add_tree(parent, owner_root, p, Color(0.76, 0.82, 0.74), Color(0.14, 0.48, 0.86), 5.0)
			for x in [-8.0, 8.0]:
				_add_prop_sphere(parent, owner_root, Vector3(x, 1.4, -14.0), 0.45, Color(0.24, 1.0, 0.62), true, 58.0)
		"Baratie_Floating_Restaurant":
			# Warm restaurant deck lanterns on the main ship deck
			for p in [Vector3(-5.5, 2.4, 5.5), Vector3(5.5, 2.4, 5.5), Vector3(-5.5, 2.4, -5.5), Vector3(5.5, 2.4, -5.5)]:
				_add_lantern(parent, owner_root, p, Color(1.0, 0.86, 0.45))
			# Stylized sea-foam buoyancy markers
			_add_prop_cyl(parent, owner_root, Vector3(-half, 0.1, 0), 0.5, 0.2, Color(0.82, 0.94, 1.0), false, false, 48.0)
