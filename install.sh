#!/bin/bash
# 一行安裝：curl -fsSL https://raw.githubusercontent.com/mgitclau/AppRepair/main/install.sh | bash
# 用 curl 下載的檔案不會被加上隔離標記，所以安裝後可直接開啟
set -e
URL="https://github.com/mgitclau/AppRepair/releases/latest/download/AppRepair.zip"
DST="/Applications/AppRepair.app"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
echo "下載中 / 下载中 / Downloading…"
curl -fL --progress-bar "$URL" -o "$TMP/AppRepair.zip"
ditto -x -k "$TMP/AppRepair.zip" "$TMP"
pkill -x AppRepair 2>/dev/null || true
if ! { rm -rf "$DST" && ditto "$TMP/AppRepair.app" "$DST"; } 2>/dev/null; then
  echo "請輸入開機密碼 / 请输入开机密码 / Enter your Mac password:"
  sudo rm -rf "$DST"; sudo ditto "$TMP/AppRepair.app" "$DST"
fi
xattr -cr "$DST" 2>/dev/null || sudo xattr -cr "$DST" || true
open "$DST"
echo "✓ 已安裝 / 已安装 / Installed: $DST"
