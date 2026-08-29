# kv4cj 构建脚本指南

> 本文档面向**人类开发者**和 **AI Agent / 模型**。前半部分是使用说明，后半部分（第 9 节起）是工程结构、维护契约和决策树，供 AI 在无项目上下文时也能准确操作脚本。

---

## 0. 项目背景（AI 必读）

**kv4cj_hybrid** 是鸿蒙（HarmonyOS 5.1）平台的 MMKV 键值存储封装库，把腾讯 MMKV（C++）通过三层桥接暴露给 ArkTS 开发者：

```
ArkTS (MMKV.ets)  →  Cangjie 封装 (cangjie/，内部)  →  C FFI  →  C API (mmkv_c.cpp)  →  libmmkv_core.so
```

> **架构说明**：kv4cj_hybrid 对外**仅提供 ArkTS 接口**。Cangjie 层（`libkv4cj.so`）是内部实现，承载引用计数/生命周期/过期/加密等主逻辑，但**不对开发者暴露**——Cangjie 包内已无 public 符号，外部 `import kv4cj.*` 会编译失败。开发者只能通过 ArkTS API 使用本库。

**三种语言与构建链**（Cangjie 层为内部封装）：
- `kv4cj_hybrid/src/main/cpp/`：C/C++ 库（CMake 编译为 `libmmkv_core.so`）
- `kv4cj_hybrid/src/main/cangjie/`：Cangjie 封装层（cjpm 编译为 `libkv4cj.so`，运行期包名 `ohos_app_cangjie_kv4cj_hybrid`，**内部实现，不对外**）
- `kv4cj_hybrid/src/main/ets/`：ArkTS 导出层（`MMKV.ets`，**唯一对外接口**）

**★ 测试用例的位置**：
- **ArkTS 测试** 在 `entry/src/main/ets/pages/MMKV.test.ets`（`runArktsTests`），是重构后**唯一**测试套件。
- ~~Cangjie 测试~~ 已随 ArkTS-only 重构移除（原 `entry/src/main/cangjie/test_mmkv.cj` 已删）。
- `Index.ets` 单按钮跳转 ArktsTest 页，手动点「开始测试」触发。
- **推论**：改测试用例只需重建 HAP（`build.sh --hap`），不需动 HAR；改 cpp 才需 `--c-lib` 重建 HAR。

**测试标记**：ArkTS 用例输出 `[TS][PASS]`/`[TS][FAIL]`，hilog tag = `MMKV_TEST` + `KV4CJ`（后者抓 Cangjie 桥接层异常栈，见 safeBridge）。完成标记：`ArkTS测试套件执行完毕`。

**本脚本系统的作用**：构建 HAR/HAP → 部署到设备 → 抓取测试 hilog → 分析结果。三步分离，职责正交。

---

## 1. 快速开始

### 1.1 环境前置

- **DevEco Studio** 路径默认 `D:\programming\devecostudio\ide\DevEco Studio`（不同则改 `scripts/lib/env.sh` 的 `DEVECO_HOME_WIN`）
- **HarmonyOS 模拟器或真机** 已连接（`hdc list targets` 列出非 `[Empty]`）
- **Git Bash**（Windows 运行 .sh 所需）
- **Python**（verify.sh 解 HAR 用，analyze 回归对比可选）

### 1.2 一键全流程

```bash
bash scripts/run-all.sh
```

build → deploy → analyze 串联，任一步失败立即停止。

### 1.3 改了 cpp 后的全流程

```bash
bash scripts/run-all.sh --c-lib
```

`--c-lib` 透传给 build，触发 C 库重建（两次 assembleHar + 中间复制 .so）。

---

## 2. 三步独立使用

三个步骤各自独立，可单独运行。**数据流**：build 产出 HAP → deploy 读 HAP 部署、产出 hilog → analyze 读 hilog、产出报告。

```
[build.sh] ──HAP/HAR──> [deploy.sh] ──hilog.txt──> [analyze.sh] ──summary.md
              build_log            deploy_log              analyze_log
                                  faultlog_snapshot       baseline.json
                                  (crash: crash_report + hilog_full)
```

### 2.1 `build.sh` — 编译构建 + 编译错误诊断

