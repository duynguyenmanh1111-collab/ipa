#!/bin/zsh
set -e

PROJECT="PhotoCaptureApp.xcodeproj"
SCHEME="PhotoCaptureApp"
ARCHIVE_PATH="build/PhotoCaptureApp.xcarchive"
EXPORT_PATH="build/ipa"
TEAM_ID="${1:-}"

if [[ -z "$TEAM_ID" ]]; then
  echo "Cach dung: ./build-ipa.sh YOUR_TEAM_ID"
  exit 1
fi

mkdir -p build

xcodebuild clean archive \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Release \
  -archivePath "$ARCHIVE_PATH" \
  -destination "generic/platform=iOS" \
  DEVELOPMENT_TEAM="$TEAM_ID" \
  CODE_SIGN_STYLE=Automatic

cat > build/export-options.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key>
  <string>development</string>
  <key>teamID</key>
  <string>$TEAM_ID</string>
  <key>compileBitcode</key>
  <false/>
</dict>
</plist>
PLIST

rm -rf "$EXPORT_PATH"
xcodebuild -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportPath "$EXPORT_PATH" \
  -exportOptionsPlist build/export-options.plist

echo "IPA da duoc xuat tai $EXPORT_PATH"
