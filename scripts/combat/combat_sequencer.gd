class_name CombatSequencer
extends Node

# ==============================================================================
# DOKKAN BATTLE 3D ANGLED CINEMATIC ATTACK & K.O. FINISHER SEQUENCER (v14+)
# Animates EVERY attack in GameDB (all 41+ hero attacks + enemy/Phase 2 moves)
# with fluid anime fight choreography from a slightly angled 3D perspective:
#   1. Dokkan Cut-In & Charge-Up (angled low close-up + diagonal banner)
#   2. Fluid Anime Motion (12 choreographies: Z-vanish, iaijutsu dash-through,
#      aerial sky-slam, flurry combo, spin vortex, beam cannon, sky summon, etc.)
#   3. Signature 3D VFX + Multi-Hit Combo Beats
#   4. Synchronized Impact + Sakuga Hitstop + Flash Frame
#   5. Dramatic K.O. Finishing Blow Highlight (Blasted INTO the Camera Lens /
#      Skyward Launch Star-Glint / Crater Obliteration!)
#   6. Guaranteed Clean Return to Home Slot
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
	speed_scale := 1.0,
	fx_overlay: Control = null
) -> void:
	var raw_a = attacker.get("node", null)
	if not is_instance_valid(raw_a) or not (raw_a is Node3D):
		if on_impact.is_valid(): on_impact.call()
		if on_complete.is_valid(): on_complete.call()
		return
	var a_node: Node3D = raw_a
	var home_pos: Vector3 = attacker.get("home_pos", a_node.position)
	var home_rot_y: float = attacker.get("home_rot_y", a_node.rotation.y)
	var side: String = attacker.get("side", "HERO")
	var aid: String = str(atk.get("id", ""))
	var fx_kind: String = str(atk.get("fx", "punch"))
	var col: Color = atk.get("color", Color(1.0, 0.72, 0.18))
	var spd: float = clampf(speed_scale, 0.5, 4.0)
	var is_aoe: bool = (atk.get("target", "SINGLE") == "AOE" or bool(atk.get("aoe", false)))
	var choreo: String = _get_choreography(aid, fx_kind, is_aoe)
	var profile: Dictionary = CombatCinematic.build_profile(attacker, atk, choreo)
	var tier: String = str(profile.get("tier", CombatCinematic.TIER_HEAVY))
	var is_basic: bool = (tier == CombatCinematic.TIER_BASIC)
	var is_ultimate: bool = (tier == CombatCinematic.TIER_ULTIMATE)

	# Synchronize all presentation subsystems to the active Battle Speed
	CombatVFX.set_speed_scale(spd)
	if combat_cam:
		combat_cam.set_speed_scale(spd)
	if fx_overlay and fx_overlay.has_method("set_speed_scale"):
		fx_overlay.set_speed_scale(spd)

	var primary_target: Dictionary = targets[0] if not targets.is_empty() else {}
	var raw_pt = primary_target.get("node", null) if not primary_target.is_empty() else null
	var primary_tn: Node3D = raw_pt if (is_instance_valid(raw_pt) and raw_pt is Node3D) else null
	var t_pos: Vector3 = primary_tn.position if primary_tn != null else (arena_center + Vector3(0, 0, -2.5))
	var target_center: Vector3 = _compute_center(targets, t_pos)

	var dir_to_t: Vector3 = (target_center - home_pos)
	dir_to_t.y = 0.0
	if dir_to_t.length() < 0.08:
		dir_to_t = Vector3(0, 0, -1 if side == "HERO" else 1)
	var dir_n: Vector3 = dir_to_t.normalized()
	var side_vec: Vector3 = Vector3(-dir_n.z, 0.0, dir_n.x)
	var face_yaw: float = atan2(dir_n.x, dir_n.z)
	var melee_pos: Vector3 = t_pos - dir_n * 1.85
	var past_pos: Vector3 = t_pos + dir_n * 2.65

	var prep_sec: float = float(profile.get("prep_sec", 0.26))
	var antic_sec: float = float(profile.get("anticipation_sec", 0.14))
	var impact_hold_sec: float = float(profile.get("impact_hold_sec", 0.44))
	var hitstop_sec: float = float(profile.get("hitstop_sec", 0.08))
	var base_shake: float = float(profile.get("shake", 0.55))

	# --- STAGE 1: TIERED INTRO CAMERA, MANGA CUT-IN & ANTICIPATION BEAT ---
	if combat_cam:
		_apply_intro_camera(combat_cam, str(profile.get("intro_cam", "low_hero")), a_node.global_position, target_center, side, is_ultimate)
	if fx_overlay and (bool(profile.get("use_manga_panel", false)) or bool(profile.get("use_cutin_banner", false))):
		var cut_dur: float = (1.15 if is_ultimate else 0.88) / spd
		if fx_overlay.has_method("trigger_manga_cutin"):
			fx_overlay.trigger_manga_cutin(profile, cut_dur)
		elif fx_overlay.has_method("trigger_dokkan_cutin"):
			fx_overlay.trigger_dokkan_cutin(str(profile.get("speaker", "")), str(profile.get("move_name", "Attack")), col, is_ultimate, cut_dur)
	if audio_mgr:
		if choreo in ["beam_cannon", "sky_summon", "rasengan_charge"]:
			audio_mgr.play_sfx("charge", -5.0)
		elif choreo in ["lightning_thrust"]:
			audio_mgr.play_sfx("zap", -6.0)
		else:
			audio_mgr.play_sfx("click", -8.0)

	if a_node.has_meta("_anu_active_tween"):
		var prev_tw = a_node.get_meta("_anu_active_tween")
		if prev_tw is Tween and is_instance_valid(prev_tw):
			(prev_tw as Tween).kill()
	var tw := host.create_tween()
	a_node.set_meta("_anu_active_tween", tw)
	var combat_clip: String = CharAnimController.pick_combat_clip(a_node, atk, choreo)
	CharAnimController.set_expression(a_node, "expr_angry" if is_ultimate else "expr_determined", 1.0)
	CharAnimController.play_clip(a_node, combat_clip, 0.08, true, spd)
	# Deliberate heroic crouch / focus wind-up + brief anime anticipation pause
	tw.tween_property(a_node, "scale", Vector3(1.10, 0.86, 1.10), prep_sec / spd).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(a_node, "rotation:y", face_yaw, minf(0.18, prep_sec) / spd)
	if antic_sec > 0.02:
		tw.tween_interval(antic_sec / spd)

	# --- STAGE 2 & 3: FLUID ANIME CHOREOGRAPHY (12 DISTINCT FIGHT STYLES) ---
	match choreo:
		"z_vanish_combo":
			# Dokkan Z-Vanish: Vanish -> Strike Left -> Vanish Above -> Blazing Dive Smash!
			var flank_pos := t_pos + side_vec * 2.1 - dir_n * 0.9
			var sky_pos := t_pos + Vector3(0.0, 3.6, 0.0) - dir_n * 1.4
			tw.tween_callback(func():
				if is_instance_valid(a_node):
					CombatVFX.spawn_afterimage(host, arena_root, a_node.position, a_node.rotation.y, col)
				if combat_cam and not is_basic: combat_cam.focus_dash_track(home_pos, t_pos, side)
			)
			tw.tween_property(a_node, "position", flank_pos, 0.12 / spd).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(a_node, "scale", Vector3(0.92, 1.12, 0.92), 0.10 / spd)
			tw.parallel().tween_property(a_node, "rotation:x", 0.32, 0.10 / spd)
			tw.tween_callback(func():
				if is_instance_valid(a_node):
					CombatVFX.spawn_impact_burst(host, arena_root, t_pos, col, 0.85)
					CombatVFX.spawn_afterimage(host, arena_root, a_node.position, a_node.rotation.y, col)
				if fx_overlay and fx_overlay.has_method("trigger_combo_hit"): fx_overlay.trigger_combo_hit(2)
				if audio_mgr: audio_mgr.play_sfx("hit", -5.0)
				if combat_cam and not is_basic: combat_cam.focus_aerial(t_pos, 3.8)
			)
			tw.tween_property(a_node, "position", sky_pos, 0.11 / spd).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(a_node, "rotation:x", 0.55, 0.10 / spd)
			tw.tween_property(a_node, "position", melee_pos, 0.13 / spd).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
			tw.parallel().tween_property(a_node, "scale", Vector3.ONE, 0.10 / spd)
			tw.tween_callback(func():
				if combat_cam: combat_cam.focus_impact(t_pos, true)
				if fx_overlay and fx_overlay.has_method("trigger_combo_hit"): fx_overlay.trigger_combo_hit(3)
				if is_instance_valid(a_node):
					_spawn_signature_vfx(host, arena_root, audio_mgr, a_node.position, target_center, atk, fx_kind, col)
			)

		"iaijutsu_dash":
			# Blinding Anime Sword Dash-Through -> Brief Pause -> Delayed Slash Detonation!
			tw.tween_callback(func():
				if is_instance_valid(a_node):
					CombatVFX.spawn_afterimage(host, arena_root, a_node.position, a_node.rotation.y, col)
				if combat_cam and not is_basic: combat_cam.focus_dash_track(home_pos, past_pos, side)
			)
			tw.tween_property(a_node, "rotation:x", 0.42, 0.08 / spd)
			tw.parallel().tween_property(a_node, "scale", Vector3(0.88, 1.08, 1.25), 0.08 / spd)
			tw.tween_property(a_node, "position", past_pos, 0.16 / spd).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			tw.tween_callback(func():
				if is_instance_valid(a_node):
					CombatVFX.spawn_afterimage(host, arena_root, t_pos, face_yaw, col)
				if combat_cam and not is_basic: combat_cam.focus_impact(target_center, is_ultimate)
				_spawn_signature_vfx(host, arena_root, audio_mgr, home_pos, target_center, atk, fx_kind, col)
			)
			tw.tween_property(a_node, "scale", Vector3.ONE, 0.08 / spd)
			tw.parallel().tween_property(a_node, "rotation:x", 0.0, 0.10 / spd)
			tw.tween_interval(0.14 / spd)

		"sky_slam":
			# High Aerial Leap (Camera Tilts Up!) -> Hang Charge -> Vertical Meteor Slam!
			var apex := target_center + Vector3(0.0, 5.2, 0.0) - dir_n * 1.2
			tw.tween_callback(func():
				if combat_cam: combat_cam.focus_aerial(target_center, 5.4)
				if is_instance_valid(a_node):
					CombatVFX.spawn_afterimage(host, arena_root, a_node.position, face_yaw, col)
			)
			tw.tween_property(a_node, "position", apex, 0.24 / spd).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(a_node, "scale", Vector3(0.92, 1.18, 0.92), 0.18 / spd)
			tw.parallel().tween_property(a_node, "rotation:x", -0.35, 0.18 / spd)
			tw.tween_callback(func():
				_spawn_signature_vfx(host, arena_root, audio_mgr, apex, target_center, atk, fx_kind, col)
			)
			tw.tween_interval(0.14 / spd)
			tw.tween_property(a_node, "position", melee_pos, 0.16 / spd).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
			tw.parallel().tween_property(a_node, "rotation:x", 0.48, 0.14 / spd)
			tw.parallel().tween_property(a_node, "scale", Vector3(1.16, 0.85, 1.16), 0.14 / spd)
			tw.tween_callback(func():
				if combat_cam: combat_cam.focus_impact(target_center, true)
			)

		"flurry_rush":
			# High-Speed Multi-Hit Anime Rush (4 rapid combo beats with micro-shakes!)
			tw.tween_callback(func():
				if is_instance_valid(a_node):
					CombatVFX.spawn_afterimage(host, arena_root, a_node.position, face_yaw, col)
				if combat_cam and not is_basic: combat_cam.focus_dash_track(home_pos, t_pos, side)
			)
			tw.tween_property(a_node, "position", melee_pos, 0.17 / spd).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(a_node, "scale", Vector3.ONE, 0.12 / spd)
			for beat in range(3):
				var b_idx := beat + 1
				var jit := side_vec * (0.45 if beat % 2 == 0 else -0.45)
				tw.tween_property(a_node, "position", melee_pos + jit, 0.06 / spd)
				tw.parallel().tween_property(a_node, "rotation:x", 0.34 if beat % 2 == 0 else -0.15, 0.06 / spd)
				tw.tween_callback(func():
					CombatVFX.spawn_impact_burst(host, arena_root, t_pos + Vector3(randf_range(-0.35, 0.35), randf_range(0.0, 0.5), 0), col, 0.72)
					if fx_overlay and fx_overlay.has_method("trigger_combo_hit"): fx_overlay.trigger_combo_hit(b_idx + 1)
					if combat_cam: combat_cam.add_shake(0.26)
					if audio_mgr: audio_mgr.play_sfx("hit", -6.0)
				)
			tw.tween_callback(func():
				if combat_cam and not is_basic: combat_cam.focus_impact(target_center, is_ultimate)
				if is_instance_valid(a_node):
					_spawn_signature_vfx(host, arena_root, audio_mgr, a_node.position, target_center, atk, fx_kind, col)
			)
			tw.tween_interval(0.12 / spd)

		"spin_vortex":
			# 720-degree Spinning Aerial Kick / Dragon Twister Vortex!
			tw.tween_callback(func():
				if combat_cam: combat_cam.focus_dash_track(home_pos, t_pos, side)
			)
			tw.tween_property(a_node, "position", melee_pos + Vector3(0, 1.25, 0), 0.18 / spd).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(a_node, "rotation:y", face_yaw + TAU * 2.0, 0.34 / spd)
			tw.parallel().tween_property(a_node, "scale", Vector3.ONE, 0.12 / spd)
			tw.tween_callback(func():
				if combat_cam: combat_cam.focus_impact(target_center, is_ultimate)
				if is_instance_valid(a_node):
					_spawn_signature_vfx(host, arena_root, audio_mgr, a_node.position, target_center, atk, fx_kind, col)
			)
			tw.tween_property(a_node, "position:y", home_pos.y, 0.14 / spd)

		"lightning_thrust":
			# Low Lightning Charge -> Instant Blink-Thrust Piercing Strike!
			tw.tween_callback(func():
				if is_instance_valid(a_node):
					CombatVFX.spawn_lightning_strike(host, arena_root, a_node.position, col, false)
			)
			tw.tween_interval(0.14 / spd)
			tw.tween_callback(func():
				if is_instance_valid(a_node):
					CombatVFX.spawn_afterimage(host, arena_root, a_node.position, face_yaw, col)
				if combat_cam: combat_cam.focus_dash_track(home_pos, t_pos, side)
			)
			tw.tween_property(a_node, "position", melee_pos, 0.11 / spd).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(a_node, "rotation:x", 0.38, 0.10 / spd)
			tw.parallel().tween_property(a_node, "scale", Vector3.ONE, 0.10 / spd)
			tw.tween_callback(func():
				if combat_cam: combat_cam.focus_impact(target_center, true)
				if is_instance_valid(a_node):
					_spawn_signature_vfx(host, arena_root, audio_mgr, a_node.position, target_center, atk, fx_kind, col)
			)
			tw.tween_interval(0.14 / spd)

		"beam_cannon":
			# Classic Dokkan 3-Beat Beam Sequence: Charge Stance -> Step-In Thrust -> 3/4 Diagonal Beam Sweep!
			var step_pos := home_pos + dir_n * 1.35
			tw.tween_property(a_node, "rotation:x", -0.18, 0.16 / spd)
			tw.tween_property(a_node, "position", step_pos, 0.14 / spd).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(a_node, "scale", Vector3.ONE, 0.12 / spd)
			tw.parallel().tween_property(a_node, "rotation:x", 0.24, 0.12 / spd)
			tw.tween_callback(func():
				if is_instance_valid(a_node):
					if combat_cam: combat_cam.focus_beam(a_node.global_position, target_center, side)
					_spawn_signature_vfx(host, arena_root, audio_mgr, a_node.position, target_center, atk, fx_kind, col)
			)
			tw.tween_interval(0.34 / spd)

		"sky_summon":
			# Dramatic Charge Cut-In -> Camera Pans High/Wide as Sky Phenomenon Crashes Down!
			var cast_pos := home_pos + dir_n * 0.95
			tw.tween_property(a_node, "position", cast_pos, 0.16 / spd)
			tw.parallel().tween_property(a_node, "scale", Vector3(1.06, 1.06, 1.06), 0.16 / spd)
			tw.parallel().tween_property(a_node, "rotation:x", -0.22, 0.16 / spd)
			tw.tween_callback(func():
				if combat_cam:
					if aid in ["ATK_SPIRIT_BOMB", "ATK_METEOR_DROP", "ATK_INDRA_ARROW", "ATK_ZEUS_TEMP", "ATK_CLIMA_BOLT"]:
						combat_cam.focus_aerial(target_center, 5.2)
					else:
						combat_cam.focus_wide_aoe(arena_center)
				_spawn_signature_vfx(host, arena_root, audio_mgr, a_node.position, target_center, atk, fx_kind, col)
			)
			tw.tween_interval(0.36 / spd)
			tw.tween_property(a_node, "scale", Vector3.ONE, 0.10 / spd)

		"rasengan_charge":
			# Close-up Chakra Sphere Charge -> High-Speed Dash Slam (or Aerial Shuriken Throw)!
			tw.tween_callback(func():
				if combat_cam: combat_cam.focus_dash_track(home_pos, t_pos, side)
			)
			if aid == "ATK_RASENSHUR":
				var leap_pos := home_pos + dir_n * 1.8 + Vector3(0, 2.2, 0)
				tw.tween_property(a_node, "position", leap_pos, 0.18 / spd).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(a_node, "scale", Vector3.ONE, 0.12 / spd)
				tw.tween_callback(func():
					if combat_cam: combat_cam.focus_wide_aoe(arena_center)
					_spawn_signature_vfx(host, arena_root, audio_mgr, a_node.position, target_center, atk, fx_kind, col)
				)
				tw.tween_interval(0.32 / spd)
			else:
				tw.tween_property(a_node, "position", melee_pos, 0.18 / spd).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(a_node, "rotation:x", 0.34, 0.14 / spd)
				tw.parallel().tween_property(a_node, "scale", Vector3.ONE, 0.12 / spd)
				tw.tween_callback(func():
					if combat_cam: combat_cam.focus_impact(target_center, true)
					_spawn_signature_vfx(host, arena_root, audio_mgr, a_node.position, target_center, atk, fx_kind, col)
				)
				tw.tween_interval(0.20 / spd)

		"clone_assault":
			# Mid-Arena Leap + 6 Shadow Clones Rushing From All Angles!
			var mid_pos := arena_center + Vector3(0.0, 0.0, 2.0 if side == "HERO" else -2.0)
			tw.tween_property(a_node, "position", mid_pos + Vector3(0, 1.4, 0), 0.16 / spd)
			tw.parallel().tween_property(a_node, "scale", Vector3.ONE, 0.12 / spd)
			tw.tween_callback(func():
				if combat_cam: combat_cam.focus_wide_aoe(arena_center)
				_spawn_signature_vfx(host, arena_root, audio_mgr, mid_pos, target_center, atk, fx_kind, col)
				if fx_overlay and fx_overlay.has_method("trigger_combo_hit"): fx_overlay.trigger_combo_hit(6)
			)
			tw.tween_property(a_node, "position", mid_pos, 0.16 / spd)
			tw.tween_interval(0.20 / spd)

		"barrage_volley":
			# Agile Step-In + Rapid Multi-Projectile / Laser / Tremor Barrage!
			var cast_pos := home_pos + dir_n * 1.15
			tw.tween_property(a_node, "position", cast_pos, 0.14 / spd)
			tw.parallel().tween_property(a_node, "scale", Vector3.ONE, 0.12 / spd)
			tw.parallel().tween_property(a_node, "rotation:x", 0.18, 0.12 / spd)
			tw.tween_callback(func():
				if combat_cam: combat_cam.focus_beam(a_node.global_position, target_center, side)
				_spawn_signature_vfx(host, arena_root, audio_mgr, a_node.position, target_center, atk, fx_kind, col)
				if fx_overlay and fx_overlay.has_method("trigger_combo_hit"): fx_overlay.trigger_combo_hit(5)
			)
			tw.tween_interval(0.28 / spd)

		_:
			# "rubber_stretch" / crisp melee strike
			tw.tween_callback(func():
				if combat_cam and not is_basic: combat_cam.focus_dash_track(home_pos, t_pos, side)
			)
			tw.tween_property(a_node, "position", melee_pos if aid != "ATK_GUM_PISTOL" else (home_pos + dir_n * 1.5), 0.20 / spd).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(a_node, "scale", Vector3.ONE, 0.14 / spd)
			tw.parallel().tween_property(a_node, "rotation:x", 0.30, 0.14 / spd)
			tw.tween_callback(func():
				if combat_cam and not is_basic: combat_cam.focus_impact(target_center, is_ultimate)
				if is_instance_valid(a_node):
					_spawn_signature_vfx(host, arena_root, audio_mgr, a_node.position, target_center, atk, fx_kind, col)
			)
			tw.tween_interval(0.18 / spd)

	# --- STAGE 4 & 5: SYNCHRONIZED IMPACT + SAKUGA HITSTOP + ENEMY REACTION / K.O. FINISHER ---
	var seq_state := {"impact_done": false, "complete_done": false}
	var fire_impact := func():
		if bool(seq_state["impact_done"]): return
		seq_state["impact_done"] = true
		if on_impact.is_valid():
			on_impact.call()
	var fire_complete := func():
		if bool(seq_state["complete_done"]): return
		seq_state["complete_done"] = true
		if not bool(seq_state["impact_done"]):
			fire_impact.call()
		if is_instance_valid(a_node):
			a_node.position = home_pos
			a_node.rotation = Vector3(0.0, home_rot_y, 0.0)
			a_node.scale = Vector3.ONE
			CharAnimController.set_expression(a_node, "neutral", 0.0)
			CharAnimController.play_clip(a_node, "idle", 0.14)
		if combat_cam:
			combat_cam.set_overview(5.0)
		if on_complete.is_valid():
			on_complete.call()

	# Guaranteed anti-freeze watchdog fallback: if any tween/callback stalls or node is freed,
	# recover attacker, reset camera framing, and complete turn reliably.
	if host != null and host.is_inside_tree():
		var watchdog_sec: float = clampf(4.6 / spd, 1.8, 7.0)
		var wd_timer := host.get_tree().create_timer(watchdog_sec)
		wd_timer.timeout.connect(func():
			if not bool(seq_state["complete_done"]):
				fire_complete.call()
		)

	var ko_extra_hold := {"extra": 0.0}
	tw.tween_callback(func():
		# Track who was alive BEFORE damage so we detect fresh K.O.s accurately!
		var alive_before: Dictionary = {}
		for tgt in targets:
			alive_before[tgt] = int(tgt.get("hp", 1)) > 0

		fire_impact.call()

		var freshly_ko: Array = []
		for tgt in targets:
			if bool(alive_before.get(tgt, false)) and int(tgt.get("hp", 0)) <= 0:
				freshly_ko.append(tgt)

		var any_ko: bool = not freshly_ko.is_empty()
		if combat_cam:
			combat_cam.trigger_hitstop(0.18 if any_ko else hitstop_sec)
			combat_cam.add_shake(1.0 if any_ko else base_shake)
			if not any_ko and str(profile.get("reaction_cam", "none")) == "enemy_reaction" and is_instance_valid(primary_tn) and is_instance_valid(a_node):
				combat_cam.focus_enemy_reaction(primary_tn.global_position, a_node.global_position)
		if fx_overlay and fx_overlay.has_method("trigger_flash"):
			var flash_dur: float = (0.24 if any_ko else (0.18 if is_ultimate else 0.12)) / spd
			fx_overlay.trigger_flash(Color.WHITE if any_ko else col.lightened(0.45), flash_dur)

		if audio_mgr:
			if choreo in ["iaijutsu_dash", "spin_vortex"]:
				audio_mgr.play_sfx("slash", -3.0)
			elif choreo in ["beam_cannon", "sky_summon"]:
				audio_mgr.play_sfx("beam", -3.0)
			elif choreo in ["lightning_thrust"]:
				audio_mgr.play_sfx("zap", -3.0)
			else:
				audio_mgr.play_sfx("hit", -2.5)
			if any_ko:
				audio_mgr.play_sfx("boss_roar", -6.0)

		var ko_style := _pick_ko_style(choreo)
		var killer_name: String = str(attacker.get("data", {}).get("name", "Hero"))
		var a_origin: Vector3 = a_node.position if is_instance_valid(a_node) else home_pos

		for tgt in targets:
			var raw_tn = tgt.get("node", null)
			if not is_instance_valid(raw_tn) or not (raw_tn is Node3D): continue
			var tn: Node3D = raw_tn
			var is_ko: bool = int(tgt.get("hp", 1)) <= 0
			if is_ko and freshly_ko.has(tgt):
				tn.visible = true
				CombatVFX.spawn_ko_shockwave(host, arena_root, tn.position, col)
				var victim_name: String = str(tgt.get("data", {}).get("name", "Enemy"))
				_play_ko_finisher(host, arena_root, combat_cam, fx_overlay, tn, a_origin, ko_style, killer_name, victim_name, col, spd)
				ko_extra_hold["extra"] = maxf(float(ko_extra_hold["extra"]), 1.25)
			else:
				CombatVFX.spawn_impact_burst(host, arena_root, tn.position, col, 1.45 if is_ultimate else (0.85 if is_basic else 1.08))
				_play_target_hit_reaction(host, tn, a_origin, is_ko, spd)
	)

	# Reaction / K.O. dramatic showcase window (scaled cleanly by Battle Speed; never cuts off K.O. finisher)
	tw.tween_interval(impact_hold_sec / spd)
	tw.tween_callback(func():
		if bool(seq_state["complete_done"]): return
		if float(ko_extra_hold["extra"]) > 0.0 and host != null and host.is_inside_tree():
			var t_ko := host.get_tree().create_timer(float(ko_extra_hold["extra"]) / spd)
			t_ko.timeout.connect(func():
				if not bool(seq_state["complete_done"]):
					_recover_attacker(host, a_node, home_pos, home_rot_y, combat_cam, fire_complete, spd)
			)
		else:
			_recover_attacker(host, a_node, home_pos, home_rot_y, combat_cam, fire_complete, spd)
	)

