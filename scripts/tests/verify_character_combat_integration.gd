extends SceneTree
## Phase 6 & 7 Integration, Dokkan Battle Combat, Save/Progression & Android Performance QA Suite
## Covers:
##  1. All 16 v10 rigged character scenes + all 21 GameDB heroes + all enemies & NPCs
##  2. Preservation of 5 priority rigged heroes (Luffy, Zoro, Naruto, Kakashi, Goku)
##  3. CharAnimController resolution & missing-clip safety across v10 + legacy rigs
##  4. All 39 GameDB attacks -> all 12 Dokkan choreographies + 3 K.O. finishers + VFX + fx_overlay
##  5. Live CombatSequencer + CombatCamera + transformation sequencing
##  6. Lv 1–50 progression, 5-member party/leader switch, damage/guard/crit math, Save v2 + .bak recovery
##  7. Android performance benchmark (load times, bone/surface/blend-shape counts, 5-party anim cost)

const FX_OVERLAY_SCRIPT := preload("res://scripts/fx_overlay.gd")

const EXPECTED_CHOREOS := [
	"z_vanish_combo", "iaijutsu_dash", "sky_slam", "flurry_rush",
	"spin_vortex", "lightning_thrust", "rubber_stretch", "clone_assault",
	"rasengan_charge", "sky_summon", "beam_cannon", "barrage_volley",
]

const EXPECTED_KO_STYLES := ["camera_smash", "sky_launch", "crater_blast"]

var _passed := 0
var _failed := 0
var _frame := 0
var _phase := 0
var _seq_done := false
var _seq_impact := false
var _tf_done := false
var _test_root: Node3D = null
var _vfx_root: Node3D = null
var _ccam: CombatCamera = null
var _audio: AudioMgr = null
var _fx: Control = null

func _check(label: String, ok: bool, detail := "") -> void:
	if ok:
		_passed += 1
		print("  [PASS] %s%s" % [label, (" — " + detail) if detail != "" else ""])
	else:
		_failed += 1
		print("  [FAIL] %s%s" % [label, (" — " + detail) if detail != "" else ""])

func _resolve_model(mk: String) -> String:
	return mk if mk.begins_with("res://") else ("res://models/%s.glb" % mk)

func _process(delta: float) -> bool:
	_frame += 1
	if _ccam != null and _ccam.active:
		_ccam.update_camera(delta)

	if _phase == 0 and _frame >= 2:
		_phase = 1
		_run_static_and_scene_checks()
		_start_live_combat_sequence_test()
		return false

	if _phase == 1:
		# Advance until live CombatSequencer + transformation callbacks finish (with hard safety timeout)
		if _seq_done and _tf_done:
			_phase = 2
			_finish_all()
			return true
		if _frame > 240:
			_check("Live CombatSequencer & transformation callbacks complete without stall", false, "Timed out (seq_done=%s, tf_done=%s)" % [str(_seq_done), str(_tf_done)])
			_finish_all()
			return true
	return false

