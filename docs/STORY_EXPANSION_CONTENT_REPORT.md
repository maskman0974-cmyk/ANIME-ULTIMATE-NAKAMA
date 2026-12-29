# Anime Ultimate Nakama (ANU) — Major Story Expansion Content Report (`v16` / `vc18`)

- **Saga Title**: *The Shattered Nexus Saga*
- **Branch**: `feat/story-expansion-v16`
- **Engine**: Godot `4.3.stable.official.77dcf97d8` (`GL Compatibility`)
- **Automated Verification**: `./tools/run_tests.sh story` (`scripts/tests/verify_story_expansion.gd`) + full 7-suite regression (`./tools/run_tests.sh all`)

---

## 1. Playtime Verification & Breakdown (Estimated vs. Measured)

> **Honest Distinction**: The per-mission durations below are **estimated active player engagement times** (exploration, talking to NPCs, reading dialogue with portraits, solving puzzles, stealth navigation, escorting, and turn-based cinematic combat — excluding loading screens and artificial waiting). A real-time **Active Playtime Tracker** (`StoryManager.tick_active_playtime()` persisted inside Save v2 and displayed on the HUD & Story Tracker as `⏱ MM:SS`) is implemented to measure actual player engagement time on Android hardware, counting only active `EXPLORE`, `CUTSCENE`, and `COMBAT` states. Full 2-hour live human playthrough has **not** been executed in headless automation and requires real-device Android tablet playtesting.

### Playtime Distribution Summary
- **Mandatory Main Story (4 Connected Arcs, 18 Missions)**: **104 minutes** *(target: >= 90 min)*
- **Optional Side Stories, Lore Hunts & Secret Bosses (6 Missions)**: **32 minutes** *(target: 15–20+ min)*
- **Grand Total Estimated Active Playtime**: **136 minutes (~2h 16m)** *(target: >= 120 min)*

| Category | Estimated Share | Included Content |
| --- | --- | --- |
| Story progression & expressive portrait dialogue | ~24 min | 4 connected arcs, 24 mission intros/outros, witness interviews, 2 persistent story choices |
| Exploration, investigation & environmental puzzles | ~32 min | 3 large Konoha-scale worlds, ordered seals/totems/monoliths, drawbridge levers, smugglers' path, desert tablets |
| Combat encounters, stealth ambushes & escorts | ~42 min | 14 new expansion enemies/elites, stealth patrol cones, escort defense runs, 100x Gravity waves |
| Multi-phase bosses & narrative rivals | ~22 min | Lucci-Echo, Akatsuki Rift-Weaver, Omega Perfect Cell, Masked Uchiha Scout, Itachi Phantom, Vegeta Rival, 2 Secret Bosses |
| Optional discoveries & side challenges | ~16 min | 6 optional missions + in-mission bonus caches (`opt_pro1`, `opt_pro2`, `opt_op2`) |

---

## 2. Three New Konoha-Scale Playable Maps (`assets/worlds/anu_story_maps/`)

Built reproducibly via `tools/build_story_maps_v16.py` (11 tiled `512×512` PNG textures + Blender 4.0.2 GLBs) and wrapped via `tools/build_story_map_scenes.gd` with static trimesh collision, 4 `WorldBorders`, `PlayerSpawn`, mobile-safe directional sunlight (`shadow_distance = 58m <= 65m`), `WorldEnvironment`, and baked `NavigationRegion3D`:

| Map | Location ID | Scale | Tris / Mats / GLB | Baked NavMesh | Key Districts & Landmarks |
| --- | --- | --- | --- | --- | --- |
| **Enies Lobby** | `LOC_OP_ENIES` | `172m × 172m` | 2,364 tris / 11 mats / 173 KB | **688 polys** | Sea-Train Pier (Puffing Tom), Hidden East Smugglers' Dock, Colossal Judicial Gate, Courthouse District & Stealth Alleys, Twin Drawbridge Lever Platforms, 34m Bridge of Hesitation, Tower of Law Plaza |
| **Sunagakure** | `LOC_NAR_SUNA` | `172m × 172m` | 3,508 tris / 9 mats / 245 KB | **987 polys** | Canyon Cleft Gate, Windmill Market & Wind-Catcher Towers, East Canyon Exploration Ledge, Spherical Kazekage Spire Plaza, Sand Gourd Shrine (4 Wind Totems), Akatsuki Ambush Gorge |
| **Cell Games Plateau** | `LOC_DB_CELL_ARENA` | `172m × 172m` | 2,310 tris / 9 mats / 174 KB | **749 polys** | Capsule Forward Base (Command Dome & Comms), 100x Gravity Training Crater, Lookout Overlook Mesa, Ancient Rift Shrine (3 World Monoliths), Raised White-Tiled Cell Games Ring |

*(Preserved intact: `LOC_NAR_KONOHA` baseline `models/map_konoha.glb`, all 8 `anu_worlds_v7` scenes, and total `GameDB.get_locations().size() == 23`.)*

---

