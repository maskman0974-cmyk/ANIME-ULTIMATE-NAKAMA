# ANU Next Update Report — Critical Fixes, Bleach Expansion & PS5 DualSense (`vc23`)

**Date**: 2026-12-27  
**Branch**: `feat/fixes-bleach-expansion-ps5-vc23`  
**Checkpoint Tag**: `checkpoint/pre-bleach-ps5-update` (`2231799`)  
**Engine**: Godot `4.3.stable.official.77dcf97d8` (`GL Compatibility`)  
**Android Build**: `ANU-v15.0.0-v24-bleach-dualsense-fixes-vc23-e4e2a99-debug.apk` (`com.anu.game`, `versionCode = 23`)

---

## 1. Critical Fixes (Priority 1 — Complete & Verified)

### A. Dynamic Battle Camera Redesign (`scripts/combat/combat_camera.gd`, `scripts/main.gd`)
- Added `CombatCamera.frame_battlefield(party_entries, enemy_entries, active_actor, snap)` which computes the live 3D bounding box (`AABB`) across all alive party members and alive enemies (accounting for multi-phase boss scale/height).
- Automatically scales camera distance (`11.8m–22.5m`), elevation (`4.2m–8.8m`), lateral 3/4 framing, and aspect-ratio-adjusted FOV (`48°–58°`) so the active character and all enemies remain clearly visible on any Android tablet aspect ratio without clipping or disappearing off-screen.
- Smoothly transitions into cinematic special-attack shots (`face_closeup`, `low_hero`, `beam_sweep`, `aerial`, `impact`, `ko_*`) and reliably returns to the dynamically framed battlefield overview (`set_overview()`).
- Verified scaling: `1v1_dist = 12.38m (FOV 48.0°)` -> `5v3 multi-boss dist = 17.04m (FOV 55.0°)`.

### B. Long-Battle Freeze Elimination (`scripts/combat/combat_sequencer.gd`, `scripts/main.gd`)
- Added `combat_session_id` generation tracking in `scripts/main.gd` (incremented on `_start_combat()` and `_finish_combat()`) guarding every async callback (`on_impact`, `on_complete`, victory/defeat timers, `SUPPORT`/`DEFENSIVE` enemy AI timers) so stale callbacks from ended battles can never corrupt state.
- Added idempotent once-only wrappers + hard fallback watchdog timers in both `CombatSequencer.play_attack_sequence()` and `CombatSequencer.play_transformation_sequence()` so stuck tweens, freed nodes, or missing callbacks automatically recover the attacker to `home_pos`, reset camera framing, and complete the turn cleanly.
- Added a live `combat_busy_elapsed` watchdog in `scripts/main.gd::_process()`, safe alive-enemy auto-retargeting in `_execute_hero_move()`, all-dead edge-case guards in `_next_turn()`, and a per-turn `vfx_root` child cap (`<= 28`) to prevent memory leaks during long multi-phase boss battles.

### C. Permanent Nexus Sky Citadel Collision Fix (`anu_worlds_v7/scenes/Nexus_Hub.tscn`, `tools/fix_nexus_collision.gd`)
- **Root Cause**: Godot 4.3's Android `.tscn -> .scn` binary exporter previously stripped nested `.glb` sub-scene colliders in `Nexus_Hub.tscn`, leaving only a single flat `GroundCollision` box (`72×0.6×72`) at `Y = -0.35`, causing players to fall through elevated stairs, platforms, and bridges.
- **Fix**: Removed the single giant `GroundCollision` box completely and replaced it with **208 real per-mesh `StaticBody3D` trimesh colliders (`15,090` triangles)** stored directly under `WorldGeometry/WorldColliders` (owned by the root scene so they 100% survive Android binary `.scn` export!), with a cleanly re-baked `NavigationRegion3D` (`58` polys).
- **Post-Export `.scn` Proof**: Exported Android binary `Nexus_Hub.scn` verified at `static_bodies = 212`, `concave_tris = 15,090`, `ray_hit = (0.00, -0.05, 16.00)`.

---

## 2. Bleach Characters (5 Playable Rigged & Animated Heroes — Complete & Verified)

