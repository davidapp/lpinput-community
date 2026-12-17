# 蓝胖输入法 (LPInput) 变更日志 (CHANGELOG)

记录蓝胖输入法自首个版本起至今各正式版本的完整演进与变更。版本号单一来源为 `core/LPVersion.h`。

---

## v1.0.31 (2026-12-15)

> **全平台架构模块化重构、4 页左侧栏极简设置界面统一与 9 大专业领域词库默认内置版**（Windows / macOS / Linux 三端设置界面统一极简 4 页导航 + 33.5 万主词库默认内置计算机/区块链/AI/芯片/金融/办公/法律/医疗/现代生活全套专业词库 + 723 条零重定位英文专业词直出 + 全模块单元测试与四平台 CI 门禁补齐）

- **全平台设置界面统一重构为极简 4 页左侧栏导航（Win / macOS / Linux 全端对齐）**：
  - 核心新增跨平台唯一真源 `core/LPTheme.h` 与 `core/LPSettingsService.h`，统一管理全部选项元数据、配色主题、批量词库导入、个人词库管理模型（搜索/置顶/删除）与同步目录状态查询；
  - Windows（`win/LPInputSettings.cpp` + `win/settings/*`）、macOS（`mac/LPSettingsWindowMac.mm` + `mac/settings/*`）与 Linux GTK3（`linux/gui/lpinput-settings.py` + `lpinput-ctl --json`）全面升级为「输入 / 外观 / 快捷键 / 词库与同步」4 页清晰分区，消除配置漂移与界面冗杂；
  - Linux 端移除过时的 Tkinter 分支与重复 Python 配置读写逻辑，设置界面全量走 `lpinput-ctl --json` 协议，并新增图形化「个人词库管理」窗口（搜索/置顶/删除）。
- **核心与各平台外壳深度模块化瘦身（零性能退化、零体积膨胀）**：
  - 彻底拆分 3,000~4,000 行级巨型单文件：`core/LPEngine` 拆分为核心查询 / `LPEngineSentence` / `LPEngineFuzzyTypo` / `LPVMode` / `LPEngineBigram.inc`；`core/LPComposer` 拆分为组字主状态机 / `LPComposerModes` / `LPUMode`；`core/LPEnglishDict` 分离出纯静态表 `LPEnglishData.inc`；`core/LPConfig` 分离出 `LPBackup`；`core/LPUserDict` 分离出 `LPUserDictIO`；
  - 平台外壳同步模块化：Windows TSF 拆分 `LPTextServiceSessions` / `LPResourceMgr` / `LPProcessLaunch` / `LPToolbarPaint` / `LPEmojiD2D` / `LPWinUiUtil`；macOS 拆分 `LPInputRuntimeMac` 与 `LPWatchdogMac`；Linux IBus/Fcitx5 提炼共享 `LPLinuxKeyController`；CMake 提炼 `cmake/LPHelpers.cmake` 统一三端数据文件打包。
- **开箱即用内置 9 大领域专业词库与 723 条英文专业词表**：
  - 主词库 `data/lpinput.lpd` 从 `333,887` 条扩充至 **`335,192`** 条（净增 `+1,305` 条、频次校准 `722` 条），默认融合**计算机、区块链（新增 `区块链专业词库.txt`）、AI/芯片与智能汽车、金融投资/量化、研发协作与办公、现代生活/社保出行、法律、医疗、成语**全部 9 套领域词库（如 `限频`、`助记词`、`跨链`、`滑点`、`上下文工程`、`光刻机`、`会议纪要`、`归母净利润`、`医保码` 开箱即出），并按语料 P99 分位数严格校准，零抢占日常高频词；
  - 零重定位英文科技词表 `core/LPEnglishTech.inc` 从 `488` 条扩充至 **`723`** 条（净增 `+235` 条，覆盖 `Solidity`/`IPFS`/`ZK`/`RLHF`/`GRPO`/`MoE`/`MVCC`/`Raft`/`ETF`/`IPO`/`PRD`/`TSMC`/`ASML` 等），并严格排除与中文拼音冲突的缩写。
- **单元测试全覆盖与发版前四平台深度稳定性加固**：
  - 新增 `core/LPBaseAndAuxTest.cpp`、补齐 `core/LPSettingsServiceTest.cpp`、扩展 `linux/tests/LPLinuxTest.cpp` CLI 沙盒测试、新增 Windows `LPInputSettings --selftest`（CTest 7/7）与 macOS `LPInput/LPInputUpdater --selftest`；
  - 发版前四路审计并修复多项边界隐患：恢复 Viterbi 自学习词频发射权重（防置顶词干扰整句切分）、修复 macOS 个人词库弹窗 MRC `setReleasedWhenClosed:NO` 与退出清理顺序、修复 Windows 多选导入 `fileBuf` 零初始化与 32 位 `x86\lpinput.lpd` 探测/侧边栏背景刷/共享映射失败保护、修复 Linux Wayland `app_id` 与备份保存时机；
  - **基准与留出集全面无损/微升**：21/21 基准门禁全绿（32 项提升、0 退化，TSF 冷启 P50 `4.93ms`、2000 键 E2E P99 `290.8µs`、最大毛刺 `0.49ms`、严格 6 系统 DLL）；3,040 句 Holdout 全方案零退化（全拼 `exact@3 +0.03 pp`，小鹤/自然码 `exact@1 +0.04 pp`，微软双拼 `exact@1 +0.03 pp`）。

---

## v1.0.30 (2026-12-13)

> **离线智能解码、无损核心提速与工业级 A+ 全仓安全加固版**（离线 Int8 神经重排器 `.lpnn` + 个人上下文二元自学习 + 无损核心提速 + 可配置邻键纠错/实时预览/同步状态 + Windows ARM64X 混合架构与零 CRT `/GS`/`CFG`/`CET`/`SafeSEH` + macOS 物理零网络隔离与权限审计 + Linux Full RELRO/NX/Wayland/GPG 闭环验签）

- **纯离线 Int8 神经语言重排器（`LPNeuralRescorer` / `data/lpinput.lpnn`）与现代口语语言模型增强**：
  - 全新设计纯整型 Int8/Int32 神经重排器（`core/LPNeuralRescorer.h` / `core/LPNeuralRescorer.cpp`）：零浮点、零 CRT、查询零堆分配、零第三方推理框架、CRC32 密封，以只读 mmap 共享 `2.65 MB` 模型文件 `data/lpinput.lpnn`（`LPInputDllBench` 实测整套激活私有内存增量仅 `~500 KB`、200 字连续输入仅 `~580 KB`）；
  - 模型包含 5,000 常用字 24 维 Shifted-PPMI SVD 方向性嵌入 `E_left`/`E_right` 与长距主题嵌入 `E_topic`、18 万条双向字转移表、28 万条跨词三字残差表、12 万条跳字搭配表，以及两层残差 Int8 MLP（16 → 24 → 1）；由纯 Python 标准库脚本 `scripts/train_neural_rescorer.py` 离线蒸馏与 5 折交叉验证训练，长句（≥ 4 字）N-best 全量重排并保持短词零额外开销；
  - 增量补充现代生活/口语/办公高频搭配至 `scripts/build_lm.py`（新增 `--merge-curated` 模式）与 `data/lpinput.lplm`（零 48-bit 哈希碰撞）；
  - 全四端（Windows TSF / macOS IMK / Linux IBus & Fcitx5）与 `.iss`/`.pkg`/`.deb`/`.rpm` 全量接入 `lpinput.lpnn` 只读 mmap 加载与热重载；
  - **独立留出集（`holdout_v1.tsv` `split=test`, n=3040，零接触未调参）全方案与全领域净提升**：全拼 `exact@1` **59.93%**（`+0.16 pp`）/ 字准 **89.50%**（`+0.20 pp`），小鹤/自然码 **60.16%**（`+0.19 pp`）/ **89.62%**（`+0.21 pp`），微软双拼 **60.20%**（`+0.20 pp`）/ **89.64%**（`+0.21 pp`）；`lpbench` 黄金回归 **70/70 (100.00%)**，模糊测试扩展至 **11 大攻击面**（10,000 次变异零崩溃）。