## 3. Character Portrait & Dialogue System Upgrade (`assets/portraits/`, `PortraitLibrary`)

- **196 Art-Directed Anime Portraits**: Generated via `tools/generate_anime_portraits.py` (`256×256` RGBA PNG, 2x supersampled LANCZOS, 7.5 MB total) covering **28 characters** (all 21 playable heroes + Lucci, Cell, Buggy, Arlong, Zabuza, Shenron, Scout) × **7 emotions** (`neutral`, `happy`, `angry`, `surprised`, `serious`, `worried`, `determined`).
- **Android VRAM Safety**: `scripts/story/portrait_library.gd` lazy-loads portraits into a **16-texture LRU cache** (~4 MB peak VRAM).
- **Existing Game Upgrade**: `PortraitLibrary.resolve_key()` and `infer_expression()` automatically supply expressive character portraits and mood badges (`[DETERMINED]`, `[ANGRY]`, `[WORRIED]`, `[HAPPY]`, etc.) to **all 15 legacy GameDB quests**, New Game intro, and Shenron dialogues without breaking existing dialogue IDs or quest triggers.
- **Branching Story Choices**: `main.gd` (`_play_dialogue_choice`) renders interactive choice buttons that persist narrative flags (`pro_focus_op`, `pro_focus_nar`, `pro_focus_dbz`, `suna_trusted_itachi`, `suna_defied_itachi`) inside Save v2.

---

## 4. Complete Mission-by-Mission Breakdown (4 Main Arcs + Optional Arc = 24 Missions)

### Prologue Arc (`ARC_NEXUS_PROLOGUE`) — *Fractures in the Sky Citadel* (16 min)
| ID | Title | Type | Location | Objectives & Key Characters | Boss / Combat | Recruits | Est. |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `ST_PRO_01` | P1. Whispers of the Shattered Rift | `INVESTIGATE` + Choice | `LOC_NEXUS` | Talk to Zoro & Vegeta, inspect 3 Rift Fissures, tactical choice, bonus shard | None (Investigation) | None | 5m |
| `ST_PRO_02` | P2. The Hidden Leaf Resonance | `PUZZLE` (Ordered) | `LOC_NAR_KONOHA` | Activate 3 Resonance Seals in order I→II→III across Konoha streets/stairs, bonus ANBU scroll | None (Exploration/Puzzle) | None | 5m |
| `ST_PRO_03` | P3. Ambush at Hokage Plaza | `RIVAL` / Wave | `LOC_NAR_KONOHA` | Repel Rift-Syndicate Vanguard + confront Masked Uchiha Rift-Scout | `EN_RIFT_MERC` ×2, `EN_UCHIHA_SCOUT` | None (Story Rival) | 6m |

### Arc I (`ARC_OP_ENIES`) — *Siege of Judicial Island* (30 min)
| ID | Title | Type | Location | Objectives & Key Characters | Boss / Combat | Recruits | Est. |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `ST_OP_01` | 1.1 Cipher Pol's Trail | `INVESTIGATE` | `LOC_OP_BARATIE` | Brief Sanji & Nami on Baratie Dining Deck, inspect 2 Cipher Pol manifests | None | None | 5m |
| `ST_OP_02` | 1.2 Shadows Beneath the Courthouse | `STEALTH` | `LOC_OP_ENIES` | Evade 2 live patrolling Marine Sentries (vision cones), disable 2 Sea-Prism Relays, reach Fountain | Stealth ambush if spotted (`EN_CP9_SENTRY`) | None | 6m |
| `ST_OP_03` | 1.3 Keys to the Bridge of Hesitation | `PUZZLE` + Rescue | `LOC_OP_ENIES` | Pull West & East Courthouse Drawbridge Levers, defeat Jailer Squad | `EN_CP9_SENTRY` + `EN_CP9_ELITE` | None (Temp Ally) | 6m |
| `ST_OP_04` | 1.4 Crossing the Bridge of Hesitation | `ESCORT` | `LOC_OP_ENIES` | Escort Heart Informant across 34m Bridge, break CP9 mid-bridge blockade | `EN_CP9_ELITE` + `EN_CP9_SENTRY` | None | 6m |
| `ST_OP_05` | 1.5 Showdown at the Tower of Law | `BOSS` (2-Phase) | `LOC_OP_ENIES` | Defeat CP9 Rift-Commander Lucci-Echo & shatter Judicial Rift Anchor | `EN_LUCCI_RIFT` (2-phase) + `EN_CP9_ELITE` | None (Story Boss) | 7m |

