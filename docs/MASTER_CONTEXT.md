# Anime Ultimate Nakama (ANU) — Master Project Context

Concise technical reference for rapid session onboarding. Inspect target source files directly before editing.

---

## 1. Project Identity & Working Model
- **Title**: Anime Ultimate Nakama (single-player 3D anime crossover adventure RPG: One Piece × Naruto × Dragon Ball Z)
- **Engine**: **Godot `4.3-stable`** (`4.3.stable.official.77dcf97d8`), `GL Compatibility` renderer, ETC2/ASTC texture compression, `1280×720` landscape (`canvas_items`, `expand`).
- **Target Device**: Android (`com.anu.game`, `armeabi-v7a` + `arm64-v8a`, `versionCode 18`, `versionName 12.0.0-v16-story-expansion`, `use_gradle_build=false` in `export_presets.cfg`).
- **Environment**: Developed, tested, and built exclusively in the Antigravity cloud VM (`.agents/environment.json` + `.agents/setup.sh`). User tests on Android tablet/iPhone without local Godot. GitHub (`dev/anu-main`) is code source of truth; Google Drive is used for large backups and APK delivery.

---

## 2. Architecture & Key Technical Decisions

### Runtime Entry & Core Modules
- **Entry Scene**: `scenes/main.tscn` (`Node3D`) → `scripts/main.gd`. Manages top-level modes (`TITLE`, `EXPLORE`, `CUTSCENE`, `COMBAT`, `MINIGAME`), 3D camera/physics/stair-capable ground-probing (`_probe_ground`/`_can_step_to`), safe dry spawn resolution (`_resolve_safe_spawn`), 5-member party followers, touch controls (with modal touch-release recovery), portrait-driven dialogue & branching choices, 3D stealth patrols/escorts/puzzles, all UI modals (including Story Arc Tracker & Settings with Battle Speed), and the turn-based combat controller.
- **Story Expansion Engine (`scripts/story/`, `assets/portraits/`, `assets/worlds/anu_story_maps/`)**:
  - `StoryDB` (`story_db.gd`): Data-driven definitions for *The Shattered Nexus Saga* — 4 connected main story arcs (18 missions, ~104 min) + 6 optional side/secret-boss missions (~32 min) = **24 playable missions (~136 min estimated active gameplay)**, 14 expansion enemies/rivals/multi-phase bosses, and earned-only recruitment.
  - `StoryManager` (`story_manager.gd`): Tracks active/completed story missions, ordered puzzle validation, narrative choice flags, active engagement playtime (`⏱ MM:SS`, excluding loading/menus), and Save v2 backward-compatible serialization.
  - `PortraitLibrary` (`portrait_library.gd`): Lazy-loaded **16-texture LRU cache** serving **196 art-directed `256×256` anime portraits** (28 characters × 7 emotions) for all new AND legacy GameDB dialogues.
- **Data, State & Animation (`scripts/core/`)**:
  - `GameDB` (`game_db.gd`): Central static database for 21 playable characters (all `rigged: true`), 39 signature attacks, enemies (7 archetypes + 4 multi-phase bosses), 23 locations, 15 classic quests, 9 treasures, 6 landmarks, 36 portals, NPCs, mini-games, and cutscenes.
  - `GameState` (`game_state.gd`): Progression engine (Lv 1–50 with milestone bonuses at Lv 10/20/30/40/50), 5-member active party (`MAX_PARTY=5`, `MAX_EQUIPPED_ATTACKS=4`), persistent `settings["battle_speed"]` (`0.75x` Slow default, `1.0x`, `1.25x`, `1.5x`), `story: StoryManager`, Safe Save v2 (`user://anu_v2_save.json` + `.bak` backup recovery + legacy v10 migration).
  - `CharAnimController` (`char_anim_controller.gd`): Unified animation & facial blend-shape controller bridging the 16 v11 sculpted/rigged characters (17 clips + 9 blend shapes), 5 priority rigged heroes, and legacy pivot enemies with guaranteed fallbacks so missing clips never stall combat.
  - `AudioMgr` (`audio_mgr.gd`): 100% original procedural 16-bit WAV runtime synthesis (15 SFX + 5 looping world ambience beds).
  - `WorldBuilder` (`world_builder.gd`): Dispatches procedural decor and battle arenas across all 23 locations.
