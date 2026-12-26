class_name WorldBuilder
extends RefCounted

# ==============================================================================
# REUSABLE 3D WORLD ARCHITECTURE, LANDMARKS & BATTLE ARENAS (v12)
# Dispatches all 23 playable 3D locations across Nexus, One Piece (10),
# Naruto (6), and Dragon Ball Z (6), plus themed 3D Battle Arenas.
# ==============================================================================

static func make_toon_mat(col: Color, emit := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col; m.metallic = 0.0; m.roughness = 0.72
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	m.specular_mode = BaseMaterial3D.SPECULAR_TOON
	if emit:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = 2.2
	return m

static func add_box(p: Node3D, pos: Vector3, sz: Vector3, col: Color, emit := false, collide := false) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = sz
	m.mesh = b; m.position = pos; m.material_override = make_toon_mat(col, emit)
	p.add_child(m)
	if collide: m.create_trimesh_collision()
	return m

static func add_cyl(p: Node3D, pos: Vector3, r: float, h: float, col: Color, emit := false, collide := false) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = h
	m.mesh = c; m.position = pos; m.material_override = make_toon_mat(col, emit)
	p.add_child(m)
	if collide: m.create_trimesh_collision()
	return m

static func add_sphere(p: Node3D, pos: Vector3, r: float, col: Color, emit := false) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0
	m.mesh = s; m.position = pos; m.material_override = make_toon_mat(col, emit)
	p.add_child(m)
	return m

static func add_label(p: Node3D, pos: Vector3, txt: String, col := Color.WHITE, fsz := 44) -> Label3D:
	var l := Label3D.new()
	l.text = txt; l.position = pos; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = fsz; l.modulate = col
	p.add_child(l)
	return l

# --- UNIFIED DISPATCHER FOR ALL 23 PLAYABLE 3D LOCATIONS ---
static func build_location_decor(root: Node3D, loc_id: String, solid_zones: Array) -> void:
	if loc_id == "LOC_NEXUS":
		enrich_nexus(root)
	elif loc_id.begins_with("LOC_OP_"):
		WorldBuilderOP.build(root, loc_id, solid_zones)
	elif loc_id.begins_with("LOC_NAR_"):
		WorldBuilderNaruto.build(root, loc_id, solid_zones)
	elif loc_id.begins_with("LOC_DB_"):
		WorldBuilderDBZ.build(root, loc_id, solid_zones)

# --- ENRICHED NEXUS SKY CITADEL HUB ---
static func enrich_nexus(root: Node3D) -> void:
	add_cyl(root, Vector3(0, 0.04, 0), 6.5, 0.08, Color(0.98, 0.80, 0.22), true)
	add_cyl(root, Vector3(0, 0.06, 0), 5.6, 0.08, Color(0.10, 0.16, 0.28))

	# 1. ONE PIECE DIMENSIONAL GATEWAY (West)
	var g_op := Node3D.new(); g_op.position = Vector3(-16, 0, -2); root.add_child(g_op)
	add_cyl(g_op, Vector3(0, 3.2, -2.6), 0.42, 6.4, Color(0.46, 0.28, 0.14))
	add_cyl(g_op, Vector3(0, 3.2,  2.6), 0.42, 6.4, Color(0.46, 0.28, 0.14))
	add_box(g_op, Vector3(0, 6.5, 0), Vector3(1.1, 0.9, 6.4), Color(0.08, 0.54, 0.86))
	add_sphere(g_op, Vector3(0, 7.4, 0), 0.75, Color(0.98, 0.84, 0.18), true)

	# 2. NARUTO DIMENSIONAL GATEWAY (South)
	var g_nar := Node3D.new(); g_nar.position = Vector3(0, 0, 18); root.add_child(g_nar)
	add_cyl(g_nar, Vector3(-2.6, 3.4, 0), 0.40, 6.8, Color(0.84, 0.16, 0.14))
	add_cyl(g_nar, Vector3( 2.6, 3.4, 0), 0.40, 6.8, Color(0.84, 0.16, 0.14))
	add_box(g_nar, Vector3(0, 6.8, 0), Vector3(7.4, 0.7, 0.9), Color(0.86, 0.18, 0.14))
	add_box(g_nar, Vector3(0, 5.7, 0), Vector3(6.2, 0.45, 0.65), Color(0.14, 0.16, 0.20))

	# 3. DRAGON BALL Z DIMENSIONAL GATEWAY (East)
	var g_db := Node3D.new(); g_db.position = Vector3(16, 0, -2); root.add_child(g_db)
	add_cyl(g_db, Vector3(0, 3.2, -2.6), 0.42, 6.4, Color(0.92, 0.94, 0.98))
	add_cyl(g_db, Vector3(0, 3.2,  2.6), 0.42, 6.4, Color(0.92, 0.94, 0.98))
	add_box(g_db, Vector3(0, 6.4, 0), Vector3(1.1, 0.85, 6.2), Color(0.98, 0.54, 0.12))
	add_sphere(g_db, Vector3(0, 7.5, 0), 0.85, Color(1.0, 0.62, 0.08), true)

	# 4. TRAINING COURTYARD
	for off in [Vector3(-13.5, 1.0, -10.5), Vector3(-13.5, 1.0, -7.5)]:
		add_cyl(root, off, 0.30, 2.0, Color(0.56, 0.36, 0.18), false, true)
	add_label(root, Vector3(-11, 3.8, -11), "TRAINING COURTYARD", Color(0.32, 0.94, 1.0), 40)

	# 5. Decorative Glowing Lanterns around Central Plaza
	for a_idx in range(8):
		var a := (float(a_idx) / 8.0) * TAU + 0.39
		var lx := cos(a) * 10.2
		var lz := sin(a) * 10.2
		add_cyl(root, Vector3(lx, 1.3, lz), 0.14, 2.6, Color(0.24, 0.28, 0.38))
		add_sphere(root, Vector3(lx, 2.75, lz), 0.28, Color(1.0, 0.88, 0.40), true)

static func enrich_konoha(root: Node3D) -> void:
	WorldBuilderNaruto.build(root, "LOC_NAR_KONOHA", [])

static func build_land_of_waves(root: Node3D) -> void:
	WorldBuilderNaruto.build(root, "LOC_NAR_WAVES", [])

# --- DEDICATED WORLD-THEMED 3D BATTLE ARENAS (ALL 23 LOCATIONS) ---
static func build_battle_arena(combat_root: Node3D, loc_id: String) -> String:
	if loc_id in ["LOC_NAR_KONOHA", "LOC_NAR_CHUNIN"]:
		add_cyl(combat_root, Vector3(0, -0.3, 0), 18.0, 0.6, Color(0.76, 0.62, 0.42))
		add_cyl(combat_root, Vector3(0, -0.25, 0), 12.5, 0.62, Color(0.84, 0.72, 0.50))
		for i in range(16):
			var a := (float(i) / 16.0) * TAU
			add_box(combat_root, Vector3(cos(a)*18.5, 2.2, sin(a)*18.5), Vector3(7.5, 4.4, 1.2), Color(0.74, 0.72, 0.68))
		for sx in [-12, 12]:
			add_cyl(combat_root, Vector3(sx, 2.2, -13), 0.4, 4.4, Color(0.36, 0.22, 0.12))
			add_sphere(combat_root, Vector3(sx, 4.8, -13), 2.3, Color(0.98, 0.68, 0.84))
		return "⚔ KONOHA CHUNIN EXAM ARENA ⚔"
	elif loc_id == "LOC_NAR_WAVES":
		add_box(combat_root, Vector3(0, -0.3, 0), Vector3(30, 0.6, 16), Color(0.74, 0.74, 0.72))
		add_box(combat_root, Vector3(0, -0.8, 0), Vector3(110, 0.4, 110), Color(0.14, 0.42, 0.58))
		for bx in [-12, 0, 12]:
			add_cyl(combat_root, Vector3(bx, 2.2, -8.2), 0.45, 4.4, Color(0.46, 0.48, 0.52))
			add_sphere(combat_root, Vector3(bx, 4.6, -8.2), 0.38, Color(1.0, 0.82, 0.34), true)
		return "⚔ GREAT NARUTO BRIDGE — LAND OF WAVES ⚔"
	elif loc_id == "LOC_NAR_VALLEY":
		add_box(combat_root, Vector3(0, -0.3, 0), Vector3(26, 0.5, 18), Color(0.48, 0.54, 0.60))
		add_box(combat_root, Vector3(0, -0.7, 0), Vector3(120, 0.4, 120), Color(0.10, 0.52, 0.82))
		add_box(combat_root, Vector3(0, 8.0, -16), Vector3(16, 16.0, 0.8), Color(0.74, 0.94, 1.0), true)
		return "⚔ VALLEY OF THE END — WATERFALL ARENA ⚔"
	elif loc_id in ["LOC_OP_ALABASTA", "LOC_NAR_SUNA"]:
		add_cyl(combat_root, Vector3(0, -0.3, 0), 20.0, 0.6, Color(0.90, 0.76, 0.48))
		for px in [-14, 14]:
			add_cyl(combat_root, Vector3(px, 4.5, -12), 1.4, 9.0, Color(0.86, 0.72, 0.48))
		return "⚔ DESERT SANDSTORM BATTLEFIELD ⚔"
	elif loc_id == "LOC_OP_MARINEFORD":
		add_box(combat_root, Vector3(0, -0.3, 0), Vector3(28, 0.6, 20), Color(0.74, 0.76, 0.80))
		add_box(combat_root, Vector3(-11, -0.1, 6), Vector3(10, 0.25, 8), Color(0.72, 0.92, 1.0))
		add_box(combat_root, Vector3(11, -0.1, 6), Vector3(10, 0.25, 8), Color(0.96, 0.30, 0.08), true)
		return "⚔ MARINEFORD ORIS PLAZA ⚔"
	elif loc_id == "LOC_OP_WANO":
		add_box(combat_root, Vector3(0, -0.3, 0), Vector3(28, 0.6, 20), Color(0.72, 0.68, 0.62))
		WorldStreamer.add_torii(combat_root, Vector3(0, 0, -12), 1.5, Color(0.86, 0.16, 0.14))
		return "⚔ WANO FLOWER CAPITAL ARENA ⚔"
	elif loc_id.begins_with("LOC_OP_"):
		add_box(combat_root, Vector3(0, -0.3, 0), Vector3(26, 0.6, 18), Color(0.92, 0.90, 0.84))
		add_box(combat_root, Vector3(0, -0.55, 0), Vector3(110, 0.4, 110), Color(0.06, 0.56, 0.88))
		add_box(combat_root, Vector3(0, 4.0, -16), Vector3(12, 8, 8), Color(0.86, 0.82, 0.48))
		add_box(combat_root, Vector3(0, 8.6, -16), Vector3(14, 1.4, 10), Color(0.76, 0.22, 0.18))
		return "⚔ GRAND LINE COASTAL ARENA ⚔"
	elif loc_id == "LOC_DB_NAMEK":
		add_cyl(combat_root, Vector3(0, -0.3, 0), 20.0, 0.6, Color(0.24, 0.76, 0.50))
		add_box(combat_root, Vector3(0, -0.7, 0), Vector3(120, 0.4, 120), Color(0.10, 0.72, 0.64))
		return "⚔ PLANET NAMEK BATTLEFIELD ⚔"
	elif loc_id in ["LOC_DB_WESTCITY", "LOC_DB_TOURNAMENT", "LOC_DB_CELL_ARENA", "LOC_DB_PAOZU", "LOC_DB_KAME"]:
		add_box(combat_root, Vector3(0, -0.3, 0), Vector3(24, 0.6, 18), Color(0.94, 0.92, 0.86))
		add_box(combat_root, Vector3(0, -0.35, 0), Vector3(25, 0.5, 19), Color(0.96, 0.76, 0.14))
		add_box(combat_root, Vector3(0, -0.7, 0), Vector3(95, 0.4, 95), Color(0.32, 0.64, 0.30))
		for px in [-12.0, 12.0]:
			add_cyl(combat_root, Vector3(px, 4.0, -9.5), 0.65, 8.0, Color(0.86, 0.16, 0.16))
			add_sphere(combat_root, Vector3(px, 8.4, -9.5), 0.9, Color(0.98, 0.80, 0.16), true)
		return "⚔ CELL GAMES / TENKAICHI RING ⚔"
	else:
		add_cyl(combat_root, Vector3(0, -0.3, 0), 15.5, 0.6, Color(0.94, 0.92, 0.88))
		add_cyl(combat_root, Vector3(0, -0.25, 0), 16.2, 0.4, Color(0.98, 0.78, 0.16))
		add_cyl(combat_root, Vector3(0, 0.02, 0), 8.2, 0.08, Color(0.14, 0.86, 0.96), true)
		for px in [-12, 12]:
			add_cyl(combat_root, Vector3(px, 4.0, -11), 0.7, 8.0, Color(0.92, 0.22, 0.64), true)
		return "⚔ NEXUS DIMENSIONAL SKY-ARENA ⚔"