static func _apply_intro_camera(combat_cam: CombatCamera, shot: String, actor_pos: Vector3, target_pos: Vector3, side: String, is_ultimate: bool) -> void:
	match shot:
		"face_closeup":
			combat_cam.focus_face_closeup(actor_pos, side)
		"over_shoulder":
			combat_cam.focus_over_shoulder(actor_pos, target_pos, side)
		"side_on":
			combat_cam.focus_side_on(actor_pos, target_pos)
		_:
			combat_cam.focus_low_hero(actor_pos, side, is_ultimate)

static func _recover_attacker(
	host: Node,
	a_node: Node3D,
	home_pos: Vector3,
	home_rot_y: float,
	combat_cam: CombatCamera,
	on_complete: Callable,
	spd: float
) -> void:
	if not is_instance_valid(a_node):
		if combat_cam: combat_cam.set_overview(5.0)
		if on_complete.is_valid(): on_complete.call()
		return
	var tw := host.create_tween()
	tw.tween_property(a_node, "rotation:x", 0.0, 0.14 / spd)
	tw.parallel().tween_property(a_node, "position", home_pos, 0.24 / spd).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(a_node, "rotation:y", home_rot_y, 0.20 / spd)
	tw.parallel().tween_property(a_node, "scale", Vector3.ONE, 0.16 / spd)
	tw.tween_callback(func():
		if is_instance_valid(a_node):
			a_node.position = home_pos
			a_node.rotation = Vector3(0.0, home_rot_y, 0.0)
			a_node.scale = Vector3.ONE
			CharAnimController.set_expression(a_node, "neutral", 0.0)
			CharAnimController.play_clip(a_node, "idle", 0.14)
		if combat_cam:
			combat_cam.set_overview(5.0)
		if on_complete.is_valid():
			on_complete.call()
	)

