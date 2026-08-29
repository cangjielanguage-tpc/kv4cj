# MMKV C API 参考手册

**版本**: 2.4.0 | **协议**: BSD 3-Clause | **作者**: Piao GuanYu, 2026

---

## 目录

| 章节 | 函数数 |
|------|--------|
| 1. [初始化](#1-初始化) | 2 |
| 2. [实例管理](#2-实例管理) | 4 |
| 3. [写入](#3-写入) | 20 |
| 4. [读取](#4-读取) | 10 |
| 5. [查询](#5-查询) | 5 |
| 6. [遍历](#6-遍历) | 2 |
| 7. [删除](#7-删除) | 3 |
| 8. [生命周期](#8-生命周期) | 3 |
| 9. [锁](#9-锁) | 3 |
| 10. [加密](#10-加密) | 3 |
| 11. [过期](#11-过期) | 2 |
| 12. [写入优化](#12-写入优化) | 2 |
| 13. [导入](#13-导入) | 1 |
| 14. [备份与恢复](#14-备份与恢复) | 4 |
| 15. [文件工具](#15-文件工具) | 5 |
| 16. [命名空间](#16-命名空间) | 1 |
| 17. [退出](#17-退出) | 1 |

**总计**: 68 个函数

---

## 错误处理约定

| 场景 | 行为 |
|------|------|
| `handle` 为 NULL | 写入返回 0；读取返回默认值；其他无操作 |
| `key` 为 NULL 或空 | 写入返回 0；读取返回默认值；其他无操作 |
| key 不存在 | 读取返回 `default_value`；`mmkv_get_bytes` 返回 NULL |
| 文件损坏 | 写入返回 0；读取返回默认值 |
| 磁盘满 | 写入返回 0 |
| malloc 失败 | `mmkv_get_bytes` 返回 NULL；`mmkv_all_keys` 返回 0 |

---

## 1. 初始化

### `mmkv_version()`

```c
const char *mmkv_version(void);
```

获取 MMKV 版本号。

- **返回值**: 版本号字符串（如 `"v2.4.0"`），MMKV 内部持有，不可 `free`。

---

### `mmkv_initialize()`

```c
const char *mmkv_initialize(const char *root_dir, int log_level);
```

初始化 MMKV，**必须在所有其他操作之前调用一次**。

| 参数 | 说明 |
|------|------|
| `root_dir` | 数据文件存储根目录（绝对路径）。为 NULL 时返回 NULL。 |
| `log_level` | 日志级别，取值 `MMKV_LOG_DEBUG` ~ `MMKV_LOG_NONE`。 |
| **返回值** | 规范化后的根目录路径（MMKV 内部持有，不可 `free`）。 |

> 多次调用是安全的，后续调用会被忽略。

---

## 2. 实例管理

### `MMKVOptions` 结构体

```c
typedef struct MMKVOptions {
    int         mode;                 /* MMKV_MODE_* 标志位组合      */
    const char *crypt_key;           /* AES 密钥，NULL = 不加密      */
    int         aes256;              /* 0 = AES-128, 1 = AES-256    */
    const char *root_path;           /* 自定义路径，NULL = 全局默认   */
    size_t      expected_capacity;  /* 初始文件容量（字节）          */
    int         enable_key_expire;  /* -1 = 不设置, 0 = 关闭, 1 = 开启 */
    uint32_t    expired_in_seconds; /* 全局过期时间（秒）            */
    int         enable_compare_before_set; /* 写入前比较             */
    int         recover_strategy;   /* MMKV_ON_ERROR_* 恢复策略     */
    uint32_t    item_size_limit;    /* 单个 KV 对最大字节数          */
} MMKVOptions;
```

默认初始化: `MMKV_OPTIONS_INIT`

---

### `mmkv_default_instance()`

```c
MMKVHandle mmkv_default_instance(const MMKVOptions *options);
```

获取全局默认 MMKV 实例。

| 参数 | 说明 |
|------|------|
| `options` | 创建选项，NULL 表示全部使用默认值。 |
| **返回值** | MMKV 实例句柄。options 非法时仍返回有效句柄（使用默认配置）。 |

---

### `mmkv_instance_with_id()`

```c
MMKVHandle mmkv_instance_with_id(const char *mmap_id, const MMKVOptions *options);
```

根据唯一 ID 获取或创建 MMKV 实例。

| 参数 | 说明 |
|------|------|
| `mmap_id` | 实例唯一标识（如 `"com.example.app.config"`），不能为空。为空时返回 NULL。 |
| `options` | 创建选项，NULL 表示全部使用默认值。 |
| **返回值** | MMKV 实例句柄。 |

> 同一 `mmap_id` 重复调用返回同一实例（引用计数）。

---

### `mmkv_close()`

```c
void mmkv_close(MMKVHandle handle);
```

关闭 MMKV 实例并释放资源。关闭后不能再使用该 handle。handle 为 NULL 时无操作。

---

### `mmkv_mmap_id()`

```c
const char *mmkv_mmap_id(MMKVHandle handle);
```

获取实例的 mmap ID。

- **返回值**: mmap ID 字符串（MMKV 内部持有，不可 `free`）；handle 为 NULL 时返回 NULL。

---

## 3. 写入

> 所有写入函数成功返回 **1**，失败返回 **0**。  
> 失败原因：handle 为 NULL、key 为空、文件损坏、磁盘满。  
> `_expire` 变体额外接受 `expire_seconds` 参数（0 = 永不过期）。

### 布尔

| 函数 |
|------|
| `int mmkv_set_bool(MMKVHandle, const char*, int)` |
| `int mmkv_set_bool_expire(MMKVHandle, const char*, int, uint32_t)` |

### 32位整数

| 函数 |
|------|
| `int mmkv_set_int32(MMKVHandle, const char*, int32_t)` |
| `int mmkv_set_int32_expire(MMKVHandle, const char*, int32_t, uint32_t)` |

### 32位无符号整数

| 函数 |
|------|
| `int mmkv_set_uint32(MMKVHandle, const char*, uint32_t)` |
| `int mmkv_set_uint32_expire(MMKVHandle, const char*, uint32_t, uint32_t)` |

### 64位整数

| 函数 |
|------|
| `int mmkv_set_int64(MMKVHandle, const char*, int64_t)` |
| `int mmkv_set_int64_expire(MMKVHandle, const char*, int64_t, uint32_t)` |

### 64位无符号整数

| 函数 |
|------|
| `int mmkv_set_uint64(MMKVHandle, const char*, uint64_t)` |
| `int mmkv_set_uint64_expire(MMKVHandle, const char*, uint64_t, uint32_t)` |

### 单精度浮点

| 函数 |
|------|
| `int mmkv_set_float(MMKVHandle, const char*, float)` |
| `int mmkv_set_float_expire(MMKVHandle, const char*, float, uint32_t)` |

### 双精度浮点

| 函数 |
|------|
| `int mmkv_set_double(MMKVHandle, const char*, double)` |
| `int mmkv_set_double_expire(MMKVHandle, const char*, double, uint32_t)` |

### 字符串

| 函数 | 说明 |
|------|------|
| `int mmkv_set_string(handle, key, value)` | 写入字符串。`value` 为 NULL 时删除该 key。 |
| `int mmkv_set_string_expire(handle, key, value, expire_seconds)` | 带过期时间。 |

### 二进制数据

| 函数 | 说明 |
|------|------|
| `int mmkv_set_bytes(handle, key, data, length)` | 写入二进制数据。`data` 为 NULL 或 `length`=0 时删除该 key。数据在返回前被复制，调用方可立即释放原 buffer。 |
| `int mmkv_set_bytes_expire(handle, key, data, length, expire_seconds)` | 带过期时间。 |

---

## 4. 读取

> 基本类型：key 存在时返回存储的值，不存在时返回 `default_value`。  
> 字符串/二进制：返回实际长度或 NULL。

### 基本类型

| 函数 | 返回类型 |
|------|----------|
| `int mmkv_get_bool(handle, key, default_value)` | `int` (0 或 1) |
| `int32_t mmkv_get_int32(handle, key, default_value)` | `int32_t` |
| `uint32_t mmkv_get_uint32(handle, key, default_value)` | `uint32_t` |
| `int64_t mmkv_get_int64(handle, key, default_value)` | `int64_t` |
| `uint64_t mmkv_get_uint64(handle, key, default_value)` | `uint64_t` |
| `float mmkv_get_float(handle, key, default_value)` | `float` |
| `double mmkv_get_double(handle, key, default_value)` | `double` |

### `mmkv_get_string()`

```c
size_t mmkv_get_string(MMKVHandle handle, const char *key, char *buffer, size_t buffer_size);
```

| 参数 | 说明 |
|------|------|
| `buffer` | 输出缓冲区。可为 NULL 仅查询所需长度。 |
| `buffer_size` | 缓冲区大小（**含** `'\0'` 终止符）。 |
| **返回值** | 写入 buffer 的字符数（**不含** `'\0'`），key 不存在返回 0。buffer 为 NULL 时仍返回所需长度。 |

> buffer 太小时字符串会被截断，确保 `buffer_size >= 返回值 + 1`。

### `mmkv_get_bytes()`

```c
void *mmkv_get_bytes(MMKVHandle handle, const char *key, size_t *out_length);
```

| 参数 | 说明 |
|------|------|
| `out_length` | 输出：数据长度（字节）。 |
| **返回值** | 堆分配的缓冲区指针，调用方负责 `free()`。key 不存在返回 NULL。 |

> 即使返回非 NULL，`*out_length` 也可能为 0（key 存在但值为空）。

---

## 5. 查询

### `mmkv_contains_key()`

```c
int mmkv_contains_key(MMKVHandle handle, const char *key);
```

检查 key 是否存在，存在返回 1，否则返回 0。

---

### `mmkv_count()`

```c
size_t mmkv_count(MMKVHandle handle, int filter_expire);
```

| 参数 | 说明 |
|------|------|
| `filter_expire` | 1 = 排除已过期的 key；0 = 包含全部。 |
| **返回值** | key 总数。 |

> `filter_expire=1` 时会遍历所有 key 检查过期，可能有性能开销。

---

### `mmkv_total_size()`

```c
size_t mmkv_total_size(MMKVHandle handle);
```

获取文件总大小（字节），包含无效空间。

---

### `mmkv_actual_size()`

```c
size_t mmkv_actual_size(MMKVHandle handle);
```

获取有效数据大小（字节）。

---

### `mmkv_value_size()`

```c
size_t mmkv_value_size(MMKVHandle handle, const char *key, int actual_size);
```

| 参数 | 说明 |
|------|------|
| `actual_size` | 1 = 返回实际占用；0 = 返回系统分配大小。 |
| **返回值** | 该 key 的 value 占用空间（字节）。 |

---

## 6. 遍历

### `mmkv_all_keys()`

```c
size_t mmkv_all_keys(MMKVHandle handle, int filter_expire, char ***out_keys, uint32_t **out_lengths);
```

| 参数 | 说明 |
|------|------|
| `out_keys` | 输出：key 字符串数组（调用 `mmkv_free_keys` 释放）。 |
| `out_lengths` | 输出：每个 key 的长度数组（调用 `mmkv_free_keys` 释放）。 |
| **返回值** | key 数量，无 key 返回 0。 |

> **重要**: key **不是**以 `'\0'` 结尾的 C 字符串！必须使用 `out_lengths[i]` 确定每个 key 的长度。

---

### `mmkv_free_keys()`

```c
void mmkv_free_keys(char **keys, uint32_t *lengths, size_t count);
```

释放 `mmkv_all_keys()` 返回的内存。

---

## 7. 删除

### `mmkv_remove_key()`

```c
void mmkv_remove_key(MMKVHandle handle, const char *key);
```

删除指定 key。key 不存在时无操作。

### `mmkv_remove_keys()`

```c
void mmkv_remove_keys(MMKVHandle handle, const char **keys, const uint32_t *lengths, size_t count);
```

批量删除 key。

### `mmkv_clear_all()`

```c
void mmkv_clear_all(MMKVHandle handle, int keep_space);
```

| 参数 | 说明 |
|------|------|
| `keep_space` | 1 = 保留文件空间（更快）；0 = 释放空间。 |

---

## 8. 生命周期

### `mmkv_sync()`

```c
void mmkv_sync(MMKVHandle handle, int sync_flag);
```

| 参数 | 说明 |
|------|------|
| `sync_flag` | 1 = 同步写入（立即刷盘）；0 = 异步写入（由 OS 调度）。 |

> MMKV 使用 mmap，OS 会自动回写；通常无需手动调用。

### `mmkv_trim()`

```c
void mmkv_trim(MMKVHandle handle);
```

压缩文件，回收已删除数据的空间。大量删除后调用可减小文件体积。

### `mmkv_clear_memory_cache()`

```c
void mmkv_clear_memory_cache(MMKVHandle handle);
```

清除内存缓存，之后访问会从文件重新加载。

---

## 9. 锁

跨线程/跨进程互斥。

### `mmkv_lock()`

```c
void mmkv_lock(MMKVHandle handle);
```

获取独占锁（**阻塞**等待）。多进程模式下为跨进程锁。

### `mmkv_unlock()`

```c
void mmkv_unlock(MMKVHandle handle);
```

释放独占锁。

### `mmkv_try_lock()`

```c
int mmkv_try_lock(MMKVHandle handle);
```

尝试获取独占锁（**非阻塞**，立即返回）。

- **返回值**: 1 = 获取成功；0 = 已被其他线程/进程持有。

---

## 10. 加密

### `mmkv_crypt_key()`

```c
const char *mmkv_crypt_key(MMKVHandle handle, size_t *out_length);
```

获取当前加密密钥。

| 参数 | 说明 |
|------|------|
| `out_length` | 输出：密钥长度（0 表示未加密）。 |
| **返回值** | 密钥指针（MMKV 内部持有，不可 free）。未加密返回 NULL。 |

### `mmkv_rekey()`

```c
int mmkv_rekey(MMKVHandle handle, const char *key, size_t length, int aes256);
```

修改或移除加密。

| 参数 | 说明 |
|------|------|
| `key` | 新密钥。NULL 或 `length`=0 表示移除加密。 |
| `length` | 密钥长度（AES-128 = 16, AES-256 = 32）。 |
| `aes256` | 1 = AES-256, 0 = AES-128。 |
| **返回值** | 成功返回 1。首次设置密钥会触发全量重写加密。 |

### `mmkv_check_reset_crypt_key()`

```c
void mmkv_check_reset_crypt_key(MMKVHandle handle, const char *key, size_t length, int aes256);
```

同步加密密钥。用于多进程场景，当其他进程修改了密钥后调用。

---

## 11. 过期

### `mmkv_enable_auto_key_expire()`

```c
int mmkv_enable_auto_key_expire(MMKVHandle handle, uint32_t expire_seconds);
```

启用全局 key 自动过期。

| 参数 | 说明 |
|------|------|
| `expire_seconds` | 全局过期秒数（0 = 按 key 单独设置）。 |
| **返回值** | 成功返回 1。 |

### `mmkv_disable_auto_key_expire()`

```c
int mmkv_disable_auto_key_expire(MMKVHandle handle);
```

关闭自动过期。

---

## 12. 写入优化

### `mmkv_enable_compare_before_set()`

```c
void mmkv_enable_compare_before_set(MMKVHandle handle);
```

启用"写入前比较"：若新值与已存储值相同则跳过写入，减少文件膨胀。

### `mmkv_disable_compare_before_set()`

```c
void mmkv_disable_compare_before_set(MMKVHandle handle);
```

关闭"写入前比较"。

---

## 13. 导入

### `mmkv_import_from()`

```c
size_t mmkv_import_from(MMKVHandle handle, MMKVHandle src);
```

将 src 实例的所有 KV 数据导入到 handle 实例。

- **返回值**: 成功导入的数量。

---

## 14. 备份与恢复

### `mmkv_backup_one()`

```c
int mmkv_backup_one(const char *mmap_id, const char *dst_dir, const char *root_path);
```

备份单个实例到指定目录。

| 参数 | 说明 |
|------|------|
| `root_path` | 实例所在根目录，NULL 表示使用全局根目录。 |
| **返回值** | 成功返回 1。源文件不存在时返回 0。 |

### `mmkv_restore_one()`

```c
int mmkv_restore_one(const char *mmap_id, const char *src_dir, const char *root_path);
```

从备份目录恢复单个实例。

### `mmkv_backup_all()`

```c
size_t mmkv_backup_all(const char *dst_dir);
```

备份所有实例。返回成功备份的数量。

### `mmkv_restore_all()`

```c
size_t mmkv_restore_all(const char *src_dir);
```

恢复所有实例。返回成功恢复的数量。

---

## 15. 文件工具

| 函数 | 说明 |
|------|------|
| `int mmkv_is_file_valid(mmap_id, root_path)` | 检查 MMKV 文件是否有效（非损坏）。 |
| `int mmkv_check_exist(mmap_id, root_path)` | 检查 MMKV 文件是否存在。 |
| `int mmkv_remove_storage(mmap_id, root_path)` | 删除 MMKV 实例的存储文件（数据文件 + CRC 元文件）。如已打开会先自动关闭。 |
| `int mmkv_is_multi_process(handle)` | 实例是否为多进程模式。 |
| `int mmkv_is_read_only(handle)` | 实例是否为只读模式。 |

---

## 16. 命名空间

### `mmkv_name_space()`

```c
int mmkv_name_space(const char *root_path);
```

注册一个命名空间（自定义根目录）。之后通过 `mmkv_instance_with_id` 使用该 `root_path` 的实例都会存储在该目录下。

- **返回值**: 成功返回 1。`root_path` 为空时返回 0。

---

## 17. 退出

### `mmkv_on_exit()`

```c
void mmkv_on_exit(void);
```

应用退出时调用，释放所有全局资源。不调用也可以，OS 会回收资源。调用后不应再使用任何 MMKV 功能。

---

## 常量参考

### 模式标志

| 宏 | 值 | 说明 |
|----|-----|------|
| `MMKV_MODE_SINGLE_PROCESS` | `1 << 0` | 单进程模式 |
| `MMKV_MODE_MULTI_PROCESS`  | `1 << 1` | 多进程模式 |
| `MMKV_MODE_READ_ONLY`      | `1 << 5` | 只读模式 |

### 日志级别

| 宏 | 值 | 说明 |
|----|-----|------|
| `MMKV_LOG_DEBUG`   | 0 | 调试 |
| `MMKV_LOG_INFO`    | 1 | 信息（默认） |
| `MMKV_LOG_WARNING` | 2 | 警告 |
| `MMKV_LOG_ERROR`   | 3 | 错误 |
| `MMKV_LOG_NONE`    | 4 | 关闭所有日志 |

### 恢复策略

| 宏 | 值 | 说明 |
|----|-----|------|
| `MMKV_ON_ERROR_DISCARD` | 0 | 出错时丢弃数据 |
| `MMKV_ON_ERROR_RECOVER` | 1 | 出错时尝试恢复 |

### 其他

| 宏 | 值 | 说明 |
|----|-----|------|
| `MMKV_EXPIRE_NEVER` | 0 | 永不过期 |
| `MMKV_OPTIONS_INIT` | `{...}` | `MMKVOptions` 默认初始化值 |

---

## 快速开始

```c
#include "mmkv_c.h"

int main() {
    /* 1. 初始化 */
    mmkv_initialize("/data/storage/mmkv", MMKV_LOG_INFO);

    /* 2. 获取默认实例 */
    MMKVHandle kv = mmkv_default_instance(NULL);

    /* 3. 存储数据 */
    mmkv_set_string(kv, "name", "张三");
    mmkv_set_int32(kv, "age", 25);
    mmkv_set_bool(kv, "verified", 1);

    /* 4. 读取数据 */
    char name[64];
    mmkv_get_string(kv, "name", name, sizeof(name));  /* → "张三" */
    int age = mmkv_get_int32(kv, "age", 0);            /* → 25 */
    int verified = mmkv_get_bool(kv, "verified", 0);   /* → 1 */

    /* 5. 清理 */
    mmkv_close(kv);
    mmkv_on_exit();
    return 0;
}
```
