# Anime Ultimate Nakama (ANU) — Cinematic Battle System & Battle Speed Design

- **Branch**: `feat/gameplay-repair-cinematic-battle`
- **Core Modules**:
  - `scripts/combat/combat_cinematic.gd` (`CombatCinematic` — reusable tier classifier & profile builder)
  - `scripts/combat/combat_camera.gd` (`CombatCamera` — 9+ cinematic shots, floor/geometry clip avoidance, tablet aspect-safe FOV, speed-scaled interpolation)
  - `scripts/combat/combat_sequencer.gd` (`CombatSequencer` — profile-driven choreography, anticipation pauses, impact holds, enemy reactions, transformations, K.O. finishers)
  - `scripts/combat/combat_vfx.gd` (`CombatVFX` — speed-scaled 3D anime effects via `_tw(host)`)
  - `scripts/fx_overlay.gd` (`FXOverlay` — manga-style split panels, speedlines, character cut-ins, impact flashes, K.O. banners)
  - `scripts/core/game_state.gd` & `scripts/main.gd` (persistent **Battle Speed** setting in Settings modal + synchronized battle execution)
- **Automated Verification**: `./tools/run_tests.sh cinematic` (`scripts/tests/verify_cinematic_battle_and_speed.gd` — **13 PASSED | 0 FAILED**) + `./tools/run_tests.sh combat` (**15 PASSED | 0 FAILED**).

> **Transparency Note on Reference Video**: The task prompt referenced an attached Dokkan-style reference video for visual direction, however no video file was present in `/home/antigravity/upload/` during execution. The cinematic redesign was therefore engineered from the prompt's explicit Dokkan-inspired design requirements (character portrait/manga cut-ins, dramatic face close-ups, speedline backgrounds, deliberate anticipation pauses, distinct attack tiers, powerful impact frames, enemy reaction shots, and K.O. finishers) while preserving ANU's third-person hybrid turn-based combat identity.

---

## 1. Reusable Tiered Cinematic Framework (`CombatCinematic`)

Instead of hardcoding each of the 39 attacks separately—or applying identical camera cuts to every basic strike—`CombatCinematic.classify_tier()` and `CombatCinematic.build_profile()` classify every action into **9 presentation tiers** (8 active across `GameDB` attacks + `TRANSFORM` for awakenings):

| Tier | Trigger Rule | Count across 39 GameDB Attacks | Intro Camera | Manga Panel Cut-in | Prep / Anticipation / Impact Hold (at 1.0x) | Hitstop / Shake |
| --- | --- | --- | --- | --- | --- | --- |
| `BASIC` | Hero `sp == 0`, `power <= 1.25`, single target (or basic enemy) | 5 | `side_on` | No (crisp, zero excess cuts) | `0.16s / 0.08s / 0.30s` | `0.05s / 0.36` |
| `HEAVY` | Hero mid-tier heavy single strikes | 3 | `low_hero` | No | `0.26s / 0.14s / 0.44s` | `0.08s / 0.62` |
| `SWORD` | Sword/slash mid-tier skills (`iaijutsu_dash` / `slash`) | 1 | `face_closeup` | Yes | `0.28s / 0.18s / 0.46s` | `0.10s / 0.68` |
| `MARTIAL` | Rapid melee rush / flurry / vanish mid-tier skills | 2 | `low_hero` | Yes | `0.32s / 0.18s / 0.50s` | `0.10s / 0.74` |
| `ENERGY` | Mid-tier energy blasts (`Kamehameha`, `Rasengan`, `Galick Gun`, etc.) | 4 | `over_shoulder` | Yes | `0.32s / 0.20s / 0.52s` | `0.10s / 0.72` |
| `AOE` | Multi-target area attacks & sky summons | 9 | `low_hero` | Yes | `0.32s / 0.18s / 0.50s` | `0.10s / 0.74` |
| `ULTIMATE` | True supers (`power >= 2.70`, `sp >= 50`, or curated signature list) | 15 | `face_closeup` | Full manga panel + dense speedlines | `0.42s / 0.24s / 0.62s` | `0.14s / 0.92` |
| `BOSS` | Enemy `BOSS` archetype, Phase 2 bosses, or `power >= 1.55` | 1 (dynamic on enemy turns) | `low_hero` | Yes on Phase 2 | `0.34s / 0.18s / 0.50s` | `0.11s / 0.78` |
| `TRANSFORM` | Hero awakenings (`play_transformation_sequence`) | Dynamic | `transform_orbit` | Full manga panel (`AWAKENED TRANSFORMATION`) | `0.34s / 0.58s / 0.20s` | Orbit + `0.65` shake |

