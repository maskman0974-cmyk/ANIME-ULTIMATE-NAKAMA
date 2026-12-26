# Anime Ultimate Nakama (ANU) — Master Project Context

Concise technical reference for rapid session onboarding. Inspect target source files directly before editing.

---

## 1. Project Identity & Working Model
- **Title**: Anime Ultimate Nakama (single-player 3D anime crossover adventure RPG: One Piece × Naruto × Dragon Ball Z)
- **Engine**: **Godot `4.3-stable`** (`4.3.stable.official.77dcf97d8`), `GL Compatibility` renderer, ETC2/ASTC texture compression, `1280×720` landscape (`canvas_items`, `expand`).
- **Target Device**: Android (`com.anu.game`, `armeabi-v7a` + `arm64-v8a`, `versionCode 15`, `versionName 9.0.0-v14-chars`, `use_gradle_build=false` in `export_presets.cfg`).
- **Environment**: Developed, tested, and built exclusively in the Antigravity cloud VM (`.agents/environment.json` + `.agents/setup.sh`). User tests on Android tablet/iPhone without local Godot. GitHub (`dev/anu-main`) is code source of truth; Google Drive is used for large backups and APK delivery.

---

## 2. Architecture & Key Technical Decisions

### Runtime Entry & Core Modules (~6,986 lines across 27 `.gd` files)
- **Entry Scene**: `scenes/main.tscn` (`Node3D`) → `scripts/main.gd` (1,780 lines). Manages top-level modes (`TITLE`, `EXPLORE`, `CUTSCENE`, `COMBAT`, `MINIGAME`), 3D camera/physics/ground-probing, 5-member party followers, touch controls, all UI modals, and the turn-based combat controller.
- **Data & State (`scripts/core/`)**:
  - `GameDB` (`game_db.gd`, 710 lines): Central static database for 21 playable characters, signature attacks, enemies (7 archetypes + 4 multi-phase bosses), 23 locations, 15 quests, 9 treasures, 6 landmarks, 36 portals, NPCs, mini-games, and cutscenes.
  - `GameState` (`game_state.gd`, 330 lines): Progression engine (Lv 1–50 with milestone bonuses at Lv 10/20/30/40/50), 5-member active party (`MAX_PARTY=5`, `MAX_EQUIPPED_ATTACKS=4`), Safe Save v2 (`user://anu_v2_save.json` + `.bak` backup recovery + legacy v10 migration).
  - `AudioMgr` (`audio_mgr.gd`, 155 lines): 100% original procedural 16-bit WAV runtime synthesis (15 SFX + 5 looping world ambience beds; zero external audio assets).
  - `WorldBuilder` (`world_builder.gd`, 166 lines): Dispatches procedural decor and battle arenas across all 23 locations.
- **Combat (`scripts/combat/`)**:
  - `CombatSequencer` (`combat_sequencer.gd`, 258 lines): Reusable 7-stage procedural combat choreography + transformation sequences.
  - `CombatVFX` (`combat_vfx.gd`, 316 lines): Beams, Spirit Bomb, auras, telegraph rings, signature move VFX.
  - `CombatCamera` (`combat_camera.gd`, 130 lines): Enter, target tracking, camera shake, orbit, and exit lifecycle.
- **World Streaming & Builders (`scripts/world/`, `anu_worlds_v7/`)**:
  - `WorldStreamer` (`world_streamer.gd`, 168 lines): Distance-based chunk visibility culling and procedural primitive/MultiMesh helpers.
  - Franchise builders: `world_builder_op.gd`, `world_builder_naruto.gd`, `world_builder_dbz.gd`.
  - v7.0 world pipeline: `anu_worlds_v7/scenes/*.tscn`, `anu_worlds_v7/anu_stylized_water.gdshader`, `anu_worlds_v7/build_v7_worlds.gd`.
- **UI & Visuals**:
  - `scripts/minimap.gd` (78 lines), `scripts/fx_overlay.gd` (126 lines), `shaders/anime_outline.gdshader`.

### Key Technical Decisions
1. **GL Compatibility + Triplanar PBR**: Chosen for broad Android GPU compatibility. v7.0 worlds use 6-map v5.0 PBR materials (`assets/worlds/materials/*_v5_PBR.tres`), base-only trimesh collisions, and zero collisions on detail meshes.
2. **Three-Tier World Architecture**:
   - **8 upgraded v7.0 worlds** (`anu_worlds_v7/scenes/*.tscn`): `LOC_NEXUS`, `LOC_NAR_WAVES`, `LOC_OP_ARLONG`, `LOC_DB_WESTCITY`, `LOC_OP_FOOSHA`, `LOC_OP_ALABASTA`, `LOC_DB_NAMEK`, `LOC_OP_BARATIE`.
   - **1 preserved legacy GLB world**: `LOC_NAR_KONOHA` (`models/map_konoha.glb`, no `scene` field — kept untouched by design).
   - **14 procedural worlds** (`map: ""`): Built dynamically via `WorldBuilder` + franchise builders so all 23 atlas locations are playable in 3D.
3. **21-Character Hybrid Model Pipeline**:
   - **5 priority rigged heroes** (`models/hero_*.glb`, `priority: true`): Luffy, Zoro, Naruto, Kakashi, Goku.
   - **16 v9.0 character scenes** (`assets/characters/anu_v9/scenes/*.tscn` + `.glb`, `has_custom_model: true`, `rigged: false`): Nami, Sanji, Shanks, Whitebeard, Trafalgar Law, Sasuke, Sakura, Itachi, Gaara, Madara, Vegeta, Gohan, Piccolo, Frieza, Future Trunks, Android 18.
   - **6 boss GLBs** (`models/enemy_*.glb`): Buggy, Arlong, Zabuza, Itachi, Frieza, Cell.
