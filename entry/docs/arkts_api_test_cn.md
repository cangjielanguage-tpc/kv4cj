# MMKV ArkTS API 测试用例设计

**版本**: 1.0.0 | **对应 API 版本**: 1.0.0

> kv4cj_hybrid 重构后对外仅提供 ArkTS 接口，本套件是工程**唯一**测试套件。

---

## 1. 测试概述

### 1.1 设计目标

全面覆盖 MMKV ArkTS API 的**全局函数（14个）**和**MMKV 实例方法（44个）**，加上常量验证（5组），确保每个 API 的行为与 [arkts_api_reference_cn.md](arkts_api_reference_cn.md) 一致。

### 1.2 约束条件

- **不使用** ArkTS 标准测试框架（如 `@ohos/hypium`）
- 测试代码为 ArkTS 类方法，通过 `hilog` 输出测试结果
- 测试结果标记：`[TS][PASS]` / `[TS][FAIL]`
- 日志 TAG 统一为 `MMKV_TEST`
- 测试入口：`ArktsTest.startTests()`，由 `entry/src/main/ets/pages/ArktsTest.ets` 的「开始测试」按钮触发（脚本侧 `uitest` 模拟点击驱动）

### 1.3 运行方式

```typescript
// 手动运行（ArktsTest 页面点「开始测试」按钮）
this.startTests()

// 或手动调用单个测试场景
import { MMKV } from 'kv4cj_hybrid'
MMKV.initialize('/data/storage/el2/base/files/mmkv_test')
let kv = MMKV.defaultInstance()
kv.setString('test', 'value')
```

### 1.4 测试覆盖说明

重构前工程另有 Cangjie 直连测试套件，已随「仅对外提供 ArkTS 接口」重构移除。ArkTS 套件经完整链路（ArkTS → Cangjie 桥接 → C）验证，对底层逻辑的覆盖等价。二进制用 `Uint8Array`，异常用 `Error`（try-catch），配置对象用 `{ }` 接口字面量。

---

## 2. 测试辅助函数

### 2.1 全局常量

```typescript
const TEST_ROOT_DIR = '/data/storage/el2/base/files/mmkv_test'
const TEST_BACKUP_DIR = '/data/storage/el2/base/files/mmkv_test_backup'
const DOMAIN = 0x0000
const TAG = 'MMKV_TEST'
```

### 2.2 断言与报告函数

| 函数 | 用途 |
|------|------|
| `pass(name: string)` | `hilog.info(DOMAIN, TAG, '[PASS] ${name}')` |
| `fail(name: string, reason: string)` | `hilog.error(DOMAIN, TAG, '[FAIL] ${name}: ${reason}')` |
| `assertTrue(name: string, cond: boolean)` | cond 为 true 则 pass，否则 fail |
| `assertEq<T>(name: string, expected: T, actual: T)` | 浅比较相等断言 |
| `assertBytesEq(name: string, expected: Uint8Array, actual: Uint8Array)` | 逐字节比较断言 |
| `section(title: string)` | 打印分节标题 `========== 标题 ==========` |

### 2.3 测试实例管理

| 函数 | 用途 |
|------|------|
| `getTestInstance(id: string): MMKV` | 获取干净的测试实例（先 `MMKV.removeStorage(id, TEST_ROOT_DIR)` 清除旧文件，再用 `instanceWithId(id, { rootPath: TEST_ROOT_DIR })` 创建） |
| `cleanTestInstance(kv: MMKV, id: string): void` | 关闭并删除存储文件 |

### 2.4 MMKVOptions 辅助

```typescript
function makeOptions(overrides?: MMKVOptions): MMKVOptions {
  return { rootPath: TEST_ROOT_DIR, ...overrides }
}
```

---

## 3. 常量验证测试（5组）

### test_logLevel_values