- **Dokkan-Style Cinematic Combat (`scripts/combat/`, `scripts/fx_overlay.gd`)**:
  - `CombatCinematic` (`combat_cinematic.gd`): Reusable 9-tier presentation classifier (`BASIC`, `HEAVY`, `SWORD`, `MARTIAL`, `ENERGY`, `AOE`, `TRANSFORM`, `ULTIMATE`, `BOSS`) driving camera framing, manga cut-in density, anticipation pauses, impact holds, hitstop, and shake.
  - `CombatSequencer` (`combat_sequencer.gd`): 12 distinct anime fight choreographies across all 39 GameDB attacks, 3 dramatic K.O. finishing blow styles (`camera_smash`, `sky_launch`, `crater_blast`), transformation sequences, enemy reaction shots, freed-node guards, and synchronized `CharAnimController` + Battle Speed playback.
  - `CombatVFX` (`combat_vfx.gd`): Speed-scaled signature 3D VFX (`_tw(host)`) for all 39 attacks.
  - `CombatCamera` (`combat_camera.gd`): 9+ cinematic shots (`face_closeup`, `low_hero`, `over_shoulder`, `side_on`, `enemy_reaction`, `wide_aoe`, `transform_orbit`, `ko_camera_smash`, `ko_sky_launch`), geometry/floor clip avoidance, tablet aspect-safe FOV, Dutch-tilt roll, hitstop, trauma shake, and speed-scaled smoothing.
  - `fx_overlay.gd`: Speed-scaled manga cut-in panels (`trigger_manga_cutin`), speedlines, combo counter, impact flashes, K.O. overlays, floating damage numbers, and `clear_all()`.
- **World Streaming & Builders (`scripts/world/`, `anu_worlds_v7/`, `assets/worlds/anu_story_maps/`)**:
  - `WorldStreamer`, franchise builders (`world_builder_op/naruto/dbz.gd`), 8 v7.0 world scenes (`anu_worlds_v7/scenes/*.tscn`), and **3 Konoha-scale story worlds** (`Enies_Lobby.tscn` 688 nav polys, `Sunagakure.tscn` 987 nav polys, `Cell_Games_Plateau.tscn` 749 nav polys).

### Key Technical Decisions
1. **GL Compatibility + Triplanar PBR**: Broad Android GPU compatibility; v7.0 worlds use 6-map v5.0 PBR materials, base-only collisions, and `det_cols == 0`; story maps use mobile-safe `58m` shadow distance and tiled `512×512` PNGs.
2. **Four-Tier World Architecture**: 8 v7.0 worlds + 3 Konoha-scale story worlds (`LOC_OP_ENIES`, `LOC_NAR_SUNA`, `LOC_DB_CELL_ARENA`) + 1 preserved legacy GLB (`LOC_NAR_KONOHA`) + 11 procedural playable 3D worlds (23 total).
3. **21-Character Rigged Pipeline** (see `docs/CHARACTER_PRODUCTION_REPORT.md` & `docs/CHARACTER_VISUAL_QUALITY_REPORT.md`):
   - **5 priority rigged heroes** (`models/hero_*.glb`, `priority: true`): Luffy, Zoro (internal visual benchmark: 5,547 tris, 18 surfaces), Naruto, Kakashi, Goku — preserved intact.
   - **16 v11 sculpted, textured, rigged & animated characters** (`assets/characters/anu_v10_rigged/*.glb` + painted `*_face.png`/`*_outfit.png` + `scenes/*.tscn`, `rigged: true`): 1 unified skinned mesh (`2,860–3,396` tris, ~72% lighter than v10; `9–16` surfaces, avg `12.8`), 31–38 bones, 9 facial blend shapes, 17 animation clips each. Immutable unrigged backups preserved in `assets/characters/anu_v9/` (excluded from Android APK export).
   - **6 legacy boss GLBs** (`models/enemy_*.glb`): Buggy, Arlong, Zabuza, Itachi, Frieza, Cell.

---

## 3. Feature Status Matrix