# --- DRAMATIC K.O. FINISHING BLOW HIGHLIGHTS (CAMERA SMASH / SKY LAUNCH / CRATER BLAST) ---
static func _play_ko_finisher(
	host: Node,
	arena_root: Node3D,
	combat_cam: CombatCamera,
	fx_overlay: Control,
	tn: Node3D,
	from_pos: Vector3,
	style: String,
	killer_name: String,
	victim_name: String,
	col: Color,
	spd: float
) -> void:
	var orig_pos: Vector3 = tn.position
	CharAnimController.play_clip(tn, "knockdown", 0.05, true, spd)
	if fx_overlay and fx_overlay.has_method("trigger_ko_finish"):
		fx_overlay.trigger_ko_finish(style, killer_name, victim_name, col, 1.45 / spd)

	var tw := host.create_tween()
	if style == "camera_smash":
		# Highlight: Enemy is BLASTED STRAIGHT TOWARD THE CAMERA LENS with tumbling spin!
		var cam_pos := orig_pos + Vector3(1.5, 1.38, 5.2)
		if combat_cam:
			cam_pos = combat_cam.focus_ko_camera_smash(tn.global_position)
		var smash_dest := cam_pos - Vector3(0.15, 0.45, 0.95)
		tw.tween_property(tn, "position", smash_dest, 0.28 / spd).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(tn, "rotation", Vector3(-3.8, 4.6, 2.4), 0.28 / spd)
		tw.tween_callback(func():
			if combat_cam:
				combat_cam.trigger_hitstop(0.14)
				combat_cam.add_shake(1.0)
			if is_instance_valid(tn):
				CombatVFX.spawn_impact_burst(host, arena_root, tn.position, Color.WHITE, 1.35)
		)
		# Slide down off-lens after slamming into the camera!
		tw.tween_property(tn, "position:y", orig_pos.y - 1.2, 0.42 / spd).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	elif style == "sky_launch":
		# Highlight: Sent spiraling diagonally into the sky with star-glint!
		if combat_cam:
			combat_cam.focus_ko_sky_launch(tn.global_position)
		var sky_dest := orig_pos + Vector3(-5.5, 14.5, -9.5)
		tw.tween_property(tn, "position", sky_dest, 0.58 / spd).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(tn, "rotation", Vector3(6.2, 8.4, -4.5), 0.58 / spd)
		tw.parallel().tween_property(tn, "scale", Vector3.ONE * 0.12, 0.58 / spd)
	else:
		# Highlight: Crater obliteration slam with heavy recoil!
		var kb_dir: Vector3 = (orig_pos - from_pos)
		kb_dir.y = 0.0
		if kb_dir.length() < 0.05: kb_dir = Vector3(0, 0, -1)
		var crater_pos := orig_pos + kb_dir.normalized() * 3.8 + Vector3(0, -0.32, 0)
		tw.tween_property(tn, "position", crater_pos, 0.24 / spd).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(tn, "rotation:x", -1.52, 0.24 / spd)
		tw.tween_callback(func():
			if combat_cam: combat_cam.add_shake(0.95)
			CombatVFX.spawn_ko_shockwave(host, arena_root, crater_pos, col)
		)

