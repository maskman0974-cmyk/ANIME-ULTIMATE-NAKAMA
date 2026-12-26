# ANU Session Handoff

Update this file at the end of every milestone or session. Next sessions should read this first instead of rescanning the repository.

---

## Current State
- **Last Updated**: 2026-12-26
- **Primary Branch**: `dev/anu-main` (protected checkpoints: `checkpoint/pre-character-production-v14` @ `845b5df`, `checkpoint/pre-gameplay-repair-vc16` @ `af1666d`)
- **Active Feature Branch**: `feat/gameplay-repair-cinematic-battle` (PR targeting `dev/anu-main`, not auto-merged)
- **Engine**: Godot `4.3.stable.official.77dcf97d8` (`GL Compatibility`), Blender `4.0.2` installed in cloud VM
- **App Version (`export_presets.cfg`)**: `versionName = 11.0.0-v15-gameplay-cinematic`, `versionCode = 17`, `com.anu.game`

## Completed Work (Multi-Agent Handover Summary)

### Completed by Previous Gemini Agent (Preserved & Independently Re-Verified)
1. **Phase 1 — Critical Gameplay Bug Fixes & 23-Map Audit**:
   - Fixed New Game initial spawn freeze (`_start_new_game`, `_close_all_modals`, `_reset_input_state`, `_resolve_safe_spawn`, `_snap_explore_camera` in `scripts/main.gd`).
   - Fixed permanent movement lock after collecting items (untyped `is_instance_valid` guard in `world_anim_items` loop, `MOUSE_FILTER_IGNORE` on banner HUD, modal touch-release unlock).
   - Fixed Konoha stair traversal (`_probe_ground` & `_can_step_to` rewrite with `0.95m` step tolerance and elevated horizontal wall ray).
   - Fixed Baratie sea spawn & ship boarding (`tools/fix_v7_world_navigation.gd` → added `BaratieBoardingAccess` pier/gangplank/deck bridge, dry `PlayerSpawn`, rebaked NavMesh to 181 polygons, raised `water_y=0.05`, relocated pier portals) plus Foosha spawn & interactable coordinates across `GameDB`.
   - Authored `scripts/tests/verify_gameplay_fixes.gd` (13 checks).
2. **Phase 2 — Character Visual Fidelity Upgrade (v11)**:
   - Built `tools/build_anime_characters_v11.py` (`--paint-only` + Blender sculpt/rig/animate) using `models/hero_zoro.glb` as benchmark; rebuilt all 16 characters in `assets/characters/anu_v10_rigged/` (`2,860–3,396` tris, `31–38` bones, `9` blend shapes, `17` clips, painted canonical face/outfit PNGs, Nami's Clima-Tact, Piccolo's antennae) while keeping `assets/characters/anu_v9/` untouched.
3. **Phase 3 (Partial) — Cinematic Battle Foundations**:
   - Added Battle Speed API (`0.75x` Slow default, `1.0x`, `1.25x`, `1.5x`) in `scripts/core/game_state.gd`.
   - Created `scripts/combat/combat_cinematic.gd` (9-tier profile system) and upgraded `scripts/combat/combat_camera.gd` & `scripts/fx_overlay.gd` (manga cut-in banners, clip avoidance, aspect FOV, speed scale).