Built via Blender Python (`tools/build_bleach_characters.py`) using the Zoro-benchmark sculpted & UV-painted v11 character pipeline, exported to `assets/characters/bleach_rigged/*.glb` and wrapped in `assets/characters/bleach_rigged/scenes/*.tscn`, with **25 authentic signature attacks** (4 core + 1 transformation bonus each) and dedicated 3D VFX in `CombatSequencer`:

| Character | ID | Tris | Bones | Blend Shapes | Clips | Unweighted | Transformation & Bonus Move |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Ichigo Kurosaki** | `CHAR_ICHIGO` | 3,150 | 35 | 9 | 17 | 0 | Bankai: Tensa Zangetsu (`ATK_MUGETSU`) |
| **Sosuke Aizen** | `CHAR_AIZEN` | 3,236 | 38 | 9 | 17 | 0 | Hogyoku Transcendence (`ATK_FRAGOR`) |
| **Grimmjow Jaegerjaquez** | `CHAR_GRIMMJOW` | 3,196 | 38 | 9 | 17 | 0 | Resurrección: Pantera (`ATK_DESGARRON`) |
| **Kisuke Urahara** | `CHAR_URAHARA` | 2,920 | 32 | 9 | 17 | 0 | Bankai: Kannonbiraki Benihime (`ATK_BENIHIME_RECONSTRUCT`) |
| **Kenpachi Zaraki** | `CHAR_KENPACHI` | 3,280 | 40 | 9 | 17 | 0 | Eyepatch Off: Nozarashi (`ATK_NOZARASHI_CLEAVE`) |

---

## 3. Bleach Maps (4 Konoha-Scale Explorable Worlds — Complete & Verified)

Built in Blender (`tools/build_bleach_maps.py`) and assembled in Godot (`tools/build_bleach_map_scenes.gd`) with top-level export-safe `WorldColliders`, GLES3 mobile-safe Filmic lighting (`shadow <= 58m`), 4 `WorldBorders`, `PlayerSpawn`, `PortalMarkers`, and baked `NavigationRegion3D`:

| World | Location ID | Exported `.scn` Tris | NavMesh Polys | Key Landmarks | Exported `.scn` `ray_hit` |
| :--- | :--- | :---: | :---: | :--- | :---: |
| **Karakura Town** | `LOC_BL_KARAKURA` | 2,832 | 502 | Kurosaki Clinic, Urahara Shop, Karakura High School, River Bridge | `(0.00, 0.05, 54.00)` **PASS** |
| **Seireitei (Soul Society)** | `LOC_BL_SEIREITEI` | 1,520 | 605 | Hakuto Gate, Sokyoku Hill, Senzaikyu Tower, 11th Div Barracks | `(0.00, 0.07, 58.00)` **PASS** |
| **Hueco Mundo & Las Noches** | `LOC_BL_HUECO` | 2,444 | 669 | Las Noches Dome Fortress, Twin Towers, Espada Plaza, Quartz Forest | `(0.00, 0.00, 54.00)` **PASS** |
| **Ichigo's Inner World** | `LOC_BL_INNER_WORLD` | 744 | 386 | Zangetsu's Rain Spire, Shattered Clocktower, Mirror Skywalk | `(0.00, 0.07, 54.00)` **PASS** |

---

## 4. Bleach Story Arcs & Portraits (4 Arcs, 12 Missions, 40 Portraits — Complete)