- **无损核心性能深度优化（21/21 门禁全绿、精度 100% 逐位一致）**：
  - `DChecksum::CRC32` 升级为纯 C++17 `constexpr` 对齐 32-bit 读取 **Slice-by-16**（零 CRT、零运行期初始化），`LPDict` 12 MB / `LPLangModel` 8.9 MB 严格 CRC 校验大幅提速 `-65%`；
  - `LPLangModel` / `LPNeuralRescorer` 二分查表升级无分支实现、`_DotInt8` 4 路展开及 `ExtractPoolFeatures` 锚点特征跨候选复用；
  - `LPDict` / `LPEngine` 新增单线程懒构建 2 字符前缀桶缓存、跨音节切分前后缀跨度复用，并将 `m_span` 按单字/多字拆分释放 `32.5 KB` 私有堆；
  - `LPUserDict` 新增 26 首字母索引链、`Reserve()` 预分配与 `ExportBackupLines()` 乐观单趟直写（`.lpbak` 8192 词带 CRC32 打包提速至 `323 µs`）。
- **离线科技热词表升级与纯净中英输入体验**：
  - 将科技/开发热词表重构为零重定位静态表 `core/LPEnglishTech.inc`（488 组标准大小写，如 `Python`、`Docker`、`Kubernetes`、`GitHub`、`TypeScript`、`ChatGPT`、`macOS` 等）并配合 8,000 词离线英文前缀补全；
  - 严格限定科技品牌前缀补全仅在无全长中文词时生效（杜绝 `ding` / `bili` / `gemi` / `lang` 等正常中文候选被科技品牌词污染），驼峰/含大写英文恒定原样置顶。
- **个人上下文二元自学习升级（`LPUserDict` / `LPComposer` / `LPEngine`）**：
  - `LPUserDict` 个人上下文二元表扩容至 **2,048 槽**，新增 `'LQ'` CRC32 校验撤销日志记录，并纳入 `.lpbak` `[userbigrams]` 完整备份与无损恢复；
  - `LPEngine` 引入平滑对数缩放 Q8 上下文奖励；`LPComposer` 支持多段/标点上屏连续上下文学习，以及上屏后立即按 `Backspace` 一键撤销误学上下文二元对。
- **可配置全拼邻键纠错开关、实时所见即所得候选预览与同步目录状态（Win / macOS / Linux 全端对齐）**：
  - 新增 `LPConfig::typoTolerance`（`typotolerance=1/0`）并在三端设置页与 `lpinput-ctl` 开放独立开关，可随时按需启停全拼邻键纠错；
  - Windows（`win/LPInputSettings.cpp`）、macOS（`mac/LPSettingsWindowMac.mm`）与 Linux GTK3（`linux/gui/lpinput-settings.py`）设置窗统一新增**实时所见即所得候选预览条**（跟随字号/主题/强调色/横竖排/双拼即时渲染）以及**数据目录同步状态指示**（活跃路径、默认/自定义同步模式、个人词库条目数与最近修改时间）。
- **全仓安全、零 CRT 现代二进制加固、ARM64X 混合架构与三端物理零网络隔离**：
  - **核心引擎与基础库加固**：修复 `LPLangModel` 快挂越界、`LPDict::Build`/`.scel` 溢出与代理项、`LPS2T` 畸形 UTF-8、`LPUserDict` 控制字符注入/满表批量淘汰/幂等合并、`LPStorage` 路径遍历与 UNC 校验、`.lpbak` CRC32 完整性校验、`LPComposer` 隐私模式 `SetPrivateMode` 与原子 `RebindResources`；`base/` 消除自格式化/自切片 UAF 与 `memmove` UB，`DSpinLock` 加退避让出，`DFile`/`DFileMgr` 启用 `O_CLOEXEC`/`O_NOFOLLOW`、`0600`/`0700` 用户私有权限、macOS `F_FULLFSYNC` 与父目录 `fsync`；
  - **Windows 零 CRT 二进制加固 + ARM64X 混合架构 + 多屏异构 DPI / 全屏避让**：新增纯 C `LPLoadCfg.c` 与四架构汇编辅助及 `win/link_arm64x.ps1`，严格保持 `/NODEFAULTLIB` 与 **6 系统 DLL 白名单**，全量启用 `/GS` + `/GUARD:CF` + `/DYNAMICBASE` + `/NXCOMPAT` + `/HIGHENTROPYVA` + x64 `/CETCOMPAT` + x86 `/SAFESEH`，原生链接同时支持 ARM64 原生进程与 x64 模拟进程（ARM64EC）的 **ARM64X 混合 `LPInput.dll`**；悬浮工具条与候选窗新增前台显示器真实 DPI 字体、无边框全屏游戏/演示自动隐身与任务栏区 `rcMonitor` 贴边防跳动；管理员宿主启动设置/记事本桌面壳降权，`LPInput.iss` 紧缩 `{app}` ACL（含子文件继承修复）并校验 `regsvr32` 退出码；
  - **macOS 物理零网络隔离、系统安装权限门禁与高可用自愈加固**：将 `LPUpdateSdk` 彻底移出常驻 InputMethodKit 主进程 `LPInput`，拆分为独立短生命周期按需子进程 `Contents/Helpers/LPInputUpdater`；`lpdpack`/`lplmpack` 显式授予可分发词库 `0644` 权限，`LPHelpers.cmake`、`mac/package_mac.sh` 与 CI 新增 bundle 全量 `a+rX,go-w` 规范化与 fail-closed 权限审计门禁（杜绝 `/Library/Input Methods/LPInput.app` root 安装后普通用户 `EACCES`），并补齐切目录 `m_userNnMtime` 重置；新增 `mac/LPRecoveryMac.mm` 常驻主线程假死看门狗（`CLOCK_UPTIME_RAW` 休眠/锁屏/调试器豁免，确认卡死后记录本地 `recovery.log` 并主动退出触发 IMK 秒级自动重建）、崩溃/未捕获异常本地记录与休眠唤醒状态自检复位，将「设置 / 关于 / 检查更新」弹窗全面隔离到独立子进程（杜绝 `runModal` 锁死常驻输入法主线程），并在顶部输入法菜单与设置窗口新增「故障恢复（深度重置）」入口（强杀假死进程、重建 `TextInputMenuAgent` 菜单栏服务、强制切换重连 IMK 并诊断 `SecureEventInput` 占用应用）及 `--recover` / `--restart` / `--diagnose` 命令行工具；
  - **Linux Wayland / Full RELRO / NX 与 GPG 闭环验签**：全目标启用 `-fstack-protector-strong` + Full RELRO + NX，IBus 挂钩 `focus_out_id` 与 `set_capabilities`（适配 Wayland 与无内联预编辑客户端），`.desktop` 补齐 `StartupWMClass=lpinput-settings`，`.rpm` 补齐 `RPMSIGTAG_SHA256`、`%dir` 与 `SOURCE_DATE_EPOCH` 可复现构建，`build_deb.sh`/`build_rpm.sh` 接入 fail-closed GPG 签名验签闭环；CI 全面锁定 40 位不可变 commit SHA 与四平台安全门禁。

---

## v1.0.29 (2026-11-29)

