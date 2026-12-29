extends SceneTree
# ==============================================================================
# ANU — PERMANENT NEXUS SKY CITADEL COLLISION FIX
# Replaces the single flat GroundCollision box workaround in Nexus_Hub.tscn
# with real per-mesh trimesh colliders (ConcavePolygonShape3D) stored under
# WorldGeometry/WorldColliders (owned directly by Nexus_Hub, NOT nested inside
# the instanced .glb sub-scene so they 100% survive Android .tscn -> .scn export)
# and re-bakes the NavigationMesh.
# ==============================================================================

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var path := "res://anu_worlds_v7/scenes/Nexus_Hub.tscn"
	var ps: PackedScene = load(path) as PackedScene
	if ps == null:
		push_error("Failed to load " + path)
		quit(1)
		return
	var scene: Node3D = ps.instantiate() as Node3D
	root.add_child(scene)
	await process_frame

	# 1. Remove the single giant GroundCollision box workaround
	var old_gc := scene.get_node_or_null("GroundCollision")
	if old_gc != null:
		scene.remove_child(old_gc)
		old_gc.free()

	var wg := scene.get_node_or_null("WorldGeometry") as Node3D
	if wg == null:
		push_error("Missing WorldGeometry in Nexus_Hub.tscn")
		quit(1)
		return

	# Remove any previous WorldColliders node if re-running
	var prev_wc := wg.get_node_or_null("WorldColliders")
	if prev_wc != null:
		wg.remove_child(prev_wc)
		prev_wc.free()

	# 2. Build real per-mesh StaticBody3D trimesh colliders directly under WorldGeometry/WorldColliders
	var wc := Node3D.new()
	wc.name = "WorldColliders"
	wg.add_child(wc)
	wc.owner = scene

	var created := 0
	var total_tris := 0
	var stack: Array = [wg]
	while not stack.is_empty():
		var cur = stack.pop_back()
		if cur == wc:
			continue
		if cur is MeshInstance3D and (cur as MeshInstance3D).mesh != null:
			var mi := cur as MeshInstance3D
			var shape := mi.mesh.create_trimesh_shape()
			if shape != null and shape.get_faces().size() >= 3:
				var sb := StaticBody3D.new()
				sb.name = "Col_%03d" % created
				sb.collision_layer = 1
				sb.collision_mask = 1
				wc.add_child(sb)
				sb.owner = scene
				sb.global_transform = mi.global_transform
				var cs := CollisionShape3D.new()
				cs.name = "Shape"
				cs.shape = shape
				sb.add_child(cs)
				cs.owner = scene
				created += 1
				total_tris += shape.get_faces().size() / 3
		for ch in cur.get_children():
			stack.append(ch)

	# 2b. Fitted circular stone plaza sub-deck seal (world-horizontal beneath Y=0 tiles; eliminates micro-seams like (-12, 12) without inheriting WorldGeometry's 90-deg X rotation)
	var seal_sb := StaticBody3D.new()
	seal_sb.name = "PlazaSeamSeal"
	seal_sb.collision_layer = 1
	seal_sb.collision_mask = 1
	wc.add_child(seal_sb)
	seal_sb.owner = scene
	seal_sb.global_transform = Transform3D(Basis.IDENTITY, Vector3(0.0, -0.22, 0.0))
	var seal_cs := CollisionShape3D.new()
	seal_cs.name = "Shape"
	var cyl := CylinderShape3D.new()
	cyl.radius = 23.5
	cyl.height = 0.30
	seal_cs.shape = cyl
	seal_sb.add_child(seal_cs)
	seal_cs.owner = scene

	# 3. Verify PlayerSpawn sits cleanly on walkable trimesh ground
	await physics_frame
	await physics_frame
	var spawn := scene.get_node_or_null("PlayerSpawn") as Marker3D
	if spawn != null:
		var space := scene.get_world_3d().direct_space_state
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(
			Vector3(spawn.position.x, 12.0, spawn.position.z),
			Vector3(spawn.position.x, -12.0, spawn.position.z)))
		if hit.has("position"):
			spawn.position.y = float(hit["position"].y) + 0.12

	# 4. Re-bake NavigationRegion3D from WorldColliders
	var nav := scene.get_node_or_null("NavigationRegion3D") as NavigationRegion3D
	if nav != null:
		var nm := NavigationMesh.new()
		nm.agent_radius = 0.55
		nm.agent_height = 1.85
		nm.agent_max_climb = 0.65
		nm.agent_max_slope = 48.0
		nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
		var src := NavigationMeshSourceGeometryData3D.new()
		NavigationServer3D.parse_source_geometry_data(nm, src, wc)
		NavigationServer3D.bake_from_source_geometry_data(nm, src)
		nav.navigation_mesh = nm

	# 5. Pack and save Nexus_Hub.tscn
	var out_ps := PackedScene.new()
	var err := out_ps.pack(scene)
	if err != OK:
		push_error("Failed to pack Nexus_Hub.tscn: " + str(err))
		quit(1)
		return
	err = ResourceSaver.save(out_ps, path)
	print("NEXUS COLLISION FIXED: static_bodies=%d total_tris=%d nav_polys=%d save_err=%d" % [
		created, total_tris,
		nav.navigation_mesh.get_polygon_count() if (nav != null and nav.navigation_mesh != null) else 0,
		err])
	quit(0 if err == OK and created >= 50 and total_tris > 0 else 1)
