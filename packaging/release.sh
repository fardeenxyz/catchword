#!/bin/sh
# Builds a portable, Developer ID-signed release DMG for Apple Silicon Macs (macOS 15+).
#
# Usage:
#   SIGN_IDENTITY="Developer ID Application: ..." packaging/release.sh
#   SIGN_IDENTITY="Developer ID Application: ..." NOTARY_PROFILE=catchword-notary packaging/release.sh
#
# Optional:
#   NOTARY_PROFILE="<xcrun notarytool keychain profile>"
set -eu
cd "$(dirname "$0")/.."
PATH="$PATH:$HOME/.blood/bin"

SIGN_IDENTITY="${SIGN_IDENTITY:-}"
NOTARY_PROFILE="${NOTARY_PROFILE:-}"

if [ -z "$SIGN_IDENTITY" ]; then
    echo "error: SIGN_IDENTITY is required (e.g. SIGN_IDENTITY=\"Developer ID Application: Name (TEAMID)\")." >&2
    exit 1
fi

version=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" packaging/Info.plist)
app="dist/Catchword.app"
dmg="dist/Catchword-${version}-arm64.dmg"
stage="dist/dmg-stage"

# Portable Apple Silicon target (no host-specific CPU features).
BLOOD_CPU=generic blood build --release --opt z --lto full --strip-blame -o catchword

rm -rf "$app" "$dmg" "${dmg}.sha256" "$stage"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp packaging/Info.plist "$app/Contents/"
cp packaging/AppIcon.icns "$app/Contents/Resources/"
cp catchword "$app/Contents/MacOS/"

codesign --force --deep --options runtime --entitlements packaging/entitlements.plist --timestamp --sign "$SIGN_IDENTITY" "$app"
codesign --verify --deep --strict --verbose=2 "$app"

# Stage a clean drag-to-Applications DMG.
mkdir -p "$stage"
cp -R "$app" "$stage/Catchword.app"
ln -s /Applications "$stage/Applications"
hdiutil create -volname "Catchword" -srcfolder "$stage" -ov -format UDZO "$dmg"
rm -rf "$stage"

codesign --force --timestamp --sign "$SIGN_IDENTITY" "$dmg"

if [ -n "$NOTARY_PROFILE" ]; then
    xcrun notarytool submit "$dmg" --keychain-profile "$NOTARY_PROFILE" --wait
    xcrun stapler staple "$dmg"
    xcrun stapler validate "$dmg"
    spctl --assess --type open --context context:primary-signature --verbose=2 "$dmg"
else
    echo "note: NOTARY_PROFILE not set; skipping notarization and stapling."
    echo "      Store once with: xcrun notarytool store-credentials catchword-notary --apple-id YOU --team-id YOUR_TEAM_ID"
fi

(cd dist && shasum -a 256 "Catchword-${version}-arm64.dmg") > "${dmg}.sha256"
echo "app: $app"
echo "dmg: $dmg"
echo "sha256: $(cat "${dmg}.sha256")"
