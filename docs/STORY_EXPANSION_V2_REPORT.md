# Anime Ultimate Nakama (ANU) — Major Content Expansion V2.0 Report (`v20` / `vc19`)

- **Saga Title**: *The Fractured Summit (V2.0 Expansion)*
- **Branch**: `feat/story-expansion-v2-progression-evolution`
- **Engine**: Godot `4.3.stable.official.77dcf97d8` (`GL Compatibility`)
- **Automated Verification**: `./tools/run_tests.sh all` (8 canonical QA suites — **218 automated checks**)

---

## 1. Implementation Status Matrix (Honest Classification)

| Component | Status | Verification Method |
| --- | --- | --- |
| Legacy Map & Asset Cleanup (~12.6 MB removed + `export_presets.cfg` optimized) | **Fully Implemented** | Automated (`core`, `worlds`, `v2`) |
| 3 New Konoha-Scale Playable Maps (`Marineford_HQ`, `Valley_of_the_End`, `Wano_Country`) | **Fully Implemented** | Automated (`gameplay` 23/23 dry spawns, `v2` NavMesh/borders/shadows) |
| 3 New Main Story Arcs (16 missions, 96m) + 6 Optional Dojo/Apex Trials (34m) = 22 New Missions (130m) | **Fully Implemented** | Automated (`story`, `v2`) — *Full human 2h playthrough requires Android tablet testing* |
| 224 Anime Dialogue Portraits (28 chars × 8 moods incl. `sad`) + 6 Cinematic CG Illustrations | **Fully Implemented** | Automated (`story`, `v2`) |
| Party Leveling, Reserve-Party XP (55%), Party Synergy & Nexus Mastery Dojo | **Fully Implemented** | Automated (`v2`) |
| Permanent Character Evolution System & 21 Real Visual `.tscn` Evolved Variants | **Fully Implemented** | Automated (`v2`) — *Visual look on mobile GPU requires tablet testing* |
| Temporary Combat Transformations (strictly separate from permanent evolutions) | **Fully Implemented** | Automated (`combat`, `cinematic`, `v2`) |
| Additional New Playable Characters Beyond 21 Heroes | **Intentionally Deferred** | Preserved existing 21-hero contract (`verify_character_combat_integration.gd`) and invested visual production budget into **21 permanent evolved visual variants** instead of diluting roster quality |

---

## 2. V2.0 Additional Playtime Breakdown (~130 Additional Minutes)

*(Added cleanly on top of V16's 24 missions / 136 minutes → **46 total story expansion missions / ~266 minutes combined**!)*

- **V2.0 Mandatory Main Story (3 New Arcs, 16 Missions)**: **96 minutes** *(target `>= 90m`)*
- **V2.0 Optional Nexus Mastery Dojo & Evolved Apex Trials (6 Missions)**: **34 minutes**
- **V2.0 Additional Total**: **130 minutes (~2h 10m)** *(target `>= 120m`)*

| Arc | Missions | Location | Key Highlights | Recruits | Est. |
| --- | --- | --- | --- | --- | --- |
| **Arc IV: Paramount War of the Fractured Sea** | `ST2_MF_01`–`ST2_MF_05` (5) | `LOC_OP_MARINEFORD` | Moby Dick war council, Oris Plaza Sea-Prism siege locks, Scaffold stealth & Buster Call relays, Division Commander escort, 2-phase Magma Admiral Rift-Avatar | **`CHAR_WHITEBEARD`** (Earned) | 30m |
| **Arc V: Echoes of the First Shinobi** | `ST2_VL_01`–`ST2_VL_05` (5) | `LOC_NAR_VALLEY` | River island survey, ordered Senju/Uchiha cliff seals (I→IV), Root-Rift ANBU stealth, Team 7 emotional vow (`sad` portraits + choice), 2-phase Six-Paths Rift-Madara | **`CHAR_ITACHI`** (Earned) | 30m |
| **Arc VI: Dawn Over Wano & The Dragon's Summit** | `ST2_WN_01`–`ST2_WN_06` (6) | `LOC_OP_WANO` | Sakura Promenade investigation, 4 Tea-House rebellion beacons, Oniwabanshu stealth, Vermilion Dragon Bridge escort, Evolved Party Apex Vanguard, 2-phase **Emperor Dragon Kaido-Rift Sovereign** | None (Climax) | 36m |
| **Nexus Mastery Dojo & Evolved Apex Trials** | `ST2_TRN_01`–`ST2_TRN_03`, `ST2_OPT_01`–`ST2_OPT_03` (6) | `LOC_NEXUS`, `LOC_OP_MARINEFORD`, `LOC_NAR_VALLEY`, `LOC_OP_WANO` | 3 high-XP Nexus Dojo training gauntlets, Marineford Sunken Armory exploration, Eternal Hokage Echo (Lv 20+), Multiverse Summit Apex Duo (Lv 25+) | None | 34m |
