extends SceneTree
## Phase 3 Automated Character Production Quality Gate (Godot 4.3)
## Independently validates all 16 rigged & animated GLBs in res://assets/characters/anu_v10_rigged/
## before gameplay integration: Skeleton3D, Skin, BlendShapes, 17 Animations, track resolution,
## extreme pose playback, materials, and proportions.

const CORE_BONES := [
	"Root", "Pelvis", "Spine", "Chest", "Neck", "Head",
	"Eye_L", "Eye_R", "Brow_L", "Brow_R", "Jaw",
	"Shoulder_L", "UpperArm_L", "LowerArm_L", "Hand_L", "Finger_L",
	"Shoulder_R", "UpperArm_R", "LowerArm_R", "Hand_R", "Finger_R",
	"Thigh_L", "Shin_L", "Foot_L", "Toe_L",
	"Thigh_R", "Shin_R", "Foot_R", "Toe_R",
]

const REQUIRED_BLENDSHAPES := [
	"blink", "eye_look_left", "eye_look_right", "eye_look_up", "eye_look_down",
	"mouth_open", "expr_angry", "expr_surprised", "expr_determined",
]

const REQUIRED_CORE_ANIMS := [
	"idle", "walk", "run", "turn_left", "turn_right",
	"jump", "land", "attack_basic", "attack_heavy",
	"hit_react", "guard", "dodge", "knockdown", "get_up",
	"victory", "defeat",
]

const CHARACTER_SPECS: Array[Dictionary] = [
	{"name": "Sanji",         "sig": "sig_kick_combo",     "sec": ["Cape_01", "Cape_02", "Cape_03", "Hair_Front"]},
	{"name": "Nami",          "sig": "sig_lightning_cast", "sec": ["Hair_Back_01", "Hair_Back_02", "Hair_L", "Hair_R"]},
	{"name": "Shanks",        "sig": "sig_sword_slash",    "sec": ["Cape_01", "Cape_02", "Cape_03", "Weapon"]},
	{"name": "Whitebeard",    "sig": "sig_quake_slam",     "sec": ["Cape_01", "Cape_02", "Cape_03", "Weapon", "Hair_Back_01"]},
	{"name": "Trafalgar_Law", "sig": "sig_room_slash",     "sec": ["Weapon"]},
	{"name": "Sasuke",        "sig": "sig_chidori_blade",  "sec": ["Weapon", "Hair_Front"]},
	{"name": "Sakura",        "sig": "sig_cherry_smash",   "sec": []},
	{"name": "Itachi",        "sig": "sig_genjutsu_cast",  "sec": ["Cape_01", "Cape_02", "Cape_03", "Hair_Back_01"]},
	{"name": "Gaara",         "sig": "sig_sand_control",   "sec": ["Gourd"]},
	{"name": "Madara",        "sig": "sig_warlord_cleave", "sec": ["Armor_L", "Armor_R", "Weapon", "Hair_Back_01"]},
	{"name": "Vegeta",        "sig": "sig_energy_beam",    "sec": ["Armor_L", "Armor_R", "Hair_Front"]},
	{"name": "Gohan",         "sig": "sig_energy_beam",    "sec": ["Cape_01", "Cape_02", "Cape_03", "Hair_Front"]},
	{"name": "Piccolo",       "sig": "sig_special_beam",   "sec": ["Cape_01", "Cape_02", "Cape_03", "Armor_L", "Armor_R"]},
	{"name": "Frieza",        "sig": "sig_death_beam",     "sec": ["Tail_01", "Tail_02", "Tail_03", "Armor_L", "Armor_R"]},
	{"name": "Future_Trunks", "sig": "sig_sword_barrage",  "sec": ["Weapon", "Hair_Front"]},
	{"name": "Android_18",    "sig": "sig_martial_blitz",  "sec": ["Hair_Back_01", "Hair_Back_02", "Hair_L", "Hair_R"]},
]

var _passed := 0
var _failed := 0

func _check(label: String, ok: bool, detail := "") -> void:
	if ok:
		_passed += 1
		print("  [PASS] %s%s" % [label, (" — " + detail) if detail != "" else ""])
	else:
		_failed += 1
		print("  [FAIL] %s%s" % [label, (" — " + detail) if detail != "" else ""])

func _find_first(n: Node, cls: String) -> Node:
	if n.is_class(cls):
		return n
	for ch in n.get_children():
		var r := _find_first(ch, cls)
		if r != null:
			return r
	return null