| 常量 | 预期值 |
|------|--------|
| `LogLevel.Debug` | 0 |
| `LogLevel.Info` | 1 |
| `LogLevel.Warning` | 2 |
| `LogLevel.Error` | 3 |
| `LogLevel.None` | 4 |

### test_syncFlag_values

| 常量 | 预期值 |
|------|--------|
| `SyncFlag.Async` | 0 |
| `SyncFlag.Sync` | 1 |

### test_recoveryStrategy_values

| 常量 | 预期值 |
|------|--------|
| `RecoveryStrategy.Discard` | 0 |
| `RecoveryStrategy.Recover` | 1 |

### test_mmkvMode_values

| 常量 | 预期值 |
|------|--------|
| `MMKVMode.SINGLE_PROCESS` | 1 |
| `MMKVMode.MULTI_PROCESS` | 2 |
| `MMKVMode.READ_ONLY` | 32 |

### test_mmkvOptions_interface

验证 `MMKVOptions` 接口所有字段均为可选（可将 `{}` 传给 `defaultInstance` 不出错），并验证逐个字段可设可读。

---

## 4. 全局函数测试（14个）

### test_version
`MMKV.version()` 返回非空字符串，包含 `"v"` 前缀。

### test_initialize
`MMKV.initialize(rootDir, LogLevel.Info)` 返回非空路径。之后 `defaultInstance()` 可正常获取实例。

### test_initialize_repeat
两次 `initialize` 均成功，返回相同路径（`MMKV.initialize` 幂等性）。

### test_defaultInstance
两次 `MMKV.defaultInstance()` 返回的实例，对同一 key 写入后在另一实例上可读取（同一实例引用）。

### test_defaultInstance_withOptions
传入 `{ mode: MMKVMode.MULTI_PROCESS }`，`isMultiProcess()` 返回 `true`。

### test_instanceWithId
不同 ID（`"id_a"`, `"id_b"`）返回不同实例，同 ID 返回同一实例（引用共享）。

### test_instanceWithId_options
传入 `{ mode: MMKVMode.READ_ONLY }`，`isReadOnly()` 返回 `true`。

### test_backupOne_restoreOne
写入 valueA → 备份到 `TEST_BACKUP_DIR` → 覆盖为 valueB → `restoreOne` → 读取恢复为 valueA。

### test_backupAll_restoreAll
创建多实例 → `backupAll` 返回数量 ≥ 1 → 修改数据 → `restoreAll` 返回数量 ≥ 1 → 验证数据回到备份状态。

### test_isFileValid_checkExist
新创建实例 → `checkExist(id, TEST_ROOT_DIR)` 返回 `true` → `isFileValid(id, TEST_ROOT_DIR)` 返回 `true`。不存在的 ID 返回 `false`。

### test_removeStorage
关闭实例 → `removeStorage(id, TEST_ROOT_DIR)` 返回 `true` → `checkExist` 返回 `false`。

### test_nameSpace
有效路径（`/data/storage/el2/base/files/mmkv_ns`）→ `nameSpace` 返回 `true`。空字符串返回 `false`。

### test_onExit
仅验证 `MMKV.onExit` 是可调用的函数对象（`typeof === 'function'`），**不在测试套件中途真正调用**。`onExit` 会清空 Cangjie 侧注册表（`_forceCloseHandle` 全部实例），污染 ark_interop 跨 VM JSValue 生命周期，可能触发后续异常传播路径崩溃。真正调用留待进程退出时由系统触发。

### test_initialize_defaultLogLevel
不传 logLevel → 默认 `LogLevel.Info` 行为（无日志报错即可）。

---

## 5. 实例方法：基本信息（4个）

### test_mmapId
`instanceWithId("test_id").mmapId()` 返回 `"test_id"`。

### test_close
`close()` 不抛异常，重复调用幂等（第二次 `close()` 不抛异常）。

### test_isMultiProcess
默认实例返回 `false`；`mode: MMKVMode.MULTI_PROCESS` 实例返回 `true`。

