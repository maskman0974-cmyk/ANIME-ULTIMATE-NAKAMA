extends SceneTree
# ==============================================================================
# ANU V25 QA SUITE — LUFFY GUM-GUM, ZORO SANTORYU, FINISHERS & HARD ENEMY AI
# Verifies:
#   1. Luffy 4-hit Gum-Gum elastic basic combo (reach >= 7.4, rubber_* VFX)
#   2. Zoro Three Sword Style (visible SantoryuBlades + 4 santoryu_* slashes)
#   3. All 26 heroes have character-specific VFX tags & valid sp1/sp2/ult moves
#   4. Uninterruptible Finishing Move (multi-enemy survivor return + final KO finish)
#   5. Level-scaled Boss & Multi-Enemy Aggressive AI (attacks, specials, P2 & P3)
#   6. Classic Mode intact (Zoro SantoryuBlades, scaled HP, bright lighting)
# ==============================================================================

var passed: int = 0
var failed: int = 0

func _chk(cond: bool, label: String, detail: String = "") -> void:
	if cond:
		passed += 1
		print("  [PASS] ", label, (" — " + detail if detail != "" else ""))
	else:
		failed += 1
		print("  [FAIL] ", label, (" — " + detail if detail != "" else ""))

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	print("=========================================================================")
	print("ANU V25 — CHARACTER COMBAT, FINISHERS & AGGRESSIVE AI REGRESSION SUITE")
	print("=========================================================================")

	var app_scr: GDScript = load("res://scripts/main.gd") as GDScript
	var app = app_scr.new()
	root.add_child(app)
	await process_frame; await physics_frame; await physics_frame

	app._load_location("LOC_NEXUS", Vector3(0, 1.2, 10))
	await process_frame; await physics_frame
	if not app.gs.party.has("CHAR_ZORO"):
		app.gs.recruit_character("CHAR_ZORO")
	app.gs.party = ["CHAR_LUFFY", "CHAR_ZORO", "CHAR_NARUTO"]
	app.gs.settings["combat_mode"] = "ACTION"
	var ac: ActionCombatController = app.action_combat

	# 1. Luffy 4-hit Gum-Gum Elastic Basic Combo
	var q_luffy := {"id": "Q_V25_LUFFY", "title": "Luffy Gum-Gum Test", "enemies": ["EN_ARLONG", "EN_MARINE"], "xp": 150, "recruit": ""}
	app._start_combat(q_luffy)
	await process_frame
	var luffy_vfx: Array[String] = []
	ac.enemies[0]["node"].position = ac.hero_node.position + Vector3(0, 0, -5.8) # Mid-long range!
	ac.enemies[1]["node"].position = ac.hero_node.position + Vector3(3.0, 0, -5.8)
	var e0_hp_start: int = int(ac.enemies[0]["hp"])
	for _s in range(4):
		ac.atk_lock_timer = 0.0
		ac.trigger_basic_attack()
		luffy_vfx.append(ac.last_basic_vfx)
	var luffy_ok: bool = (luffy_vfx == ["rubber_punch", "rubber_whip", "rubber_gatling", "rubber_bazooka"] and int(ac.enemies[0]["hp"]) < e0_hp_start)
	_chk(luffy_ok, "Luffy 4-hit Gum-Gum elastic combo hits at long range (5.8m) with rubber VFX",
		"vfx=%s hp=%d->%d" % [",".join(luffy_vfx), e0_hp_start, int(ac.enemies[0]["hp"])])

	# 2. Zoro Three Sword Style (SantoryuBlades + 4-hit directional slashes)
	ac.switch_active_hero() # Switches to CHAR_ZORO
	await process_frame
	var has_3blades: bool = (ac.hero_node != null and ac.hero_node.get_node_or_null("SantoryuBlades") != null)
	var zoro_vfx: Array[String] = []
	ac.enemies[0]["node"].position = ac.hero_node.position + Vector3(0, 0, -3.5)
	var z_hp_before: int = int(ac.enemies[0]["hp"])
	for _s in range(4):
		ac.atk_lock_timer = 0.0
		ac.trigger_basic_attack()
		zoro_vfx.append(ac.last_basic_vfx)
	var zoro_ok: bool = (has_3blades and zoro_vfx == ["santoryu_h", "santoryu_diag", "santoryu_wave", "santoryu_spin"] and int(ac.enemies[0]["hp"]) < z_hp_before)
	_chk(zoro_ok, "Zoro Three Sword Style attaches visible 3-katana blades & fires 4 directional Santoryu slashes",
		"blades=%s vfx=%s" % [str(has_3blades), ",".join(zoro_vfx)])

	# 3. All 26 Heroes Character-Specific VFX & Valid Moves Audit
	var all_ids := ActionCharProfiles.get_all_ids()
	var valid_26 := 0
	for cid in all_ids:
		var p := ActionCharProfiles.get_profile(str(cid))
		var steps: Array = p.get("combo", [])
		var all_vfx := steps.size() >= 3
		for st in steps:
			if str(st.get("vfx", "")) == "": all_vfx = false
		var moves_ok: bool = app.gs.attacks_by_id.has(str(p.get("sp1", ""))) and app.gs.attacks_by_id.has(str(p.get("sp2", ""))) and app.gs.attacks_by_id.has(str(p.get("ult", "")))
		if all_vfx and moves_ok:
			valid_26 += 1
	_chk(valid_26 == 26, "All 26 playable heroes have character-specific combo VFX and valid SP1/SP2/ULT moves",
		"valid=%d/26" % valid_26)

	# 4. Uninterruptible Finishing Move (Execution Finisher + K.O. Showcase + Clean Recovery/Victory)
	ac.enemies[0]["hp"] = 80 # Low-HP target for Execution Finisher KO!
	ac.enemies[1]["hp"] = 5000 # Keep 2nd enemy alive first to verify return to normal combat
	ac.party_units[ac.active_hero_idx]["sp"] = 100.0
	ac.ult_cd = 0.0
	ac.atk_lock_timer = 0.0
	ac.trigger_ultimate_or_transform()
	var started_fin: bool = ac.finisher_active
	# Simulate full 1.4s finisher playback
	var stayed_active_mid := false
	for step_i in range(30):
		ac.update_action_combat(0.05, Vector2.ZERO, Vector2.ZERO)
		if step_i == 10 and ac.finisher_active:
			stayed_active_mid = true
	var returned_to_combat: bool = (ac.active and not ac.finisher_active and ac.finisher_completed_count >= 1 and ac.locked_enemy_idx == 1)

	# Now test Finishing Move on the LAST remaining enemy -> must NOT vanish on frame 0, then cleanly win!
	ac.enemies[1]["hp"] = 10
	ac.party_units[ac.active_hero_idx]["sp"] = 100.0
	ac.ult_cd = 0.0
	ac.trigger_ultimate_or_transform()
	var final_fin_started: bool = ac.finisher_active
	ac.update_action_combat(0.35, Vector2.ZERO, Vector2.ZERO) # Stage 1 impact kills last enemy
	var held_through_ko: bool = (ac.active and ac.finisher_active) # MUST NOT exit on frame 0!
	for _k in range(25):
		if ac.active:
			ac.update_action_combat(0.05, Vector2.ZERO, Vector2.ZERO)
	var clean_victory_after_fin: bool = (not ac.active and app.mode == "EXPLORE" and ac.finisher_completed_count >= 2)
	_chk(started_fin and stayed_active_mid and returned_to_combat and final_fin_started and held_through_ko and clean_victory_after_fin,
		"Finishing moves never vanish, survive enemy KO mid-attack, and cleanly recover or win",
		"mid_ok=%s ret=%s ko_hold=%s win=%s completed=%d" % [str(stayed_active_mid), str(returned_to_combat), str(held_through_ko), str(clean_victory_after_fin), ac.finisher_completed_count])

	# 5. Harder Level-Scaled Boss & Multi-Enemy Aggressive AI (Phase 2 + Phase 3 + Active Attacks)
	var q_boss := {"id": "Q_V25_BOSS", "title": "Boss Challenge", "enemies": ["EN_FRIEZA", "EN_MARINE", "EN_SAND_ROGUE"], "xp": 300, "recruit": ""}
	app._start_combat(q_boss)
	await process_frame
	var base_boss_hp: int = int(app.gs.enemies_by_id["EN_FRIEZA"]["hp"])
	var scaled_boss_hp: int = int(ac.enemies[0]["max_hp"])
	var hp_scaled_ok: bool = (scaled_boss_hp >= int(float(base_boss_hp) * 3.5))
	# Make hero invulnerable during AI stress tick so we observe multiple aggressive enemy attacks
	for _t in range(120): # 6.0 seconds of active multi-enemy combat
		ac.invuln_timer = 0.5
		ac.update_action_combat(0.05, Vector2(0.4, 0.0), Vector2.ZERO)
	var ai_active_ok: bool = (ac.enemy_attack_events >= 3)
	# Drive Boss into Phase 2 (<=55%) and Phase 3 (<=25%)
	ac.enemies[0]["node"].position = ac.hero_node.position + Vector3(0, 0, -2.5)
	ac.enemies[0]["hp"] = int(float(scaled_boss_hp) * 0.56)
	ac._apply_hero_aoe_hit(6.0, 1.5, 1.0, "punch", "Phase Trigger", false, false)
	var hit_p2: bool = (int(ac.enemies[0]["phase"]) >= 2)
	ac.enemies[0]["hp"] = int(float(scaled_boss_hp) * 0.26)
	ac._apply_hero_aoe_hit(6.0, 1.5, 1.0, "punch", "Phase 3 Trigger", false, false)
	var hit_p3: bool = (int(ac.enemies[0]["phase"]) >= 3)
	ac.end_action_combat(false)
	_chk(hp_scaled_ok and ai_active_ok and hit_p2 and hit_p3,
		"Boss & multi-enemy AI scales HP heavily, attacks aggressively, and triggers Phase 2 & Phase 3",
		"boss_hp=%d(base %d) atk_events=%d spec=%d p2=%s p3=%s" % [scaled_boss_hp, base_boss_hp, ac.enemy_attack_events, ac.enemy_special_events, str(hit_p2), str(hit_p3)])

	# 6. Classic Mode Intact (Zoro SantoryuBlades, Scaled Enemy HP, Bright Lighting)
	app.gs.settings["combat_mode"] = "CLASSIC"
	app._start_combat({"id": "Q_V25_CLASSIC", "title": "Classic Check", "enemies": ["EN_ARLONG"], "xp": 100, "recruit": ""})
	await process_frame
	var zoro_classic_blades := false
	for p_c in app.party_combat:
		if p_c["cid"] == "CHAR_ZORO" and is_instance_valid(p_c["node"]):
			zoro_classic_blades = (p_c["node"].get_node_or_null("SantoryuBlades") != null)
	var classic_scaled := int(app.enemies_combat[0]["max_hp"]) > int(app.gs.enemies_by_id["EN_ARLONG"]["hp"])
	var classic_bright: bool = (app.sun != null and app.sun.visible and app.combat_root.get_node_or_null("CombatFillLight") != null)
	app._finish_combat(false)
	_chk(zoro_classic_blades and classic_scaled and classic_bright,
		"Classic Mode stays 100% intact with Zoro Santoryu blades, scaled enemy HP, and bright lighting",
		"zoro_blades=%s scaled=%s bright=%s" % [str(zoro_classic_blades), str(classic_scaled), str(classic_bright)])

	print("=========================================================================")
	print("V25 COMBAT, FINISHERS & AI QA SUMMARY: %d PASSED | %d FAILED" % [passed, failed])
	print("=========================================================================")
	quit(0 if failed == 0 else 1)
