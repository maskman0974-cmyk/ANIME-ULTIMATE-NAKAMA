class_name WorldStreamer
extends RefCounted

# ==============================================================================
# ANDROID-OPTIMIZED WORLD CHUNK STREAMING & MODULAR ARCHITECTURE KIT (v12)
# - Shared material cache to minimize GPU state switches
# - Spatial chunk visibility culling based on player distance
# - MultiMeshInstance3D instancing for repeated trees, pillars, lanterns, rocks
# - Reusable architectural building blocks (not flat primitives)
# ==============================================================================
static var _mat_cache: Dictionary = {}

static func get_mat(col: Color, rough := 0.72, emissive := false, alpha := 1.0) -> StandardMaterial3D:
	var key := "%d_%d_%d_%.2f_%s_%.2f" % [int(col.r * 255), int(col.g * 255), int(col.b * 255), rough, str(emissive), alpha]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.roughness = rough
	m.metallic = 0.0
	if emissive:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = 2.4
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_cache[key] = m
	return m

static func make_chunk(parent: Node3D, chunk_name: String, center: Vector3, vis_radius := 95.0) -> Node3D:
	var n := Node3D.new()
	n.name = "Chunk_" + chunk_name
	n.position = center
	n.set_meta("stream_center", center)
	n.set_meta("stream_radius", vis_radius)
	parent.add_child(n)
	return n

static func update_chunk_visibility(world_root: Node3D, player_pos: Vector3) -> int:
	var visible_count := 0
	for child in world_root.get_children():
		if child is Node3D and child.has_meta("stream_radius"):
			var c: Vector3 = child.get_meta("stream_center")
			var r: float = float(child.get_meta("stream_radius"))
			var dist := Vector2(player_pos.x - c.x, player_pos.z - c.z).length()
			var should_show: bool = dist <= r
			child.visible = should_show
			if should_show: visible_count += 1
	return visible_count

