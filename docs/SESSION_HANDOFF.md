# ANU Session Handoff

Update this file at the end of every milestone or session. Next sessions should read this first instead of rescanning the repository.

---

## Current State
- **Last Updated**: 2026-12-26
- **Primary Branch**: `dev/anu-main` (checkpoints: `checkpoint/pre-character-production-v14` @ `845b5df`, `checkpoint/pre-gameplay-repair-vc16` @ `af1666d`, `checkpoint/pre-story-expansion-vc17` @ `b8d35f5`, `checkpoint/pre-expansion-v2-vc18` @ `b1f0caa`, `checkpoint/pre-world-overhaul-vc19` @ `ec06702`)
- **Active Feature Branch**: `feat/world-quality-collision-overhaul` (PR targeting `dev/anu-main`, not auto-merged)
- **Engine**: Godot `4.3.stable.official.77dcf97d8` (`GL Compatibility`), Blender `4.0.2`
- **App Version (`export_presets.cfg`)**: `versionName = 14.0.0-v21-world-overhaul`, `versionCode = 20`, `com.anu.game`

## Completed Work (V21 World Quality, Collision & Playability Overhaul)
1. **Android GLES3 Overexposure & Lighting Repair (`docs/WORLD_VISUAL_QA_REPORT.md`)**:
   - Switched `scripts/main.gd` default lighting and `_load_location()` runtime clamp + all 18 `.tscn` worlds (8 v7 + 10 story/expedition maps) to calibrated **`TONE_MAPPER_FILMIC`** (`tonemap_exposure = 0.84–0.86`, `tonemap_white = 1.48`, `glow_enabled = false`, `AMBIENT_SOURCE_COLOR <= 0.42`, `KeyLight <= 1.05`, `FillLight <= 0.25`, `shadow_distance <= 58.0m`).
   - Lowered blown-out marble/ice/stone textures in `Enies_Lobby` and `Marineford_HQ` to mid-value contrasty albedos so architectural details no longer clip to solid white on Android GLES3.
2. **Movement Wall-Sliding & Collision Repair (`docs/MAP_COLLISION_REPORT.md`)**:
   - Added smooth tangent wall-sliding (`Vector3.slide` on `wall_normal`), tighter wall clearance (`0.38m`), and refined step/slope probes in `scripts/main.gd` so city blocks and alleys (especially Alabasta) never snag movement.
   - Polished `Arlong_Park.tscn` and `Alabasta_Desert_City.tscn` with grounded visual-only inlays, stalls, palms, and banners (`det_cols == 0` preserved).
3. **Architectural Reconstruction + 4 Brand-New Konoha-Scale Worlds (`docs/WORLD_QUALITY_AUDIT.md`)**:
   - Reconstructed `Enies_Lobby`, `Marineford_HQ`, `Wano_Country`, and `Cell_Games_Plateau` with richer architecture, battlements, cannons, Edo stalls, lanterns, cypress/pine/sakura groves, and spectator staging.
   - Built 4 brand-new Konoha-scale Blender + Godot `.tscn` worlds (`tools/build_story_maps_v21.py`, `tools/build_story_map_scenes_v21.gd`):
     - `Sabaody_Archipelago.tscn` (`LOC_OP_SABAODY`, `988` NavMesh polys)
     - `Dressrosa.tscn` (`LOC_OP_DRESSROSA`, `640` NavMesh polys)
     - `Mount_Paozu.tscn` (`LOC_DB_PAOZU`, `562` NavMesh polys, safe river bridge — zero water traps)
     - `Kame_House_Island.tscn` (`LOC_DB_KAME`, `836` NavMesh polys, expanded 3-islet boardwalk archipelago)
4. **23/23 World Map Content Completeness (`docs/MAP_CONTENT_COMPLETENESS.md`)**:
   - Added `scripts/story/story_db_world_overhaul.gd` (8 playable missions, +52m, earned-only recruitment) merged into `StoryManager` so **all 23/23 World Map destinations** have real playable gameplay (0 empty destinations).
5. **Full 9-Suite QA Gate (`./tools/run_tests.sh all`)**:
   - Added `scripts/tests/verify_world_overhaul.gd` (`./tools/run_tests.sh overhaul`, 14 checks including automated multi-waypoint traversal across all 10 priority maps).
   - Full 9-suite regression passed: **232 PASSED | 0 FAILED** (`core` 16, `chars` 97, `combat` 15, `worlds` 43, `gameplay` 13, `cinematic` 13, `story` 13, `v2` 8, `overhaul` 14).

## Next Steps
1. Review PR on `feat/world-quality-collision-overhaul` targeting `dev/anu-main`.
2. Install `versionCode 20` (`14.0.0-v21-world-overhaul`) debug APK on your Android tablet and complete the real-device validation checklist.