```bash
bash scripts/build.sh              # 默认：HAR(一次 assembleHar) + HAP（适合没改 cpp）
bash scripts/build.sh --c-lib       # C 库重建：assembleHar#1 → 复制 .so → assembleHar#2
bash scripts/build.sh --har         # 仅 HAR：一次 assembleHar（不编 entry）
bash scripts/build.sh --hap         # 仅 HAP：assembleHap（需 HAR 已存在）
bash scripts/build.sh --c-lib --hap # 改了 cpp 的完整流程
bash scripts/build.sh --clean       # 清理两模块 build 产物后全量构建
bash scripts/build.sh --no-deps     # 跳过 ohpm install（已有 oh_modules 时加速）
```

| 参数 | 说明 |
|------|------|
| `--c-lib` | C 库重建：两次 assembleHar + 中间复制 .so 到 libs（**改了 cpp 时用**） |
| `--har` | 仅构建 HAR（一次 assembleHar，不编 entry） |
| `--hap` | 仅构建 HAP（需 HAR 已存在） |
| `--clean` | 清理 build 产物后全量构建 |
| `--no-deps` | 跳过 ohpm install |

- **产物**：`kv4cj_hybrid/build/.../kv4cj_hybrid.har`、`kv4cj_hybrid/libs/{abi}/libmmkv_core.so`、`entry/build/.../entry-default-unsigned.hap`
- **诊断**：失败时扫 `build_log.txt` 的 `error:`/`Error:`/`BUILD FAILED` 行（已 strip ANSI），生成 `logs/build/build_errors.txt`
- **退出码**：`0` 成功 / 非0 失败

**★ `--c-lib` 为什么要两次 assembleHar？**
`cjpm.toml` 的 `[ffi.c.mmkv_core] path="./libs/${ABI}/"` 决定 cjpm 编译 cangjie 时从 `libs/{abi}/libmmkv_core.so` 链接 C 库。一次 assembleHar 内 CMake 产出的 .so 落在 `intermediates/`，但 cjpm 链接发生在同一轮、可能读到旧 `libs/.so`。稳妥方案：**第一次 assembleHar** 让 CMake 产出新 .so → **copy_native_libs** 刷新 libs → **第二次 assembleHar** 让 cjpm 链接新 .so。这样 HAR 内 `libmmkv_core.so` + `libkv4cj.so` 都基于新 cpp。

**何时用 `--c-lib`**：上一轮修改触及 `kv4cj_hybrid/src/main/cpp/` 下任何 .cpp/.h/CMakeLists 时。没改 cpp 则用默认模式（一次 assembleHar）即可。

### 2.2 `deploy.sh` — 部署运行 + crash 当场诊断

```bash
bash scripts/deploy.sh [--hap PATH] [--wait SECONDS] [--no-uninstall]
```

| 参数 | 说明 |
|------|------|
| `--hap PATH` | 指定 HAP 路径（默认从 entry/build 查找） |
| `--wait SECONDS` | 测试最大等待秒数（默认 60） |
| `--no-uninstall` | 跳过卸载旧版（调试用；默认每次卸载重装） |

- **流程**：检查设备 → 清沙箱测试残留 → 部署 HAP → faultlog 快照 → 清空 hilog → 启动应用 → 监控（完成标记 / crash 签名 / faultlog 新增）→ crash 当场诊断 或 正常抓 hilog
- **退出码**：`0` 正常 / `2` crash（已生成 crash_report.md）/ `3` 部署失败

### 2.3 `analyze.sh` — 测试用例分析（四项，不碰 crash）

```bash
bash scripts/analyze.sh [--hilog PATH] [--archive]
```

| 参数 | 说明 |
|------|------|
| `--hilog PATH` | 指定 hilog（默认 `logs/deploy/hilog.txt`） |
| `--archive` | 归档到 `logs/analyze/archive/YYYYMMDD_HHMMSS/` |

**四项能力**：
1. **分类统计** — 仓颉/ArkTS/总计 PASS/FAIL
2. **失败用例明细** — 每个 `[FAIL]` 行
3. **按 section 通过率** — 按 `========== 标题 ==========` 划分，按 `[CJ]`/`[TS]` 分段（两套套件 section 同名，必须分段）
4. **回归对比** — 对比 `baseline.json` 的 `failed_cases` 集合，标"新增失败"/"恢复通过"