### test_isReadOnly
默认实例返回 `false`；`mode: MMKVMode.READ_ONLY` 实例返回 `true`。

---

## 6. 实例方法：读写测试（11个）

### test_setBool_getBool
`true` / `false` 往返；默认值 `false`；自定义默认 `true`；覆盖写入。

### test_setInt32_getInt32
`42`, `-128`, `2147483647` (INT32_MAX), `-2147483648` (INT32_MIN) 往返。默认 `0`，自定义默认 `99`。

### test_setUInt32_getUInt32
`100`, `0`, `4294967295` (UINT32_MAX) 往返。默认 `0`，自定义默认 `50`。

### test_setInt64_getInt64
`9876543210`, `9223372036854775807` (INT64_MAX-ish), `-9223372036854775808` 往返。默认 `0`。

### test_setUInt64_getUInt64
`123456789012345` 往返。默认 `0`。

### test_setFloat_getFloat
`3.14` 往返（近似比较 `Math.abs(expected - actual) < 0.001`）。默认 `0`，自定义默认 `1.5`。

### test_setDouble_getDouble
`3.14159265358979` 往返。默认 `0`，自定义默认 `2.718`。

### test_setString_getString
ASCII `"hello"`、Unicode `"你好世界🌍"`、空串 `""` 往返。默认 `""`，自定义默认 `"默认值"`。

### test_setBytes_getBytes
`new Uint8Array([0x00, 0x01, 0x02, 0xFF])` 往返（逐字节比较）。空 `Uint8Array(0)` 往返。不存在返回 `Uint8Array(0)`。

### test_setWithExpire
`setString("k", "v", 5)` — 立即读取返回 `"v"`。

### test_set_overwrite
`setString("k", "old")` → `setString("k", "new")` → `getString("k")` 返回 `"new"`。

---

## 7. 实例方法：查询测试（5个）

### test_containsKey
空实例 `containsKey` 返回 `false`；写入后返回 `true`；删除后返回 `false`。

### test_count
空实例 `count()` = `0`；写入 3 条后 = `3`；未过期时 `count(false)` = `count(true)`。

### test_totalSize_actualSize
写入后 `totalSize` ≥ `actualSize` ≥ `0`。`typeof` 返回 `number`。

### test_valueSize
写入 8 字节后 `valueSize(key)` > `0`；不存在的 key 返回 `0`。

### test_query_afterClear
`clearAll` 后 `count` = `0`，`containsKey` = `false`。

---

## 8. 实例方法：删除测试（4个）

### test_removeKey
删除存在的 key 后 `containsKey` = `false`。删除不存在的 key 不抛异常。

### test_removeKeys
写入 3 条 → `removeKeys(["k1","k2","k3"])` → `count` = `0`。

### test_clearAll
写入多条 → `clearAll()` → `count` = `0`。

### test_clearAll_keepSpace
写入 → `clearAll(true)` → `count` = `0` 但 `totalSize` > `0`。

---

## 9. 实例方法：遍历测试（2个）

### test_allKeys
空实例返回 `[]`。写入 3 条后返回长度为 3 的数组，包含全部写入的 key。

### test_allKeys_filterExpire
`allKeys(false)` 返回全部 keys；`allKeys(true)` ≤ `allKeys(false)` 数量。

---

## 10. 实例方法：生命周期测试（3个）

### test_sync
`sync()`、`sync(SyncFlag.Async)`、`sync(SyncFlag.Sync)` 均不抛异常。

### test_trim
写入 → `clearAll` → `trim`，不抛异常。

### test_clearMemoryCache
写入 → `clearMemoryCache` → 读取数据仍可正常获取。

---

## 11. 实例方法：锁测试（3个）

### test_synchronized
`synchronized` 回调内写入多步操作（如计数器递增），外部读取结果一致。验证 `synchronized` 返回后锁已释放（可再次加锁写入）。

