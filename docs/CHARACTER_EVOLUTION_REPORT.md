# Anime Ultimate Nakama (ANU) — Permanent Character Evolution Report (V2.0)

- **Core Implementation**: `scripts/story/evolution_db.gd` (`EvolutionDB`), `scripts/story/evolved_visual_helper.gd`, `tools/build_evolved_variants_v2.gd`, `scripts/core/game_state.gd`, `scripts/main.gd`
- **Evolved 3D Scene Variants**: `assets/characters/evolved/CHAR_*_evo.tscn` (all **21 playable heroes**, `100 KB` total lightweight wrapper scenes preserving 100% of base `Skeleton3D`, skin weights, facial morph targets, and 17 animations!)

---

## 1. Strict Separation: Permanent Evolution vs. Temporary Combat Transformations

| Property | Permanent Character Evolution (NEW in V2.0) | Temporary Combat Transformations (Preserved) |
| --- | --- | --- |
| **Trigger** | Automatic progression milestone outside combat when hero reaches individual `req_lv` | Player taps Transform button during active battle |
| **Mid-Battle Activation?** | **NEVER** (`check_and_unlock_evolutions(true)` strictly blocked in combat) | Yes (combat-only) |
| **Visual Change** | Permanent swap to `assets/characters/evolved/<id>_evo.tscn` (cloaks, Truth-Seeking Orbs, spiked hair crowns, Zeus cloud, Susanoo ribs, Golden Frieza metallic gold bio-armor, Orange Piccolo pauldrons, Ifrit flames) | Temporary in-battle aura/scale VFX |
| **Visibility** | Exploration (leader & 4 followers), Party Manager, Combat, Victory, Evolution Awakening CG (`cg_evolution_awakening.png`) | Current battle only |
| **Persistence** | Permanent across map transitions, party switches & Save v2 reload | Resets after battle ends |

---

## 2. Complete 21-Hero Permanent Evolution Table