### Implemented (Verified in Codebase)
- **Major Story Content Expansion (`docs/STORY_EXPANSION_CONTENT_REPORT.md`)**: *The Shattered Nexus Saga* — 4 connected main story arcs (18 missions, ~104 min) + 6 optional side/secret-boss missions (~32 min) = 24 playable missions (~136 min estimated), 3 Konoha-scale playable maps (`Enies_Lobby`, `Sunagakure`, `Cell_Games_Plateau`), 196 anime dialogue portraits (28 characters × 7 emotions) upgrading both new & existing dialogues, branching choices, stealth patrols, escort runs, ordered puzzles, active playtime tracking, and earned-only recruitment.
- **Critical tablet gameplay bugfixes** (`docs/GAMEPLAY_BUGFIX_REPORT.md`): Reliable New Game initial spawn & camera framing, freed-instance guard + touch-release recovery so item pickups never lock movement, stair-capable ground/wall probing fixing Konoha central stairs, Baratie boarding pier/gangplank/deck bridge + dry spawn + 181-poly NavMesh, and 23-map dry spawn audit.
- **All 21 playable characters rigged, animated & visually upgraded** (`docs/CHARACTER_VISUAL_QUALITY_REPORT.md`): 5 priority heroes + 16 v11 canonical sculpted/textured characters (including Nami's Clima-Tact and Piccolo's antennae) with 17 clips & 9 facial morph targets each.
- **Tiered Dokkan-style cinematic combat & Battle Speed** (`docs/CINEMATIC_BATTLE_DESIGN.md`): `CombatCinematic` 9-tier presentation profiles, `CombatCamera` geometry-safe shots & tablet aspect FOV, manga cut-in panels + speedlines, enemy reaction shots, 12 fight choreographies across 39 attacks, 3 K.O. finishers, and persistent **Battle Speed** (`0.75x` default, `1.0x`, `1.25x`, `1.5x`) strictly separated from gameplay damage/turn math.
- 23 playable 3D locations, 36 portals, 9 treasures, 6 landmarks, 15 classic quests + 24 story expansion missions, World Map fast travel, Nakama-Dex, 5-member party switching, Lv 1–50 progression, Dragon Balls/Shenron, mini-games, procedural audio, Safe Save v2 + `.bak` recovery.
- Full 7-suite canonical QA harness (`./tools/run_tests.sh all`: **210 automated checks** across `core`, `chars`, `combat`, `worlds`, `gameplay`, `cinematic`, `story`).

### Partially Implemented
- **Character hand-sculpted detail vs. Zoro benchmark**: v11 characters are procedurally sculpted and texture-painted in Blender Python; they are canonically recognizable and well within mobile budgets, though fine cloth creases/hands remain simpler than Zoro's hand-authored mesh, and Frieza reads pale under flat lighting.
- **Facial topology & lip-sync**: 16 characters have 5 facial bones + 9 blend shapes on eye/pupil/brow/mouth geometry, without sculpted eyelid/lip viseme loops.
- **World visual fidelity**: 14 of 23 locations remain procedural; `assets/worlds/anu_v2/*` and `assets/worlds/anu_v3/*` remain in repo pending M2 cleanup.

### Planned
- Real-device Android tablet playtest of `versionCode 17` (`11.0.0-v15-gameplay-cinematic`) + APK size cleanup (triplanar height-map warnings & legacy `anu_v2`/`anu_v3` export exclusion in `M2`).
- Combat balance tuning & procedural world upgrades (`M3`/`M4`).
- Modularizing monolithic `scripts/main.gd` (`M5`) and out-of-band release signing (`M6`).

---

## 4. Known Bugs, Technical Debt & Limitations
1. **Triplanar height-map warning on export**: Godot logs `Height mapping is not supported on triplanar materials` on v5.0 PBR `.tres` materials (queued in M2).
2. **Headless exit RID/ObjectDB leak logs**: `verify_v7_full_qa.gd` prints Dummy-renderer leak errors on process exit (queued in M2).
3. **Legacy files kept untouched**: `scripts/game_data.gd`, `worlds/anu_v3/`, `assets/worlds/anu_v2/`, `assets/worlds/anu_v3/`, `assets/characters/anu_v9/` (immutable backups), `ASSET_REQUIREMENTS_v12.md`, `ANU_Productiedocumentatie_v1.0.zip`.
4. **Monolithic `scripts/main.gd`**: ~1,900 lines combining UI, exploration, and combat orchestration (queued in M5).
5. **Headless GPU & touch limits**: Cloud VM QA validates logic, spawns, stairs, pickups, rigging, combat tiers, and Battle Speed headlessly; real Android tablet testing is required to confirm mobile GPU FPS, touch ergonomics, character readability, and manga cut-in framing on hardware.
6. **Release signing**: `export_presets.cfg` intentionally keeps release keystore fields blank; cloud builds emit debug-signed APKs until M6.

