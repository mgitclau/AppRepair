#!/bin/bash
# 编译并打包成 build/AppRepair.app（universal：Apple 芯片 + Intel）
set -e
cd "$(dirname "$0")"
APP="build/AppRepair.app"
rm -rf "$APP"; mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
for arch in arm64 x86_64; do
  swiftc -O -swift-version 5 -parse-as-library -target $arch-apple-macos13 Sources/main.swift -o build/AppRepair-$arch
done
lipo -create build/AppRepair-arm64 build/AppRepair-x86_64 -output "$APP/Contents/MacOS/AppRepair"
rm build/AppRepair-*
cp Resources/Info.plist "$APP/Contents/"
cp -R Resources/AppIcon.icns Resources/*.lproj "$APP/Contents/Resources/"
cp Resources/repair.sh "$APP/Contents/Resources/"; chmod +x "$APP/Contents/Resources/repair.sh"
codesign --force --deep --sign - "$APP"
echo "完成：$APP"
