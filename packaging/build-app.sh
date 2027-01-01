#!/bin/sh
# Builds dist/Catchword.app from source and signs it for this Mac.
set -eu
cd "$(dirname "$0")/.."
PATH="$PATH:$HOME/.blood/bin"
# Small rather than fast: drawing and reading stay far quicker than anyone can see.
# --strip-blame leaves out the source lines a crash report would name.
BLOOD_CPU=native blood build --release --opt z --lto full --strip-blame -o catchword

app=dist/Catchword.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp packaging/Info.plist "$app/Contents/"
cp packaging/AppIcon.icns "$app/Contents/Resources/"
cp catchword "$app/Contents/MacOS/"
codesign --force --sign - "$app"
echo "$app"
