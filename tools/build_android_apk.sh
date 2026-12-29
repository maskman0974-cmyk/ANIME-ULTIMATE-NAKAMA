#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$HOME/.local/bin:$PATH"

OUT_DIR="/tmp/anu-builds"
DRY_RUN=0
PRESET_NAME="Android"
GODOT_TAG_PREFIX="4.3.stable"
TPL_DIR="$HOME/.local/share/godot/export_templates/4.3.stable"
DEBUG_KEYSTORE="$HOME/.local/share/godot/keystores/debug.keystore"
EXPORT_CFG="$REPO_ROOT/export_presets.cfg"

usage() {
  cat <<'EOF'
Usage: ./tools/build_android_apk.sh [options]

Builds a verified Android debug APK outside the Git repository using Godot 4.3-stable.
Only run when explicitly requested or when a milestone requires real-device tablet testing.

Options:
  --out-dir <dir>   Output directory for the APK (default: /tmp/anu-builds)
  --dry-run         Validate environment, presets, and output path without exporting an APK
  -h, --help        Show this help
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --out-dir)
      if [ $# -lt 2 ]; then
        echo "[ERROR] --out-dir requires a directory path" >&2
        exit 1
      fi
      OUT_DIR="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "[ERROR] Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

# 1. Verify Godot 4.3.stable
if ! command -v godot >/dev/null 2>&1; then
  echo "[ERROR] 'godot' not found on PATH. Run 'bash .agents/setup.sh' first." >&2
  exit 1
fi
GODOT_VER="$(godot --version 2>/dev/null || true)"
if [[ "$GODOT_VER" != "${GODOT_TAG_PREFIX}."* ]]; then
  echo "[ERROR] Expected Godot ${GODOT_TAG_PREFIX}.*, found: '${GODOT_VER}'" >&2
  exit 1
fi

# 2. Verify export templates, debug keystore, and project config
for req in "$EXPORT_CFG" "$TPL_DIR/android_debug.apk" "$DEBUG_KEYSTORE" "$REPO_ROOT/.godot/uid_cache.bin"; do
  if [ ! -f "$req" ]; then
    echo "[ERROR] Missing prerequisite: $req (run 'bash .agents/setup.sh')" >&2
    exit 1
  fi
done

# 3. Locate apksigner
APKSIGNER="$(command -v apksigner 2>/dev/null || true)"
if [ -z "$APKSIGNER" ] && [ -d "${ANDROID_HOME:-/opt/android-sdk}/build-tools" ]; then
  APKSIGNER="$(find "${ANDROID_HOME:-/opt/android-sdk}/build-tools" -maxdepth 2 -name apksigner -type f | sort -V | tail -n 1 || true)"
fi
if [ -z "$APKSIGNER" ] || [ ! -x "$APKSIGNER" ]; then
  echo "[ERROR] 'apksigner' not found in PATH or ANDROID_HOME build-tools." >&2
  exit 1
fi

# 4. Read version metadata from export_presets.cfg
VERSION_CODE="$(awk -F= '/^version\/code=/{gsub(/["[:space:]]/,"",$2); print $2; exit}' "$EXPORT_CFG")"
VERSION_NAME="$(awk -F= '/^version\/name=/{gsub(/["[:space:]]/,"",$2); print $2; exit}' "$EXPORT_CFG")"
PACKAGE_NAME="$(awk -F= '/^package\/unique_name=/{gsub(/["[:space:]]/,"",$2); print $2; exit}' "$EXPORT_CFG")"
GIT_BRANCH="$(git -C "$REPO_ROOT" rev-parse --abbrev-ref HEAD)"
GIT_SHA="$(git -C "$REPO_ROOT" rev-parse --short HEAD)"

SAFE_VER="$(printf '%s' "${VERSION_NAME:-unknown}" | tr -cs 'A-Za-z0-9._-' '_')"
APK_NAME="ANU-v${SAFE_VER}-vc${VERSION_CODE:-0}-${GIT_SHA}-debug.apk"
APK_PATH="${OUT_DIR%/}/${APK_NAME}"

# Guard against writing APKs inside the tracked repo tree
case "$APK_PATH" in
  "$REPO_ROOT"/*)
    echo "[WARN] Output path is inside the repository ($APK_PATH); ensure it is never committed." >&2
    ;;
esac

echo "=== ANU Android Debug APK Preflight ==="
echo "Godot:       $GODOT_VER"
echo "Preset:      $PRESET_NAME"
echo "Package:     ${PACKAGE_NAME:-unknown}"
echo "Version:     ${VERSION_NAME:-unknown} (versionCode ${VERSION_CODE:-unknown})"
echo "Git:         ${GIT_BRANCH} @ ${GIT_SHA}"
echo "apksigner:   $APKSIGNER"
echo "Output APK:  $APK_PATH"

if [ "$DRY_RUN" -eq 1 ]; then
  echo "[DRY-RUN] All prerequisites verified. No APK generated."
  exit 0
fi

mkdir -p "$OUT_DIR"
rm -f "$APK_PATH"

echo ">>> Exporting debug APK..."
godot --headless --path "$REPO_ROOT" --export-debug "$PRESET_NAME" "$APK_PATH"

if [ ! -s "$APK_PATH" ]; then
  echo "[ERROR] Export finished but APK is missing or empty: $APK_PATH" >&2
  exit 1
fi

echo ">>> Verifying APK signature..."
"$APKSIGNER" verify --print-certs "$APK_PATH"

APK_SIZE="$(du -h "$APK_PATH" | awk '{print $1}')"
APK_SHA256="$(sha256sum "$APK_PATH" | awk '{print $1}')"

cat <<EOF

=== ANU APK Delivery Summary ===
File:        $APK_PATH
Size:        $APK_SIZE
SHA-256:     $APK_SHA256
Package:     ${PACKAGE_NAME:-unknown}
Version:     ${VERSION_NAME:-unknown} (versionCode ${VERSION_CODE:-unknown})
Branch/SHA:  ${GIT_BRANCH} @ ${GIT_SHA}
Build Type:  Android Debug (headless Godot ${GODOT_VER})
EOF
