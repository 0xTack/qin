#!/bin/zsh
set -euo pipefail
cd "$(dirname "$0")"

APP="琴瑟.app"
rm -rf "$APP" 统一音量.app
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Info.plist "$APP/Contents/Info.plist"
cp AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
if [ -f Sources/DonateQR.png ]; then cp Sources/DonateQR.png "$APP/Contents/Resources/DonateQR.png"; fi

swiftc -O Sources/main.swift \
  -o "$APP/Contents/MacOS/Qin" \
  -framework AppKit -framework SwiftUI -framework CoreAudio -framework CoreImage -framework ScreenCaptureKit -framework AVFoundation -framework IOKit

codesign --force --deep --sign - --identifier com.xa.qin -r CodeSignReq.txt "$APP" >/dev/null 2>&1
echo "built: $(pwd)/$APP"