| # | Char ID | Req Lv | Base Form → Permanent Evolved Form | Visual 3D Model Changes (`*_evo.tscn`) | Permanent Stat Boosts |
| --- | --- | --- | --- | --- | --- |
| 1 | `CHAR_LUFFY` | 12 | East Blue Captain → **Emperor of the Sea (Onigashima Coat)** | Black-gold Onigashima Emperor Cape, gold pauldrons & crimson Conqueror's Haki halo | +70 HP, +14 ATK, +8 DEF, +4 SPD |
| 2 | `CHAR_NAMI` | 13 | Cat Burglar → **Zeus-Bound Weather Empress** | Floating white-gold Zeus stormcloud & lightning bolt companion above shoulder | +50 HP, +16 ATK, +6 DEF, +6 SPD |
| 3 | `CHAR_ZORO` | 14 | Pirate Hunter → **King of Hell (Enma Awakened)** | Emerald-violet Enma Haki halo & 4 blazing Conqueror flame plumes | +65 HP, +18 ATK, +7 DEF, +4 SPD |
| 4 | `CHAR_NARUTO` | 14 | Konoha Genin → **Seventh Hokage (Six-Paths Cloak)** | White Hokage Mantle & arc of 6 hovering Truth-Seeking Orbs | +80 HP, +16 ATK, +9 DEF, +6 SPD |
| 5 | `CHAR_SANJI` | 15 | Black Leg → **Ifrit Jambe (Awakened Exoskeleton)** | Dark Stealth Cape & glowing blue-white Ifrit Jambe foot flame rings | +60 HP, +15 ATK, +10 DEF, +7 SPD |
| 6 | `CHAR_SAKURA` | 15 | Medical Kunoichi → **Byakugo Master (Hundred Healings)** | Glowing violet forehead Byakugo diamond seal & cherry-blossom chakra halo | +75 HP, +16 ATK, +10 DEF, +5 SPD |
| 7 | `CHAR_SASUKE` | 16 | Avenger → **Shadow Hokage (Rinnegan Cloak)** | Violet Rinnegan-Susanoo chakra ribcage arcs around torso | +70 HP, +19 ATK, +8 DEF, +7 SPD |
| 8 | `CHAR_GOKU` | 16 | Earth's Saiyan → **Autonomous Ultra Instinct (Silver Sign)** | 5-spike luminous silver-white hair crown & translucent silver-cyan UI halo | +85 HP, +20 ATK, +10 DEF, +9 SPD |
| 9 | `CHAR_A18` | 16 | Red Ribbon Cyborg → **Infinite Energy Striker (ToP)** | Glowing cyan Infinite-Reactor spatial halo behind shoulders | +70 HP, +17 ATK, +10 DEF, +8 SPD |
| 10 | `CHAR_KAKASHI` | 17 | Copy Ninja → **Sixth Hokage (Double Mangekyo)** | Luminous cyan Double-Mangekyo Susanoo ribcage arcs | +70 HP, +17 ATK, +9 DEF, +7 SPD |
| 11 | `CHAR_TRUNKS` | 17 | Time Traveler → **Sword of Hope (SSJ Rage)** | Radiant spiked Saiyan Rage hair crown & cyan-gold Spirit Sword halo | +72 HP, +19 ATK, +9 DEF, +7 SPD |
| 12 | `CHAR_LAW` | 18 | Surgeon of Death → **Awakened K-ROOM Tactician** | Translucent cyan K-ROOM spatial ring hovering behind coat | +65 HP, +17 ATK, +8 DEF, +6 SPD |
| 13 | `CHAR_GAARA` | 18 | Sand Shinobi → **Fifth Kazekage (Golden Sand Crown)** | Kazekage Sovereign mantle & twin orbiting golden sand spheres | +85 HP, +16 ATK, +14 DEF, +4 SPD |
| 14 | `CHAR_VEGETA` | 18 | Saiyan Prince → **Royal Saiyan Sovereign (Ultra Ego)** | Royal crimson-violet cape, gilded pauldrons & Destroyer ki halo | +80 HP, +22 ATK, +11 DEF, +7 SPD |
| 15 | `CHAR_PICCOLO` | 19 | Namekian Sage → **Orange Piccolo (Awakened Giant)** | Broadened golden-orange armored shoulder crests & amber Namekian halo | +105 HP, +19 ATK, +15 DEF, +4 SPD |
| 16 | `CHAR_ITACHI` | 20 | Akatsuki Prodigy → **Crimson Susanoo Guardian** | Blazing vermilion Susanoo ribcage armor crest framing cloak | +75 HP, +20 ATK, +11 DEF, +6 SPD |
| 17 | `CHAR_GOHAN` | 20 | Potential Unleashed → **Beast Gohan (Crimson Lightning)** | Towering silver-spiked Beast hair crown & crimson-violet bio-lightning halo | +85 HP, +23 ATK, +10 DEF, +8 SPD |
| 18 | `CHAR_SHANKS` | 22 | Red-Haired Captain → **Red-Hair Yonko (Haki Sovereign)** | Reinforced crimson Emperor cape, gold pauldrons & Conqueror Haki halo | +85 HP, +20 ATK, +10 DEF, +6 SPD |
| 19 | `CHAR_FRIEZA` | 22 | Final Form → **Golden Frieza (Emperor Reforged)** | Gleaming metallic gold PBR surface overhaul (`evolved_visual_helper.gd`) + golden halo | +80 HP, +22 ATK, +10 DEF, +8 SPD |
| 20 | `CHAR_WHITEBEARD` | 24 | Strongest Man → **Prime Newgate (Quake Sovereign)** | Twin glowing white Gura-Gura seismic spheres & Emperor mantle | +110 HP, +22 ATK, +14 DEF, +3 SPD |
| 21 | `CHAR_MADARA` | 26 | Uchiha Warlord → **Six-Paths Sage Madara** | Luminous white Six-Paths mantle & 6 hovering black Truth-Seeking Orbs | +100 HP, +24 ATK, +13 DEF, +6 SPD |
