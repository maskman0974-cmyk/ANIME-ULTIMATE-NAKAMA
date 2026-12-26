class_name CombatSequencer
extends Node

# ==============================================================================
# REUSABLE 7-STAGE CINEMATIC ATTACK & TRANSFORMATION SEQUENCER (v12)
# Stages:
#   1. Preparation   -> charge stance, camera focus, prep VFX & SFX
#   2. Movement      -> attack-type positioning (melee dash, ranged stance, AoE center)
#   3. Attack Anim   -> procedural animation (windup, strike, multi-hit flurry)
#   4. Visual Effect -> franchise-specific VFX from CombatVFX
#   5. Impact        -> synchronized damage callback, hitstop, camera shake, impact burst
#   6. Target React  -> knockback slide, recoil tilt, guard bubble / KO tilt
#   7. Recovery      -> guaranteed smooth return to home slot (zero overlap/stuck)
# ==============================================================================

static func play_attack_sequence(
	host: Node,
	arena_root: Node3D,
	arena_center: Vector3,
	combat_cam: CombatCamera,
	audio_mgr: AudioMgr,
	attacker: Dictionary,
	targets: Array,
	atk: Dictionary,
	on_impact: Callable,
	on_complete: Callable,
	speed_scale := 1.0
) -> void:
	var a_node: Node3D = attacker["node"]
	var home_pos: Vector3 = attacker.get("home_pos", a_node.position)
	var home_rot_y: float = attacker.get("home_rot_y", a_node.rotation.y)
	var side: String = attacker.get("side", "HERO")
	var atk_type: String = atk.get("range_type", _infer_range_type(atk))
	var fx_kind: String = atk.get("fx", "impact")
	var col: Color = atk.get("color", Color(1.0, 0.72, 0.18))
	var spd: float = maxf(0.5, speed_scale)
	var is_finisher: bool = float(atk.get("power", 1.0)) >= 1.95 or (atk.get("target", "SINGLE") == "AOE" or bool(atk.get("aoe", false)))

	var primary_target: Dictionary = targets[0] if not targets.is_empty() else {}
	var t_pos: Vector3 = primary_target["node"].position if not primary_target.is_empty() and is_instance_valid(primary_target["node"]) else (arena_center + Vector3(0, 0, -2.5))
	var target_center: Vector3 = _compute_center(targets, t_pos)

	# --- STAGE 1: PREPARATION ---
	if combat_cam:
		if (atk.get("target", "SINGLE") == "AOE" or bool(atk.get("aoe", false))):
			combat_cam.focus_attacker(a_node.global_position, side, true)
		else:
			combat_cam.focus_attacker(a_node.global_position, side, is_finisher)
	if audio_mgr:
		if fx_kind in ["beam", "spirit", "rasenshuriken"]:
			audio_mgr.play_sfx("charge", -6.0)
		elif fx_kind in ["zap", "chidori"]:
			audio_mgr.play_sfx("zap", -7.0)
		else:
			audio_mgr.play_sfx("click", -9.0)

	# Compute movement destination without overlapping target
	var dest_pos: Vector3 = home_pos
	if atk_type == "melee" and not primary_target.is_empty():
		var dir_to_t: Vector3 = (t_pos - home_pos)
		dir_to_t.y = 0.0
		if dir_to_t.length() > 0.1:
			dest_pos = t_pos - dir_to_t.normalized() * 1.95
	elif atk_type == "aoe":
		dest_pos = arena_center + Vector3(0.0, 0.0, 2.2 if side == "HERO" else -2.2)
	elif atk_type == "ranged":
		var step_dir: Vector3 = (target_center - home_pos)
		step_dir.y = 0.0
		if step_dir.length() > 0.1:
			dest_pos = home_pos + step_dir.normalized() * 1.25

	var face_vec: Vector3 = target_center - dest_pos
	var face_yaw: float = atan2(face_vec.x, face_vec.z)

	var tw := host.create_tween()
	# Stage 1: Prep windup crouch/tilt
	tw.tween_property(a_node, "scale", Vector3(1.06, 0.90, 1.06), 0.14 / spd)
	tw.parallel().tween_property(a_node, "rotation:y", face_yaw, 0.14 / spd)

	# --- STAGE 2: MOVEMENT ---
	tw.tween_property(a_node, "position", dest_pos, (0.24 if atk_type == "melee" else 0.16) / spd).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(a_node, "scale", Vector3.ONE, 0.12 / spd)

	# --- STAGE 3 & 4: ATTACK ANIMATION + FRANCHISE VFX ---
	tw.tween_callback(func():
		if not is_instance_valid(a_node): return
		# Camera shift for AoE / Beam / Melee strike
		if combat_cam:
			if (atk.get("target", "SINGLE") == "AOE" or bool(atk.get("aoe", false))):
				combat_cam.focus_wide_aoe(arena_center)
			elif fx_kind in ["beam", "galick", "final_flash", "spirit"]:
				combat_cam.focus_beam(a_node.global_position, target_center)
			else:
				combat_cam.focus_impact(target_center, is_finisher)
		_spawn_signature_vfx(host, arena_root, audio_mgr, a_node.position, target_center, atk, fx_kind, col)
	)
	# Procedural attack lunge / flurry pose
	tw.tween_property(a_node, "rotation:x", 0.28, 0.10 / spd)
	tw.tween_interval((0.26 if fx_kind in ["beam", "galick", "final_flash", "spirit", "rasenshuriken"] else 0.14) / spd)

	# --- STAGE 5 & 6: IMPACT (SYNCHRONIZED DAMAGE) + TARGET REACTION ---
	tw.tween_callback(func():
		if on_impact.is_valid():
			on_impact.call()
		if combat_cam:
			combat_cam.add_shake(0.85 if is_finisher else 0.45)
		if audio_mgr:
			if fx_kind in ["slash", "onigiri", "sanzen"]:
				audio_mgr.play_sfx("slash", -4.0)
			elif fx_kind in ["beam", "galick", "final_flash", "spirit"]:
				audio_mgr.play_sfx("beam", -4.0)
			elif fx_kind in ["zap", "chidori"]:
				audio_mgr.play_sfx("zap", -4.0)
			else:
				audio_mgr.play_sfx("hit", -3.0)
		for tgt in targets:
			if not is_instance_valid(tgt["node"]): continue
			var tn: Node3D = tgt["node"]
			CombatVFX.spawn_impact_burst(host, arena_root, tn.position, col, 1.45 if is_finisher else 1.0)
			_play_target_hit_reaction(host, tn, dest_pos, int(tgt.get("hp", 1)) <= 0, spd)
	)

	# Hitstop + reaction window
	tw.tween_interval(0.28 / spd)

	# --- STAGE 7: GUARANTEED RECOVERY TO HOME SLOT ---
	tw.tween_property(a_node, "rotation:x", 0.0, 0.12 / spd)
	tw.parallel().tween_property(a_node, "position", home_pos, 0.24 / spd).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(a_node, "rotation:y", home_rot_y, 0.20 / spd)
	tw.tween_callback(func():
		if is_instance_valid(a_node):
			a_node.position = home_pos
			a_node.rotation = Vector3(0.0, home_rot_y, 0.0)
			a_node.scale = Vector3.ONE
		if combat_cam:
			combat_cam.set_overview(5.2)
		if on_complete.is_valid():
			on_complete.call()
	)

