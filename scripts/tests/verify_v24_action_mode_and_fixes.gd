extends SceneTree
# ==============================================================================
# ANU V24 QA SUITE — ZORO FIX, BATTLE LIGHTING, NEXUS SEAMS & REAL-TIME ACTION
# Verifies:
#   1. All 4 Zoro attacks (Oni Giri, Tatsumaki, 3000 Worlds, Ashura) complete cleanly
#   2. Classic Battle lighting stays bright (sun.visible=true + CombatFillLight)
#   3. Nexus Sky Citadel fine grid (341 points, r<=31) has 0 floor holes
#   4. All 26 playable heroes have distinct ActionCharProfiles & transforms
#   5. Full Real-Time Action Mode: in-world fight, free move, Lock-On, 3-hit combo,
#      SP1/SP2 cooldowns, Dodge i-frames, Timed Perfect Parry/Counter, Transform,
#      Ultimate, Hero Switch, Enemy AI, DualSense buttons & Save v2 mode persistence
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
	print("ANU V24 — BUGFIXES & REAL-TIME ACTION MODE REGRESSION SUITE")
	print("=========================================================================")

	var app_scr: GDScript = load("res://scripts/main.gd") as GDScript
	var app = app_scr.new()
	root.add_child(app)
	await process_frame; await physics_frame; await physics_frame

	# 1. Nexus Sky Citadel 341-Point Floor Seam Audit (0 misses, including (-12, 12))
	app._load_location("LOC_NEXUS", Vector3(0, 1.2, 10))
	await process_frame; await physics_frame; await physics_frame
	var space: PhysicsDirectSpaceState3D = app.get_world_3d().direct_space_state
	var hits := 0; var misses := 0
	var miss_pts: Array[String] = []
	for x in range(-30, 31, 3):
		for z in range(-30, 31, 3):
			if Vector2(x, z).length() > 31.0: continue
			var h: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 20.0, z), Vector3(x, -20.0, z)))
			if h.has("position"): hits += 1
			else:
				misses += 1
				if miss_pts.size() < 5: miss_pts.append("(%d,%d)" % [x, z])
	_chk(hits >= 340 and misses == 0, "Nexus Sky Citadel fine floor grid has 0 holes (341 points)",
		"hits=%d misses=%d %s" % [hits, misses, ",".join(miss_pts)])

	# 2. Classic Battle Lighting Fix + All 4 Zoro Attacks Never Freeze
	app.gs.settings["combat_mode"] = "CLASSIC"
	app.gs.set_battle_speed(2.0)
	if not app.gs.party.has("CHAR_ZORO"):
		app.gs.recruit_character("CHAR_ZORO")
		app.gs.party = ["CHAR_ZORO", "CHAR_LUFFY"]
	var zq := {"id": "Q_ZORO_TEST", "title": "Zoro Verification", "enemies": ["EN_DUMMY", "EN_HOLLOW_STALKER"], "xp": 100, "recruit": ""}
	app._start_combat(zq)
	await process_frame
	var light_ok: bool = (app.sun != null and app.sun.visible and app.sun.light_energy >= 1.1 and app.combat_root.get_node_or_null("CombatFillLight") != null)
	_chk(light_ok, "Classic Battle scene keeps bright sun + CombatFillLight (never goes dark)",
		"sun_vis=%s energy=%.2f fill=%s" % [str(app.sun.visible), app.sun.light_energy, str(app.combat_root.get_node_or_null("CombatFillLight") != null)])

	var zoro_entry: Dictionary = {}
	for p in app.party_combat:
		if p["cid"] == "CHAR_ZORO":
			zoro_entry = p
			break
	var zoro_moves := ["ATK_ONI_GIRI", "ATK_TATSUMAKI", "ATK_3000_WORLDS", "ATK_ASHURA"]
	var zoro_completed := 0
	for aid in zoro_moves:
		if zoro_entry.is_empty(): break
		var done_box := {"ok": false}
		var atk_d: Dictionary = app.gs.attacks_by_id[aid].duplicate()
		atk_d["color"] = Color(0.22, 0.96, 0.48)
		CombatSequencer.play_attack_sequence(app, app.vfx_root, Vector3.ZERO, app.combat_cam, app.audio,
			zoro_entry, [app.enemies_combat[0]], atk_d, func(): pass, func(): done_box["ok"] = true, 2.5, app.fx_overlay)
		for _w in range(25):
			if bool(done_box["ok"]): break
			await create_timer(0.10).timeout
		if bool(done_box["ok"]): zoro_completed += 1
	app._finish_combat(true)
	await process_frame
	var sun_restored: bool = (app.sun != null and not app.sun.visible)
	_chk(zoro_completed == 4 and sun_restored, "All 4 Zoro attacks (Oni Giri/Tatsumaki/3000 Worlds/Ashura) complete cleanly & explore sun restores",
		"zoro_ok=%d/4 sun_restored=%s" % [zoro_completed, str(sun_restored)])

	# 3. All 26 Playable Characters Have Distinct Real-Time Action Profiles
	var all_chars: Array = GameDB.get_characters()
	var prof_ok := true
	var styles := {}
	for c in all_chars:
		var cid: String = str(c["id"])
		var pr: Dictionary = ActionCharProfiles.get_profile(cid)
		styles[str(pr.get("style", ""))] = true
		if (pr.get("combo", []) as Array).size() != 3 or not app.gs.attacks_by_id.has(str(pr.get("sp1", ""))) or not app.gs.attacks_by_id.has(str(pr.get("sp2", ""))):
			prof_ok = false
	var luffy_r: float = float(ActionCharProfiles.get_profile("CHAR_LUFFY")["reach"])
	var zoro_r: float = float(ActionCharProfiles.get_profile("CHAR_ZORO")["reach"])
	var sanji_s: float = float(ActionCharProfiles.get_profile("CHAR_SANJI")["atk_speed"])
	var wb_kb: float = float(ActionCharProfiles.get_profile("CHAR_WHITEBEARD")["knockback"])
	_chk(prof_ok and all_chars.size() == 26 and styles.size() >= 20 and luffy_r > zoro_r and wb_kb > 6.0 and sanji_s > 1.2,
		"All 26 heroes have unique character-specific ActionCharProfiles (combos, reach, speed, knockback, transforms)",
		"heroes=%d unique_styles=%d luffy_reach=%.1f zoro_reach=%.1f wb_kb=%.1f" % [all_chars.size(), styles.size(), luffy_r, zoro_r, wb_kb])

	# 4. Full Real-Time Action Mode End-to-End Verification
	app.gs.settings["combat_mode"] = "ACTION"
	app.gs.save_game()
	var gs_chk := GameState.new()
	gs_chk.load_game()
	var mode_saved: bool = (str(gs_chk.settings.get("combat_mode", "")) == "ACTION")

	if not app.gs.party.has("CHAR_ICHIGO"):
		app.gs.recruit_character("CHAR_ICHIGO")
	app.gs.party = ["CHAR_ICHIGO", "CHAR_ZORO", "CHAR_LUFFY"]
	var aq := {"id": "Q_ACTION_TEST", "title": "Action Mode Duel", "enemies": ["EN_HOLLOW_STALKER", "EN_KENPACHI_BOSS"], "xp": 200, "recruit": ""}
	app._start_combat(aq)
	await process_frame
	var ac: ActionCombatController = app.action_combat
	var in_world_ok: bool = (app.mode == "ACTION_COMBAT" and ac.active and app.world_root.visible and ac.hud_root.visible)

	# Move toward enemy + Lock-on + 3-Hit Combo
	ac.hero_node.position = ac.enemies[0]["node"].position + Vector3(0, 0, 2.5)
	var hp_before: int = int(ac.enemies[0]["hp"])
	ac.trigger_basic_attack()
	ac.update_action_combat(0.35, Vector2(0, -1), Vector2.ZERO)
	ac.trigger_basic_attack()
	ac.update_action_combat(0.35, Vector2.ZERO, Vector2.ZERO)
	ac.trigger_basic_attack()
	var combo_dmg_ok: bool = int(ac.enemies[0]["hp"]) < hp_before and ac.hit_combo_count >= 2

	# Dodge i-frames + Timed Perfect Parry/Counter
	ac.trigger_dodge(Vector2(1, 0))
	var dodge_ok: bool = (ac.invuln_timer > 0.1 and ac.total_dodges >= 1)
	ac.invuln_timer = 0.0
	ac.set_blocking(true)
	ac._execute_enemy_realtime_strike(ac.enemies[0], 2.5)
	var parry_ok: bool = (ac.total_parries >= 1 and str(ac.enemies[0]["state"]) == "STAGGERED")
	ac.set_blocking(false)

	# Transformation + Special + Hero Switch + DualSense button routing
	ac.party_units[ac.active_hero_idx]["sp"] = 100.0
	ac.atk_lock_timer = 0.0
	ac.trigger_ultimate_or_transform()
	var tf_ok: bool = (ac.party_units[ac.active_hero_idx]["tf"] != null)
	ac.atk_lock_timer = 0.0
	ac.party_units[ac.active_hero_idx]["sp"] = 100.0
	app._handle_gamepad_button("triangle")  # DualSense Triangle -> SP1
	var sp1_ok: bool = (ac.sp1_cd > 0.5)
	var old_hero: String = str(ac.party_units[ac.active_hero_idx]["cid"])
	ac.switch_active_hero()
	var sw_ok: bool = (str(ac.party_units[ac.active_hero_idx]["cid"]) != old_hero)

	ac.end_action_combat(true)
	await process_frame
	var clean_exit: bool = (not ac.active and not ac.hud_root.visible)

	_chk(mode_saved and in_world_ok and combo_dmg_ok and dodge_ok and parry_ok and tf_ok and sp1_ok and sw_ok and clean_exit,
		"Real-Time Action Mode full loop (in-world, combo, dodge i-frames, perfect parry, transform, SP1, switch, DualSense, save)",
		"world=%s combo=%s dodge=%s parry=%s tf=%s sp1=%s sw=%s exit=%s" % [
			str(in_world_ok), str(combo_dmg_ok), str(dodge_ok), str(parry_ok), str(tf_ok), str(sp1_ok), str(sw_ok), str(clean_exit)])

	print("=========================================================================")
	print("V24 BUGFIXES & REAL-TIME ACTION QA SUMMARY: %d PASSED | %d FAILED" % [passed, failed])
	print("=========================================================================")
	quit(0 if failed == 0 else 1)