- **退出码**：`0` 全过 / `1` 有 FAIL

---

## 3. 日志目录与文件结构

```
logs/
├── build/                      # 步骤1 产物
│   ├── build_log.txt           #   完整构建日志
│   └── build_errors.txt        #   编译错误摘要（仅失败时）
├── deploy/                     # 步骤2 产物
│   ├── deploy_log.txt          #   部署运行过程日志
│   ├── hilog.txt               #   测试 hilog（含 [CJ]/[TS] 标记）★ analyze 的输入
│   ├── hilog_full.txt          #   全量 hilog（不限 tag，仅 crash 时）★ 崩溃定位
│   ├── pid.txt                 #   应用 PID
│   ├── faultlog_snapshot.txt   #   启动前 faultlog 基线文件名
│   ├── faultlog.txt            #   崩溃 faultlog（仅 crash 时）
│   └── crash_report.md         #   crash 诊断报告（仅 crash 时）
└── analyze/                    # 步骤3 产物
    ├── analyze_log.txt         #   分析过程日志
    ├── summary.md              #   测试报告（四项）★ 日常查看入口
    ├── summary.json            #   机器可读
    ├── baseline.json           #   上次基线（含 failed_cases）★ 勿删
    └── archive/YYYYMMDD_HHMMSS/  # 历史归档（--archive 时）
```

### 3.1 文件逐项说明

**`logs/build/`**

| 文件 | 生成时机 | 内容 | 用途 |
|------|---------|------|------|
| `build_log.txt` | 每次 build | hvigor/cjpm/CMake 完整输出 | 失败时查上下文 |
| `build_errors.txt` | 仅失败时 | 提取的 error 行（已 strip ANSI） | 编译错误定位入口 |

**`logs/deploy/`**

| 文件 | 生成时机 | 内容 | 用途 |
|------|---------|------|------|
| `deploy_log.txt` | 每次 deploy | 部署全过程日志 | 排查部署阶段问题 |
| `hilog.txt` | deploy 完成 | 按 `MMKV_TEST`+`KV4CJ` tag 过滤的 hilog | ★ analyze 输入；手动排查 |
| `hilog_full.txt` | 仅 crash 时 | 全量 hilog（不限 tag） | ★ 崩溃上下文定位 |
| `pid.txt` | 应用启动后 | 进程 PID | `hdc shell ps -p $(cat pid.txt)` |
| `faultlog_snapshot.txt` | 启动前 | 最新 faultlog 文件名 | 对比判定是否新增崩溃 |
| `faultlog.txt` | 仅 crash 时 | 设备下载的 faultlog 全文 | 完整崩溃栈+寄存器 |
| `crash_report.md` | 仅 crash 时 | Reason/LastFatalMessage/栈顶6帧 | ★ 崩溃定位首选 |

**`logs/analyze/`**

| 文件 | 生成时机 | 内容 | 用途 |
|------|---------|------|------|
| `analyze_log.txt` | 每次 analyze | 分析过程日志 | 确认四项都执行了 |
| `summary.md` | 每次 analyze | 人类可读报告（四项） | ★ 日常查看入口 |
| `summary.json` | 每次 analyze | 机器可读版 | CI 集成 |
| `baseline.json` | 每次 analyze | 本次基线（含 failed_cases） | ★ 下次回归对比；勿删 |
| `archive/*/` | 仅 `--archive` | summary+hilog 快照 | 历史回溯 |

---

## 4. 诊断输出解读

### 4.1 编译错误 — `logs/build/build_errors.txt`

```markdown
# 编译错误摘要（build 步当场生成）
- 时间: 2026-08-12 ...
- 错误行数: 4

## 错误明细
error: expected ';' ...        ← 仓颉/cjpm 或 CMake，带文件:行号
Error: failed to compile ...   ← hvigor/ArkTS
CMake Error at ...             ← CMake
...
```

- `error:` 前缀 = 仓颉编译器（cjpm）/ CMake，通常带 `文件:行号`
- `Error:` 前缀 = hvigor/ArkTS

### 4.2 crash 报告 — `logs/deploy/crash_report.md`