Implemented in `scripts/story/story_db_bleach.gd` (`StoryDBBleach`) and wired into `StoryManager` & `PortraitLibrary`:
1. **Bleach I: Substitute Soul Reaper** (`ST_BL_01`–`ST_BL_03`, Karakura Town) — Investigation, Hollow Surge combat, Reishi Crystal collection & Senkaimon puzzle (recruits Ichigo & Urahara).
2. **Bleach II: Soul Society Infiltration** (`ST_BL_04`–`ST_BL_06`, Seireitei) — Spirit Ward stealth infiltration, Senzaikyu Tower rescue/escort, and Captain Kenpachi multi-phase duel (recruits Kenpachi).
3. **Bleach III: Arrancar & Hueco Mundo** (`ST_BL_07`–`ST_BL_09`, Hueco Mundo) — Desert exploration & Cero clue investigation, Espada Pylon puzzle, and Grimmjow multi-phase boss showdown (recruits Grimmjow).
4. **Bleach IV: Inner World & Transcendence** (`ST_BL_10`–`ST_BL_12`, Ichigo's Inner World) — Rain Spire investigation, Hollow Zangetsu internal boss battle, and Sosuke Aizen Hogyoku Convergence Finale (recruits Aizen).
- **Portraits**: Generated 40 anime dialogue portraits (5 Bleach characters × 8 expressions) in `assets/portraits/{ichigo,aizen,grimmjow,urahara,kenpachi}/`.

---

## 5. PS5 DualSense Android Controller Support (`scripts/core/gamepad_controller.gd`, `scripts/main.gd`, `scripts/core/game_state.gd`)

- Uses Godot 4.3's native `InputEventJoypadMotion` / `InputEventJoypadButton` and `Input.joy_connection_changed` for Bluetooth & USB-C DualSense controllers on Android while keeping 100% of touchscreen controls functional.
- **Mappings**: Left stick (movement), Right stick (camera orbit), Cross (`✕`: jump / confirm / attack), Circle (`○`: back / cancel / guard), Square (`□`: interact / transform), Triangle (`△`: party menu / battle speed), L1/R1 (switch leader / cycle enemy target), L2/R2 (sprint), Options (pause / settings), Share (world map), D-Pad (combat move select).
- **Configurable & Persistent**: In-game Settings UI includes live Controller status, Enable/Disable toggle, Deadzone (`0.12–0.30`), and Stick Sensitivity (`0.7x–1.8x`), persisted safely in Save v2 (`GameState.settings`).

---

## 6. Automated Regression & Export Verification Results

- **Full 11-Suite Canonical Regression (`./tools/run_tests.sh all`)**: **270 PASSED | 0 FAILED**
  - Existing 10 suites (One Piece, Naruto, Dragon Ball Z, 16 v10 characters, 8 v7 worlds, 10 story maps, Baratie/Nami quest, Save v2, cinematic combat): **256 PASSED | 0 FAILED**
  - New V23 suite (`scripts/tests/verify_v23_bleach_fixes_dualsense.gd`): **14 PASSED | 0 FAILED**
- **Post-Export Android Binary `.scn` Verification**: **5/5 PASSED** (`Nexus_Hub`, `Karakura_Town`, `Seireitei`, `Hueco_Mundo`, `Ichigo_Inner_World`).

---

## 7. Android APK Deliverable (`vc23`) & Known Limitations

- **Filename**: `ANU-v15.0.0-v24-bleach-dualsense-fixes-vc23-e4e2a99-debug.apk`
- **Package / Version**: `com.anu.game` (`Anime Ultimate Nakama`) | `versionCode = 23` | `versionName = "15.0.0-v24-bleach-dualsense-fixes"`
- **Exact Size**: `340,520,485` bytes (`325M`)
- **APK SHA-256**: `46e688aa60084bf2dc86309ef9cb7ccedc76d8200b6451204dd857d83c2c4fb7`
- **Signature (`apksigner`)**: Verified (`CN=Android Debug`, `sdkVersion=21`, `targetSdkVersion=34`, `arm64-v8a` + `armeabi-v7a`).
- **Known Limitations**:
  - **Physical Hardware Testing**: No physical Android tablet or physical PS5 DualSense controller is attached to this Linux cloud VM. Automated tests verified Godot's gamepad API, deadzone/sensitivity math, button/axis routing across all game modes, and exported binary `.scn` colliders, but final real-device validation (Bluetooth/USB-C DualSense pairing + tablet touch/visual feel) must be performed on the user's Android tablet.
  - **Story Cutscene Backgrounds**: Bleach missions currently reuse existing high-res ANU cutscene backdrops alongside the 40 newly generated Bleach character portraits; custom Bleach-specific painted CGs can be added in a future visual polish pass.
