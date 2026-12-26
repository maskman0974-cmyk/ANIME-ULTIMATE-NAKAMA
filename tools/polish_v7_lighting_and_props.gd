@tool
extends SceneTree
## Polishes lighting/exposure on all 8 anu_worlds_v7 scenes for Android GLES3
## (eliminating overexposure/bloom washout) and adds grounded visual-only detail
## props to Arlong_Park and Alabasta_Desert_City without touching base collisions
## or violating verify_v7_full_qa.gd (det_cols == 0, 4 borders, NavMesh intact).

const V7_SCENES := [
	"res://anu_worlds_v7/scenes/Nexus_Hub.tscn",
	"res://anu_worlds_v7/scenes/Land_of_Waves.tscn",
	"res://anu_worlds_v7/scenes/Foosha_Village.tscn",
	"res://anu_worlds_v7/scenes/Baratie_Floating_Restaurant.tscn",
	"res://anu_worlds_v7/scenes/Arlong_Park.tscn",
	"res://anu_worlds_v7/scenes/Alabasta_Desert_City.tscn",
	"res://anu_worlds_v7/scenes/West_City.tscn",
	"res://anu_worlds_v7/scenes/Namek_Landscape.tscn",
]

func _make_mat(col: Color, rough: float = 0.78, met: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = met
	return m

func _add_visual_box(parent: Node3D, owner_node: Node, nm: String, sz: Vector3, pos: Vector3, mat: Material, rot_y: float = 0.0) -> void:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation.y = rot_y
	parent.add_child(mi)
	mi.owner = owner_node

func _add_visual_cyl(parent: Node3D, owner_node: Node, nm: String, r_top: float, r_bot: float, h: float, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 10
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	mi.owner = owner_node

func _add_palm(parent: Node3D, owner_node: Node, idx: int, pos: Vector3, h: float, trunk_mat: Material, leaf_mat: Material) -> void:
	var g := Node3D.new()
	g.name = "V21_Palm_%d" % idx
	g.position = pos
	parent.add_child(g)
	g.owner = owner_node
	_add_visual_cyl(g, owner_node, "Trunk", 0.22, 0.36, h, Vector3(0, h * 0.5, 0), trunk_mat)
	for f in range(6):
		var ang: float = f * TAU / 6.0
		var leaf := MeshInstance3D.new()
		leaf.name = "Frond_%d" % f
		var bm := BoxMesh.new()
		bm.size = Vector3(0.55, 0.14, 2.35)
		leaf.mesh = bm
		leaf.material_override = leaf_mat
		leaf.position = Vector3(sin(ang) * 1.1, h - 0.15, cos(ang) * 1.1)
		leaf.rotation = Vector3(-0.32, ang, 0.0)
		g.add_child(leaf)
		leaf.owner = owner_node

func _add_banner(parent: Node3D, owner_node: Node, idx: int, pos: Vector3, pole_mat: Material, cloth_mat: Material, rot_y: float = 0.0) -> void:
	var g := Node3D.new()
	g.name = "V21_Banner_%d" % idx
	g.position = pos
	g.rotation.y = rot_y
	parent.add_child(g)
	g.owner = owner_node
	_add_visual_cyl(g, owner_node, "Pole", 0.07, 0.09, 4.6, Vector3(0, 2.3, 0), pole_mat)
	_add_visual_box(g, owner_node, "Bar", Vector3(1.5, 0.10, 0.10), Vector3(0, 4.35, 0), pole_mat)
	_add_visual_box(g, owner_node, "Cloth", Vector3(1.25, 2.1, 0.06), Vector3(0, 3.25, 0.06), cloth_mat)

func _add_market_stall(parent: Node3D, owner_node: Node, idx: int, pos: Vector3, rot_y: float, wood_mat: Material, canopy_mat: Material, crate_mat: Material) -> void:
	var g := Node3D.new()
	g.name = "V21_MarketStall_%d" % idx
	g.position = pos
	g.rotation.y = rot_y
	parent.add_child(g)
	g.owner = owner_node
	for sx in [-1.5, 1.5]:
		for sz in [-0.9, 0.9]:
			_add_visual_cyl(g, owner_node, "Post_%d_%d" % [int(sx * 10), int(sz * 10)], 0.08, 0.09, 2.7, Vector3(sx, 1.35, sz), wood_mat)
	_add_visual_box(g, owner_node, "Canopy", Vector3(3.5, 0.16, 2.3), Vector3(0, 2.72, 0), canopy_mat)
	_add_visual_box(g, owner_node, "Counter", Vector3(3.1, 0.95, 1.0), Vector3(0, 0.48, 0.35), crate_mat)

func _polish_scene(path: String) -> void:
	var packed: PackedScene = load(path)
	if packed == null:
		push_error("Failed to load " + path)
		return
	var root: Node3D = packed.instantiate() as Node3D
	if root == null:
		return

	# 1. Calibrate lighting & environment for crisp non-washed-out Android GLES3
	for n in root.find_children("*", "", true, false):
		if n is WorldEnvironment:
			var we := n as WorldEnvironment
			if we.environment != null:
				var env := we.environment
				env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
				env.tonemap_exposure = 0.84
				env.tonemap_white = 1.48
				env.glow_enabled = false
				if env.ambient_light_energy > 0.42:
					env.ambient_light_energy = 0.40
		elif n is DirectionalLight3D:
			var dl := n as DirectionalLight3D
			var nm_low: String = dl.name.to_lower()
			if nm_low.contains("fill"):
				dl.light_energy = minf(dl.light_energy, 0.24)
			else:
				dl.light_energy = minf(dl.light_energy, 1.02)
			if dl.directional_shadow_max_distance > 65.0:
				dl.directional_shadow_max_distance = 58.0

	# 2. Polish Arlong_Park & Alabasta_Desert_City visual richness (visual-only, zero extra det_cols)
	var old_v21 := root.get_node_or_null("V21VisualPolish")
	if old_v21 != null:
		root.remove_child(old_v21)
		old_v21.queue_free()

	if path.ends_with("Arlong_Park.tscn"):
		var grp := Node3D.new()
		grp.name = "V21VisualPolish"
		root.add_child(grp)
		grp.owner = root
		var stone_trim := _make_mat(Color(0.32, 0.36, 0.40), 0.82)
		var warm_tile := _make_mat(Color(0.56, 0.49, 0.40), 0.80)
		var coral_mat := _make_mat(Color(0.68, 0.26, 0.24), 0.72)
		var palm_trunk := _make_mat(Color(0.42, 0.29, 0.18), 0.88)
		var palm_leaf := _make_mat(Color(0.18, 0.46, 0.22), 0.72)
		var pole_mat := _make_mat(Color(0.28, 0.22, 0.16), 0.80)
		var flag_red := _make_mat(Color(0.74, 0.16, 0.18), 0.75)

		# Grounded warm stone plaza inlays & border curbs to break up large grey concrete slabs
		_add_visual_box(grp, root, "PlazaInlay_Center", Vector3(16.0, 0.06, 16.0), Vector3(0, 0.04, 8.0), warm_tile)
		_add_visual_box(grp, root, "PlazaTrim_N", Vector3(17.2, 0.18, 0.55), Vector3(0, 0.09, 0.0), stone_trim)
		_add_visual_box(grp, root, "PlazaTrim_S", Vector3(17.2, 0.18, 0.55), Vector3(0, 0.09, 16.2), stone_trim)
		_add_visual_box(grp, root, "WalkwayInlay_Main", Vector3(5.6, 0.05, 34.0), Vector3(0, 0.035, 22.0), warm_tile)
		# Tropical Cocoyashi palms & Arlong Sawtooth banners along perimeter
		var palm_pts := [
			Vector3(-22, 0.0, -14), Vector3(22, 0.0, -14),
			Vector3(-24, 0.0, 12), Vector3(24, 0.0, 12),
			Vector3(-18, 0.0, 32), Vector3(18, 0.0, 32),
			Vector3(-28, 0.0, 26), Vector3(28, 0.0, 26),
		]
		for i in range(palm_pts.size()):
			_add_palm(grp, root, i, palm_pts[i], 5.6 + float(i % 3) * 0.8, palm_trunk, palm_leaf)
		var banner_pts := [
			Vector3(-9.5, 0.0, 1.5), Vector3(9.5, 0.0, 1.5),
			Vector3(-9.5, 0.0, 15.5), Vector3(9.5, 0.0, 15.5),
		]
		for i in range(banner_pts.size()):
			_add_banner(grp, root, i, banner_pts[i], pole_mat, flag_red)
		# Coral reef accents near pool/waterfront edges
		for i in range(6):
			var ang: float = i * TAU / 6.0
			_add_visual_cyl(grp, root, "CoralPillar_%d" % i, 0.45, 0.72, 1.4, Vector3(cos(ang) * 14.5, 0.7, 8.0 + sin(ang) * 14.5), coral_mat)

	elif path.ends_with("Alabasta_Desert_City.tscn"):
		var grp := Node3D.new()
		grp.name = "V21VisualPolish"
		root.add_child(grp)
		grp.owner = root
		var road_stone := _make_mat(Color(0.64, 0.54, 0.39), 0.85)
		var wood_mat := _make_mat(Color(0.40, 0.27, 0.16), 0.86)
		var canopy_blue := _make_mat(Color(0.18, 0.42, 0.68), 0.74)
		var canopy_red := _make_mat(Color(0.72, 0.24, 0.20), 0.74)
		var canopy_gold := _make_mat(Color(0.76, 0.58, 0.20), 0.74)
		var crate_mat := _make_mat(Color(0.52, 0.38, 0.22), 0.84)
		var palm_trunk := _make_mat(Color(0.45, 0.31, 0.18), 0.88)
		var palm_leaf := _make_mat(Color(0.22, 0.48, 0.20), 0.72)

		# Clear main boulevard stone inlays guiding player cleanly through Alubarna streets
		_add_visual_box(grp, root, "Boulevard_NS", Vector3(6.2, 0.05, 62.0), Vector3(0, 0.03, 0), road_stone)
		_add_visual_box(grp, root, "Boulevard_EW", Vector3(58.0, 0.05, 5.8), Vector3(0, 0.03, 0), road_stone)
		# Market stalls tucked cleanly beside the boulevard (clear of center travel lanes)
		_add_market_stall(grp, root, 0, Vector3(-8.5, 0.0, 12.0), PI * 0.5, wood_mat, canopy_blue, crate_mat)
		_add_market_stall(grp, root, 1, Vector3(8.5, 0.0, 12.0), -PI * 0.5, wood_mat, canopy_red, crate_mat)
		_add_market_stall(grp, root, 2, Vector3(-8.5, 0.0, -10.0), PI * 0.5, wood_mat, canopy_gold, crate_mat)
		_add_market_stall(grp, root, 3, Vector3(8.5, 0.0, -10.0), -PI * 0.5, wood_mat, canopy_blue, crate_mat)
		# Oasis date palms framing the central square
		var oasis_palms := [
			Vector3(-12.5, 0.0, 22.0), Vector3(12.5, 0.0, 22.0),
			Vector3(-12.5, 0.0, -22.0), Vector3(12.5, 0.0, -22.0),
			Vector3(-24.0, 0.0, 8.0), Vector3(24.0, 0.0, 8.0),
		]
		for i in range(oasis_palms.size()):
			_add_palm(grp, root, i, oasis_palms[i], 6.0 + float(i % 2) * 0.9, palm_trunk, palm_leaf)

	var out_packed := PackedScene.new()
	var err := out_packed.pack(root)
	if err != OK:
		push_error("Failed to pack %s: %d" % [path, err])
		root.queue_free()
		return
	err = ResourceSaver.save(out_packed, path)
	if err != OK:
		push_error("Failed to save %s: %d" % [path, err])
	else:
		print("[V21_V7_POLISH] Saved ", path)
	root.queue_free()

func _init() -> void:
	for p in V7_SCENES:
		_polish_scene(p)
	quit(0)
