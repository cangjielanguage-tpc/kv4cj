<div align="center">

<h1>kv4cj_hybrid</h1>

</div>

<p align="center">
<img alt="" src="https://img.shields.io/badge/release-v1.0.0-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/build-pass-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjc-v1.0.0-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjcov-None-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/project-open-brightgreen" style="display: inline-block;" />
</p>

---

## 简介

MMKV 是一个基于 mmap 的高性能 key-value 存储库，旨在解决 SharedPreferences 存储性能和容量受限的问题。本项目采用 **ArkTS → Cangjie → C/C++** 三层封装：Cangjie 层承载引用计数、生命周期管理、过期、加密等主逻辑，对外仅暴露类型安全的 ArkTS API。

- **更优的 C/C++ 跨语言互操作**：Cangjie 原生提供与 C 的 FFI 互操作（`foreign func`、`CPointer`、`CString` 等一等公民类型），能直接、安全地操作 C ABI 指针与内存，而无需 ArkTS 侧借助 NAPI 胶水层手动管理句柄与内存生命周期。桥接层通过 `@Interop` 的 `JSModule` 与 ArkTS 运行时对接，边界清晰、类型转换集中可控，避免了跨语言指针裸露和悬垂引用风险。

- **更好的运行时性能**：Cangjie 编译为原生机器码（而非 ArkTS 的解释/VM 路径），引用计数查表、编解码、过期判定等热路径在原生层执行，省去 ArkTS↔C 反复跨界调用的开销。ArkTS 侧只承担薄薄的对外门面，主逻辑下沉到原生层，读写路径更短、更确定。

## 特性

- **高性能**：底层基于 mmap，写入直达内存、由操作系统异步回写磁盘；读取零拷贝、零反序列化
- **类型安全**：完整覆盖 Bool / Int32 / UInt32 / Int64 / UInt64 / Float / Double / String / Bytes 九种值类型，编译期类型检查
- **进程级生命周期**：Cangjie 层管理引用计数，同一 mmapId 多次获取返回同一实例，最后一个 `close` 才真正释放
- **加密支持**：AES-128/AES-256 加密，支持运行时 `rekey` 切换密钥、`checkResetCryptKey` 跨进程密钥同步
- **过期机制**：每个 key 可单独设置过期秒数，自动淘汰；懒加载，过期读取返回默认值
- **多进程安全**：基于文件锁的多进程共享，支持跨进程读写同一存储
- **备份恢复**：单实例或全量备份 / 恢复，便于数据迁移
- **零裸指针暴露**：ArkTS 侧永远不接触 C/Cangjie 的指针、句柄、C 字符串

## 快速开始

### 1. 添加依赖

在应用模块的 `oh-package.json5` 中声明对 HAR 的依赖：

```json5
{
  "dependencies": {
    "kv4cj_hybrid": "file:../path/to/kv4cj_hybrid/build/default/outputs/default/kv4cj_hybrid.har",
  }
}
```

### 2. 构建 HAR

本项目用 `hvigor` 构建。如需从源码产出 HAR：

```bash
# 默认：构建 HAR + HAP（适合未改 C 库的场景）
bash scripts/build.sh

# 若修改了 kv4cj_hybrid/src/main/cpp 下的 C++ 代码，重建 C 库：
bash scripts/build.sh --c-lib

# 仅构建 arm64-v8a ABI 的 HAR（真机发布用，跳过 x86_64 减小体积）：
bash scripts/build-har-arm.sh
```

> **ARM-only 构建**会临时改写 `kv4cj_hybrid/build-profile.json5` 的 `abiFilters` 只留 `arm64-v8a`，并清理 x86_64 的编译/链接缓存，构建后无论成败自动还原配置文件。若之后要恢复全 ABI（含 x86_64，模拟器调试用），重新跑 `bash scripts/build.sh --c-lib` 即可重建 x86_64 的 `.so`。

产物：

- HAR：`kv4cj_hybrid/build/default/outputs/default/kv4cj_hybrid.har`
- C 库：`kv4cj_hybrid/libs/{abi}/libmmkv_core.so`

### 3. 使用

```typescript
import { MMKV, LogLevel } from 'kv4cj_hybrid'
import { hilog } from '@kit.PerformanceAnalysisKit'

const DOMAIN = 0x0000

function quickStartDemo(): void {
  // 1. 全局初始化（应用启动时调用一次）
  MMKV.initialize('/data/storage/el2/base/files/mmkv', LogLevel.Info)

  // 2. 获取默认实例
  let kv = MMKV.defaultInstance()

  // 3. 存储数据
  kv.setString('name', '张三')
  kv.setInt32('age', 25)
  kv.setBool('verified', true)

  // 4. 读取数据
  let name = kv.getString('name')               // "张三"
  let age = kv.getInt32('age')                   // 25
  let verified = kv.getBool('verified')          // true
  let missing = kv.getString('missing', '默认值') // "默认值"（key 不存在）

  // 5. 查询
  if (kv.containsKey('name')) {
    hilog.info(DOMAIN, 'MMKV', 'name 存在')
  }
  hilog.info(DOMAIN, 'MMKV', `共 ${kv.count()} 个 key`)

  // 6. 关闭实例
  kv.close()

  // 7. 全局退出（应用退出时调用）
  MMKV.onExit()
}
```

