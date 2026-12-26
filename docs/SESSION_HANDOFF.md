# ANU Session Handoff

Update this file at the end of every milestone or session. Next sessions should read this first instead of rescanning the repository.

---

## Current State
- **Last Updated**: 2026-12-26
- **Primary Branch**: `dev/anu-main` (HEAD at PR #1 merge `845b5df`; workflow setup on branch `workflow/permanent-dev-workflow`)
- **Engine**: Godot `4.3.stable.official.77dcf97d8` (`GL Compatibility`), Android export templates (`4.3.stable`), debug keystore, and `.godot/` cache verified in cloud VM
- **App Version (`export_presets.cfg`)**: `versionName = 9.0.0-v14-chars`, `versionCode = 15`, `com.anu.game`

## Completed Work
1. **PR #1 merged into `dev/anu-main`** (`845b5df`): Added repo-scoped `.agents/environment.json` and `.agents/setup.sh` for automated Godot 4.3-stable + Android export template setup in cloud sessions.
2. **Permanent development workflow established** (branch `workflow/permanent-dev-workflow`):
   - Created persistent root `AGENTS.md`.
   - Created concise `docs/MASTER_CONTEXT.md`, prioritized `docs/BACKLOG.md`, operational `docs/QUALITY_AND_WORKFLOW.md`, and this `docs/SESSION_HANDOFF.md`.
   - Updated outdated `README.md` to reflect Godot 4.3 and link directly to workflow docs.
   - Added reusable `tools/run_tests.sh` (tiered test runner + fast `check-env`) and `tools/build_android_apk.sh` (reproducible out-of-repo Android debug APK builder with `--dry-run`).
   - Zero gameplay scripts, scenes, assets, `project.godot`, or `export_presets.cfg` modified; no APK generated.

## Active Task / Branch
- **Branch**: `workflow/permanent-dev-workflow` (PR targeting `dev/anu-main`)
- **Status**: Complete and ready for merge into `dev/anu-main`.

## Changed Files (Current Milestone)
- `AGENTS.md` (new)
- `README.md` (updated from stale Unity notice to Godot 4.3 + workflow entry points)
- `docs/MASTER_CONTEXT.md` (new)
- `docs/BACKLOG.md` (new)
- `docs/QUALITY_AND_WORKFLOW.md` (new)
- `docs/SESSION_HANDOFF.md` (new)
- `tools/run_tests.sh` (new, executable)
- `tools/build_android_apk.sh` (new, executable)

## Tests Executed & Results
- `bash -n tools/run_tests.sh tools/build_android_apk.sh`: **PASS** (exit 0)
- `./tools/run_tests.sh check-env`: **PASS** (Godot `4.3.stable.official.77dcf97d8`, Android export templates, debug keystore, and `.godot/` verified)
- `./tools/build_android_apk.sh --dry-run`: **PASS** (all prerequisites verified, `apksigner` 35.0.0 detected, no APK generated)
- `./tools/run_tests.sh all`:
  - `scripts/tests/verify_v12_evolution.gd`: **16 PASSED, 0 FAILED**
  - `scripts/tests/verify_v7_full_qa.gd`: **43 PASSED, 0 FAILED**

## Next Steps
1. Merge the permanent workflow PR into `dev/anu-main`.
2. Start **Milestone M1** (`docs/BACKLOG.md`): create branch `feat/m1-core-gameplay-qa` off `dev/anu-main` to add `scripts/tests/verify_gameplay_core.gd` (all 21 character scenes + 6 bosses, Lv 1–50 progression formulas, combat math, boss phase-2 transitions, and Save v2 `.bak` recovery) and fix any uncovered core gameplay issues.
