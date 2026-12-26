# ANU Session Handoff

Update this file at the end of every milestone or session. Next sessions should read this first instead of rescanning the repository.

---

## Current State
- **Last Updated**: 2026-12-26
- **Primary Branch**: `dev/anu-main` (protected checkpoints: `checkpoint/pre-character-production-v14` @ `845b5df`, `checkpoint/pre-gameplay-repair-vc16` @ `af1666d`, `checkpoint/pre-story-expansion-vc17` @ `b8d35f5`)
- **Active Feature Branch**: `feat/story-expansion-v16` (PR targeting `dev/anu-main`, not auto-merged)
- **Engine**: Godot `4.3.stable.official.77dcf97d8` (`GL Compatibility`), Blender `4.0.2` installed in cloud VM
- **App Version (`export_presets.cfg`)**: `versionName = 12.0.0-v16-story-expansion`, `versionCode = 18`, `com.anu.game`

## Completed Work (v16 Major Story Content Expansion)
1. **Three New Konoha-Scale Playable Maps (`assets/worlds/anu_story_maps/`)**:
   - Built `Enies_Lobby` (`688` NavMesh polys, 2,364 tris), `Sunagakure` (`987` NavMesh polys, 3,508 tris), and `Cell_Games_Plateau` (`749` NavMesh polys, 2,310 tris) via `tools/build_story_maps_v16.py` + `tools/build_story_map_scenes.gd` (`172m × 172m`, tiled `512×512` PNGs, 4 borders, `58m` shadow distance, static trimesh collision). Wired into `LOC_OP_ENIES`, `LOC_NAR_SUNA`, and `LOC_DB_CELL_ARENA` while keeping `LOC_NAR_KONOHA` and all 8 v7 worlds untouched (`locs.size() == 23`).
2. **196 Anime Dialogue Portraits & Dialogue System Upgrade**:
   - Generated 28 characters × 7 expressions (`neutral`, `happy`, `angry`, `surprised`, `serious`, `worried`, `determined`) via `tools/generate_anime_portraits.py` (`assets/portraits/`).
   - Built `scripts/story/portrait_library.gd` (lazy-loaded 16-texture LRU cache) and upgraded `scripts/main.gd` cutscene panel with portrait frame, mood badge, and interactive branching dialogue choices (`_play_dialogue_choice`). All 15 legacy quests also receive automatic portrait & emotion resolution.
3. **24 Playable Story Missions (~136 min Estimated Active Gameplay)**:
   - Built `scripts/story/story_db.gd` & `scripts/story/story_manager.gd`: 4 connected main story arcs (18 missions, ~104 min) + 6 optional side/secret-boss missions (~32 min), 14 new expansion enemies/rivals/multi-phase bosses, earned-only recruitment (`CHAR_GAARA`, `CHAR_VEGETA`), stealth patrols with vision cones, escort ally runs, ordered puzzles, active engagement playtime tracking (`⏱ MM:SS`), and Save v2 backward-compatible persistence.
4. **Full 7-Suite Regression QA, Docs, PR & Android Debug APK (`vc18`)**:
   - Added `scripts/tests/verify_story_expansion.gd` (`./tools/run_tests.sh story`) and passed full 7-suite regression (`./tools/run_tests.sh all`).
   - Authored `docs/STORY_EXPANSION_CONTENT_REPORT.md` and updated `docs/MASTER_CONTEXT.md`, `README.md`, `export_presets.cfg` (`vc18`), and this handoff.

## Next Steps
1. Review PR on `feat/story-expansion-v16` targeting `dev/anu-main`.
2. Install `versionCode 18` (`12.0.0-v16-story-expansion`) debug APK on your Android tablet and play through the Prologue + Arcs I–III + portraits + new maps.
3. Proceed to **Milestone M2** (`docs/BACKLOG.md`) for APK size optimization (excluding legacy `anu_v2`/`anu_v3` world packs) and tablet UX polish after playtest feedback.