```markdown
# Crash 诊断报告
- Timestamp: 2026-08-12 ...    ← 崩溃时间
- Reason: Signal:SIGSEGV(...)  ← SIGSEGV 段错误 / SIGABRT 断言失败
- LastFatalMessage: ...        ← ★ 最关键：崩溃前的断言/错误消息

## 崩溃栈（顶部 6 帧）
#00 pc 00000000000bc0cf .../ld-musl-x86_64.so.1(raise+141)
...
```

- **先看 `LastFatalMessage`** — 断言失败会写出断言表达式，直接定位根因
- `SIGSEGV` = 空指针/非法内存；`SIGABRT` = 主动 abort（通常 assert 失败）
- 崩溃栈关注 `libmmkv_core.so` / `libohos_app_cangjie_kv4cj_hybrid.so` / `libohos_app_cangjie_entry.so` / 自家代码的帧
- 若 faultlog 为空但 hilog 含 Signal:6/SIGABRT，多为 C 库 assert 失败，查 `hilog_full.txt`

### 4.3 测试报告 — `logs/analyze/summary.md`

四节：分类统计 / 失败用例明细 / section 通过率 / 回归对比。

回归对比解读：
- `上次 PASS=N → 本次 PASS=N（无回归）` — 绿灯
- `⚠ 新增失败用例:` — 上次通过本次失败的（重点排查）
- `✓ 恢复通过用例:` — 上次失败本次通过的
- `无历史基线` — 首次运行，下次起有对比

---

## 5. 常见场景

```bash
# 只构建不部署
bash scripts/build.sh --har          # 仅 HAR
bash scripts/build.sh                # HAR + HAP

# 改了 cpp，重建 C 库
bash scripts/build.sh --c-lib --hap  # C 库重建 + HAP

# 改了测试用例（在 entry），只重建 HAP
bash scripts/build.sh --hap

# 已构建，只重跑测试
bash scripts/deploy.sh && bash scripts/analyze.sh
bash scripts/run-all.sh --no-build  # 等价

# 对比上次结果（连跑两次，第二次看 summary 第4节）
bash scripts/run-all.sh && bash scripts/run-all.sh

# 归档历史结果
bash scripts/analyze.sh --archive

# 分析任意 hilog 文件
bash scripts/analyze.sh --hilog /path/to/some.hilog.txt

# 校验产物完整性
bash scripts/verify.sh
```

---

## 6. 退出码约定

| 退出码 | 含义 | 典型场景 |
|--------|------|---------|
| `0` | 成功 / 全部测试通过 | run-all 全流程通过 |
| `1` | 测试有 FAIL | analyze 发现失败用例 |
| `2` | 检测到 crash | deploy 崩溃（已生成 crash_report.md） |
| `3` | 构建/部署失败 | build 编译失败 或 deploy 设备/安装失败 |

**快速失败**（run-all 串联）：build 失败→停不部署；deploy crash→停不 analyze；analyze FAIL→正常退出1。

---

## 7. FAQ

**Q1: 提示"无设备连接"**
`hdc list targets` 应列非 `[Empty]`。模拟器未启动 / `hdc kill && hdc start` / 真机开开发者模式+USB调试。

**Q2: 构建缓存导致旧代码生效**
`bash scripts/build.sh --clean`

**Q3: 改了 cpp 但 HAR 里还是旧 .so**
用 `bash scripts/build.sh --c-lib`（两次 assembleHar + 复制），不要用 `--har`。

**Q4: crash 报告 faultlog 为空**
设备 faultlog 落盘有 1~2s 延迟，deploy 已 `sleep 2` 但极端情况仍空。查 `hilog_full.txt`，或手动补：
```bash
hdc shell "ls -t /data/log/faultlog/faultlogger/" | head -1
hdc file recv /data/log/faultlog/faultlogger/<文件名> logs/deploy/faultlog.txt
```

**Q5: 改了 DevEco 路径**
编辑 `scripts/lib/env.sh` 的 `DEVECO_HOME_WIN`，其余自动派生。

**Q6: analyze 报"无历史基线"**
首次正常现象，本次写入 `baseline.json`，下次起有对比。

**Q7: 区分测试用例标记**
重构后仅 ArkTS 套件，标记统一为 `[TS][PASS]`/`[TS][FAIL]`。原 `[CJ]` 仓颉标记已随套件移除。

