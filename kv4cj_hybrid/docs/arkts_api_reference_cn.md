# MMKV ArkTS API 参考手册

**版本**: 1.0.0 | **底层**: MMKV C API v2.4.0 | **协议**: BSD 3-Clause | **作者**: Piao GuanYu, 2026

> **定位**：kv4cj_hybrid 对外**仅提供 ArkTS 接口**。Cangjie 层是内部实现封装（承载引用计数/生命周期/过期/加密等主逻辑），不对开发者暴露。本手册只描述 ArkTS 公共 API。

---

## 目录

| 章节 | 内容 |
|------|------|
| 1. [概述](#1-概述) | 背景、架构、设计理念 |
| 2. [快速开始](#2-快速开始) | 5 分钟上手指南 |
| 3. [类型参考](#3-类型参考) | 常量、配置接口、错误处理 |
| 4. [全局函数](#4-全局函数) | 初始化、工厂、备份恢复、文件工具 |
| 5. [MMKV 类 — 基本信息](#5-mmkv-类--基本信息) | mmapId、close、isMultiProcess、isReadOnly |
| 6. [MMKV 类 — 写入](#6-mmkv-类--写入) | setBool / setInt32 / setString / setBytes 等 |
| 7. [MMKV 类 — 读取](#7-mmkv-类--读取) | getBool / getInt32 / getString / getBytes 等 |
| 8. [MMKV 类 — 查询](#8-mmkv-类--查询) | containsKey、count、totalSize 等 |
| 9. [MMKV 类 — 删除](#9-mmkv-类--删除) | removeKey、removeKeys、clearAll |
| 10. [MMKV 类 — 遍历](#10-mmkv-类--遍历) | allKeys |
| 11. [MMKV 类 — 生命周期](#11-mmkv-类--生命周期) | sync、trim、clearMemoryCache |
| 12. [MMKV 类 — 锁](#12-mmkv-类--锁) | synchronized |
| 13. [MMKV 类 — 加密](#13-mmkv-类--加密) | cryptKey、rekey、checkResetCryptKey |
| 14. [MMKV 类 — 运行时配置](#14-mmkv-类--运行时配置) | 过期控制、写入优化、导入 |
| 15. [完整使用示例](#15-完整使用示例) | 典型场景代码示例 |
| 16. [线程安全说明](#16-线程安全说明) | 并发使用注意事项 |

---

## 1. 概述

### 1.1 什么是 kv4cj_hybrid ArkTS API

`kv4cj_hybrid` 的 ArkTS API 是基于 [MMKV](https://github.com/Tencent/MMKV) 的**鸿蒙原生 ArkTS 绑定**。它通过仓颉-ArkTS 跨语言互操作（`@Interop` 宏）封装 MMKV 底层能力，为 ArkTS 开发者提供**类型安全、符合 ArkTS 编码习惯**的 key-value 持久化存储接口。

### 1.2 设计理念

| 原则 | 说明 |
|------|------|
| **ArkTS 原生风格** | API 命名、类型、参数模式遵循 ArkTS/TypeScript 习惯（camelCase、可选参数、`Uint8Array`） |
| **零裸指针暴露** | 绝不向 ArkTS 暴露 C/Cangjie 侧的指针、句柄、C 字符串等底层类型 |
| **默认安全** | 合理默认值覆盖大多数场景，必传参数最少化 |
| **完整覆盖** | 覆盖底层 MMKV 全部功能，无遗漏 |
| **渐进式复杂度** | 常用功能简洁直观（`kv.setString("name", "张三")`），高级功能按需深入 |

### 1.3 架构层次

```
┌──────────────────────────────────────┐
│   ArkTS 应用代码                      │
│   kv.setString("name", "张三")        │  ← 你在这里（唯一对外接口）
├──────────────────────────────────────┤
│   MMKV 类 (MMKV.ets)                 │  ← ArkTS 导出层（对外 API）
├──────────────────────────────────────┤  ┈┈ 以下为内部实现，不对开发者暴露
│   @Interop 桥接层（Cangjie）          │  ← JSModule 桥接，类型转换
├──────────────────────────────────────┤
│   MMKV 类 (mmkv.cj)                  │  ← Cangjie OOP API（内部）
├──────────────────────────────────────┤
│   FFI 接口 (ffi_interface.cj)         │  ← Cangjie-C 互操作声明
├──────────────────────────────────────┤
│   MMKV C 动态库 (libmmkv_core.so)     │  ← C 实现
└──────────────────────────────────────┘
```

> Cangjie 层（`libkv4cj.so`）是 kv4cj_hybrid 的内部封装，承载主逻辑，但包内无 public 符号，开发者无法 `import kv4cj.*`。仅 ArkTS 层对外暴露。

### 1.4 模块导入

```typescript
// 导入 MMKV 类和常量
import { MMKV, MMKVOptions, MMKVMode, LogLevel, SyncFlag, RecoveryStrategy }
  from 'kv4cj_hybrid'
```

> **依赖**: 确保 entry 模块的 `oh-package.json5` 中已添加 `"kv4cj_hybrid": "file:../kv4cj_hybrid"`。

> **日志输出**: 本文档示例使用 HarmonyOS `@kit.PerformanceAnalysisKit` 的 `hilog`。
> ```typescript
> import { hilog } from '@kit.PerformanceAnalysisKit'
> const DOMAIN = 0x0000
> hilog.info(DOMAIN, 'MMKV', '日志消息')
> ```

---

## 2. 快速开始

```typescript
import { MMKV, LogLevel } from 'kv4cj_hybrid'
import { hilog } from '@kit.PerformanceAnalysisKit'

function quickStartDemo(): void {
  const DOMAIN = 0x0000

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

---

## 3. 类型参考

### 3.1 LogLevel — 日志级别

```typescript
const LogLevel = {
  Debug:   0,  // 调试日志（最详细）
  Info:    1,  // 信息日志（默认）
  Warning: 2,  // 警告日志
  Error:   3,  // 错误日志
  None:    4   // 关闭所有日志
} as const
```

| 常量 | 值 | 适用场景 |
|------|-----|---------|
| `LogLevel.Debug` | 0 | 开发调试阶段 |
| `LogLevel.Info` | 1 | 生产环境常规运行（**默认**） |
| `LogLevel.Warning` | 2 | 仅关注潜在问题 |
| `LogLevel.Error` | 3 | 仅记录错误 |
| `LogLevel.None` | 4 | 完全静默 |

---

### 3.2 SyncFlag — 同步标志

```typescript
const SyncFlag = {
  Async: 0,  // 异步写入（由操作系统调度刷盘）
  Sync:  1   // 同步写入（立即刷新到磁盘）
} as const
```

> **说明**: MMKV 使用 `mmap` 内存映射，操作系统会自动回写数据到磁盘。大多数情况下使用 `Async`（默认）即可，无需手动同步。仅在关键数据写入后需要立即保证持久化时才使用 `Sync`。

---

### 3.3 RecoveryStrategy — 文件恢复策略

```typescript
const RecoveryStrategy = {
  Discard: 0,  // 文件损坏时丢弃数据
  Recover: 1   // 文件损坏时尝试恢复
} as const
```

---

### 3.4 MMKVMode — 实例模式常量

```typescript
const MMKVMode = {
  SINGLE_PROCESS: 1,   // 单进程模式（默认）
  MULTI_PROCESS:  2,   // 多进程模式
  READ_ONLY:      32   // 只读模式
} as const
```

使用示例：
```typescript
let options: MMKVOptions = { mode: MMKVMode.MULTI_PROCESS }
```

---

### 3.5 MMKVOptions — 实例配置接口

```typescript
interface MMKVOptions {
  mode?: number                    // 实例模式，默认 MMKVMode.SINGLE_PROCESS
  cryptKey?: Uint8Array | null     // AES 加密密钥；null/undefined 表示不加密
  aes256?: boolean                 // false = AES-128（16字节密钥），true = AES-256（32字节密钥）
  rootPath?: string | null         // 自定义文件存储路径；null/undefined 使用全局默认路径
  expectedCapacity?: number        // 初始文件容量（字节），用于减少文件扩容次数
  enableKeyExpire?: boolean | null // null = 不设置，true = 启用，false = 关闭
  expiredInSeconds?: number        // 全局默认过期时间（秒）；0 表示永不过期
  enableCompareBeforeSet?: boolean // 写入前先比较新旧值，相同则跳过写入
  recoverStrategy?: number | null  // 文件损坏时处理策略；null 使用默认行为
  itemSizeLimit?: number           // 单个 KV 对最大字节数；0 表示不限制
}
```

| 字段 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `mode` | `number` | `1` | 实例模式，取 `MMKVMode` 常量值 |
| `cryptKey` | `Uint8Array \| null` | `null` | AES 加密密钥 |
| `aes256` | `boolean` | `false` | 加密算法选择 |
| `rootPath` | `string \| null` | `null` | 自定义存储根目录 |
| `expectedCapacity` | `number` | `0` | 初始文件容量 |
| `enableKeyExpire` | `boolean \| null` | `null` | 全局 key 过期开关 |
| `expiredInSeconds` | `number` | `0` | 全局默认过期时间（秒） |
| `enableCompareBeforeSet` | `boolean` | `false` | 写入前比较开关 |
| `recoverStrategy` | `number \| null` | `null` | 文件损坏恢复策略 |
| `itemSizeLimit` | `number` | `0` | 单条数据大小上限（字节） |

---

### 3.6 错误处理

MMKV ArkTS API 在以下情况会抛出 `Error`：

| 场景 | 错误信息 |
|------|---------|
| 创建实例失败 | `"MMKV: 无法创建实例 mmap_id=\"xxx\""` |
| 加密密钥含 `0x00` 字节 | `rekey` 返回 `false`；`checkResetCryptKey` 抛 `"MMKV: checkResetCryptKey 密钥不得包含 0x00 字节"`；工厂 `MMKVOptions.cryptKey` 抛 `"MMKV: cryptKey 选项密钥不得包含 0x00 字节"` |
| 实例已关闭后调用 | 写入返回 `false`；读取返回默认值（不抛异常） |
| key 为空字符串 | 写入返回 `false`；读取返回默认值（不抛异常） |

```typescript
try {
  let kv = MMKV.instanceWithId('my_data', options)
} catch (err) {
  hilog.error(0x0000, 'MMKV', `创建实例失败: ${err.message}`)
}
```

---

## 4. 全局函数

所有全局函数通过 `MMKV` 对象直接调用（无需实例）。

### 4.1 `version()`

```typescript
function version(): string
```

获取 MMKV 底层库版本号。

- **返回值**: 版本字符串，如 `"v2.4.0"`
- **示例**: `let v = MMKV.version()  // "v2.4.0"`

---

### 4.2 `initialize()`

```typescript
function initialize(rootDir: string, logLevel?: number): string
```

全局初始化 MMKV，**必须在所有其他 MMKV 操作之前调用**。

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `rootDir` | `string` | —（必传） | 数据文件存储根目录，必须是绝对路径 |
| `logLevel` | `number` | `LogLevel.Info` | 日志级别 |

- **返回值**: 规范化后的根目录路径
- **重要**: 多次调用是安全的，后续调用会被忽略

---

### 4.3 `onExit()`

```typescript
function onExit(): void
```

应用退出时调用，真正释放所有全局资源（关闭所有实例、释放内存、解除 mmap 映射）。

> 调用后不可再 `initialize` 或获取实例，否则抛 `Error`；需重启进程才能恢复 MMKV 能力。

---

### 4.4 工厂方法

```typescript
function defaultInstance(options?: MMKVOptions): MMKV
function instanceWithId(mmapId: string, options?: MMKVOptions): MMKV
```

获取或创建 MMKV 实例。

| 方法 | 说明 |
|------|------|
| `defaultInstance()` | 获取全局默认实例（使用默认配置） |
| `defaultInstance(options)` | 获取全局默认实例（使用指定配置） |
| `instanceWithId(mmapId)` | 根据 ID 获取或创建实例（使用默认配置） |
| `instanceWithId(mmapId, options)` | 根据 ID 获取或创建实例（使用指定配置） |

- **`mmapId`**: 实例唯一标识，如 `"com.example.app.config"`。同一 `mmapId` 重复调用返回同一实例（引用计数管理）
- **`options`**: 创建选项，仅在首次创建时生效
- **返回值**: 就绪的 `MMKV` 实例
- **异常**: 创建失败时抛出 `Error`

**示例**:
```typescript
// 默认实例
let kv = MMKV.defaultInstance()

// 多进程加密实例
let opt: MMKVOptions = {
  mode: MMKVMode.MULTI_PROCESS,
  cryptKey: new Uint8Array([0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15])
}
let kv2 = MMKV.instanceWithId('shared_data', opt)

kv.close()
kv2.close()
```

---

### 4.5 备份与恢复

```typescript
function backupOne(mmapId: string, dstDir: string, rootPath?: string): boolean
function restoreOne(mmapId: string, srcDir: string, rootPath?: string): boolean
function backupAll(dstDir: string): number
function restoreAll(srcDir: string): number
```

| 方法 | 说明 |
|------|------|
| `backupOne(mmapId, dstDir, rootPath?)` | 备份指定实例到目标目录 |
| `restoreOne(mmapId, srcDir, rootPath?)` | 从备份目录恢复指定实例 |
| `backupAll(dstDir)` | 备份所有实例，返回成功备份数量 |
| `restoreAll(srcDir)` | 恢复所有实例，返回成功恢复数量 |

- **`rootPath`**: 实例所在根目录，省略表示使用全局根目录
- **返回值**: 单个操作返回成功/失败，批量操作返回成功数量

**示例**:
```typescript
// 备份单个实例
let ok = MMKV.backupOne('my_app_config', '/data/storage/backup/mmkv')
if (ok) {
  hilog.info(0x0000, 'MMKV', '备份成功')
}

// 恢复所有
let count = MMKV.restoreAll('/data/storage/backup/mmkv')
hilog.info(0x0000, 'MMKV', `恢复了 ${count} 个实例`)
```

---

### 4.6 文件工具（静态）

```typescript
function isFileValid(mmapId: string, rootPath?: string): boolean
function checkExist(mmapId: string, rootPath?: string): boolean
function removeStorage(mmapId: string, rootPath?: string): boolean
function nameSpace(rootPath: string): boolean
```

| 方法 | 说明 |
|------|------|
| `isFileValid(mmapId, rootPath?)` | 检查 MMKV 文件是否有效（未损坏） |
| `checkExist(mmapId, rootPath?)` | 检查 MMKV 文件是否存在 |
| `removeStorage(mmapId, rootPath?)` | 删除 MMKV 实例的存储文件（数据文件 + CRC 元文件）。如已打开会先自动关闭 |
| `nameSpace(rootPath)` | 注册一个命名空间（自定义根目录） |

**示例**:
```typescript
// 检查文件状态
if (MMKV.checkExist('user_prefs')) {
  if (MMKV.isFileValid('user_prefs')) {
    hilog.info(0x0000, 'MMKV', '文件正常')
  } else {
    hilog.error(0x0000, 'MMKV', '文件损坏，需恢复')
  }
}

// 清理存储
let removed = MMKV.removeStorage('expired_instance')
if (removed) {
  hilog.info(0x0000, 'MMKV', '存储文件已删除')
}
```

---

## 5. MMKV 类 — 基本信息

```typescript
class MMKV {
  mmapId(): string
  close(): void
  isMultiProcess(): boolean
  isReadOnly(): boolean
}
```

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `mmapId()` | `string` | 获取当前实例的唯一标识符 |
| `close()` | `void` | 关闭实例（引用计数递减，幂等）。同一 `mmapId` 多次获取返回同一实例，各自 `close` 互不影响，**最后一个** `close` 才真正释放底层资源。关闭后写入返回 `false`、读取返回默认值 |
| `isMultiProcess()` | `boolean` | 当前实例是否为多进程模式 |
| `isReadOnly()` | `boolean` | 当前实例是否为只读模式 |

**示例**:
```typescript
let kv = MMKV.instanceWithId('my_data')
hilog.info(0x0000, 'MMKV', `ID: ${kv.mmapId()}`)
hilog.info(0x0000, 'MMKV', `多进程: ${kv.isMultiProcess()}`)
hilog.info(0x0000, 'MMKV', `只读: ${kv.isReadOnly()}`)

// 用完后关闭
kv.close()
```

---

## 6. MMKV 类 — 写入

### 6.1 写入方法概览

每个写入方法都返回 `boolean` 表示是否成功。失败原因包括：实例已关闭、key 为空、文件损坏、磁盘满。

所有写入方法支持**可选的过期时间参数** `expireSeconds`：

- `expireSeconds = 0`（默认）：永不过期
- `expireSeconds > 0`：在指定秒数后自动过期

### 6.2 写入方法签名

```typescript
class MMKV {
  setBool(key: string, value: boolean, expireSeconds?: number): boolean
  setInt32(key: string, value: number, expireSeconds?: number): boolean
  setUInt32(key: string, value: number, expireSeconds?: number): boolean
  setInt64(key: string, value: number, expireSeconds?: number): boolean
  setUInt64(key: string, value: number, expireSeconds?: number): boolean
  setFloat(key: string, value: number, expireSeconds?: number): boolean
  setDouble(key: string, value: number, expireSeconds?: number): boolean
  setString(key: string, value: string, expireSeconds?: number): boolean
  setBytes(key: string, value: Uint8Array, expireSeconds?: number): boolean
}
```

### 6.3 类型映射

| 方法 | ArkTS 类型 | 说明 |
|------|-----------|------|
| `setBool` | `boolean` | `true` → 1, `false` → 0 |
| `setInt32` | `number` | 有符号 32 位整数 |
| `setUInt32` | `number` | 无符号 32 位整数 |
| `setInt64` | `number` | 有符号 64 位整数 |
| `setUInt64` | `number` | 无符号 64 位整数 |
| `setFloat` | `number` | IEEE 754 单精度 |
| `setDouble` | `number` | IEEE 754 双精度 |
| `setString` | `string` | UTF-8 编码字符串 |
| `setBytes` | `Uint8Array` | 二进制数据 |

### 6.4 使用示例

```typescript
let kv = MMKV.defaultInstance()

// 基本写入
kv.setString('username', '张三')
kv.setInt32('loginCount', 42)
kv.setBool('isFirstLaunch', false)
kv.setDouble('pi', 3.14159)

// 二进制写入
let data = new Uint8Array([0x48, 0x65, 0x6C, 0x6C, 0x6F])  // "Hello"
kv.setBytes('rawData', data)

// 带过期时间的写入（300秒后自动删除）
kv.setString('verificationCode', 'A1B2C3', 300)
kv.setInt32('sessionId', 12345, 1800)

// 检查写入结果
if (kv.setString('key', 'value')) {
  hilog.info(0x0000, 'MMKV', '写入成功')
} else {
  hilog.error(0x0000, 'MMKV', '写入失败')
}

kv.close()
```

---

## 7. MMKV 类 — 读取

### 7.1 读取方法概览

基本类型和字符串支持 `defaultValue` 参数：当 key 不存在或读取失败时返回默认值。

### 7.2 读取方法签名

```typescript
class MMKV {
  getBool(key: string, defaultValue?: boolean): boolean
  getInt32(key: string, defaultValue?: number): number
  getUInt32(key: string, defaultValue?: number): number
  getInt64(key: string, defaultValue?: number): number
  getUInt64(key: string, defaultValue?: number): number
  getFloat(key: string, defaultValue?: number): number
  getDouble(key: string, defaultValue?: number): number
  getString(key: string, defaultValue?: string): string
  getBytes(key: string): Uint8Array
}
```

### 7.3 使用示例

```typescript
let kv = MMKV.defaultInstance()

// 基本读取（带默认值）
let name = kv.getString('username', '未设置')  // key存在 → 存储的值
                                                // key不存在 → "未设置"
let count = kv.getInt32('loginCount')            // 默认值 0
let first = kv.getBool('isFirstLaunch', true)    // 默认值 true

// 二进制读取（key不存在返回空 Uint8Array）
let data = kv.getBytes('rawData')
if (data.length > 0) {
  hilog.info(0x0000, 'MMKV', `读取到 ${data.length} 字节`)
}

// 浮点读取
let pi = kv.getDouble('pi', 3.14159265)

kv.close()
```

> **注意**: `getBytes()` 在 key 不存在时返回**空的 `Uint8Array`**（`length === 0`），而非 `null`。

> **空串与「key 不存在」可区分**：`setString(key, "")` 写入空串后，`getString(key, "默认值")` 返回 `""`（真实空值），而非 `"默认值"`。底层通过 `containsKey` 区分「key 存在但值为空串」与「key 不存在」，故空串值不会被默认值覆盖。

---

## 8. MMKV 类 — 查询

```typescript
class MMKV {
  containsKey(key: string): boolean
  count(filterExpire?: boolean): number
  totalSize(): number
  actualSize(): number
  valueSize(key: string, actualSize?: boolean): number
}
```

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `containsKey(key)` | `boolean` | key 是否存在 |
| `count(filterExpire?)` | `number` | key 总数。`filterExpire=true` 时排除已过期 key |
| `totalSize()` | `number` | 文件占用总大小（字节），含无效空间 |
| `actualSize()` | `number` | 有效数据大小（字节） |
| `valueSize(key, actualSize?)` | `number` | 指定 key 的 value 占用空间（字节） |

- **`actualSize`** (for `valueSize`): `true` 返回实际占用空间，`false` 返回系统分配大小
- **`filterExpire`**: 设为 `true` 时会遍历所有 key 检查过期状态，有性能开销

**示例**:
```typescript
let kv = MMKV.defaultInstance()

if (kv.containsKey('username')) {
  hilog.info(0x0000, 'MMKV', '已设置用户名')
}

hilog.info(0x0000, 'MMKV', `总 key 数: ${kv.count()}`)
hilog.info(0x0000, 'MMKV', `有效 key 数: ${kv.count(true)}`)
hilog.info(0x0000, 'MMKV', `文件大小: ${kv.totalSize()} bytes`)
hilog.info(0x0000, 'MMKV', `有效数据: ${kv.actualSize()} bytes`)
hilog.info(0x0000, 'MMKV', `username 占用: ${kv.valueSize('username')} bytes`)

kv.close()
```

---

## 9. MMKV 类 — 删除

```typescript
class MMKV {
  removeKey(key: string): void
  removeKeys(keys: string[]): void
  clearAll(keepSpace?: boolean): void
}
```

| 方法 | 说明 |
|------|------|
| `removeKey(key)` | 删除指定 key。key 不存在也无操作，不会报错 |
| `removeKeys(keys)` | 批量删除一组 key，比循环 `removeKey()` 更高效 |
| `clearAll(keepSpace?)` | 清空所有 key |

- **`keepSpace`**: `true` 保留文件空间（清理更快，但文件体积不变）；`false`（默认）释放空间

**示例**:
```typescript
let kv = MMKV.defaultInstance()

// 单个删除
kv.removeKey('temp_token')

// 批量删除
kv.removeKeys(['cache_user', 'cache_config', 'cache_data'])

// 全量清空并释放空间
kv.clearAll()          // 等价于 clearAll(false)

// 全量清空但保留文件空间（后续写入更快）
kv.clearAll(true)

kv.close()
```

---

## 10. MMKV 类 — 遍历

```typescript
class MMKV {
  allKeys(filterExpire?: boolean): string[]
}
```

获取实例中所有的 key 列表。

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `filterExpire` | `boolean` | `false` | `true` 时排除已过期的 key |

- **返回值**: 所有 key 的字符串数组，无 key 时返回 `[]`

**示例**:
```typescript
let kv = MMKV.defaultInstance()
let keys = kv.allKeys()              // 所有 key
let activeKeys = kv.allKeys(true)    // 排除已过期 key

for (let key of keys) {
  let value = kv.getString(key)
  hilog.info(0x0000, 'MMKV', `${key} = ${value}`)
}

kv.close()
```

> **性能提示**: 大量 key 时，`filterExpire=true` 会遍历检查每个 key 的过期状态，有一定开销。

---

## 11. MMKV 类 — 生命周期

```typescript
class MMKV {
  sync(syncFlag?: number): void
  trim(): void
  clearMemoryCache(): void
}
```

| 方法 | 说明 |
|------|------|
| `sync(syncFlag?)` | 同步数据到磁盘文件 |
| `trim()` | 压缩文件，回收已删除数据的空间 |
| `clearMemoryCache()` | 清除内存缓存，之后访问会从文件重新加载 |

### 11.1 sync — 同步刷盘

```typescript
let kv = MMKV.defaultInstance()
kv.setString('critical_data', 'important_value')
kv.sync(SyncFlag.Sync)  // 立即刷盘，确保持久化
kv.close()
```

> **注意**: MMKV 使用 `mmap` 内存映射，操作系统会自动回写数据。大多数情况下无需手动 `sync()`。

### 11.2 trim — 文件压缩

```typescript
let kv = MMKV.defaultInstance()
kv.removeKey('large_data')
kv.removeKey('expired_cache')
kv.trim()  // 回收被删除数据占用的文件空间
kv.close()
```

> 大量删除或修改数据后，文件可能变得臃肿。`trim()` 可减小文件体积。

### 11.3 clearMemoryCache — 清除内存缓存

```typescript
let kv = MMKV.defaultInstance()
kv.clearMemoryCache()  // 下次读取将从文件重新加载
kv.close()
```

> 用于释放内存或确保多进程场景下获取最新数据。

---

## 12. MMKV 类 — 锁

MMKV 内部已保证单次读写的线程安全。但当需要**原子地执行多个操作**时，需要使用锁。

### 12.1 方法签名

```typescript
class MMKV {
  synchronized<T>(block: () => T): T
}
```

| 方法 | 说明 |
|------|------|
| `synchronized(block)` | 自动加锁 → 执行回调 → 自动解锁（支持返回值透传）。原子地执行多步读写的唯一方式 |

### 12.2 使用场景与示例

```typescript
// 场景一：原子递增计数器（推荐使用 synchronized）
function atomicCounter(kv: MMKV): void {
  kv.synchronized(() => {
    let cnt = kv.getInt32('counter')
    kv.setInt32('counter', cnt + 1)
  })
}

// 场景二：条件写入（带返回值）
function deductBalance(kv: MMKV, amount: number): boolean {
  return kv.synchronized(() => {
    let balance = kv.getInt32('balance')
    if (balance >= amount) {
      kv.setInt32('balance', balance - amount)
      return true
    }
    return false
  })
}

// 场景三：批量初始化
function batchInit(kv: MMKV): void {
  kv.synchronized(() => {
    if (!kv.getBool('initialized')) {
      kv.setString('server_url', 'https://api.example.com')
      kv.setInt32('timeout', 30)
      kv.setBool('initialized', true)
    }
  })
}
```

### 12.3 锁使用注意事项

| 规则 | 说明 |
|------|------|
| **避免长时间持有锁** | 锁内尽量只执行必要操作，不要执行 I/O、网络请求等耗时操作 |
| **`synchronized` 支持返回值** | 回调的返回值会透传 |

### 12.4 锁的作用域与限制

> ⚠️ `synchronized` 持有的锁**不是通用同步原语**，而是绑定在 MMKV 实例数据文件上的**协调锁**。使用前请务必了解以下限制，避免误用。

| 限制 | 说明 |
|------|------|
| **单进程模式下为空操作** | 默认（单进程）创建的实例，底层未启用文件锁：`synchronized` 的加锁/解锁仅维护上层标志、不产生实际互斥。需要真正的跨进程互斥时，必须以 `MULTI_PROCESS` 模式创建实例。 |
| **锁绑定到 MMKV 自身文件** | 锁挂在 MMKV 实例的元数据文件（`.crc`）的文件描述符上，**仅能**用于协调"对该 MMKV 实例的多步操作"的原子性。**不可挪用**于保护与 MMKV 无关的资源（如内存对象、网络请求、UI 状态等）。 |
| **作用范围限于同一 mmapId** | 多进程模式下，文件锁仅对"使用同一 `mmapId` 的多进程 MMKV 实例"生效；不同 `mmapId` 的实例之间互不影响。 |
| **勿与语言级并发原语混用** | 该锁是跨进程**文件锁**，与 ArkTS 线程级并发原语语义不同。混用可能产生"文件锁等待线程锁、线程锁等待文件锁"的跨层死锁，且难以调试。 |

**结论**：

- 若仅需"原子地执行多步读写"，优先使用 `synchronized(block)`；
- 若需跨进程互斥，使用 `MULTI_PROCESS` 模式创建实例；
- **不要**将此锁当作替代 ArkTS 语言并发原语的通用锁。

---

## 13. MMKV 类 — 加密

```typescript
class MMKV {
  cryptKey(): Uint8Array
  rekey(key: Uint8Array, aes256?: boolean): boolean
  checkResetCryptKey(key: Uint8Array, aes256?: boolean): void
}
```

| 方法 | 说明 |
|------|------|
| `cryptKey()` | 获取当前加密密钥。返回空 `Uint8Array` 表示未加密 |
| `rekey(key, aes256?)` | 修改或移除加密。传入空数组表示移除加密 |
| `checkResetCryptKey(key, aes256?)` | 同步加密密钥（用于多进程场景，其他进程 `rekey` 后本进程调用以同步） |

- **`aes256`**: `false` 使用 AES-128（密钥 16 字节），`true` 使用 AES-256（密钥 32 字节）
- **`rekey` 返回值**: 成功返回 `true`。密钥含 `0x00` 字节时返回 `false`（见下方约束）

> **⚠ 加密密钥约束**：
> - **密钥不得包含 `0x00` 字节**。底层 MMKV 的 `cryptKey()` 按 C 字符串约定取长度，遇 `0x00` 会被截断（上游 MMKV 既定行为）。若 `rekey`/`checkResetCryptKey`/工厂 `MMKVOptions.cryptKey` 的密钥含 `0x00`：
>   - `rekey` → 返回 `false`（操作不执行，原密钥不变）
>   - `checkResetCryptKey` → **抛出 `Error`**（该方法无返回值，调用方应 `try/catch`）
>   - 工厂创建（`MMKVOptions.cryptKey`）→ **抛出 `Error`**，实例不会被创建
> - **`checkResetCryptKey` 前置条件**：传入非空密钥时，实例**必须已通过 `rekey` 或 `MMKVOptions.cryptKey` 启用加密**。对未加密实例直接调用 `checkResetCryptKey(非空key)` 会触发底层 `loadFromFile` 用密钥解密磁盘明文文件，导致密钥/文件状态错配而进程崩溃（`SIGSEGV`）。**桥接层已对此加守卫**：检测到实例未加密（`cryptKey()` 返空）且传入非空密钥时，直接抛出 `Error` 降级，不再下传 C 层。正确用法：先 `rekey(key)` 加密，再 `checkResetCryptKey(key)` 同步。

**示例**:
```typescript
let kv = MMKV.defaultInstance()

// 设置加密（16字节密钥 = AES-128）
let key16 = new Uint8Array([1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16])
let ok = kv.rekey(key16)
hilog.info(0x0000, 'MMKV', ok ? '加密已启用' : '加密失败')

// 查询当前密钥
let currentKey = kv.cryptKey()
hilog.info(0x0000, 'MMKV', `密钥长度: ${currentKey.length} 字节`)

// 升级到 AES-256（32字节密钥）
let key32 = new Uint8Array(32)
for (let i = 0; i < 32; i++) key32[i] = i + 1
kv.rekey(key32, true)

// 移除加密
kv.rekey(new Uint8Array(0))

kv.close()
```

**多进程密钥同步示例**:
```typescript
// 进程 A 修改了密钥，进程 B 用 checkResetCryptKey 同步
// 注意：调用前实例必须已启用加密（先 rekey 或工厂 cryptKey 选项）
let kv = MMKV.instanceWithId('shared', { cryptKey: key16 })
// ...收到进程 A 已 rekey 的通知...
try {
  kv.checkResetCryptKey(newKey)  // 同步进程 A 设置的新密钥
} catch (e) {
  hilog.error(0x0000, 'MMKV', `密钥同步失败: ${e.message}`)  // 含 0x00 等非法密钥
}
kv.close()
```

---

## 14. MMKV 类 — 运行时配置

### 14.1 过期控制

```typescript
class MMKV {
  enableAutoKeyExpire(expireSeconds: number): boolean
  disableAutoKeyExpire(): boolean
}
```

| 方法 | 说明 |
|------|------|
| `enableAutoKeyExpire(expireSeconds)` | 启用全局 key 自动过期 |
| `disableAutoKeyExpire()` | 关闭自动过期 |

> **通常用 MMKVOptions 配置**:
> ```typescript
> let opt: MMKVOptions = {
>   enableKeyExpire: true,
>   expiredInSeconds: 3600  // 1小时
> }
> let kv = MMKV.instanceWithId('cache', opt)
> ```

---

### 14.2 写入优化

```typescript
class MMKV {
  enableCompareBeforeSet(): void
  disableCompareBeforeSet(): void
}
```

| 方法 | 说明 |
|------|------|
| `enableCompareBeforeSet()` | 启用"写入前比较" |
| `disableCompareBeforeSet()` | 关闭（默认） |

> 适用于频繁写入相同值的场景（如定期同步状态但值不变），可减少文件增长。

---

### 14.3 导入

```typescript
class MMKV {
  importFrom(src: MMKV): number
}
```

将另一个 MMKV 实例的全部 KV 数据导入到当前实例。

- **参数**: `src` — 源 MMKV 实例（不会被修改或关闭）
- **返回值**: 成功导入的 KV 对数量

**示例**:
```typescript
let srcKv = MMKV.instanceWithId('legacy_data')
let dstKv = MMKV.instanceWithId('merged_data')

let imported = dstKv.importFrom(srcKv)
hilog.info(0x0000, 'MMKV', `导入了 ${imported} 条数据`)

srcKv.close()
dstKv.close()
```

---

## 15. 完整使用示例

### 15.1 用户偏好设置

```typescript
import { MMKV, MMKVOptions } from 'kv4cj_hybrid'
import { hilog } from '@kit.PerformanceAnalysisKit'

const DOMAIN = 0x0000

class UserPreferences {
  private kv: MMKV

  constructor() {
    let opt: MMKVOptions = { expectedCapacity: 1024 * 10 }  // 10KB 初始容量
    this.kv = MMKV.instanceWithId('user_preferences', opt)
  }

  setUsername(name: string): void { this.kv.setString('username', name) }
  getUsername(): string { return this.kv.getString('username', '未登录') }
  setDarkMode(enabled: boolean): void { this.kv.setBool('darkMode', enabled) }
  isDarkMode(): boolean { return this.kv.getBool('darkMode') }
  setLastLaunchTime(timestamp: number): void { this.kv.setInt64('lastLaunch', timestamp) }
  getLastLaunchTime(): number { return this.kv.getInt64('lastLaunch') }

  close(): void { this.kv.close() }
}

function demo(): void {
  let prefs = new UserPreferences()
  prefs.setUsername('张三')
  prefs.setDarkMode(true)
  prefs.setLastLaunchTime(Date.now())

  hilog.info(DOMAIN, 'MMKV', `用户名: ${prefs.getUsername()}`)
  hilog.info(DOMAIN, 'MMKV', `暗色模式: ${prefs.isDarkMode()}`)
  hilog.info(DOMAIN, 'MMKV', `上次启动: ${prefs.getLastLaunchTime()}`)

  prefs.close()
}
```

### 15.2 数据缓存（带过期）

```typescript
import { MMKV, MMKVOptions } from 'kv4cj_hybrid'
import { hilog } from '@kit.PerformanceAnalysisKit'

const DOMAIN = 0x0000

class DataCache {
  private kv: MMKV

  constructor() {
    let opt: MMKVOptions = {
      enableKeyExpire: true,
      expiredInSeconds: 600  // 全局默认 10 分钟过期
    }
    this.kv = MMKV.instanceWithId('data_cache', opt)
  }

  cache(key: string, data: string, ttlSeconds?: number): void {
    this.kv.setString(key, data, ttlSeconds ?? 600)
  }

  get(key: string): string | null {
    let value = this.kv.getString(key)
    return value === '' ? null : value
  }

  getActiveCount(): number { return this.kv.count(true) }

  evictAll(): void { this.kv.clearAll() }

  close(): void { this.kv.close() }
}

function demo(): void {
  let cache = new DataCache()

  // 缓存 API 响应
  cache.cache('user_profile', '{"name":"张三","age":25}')

  // 验证码缓存 5 分钟
  cache.cache('sms_code', 'A1B2C3', 300)

  // 读取缓存
  let profile = cache.get('user_profile')
  if (profile !== null) {
    hilog.info(DOMAIN, 'MMKV', `缓存命中: ${profile}`)
  } else {
    hilog.info(DOMAIN, 'MMKV', '缓存未命中')
  }

  hilog.info(DOMAIN, 'MMKV', `有效条目: ${cache.getActiveCount()}`)
  cache.close()
}
```

### 15.3 多进程共享（加密）

```typescript
import { MMKV, MMKVOptions, MMKVMode, RecoveryStrategy } from 'kv4cj_hybrid'
import { hilog } from '@kit.PerformanceAnalysisKit'

const DOMAIN = 0x0000

function multiProcessDemo(): void {
  let encryptionKey = new Uint8Array([
    0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37,
    0x38, 0x39, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66
  ])  // "0123456789abcdef"

  let opt: MMKVOptions = {
    mode: MMKVMode.MULTI_PROCESS,
    cryptKey: encryptionKey,
    recoverStrategy: RecoveryStrategy.Recover
  }

  let sharedKv = MMKV.instanceWithId('shared_app_state', opt)

  // 原子递增计数器
  sharedKv.synchronized(() => {
    let current = sharedKv.getInt32('globalCounter')
    sharedKv.setInt32('globalCounter', current + 1)
    hilog.info(DOMAIN, 'MMKV', `计数器已更新: ${current + 1}`)
  })

  sharedKv.close()
}
```

### 15.4 数据迁移

```typescript
import { MMKV, MMKVOptions } from 'kv4cj_hybrid'
import { hilog } from '@kit.PerformanceAnalysisKit'

const DOMAIN = 0x0000

function migrateLegacyData(): number {
  // 1. 打开旧版数据库
  let legacyKv = MMKV.instanceWithId('legacy_database')

  // 2. 创建新版数据库（开启优化）
  let newOpt: MMKVOptions = {
    enableCompareBeforeSet: true,
    expectedCapacity: 1024 * 100  // 100KB
  }
  let newKv = MMKV.instanceWithId('new_database', newOpt)

  // 3. 导入数据
  let count = newKv.importFrom(legacyKv)
  hilog.info(DOMAIN, 'MMKV', `迁移了 ${count} 条数据`)

  // 4. 清理旧数据
  legacyKv.close()
  let removed = MMKV.removeStorage('legacy_database')
  if (removed) {
    hilog.info(DOMAIN, 'MMKV', '旧数据库已清理')
  }

  // 5. 压缩新数据库
  newKv.trim()
  hilog.info(DOMAIN, 'MMKV', `新数据库大小: ${newKv.actualSize()} bytes`)

  newKv.close()
  return count
}
```

---

## 16. 线程安全说明

### 16.1 基本保证

- MMKV 底层对单次读写操作**已内置锁保护**，多线程并发调用 `setXxx` / `getXxx` 是安全的
- 多进程模式下，锁为**跨进程文件锁**，多进程并发操作安全

### 16.2 需要原子执行的场景

当需要将多个操作**作为原子事务执行**时，使用 `synchronized` 加锁：

```typescript
// "读取-修改-写入" 模式
kv.synchronized(() => {
  let value = kv.getInt32('key')
  kv.setInt32('key', value + 1)
})

// "检查-写入" 模式
kv.synchronized(() => {
  if (!kv.containsKey('initialized')) {
    kv.setString('config', 'value')
    kv.setBool('initialized', true)
  }
})
```

### 16.3 最佳实践

1. **使用 `synchronized(block)`** 执行多步原子读写，自动加锁/解锁，无需手动配对
2. **锁内操作尽量简短**，不要执行 I/O、网络请求等耗时操作
3. **避免嵌套加锁**，不要在 `synchronized` 内部再次调用 `synchronized()`
4. **多进程共享数据时**，使用 `MMKVMode.MULTI_PROCESS` 创建实例

---

## 附录：错误处理约定

| 场景 | 行为 |
|------|------|
| 实例已关闭（close 后调用） | 写入返回 `false`；读取返回默认值；其他方法无效果 |
| key 为空字符串 | 写入返回 `false`；读取返回默认值 |
| key 不存在 | 读取返回 `defaultValue`；`getBytes` 返回空 `Uint8Array` |
| 加密密钥含 `0x00` 字节 | `rekey` 返回 `false`；`checkResetCryptKey` / 工厂 `cryptKey` 选项抛异常 |
| 对未加密实例调用 `checkResetCryptKey(非空key)` | 桥接层守卫拒绝并**抛 `Error`**（已防御 `SIGSEGV`，不崩）。须先 `rekey` 加密 |
| 文件损坏 | 写入返回 `false`；读取返回默认值 |
| 磁盘满 | 写入返回 `false` |
| 内存分配失败 | `getBytes` 返回空 `Uint8Array`；`allKeys` 返回 `[]` |

---

> **本文档对应 kv4cj_hybrid ArkTS API v1.0.0（对外唯一接口），底层 MMKV C API v2.4.0。Cangjie 层为内部实现，不对开发者暴露。**
