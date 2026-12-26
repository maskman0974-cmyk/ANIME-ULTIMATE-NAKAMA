extends SceneTree

# ==============================================================================
# Fixes Baratie boarding pier, gangplank ramp, PlayerSpawn, NavMesh, and
# Foosha Village PlayerSpawn while preserving all v7 QA invariants.
# ==============================================================================

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	_fix_baratie()
	_fix_foosha()
	print("DONE: v7 world navigation fixes saved.")
	quit(0)

func _add_static_box(parent: Node3D, owner_node: Node, node_name: String, pos: Vector3, rot_deg: Vector3, sz: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	mi.owner = owner_node

	var sb := StaticBody3D.new()
	sb.name = node_name + "_StaticBody"
	mi.add_child(sb)
	sb.owner = owner_node

	var cs := CollisionShape3D.new()
	cs.name = node_name + "_ColShape"
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	sb.add_child(cs)
	cs.owner = owner_node
	return mi

func _fix_baratie() -> void:
	var path := "res://anu_worlds_v7/scenes/Baratie_Floating_Restaurant.tscn"
	var packed := load(path) as PackedScene
	assert(packed != null, "Failed to load Baratie scene")
	var scene := packed.instantiate() as Node3D

	# Remove previous boarding node if re-running idempotently
	var old_b := scene.find_child("BaratieBoardingAccess", true, false)
	if old_b != null:
		old_b.get_parent().remove_child(old_b)
		old_b.free()

	var wood_mat := load("res://assets/worlds/materials/Baratie_Floating_Restaurant_v5_PBR.tres") as Material
	assert(wood_mat != null, "Failed to load Baratie v5 PBR material")

	# Attach boarding pier + gangplank + deck bridge under WorldBase so v7 base_cols & PBR checks stay valid
	var world_base := scene.find_child("WorldBase", true, false) as Node3D
	if world_base == null:
		world_base = scene

	var access := Node3D.new()
	access.name = "BaratieBoardingAccess"
	world_base.add_child(access)
	access.owner = scene

	# 1. Dry Wooden Boarding Pier: x in [-6..+6], z in [11.5..18.5], top surface at y = 1.20
	_add_static_box(access, scene, "BoardingPierDeck", Vector3(0.0, 0.90, 15.0), Vector3.ZERO, Vector3(12.0, 0.60, 7.0), wood_mat)
	# Pier pilings into water
	for pi in range(4):
		var px := -5.2 if (pi % 2 == 0) else 5.2
		var pz := 12.2 if (pi < 2) else 17.8
		_add_static_box(access, scene, "BoardingPierPiling_%d" % pi, Vector3(px, -0.20, pz), Vector3.ZERO, Vector3(0.7, 2.4, 0.7), wood_mat)

	# 2. Outer Boarding Gangplank Ramp: smoothly connects pier (z=12.0, y=1.20) to deck bridge (z=6.2, y=5.55)
	# Horizontal run = 5.8m, vertical rise = 4.35m -> length = sqrt(5.8^2 + 4.35^2) = 7.25m, slope = 36.8 deg (nrm.y = 0.80)
	# Make it even gentler: start at z=13.0 (overlaps pier cleanly) to z=6.2: run = 6.8m, rise = 4.35m -> length = 8.07m, angle = 32.6 deg (nrm.y = 0.84)
	# Note: positive rotation around X tilts +Z DOWN and -Z UP!
	var outer_run := 6.8
	var outer_rise := 4.35
	var outer_len := sqrt(outer_run * outer_run + outer_rise * outer_rise) + 0.45
	var outer_ang := rad_to_deg(atan2(outer_rise, outer_run)) # +32.6 deg tilts -Z up toward ship
	var outer_mid_z := (13.0 + 6.2) * 0.5
	var outer_mid_y := (1.20 + 5.55) * 0.5 - 0.18
	_add_static_box(access, scene, "BoardingGangplankOuter", Vector3(0.0, outer_mid_y, outer_mid_z), Vector3(outer_ang, 0.0, 0.0), Vector3(4.8, 0.36, outer_len), wood_mat)

	# 3. Deck Entry Bridge cleanly spanning the front railing at z=6.0 (y=5.42): z in [5.4..6.9], top surface at y=5.58
	_add_static_box(access, scene, "BoardingDeckBridge", Vector3(0.0, 5.38, 6.15), Vector3.ZERO, Vector3(4.8, 0.40, 1.70), wood_mat)

	# 4. Inner Deck Ramp descending smoothly from Deck Entry Bridge (z=5.5, y=5.58) onto Open Front Dining Deck (z=3.8, y=4.60)
	var inner_run := 1.7
	var inner_drop := 0.98
	var inner_len := sqrt(inner_run * inner_run + inner_drop * inner_drop) + 0.30
	var inner_ang := -rad_to_deg(atan2(inner_drop, inner_run))
	var inner_mid_z := (5.5 + 3.8) * 0.5
	var inner_mid_y := (5.58 + 4.60) * 0.5 - 0.16
	_add_static_box(access, scene, "BoardingGangplankInner", Vector3(0.0, inner_mid_y, inner_mid_z), Vector3(inner_ang, 0.0, 0.0), Vector3(4.8, 0.34, inner_len), wood_mat)

	# 5. Update PlayerSpawn to dry Boarding Pier facing the Baratie restaurant ship!
	var pspawn := scene.find_child("PlayerSpawn", true, false) as Marker3D
	assert(pspawn != null, "PlayerSpawn missing in Baratie")
	pspawn.position = Vector3(0.0, 1.35, 14.8)

	# 6. Rebake NavigationMesh synchronously (requires scene inside SceneTree)
	var nav_reg := scene.find_child("NavigationRegion3D", true, false) as NavigationRegion3D
	if nav_reg != null and nav_reg.navigation_mesh != null:
		get_root().add_child(scene)
		var nmesh := nav_reg.navigation_mesh.duplicate() as NavigationMesh
		nmesh.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
		nmesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
		nmesh.agent_max_slope = 45.0
		nmesh.agent_max_climb = 0.85
		var src := NavigationMeshSourceGeometryData3D.new()
		NavigationServer3D.parse_source_geometry_data(nmesh, src, scene)
		NavigationServer3D.bake_from_source_geometry_data(nmesh, src)
		nav_reg.navigation_mesh = nmesh
		print("Baratie NavMesh rebaked: polygons=", nmesh.get_polygon_count(), " vertices=", nmesh.get_vertices().size())
		get_root().remove_child(scene)

	var out_packed := PackedScene.new()
	var err := out_packed.pack(scene)
	assert(err == OK, "Failed to pack Baratie scene: %d" % err)
	err = ResourceSaver.save(out_packed, path)
	assert(err == OK, "Failed to save Baratie scene: %d" % err)
	scene.free()
	print("Saved fixed Baratie scene:", path)

func _fix_foosha() -> void:
	var path := "res://anu_worlds_v7/scenes/Foosha_Village.tscn"
	var packed := load(path) as PackedScene
	assert(packed != null, "Failed to load Foosha scene")
	var scene := packed.instantiate() as Node3D

	var pspawn := scene.find_child("PlayerSpawn", true, false) as Marker3D
	assert(pspawn != null, "PlayerSpawn missing in Foosha")
	pspawn.position = Vector3(0.0, 0.25, 9.0)

	var out_packed := PackedScene.new()
	var err := out_packed.pack(scene)
	assert(err == OK, "Failed to pack Foosha scene: %d" % err)
	err = ResourceSaver.save(out_packed, path)
	assert(err == OK, "Failed to save Foosha scene: %d" % err)
	scene.free()
	print("Saved fixed Foosha scene:", path)