static func play_transformation_sequence(
	host: Node,
	arena_root: Node3D,
	combat_cam: CombatCamera,
	audio_mgr: AudioMgr,
	actor: Dictionary,
	tf_data: Dictionary,
	on_complete: Callable
) -> void:
	var node: Node3D = actor["node"]
	var col: Color = tf_data.get("aura", tf_data.get("color", Color(1.0, 0.85, 0.15)))
	var with_bolts: bool = str(tf_data.get("name", "")).contains("Super Saiyan") or str(tf_data.get("name", "")).contains("Gear 5") or str(tf_data.get("name", "")).contains("Blue")

	if combat_cam:
		combat_cam.start_transform_orbit(node.global_position, 4.0, 1.9)
		combat_cam.add_shake(0.55)
	if audio_mgr:
		audio_mgr.play_sfx("transform", -4.0)

	CombatVFX.attach_aura(node, col, with_bolts)
	CombatVFX.spawn_impact_burst(host, arena_root, node.position, col, 1.55)

	var tw := host.create_tween()
	tw.tween_property(node, "scale", Vector3(1.12, 1.12, 1.12), 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.55)
	tw.tween_property(node, "scale", Vector3.ONE, 0.18)
	tw.tween_callback(func():
		if combat_cam:
			combat_cam.set_overview(5.0)
		if on_complete.is_valid():
			on_complete.call()
	)

static func _play_target_hit_reaction(host: Node, tn: Node3D, from_pos: Vector3, is_ko: bool, spd: float) -> void:
	var orig_pos: Vector3 = tn.position
	var kb_dir: Vector3 = (orig_pos - from_pos)
	kb_dir.y = 0.0
	if kb_dir.length() < 0.05: kb_dir = Vector3(0, 0, -1)
	kb_dir = kb_dir.normalized() * 0.55

	var tw := host.create_tween()
	tw.tween_property(tn, "position", orig_pos + kb_dir, 0.09 / spd).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(tn, "rotation:x", -0.32, 0.09 / spd)
	if is_ko:
		tw.tween_property(tn, "rotation:x", -1.45, 0.28 / spd)
		tw.parallel().tween_property(tn, "position:y", orig_pos.y - 0.35, 0.28 / spd)
	else:
		tw.tween_property(tn, "position", orig_pos, 0.18 / spd)
		tw.parallel().tween_property(tn, "rotation:x", 0.0, 0.18 / spd)

