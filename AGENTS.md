# AGENTS.md — Anime Ultimate Nakama (ANU)

Permanent instructions for AI coding agents working on **Anime Ultimate Nakama** in the Antigravity cloud environment.

## 1. Working Model & Hard Constraints
- **Cloud-only workflow**: All development, coding, asset integration, testing, and Android APK building happen inside the Antigravity Linux `x86_64` cloud environment. The user uses only an Android tablet and iPhone and does **not** install or run Godot locally.
- **Pinned engine version**: **Godot `4.3-stable`** (`4.3.stable.official.77dcf97d8`, `GL Compatibility` renderer). **Never** upgrade Godot or `project.godot` engine version without explicit user approval.
- **Source of truth**: GitHub (`maskman0974-cmyk/ANIME-ULTIMATE-NAKAMA`, primary branch `dev/anu-main`). Google Drive is used only for large backups and APK distribution.
- **No secrets in Git**: Never commit keystores (`*.keystore`, `*.jks`), passwords, tokens, `export_presets.local.cfg`, `.env*`, or generated binaries (`*.apk`, `*.aab`).

## 2. Session Start Protocol (Efficiency First)
Follow this order to avoid wasting context or tool calls:
1. **Check workspace & recent state first**:
   - Run `git status -s` and `git log -n 5 --oneline` (and `git diff --stat` if working on an in-progress branch).
   - Read `docs/SESSION_HANDOFF.md` to recover current task, changed files, test status, and next steps.
   - Read `docs/MASTER_CONTEXT.md` and `docs/BACKLOG.md` only for sections relevant to the current task — **do not rescan the entire repository** or re-read large asset directories (`models/`, `assets/`, `textures/`) unless the task directly modifies them.
2. **Do not repeat environment setup**:
   - Run `./tools/run_tests.sh check-env` (or `godot --version`). If `4.3.stable` and `.godot/` already exist, **do not** rerun `.agents/setup.sh` or `godot --import`.
3. **Inspect before changing**:
   - Always inspect the exact target script(s)/scene(s) and their callers (`rg`) before editing.

## 3. Preservation & Engineering Rules
- **Preserve working systems**: Do not rewrite working gameplay, UI, save, audio, or world systems without a concrete defect or approved backlog milestone.
- **Protected baselines** (verified by automated QA):
  - **`LOC_NAR_KONOHA`**: Keep `map = "res://models/map_konoha.glb"` and no `scene` override unless explicitly requested.
  - **5 priority rigged heroes** (`hero_luffy`, `hero_zoro`, `hero_naruto`, `hero_kakashi`, `hero_goku` in `models/`): Keep IDs, model paths, and rigs intact.
  - **16 v10.0 rigged & animated characters** (`assets/characters/anu_v10_rigged/*.glb` & `scenes/*.tscn`): Maintain 29+ bone skeletons, 9 facial blend shapes, 17 clips, and `CharAnimController` integration; keep `assets/characters/anu_v9/*.glb` untouched as immutable source backups (excluded from Android APK).
  - **8 v7.0 upgraded worlds** (`anu_worlds_v7/scenes/*.tscn`): Maintain v5.0 6-map triplanar PBR materials, base-only collisions (`det_cols == 0`), 4 world borders, `PlayerSpawn`, portals, and baked NavMeshes.
  - **Save v2 backward compatibility** (`user://anu_v2_save.json` + `.bak` in `scripts/core/game_state.gd`): Never break existing save fields; always default newly added fields safely on load.
- **Ignore legacy/superseded files unless explicitly cleaning them up**:
  - `scripts/game_data.gd` (unused legacy `ANUData`), `worlds/anu_v3/`, `assets/worlds/anu_v2/`, `assets/worlds/anu_v3/`, `assets/characters/anu_v9/` (immutable backups), `tools/build_v3_worlds.gd`, `scripts/tests/verify_v2_loop.gd`, `scripts/tests/verify_v3_worlds.gd`, `scripts/tests/verify_v7_worlds.gd`, and `ANU_Productiedocumentatie_v1.0.zip` (historical design archive).
- **Avoid unnecessary rewrites**: Prefer surgical edits. `scripts/main.gd` is currently monolithic (~1,775 lines); keep edits localized unless executing the dedicated refactor milestone (`M5`).

## 4. Coding, Asset Integration & Documentation Rules
- **GDScript (Godot 4.3)**:
  - Keep strict `GL Compatibility` mobile compatibility (no Vulkan-only Forward+ features; keep shadow distances mobile-safe `<= 65m` on v7 worlds).
  - Match existing typed GDScript style (`:=`, explicit parameter/return types, `class_name` static utilities for stateless helpers).
- **Asset Integration**:
  - Do not regenerate existing models, textures, or scenes unless explicitly requested.
  - When adding/replacing assets, wire them cleanly in `scripts/core/game_db.gd` (or the target `.tscn`), run `godot --headless --path . --import --quit` once, and verify via `./tools/run_tests.sh chars`, `combat`, or `worlds`.
  - Never commit `.godot/` cache files.
- **Documentation**:
  - Keep `docs/SESSION_HANDOFF.md` updated at the end of every session/milestone.
  - Update `docs/BACKLOG.md` when milestone status changes and `docs/MASTER_CONTEXT.md` when architecture, implemented features, or known limitations change.

## 5. Quality Control & Testing
See `docs/QUALITY_AND_WORKFLOW.md` for full details.
- **Reuse existing canonical suites** via `./tools/run_tests.sh`:
  - `./tools/run_tests.sh core` → `scripts/tests/verify_v12_evolution.gd` (16 checks, ~2–3s)
  - `./tools/run_tests.sh chars` → `scripts/tests/verify_character_production.gd` (97 checks, ~3s)
  - `./tools/run_tests.sh combat` → `scripts/tests/verify_character_combat_integration.gd` (15 checks, ~3s)
  - `./tools/run_tests.sh worlds` → `scripts/tests/verify_v7_full_qa.gd` (43 checks, ~6s)
  - `./tools/run_tests.sh all` → full canonical regression (171 checks, ~14s)
- **Targeted execution**: Run `core` for script/gameplay/DB/state changes; run `worlds` when touching world scenes, materials, GLBs, or `GameDB` world entries; run `all` as the final regression gate for any meaningful gameplay milestone. Skip expensive checks when relevant inputs did not change (e.g., pure docs changes).
- **Strict honesty rule**: **Never report a test as passed unless it was actually executed in the current session after the final edit.** Report exact pass/fail counts or note explicitly if skipped and why.

## 6. Git Workflow
- **`dev/anu-main`** is the primary development branch (do not target legacy `main`).
- Create a dedicated feature branch off `dev/anu-main` for substantial changes (`feat/<topic>`, `fix/<topic>`, `workflow/<topic>`, `assets/<topic>`). Never force-push or directly overwrite `dev/anu-main`.
- Commit coherent, tested milestones with clear messages; open PRs targeting `--base dev/anu-main`.
- Keep large generated binaries (`*.apk`, `*.aab`) and temporary files out of Git.

## 7. Android APK Delivery
- **Never export an APK automatically** unless explicitly requested by the user OR a milestone specifically requires real-device Android tablet testing.
- When an APK is requested, use `./tools/build_android_apk.sh` (outputs outside the repo to `/tmp/anu-builds/`, verifies signature with `apksigner`).
- Every delivered APK must report: `versionCode`, `versionName`, commit SHA, branch, APK filename/size, SHA-256 checksum, and a concise change summary for Google Drive distribution.