- **纯离线「自定义数据目录」（零联网多设备同步，Win / macOS / Linux 全端对齐）**：
  - `LPStorage` 新增 `DefaultUserDataDir()`、`GetCustomDataDir()`、`SetCustomDataDir()`，通过默认目录下的 `datadir.txt`（Windows 同步镜像至 `HKCU\Software\Lanpang\LPInput\DataDir`）指向任意本地目录（如 OneDrive / iCloud Drive / 坚果云 / Nextcloud / 局域网 NAS）；
  - 切换目录时自动迁移已有配置与词库，目标目录若已存在另一台设备的 `userdict.log` 则自动执行无损合并去重，不覆盖任何一方自学习词条；三端图形设置页（Windows / macOS / Linux GTK3）全部开放目录选择与恢复默认，全程保持零联网与 6-DLL 审计纯净。
- **按应用记住中英状态 + 自定义英文直通名单（Win / macOS / Linux 全端对齐）**：
  - 新增 `rememberAppMode` 与 `customEngApps`（支持进程名或 macOS Bundle ID，逗号/分号分隔），切回不同应用自动恢复上次中/英状态，并支持用户将任意 IDE、终端或内部工具加入英文直通白名单（Windows 持久化至 `HKCU\Software\Lanpang\LPInput\AppModes`）。
- **中英切换键、快捷键精细化与数字后智能半角标点（Win / macOS / Linux 全端对齐）**：
  - 新增 `switchKey`（支持 `Shift` / 仅左 `Shift` / 仅右 `Shift` / `Ctrl` / 仅左 `Ctrl` / 仅右 `Ctrl` / 禁用，向下兼容旧配置 `shifttoggle`），并新增 `punctHotkey`（`Ctrl+.` 中英标点切换开关）与 `tradHotkey`（`Ctrl+Shift+F` 简繁切换开关），三端设置页（含 Linux GTK3 `lpinput-settings`）同步开放配置；
  - 核心组字器 `LPComposer` 原生内置「数字后智能半角小数点/冒号」（中文标点开启时，紧跟 `0–9` 敲入 `.` 或 `:` 自动输出半角 `3.14`、`1.0.29`、`14:30`，连按或非数字后立即恢复中文标点）。
- **候选窗与悬浮状态栏胶囊视觉体系对齐（Win / macOS）**：
  - Windows `LPToolbarWnd` 升级为 `WS_EX_LAYERED` + 32-bit 预乘 ARGB 分层自绘（无 CRT 内联 SDF 抗锯齿全圆角胶囊 + 1px 描边 + 柔和投影 + `LPInput.ico` + 实心主题色 `中`/`英` 徽章 + `|` 竖线分隔 + 紧排 `，。` + 默认 `LP_THEME_AUTO`）；
  - Windows `LPCandidateWnd` 与 macOS `LPCandidatePanelMac` 同步对齐 Tailwind zinc / blue-600 色板、选中胶囊 1px 柔和描边、单元格呼吸间距、翻页箭头悬停胶囊与实心主题色「双」角标；Windows Win11 启用 `DWMWA_BORDER_COLOR` 原生抗锯齿圆角描边，并移除 macOS 切换中英时的光标旁 0.75s 浮标提示保持打字界面零干扰。
- **零增量包体精准度调优、现代专词混输、自定义短语动态宏与离线符号/颜文字面板**：
  - `LPEngine` 采用自适应短词/长句 Viterbi 束宽（短词 `10/6/8` 零额外延迟，长句 `14/7/9` + `0.75×` 句尾 EOS 权重），并在 `scripts/build_tsv.py` 中清洗 `ji→给`、`di→的`、`liao→了`、`du→都`、`zhuo/zhao→着` 等 6 项冷门多音字次要单字虚高词频；词库与语言模型保持 **0 字节体积增长**，`holdout_v1 test`（3,040 条未参与调参）全方案提升：全拼 `59.77%`（口语 `+0.57 pp` 达 `65.25%`）、小鹤/自然码 `59.97%`、微软双拼 `60.00%`，`m02` 长句 P99 实测 `1038 us`（快于 v1.0.27 基线 `-12.7%`），Golden `70/70` 满绿；
  - 自定义短语（`phrases.txt`）支持动态宏变量展开：`{date}`、`{date_cn}`、`{time}`、`{hm}`、`{weekday}`、`{year}`；
  - 扩充 AI / 开发 / 云端 / 离线同步高频专词混输（如 `MCP`、`Cloudflare`、`OneDrive`、`iCloud`、`Tailwind`、`Obsidian`、`DuckDB` 等 70+ 词）；
  - 新增纯离线分类符号与颜文字面板：全拼输入单字母 `u` 即刻展示 9 个高频符号/颜文字速选，`u` 模式支持 `uyw`（24 条经典颜文字）、`ufh`（高频符号总览）、`uxx`/`ubj`（星标与对错标记）、`ujh`（几何图形）、`ulm`（罗马数字）、`ufs`（分数与上下标），并扩充 `usx`/`ujt`/`uxh`(`①..⑳`)/`ubd`/`uhb`/`uxl`/`udw`；同步支持全拼直接输入 `yanwenzi` / `ywz` 与 `fuhao` 展开且零污染个人词典，三端设置页同步补充快捷引导提示。

---

## v1.0.28 (2026-11-28)

- **LPLM v3 轻量高精度离线语言模型（4 字节 40-bit 打包 + Stolcke KL 熵剪枝）**：
  - 语言模型由旧版 LM v1 升级至支持精确 ARPA `BOW1/BOW2` 回退权重的 **LPLM v3**（每条记录紧凑压缩至 4 字节 40-bit 打包，210 万条 Stolcke KL 熵剪枝）；
  - 模型体积由 `9.65 MB` 降至 **`8.53 MB`**（只读 mmap 零拷贝共享），Windows/Linux 安装包保持 **13–14 MB** 轻巧体积；
  - 独立 3,040 条未参与调参的留出测试集（`holdout_v1 test`）全方案全面提升：全拼 `exact@1` 达 **59.67%**（`+1.45 pp`）、字准确率 **89.30%**（`+0.76 pp`）；小鹤/自然码/微软双拼 `exact@1` 均达 **59.90%–59.93%**（`+1.44–1.45 pp`）。
- **原生 Windows ARM64 独立安装包与全平台扩展**：
  - 补齐原生 **Windows ARM64** 独立编译、无 CRT 原子操作与 `__chkstk`（`DChkStk_arm64.asm`）以及 Certum 代码签名与 6-DLL 零网络审计门禁；
  - 安装包拆分为 **Windows x64+x86 双架构合一包**（`LPInput-setup-1.0.28.exe`）与 **Windows ARM64 独立包**（`LPInput-setup-1.0.28-arm64.exe`）；
  - 新增 **Linux 图形化设置程序（`lpinput-settings`）**、`.rpm` 打包脚本及 macOS CI `.pkg` 自动化构建任务。
- **纯离线 OpenCC 简繁转换（Win / macOS / Linux 全端对齐）**：
  - 内置纯离线 OpenCC 短语级简繁转换引擎，支持 `Ctrl+Shift+F` 一键切换并在三端设置与托盘/菜单同步生效。
- **用户词典扩容、原生多格式词库导入与自定义主题色**：
  - 自学习用户词典 `LPUserDict` 容量扩展至 **65,536 条**并升级为动态哈希索引，高频长期使用零退化；
  - 原生支持直接导入搜狗细胞词库 **`.scel`** 与 Rime **`.dict.yaml`** 词库文件；
  - 新增自定义强调色主题支持，外观定制跨端统一。
