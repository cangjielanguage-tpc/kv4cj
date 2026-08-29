# kv4cj_hybrid 内部设计说明

**版本**: 1.0.0 | **适用对象**: 库维护者 | **协议**: BSD 3-Clause

> 本文档记录 Cangjie/ArkTS 源码中**不面向终端开发者**的安全不变量与设计约束。
> 这些约束一旦被违反，将触发 SIGSEGV/UAF 等进程级崩溃，且无编译期检查可拦截。
> 终端开发者向的 API 契约见 [arkts_api_reference_cn.md](arkts_api_reference_cn.md)。

---

## 目录

1. [实例注册表与引用计数](#1-实例注册表与引用计数)
2. [release 不调用 C 层 mmkv_close](#2-release-不调用-c-层-mmkv_close)
3. [removeStorage 的失效顺序](#3-removestorage-的失效顺序)
4. [过期自动启用契约](#4-过期自动启用契约)
5. [加密密钥 0x00 截断约束](#5-加密密钥-0x00-截断约束)
6. [checkResetCryptKey 前置条件守卫](#6-checkresetcryptkey-前置条件守卫)
7. [跨 JS 边界编解码约定](#7-跨-js-边界编解码约定)
8. [safeBridge 异常兜底边界](#8-safebridge-异常兜底边界)

---

## 1. 实例注册表与引用计数

**位置**: `mmkv.cj` — `MMKV` 类静态成员 `_byKey` / `_byRid` / `_nextRid`

**约束**: Cangjie 层是底层 MMKV 对象生命周期的唯一管理者。C 层 `g_instanceDic` 无引用计数，`mmkv_close` / `mmkv_remove_storage` 会立即 `delete` 底层对象。

**风险**: 若多个 Cangjie 对象持同一 handle，一个 close/removeStorage 会让其余 handle 悬垂 → UAF 崩溃。

**设计**: 注册表按 mmapKey 去重：
- 同一 mmapId 重复获取返回同一 Cangjie 对象，引用计数 +1
- close 递减引用计数，归零才调 `_forceCloseHandle`（仅标记关闭 + 置空 handle，**不**调 C 层析构，见 §2）
- removeStorage 强制失效该 mmapKey 的全部引用后再调 C 层删除（见 §3）

文档承诺「同一 mmapId 重复调用返回同一实例（引用计数管理）」由此兑现。**不可**移除注册表改为每次 `instanceWithId` 直接包装新对象——会立即引入 UAF。

---

## 2. release 不调用 C 层 mmkv_close

**位置**: `mmkv.cj` — `MMKV.release(rid)`

**约束**: 引用计数归零时，release **不**调 C 层 `mmkv_close`。

**根因**: C 层 `MMKV::close()` 无引用计数——直接 `g_instanceDic->erase` + `delete this`（`erase` 仅从全局实例字典移除该 MMKV 指针条目，**不**擦除 key-value 数据）。引用计数是 kv4cj 在 Cangjie 侧用 `_byKey`/`_byRid` 的 `refCount` 实现的。若 release 归零时下传 `mmkv_close`，会破坏 API 契约「同一 mmapId 多次获取返回同一实例、最后一个 close 才真正释放」：A、B 共享同一底层实例（refCount=2），A 先 close（refCount→1）就 `delete this`，B 的 handle 立即悬垂，后续操作 UAF。故底层 C 对象的释放统一由 `onExit` / `removeStorage` 入口管理，release 仅在 Cangjie 侧标记关闭。

**设计**: release 归零只做 `_forceCloseHandle`（标记 `_closed` 拦截后续操作 + 置空 handle 防止残留调用误传悬垂指针给 C 层）。**不**下传到 C 层 `mmkv_close`。

**不可**在 release 归零分支补 `mmkv_close(handle)`——会破坏引用计数契约，让仍持有该实例的其他对象悬垂。

---

## 3. removeStorage 的失效顺序

**位置**: `mmkv.cj` — `MMKV.removeStorage(mmapId)`

**约束**: removeStorage 必须**先**失效该 mmapId 的全部 Cangjie 引用，**再**调 C 层 `mmkv_remove_storage`。

**根因**: C 层 `MMKV::removeStorage` 会先 `g_instanceDic` 查找该实例并调其 `close()`（= `delete this`，见 §2），再 `deleteFile`。若不先失效，仍持有该 handle 的 Cangjie 对象会变成悬垂指针，后续操作 UAF 崩溃。

**设计**: `invalidateKey(mmapId)` 先从 `_byKey` / `_byRid` 移除条目（无论 refCount 多少）并 `_forceCloseHandle`，然后才调 C 层 `mmkv_remove_storage`。

**不可**调换顺序或省略 `invalidateKey`——会立即 UAF。

---

## 4. 过期自动启用契约

**位置**: `mmkv.cj` — `MMKV.ensureExpireEnabled()` / `_expireEnabled`

**约束**: C 库 `mmkv_*_expire` 变体要求实例已 `enableAutoKeyExpire`，否则触发断言崩溃：

```c
assert(expireDuration == ExpireNever && "setting expire duration without calling enableAutoKeyExpire() first")
```

**设计**: 调用 `_expire` 写入前，若实例未启用过期，自动 `enableAutoKeyExpire(0)`。参数 0 = `ExpireNever`，语义为「逐 key 单独设置过期」——会启用过期管理机制，但全局扫描时任何 key 的过期时间均为「永不」，不会被淘汰。`_expireEnabled` 缓存启用状态避免重复调用；该缓存是双向的——`disableAutoKeyExpire` 成功后复位为 `false`，之后再次传入 `expireSeconds > 0` 会经 `ensureExpireEnabled` 重新启用。

**不可**移除 `ensureExpireEnabled` 直接传 `expireSeconds > 0` 给 `_expire` 变体——未启用过期的实例会触发 C 层 assert 崩溃。

---

## 5. 加密密钥 0x00 截断约束

**位置**: `mmkv.cj` — `rekey` / `checkResetCryptKey`；`mmkv_types.cj` — `buildCOptions`；`MMKV.ets` — `cryptKeyContainsNul` / `rekey` / `checkResetCryptKey` / `optionsToNative`

**约束**: 加密密钥**不得包含 `0x00` 字节**。

**根因**: 截断不在 CSV 通道（CSV 对字节值是纯 ASCII 数字，往返无损），而在 C++ 上游 `MMKV::cryptKey()`——用 `strnlen(key, AES256_KEY_LEN)` 取长度，遇密钥内 `0x00` 截断。这是 Tencent 上游原始行为（已核对 github.com/Tencent/MMKV），非本项目 bug。0x00 密钥属越界输入：可写入（AESCrypt 拷贝/加密正确），但 `cryptKey()` 取回被 strnlen 截断 → 静默数据不一致。

**设计**（双层保险，与上游对齐，零 C++ 改动）:
- Cangjie 侧 `rekey` / `checkResetCryptKey` / `buildCOptions` 检测 0x00 并拒绝
- ArkTS 侧 `cryptKeyContainsNul` 镜像同一校验，提前给出友好错误

**返回值约定**:
- `rekey` 含 0x00 → 返回 `false`（操作不执行，原密钥不变）
- `checkResetCryptKey` 含 0x00 → 抛 `MMKVException`（该方法无返回值，调用方应 try/catch）
- 工厂 `MMKVOptions.cryptKey` 含 0x00 → 抛 `MMKVException`，实例不会被创建

**不可**移除任何一层的 0x00 校验——会让 0x00 密钥下传到 C 层，产生「写入成功但取回被截断」的静默数据不一致。

---

## 6. checkResetCryptKey 前置条件守卫

**位置**: `mmkv.cj` — `checkResetCryptKey`；`MMKV.ets` — `checkResetCryptKey`

**约束**: `checkResetCryptKey(非空key)` 的设计前提是「文件磁盘上已加密」（上游 `MMKV.h` 注释：用于其他进程 reKey 后本进程同步密钥，不做加解密）。

**根因**: 对未加密实例（`m_crypter==nullptr`）传非空 key，C 层会先 `new AESCrypt` 把 `m_crypter` 设成新密钥，再 `checkLoadData`。若实例尚未首次加载（`m_needLoadFromFile==true`），则进入 `loadFromFile`，在 `if (m_crypter)` 分支用新密钥去**解密磁盘上的明文**——密钥/文件状态错配，`decodeMap` 解析出的乱码 protobuf 会触发崩溃（畸形的 length 字段 → 巨量分配 `bad_alloc`，或越界读 `SIGSEGV`，具体取决于乱码内容，非必然 SIGSEGV）。已加载实例（`m_needLoadFromFile==false`）走多进程 meta 检查分支，未必重新 `loadFromFile`，但守卫对两类实例统一生效。

**设计**: 检测到实例未加密（`cryptKey()` 返空）且传入非空密钥时，桥接层直接拒绝并抛异常降级，不再下传 C 层。空 key 不受守卫影响（移除密钥语义，对未加密实例无意义但不崩）。

**语义**: 明文→密文转换该用 `rekey`（它先按明文加载再 fullWriteback 加密）。`checkResetCryptKey` 仅用于已加密实例的跨进程密钥同步。

**不可**移除该守卫——未加密实例 + 非空 key 会用密钥解明文，触发 `bad_alloc` 或 `SIGSEGV` 杀进程。

---

## 7. 跨 JS 边界编解码约定

**位置**: `mmkv_bridge.cj` — `csvToBytes` / `bytesToCsv` / `stringsToCsv` / `csvToStrings`；`MMKV.ets` — `uint8ArrayToCsv` / `csvToUint8Array` / `strArrayToCsv` / `csvToStrArray`

**约束**: ArkTS↔Cangjie 间 `Array<UInt8>` 与 `Array<String>` 不直接传，用字符串编码传输。两侧必须镜像实现同一编解码。

**Bytes**: 用逗号分隔的十进制数字串（`"128,0,255"`）。字节值 0..255 均为纯 ASCII 数字，无嵌入 NUL/逗号，编解码无损。

**String[]**: 用转义编码。分隔符 `,`（0x2C），转义符 `\`（0x5C）。
- key 内每个 `\` → `\\`，每个 `,` → `\,`
- key 间用单个 `,` 分隔
- `\`（0x5C）与 `,`（0x2C）是 ASCII 单字节，UTF-8 多字节序列内绝不出现在首字节，故 ArkTS 按字符扫描与 Cangjie 按字节扫描一致
- 空数组 = `""`

**不可**改一侧编码而不改另一侧——会立即破坏 Bytes/String[] 往返（含逗号 key 被拆分、多字节 key 截断）。

---

## 8. safeBridge 异常兜底边界

**位置**: `mmkv_bridge.cj` — `safeBridge`

**约束**: `safeBridge` 仅用于 `bridge_*`（桥接层）。Cangjie 业务 API / ArkTS API 不在此范围。

**目的**: bridge 函数若在 Cangjie 侧抛 `Exception`，异常会传到 ArkTS 运行时——但 ArkTS 的 `try/catch` **catch 不到 Cangjie 的 `Exception`**（跨 VM 不做异常 marshaling），异常会以未处理形式中断调用，进程可能 crash，而 Hilog 里的异常栈信息会被截断或丢失，开发者无法据此分析。safeBridge 的职责是在异常传到 ArkTS 之前，先在 Cangjie 侧 `catch` 住，把 API 名 + `toString` + 逐帧异常栈完整写进 Hilog，再 `throw e` 重抛原异常（不吞、不换类型）。

**设计**: body 抛 `Exception` 子类 → `Hilog.error` 打 API 名 + toString → 逐帧 `getStackTrace` 写入 Hilog → `throw e` 重抛。ArkTS 不需要也无法 catch 重抛的异常；safeBridge 保证的是「Hilog 里有完整异常栈可查」，而非「ArkTS 能结构化处理错误」。

**边界**:
- **不**覆盖仓颉 `Error` 根（`catch(e:Exception)` 兜不住，自然上抛）
- **不**覆盖 C 层信号（SIGSEGV 等，无法 try/catch）
- body 闭包内**禁止**捕获 `var` 变量（仓颉限制：捕获 var 的闭包不能作实参）——现有 bridge 函数局部变量均为 `let`，维持即可

**不可**扩大 safeBridge 覆盖范围到业务层，或在 body 内捕获 var——前者会吞掉非异常错误，后者会编译失败。

---

> 本文档随源码演进同步更新。新增安全不变量时，必须在此记录其位置、根因与「不可」边界。
