#!/bin/bash
# 用法: repair.sh <路径>
# 输出协议: DONE:<代码>  ERR:<代码>[:细节]（文字由 App 按系统语言翻译）  最后一行 STATUS:ok|fail|perm
T="${1%/}"
fail=0; perm=0
done_(){ echo "DONE:$1"; }
err(){ echo "ERR:$1"; fail=1; }
chk(){ grep -qE "Permission denied|Operation not permitted|Read-only|not permitted" <<<"$1" && perm=1; }
finish(){
  if [ $fail -eq 0 ]; then echo "STATUS:ok"; elif [ $perm -eq 1 ]; then echo "STATUS:perm"; else echo "STATUS:fail"; fi
  exit 0
}
[ -e "$T" ] || { err "notfound"; finish; }

has_q(){ xattr -lr "$T" 2>/dev/null | grep -q "com.apple.quarantine"; }

# 1. 移除隔离标记及其他扩展属性（"已损坏""无法验证开发者"的根源）
hadq=0; has_q && hadq=1
out=$(xattr -cr "$T" 2>&1)
if has_q; then chk "$out"; err "quarantine"; else [ $hadq -eq 1 ] && done_ "quarantine"; fi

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

# 3. 签名检查：签名有效则不动（保留开发者原签名），无效才补本机签名
need_sign=0
if [ $is_bundle -eq 1 ]; then need_sign=1
elif [ -f "$T" ] && file -b "$T" | grep -q "Mach-O"; then need_sign=1; fi
if [ $need_sign -eq 1 ] && ! codesign --verify --deep --strict "$T" >/dev/null 2>&1; then
  o=$(codesign --force --deep --sign - "$T" 2>&1)
  if [ $? -eq 0 ]; then done_ "sign"
  else chk "$o"; err "sign:$(tail -1 <<<"$o")"; fi
fi
finish
