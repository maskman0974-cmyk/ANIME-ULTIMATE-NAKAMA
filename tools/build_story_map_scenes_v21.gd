extends SceneTree

# ==============================================================================
# Wraps the 4 new V21 Konoha-scale worlds into Godot 4.3 .tscn scenes with
# static trimesh collision, 4 borders, PlayerSpawn, calibrated Android GLES3
# Filmic lighting (shadow_distance <= 65m), and baked NavigationRegion3D.
# ==============================================================================

const WORLDS := [
	{
		"name": "Sabaody_Archipelago",
		"glb": "res://assets/worlds/anu_story_maps/Sabaody_Archipelago.glb",
		"tscn": "res://assets/worlds/anu_story_maps/scenes/Sabaody_Archipelago.tscn",
		"spawn": Vector3(0.0, 0.25, 58.0),
		"bx": 84.0, "bz": 84.0,
		"sky_top": Color(0.16, 0.50, 0.82), "sky_hor": Color(0.76, 0.88, 0.90),
		"sun_col": Color(1.0, 0.96, 0.86), "sun_energy": 0.98, "amb_energy": 0.40,
	},
	{
		"name": "Dressrosa",
		"glb": "res://assets/worlds/anu_story_maps/Dressrosa.glb",
		"tscn": "res://assets/worlds/anu_story_maps/scenes/Dressrosa.tscn",
		"spawn": Vector3(0.0, 0.25, 62.0),
		"bx": 84.0, "bz": 84.0,
		"sky_top": Color(0.18, 0.48, 0.86), "sky_hor": Color(0.88, 0.82, 0.70),
		"sun_col": Color(1.0, 0.92, 0.78), "sun_energy": 1.00, "amb_energy": 0.40,
	},
	{
		"name": "Mount_Paozu",
		"glb": "res://assets/worlds/anu_story_maps/Mount_Paozu.glb",
		"tscn": "res://assets/worlds/anu_story_maps/scenes/Mount_Paozu.tscn",
		"spawn": Vector3(0.0, 0.25, 52.0),
		"bx": 84.0, "bz": 84.0,
		"sky_top": Color(0.16, 0.50, 0.86), "sky_hor": Color(0.78, 0.88, 0.92),
		"sun_col": Color(1.0, 0.96, 0.86), "sun_energy": 0.98, "amb_energy": 0.40,
	},
	{
		"name": "Kame_House_Island",
		"glb": "res://assets/worlds/anu_story_maps/Kame_House_Island.glb",
		"tscn": "res://assets/worlds/anu_story_maps/scenes/Kame_House_Island.tscn",
		"spawn": Vector3(0.0, 0.25, 22.0),
		"bx": 80.0, "bz": 56.0,
		"sky_top": Color(0.12, 0.52, 0.88), "sky_hor": Color(0.78, 0.90, 0.96),
		"sun_col": Color(1.0, 0.95, 0.85), "sun_energy": 0.98, "amb_energy": 0.40,
	},
]

func _init() -> void:
	call_deferred("_run")

func _set_owner_rec(node: Node, owner_node: Node) -> void:
	for ch in node.get_children():
		ch.owner = owner_node
		_set_owner_rec(ch, owner_node)

func _add_trimesh_to_root(node: Node, col_parent: Node3D, owner_node: Node, acc_xf: Transform3D) -> int:
	var added := 0
	var cur_xf := acc_xf
	if node is Node3D:
		cur_xf = acc_xf * (node as Node3D).transform
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		var mi := node as MeshInstance3D
		var shape := mi.mesh.create_trimesh_shape()
		if shape != null:
			var sb := StaticBody3D.new()
			sb.name = mi.name + "_Col_%d" % added
			sb.transform = cur_xf
			col_parent.add_child(sb)
			sb.owner = owner_node
			var cs := CollisionShape3D.new()
			cs.name = "Shape"
			cs.shape = shape
			sb.add_child(cs)
			cs.owner = owner_node
			added += 1
	for ch in node.get_children():
		if not (ch is StaticBody3D):
			added += _add_trimesh_to_root(ch, col_parent, owner_node, cur_xf)
	return added

func _run() -> void:
	for cfg in WORLDS:
		_build_one(cfg)
	print("DONE: All 4 V21 Konoha-scale worlds built & NavMesh-baked.")
	quit(0)

