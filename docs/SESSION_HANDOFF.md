# ANU Session Handoff

Update this file at the end of every milestone or session. Next sessions should read this first instead of rescanning the repository.

---

## Current State
- **Last Updated**: 2026-12-26
- **Primary Branch**: `dev/anu-main` (latest checkpoint: `checkpoint/pre-movement-baratie-combat-fix` @ `9fb11c3`)
- **Active Feature Branch**: `fix/world-movement-baratie-combat-audit` (PR targeting `dev/anu-main`, not auto-merged)
- **Engine**: Godot `4.3.stable.official.77dcf97d8` (`GL Compatibility`)
- **App Version (`export_presets.cfg`)**: `versionName = 14.0.0-v21-world-overhaul`, `versionCode = 20`, `com.anu.game` (APK not rebuilt per user instruction; compact patch ZIP delivered)

## Completed Work (V22 World Movement, Spawn, Baratie-Nami & 21-Hero Combat Fix)
1. **Post-Physics Spawn Sync, Character Grounding & Movement (`scripts/main.gd`, `docs/WORLD_MOVEMENT_AUDIT.md`)**:
   - Added `_finalize_spawn_after_physics()` awaiting `physics_frame` after `_load_location()` so spawn raycasts, `_is_spawn_clear()` 4-direction torso clearance, and entity ground-snapping run against synced Godot 4.3 colliders.
   - Added `_compute_local_min_y()` auto-grounding in `_load_glb()` so character feet never sink below the floor.
   - Upgraded `_can_step_to()` ramp tolerance (`1.15m`) and `_process()` proximity detection (closest match within `4.8m` XZ / `3.2m` Y).
2. **Baratie Ship Access & Nami Quest (`ST_OP_01`, `anu_worlds_v7/scenes/Baratie_Floating_Restaurant.tscn`, `scripts/story/story_db.gd`)**:
   - Added flush walkable `FrontDiningDeck` (`19m × 3.0m`, top `Y = 5.25`) under `BaratieBoardingAccess` (`det_cols == 0`, re-baked `181` NavMesh polys).
   - Relocated Sanji (`0, 5.5, 5.8`), Nami (`talk_nami_b`: `"Review Sea-Train charts with Nami"` at `-4.5, 5.5, 5.4`), and `manifest_1` (`4.5, 5.5, 5.4`) out of the solid restaurant building onto the open walkable Front Dining Deck.
3. **Full 21-Character Attack Audit & Repair (`scripts/core/game_db.gd`, `scripts/combat/combat_sequencer.gd`, `docs/CHARACTER_ATTACK_AUDIT.md`)**:
   - Fixed 15 of 21 heroes that had cross-character/wrong attacks (including removing Naruto's `ATK_TAIJUTSU` and Luffy's `ATK_RED_HAWK` from Sanji, `ATK_CHIDORI` from Nami, Zoro's `ATK_ONI_GIRI` from Shanks/Trunks, Sasuke's `ATK_KUSANAGI` from Law/Madara, Kakashi's `ATK_KAMUI` from Itachi, Naruto's `ATK_RASENGAN` from Gaara, and Goku's `ATK_KAMEHAMEHA`/`ATK_METEOR` from Android 18 and 5 others).
   - Expanded `GameDB.get_attacks()` to 81 authentic attacks (preserving all 39 legacy IDs), giving all 21 heroes 4 character-specific moves (`84/84`, `0` cross-character leaks) wired with authentic choreographies & 3D VFX in `CombatSequencer`.
4. **Full 10-Suite Automated Regression (`./tools/run_tests.sh all`)**:
   - Added `scripts/tests/verify_movement_baratie_combat.gd` (`./tools/run_tests.sh fixpack`, 14/14 checks).
   - All 10 suites passed: **246 PASSED | 0 FAILED**.

## Next Steps
1. Review PR on `fix/world-movement-baratie-combat-audit` targeting `dev/anu-main`.
2. When ready for an updated Android tablet build, request a `vc21` APK export from this branch.
