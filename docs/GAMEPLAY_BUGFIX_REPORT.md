# Anime Ultimate Nakama (ANU) — Gameplay Bugfix & Map Navigation Audit Report

- **Branch**: `feat/gameplay-repair-cinematic-battle`
- **Engine**: Godot `4.3.stable.official.77dcf97d8` (`GL Compatibility`)
- **Automated Regression Suite**: `scripts/tests/verify_gameplay_fixes.gd` (`./tools/run_tests.sh gameplay` — **13 PASSED | 0 FAILED**) + `scripts/tests/verify_v7_full_qa.gd` (`./tools/run_tests.sh worlds` — **43 PASSED | 0 FAILED**)

---

## 1. Critical Gameplay Bugs Fixed

### Bug 1 — New Game Initial Spawn Freeze
- **Symptom (Android Tablet)**: Starting the game fresh and selecting **New Game** stalled during initial spawn, leaving the player unable to move or interact.
- **Root Cause**:
  1. `_start_new_game()` launched the opening cutscene via `_play_cutscene(...)`, whose completion callback loaded the starting world (`LOC_NEXUS`) without explicitly restoring `mode = "EXPLORE"`, clearing lingering modal/touch states, or snapping the exploration camera onto the freshly spawned leader.
  2. Initial spawn coordinates were not validated against physics ground geometry or water level on the first frame, risking invalid/floating initial placement when a scene finished loading.
- **Fix (`scripts/main.gd`)**:
  - Updated `_start_new_game()` and cutscene completion flow so `mode = "EXPLORE"`, HUD visibility, and player control are deterministically restored once the intro finishes.
  - Added `_close_all_modals()`, `_reset_input_state()`, `_resolve_safe_spawn()`, and `_snap_explore_camera()` so every world load (New Game, Continue, and Fast Travel) clears stale touch/modal locks, finds valid dry ground above `water_y`, initializes the 5-member party, and frames the camera immediately on the first playable frame.
- **Automated Verification**:
  - `New Game enters intro cutscene cleanly`
  - `New Game first playable frame ready` (`mode=EXPLORE`, `hud=true`, `pos=(0, -0.05, 16)`, `ground=true`, `cam_dist=11.0`)
  - `Player walks immediately after New Game spawn` (`moved=6.24m`)
  - `Repeated New Game + Continue save/load stays responsive`

### Bug 2 — Collecting Items Permanently Disables Movement
- **Symptom (Android Tablet)**: Picking up a Dragon Ball (or world collectible) permanently prevented the player from walking until fast-travelling to another map.
- **Root Cause**:
  1. **Fatal per-frame GDScript error**: When a collectible was picked up, its `Node3D` was queued for deletion (`queue_free()`), while its entry remained in `world_anim_items`. On the next frame in `_process()`, assigning the freed instance to a typed `var nd: Node3D` variable threw a fatal Godot 4.3 typed-assignment script error, aborting `_process()` before the player movement update ran.
  2. **Stuck virtual joystick / HUD pointer capture**: Banner HUD overlays and modal popups during pickup could swallow touch-release events, leaving `joy_touch_id` stuck in a pressed/locked state.
- **Fix (`scripts/main.gd`)**:
  - Updated the `world_anim_items` animation loop to read the untyped reference first, validate with `is_instance_valid()`, and prune freed entries cleanly before casting to `Node3D`.
  - Guarded item pickup and interaction callbacks (`_collect_dragon_ball`, treasure/interaction handlers) against re-entrant/overlapping triggers and ensured movement & input state always recover even if an interaction is cancelled or interrupted.
  - Set `MOUSE_FILTER_IGNORE` on non-interactive banner HUD overlays and added touch-release recovery when modals open or close so `joy_touch_id` and `joy_vec` always unlock cleanly.
- **Automated Verification**:
  - `Banner HUD ignores pointer events (never swallows touch release)`
  - `Collecting Dragon Ball restores immediate movement (post queue_free)` (`moved=4.88m`)
  - `Collecting Treasure Chest restores immediate movement (post queue_free)` (`moved=4.94m`)
  - `Cancelling/interrupting interaction restores movement` (`moved=4.87m`)
  - `Touch release during open modal unlocks joy_touch_id`

### Bug 3 — Map Navigation, Stairs & Baratie Sea Spawn
- **Symptoms (Android Tablet)**:
  - **Konoha (`LOC_NAR_KONOHA`)**: Player could not walk down/up central stairs, blocking access to large parts of the village.
  - **Baratie (`LOC_OP_BARATIE`)**: Player spawned in the ocean and had no walkable route onto the floating restaurant ship.
  - **Other Maps**: Scattered collectibles/portals clipped into terrain, railings, or shallow water; wall probes falsely blocked slopes and step risers.