### Arc II (`ARC_NAR_SUNA`) — *Sands of the Crimson Moon* (30 min)
| ID | Title | Type | Location | Objectives & Key Characters | Boss / Combat | Recruits | Est. |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `ST_NAR_01` | 2.1 The Silent Canyon | `INVESTIGATE` | `LOC_NAR_SUNA` | Brief Gaara, question Sand Scout & Sakura, collect 3 Akatsuki clues | None | None | 5m |
| `ST_NAR_02` | 2.2 Wind Seals of the Kazekage | `PUZZLE` (Ordered) | `LOC_NAR_SUNA` | Align 4 Wind-Chakra Totems I→IV at Sand Gourd Shrine, clear Puppet ambush | `EN_PUPPET_SENTINEL` ×2 | None | 6m |
| `ST_NAR_03` | 2.3 Infiltration of Akatsuki Gorge | `STEALTH` | `LOC_NAR_SUNA` | Slip past 2 canyon Rift-Puppet patrol cones, sabotage 3 Chakra Siphon Pylons | Stealth ambush if spotted | None | 6m |
| `ST_NAR_04` | 2.4 Crimson Eyes in the Dust | `RIVAL` + Choice | `LOC_NAR_SUNA` | Face Itachi's Genjutsu Phantom & choose how to answer his warning | `EN_AKATSUKI_VANGUARD` + `EN_PUPPET_SENTINEL` | None (Story Rival) | 6m |
| `ST_NAR_05` | 2.5 Kazekage's Stand | `BOSS` (2-Phase) | `LOC_NAR_SUNA` | Defeat Akatsuki Rift-Weaver & Sand-Iron Construct, destroy Crimson Anchor | `EN_DEIDARA_ECHO` (2-phase) | **`CHAR_GAARA`** (Earned) | 7m |

### Arc III (`ARC_DB_CELL`) — *Convergence at the Cell Games* (28 min)
| ID | Title | Type | Location | Objectives & Key Characters | Boss / Combat | Recruits | Est. |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `ST_DB_01` | 3.1 Capsule Forward Base | `EXPLORE` | `LOC_DB_CELL_ARENA` | Brief Gohan & Future Trunks, survey 3 Energy-Distortion Beacons | None | None | 5m |
| `ST_DB_02` | 3.2 Defend the Gravity Relay | `ESCORT` | `LOC_DB_CELL_ARENA` | Escort Capsule Technician to Gravity Crater & repel Bio-Android Scouts | `EN_BIO_SCOUT` ×2 | None | 6m |
| `ST_DB_03` | 3.3 The Three-World Seal | `PUZZLE` (Ordered) | `LOC_DB_CELL_ARENA` | Attune Haki→Chakra→Ki Monoliths in Rift Shrine & defeat Bio-Cell Jr. guardians | `EN_CELL_JR_ELITE` ×2 | None | 6m |
| `ST_DB_04` | 3.4 Pride of the Saiyans | `RIVAL` (2-Phase) | `LOC_DB_CELL_ARENA` | High-stakes Saiyan rival test vs. Vegeta on Lookout Overlook Mesa | `EN_VEGETA_RIVAL` (2-phase) | **`CHAR_VEGETA`** (Earned) | 5m |
| `ST_DB_05` | 3.5 The Shattered Nexus Finale | `BOSS` (Final) | `LOC_DB_CELL_ARENA` | Defeat Omega Perfect Cell on the white-tiled Cell Games Ring + Crossover Epilogue | `EN_OMEGA_CELL` (2-phase) + `EN_CELL_JR_ELITE` | None (Story Finale) | 6m |

### Optional Side Stories & Secret Bosses (`ARC_OPTIONAL`) — 32 min
| ID | Title | Type | Location | Summary | Boss / Combat | Est. |
| --- | --- | --- | --- | --- | --- | --- |
| `ST_OPT_01` | Side: Secret of the Sea-Train Vault | `EXPLORE` | `LOC_OP_ENIES` | Explore hidden east smugglers' dock & open 3 Cipher Pol Treasury Caches | None | 5m |
| `ST_OPT_02` | Side: Lost Scrolls of the First Kazekage | `EXPLORE` | `LOC_NAR_SUNA` | Climb east sandstone terraces for 4 Kazekage Lore Tablets | None | 5m |
| `ST_OPT_03` | Side: 100x Gravity Sparring Trial | `COMBAT` | `LOC_DB_CELL_ARENA` | Survive 2 elite Bio-Android waves inside Gravity Training Crater | 2 Elite Waves | 5m |
| `ST_OPT_04` | Side: Rivalry on Hokage Rock | `RIVAL` | `LOC_NAR_KONOHA` | Team 7 shinobi sparring challenge with Sasuke & Naruto banter | `EN_UCHIHA_SCOUT` + `EN_AKATSUKI_VANGUARD` | 5m |
| `ST_OPT_05` | Secret Boss: Admiral Rift-Echo | `BOSS` | `LOC_OP_ENIES` | Optional post-Arc I high-level boss at Tower of Law Overlook | `EN_ADMIRAL_ECHO` (2-phase) | 6m |
| `ST_OPT_06` | Secret Boss: Rift-Lord Madara & Frieza Remnant | `BOSS` | `LOC_DB_CELL_ARENA` | Ultimate post-story dual-boss encounter at Ancient Rift Shrine | `EN_RIFT_DUO_MADARA` (2-phase) + `EN_BIO_SCOUT` | 6m |
