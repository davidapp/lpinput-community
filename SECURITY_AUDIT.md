# 蓝胖输入法 (LPInput) 物理零联网独立审计指南

输入法能看见用户敲下的每一个字，因此“不联网”不能只靠口头承诺，而应允许任何安全团队、政企内网管理员与技术用户**通过操作系统自带二进制工具独立复验**。

本文档说明蓝胖输入法在 Windows、macOS、Linux 三端的**进程级物理零网络隔离架构**，以及不依赖厂商、可随时在本地复现的核验命令。

---

## 一、架构隔离原则

| 平台 | 常驻打字进程 / 模块 | 网络能力 | 可选「手动检查更新」承载进程 |
|---|---|---|---|
| **Windows** | `LPInput.dll`（注入宿主进程的 TSF COM DLL） | **物理零网络**（仅 6 个基础系统 DLL，零 CRT） | `LPInputSettings.exe`（仅用户手动点击「检查更新」时发起一次 HTTPS 版本查询） |
| **macOS** | `LPInput.app/Contents/MacOS/LPInput`（InputMethodKit 守护进程） | **物理零网络**（0 网络框架、0 socket/NSURLSession 符号） | `Contents/Helpers/LPInputUpdater`（短生命周期独立子进程，仅点击「检查更新」时按需拉起） |
| **Linux** | `ibus-engine-lpinput` / `liblpinput.so`（Fcitx5） / `lpinput-ctl` / `lpinput-settings` | **100% 全链条物理零网络**（无内置联网更新模块） | 无 |

---

## 二、Windows 独立核验

### 方法 1：一键运行本仓库零依赖脚本（无需安装 Visual Studio）
```powershell
powershell -ExecutionPolicy Bypass -File .\audit\verify_windows.ps1
```
该脚本自动定位本机已安装的 `LPInput.dll`（x64 / x86 / ARM64X），直接解析 PE 导入表并核验 Authenticode 数字签名。

### 方法 2：使用微软 `dumpbin` 与 `signtool` 手动核验
```powershell
# 1. 核验导入表：必须严格仅含以下 6 个系统基础 DLL，零 CRT、零 winhttp/wininet/ws2_32
dumpbin /nologo /dependents "C:\Program Files\LPInput\x64\LPInput.dll"
# 预期结果仅包含：
#   ADVAPI32.dll
#   GDI32.dll
#   KERNEL32.dll
#   ole32.dll
#   OLEAUT32.dll
#   USER32.dll

# 2. 核验现代二进制安全加固（/GS 安全 Cookie、/GUARD:CF 控制流防护、x64 /CETCOMPAT 影子栈、ARM64X）
dumpbin /nologo /loadconfig "C:\Program Files\LPInput\x64\LPInput.dll"
dumpbin /nologo /headers "C:\Program Files\LPInput\x64\LPInput.dll"

# 3. 核验官方代码签名与 RFC 3161 可信时间戳
signtool verify /pa "C:\Program Files\LPInput\x64\LPInput.dll"
```

---

## 三、macOS 独立核验

### 方法 1：一键运行审计脚本
```bash
bash ./audit/verify_macos.sh
```

### 方法 2：使用 macOS 原生工具手动核验
```bash
APP="/Library/Input Methods/LPInput.app"
BIN="$APP/Contents/MacOS/LPInput"

# 1. 核验动态库依赖：不得出现 CFNetwork / Network.framework / libcurl / libssl / libcrypto
otool -L "$BIN"

# 2. 核验未定义符号：不得出现 NSURLSession / _socket / _connect / _getaddrinfo
nm -u "$BIN" | grep -E 'NSURLSession|(^| )_socket$|(^| )_connect$|(^| )_getaddrinfo$' || echo "PASS: 0 network symbols"

# 3. 核验 Developer ID 签名与 Apple 公证（Notarization）
codesign --verify --deep --strict --verbose=2 "$APP"
spctl --assess --type install -vv LPInput-1.0.31.pkg
```

---

## 四、Linux 独立核验

### 方法 1：一键运行审计脚本
```bash
bash ./audit/verify_linux.sh
```

### 方法 2：使用 `readelf` 手动核验
```bash
# 1. 核验全部核心 ELF 二进制（0 网络/TLS 动态库）
for bin in /usr/bin/lpinput-ctl /usr/libexec/ibus-engine-lpinput /usr/lib/*/fcitx5/liblpinput.so /usr/lib64/fcitx5/liblpinput.so; do
  [ -f "$bin" ] || continue
  echo "=== $bin ==="
  readelf -d "$bin" | grep '(NEEDED)'
  readelf -W -l "$bin" | grep -E 'GNU_RELRO|GNU_STACK'
  readelf -W -d "$bin" | grep -E 'BIND_NOW|FLAGS_1'
done
```
预期结果：
- 零 `libcurl` / `libssl` / `libcrypto` / `libsoup` / `libwebkit` / `libnghttp` / `libssh` / `libgnutls`；
- 全部启用 `GNU_RELRO` + `BIND_NOW`（Full RELRO），且 `GNU_STACK` 不含 `E`（NX 不可执行栈）。

---

## 五、本地数据存放路径与彻底清理

蓝胖输入法无云端账号同步，所有配置、自学习词典与短语仅保留在本机（或你主动指定的自定义本地目录）：

- **Windows**：`%APPDATA%\Lanpang\LPInput\`
- **macOS**：`~/Library/Application Support/Lanpang/LPInput/`
- **Linux**：`~/.local/share/Lanpang/LPInput/`（兼容读取 `~/.config/Lanpang/LPInput/`）

删除上述目录并卸载客户端即可彻底清除全部本机数据，云端无任何残留。
