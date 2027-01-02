#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p .build/electron
runtime=electron-v45.8.3-win32-x64.zip
archive=.build/electron/$runtime
if [[ ! -f $archive ]]; then
  curl -fL "https://github.com/electron/electron/releases/download/v45.8.3/$runtime" -o "$archive"
fi
echo "ecd177071a451c969516cc945187ea1c9dcd5c95804c852081e8d36a994c7600  $archive" | shasum -a 256 -c -
stage=$(mktemp -d .build/windows.XXXXXX)
dir=$stage/Senpai
unzip -q "$archive" -d "$dir"
mv "$dir/electron.exe" "$dir/Senpai.exe"
mv "$dir/resources/default_app.asar" "$stage/"
dest=$dir/resources/app
mkdir -p "$dest/img"
cp Windows/{package.json,main.js,schedule.js,preload.js,index.html,index.js,popup.html,popup.js,style.css} "$dest/"
cp docs/img/{Pip,Kiri,Surya,Bijli,senpai}.png docs/img/dusk.jpg "$dest/img/"
echo "$dest"
(cd "$stage" && zip -qr Senpai-Windows-x64.zip Senpai)
mv "$stage/Senpai-Windows-x64.zip" .build/
