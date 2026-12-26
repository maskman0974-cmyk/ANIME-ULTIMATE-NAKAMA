# ANU — World Visual & Lighting QA Report (`v14.0.0-v21-world-overhaul`)

## 1. Android GLES3 Lighting & Exposure Overhaul
- **Problem**: Screenshots from real Android tablet gameplay showed Enies Lobby and Marineford HQ blowing out into near-solid white surfaces, while v7 maps exhibited glow washout.
- **Technical Root Cause**: `TONE_MAPPER_LINEAR` in `main.gd`, `glow_enabled = true` in v7 scenes, `AMBIENT_SOURCE_SKY` (`0.65–0.70`) + `KeyLight` (`1.35–1.60`), and uncalibrated white/ice albedos (`0.88–0.96`).
- **Resolution Applied**:
  - Standardized all 18 `.tscn` scenes + `main.gd` default environment + runtime `_load_location()` clamp to **`TONE_MAPPER_FILMIC`**, `tonemap_exposure = 0.84–0.86`, `tonemap_white = 1.48`, `glow_enabled = false`, `AMBIENT_SOURCE_COLOR <= 0.42`, `KeyLight <= 1.05`, `FillLight <= 0.25`, `directional_shadow_max_distance <= 58.0m`.
  - Lowered blown-out stone/marble/ice textures in Blender (`enies_marble` `226→168`, `enies_cobble` `186→138`, `marineford_ice` `182/224/246→118/158/186`, `marineford_stone` `176→132`) with crisp dark mortar/grout and crack contrast.

## 2. Priority 10-Map Visual Reconstruction Summary
1. **Arlong Park (`LOC_OP_ARLONG`)**: Calibrated Filmic lighting; added grounded warm stone courtyard inlays, curb trims, tropical Cocoyashi palms, coral accents, and Sawtooth banners (visual-only under `V21VisualPolish`, preserving `det_cols == 0`).
2. **Alabasta Kingdom (`LOC_OP_ALABASTA`)**: Calibrated desert lighting; added clear Alubarna boulevard stone inlays, colored market stalls tucked cleanly off-lane, and date palm oasis framing.
3. **Enies Lobby (`LOC_OP_ENIES`)**: Lowered marble/cobble albedos; added stepped terracotta cupolas, dark-iron recessed courthouse window bays, Mediterranean waterfront town houses, Justice banners, and cypress trees.
4. **Sabaody Archipelago (`LOC_OP_SABAODY`)**: Rebuilt from scratch as a 172m Konoha-scale mangrove archipelago (`2,124 tris`, `167.6 KB` GLB) with towering numbered Yarukiman mangroves, wide timber boardwalks, Shakky's Rip-Off Bar, Coating Dock, Grove 1 Auction Garrison, and floating resin bubbles.
5. **Marineford HQ (`LOC_OP_MARINEFORD`)**: Lowered glacial ice & fortress stone albedos; added crenelated battlements, coastal battery cannons, dark-iron fortress windows, tall Marine Justice banners, and sculpted glacial ice ridges.
6. **Dressrosa (`LOC_OP_DRESSROSA`)**: Rebuilt from scratch as a 172m Mediterranean city (`1,718 tris`, `138.8 KB` GLB) with multi-story cream/ochre/rose stucco town blocks, terracotta roofs, balcony awnings, Fountain Plaza, Sunflower Hill terrace, and open-entry circular Corrida Colosseum.
7. **Wano Country (`LOC_OP_WANO`)**: Upgraded Japanese architectural identity with golden pagoda finials, Edo merchant street stalls with crimson noren banners, glowing paper/stone lantern rows, and additional Flower Capital sakura & bamboo groves.
8. **Mount Paozu (`LOC_DB_PAOZU`)**: Rebuilt from scratch as a 172m mountain valley (`2,038 tris`, `160.1 KB` GLB) featuring Goku's iconic orange-domed house, safe wide timber river bridge & stone ford (zero water traps), Pine Forest Training Clearing, Grandpa Gohan's Shrine, and conical DBZ mountain peaks.
9. **Kame House Island (`LOC_DB_KAME`)**: Rebuilt from scratch as an expanded 3-islet tropical boardwalk archipelago (`1,744 tris`, `145.4 KB` GLB) with the iconic two-story pink Kame House & front porch, West Turtle School Sparring Sandbar, East Beacon Lighthouse Pier, palms, and beach umbrellas.
10. **Cell Games Plateau (`LOC_DB_CELL_ARENA`)**: Enriched surroundings with perimeter grassy flat-top DBZ mesas, pine groves, ZTV/Capsule spectator staging tents east of the ring, and tournament banners while keeping the iconic central marble Cell Games Ring unobstructed.

## 3. Verification Boundary (Honest Reporting)
- All scene loading, Filmic tonemap parameters, light energies, shadow distances, texture generation, GLB geometry counts, and NavMesh bakes were verified automatically in headless Godot 4.3 and Blender 4.0.2.
- Final visual brightness, color grading, and GPU framerate on physical Android tablet hardware require real-device verification with the `vc20` APK.