- **Root Cause**:
  1. **Ground & wall probing (`scripts/main.gd`)**: `_can_step_to()` cast a horizontal wall ray at low body height *before* probing the destination floor height, causing stair risers, door lintels, and slight elevation steps to register as solid vertical walls.
  2. **Baratie geometry & spawn (`anu_worlds_v7/scenes/Baratie_Floating_Restaurant.tscn`)**: `PlayerSpawn` was positioned off the ship/under railing over the sea (`water_y = -0.5`), and the floating restaurant hull lacked a connected boarding pier, gangplank ramp, and deck bridge with static collision and baked NavMesh coverage.
  3. **Placement offsets (`scripts/core/game_db.gd`)**: Several spawns, portals, Dragon Balls, treasures, and NPCs across v7/legacy maps sat slightly below terrain or inside boundary obstacles.
- **Fixes Applied**:
  - **Movement & Stair Traversal (`scripts/main.gd`)**: Rewrote `_probe_ground()` and `_can_step_to()` to probe target ground elevation first, permit step-ups/downs up to `0.95m`, and cast the horizontal wall check at `max(cur_y, next_y) + 0.55m` so stair risers and low thresholds never act as invisible walls while preserving cliffs, solid walls, and deep water boundaries (`next_y <= water_y`).
  - **Baratie Boarding Infrastructure (`tools/fix_v7_world_navigation.gd` → `anu_worlds_v7/scenes/Baratie_Floating_Restaurant.tscn`)**: Added a wooden `BaratieBoardingAccess` pier, sloped gangplank ramp, and deck bridge under `WorldBase` using `Baratie_Floating_Restaurant_v5_PBR.tres` (preserving v7 `det_cols == 0` and v5 PBR checks), moved `PlayerSpawn` to dry pier `(0, 1.35, 14.8)`, rebaked NavMesh to **181 polygons**, raised `water_y` to `0.05` in `GameDB`, and relocated both Baratie portals onto the boarding pier (`(3.6, 1.2, 16.5)` and `(-3.6, 1.2, 16.5)`).
  - **Foosha Village (`anu_worlds_v7/scenes/Foosha_Village.tscn`)**: Relocated `PlayerSpawn` to dry open square `(0, 0.25, 9)` clear of dock props.
  - **World Interactable Relocations (`scripts/core/game_db.gd`)**: Relocated `LOC_OP_ARLONG` Nexus portal (`(-2.0, 1.65, 11.0)`), `MG_RAMEN` in Konoha (`(-17.0, 0.77, 9.0)`), `DB_1` Nexus (`(-10.0, 0.85, 8.0)`), `DB_3` Arlong (`(-13.0, 0.80, -7.0)`), `DB_6` West City (`(14.0, 0.0, 8.0)`), `TR_KONOHA_1` (`(21.0, 1.35, -15.0)`), and `TR_NAMEK_1` (`(-15.0, 0.10, 7.0)`).

---

## 2. Systematic 23-Map Navigation & Collision Audit

All 23 playable 3D locations in `GameDB.get_locations()` were audited and verified via `scripts/tests/verify_gameplay_fixes.gd` (dry spawn validation + immediate walkable movement) and `scripts/tests/verify_v7_full_qa.gd` (all 8 v7.0 scenes).