**Q8: 改了测试用例要重建 HAR 吗？**
不用。测试在 entry 自身（`entry/src/main/ets/pages/MMKV.test.ets`），`bash scripts/build.sh --hap` 只重建 HAP 即可。只有改了 `kv4cj_hybrid/src/main/` 才需重建 HAR。

---

## 8. 脚本架构（AI 维护必读）

```
scripts/
├── lib/                  # 共享函数库（消除三步间重复逻辑）
│   ├── env.sh            #   环境/路径变量 + init_log_dirs + ensure_* + copy_native_libs
│   ├── log.sh            #   now/log/die/tee_to/hdc_cmd
│   ├── device.sh         #   check_device/deploy_hap/start_app/clean_sandbox
│   ├── hilog.sh          #   clear/snapshot/capture_*/wait_completion
│   ├── faultlog.sh       #   snapshot/save/read/new_exists/download_new
│   ├── build_diag.sh     #   collect_compile_errors/generate_build_errors_report
│   ├── crash.sh          #   detect_crash_signature/parse_faultlog/generate_crash_report/run_crash_diagnosis
│   └── test_analyze.sh   #   count_results/collect_failed_cases/collect_section_stats/regression_compare/save_baseline/generate_summary
├── build.sh              # 步骤1: source lib/{env,log,build_diag}
├── deploy.sh            # 步骤2: source lib/{env,log,device,hilog,faultlog,crash}
├── analyze.sh           # 步骤3: source lib/{env,log,test_analyze}
├── run-all.sh           # 编排: 调用三步，快速失败
└── verify.sh            # 独立产物校验（不参与三步流程）
```

**职责正交**：三个领域诊断库各管一类错误——
`build_diag.sh`(编译错误) / `crash.sh`(运行时 crash) / `test_analyze.sh`(测试用例)。
改某类诊断逻辑只需动对应 lib，步骤脚本自动继承。

---

## 9. AI 维护契约（改脚本前必读）

### 10.1 全局变量约定

`lib/env.sh` 定义的变量是**全局只读约定**，所有 lib 和步骤脚本都依赖：

| 变量 | 含义 |
|------|------|
| `PROJECT_ROOT` / `ENTRY_DIR` / `HYBRID_DIR` | 项目/entry/kv4cj_hybrid 路径 |
| `LOGS_BUILD_DIR` / `LOGS_DEPLOY_DIR` / `LOGS_ANALYZE_DIR` | 三步日志目录 |
| `BUILD_LOG` / `DEPLOY_LOG` / `HILOG_FILE` / `HILOG_FULL_FILE` / `FAULTLOG_FILE` / `CRASH_REPORT` / `SUMMARY_MD` / `SUMMARY_JSON` / `BASELINE_JSON` | 各产物文件路径 |
| `HAR_PATH` / `HAP_PATH` | 构建产物路径 |
| `HYBRID_INTERMEDIATES_LIBS` / `HYBRID_LIBS_DIR` / `ABIS` / `NATIVE_LIB_NAME` | C 库复制相关 |
| `BUNDLE_NAME` / `ABILITY_NAME` / `TAG_FILTER` | 应用标识（com.example.kv4cj / EntryAbility / MMKV_TEST,KV4CJ） |
| `CJ_MARKER` / `ARTS_MARKER` / `COMPLETION_MARKER` / `CRASH_SIG` | hilog 检测标记（`CJ_MARKER` 重构后留空，仅保留兼容） |
| `FAULTLOG_REMOTE` | 设备 faultlog 远程目录 |
| `SANDBOX_TEST_DIRS` | 应用沙箱测试残留目录（clean_sandbox 用） |
| `HVIGOR_OPTS` | hvigor 公共参数数组 |

**新增产物文件**：在 `env.sh` 加路径变量（值基于 `LOGS_*_DIR`），不要在步骤脚本里硬编码路径。

### 10.2 日志写入契约

