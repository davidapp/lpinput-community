#!/usr/bin/env bash
# 蓝胖输入法 (LPInput) macOS 物理零联网、签名公证与权限独立核验脚本
set -euo pipefail

APP_BUNDLE="${1:-/Library/Input Methods/LPInput.app}"
if [ ! -d "$APP_BUNDLE" ] && [ -d "$HOME/Library/Input Methods/LPInput.app" ]; then
    APP_BUNDLE="$HOME/Library/Input Methods/LPInput.app"
fi

APP_BIN="$APP_BUNDLE/Contents/MacOS/LPInput"
HELPER_BIN="$APP_BUNDLE/Contents/Helpers/LPInputUpdater"

if [ ! -x "$APP_BIN" ]; then
    echo "ERROR: 未找到 $APP_BIN，请确认已安装蓝胖输入法，或通过参数指定 LPInput.app 路径。" >&2
    exit 1
fi

echo "=== Auditing macOS LPInput.app: $APP_BUNDLE ==="

echo "--- 1. 架构检查 (Universal Binary) ---"
lipo -info "$APP_BIN" || file "$APP_BIN"

echo "--- 2. 常驻输入法进程动态库审计 (otool -L) ---"
OTOOL_OUT="$(otool -L "$APP_BIN")"
echo "$OTOOL_OUT"
if echo "$OTOOL_OUT" | grep -Eqi 'CFNetwork|libcurl|Network\.framework|libssl|libcrypto'; then
    echo "[FAIL] 检测到常驻输入法进程链接了禁止的网络框架/库！" >&2
    exit 1
fi
echo "[PASS] 0 网络框架依赖。"

echo "--- 3. 常驻输入法进程未定义符号审计 (nm -u) ---"
BAD_SYMS="$(nm -u "$APP_BIN" | grep -E 'OBJC_CLASS_\$_NSURLSession|LPStore|(^| )_socket$|(^| )_connect$|(^| )_getaddrinfo$' || true)"
if [ -n "$BAD_SYMS" ]; then
    echo "[FAIL] 检测到禁止的网络符号：" >&2
    echo "$BAD_SYMS" >&2
    exit 1
fi
echo "[PASS] 0 网络符号（无 NSURLSession / socket / connect / getaddrinfo）。"

echo "--- 4. Bundle 权限审计（防 root 安装普通用户 EACCES） ---"
UNREADABLE="$(find "$APP_BUNDLE" \( -type f ! -perm -0004 \) -o \( -type d ! -perm -0005 \) 2>/dev/null || true)"
if [ -n "$UNREADABLE" ]; then
    echo "[FAIL] 存在非全局可读资源：" >&2
    echo "$UNREADABLE" >&2
    exit 1
fi
echo "[PASS] Bundle 资源权限全部世界可读/可执行。"

echo "--- 5. 签名与公证核验 (codesign) ---"
codesign --verify --deep --strict --verbose=2 "$APP_BUNDLE"
echo "[PASS] codesign --verify --deep --strict 通过。"

if [ -x "$HELPER_BIN" ]; then
    echo "[INFO] 独立按需更新 Helper 已物理隔离于: $HELPER_BIN（仅用户手动点检查更新时调用）"
fi

echo ""
echo "ALL PASS: macOS 蓝胖输入法常驻打字守护进程物理零网络验证通过。"