- **双拼精准度修复与开放领域留出评测体系**：
  - 修复双拼模式下双键有效音节与首字母简拼优先级冲突及双拼简拼命中问题；
  - 新增 6,000 条多领域留出评测集（`bench/holdout/holdout_v1.tsv`，涵盖日常口语/新闻/网页）、离线评测工具 `lpeval` 与 Windows 真实 TSF 宿主同机对测工具 `ime_compare`（完成对微软拼音 600 句同机基准记录）。

---

## v1.0.27 (2026-11-27)

- **独立零外部依赖仓库架构与四平台自托管 CI 闭环**：
  - 完成蓝胖输入法独立零依赖仓库建立，同步新增 Windows（x64/x86/ARM64）、macOS（Apple Silicon/Intel）与 Linux（amd64/arm64）四平台自托管 GitHub Actions CI 工作流（`.github/workflows/ci.yml`）及 Runner 自动化部署脚本（`scripts/setup_mac_runners.sh`、`docs/CI-Runners.md`）；
  - 锁定 `v1.0.27` 21/21 性能与准确率门禁基线报告，全平台回归通过。

---

## v1.0.26 (2026-11-27)

- **远程桌面英文直通与光标越界防护（Win + Mac 全量对齐）**：
  - 核心配置新增 `LPConfigIO::IsRemoteDesktopApp()`，覆盖蓝胖远程（`LPVNC.exe` / `com.lanpang.lpvnc`）、Windows 远程桌面（`mstsc` / `msrdc`）、macOS 屏幕共享、ToDesk、向日葵、RustDesk、AnyDesk、TeamViewer、Parsec、Moonlight、VMware / Parallels / UTM / VirtualBox 等客户端；在开启「终端/命令行与远程桌面默认英文直通」时，切入远控窗口默认英文态且轻点 `Shift` 不误切本地中文输入法；
  - Windows 端新增 IMM32 `CFS_DEFAULT` CUAS 右上角伪坐标过滤、宿主摘除 IMM 上下文自动让位与新组字鼠标坐标刷新；
  - macOS 端同步修复 DreamUI `DUIWindowMac.mm` 中 `SetIMECandidatePos(-1, -1)` 未清除 `imePosSet` 导致蓝胖远程（LPVNC）等无本地编辑光标宿主内候选窗飘出窗口外的问题，并在 `LPInputControllerMac.mm` 增加前台应用可见窗口越界检测与新组字鼠标兜底；
  - 统一 Win/Mac 检查更新与官网入口直连 `https://handapp.com`，校准 `modern_words.tsv` 中 `全量`/`句柄`/`全屏` 词频实现 Gate #21 `65/65 (100%)` 满绿，完成 macOS Universal Binary (`arm64 + x86_64`) `LPInput-1.0.26.pkg` 正式签名与 Apple 公证。

---

## v1.0.25 (2026-11-26)

- **远控/画布宿主体验回归修复与 macOS 内置词库自动刷新**：
  - 回退 Windows 端 v1.0.24 候选窗强制顶栏预编辑/盒锚点改动对远程桌面与画布宿主的副作用；
  - 修复 macOS 设置窗「导入词库...」在覆盖升级后未同步刷新 `~/Library/Application Support/Lanpang/LPInput/dicts/` 下内置分类词库的问题。

---

## v1.0.24 (2026-11-26)

- **纯离线英文前缀补全词库（`LPEnglishDict`）与专业词库扩充**：
  - 新增近 8,000 词纯离线英文长词前缀补全（如 `authent`→`authentication`、`configura`→`configuration`），全拼与双拼下均可无缝中英混输，零额外内存开销；
  - 扩充 2025–2026 时代新词与 AI/科技/职场热词（`modern_words.tsv`）；新增「2025–2026 时代新词与 AI 科技」「法律法务与合规合同」「金融投资与财会经管」3 套离线专业词库，Win/Mac 设置窗均支持多选批量导入。

---

## v1.0.23 (2026-11-26)

- **P0–P3 精度/体验升级、个人词库管理器与 Gate #21**：
  - 核心引擎长句 Top-1 准确率跃升、双拼全拼回退达 100.0%、英文与品牌词达 45.45%，新增真实词库黄金回归集 `golden_regression.tsv` 与 Gate #21；
  - 双端候选窗新增双拼方案角标（小鹤/自然码/微软双拼），双端设置窗新增独立「管理个人词库...」窗口（支持搜索、置顶/取消置顶、删除与清空）。

---

## v1.0.22 (2026-11-26)

- **整句等效词频与低频真词排序修复（`LPEngine.cpp`）**：
  - **废弃硬编码魔数 `50u`，升级为连续对数概率等效词频（`_SentEquivFreq`）**：彻底解决高频二元多词组合被冷门同音词压制的排序错位（`doushi`→**都是**压过斗士/斗室、`yeshi`→**也是**压过夜视/野史/夜市、`woshi`→**我是**压过卧室/我市、`douyou`→**都有**压过豆油、`nishi`→**你是**压过逆势），同时稳保高词频单条真词（`meiguo`→美国、`bushi`→不是、`keyi`→可以）居首；全拼短词 Top-1 准确率进一步提升至 **94.52%**、双拼全拼回退提升至 **78.57%**。
  - **修复 `_AddCandidate` 同词同跨度去重未提频导致的排序倒挂**：当词库中已有低频真词（如 `不出意外` freq=33、`做实验` freq=42）且同时被 3-gram Viterbi 评为最优路径时，同步升级其等效频次并向上重排（同时保留非 `AUTO_SENT` 真词属性），彻底消除次优 N-Best（`不出以外`/`不除意外`、`做试验`/`作是言`）反超首选真词的问题。
- **非首位动态短句自学习与删词修复（`LPComposer.cpp`）**：
  - 允许在用户主动选择**非首位**（`idx > 0`）且长度 ≤ 8 音节的动态整句短语时立即写入自学习词典（`userdict.log`）并置顶，同时保持默认首位（`idx == 0`）整句零污染；同步放开对 ≤ 8 音节动态整句的 `Ctrl+Del` / 右键「删除候选」屏蔽。

---

## v1.0.21 (2026-11-26)

- **双拼简拼与全拼混输体验紧急回退修复**：
  - **回退双拼模式下禁用首字母简拼的改动（`LPEngine.cpp`）**：恢复 v1.0.16 双拼简拼行为，双拼开启时（如自然码/小鹤/微软双拼）敲 `zx`→最新、`bb`→版本、`sm`→说明、`wsm`→为什么、`wf`→无法、`dc`→打出 等高频简拼重新正常直出词组。
  - **回退双拼非法音节部分截断逻辑并新增严格全拼回退（`LPEngine.cpp`）**：回退 `_CollectShuangpinKeys` 遇无效双拼对时保留前段单字（`zuixin` 卡死在 `足` + 残留 `ixin`）的改动；当双拼整串无法解码且输入为合法全拼（如双拼下顺手敲 `zuixin`→最新、`wei`→为、`banben`→版本）时自动走严格全音节全拼回退，同时保持 `hello`/`cmake` 等英文词直通不受影响。
- **以 v1.0.16 为基准的 20 项核心指标量化基准与无损提速闭环**：
  - 新增 `lpbench`、`LPInputDllBench`、5 份固定评测语料（656 用例）及 `Apps/LPInput/bench/run_bench.ps1` 自动化准入门禁（基准线锁定 `v1.0.16` `7a139e3bd`）；
  - 基于量化数据完成 4 项无损性能优化：`LPLangModel::_LookupArray` SplitMix64 插值边界收敛与对齐直读、`LPDict::Match` O(1) `hasLongerPrefix` 整句跨度剪枝与 `MatchSyllablePrefixes` 两级二分跳表、`LPEngine` 整句增量拼键与束宽/上界剪枝回归、`LPSyllable::SplitEx` 长句二次容错跳过、`LPConfigIO::PackBackup` 已有序 O(N) 快路径；
  - 20/20 门禁全绿通过：全拼短词 P99 -50.5%、长句 Viterbi P99 -21.7%（968 µs）、混打与容错 P99 -84.1%、2000 键 E2E P99 -95.5%、单宿主私有内存 -97.4%。