static func play_transformation_sequence(
	host: Node,
	arena_root: Node3D,
	combat_cam: CombatCamera,
	audio_mgr: AudioMgr,
	actor: Dictionary,
	tf_data: Dictionary,
	on_complete: Callable,
	speed_scale := 1.0,
	fx_overlay: Control = null
) -> void:
	var raw_node = actor.get("node", null)
	if not is_instance_valid(raw_node) or not (raw_node is Node3D):
		if on_complete.is_valid(): on_complete.call()
		return
	var node: Node3D = raw_node
	var spd: float = clampf(speed_scale, 0.5, 4.0)
	var col: Color = tf_data.get("aura", tf_data.get("color", Color(1.0, 0.85, 0.15)))
	var with_bolts: bool = str(tf_data.get("name", "")).contains("Super Saiyan") or str(tf_data.get("name", "")).contains("Gear 5") or str(tf_data.get("name", "")).contains("Blue")

	CombatVFX.set_speed_scale(spd)
	if combat_cam:
		combat_cam.set_speed_scale(spd)
		combat_cam.start_transform_orbit(node.global_position, 3.8, 1.75)
		combat_cam.add_shake(0.65)
	if fx_overlay and fx_overlay.has_method("set_speed_scale"):
		fx_overlay.set_speed_scale(spd)
		if fx_overlay.has_method("trigger_manga_cutin"):
			fx_overlay.trigger_manga_cutin({
				"tier": CombatCinematic.TIER_TRANSFORM,
				"speaker": str(actor.get("data", {}).get("name", "Hero")),
				"move_name": str(tf_data.get("name", "AWAKENING")),
				"tag": "TRANSFORMATION",
				"emblem": "⚡",
				"accent": col,
				"use_manga_panel": true,
				"speedline_density": 42,
				"panel_label": "AWAKENED TRANSFORMATION"
			}, 1.25 / spd)
	if audio_mgr:
		audio_mgr.play_sfx("transform", -4.0)

	CharAnimController.play_clip(node, "victory", 0.08, true, spd)
	CharAnimController.set_expression(node, "expr_angry", 1.0)
	CombatVFX.attach_aura(node, col, with_bolts)
	CombatVFX.spawn_ko_shockwave(host, arena_root, node.position, col)

	var tf_done := {"done": false}
	var finish_tf := func():
		if bool(tf_done["done"]): return
		tf_done["done"] = true
		if is_instance_valid(node):
			node.scale = Vector3.ONE
			CharAnimController.set_expression(node, "neutral", 0.0)
			CharAnimController.play_clip(node, "idle", 0.14)
		if combat_cam:
			combat_cam.set_overview(5.0)
		if on_complete.is_valid():
			on_complete.call()
	if host != null and host.is_inside_tree():
		var tf_wd := host.get_tree().create_timer(clampf(3.0 / spd, 1.4, 5.0))
		tf_wd.timeout.connect(func():
			if not bool(tf_done["done"]): finish_tf.call()
		)

	var tw := host.create_tween()
	tw.tween_property(node, "scale", Vector3(1.14, 1.14, 1.14), 0.34 / spd).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.58 / spd)
	tw.tween_property(node, "scale", Vector3.ONE, 0.20 / spd)
	tw.tween_callback(finish_tf)