### Pacing & Readability Rules
- **Basic attacks (`TIER_BASIC`)** intentionally skip mid-attack camera cuts (`not is_basic` guards in `CombatSequencer`) and manga panels so normal turns feel snappy and never cause camera fatigue.
- **Mid-tier specials (`ENERGY`, `SWORD`, `MARTIAL`, `AOE`, `HEAVY`)** deliver distinct framing (`over_shoulder` for beams, `face_closeup` for sword iaijutsu, `low_hero` for AOE/martial) with moderate build-up.
- **Ultimates & Transformations (`ULTIMATE`, `TRANSFORM`, Phase-2 `BOSS`)** receive the full Dokkan treatment: dramatic close-up, angled manga cut-in banner with hero badge/emblem and speedlines, deliberate anticipation pause, impact hitstop/flash, enemy reaction shot, and dramatic K.O. finisher (`camera_smash`, `sky_launch`, or `crater_blast`) if fatal.

---

## 2. Cinematic Camera System (`CombatCamera`)

`scripts/combat/combat_camera.gd` provides reusable shot primitives aware of attacker position, target position, side (`HERO`/`ENEMY`), and arena center:
- **Framing Shots**: `set_overview`, `focus_face_closeup`, `focus_low_hero`, `focus_over_shoulder`, `focus_side_on`, `focus_dash_track`, `focus_aerial`, `focus_beam`, `focus_impact`, `focus_wide_aoe`, `focus_enemy_reaction`, `start_transform_orbit`, `focus_ko_camera_smash`, `focus_ko_sky_launch`.
- **Geometry & Floor Avoidance**: `_avoid_geometry_clip()` enforces minimum floor clearance and pulls the camera inward via physics raycast when world geometry sits between the look target and desired camera position.
- **Tablet Aspect-Ratio Readability**: `_aspect_adjusted_fov()` adapts vertical FOV cleanly across wide and taller tablet aspect ratios (e.g. `16:10`, `4:3`, `16:9`) without cropping close-up subjects.
- **Lifecycle Safety**: `enter_combat()` / `_apply_look_and_roll()` guard off-tree camera states safely, and `exit_combat()` cleanly restores the baseline exploration FOV (`60.0°`).

---

## 3. Manga Cut-In Overlay & 3D VFX Synchronization

- **`scripts/fx_overlay.gd`**:
  - Added `trigger_manga_cutin(profile, duration)` rendering angled manga panels, comic border framing, animated speedlines (density scaled by tier), speaker/franchise badge, emblem, and attack title.
  - Added `set_speed_scale(spd)` so panel decay, flash frames, combo counters, and damage popups scale cleanly with Battle Speed.
  - Added `clear_all()` called at `_start_combat()` and `_finish_combat()` so no stale banner ever persists across battles.
- **`scripts/combat/combat_vfx.gd`**:
  - Added `static var speed_scale` + `set_speed_scale(spd)` and routed every VFX tween through `_tw(host)` (`tw.set_speed_scale(speed_scale)`), keeping shockwaves, beams, spirit bombs, and hit bursts synchronized with the sequencer.
- **Freed-Node & Callback Safety (`scripts/combat/combat_sequencer.gd`)**:
  - Added `is_instance_valid()` guards on attacker, targets, and `_compute_center()` so battles never stall or crash if a target node is freed mid-sequence.

---

## 4. Battle Speed Setting & Gameplay/Presentation Separation

### User Options & Default
Exposed in the in-game **Settings** modal (`scripts/main.gd` → `_open_settings()`) as a 4-button selector backed by `GameState` (`scripts/core/game_state.gd`):
- **`0.75x — Slow` *(Initial Default)***: Chosen as the default so every anime cut-in, anticipation pause, impact hitstop, and K.O. finisher reads deliberately on mobile screens instead of blurring past too quickly.
- **`1.0x — Normal`**: Standard baseline cadence.
- **`1.25x — Fast`**: Brisk presentation for farming or repeat encounters.
- **`1.5x — Very Fast`**: Rapid presentation while retaining cut-in readability.

### Persistence & Invariance Guarantees
- **Persistence**: Stored in `GameState.settings["battle_speed"]` inside `user://anu_v2_save.json` (and `.bak`). Old saves without the key safely default to `0.75`; out-of-range values are snapped via `GameState.sanitize_battle_speed()`.
- **Synchronized Presentation Timing**: At the start of every battle, hero turn, enemy turn, guard, transformation, victory, and defeat animation, `main.gd` reads `gs.get_battle_speed()` and synchronizes `CombatSequencer`, `CombatCamera`, `CombatVFX`, `FXOverlay`, and `CharAnimController` clip playback speed.
- **Gameplay Logic Isolation**: Damage calculation (`calc_damage`), guard reduction, crit rates, SP costs, turn order, cooldowns, and XP/level progression do **not** read `battle_speed`. Verified by automated test: `0.75x` and `1.5x` produce identical damage (`154 == 154`), while real presentation duration scales cleanly (`0.75x = 2712ms` vs `1.5x = 1449ms`, ratio `1.87x`).
- **Safe Mid-Session Switching**: Changing Battle Speed between battles updates `settings["battle_speed"]` and persists immediately; active clamps (`0.5..4.0` internally to allow fast deterministic headless testing while UI constrains players to `0.75..1.5`) prevent zero/negative durations or stuck tweens.
