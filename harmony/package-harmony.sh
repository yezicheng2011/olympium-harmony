#!/usr/bin/env bash
set -euo pipefail

# Builds multi-ABI (arm64-v8a + armeabi-v7a + x86_64) OpenHarmony/HarmonyOS .hap and .app packages.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DIST_DIR="$SCRIPT_DIR/dist"
mkdir -p "$DIST_DIR"

cd "$SCRIPT_DIR"
HVIGOR="${HVIGOR_BIN:-$(command -v hvigorw || command -v hvigor || true)}"
if [ -z "$HVIGOR" ]; then
  echo "ERROR: hvigorw / hvigor not found. Install OpenHarmony Command Line Tools (DevEco CLI / ohpm / hvigor)." >&2
  exit 1
fi

echo "==> Building multi-ABI OpenHarmony/HarmonyOS HAP..."
"$HVIGOR" assembleHap --mode module -p product=default -p buildMode=release --no-daemon

echo "==> Building OpenHarmony/HarmonyOS APP bundle..."
"$HVIGOR" assembleApp --mode project -p product=default -p buildMode=release --no-daemon

find entry/build build -type f \( -name '*.hap' -o -name '*.app' \) -exec cp -f {} "$DIST_DIR/" \; 2>/dev/null || true

echo "Done. Harmony artifacts written to: $DIST_DIR"
ls -lh "$DIST_DIR"
