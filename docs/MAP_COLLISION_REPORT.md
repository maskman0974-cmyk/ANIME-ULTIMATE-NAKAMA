# ANU — Map Collision, Spawn & Traversal Report (`v14.0.0-v21-world-overhaul`)

## 1. Movement & Collision Controller Upgrades (`scripts/main.gd`)
- **Smooth Tangent Wall-Sliding**: `_can_step_to()` now returns the blocking `wall_normal`, and `_process()` computes `Vector3.slide(wall_normal)` along walls when direct motion is blocked — preventing the player from snagging on Alabasta city corners, building walls, and narrow alleys.
- **Refined Ground & Step Probing**: Tightened horizontal wall probe clearance to `+ 0.38m` (reducing invisible-wall feel), refined walkable slope normal threshold to `>= 0.36`, and increased step-up tolerance to `0.98m` for reliable stair/ramp traversal in both directions.
- **Zero Regression on v7 Base-Only Collisions**: All 8 `anu_worlds_v7/scenes/*.tscn` preserve `det_cols == 0` (`verify_v7_full_qa.gd` 43/43).

## 2. Automated Multi-Waypoint Traversal Results (`scripts/tests/verify_world_overhaul.gd`)
Every priority map was loaded into a live Godot 4.3 physics world and probed step-by-step across streets, stairs, bridges, boardwalks, and elevated plazas:

| Map | Spawn Y (Dry) | Borders | NavMesh Polys | Multi-Waypoint Traversal | Notes |
|---|---|---|---|---|---|
| `LOC_OP_ARLONG` | `0.80m` | 4 | 926 | `12/12` (100%) | Central plaza + waterfront promenade |
| `LOC_OP_ALABASTA` | `0.55m` | 4 | 1008 | `15/15` (100%) | Boulevard N-S + wall-sliding around city blocks |
| `LOC_OP_ENIES` | `0.00m` | 4 | 819 | `59/59` (100%) | Pier → Courthouse → Bridge of Hesitation → Tower of Law |
| `LOC_OP_SABAODY` | `0.14m` | 4 | 988 | `52/52` (100%) | Grove 13 → Timber Boardwalk → Grove 1 Plaza |
| `LOC_OP_MARINEFORD` | `0.00m` | 4 | 597 | `57/57` (100%) | Frozen Bay → Oris Plaza → Execution Scaffold → Fortress |
| `LOC_OP_DRESSROSA` | `0.00m` | 4 | 640 | `52/52` (100%) | Harbor → Acacia Street → Corrida Colosseum Ring |
| `LOC_OP_WANO` | `0.00m` | 4 | 770 | `57/57` (100%) | Torii Avenue → Flower Capital → Dragon Bridge → Summit |
| `LOC_DB_PAOZU` | `0.09m` | 4 | 562 | `67/67` (100%) | Goku's Yard → Safe River Bridge → Pine Yard → Shrine |
| `LOC_DB_KAME` | `0.00m` | 4 | 836 | `90/90` (100%) | Kame House → West Sparring Sandbar ↔ East Beacon Pier |
| `LOC_DB_CELL_ARENA` | `0.40m` | 4 | 1022 | `49/49` (100%) | Plateau Spawn → Central Approach → Cell Games Ring |
