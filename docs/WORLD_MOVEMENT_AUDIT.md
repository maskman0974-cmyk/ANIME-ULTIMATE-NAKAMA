# ANU — World Movement, Spawn, Collision & Interaction Audit

Comprehensive live physics audit and repair report covering all 10 named maps, Baratie ship accessibility, Nami quest interaction (`ST_OP_01`), and the player spawn/movement controller.

## 1. Systemic Root Causes Identified & Fixed (`scripts/main.gd`)
1. **Frame-0 Unsynced Physics Spawn (`_load_location`)**:
   - **Cause**: `_resolve_safe_spawn()` and `_snap_to_ground()` ran synchronously on the same frame `world_root.add_child(winst)` added the world's `StaticBody3D` colliders — before Godot 4.3 registered them into the physics BVH. Players could spawn at raw Y coordinates or slightly below/inside floors, causing `_can_step_to()` to block movement.
   - **Fix**: Added `_finalize_spawn_after_physics(seq, desired)` awaited after `get_tree().physics_frame` to re-run `_resolve_safe_spawn()` (with 4-direction torso clearance `_is_spawn_clear()` + radial fallback + `+0.02m` safe foot offset) and snap player, followers, NPCs, story objectives, portals, Dragon Balls, treasures, and camera against the real synced physics world.
2. **Character Model Foot Grounding (`_load_glb`)**:
   - **Cause**: Character models whose local mesh AABB had `min_y < -0.05` rendered partially below ground level.
   - **Fix**: Added `_compute_local_min_y()` auto-grounding wrapper in `_load_glb()` for character/NPC models so feet rest cleanly at local `y = 0.0`.
3. **Proximity Interaction Detection (`_process`)**:
   - **Cause**: 3D Euclidean `break` on first match could miss or shadow NPCs on raised ship decks/terraces.
   - **Fix**: Switched to closest-target selection using horizontal distance `< 4.8m` and vertical deck tolerance `< 3.2m`.
4. **Ramp/Step Traversal (`_can_step_to`)**:
   - Increased smooth ramp/step tolerance to `1.15m` with tangent wall-sliding (`Vector3.slide`) so steep boarding gangways (like Baratie) and city corners traverse cleanly without disabling collision.

## 2. Baratie Sea Restaurant — Priority Accessibility & Nami Quest Fix
- **Root Cause**: On `Baratie_Floating_Restaurant.tscn`, the Boarding Pier is at `z = +14..+18, Y = 1.20`, the Boarding Gangway climbs `z = +12 → +6` (`Y = 1.87 → 5.58`), and the open Front Dining Deck is at `z = +3.6..+6.8, Y = 5.45`. From `z = +2.0` to `-6.0`, the restaurant building is a solid closed mesh (`Y = 10..17.5`). Previously, `ST_OP_01` placed Sanji at `(0, 4.8, 0)`, Nami (`talk_nami_b`: `"Review Sea-Train charts with Nami"`) at `(-5, 4.8, -2)`, and `manifest_1` at `(5, 4.8, 2)` — all trapped **inside** the solid building.
- **Fixes Applied**:
  1. `tools/fix_baratie_deck_access.gd`: Added a level, solid walkable `FrontDiningDeck` (`19m × 3.4m`, `Y = 5.45`) and `GangwayLandingPad` under `WorldBase` (preserving `det_cols == 0`) and re-baked `NavigationRegion3D`.
  2. `scripts/story/story_db.gd` (`ST_OP_01`): Relocated Sanji to `(0.0, 5.5, 5.8)`, Nami (`talk_nami_b`) to `(-4.5, 5.5, 5.4)`, `manifest_1` to `(4.5, 5.5, 5.4)`, and `manifest_2` to `(2.8, 1.25, 14.0)`.

## 3. Per-Map Movement & Spawn Matrix (All 10 Audited Maps)

| # | Map | Spawn Pos | Ground Y | Free Dirs | Status |
|---|---|---|---|---|---|
| 1 | **Baratie Sea Restaurant** (`LOC_OP_BARATIE`) | `(0.00, 1.22, 14.80)` | `1.20` | 4/4 | **PASS** — Gangway → Front Dining Deck → Nami & Manifest 1 verified walkable; Nami dialogue & Save v2 persistence verified |
| 2 | **The Nexus Sky Citadel** (`LOC_NEXUS`) | `(0.00, -0.03, 16.00)` | `-0.05` | 4/4 | **PASS** — Post-physics spawn, jump, character switch & hub platforms verified |
| 3 | **Konohagakure** (`LOC_NAR_KONOHA`) | `(0.00, 0.79, 10.00)` | `0.77` | 4/4 | **PASS** — Protected `map_konoha.glb` baseline preserved; stairs & streets walkable |
| 4 | **Sunagakure** (`LOC_NAR_SUNA`) | `(0.00, 0.02, 56.00)` | `0.00` | 4/4 | **PASS** — Canyon gate, market & Kazekage plaza walkable |
| 5 | **Valley of the End** (`LOC_NAR_VALLEY`) | `(0.00, 0.02, 60.00)` | `0.00` | 4/4 | **PASS** — River basin & shrine paths walkable |
| 6 | **Enies Lobby** (`LOC_OP_ENIES`) | `(0.00, 0.02, 62.00)` | `0.00` | 4/4 | **PASS** — Pier → Courthouse → Bridge of Hesitation → Tower of Law walkable |
| 7 | **Sabaody Archipelago** (`LOC_OP_SABAODY`) | `(0.00, 0.16, 58.00)` | `0.14` | 4/4 | **PASS** — Grove 13 → Timber Boardwalk → Grove 1 walkable |
| 8 | **Marineford HQ** (`LOC_OP_MARINEFORD`) | `(0.00, 0.02, 62.00)` | `0.00` | 4/4 | **PASS** — Frozen Bay → Oris Plaza → Scaffold → Fortress walkable |
| 9 | **Dressrosa** (`LOC_OP_DRESSROSA`) | `(0.00, 0.02, 62.00)` | `0.00` | 4/4 | **PASS** — Harbor → Acacia Streets → Corrida Colosseum walkable |
| 10 | **Wano Country** (`LOC_OP_WANO`) | `(0.00, 0.02, 62.00)` | `0.00` | 4/4 | **PASS** — Torii Avenue → Flower Capital → Dragon Bridge → Summit walkable |
