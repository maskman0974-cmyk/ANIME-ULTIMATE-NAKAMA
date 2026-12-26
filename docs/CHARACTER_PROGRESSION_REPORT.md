# Anime Ultimate Nakama (ANU) — Character Progression & Party Leveling Report (V2.0)

- **Core Implementation**: `scripts/core/game_state.gd`, `scripts/main.gd`, `scripts/story/story_db_v2.gd`
- **Level Cap**: Preserved at **Lv 50** (`GameState.MAX_LEVEL = 50`) with milestone stat bonuses at Lv 10/20/30/40/50.

---

## 1. Key V2.0 Progression Improvements

1. **Reserve-Party XP (`GameState.grant_party_xp`, `RESERVE_XP_RATIO = 0.55`)**:
   - Active 5-member party members earn **100%** of mission/training XP.
   - All recruited reserve characters not currently in the active 5 slots automatically receive **55% Reserve Training XP** on every story mission & Dojo completion, keeping the entire 21-hero roster viable without tedious grinding.
2. **Party Synergy Bonus (`GameState.get_party_synergy`)**:
   - **2 Franchises in Active Party**: `Crossover Bond (+6% HP & ATK)`
   - **All 3 Franchises (One Piece + Naruto + DBZ)**: `Multiverse Trinity (+10% HP & ATK)`
   - **Evolved Hero Synergy**: `+4%` per permanently evolved hero in the active 5-member squad.
   - Displayed live in the Party Manager header and applied cleanly during `_start_combat()`.
3. **Nexus Mastery Dojo (3 Repeatable-Style High-XP Training Challenges)**:
   - `ST2_TRN_01` (*One Piece Grand Line Spar*, +520 XP, rec Lv 6)
   - `ST2_TRN_02` (*Shinobi Chakra Gauntlet*, +640 XP, rec Lv 10)
   - `ST2_TRN_03` (*Saiyan Hyperbolic Spar*, +780 XP, rec Lv 14)
   - Located directly inside `LOC_NEXUS` so players can rapidly test builds, level reserve members, and unlock permanent evolutions without repetitive random encounters.
4. **Save v2 Compatibility**:
   - All character levels, XP, unlocked/equipped attacks, recruited flags, and permanent `evolved` states persist cleanly in `user://anu_v2_save.json` + `.bak`; legacy saves missing `evolved` default safely to `false`.
