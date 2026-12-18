<p align="center"><img src="docs/screenshot-zh-Hant.png" width="480"></p>

<h1 align="center">Mac程式修復小幫手 · Mac App Repair</h1>

<p align="center"><a href="#繁體中文">繁體中文</a> · <a href="#简体中文">简体中文</a> · <a href="#english">English</a></p>

---

## 繁體中文

從網路下載的 App 打不開，提示「已損壞，應該將它丟到垃圾桶」或「無法驗證開發者」？把它拖進小幫手，按「修復」，就能正常開啟。不用自己打指令。

### 安裝

**方法一：一行指令（推薦，不會出現任何警告）**

打開「終端機」，貼上這行並按 Return：

```bash
curl -fsSL https://raw.githubusercontent.com/mgitclau/AppRepair/main/install.sh | bash
```

**方法二：下載安裝包**

1. 下載 [AppRepair.dmg](https://github.com/mgitclau/AppRepair/releases/latest/download/AppRepair.dmg)，打開後把 AppRepair 拖到「應用程式」
2. 如果開啟時被擋下，雙擊安裝包裡的「一鍵安裝 Install.command」
3. 如果連它也被擋下：「系統設定 › 隱私權與安全性」捲到最下面，按「強制打開」

> 為什麼小幫手自己也會被擋？因為它沒有付費的 Apple 開發者簽署，和你想修復的那些 App 一樣。方法一用 curl 下載，不會被加上隔離標記，所以不會被擋。

### 它做了什麼

| 步驟 | 對應指令 | 解決的問題 |
|---|---|---|
| 移除隔離標記 | `xattr -cr` | 「已損壞」「無法驗證開發者」 |
| 補上執行權限 | `chmod +x` | 雙擊沒反應、權限不足 |
| 簽署無效時重新簽署 | `codesign --force --deep -s -` | Apple 晶片上閃退、仍顯示已損壞 |
| 權限不足時 | 以管理員身分執行 | 「應用程式」資料夾內的檔案無法修改 |

簽署本來就有效的 App 不會被改動。

**做不到的事**：螢幕錄製、輔助使用、相機等隱私權限，Apple 只允許你在「系統設定」中自己勾選。小幫手左下角的選單可以直接跳到對應頁面。

---

## 简体中文

从网上下载的 App 打不开，提示「已损坏，应该移到废纸篓」或「无法验证开发者」？把它拖进小助手，点「修复」，就能正常打开。

### 安装

**方法一：一行命令（推荐，不会出现任何警告）**：打开「终端」，粘贴并回车：

```bash
curl -fsSL https://raw.githubusercontent.com/mgitclau/AppRepair/main/install.sh | bash
```

**方法二**：下载 [AppRepair.dmg](https://github.com/mgitclau/AppRepair/releases/latest/download/AppRepair.dmg)，把 AppRepair 拖到「应用程序」。打不开就双击包里的「一鍵安裝 Install.command」；如果它也被拦截，到「系统设置 › 隐私与安全性」最下面点「仍要打开」。

修复内容：移除隔离标记（`xattr -cr`）、补执行权限（`chmod +x`）、签名无效时重新签名（`codesign -s -`），权限不足时自动请求管理员密码。签名有效的 App 不会被改动。隐私权限（屏幕录制、辅助功能等）只能在「系统设置」中手动开启。

---

## English

Downloaded an app that macOS says "is damaged and can't be opened" or "cannot be verified"? Drop it into Mac App Repair, click **Repair**, and it opens normally. No Terminal commands needed.

### Install

**Option 1: one line (recommended, no warnings at all)**: open Terminal, paste and press Return:

```bash
curl -fsSL https://raw.githubusercontent.com/mgitclau/AppRepair/main/install.sh | bash
```

**Option 2**: download [AppRepair.dmg](https://github.com/mgitclau/AppRepair/releases/latest/download/AppRepair.dmg) and drag AppRepair to Applications. If it is blocked, double-click "一鍵安裝 Install.command" in the disk image; if that is blocked too, go to System Settings › Privacy & Security and click "Open Anyway".

What it does: removes the quarantine flag (`xattr -cr`), restores execute permission (`chmod +x`), re-signs ad-hoc only when the signature is invalid (`codesign -s -`), and asks for your admin password when needed. Apps with a valid signature are left untouched. Privacy permissions (Screen Recording, Accessibility, etc.) can only be granted by you in System Settings.

### Build from source

```bash
./build.sh      # → build/AppRepair.app
./package.sh    # → dist/AppRepair.dmg + dist/AppRepair.zip
```

Requires Xcode command-line tools, macOS 13+. Universal (Apple silicon + Intel).

---

License: [MIT](LICENSE)
