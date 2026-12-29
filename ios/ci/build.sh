#!/usr/bin/env bash
# Builds Levels for iOS without any Apple signing and packages an unsigned .ipa
# for AltStore / SideStore to re-sign on the device with a free Apple ID.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT/ios"

echo "== xcodebuild =="
xcodebuild -version

echo "== xcodegen =="
xcodegen generate

echo "== build =="
xcodebuild \
  -project Levels.xcodeproj \
  -scheme Levels \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

APP="build/Build/Products/Release-iphoneos/Levels.app"
if [ ! -d "$APP" ]; then
  echo "FAILED: no app bundle at $APP"
  exit 1
fi

# Widget data source. Prefer the workflow env, else the optional file, else leave empty.
GIST_URL="${LEVELS_GIST_URL:-}"
if [ -z "$GIST_URL" ] && [ -f "$ROOT/ios/GistURL.txt" ]; then
  GIST_URL="$(tr -d '[:space:]' < "$ROOT/ios/GistURL.txt")"
fi
if [ -n "$GIST_URL" ]; then
  echo "== baking widget gist url =="
  for PL in "$APP/Info.plist" "$APP/PlugIns/LevelsWidgetExtension.appex/Info.plist"; do
    /usr/libexec/PlistBuddy -c "Set :LevelsGistURL $GIST_URL" "$PL" 2>/dev/null \
      || /usr/libexec/PlistBuddy -c "Add :LevelsGistURL string $GIST_URL" "$PL"
  done
else
  echo "== no gist url baked (widget will ask to open the app) =="
fi

echo "== ad-hoc sign with the app group request =="
ENT="$ROOT/ios/ci/appgroup.entitlements"
if [ -f "$ENT" ]; then
  codesign -f -s - --entitlements "$ENT" "$APP/PlugIns/LevelsWidgetExtension.appex"
  codesign -f -s - --entitlements "$ENT" "$APP"
  echo "-- app entitlements --"
  codesign -d --entitlements :- "$APP" 2>/dev/null | head -20
  echo "-- widget entitlements --"
  codesign -d --entitlements :- "$APP/PlugIns/LevelsWidgetExtension.appex" 2>/dev/null | head -20
else
  echo "no entitlements file, leaving the build unsigned"
fi

echo "== package ipa =="

rm -rf out Levels.ipa
mkdir -p out/Payload
cp -R "$APP" out/Payload/Levels.app
( cd out && /usr/bin/zip -qry ../Levels.ipa Payload )

ls -la Levels.ipa
echo "== contents =="
unzip -l Levels.ipa | head -40
echo "== plist check =="
/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$APP/Info.plist"
/usr/libexec/PlistBuddy -c "Print :MinimumOSVersion" "$APP/Info.plist"
/usr/libexec/PlistBuddy -c "Print :LevelsGistURL" "$APP/PlugIns/LevelsWidgetExtension.appex/Info.plist" || true
