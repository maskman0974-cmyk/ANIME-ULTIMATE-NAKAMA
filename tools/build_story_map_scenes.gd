extends SceneTree

# ==============================================================================
# Wraps the 3 Blender-built Konoha-scale story GLBs into Godot 4.3 .tscn worlds
# with static trimesh collision, 4 world borders, PlayerSpawn, lighting
# (mobile-safe shadow_distance <= 65m), WorldEnvironment, and baked NavMesh.
# ==============================================================================

const WORLDS := [
	{
		"name": "Enies_Lobby",
		"glb": "res://assets/worlds/anu_story_maps/Enies_Lobby.glb",
		"tscn": "res://assets/worlds/anu_story_maps/scenes/Enies_Lobby.tscn",
		"spawn": Vector3(0.0, 0.25, 62.0),
		"bx": 86.0, "bz": 86.0,
		"sky_top": Color(0.14, 0.48, 0.86), "sky_hor": Color(0.76, 0.86, 0.94),
		"sun_col": Color(1.0, 0.95, 0.86), "sun_energy": 0.96, "amb_energy": 0.38,
	},
	{
		"name": "Sunagakure",
		"glb": "res://assets/worlds/anu_story_maps/Sunagakure.glb",
		"tscn": "res://assets/worlds/anu_story_maps/scenes/Sunagakure.tscn",
		"spawn": Vector3(0.0, 0.25, 56.0),
		"bx": 86.0, "bz": 86.0,
		"sky_top": Color(0.74, 0.48, 0.24), "sky_hor": Color(0.90, 0.74, 0.52),
		"sun_col": Color(1.0, 0.88, 0.70), "sun_energy": 1.02, "amb_energy": 0.40,
	},
	{
		"name": "Cell_Games_Plateau",
		"glb": "res://assets/worlds/anu_story_maps/Cell_Games_Plateau.glb",
		"tscn": "res://assets/worlds/anu_story_maps/scenes/Cell_Games_Plateau.tscn",
		"spawn": Vector3(0.0, 0.45, 58.0),
		"bx": 86.0, "bz": 86.0,
		"sky_top": Color(0.18, 0.46, 0.82), "sky_hor": Color(0.82, 0.80, 0.66),
		"sun_col": Color(1.0, 0.94, 0.84), "sun_energy": 1.00, "amb_energy": 0.40,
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
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/worlds/anu_story_maps/scenes"))
	for cfg in WORLDS:
		_build_one(cfg)
	print("DONE: All 3 Konoha-scale story map scenes built & NavMesh-baked.")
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

	# Top-level WorldColliders sibling (NEVER inside instanced GLB!) so Android .scn export preserves 100% of colliders
	var world_cols := Node3D.new()
	world_cols.name = "WorldColliders"
	scene.add_child(world_cols)
	world_cols.owner = scene
	var col_cnt := _add_trimesh_to_root(glb_inst, world_cols, scene, Transform3D.IDENTITY)

	# 4 Invisible World Borders
	var borders := Node3D.new()
	borders.name = "WorldBorders"
	scene.add_child(borders)
	borders.owner = scene
	var bx: float = cfg["bx"]
	var bz: float = cfg["bz"]
	var bdefs := [
		["Border_N", Vector3(0, 12, -bz), Vector3(bx * 2.0 + 4.0, 28, 2.0)],
		["Border_S", Vector3(0, 12,  bz), Vector3(bx * 2.0 + 4.0, 28, 2.0)],
		["Border_W", Vector3(-bx, 12, 0), Vector3(2.0, 28, bz * 2.0 + 4.0)],
		["Border_E", Vector3( bx, 12, 0), Vector3(2.0, 28, bz * 2.0 + 4.0)],
	]
	for bd in bdefs:
		var sb := StaticBody3D.new(); sb.name = bd[0]; sb.position = bd[1]
		borders.add_child(sb); sb.owner = scene
		var cs := CollisionShape3D.new(); cs.name = bd[0] + "_Shape"
		var bs := BoxShape3D.new(); bs.size = bd[2]; cs.shape = bs
		sb.add_child(cs); cs.owner = scene

	# PlayerSpawn Marker
	var sp := Marker3D.new()
	sp.name = "PlayerSpawn"
	sp.position = cfg["spawn"]
	scene.add_child(sp); sp.owner = scene

	# KeyLight (mobile-safe shadow distance = 58m <= 65m)
	var sun := DirectionalLight3D.new()
	sun.name = "KeyLight"
	sun.rotation_degrees = Vector3(-48, 32, 0)
	sun.light_color = cfg["sun_col"]
	sun.light_energy = cfg["sun_energy"]
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 58.0
	scene.add_child(sun); sun.owner = scene

	# WorldEnvironment
	var wenv := WorldEnvironment.new()
	wenv.name = "WorldEnvironment"
	var env := Environment.new()
	var sky := Sky.new()
	var smat := ProceduralSkyMaterial.new()
	smat.sky_top_color = cfg["sky_top"]
	smat.sky_horizon_color = cfg["sky_hor"]
	smat.ground_horizon_color = cfg["sky_hor"].darkened(0.22)
	sky.sky_material = smat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.84, 0.88, 0.94)
	env.ambient_light_energy = cfg["amb_energy"]
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.84
	env.tonemap_white = 1.48
	env.glow_enabled = false
	wenv.environment = env
	scene.add_child(wenv); wenv.owner = scene

	# NavigationRegion3D + Bake
	var nav_reg := NavigationRegion3D.new()
	nav_reg.name = "NavigationRegion3D"
	var nm := NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	nm.agent_radius = 0.55
	nm.agent_height = 1.85
	nm.agent_max_climb = 0.75
	nm.agent_max_slope = 48.0
	nm.cell_size = 0.45
	nm.cell_height = 0.25
	nav_reg.navigation_mesh = nm
	scene.add_child(nav_reg); nav_reg.owner = scene
	var src_geom := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nm, src_geom, world_cols)
	NavigationServer3D.bake_from_source_geometry_data(nm, src_geom)
	print("  [SCENE] %s: trimesh_cols=%d, nav_polys=%d, spawn=%s" % [cfg["name"], col_cnt, nm.get_polygon_count(), str(cfg["spawn"])])

	var out_packed := PackedScene.new()
	var perr := out_packed.pack(scene)
	assert(perr == OK, "Pack failed for " + cfg["name"])
	var serr := ResourceSaver.save(out_packed, cfg["tscn"])
	assert(serr == OK, "Save failed for " + cfg["tscn"])

	root.remove_child(scene)
	scene.free()