static func _play_target_hit_reaction(host: Node, tn: Node3D, from_pos: Vector3, is_ko: bool, spd: float) -> void:
	var orig_pos: Vector3 = tn.position
	CharAnimController.play_clip(tn, "knockdown" if is_ko else "hit_react", 0.05, true, spd)
	var kb_dir: Vector3 = (orig_pos - from_pos)
	kb_dir.y = 0.0
	if kb_dir.length() < 0.05: kb_dir = Vector3(0, 0, -1)
	kb_dir = kb_dir.normalized() * 0.65

	var tw := host.create_tween()
	tw.tween_property(tn, "position", orig_pos + kb_dir, 0.09 / spd).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(tn, "rotation:x", -0.36, 0.09 / spd)
	if is_ko:
		tw.tween_property(tn, "rotation:x", -1.48, 0.28 / spd)
		tw.parallel().tween_property(tn, "position:y", orig_pos.y - 0.35, 0.28 / spd)
	else:
		tw.tween_property(tn, "position", orig_pos, 0.18 / spd)
		tw.parallel().tween_property(tn, "rotation:x", 0.0, 0.18 / spd)
		tw.tween_callback(func():
			if is_instance_valid(tn):
				CharAnimController.play_clip(tn, "idle", 0.12)
		)

static func _pick_ko_style(choreo: String) -> String:
	match choreo:
		"z_vanish_combo", "flurry_rush", "iaijutsu_dash", "rubber_stretch", "lightning_thrust", "rasengan_charge":
			return "camera_smash"
		"spin_vortex", "clone_assault":
			return "sky_launch"
		_:
			return "crater_blast"

