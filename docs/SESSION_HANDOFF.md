# ANU Session Handoff

Update this file at the end of every milestone or session. Next sessions should read this first instead of rescanning the repository.

---

## Current State
- **Last Updated**: 2026-12-27
- **Primary Branch**: `dev/anu-main`
- **Active Feature Branch**: `feat/bugfixes-realtime-action-mode-vc24` (branched from `0b3c192` / PR #10; PR #11 targeting `dev/anu-main`, not auto-merged)
- **Engine**: Godot `4.3.stable.official.77dcf97d8` (`GL Compatibility`)
- **App Version (`export_presets.cfg`)**: `versionName = 16.0.0-v25-realtime-action-mode`, `versionCode = 24`, `com.anu.game`

## Completed Work (V24 Bugfixes & Real-Time Action Mode — `vc24`)
1. **Critical Bugfixes (Priority 1)**:
   - **Zoro Attack Hangs (`scripts/combat/combat_sequencer.gd`)**: Added per-actor active-tween cancellation (`_anu_active_tween`) and `is_instance_valid(a_node)` guards on `spin_vortex` (`ATK_TATSUMAKI`), `z_vanish_combo`, `lightning_thrust`, and `beam_cannon`. Verified 4/4 Zoro attacks (`ATK_ONI_GIRI`, `ATK_TATSUMAKI`, `ATK_3000_WORLDS`, `ATK_ASHURA`) complete cleanly without freezing.
   - **Dark Battle Scenes (`scripts/main.gd`)**: Fixed Classic `COMBAT` hiding `world_root` (and its scene `KeyLight`) while global `sun` was hidden; `_set_mode("COMBAT")` now always enables `sun.visible = true` (`light_energy = 1.18`), enforces `tonemap_exposure >= 0.95` & `ambient_light_energy >= 0.55`, spawns `CombatFillLight` (`OmniLight3D`) in `combat_root`, and restores scene sun visibility on return to `EXPLORE`.
   - **Nexus Sky Citadel Floor Seam (`tools/fix_nexus_collision.gd`, `anu_worlds_v7/scenes/Nexus_Hub.tscn`)**: Sealed the `(-12, 12)` pie-tile micro-seam with a world-horizontal `PlazaSeamSeal` (`CylinderShape3D` `r=23.5, h=0.30` at `Y=-0.22`) alongside all 208 per-mesh trimesh colliders (`15,090` tris) and re-baked NavMesh. Verified **341/341** fine-grid raycast hits (`0` holes) and verified `209` collider children + valid raycasts directly inside exported `Nexus_Hub.scn`.
   - **Bleach Models Untouched**: Preserved all 5 rigged models under `assets/characters/bleach_rigged/` as requested.
2. **New Playable Game Mode — Real-Time Action Mode (`scripts/combat/action_combat_controller.gd`, `scripts/combat/action_character_profiles.gd`, `scripts/core/game_state.gd`, `scripts/main.gd`)**:
   - Fully playable third-person Real-Time Action-RPG mode alongside 100% intact Classic Mode, sharing all 26 characters, 27 worlds, story, quests, party, and Save v2 (`settings["combat_mode"]`: `"CLASSIC"` / `"ACTION"`, switchable on Title Screen & Settings).
   - Battles occur directly inside the live, lit 3D world with glowing perimeter ring, free virtual joystick movement, independent touchscreen camera + Lock-On with wall raycast anti-clipping, 3-hit buffered combos, SP1/SP2 with cooldowns, Block + timed Perfect Parry/Counter (`+25 SP` + `1.75s` enemy stagger), Dodge with `0.34s` i-frames & afterimage, live Transformations (real moveset/speed/reach/aura changes) & Ultimates, live Hero Switch, active Enemy AI (`CHASE`/`STRAFE`/`TELEGRAPH`/`BLOCK`/`STAGGERED`/`KO`/Phase 2), and full PS5 DualSense Android controller support alongside touchscreen HUD.
   - **26 Unique Character Combat Profiles (`ActionCharProfiles`)**: Every playable hero across One Piece (7), Naruto (7), Dragon Ball (7), and Bleach (5) has distinct combat style, reach, speed, knockback, defense identity, dodge style, 3-hit basic combo, specials, ultimate, and transformation gameplay modifiers (`26/26` unique styles).
3. **Verification & Delivery (`vc24`)**:
   - `./tools/run_tests.sh v24`: **5 PASSED | 0 FAILED**.
   - `./tools/run_tests.sh all` (12 canonical suites): **275 PASSED | 0 FAILED**.
   - Built & signed `ANU-v16.0.0-v25-realtime-action-mode-vc24-2ec04b7-debug.apk` (`340,570,033` bytes / `325M`, SHA-256 `44d9638e1e30e1ae04151190761e7e029c0d10024eeaae499917b4d781085ba3`).
   - Verified `aapt2 dump badging` (`com.anu.game`, `versionCode 24`), `apksigner` signature, and exported `Nexus_Hub.scn` (`wc=true children=209 seal=true spawn_hit=true seam_hit=true`).

## Next Steps
1. Install `vc24` APK on Android tablet to test Real-Time Action Mode (touchscreen + optional PS5 DualSense), Zoro attacks, bright battle lighting, and Nexus Sky Citadel collision on real hardware.
2. Review and merge open PRs targeting `dev/anu-main`.