---

## v1.0.20 (2026-11-25)

- **核心回归精修与卸载/渲染/简拼闭环**：
  - **Windows 卸载器反注册时序与重启延迟删除修复**：修复 `LPInput.iss` 中 `CurUninstallStepChanged(usUninstall)` 早于 `[UninstallRun]` 删除/改名 `LPInput.dll` 与 `LPInputProbe.exe` 导致卸载反注册静默失效的问题，改为在 `usUninstall` 中先执行 `regsvr32 /u` 与 `LPInputProbe --unregister` 再挪走锁定文件；修复 `MoveFileExW(..., MOVEFILE_DELAY_UNTIL_REBOOT)` 第 2 参数传空串而非 `NULL (0)` 导致 `.old.*` 未登记重启清理队列的问题。
  - **macOS 候选窗与中英浮标可见性加固**：为 `LPCandidatePanelMac` 的候选面板与中英浮标显式设置 `setHidesOnDeactivate:NO` 与 `setCanHide:NO`，并在显示前自动执行 `[NSApp unhideWithoutActivation]`，彻底消除关闭设置/关于窗触发 `[NSApp hide:nil]` 后候选窗隐身的问题。
  - **双拼 `an=ang` 模糊音精确韵母级展开**：重构 `LPSyllable::DecodeShuangpinFuzzy` 为按解码韵母层展开（配合 `LPEngine` 仅在无精确解码时升格模糊备选），根治三套双拼在 `j/q/x/n/l` 声母下 `uan ↔ iang` 跨韵母污染（`xr` 选不再被向/想劫持、`jr` 卷不再被将劫持、`ql/qd` 强不再被全劫持）。
  - **中文标点与歧义分词预编辑修复**：移除 `CanEnterUrlMode` 无条件白名单中与中文拼音/双拼冲突的词（`bing`、`bin`、`lanpang`、`shurufa`、`qq`）并在双拼模式下禁用英文前缀拦截，恢复 `bing.`/`lanpang.`/`shurufa.`/双拼 `qq.` 正常输出中文句号；修复 `LPComposer::_RebuildPreedit` 对非 `\0` 结尾词池指针调用 `_StrEqSlice` 及 1 音节早退导致 `fangan`→`fan'gan`、`xian`→`xi'an` 歧义分词预编辑对齐失效的问题。
  - **多音节简拼跳表提速 ~47 倍 & 探针注册表沙盒隔离**：`LPDict::MatchInitials` 二分跳表补拼第 2 声母（`<syl>'<initials[1]>`），33 万词库扫词量大幅降低；`LPInputProbe` 无参自检同步使用 `RegOverridePredefKey` 隔离 `HKCU`，测试期间零读写宿主真实注册表。
  - **核心内存安全与状态机深挖加固**：
    - 修复 `LPComposer::_PunctCompose` / `_Select` 在刷新延迟学习前未拷贝 `top->word`/`top->key` 导致的 `LPUserDict::m_pool` 扩容/压缩后悬挂指针（UAF）隐患；
    - 修复 `LPEngine::EvaluateVMode` 处理 `v(1.5)`/`v(-0.5)` 及超长小数未补 `\0` 导致的越界读，并清零初始化 `m_vBuf`；
    - 补齐 `v`/`u` 模式退格 `minCursor` 守卫与退回拼音态大写归一化；隔离 URL/`v` 模式下 `[`/`]` 误触“以词定字”；补齐 `IsPrefixFuzzy` `sh→s`、`SetFuzzy` 预编辑同步、微软双拼模糊 `;`、`_AddCandidate` 升级重排、`LPStorage` 空/全屏蔽导出与零条目日志压缩、`LPLangModel::BuildFromTsv` 5+ 列计数一致性及 `config`/`phrases`/备份 UTF-8 BOM 兼容。
  - **Windows TSF、UI 与安装脚本全链路加固**：
    - 修复组字按 `Home`/`Left` 至第 0 字符时视觉光标跳尾、成对标点 `SetSelection` 移至 `EndComposition` 之后以兼容 Chromium/Electron、`Win+<键>` 误吞与 `CapsLock` 叠键乱序、`OnCompositionTerminated` 过滤陈旧旧组字、多进程 `userdict.log` 追加/增量尾读跳过他进程记录、`DllRegisterServer` 先写 Category 再 `ActivateProfile`；
    - 修复 UWP `ApplicationFrameWindow` 下悬浮条不显示、退回 `GetCursorPos` 后鼠标翻页跳 `(0,3)`、`LangBarSetPunct` 500ms 内用旧配置覆盖刚改项、`_ReloadConfigIfChanged` 读成功前推进时间戳、`LPCandidateWnd` 动态 DPI 切换不重算单元格坐标、设置页更新线程超时退出竞态，以及 `register.cmd`/`unregister.cmd` 延时变量与 WOW64 重定向、`LPInput.iss` 拆分 `*S-1-15-2-2` 权限调用与 `package.ps1` 去硬编码路径。
  - **macOS IMK、面板与 `.pkg` 打包加固**：
    - 修复 `commitComposition:`/`deactivateServer:` 调 `CommitLetters()` 擦除已选中文与 `v` 模式结果、焦点切换未重置引号配对/上下文/数字态、闲置未映射标点未清上下文与空 `bundleId` 继承终端英文态；
    - 修复 `LPCandidatePanelMac` 多行短语 `\n→↵` 展开截断多字节 UTF-8 致空白候选及触控板精确滚轮每帧翻整页；修复检查更新抢焦点与关闭设置窗误隐藏关于窗；`package_mac.sh` 显式写入 `BundleIsRelocatable=false` 防止 `.pkg` 覆盖错目录；`Apps/LPInput/CMakeLists.txt` 独立构建自动启用 `OBJCXX`。

---

## v1.0.19 (2026-11-24)

- 修复 macOS 候选面板 `LPCandidatePanelMac.mm` 中 `LP_CAND_PINNED` 宏名拼写错误。

---

## v1.0.18 (2026-11-24)