4. **No External Audio / No Gradle Build**: Procedural WAVs avoid copyright/size overhead; `use_gradle_build=false` enables fast headless APK exports with standard Godot 4.3 templates.

---

## 3. Feature Status Matrix

### Implemented (Verified in Codebase)
- 23 playable 3D locations in `GameDB` with 36 connected portals, 9 treasure chests, 6 landmarks, 15 quests, and World Map fast travel.
- 8 v7.0 worlds with v4/v6 GLBs, v5.0 4K/2K PBR materials, baked NavMeshes, borders, spawn/portal markers, and water shader (5 aquatic worlds); `LOC_NAR_KONOHA` preserved.
- 21 playable characters in `GameDB` (all `has_custom_model: true`), Nakama-Dex browser, 5-member active party with live leader switching and 3D followers.
- Turn-based 3D combat loop: speed-ordered turns, guard, crits, signature attacks, transformations, 7 enemy archetypes, 4 multi-phase bosses (Buggy, Arlong, Zabuza, Perfect Cell), `CombatSequencer` choreography, `CombatVFX`, and `CombatCamera`.
- Lv 1–50 stat progression with milestone bonuses, Dragon Ball collection + Shenron wish, playable mini-games (e.g., Grand Line Anime Quiz), cutscenes, procedural `AudioMgr` (15 SFX + 5 ambience beds), Safe Save v2 with `.bak` recovery.
- Cloud dev/test/debug-APK environment (`.agents/environment.json`, `.agents/setup.sh`) and canonical headless QA suites (`verify_v12_evolution.gd`, `verify_v7_full_qa.gd`).

### Partially Implemented
- **Character animation & rigging**: 16 of 21 playable heroes (`assets/characters/anu_v9/`) have `"rigged": false` and rely on procedural rig/choreography transforms rather than skeletal animation clips.
- **World visual fidelity**: 14 of 23 locations are procedural geometry rather than v7.0 GLB/PBR scenes; `anu_worlds_v7/manifest.json` notes water heights/mobile collision optimization still benefit from tuning.
- **Automated QA coverage**: `verify_v12_evolution.gd` (16 checks) and `verify_v7_full_qa.gd` (43 checks) pass, but automated coverage is missing for: all 21 character scene loads, Lv 1–50 progression & combat math + `.bak` recovery (currently stuck in outdated `verify_v2_loop.gd`), full simulated combat turns, and tablet UI layout checks.
- **APK packaging hygiene**: `export_presets.cfg` excludes `worlds/anu_v3/*,scripts/tests/*`, but superseded `assets/worlds/anu_v2/*` and `assets/worlds/anu_v3/*` are still present and not excluded from export (inflating APK size to ~316 MB).

### Planned (Not Yet Implemented)
- Modernized combat/progression/character-scene automated regression suite (`M1`).
- Android tablet touch ergonomics, HUD scaling, triplanar height-map warning cleanup, and APK size optimization (`M2`).
- Skeletal rigging/animation upgrades for priority v9.0 characters (`M3`).
- Upgrading additional procedural locations to dedicated 3D environments and expanding chapter story missions/dialogue from archived production docs (`M4`/`M6`).
- Modularizing `scripts/main.gd` (1,780 lines) into focused UI/exploration/combat modules and retiring legacy files (`M5`).
- Out-of-band signed release APK pipeline (`M6`).

---

## 4. Known Bugs, Technical Debt & Limitations
1. **Triplanar height-map warning on export**: Godot logs `Height mapping is not supported on triplanar materials` on v5.0 PBR `.tres` materials (e.g., `Alabasta_Desert_City_v5_PBR.tres`). Functional, but noisy and wastes unused height map references on triplanar shaders.
2. **Headless exit resource/RID leak messages**: Running `verify_v7_full_qa.gd` prints Godot Dummy-renderer RID/ObjectDB leak errors at process exit because test-instantiated world scenes are not explicitly freed before `quit()`.
3. **Outdated legacy scripts & docs in repo**:
   - `scripts/game_data.gd` (`class_name ANUData`, 358 lines) is unused (zero references).
   - `scripts/tests/verify_v2_loop.gd` expects `playable_count == 5` (stale since v12 made all 23 playable); `verify_v3_worlds.gd` and `verify_v7_worlds.gd` are superseded by `verify_v7_full_qa.gd`.
   - `ASSET_REQUIREMENTS_v12.md` still lists 10 heroes as placeholders even though v9.0 GLBs/scenes were integrated in v14 (`has_custom_model: true`).
   - `ANU_Productiedocumentatie_v1.0.zip` contains 20 historical `.docx`/`.xlsx` design docs originally framed for a Unity vertical slice (reference only, not runtime source).
4. **Monolithic `scripts/main.gd`**: 1,780 lines combining UI construction, exploration physics, combat loop, cutscenes, and mini-games — edits require careful targeted inspection.
5. **Headless test limits**: Cloud VM tests use Godot's Dummy renderer (`--headless`), which validates scripts, scenes, materials, collisions, NavMeshes, and state logic, but cannot catch GPU shader artifacts, mobile FPS bottlenecks, or touch ergonomics — those require milestone real-device APK testing on the user's Android tablet.
6. **Release signing**: `export_presets.cfg` intentionally has empty release keystore fields; only debug APKs are generated in the cloud VM until an out-of-band release signing workflow is configured.
