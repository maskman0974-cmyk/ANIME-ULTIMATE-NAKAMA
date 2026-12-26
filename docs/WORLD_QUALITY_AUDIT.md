# ANU — World Quality & Playability Audit (`v14.0.0-v21-world-overhaul`)

Comprehensive audit of all **23/23 World Map destinations** in `GameDB.get_locations()`, performed against the `LOC_NAR_KONOHA` (`models/map_konoha.glb`) environment benchmark and Android `GL Compatibility` (GLES3) rendering rules.

## 1. Root Causes Found in Real Android Tablet Testing
1. **Severe Overexposure / Washed-Out White Surfaces (Enies Lobby, Marineford HQ, v7 scenes)**:
   - `scripts/main.gd` defaulted to `TONE_MAPPER_LINEAR`, `sun.light_energy = 1.60`, `ambient_light_energy = 1.02`.
   - V7 scenes enabled `glow_enabled = true` with `KeyLight = 1.35..1.48`, `FillLight = 0.52`, `ambient_light_energy = 0.58`.
   - Story map scenes used `AMBIENT_SOURCE_SKY` (`0.65..0.70`) + `KeyLight = 1.35..1.45` on near-white marble/ice albedos (`0.88–0.96`), clipping to pure white on Android GLES3.
   - **Fix**: Global Filmic tonemap calibration (`TONE_MAPPER_FILMIC`, `tonemap_exposure = 0.84–0.86`, `tonemap_white = 1.48`, `glow_enabled = false`, `AMBIENT_SOURCE_COLOR` `<= 0.42`, `KeyLight <= 1.05`, `FillLight <= 0.25`) enforced both in baked `.tscn` scenes and via runtime clamp in `scripts/main.gd::_load_location()`, plus lowered mid-value calibrated marble/ice/stone textures.
2. **Restricted Movement Around Buildings & Tight Alleys (Alabasta, Arlong Park)**:
   - Straight-stop wall raycasts snagged the player on angled corners and dense city blocks.
   - **Fix**: Added smooth tangent **wall-sliding** (`Vector3.slide` on `wall_normal`), tighter wall clearance (`0.38m`), refined slope/step tolerances (`normal >= 0.36`, step `0.98m`), and grounded visual-only boulevard/courtyard polish in `Alabasta_Desert_City.tscn` and `Arlong_Park.tscn`.
3. **Empty Procedural Maps & Missing Playable Content**:
   - `LOC_OP_SABAODY`, `LOC_OP_DRESSROSA`, `LOC_DB_PAOZU`, and `LOC_DB_KAME` previously fell back to small empty procedural ground planes with 0 missions. `LOC_NAR_KAGE` and `LOC_DB_TOURNAMENT` also had 0 missions.
   - **Fix**: Built 4 brand-new Konoha-scale Blender + Godot `.tscn` worlds (`Sabaody_Archipelago`, `Dressrosa`, `Mount_Paozu`, `Kame_House_Island`) with baked NavMeshes (`562–988` polys) and added 8 playable world missions in `scripts/story/story_db_world_overhaul.gd` so **23/23 destinations** have active gameplay.

## 2. 23-Destination Production Inventory

