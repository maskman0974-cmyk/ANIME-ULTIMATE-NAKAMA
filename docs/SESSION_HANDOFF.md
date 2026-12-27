# ANU Session Handoff

Update this file at the end of every milestone or session. Next sessions should read this first instead of rescanning the repository.

---

## Current State
- **Last Updated**: 2026-12-27
- **Primary Branch**: `dev/anu-main` (latest checkpoint: `checkpoint/pre-bleach-ps5-update` @ `2231799`)
- **Active Feature Branch**: `feat/fixes-bleach-expansion-ps5-vc23` (PR #10 targeting `dev/anu-main`, not auto-merged)
- **Engine**: Godot `4.3.stable.official.77dcf97d8` (`GL Compatibility`)
- **App Version (`export_presets.cfg`)**: `versionName = 15.0.0-v24-bleach-dualsense-fixes`, `versionCode = 23`, `com.anu.game`

## Completed Work (V24 Critical Fixes, Bleach Expansion & PS5 DualSense — `vc23`)
1. **Critical Fixes (`scripts/combat/combat_camera.gd`, `scripts/combat/combat_sequencer.gd`, `scripts/main.gd`, `anu_worlds_v7/scenes/Nexus_Hub.tscn`)**:
   - Redesigned `CombatCamera` with `frame_battlefield()` dynamic framing based on party size, enemy count, and boss height.
   - Eliminated long-battle freezes via `combat_session_id` async guards, idempotent once-only `CombatSequencer` watchdog fallbacks, `combat_busy_elapsed` recovery in `_process()`, safe enemy auto-retargeting, and `vfx_root` child caps.
   - Permanently fixed Nexus Sky Citadel falling-through by replacing the giant `GroundCollision` box with 208 real per-mesh trimesh `WorldColliders` (`15,090` tris) directly under `WorldGeometry`, verified in exported `Nexus_Hub.scn`.
2. **Bleach Expansion (5 Rigged Heroes, 4 Konoha-Scale Worlds, 4 Story Arcs, 40 Portraits)**:
   - Built & rigged `Ichigo`, `Aizen`, `Grimmjow`, `Urahara`, and `Kenpachi` (`32–40` bones, `9` blend shapes, `17` clips, `0` unweighted verts, 25 authentic attacks + 5 transformations + 3D VFX).
   - Built & baked `Karakura_Town`, `Seireitei`, `Hueco_Mundo`, and `Ichigo_Inner_World` with top-level export-safe `WorldColliders` + NavMeshes (`386–669` polys), verified `5/5` in exported `.scn`.
   - Added 4 interconnected Bleach story arcs (12 varied missions) in `scripts/story/story_db_bleach.gd` + 40 dialogue portraits in `assets/portraits/`.
3. **PS5 DualSense Android Support (`scripts/core/gamepad_controller.gd`, `scripts/main.gd`, `scripts/core/game_state.gd`)**:
   - Full Bluetooth/USB-C DualSense input across Exploration, Dialogue, Menus, and Combat with auto connect/disconnect prompt switching, radial deadzone & stick sensitivity settings persisted in Save v2, and 100% preserved touchscreen controls.
4. **Verification & Delivery (`vc23`)**:
   - `./tools/run_tests.sh all` (11 suites): **270 PASSED | 0 FAILED**.
   - Built & signed `ANU-v15.0.0-v24-bleach-dualsense-fixes-vc23-e4e2a99-debug.apk` (`340,520,485` bytes / `325M`, SHA-256 `46e688aa60084bf2dc86309ef9cb7ccedc76d8200b6451204dd857d83c2c4fb7`).

## Next Steps
1. Install `vc23` APK on Android tablet to verify Nexus collision, dynamic battle camera, Bleach realms/heroes, and PS5 DualSense Bluetooth/USB-C pairing.
2. Review and merge open PRs targeting `dev/anu-main`.