- **工业级 A+（98/100）终审闭环：核心算法、语料精度、跨端体验与全链路门禁全面升维**：
  - **核心拼音、双拼模糊音与整句算法闭环**：
    - 彻底解决整句自学习长词劫持 1~2 字母短前缀首位（`zh` 不再被已学长句顶掉单字 `这`），仅当候选完整覆盖查询跨度时授予 `LP_UD_RECENT / LP_UD_PINNED`，5 字以上整句不再直接写入词条级自学习表；
    - 打通三套双拼（小鹤 / 自然码 / 微软双拼）与全拼模糊音三层链路（新增 `DecodeShuangpinFuzzy` 与过渡音节展开，支持 `suang->shuang`、`din->ding`、`len->leng`、`fuan->huan` 等），`LP_ENG_FUZZYKEYS` 扩至 32 并按最少模糊替换次数优先排序，整句 Viterbi 同步纳入模糊音跨度；
    - 补齐全拼无隔音符 `lu -> lv` / `nu -> nv` 混输（`nuhai->女孩`、`luse->绿色`、`kaolu->考虑`、`xiaolu->效率`、`falu->法律`）及严格模式 `lue/nue` 规范化；新增 5+ 音节长简拼按首音节二分跳表加速（`zhrmghg->中华人民共和国`）；
    - 双拼模式下隔离全拼专属缩写触发器（`xh/sj/xq` 不再污染双拼候选，按解码后真实拼音键匹配日期/星期）；支持对内置系统词按 `Ctrl+Del` 记录 `'LS'` 屏蔽降权墓碑；修复 `LPDict::MergeImport` 含制表符行被空格误切列及 UTF-8 `ü`/声调元音归一化；消除 `LPUserDict::_Bump` 满表淘汰无条件全池搬移退化；补齐分段选字后追加字母退格先删字母、标点顶字后退格撤回错词、数字后量词上下文保留（`3pian->篇`）、原生 `camelCase` 大写保留（`iPhone`/`getUserId`）与切换焦点重置引号配对状态。
  - **词库单字校准与离线 `<EOS>` 语言模型 50/50 满分命准**：
    - 校准 `build_tsv.py` 与 `modern_words.tsv` 中 10 组语料偏斜/繁体倒挂单音节首字（`bang:帮>浜`、`juan:卷/捐>涓`、`e:饿/额/恶>鄂`、`ei:诶>誒`、`en:嗯`、`ga:嘎/尬>伽`、`kei:尅>剋`、`ou:欧/偶>藕`、`rui:瑞/锐>睿`、`cen:岑>涔`）及现代办公口语词条（333,729 词，GB2312 6,763 字零缺失）；
    - 升级 `build_lm.py` 采用零碰撞 64-bit `(id1 << 32) | id2` 键打包，新增句尾 `</s>`（`<EOS>`）二元/三元闭合概率特征（共 1,011,980 条 n-gram）与 Viterbi 多路径 N-Best 保留；50 句真实长句评测 Top-1 准确率由 `88.0%` 跃升至 **`50/50 (100.0%)`**（平均耗时 `1.21 ms/句`，零回退）。
  - **Windows TSF、Direct2D、多屏与安装卸载自愈**：
    - 修复 Direct2D `D2DERR_RECREATE_TARGET` 设备丢失后彩色 Emoji 永久失效，原地重建渲染目标与画刷；`_IsEmojiRun` 排除 CJK 扩展 B~I 汉字（`U+20000..U+3FFFF`）；消除 Win11 大字号候选窗四角黑点并支持置顶词底线标记与动态右键文案；
    - 接入 `ITfTextLayoutSink` 解决 Chrome / Electron / WPF 首帧异步排版候选窗跳鼠标与滚轮错位；接入 `ITfFunctionProvider / ITfFnConfigure` 支持从 Windows 系统设置「键盘选项」直达设置窗；移除未实现无窗口 UI 却提前声明的 `GUID_TFCAT_TIPCAP_UIELEMENTENABLED`，彻底杜绝全屏独占 DirectX 游戏盲吞键；
    - 修复 `Win+Shift+S` 截图误切中英、高速滚键 `10.0.0.1` 变中文句号、组字中 `Ctrl+C`/`Ctrl+[` 取消预编辑、异步 `_AbortCompositionWithClient` 幽灵残字、隐藏悬浮栏后托盘右键菜单与配置广播失效、副屏负坐标悬浮栏复位等全部边界；
    - 修复 `LPInput.iss`「卸载后不重启直接重装」被 `PendingFileRenameOperations` 下次开机删空新装文件的隐患，统一先改名 `.old.*` 再登记内核延迟清理（严格保持仅允许原生纯 `x64 / x86` 系统安装）。
  - **macOS InputMethodKit 安全输入与双端一致性**：
    - 新增 `IsSecureEventInputEnabled()` 密码框 / `sudo` / 1Password 安全输入零拦截让位；`activateServer:` 自动归一化 `com.apple.keylayout.ABC` 兼容非美式物理键盘；采用 `markForStyle:` 原生预编辑下划线；修复组字态成对标点（`nihao"`）光标回移、`SaveConfig` 跨控制器同步、`Cmd+<Key>` / `Ctrl+C` / `Ctrl+[` 僵尸候选窗、屏幕边缘最近屏距离吸附、`Control+左键` 菜单及关闭设置窗自动退让焦点。
  - **全平台 CI 门禁闭环**：将 7 攻击面变异测试 `fuzz_lpinput`（`LPInputFuzz`）接入 Linux / macOS / Windows CI 及 Linux/macOS **ASan+UBSan** 必跑门禁，并在 Windows CI 启用全链路沙盒 `LPInputProbe` 与 `win-ninja-Win32` 32 位构建测试。

---

## v1.0.17 (2026-11-24)

- **工业级 A+ 全栈深度加固与架构精修**：
  - **宿主零冗余驻留与热路径零系统调用**：消除 `DMemAlloc` 在每个注入宿主进程启动时的 `10 MB` 堆预提交；Windows 端内置 `lpinput.lpd` / `lpinput.lplm` 升级为进程级 `SRWLOCK` 引用计数共享只读映射，候选窗与工具栏 HWND 改为按需懒创建；`LPUserDict` 升级为空载零分配 + 1024 桶 `FNV-1a` `O(1)` 哈希链与 `O(N log N)` 堆排序压缩；两端配置同步引入 `500ms` 防抖与 `userdict.log` 增量尾部追加读取。
  - **三套双拼 412 音节 100% 穷举可达与组字精修**：修复微软双拼 `;`（`-ing`）奇偶位吸收及 `ny -> nv`（女）、`ly -> lv`（绿）、`yy -> yu`（鱼），补齐自然码/微软 `o` 引导零声母与口语音节 `lo`（咯）双解；统一 V 模式求值（修复 `v-0.5` -> `负零点五/负零点伍` 并加括号递归深度护栏）；分段选字延后至整句提交时落库（中途 `Esc` 零脏词残留）；修复 `]` 对 VS16 复合 Emoji（如 `❤️`）的完整字素切分；`.lpbak` 支持固定置顶标记保留、防注入转义与幂等恢复。
  - **复杂桌面环境兼容与生命周期安全**：修复 Windows TSF `Deactivate()` 重入顺序、Win11 开始菜单/搜索框（UWP AppContainer）`HKCU` 配置镜像兜底、异构多屏混合缩放 DPI 预测量、全屏独占游戏 `TF_TMF_UIELEMENTENABLEDONLY` 静默避让；修复 macOS IMK 裸指针 `m_lastClient` 悬垂隐患、Chrome/Electron/VS Code 零宽光标跳鼠标及异步 IPC 成对标点串位，新增 `Shift` `<350ms` 轻点判定与无焦点 `中`/`英` 切换浮标。
  - **纯 `x64 / x86` 安装限制与模糊测试门禁**：Windows 安装器（`LPInput.iss`）严格限定原生纯 `x64` / 纯 `x86` 系统安装（拦截 ARM64），补齐纯 32 位系统独立 `LPInputSettings.exe` 与 `regsvr32` 分流；快挂词库增加运行期偏移边界防御并彻底消除非对齐指针强转；新增 7 大攻击面 `fuzz_lpinput` 变异测试目标与 412×3 双拼穷举单测。

---

## v1.0.16 (2026-11-23)

