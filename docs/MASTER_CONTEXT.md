# Anime Ultimate Nakama (ANU) — Master Project Context

Concise technical reference for rapid session onboarding. Inspect target source files directly before editing.

---

## 1. Project Identity & Working Model
- **Title**: Anime Ultimate Nakama (single-player 3D anime crossover adventure RPG: One Piece × Naruto × Dragon Ball Z)
- **Engine**: **Godot `4.3-stable`** (`4.3.stable.official.77dcf97d8`), `GL Compatibility` renderer, ETC2/ASTC texture compression, `1280×720` landscape (`canvas_items`, `expand`).
- **Target Device**: Android (`com.anu.game`, `armeabi-v7a` + `arm64-v8a`, `versionCode 16`, `versionName 10.0.0-v14-rigged-dokkan`, `use_gradle_build=false` in `export_presets.cfg`).
- **Environment**: Developed, tested, and built exclusively in the Antigravity cloud VM (`.agents/environment.json` + `.agents/setup.sh`). User tests on Android tablet/iPhone without local Godot. GitHub (`dev/anu-main`) is code source of truth; Google Drive is used for large backups and APK delivery.

---

## 2. Architecture & Key Technical Decisions

### Runtime Entry & Core Modules
- **Entry Scene**: `scenes/main.tscn` (`Node3D`) → `scripts/main.gd`. Manages top-level modes (`TITLE`, `EXPLORE`, `CUTSCENE`, `COMBAT`, `MINIGAME`), 3D camera/physics/ground-probing, 5-member party followers, touch controls, all UI modals, and the turn-based combat controller.
- **Data, State & Animation (`scripts/core/`)**:
  - `GameDB` (`game_db.gd`): Central static database for 21 playable characters (all `rigged: true`), 39 signature attacks, enemies (7 archetypes + 4 multi-phase bosses), 23 locations, 15 quests, 9 treasures, 6 landmarks, 36 portals, NPCs, mini-games, and cutscenes.
  - `GameState` (`game_state.gd`): Progression engine (Lv 1–50 with milestone bonuses at Lv 10/20/30/40/50), 5-member active party (`MAX_PARTY=5`, `MAX_EQUIPPED_ATTACKS=4`), Safe Save v2 (`user://anu_v2_save.json` + `.bak` backup recovery + legacy v10 migration).
  - `CharAnimController` (`char_anim_controller.gd`): Unified animation & facial blend-shape controller bridging the 16 v10.0 rigged characters (17 clips + 9 blend shapes), 5 priority rigged heroes, and legacy pivot enemies with guaranteed fallbacks so missing clips never stall combat.
  - `AudioMgr` (`audio_mgr.gd`): 100% original procedural 16-bit WAV runtime synthesis (15 SFX + 5 looping world ambience beds).
  - `WorldBuilder` (`world_builder.gd`): Dispatches procedural decor and battle arenas across all 23 locations.
- **Dokkan-Style Combat (`scripts/combat/`, `scripts/fx_overlay.gd`)**:
  - `CombatSequencer` (`combat_sequencer.gd`): 12 distinct anime fight choreographies across all 39 GameDB attacks, 3 dramatic K.O. finishing blow styles (`camera_smash`, `sky_launch`, `crater_blast`), transformation sequences, and synchronized `CharAnimController` character clips & expressions.
  - `CombatVFX` (`combat_vfx.gd`): Signature 3D VFX for all 39 attacks (afterimages, K.O. shockwaves, beams, Spirit Bomb, Haki cleave, Gura quake, ROOM dome, Amaterasu, sand tsunami, sky meteor, etc.).
  - `CombatCamera` (`combat_camera.gd`): 3/4 diagonal anime framing, Dutch-tilt roll, cut-in close-ups, dash/aerial/beam tracking, hitstop freeze, trauma shake, and K.O. camera-smash / sky-launch angles.
  - `fx_overlay.gd`: Dokkan diagonal super-attack cut-in banners, combo hit counter, impact flash frames, K.O. finish overlays, and floating damage numbers.
- **World Streaming & Builders (`scripts/world/`, `anu_worlds_v7/`)**:
  - `WorldStreamer`, franchise builders (`world_builder_op/naruto/dbz.gd`), and 8 v7.0 world scenes (`anu_worlds_v7/scenes/*.tscn`) + stylized water shader.