> **生命周期契约**：`MMKV.onExit()` 会真正释放所有 C 层全局资源。调用后不可再 `initialize` 或获取实例（否则抛 `Error`），需重启进程才能恢复 MMKV 能力。

## API 概览

ArkTS 层仅导出一个 `MMKV` 类及若干常量类型：

```typescript
import {
  MMKV,            // 主类
  MMKVOptions,     // 实例配置接口
  MMKVMode,        // 多进程/只读模式
  LogLevel,        // 日志级别
  SyncFlag,        // 同步标志
  RecoveryStrategy // 文件损坏恢复策略
} from 'kv4cj_hybrid'
```

| 分类 | 方法 |
|------|------|
| **全局函数** | `initialize` / `onExit` / `version` / `defaultInstance` / `instanceWithId` / `backupOne` / `restoreOne` / `backupAll` / `restoreAll` / `isFileValid` / `checkExist` / `removeStorage` / `nameSpace` |
| **基本信息** | `mmapId` / `close` / `isMultiProcess` / `isReadOnly` |
| **写入** | `setBool` / `setInt32` / `setUInt32` / `setInt64` / `setUInt64` / `setFloat` / `setDouble` / `setString` / `setBytes`（均支持 `expireSeconds`） |
| **读取** | `getBool` / `getInt32` / `getUInt32` / `getInt64` / `getUInt64` / `getFloat` / `getDouble` / `getString` / `getBytes`（均支持 `defaultValue`） |
| **查询** | `containsKey` / `count` / `totalSize` / `actualSize` / `valueSize` |
| **删除** | `removeKey` / `removeKeys` / `clearAll` |
| **遍历** | `allKeys` |
| **生命周期** | `sync` / `trim` / `clearMemoryCache` |
| **锁** | `synchronized`（原子多操作） |
| **加密** | `cryptKey` / `rekey` / `checkResetCryptKey` |
| **运行时配置** | `enableAutoKeyExpire` / `disableAutoKeyExpire` / `enableCompareBeforeSet` / `disableCompareBeforeSet` / `importFrom` |

完整签名、参数、返回值与示例见 **[ArkTS API 参考手册](kv4cj_hybrid/docs/arkts_api_reference_cn.md)**。

## 文档

| 文档 | 内容 | 受众 |
|------|------|------|
| [ArkTS API 参考手册](kv4cj_hybrid/docs/arkts_api_reference_cn.md) | 完整 API 签名、类型、使用示例、线程安全说明 | 应用开发者 |
| [C API 参考手册](kv4cj_hybrid/docs/c_api_reference_cn.md) | 底层 C 接口规范 | 库维护者 / 二次开发 |
| [内部设计说明](kv4cj_hybrid/docs/internal_design_cn.md) | 安全不变量、生命周期约束、跨层契约 | 库维护者 |

## 项目结构

```
kv4cj/
├── kv4cj_hybrid/                 # HAR 库模块（对外产物）
│   ├── src/main/
│   │   ├── ets/MMKV.ets          # ArkTS 导出层（唯一对外 API）
│   │   ├── cangjie/              # 仓颉桥接层 + OOP 封装（内部）
│   │   └── cpp/                  # C 接口层 + 上游 MMKV C++ 源码
│   ├── docs/                     # API 参考 + 内部设计文档
│   ├── libs/{abi}/               # 编译产出的 .so（供 cjpm ffi 链接）
│   └── Index.ets                 # 模块导出入口
├── entry/                        # 测试 / 示例 HAP（含 ArkTS 测试套件）
│   └── src/main/ets/pages/
│       ├── Index.ets            # 测试入口页
│       ├── ArktsTest.ets         # ArkTS 测试 UI + 驱动
│       └── MMKV.test.ets         # 75 个测试用例
├── scripts/                      # 构建 / 部署 / 压测脚本
│   ├── build.sh                  # 构建 HAR+HAP（全 ABI）
│   ├── build-har-arm.sh           # 构建 ARM-only HAR（arm64-v8a）
│   ├── deploy.sh                 # 部署运行 + crash 诊断
│   ├── stress.sh                 # 压测（每轮卸载重装）
│   ├── stress_reboot.sh          # 压测（每轮重启进程，不重装）
│   └── lib/                      # 脚本公共库
└── build-profile.json5           # hvigor 构建配置
```

## 测试

项目内置 ArkTS 测试套件（75 个用例，覆盖全部 API + 边界 + 加密 + 过期 + 多进程路径），通过 `entry` 模块的测试 UI 页驱动。

```bash
# 部署到设备并运行一轮测试
bash scripts/deploy.sh --test ts

# 压测 10 轮（每轮重启进程，间隔 30s）
bash scripts/stress_reboot.sh 10 30

# 一键构建 + 部署 + 运行 + 诊断
bash scripts/run-all.sh
```

测试套件末尾会真调 `MMKV.onExit()` 释放 C 层，跑完进程即不可再用 MMKV——故压测采用每轮重启进程模式。详见 [内部设计说明 §onExit](kv4cj_hybrid/docs/internal_design_cn.md)。


## 开源协议

本项目基于 **[BSD 3-Clause License](https://opensource.org/license/bsd-3-clause)** 开源。

底层 [Tencent MMKV](https://github.com/Tencent/MMKV) 同样采用 BSD 3-Clause 协议，本项目沿用同一协议，保持与上游一致。
