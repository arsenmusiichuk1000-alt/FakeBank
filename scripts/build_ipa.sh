#!/usr/bin/env bash
# Builds an unsigned NovaBank.ipa on macOS with Xcode + XcodeGen.
# Usage: ./scripts/build_ipa.sh
set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "xcodegen not found. Install it with: brew install xcodegen" >&2
  exit 1
fi

xcodegen generate

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

xcodebuild \
  -project NovaBank.xcodeproj \
  -scheme NovaBank \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$TMP_DIR/NovaBank.xcarchive" \
  -derivedDataPath "$TMP_DIR/DerivedData" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGN_ENTITLEMENTS="" \
  DEVELOPMENT_TEAM="" \
  archive

APP_PATH="$TMP_DIR/NovaBank.xcarchive/Products/Applications/NovaBank.app"
test -d "$APP_PATH" || { echo "Build failed: app not found in archive" >&2; exit 1; }

mkdir -p "$TMP_DIR/Payload" build
cp -R "$APP_PATH" "$TMP_DIR/Payload/"
(cd "$TMP_DIR" && zip -qry NovaBank.ipa Payload)
cp "$TMP_DIR/NovaBank.ipa" build/NovaBank-unsigned.ipa

echo "Built: $(pwd)/build/NovaBank-unsigned.ipa"
