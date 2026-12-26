#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
app=.build/Senpai.app
codesign --verify --strict "$app"
if [[ -n "$(find "$app/Contents/Resources" -type f ! -name Senpai.icns -print -quit)" ]]; then
    echo "Unexpected resources in the bundle. Run CI=true ./build.sh before packaging." >&2
    exit 1
fi
zip=".build/Senpai-macOS-$(uname -m).zip"
ditto -c -k --keepParent "$app" "$zip"
unzip -tq "$zip"
echo "Packaged $zip"