- 各步脚本开头必须设 `CURRENT_LOG="$对应_LOG"`，之后用 `log "..."` / `die "..."` 自动写终端+文件
- **禁用裸 `tee -a "$LOG"`**：统一用 `log` 函数，或管道用 `tee_to "$LOG"`
- 步骤脚本的进度信息用 `log`；hvigor 原始输出用 `| tee -a "$BUILD_LOG"`（build.sh 里 hvigor 输出是直接 `tee -a`，不经过 log）

### 10.3 `set -e` 陷阱（★ 重点）

步骤脚本顶部都有 `set -euo pipefail`。**`grep`/`comm`/`awk` 无匹配时返回退出码 1，会触发 `set -e` 让脚本意外退出**。处理方式：

- 计数用 `count_match()`（`grep -c ... || true`，已在 test_analyze.sh 定义）
- 集合对比用 `comm` 时，整个函数用 `set +e` ... `set -e` 包裹（见 `regression_compare`、`collect_section_stats`）
- `grep -q` 做条件判断时，用 `if grep -q ...; then`（if 不受 set -e 影响），但**不要**写 `grep -q ... && action`
- `[ -n "$x" ] && echo ...` 当 `$x` 为空时 `[ ]` 返回 1，也会 exit；改用 `if [ -n "$x" ]; then echo ...; fi`

**AI 改脚本时若新增 grep/comm 调用，务必验证无匹配场景不会中断脚本。**

### 10.4 跨脚本数据传递

deploy 和 analyze 是独立进程，不共享变量。**数据通过文件传递**：

| 传递内容 | 文件 | 生产者 | 消费者 |
|---------|------|--------|--------|
| 测试 hilog | `logs/deploy/hilog.txt` | deploy | analyze（`--hilog` 默认读它） |
| faultlog 基线 | `logs/deploy/faultlog_snapshot.txt` | deploy | analyze（若要对比 faultlog） |
| 回归基线 | `logs/analyze/baseline.json` | analyze（每次写） | analyze（下次读） |

analyze 默认读 `logs/deploy/hilog.txt`，所以**先跑 deploy 再跑 analyze**。若 hilog 不存在，analyze 会 `die`。

### 10.5 hilog 格式约定（AI 解析时参考）

测试 hilog 每行格式（已按 tag 过滤）：
```
08-12 17:29:39.104  29425 29425 I A00000/MMKV_TEST: [TS][PASS] test_mmkvMode_constants.SINGLE_PROCESS=1
```
- 字段：`时间 PID TID 级别 DOMAIN/TAG: 消息`
- section 标题：`========== 标题 ==========`
- 完成标记：`ArkTS测试套件执行完毕`（重构后唯一标记，原仓颉标记 `测试套件执行完毕` 已移除）
- 崩溃签名：`Signal:11` / `SIGSEGV` / `Signal:6` / `SIGABRT`

### 10.6 lib 函数调用契约

| lib 函数 | 副作用 / 全局输出 |
|---------|------------------|
| `copy_native_libs` | 遍历 ABIS，cp intermediates/{abi}/libmmkv_core.so → libs/{abi}/；返回 0/1 |
| `clean_sandbox` | 清理应用沙箱测试残留目录 |
| `wait_completion <max> <interval>` | 设全局 `ARTS_DONE`（`CJ_DONE` 保留恒 true 兼容旧调用方）；返回 0=正常/1=crash/2=超时 |
| `run_crash_diagnosis <hilog_file>` | 设全局 `CRASH_REASON/MSG/STACK`；写 `faultlog.txt`+`crash_report.md`+`hilog_full.txt`；返回 2 |
| `count_results <file>` | 设全局 `PASS_COUNT/FAIL_COUNT/TS_PASS/TS_FAIL` |
| `collect_failed_cases <file>` | 设全局 `FAILED_CASES`（原文）/`FAILED_CASE_NAMES`（纯用例名） |
| `collect_section_stats <file>` | 设全局 `SECTION_STATS`（每行 `套件\|标题\|PASS\|FAIL`，套件列恒为 TS） |
| `regression_compare` | 设全局 `REGRESSION`/`NEW_FAILURES`/`RECOVERED`；读 `baseline.json` |
| `save_baseline` | 写 `baseline.json`（含 `failed_cases` 数组，用 python 序列化） |
| `generate_summary` | 写 `summary.md`+`summary.json`；依赖上述所有全局变量已设好 |

