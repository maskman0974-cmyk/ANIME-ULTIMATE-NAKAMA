# Anime Ultimate Nakama (ANU) — Legacy Map & Asset Cleanup Report (V2.0)

- **Branch**: `feat/story-expansion-v2-progression-evolution`
- **Checkpoint Before Cleanup**: `checkpoint/pre-expansion-v2-vc18` (`b1f0caa`)
- **Verification**: Full reference scan (`rg`) + `./tools/run_tests.sh core` (16/16) + `./tools/run_tests.sh worlds` (43/43) + full regression suite.

---

## 1. Canonical Map Inventory (Before & After Cleanup)

| World / Map | Production Scene / Asset | Superseded Legacy Assets | Active? | Safe to Remove Legacy? |
| --- | --- | --- | --- | --- |
| The Nexus Sky Citadel | `anu_worlds_v7/scenes/Nexus_Hub.tscn` | `assets/worlds/anu_v2/Nexus_Hub.glb`, `worlds/anu_v3/Nexus_Hub.tscn`, `assets/worlds/anu_v3/textures/nexus_*` | Yes | **Yes — Removed** |
| Foosha Village | `anu_worlds_v7/scenes/Foosha_Village.tscn` | `assets/worlds/anu_v2/Foosha_Village.glb`, `worlds/anu_v3/Foosha_Village.tscn`, `assets/worlds/anu_v3/textures/foosha_*` | Yes | **Yes — Removed** |
| Baratie Sea Restaurant | `anu_worlds_v7/scenes/Baratie_Floating_Restaurant.tscn` | `assets/worlds/anu_v2/Baratie_Floating_Restaurant.glb`, `worlds/anu_v3/Baratie_Floating_Restaurant.tscn`, `assets/worlds/anu_v3/textures/baratie_*` | Yes | **Yes — Removed** |
| Arlong Park | `anu_worlds_v7/scenes/Arlong_Park.tscn` | `assets/worlds/anu_v2/Arlong_Park.glb`, `worlds/anu_v3/Arlong_Park.tscn`, `assets/worlds/anu_v3/textures/arlong_*` | Yes | **Yes — Removed** |
| Alabasta Kingdom | `anu_worlds_v7/scenes/Alabasta_Desert_City.tscn` | `assets/worlds/anu_v2/Alabasta_Desert_City.glb`, `worlds/anu_v3/Alabasta_Desert_City.tscn`, `assets/worlds/anu_v3/textures/alabasta_*` | Yes | **Yes — Removed** |
| Land of Waves | `anu_worlds_v7/scenes/Land_of_Waves.tscn` | `assets/worlds/anu_v2/Land_of_Waves.glb`, `worlds/anu_v3/Land_of_Waves.tscn`, `assets/worlds/anu_v3/textures/waves_*` | Yes | **Yes — Removed** |
| West City & Capsule Corp | `anu_worlds_v7/scenes/West_City.tscn` | `assets/worlds/anu_v2/West_City.glb`, `worlds/anu_v3/West_City.tscn`, `assets/worlds/anu_v3/textures/west_city_*` | Yes | **Yes — Removed** |
| Planet Namek | `anu_worlds_v7/scenes/Namek_Landscape.tscn` | `assets/worlds/anu_v2/Namek_Landscape.glb`, `worlds/anu_v3/Namek_Landscape.tscn`, `assets/worlds/anu_v3/textures/namek_*` | Yes | **Yes — Removed** |
| Konohagakure (Benchmark) | `models/map_konoha.glb` | None (Protected baseline) | Yes | **Preserved** |
| Enies Lobby (V16) | `assets/worlds/anu_story_maps/scenes/Enies_Lobby.tscn` | None | Yes | **Preserved** |
| Sunagakure (V16) | `assets/worlds/anu_story_maps/scenes/Sunagakure.tscn` | None | Yes | **Preserved** |
| Cell Games Plateau (V16) | `assets/worlds/anu_story_maps/scenes/Cell_Games_Plateau.tscn` | None | Yes | **Preserved** |
| Marineford HQ (V2.0 New) | `assets/worlds/anu_story_maps/scenes/Marineford_HQ.tscn` | Procedural fallback superseded | Yes | **New V2.0 Map** |
| Valley of the End (V2.0 New) | `assets/worlds/anu_story_maps/scenes/Valley_of_the_End.tscn` | Procedural fallback superseded | Yes | **New V2.0 Map** |
| Wano Country (V2.0 New) | `assets/worlds/anu_story_maps/scenes/Wano_Country.tscn` | Procedural fallback superseded | Yes | **New V2.0 Map** |

