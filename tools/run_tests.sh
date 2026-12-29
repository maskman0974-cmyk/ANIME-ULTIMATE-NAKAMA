#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$HOME/.local/bin:$PATH"

GODOT_TAG_PREFIX="4.3.stable"
TPL_DIR="$HOME/.local/share/godot/export_templates/4.3.stable"
DEBUG_KEYSTORE="$HOME/.local/share/godot/keystores/debug.keystore"

usage() {
  cat <<'EOF'
Usage: ./tools/run_tests.sh <command>

Commands:
  check-env         Fast check that Godot 4.3.stable, templates, keystore, and .godot/ are ready
  core              Run canonical core suite (scripts/tests/verify_v12_evolution.gd)
  chars             Run Phase 3 16-character rig/skin/animation gate (scripts/tests/verify_character_production.gd)
  combat            Run character+Dokkan combat integration & perf suite (scripts/tests/verify_character_combat_integration.gd)
  worlds            Run canonical v7.0 world QA suite (scripts/tests/verify_v7_full_qa.gd)
  gameplay          Run gameplay bugfix & 23-map navigation suite (scripts/tests/verify_gameplay_fixes.gd)
  cinematic         Run cinematic battle, Battle Speed & 5-party perf suite (scripts/tests/verify_cinematic_battle_and_speed.gd)
  all               Run full canonical regression (core + chars + combat + worlds + gameplay + cinematic)
  script <relpath>  Run a specific SceneTree test script under this repo
  -h, --help        Show this help
EOF
}

require_godot() {
  if ! command -v godot >/dev/null 2>&1; then
    echo "[ERROR] 'godot' not found on PATH. Run 'bash .agents/setup.sh' first." >&2
    exit 1
  fi
  local ver
  ver="$(godot --version 2>/dev/null || true)"
  if [[ "$ver" != "${GODOT_TAG_PREFIX}."* ]]; then
    echo "[ERROR] Expected Godot ${GODOT_TAG_PREFIX}.*, found: '${ver}'" >&2
    exit 1
  fi
}

cmd_check_env() {
  require_godot
  local ver
  ver="$(godot --version)"
  echo "[OK] Godot: $ver ($(command -v godot))"

  if [ -f "$TPL_DIR/android_debug.apk" ] && [ -f "$TPL_DIR/android_release.apk" ]; then
    echo "[OK] Android export templates: $TPL_DIR"
  else
    echo "[WARN] Android export templates missing in $TPL_DIR (run 'bash .agents/setup.sh' before APK export)"
  fi

  if [ -f "$DEBUG_KEYSTORE" ]; then
    echo "[OK] Debug keystore: $DEBUG_KEYSTORE"
  else
    echo "[WARN] Debug keystore missing at $DEBUG_KEYSTORE"
  fi

  if [ -f "$REPO_ROOT/.godot/uid_cache.bin" ]; then
    echo "[OK] Project import cache: $REPO_ROOT/.godot/"
  else
    echo "[WARN] Project import cache missing (run 'godot --headless --path . --import --quit')"
  fi
}

run_suite() {
  local script_path="$1"
  if [ ! -f "$REPO_ROOT/$script_path" ]; then
    echo "[ERROR] Test script not found: $script_path" >&2
    exit 1
  fi
  require_godot
  echo ">>> Running $script_path"
  godot --headless --path "$REPO_ROOT" --script "$script_path"
}

cmd="${1:-}"
case "$cmd" in
  check-env)
    cmd_check_env
    ;;
  core)
    run_suite "scripts/tests/verify_v12_evolution.gd"
    ;;
  chars)
    run_suite "scripts/tests/verify_character_production.gd"
    ;;
  combat)
    run_suite "scripts/tests/verify_character_combat_integration.gd"
    ;;
  worlds)
    run_suite "scripts/tests/verify_v7_full_qa.gd"
    ;;
  gameplay)
    run_suite "scripts/tests/verify_gameplay_fixes.gd"
    ;;
  cinematic)
    run_suite "scripts/tests/verify_cinematic_battle_and_speed.gd"
    ;;
  story)
    run_suite "scripts/tests/verify_story_expansion.gd"
    ;;
  v2)
    run_suite "scripts/tests/verify_v2_expansion_evolution.gd"
    ;;
  overhaul)
    run_suite "scripts/tests/verify_world_overhaul.gd"
    ;;
  fixpack)
    run_suite "scripts/tests/verify_movement_baratie_combat.gd"
    ;;
  v23)
    run_suite "scripts/tests/verify_v23_bleach_fixes_dualsense.gd"
    ;;
  v24)
    run_suite "scripts/tests/verify_v24_action_mode_and_fixes.gd"
    ;;
  v25)
    run_suite "scripts/tests/verify_v25_combat_finishers_ai.gd"
    ;;
  all)
    run_suite "scripts/tests/verify_v12_evolution.gd"
    run_suite "scripts/tests/verify_character_production.gd"
    run_suite "scripts/tests/verify_character_combat_integration.gd"
    run_suite "scripts/tests/verify_v7_full_qa.gd"
    run_suite "scripts/tests/verify_gameplay_fixes.gd"
    run_suite "scripts/tests/verify_cinematic_battle_and_speed.gd"
    run_suite "scripts/tests/verify_story_expansion.gd"
    run_suite "scripts/tests/verify_v2_expansion_evolution.gd"
    run_suite "scripts/tests/verify_world_overhaul.gd"
    run_suite "scripts/tests/verify_movement_baratie_combat.gd"
    run_suite "scripts/tests/verify_v23_bleach_fixes_dualsense.gd"
    run_suite "scripts/tests/verify_v24_action_mode_and_fixes.gd"
    run_suite "scripts/tests/verify_v25_combat_finishers_ai.gd"
    ;;
  script)
    if [ $# -lt 2 ]; then
      echo "[ERROR] Missing script path." >&2
      usage
      exit 1
    fi
    run_suite "$2"
    ;;
  -h|--help|"")
    usage
    [ -n "$cmd" ] || exit 1
    ;;
  *)
    echo "[ERROR] Unknown command: $cmd" >&2
    usage
    exit 1
    ;;
esac
