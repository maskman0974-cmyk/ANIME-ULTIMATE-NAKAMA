# ANU — Map Content Completeness Matrix (`v14.0.0-v21-world-overhaul`)

Every one of the **23 accessible World Map destinations** now has real playable gameplay (missions, quests, NPCs, exploration landmarks, or training/combat challenges) — **0 empty destinations remain**.

## New World Overhaul Missions (`scripts/story/story_db_world_overhaul.gd`)
All 8 missions are immediately available (`prereq: ""`, `optional: true`) with earned-only recruitment (`recruits: []`):

| Mission ID | Location | Title | Type | Est. Time |
|---|---|---|---|---|
| `WO_SABAODY_01` | `LOC_OP_SABAODY` | Coating Run at Grove 13 | Explore + Inspect + Elite Combat | 7 min |
| `WO_DRESSROSA_01` | `LOC_OP_DRESSROSA` | Gladiators of Corrida Colosseum | Explore + Inspect + Arena Combat | 8 min |
| `WO_PAOZU_01` | `LOC_DB_PAOZU` | Mount Paozu Heritage Trial | Bridge Traversal + Training + Spar | 7 min |
| `WO_KAME_01` | `LOC_DB_KAME` | Turtle School Island Training | 3-Islet Circuit + Sandbar Spar | 6 min |
| `WO_KAGE_01` | `LOC_NAR_KAGE` | Five Kage Summit Rift Defense | Seal Inspect + Shinobi Defense | 6 min |
| `WO_TOURNAMENT_01` | `LOC_DB_TOURNAMENT` | Tenkaichi Budokai Exhibition | Ring Entry + 2-Bout Gauntlet | 6 min |
| `WO_ALABASTA_01` | `LOC_OP_ALABASTA` | Alubarna Boulevard Patrol | Bazaar Patrol + Raider Clear | 6 min |
| `WO_ARLONG_01` | `LOC_OP_ARLONG` | Conomi Bay Perimeter Sweep | Courtyard Sweep + Raider Combat | 6 min |

**Total new playable expedition content**: **+52 minutes** across 8 missions (bringing total expansion story + expedition missions to **54 missions** across V16, V2.0, and V21).
