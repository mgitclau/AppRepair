#!/bin/bash
# 一鍵安裝：把旁邊的 AppRepair.app 複製到「應用程式」、移除隔離標記並開啟
cd "$(dirname "$0")"
SRC="$(pwd)/AppRepair.app"
DST="/Applications/AppRepair.app"
echo "Mac程式修復小幫手 · Mac程序修复小助手 · Mac App Repair"
echo
pkill -x AppRepair 2>/dev/null
if [ -d "$SRC" ] && [ "$SRC" != "$DST" ]; then
  echo "安裝中… / 安装中… / Installing…"
  if ! { rm -rf "$DST" && ditto "$SRC" "$DST"; } 2>/dev/null; then
    echo "請輸入開機密碼 / 请输入开机密码 / Enter your Mac password:"
    sudo rm -rf "$DST" && sudo ditto "$SRC" "$DST" || { echo "安裝失敗 / 安装失败 / Install failed"; read -n1; exit 1; }
  fi
fi
if [ ! -d "$DST" ]; then
  echo "找不到 AppRepair.app / Not found"; read -n1; exit 1
fi
xattr -cr "$DST" 2>/dev/null || sudo xattr -cr "$DST"
open "$DST"
echo
echo "✓ 完成，可以關閉這個視窗 / 完成，可以关闭这个窗口 / Done, you can close this window."