### Key Technical Decisions
1. **GL Compatibility + Triplanar PBR**: Broad Android GPU compatibility; v7.0 worlds use 6-map v5.0 PBR materials, base-only collisions, and `det_cols == 0`.
2. **Three-Tier World Architecture**: 8 v7.0 worlds + 1 preserved legacy GLB (`LOC_NAR_KONOHA`) + 14 procedural playable 3D worlds.
3. **21-Character Rigged Pipeline** (see `docs/CHARACTER_PRODUCTION_REPORT.md`):
   - **5 priority rigged heroes** (`models/hero_*.glb`, `priority: true`): Luffy, Zoro, Naruto, Kakashi, Goku — preserved intact.
   - **16 v10.0 rigged & animated characters** (`assets/characters/anu_v10_rigged/*.glb` + `scenes/*.tscn`, `rigged: true`): 1 unified skinned mesh (`-57.7%` triangles, `~75%` fewer draw calls), 29–37 bones, 9 facial blend shapes, 17 animation clips each. Immutable unrigged backups preserved in `assets/characters/anu_v9/` (excluded from Android APK export).
   - **6 legacy boss GLBs** (`models/enemy_*.glb`): Buggy, Arlong, Zabuza, Itachi, Frieza, Cell.

---

## 3. Feature Status Matrix

### Implemented (Verified in Codebase)
- All **21 playable characters fully rigged & animated** (5 priority heroes + 16 v10.0 rigged characters with 17 clips & 9 facial morph targets each), wired into `GameDB`, Party, Exploration, NPCs, Enemies, and Combat via `CharAnimController`.
- **Dokkan-style 3D cinematic combat**: 3/4 angled `CombatCamera` with Dutch tilt/hitstop/K.O. angles (fixing the legacy static camera override in `main.gd`), 12 fight choreographies across all 39 GameDB attacks, 3 K.O. finishers, transformations, 7 enemy archetypes, and 4 multi-phase bosses.
- 23 playable 3D locations (8 v7.0 + preserved Konoha + 14 procedural), 36 portals, 9 treasures, 6 landmarks, 15 quests, World Map fast travel, Nakama-Dex, 5-member party switching, Lv 1–50 progression, Dragon Balls/Shenron, mini-games, procedural audio, Safe Save v2 + `.bak` recovery.
- Full 4-suite canonical QA harness (`./tools/run_tests.sh all`: **171 automated checks**) + Blender character production pipeline (`tools/rig_and_animate_characters.py`).

### Partially Implemented
- **Facial topology & lip-sync**: 16 v10 characters have functional 5-bone + 9-blend-shape facial controls on dedicated eye/pupil/brow/mouth geometry, but stylized head spheres lack sculpted eyelid/lip topology for full speech lip-sync.
- **Character source accessories**: Nami's source v9 GLB omits a Clima-Tact mesh and Piccolo's uses a dark turban/head cap without separate antennae meshes (preserved faithfully without fabricating geometry).
- **World visual fidelity**: 14 of 23 locations remain procedural; `assets/worlds/anu_v2/*` and `assets/worlds/anu_v3/*` remain in repo pending M2 cleanup.

### Planned
- Real-device Android tablet UX/touch/FPS verification & legacy world-pack export exclusion (`M2`).
- Combat pacing/balance polish & procedural world upgrades (`M3`/`M4`).
- Modularizing monolithic `scripts/main.gd` (`M5`) and out-of-band release signing (`M6`).

---

## 4. Known Bugs, Technical Debt & Limitations
1. **Triplanar height-map warning on export**: Godot logs `Height mapping is not supported on triplanar materials` on v5.0 PBR `.tres` materials (queued in M2).
2. **Headless exit RID/ObjectDB leak logs**: `verify_v7_full_qa.gd` prints Dummy-renderer leak errors on process exit (queued in M2).
3. **Legacy files kept untouched**: `scripts/game_data.gd`, `worlds/anu_v3/`, `assets/worlds/anu_v2/`, `assets/worlds/anu_v3/`, `assets/characters/anu_v9/` (immutable backups), `ASSET_REQUIREMENTS_v12.md`, `ANU_Productiedocumentatie_v1.0.zip`.
4. **Monolithic `scripts/main.gd`**: ~1,775 lines combining UI, exploration, and combat orchestration (queued in M5).
5. **Headless GPU & touch limits**: Cloud VM QA validates logic/scenes/rigging/VFX/perf budgets headlessly, but real Android tablet playtesting is still required to confirm mobile GPU shader FPS, touch ergonomics, and K.O. camera framing on screen.
6. **Release signing**: `export_presets.cfg` intentionally keeps release keystore fields blank; cloud builds emit debug-signed APKs until M6.
