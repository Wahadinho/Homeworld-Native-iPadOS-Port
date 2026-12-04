#!/bin/bash
set -e
cd "$(dirname "$0")"

cmake -S . -B build \
  -G Xcode \
  -DCMAKE_SYSTEM_NAME=iOS \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0

cmake --build build --config Release -- -sdk iphoneos CODE_SIGNING_ALLOWED=NO CODE_SIGN_REQUIRED=NO CODE_SIGN_IDENTITY=""

rm -rf Payload ../Homeworld-iPadOS.ipa
mkdir -p Payload
cp -R build/Release-iphoneos/Homeworld.app Payload/

APP_DIR="Payload/Homeworld.app"
ICON_SRC="../icon.png"

if [ -f "$ICON_SRC" ]; then
  sips -z 120 120   "$ICON_SRC" --out "$APP_DIR/AppIcon60x60@2x.png" >/dev/null
  sips -z 180 180   "$ICON_SRC" --out "$APP_DIR/AppIcon60x60@3x.png" >/dev/null
  sips -z 76 76     "$ICON_SRC" --out "$APP_DIR/AppIcon76x76~ipad.png" >/dev/null
  sips -z 152 152   "$ICON_SRC" --out "$APP_DIR/AppIcon76x76@2x~ipad.png" >/dev/null
  sips -z 167 167   "$ICON_SRC" --out "$APP_DIR/AppIcon83.5x83.5@2x~ipad.png" >/dev/null
  sips -z 1024 1024 "$ICON_SRC" --out "$APP_DIR/AppIcon1024x1024.png" >/dev/null
fi

python3 - << 'PYEOF'
import plistlib

plist_path = "Payload/Homeworld.app/Info.plist"
with open(plist_path, "rb") as f:
    pl = plistlib.load(f)

bundle_id = ".".join(["www", "vrkutak", "com", "hom"])
pl["CFBundleIdentifier"] = bundle_id
pl["CFBundleDisplayName"] = "Homeworld"
pl["CFBundleName"] = "Homeworld"
pl["LSApplicationCategoryType"] = "public.app-category.games"
pl["GCSupportsGameMode"] = True

icon_files = [
    "AppIcon60x60@2x.png",
    "AppIcon60x60@3x.png",
    "AppIcon76x76~ipad.png",
    "AppIcon76x76@2x~ipad.png",
    "AppIcon83.5x83.5@2x~ipad.png",
    "AppIcon1024x1024.png",
]
pl["CFBundleIcons"] = {
    "CFBundlePrimaryIcon": {
        "CFBundleIconFiles": icon_files,
        "UIPrerenderedIcon": True,
    }
}
pl["CFBundleIcons~ipad"] = {
    "CFBundlePrimaryIcon": {
        "CFBundleIconFiles": icon_files,
        "UIPrerenderedIcon": True,
    }
}

with open(plist_path, "wb") as f:
    plistlib.dump(pl, f)
PYEOF

zip -qry ../Homeworld-iPadOS.ipa Payload
rm -rf Payload

echo "=========================================="
echo "GOTOVO! Napravljen: Homeworld-iPadOS.ipa"
echo "=========================================="