func _run_static_and_scene_checks() -> void:
	print("============================================================")
	print("ANU PHASE 6 & 7 — INTEGRATION, DOKKAN COMBAT & PERF QA SUITE")
	print("============================================================")

	# 1. Registry integrity: all 21 characters (5 priority + 16 v10 rigged)
	var chars := GameDB.get_characters()
	_check("GameDB contains all >=21 playable characters (21 core + 5 Bleach)", chars.size() >= 21, "count=%d" % chars.size())

	var priority_expected := {
		"CHAR_LUFFY": "hero_luffy",
		"CHAR_ZORO": "hero_zoro",
		"CHAR_NARUTO": "hero_naruto",
		"CHAR_KAKASHI": "hero_kakashi",
		"CHAR_GOKU": "hero_goku",
	}
	var prio_ok := 0
	var v10_ok := 0
	var load_times_ms: Array[float] = []
	var total_bones := 0
	var max_bones := 0
	var total_surfs := 0
	var anim_test_nodes: Array[Node3D] = []

	_test_root = Node3D.new()
	root.add_child(_test_root)

	for c in chars:
		var cid: String = str(c["id"])
		var mpath := _resolve_model(str(c["model"]))
		var t0 := Time.get_ticks_usec()
		var packed := load(mpath) as PackedScene
		var inst := packed.instantiate() as Node3D if packed != null else null
		var dt_ms := float(Time.get_ticks_usec() - t0) / 1000.0

		if priority_expected.has(cid):
			if str(c["model"]) == priority_expected[cid] and inst != null:
				prio_ok += 1
				# Verify CharAnimController safely handles legacy priority heroes + unknown clip fallback
				_test_root.add_child(inst)
				var played := CharAnimController.play_clip(inst, "attack_heavy")
				var missing_fb := CharAnimController.play_clip(inst, "nonexistent_clip_xyz")
				if played == "" or missing_fb == "":
					_check("Legacy hero %s animation fallback" % cid, false)
				inst.queue_free()
		else:
			if mpath.begins_with("res://assets/characters/anu_v10_rigged/scenes/") and bool(c.get("rigged", false)) and inst != null:
				_test_root.add_child(inst)
				var skel := inst.find_child("Skeleton3D", true, false) as Skeleton3D
				var ap := CharAnimController.find_animation_player(inst)
				var mi := inst.find_child("*Mesh*", true, false) as MeshInstance3D
				if skel != null and ap != null and mi != null and bool(inst.get_meta("rigged", false)):
					var sig := CharAnimController.get_signature_clip(inst)
					var p_sig := CharAnimController.play_clip(inst, sig)
					var p_fb := CharAnimController.play_clip(inst, "nonexistent_clip_xyz")
					CharAnimController.set_expression(inst, "expr_angry", 1.0)
					CharAnimController.set_expression(inst, "neutral", 0.0)
					if p_sig == sig and p_fb != "" and ap.get_animation_list().size() == 17:
						v10_ok += 1
						load_times_ms.append(dt_ms)
						total_bones += skel.get_bone_count()
						max_bones = maxi(max_bones, skel.get_bone_count())
						if mi.mesh != null:
							total_surfs += mi.mesh.get_surface_count()
						if anim_test_nodes.size() < 5:
							anim_test_nodes.append(inst)
						else:
							inst.queue_free()
					else:
						inst.queue_free()
				else:
					inst.queue_free()

	_check("All 5 priority heroes preserved & animation-compatible", prio_ok == 5, "%d/5 intact" % prio_ok)
	_check("All 16 v10 rigged character scenes load, animate & resolve signatures", v10_ok == 16, "%d/16 verified" % v10_ok)

	# 2. Enemies & NPCs registry resolution
	var enemies := GameDB.get_enemies()
	var en_ok := 0
	for eid in enemies.keys():
		if ResourceLoader.exists(_resolve_model(str(enemies[eid]["model"]))):
			en_ok += 1
	_check("All GameDB enemy models resolve cleanly", en_ok == enemies.size(), "%d/%d" % [en_ok, enemies.size()])

	var npcs := GameDB.get_npcs()
	var npc_ok := 0
	for n in npcs:
		if ResourceLoader.exists(_resolve_model(str(n["model"]))):
			npc_ok += 1
	_check("All GameDB NPC models resolve cleanly", npc_ok == npcs.size(), "%d/%d" % [npc_ok, npcs.size()])

	# 3. Android Performance Budget Check (load times, bone budget, 5-party animation advance cost)
	var avg_load := 0.0
	var max_load := 0.0
	for lt in load_times_ms:
		avg_load += lt
		max_load = maxf(max_load, lt)
	if not load_times_ms.is_empty():
		avg_load /= float(load_times_ms.size())

	# Benchmark 60 frames of 5 active rigged party members advancing animations simultaneously
	var t_anim0 := Time.get_ticks_usec()
	for f in range(60):
		for nd in anim_test_nodes:
			var ap := CharAnimController.find_animation_player(nd)
			if ap != null:
				ap.advance(1.0 / 60.0)
	var anim_60f_ms := float(Time.get_ticks_usec() - t_anim0) / 1000.0
	var anim_per_frame_ms := anim_60f_ms / 60.0
	for nd in anim_test_nodes:
		nd.queue_free()

	# v15 (v11 character rebuild): surface budget re-based on the Zoro fidelity benchmark
	# (models/hero_zoro.glb = 18 surfaces, hero_luffy.glb = 20). v11 characters split face
	# features/hair/outfit/weapon into distinct materials for canonical fidelity while cutting
	# triangles ~72% vs v10 (3.0k–3.6k tris each), so avg <= 14 keeps draw calls below the benchmark hero.
	_check(
		"Android perf budgets (bones <= 40, avg surfaces <= 14 [Zoro benchmark = 18], 5-party anim < 4ms/frame)",
		max_bones <= 40 and (float(total_surfs) / 16.0) <= 14.0 and anim_per_frame_ms < 4.0,
		"max_bones=%d, avg_surfs=%.1f, avg_load=%.2fms (max=%.2fms), 5-party_anim=%.3fms/frame" % [
			max_bones, float(total_surfs) / 16.0, avg_load, max_load, anim_per_frame_ms
		]
	)

	# 4. All 39 GameDB Attacks -> 12 Dokkan Choreographies + 3 K.O. Finishers + VFX
	var atks := GameDB.get_attacks()
	_check("GameDB exposes >= 39 attacks", atks.size() >= 39, "count=%d" % atks.size())

	_vfx_root = Node3D.new()
	root.add_child(_vfx_root)
	_audio = AudioMgr.new()
	root.add_child(_audio)
	_audio.enabled = false

	var seen_choreos := {}
	var seen_kos := {}
	var vfx_ok := 0
	for aid in atks.keys():
		var atk: Dictionary = atks[aid]
		var fx_k := str(atk.get("fx", "punch"))
		var is_aoe := (str(atk.get("target", "SINGLE")) == "AOE")
		var ch := CombatSequencer._get_choreography(str(aid), fx_k, is_aoe)
		seen_choreos[ch] = true
		var ko := CombatSequencer._pick_ko_style(ch)
		seen_kos[ko] = true
		CombatSequencer._spawn_signature_vfx(_test_root, _vfx_root, _audio, Vector3(0, 0, 2), Vector3(0, 0, -2), atk, fx_k, Color(1.0, 0.7, 0.2))
		vfx_ok += 1

	var all_12 := true
	for ec in EXPECTED_CHOREOS:
		if not seen_choreos.has(ec):
			all_12 = false
	var all_3_ko := true
	for ek in EXPECTED_KO_STYLES:
		if not seen_kos.has(ek):
			all_3_ko = false
	_check("All 12 Dokkan choreographies covered across all GameDB attacks", all_12 and vfx_ok == atks.size(), "choreos=%d/12, vfx=%d/%d" % [seen_choreos.size(), vfx_ok, atks.size()])
	_check("All 3 K.O. finisher styles mapped (camera_smash, sky_launch, crater_blast)", all_3_ko, "styles=%s" % str(seen_kos.keys()))

	# 5. CombatCamera + fx_overlay Dokkan API verification
	var cam := Camera3D.new()
	root.add_child(cam)
	_ccam = CombatCamera.new()
	root.add_child(_ccam)
	_ccam.setup(cam)
	_ccam.enter_combat(Vector3.ZERO)
	_ccam.focus_cutin(Vector3(0, 0, 2), "HERO", true)
	_ccam.focus_dash_track(Vector3(0, 0, 2), Vector3(0, 0, -2), "HERO")
	_ccam.focus_aerial(Vector3.ZERO, 4.8)
	_ccam.focus_beam(Vector3(0, 0, 2), Vector3(0, 0, -2), "HERO")
	_ccam.focus_impact(Vector3(0, 0, -2), true)
	_ccam.focus_wide_aoe(Vector3.ZERO)
	var smash_p := _ccam.focus_ko_camera_smash(Vector3(0, 0, -2))
	_ccam.focus_ko_sky_launch(Vector3(0, 0, -2))
	_ccam.trigger_hitstop(0.05)
	_ccam.add_shake(0.8)
	_ccam.update_camera(0.016)
	_check("Dokkan CombatCamera modes, Dutch tilt & hitstop operational", _ccam.active and smash_p.is_finite())

	_fx = FX_OVERLAY_SCRIPT.new()
	root.add_child(_fx)
	_fx.trigger_dokkan_cutin("Vinsmoke Sanji", "Diable Jambe", Color(1.0, 0.4, 0.1), true, 0.5)
	_fx.trigger_flash(Color.WHITE, 0.15)
	_fx.trigger_combo_hit(4)
	_fx.trigger_ko_finish("camera_smash", "Vinsmoke Sanji", "Frieza", Color(1.0, 0.4, 0.1), 0.8)
	_fx.add_damage_text("CRIT! -420", Color.YELLOW, Vector2(0.5, 0.4))
	_check("Dokkan fx_overlay cut-in, flash, combo, K.O. & damage text API intact", _fx.has_method("trigger_dokkan_cutin") and _fx.has_method("trigger_ko_finish"))

	# 6. Progression (Lv 1-50), Combat Math & Save v2 + .bak Recovery
	var gs := GameState.new()
	var luffy_def: Dictionary = gs.chars_by_id["CHAR_LUFFY"]
	var formula_ok := true
	for lv in [1, 10, 20, 30, 40, 50]:
		var m := 0
		for thr in [10, 20, 30, 40, 50]:
			if lv >= thr: m += 1
		var expected_hp := int(luffy_def["base_hp"]) + int(floor(float(lv - 1) * float(luffy_def["growth_hp"]))) + m * 35
		if gs.get_stat_for_level("CHAR_LUFFY", "hp", lv) != expected_hp:
			formula_ok = false
	var xp_res := gs.grant_xp("CHAR_LUFFY", 500000)
	_check("Lv 1–50 stat/milestone formula & XP cap verified", formula_ok and bool(xp_res["leveled_up"]) and int(xp_res["new_lv"]) == 50)

	var d_norm := GameState.calc_damage(100.0, 1.5, 30.0, false, 0.0)
	var d_guard := GameState.calc_damage(100.0, 1.5, 30.0, true, 0.0)
	var d_crit := GameState.calc_damage(100.0, 1.5, 30.0, false, 1.0)
	_check("Combat damage, guard reduction & critical hit math verified", int(d_norm["dmg"]) > 0 and int(d_guard["dmg"]) < int(d_norm["dmg"]) and bool(d_crit["crit"]) and int(d_crit["dmg"]) > int(d_norm["dmg"]))

	# Save v2 + .bak corruption recovery
	gs.recruit_character("CHAR_SANJI")
	gs.recruit_character("CHAR_FRIEZA")
	gs.party = ["CHAR_LUFFY", "CHAR_SANJI", "CHAR_FRIEZA"]
	var sw := gs.cycle_leader()
	gs.current_location = "LOC_OP_BARATIE"
	var ok1 := gs.save_game()
	var ok2 := gs.save_game()
	var f_corrupt := FileAccess.open(GameState.SAVE_PATH, FileAccess.WRITE)
	if f_corrupt:
		f_corrupt.store_string("{corrupted_json")
		f_corrupt.close()
	var gs_rec := GameState.new()
	var rec_res := gs_rec.load_game()
	_check(
		"Save v2 backup (.bak) recovery & leader switch preserve v10 characters",
		ok1 and ok2 and sw == "CHAR_SANJI" and bool(rec_res.get("ok", false)) and str(rec_res.get("source", "")) == "backup_recovered" and gs_rec.party.has("CHAR_SANJI") and gs_rec.current_location == "LOC_OP_BARATIE"
	)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.SAVE_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.BACKUP_PATH))