| # | Location ID | Name | Scene / Source | Lighting & Exposure | NavMesh Polys | Status |
|---|---|---|---|---|---|---|
| 1 | `LOC_NEXUS` | Anime Nexus Hub | `anu_worlds_v7/scenes/Nexus_Hub.tscn` | Filmic 0.84, glow off | 1097 | **PASS** |
| 2 | `LOC_NAR_KONOHA` | Konoha (Reference Benchmark) | `models/map_konoha.glb` (protected) | Filmic 0.86, glow off | Runtime | **PASS (Benchmark)** |
| 3 | `LOC_NAR_WAVES` | Land of Waves | `anu_worlds_v7/scenes/Land_of_Waves.tscn` | Filmic 0.84, glow off | 1450 | **PASS** |
| 4 | `LOC_NAR_SUNA` | Sunagakure | `assets/worlds/anu_story_maps/scenes/Sunagakure.tscn` | Filmic 0.84, glow off | 840+ | **PASS** |
| 5 | `LOC_NAR_VALLEY` | Valley of the End | `assets/worlds/anu_story_maps/scenes/Valley_of_the_End.tscn` | Filmic 0.84, glow off | 600+ | **PASS** |
| 6 | `LOC_NAR_CHUNIN` | Chunin Exam Arena | Procedural Arena + Missions | Filmic 0.86, glow off | Procedural | **PASS (Arena)** |
| 7 | `LOC_NAR_KAGE` | Five Kage Summit | Procedural Hall + New Mission `WO_KAGE_01` | Filmic 0.86, glow off | Procedural | **PASS (Arena)** |
| 8 | `LOC_OP_FOOSHA` | Foosha Village | `anu_worlds_v7/scenes/Foosha_Village.tscn` | Filmic 0.84, glow off | 837 | **PASS** |
| 9 | `LOC_OP_SHELLS` | Shells Town | Procedural + Base Quests | Filmic 0.86, glow off | Procedural | **PASS (Story)** |
| 10 | `LOC_OP_BARATIE` | Baratie Floating Restaurant | `anu_worlds_v7/scenes/Baratie_Floating_Restaurant.tscn` | Filmic 0.84, glow off | 181 | **PASS** |
| 11 | `LOC_OP_ARLONG` | Arlong Park | `anu_worlds_v7/scenes/Arlong_Park.tscn` (Polished) | Filmic 0.84, glow off | 926 | **PASS** |
| 12 | `LOC_OP_ALABASTA` | Alabasta Kingdom | `anu_worlds_v7/scenes/Alabasta_Desert_City.tscn` (Polished) | Filmic 0.84, glow off | 1008 | **PASS** |
| 13 | `LOC_OP_ENIES` | Enies Lobby | `assets/worlds/anu_story_maps/scenes/Enies_Lobby.tscn` (Overhauled) | Filmic 0.84, glow off | 819 | **PASS** |
| 14 | `LOC_OP_SABAODY` | Sabaody Archipelago | `assets/worlds/anu_story_maps/scenes/Sabaody_Archipelago.tscn` (NEW) | Filmic 0.84, glow off | 988 | **PASS** |
| 15 | `LOC_OP_MARINEFORD` | Marineford HQ | `assets/worlds/anu_story_maps/scenes/Marineford_HQ.tscn` (Overhauled) | Filmic 0.84, glow off | 597 | **PASS** |
| 16 | `LOC_OP_DRESSROSA` | Dressrosa | `assets/worlds/anu_story_maps/scenes/Dressrosa.tscn` (NEW) | Filmic 0.84, glow off | 640 | **PASS** |
| 17 | `LOC_OP_WANO` | Wano Country | `assets/worlds/anu_story_maps/scenes/Wano_Country.tscn` (Overhauled) | Filmic 0.84, glow off | 770 | **PASS** |
| 18 | `LOC_DB_WESTCITY` | West City & Capsule Corp | `anu_worlds_v7/scenes/West_City.tscn` | Filmic 0.84, glow off | 540 | **PASS** |
| 19 | `LOC_DB_PAOZU` | Mount Paozu | `assets/worlds/anu_story_maps/scenes/Mount_Paozu.tscn` (NEW) | Filmic 0.84, glow off | 562 | **PASS** |
| 20 | `LOC_DB_KAME` | Kame House Island | `assets/worlds/anu_story_maps/scenes/Kame_House_Island.tscn` (NEW) | Filmic 0.84, glow off | 836 | **PASS** |
| 21 | `LOC_DB_TOURNAMENT` | World Martial Arts Arena | Procedural Arena + New Mission `WO_TOURNAMENT_01` | Filmic 0.86, glow off | Procedural | **PASS (Arena)** |
| 22 | `LOC_DB_NAMEK` | Planet Namek | `anu_worlds_v7/scenes/Namek_Landscape.tscn` | Filmic 0.84, glow off | 1162 | **PASS** |
| 23 | `LOC_DB_CELL_ARENA` | Cell Games Plateau | `assets/worlds/anu_story_maps/scenes/Cell_Games_Plateau.tscn` (Overhauled) | Filmic 0.84, glow off | 1022 | **PASS** |
