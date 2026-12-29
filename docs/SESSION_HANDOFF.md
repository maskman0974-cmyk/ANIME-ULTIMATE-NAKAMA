# ANU Session Handoff

Update this file at the end of every milestone or session. Next sessions should read this first instead of rescanning the repository.

---

## Current State
- **Last Updated**: 2026-12-27
- **Primary Branch**: `dev/anu-main`
- **Active Feature Branch**: `feat/action-combat-finishers-hard-ai-vc25` (branched from `vc24` @ `eaf202f`; PR #12 targeting `dev/anu-main`, not auto-merged)
- **Engine**: Godot `4.3.stable.official.77dcf97d8` (`GL Compatibility`)
- **App Version (`export_presets.cfg`)**: `versionName = 17.0.0-v26-combat-finishers-hard-ai`, `versionCode = 25`, `com.anu.game`

## Completed Work (V25 Character-Faithful Combat, Uninterruptible Finishers & Hard AI — `vc25`)
1. **Character-Faithful Combat (`scripts/combat/combat_vfx.gd`, `scripts/combat/action_character_profiles.gd`, `scripts/combat/action_combat_controller.gd`, `scripts/main.gd`)**:
   - **Luffy (Gum-Gum Elastic Brawler)**: 4-hit long-range elastic combo (`Gum-Gum Pistol` `7.4m` -> `Gum-Gum Whip` `7.8m` wide sweep -> `Gum-Gum Gatling` 6-arm rapid barrage -> `Gum-Gum Bazooka` dual stretching arms + massive knockback), zero generic melee punches.
   - **Zoro (Three Sword Style / Santoryu)**: Visible 3-katana `SantoryuBlades` (Wado Ichimonji in mouth + Enma & Sandai Kitetsu in hands) attached in both Action & Classic Mode, 4-hit directional triple-blade slashes (`Santoryu Cross Cut`, `Rising Tiger Fang`, `108 Pound Phoenix` flying wave, `Oni Giri Whirlwind` 360°), plus fixed `switch_active_hero()` so switching to Zoro genuinely swaps the 3D hero model & blades.
   - **All 26 Playable Heroes**: Unified `CombatVFX.spawn_action_basic_vfx()` dispatcher with character-specific 3D VFX tags on every combo step across One Piece, Naruto, Dragon Ball, and Bleach (`26/26` verified). Existing Bleach 3D models left untouched.
2. **Structural Finishing Move Fix (`scripts/combat/action_combat_controller.gd`, `scripts/combat/combat_sequencer.gd`)**:
   - **Real-Time Action Mode**: Dedicated uninterruptible 3-stage Finisher state machine (`finisher_active`, `1.30s` crisp showcase) with mid-combo input buffering (`finisher_buffered`), **Execution Finishers** at `<= 28%` enemy HP, invulnerability + target lock during playback, deferred victory (so killing the final enemy NEVER cancels the finisher on frame 0), and guaranteed timer-backed recovery or victory.
   - **Classic Mode**: Extended `ko_extra_hold` (`1.25s / spd`) and kept defeated target visible through K.O. finisher playback.
3. **Harder, Smarter, Level-Scaled Enemies (`scripts/combat/action_combat_controller.gd`, `scripts/main.gd`)**:
   - Substantial party-level HP/ATK scaling (`2.6x + 0.28*lv` normal, `3.6x + 0.35*lv` boss in Action Mode; `1.55x + 0.16*lv` normal, `2.15x + 0.22*lv` boss in Classic Mode).
   - Aggressive multi-directional flanking AI with 5 patterns (`MELEE_COMBO` 2–3 hits, `HEAVY_SLAM`, `AOE_ZONE` with ground danger circle, `RANGED_SPECIAL`, and reactive combo-breakout evade/block counters) plus Boss **Phase 2 (`<=55%`)** & **Phase 3 Desperation (`<=25%`)**.
4. **Visual, Camera & HUD Polish**:
   - Dedicated `ActionFillLight` (never dark), directional hitstop, camera shake & FOV kick, Combo Rank Badge (`C/B/A/S/SS/SSS`), pulsing `★ FINISHER READY!` / `★ EXECUTE!` button, and telegraph warning banner.
5. **Verification & Delivery (`vc25`)**:
   - `./tools/run_tests.sh v25`: **6 PASSED | 0 FAILED**.
   - Full 13-suite canonical regression (`./tools/run_tests.sh all`): **281 PASSED | 0 FAILED**.
   - Built & signed `ANU-v17.0.0-v26-combat-finishers-hard-ai-vc25-5182824-debug.apk` (`325M`, SHA-256 `578121a3882c7470b908ffda3d69862f2b66dda46bc213a43c4e3ac7aaa01527`).

## Next Steps
1. Install `vc25` APK on Android tablet to test Luffy's Gum-Gum range, Zoro's Santoryu 3-sword combos, Execution Finishers, Boss Phase 2/3 fights, and Classic Mode on hardware.
2. Review and merge open PRs targeting `dev/anu-main`.
