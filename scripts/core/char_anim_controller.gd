class_name CharAnimController
extends Object

## Unified animation & facial-expression controller bridging:
## - 16 v10.0 rigged characters (17 standardized clips + 9 facial blend shapes)
## - 5 priority rigged heroes (hero_luffy, hero_zoro, hero_naruto, hero_kakashi, hero_goku)
## - Legacy pivot-rigged enemies/bosses (BodyPivot / Arm / Leg pivots)
## Missing clips never stall or freeze combat or exploration.

const LOOPING_CLIPS := {
	"idle": true,
	"walk": true,
	"run": true,
	"guard": true,
	"turn_left": true,
	"turn_right": true,
}

const FALLBACK_CHAINS := {
	"idle":         ["idle", "idle_a", "idlehome_a"],
	"walk":         ["walk", "run", "idle"],
	"run":          ["run", "walk", "idle"],
	"turn_left":    ["turn_left", "walk", "idle"],
	"turn_right":   ["turn_right", "walk", "idle"],
	"jump":         ["jump", "run", "idle"],
	"land":         ["land", "jump_end", "idle"],
	"attack_basic": ["attack_basic", "attack", "combo_a", "skill_a", "run"],
	"attack_heavy": ["attack_heavy", "attack", "combo_c", "skill_b", "attack_basic", "run"],
	"hit_react":    ["hit_react", "damage", "shake", "idle"],
	"guard":        ["guard", "idle"],
	"dodge":        ["dodge", "run", "idle"],
	"knockdown":    ["knockdown", "down", "blownback", "slammed", "lose", "hit_react"],
	"get_up":       ["get_up", "down_end", "idle"],
	"victory":      ["victory", "boost", "idle"],
	"defeat":       ["defeat", "lose", "down", "knockdown", "idle"],
}

static func find_animation_player(rig: Node) -> AnimationPlayer:
	if rig == null or not is_instance_valid(rig):
		return null
	return rig.find_child("AnimationPlayer", true, false) as AnimationPlayer

static func get_signature_clip(rig: Node) -> String:
	if rig != null and is_instance_valid(rig) and rig.has_meta("signature_animation"):
		return str(rig.get_meta("signature_animation"))
	return ""

static func resolve_clip(ap: AnimationPlayer, requested: String) -> String:
	if ap == null or requested == "":
		return ""
	var anims: PackedStringArray = ap.get_animation_list()
	if anims.is_empty():
		return ""
	# Build candidate preference order
	var candidates: Array[String] = [requested.to_lower()]
	if requested.begins_with("sig_"):
		candidates.append("attack_heavy")
		candidates.append("skill_b")
		candidates.append("skill_a")
		candidates.append("attack")
		candidates.append("attack_basic")
	elif FALLBACK_CHAINS.has(requested.to_lower()):
		for fb in FALLBACK_CHAINS[requested.to_lower()]:
			if not candidates.has(fb):
				candidates.append(fb)
	# 1. Exact case-insensitive match
	for cand in candidates:
		for an in anims:
			if an.to_lower() == cand:
				return an
	# 2. Substring/suffix match (handles legacy Zoro pl_zoro_2yaf01_* names)
	for cand in candidates:
		for an in anims:
			var al := an.to_lower()
			if al.find("_" + cand) != -1 or al.find(cand) != -1:
				return an
	return anims[0]

static func play_clip(rig: Node, requested: String, blend := 0.12, force_restart := false, speed := 1.0) -> String:
	var ap := find_animation_player(rig)
	if ap == null:
		return ""
	var chosen := resolve_clip(ap, requested)
	if chosen == "":
		return ""
	var ares := ap.get_animation(chosen)
	if ares != null:
		var req_l := requested.to_lower()
		var chosen_l := chosen.to_lower()
		var should_loop := LOOPING_CLIPS.has(req_l) or LOOPING_CLIPS.has(chosen_l) or chosen_l.ends_with("_lp") or chosen_l.find("idle") != -1 or chosen_l.find("run") != -1 or chosen_l.find("walk") != -1
		ares.loop_mode = Animation.LOOP_LINEAR if should_loop else Animation.LOOP_NONE
	if force_restart or ap.current_animation != chosen or not ap.is_playing():
		ap.play(chosen, blend, maxf(0.25, speed))
	return chosen

static func pick_combat_clip(rig: Node, atk: Dictionary, choreo: String) -> String:
	var is_ultimate: bool = float(atk.get("power", 1.0)) >= 1.75 or int(atk.get("sp", 0)) >= 30
	var sig := get_signature_clip(rig)
	if is_ultimate and sig != "":
		return sig
	if choreo in ["sky_summon", "beam_cannon", "sky_slam", "spin_vortex", "rasengan_charge"] and sig != "":
		return sig
	if is_ultimate or choreo in ["iaijutsu_dash", "lightning_thrust", "barrage_volley"]:
		return "attack_heavy"
	return "attack_basic"

static func set_expression(rig: Node, expr_name: String, weight := 1.0) -> void:
	if rig == null or not is_instance_valid(rig):
		return
	var mi := rig.find_child("*Mesh*", true, false) as MeshInstance3D
	if mi == null:
		for ch in rig.find_children("*", "MeshInstance3D", true, false):
			if (ch as MeshInstance3D).get_blend_shape_count() > 0:
				mi = ch as MeshInstance3D
				break
	if mi == null or mi.get_blend_shape_count() == 0:
		return
	for idx in range(mi.get_blend_shape_count()):
		mi.set_blend_shape_value(idx, 0.0)
	if expr_name != "" and expr_name != "neutral":
		var bidx := mi.find_blend_shape_by_name(expr_name)
		if bidx != -1:
			mi.set_blend_shape_value(bidx, clampf(weight, 0.0, 1.0))