| # | Location ID | Map Name | Type | Spawn Status | Navigation / Collision Findings & Corrections |
| --- | --- | --- | --- | --- | --- |
| 1 | `LOC_NEXUS` | The Nexus Sky Citadel | v7.0 Scene | Valid dry ground | Spawn OK; `DB_1` shifted to `(-10.0, 0.85, 8.0)` onto clear plaza ground. |
| 2 | `LOC_NAR_KONOHA` | Konohagakure (Hidden Leaf) | Preserved GLB (`models/map_konoha.glb`) | Valid dry ground | **Fixed**: Central stairs now traversable both down (`Y=-0.56`) and up (`Y=0.77`) via rewritten `_probe_ground`/`_can_step_to`. Relocated `MG_RAMEN` & `TR_KONOHA_1`. Baseline `map_konoha.glb` preserved untouched. |
| 3 | `LOC_NAR_WAVES` | Land of Waves (Great Bridge) | v7.0 Scene | Valid dry ground | Bridge & coastal village dry spawn + NavMesh verified; v7 QA passed. |
| 4 | `LOC_NAR_CHUNIN` | Chunin Exams Stadium | Procedural 3D | Valid dry ground | Open arena floor & perimeter bounds verified; immediate movement OK. |
| 5 | `LOC_NAR_SUNA` | Sunagakure (Hidden Sand) | Procedural 3D | Valid dry ground | Canyon village ground & bounds verified; immediate movement OK. |
| 6 | `LOC_NAR_VALLEY` | Valley of the End | Procedural 3D | Valid dry ground | Dry bank above `water_y=-0.3` verified; immediate movement OK. |
| 7 | `LOC_NAR_KAGE` | Five Kage Summit & Shrine | Procedural 3D | Valid dry ground | Snow plaza & bounds verified; immediate movement OK. |
| 8 | `LOC_OP_FOOSHA` | Foosha Village | v7.0 Scene | Valid dry ground | **Fixed**: `PlayerSpawn` moved to `(0, 0.25, 9)` clear of dock props; v7 QA passed. |
| 9 | `LOC_OP_SHELLS` | Shells Town | Procedural 3D | Valid dry ground | Fortress courtyard & streets verified; immediate movement OK. |
| 10 | `LOC_OP_BARATIE` | Baratie Sea Restaurant | v7.0 Scene | Valid dry ground | **Fixed**: Added Boarding Pier, sloped Gangplank Ramp & Deck Bridge under `WorldBase`; moved `PlayerSpawn` to `(0, 1.35, 14.8)`; rebaked NavMesh (181 polys); raised `water_y=0.05` (sea stays unwalkable); relocated both portals to pier. Verified walking onto Main Dining Deck (`Y=4.75`, peak `5.58`) and back. |
| 11 | `LOC_OP_ARLONG` | Arlong Park | v7.0 Scene | Valid dry ground | **Fixed**: Relocated Nexus portal to `(-2.0, 1.65, 11.0)` and `DB_3` to `(-13.0, 0.80, -7.0)`; v7 QA passed. |
| 12 | `LOC_OP_ALABASTA` | Alabasta Kingdom | v7.0 Scene | Valid dry ground | Desert city spawn, dunes & NavMesh verified; v7 QA passed. |
| 13 | `LOC_OP_ENIES` | Enies Lobby | Procedural 3D | Valid dry ground | Dry bridge/courtyard spawn above `water_y=-3.0`; immediate movement OK. |
| 14 | `LOC_OP_SABAODY` | Sabaody Archipelago | Procedural 3D | Valid dry ground | Mangrove grove spawn & bounds verified; immediate movement OK. |
| 15 | `LOC_OP_MARINEFORD` | Marineford HQ | Procedural 3D | Valid dry ground | Oris Plaza battlefield spawn verified; immediate movement OK. |
| 16 | `LOC_OP_DRESSROSA` | Dressrosa | Procedural 3D | Valid dry ground | Terraces & Colosseum perimeter verified; immediate movement OK. |
| 17 | `LOC_OP_WANO` | Wano Country | Procedural 3D | Valid dry ground | Flower Capital avenue spawn verified; immediate movement OK. |
| 18 | `LOC_DB_PAOZU` | Mount Paozu | Procedural 3D | Valid dry ground | Mountain clearing above `water_y=-0.4` verified; immediate movement OK. |
| 19 | `LOC_DB_KAME` | Kame House Island | Procedural 3D | Valid dry ground | Tropical island beach spawn above `water_y=-0.5` verified; immediate movement OK. |
| 20 | `LOC_DB_WESTCITY` | West City & Capsule Corp | v7.0 Scene | Valid dry ground | **Fixed**: `DB_6` relocated to clear street surface `(14.0, 0.0, 8.0)`; v7 QA passed. |
| 21 | `LOC_DB_TOURNAMENT` | World Martial Arts Arena | Procedural 3D | Valid dry ground | Tenkaichi Budokai ring & grounds verified; immediate movement OK. |
| 22 | `LOC_DB_NAMEK` | Planet Namek | v7.0 Scene | Valid dry ground | **Fixed**: `TR_NAMEK_1` relocated to clear ground `(-15.0, 0.10, 7.0)`; v7 QA passed. |
| 23 | `LOC_DB_CELL_ARENA` | Cell Games Arena | Procedural 3D | Valid dry ground | Canyon plateau & arena ring verified; immediate movement OK. |

---

## 3. Files Changed (Phase 1)
- `scripts/main.gd` — New Game spawn flow, modal/touch state resets, freed-instance guard in `world_anim_items`, `_probe_ground()` / `_can_step_to()` stair & obstacle rewrite, `MOUSE_FILTER_IGNORE` on banners.
- `scripts/core/game_db.gd` — Baratie `water_y` & portal placement, plus relocated Arlong portal, Konoha Ramen NPC, `DB_1`/`DB_3`/`DB_6`, `TR_KONOHA_1`, `TR_NAMEK_1`.
- `anu_worlds_v7/scenes/Baratie_Floating_Restaurant.tscn` — Boarding pier, gangplank ramp, deck bridge, dry `PlayerSpawn`, rebaked NavMesh (`181` polygons).
- `anu_worlds_v7/scenes/Foosha_Village.tscn` — Dry `PlayerSpawn` at `(0, 0.25, 9)`.
- `tools/fix_v7_world_navigation.gd` — Reproducible Godot script that applies the Baratie and Foosha scene navigation fixes cleanly.
- `scripts/tests/verify_gameplay_fixes.gd` — Automated 13-check regression suite registered under `./tools/run_tests.sh gameplay`.
