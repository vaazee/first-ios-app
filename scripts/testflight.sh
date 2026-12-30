#!/bin/bash
# Archive Snake Game and upload it to TestFlight (internal testing only).
#   scripts/testflight.sh --check    unsigned archive, no upload
#   scripts/testflight.sh            archive, sign and upload
# Uploading needs Xcode signed in to the paid developer account, and an app
# record in App Store Connect for com.vaazee.SnakeGame.
set -euo pipefail
cd "$(dirname "$0")/.."

TEAM_ID="${TEAM_ID:-CGZ3MP4XWK}"
BUILD=$(date -u +%Y%m%d%H%M)
OUT=$(mktemp -d "${TMPDIR:-/tmp}/snake-testflight.XXXXXX")
ARCHIVE="$OUT/SnakeGame.xcarchive"

# Archived unsigned; the export step applies the distribution signature, so no
# development certificate is needed.
xcodebuild archive -project SnakeGame.xcodeproj -scheme SnakeGame -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$ARCHIVE" -quiet \
  "CURRENT_PROJECT_VERSION=$BUILD" "DEVELOPMENT_TEAM=$TEAM_ID" CODE_SIGNING_ALLOWED=NO
echo "Archived build $BUILD at $ARCHIVE"
[[ "${1:-}" == "--check" ]] && exit 0

cat > "$OUT/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>method</key><string>app-store-connect</string>
  <key>destination</key><string>upload</string>
  <key>signingStyle</key><string>automatic</string>
  <key>teamID</key><string>$TEAM_ID</string>
  <key>testFlightInternalTestingOnly</key><true/>
  <key>manageAppVersionAndBuildNumber</key><false/>
</dict></plist>
PLIST
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportPath "$OUT/export" \
  -exportOptionsPlist "$OUT/ExportOptions.plist" -allowProvisioningUpdates
echo "Uploaded build $BUILD. It appears in TestFlight once Apple finishes processing it."
