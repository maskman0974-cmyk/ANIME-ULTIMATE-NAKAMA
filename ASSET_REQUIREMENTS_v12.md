# Anime Ultimate Nakama v12 (v2.1) — External Asset Requirements

This manifest explicitly separates dedicated 3D assets already integrated in the project from integration-ready placeholders and procedural animations awaiting licensed production assets.

## 1. Characters with Dedicated GLB Models (11 Heroes + 4 Bosses)
- **One Piece**: `hero_luffy.glb`, `hero_zoro.glb`, `hero_nami.glb`, `enemy_buggy.glb`, `enemy_arlong.glb`
- **Naruto**: `hero_naruto.glb`, `hero_kakashi.glb`, `hero_sasuke.glb`, `enemy_itachi.glb`, `enemy_zabuza.glb`
- **Dragon Ball Z**: `hero_goku.glb`, `hero_vegeta.glb`, `hero_a18.glb`, `enemy_frieza.glb`, `enemy_cell.glb`

## 2. Roster Characters Using Integration-Ready Styled Placeholders (10 Heroes)
All 10 are fully wired in `GameDB`, `GameState`, Nakama-Dex (explicitly labeled as placeholders), Party, and Combat. Drop in licensed GLB files at the paths below and set `"has_custom_model": true` in `scripts/core/game_db.gd`:
- **One Piece**: `hero_sanji.glb`, `hero_shanks.glb`, `hero_whitebeard.glb`, `hero_law.glb`
- **Naruto**: `hero_sakura.glb`, `hero_gaara.glb`, `hero_madara.glb`
- **Dragon Ball Z**: `hero_gohan.glb`, `hero_piccolo.glb`, `hero_trunks.glb`

## 3. Additional Boss & Enemy Models Recommended
- `enemy_morgan.glb` (Shells Town), `enemy_krieg.glb` (Baratie), `enemy_crocodile.glb` (Alabasta), `enemy_kaido.glb` (Wano), `enemy_haku.glb` (Land of Waves)

## 4. Skeletal Animation Clips (Currently Driven by Procedural CombatSequencer)
`scripts/combat/combat_sequencer.gd` provides reusable 7-stage procedural combat choreography (prep crouch, dash, lunge, VFX sync, knockback recoil, KO collapse, recovery) so combat is immediately playable without external clips. For final production polish, import skeletal animation clips per character:
- `idle`, `walk`, `run`, `jump`, `guard`, `hit_react`, `ko`
- Signature attack clips: `rubber_punch`, `sword_cross_slash`, `rasengan_thrust`, `chidori_dash`, `beam_charge`, `beam_fire`, `spirit_bomb_raise`, `transform_powerup`

## 5. Audio
All 15 SFX events and 5 looping world ambience beds in `scripts/core/audio_mgr.gd` are 100% original procedural 16-bit WAV audio generated at runtime (zero copyrighted audio).