static func add_box(parent: Node3D, pos: Vector3, sz: Vector3, col: Color, emissive := false, rough := 0.74, alpha := 1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.material_override = get_mat(col, rough, emissive, alpha)
	parent.add_child(mi)
	return mi

static func add_cyl(parent: Node3D, pos: Vector3, r_top: float, r_bot: float, h: float, col: Color, emissive := false, alpha := 1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 12
	mi.mesh = cm
	mi.position = pos
	mi.material_override = get_mat(col, 0.70, emissive, alpha)
	parent.add_child(mi)
	return mi

static func add_sphere(parent: Node3D, pos: Vector3, r: float, col: Color, emissive := false, alpha := 1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 14
	sm.rings = 8
	mi.mesh = sm
	mi.position = pos
	mi.material_override = get_mat(col, 0.65, emissive, alpha)
	parent.add_child(mi)
	return mi

static func add_label(parent: Node3D, pos: Vector3, txt: String, col := Color.WHITE, fsize := 44) -> Label3D:
	var l := Label3D.new()
	l.text = txt
	l.position = pos
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = fsize
	l.modulate = col
	l.outline_size = 10
	l.outline_modulate = Color(0.04, 0.06, 0.12)
	parent.add_child(l)
	return l

# --- INSTANCED PROP BATCHES (MultiMeshInstance3D FOR ANDROID FPS) ---
static func add_instanced_boxes(parent: Node3D, transforms: Array, sz: Vector3, col: Color, emissive := false) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var bm := BoxMesh.new()
	bm.size = sz
	mm.mesh = bm
	mm.instance_count = transforms.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	mmi.multimesh = mm
	mmi.material_override = get_mat(col, 0.72, emissive)
	parent.add_child(mmi)
	return mmi

# --- REUSABLE ARCHITECTURAL PREFABS ---
static func add_house(parent: Node3D, pos: Vector3, w: float, h: float, d: float, wall_col: Color, roof_col: Color, label_txt := "") -> void:
	# Main structure + foundation plinth
	add_box(parent, pos + Vector3(0, 0.25, 0), Vector3(w + 0.4, 0.5, d + 0.4), Color(0.42, 0.40, 0.38))
	add_box(parent, pos + Vector3(0, h * 0.5 + 0.5, 0), Vector3(w, h, d), wall_col)
	# Pitched overhanging roof (tiered)
	add_box(parent, pos + Vector3(0, h + 0.75, 0), Vector3(w + 1.1, 0.55, d + 1.1), roof_col)
	add_box(parent, pos + Vector3(0, h + 1.25, 0), Vector3(w * 0.72, 0.55, d * 0.72), roof_col.darkened(0.08))
	# Warm glowing windows + timber door
	add_box(parent, pos + Vector3(0, 1.35, d * 0.5 + 0.04), Vector3(1.15, 2.1, 0.08), Color(0.36, 0.22, 0.12))
	add_box(parent, pos + Vector3(-w * 0.28, h * 0.58 + 0.5, d * 0.5 + 0.04), Vector3(1.1, 1.0, 0.08), Color(1.0, 0.90, 0.58), true)
	add_box(parent, pos + Vector3(w * 0.28, h * 0.58 + 0.5, d * 0.5 + 0.04), Vector3(1.1, 1.0, 0.08), Color(1.0, 0.90, 0.58), true)
	if label_txt != "":
		add_label(parent, pos + Vector3(0, h + 2.4, 0), label_txt, Color(1.0, 0.94, 0.72), 38)

static func add_pagoda(parent: Node3D, pos: Vector3, tiers: int, base_w: float, wall_col: Color, roof_col: Color, label_txt := "") -> void:
	var cur_y := 0.0
	for i in range(tiers):
		var sc: float = 1.0 - float(i) * 0.18
		var w: float = base_w * sc
		var h: float = 3.2
		add_box(parent, pos + Vector3(0, cur_y + h * 0.5, 0), Vector3(w, h, w), wall_col)
		add_box(parent, pos + Vector3(0, cur_y + h + 0.25, 0), Vector3(w + 1.8, 0.45, w + 1.8), roof_col)
		add_box(parent, pos + Vector3(0, cur_y + h + 0.65, 0), Vector3(w + 0.6, 0.35, w + 0.6), roof_col.darkened(0.1))
		cur_y += h + 0.8
	add_cyl(parent, pos + Vector3(0, cur_y + 1.2, 0), 0.12, 0.22, 2.4, Color(0.95, 0.78, 0.22), true)
	if label_txt != "":
		add_label(parent, pos + Vector3(0, cur_y + 3.2, 0), label_txt, Color(1.0, 0.90, 0.50), 46)

static func add_torii(parent: Node3D, pos: Vector3, scale_v := 1.0, col := Color(0.86, 0.18, 0.14)) -> void:
	add_cyl(parent, pos + Vector3(-2.1 * scale_v, 2.4 * scale_v, 0), 0.24 * scale_v, 0.28 * scale_v, 4.8 * scale_v, col)
	add_cyl(parent, pos + Vector3(2.1 * scale_v, 2.4 * scale_v, 0), 0.24 * scale_v, 0.28 * scale_v, 4.8 * scale_v, col)
	add_box(parent, pos + Vector3(0, 4.65 * scale_v, 0), Vector3(6.0 * scale_v, 0.45 * scale_v, 0.55 * scale_v), col)
	add_box(parent, pos + Vector3(0, 3.75 * scale_v, 0), Vector3(4.8 * scale_v, 0.30 * scale_v, 0.42 * scale_v), col.darkened(0.12))

static func add_tree(parent: Node3D, pos: Vector3, leaf_col := Color(0.22, 0.68, 0.28), h := 4.0) -> void:
	add_cyl(parent, pos + Vector3(0, h * 0.4, 0), 0.22, 0.34, h * 0.8, Color(0.42, 0.26, 0.14))
	add_sphere(parent, pos + Vector3(0, h * 0.92, 0), h * 0.42, leaf_col)
	add_sphere(parent, pos + Vector3(h * 0.24, h * 0.78, h * 0.14), h * 0.28, leaf_col.lightened(0.08))

static func add_palm(parent: Node3D, pos: Vector3, h := 5.2) -> void:
	add_cyl(parent, pos + Vector3(0, h * 0.5, 0), 0.18, 0.30, h, Color(0.52, 0.36, 0.20))
	for i in range(5):
		var ang: float = float(i) * (TAU / 5.0)
		var fr := add_box(parent, pos + Vector3(sin(ang) * 1.15, h + 0.1, cos(ang) * 1.15), Vector3(0.55, 0.12, 2.3), Color(0.18, 0.68, 0.26))
		fr.rotation = Vector3(-0.28, ang, 0.0)

static func add_dome_building(parent: Node3D, pos: Vector3, r: float, wall_col: Color, trim_col: Color, label_txt := "") -> void:
	add_cyl(parent, pos + Vector3(0, r * 0.55, 0), r, r * 1.05, r * 1.1, wall_col)
	add_sphere(parent, pos + Vector3(0, r * 1.1, 0), r * 0.98, wall_col.lightened(0.06))
	add_cyl(parent, pos + Vector3(0, r * 1.1, 0), r * 1.08, r * 1.08, 0.35, trim_col)
	add_box(parent, pos + Vector3(0, 1.3, r + 0.08), Vector3(1.5, 2.4, 0.2), trim_col.darkened(0.25))
	if label_txt != "":
		add_label(parent, pos + Vector3(0, r * 2.25, 0), label_txt, trim_col.lightened(0.25), 44)