**调用顺序**（analyze.sh 已实现）：`count_results` → `collect_failed_cases` → `collect_section_stats` → `regression_compare` → `save_baseline` → `generate_summary`。乱序会导致 `generate_summary` 拿不到数据。

**build.sh 调用顺序**（`--c-lib` 模式）：`run_assemble_har(#1)` → `copy_native_libs` → `run_assemble_har(#2)` → `ensure_har_dependency` → `assembleHap`。

---

## 10. AI 决策树（"我要做 X 该改哪里"）

| 我要做 | 改哪个文件 | 注意 |
|--------|-----------|------|
| 改 DevEco 路径 | `lib/env.sh` 的 `DEVECO_HOME_WIN` | 其余路径自动派生 |
| 改 C 库复制目标/ABI | `lib/env.sh` 的 `HYBRID_LIBS_DIR`/`ABIS`/`NATIVE_LIB_NAME` + `copy_native_libs` | 与 build-profile.json5 abiFilters 一致 |
| 加 build 参数 | `build.sh` 参数解析 + Phase 调用 | 退出码 0/非0 约定 |
| 改部署流程（卸装/安装/启动） | `lib/device.sh` | deploy.sh 自动继承 |
| 改沙箱清理目录 | `lib/env.sh` 的 `SANDBOX_TEST_DIRS` + `lib/device.sh` clean_sandbox | 清理测试残留数据 |
| 改监控逻辑（完成/crash 判定） | `lib/hilog.sh` 的 `wait_completion` | 返回码 0/1/2 契约；勿用进程退出判定 |
| 改 faultlog 下载 | `lib/faultlog.sh` | 落盘延迟 sleep 2 |
| 改编译错误提取规则 | `lib/build_diag.sh` 的 `collect_compile_errors` | 先 strip ANSI |
| 改 crash 报告格式 | `lib/crash.sh` 的 `generate_crash_report` | 全局变量 CRASH_REASON/MSG/STACK |
| 改测试统计/报告 | `lib/test_analyze.sh` | 注意 10.3 的 set -e 陷阱 |
| 加新的日志产物 | `lib/env.sh` 加路径 + 对应步骤脚本写入 | 用 log() 写入 |
| 改三步串联顺序 | `run-all.sh` | 快速失败：前步非0则停 |
| 加新套件标记（如 [RS]） | `lib/env.sh` 加 `*_MARKER` + `lib/test_analyze.sh` 统计 + 测试源码输出标记 | 三处同步 |

**改完务必验证**：`bash scripts/run-all.sh` 跑通，各单步独立可跑，`bash scripts/verify.sh` 全过。

---

## 11. 文件生命周期总表

✅ 必生成 / ⚠️ 仅特定条件 / ❌ 不生成

| 文件 | build 成功 | build 失败 | deploy 正常 | deploy crash | analyze |
|------|-----------|-----------|-------------|--------------|---------|
| `build/build_log.txt` | ✅ | ✅ | — | — | — |
| `build/build_errors.txt` | ❌ | ⚠️ 编译错误时 | — | — | — |
| `deploy/deploy_log.txt` | — | — | ✅ | ✅ | — |
| `deploy/hilog.txt` | — | — | ✅ | ✅ | — |
| `deploy/hilog_full.txt` | — | — | ❌ | ✅ | — |
| `deploy/pid.txt` | — | — | ✅ | ⚠️ 可能 | — |
| `deploy/faultlog_snapshot.txt` | — | — | ✅ | ✅ | — |
| `deploy/faultlog.txt` | — | — | ❌ | ⚠️ 落盘延迟可能空 | — |
| `deploy/crash_report.md` | — | — | ❌ | ✅ | — |
| `analyze/analyze_log.txt` | — | — | — | — | ✅ |
| `analyze/summary.md` | — | — | — | — | ✅ |
| `analyze/summary.json` | — | — | — | — | ✅ |
| `analyze/baseline.json` | — | — | — | — | ✅ |
| `analyze/archive/*/` | — | — | — | — | ⚠️ 仅 `--archive` |

**清理**：
- 重跑无需手动清理（各步覆盖同名文件）
- `baseline.json` 勿删（否则回归对比显示"无基线"）
- 全量重置：`rm -rf logs/build logs/deploy logs/analyze`