### Completed by Handover Agent
1. **Phase 3 (Completion) — Full Combat Synchronization & Settings UI**:
   - Wired Battle Speed scaling (`_tw(host)` / `set_speed_scale`) into `scripts/combat/combat_vfx.gd`, `scripts/combat/combat_sequencer.gd` (freed-node guards, tiered intro cameras, basic-attack cut skipping, anticipation/impact holds, enemy reaction shot, transformation manga cut-in), and `scripts/main.gd` (4-button Battle Speed selector in Settings, synchronized combat start/turns/transform/end).
   - Tightened `CombatCinematic.classify_tier()` `ULTIMATE` threshold (`power >= 2.70` or `sp >= 50`) for better pacing and 8 active attack tiers.
   - Fixed `CombatCamera` off-tree guards, exit FOV restoration (`60.0°`), speed clamp upper bound (`4.0` for deterministic fast headless tests), transformation test 4x speed alignment, and re-based the v11 surface budget check (`<= 14`, below Zoro's `18`).
2. **Phases 4–6 — QA, Documentation, PR & Android Debug APK (`vc17`)**:
   - Added `scripts/tests/verify_cinematic_battle_and_speed.gd` (13 checks) and registered `gameplay` & `cinematic` suites in `tools/run_tests.sh` (6 suites total).
   - Inspected all 4 Blender final visual sheets (`final_sheet_1_op1.png` .. `final_sheet_4_dbz2.png`).
   - Authored `docs/GAMEPLAY_BUGFIX_REPORT.md`, `docs/CHARACTER_VISUAL_QUALITY_REPORT.md`, `docs/CINEMATIC_BATTLE_DESIGN.md`; updated `docs/MASTER_CONTEXT.md`, `docs/BACKLOG.md`, `README.md`, `export_presets.cfg` (`vc17`), and this handoff.
   - Executed full 6-suite regression gate (`./tools/run_tests.sh all`), pushed branch, opened PR against `dev/anu-main`, and built/verified/uploaded debug APK `vc17` (+ stored `.zip`) privately to Google Drive `ANU_Builds`.

## Changed Files (Key Paths)
- Gameplay & Worlds: `scripts/main.gd`, `scripts/core/game_db.gd`, `anu_worlds_v7/scenes/Baratie_Floating_Restaurant.tscn`, `anu_worlds_v7/scenes/Foosha_Village.tscn`, `tools/fix_v7_world_navigation.gd`
- Characters (v11): `tools/build_anime_characters_v11.py`, `assets/characters/anu_v10_rigged/*.glb`, `assets/characters/anu_v10_rigged/*_{face,outfit,law_hat}.png(.import)`, `assets/characters/anu_v10_rigged/scenes/*.tscn`, `assets/characters/anu_v10_rigged/production_metrics.json`
- Cinematic Battle & Speed: `scripts/core/game_state.gd`, `scripts/combat/combat_cinematic.gd`, `scripts/combat/combat_camera.gd`, `scripts/combat/combat_sequencer.gd`, `scripts/combat/combat_vfx.gd`, `scripts/fx_overlay.gd`
- QA & Config: `scripts/tests/verify_gameplay_fixes.gd`, `scripts/tests/verify_cinematic_battle_and_speed.gd`, `scripts/tests/verify_character_combat_integration.gd`, `tools/run_tests.sh`, `export_presets.cfg`
- Docs: `docs/GAMEPLAY_BUGFIX_REPORT.md`, `docs/CHARACTER_VISUAL_QUALITY_REPORT.md`, `docs/CINEMATIC_BATTLE_DESIGN.md`, `docs/MASTER_CONTEXT.md`, `docs/BACKLOG.md`, `docs/SESSION_HANDOFF.md`, `README.md`

## Tests Executed & Results (Final Gate)
- `./tools/run_tests.sh core`: **16 PASSED | 0 FAILED**
- `./tools/run_tests.sh chars`: **97 PASSED | 0 FAILED**
- `./tools/run_tests.sh combat`: **15 PASSED | 0 FAILED**
- `./tools/run_tests.sh worlds`: **43 PASSED | 0 FAILED**
- `./tools/run_tests.sh gameplay`: **13 PASSED | 0 FAILED**
- `./tools/run_tests.sh cinematic`: **13 PASSED | 0 FAILED**
- **Total Canonical Regression (`./tools/run_tests.sh all`)**: **197 PASSED | 0 FAILED**

## Next Steps
1. Review PR on `feat/gameplay-repair-cinematic-battle` targeting `dev/anu-main`.
2. Install `versionCode 17` (`11.0.0-v15-gameplay-cinematic`) debug APK on your Android tablet and complete the real-device checklist (New Game spawn, item pickups, Konoha stairs, Baratie boarding, v11 character likeness/lighting, Battle Speed `0.75x–1.5x`, manga cut-ins/K.O., FPS).
3. Proceed to **Milestone M2** (`docs/BACKLOG.md`) once tablet playtest feedback is collected.
