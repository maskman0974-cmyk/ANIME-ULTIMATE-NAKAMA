# Anime Ultimate Nakama (ANU) — V2.0 Map Production Report

- **Benchmark**: Konohagakure (`models/map_konoha.glb`, `bx = 92m, bz = 92m`)
- **Build Pipeline**: `tools/build_story_maps_v2.py` (6 new `512×512` tiled PBR textures + Blender 4.0.2 GLBs) → `tools/build_story_map_scenes_v2.gd` (static trimesh collision, 4 `WorldBorders`, `PlayerSpawn`, directional sun `shadow_distance = 58m <= 65m`, `WorldEnvironment`, baked `NavigationRegion3D`).
- **Combined Large Story Worlds**: ANU now features **6 Konoha-scale custom-built story worlds** (`Enies_Lobby`, `Sunagakure`, `Cell_Games_Plateau` from V16 + `Marineford_HQ`, `Valley_of_the_End`, `Wano_Country` from V2.0), alongside preserved `LOC_NAR_KONOHA` and all 8 `anu_worlds_v7` scenes!

| Map | Location ID | Scale | Tris / Mats / GLB | Baked NavMesh | Key Districts & Gameplay Features |
| --- | --- | --- | --- | --- | --- |
| **Marineford HQ** | `LOC_OP_MARINEFORD` | `172m × 172m` | 1,280 tris / 7 mats / 119 KB | **436 polys** | Frozen Crescent Bay, Moby Dick pirate ship bow, glowing magma cracks, Oris Plaza siege walls & barricades, elevated Execution Scaffold (3 staircases), 3-tier Marine HQ Pagoda |
| **Valley of the End** | `LOC_NAR_VALLEY` | `172m × 172m` | 1,368 tris / 7 mats / 110 KB | **410 polys** | Southern riverside dock & wooden bridge, central river battle island, twin stone bridges, West Hashirama Cliff & Senju Shrine, East Madara Cliff & Uchiha Tablet, towering twin waterfalls |
| **Wano Country** | `LOC_OP_WANO` | `172m × 172m` | 1,468 tris / 9 mats / 127 KB | **428 polys** | Kuri crimson Torii & Sakura Promenade, Flower Capital terraced town & East/West Tea-House watch decks, Vermilion Dragon Bridge over koi moat, 4-tier Shogun Pagoda & Onigashima Skull-Gate Horns |

### Automated Map QA Verification
- All 3 V2.0 maps passed `verify_v2_expansion_evolution.gd` (spawn, 4 borders, `shadow_distance <= 65m`, NavMesh `>= 300` polys) AND `verify_gameplay_fixes.gd` (23/23 dry playable spawns with immediate walking verification).
- Mobile GPU rendering, lighting warmth, and frame rate require on-device Android tablet validation.
