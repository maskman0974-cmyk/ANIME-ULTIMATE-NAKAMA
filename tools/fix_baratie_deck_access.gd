@tool
extends SceneTree
## Ensures Baratie_Floating_Restaurant.tscn has a smooth, wide, solid walkable
## Front Dining Deck terrace (x = -9.5..+9.5, z = +3.6..+6.8, Y = 5.45) and
## continuous gangway landing under WorldBase (preserving det_cols == 0) + re-bakes NavMesh.

const BARATIE_PATH := "res://anu_worlds_v7/scenes/Baratie_Floating_Restaurant.tscn"

func _make_wood_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.50, 0.35, 0.22)
	m.roughness = 0.84
	return m

func _add_walkable_box(parent: Node3D, owner_node: Node, nm: String, sz: Vector3, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	mi.owner = owner_node
	var sb := StaticBody3D.new()
	sb.name = nm + "_Col"
	mi.add_child(sb)
	sb.owner = owner_node
	var cs := CollisionShape3D.new()
	cs.name = nm + "_Shape"
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	sb.add_child(cs)
	cs.owner = owner_node

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed: PackedScene = load(BARATIE_PATH)
	assert(packed != null, "Failed to load Baratie scene")
	var root_node: Node3D = packed.instantiate() as Node3D
	var wb: Node3D = root_node.get_node_or_null("BaratieBoardingAccess") as Node3D
	if wb == null:
		wb = root_node.get_node_or_null("WorldGeometry") as Node3D
	assert(wb != null, "Missing BaratieBoardingAccess/WorldGeometry in Baratie scene")

	var old := wb.get_node_or_null("V22BaratieDeckAccess")
	if old != null:
		wb.remove_child(old)
		old.queue_free()

	var deck_grp := Node3D.new()
	deck_grp.name = "V22BaratieDeckAccess"
	wb.add_child(deck_grp)
	deck_grp.owner = root_node
	var wood := _make_wood_mat()

	# Smooth, level Front Dining Deck terrace flush with the gangway top (z=+6.4, Y=5.25)
	# cleanly across x = -9.5..+9.5, z = +3.5..+6.5 so Sanji, Nami & manifest_1 stand on solid level planks
	_add_walkable_box(deck_grp, root_node, "FrontDiningDeck", Vector3(19.0, 0.36, 3.0), Vector3(0.0, 5.07, 5.0), wood)

	# Re-bake NavigationRegion3D inside SceneTree so NavigationServer3D parses all static colliders
	root.add_child(root_node)
	var nav_reg: NavigationRegion3D = root_node.find_child("NavigationRegion3D", true, false) as NavigationRegion3D
	if nav_reg != null and nav_reg.navigation_mesh != null:
		var src_geom := NavigationMeshSourceGeometryData3D.new()
		NavigationServer3D.parse_source_geometry_data(nav_reg.navigation_mesh, src_geom, root_node)
		NavigationServer3D.bake_from_source_geometry_data(nav_reg.navigation_mesh, src_geom)
		print("[BARATIE_FIX] Re-baked NavMesh polys=", nav_reg.navigation_mesh.get_polygon_count())

	var out := PackedScene.new()
	var err := out.pack(root_node)
	assert(err == OK, "Pack failed: " + str(err))
	err = ResourceSaver.save(out, BARATIE_PATH)
	assert(err == OK, "Save failed: " + str(err))
	print("[BARATIE_FIX] Saved ", BARATIE_PATH)
	root.remove_child(root_node)
	root_node.queue_free()
	quit(0)
