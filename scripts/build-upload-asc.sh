#!/bin/bash
set -euo pipefail

# Archive → export → upload to App Store Connect using the ASC API KEY
# (.p8) — NO keychain, NO deprecated altool, NO app-specific password.
# Models FlowPilot's build-appstore.sh (the cleanest of Jason's apps).
#
# Why this exists: the old upload.sh used `xcrun altool` (deprecated) +
# `@keychain:AC_PASSWORD`, and the macOS .pkg path needed a hand-built
# temp signing keychain (roastmate-signing.keychain-db). Passing the ASC
# API key to xcodebuild + automatic signing (-allowProvisioningUpdates)
# lets Xcode fetch/manage the distribution + Mac-Installer certs itself,
# and ExportOptions destination=upload uploads directly. So neither the
# temp keychain nor altool is needed.
#
# Usage:
#   ./scripts/build-upload-asc.sh                 # iOS (scheme RoastMate)
#   SCHEME=RoastMateMac DESTINATION='generic/platform=macOS' ./scripts/build-upload-asc.sh
#
# The ASC API key (DMMFP6XTXX) is shared across Jason's apps. Override
# via API_KEY_ID / API_ISSUER / API_KEY_PATH if needed.

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SCHEME="${SCHEME:-RoastMate}"
DESTINATION="${DESTINATION:-generic/platform=iOS}"
EXPORT_PLIST="${EXPORT_PLIST:-$PROJECT_DIR/ExportOptions-upload.plist}"

# Work outside ~/Documents: iCloud's file attributes break `codesign --strict`
# there. The finished archive is copied to build/ under a name of its own, so a
# shipped version's dSYMs are never overwritten.
setting() { awk -v k="$1:" '$1 == k { gsub(/"/, "", $2); print $2; exit }' "$PROJECT_DIR/project.yml"; }
VERSION="$(setting MARKETING_VERSION)"
BUILD="$(setting CURRENT_PROJECT_VERSION)"
[ -n "$VERSION" ] && [ -n "$BUILD" ] || { echo "ERROR: no version or build number in project.yml"; exit 1; }
WORK_DIR="${WORK_ROOT:-$HOME/Library/Caches/RoastMate-build}/release-$VERSION-b$BUILD"
ARCHIVE_PATH="$WORK_DIR/$SCHEME.xcarchive"
EXPORT_PATH="$WORK_DIR/Export-$SCHEME"
KEEP_PATH="$PROJECT_DIR/build/$SCHEME-v$VERSION-b$BUILD.xcarchive"

API_KEY_ID="${API_KEY_ID:-DMMFP6XTXX}"
API_ISSUER="${API_ISSUER:-c5671c11-49ec-47d9-bd38-5e3c1a249416}"
API_KEY_PATH="${API_KEY_PATH:-$HOME/private_keys/AuthKey_${API_KEY_ID}.p8}"

if [ ! -f "$API_KEY_PATH" ]; then
  echo "ERROR: ASC API key not found at $API_KEY_PATH"
  echo "       (set API_KEY_PATH, or drop AuthKey_<id>.p8 in ~/private_keys/)"
  exit 1
fi

if [ -e "$KEEP_PATH" ]; then
  echo "ERROR: $KEEP_PATH exists. Raise the build number, or move that archive away if it was never uploaded."
  exit 1
fi
if ! git -C "$PROJECT_DIR" diff --quiet HEAD --; then
  echo "ERROR: tracked files are modified. Commit first, so the build matches a commit."
  git -C "$PROJECT_DIR" status --short --untracked-files=no
  exit 1
fi

# Passed to BOTH archive and export so automatic signing can talk to ASC.
AUTH=(
  -authenticationKeyPath "$API_KEY_PATH"
  -authenticationKeyID "$API_KEY_ID"
  -authenticationKeyIssuerID "$API_ISSUER"
  -allowProvisioningUpdates
)

mkdir -p "$WORK_DIR"
rm -rf "$ARCHIVE_PATH" "$EXPORT_PATH"

echo "=== Step 1/2: Archiving $SCHEME $VERSION ($BUILD) for $DESTINATION at $(git -C "$PROJECT_DIR" rev-parse --short HEAD) ==="
xcodebuild archive \
  -project "$PROJECT_DIR/RoastMate.xcodeproj" \
  -scheme "$SCHEME" \
  -configuration Release \
  -destination "$DESTINATION" \
  -archivePath "$ARCHIVE_PATH" \
  "${AUTH[@]}" \
  -quiet
[ -d "$ARCHIVE_PATH" ] || { echo "ERROR: archive failed"; exit 1; }
echo "Archive OK"

# Without this entitlement the app looks normal and never gets an age signal.
codesign -d --entitlements - --xml "$ARCHIVE_PATH/Products/Applications/RoastMate.app" 2>/dev/null \
  | grep "com.apple.developer.declared-age-range" >/dev/null \
  || { echo "ERROR: the archive lacks the declared-age-range entitlement"; exit 1; }

echo ""
echo "=== Step 2/2: Export + upload via ASC API key (no keychain, no altool) ==="
xcodebuild -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportOptionsPlist "$EXPORT_PLIST" \
  -exportPath "$EXPORT_PATH" \
  "${AUTH[@]}" \
  -quiet

ditto "$ARCHIVE_PATH" "$KEEP_PATH"
echo "Archive kept at $KEEP_PATH"

echo ""
echo "Done — uploaded to App Store Connect via the API key. Check ASC processing."
