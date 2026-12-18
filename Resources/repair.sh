#!/bin/bash
# 用法: repair.sh <路径>
# 输出协议: DONE:<代码>  ERR:<代码>[:细节]（文字由 App 按系统语言翻译）；最后一行 STATUS:ok|fail|perm
# 原则：只动必须动的东西。其他扩展属性（自订图示标记等）一律保留。
T="${1%/}"
fail=0; perm=0
done_(){ echo "DONE:$1"; }
err(){ echo "ERR:$1"; fail=1; }
chk(){ grep -qE "Permission denied|Operation not permitted|Read-only|not permitted" <<<"$1" && perm=1; }
finish(){
  restore_icon
  if [ $fail -eq 0 ]; then echo "STATUS:ok"; elif [ $perm -eq 1 ]; then echo "STATUS:perm"; else echo "STATUS:fail"; fi
  exit 0
}
[ -e "$T" ] || { err "notfound"; echo "STATUS:fail"; exit 0; }

ICON=$'Icon\r'          # Finder 自订图示存放在资料夹根目录的隐藏档
HOLD=""                 # 暂存自订图示（签名检查/签名时要先拿开）
FI=""                   # 暂存根目录的 FinderInfo（含「使用自订图示」标记）

# 自订图示标记 = FinderInfo 第 8 字节的 0x04 位
has_flag(){ local h; h=$(xattr -px com.apple.FinderInfo "$T" 2>/dev/null | tr -d ' \n'); [ -n "$h" ] && (( 0x${h:16:2} & 0x04 )); }
set_flag(){
  local h; h=$(xattr -px com.apple.FinderInfo "$T" 2>/dev/null | tr -d ' \n')
  [ ${#h} -eq 64 ] || h=$(printf '0%.0s' {1..64})
  h="${h:0:16}$(printf %02X $(( 0x${h:16:2} | 0x04 )))${h:18}"
  xattr -wx com.apple.FinderInfo "$h" "$T" 2>/dev/null
}
hold_icon(){
  [ -d "$T" ] || return
  FI=$(xattr -px com.apple.FinderInfo "$T" 2>/dev/null | tr -d ' \n')
  [ -n "$FI" ] && xattr -d com.apple.FinderInfo "$T" 2>/dev/null
  if [ -e "$T/$ICON" ]; then
    HOLD=$(mktemp -d) && ditto "$T/$ICON" "$HOLD/icon" && rm -f "$T/$ICON" || HOLD=""
  fi
}
restore_icon(){
  if [ -n "$HOLD" ]; then ditto "$HOLD/icon" "$T/$ICON" && rm -rf "$HOLD"; HOLD=""; fi
  [ -n "$FI" ] && { xattr -wx com.apple.FinderInfo "$FI" "$T" 2>/dev/null; FI=""; }
}

# 0. 补救：图示档还在、标记却没了（被旧版或 xattr -cr 清掉）→ 补回标记
if [ -d "$T" ] && [ -e "$T/$ICON" ] && ! has_flag; then
  set_flag && has_flag && done_ "icon"
fi

# 1. 只移除隔离标记（「已损坏」「无法验证开发者」的根源）
has_q(){ xattr -lr "$T" 2>/dev/null | grep -q "com.apple.quarantine"; }
if has_q; then
  out=$(xattr -dr com.apple.quarantine "$T" 2>&1)
  if has_q; then chk "$out"; err "quarantine"; else done_ "quarantine"; fi
fi

# 2. 补执行权限
is_bundle=0
case "$T" in *.app|*.framework|*.bundle|*.plugin) is_bundle=1;; esac
fixed=0
if [ $is_bundle -eq 1 ]; then
  while IFS= read -r -d '' f; do
    o=$(chmod +x "$f" 2>&1) || { chk "$o"; err "exec"; break; }
    fixed=1
  done < <(find "$T" -type f \( -path "*/Contents/MacOS/*" -o -path "*/Contents/Helpers/*" \) ! -perm -u+x -print0 2>/dev/null)
elif [ -f "$T" ] && [ ! -x "$T" ]; then
  if file -b "$T" | grep -q "Mach-O" || head -c2 "$T" | grep -q '#!'; then
    o=$(chmod +x "$T" 2>&1) || { chk "$o"; err "exec"; }
    [ $fail -eq 0 ] && fixed=1
  fi
fi
[ $fixed -eq 1 ] && done_ "exec"

# 3. 签名：有效就不动；无效才补本机签名。检查和签名期间先把自订图示拿开，结束再放回
need_sign=0
if [ $is_bundle -eq 1 ]; then need_sign=1
elif [ -f "$T" ] && file -b "$T" | grep -q "Mach-O"; then need_sign=1; fi
if [ $need_sign -eq 1 ]; then
  hold_icon
  if ! codesign --verify --deep --strict "$T" >/dev/null 2>&1; then
    o=$(codesign --force --deep --sign - "$T" 2>&1); ok=$?
    if [ $ok -ne 0 ] && grep -q "detritus" <<<"$o"; then
      # 签名工具不接受档案上的附加资讯，只有这种情况才清除扩展属性
      xattr -cr "$T" 2>/dev/null
      o=$(codesign --force --deep --sign - "$T" 2>&1); ok=$?
    fi
    if [ $ok -eq 0 ]; then done_ "sign"; else chk "$o"; err "sign:$(tail -1 <<<"$o")"; fi
  fi
  restore_icon
fi

# 4. 让 Finder 重新读取图示
touch "$T" 2>/dev/null
finish