- **高负载极致流畅优化（13.6 倍长句提速 + 零空白帧渲染）**：
  - **长句热路径提速 13.6 倍（精度 0 损失）**：修复长句误触发全串 O(len) 拼写容错暴搜与 32 字母首字母简拼扫库；内置 `kBigrams[]` 升级为 1024 槽 O(1) 静态 64-bit 哈希表；3-gram Beam Viterbi 新增前词 FNV-1a 预哈希复用、数学无损上界剪枝及最优 2 切法上限。实测 17 音节超长句（带百万级 3-gram）平均耗时由 `15.91 ms` 降至 **`1.17 ms`**（Top-1 仍 88.0% / Top-3 仍 92.0%），日常短词由 `0.97 ms` 降至 **`0.27 ms`**。
  - **切窗与激活零冷页缺页秒挂**：受保护安装目录的只读 `lpinput.lpd` / `lpinput.lplm` 在 Windows (`LPTextService`) 与 macOS (`LPInputControllerMac`) 均改为 O(1) 快速挂载（< 0.05 ms，消除 UI 线程 22 MB 全盘 CRC32 与百万条遍历卡顿；用户自定义覆盖文件仍保留完整 CRC32 校验），macOS 同步支持用户目录 `lpinput.lplm` 热重载与空闲击键磁盘 `stat` 500ms 节流。
  - **双端候选窗零空白帧渲染**：Windows `LPCandidateWnd` 升级为离屏内存 DC 双缓冲 `BitBlt` + `UpdateWindow` 立即刷新，深色主题缓存 5 秒、`::EnumWindows` 仅首次显窗扫描；macOS `LPCandidatePanelMac` 同步升级为字体缓存 + 同步帧缓冲刷写（`display:NO` + `displayIfNeeded`）+ 仅首次显窗触发 `orderFrontRegardless`，彻底消除 CPU 繁忙时的白框/半帧闪烁。
  - **macOS 端正式发版同步**：macOS Universal Binary 安装包补齐百万级离线 3-gram 语言模型（`lpinput.lplm`，99.7 万条）、启用 `pkgbuild --compression latest` 压缩，并修复 Caps Lock 无法单击锁定大写字母的问题。

---

## v1.0.15 (2026-11-22)

- **Windows 安装包体积深度瘦身**：
  - 将 `LPInput.iss` 压缩参数由 `lzma2/max`（8 MB 字典）升级为 `lzma2/ultra64`（64 MB 字典窗口），并保持 x64 与 x86 两份完全一致的词库（`lpinput.lpd`）与离线语言模型（`lpinput.lplm`）相邻打包，充分命中 SolidCompression 字典去重，安装包体积由 `24.59 MB` 深度压缩至 **`13.76 MB`**（立省 10.83 MB，内置 33 万词库 + 百万级高精度离线语言模型下依然轻巧便携）。

---

## v1.0.14 (2026-11-22)

- **高精度纯离线语言模型（`.lplm`）与长句整句重排引擎**：
  - **零拷贝只读 `.lplm` 格式**：新增跨平台 `core/LPLangModel`，采用 8 字节对齐 SoA 布局（64-bit SplitMix64 哈希键 + Q8 定点 `log2` 分值，每条 10 字节）+ 256 桶高字节前缀加速索引 + 整包 CRC32 校验，多进程共享只读 mmap 内存页，零堆分配、零解析开销；缺失或损坏时自动优雅回退内置 `kBigrams[]`。
  - **3-gram Beam Viterbi 概率整句解码**：升级 `LPEngine` / `LPComposer`，将旧版离散词数优先 DP 升级为连续 Q8 `log2` 概率解码（词库拼音相关词频 × 语料一元概率融合 + 单字多音字保护 + 2-gram PMI + 3-gram 残差 + 非搭配回退罚项 + 同尾词束宽配额），长句自动提供 Top-1 ~ Top-3 差异化整句候选，并同步增强跨词上下文提权。
  - **高精度档百万级中文语料蒸馏**：新增打包工具 `tools/lplmpack` 与纯标准库蒸馏脚本 `Scripts/lpinput_import/build_lm.py`，基于 `fcitx5 / libime` 开放简体中文语料经 Stolcke 熵剪枝生成约 100 万条（15.6 万一元校准 + 60 万二元 + 24 万三元残差，约 9.5 MB）高精度 `lpinput.lplm`；50 句真实长句评测 Top-1 准确率由 68.0% 提升至 **88.0%（+20.0%）**，Top-3 由 72.0% 提升至 **92.0%（+20.0%）**。
  - **双端集成与纯粹离线保障**：Windows (`LPTextService`) 与 macOS (`LPInputControllerMac`) 均支持「用户目录覆盖 → 安装目录默认」只读 mmap 加载 `lpinput.lplm`；`LPInput.iss` 补齐安装、热替换升级与卸载清理；`LPInput.dll`（x64 / x86）继续严格保持**物理零网络 DLL、零 CRT 依赖**。
- **数据与许可合规完善**：在 `Apps/LPInput/data/README.md` 与安装协议 `LICENSE.txt` / `LICENSE.rtf` 中补充 `fcitx5 / libime lm_sc.arpa`（LGPL-2.1-or-later）独立数据文件署名声明。

---

## v1.0.13 (2026-11-22)

- **Windows 安装包彻底消除英文提示**：
  - 统一接入仓库共享的完整 Inno Setup 6.5+ 简体中文语言包（`Scripts/installer/ChineseSimplified.isl`，覆盖全部 296 条向导、进度、错误与卸载文案，零英文遗漏）。
  - 精简 `LPInput.iss` 中 73 行历史手写重复 `[Messages]` 覆写，仅保留蓝胖输入法专属文案。
- **安装向导文案优化**：
  - 首页欢迎页介绍从功能清单调整为聚焦「纯本地离线、隐私安全、绿色无广告、轻巧流畅」。
  - 安装完成页补充覆盖升级生效提示（新打开程序立即使用新版，升级前已打开的旧窗口和桌面托盘在重启对应程序或注销重登录后生效）。

---

## v1.0.12 (2026-11-22)

- **整体三层技术架构重构与 Dream 框架沉淀**：
  - **Dream 框架层（Dream v1.0.28）**：`DFile::OpenFileRead` 在 Windows 侧补齐 `FILE_SHARE_DELETE`；`DFileMgr` 新增递归建目录 `MakeDirRecursive`、有界二进制整读 `ReadFileBytes` 及兼容 Windows `ERROR_USER_MAPPED_FILE` 的原子替换 `WriteFileAtomic(..., mappedSafe)`；`LPStore` 透传上述文件原语，沉淀官方 HTTPS 域名严格校验 `IsSafeOfficialHttpsUrl`，并在 `LPUpdateCheckSpec` 中新增向下兼容字段 `requireOfficialHost` 与 `allowLocalOverride`。
  - **LPInput 跨平台核心层**：新增跨平台持久化模块 `core/LPStorage`（仅依赖 `Dream::static`，零平台头、零网络库），统一收敛 Win/Mac 两侧配置读写、短语模板初始化、自学习日志整理、词库合并导入（含映射安全热替换）、自造词 TSV 导出/清空与 `.lpbak` 完整备份/恢复；下沉 `LPUserDict::ExportTsv`、`LPConfigIO::FuzzyOptions` / `DefaultPhrasesTemplate` 与 `LPComposer::IdleWantsKey`，并新增 `LPStorageTest` 沙盒全链路单测。
  - **Win / Mac 平台薄壳瘦身**：`LPInputSettings.cpp` 净减 1,011 行、`LPSettingsWindowMac.mm` 净减 629 行、`LPUserDictFile.cpp` 净减 120 行；修复 `mac/CMakeLists.txt` Bundle 版本号硬编码漂移，改为从 `LPVersion.h` 动态提取；两端统一走 `LPStore::CheckUpdate` 在线检查更新。
  - 严格保持 `LPInput.dll`（x64 / x86）**物理零网络 DLL 导入、零 CRT 依赖**（`dumpbin /dependents` 仅含 `ole32`/`OLEAUT32`/`USER32`/`GDI32`/`ADVAPI32`/`KERNEL32`）。
- **安全与稳定性加固**：修复 Windows/macOS 设置页与候选窗/工具栏边界、权限隔离与内存安全细节。