static func _get_choreography(aid: String, fx: String, is_aoe: bool) -> String:
	match aid:
		"ATK_GUM_PISTOL":
			return "rubber_stretch"
		"ATK_GUM_GATLING", "ATK_TAIJUTSU", "ATK_METEOR", "ATK_SANJI_MOUTON", "ATK_SAKURA_PALM", "ATK_VEG_PRIDE", "ATK_GOHAN_RUSH", "ATK_PIC_MYSTIC", "ATK_FRI_TAIL", "ATK_A18_COMBO", "ATK_A18_SADISTIC":
			return "flurry_rush"
		"ATK_RED_HAWK", "ATK_KAIOKEN", "ATK_IFRIT_BOEUF", "ATK_WB_AIRCRACK":
			return "z_vanish_combo"
		"ATK_BAJRANG", "ATK_CHERRY_SMASH", "ATK_SAKURA_CRATER", "ATK_SAKURA_BYAKUGO", "ATK_WB_HELM":
			return "sky_slam"
		"ATK_ONI_GIRI", "ATK_3000_WORLDS", "ATK_ASHURA", "ATK_KUSANAGI", "ATK_DIVINE_DEP", "ATK_SHANKS_GRYPHON", "ATK_SHANKS_CRIMSON", "ATK_WB_NAGINATA", "ATK_LAW_AMPUTATE", "ATK_MADARA_GUNBAI", "ATK_MADARA_SUSAN", "ATK_TRK_SHINING", "ATK_ZANGETSU_CLEAVE", "ATK_BANKAI_FLASH", "ATK_KYOKA_SLASH", "ATK_NAKE_BENIHIME", "ATK_KAMISORI_BENIHIME", "ATK_ZARAKI_CLEAVE", "ATK_KENDO_TWO_HAND", "ATK_NOZARASHI_CLEAVE":
			return "iaijutsu_dash"
		"ATK_TATSUMAKI", "ATK_DIABLE", "ATK_SANJI_PARTY", "ATK_NAMI_GUST", "ATK_NAMI_CYCLONE", "ATK_GARRA_PANTERA", "ATK_BATTLE_FRENZY":
			return "spin_vortex"
		"ATK_CHIDORI", "ATK_RAIKIRI", "ATK_ROOM_SHAM", "ATK_LAW_SHAMBLES", "ATK_LAW_INJECTION", "ATK_ITACHI_TSUKU", "ATK_SHATTER_ILLUSION", "ATK_CHIGASUMI_SHIELD", "ATK_BENIHIME_RECONSTRUCT":
			return "lightning_thrust"
		"ATK_CLONES":
			return "clone_assault"
		"ATK_RASENGAN", "ATK_RASENSHUR":
			return "rasengan_charge"
		"ATK_CLIMA_BOLT", "ATK_ZEUS_TEMP", "ATK_INDRA_ARROW", "ATK_METEOR_DROP", "ATK_SPIRIT_BOMB", "ATK_SAND_COFFIN", "ATK_AMATERASU", "ATK_KAMUI", "ATK_GAARA_WAVE", "ATK_FRI_SUPERNOVA", "ATK_TRK_HEATDOME", "ATK_KUROHITSUGI", "ATK_FRAGOR", "ATK_MUGETSU", "ATK_REIATSU_CRUSH":
			return "sky_summon"
		"ATK_KAMEHAMEHA", "ATK_GALICK_GUN", "ATK_FINAL_FLASH", "ATK_MASENKO", "ATK_SPEC_BEAM", "ATK_SHANKS_HAKI", "ATK_ITACHI_FIRE", "ATK_GAARA_SPEAR", "ATK_MADARA_FLAME", "ATK_VEG_BIGBANG", "ATK_GOHAN_MASENKO", "ATK_PIC_LIGHTGREN", "ATK_TRK_BUSTER", "ATK_GETSUGA_TENSHO", "ATK_BLACK_GETSUGA", "ATK_GRAN_REY_CERO", "ATK_DESGARRON", "ATK_RAIKOHU":
			return "beam_cannon"
		"ATK_KUNAI", "ATK_DEATH_BEAM", "ATK_BURNING_ATK", "ATK_POWER_BLITZ", "ATK_GURA_QUAKE", "ATK_ITACHI_CROW", "ATK_GAARA_SHUR", "ATK_PIC_HELLZONE", "ATK_FRI_SAUCER", "ATK_A18_ACCEL", "ATK_PANTERA_CLAW", "ATK_CERO_BARRAGE", "ATK_SHIBARI_BENIHIME":
			return "barrage_volley"
		_:
			if fx in ["beam", "galick", "final_flash", "spirit"]:
				return "beam_cannon"
			elif fx == "slash":
				return "iaijutsu_dash"
			elif fx in ["zap", "chidori", "lightning"]:
				return "lightning_thrust"
			elif fx == "gatling":
				return "flurry_rush"
			elif fx == "clones":
				return "clone_assault"
			elif is_aoe:
				return "sky_summon"
			return "z_vanish_combo"

