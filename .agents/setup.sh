#!/usr/bin/env bash
set -euo pipefail

GODOT_VER="4.3-stable"
GODOT_TAG_PREFIX="4.3.stable"
INSTALL_DIR="$HOME/.local/bin"
TPL_DIR="$HOME/.local/share/godot/export_templates/4.3.stable"
KEYSTORE_DIR="$HOME/.local/share/godot/keystores"
DEBUG_KEYSTORE="$KEYSTORE_DIR/debug.keystore"

mkdir -p "$INSTALL_DIR"

# Ensure non-interactive bash shells pick up ~/.local/bin from ~/.bashrc
if [ -f "$HOME/.bashrc" ]; then
  sed -i '/case \$- in/,/esac/d' "$HOME/.bashrc" 2>/dev/null || true
fi
touch "$HOME/.bashrc"
grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.bashrc" || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
export PATH="$INSTALL_DIR:$PATH"

# 1. Install Godot 4.3-stable (Linux x86_64)
if [ ! -x "$INSTALL_DIR/godot" ] || ! "$INSTALL_DIR/godot" --version 2>/dev/null | grep -q "^${GODOT_TAG_PREFIX}"; then
  tmp_dir="$(mktemp -d)"
  trap 'rm -rf "$tmp_dir"' EXIT
  curl -fsSL -o "$tmp_dir/godot.zip" \
    "https://github.com/godotengine/godot/releases/download/${GODOT_VER}/Godot_v${GODOT_VER}_linux.x86_64.zip"
  unzip -oq "$tmp_dir/godot.zip" -d "$tmp_dir"
  mv -f "$tmp_dir/Godot_v${GODOT_VER}_linux.x86_64" "$INSTALL_DIR/godot"
  chmod +x "$INSTALL_DIR/godot"
  rm -rf "$tmp_dir"
  trap - EXIT
fi

# 2. Install Godot 4.3-stable Android export templates
if [ ! -f "$TPL_DIR/android_debug.apk" ] || [ ! -f "$TPL_DIR/android_release.apk" ]; then
  tmp_dir="$(mktemp -d)"
  trap 'rm -rf "$tmp_dir"' EXIT
  curl -fsSL -o "$tmp_dir/templates.tpz" \
    "https://github.com/godotengine/godot/releases/download/${GODOT_VER}/Godot_v${GODOT_VER}_export_templates.tpz"
  mkdir -p "$TPL_DIR"
  unzip -oq "$tmp_dir/templates.tpz" "templates/android_*" "templates/version.txt" -d "$tmp_dir"
  mv -f "$tmp_dir/templates/"* "$TPL_DIR/"
  rm -rf "$tmp_dir"
  trap - EXIT
fi

# 3. Generate standard Android debug keystore for headless debug APK exports
if [ ! -f "$DEBUG_KEYSTORE" ] && command -v keytool >/dev/null 2>&1; then
  mkdir -p "$KEYSTORE_DIR"
  keytool -genkeypair -v \
    -keystore "$DEBUG_KEYSTORE" \
    -storepass android \
    -alias androiddebugkey \
    -keypass android \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1
fi

# 4. Import project resources into .godot/ cache
godot --headless --path . --import --quit
