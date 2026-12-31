#!/bin/sh
# Builds dist/Catchword.app from source and signs it for this Mac.
set -eu
cd "$(dirname "$0")/.."
PATH="$HOME/.blood/bin:$PATH"
BLOOD_CPU=native blood build --release --opt 3 --lto thin -o catchword

app=dist/Catchword.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp packaging/Info.plist "$app/Contents/"
cp packaging/AppIcon.icns "$app/Contents/Resources/"
cp catchword "$app/Contents/MacOS/"
codesign --force --sign - "$app"
echo "$app"
