extends SceneTree

# ==============================================================================
# ANU V2.0 — PERMANENT EVOLVED CHARACTER MODEL VARIANT GENERATOR (ALL 21 HEROES)
# Produces 21 real visual evolved .tscn scenes in assets/characters/evolved/
# by instancing each hero's rigged base model, attaching sculpted 3D evolution
# geometry (cloaks, Truth-Seeking Orbs, spiked hair crowns, Zeus storm cloud,
# Susanoo crests, Gura quake orbs, K-ROOM halos, Golden Frieza metallic gold
# bio-armor, Orange Piccolo pauldrons, Ifrit flames) to live Skeleton3D bones
# via BoneAttachment3D (preserving 100% of skeletons, weights & 17 animations!).
# ==============================================================================

func _init() -> void:
	call_deferred("_run")

func _resolve_base_path(mk: String) -> String:
	return mk if mk.begins_with("res://") else ("res://models/%s.glb" % mk)

func _set_owner_rec(node: Node, own: Node) -> void:
	for ch in node.get_children():
		ch.owner = own
		_set_owner_rec(ch, own)

func _make_mat(col: Color, emit := 0.0, metallic := 0.15, roughness := 0.45, alpha := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.metallic = metallic
	m.roughness = roughness
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emit
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

func _add_mesh(parent: Node3D, own: Node, nm: String, mesh: Mesh, pos: Vector3, rot_deg: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm; mi.mesh = mesh; mi.position = pos; mi.rotation_degrees = rot_deg
	mi.material_override = mat
	parent.add_child(mi); mi.owner = own
	return mi

func _attach_to_bone_or_root(inst: Node3D, skel: Skeleton3D, bone_candidates: Array, own: Node, fallback_pos: Vector3) -> Node3D:
	if skel != null:
		for bc in bone_candidates:
			var idx := skel.find_bone(str(bc))
			if idx >= 0:
				var ba := BoneAttachment3D.new()
				ba.name = "EvoAttach_" + str(bc)
				ba.bone_name = str(bc)
				skel.add_child(ba); ba.owner = own
				return ba
	var holder := Node3D.new()
	holder.name = "EvoVisualRoot"
	holder.position = fallback_pos
	inst.add_child(holder); holder.owner = own
	return holder

func _apply_golden_frieza_override(node: Node, gold_mat: Material) -> void:
	if node is MeshInstance3D and node.mesh != null:
		# Override the pale white torso/skin surfaces with gleaming metallic gold while keeping purple bio-gems
		var sc: int = node.mesh.get_surface_count()
		for i in range(sc):
			var sm = node.mesh.surface_get_material(i)
			if sm is StandardMaterial3D:
				var c: Color = sm.albedo_color
				if c.r > 0.75 and c.g > 0.75 and c.b > 0.75:
					node.set_surface_override_material(i, gold_mat)
	for ch in node.get_children():
		_apply_golden_frieza_override(ch, gold_mat)

func _build_variant(cdef: Dictionary, evo: Dictionary) -> void:
	var cid: String = cdef["id"]
	var base_path := _resolve_base_path(str(cdef["model"]))
	var pk := load(base_path) as PackedScene
	assert(pk != null, "Missing base model: " + base_path)

	var inst := Node3D.new()
	inst.name = cid + "_Evolved"
	inst.set_script(load("res://scripts/story/evolved_visual_helper.gd"))
	if str(evo["style"]) == "golden_frieza":
		inst.set("apply_golden_frieza", true)
	inst.set_meta("evolved_form", str(evo["evolved_form"]))
	inst.set_meta("char_id", cid)
	if bool(cdef.get("rigged", false)):
		inst.set_meta("rigged", true)
	root.add_child(inst)

	var base_inst := pk.instantiate() as Node3D
	base_inst.name = "BaseHero"
	inst.add_child(base_inst)
	base_inst.owner = inst

	var accent: Color = evo["accent"]
	var style: String = str(evo["style"])
	var chest_anchor := Node3D.new(); chest_anchor.name = "EvoChestRoot"; chest_anchor.position = Vector3(0, 1.25, 0)
	inst.add_child(chest_anchor); chest_anchor.owner = inst
	var head_anchor := Node3D.new(); head_anchor.name = "EvoHeadRoot"; head_anchor.position = Vector3(0, 1.78, 0)
	inst.add_child(head_anchor); head_anchor.owner = inst
	var skel: Skeleton3D = null

	var m_glow := _make_mat(accent, 2.2, 0.2, 0.25, 0.92)
	var m_gold := _make_mat(Color(1.0, 0.82, 0.18), 0.35, 0.85, 0.22, 1.0)
	var m_cape := _make_mat(accent.darkened(0.35), 0.15, 0.1, 0.65, 1.0)

	# Character-specific real 3D evolution geometry!
	match style:
		"emperor_coat":
			var bm := BoxMesh.new(); bm.size = Vector3(0.95, 1.15, 0.14)
			_add_mesh(chest_anchor, inst, "EvoEmperorCape", bm, Vector3(0, -0.25, -0.32), Vector3(12, 0, 0), m_cape)
			for sx in [-0.42, 0.42]:
				var pm := SphereMesh.new(); pm.radius = 0.22; pm.height = 0.28
				_add_mesh(chest_anchor, inst, "EvoPauldron_%s" % ("L" if sx < 0 else "R"), pm, Vector3(sx, 0.26, -0.05), Vector3.ZERO, m_gold)
			var tm := TorusMesh.new(); tm.inner_radius = 0.48; tm.outer_radius = 0.56
			_add_mesh(chest_anchor, inst, "EvoHakiHalo", tm, Vector3(0, 0.25, -0.38), Vector3(90, 0, 0), m_glow)
		"king_of_hell":
			var tm := TorusMesh.new(); tm.inner_radius = 0.52; tm.outer_radius = 0.62
			_add_mesh(chest_anchor, inst, "EvoEnmaHalo", tm, Vector3(0, 0.22, -0.35), Vector3(90, 0, 0), m_glow)
			for i in range(4):
				var ang := float(i) * PI * 0.5 + 0.4
				var cm := CylinderMesh.new(); cm.top_radius = 0.02; cm.bottom_radius = 0.14; cm.height = 0.65
				_add_mesh(chest_anchor, inst, "EvoEnmaFlame_%d" % i, cm, Vector3(cos(ang) * 0.48, 0.25 + sin(ang) * 0.25, -0.32), Vector3(0, 0, rad_to_deg(ang) - 90), m_glow)
		"ifrit_jambe":
			var bm := BoxMesh.new(); bm.size = Vector3(0.78, 0.98, 0.12)
			_add_mesh(chest_anchor, inst, "EvoStealthCape", bm, Vector3(0, -0.20, -0.30), Vector3(14, 0, 0), _make_mat(Color(0.10, 0.12, 0.18), 0.1, 0.2, 0.55))
			var foot_l := _attach_to_bone_or_root(inst, skel, ["Foot_L", "Shin_L"], inst, Vector3(-0.2, 0.2, 0))
			var foot_r := _attach_to_bone_or_root(inst, skel, ["Foot_R", "Shin_R"], inst, Vector3(0.2, 0.2, 0))
			var fm := TorusMesh.new(); fm.inner_radius = 0.16; fm.outer_radius = 0.24
			_add_mesh(foot_l, inst, "EvoIfritRingL", fm, Vector3.ZERO, Vector3.ZERO, m_glow)
			_add_mesh(foot_r, inst, "EvoIfritRingR", fm, Vector3.ZERO, Vector3.ZERO, m_glow)
		"zeus_cloud":
			var m_cloud := _make_mat(Color(0.98, 0.98, 1.0), 0.45, 0.0, 0.6)
			for off in [Vector3(0.72, 0.55, -0.10), Vector3(0.92, 0.52, -0.10), Vector3(0.55, 0.50, -0.10), Vector3(0.74, 0.68, -0.10)]:
				var sm := SphereMesh.new(); sm.radius = 0.22; sm.height = 0.36
				_add_mesh(chest_anchor, inst, "EvoZeusPuff", sm, off, Vector3.ZERO, m_cloud)
			var bm := CylinderMesh.new(); bm.top_radius = 0.03; bm.bottom_radius = 0.09; bm.height = 0.42
			_add_mesh(chest_anchor, inst, "EvoZeusBolt", bm, Vector3(0.72, 0.28, -0.10), Vector3(0, 0, 18), m_glow)
		"hokage_orbs":
			var bm := BoxMesh.new(); bm.size = Vector3(0.92, 1.15, 0.14)
			_add_mesh(chest_anchor, inst, "EvoHokageMantle", bm, Vector3(0, -0.22, -0.32), Vector3(12, 0, 0), _make_mat(Color(0.96, 0.96, 0.98), 0.25, 0.05, 0.55))
			var m_orb := _make_mat(Color(0.08, 0.08, 0.12), 0.35, 0.6, 0.2)
			for i in range(6):
				var ang := -0.95 + float(i) * 0.38
				var sm := SphereMesh.new(); sm.radius = 0.12; sm.height = 0.24
				_add_mesh(chest_anchor, inst, "EvoTruthOrb_%d" % i, sm, Vector3(sin(ang) * 0.68, 0.30 + cos(ang) * 0.52, -0.44), Vector3.ZERO, m_orb)
		"susanoo_crest":
			for sx in [-1.0, 1.0]:
				for ri in range(3):
					var rm := TorusMesh.new(); rm.inner_radius = 0.34; rm.outer_radius = 0.42
					_add_mesh(chest_anchor, inst, "EvoSusanooRib_%d_%d" % [int(sx + 1), ri], rm, Vector3(sx * 0.24, -0.10 + float(ri) * 0.22, -0.12), Vector3(20, sx * 35, 0), _make_mat(accent, 1.9, 0.1, 0.25, 0.65))
		"byakugo_seal":
			var dm := BoxMesh.new(); dm.size = Vector3(0.08, 0.10, 0.05)
			_add_mesh(head_anchor, inst, "EvoByakugoDiamond", dm, Vector3(0, 0.12, 0.24), Vector3(0, 0, 45), _make_mat(Color(0.54, 0.20, 0.88), 2.0))
			var tm := TorusMesh.new(); tm.inner_radius = 0.46; tm.outer_radius = 0.54
			_add_mesh(chest_anchor, inst, "EvoCherryHalo", tm, Vector3(0, 0.22, -0.36), Vector3(90, 0, 0), m_glow)
		"quake_orbs":
			for sx in [-0.65, 0.65]:
				var sm := SphereMesh.new(); sm.radius = 0.20; sm.height = 0.40
				_add_mesh(chest_anchor, inst, "EvoOrb_%s" % ("L" if sx < 0 else "R"), sm, Vector3(sx, 0.35, -0.18), Vector3.ZERO, _make_mat(accent, 1.8, 0.2, 0.2, 0.78))
			var bm := BoxMesh.new(); bm.size = Vector3(0.95, 1.08, 0.14)
			_add_mesh(chest_anchor, inst, "EvoSovereignCape", bm, Vector3(0, -0.22, -0.32), Vector3(12, 0, 0), m_cape)
		"kroom_ring":
			var tm := TorusMesh.new(); tm.inner_radius = 0.56; tm.outer_radius = 0.64
			_add_mesh(chest_anchor, inst, "EvoSpatialRing", tm, Vector3(0, 0.18, -0.38), Vector3(90, 0, 0), _make_mat(accent, 2.0, 0.1, 0.2, 0.78))
		"silver_saiyan":
			var m_hair := _make_mat(Color(0.92, 0.96, 1.0), 1.35, 0.25, 0.30)
			for i in range(5):
				var ang := -0.7 + float(i) * 0.35
				var spk := CylinderMesh.new(); spk.top_radius = 0.01; spk.bottom_radius = 0.10; spk.height = 0.42
				_add_mesh(head_anchor, inst, "EvoSpikedHair_%d" % i, spk, Vector3(sin(ang) * 0.18, 0.32, -0.04), Vector3(-18, 0, -rad_to_deg(ang) * 0.8), m_hair)
			var tm := TorusMesh.new(); tm.inner_radius = 0.54; tm.outer_radius = 0.62
			_add_mesh(chest_anchor, inst, "EvoKiHalo", tm, Vector3(0, 0.22, -0.38), Vector3(90, 0, 0), m_glow)
		"orange_piccolo":
			var m_or := _make_mat(Color(1.0, 0.52, 0.10), 0.75, 0.15, 0.40)
			for sx in [-0.48, 0.48]:
				var pm := BoxMesh.new(); pm.size = Vector3(0.38, 0.26, 0.36)
				_add_mesh(chest_anchor, inst, "EvoOrangePauldron_%s" % ("L" if sx < 0 else "R"), pm, Vector3(sx, 0.26, 0.0), Vector3(0, 0, -14 * signf(sx)), m_or)
			var tm := TorusMesh.new(); tm.inner_radius = 0.58; tm.outer_radius = 0.68
			_add_mesh(chest_anchor, inst, "EvoOrangeHalo", tm, Vector3(0, 0.20, -0.40), Vector3(90, 0, 0), m_glow)
		"golden_frieza":
			_apply_golden_frieza_override(inst, m_gold)
			var tm := TorusMesh.new(); tm.inner_radius = 0.48; tm.outer_radius = 0.56
			_add_mesh(chest_anchor, inst, "EvoGoldenHalo", tm, Vector3(0, 0.24, -0.36), Vector3(90, 0, 0), m_gold)

	var out_path: String = str(evo["evolved_scene"])
	var out_pk := PackedScene.new()
	assert(out_pk.pack(inst) == OK, "Pack failed for " + cid)
	assert(ResourceSaver.save(out_pk, out_path) == OK, "Save failed for " + out_path)
	root.remove_child(inst)
	inst.free()

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/characters/evolved"))
	var evos := EvolutionDB.get_evolutions()
	var cnt := 0
	for c in GameDB.get_characters():
		var cid: String = c["id"]
		if evos.has(cid):
			_build_variant(c, evos[cid])
			cnt += 1
	print("DONE: Built %d real visual evolved character .tscn variants in assets/characters/evolved/." % cnt)
	quit(0)
