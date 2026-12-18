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

# 版面（图示位置、背景、窗口大小）存在 Packaging/DS_Store，由 Finder 排好后保存；直接复用，不必打开 Finder
cp Packaging/DS_Store dist/stage/.DS_Store
hdiutil create -srcfolder dist/stage -volname "$VOL" -fs HFS+ -format UDRW -size 60m dist/rw.dmg >/dev/null
hdiutil convert dist/rw.dmg -format UDZO -imagekey zlib-level=9 -o dist/AppRepair.dmg >/dev/null
ditto -c -k --keepParent build/AppRepair.app dist/AppRepair.zip
rm -rf dist/stage dist/rw.dmg dist/bg1x.png
ls -lh dist
