━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 Mac程式修復小幫手（繁體中文）
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
安裝：把 AppRepair 拖到右邊的「應用程式」。

如果開啟時提示「已損壞」或「無法驗證開發者」，任選一種：

方法一：雙擊「一鍵安裝 Install.command」
  它會自動安裝、移除限制並開啟。
  若這個檔案本身也被擋下：打開「系統設定 › 隱私權與安全性」，
  捲到最下面按「強制打開」，再雙擊一次即可。

方法二：打開「終端機」，貼上下面這行並按 Return：
  xattr -cr /Applications/AppRepair.app

方法三（不會出現任何警告）：在「終端機」貼上這行，自動下載並安裝：
  curl -fsSL https://raw.githubusercontent.com/mgitclau/AppRepair/main/install.sh | bash

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 Mac程序修复小助手（简体中文）
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
安装：把 AppRepair 拖到右边的「应用程序」。

如果打开时提示「已损坏」或「无法验证开发者」，任选一种：

方法一：双击「一鍵安裝 Install.command」
  它会自动安装、移除限制并打开。
  若这个文件本身也被拦截：打开「系统设置 › 隐私与安全性」，
  滚到最下面点「仍要打开」，再双击一次即可。

方法二：打开「终端」，粘贴下面这行并按回车：
  xattr -cr /Applications/AppRepair.app

方法三（不会出现任何警告）：在「终端」粘贴这行，自动下载并安装：
  curl -fsSL https://raw.githubusercontent.com/mgitclau/AppRepair/main/install.sh | bash

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 Mac App Repair (English)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Install: drag AppRepair onto the Applications folder on the right.

If macOS says the app "is damaged" or "cannot be verified", pick one:

Option 1: Double-click "一鍵安裝 Install.command"
  It installs the app, removes the restriction and opens it.
  If that file itself is blocked: open System Settings › Privacy & Security,
  scroll down, click "Open Anyway", then double-click it again.

Option 2: Open Terminal, paste this line and press Return:
  xattr -cr /Applications/AppRepair.app

Option 3 (no warnings at all): paste this into Terminal to download and install:
  curl -fsSL https://raw.githubusercontent.com/mgitclau/AppRepair/main/install.sh | bash
