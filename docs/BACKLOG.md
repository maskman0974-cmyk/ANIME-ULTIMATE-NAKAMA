# Anime Ultimate Nakama (ANU) — Prioritized Development Backlog

Milestones are grouped into coherent, testable increments to avoid task fragmentation and unnecessary context switching.

---

## M1 — Core Gameplay Verification, Character & Combat Loop Hardening *(Recommended First Gameplay Milestone)*
- **Priority**: P0 (Next)
- **Status**: Planned
- **Scope**:
  - Add a dedicated active verification script (`scripts/tests/verify_gameplay_core.gd`) covering the gaps currently unverified by `v12`/`v7`:
    - All 21 character models/scenes (`models/hero_*.glb` + `assets/characters/anu_v9/scenes/*.tscn`) and 6 boss models load and instantiate cleanly without broken references.
    - Lv 1–50 stat/milestone progression formulas, XP cap, 5-member party/leader switching, combat damage/guard/crit math, boss phase-2 trigger logic, and Save v2 `.bak` corruption recovery (modernizing the valuable checks from legacy `verify_v2_loop.gd`).
  - Audit and fix any real gameplay bugs uncovered in combat turn flow, boss phase transitions, transformations, recruitment, or character scene instantiation.
  - Register the new suite in `tools/run_tests.sh`.
- **Dependencies**: Permanent workflow PR merged into `dev/anu-main`.
- **Acceptance Criteria**:
  - All 21 characters and 6 bosses load cleanly in headless Godot 4.3 with zero missing resources.
  - Progression, combat math, and Save v2 `.bak` recovery pass automated assertions.
  - Zero regressions in `verify_v12_evolution.gd` (16/16) and `verify_v7_full_qa.gd` (43/43).
- **Relevant Tests**: `./tools/run_tests.sh core`, `./tools/run_tests.sh all` (plus new `verify_gameplay_core.gd`).

---

## M2 — Android Tablet UX, Mobile Performance & APK Optimization
- **Priority**: P1
- **Status**: Planned
- **Scope**:
  - Audit touch joystick, camera drag, action/sprint buttons, and modal layouts in `scripts/main.gd` for Android tablet aspect ratios and ergonomic hit targets.
  - Clean up triplanar height-map warnings across `assets/worlds/materials/*_v5_PBR.tres` (without altering visual quality or failing v5 PBR checks).
  - Verify whether `assets/worlds/anu_v2/*` and `assets/worlds/anu_v3/*` are unreferenced at runtime and exclude unused legacy assets in `export_presets.cfg` to reduce APK size from ~316 MB.
  - Fix headless test scene cleanup leaks in `verify_v7_full_qa.gd` if non-intrusive.
  - Build a real-device Android debug APK (`./tools/build_android_apk.sh`) for tablet playtesting and record feedback.
- **Dependencies**: M1 completed.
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
