#!/bin/bash
# 生成 dist/AppRepair.dmg（拖曳安裝包）和 dist/AppRepair.zip（給 install.sh 下載用）
set -e
cd "$(dirname "$0")"
./build.sh
VOL="Mac App Repair"
rm -rf dist; mkdir -p dist/stage/.background
ditto build/AppRepair.app dist/stage/AppRepair.app
ln -s /Applications dist/stage/Applications
cp Packaging/install.command "dist/stage/一鍵安裝 Install.command"
cp Packaging/ReadMe.txt "dist/stage/打不開請看 Read Me.txt"
sips -z 470 640 Packaging/dmg-bg.png --out dist/bg1x.png >/dev/null
tiffutil -cathidpicheck dist/bg1x.png Packaging/dmg-bg.png -out dist/stage/.background/bg.tiff >/dev/null

hdiutil detach "/Volumes/$VOL" >/dev/null 2>&1 || true
hdiutil create -srcfolder dist/stage -volname "$VOL" -fs HFS+ -format UDRW -size 60m dist/rw.dmg >/dev/null
hdiutil attach dist/rw.dmg -readwrite -noverify -noautoopen >/dev/null
osascript <<OSA || echo "（Finder 排版失敗，安裝包仍可使用）"
tell application "Finder"
  tell disk "$VOL"
    open
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    try
      set pathbar visible of container window to false
    end try
    set bounds of container window to {200, 120, 840, 618}
    set opts to icon view options of container window
    set arrangement of opts to not arranged
    set icon size of opts to 96
    set text size of opts to 12
    set background picture of opts to file ".background:bg.tiff"
    set position of item "AppRepair.app" to {160, 150}
    set position of item "Applications" to {480, 150}
    set position of item "一鍵安裝 Install.command" to {220, 355}
    set position of item "打不開請看 Read Me.txt" to {420, 355}
    repeat with h in {".background", ".fseventsd", ".DS_Store"}
      try
        set position of item h to {900, 900}
      end try
    end repeat
    update without registering applications
    delay 1
    close
  end tell
end tell
OSA
rm -rf "/Volumes/$VOL/.fseventsd"
sync; sleep 1
hdiutil detach "/Volumes/$VOL" >/dev/null
hdiutil convert dist/rw.dmg -format UDZO -imagekey zlib-level=9 -o dist/AppRepair.dmg >/dev/null
ditto -c -k --keepParent build/AppRepair.app dist/AppRepair.zip
rm -rf dist/stage dist/rw.dmg dist/bg1x.png
ls -lh dist