### test_synchronized_returnValue
```typescript
kv.synchronized(() => 42) // 返回 42
kv.synchronized(() => "hello") // 返回 "hello"
kv.synchronized(() => true) // 返回 true
```

### test_synchronized_throw
`synchronized` 回调内 `throw new Error` → 异常被外部 `catch` 正常捕获；`finally` 块仍执行解锁，实例未损坏、可再次加锁写入；回调内 throw 前的写入已落盘。验证异常传播与 finally 解锁的正确性。
> **根因（探针用例）**：遗留注释曾声称此路径会 SIGABRT（Cangjie GC 回收跨 VM JSValue → ArkJS 异常栈读失效内存）。经全链路追踪确认：当前 ArkTS 层 `synchronized` 直接调用 FFI 的 `mmkvLock`/`mmkvUnlock`，不经过 Cangjie `withLock`，ArkTS 回调不作为 JSValue 跨 VM 传递，触发条件不存在。期望（无 bug）：异常被 `runTest` catch，finally 仍执行 `mmkvUnlock`，实例可用。若触发 abort：测试进程崩溃，hilog 出现 SIGABRT/LastFatalMessage，套件中断。

---

## 12. 实例方法：加密测试（4个）

### test_cryptKey_default
未加密实例 `cryptKey()` 返回空 `Uint8Array`（`length === 0`）。

### test_rekey_encrypt_decrypt
设置 16 字节 AES-128 密钥 → `cryptKey()` 返回该密钥 → 读写正常（加密存储，读取透明解密）→ 传入空 `Uint8Array` 移除加密 → `cryptKey()` 返回空 `/`。

### test_rekey_aes256
设置 32 字节 AES-256 密钥 → `cryptKey()` 返回该密钥 → 读写正常。

### test_checkResetCryptKey
设置密钥后 `checkResetCryptKey` 不抛异常。传入空密钥同样不抛异常。

---

## 13. 实例方法：运行时配置测试（4个）

### test_enableDisableAutoKeyExpire
`enableAutoKeyExpire(60)` 返回 `true`；`disableAutoKeyExpire()` 返回 `true`。

### test_enableDisableCompareBeforeSet
`enableCompareBeforeSet()` → 写入相同值两次（第二次可能跳过）→ `disableCompareBeforeSet()`，均不抛异常。

### test_importFrom
src 实例写入 3 条 → `dst.importFrom(src)` 返回 `3` → `dst.count()` = `3` → dst 可读取 src 的数据 → src 数据不变。

---

## 14. 边界与错误场景（3个）

### test_emptyKey
`setString("", "v")` 返回 `false`；`getInt32("")` 返回默认值 `0`；`containsKey("")` 返回 `false`。

### test_closedInstance
`close()` 后：`getString` 返回默认值，`setString` 返回 `false`，`count` 返回 `0`，`containsKey` 返回 `false`，`allKeys` 返回 `[]`。

### test_multiInstance_isolation
实例 A 写 `"key"` → `"valA"`，实例 B 写 `"key"` → `"valB"`。A 读得 `"valA"`，B 读得 `"valB"`（数据隔离）。

---

## 15. 检视问题复现（10个）

历史检视中发现并复现/验证的问题，回归保护用例。

