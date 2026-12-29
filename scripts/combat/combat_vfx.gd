class_name CombatVFX
extends RefCounted

# ==============================================================================
# DOKKAN-STYLE 3D ANIME VFX LIBRARY (v14+)
# Shared material cache + dedicated 3D signature VFX for all 41+ attacks across
# One Piece, Naruto, and Dragon Ball Z, plus Z-vanish afterimages & K.O. bursts.
# ==============================================================================
static var _mat_cache: Dictionary = {}
static var speed_scale: float = 1.0

static func set_speed_scale(spd: float) -> void:
	speed_scale = clampf(spd, 0.5, 4.0)

static func _tw(host: Node) -> Tween:
	var tw := host.create_tween()
	tw.set_speed_scale(speed_scale)
	return tw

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
	var tw := _tw(host)
	tw.tween_interval(dur)
	tw.tween_callback(func():
		if is_instance_valid(node):
			node.queue_free()
	)

# --- Z-VANISH / DASH AFTERIMAGE SILHOUETTE ---
static func spawn_afterimage(host: Node, parent: Node3D, pos: Vector3, rot_y: float, col: Color, dur := 0.24) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	parent.add_child(root)

	var body := CapsuleMesh.new()
	body.radius = 0.32
	body.height = 1.48
	var mi := _spawn_mesh(root, body, Vector3(0, 0.98, 0), _emissive_mat(col.lightened(0.25), 2.6, 0.55))

	var ring := TorusMesh.new()
	ring.inner_radius = 0.25
	ring.outer_radius = 0.55
	var r := _spawn_mesh(root, ring, Vector3(0, 0.95, 0), _emissive_mat(col.lightened(0.45), 3.4, 0.72), Vector3(PI * 0.5, 0, 0))

	var tw := _tw(host)
	tw.tween_property(mi, "scale", Vector3(1.25, 1.05, 0.65), dur)
	tw.parallel().tween_property(r, "scale", Vector3(2.4, 2.4, 0.2), dur)
	_auto_free(host, root, dur + 0.04)