---

## 2. Removed Obsolete Files & Directories (~12.6 MB Reclaimed)

| Path Removed | Size | Reason for Removal | Active Replacement |
| --- | --- | --- | --- |
| `assets/worlds/anu_v2/` (8 GLBs + `.import`) | 576 KB | Superseded Z-up raw v2 world GLBs; zero runtime references | `assets/worlds/*.glb` & `anu_worlds_v7/scenes/*.tscn` |
| `assets/worlds/anu_v3/` (24 textures + `.import`) | 5.4 MB | Superseded v3 painted textures; zero runtime references | `assets/worlds/textures/*` + `assets/worlds/materials/*_v5_PBR.tres` |
| `worlds/anu_v3/` (8 `.tscn` scenes) | 6.5 MB | Superseded v3 world scenes; zero runtime references | `anu_worlds_v7/scenes/*.tscn` |
| `tools/build_v3_worlds.gd`, `tools/ANU_World_Completion.gd` | 16 KB | Legacy v3 world scene builder scripts | `anu_worlds_v7/build_v7_worlds.gd` & `tools/build_story_map_scenes.gd` |
| `scripts/game_data.gd` | 12 KB | Unused legacy `ANUData` database class; zero callers | `scripts/core/game_db.gd` (`GameDB`) |
| `scripts/tests/verify_v2_loop.gd`, `verify_v3_worlds.gd`, `verify_v7_worlds.gd`, `inspect_v3_slabs.gd`, `inspect_v3_glbs.gd` | 28 KB | Superseded legacy test scripts referencing deleted v2/v3 paths | Canonical 7+ suites via `./tools/run_tests.sh` |

- **Migrated Dependencies**: None required (all 8 v7 scenes already pointed cleanly to `assets/worlds/*.glb` and `assets/worlds/materials/*_v5_PBR.tres`).

---

## 3. Retained Assets & Android Export Optimization (`export_presets.cfg`)

- **Protected & Retained**:
  - `assets/characters/anu_v9/` (immutable original unrigged character source backups — **excluded** from Android APK)
  - `assets/worlds/textures/` (`315 MB` — actively used by v5 PBR `.tres` materials on all 8 v7 worlds)
  - `assets/worlds/*.glb` (active base/detail GLBs referenced by v7 scenes)
  - `models/map_konoha.glb`, `models/hero_*.glb`, `models/enemy_*.glb` (protected baselines)
  - `ANU_Productiedocumentatie_v1.0.zip` (`708 KB` historical archive — retained in repo, **excluded** from Android APK)
- **Updated `export_presets.cfg` `exclude_filter`**:
  `scripts/tests/*,assets/characters/anu_v9/*,tools/*,docs/*,ANU_Productiedocumentatie_v1.0.zip`
  *(Removes non-runtime tools, docs, tests, v9 backups, and design zip cleanly from Android exports without using risky broad wildcards on `assets/` or `scripts/`.)*
- **APK Size Comparison**: Previous `vc18` build was `321.7 MB` (included `assets/worlds/anu_v2/`, `assets/worlds/anu_v3/`, `tools/`, `docs/`, and `ANU_Productiedocumentatie_v1.0.zip`). Final `vc19` APK size after cleanup + V2.0 expansion content (3 new Konoha-scale maps, evolved character models, cinematic CGs, sad portraits) is recorded in the final delivery report.