func _initialize() -> void:
	print("============================================================")
	print("ANU PHASE 3 — CHARACTER PRODUCTION QUALITY GATE (16 CHARS)")
	print("============================================================")

	# Load production_metrics.json for cross-checked skinning stats
	var metrics: Dictionary = {}
	var mpath := "res://assets/characters/anu_v10_rigged/production_metrics.json"
	if FileAccess.file_exists(mpath):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(mpath))
		if parsed is Dictionary:
			metrics = parsed
	_check("Production metrics manifest present", metrics.size() == 16, "%d/16 entries" % metrics.size())

	var holder := Node3D.new()
	root.add_child(holder)

	for spec in CHARACTER_SPECS:
		var cname: String = str(spec["name"])
		var sig: String = str(spec["sig"])
		var sec_bones: Array = spec["sec"]
		var glb_path := "res://assets/characters/anu_v10_rigged/%s.glb" % cname
		var src_backup := "res://assets/characters/anu_v9/%s.glb" % cname

		print("\n--- Gate: %s ---" % cname)
		_check("%s immutable source backup intact" % cname, ResourceLoader.exists(src_backup))

		var packed := load(glb_path) as PackedScene
		if packed == null:
			_check("%s GLB loads in Godot 4.3" % cname, false, "null PackedScene")
			continue
		var inst := packed.instantiate() as Node3D
		holder.add_child(inst)
		_check("%s GLB loads & instantiates in Godot 4.3" % cname, inst != null)

		# 1. Skeleton3D & bone hierarchy
		var skel := _find_first(inst, "Skeleton3D") as Skeleton3D
		var missing_bones: Array[String] = []
		if skel != null:
			for b in CORE_BONES:
				if skel.find_bone(b) == -1:
					missing_bones.append(b)
			for sb in sec_bones:
				if skel.find_bone(str(sb)) == -1:
					missing_bones.append(str(sb))
		_check(
			"%s Skeleton3D & character bones valid" % cname,
			skel != null and missing_bones.is_empty(),
			"bones=%d, missing=%s" % [skel.get_bone_count() if skel else 0, str(missing_bones)]
		)

		# 2. Skinned MeshInstance3D, Materials, Blend Shapes & Weight Metrics
		var mi := _find_first(inst, "MeshInstance3D") as MeshInstance3D
		var mats_ok := false
		var surf_cnt := 0
		var bs_cnt := 0
		var bs_missing: Array[String] = []
		if mi != null and mi.mesh != null:
			surf_cnt = mi.mesh.get_surface_count()
			mats_ok = surf_cnt >= 6
			for s in range(surf_cnt):
				if mi.get_active_material(s) == null:
					mats_ok = false
			bs_cnt = mi.get_blend_shape_count()
			for req_bs in REQUIRED_BLENDSHAPES:
				if mi.find_blend_shape_by_name(req_bs) == -1:
					bs_missing.append(req_bs)
		var m_entry: Dictionary = metrics.get(cname, {})
		var skin_metrics_ok := (
			int(m_entry.get("unweighted_verts", -1)) == 0
			and int(m_entry.get("max_influences", 99)) <= 4
			and float(m_entry.get("max_weight_error", 1.0)) < 0.001
		)
		_check(
			"%s skinned mesh, materials & 9 facial blend shapes" % cname,
			mi != null and mi.skin != null and mats_ok and bs_cnt == 9 and bs_missing.is_empty() and skin_metrics_ok,
			"surfs=%d, blend_shapes=%d, unweighted=%s, max_inf=%s" % [surf_cnt, bs_cnt, str(m_entry.get("unweighted_verts", "?")), str(m_entry.get("max_influences", "?"))]
		)

		# 3. AnimationPlayer: all 16 core + signature clip + track resolution
		var ap := _find_first(inst, "AnimationPlayer") as AnimationPlayer
		var missing_anims: Array[String] = []
		var broken_tracks := 0
		var anim_cnt := 0
		if ap != null:
			var alist := ap.get_animation_list()
			anim_cnt = alist.size()
			var req_all: Array[String] = []
			for a in REQUIRED_CORE_ANIMS:
				req_all.append(a)
			req_all.append(sig)
			var ap_root := ap.get_node_or_null(ap.root_node)
			for ra in req_all:
				if not ap.has_animation(ra):
					missing_anims.append(ra)
				else:
					var anim := ap.get_animation(ra)
					if anim == null or anim.length <= 0.0 or anim.get_track_count() <= 0:
						broken_tracks += 1
					elif ap_root != null:
						for ti in range(anim.get_track_count()):
							var np := anim.track_get_path(ti)
							var base_path := NodePath(str(np).split(":")[0])
							if ap_root.get_node_or_null(base_path) == null:
								broken_tracks += 1
		_check(
			"%s 17 animations present & tracks resolve" % cname,
			ap != null and missing_anims.is_empty() and broken_tracks == 0,
			"anims=%d, sig=%s, missing=%s, broken_tracks=%d" % [anim_cnt, sig, str(missing_anims), broken_tracks]
		)

		# 4. Extreme Pose Playback & Finite Bone Transform Validation
		var pose_ok := (ap != null and skel != null)
		if pose_ok:
			for test_clip in ["idle", "run", "attack_heavy", sig, "guard", "knockdown"]:
				if ap.has_animation(test_clip):
					var anim := ap.get_animation(test_clip)
					ap.play(test_clip)
					ap.advance(anim.length * 0.55)
					for bi in range(skel.get_bone_count()):
						var pt := skel.get_bone_global_pose(bi)
						if not pt.origin.is_finite() or pt.origin.length() > 10.0:
							pose_ok = false
							break
					if not pose_ok:
						break
		_check("%s extreme pose playback finite & stable" % cname, pose_ok)

		inst.queue_free()

	holder.free()

	print("\n============================================================")
	print("PHASE 3 CHARACTER GATE SUMMARY: %d PASSED | %d FAILED" % [_passed, _failed])
	print("============================================================")
	quit(0 if _failed == 0 else 1)
