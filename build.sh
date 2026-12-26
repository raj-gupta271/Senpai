#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export MACOSX_DEPLOYMENT_TARGET=15.0
mkdir -p .build
stage=$(mktemp -d "$PWD/.build/staging.XXXXXX")
app="$stage/Senpai.app"
contents="$app/Contents"
mkdir -p "$contents/MacOS" "$contents/Resources"
cp Resources/Info.plist "$contents/"
plutil -lint "$contents/Info.plist"
iconutil -c icns Assets/Senpai.iconset -o "$contents/Resources/Senpai.icns"
if [[ -z "${CI:-}" && -d Local/Sprites ]]; then
    for image in Local/Sprites/*.png; do
        [[ -f "$image" ]] && cp "$image" "$contents/Resources/"
    done
fi
swiftc -swift-version 5 -O -module-name Senpai Sources/*.swift -o "$contents/MacOS/Senpai"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
if [[ -e .build/Senpai.app ]]; then
    mv .build/Senpai.app "$stage/previous.app"
fi
mv "$app" .build/Senpai.app
if [[ -d "$stage/previous.app" ]]; then
    rm -rf "$stage/previous.app"
fi
rmdir "$stage"
echo "Built .build/Senpai.app"
