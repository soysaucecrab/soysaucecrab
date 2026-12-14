#!/bin/bash
# Build + install "Blog Editor.app" — a native macOS WKWebView app for the
# local Keystatic editor. Run from the repo root:  bash tools/build-editor-app.sh
set -euo pipefail
cd "$(dirname "$0")/.."

APP="Blog Editor.app"
ID="BlogEditor"

# 1. Icon: icon.svg -> AppIcon.icns
rsvg-convert tools/icon.svg -w 1024 -h 1024 -o /tmp/icon1024.png
rm -rf /tmp/AppIcon.iconset && mkdir /tmp/AppIcon.iconset
for s in 16 32 128 256 512; do
  sips -z "$s" "$s" /tmp/icon1024.png --out "/tmp/AppIcon.iconset/icon_${s}x${s}.png" >/dev/null
  d=$((s * 2))
  sips -z "$d" "$d" /tmp/icon1024.png --out "/tmp/AppIcon.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns /tmp/AppIcon.iconset -o tools/AppIcon.icns

# 2. Compile the Swift app
swiftc -O tools/BlogEditor.swift -o "/tmp/$ID" -framework Cocoa -framework WebKit

# 3. Assemble the .app bundle
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "/tmp/$ID" "$APP/Contents/MacOS/$ID"
cp tools/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Blog Editor</string>
  <key>CFBundleDisplayName</key><string>Blog Editor</string>
  <key>CFBundleExecutable</key><string>BlogEditor</string>
  <key>CFBundleIdentifier</key><string>kim.zinu.blogeditor</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>12.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
  <key>NSAppTransportSecurity</key><dict><key>NSAllowsLocalNetworking</key><true/></dict>
</dict></plist>
PLIST

# 4. Ad-hoc sign (so Gatekeeper lets it run locally)
codesign --force --deep -s - "$APP" >/dev/null 2>&1 || true

# 5. Install into /Applications
DEST="/Applications/$APP"
rm -rf "$DEST"
mv "$APP" "$DEST"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$DEST" 2>/dev/null || true

echo "Installed: $DEST"