### test_rep_allKeys_keyWithComma
含逗号 key 经 CSV 传输不应被拆分，`allKeys` 返回原 key。
> **根因**：ArkTS↔Cangjie 间 `Array<String>` 用转义编码传输（分隔符 `,`，转义符 `\`）。若转义缺失，含逗号的 key 会被错误拆分。本用例验证转义编解码的往返无损。

### test_rep_removeKeys_keyWithComma
`removeKeys` 批量删除含逗号 key 时，只删目标 key、保留其他。
> **根因**：同上 CSV 转义通道。含逗号 key 经编码传输后应保持单一 key 语义，删除 `'a,b'` 不应误删 `'a'` 和 `'b'`。

### test_rep_setString_emptyValue
`setString` 写入空串后 `getString` 带非空默认值，空串与"key 不存在"应可区分。
> **根因**：`getString` 对 0 长度返回值需区分「key 不存在」与「key 存在但值为空串」。底层 `mmkv_get_string` 对空值返回 0，但 `setString(key,"")` 实际存入了该 key。通过 `containsKey` 查询区分：存在→返 `""`；不存在→返 `defaultValue`。

### test_rep_rekey_highBytes
null-free 高字节密钥完整往返；含 `0x00` 的密钥 `rekey` 返回 `false`（被桥接层拒绝）。
> **根因**：截断不在 CSV 通道（CSV 对字节值是纯 ASCII 数字，往返无损），而在 C++ 上游 `MMKV::cryptKey()`——用 `strnlen(key, AES256_KEY_LEN)` 取长度，遇密钥内 `0x00` 截断。这是 Tencent 上游原始行为，非本项目 bug。0x00 密钥属越界输入：可写入但 `cryptKey()` 取回被截断 → 静默数据不一致。桥接层把「密钥不得含 0x00」明确为禁止契约，在 rekey 处加输入校验返回 false。详见 [internal_design_cn.md §7](../../kv4cj_hybrid/docs/internal_design_cn.md#7-加密密钥-0x00-截断约束)。

### test_rep_setClosed_returnsFalse
`close` 后 `setInt32`/`setBool`/`setDouble` 均应返回 `false`（文档契约）。
> **根因**：close 后桥接层标记 `_closed`，所有写入操作检测到 `_closed` 直接返回 false，不下传到 C 层。验证「引用计数管理」契约：close 仅递减引用计数，最后一个 close 才真正释放。

### test_rep_checkResetCryptKey_nulRejected
`checkResetCryptKey` 对含 `0x00` 密钥应抛异常，有效密钥不抛。
> **根因**：`checkResetCryptKey` 返回 void，无法用返回值表达拒绝，故用抛 `Error`。与 rekey 的 0x00 拒绝镜像（rekey 返 false，本方法抛异常），保持「操作是否成功」语义一致。

### test_rep_checkResetCryptKey_unencryptedRejected
未加密实例 `checkResetCryptKey(非空key)` 应被守卫拒绝抛异常（修复前 SIGSEGV）。
> **根因**：`checkResetCryptKey` 设计前提是磁盘文件已加密。对未加密实例传非空 key，C 层会先设 `m_crypter` 再 `checkLoadData` → `loadFromFile` 用密钥解磁盘明文 → 密钥/文件错配 → SIGSEGV。桥接层守卫：未加密实例 + 非空 key → 抛 `Error` 降级，不再下传 C 层。明文→密文转换该用 `rekey`。详见 [internal_design_cn.md §8](../../kv4cj_hybrid/docs/internal_design_cn.md#8-checkresetcryptkey-前置条件守卫)。

### test_rep_factoryCryptKey_nulRejected
工厂 `MMKVOptions.cryptKey` 含 `0x00` 应抛异常。
> **根因**：创建即加密的实例若用 0x00 密钥，`cryptKey()` 取回必被截断。工厂处直接拒绝抛异常，避免实例创建后陷入不可用状态。与 rekey/checkResetCryptKey 的 0x00 校验镜像，双层保险。

### test_rep_removeKeys_multibyte
`removeKeys` 对中文/emoji 多字节 key 的批量删除应成功（验证 String.size 语义）。
> **根因**：验证 Cangjie `String.size` 语义。若返回码点数而非 UTF-8 字节数，`removeKeys` 传给 C 层的 length 小于实际 UTF-8 字节 → `std::string(ptr,n)` 截断 → key 匹配失败 → 静默删除失败（key 残留）。中文 key 每字 3 字节、emoji 4 字节，若 size 误用码点数会触发此 bug。

### test_rep_getString_concurrentDelete
`getString` 在 key 被删后应返回 `defaultValue` 而非垃圾串。
> **根因**：验证 `getString` 两阶段读取（先拿 len，再读 buffer）的 TOCTOU 契约。ArkTS→Cangjie 是同步调用，单线程无法制造两次 C 调用间的并发删除，故本用例验证「删除后 getString 的契约」（应返回 default）而非真正的并发竞态。Cangjie 侧并发场景的未初始化内存读取需多线程触发。

---

## 16. API 覆盖清单

### 全局函数（14个）✅
`version`, `initialize`, `onExit`, `defaultInstance`×2, `instanceWithId`×2, `backupOne`, `restoreOne`, `backupAll`, `restoreAll`, `isFileValid`, `checkExist`, `removeStorage`, `nameSpace`

### 实例方法（44个）✅

| 分类 | 方法 |
|------|------|
| 基本信息(4) | `mmapId`, `close`, `isMultiProcess`, `isReadOnly` |
| 写入(9) | `setBool`, `setInt32`, `setUInt32`, `setInt64`, `setUInt64`, `setFloat`, `setDouble`, `setString`, `setBytes` |
| 读取(9) | `getBool`, `getInt32`, `getUInt32`, `getInt64`, `getUInt64`, `getFloat`, `getDouble`, `getString`, `getBytes` |
| 查询(5) | `containsKey`, `count`, `totalSize`, `actualSize`, `valueSize` |
| 删除(3) | `removeKey`, `removeKeys`, `clearAll` |
| 遍历(1) | `allKeys` |
| 生命周期(3) | `sync`, `trim`, `clearMemoryCache` |
| 锁(1) | `synchronized` |
| 加密(3) | `cryptKey`, `rekey`, `checkResetCryptKey` |
| 运行时(5) | `enableAutoKeyExpire`, `disableAutoKeyExpire`, `enableCompareBeforeSet`, `disableCompareBeforeSet`, `importFrom` |

### 常量（5组）✅
`LogLevel`(5), `SyncFlag`(2), `RecoveryStrategy`(2), `MMKVMode`(3), `MMKVOptions`(10字段)

---

## 17. 测试函数索引（共75个）

| # | 函数名 | 覆盖 API |
|---|--------|---------|
| 1 | `test_logLevel_values` | LogLevel 常量 |
| 2 | `test_syncFlag_values` | SyncFlag 常量 |
| 3 | `test_recoveryStrategy_values` | RecoveryStrategy 常量 |
| 4 | `test_mmkvMode_values` | MMKVMode 常量 |
| 5 | `test_mmkvOptions_interface` | MMKVOptions 接口 |
| 6 | `test_version` | version() |
| 7 | `test_initialize` | initialize() |
| 8 | `test_initialize_repeat` | initialize() 幂等 |
| 9 | `test_defaultInstance` | defaultInstance() |
| 10 | `test_defaultInstance_withOptions` | defaultInstance(options) |
| 11 | `test_instanceWithId` | instanceWithId(id) |
| 12 | `test_instanceWithId_options` | instanceWithId(id, options) |
| 13 | `test_backupOne_restoreOne` | backupOne, restoreOne |
| 14 | `test_backupAll_restoreAll` | backupAll, restoreAll |
| 15 | `test_isFileValid_checkExist` | isFileValid, checkExist |
| 16 | `test_removeStorage` | removeStorage |
| 17 | `test_nameSpace` | nameSpace |
| 18 | `test_onExit` | onExit |
| 19 | `test_initialize_defaultLogLevel` | initialize (默认参数) |
| 20 | `test_mmapId` | mmapId() |
| 21 | `test_close` | close() |
| 22 | `test_isMultiProcess` | isMultiProcess() |
| 23 | `test_isReadOnly` | isReadOnly() |
| 24 | `test_setBool_getBool` | setBool, getBool |
| 25 | `test_setInt32_getInt32` | setInt32, getInt32 |
| 26 | `test_setUInt32_getUInt32` | setUInt32, getUInt32 |
| 27 | `test_setInt64_getInt64` | setInt64, getInt64 |
| 28 | `test_setUInt64_getUInt64` | setUInt64, getUInt64 |
| 29 | `test_setFloat_getFloat` | setFloat, getFloat |
| 30 | `test_setDouble_getDouble` | setDouble, getDouble |
| 31 | `test_setString_getString` | setString, getString |
| 32 | `test_setBytes_getBytes` | setBytes, getBytes |
| 33 | `test_setWithExpire` | set*(expireSeconds:) |
| 34 | `test_set_overwrite` | 所有 set 方法 |
| 35 | `test_containsKey` | containsKey |
| 36 | `test_count` | count |
| 37 | `test_totalSize_actualSize` | totalSize, actualSize |
| 38 | `test_valueSize` | valueSize |
| 39 | `test_query_afterClear` | count, containsKey |
| 40 | `test_removeKey` | removeKey |
| 41 | `test_removeKeys` | removeKeys |
| 42 | `test_clearAll` | clearAll |
| 43 | `test_clearAll_keepSpace` | clearAll(keepSpace) |
| 44 | `test_allKeys` | allKeys |
| 45 | `test_allKeys_filterExpire` | allKeys(filterExpire) |
| 46 | `test_sync` | sync |
| 47 | `test_trim` | trim |
| 48 | `test_clearMemoryCache` | clearMemoryCache |
| 49 | `test_synchronized` | synchronized |
| 50 | `test_synchronized_returnValue` | synchronized |
| 51 | `test_synchronized_throw` | synchronized（异常传播） |
| 52 | `test_cryptKey_default` | cryptKey |
| 53 | `test_rekey_encrypt_decrypt` | rekey, cryptKey |
| 54 | `test_rekey_aes256` | rekey(aes256) |
| 55 | `test_checkResetCryptKey` | checkResetCryptKey |
| 56 | `test_enableDisableAutoKeyExpire` | enableAutoKeyExpire, disableAutoKeyExpire |
| 57 | `test_enableDisableCompareBeforeSet` | enableCompareBeforeSet, disableCompareBeforeSet |
| 58 | `test_importFrom` | importFrom |
| 59 | `test_emptyKey` | setString, getInt32, containsKey |
| 60 | `test_closedInstance` | close 后全部读写查 |
| 61 | `test_multiInstance_isolation` | instanceWithId, set/get |
| 62 | `test_rep_allKeys_keyWithComma` | allKeys（含逗号 key） |
| 63 | `test_rep_removeKeys_keyWithComma` | removeKeys（含逗号 key） |
| 64 | `test_rep_setString_emptyValue` | setString/getString（空串） |
| 65 | `test_rep_rekey_highBytes` | rekey/cryptKey（高字节+0x00 拒绝） |
| 66 | `test_rep_setClosed_returnsFalse` | set* close 后返回 false |
| 67 | `test_rep_checkResetCryptKey_nulRejected` | checkResetCryptKey（0x00 抛异常） |
| 68 | `test_rep_checkResetCryptKey_unencryptedRejected` | checkResetCryptKey（未加密拒绝） |
| 69 | `test_rep_factoryCryptKey_nulRejected` | 工厂 cryptKey（0x00 抛异常） |
| 70 | `test_rep_removeKeys_multibyte` | removeKeys（多字节 key） |
| 71 | `test_rep_getString_concurrentDelete` | getString（删除后返回默认值） |
| 72 | `test_defaultInstance_noArg` | defaultInstance() |
| 73 | `test_allTypes_roundtrip` | 全部读写方法 |
| 74 | `test_expire_auto_enable_all_types` | enableAutoKeyExpire（全类型过期） |
| 75 | `test_expire_lazy_read_path` | 过期 key 惰性读取 |
