# ANU Session Handoff

Update this file at the end of every milestone or session. Next sessions should read this first instead of rescanning the repository.

---

## Current State
- **Last Updated**: 2026-12-26
- **Primary Branch**: `dev/anu-main` (checkpoint tag `checkpoint/pre-character-production-v14` at `845b5df`)
- **Active Feature Branch**: `feat/character-production-battle-integration` (PR targeting `dev/anu-main`)
- **Engine**: Godot `4.3.stable.official.77dcf97d8` (`GL Compatibility`), Blender `4.0.2` installed in cloud VM for 3D pipeline
- **App Version (`export_presets.cfg`)**: `versionName = 10.0.0-v14-rigged-dokkan`, `versionCode = 16`, `com.anu.game`

## Completed Work
1. **Phases 0–3 (Character Production & Quality Gates)**:
   - Built reproducible Blender 4.0 pipeline (`tools/rig_and_animate_characters.py`) upgrading all 16 unrigged v9.0 GLBs into production rigged+animated GLBs in `assets/characters/anu_v10_rigged/` while keeping `assets/characters/anu_v9/` untouched as immutable backups.
   - Repaired disconnected hip/neck/weapon gaps, grounded feet to `Z=0`, added limb/cape/tail deformation edge loops and UV maps, merged into 1 unified skinned mesh per character (`-57.7%` triangles, `~75%` fewer draw calls), created 29–37 bone skeletons + 9 facial morph targets + 17 animations per character.
   - Visually inspected 4-pose Cycles renders across all 16 characters (catching & fixing 3 posture issues) and passed Godot 4.3 gate (`verify_character_production.gd`: **97 PASSED | 0 FAILED**).
2. **Phases 4–6 (Game Integration, Dokkan Battle Combat & Android Optimization)**:
   - Generated all 16 v10 wrapper scenes (`assets/characters/anu_v10_rigged/scenes/*.tscn`), updated `scripts/core/game_db.gd` (`30` scene paths + `16` `"rigged": true` flags, preserving all IDs and 5 priority heroes), and added `scripts/core/char_anim_controller.gd`.
   - Integrated all 5 verified Dokkan Battle combat files (`combat_camera.gd`, `combat_sequencer.gd`, `combat_vfx.gd`, `fx_overlay.gd`, `main.gd`), wired `CharAnimController` into exploration & combat, and fixed `main.gd` so the legacy static camera and idle loop no longer overwrite `CombatCamera` or busy combat animations.
   - Excluded immutable `assets/characters/anu_v9/*` backups from Android APK export in `export_presets.cfg` and bumped to `versionCode 16` / `10.0.0-v14-rigged-dokkan`.
3. **Phases 7–8 (Full QA, Docs, PR & Debug APK)**:
   - Registered `chars` and `combat` suites in `tools/run_tests.sh`; passed full 4-suite regression (**171 PASSED | 0 FAILED**).
   - Authored `docs/CHARACTER_PRODUCTION_REPORT.md` and updated `AGENTS.md`, `docs/MASTER_CONTEXT.md`, `docs/BACKLOG.md`, and this handoff.

## Changed Files (Key Paths)
- `tools/rig_and_animate_characters.py` (new)
- `assets/characters/anu_v10_rigged/*.glb`, `production_metrics.json`, `scenes/*.tscn` (new — 16 rigged GLBs + 16 wrapper scenes)
- `scripts/core/char_anim_controller.gd` (new)
- `scripts/core/game_db.gd` (updated v10 rigged scene paths & flags)
- `scripts/combat/combat_camera.gd`, `combat_sequencer.gd`, `combat_vfx.gd`, `scripts/fx_overlay.gd`, `scripts/main.gd` (Dokkan Battle integration + animation wiring + combat camera fix)
- `scripts/tests/verify_character_production.gd`, `scripts/tests/verify_character_combat_integration.gd` (new)
- `tools/run_tests.sh`, `export_presets.cfg` (updated)
- `AGENTS.md`, `docs/CHARACTER_PRODUCTION_REPORT.md`, `docs/MASTER_CONTEXT.md`, `docs/BACKLOG.md`, `docs/SESSION_HANDOFF.md`

## Tests Executed & Results
- `./tools/run_tests.sh core` (`verify_v12_evolution.gd`): **16 PASSED | 0 FAILED**
- `./tools/run_tests.sh chars` (`verify_character_production.gd`): **97 PASSED | 0 FAILED**
- `./tools/run_tests.sh combat` (`verify_character_combat_integration.gd`): **15 PASSED | 0 FAILED**
- `./tools/run_tests.sh worlds` (`verify_v7_full_qa.gd`): **43 PASSED | 0 FAILED**
- **Total Canonical Regression**: **171 PASSED | 0 FAILED**
- Visual QA: All 16 characters inspected across 4-pose Cycles CPU renders (`idle | run | signature | guard`).

## Next Steps
1. Review and merge PR for `feat/character-production-battle-integration` into `dev/anu-main`.
2. Install the generated debug APK (`versionCode 16`, `10.0.0-v14-rigged-dokkan`) on your Android tablet and test exploration, party switching across the 16 rigged characters, Dokkan angled camera, signature attacks, and K.O. finishers.
3. Proceed to **Milestone M2** (`docs/BACKLOG.md`): tablet UX polish, triplanar height-map warning cleanup, and legacy `assets/worlds/anu_v2`/`anu_v3` export exclusion.
