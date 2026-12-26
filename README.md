# Anime Ultimate Nakama (ANU)

Private single-player 3D anime crossover adventure RPG (One Piece × Naruto × Dragon Ball Z) built with **Godot `4.3-stable`** (`GL Compatibility`) for Android (`com.anu.game`).

## Development Workflow
All development, testing, asset integration, and Android APK builds run in the Antigravity cloud environment using pinned **Godot `4.3-stable`**.

- **[AGENTS.md](AGENTS.md)** — Permanent agent instructions, constraints, and session rules
- **[docs/SESSION_HANDOFF.md](docs/SESSION_HANDOFF.md)** — Current session state, recent changes, and next steps *(start here)*
- **[docs/MASTER_CONTEXT.md](docs/MASTER_CONTEXT.md)** — Architecture, implemented vs. planned features, and known limitations
- **[docs/BACKLOG.md](docs/BACKLOG.md)** — Prioritized development milestones
- **[docs/QUALITY_AND_WORKFLOW.md](docs/QUALITY_AND_WORKFLOW.md)** — Test tiers, Git workflow, and Android APK delivery

## Quick Commands (Cloud Environment)
```bash
./tools/run_tests.sh check-env   # Verify Godot 4.3, export templates, and .godot/ cache
./tools/run_tests.sh core        # Fast core verification (16 checks, ~2-3s)
./tools/run_tests.sh worlds      # v7.0 world & asset QA (43 checks, ~6s)
./tools/run_tests.sh all         # Full milestone regression (59 checks, ~9s)
./tools/build_android_apk.sh     # Build & verify debug APK (only when explicitly needed)
```
