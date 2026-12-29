# Anime Ultimate Nakama (ANU) — Prioritized Development Backlog

Milestones are grouped into coherent, testable increments to avoid task fragmentation and unnecessary context switching.

---

## M1 — Character Production (16 Rigged & Animated), Dokkan Battle Combat & Core QA Suite
- **Priority**: P0
- **Status**: **Completed** (PR on `feat/character-production-battle-integration`)
- **Scope**:
  - Upgraded all 16 stylized v9.0 GLB characters via Blender 4.0 pipeline (`tools/rig_and_animate_characters.py`) into unified skinned GLBs (`assets/characters/anu_v10_rigged/`), preserving `assets/characters/anu_v9/` as immutable backups.
  - Added 29–37 bone skeletons, normalized smooth weights (`0` unweighted verts), 9 facial morph targets, and 17 animation clips (16 core + 1 character-specific signature) per character.
  - Integrated `CharAnimController`, all 16 v10 scenes into `GameDB`, and the 5-file Dokkan Battle combat update (fixing `main.gd` legacy static camera override and busy-animation clobbering).
  - Added `scripts/tests/verify_character_production.gd` (97 checks) and `scripts/tests/verify_character_combat_integration.gd` (15 checks covering all 21 heroes, 39 attacks, 12 choreographies, 3 K.O. finishers, Lv 1–50 progression, combat math, Save v2 `.bak` recovery, and Android performance budgets) to `./tools/run_tests.sh all` (171 total checks).
- **Acceptance Criteria**: All 171 automated checks pass (`0 FAILED`), all 16 characters visually verified across 4 poses, debug APK built & verified.

---

## M1.5 — Gameplay Repair, Character Visual Fidelity (v11) & Cinematic Battle Evolution
- **Priority**: P0
- **Status**: **Completed** (PR on `feat/gameplay-repair-cinematic-battle`, `versionCode 17` / `11.0.0-v15-gameplay-cinematic`)
- **Scope**:
  - Fixed all critical Android tablet bugs (`docs/GAMEPLAY_BUGFIX_REPORT.md`): New Game initial spawn freeze, post-pickup permanent movement lock (freed-node typed assignment + banner touch capture), Konoha stair traversal, Baratie sea spawn & ship boarding pier/gangplank/NavMesh (181 polys), Foosha spawn, and 23-map dry-spawn audit.
  - Rebuilt all 16 newly rigged characters via `tools/build_anime_characters_v11.py` (`docs/CHARACTER_VISUAL_QUALITY_REPORT.md`) using `models/hero_zoro.glb` as benchmark: sculpted anime proportions, painted canonical face/outfit PNGs, Nami's Clima-Tact, Piccolo's antennae, `2.9k–3.4k` tris (~72% lighter than v10), 31–38 bones, 9 morph targets, 17 clips, immutable `anu_v9` preserved.
  - Built reusable tiered cinematic battle system (`CombatCinematic`, upgraded `CombatCamera`, `CombatSequencer`, `CombatVFX`, manga cut-in `FXOverlay`) and persistent **Battle Speed** setting (`0.75x` Slow default, `1.0x`, `1.25x`, `1.5x`) in Settings (`docs/CINEMATIC_BATTLE_DESIGN.md`).
  - Added `gameplay` (13 checks) and `cinematic` (13 checks) suites to `./tools/run_tests.sh all` (197 total checks).
- **Acceptance Criteria**: All 6 QA suites pass (`197 PASSED | 0 FAILED`), all 16 characters inspected on Blender comparison sheets, verified debug APK (`vc17`) delivered privately via Google Drive.

---

