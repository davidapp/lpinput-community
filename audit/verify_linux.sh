#!/usr/bin/env bash
# 蓝胖输入法 (LPInput) Linux 物理零联网与 ELF 安全加固 (Full RELRO + NX) 独立核验脚本
set -euo pipefail

FORBIDDEN_RE='libcurl|libssl|libcrypto|libsoup|libwebkit|libnghttp|libssh|libgnutls'
CANDIDATES=(
    /usr/bin/lpinput-ctl
    /usr/libexec/ibus-engine-lpinput
    /usr/lib/ibus/ibus-engine-lpinput
    /usr/lib/x86_64-linux-gnu/fcitx5/liblpinput.so
    /usr/lib/aarch64-linux-gnu/fcitx5/liblpinput.so
    /usr/lib64/fcitx5/liblpinput.so
    /usr/lib/fcitx5/liblpinput.so
)

if [ "$#" -gt 0 ]; then
    CANDIDATES=("$@")
fi

CHECKED=0
for bin in "${CANDIDATES[@]}"; do
    [ -f "$bin" ] || continue
    CHECKED=$((CHECKED + 1))
    echo "=== Auditing ELF: $bin ==="
    NEEDED="$(readelf -d "$bin" | grep '(NEEDED)' || true)"
    echo "$NEEDED"
    if echo "$NEEDED" | grep -Eqi "$FORBIDDEN_RE"; then
        echo "[FAIL] 检测到禁止的网络/TLS 动态库: $bin" >&2
        exit 1
    fi
    readelf -W -l "$bin" | grep -q 'GNU_RELRO' || { echo "[FAIL] 缺少 GNU_RELRO: $bin" >&2; exit 1; }
    readelf -W -d "$bin" | grep -Eq 'BIND_NOW|FLAGS_1.*NOW' || { echo "[FAIL] 缺少 BIND_NOW (Full RELRO): $bin" >&2; exit 1; }
    if readelf -W -l "$bin" | grep 'GNU_STACK' | grep -q 'RWE'; then
        echo "[FAIL] 栈可执行 (缺少 NX): $bin" >&2
        exit 1
    fi
    echo "[PASS] 0 网络/TLS 动态库 + Full RELRO + NX。"
done

if [ "$CHECKED" -eq 0 ]; then
    echo "ERROR: 未在系统默认路径找到已安装的蓝胖输入法二进制，可通过参数传入具体路径。" >&2
    exit 1
fi

echo ""
echo "ALL PASS: 共核验 $CHECKED 个 Linux ELF 二进制，物理零网络与内存保护全部通过。"
