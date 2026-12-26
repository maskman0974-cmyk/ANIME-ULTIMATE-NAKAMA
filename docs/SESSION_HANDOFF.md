# ANU Session Handoff

Update this file at the end of every milestone or session. Next sessions should read this first instead of rescanning the repository.

---

## Current State
- **Last Updated**: 2026-12-26
- **Primary Branch**: `dev/anu-main` (latest checkpoint: `checkpoint/pre-critical-movement-fix` @ `d0a915d`)
- **Active Feature Branch**: `fix/critical-story-map-movement-vc22` (PR #9 targeting `dev/anu-main`, not auto-merged)
- **Engine**: Godot `4.3.stable.official.77dcf97d8` (`GL Compatibility`)
- **App Version (`export_presets.cfg`)**: `versionName = 14.2.0-v23-exported-collider-fix`, `versionCode = 22`, `com.anu.game`

## Completed Work (V23 Critical Story-Map Movement Fix — `vc22`)
1. **Root Cause Diagnosed & Proven (`docs/CRITICAL_MOVEMENT_FIX_REPORT.md`)**:
   - All 10 maps where movement froze on Android (`Enies Lobby`, `Cell Games`, `Kame House Island`, `Mount Paozu`, `Wano Country`, `Dressrosa`, `Marineford`, `Sabaody Archipelago`, `Valley of the End`, `Sunagakure`) were the 10 scenes in `assets/worlds/anu_story_maps/scenes/*.tscn`.
   - Godot 4.3's Android `.tscn -> .scn` binary exporter stripped `StaticBody3D`/`CollisionShape3D` nodes that had been attached as overridden children inside instanced `.glb` sub-scenes (`WorldBase`), leaving exported `.scn` files with `concave_tris = 0` and `ray_hit = NONE`.
2. **Two-Layer Permanent Fix**:
   - Updated `tools/build_story_map_scenes.gd`, `tools/build_story_map_scenes_v2.gd`, and `tools/build_story_map_scenes_v21.gd` to place all trimesh floor/terrain colliders under a top-level `WorldColliders` (`Node3D`) sibling of `WorldBase` (owned directly by the root scene) and re-baked all 10 story-map `.tscn` scenes + NavMeshes.
   - Added a runtime self-healing collider guard in `scripts/main.gd::_load_location()` that automatically calls `_add_trimesh(winst)` if any loaded world scene has `0` non-border `StaticBody3D` nodes.
3. **Verification & Android APK Delivery (`vc22`)**:
   - Extended `scripts/tests/verify_movement_baratie_combat.gd` to test all 10 story maps end-to-end (`WorldColliders`, 4-dir joystick `_process()`, sprint, jump, camera yaw, character switch, followers, Save v2 reload).
   - Full 10-suite regression (`./tools/run_tests.sh all`): **256 PASSED | 0 FAILED**.
   - Built & signed `ANU-v14.2.0-v23-exported-collider-fix-vc22-f394bcd-debug.apk` (`334,995,447` bytes / `320M`, SHA-256 `59ca8ef4b4a69a45fa80cc76dade12b949c2961b146039bec6b27492bdb59e41`).
   - Verified all 10 freshly exported binary `.scn` files in `.godot/exported/133200997/`: **10/10 PASSED** (`concave_tris` `1,368–3,508`, valid `ray_hit` at `PlayerSpawn`).

## Next Steps
1. Install `vc22` APK (`ANU-v14.2.0-v23-exported-collider-fix-vc22-f394bcd-debug.apk`) on the Android tablet and confirm movement in all 10 previously blocked maps.
2. Review and merge open PRs targeting `dev/anu-main`.