## M1.6 & M2.0 — Major Story Content Expansions (V16 & V2.0), Permanent Evolutions & Legacy Cleanup
- **Priority**: P0
- **Status**: **Completed** (`feat/story-expansion-v16` PR #5 & `feat/story-expansion-v2-progression-evolution` PR #6, `versionCode 19` / `13.0.0-v20-evolution-expansion`)
- **Scope**:
  - Removed verified obsolete v2/v3 world assets (~12.6 MB reclaimed) and optimized `export_presets.cfg` (`docs/LEGACY_ASSET_CLEANUP_REPORT.md`).
  - Built 6 Konoha-scale playable story worlds (`Enies_Lobby`, `Sunagakure`, `Cell_Games_Plateau`, `Marineford_HQ`, `Valley_of_the_End`, `Wano_Country`), 224 anime dialogue portraits (8 moods), and 6 cinematic CG illustrations (`assets/cg/`).
  - Delivered 46 total expansion missions (~266 min combined: V16 24m/136m + V2.0 22m/130m), Reserve-Party XP (55%), Party Synergy, Nexus Mastery Dojo, and **21 Permanent Character Evolutions** with real visual `.tscn` variants (`assets/characters/evolved/`) strictly separated from temporary combat transformations.
- **Acceptance Criteria**: All 8 QA suites pass (`218 PASSED | 0 FAILED`), verified `vc19` debug APK delivered privately via Google Drive.

---

## M2 — Android Tablet UX, Mobile Performance & Final Polish *(Next Priority)*
- **Priority**: P0 (Next)
- **Status**: Planned
- **Scope**:
  - Playtest `versionCode 17` (`11.0.0-v15-gameplay-cinematic`) on Android tablet; verify New Game spawn, pickups, Konoha stairs, Baratie boarding, v11 character likeness/lighting (especially Frieza), Battle Speed options, manga cut-ins, and touch/HUD ergonomics.
  - Clean up triplanar height-map warnings across `assets/worlds/materials/*_v5_PBR.tres` (without altering visual quality or failing v5 PBR checks).
  - Verify whether `assets/worlds/anu_v2/*` and `assets/worlds/anu_v3/*` are unreferenced at runtime and exclude unused legacy world assets in `export_presets.cfg` to further reduce APK size.
  - Fix headless test scene cleanup leaks in `verify_v7_full_qa.gd` if non-intrusive.
- **Dependencies**: M1.5 PR merged + tablet playtest feedback.
- **Acceptance Criteria**:
  - Clean debug APK build with reduced size and verified `apksigner` signature.
  - No missing resources when exporting with updated `exclude_filter`.
  - User tablet test confirms playable FPS, readable HUD, and responsive touch controls.
- **Relevant Tests**: `./tools/run_tests.sh all`, `./tools/build_android_apk.sh` (explicitly triggered at milestone end).

---

## M3 — Combat Feel, Boss Encounters & Procedural Choreography Polish
- **Priority**: P1
- **Status**: Planned
- **Scope**:
  - Improve combat readability and game feel in `scripts/combat/` (`combat_sequencer.gd`, `combat_vfx.gd`, `combat_camera.gd`) and combat UI in `scripts/main.gd` (clear telegraphing, phase-2 boss announcements, damage/status feedback, transformation pacing).
  - Balance enemy archetypes, boss HP/ATK curves, and XP/reward pacing across early/mid/late quests (referencing `ANU_Productiedocumentatie_v1.0.zip` combat balancing data where helpful).
  - Improve visual motion for the 16 unrigged v9.0 characters during exploration and combat (`_animate_rig` / `CombatSequencer`) until full skeletal rigs are added.
- **Dependencies**: M1 (and tablet feedback from M2).
- **Acceptance Criteria**:
  - Simulated combat encounters (normal, elite, multi-phase boss, transformation) complete cleanly with expected state/HP/SP/XP updates.
  - No softlocks or stuck `combat_busy` states on victory, defeat, or phase transitions.
  - Full regression suite passes.
- **Relevant Tests**: `./tools/run_tests.sh core`, `./tools/run_tests.sh all`.

---

## M4 — World & Quest Content Expansion (Procedural Worlds + Exploration Depth)
- **Priority**: P2
- **Status**: Planned
- **Scope**:
  - Enrich high-traffic procedural locations (`LOC_OP_SHELLS`, `LOC_OP_WANO`, `LOC_DB_CELL_ARENA`, `LOC_NAR_SUNA`, etc.) with stronger landmarks, portal flow, NPC interactions, and quest chains.
  - Tune v7.0 world water plane heights, portal placements, and mobile collision budgets (per `anu_worlds_v7/manifest.json` limitations) while keeping `LOC_NAR_KONOHA` untouched.
  - Integrate chapter mission dialogue/progression beats selectively where they fit the existing Godot quest/cutscene system.
- **Dependencies**: M2 (tablet baseline) and M3 (combat balance).
- **Acceptance Criteria**:
  - All 23 locations load and build cleanly; all 8 v7.0 worlds pass all 43 `verify_v7_full_qa.gd` checks.
  - All quests, portals, treasures, and landmarks resolve cleanly in `GameDB` and persist across Save v2 reload.
- **Relevant Tests**: `./tools/run_tests.sh all`, plus milestone APK build if world visuals changed significantly.

---

## M5 — Modular Refactor of `scripts/main.gd` & Legacy Repo Cleanup
- **Priority**: P2
- **Status**: Planned
- **Scope**:
  - Incrementally extract self-contained modules from the 1,780-line `scripts/main.gd` (e.g., UI modals: World Map, Nakama-Dex, Party Manager, Quest Log, Settings, Mini-games; Exploration controller; Combat controller) while preserving behavior 1:1.
  - With user sign-off, remove or archive dead code/stale assets (`scripts/game_data.gd`, superseded `worlds/anu_v3/`, `tools/build_v3_worlds.gd`, and outdated `ASSET_REQUIREMENTS_v12.md`).
- **Dependencies**: M1 regression coverage in place so refactor is safely gated.
- **Acceptance Criteria**:
  - `scripts/main.gd` reduced to thin orchestration with zero gameplay regressions.
  - Zero broken `res://` references across all scenes and scripts.
  - Full regression suite passes.
- **Relevant Tests**: `./tools/run_tests.sh all`.

---

## M6 — Character Rigging/Animations & Release Build Readiness
- **Priority**: P3
- **Status**: Planned
- **Scope**:
  - Integrate rigged/animated GLB replacements for priority v9.0 characters (setting `"rigged": true` per character as assets arrive).
  - Establish out-of-band release APK/AAB signing process (never storing release keystores in Git) and final Android release checklist (`versionCode`/`versionName` bump, full QA, Drive backup & distribution).
- **Dependencies**: External rigged character assets (for rigging portion) and M1–M4 gameplay milestones.
- **Acceptance Criteria**:
  - Upgraded characters pass model/scene/animation QA checks.
  - Reproducible release verification checklist documented and validated.
- **Relevant Tests**: `./tools/run_tests.sh all`, explicit APK build & real-device test.
