# Anime Ultimate Nakama (ANU)

Private single-player 3D anime crossover adventure RPG (One Piece × Naruto × Dragon Ball Z) built with **Godot `4.3-stable`** (`GL Compatibility`) for Android (`com.anu.game`).

## Development Workflow
All development, testing, asset integration, and Android APK builds run in the Antigravity cloud environment using pinned **Godot `4.3-stable`**.

- **[AGENTS.md](AGENTS.md)** — Permanent agent instructions, constraints, and session rules
- **[docs/SESSION_HANDOFF.md](docs/SESSION_HANDOFF.md)** — Current session state, recent changes, and next steps *(start here)*
- **[docs/MASTER_CONTEXT.md](docs/MASTER_CONTEXT.md)** — Architecture, implemented vs. planned features, and known limitations
- **[docs/BACKLOG.md](docs/BACKLOG.md)** — Prioritized development milestones
- **[docs/QUALITY_AND_WORKFLOW.md](docs/QUALITY_AND_WORKFLOW.md)** — Test tiers, Git workflow, and Android APK delivery
- **[docs/GAMEPLAY_BUGFIX_REPORT.md](docs/GAMEPLAY_BUGFIX_REPORT.md)** — Gameplay bug root causes & 23-map navigation audit
- **[docs/CHARACTER_VISUAL_QUALITY_REPORT.md](docs/CHARACTER_VISUAL_QUALITY_REPORT.md)** — v11 character visual fidelity vs. Zoro benchmark
- **[docs/CINEMATIC_BATTLE_DESIGN.md](docs/CINEMATIC_BATTLE_DESIGN.md)** — Tiered Dokkan-style cinematic combat & Battle Speed design
- **[docs/STORY_EXPANSION_CONTENT_REPORT.md](docs/STORY_EXPANSION_CONTENT_REPORT.md)** — *The Shattered Nexus Saga* (24 missions, 3 Konoha-scale maps, 196 portraits & playtime breakdown)

## Quick Commands (Cloud Environment)
```bash
./tools/run_tests.sh check-env   # Verify Godot 4.3, export templates, and .godot/ cache
./tools/run_tests.sh core        # Fast core verification (16 checks)
./tools/run_tests.sh chars       # 16 rigged characters production gate (97 checks)
./tools/run_tests.sh combat      # Character/Dokkan combat integration & perf (15 checks)
./tools/run_tests.sh worlds      # v7.0 world & asset QA (43 checks)
./tools/run_tests.sh gameplay    # Spawn, item pickup, Konoha stairs & Baratie QA (13 checks)
./tools/run_tests.sh cinematic   # Tiered cinematics, Battle Speed & 7-actor perf (13 checks)
./tools/run_tests.sh story       # Story expansion arcs, 196 portraits, 3 maps & Save v2 QA (13 checks)
./tools/run_tests.sh all         # Full 7-suite milestone regression (210 checks)
./tools/build_android_apk.sh     # Build & verify debug APK (only when explicitly needed)
```
