# 蓝胖输入法 (LPInput) 官方社区、词库生态与零联网审计

> **不联网 · 极致快 · 只打字** — 纯离线、零广告、跨平台轻量中文拼音输入法（Windows / macOS / Linux）

[![Website](https://img.shields.io/badge/官网-handapp.com%2Flpinput-2563eb)](https://handapp.com/lpinput)
[![Latest Release](https://img.shields.io/github/v/release/davidapp/lpinput-community?label=最新正式版&color=10b981)](https://github.com/davidapp/lpinput-community/releases/latest)
[![Zero Network](https://img.shields.io/badge/输入核心-物理零网络依赖-059669)](./SECURITY_AUDIT.md)
[![Dicts](https://img.shields.io/badge/专业词库-9%20大领域%2033.5%20万词条-6366f1)](./dicts/)

---

## 关于本仓库

本仓库是 **蓝胖输入法 (LPInput)** 的官方公开仓库，用于承载：

1. **物理零联网独立审计与一键自检脚本**（[`SECURITY_AUDIT.md`](./SECURITY_AUDIT.md) 与 [`audit/`](./audit/)）—— 任何个人或企业安全团队都可以在本机一条命令独立验真，无需盲信厂商承诺；
2. **开放的 9 大专业领域词库生态**（[`dicts/`](./dicts/)，CC BY-SA 4.0）—— 欢迎提交 PR 增补计算机、区块链、AI、芯片、金融、医学、法务、办公与生活新词，CI 自动校验 412 标准拼音音节；
3. **官方签名/公证正式版发布页与 SHA256 校验值**（[Releases](https://github.com/davidapp/lpinput-community/releases)）；
4. **公开 Issue 反馈与兼容追踪**（[Issues](https://github.com/davidapp/lpinput-community/issues)）。

---

## 三条命令亲自验证「物理零联网」

安装蓝胖输入法后，你可以直接运行对应平台的一键审计脚本，或手动使用系统工具核验：

### Windows（无需安装 VS，原生 PowerShell 即可运行）
```powershell
powershell -ExecutionPolicy Bypass -File .\audit\verify_windows.ps1
```
- 核验 `LPInput.dll`（x64 / x86 / ARM64X）PE 导入表**严格仅依赖 6 个基础系统 DLL**（`advapi32` / `gdi32` / `kernel32` / `ole32` / `oleaut32` / `user32`），零 CRT、零 `winhttp`/`wininet`/`ws2_32` 网络库；
- 核验官方数字签名与时间戳。

### macOS
```bash
bash ./audit/verify_macos.sh
```
- 核验常驻输入法进程 `/Library/Input Methods/LPInput.app/Contents/MacOS/LPInput` 经 `otool -L` 与 `nm -u` 检测为 **0 网络框架、0 网络符号**（`NSURLSession` / `_socket` / `_connect` / `_getaddrinfo` 均不存在）；
- 核验 Developer ID 签名与 Apple 公证（Notarization + `spctl`）；
- 手动“检查更新”仅在用户主动点击时由独立短生命周期进程 `Contents/Helpers/LPInputUpdater` 执行，常驻打字进程物理隔离。

### Linux（Ubuntu / Debian / Fedora / RHEL / openEuler / 麒麟 / 统信 UOS）
```bash
bash ./audit/verify_linux.sh
```
- 核验 `ibus-engine-lpinput`、`liblpinput.so`（Fcitx5）与 `lpinput-ctl` 经 `readelf -d` 与 `readelf -l` 检测为 **0 网络/TLS 动态库**（无 `libcurl`/`libssl`/`libcrypto`/`libsoup`），且全部启用 **Full RELRO + NX** 内存保护。

完整原理与手动命令详见 [`SECURITY_AUDIT.md`](./SECURITY_AUDIT.md)。

---

## 内置 9 大专业领域词库（v1.0.31 起开箱即用）

自 `v1.0.31` 起，以下全部 9 套领域词库（共 2,400+ 条精选专业词）已按语料分位数校准后**默认融合进 33.5 万条内置主词库**，装好即打即出（同时仍以独立文本形式随安装包分发，欢迎通过 PR 共同扩充）：

| 词库文件 | 覆盖领域与代表词条 |
|---|---|
| [`程序员与计算机专业词库.txt`](./dicts/程序员与计算机专业词库.txt) | 限频、限流、熔断、背压、幂等、零拷贝、一致性哈希、布隆过滤器、火焰图、沙盒、脱敏 |
| [`区块链专业词库.txt`](./dicts/区块链专业词库.txt) | 助记词、私钥、公钥、冷钱包、跨链、滑点、零知识证明、默克尔树、智能合约、共识机制 |
| [`2025-2026时代新词与AI科技词库.txt`](./dicts/2025-2026时代新词与AI科技词库.txt) | 上下文工程、强化微调、键值缓存、光刻机、流片、固态电池、端到端智驾、折叠屏、跨境电商 |
| [`金融投资与财会经管词库.txt`](./dicts/金融投资与财会经管词库.txt) | 归母净利润、扣非净利润、净资产收益率、夏普比率、隐含波动率、缩表、通缩、撮合引擎 |
| [`商务办公与公文财税词库.txt`](./dicts/商务办公与公文财税词库.txt) | 会议纪要、季度复盘、年度述职、排期、提测、发版、回滚、缓存穿透、死信队列、留存率 |
| [`日常口语与高频短语.txt`](./dicts/日常口语与高频短语.txt) | 医保码、个税汇算、电子发票、数电票、网约车、快递柜、运费险、候补购票、过境免签、没毛病 |
| [`法律法务与合规合同词库.txt`](./dicts/法律法务与合规合同词库.txt) | 民法典、个人信息保护法、数据安全法、劳动合同法、反不正当竞争法、违约条款、免责声明 |
| [`医疗健康与自然科学词库.txt`](./dicts/医疗健康与自然科学词库.txt) | 血常规、核磁共振、超声检查、体检报告、门诊挂号、氧化还原反应、元素周期表 |
| [`现代常用成语与四字熟语.txt`](./dicts/现代常用成语与四字熟语.txt) | 实事求是、一针见血、化繁为简、与时俱进、精益求精、统筹兼顾 |

另内置 **723 条零重定位离线英文专业词直出**（`Solidity`、`IPFS`、`ZK`、`RLHF`、`GRPO`、`MoE`、`MVCC`、`Raft`、`ETF`、`IPO`、`PRD`、`TSMC`、`ASML` 等）与近 8,000 词纯离线英文前缀补全。

### 如何贡献词条
1. Fork 本仓库，编辑 [`dicts/`](./dicts/) 下对应的 UTF-8 `.txt` 文件（格式：`词条<TAB>拼音<TAB>词频`，`ü` 写作 `v`，如 `策略` → `ce'lve`）；
2. 运行 `python3 scripts/validate_dict.py dicts/` 确认全部音节通过 412 标准拼音校验；
3. 提交 Pull Request，合并后将在下一正式版默认内置。

---

## 下载与反馈

- **官方主页与 21 项实测性能报告**：[https://handapp.com/lpinput](https://handapp.com/lpinput)
- **GitHub 官方镜像下载（含 SHA256）**：[Releases](https://github.com/davidapp/lpinput-community/releases)
- **Bug 反馈 / 应用兼容 / 新词提议**：[提交 Issue](https://github.com/davidapp/lpinput-community/issues/new/choose)
- **商务与企业内网定制联系**：`support@handapp.com`

---

## 许可说明

- 本仓库 [`audit/`](./audit/)、[`scripts/`](./scripts/) 与文档按 **MIT License** 开放；
- 本仓库 [`dicts/`](./dicts/) 词库文件按 **CC BY-SA 4.0** 开放；
- **蓝胖输入法 (LPInput)** 软件本体及其商标版权归作者所有，详见 [`LICENSE`](./LICENSE)。