---

## v1.0.11 (2026-11-20)

- **许可合规与安装体验完善**：
  - 在 `LICENSE.rtf` / `LICENSE.txt` 用户协议中补充开源词库（CC-CEDICT、jieba 等）许可署名声明，润色手工注册/卸载脚本提示文案。
- **Windows 正式代码签名体系落地**：
  - `installer/package.ps1` 接入 Certum OV 代码签名证书（SHA-256 + RFC3161 时间戳），自动对内层 x64/x86 `LPInput.dll`、`LPInputSettings.exe`、`LPInputProbe.exe` 及外层 Inno Setup 安装包（含卸载程序）签名并执行 `signtool verify /pa` 校验。

---

## v1.0.10 (2026-11-20)

- **安装向导欢迎页与全量中文向导**：
  - 启用 `DisableWelcomePage=no`，固定保留安装向导首屏欢迎页面，补全安装过程全量中文引导文案。

---

## v1.0.9 (2026-11-20)

- **许可与免责协议必选同意页**：
  - Windows 安装向导新增《用户许可与免责协议》（`LICENSE.rtf`）必选同意页面，并随包释放 `LICENSE.txt` 至安装目录。

---

## v1.0.8 (2026-11-20)

- **工业级 A+ 深度安全审计与加固**：
  - 加固 Windows/macOS 设置程序在线检查更新链路：限制更新下载跳转仅允许官方 HTTPS 域名、Release 构建禁止读取本地 `update_override.json`、UI 线程异步检查更新避免阻塞界面。
  - 加固 `LPTextService`、`LPInputSettings` 与 `LPSettingsWindowMac` 临时文件唯一命名、词库映射热替换 `.old` 槽位轮转及内存边界检查；同步派生版本号宏与 CI 断言校验。

---

## v1.0.7 (2026-11-19)

- **自定义安装路径与 UWP/AppContainer 兼容性**：
  - Windows 安装器启用自定义安装目录选择页（`DisableDirPage=no`），安装后自动通过 `icacls` 授予目标目录 `Users` 与 `AppContainer` 读取执行权限，确保安装到非 `Program Files` 路径时 Edge、开始菜单、搜索框等沙盒进程均可正常加载输入法。
  - 安装器覆盖升级与卸载时自动清理历史升级遗留且已解除占用的 `.old.*` 文件。
- **双官网与统一在线检查更新协议**：
  - 同步全系蓝胖软件双官网路由（中文 `handapp.com/lpinput` / 海外 `lpinput.lanpang.app`）与统一在线检查更新协议（`Docs/Protocols/UpdateCheck.md`）。

---

## v1.0.6 (2026-11-17)

- **产品纯净定位收敛**：
  - 移除应用内会员入口，统一将软件官网访问入口与检查更新收敛至「关于蓝胖输入法」与设置对话框中。

---

## v1.0.5 (2026-11-17)

- **移除内置应用商店捆绑**：
  - 移除内置 `LPAppStore` 捆绑，回归纯粹本地输入法定位，仅保留官网直链。

---

## v1.0.4 (2026-11-17)

- **关于弹窗、双官网与版本宏对齐**：
  - Windows/macOS 统一配置双官网地址，修复 `LPSettings.rc` 版本字符串宏与核心单测版本断言对齐。

---

## v1.0.3 (2026-11-15 ~ 2026-11-17)

- **核心拼音引擎大幅增强**：
  - 新增拼写容错纠错（`SetTypoTolerance`：支持 `ign`/`ung`/`aun`/`ain`/`iu-ui`/`un-ong`/`ian-iang` 等高频手误自动纠偏）。
  - 新增自定义短语（`phrases.txt`）与动态日期/时间/星期快捷宏（`rq` / `sj` / `xq`）。
  - 新增全拼 `v` 模式：支持数字/人民币金额大写转换、日期格式转换、四则运算实时求值（如 `v12+34*2`）与英文直通。
- **跨进程即时配置热重载与设置体验**：
  - Windows 设置保存后通过 `LP_TB_MSG_RELOAD_CFG` 广播通知全部已激活宿主进程零延迟生效；接入 `DUpdateManager` 与在线检查更新入口；反馈入口替换为官网直达。

---

## v1.0.2 (2026-11-14)

- **Windows 系统托盘标准语言栏集成**：
  - 采用 Windows 标准 `GUID_LBI_INPUTMODE` 系统托盘中/英指示图标与右键菜单，完善托盘交互与多进程状态同步。
- **A+ 健壮性加固**：
  - 修复 `LPUserDict` 与 `LPTextService` 边界条件与内存安全问题。

---

## v1.0.1 (2026-11-11)

- **全仓工业级 A+ 深度审计与加固**：
  - 修复 `LPComposer` 组字热重载悬空指针风险、完善 `LPInputControllerMac` / `LPCandidatePanelMac` 生命周期管理与候选窗边界保护。
  - 修复 `LPTextService` 只读/密码框上下文礼貌让位、数字后半角小数点/冒号连打、异步编辑会话引用计数平衡及 Shift 中英切换与系统托盘双舱位（`OPENCLOSE`/`CONVERSION`）同步。
  - 扩充 `LPComposerTest` 与 `LPInputProbe` 自动化回归覆盖。

---

## v1.0.0 (2026-08-25 ~ 2026-11-06)

- **跨平台拼音核心引擎 (`Apps/LPInput/core/`)**：
  - 412 音节表与全切法枚举、简拼与首尾超级简拼混打、模糊音（9 组可配）、小鹤/自然码/微软三套双拼方案、手动隔音符 `'`。
  - 零拷贝只读二进制词库格式（`.lpd`）与离线打包工具 `lpdpack`；33 万词条正式词库（100% 覆盖 GB2312/通用规范汉字表，清理乱码词频，候选上限提升至 768）、二元 Bigram 语言模型与 Viterbi 整句动态规划。
  - 多进程无锁追加自学习词典（`LPUserDict`，CRC32 自校验、LRU 8,192 条上限淘汰、固定候选首位 Pin、删除自造词、误上屏退格撤回、设置关闭时自动日志压缩）。
  - 组字状态机（`LPComposer`）：三档中文标点（全开/常用默认不转 `_`/关闭）、成对标点自动补全并回退光标、组字内光标编辑、以词定字（`[`/`]`）、`Tab`/`Shift+Tab` 循环选词、网址/邮箱/协议智能半角直通、预编辑自动音节分词、`u` 模式拆字/笔画/符号面板、Emoji 表情候选、终端/命令行应用自动英文态、一键 `.lpbak` 完整备份恢复及外部 UTF-8 词表导入合并（内置 5 套分类扩展词库）。
- **Windows 端 (`Apps/LPInput/win/`)**：
  - 无 CRT（`/NODEFAULTLIB`）进程内 TSF COM 服务 `LPInput.dll`（x64 + x86 双架构）、Win11 风格横/竖排 GDI + Direct2D 彩色表情候选窗（浅色/深色/跟随系统主题与 3 档字号）、自绘悬浮状态条（可拖动/隐藏）、独立设置进程 `LPInputSettings.exe`、离线诊断与沙盒测试工具 `LPInputProbe.exe`、以及支持无弹窗热替换升级的 Inno Setup 安装器。
- **macOS 端 (`Apps/LPInput/mac/`)**：
  - 原生 InputMethodKit 常驻输入法服务 `LPInput.app`（「蓝胖拼音」，支持 `arm64 + x86_64` Universal Binary）、AppKit 候选面板、原生偏好设置与关于窗口、菜单栏矢量图标、自检 `--selftest` 及一键签名公证脚本 `package_mac.sh`。
