class_name CombatVFX
extends RefCounted

# ==============================================================================
# REUSABLE FRANCHISE-SPECIFIC 3D ANIME VFX LIBRARY (v12)
# Shared material cache, zero duplicated VFX code. Covers One Piece, Naruto,
# Dragon Ball Z, transformations, impact shockwaves, and boss telegraphs.
# ==============================================================================
static var _mat_cache: Dictionary = {}

static func _emissive_mat(col: Color, energy := 2.8, alpha := 0.92) -> StandardMaterial3D:
	var key := "%d_%d_%d_%.1f_%.2f" % [int(col.r * 255), int(col.g * 255), int(col.b * 255), energy, alpha]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat_cache[key] = m
	return m

static func _spawn_mesh(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func _auto_free(host: Node, node: Node, dur: float) -> void:
	var tw := host.create_tween()
	tw.tween_interval(dur)
	tw.tween_callback(func():
		if is_instance_valid(node):
			node.queue_free()
	)

# --- IMPACT SHOCKWAVE & GROUND CRATER ---
static func spawn_impact_burst(host: Node, parent: Node3D, pos: Vector3, col: Color, scale_mult := 1.0) -> void:
	var root := Node3D.new()
	root.position = pos
	parent.add_child(root)

	# Expanding shockwave ring
	var torus := TorusMesh.new()
	torus.inner_radius = 0.35
	torus.outer_radius = 0.65
	var ring := _spawn_mesh(root, torus, Vector3(0, 0.25, 0), _emissive_mat(col, 3.4, 0.85))
	ring.scale = Vector3.ONE * 0.4 * scale_mult

	# Core flash sphere
	var sph := SphereMesh.new()
	sph.radius = 0.55 * scale_mult
	sph.height = 1.1 * scale_mult
	var flash := _spawn_mesh(root, sph, Vector3(0, 0.9, 0), _emissive_mat(col.lightened(0.45), 4.0, 0.90))

	# Radial debris/spark streaks
	for i in range(6):
		var ang: float = float(i) * (TAU / 6.0)
		var bm := BoxMesh.new()
		bm.size = Vector3(0.14, 0.14, 0.85) * scale_mult
		var sp := _spawn_mesh(root, bm, Vector3(0, 0.9, 0), _emissive_mat(col.lightened(0.3), 3.0, 0.9), Vector3(0, ang, 0))
		var tw_s := host.create_tween()
		tw_s.tween_property(sp, "position", Vector3(sin(ang) * 2.4 * scale_mult, 0.9 + randf_range(-0.3, 0.8), cos(ang) * 2.4 * scale_mult), 0.32)
		tw_s.parallel().tween_property(sp, "scale", Vector3.ONE * 0.05, 0.32)

	var tw := host.create_tween()
	tw.tween_property(ring, "scale", Vector3(3.4, 0.45, 3.4) * scale_mult, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(flash, "scale", Vector3.ONE * 2.1 * scale_mult, 0.16)
	tw.tween_property(flash, "scale", Vector3.ONE * 0.02, 0.18)
	_auto_free(host, root, 0.45)

# --- ONE PIECE: RUBBER STRETCH PUNCH / RED HAWK / GATLING ---
static func spawn_rubber_punch(host: Node, parent: Node3D, from_pos: Vector3, to_pos: Vector3, fiery := false, haki := false) -> void:
	var root := Node3D.new()
	parent.add_child(root)
	var start: Vector3 = from_pos + Vector3(0, 1.35, 0)
	var end: Vector3 = to_pos + Vector3(0, 1.25, 0)
	var dist: float = maxf(0.5, start.distance_to(end))
	var mid: Vector3 = start.lerp(end, 0.5)

	var arm_col: Color = Color(0.14, 0.08, 0.12) if haki else Color(0.95, 0.72, 0.56)
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.13
	cyl.bottom_radius = 0.13
	cyl.height = dist
	var arm := _spawn_mesh(root, cyl, mid, _emissive_mat(arm_col, 1.4 if haki else 0.7, 1.0))
	arm.look_at_from_position(mid, end, Vector3.UP)
	arm.rotate_object_local(Vector3.RIGHT, PI * 0.5)

	var fist_m := SphereMesh.new()
	fist_m.radius = 0.48 if fiery else 0.34
	fist_m.height = fist_m.radius * 2.0
	var fist_col: Color = Color(1.0, 0.32, 0.06) if fiery else (Color(0.22, 0.08, 0.16) if haki else Color(0.96, 0.72, 0.56))
	var fist := _spawn_mesh(root, fist_m, start, _emissive_mat(fist_col, 3.8 if fiery else 1.8, 0.98))

	var tw := host.create_tween()
	tw.tween_property(fist, "position", end, 0.16).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	if fiery:
		# Flame spiral rings along arm
		for i in range(4):
			var tm := TorusMesh.new()
			tm.inner_radius = 0.25
			tm.outer_radius = 0.48
			var fr := _spawn_mesh(root, tm, start.lerp(end, float(i + 1) / 5.0), _emissive_mat(Color(1.0, 0.42, 0.08), 3.6, 0.85))
			fr.look_at(end, Vector3.UP)
			fr.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	_auto_free(host, root, 0.38)

# --- ONE PIECE: SWORD CRESCENT SLASHES (ONI GIRI / THREE THOUSAND WORLDS) ---
static func spawn_sword_slash(host: Node, parent: Node3D, pos: Vector3, col: Color, cross_x := false, count := 1) -> void:
	var root := Node3D.new()
	root.position = pos + Vector3(0, 1.25, 0)
	parent.add_child(root)
	var n_slashes: int = max(1, count)
	for i in range(n_slashes):
		var arc := TorusMesh.new()
		arc.inner_radius = 1.15
		arc.outer_radius = 1.55
		var s_col: Color = col if i % 2 == 0 else col.lightened(0.35)
		var sl := _spawn_mesh(root, arc, Vector3.ZERO, _emissive_mat(s_col, 3.8, 0.90))
		sl.scale = Vector3(1.25, 0.12, 1.25)
		if cross_x:
			sl.rotation = Vector3(0.4, 0.0, 0.72 if i % 2 == 0 else -0.72)
		else:
			sl.rotation = Vector3(randf_range(-0.6, 0.6), randf_range(-0.5, 0.5), randf_range(-0.8, 0.8))
		var tw := host.create_tween()
		tw.tween_property(sl, "scale", Vector3(2.2, 0.04, 2.2), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_auto_free(host, root, 0.36)

# --- NARUTO: RASENGAN / RASENSHURIKEN ---
static func spawn_rasengan(host: Node, parent: Node3D, from_pos: Vector3, to_pos: Vector3, shuriken := false) -> void:
	var root := Node3D.new()
	root.position = from_pos + Vector3(0, 1.35, 0)
	parent.add_child(root)

	var core_m := SphereMesh.new()
	core_m.radius = 0.55 if shuriken else 0.42
	core_m.height = core_m.radius * 2.0
	_spawn_mesh(root, core_m, Vector3.ZERO, _emissive_mat(Color(0.35, 0.85, 1.0), 4.2, 0.94))

	var ring_m := TorusMesh.new()
	ring_m.inner_radius = 0.50
	ring_m.outer_radius = 0.68
	var r1 := _spawn_mesh(root, ring_m, Vector3.ZERO, _emissive_mat(Color(0.75, 0.96, 1.0), 3.6, 0.85))
	var r2 := _spawn_mesh(root, ring_m, Vector3.ZERO, _emissive_mat(Color(0.20, 0.72, 1.0), 3.2, 0.85), Vector3(PI * 0.5, 0, 0))

	if shuriken:
		for i in range(4):
			var blade := BoxMesh.new()
			blade.size = Vector3(2.1, 0.08, 0.45)
			var b := _spawn_mesh(root, blade, Vector3.ZERO, _emissive_mat(Color(0.86, 0.98, 1.0), 4.0, 0.88), Vector3(0, float(i) * PI * 0.25, 0))
			var tw_b := host.create_tween()
			tw_b.tween_property(b, "rotation:y", b.rotation.y + TAU * 3.0, 0.48)

	var tw := host.create_tween()
	tw.tween_property(root, "position", to_pos + Vector3(0, 1.25, 0), 0.34 if shuriken else 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(r1, "rotation:y", TAU * 4.0, 0.34)
	tw.parallel().tween_property(r2, "rotation:x", TAU * 4.0, 0.34)
	if shuriken:
		tw.tween_property(root, "scale", Vector3.ONE * 3.8, 0.25)
	_auto_free(host, root, 0.68 if shuriken else 0.38)

# --- NARUTO: SHADOW CLONE SMOKE + DECOY RUSH ---
static func spawn_shadow_clones(host: Node, parent: Node3D, from_pos: Vector3, to_pos: Vector3, col: Color) -> void:
	var root := Node3D.new()
	parent.add_child(root)
	var offsets: Array = [Vector3(-1.4, 0, 0.7), Vector3(1.4, 0, 0.7), Vector3(-0.9, 0, -0.6), Vector3(0.9, 0, -0.6)]
	for i in range(offsets.size()):
		var off: Vector3 = offsets[i]
		# Smoke puff
		var puff := SphereMesh.new()
		puff.radius = 0.65
		puff.height = 1.3
		var sm := _spawn_mesh(root, puff, from_pos + off + Vector3(0, 1.0, 0), _emissive_mat(Color(0.92, 0.94, 0.98), 1.2, 0.75))
		# Translucent clone silhouette rushing target
		var cap := CapsuleMesh.new()
		cap.radius = 0.34
		cap.height = 1.45
		var clone := _spawn_mesh(root, cap, from_pos + off + Vector3(0, 1.0, 0), _emissive_mat(col, 2.2, 0.78))
		var tw := host.create_tween()
		tw.tween_property(sm, "scale", Vector3.ONE * 1.9, 0.18)
		tw.parallel().tween_property(clone, "position", to_pos + Vector3(randf_range(-0.6, 0.6), 1.0, randf_range(-0.5, 0.5)), 0.28).set_delay(float(i) * 0.05)
	_auto_free(host, root, 0.55)

# --- NARUTO: CHIDORI / LIGHTNING BLADE ---
static func spawn_lightning_strike(host: Node, parent: Node3D, pos: Vector3, col := Color(0.35, 0.82, 1.0), heavy := false) -> void:
	var root := Node3D.new()
	root.position = pos + Vector3(0, 1.2, 0)
	parent.add_child(root)
	var core := SphereMesh.new()
	core.radius = 0.48 if heavy else 0.34
	core.height = core.radius * 2.0
	_spawn_mesh(root, core, Vector3.ZERO, _emissive_mat(col.lightened(0.3), 4.5, 0.95))
	var bolt_count: int = 10 if heavy else 6
	for i in range(bolt_count):
		var bm := BoxMesh.new()
		bm.size = Vector3(0.08, 0.08, 2.1 if heavy else 1.4)
		var bolt := _spawn_mesh(root, bm, Vector3.ZERO, _emissive_mat(col, 4.2, 0.92), Vector3(randf_range(-1.2, 1.2), randf_range(0, TAU), randf_range(-1.2, 1.2)))
		var tw := host.create_tween()
		tw.tween_property(bolt, "scale", Vector3(0.4, 0.4, 1.6), 0.14)
		tw.tween_property(bolt, "scale", Vector3(1.2, 1.2, 0.2), 0.14)
	_auto_free(host, root, 0.38)

# --- DRAGON BALL Z: BEAM (KAMEHAMEHA / GALICK GUN / FINAL FLASH) ---
static func spawn_energy_beam(host: Node, parent: Node3D, from_pos: Vector3, to_pos: Vector3, core_col: Color, outer_col: Color, radius := 0.55) -> void:
	var root := Node3D.new()
	parent.add_child(root)
	var start: Vector3 = from_pos + Vector3(0, 1.35, 0)
	var end: Vector3 = to_pos + Vector3(0, 1.25, 0)
	var dist: float = maxf(1.0, start.distance_to(end))
	var mid: Vector3 = start.lerp(end, 0.5)

	# Charge sphere at hands
	var charge_m := SphereMesh.new()
	charge_m.radius = radius * 1.45
	charge_m.height = radius * 2.9
	var charge := _spawn_mesh(root, charge_m, start, _emissive_mat(core_col, 4.8, 0.96))

	# Inner bright beam core + outer plasma sleeve
	var c_in := CylinderMesh.new()
	c_in.top_radius = radius * 0.55
	c_in.bottom_radius = radius * 0.55
	c_in.height = dist
	var b_in := _spawn_mesh(root, c_in, mid, _emissive_mat(core_col.lightened(0.45), 5.0, 0.98))
	b_in.look_at_from_position(mid, end, Vector3.UP)
	b_in.rotate_object_local(Vector3.RIGHT, PI * 0.5)

	var c_out := CylinderMesh.new()
	c_out.top_radius = radius
	c_out.bottom_radius = radius
	c_out.height = dist
	var b_out := _spawn_mesh(root, c_out, mid, _emissive_mat(outer_col, 3.4, 0.62))
	b_out.look_at_from_position(mid, end, Vector3.UP)
	b_out.rotate_object_local(Vector3.RIGHT, PI * 0.5)

	b_in.scale = Vector3(0.05, 1.0, 0.05)
	b_out.scale = Vector3(0.05, 1.0, 0.05)
	var tw := host.create_tween()
	tw.tween_property(b_in, "scale", Vector3(1.25, 1.0, 1.25), 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(b_out, "scale", Vector3(1.45, 1.0, 1.45), 0.16)
	tw.tween_interval(0.28)
	tw.tween_property(b_in, "scale", Vector3(0.02, 1.0, 0.02), 0.18)
	tw.parallel().tween_property(b_out, "scale", Vector3(0.02, 1.0, 0.02), 0.18)
	tw.parallel().tween_property(charge, "scale", Vector3.ONE * 0.05, 0.18)
	_auto_free(host, root, 0.65)

# --- DRAGON BALL Z: SPIRIT BOMB (GIANT DESCENDING SPHERE) ---
static func spawn_spirit_bomb(host: Node, parent: Node3D, from_pos: Vector3, target_center: Vector3) -> void:
	var root := Node3D.new()
	root.position = from_pos + Vector3(0, 4.6, 0)
	parent.add_child(root)
	var core := SphereMesh.new()
	core.radius = 1.45
	core.height = 2.9
	_spawn_mesh(root, core, Vector3.ZERO, _emissive_mat(Color(0.55, 0.90, 1.0), 4.6, 0.94))
	var shell := SphereMesh.new()
	shell.radius = 1.85
	shell.height = 3.7
	_spawn_mesh(root, shell, Vector3.ZERO, _emissive_mat(Color(0.20, 0.62, 1.0), 3.0, 0.45))

	root.scale = Vector3.ONE * 0.25
	var tw := host.create_tween()
	tw.tween_property(root, "scale", Vector3.ONE * 1.35, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(root, "position", target_center + Vector3(0, 1.1, 0), 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(root, "scale", Vector3.ONE * 2.6, 0.18)
	_auto_free(host, root, 0.98)

# --- PERSISTENT TRANSFORMATION / BOSS AURA NODE ---
static func attach_aura(target: Node3D, col: Color, with_lightning := false) -> Node3D:
	var old := target.get_node_or_null("VFXAura")
	if old: old.queue_free()
	var aura := Node3D.new()
	aura.name = "VFXAura"
	target.add_child(aura)

	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.72
	cyl.bottom_radius = 0.95
	cyl.height = 2.5
	_spawn_mesh(aura, cyl, Vector3(0, 1.25, 0), _emissive_mat(col, 2.8, 0.30))

	var ring := TorusMesh.new()
	ring.inner_radius = 0.75
	ring.outer_radius = 1.08
	_spawn_mesh(aura, ring, Vector3(0, 0.12, 0), _emissive_mat(col.lightened(0.25), 3.4, 0.78))

	if with_lightning:
		for i in range(4):
			var bm := BoxMesh.new()
			bm.size = Vector3(0.06, 1.6, 0.06)
			var ang: float = float(i) * (PI * 0.5)
			_spawn_mesh(aura, bm, Vector3(sin(ang) * 0.85, 1.2, cos(ang) * 0.85), _emissive_mat(Color(0.85, 0.95, 1.0), 4.2, 0.88), Vector3(0.22, ang, -0.22))
	return aura

static func remove_aura(target: Node3D) -> void:
	if not is_instance_valid(target): return
	var old := target.get_node_or_null("VFXAura")
	if old: old.queue_free()

# --- BOSS TELEGRAPH WARNING RING ---
static func spawn_telegraph_ring(host: Node, parent: Node3D, pos: Vector3, col := Color(1.0, 0.18, 0.14)) -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = 1.15
	torus.outer_radius = 1.45
	var ring := _spawn_mesh(parent, torus, pos + Vector3(0, 0.15, 0), _emissive_mat(col, 4.0, 0.88))
	var tw := host.create_tween()
	tw.tween_property(ring, "scale", Vector3(1.5, 1.0, 1.5), 0.35)
	tw.tween_property(ring, "scale", Vector3(0.85, 1.0, 0.85), 0.25)
	_auto_free(host, ring, 0.65)
