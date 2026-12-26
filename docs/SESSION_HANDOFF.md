# ANU Session Handoff

Update this file at the end of every milestone or session. Next sessions should read this first instead of rescanning the repository.

---

## Current State
- **Last Updated**: 2026-12-26
- **Primary Branch**: `dev/anu-main` (checkpoints: `checkpoint/pre-character-production-v14` @ `845b5df`, `checkpoint/pre-gameplay-repair-vc16` @ `af1666d`, `checkpoint/pre-story-expansion-vc17` @ `b8d35f5`, `checkpoint/pre-expansion-v2-vc18` @ `b1f0caa`)
- **Active Feature Branch**: `feat/story-expansion-v2-progression-evolution` (PR targeting `dev/anu-main`, not auto-merged)
- **Engine**: Godot `4.3.stable.official.77dcf97d8` (`GL Compatibility`), Blender `4.0.2`
- **App Version (`export_presets.cfg`)**: `versionName = 13.0.0-v20-evolution-expansion`, `versionCode = 19`, `com.anu.game`

## Completed Work (V2.0 Major Content Expansion, Progression, Evolutions & Cleanup)
1. **Legacy Map & Asset Cleanup (`docs/LEGACY_ASSET_CLEANUP_REPORT.md`)**:
   - Safely removed verified obsolete `assets/worlds/anu_v2/`, `assets/worlds/anu_v3/`, `worlds/anu_v3/`, legacy v3 builders, unused `scripts/game_data.gd`, and superseded v2/v3 test scripts (~12.6 MB reclaimed), while preserving `models/map_konoha.glb`, `models/hero_zoro.glb`, `assets/characters/anu_v9/`, and all 8 active v7 worlds.
   - Optimized `export_presets.cfg` `exclude_filter` to exclude `scripts/tests/*,assets/characters/anu_v9/*,tools/*,docs/*,ANU_Productiedocumentatie_v1.0.zip`.
2. **Three New Konoha-Scale V2.0 Playable Maps (`docs/MAP_PRODUCTION_REPORT.md`)**:
   - Built `Marineford_HQ` (`436` NavMesh polys), `Valley_of_the_End` (`410` polys), and `Wano_Country` (`428` polys) via `tools/build_story_maps_v2.py` + `tools/build_story_map_scenes_v2.gd`, wired into `LOC_OP_MARINEFORD`, `LOC_NAR_VALLEY`, `LOC_OP_WANO` (6 custom Konoha-scale story worlds total).
3. **22 Additional Playable Missions (~130 Additional Minutes) (`docs/STORY_EXPANSION_V2_REPORT.md`)**:
   - Built `scripts/story/story_db_v2.gd`: 3 new main story arcs (`ARC_V2_MARINEFORD`, `ARC_V2_VALLEY`, `ARC_V2_WANO`, 16 missions, 96m) + 6 optional Nexus Mastery Dojo & Evolved Apex Boss Trials (34m), merged into `StoryManager` (46 total expansion missions, ~266m combined).
4. **224 Anime Dialogue Portraits (+ `sad` mood) & 6 Cinematic CG Illustrations (`assets/cg/`)**:
   - Added 8th emotion (`sad`) across all 28 characters (224 portraits) and generated 6 `640×360` anime CG backdrops (`cg_marineford_clash`, `cg_valley_destiny`, `cg_wano_dawn`, `cg_evolution_awakening`, `cg_nexus_convergence`, `cg_party_victory`).
5. **Party Progression & Permanent Character Evolution System (`docs/CHARACTER_PROGRESSION_REPORT.md`, `docs/CHARACTER_EVOLUTION_REPORT.md`)**:
   - Added Reserve-Party XP (`55%`), Party Synergy (`+6%` / `+10%` + `+4%` per evolved hero), and 3 Nexus Mastery Dojo training bouts.
   - Built `scripts/story/evolution_db.gd` + `tools/build_evolved_variants_v2.gd` generating **21 real visual evolved character `.tscn` variants** (`assets/characters/evolved/CHAR_*_evo.tscn`, 100 KB total) preserving 100% of base rigs/animations, strictly blocked during active combat, presented via dedicated Evolution Awakening CG outside battle, visible in exploration/party/combat, and persisted in Save v2.
6. **Full 8-Suite QA Gate (`./tools/run_tests.sh all`), PR #6 & Verified Android Debug APK (`vc19`)**:
   - Added `scripts/tests/verify_v2_expansion_evolution.gd` (`./tools/run_tests.sh v2`), verified all 8 suites (**218 PASSED | 0 FAILED**), pushed branch, opened PR against `dev/anu-main`, and uploaded verified `vc19` APK + stored `.zip` privately to Google Drive `ANU_Builds`.

## Next Steps
1. Review PR on `feat/story-expansion-v2-progression-evolution` targeting `dev/anu-main`.
2. Install `versionCode 19` (`13.0.0-v20-evolution-expansion`) debug APK on your Android tablet and complete the tablet checklist.
