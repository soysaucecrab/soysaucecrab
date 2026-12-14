#!/bin/bash
# Build "Blog Editor.app" (the one-click Keystatic launcher) and its icon.
# Run from the repo root:  bash tools/build-editor-app.sh
set -euo pipefail
cd "$(dirname "$0")/.."

APP="Blog Editor.app"

# 1. Icon: icon.svg -> AppIcon.icns
rsvg-convert tools/icon.svg -w 1024 -h 1024 -o /tmp/icon1024.png
rm -rf /tmp/AppIcon.iconset && mkdir /tmp/AppIcon.iconset
for s in 16 32 128 256 512; do
  sips -z "$s" "$s" /tmp/icon1024.png --out "/tmp/AppIcon.iconset/icon_${s}x${s}.png" >/dev/null
  d=$((s * 2))
  sips -z "$d" "$d" /tmp/icon1024.png --out "/tmp/AppIcon.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns /tmp/AppIcon.iconset -o tools/AppIcon.icns

# 2. App: compile the AppleScript applet
rm -rf "$APP"
osacompile -o "$APP" tools/blog-editor.applescript

# 3. Apply the icon and refresh Launch Services
cp tools/AppIcon.icns "$APP/Contents/Resources/applet.icns"
touch "$APP"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$PWD/$APP" 2>/dev/null || true

echo "Built: $APP  (drag it to the Dock or /Applications)"