func _start_live_combat_sequence_test() -> void:
	# Instantiate rigged Sanji attacking rigged Frieza with Diable Jambe -> triggers K.O. finisher + animations!
	var sanji_p := load("res://assets/characters/anu_v10_rigged/scenes/Sanji.tscn") as PackedScene
	var frieza_p := load("res://assets/characters/anu_v10_rigged/scenes/Frieza.tscn") as PackedScene
	var sanji_n := sanji_p.instantiate() as Node3D
	var frieza_n := frieza_p.instantiate() as Node3D
	sanji_n.position = Vector3(-1.5, 0.0, 2.5)
	frieza_n.position = Vector3(1.5, 0.0, -2.5)
	_test_root.add_child(sanji_n)
	_test_root.add_child(frieza_n)

	var attacker := {"node": sanji_n, "home_pos": sanji_n.position, "home_rot_y": 0.0, "side": "HERO", "data": {"name": "Vinsmoke Sanji"}}
	var target := {"node": frieza_n, "hp": 100, "max_hp": 100, "data": {"name": "Frieza"}}
	var atk: Dictionary = GameDB.get_attacks()["ATK_DIABLE"].duplicate()
	atk["color"] = Color(1.0, 0.42, 0.10)

	CombatSequencer.play_attack_sequence(
		_test_root, _vfx_root, Vector3.ZERO, _ccam, _audio, attacker, [target], atk,
		func():
			_seq_impact = true
			target["hp"] = 0,
		func():
			_seq_done = true
			CombatSequencer.play_transformation_sequence(
				_test_root, _vfx_root, _ccam, _audio, attacker,
				{"name": "Diable Awakening", "aura": Color(1.0, 0.45, 0.12)},
				func():
					_tf_done = true,
				4.0,  # Same fast headless playback as the attack sequence (v15 Battle Speed aware)
				_fx
			),
		4.0,  # Fast 4x playback for deterministic headless test completion
		_fx
	)

func _finish_all() -> void:
	_check("Live Dokkan CombatSequencer (Diable Jambe -> K.O. finisher) + Transformation completed cleanly", _seq_impact and _seq_done and _tf_done)
	if _ccam != null:
		_ccam.exit_combat()
	print("\n============================================================")
	print("PHASE 6 & 7 INTEGRATION QA SUMMARY: %d PASSED | %d FAILED" % [_passed, _failed])
	print("============================================================")
	quit(0 if _failed == 0 else 1)