static func _spawn_signature_vfx(host: Node, arena_root: Node3D, audio_mgr: AudioMgr, from_pos: Vector3, to_pos: Vector3, atk: Dictionary, fx: String, col: Color) -> void:
	var aid: String = str(atk.get("id", ""))
	match aid:
		"ATK_GUM_PISTOL":
			CombatVFX.spawn_rubber_punch(host, arena_root, from_pos, to_pos, false, false)
		"ATK_GUM_GATLING":
			for i in range(5):
				var off := Vector3(randf_range(-0.6, 0.6), randf_range(-0.25, 0.5), 0)
				CombatVFX.spawn_rubber_punch(host, arena_root, from_pos, to_pos + off, false, true)
		"ATK_RED_HAWK":
			CombatVFX.spawn_rubber_punch(host, arena_root, from_pos, to_pos, true, true)
		"ATK_BAJRANG":
			CombatVFX.spawn_colossal_fist(host, arena_root, to_pos)
		"ATK_ONI_GIRI":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.22, 0.96, 0.48), true, 3)
		"ATK_3000_WORLDS", "ATK_ASHURA":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.75, 0.25, 1.0), false, 6)
		"ATK_TATSUMAKI":
			CombatVFX.spawn_vortex_column(host, arena_root, to_pos, Color(0.24, 0.94, 0.56), 5.4)
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.24, 0.94, 0.56), false, 4)
		"ATK_SANJI_MOUTON":
			CombatVFX.spawn_impact_burst(host, arena_root, to_pos, Color(1.0, 0.62, 0.16), 1.3)
		"ATK_SANJI_PARTY":
			CombatVFX.spawn_vortex_column(host, arena_root, to_pos, Color(1.0, 0.56, 0.14), 3.6)
		"ATK_DIABLE":
			CombatVFX.spawn_vortex_column(host, arena_root, to_pos, Color(1.0, 0.42, 0.10), 4.4)
		"ATK_IFRIT_BOEUF":
			CombatVFX.spawn_vortex_column(host, arena_root, to_pos, Color(0.32, 0.80, 1.0), 5.4)
			CombatVFX.spawn_impact_burst(host, arena_root, to_pos, Color(0.65, 0.92, 1.0), 1.8)
		"ATK_NAMI_GUST", "ATK_NAMI_CYCLONE":
			CombatVFX.spawn_vortex_column(host, arena_root, to_pos, Color(0.45, 0.88, 1.0), 4.0)
		"ATK_CLIMA_BOLT":
			CombatVFX.spawn_storm_pillar(host, arena_root, to_pos, Color(0.35, 0.88, 1.0), false)
		"ATK_ZEUS_TEMP":
			CombatVFX.spawn_storm_pillar(host, arena_root, to_pos, Color(0.75, 0.94, 1.0), true)
		"ATK_SHANKS_GRYPHON", "ATK_SHANKS_CRIMSON":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.96, 0.18, 0.22), true, 4)
		"ATK_SHANKS_HAKI", "ATK_DIVINE_DEP":
			CombatVFX.spawn_haki_cleave(host, arena_root, from_pos, to_pos)
		"ATK_WB_NAGINATA":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.88, 0.94, 1.0), true, 4)
		"ATK_WB_AIRCRACK", "ATK_WB_HELM", "ATK_GURA_QUAKE":
			CombatVFX.spawn_air_crack_quake(host, arena_root, from_pos, to_pos)
		"ATK_LAW_AMPUTATE":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.30, 0.82, 1.0), true, 3)
		"ATK_LAW_SHAMBLES", "ATK_LAW_INJECTION", "ATK_ROOM_SHAM":
			CombatVFX.spawn_room_dome(host, arena_root, to_pos)
		"ATK_TAIJUTSU", "ATK_METEOR", "ATK_VEG_PRIDE", "ATK_GOHAN_RUSH", "ATK_PIC_MYSTIC", "ATK_FRI_TAIL", "ATK_A18_COMBO":
			CombatVFX.spawn_impact_burst(host, arena_root, to_pos, col, 1.35)
		"ATK_CLONES":
			CombatVFX.spawn_shadow_clones(host, arena_root, from_pos, to_pos, Color(1.0, 0.62, 0.15))
		"ATK_RASENGAN":
			CombatVFX.spawn_rasengan(host, arena_root, from_pos, to_pos, false)
		"ATK_RASENSHUR":
			CombatVFX.spawn_rasengan(host, arena_root, from_pos, to_pos, true)
		"ATK_KUNAI", "ATK_ITACHI_CROW":
			CombatVFX.spawn_projectile_barrage(host, arena_root, from_pos, to_pos, Color(0.82, 0.90, 1.0), 7, true)
		"ATK_CHIDORI":
			CombatVFX.spawn_lightning_strike(host, arena_root, to_pos, Color(0.35, 0.88, 1.0), false)
		"ATK_RAIKIRI":
			CombatVFX.spawn_lightning_strike(host, arena_root, to_pos, Color(0.65, 0.96, 1.0), true)
		"ATK_KAMUI":
			CombatVFX.spawn_kamui_vortex(host, arena_root, to_pos)
		"ATK_KUSANAGI", "ATK_MADARA_GUNBAI", "ATK_MADARA_SUSAN":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.55, 0.35, 1.0), true, 4)
		"ATK_INDRA_ARROW":
			CombatVFX.spawn_indra_arrow(host, arena_root, from_pos, to_pos)
		"ATK_SAKURA_PALM", "ATK_CHERRY_SMASH", "ATK_SAKURA_CRATER", "ATK_SAKURA_BYAKUGO":
			CombatVFX.spawn_cherry_quake(host, arena_root, to_pos)
		"ATK_ITACHI_FIRE", "ATK_MADARA_FLAME":
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(1.0, 0.68, 0.22), Color(0.95, 0.20, 0.08), 0.72)
		"ATK_ITACHI_TSUKU":
			CombatVFX.spawn_kamui_vortex(host, arena_root, to_pos)
			CombatVFX.spawn_black_flames(host, arena_root, to_pos)
		"ATK_AMATERASU":
			CombatVFX.spawn_black_flames(host, arena_root, to_pos)
		"ATK_GAARA_SHUR", "ATK_GAARA_WAVE", "ATK_SAND_COFFIN":
			CombatVFX.spawn_sand_tsunami(host, arena_root, to_pos)
		"ATK_GAARA_SPEAR":
			CombatVFX.spawn_sand_tsunami(host, arena_root, to_pos)
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(0.92, 0.78, 0.48), Color(0.76, 0.56, 0.28), 0.52)
		"ATK_METEOR_DROP":
			CombatVFX.spawn_sky_meteor(host, arena_root, to_pos)
		"ATK_KAIOKEN":
			CombatVFX.spawn_impact_burst(host, arena_root, from_pos, Color(1.0, 0.16, 0.12), 1.4)
			CombatVFX.spawn_impact_burst(host, arena_root, to_pos, Color(1.0, 0.22, 0.14), 1.6)
		"ATK_KAMEHAMEHA", "ATK_MASENKO":
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(0.78, 0.97, 1.0), Color(0.14, 0.54, 1.0), 0.64)
		"ATK_GOHAN_MASENKO", "ATK_TRK_BUSTER", "ATK_TRK_HEATDOME":
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(1.0, 0.96, 0.65), Color(1.0, 0.76, 0.12), 0.66)
		"ATK_GALICK_GUN":
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(0.96, 0.68, 1.0), Color(0.62, 0.16, 0.98), 0.60)
		"ATK_VEG_BIGBANG":
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(0.72, 0.92, 1.0), Color(0.20, 0.55, 1.0), 0.72)
		"ATK_FINAL_FLASH":
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(1.0, 0.98, 0.72), Color(1.0, 0.78, 0.08), 0.80)
		"ATK_SPIRIT_BOMB":
			CombatVFX.spawn_spirit_bomb(host, arena_root, from_pos, to_pos)
		"ATK_PIC_HELLZONE":
			CombatVFX.spawn_projectile_barrage(host, arena_root, from_pos, to_pos, Color(0.98, 0.88, 0.24), 8, false)
		"ATK_PIC_LIGHTGREN":
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(0.78, 1.0, 0.56), Color(0.28, 0.86, 0.34), 0.68)
		"ATK_SPEC_BEAM":
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(1.0, 0.96, 0.55), Color(0.84, 0.26, 0.96), 0.36)
		"ATK_DEATH_BEAM":
			CombatVFX.spawn_projectile_barrage(host, arena_root, from_pos, to_pos, Color(0.95, 0.20, 0.85), 7, true)
		"ATK_FRI_SAUCER":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.95, 0.24, 0.72), true, 4)
		"ATK_FRI_SUPERNOVA":
			CombatVFX.spawn_sky_meteor(host, arena_root, to_pos)
		"ATK_TRK_SHINING":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.72, 0.64, 1.0), true, 4)
		"ATK_BURNING_ATK":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.65, 0.55, 1.0), true, 2)
			CombatVFX.spawn_projectile_barrage(host, arena_root, from_pos, to_pos, Color(1.0, 0.78, 0.20), 5, false)
		"ATK_POWER_BLITZ", "ATK_A18_SADISTIC", "ATK_A18_ACCEL":
			CombatVFX.spawn_projectile_barrage(host, arena_root, from_pos, to_pos, Color(0.24, 0.78, 1.0), 7, false)
		# --- BLEACH SIGNATURE 3D VFX (ICHIGO, AIZEN, GRIMMJOW, URAHARA, KENPACHI) ---
		"ATK_ZANGETSU_CLEAVE", "ATK_BANKAI_FLASH":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.25, 0.72, 1.0), true, 4)
		"ATK_GETSUGA_TENSHO":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.32, 0.82, 1.0), true, 5)
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(0.78, 0.96, 1.0), Color(0.18, 0.62, 1.0), 0.72)
		"ATK_BLACK_GETSUGA", "ATK_MUGETSU":
			CombatVFX.spawn_black_flames(host, arena_root, to_pos)
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.92, 0.12, 0.16), false, 6)
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(0.95, 0.16, 0.20), Color(0.08, 0.04, 0.10), 0.86)
		"ATK_KYOKA_SLASH":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.76, 0.52, 1.0), true, 4)
		"ATK_SHATTER_ILLUSION":
			CombatVFX.spawn_room_dome(host, arena_root, to_pos)
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.84, 0.64, 1.0), false, 5)
		"ATK_KUROHITSUGI":
			CombatVFX.spawn_kamui_vortex(host, arena_root, to_pos)
			CombatVFX.spawn_black_flames(host, arena_root, to_pos)
		"ATK_RAIKOHU", "ATK_FRAGOR":
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(0.96, 0.78, 1.0), Color(0.54, 0.16, 0.96), 0.82)
		"ATK_PANTERA_CLAW", "ATK_GARRA_PANTERA":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.18, 0.82, 1.0), true, 5)
		"ATK_CERO_BARRAGE":
			CombatVFX.spawn_projectile_barrage(host, arena_root, from_pos, to_pos, Color(0.16, 0.74, 1.0), 8, false)
		"ATK_GRAN_REY_CERO", "ATK_DESGARRON":
			CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, Color(0.66, 0.96, 1.0), Color(0.08, 0.48, 0.98), 0.84)
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.18, 0.86, 1.0), false, 5)
		"ATK_NAKE_BENIHIME", "ATK_KAMISORI_BENIHIME":
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(0.94, 0.18, 0.24), true, 4)
		"ATK_CHIGASUMI_SHIELD", "ATK_SHIBARI_BENIHIME", "ATK_BENIHIME_RECONSTRUCT":
			CombatVFX.spawn_room_dome(host, arena_root, to_pos)
			CombatVFX.spawn_impact_burst(host, arena_root, to_pos, Color(0.94, 0.22, 0.28), 1.65)
		"ATK_ZARAKI_CLEAVE", "ATK_KENDO_TWO_HAND", "ATK_NOZARASHI_CLEAVE":
			CombatVFX.spawn_haki_cleave(host, arena_root, from_pos, to_pos)
			CombatVFX.spawn_sword_slash(host, arena_root, to_pos, Color(1.0, 0.84, 0.18), false, 6)
		"ATK_REIATSU_CRUSH", "ATK_BATTLE_FRENZY":
			CombatVFX.spawn_vortex_column(host, arena_root, to_pos, Color(1.0, 0.82, 0.14), 5.6)
			CombatVFX.spawn_air_crack_quake(host, arena_root, from_pos, to_pos)
		_:
			if fx == "beam":
				CombatVFX.spawn_energy_beam(host, arena_root, from_pos, to_pos, col.lightened(0.35), col, 0.54)
			elif fx == "slash":
				CombatVFX.spawn_sword_slash(host, arena_root, to_pos, col, true, 3)
			elif fx in ["zap", "chidori", "lightning"]:
				CombatVFX.spawn_lightning_strike(host, arena_root, to_pos, col, true)
			elif fx == "clones":
				CombatVFX.spawn_shadow_clones(host, arena_root, from_pos, to_pos, col)
			else:
				CombatVFX.spawn_impact_burst(host, arena_root, to_pos, col, 1.2)
	if audio_mgr and aid in ["ATK_RED_HAWK", "ATK_BAJRANG", "ATK_FINAL_FLASH", "ATK_RASENSHUR", "ATK_SPIRIT_BOMB", "ATK_METEOR_DROP", "ATK_DIVINE_DEP", "ATK_GURA_QUAKE", "ATK_IFRIT_BOEUF", "ATK_FRI_SUPERNOVA", "ATK_TRK_HEATDOME", "ATK_BLACK_GETSUGA", "ATK_MUGETSU", "ATK_KUROHITSUGI", "ATK_FRAGOR", "ATK_GRAN_REY_CERO", "ATK_DESGARRON", "ATK_BENIHIME_RECONSTRUCT", "ATK_NOZARASHI_CLEAVE"]:
		audio_mgr.play_sfx("boss_roar", -8.0)

static func _compute_center(targets: Array, fallback: Vector3) -> Vector3:
	if targets.is_empty(): return fallback
	var acc := Vector3.ZERO
	var count := 0
	for t in targets:
		var raw_n = t.get("node", null)
		if is_instance_valid(raw_n) and raw_n is Node3D:
			acc += (raw_n as Node3D).position
			count += 1
	return (acc / float(count)) if count > 0 else fallback