static func _spawn_signature_vfx(host: Node, arena_root: Node3D, audio_mgr: AudioMgr, from_pos: Vector3, to_pos: Vector3, atk: Dictionary, fx: String, col: Color) -> void:
	var aid: String = atk.get("id", "")
	match aid:
		"ATK_GUM_PISTOL":
			CombatVFX.spawn_rubber_punch(host, arena_root, from_pos, to_pos, false, false)
		"ATK_GUM_GATLING":
			for i in range(4):
				var off := Vector3(randf_range(-0.55, 0.55), randf_range(-0.25, 0.45), 0)
				CombatVFX.spawn_rubber_punch(host, arena_root, from_pos, to_pos + off, false, true)
		"ATK_RED_HAWK", "ATK_BAJRANG":
			CombatVFX.spawn_rubber_punch(host, arena_root, from_pos, to_pos, true, true)
		"ATK_ONI_GIRI":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.22, 0.96, 0.48), true, 2)
		"ATK_3000_WORLDS", "ATK_ASHURA", "ATK_TATSUMAKI":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.75, 0.25, 1.0), false, 5)
		"ATK_RASENGAN":
			CombatVFX.spawn_rasengan(host, arena_root, from_pos, to_pos, false)
		"ATK_CLONES":
			CombatVFX.spawn_shadow_clones(host, arena_root, from_pos, to_pos, Color(1.0, 0.62, 0.15))
		"ATK_RASENSHUR":
			CombatVFX.spawn_rasengan(host, arena_root, from_pos, to_pos, true)
		"ATK_CHIDORI":
			CombatVFX.spawn_lightning_strike(host, arena_root, to_pos, Color(0.35, 0.88, 1.0), false)
		"ATK_RAIKIRI", "ATK_INDRA_ARROW", "ATK_CLIMA_BOLT", "ATK_ZEUS_TEMP":
			CombatVFX.spawn_lightning_strike(host, arena_root, to_pos, Color(0.65, 0.94, 1.0), true)
		"ATK_KAIOKEN":
			CombatVFX.spawn_impact_burst(host, arena_root, from_pos, Color(1.0, 0.16, 0.12), 1.35)
			CombatVFX.spawn_impact_burst(host, arena_root, to_pos, Color(1.0, 0.22, 0.14), 1.45)
		"ATK_KAMEHAMEHA", "ATK_MASENKO":
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(0.75, 0.96, 1.0), Color(0.15, 0.55, 1.0), 0.58)
		"ATK_GALICK_GUN", "ATK_DEATH_BEAM", "ATK_SPEC_BEAM":
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(0.95, 0.68, 1.0), Color(0.62, 0.18, 0.96), 0.56)
		"ATK_FINAL_FLASH":
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(1.0, 0.98, 0.70), Color(1.0, 0.78, 0.10), 0.76)
		"ATK_SPIRIT_BOMB":
			CombatVFX.spawn_spirit_bomb(host, arena_root, from_pos, to_pos)
		_:
			if fx == "beam":
				CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, col.lightened(0.35), col, 0.52)
			elif fx == "slash":
				CombatVFX.spawn_sword_slash(host, arena_root, to_pos, col, true, 2)
			elif fx == "zap":
				CombatVFX.spawn_lightning_strike(host, arena_root, to_pos, col, false)
			elif fx == "rasengan":
				CombatVFX.spawn_rasengan(host, arena_root, from_pos, to_pos, false)
			elif fx == "clones":
				CombatVFX.spawn_shadow_clones(host, arena_root, from_pos, to_pos, col)
			else:
				CombatVFX.spawn_impact_burst(host, arena_root, to_pos, col, 1.0)
	if audio_mgr and aid in ["ATK_RED_HAWK", "ATK_BAJRANG", "ATK_FINAL_FLASH", "ATK_RASENSHUR", "ATK_SPIRIT_BOMB"]:
		audio_mgr.play_sfx("boss_roar", -8.0)

static func _infer_range_type(atk: Dictionary) -> String:
	if (atk.get("target", "SINGLE") == "AOE" or bool(atk.get("aoe", false))): return "aoe"
	var fx: String = atk.get("fx", "impact")
	if fx in ["beam", "galick", "final_flash", "spirit", "rasenshuriken", "fire", "water"]:
		return "ranged"
	return "melee"

static func _compute_center(targets: Array, fallback: Vector3) -> Vector3:
	if targets.is_empty(): return fallback
	var acc := Vector3.ZERO
	var count := 0
	for t in targets:
		if is_instance_valid(t["node"]):
			acc += t["node"].position
			count += 1
	return (acc / float(count)) if count > 0 else fallback
