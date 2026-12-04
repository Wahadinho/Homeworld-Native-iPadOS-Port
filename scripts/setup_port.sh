#!/bin/bash
set -e
PORT_ROOT="(cd "(dirname "$0")/.." && pwd)"
TARGET_DIR="1:-HOME/Homeworld}"
if [ ! -d "$TARGET_DIR" ]; then
git clone github.com "$TARGET_DIR"
fi
cd "$TARGET_DIR"
mkdir -p ios-port
cp -R "$PORT_ROOT/ios-port/"* ios-port/
cp "$PORT_ROOT/assets/icon.png" ./icon.png 2>/dev/null || true
chmod +x ios-port/build_ipa.sh
git apply --check "$PORT_ROOT/patches/homeworld-ipados-port.patch" && git apply "$PORT_ROOT/patches/homeworld-ipados-port.patch"
echo "GOTOVO! iPadOS port sloj i patch su primenjeni u: $TARGET_DIR"
