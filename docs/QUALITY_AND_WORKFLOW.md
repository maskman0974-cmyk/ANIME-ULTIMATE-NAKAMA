# ANU Quality Control, Session Efficiency, Git & APK Delivery Playbook

Operational reference complementing `AGENTS.md` and `docs/MASTER_CONTEXT.md`.

---

## 1. Existing Verification Scripts Inventory

### Canonical Active Suites (Use These)
| Suite | Script | Checks | Typical Runtime | Coverage |
| --- | --- | --- | --- | --- |
| `core` | `scripts/tests/verify_v12_evolution.gd` | 16 | ~2–3s | 23 playable 3D locations & battle arenas, `WorldStreamer` chunk culling, signature attacks, 7 enemy archetypes, 4 multi-phase bosses, treasures/landmarks/quests/portals, `CombatCamera`, `AudioMgr` (15 SFX + 5 ambience), Save v2 persistence, `scenes/main.tscn` load & instantiation. |
| `worlds` | `scripts/tests/verify_v7_full_qa.gd` | 43 | ~6s | Core scripts/water shader/combat compile, Konoha preservation (`map_konoha.glb`, no `scene`), all 8 v7.0 worlds (GameDB link, 6-map v5.0 triplanar PBR, v4/v6 GLBs, lighting & shadow distance `<= 65m`, water shader, base collisions `>= 50`, detail collisions `== 0`, 4 borders, `PlayerSpawn`, portals, baked NavMesh), 5-member party/switch/travel/Save v2. |

### Legacy / Superseded Scripts (Do Not Use as Primary Gates)
- `scripts/tests/verify_v2_loop.gd`: Outdated v2.0 assertion (`playable_count == 5`; v12 expanded playable worlds to 23). Kept for reference until progression/damage/`.bak` recovery checks are ported into M1's `verify_gameplay_core.gd`.
- `scripts/tests/verify_v3_worlds.gd`: Superseded v3.0 world scenes (`worlds/anu_v3/*`).
- `scripts/tests/verify_v7_worlds.gd`: Superseded pre-v5 texture check (`assets/worlds/anu_v3/textures/`).
- `scripts/tests/inspect_v3_glbs.gd`, `inspect_v3_slabs.gd`, `inspect_v4_v6_glbs.gd`: Manual geometry diagnostic utilities (not pass/fail gates).

---

## 2. Tiered Test Strategy

Run the lowest tier that covers what changed; do not waste time rerunning suites whose inputs did not change.

| Tier | Command | When to Run |
| --- | --- | --- |
| **Tier 0 — Env Check** | `./tools/run_tests.sh check-env` | Start of a session if unsure whether Godot `4.3.stable` and `.godot/` are already ready. Never rerun `.agents/setup.sh` if this passes. |
| **Tier 1 — Targeted / Core** | `./tools/run_tests.sh core` (or `./tools/run_tests.sh script <path>`) | After edits to gameplay scripts, `GameDB`, `GameState`, combat, audio, or `main.gd`. |
| **Tier 2 — World & Asset QA** | `./tools/run_tests.sh worlds` | After edits to `anu_worlds_v7/`, world `.tscn`/`.glb`/`.tres` assets, shaders, or `GameDB` location entries. |
| **Tier 3 — Milestone Regression** | `./tools/run_tests.sh all` | **Required** before committing/opening a PR for any meaningful gameplay, data, or world milestone. |
| **Tier 4 — Android Debug APK** | `./tools/build_android_apk.sh` | **Only** when explicitly requested by the user or when a milestone requires real-device Android tablet testing. |

### Non-Negotiable QC Rules
1. **Never report a test as passed unless it was actually executed after the final edit.**
2. **Pure documentation/workflow changes** (`.md`, shell helpers) do not require rerunning Godot world suites unless workflow scripts themselves wrap test execution (validate shell syntax with `bash -n` and run `check-env` / targeted smoke test).
3. If an asset or `.import` file is added or modified, run `godot --headless --path . --import --quit` once before testing.

---

## 3. Session Efficiency Protocol
- **Avoid full-repo scans**: Start from `git status -s`, `git log -n 5 --oneline`, and `docs/SESSION_HANDOFF.md`. Use `rg` and `git diff` to inspect only relevant symbols and files.
- **Avoid redundant setup**: `.agents/environment.json` runs automatically on fresh cloud VM boot. Inside a live session, confirm readiness with `./tools/run_tests.sh check-env` (~0.1s) instead of rerunning `.agents/setup.sh`.
- **Keep handoffs concise and current**: Before ending any session or milestone, update `docs/SESSION_HANDOFF.md` with completed work, current branch/task, exact changed files, tests actually executed (with pass/fail counts), and the single clearest next step.
- **Avoid unnecessary APK exports**: Exporting takes ~60s and produces a ~316 MB binary. Skip it during normal coding/QA milestones.

---

## 4. Git Workflow
- **Primary branch**: `dev/anu-main` (protected working baseline — never overwrite or force-push directly).
- **Legacy branch**: `main` is an older pre-v14 commit; always branch from and open PRs against **`dev/anu-main`** (`gh pr create --base dev/anu-main`).
- **Branch naming**:
  - `feat/<milestone-or-feature>` (gameplay/content milestones)
  - `fix/<issue>` (targeted bug fixes)
  - `assets/<pack-or-character>` (3D/texture integration)
  - `workflow/<topic>` (tooling, CI, docs, agent workflow)
- **Commits**: Commit coherent, tested milestones rather than tiny fragmented WIP commits.
- **Repository hygiene**: Keep `*.apk`, `*.aab`, `.godot/`, keystores, `.env*`, and temporary logs out of Git.

---

## 5. Reproducible Android Debug APK Delivery
Because the user tests on an Android tablet without local Godot, all APK builds happen in the Antigravity cloud VM:

1. **Confirm milestone & version**: Check `version/code` and `version/name` in `export_presets.cfg`. Bump them in the milestone commit when shipping a new testable build.
2. **Run full regression first**: `./tools/run_tests.sh all` (must pass `0 FAILED`).
3. **Build & verify debug APK**:
   ```bash
   ./tools/build_android_apk.sh
   ```
   - Outputs to `/tmp/anu-builds/ANU-v<versionName>-vc<versionCode>-<shortsha>-debug.apk` (outside the Git repo).
   - Verifies the APK signature with Android SDK `apksigner verify --print-certs`.
   - Use `./tools/build_android_apk.sh --dry-run` to validate build prerequisites without generating an APK.
4. **Deliver with structured release notes** (for Google Drive upload & tablet installation):
   - Version (`versionName` + `versionCode`) and package ID (`com.anu.game`)
   - Git branch & commit SHA
   - APK filename, size, and SHA-256 checksum
   - Tests actually run and their results
   - Concise bullet list of gameplay/UI changes and what to test on the Android tablet