# --- IMPACT SHOCKWAVE & GROUND CRATER ---
static func spawn_impact_burst(host: Node, parent: Node3D, pos: Vector3, col: Color, scale_mult := 1.0) -> void:
	var root := Node3D.new()
	root.position = pos
	parent.add_child(root)

	var torus := TorusMesh.new()
	torus.inner_radius = 0.35
	torus.outer_radius = 0.68
	var ring := _spawn_mesh(root, torus, Vector3(0, 0.28, 0), _emissive_mat(col, 3.6, 0.88))
	ring.scale = Vector3.ONE * 0.35 * scale_mult

	var ring2 := _spawn_mesh(root, torus, Vector3(0, 1.05, 0), _emissive_mat(col.lightened(0.4), 4.0, 0.78), Vector3(0.6, 0.4, 0.8))
	ring2.scale = Vector3.ONE * 0.25 * scale_mult

	var sph := SphereMesh.new()
	sph.radius = 0.55 * scale_mult
	sph.height = 1.1 * scale_mult
	var flash := _spawn_mesh(root, sph, Vector3(0, 0.95, 0), _emissive_mat(col.lightened(0.5), 4.5, 0.92))

	for i in range(8):
		var ang: float = float(i) * (TAU / 8.0)
		var bm := BoxMesh.new()
		bm.size = Vector3(0.12, 0.12, 0.95) * scale_mult
		var sp := _spawn_mesh(root, bm, Vector3(0, 0.95, 0), _emissive_mat(col.lightened(0.35), 3.4, 0.92), Vector3(randf_range(-0.3, 0.3), ang, 0))
		var tw_s := _tw(host)
		tw_s.tween_property(sp, "position", Vector3(sin(ang) * 2.8 * scale_mult, 0.95 + randf_range(-0.2, 1.1), cos(ang) * 2.8 * scale_mult), 0.30)
		tw_s.parallel().tween_property(sp, "scale", Vector3.ONE * 0.04, 0.30)

	var tw := _tw(host)
	tw.tween_property(ring, "scale", Vector3(3.8, 0.45, 3.8) * scale_mult, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(ring2, "scale", Vector3(2.8, 0.2, 2.8) * scale_mult, 0.30)
	tw.parallel().tween_property(flash, "scale", Vector3.ONE * 2.2 * scale_mult, 0.14)
	tw.tween_property(flash, "scale", Vector3.ONE * 0.02, 0.18)
	_auto_free(host, root, 0.48)

# --- MASSIVE K.O. FINISHER SHOCKWAVE ---
static func spawn_ko_shockwave(host: Node, parent: Node3D, pos: Vector3, col: Color) -> void:
	spawn_impact_burst(host, parent, pos, col, 2.1)
	var root := Node3D.new()
	root.position = pos + Vector3(0, 0.2, 0)
	parent.add_child(root)
	for i in range(3):
		var tm := TorusMesh.new()
		tm.inner_radius = 0.55
		tm.outer_radius = 0.95
		var r := _spawn_mesh(root, tm, Vector3(0, float(i) * 0.45, 0), _emissive_mat(col.lightened(0.35 * float(i)), 4.6, 0.88))
		r.scale = Vector3.ONE * 0.3
		var tw := _tw(host)
		tw.tween_property(r, "scale", Vector3(5.5 + float(i) * 1.4, 0.4, 5.5 + float(i) * 1.4), 0.55).set_delay(float(i) * 0.07).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_auto_free(host, root, 0.85)

# --- ONE PIECE: RUBBER STRETCH PUNCH / RED HAWK / GATLING ---
static func spawn_rubber_punch(host: Node, parent: Node3D, from_pos: Vector3, to_pos: Vector3, fiery := false, haki := false) -> void:
	var root := Node3D.new()
	parent.add_child(root)
	var start: Vector3 = from_pos + Vector3(0, 1.35, 0)
	var end: Vector3 = to_pos + Vector3(0, 1.25, 0)
	var dist: float = maxf(0.5, start.distance_to(end))
	var mid: Vector3 = start.lerp(end, 0.5)

	var arm_col: Color = Color(0.14, 0.08, 0.14) if haki else Color(0.95, 0.72, 0.56)
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.13
	cyl.bottom_radius = 0.13
	cyl.height = dist
	var arm := _spawn_mesh(root, cyl, mid, _emissive_mat(arm_col, 1.6 if haki else 0.8, 1.0))
	arm.look_at_from_position(mid, end, Vector3.UP)
	arm.rotate_object_local(Vector3.RIGHT, PI * 0.5)

	var fist_m := SphereMesh.new()
	fist_m.radius = 0.52 if fiery else 0.36
	fist_m.height = fist_m.radius * 2.0
	var fist_col: Color = Color(1.0, 0.30, 0.06) if fiery else (Color(0.24, 0.08, 0.18) if haki else Color(0.96, 0.72, 0.56))
	var fist := _spawn_mesh(root, fist_m, start, _emissive_mat(fist_col, 4.2 if fiery else 2.0, 0.98))

	var tw := _tw(host)
	tw.tween_property(fist, "position", end, 0.15).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	if fiery:
		for i in range(5):
			var tm := TorusMesh.new()
			tm.inner_radius = 0.25
			tm.outer_radius = 0.52
			var fr := _spawn_mesh(root, tm, start.lerp(end, float(i + 1) / 6.0), _emissive_mat(Color(1.0, 0.42, 0.06), 4.0, 0.88))
			fr.look_at(end, Vector3.UP)
			fr.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	_auto_free(host, root, 0.42)

# --- ONE PIECE: GEAR 5 BAJRANG GUN (COLOSSAL SKY FIST) ---
static func spawn_colossal_fist(host: Node, parent: Node3D, target_center: Vector3) -> void:
	var root := Node3D.new()
	root.position = target_center + Vector3(0, 7.8, 0)
	parent.add_child(root)
	var fist := SphereMesh.new()
	fist.radius = 2.05
	fist.height = 4.1
	_spawn_mesh(root, fist, Vector3.ZERO, _emissive_mat(Color(0.18, 0.06, 0.14), 2.2, 0.98))
	var halo := TorusMesh.new()
	halo.inner_radius = 2.1
	halo.outer_radius = 2.65
	_spawn_mesh(root, halo, Vector3(0, -0.4, 0), _emissive_mat(Color(1.0, 0.22, 0.18), 4.8, 0.88))
	var cloud := TorusMesh.new()
	cloud.inner_radius = 1.6
	cloud.outer_radius = 2.2
	_spawn_mesh(root, cloud, Vector3(0, 1.4, 0), _emissive_mat(Color(1.0, 0.96, 0.88), 3.6, 0.85))
	var tw := _tw(host)
	tw.tween_property(root, "position", target_center + Vector3(0, 1.4, 0), 0.34).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tw.tween_property(root, "scale", Vector3(1.5, 0.65, 1.5), 0.14)
	_auto_free(host, root, 0.72)

# --- ONE PIECE: SWORD CRESCENT SLASHES & DIVINE DEPARTURE ---
static func spawn_sword_slash(host: Node, parent: Node3D, pos: Vector3, col: Color, cross_x := false, count := 1) -> void:
	var root := Node3D.new()
	root.position = pos + Vector3(0, 1.25, 0)
	parent.add_child(root)
	var n_slashes: int = max(1, count)
	for i in range(n_slashes):
		var arc := TorusMesh.new()
		arc.inner_radius = 1.2
		arc.outer_radius = 1.65
		var s_col: Color = col if i % 2 == 0 else col.lightened(0.38)
		var sl := _spawn_mesh(root, arc, Vector3.ZERO, _emissive_mat(s_col, 4.2, 0.92))
		sl.scale = Vector3(1.3, 0.10, 1.3)
		if cross_x:
			sl.rotation = Vector3(0.35, 0.0, 0.75 if i % 2 == 0 else -0.75)
		else:
			sl.rotation = Vector3(randf_range(-0.65, 0.65), randf_range(-0.55, 0.55), randf_range(-0.85, 0.85))
		var tw := _tw(host)
		tw.tween_property(sl, "scale", Vector3(2.45, 0.03, 2.45), 0.26).set_delay(float(i) * 0.03).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_auto_free(host, root, 0.45)

static func spawn_haki_cleave(host: Node, parent: Node3D, from_pos: Vector3, to_pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = from_pos + Vector3(0, 1.35, 0)
	parent.add_child(root)
	var arc := TorusMesh.new()
	arc.inner_radius = 1.6
	arc.outer_radius = 2.4
	var wave := _spawn_mesh(root, arc, Vector3.ZERO, _emissive_mat(Color(0.95, 0.12, 0.16), 4.8, 0.92), Vector3(0.25, 0.0, 0.55))
	var dark := _spawn_mesh(root, arc, Vector3(0, 0.1, 0), _emissive_mat(Color(0.12, 0.02, 0.06), 2.5, 0.95), Vector3(0.25, 0.0, 0.55))
	dark.scale = Vector3(0.92, 0.5, 0.92)
	var tw := _tw(host)
	tw.tween_property(root, "position", to_pos + Vector3(0, 1.25, 0), 0.28).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(wave, "scale", Vector3(2.6, 0.25, 2.6), 0.28)
	_auto_free(host, root, 0.48)

# --- ONE PIECE: DRAGON TWISTER / DIABLE JAMBE FLAME VORTEX ---
static func spawn_vortex_column(host: Node, parent: Node3D, pos: Vector3, col: Color, height := 5.2) -> void:
	var root := Node3D.new()
	root.position = pos
	parent.add_child(root)
	for i in range(6):
		var tm := TorusMesh.new()
		var r_base := 0.75 + float(i) * 0.28
		tm.inner_radius = r_base * 0.72
		tm.outer_radius = r_base
		var ring := _spawn_mesh(root, tm, Vector3(0, 0.35 + float(i) * (height / 6.0), 0), _emissive_mat(col.lightened(0.08 * float(i)), 4.0, 0.85), Vector3(0.18, float(i) * 0.7, -0.18))
		var tw := _tw(host)
		tw.tween_property(ring, "rotation:y", ring.rotation.y + TAU * 3.0, 0.48)
		tw.parallel().tween_property(ring, "scale", Vector3(1.85, 1.15, 1.85), 0.48)
	_auto_free(host, root, 0.56)

# --- ONE PIECE: WHITEBEARD SEAQUAKE AIR-CRACK SHATTER ---
static func spawn_air_crack_quake(host: Node, parent: Node3D, from_pos: Vector3, target_center: Vector3) -> void:
	var root := Node3D.new()
	parent.add_child(root)
	var dome := SphereMesh.new()
	dome.radius = 1.1
	dome.height = 2.2
	var bubble := _spawn_mesh(root, dome, from_pos + Vector3(0, 1.35, 0), _emissive_mat(Color(0.92, 0.97, 1.0), 4.4, 0.65))
	for i in range(10):
		var shard := BoxMesh.new()
		shard.size = Vector3(0.08, 1.8, 0.16)
		var ang := float(i) * (TAU / 10.0)
		var sh := _spawn_mesh(root, shard, target_center + Vector3(cos(ang) * 1.6, 1.2, sin(ang) * 1.6), _emissive_mat(Color(0.85, 0.94, 1.0), 4.0, 0.88), Vector3(randf_range(-0.6, 0.6), ang, randf_range(-0.6, 0.6)))
		var tw_s := _tw(host)
		tw_s.tween_property(sh, "position", target_center + Vector3(cos(ang) * 4.2, 2.2, sin(ang) * 4.2), 0.38)
	var tw := _tw(host)
	tw.tween_property(bubble, "scale", Vector3.ONE * 3.2, 0.24)
	spawn_ko_shockwave(host, parent, target_center, Color(0.82, 0.94, 1.0))
	_auto_free(host, root, 0.60)

# --- ONE PIECE: TRAFALGAR LAW ROOM + GAMMA KNIFE ---
static func spawn_room_dome(host: Node, parent: Node3D, target_center: Vector3) -> void:
	var root := Node3D.new()
	root.position = target_center + Vector3(0, 1.0, 0)
	parent.add_child(root)
	var sph := SphereMesh.new()
	sph.radius = 4.6
	sph.height = 9.2
	var dome := _spawn_mesh(root, sph, Vector3.ZERO, _emissive_mat(Color(0.18, 0.86, 1.0), 2.4, 0.22))
	dome.scale = Vector3.ONE * 0.1
	var tw := _tw(host)
	tw.tween_property(dome, "scale", Vector3.ONE * 1.15, 0.24).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.25)
	tw.tween_property(dome, "scale", Vector3.ONE * 0.05, 0.16)
	spawn_sword_slash(host, parent, target_center, Color(0.24, 1.0, 0.56), true, 3)
	_auto_free(host, root, 0.70)

# --- ONE PIECE / NARUTO: STORM CLOUD & SKY LIGHTNING PILLARS ---
static func spawn_storm_pillar(host: Node, parent: Node3D, target_center: Vector3, col := Color(0.35, 0.88, 1.0), big := false) -> void:
	var root := Node3D.new()
	root.position = target_center
	parent.add_child(root)
	var cloud := SphereMesh.new()
	cloud.radius = 2.6 if big else 1.8
	cloud.height = 1.6
	_spawn_mesh(root, cloud, Vector3(0, 6.2, 0), _emissive_mat(Color(0.25, 0.30, 0.42), 1.4, 0.88))
	var bolt := CylinderMesh.new()
	bolt.top_radius = 0.42 if big else 0.24
	bolt.bottom_radius = 0.65 if big else 0.36
	bolt.height = 6.2
	var b := _spawn_mesh(root, bolt, Vector3(0, 3.1, 0), _emissive_mat(col.lightened(0.35), 5.0, 0.94))
	var tw := _tw(host)
	tw.tween_property(b, "scale", Vector3(1.6, 1.0, 1.6), 0.14)
	tw.tween_property(b, "scale", Vector3(0.05, 1.0, 0.05), 0.24)
	spawn_lightning_strike(host, parent, target_center, col, big)
	_auto_free(host, root, 0.55)

# --- NARUTO: RASENGAN / RASENSHURIKEN ---
static func spawn_rasengan(host: Node, parent: Node3D, from_pos: Vector3, to_pos: Vector3, shuriken := false) -> void:
	var root := Node3D.new()
	root.position = from_pos + Vector3(0, 1.35, 0)
	parent.add_child(root)

	var core_m := SphereMesh.new()
	core_m.radius = 0.58 if shuriken else 0.45
	core_m.height = core_m.radius * 2.0
	_spawn_mesh(root, core_m, Vector3.ZERO, _emissive_mat(Color(0.35, 0.85, 1.0), 4.6, 0.95))

	var ring_m := TorusMesh.new()
	ring_m.inner_radius = 0.52
	ring_m.outer_radius = 0.72
	var r1 := _spawn_mesh(root, ring_m, Vector3.ZERO, _emissive_mat(Color(0.78, 0.97, 1.0), 3.8, 0.88))
	var r2 := _spawn_mesh(root, ring_m, Vector3.ZERO, _emissive_mat(Color(0.20, 0.72, 1.0), 3.4, 0.88), Vector3(PI * 0.5, 0, 0))

	if shuriken:
		for i in range(4):
			var blade := BoxMesh.new()
			blade.size = Vector3(2.4, 0.08, 0.48)
			var b := _spawn_mesh(root, blade, Vector3.ZERO, _emissive_mat(Color(0.88, 0.99, 1.0), 4.4, 0.90), Vector3(0, float(i) * PI * 0.25, 0))
			var tw_b := _tw(host)
			tw_b.tween_property(b, "rotation:y", b.rotation.y + TAU * 4.0, 0.48)

	var tw := _tw(host)
	tw.tween_property(root, "position", to_pos + Vector3(0, 1.25, 0), 0.30 if shuriken else 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(r1, "rotation:y", TAU * 5.0, 0.30)
	tw.parallel().tween_property(r2, "rotation:x", TAU * 5.0, 0.30)
	if shuriken:
		tw.tween_property(root, "scale", Vector3.ONE * 4.2, 0.26)
	_auto_free(host, root, 0.68 if shuriken else 0.40)

# --- NARUTO: SHADOW CLONE SMOKE + DECOY RUSH ---
static func spawn_shadow_clones(host: Node, parent: Node3D, from_pos: Vector3, to_pos: Vector3, col: Color) -> void:
	var root := Node3D.new()
	parent.add_child(root)
	var offsets: Array = [Vector3(-1.8, 0, 0.9), Vector3(1.8, 0, 0.9), Vector3(-1.3, 0, -0.7), Vector3(1.3, 0, -0.7), Vector3(-0.6, 0, 1.4), Vector3(0.6, 0, 1.4)]
	for i in range(offsets.size()):
		var off: Vector3 = offsets[i]
		var puff := SphereMesh.new()
		puff.radius = 0.65
		puff.height = 1.3
		var sm := _spawn_mesh(root, puff, from_pos + off + Vector3(0, 1.0, 0), _emissive_mat(Color(0.94, 0.96, 1.0), 1.4, 0.78))
		var cap := CapsuleMesh.new()
		cap.radius = 0.34
		cap.height = 1.48
		var clone := _spawn_mesh(root, cap, from_pos + off + Vector3(0, 1.0, 0), _emissive_mat(col, 2.5, 0.82))
		var tw := _tw(host)
		tw.tween_property(sm, "scale", Vector3.ONE * 2.0, 0.16)
		tw.parallel().tween_property(clone, "position", to_pos + Vector3(randf_range(-0.65, 0.65), 1.0, randf_range(-0.55, 0.55)), 0.25).set_delay(float(i) * 0.04)
	_auto_free(host, root, 0.60)

# --- NARUTO: CHIDORI / LIGHTNING BLADE ---
static func spawn_lightning_strike(host: Node, parent: Node3D, pos: Vector3, col := Color(0.35, 0.82, 1.0), heavy := false) -> void:
	var root := Node3D.new()
	root.position = pos + Vector3(0, 1.2, 0)
	parent.add_child(root)
	var core := SphereMesh.new()
	core.radius = 0.52 if heavy else 0.36
	core.height = core.radius * 2.0
	_spawn_mesh(root, core, Vector3.ZERO, _emissive_mat(col.lightened(0.35), 4.8, 0.96))
	var bolt_count: int = 12 if heavy else 7
	for i in range(bolt_count):
		var bm := BoxMesh.new()
		bm.size = Vector3(0.08, 0.08, 2.3 if heavy else 1.5)
		var bolt := _spawn_mesh(root, bm, Vector3.ZERO, _emissive_mat(col, 4.4, 0.94), Vector3(randf_range(-1.2, 1.2), randf_range(0, TAU), randf_range(-1.2, 1.2)))
		var tw := _tw(host)
		tw.tween_property(bolt, "scale", Vector3(0.4, 0.4, 1.7), 0.14)
		tw.tween_property(bolt, "scale", Vector3(1.2, 1.2, 0.2), 0.14)
	_auto_free(host, root, 0.40)

# --- NARUTO: KAMUI VORTEX / AMATERASU / SAND BURIAL / TENGAI SHINSEI / INDRA ARROW / CHERRY QUAKE ---
static func spawn_kamui_vortex(host: Node, parent: Node3D, target_center: Vector3) -> void:
	var root := Node3D.new()
	root.position = target_center + Vector3(0, 1.5, 0)
	parent.add_child(root)
	for i in range(5):
		var tm := TorusMesh.new()
		tm.inner_radius = 0.5 + float(i) * 0.45
		tm.outer_radius = 0.72 + float(i) * 0.48
		var c := Color(0.92, 0.14, 0.22) if i % 2 == 0 else Color(0.10, 0.04, 0.16)
		var r := _spawn_mesh(root, tm, Vector3.ZERO, _emissive_mat(c, 4.2, 0.90), Vector3(PI * 0.5, 0, float(i) * 0.6))
		var tw := _tw(host)
		tw.tween_property(r, "rotation:z", r.rotation.z + TAU * 3.0, 0.45)
		tw.parallel().tween_property(r, "scale", Vector3.ONE * 0.08, 0.45)
	_auto_free(host, root, 0.52)

static func spawn_black_flames(host: Node, parent: Node3D, target_center: Vector3) -> void:
	var root := Node3D.new()
	root.position = target_center
	parent.add_child(root)
	for i in range(7):
		var ang := float(i) * (TAU / 7.0)
		var r_off := 0.0 if i == 0 else 1.45
		var cone := CylinderMesh.new()
		cone.top_radius = 0.12
		cone.bottom_radius = 0.68
		cone.height = 3.2
		var p := Vector3(cos(ang) * r_off, 1.6, sin(ang) * r_off)
		_spawn_mesh(root, cone, p, _emissive_mat(Color(0.05, 0.02, 0.08), 1.4, 0.96))
		var rim := _spawn_mesh(root, cone, p, _emissive_mat(Color(0.92, 0.14, 0.18), 4.2, 0.42))
		rim.scale = Vector3(1.18, 1.05, 1.18)
	var tw := _tw(host)
	root.scale = Vector3(0.4, 0.1, 0.4)
	tw.tween_property(root, "scale", Vector3(1.25, 1.35, 1.25), 0.24).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.25)
	tw.tween_property(root, "scale", Vector3(0.1, 0.05, 0.1), 0.18)
	_auto_free(host, root, 0.72)

static func spawn_sand_tsunami(host: Node, parent: Node3D, target_center: Vector3) -> void:
	var root := Node3D.new()
	root.position = target_center
	parent.add_child(root)
	for i in range(8):
		var ang := float(i) * (TAU / 8.0)
		var col_m := CylinderMesh.new()
		col_m.top_radius = 0.45
		col_m.bottom_radius = 0.85
		col_m.height = 3.6
		var pillar := _spawn_mesh(root, col_m, Vector3(cos(ang) * 3.4, 1.6, sin(ang) * 3.4), _emissive_mat(Color(0.84, 0.66, 0.34), 1.8, 0.92))
		var tw := _tw(host)
		tw.tween_property(pillar, "position", Vector3(cos(ang) * 0.45, 1.6, sin(ang) * 0.45), 0.32).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	_auto_free(host, root, 0.56)

static func spawn_sky_meteor(host: Node, parent: Node3D, target_center: Vector3) -> void:
	var root := Node3D.new()
	root.position = target_center + Vector3(-2.5, 9.5, -2.0)
	parent.add_child(root)
	var rock := SphereMesh.new()
	rock.radius = 2.45
	rock.height = 4.9
	_spawn_mesh(root, rock, Vector3.ZERO, _emissive_mat(Color(0.32, 0.18, 0.14), 1.6, 1.0))
	var aura := SphereMesh.new()
	aura.radius = 2.85
	aura.height = 5.7
	_spawn_mesh(root, aura, Vector3.ZERO, _emissive_mat(Color(1.0, 0.38, 0.08), 4.2, 0.46))
	var tw := _tw(host)
	tw.tween_property(root, "position", target_center + Vector3(0, 1.3, 0), 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(root, "rotation", Vector3(2.2, 3.1, 1.4), 0.42)
	tw.tween_property(root, "scale", Vector3.ONE * 2.2, 0.18)
	_auto_free(host, root, 0.72)

static func spawn_indra_arrow(host: Node, parent: Node3D, from_pos: Vector3, to_pos: Vector3) -> void:
	var start := from_pos + Vector3(0, 4.4, 0)
	var end := to_pos + Vector3(0, 1.2, 0)
	spawn_energy_beam(host, parent, start - Vector3(0, 1.35, 0), end - Vector3(0, 1.25, 0), Color(0.86, 0.72, 1.0), Color(0.48, 0.16, 1.0), 0.48)
	spawn_lightning_strike(host, parent, to_pos, Color(0.66, 0.45, 1.0), true)

static func spawn_cherry_quake(host: Node, parent: Node3D, target_center: Vector3) -> void:
	spawn_ko_shockwave(host, parent, target_center, Color(1.0, 0.48, 0.72))
	var root := Node3D.new()
	root.position = target_center + Vector3(0, 0.5, 0)
	parent.add_child(root)
	for i in range(12):
		var pet := BoxMesh.new()
		pet.size = Vector3(0.28, 0.05, 0.18)
		var p := _spawn_mesh(root, pet, Vector3.ZERO, _emissive_mat(Color(1.0, 0.62, 0.80), 3.2, 0.92), Vector3(randf(), randf(), randf()))
		var ang := float(i) * (TAU / 12.0)
		var tw := _tw(host)
		tw.tween_property(p, "position", Vector3(cos(ang) * 3.8, randf_range(1.2, 3.4), sin(ang) * 3.8), 0.45)
	_auto_free(host, root, 0.55)

# --- DRAGON BALL Z: BEAMS, SPIRAL BEAM, BARRAGE & SPIRIT BOMB ---
static func spawn_energy_beam(host: Node, parent: Node3D, from_pos: Vector3, to_pos: Vector3, core_col: Color, outer_col: Color, radius := 0.58) -> void:
	var root := Node3D.new()
	parent.add_child(root)
	var start: Vector3 = from_pos + Vector3(0, 1.35, 0)
	var end: Vector3 = to_pos + Vector3(0, 1.25, 0)
	var dist: float = maxf(1.0, start.distance_to(end))
	var mid: Vector3 = start.lerp(end, 0.5)

	var charge_m := SphereMesh.new()
	charge_m.radius = radius * 1.55
	charge_m.height = radius * 3.1
	var charge := _spawn_mesh(root, charge_m, start, _emissive_mat(core_col, 5.0, 0.96))

	var c_in := CylinderMesh.new()
	c_in.top_radius = radius * 0.55
	c_in.bottom_radius = radius * 0.55
	c_in.height = dist
	var b_in := _spawn_mesh(root, c_in, mid, _emissive_mat(core_col.lightened(0.45), 5.4, 0.98))
	b_in.look_at_from_position(mid, end, Vector3.UP)
	b_in.rotate_object_local(Vector3.RIGHT, PI * 0.5)

	var c_out := CylinderMesh.new()
	c_out.top_radius = radius
	c_out.bottom_radius = radius
	c_out.height = dist
	var b_out := _spawn_mesh(root, c_out, mid, _emissive_mat(outer_col, 3.8, 0.66))
	b_out.look_at_from_position(mid, end, Vector3.UP)
	b_out.rotate_object_local(Vector3.RIGHT, PI * 0.5)

	# Shockwave rings along beam barrel (classic Dokkan beam visual!)
	for i in range(4):
		var rm := TorusMesh.new()
		rm.inner_radius = radius * 1.05
		rm.outer_radius = radius * 1.45
		var rr := _spawn_mesh(root, rm, start.lerp(end, float(i + 1) / 5.0), _emissive_mat(outer_col.lightened(0.25), 4.0, 0.80))
		rr.look_at(end, Vector3.UP)
		rr.rotate_object_local(Vector3.RIGHT, PI * 0.5)

	b_in.scale = Vector3(0.05, 1.0, 0.05)
	b_out.scale = Vector3(0.05, 1.0, 0.05)
	var tw := _tw(host)
	tw.tween_property(b_in, "scale", Vector3(1.3, 1.0, 1.3), 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(b_out, "scale", Vector3(1.55, 1.0, 1.55), 0.16)
	tw.tween_interval(0.32)
	tw.tween_property(b_in, "scale", Vector3(0.02, 1.0, 0.02), 0.18)
	tw.parallel().tween_property(b_out, "scale", Vector3(0.02, 1.0, 0.02), 0.18)
	tw.parallel().tween_property(charge, "scale", Vector3.ONE * 0.05, 0.18)
	_auto_free(host, root, 0.72)

static func spawn_projectile_barrage(host: Node, parent: Node3D, from_pos: Vector3, to_pos: Vector3, col: Color, count := 6, thin_laser := false) -> void:
	var root := Node3D.new()
	parent.add_child(root)
	var start := from_pos + Vector3(0, 1.35, 0)
	for i in range(count):
		var off := Vector3(randf_range(-0.9, 0.9), randf_range(-0.2, 0.8), randf_range(-0.6, 0.6))
		var mesh: Mesh
		if thin_laser:
			var bm := BoxMesh.new()
			bm.size = Vector3(0.10, 0.10, 1.85)
			mesh = bm
		else:
			var sm := SphereMesh.new()
			sm.radius = 0.28
			sm.height = 0.56
			mesh = sm
		var p := _spawn_mesh(root, mesh, start + Vector3(randf_range(-0.3, 0.3), randf_range(-0.1, 0.3), 0), _emissive_mat(col, 4.4, 0.95))
		p.look_at(to_pos + off + Vector3(0, 1.1, 0), Vector3.UP)
		var tw := _tw(host)
		tw.tween_property(p, "position", to_pos + off + Vector3(0, 1.1, 0), 0.20).set_delay(float(i) * 0.045)
	_auto_free(host, root, 0.58)

static func spawn_spirit_bomb(host: Node, parent: Node3D, from_pos: Vector3, target_center: Vector3) -> void:
	var root := Node3D.new()
	root.position = from_pos + Vector3(0, 5.2, 0)
	parent.add_child(root)
	var core := SphereMesh.new()
	core.radius = 1.65
	core.height = 3.3
	_spawn_mesh(root, core, Vector3.ZERO, _emissive_mat(Color(0.55, 0.92, 1.0), 4.8, 0.95))
	var shell := SphereMesh.new()
	shell.radius = 2.15
	shell.height = 4.3
	_spawn_mesh(root, shell, Vector3.ZERO, _emissive_mat(Color(0.20, 0.62, 1.0), 3.4, 0.48))

	root.scale = Vector3.ONE * 0.25
	var tw := _tw(host)
	tw.tween_property(root, "scale", Vector3.ONE * 1.45, 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(root, "position", target_center + Vector3(0, 1.1, 0), 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(root, "scale", Vector3.ONE * 2.9, 0.18)
	_auto_free(host, root, 1.05)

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
	var tw := _tw(host)
	tw.tween_property(ring, "scale", Vector3(1.5, 1.0, 1.5), 0.35)
	tw.tween_property(ring, "scale", Vector3(0.85, 1.0, 0.85), 0.25)
	_auto_free(host, ring, 0.65)

# --- GROUND-PROJECTED ENEMY AOE DANGER ZONE TELEGRAPH ---
static func spawn_aoe_danger_zone(host: Node, parent: Node3D, pos: Vector3, radius := 4.0, dur := 0.78, col := Color(1.0, 0.18, 0.12)) -> Node3D:
	var root := Node3D.new()
	root.position = pos + Vector3(0, 0.10, 0)
	parent.add_child(root)
	var outer := TorusMesh.new()
	outer.inner_radius = maxf(0.2, radius - 0.18)
	outer.outer_radius = radius
	_spawn_mesh(root, outer, Vector3.ZERO, _emissive_mat(col, 4.2, 0.92))
	var disc := CylinderMesh.new()
	disc.top_radius = radius * 0.96
	disc.bottom_radius = radius * 0.96
	disc.height = 0.05
	var fill := _spawn_mesh(root, disc, Vector3.ZERO, _emissive_mat(col, 2.2, 0.30))
	fill.scale = Vector3(0.15, 1.0, 0.15)
	var tw := _tw(host)
	tw.tween_property(fill, "scale", Vector3(1.0, 1.0, 1.0), dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_auto_free(host, root, dur + 0.12)
	return root

# --- ZORO THREE SWORD STYLE (SANTORYU) VISIBLE 3-KATANA ATTACHMENTS ---
static func attach_santoryu_blades(target: Node3D, haki_enma := false) -> Node3D:
	if not is_instance_valid(target): return null
	var old := target.get_node_or_null("SantoryuBlades")
	if old: old.queue_free()
	var blades := Node3D.new()
	blades.name = "SantoryuBlades"
	target.add_child(blades)
	var steel_col: Color = Color(0.24, 0.95, 0.45) if haki_enma else Color(0.88, 0.94, 1.0)
	var hilt_wado := _emissive_mat(Color(0.95, 0.95, 0.98), 0.9, 1.0)
	var hilt_enma := _emissive_mat(Color(0.45, 0.14, 0.62), 1.4, 1.0)
	var hilt_kitetsu := _emissive_mat(Color(0.75, 0.12, 0.16), 1.2, 1.0)
	var blade_mat := _emissive_mat(steel_col, 2.6 if haki_enma else 1.4, 0.96)
	var bm := BoxMesh.new(); bm.size = Vector3(0.045, 0.09, 1.38)
	var hm := CylinderMesh.new(); hm.top_radius = 0.04; hm.bottom_radius = 0.04; hm.height = 0.32
	# Right-hand Katana (Enma)
	var rh := Node3D.new(); rh.position = Vector3(0.48, 1.02, 0.38); rh.rotation = Vector3(-0.22, -0.25, 0.12); blades.add_child(rh)
	_spawn_mesh(rh, hm, Vector3(0, 0, -0.16), hilt_enma, Vector3(PI * 0.5, 0, 0))
	_spawn_mesh(rh, bm, Vector3(0, 0, 0.65), blade_mat)
	# Left-hand Katana (Sandai Kitetsu)
	var lh := Node3D.new(); lh.position = Vector3(-0.48, 1.02, 0.38); lh.rotation = Vector3(-0.18, 0.25, -0.12); blades.add_child(lh)
	_spawn_mesh(lh, hm, Vector3(0, 0, -0.16), hilt_kitetsu, Vector3(PI * 0.5, 0, 0))
	_spawn_mesh(lh, bm, Vector3(0, 0, 0.65), blade_mat)
	# Mouth Katana (Wado Ichimonji — horizontal across jaw!)
	var mh := Node3D.new(); mh.position = Vector3(0.0, 1.54, 0.24); mh.rotation = Vector3(0.0, PI * 0.5, 0.04); blades.add_child(mh)
	_spawn_mesh(mh, hm, Vector3(0, 0, -0.18), hilt_wado, Vector3(PI * 0.5, 0, 0))
	_spawn_mesh(mh, bm, Vector3(0, 0, 0.62), _emissive_mat(Color(0.92, 0.98, 1.0), 2.0, 0.98))
	return blades

# --- LUFFY GUM-GUM WHIP (WIDE SWEEPING ELASTIC LEG ARC) ---
static func spawn_rubber_whip(host: Node, parent: Node3D, from_pos: Vector3, to_pos: Vector3, haki := false) -> void:
	var root := Node3D.new()
	root.position = from_pos + Vector3(0, 0.95, 0)
	parent.add_child(root)
	var dir := to_pos - from_pos; dir.y = 0.0
	var dist := clampf(dir.length(), 3.2, 8.2)
	var base_yaw := atan2(dir.x, dir.z) if dir.length() > 0.1 else 0.0
	root.rotation.y = base_yaw - 1.05
	var arm_col: Color = Color(0.16, 0.07, 0.16) if haki else Color(0.95, 0.72, 0.56)
	var cyl := CylinderMesh.new(); cyl.top_radius = 0.13; cyl.bottom_radius = 0.16; cyl.height = dist
	var leg := _spawn_mesh(root, cyl, Vector3(0, 0, dist * 0.5), _emissive_mat(arm_col, 1.8 if haki else 0.9, 1.0), Vector3(PI * 0.5, 0, 0))
	var foot := SphereMesh.new(); foot.radius = 0.34; foot.height = 0.68
	_spawn_mesh(root, foot, Vector3(0, 0, dist), _emissive_mat(Color(0.96, 0.24, 0.18) if haki else Color(0.95, 0.72, 0.56), 2.8 if haki else 1.1, 1.0))
	var arc := TorusMesh.new(); arc.inner_radius = dist * 0.78; arc.outer_radius = dist * 0.96
	_spawn_mesh(root, arc, Vector3(0, 0.02, 0), _emissive_mat(Color(1.0, 0.42, 0.16) if haki else Color(1.0, 0.88, 0.62), 3.4, 0.68))
	leg.scale = Vector3(1.0, 0.2, 1.0)
	var tw := _tw(host)
	tw.tween_property(leg, "scale", Vector3(1.0, 1.05, 1.0), 0.09)
	tw.parallel().tween_property(root, "rotation:y", base_yaw + 1.15, 0.24).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(leg, "scale", Vector3(0.5, 0.08, 0.5), 0.12)
	_auto_free(host, root, 0.42)

# --- LUFFY GUM-GUM GATLING (RAPID 6-ARM ELASTIC BARRAGE) ---
static func spawn_rubber_gatling(host: Node, parent: Node3D, from_pos: Vector3, to_pos: Vector3, fiery := false, haki := false) -> void:
	for i in range(6):
		var spread := Vector3(randf_range(-0.95, 0.95), randf_range(-0.35, 0.65), randf_range(-0.65, 0.65))
		var tw := _tw(host)
		tw.tween_interval(float(i) * 0.042)
		tw.tween_callback(func():
			if is_instance_valid(parent):
				spawn_rubber_punch(host, parent, from_pos + Vector3(randf_range(-0.35, 0.35), randf_range(-0.1, 0.25), 0), to_pos + spread, fiery, haki)
		)

# --- LUFFY GUM-GUM BAZOOKA (DUAL STRETCHING ARMS + TWIN PALM BLAST) ---
static func spawn_rubber_bazooka(host: Node, parent: Node3D, from_pos: Vector3, to_pos: Vector3, haki := false) -> void:
	var dir := (to_pos - from_pos)
	dir.y = 0.0
	var right := Vector3(-dir.z, 0, dir.x).normalized() if dir.length() > 0.1 else Vector3.RIGHT
	spawn_rubber_punch(host, parent, from_pos - right * 0.42, to_pos - right * 0.32, haki, haki)
	spawn_rubber_punch(host, parent, from_pos + right * 0.42, to_pos + right * 0.32, haki, haki)
	spawn_impact_burst(host, parent, to_pos, Color(1.0, 0.38, 0.14) if haki else Color(1.0, 0.86, 0.45), 1.45)

# --- DIRECTIONAL 3D ANIME SWORD SLASHES (HORIZONTAL / DIAGONAL / X-CROSS / 360 WHIRLWIND / FLYING WAVE) ---
static func spawn_directional_slash(host: Node, parent: Node3D, origin: Vector3, target_pos: Vector3, col: Color, dir_mode := "horizontal", scale_mult := 1.0, triple_blade := false) -> void:
	var root := Node3D.new()
	var dir := target_pos - origin; dir.y = 0.0
	var yaw := atan2(dir.x, dir.z) if dir.length() > 0.05 else 0.0
	root.position = origin.lerp(target_pos, 0.55) + Vector3(0, 1.15, 0)
	root.rotation.y = yaw
	parent.add_child(root)

	var blade_count := 3 if triple_blade else 1
	var rolls: Array[float] = []
	match dir_mode:
		"diag_up": rolls = [0.68]
		"diag_down": rolls = [-0.68]
		"x_cross": rolls = [0.68, -0.68]
		"whirlwind_360": rolls = [0.0, 0.32, -0.32]
		"flying_wave": rolls = [0.18, -0.18]
		_: rolls = [0.06]

	for r_ang in rolls:
		for b in range(blade_count):
			var tm := TorusMesh.new()
			tm.inner_radius = (1.35 + float(b) * 0.24) * scale_mult
			tm.outer_radius = (1.72 + float(b) * 0.26) * scale_mult
			var sl := _spawn_mesh(root, tm, Vector3(0, float(b - 1) * 0.16 if triple_blade else 0.0, 0),
				_emissive_mat(col.lightened(0.18 * float(b)), 4.4, 0.92),
				Vector3(0.0, 0.0, r_ang))
			sl.scale = Vector3(0.25, 0.16, 0.25)
			var tw := _tw(host)
			if dir_mode == "whirlwind_360":
				tw.tween_property(sl, "scale", Vector3(2.1, 0.22, 2.1) * scale_mult, 0.26).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(sl, "rotation:y", TAU * 1.4, 0.32)
			elif dir_mode == "flying_wave":
				sl.scale = Vector3(0.8, 0.25, 0.8) * scale_mult
				tw.tween_property(sl, "position:z", 5.8 * scale_mult, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(sl, "scale", Vector3(1.6, 0.22, 1.9) * scale_mult, 0.26)
			else:
				tw.tween_property(sl, "scale", Vector3(1.65, 0.18, 1.85) * scale_mult, 0.18).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(sl, "rotation:y", 1.35, 0.22)
	_auto_free(host, root, 0.42)

# --- UNIFIED 26-HERO CHARACTER-FAITHFUL ACTION BASIC VFX DISPATCHER ---
static func spawn_action_basic_vfx(host: Node, parent: Node3D, from_pos: Vector3, to_pos: Vector3, vfx_kind: String, col: Color, transformed := false) -> void:
	match vfx_kind:
		"rubber_punch":
			spawn_rubber_punch(host, parent, from_pos, to_pos, transformed, transformed)
		"rubber_whip":
			spawn_rubber_whip(host, parent, from_pos, to_pos, transformed)
		"rubber_gatling":
			spawn_rubber_gatling(host, parent, from_pos, to_pos, transformed, transformed)
		"rubber_bazooka":
			spawn_rubber_bazooka(host, parent, from_pos, to_pos, transformed)
		"santoryu_h":
			spawn_directional_slash(host, parent, from_pos, to_pos, col, "horizontal", 1.15 if transformed else 1.0, true)
		"santoryu_diag":
			spawn_directional_slash(host, parent, from_pos, to_pos, col, "diag_up", 1.2 if transformed else 1.05, true)
		"santoryu_wave":
			spawn_directional_slash(host, parent, from_pos, to_pos, col, "flying_wave", 1.25 if transformed else 1.05, true)
		"santoryu_spin":
			spawn_directional_slash(host, parent, from_pos, to_pos, col, "whirlwind_360", 1.35 if transformed else 1.15, true)
		"sword_h":
			spawn_directional_slash(host, parent, from_pos, to_pos, col, "horizontal", 1.15 if transformed else 0.98, false)
		"sword_diag":
			spawn_directional_slash(host, parent, from_pos, to_pos, col, "diag_up", 1.18 if transformed else 1.0, false)
		"sword_x":
			spawn_directional_slash(host, parent, from_pos, to_pos, col, "x_cross", 1.28 if transformed else 1.1, false)
		"sword_wave":
			spawn_directional_slash(host, parent, from_pos, to_pos, col, "flying_wave", 1.3 if transformed else 1.1, false)
		"flame_kick":
			spawn_directional_slash(host, parent, from_pos, to_pos, Color(1.0, 0.48, 0.10) if transformed else Color(1.0, 0.72, 0.22), "diag_up", 1.1, false)
			spawn_impact_burst(host, parent, to_pos, Color(1.0, 0.36, 0.08), 1.05 if transformed else 0.85)
		"lightning_arc":
			spawn_lightning_strike(host, parent, to_pos, col, transformed)
		"quake_slam":
			spawn_ko_shockwave(host, parent, to_pos, Color(0.86, 0.94, 1.0))
		"room_cut":
			spawn_directional_slash(host, parent, from_pos, to_pos, Color(0.28, 0.86, 1.0), "x_cross", 1.25, false)
		"shadow_clone":
			spawn_afterimage(host, parent, from_pos.lerp(to_pos, 0.45) + Vector3(0.9, 0, 0), 0.0, col, 0.32)
			spawn_afterimage(host, parent, from_pos.lerp(to_pos, 0.45) + Vector3(-0.9, 0, 0), 0.0, col, 0.32)
			spawn_impact_burst(host, parent, to_pos, col, 1.05)
		"rasengan_hit":
			spawn_rasengan(host, parent, from_pos, to_pos, transformed)
		"ki_blast":
			spawn_projectile_barrage(host, parent, from_pos, to_pos, col, 3 if transformed else 2, false)
		"ki_beam":
			spawn_energy_beam(host, parent, from_pos, to_pos, col.lightened(0.35), col, 0.44 if transformed else 0.32)
		"stretch_arm":
			spawn_rubber_punch(host, parent, from_pos, to_pos, false, false)
		"claw_rend":
			spawn_directional_slash(host, parent, from_pos, to_pos, Color(0.18, 0.76, 1.0), "x_cross", 1.2, true)
		_:
			spawn_impact_burst(host, parent, to_pos, col, 1.15 if transformed else 0.92)