func _build_one(cfg: Dictionary) -> void:
	var scene := Node3D.new()
	scene.name = cfg["name"]
	root.add_child(scene)

	var world_base := Node3D.new()
	world_base.name = "WorldBase"
	scene.add_child(world_base)
	world_base.owner = scene

	var packed_glb := load(cfg["glb"]) as PackedScene
	assert(packed_glb != null, "Missing GLB: " + str(cfg["glb"]))
	var glb_inst := packed_glb.instantiate() as Node3D
	glb_inst.name = cfg["name"] + "_Geometry"
	world_base.add_child(glb_inst)
	glb_inst.owner = scene

	var world_cols := Node3D.new()
	world_cols.name = "WorldColliders"
	scene.add_child(world_cols)
	world_cols.owner = scene
	var col_cnt := _add_trimesh_to_root(glb_inst, world_cols, scene, Transform3D.IDENTITY)

	var borders := Node3D.new()
	borders.name = "WorldBorders"
	scene.add_child(borders); borders.owner = scene
	var bx: float = cfg["bx"]; var bz: float = cfg["bz"]
	for bd in [
		["Border_N", Vector3(0, 12, -bz), Vector3(bx * 2.0 + 4.0, 28, 2.0)],
		["Border_S", Vector3(0, 12,  bz), Vector3(bx * 2.0 + 4.0, 28, 2.0)],
		["Border_W", Vector3(-bx, 12, 0), Vector3(2.0, 28, bz * 2.0 + 4.0)],
		["Border_E", Vector3( bx, 12, 0), Vector3(2.0, 28, bz * 2.0 + 4.0)],
	]:
		var sb := StaticBody3D.new(); sb.name = bd[0]; sb.position = bd[1]
		borders.add_child(sb); sb.owner = scene
		var cs := CollisionShape3D.new(); cs.name = bd[0] + "_Shape"
		var bs := BoxShape3D.new(); bs.size = bd[2]; cs.shape = bs
		sb.add_child(cs); cs.owner = scene

	var sp := Marker3D.new(); sp.name = "PlayerSpawn"; sp.position = cfg["spawn"]
	scene.add_child(sp); sp.owner = scene

	var sun := DirectionalLight3D.new()
	sun.name = "KeyLight"
	sun.rotation_degrees = Vector3(-48, 32, 0)
	sun.light_color = cfg["sun_col"]; sun.light_energy = cfg["sun_energy"]
	sun.shadow_enabled = true; sun.directional_shadow_max_distance = 58.0
	scene.add_child(sun); sun.owner = scene

	var wenv := WorldEnvironment.new(); wenv.name = "WorldEnvironment"
	var env := Environment.new(); var sky := Sky.new(); var smat := ProceduralSkyMaterial.new()
	smat.sky_top_color = cfg["sky_top"]; smat.sky_horizon_color = cfg["sky_hor"]
	smat.ground_horizon_color = cfg["sky_hor"].darkened(0.22)
	sky.sky_material = smat; env.background_mode = Environment.BG_SKY; env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.84, 0.88, 0.94)
	env.ambient_light_energy = cfg["amb_energy"]
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.84
	env.tonemap_white = 1.48
	env.glow_enabled = false
	wenv.environment = env; scene.add_child(wenv); wenv.owner = scene

	var nav_reg := NavigationRegion3D.new(); nav_reg.name = "NavigationRegion3D"
	var nav_mesh := NavigationMesh.new()
	nav_mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nav_mesh.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	nav_mesh.agent_radius = 0.55; nav_mesh.agent_height = 1.85
	nav_mesh.agent_max_climb = 0.75; nav_mesh.agent_max_slope = 48.0
	nav_mesh.cell_size = 0.45; nav_mesh.cell_height = 0.25
	nav_reg.navigation_mesh = nav_mesh
	scene.add_child(nav_reg); nav_reg.owner = scene
	var src_geom := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nav_mesh, src_geom, world_cols)
	NavigationServer3D.bake_from_source_geometry_data(nav_mesh, src_geom)
	var polys := nav_mesh.get_polygon_count()

	var packed := PackedScene.new()
	var err := packed.pack(scene)
	assert(err == OK, "Pack failed: " + str(err))
	err = ResourceSaver.save(packed, cfg["tscn"])
	assert(err == OK, "Save failed: " + str(err))
	print("  [SCENE] ", cfg["tscn"], " | colliders=", col_cnt, " | nav_polys=", polys)
	scene.queue_free()
