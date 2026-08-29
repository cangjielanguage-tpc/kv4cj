/*
 * Tencent is pleased to support the open source community by making
 * MMKV available.
 *
 * Copyright (C) 2024 THL A29 Limited, a Tencent company.
 * All rights reserved.
 *
 * C API wrapper by Piao GuanYu, 2026.
 *
 * Licensed under the BSD 3-Clause License (the "License"); you may not use
 * this file except in compliance with the License. You may obtain a copy of
 * the License at
 *
 *       https://opensource.org/licenses/BSD-3-Clause
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

#ifndef MMKV_C_API_H
#define MMKV_C_API_H

#include <stdbool.h>
#include <stdint.h>
#include <stddef.h>

/* ── symbol visibility ─────────────────────────────────────────────── */
#if defined(_WIN32)
    #define MMKV_C_API __declspec(dllexport)
#else
    #define MMKV_C_API __attribute__((visibility("default")))
#endif

#ifdef __cplusplus
extern "C" {
#endif

/* ═══════════════════════════════════════════════════════════════════
 * MMKV C API — 纯 C 接口封装
 * Pure C wrapper for the MMKV key-value storage library.
 *
 * 所有函数均线程安全，支持多进程并发访问。
 * All functions are thread-safe and support multi-process access.
 *
 * 错误处理约定 / Error handling convention:
 *   - 写入函数返回 1(成功) / 0(失败)
 *     Write functions return 1 (success) / 0 (failure)
 *   - 读取函数返回默认值（如果 key 不存在）
 *     Read functions return the default value if key not found
 *   - 指针参数为 NULL 时函数安全返回，不会崩溃
 *     NULL pointer parameters are handled safely, no crash
 * ═══════════════════════════════════════════════════════════════════ */

/* ── opaque handle ───────────────────────────────────────────────── */
/** @brief MMKV 实例句柄（不透明指针）/ MMKV instance handle (opaque pointer) */
typedef void *MMKVHandle;

/* ── mode flags ──────────────────────────────────────────────────── */
#define MMKV_MODE_SINGLE_PROCESS  (1 << 0)  /**< 单进程模式 / single process */
#define MMKV_MODE_MULTI_PROCESS   (1 << 1)  /**< 多进程模式 / multi process   */
#define MMKV_MODE_READ_ONLY       (1 << 5)  /**< 只读模式   / read only      */

/* ── log level ───────────────────────────────────────────────────── */
#define MMKV_LOG_DEBUG    0  /**< 调试 / debug     */
#define MMKV_LOG_INFO     1  /**< 信息 / info      */
#define MMKV_LOG_WARNING  2  /**< 警告 / warning   */
#define MMKV_LOG_ERROR    3  /**< 错误 / error     */
#define MMKV_LOG_NONE     4  /**< 关闭 / disabled  */

/* ── recover strategy ────────────────────────────────────────────── */
#define MMKV_ON_ERROR_DISCARD  0  /**< 出错丢弃 / discard on error */
#define MMKV_ON_ERROR_RECOVER  1  /**< 出错恢复 / recover on error */

/* ── expire ──────────────────────────────────────────────────────── */
#define MMKV_EXPIRE_NEVER  0       /**< 永不过期 / never expire */

/* ═══════════════════════════════════════════════════════════════════
 * 初始化 / Initialization
 * ═══════════════════════════════════════════════════════════════════ */

/**
 * @brief  [CN] 获取 MMKV 版本号。
 *         [EN] Get the MMKV version string.
 *
 * @return [CN] 版本号字符串（如 "v2.4.0"），MMKV 内部持有，不可 free。
 *         [EN] Version string (e.g. "v2.4.0"), owned by MMKV, do not free.
 */
MMKV_C_API const char *mmkv_version(void);

/**
 * @brief  [CN] 初始化 MMKV，必须在所有其他操作之前调用一次。
 *         [EN] Initialize MMKV. Must be called once before any other operation.
 *
 * @param root_dir  [CN] 数据文件存储根目录（绝对路径）。
 *                  [EN] Root directory for data files (absolute path).
 * @param log_level [CN] 日志级别，取值 MMKV_LOG_DEBUG ~ MMKV_LOG_NONE。
 *                  [EN] Log level, from MMKV_LOG_DEBUG to MMKV_LOG_NONE.
 *
 * @return [CN] 规范化后的根目录路径（MMKV 内部持有，不可 free）；root_dir 为 NULL 时返回 NULL。
 *         [EN] Normalized root directory path (owned by MMKV, do not free);
 *               NULL if root_dir is NULL.
 *
 * @note   [CN] 多次调用是安全的，后续调用会被忽略。
 *         [EN] Safe to call multiple times; subsequent calls are ignored.
 */
MMKV_C_API const char *mmkv_initialize(const char *root_dir, int log_level);

/* ═══════════════════════════════════════════════════════════════════
 * 实例管理 / Instance Management
 * ═══════════════════════════════════════════════════════════════════ */

/**
 * @brief  [CN] MMKV 实例创建选项。
 *         [EN] Options for creating an MMKV instance.
 *
 * @field mode                 [CN] 进程模式，MMKV_MODE_* 标志位组合。
 *                             [EN] Process mode, bitwise OR of MMKV_MODE_* flags.
 * @field crypt_key            [CN] AES 加密密钥（NULL = 不加密，长度 16 或 32 字节）。
 *                             [EN] AES encryption key (NULL = no encryption, 16 or 32 bytes).
 * @field aes256               [CN] 是否使用 AES-256（0 = AES-128, 1 = AES-256）。
 *                             [EN] Use AES-256 (0 = AES-128, 1 = AES-256).
 * @field root_path            [CN] 自定义存储路径（NULL = 使用全局默认路径）。
 *                             [EN] Custom storage path (NULL = global default).
 * @field expected_capacity    [CN] 初始文件容量（字节），0 = 使用默认值。
 *                             [EN] Initial file capacity in bytes, 0 = default.
 * @field enable_key_expire    [CN] 是否启用 key 过期（-1 = 不设置, 0 = 关闭, 1 = 开启）。
 *                             [EN] Enable key expiration (-1 = not set, 0 = off, 1 = on).
 * @field expired_in_seconds   [CN] 全局过期时间（秒），0 = 逐 key 单独设置。
 *                             [EN] Global expiration in seconds, 0 = per-key.
 * @field enable_compare_before_set [CN] 写入前是否比较（减少文件膨胀）。
 *                                   [EN] Compare before write (reduces file growth).
 * @field recover_strategy     [CN] 数据损坏恢复策略（MMKV_ON_ERROR_*）。
 *                             [EN] Data corruption recovery strategy (MMKV_ON_ERROR_*).
 * @field item_size_limit      [CN] 单个 KV 对最大字节数，0 = 无限制。
 *                             [EN] Max bytes per KV pair, 0 = unlimited.
 */
typedef struct MMKVOptions {
    int         mode;
    const char *crypt_key;
    int         aes256;
    const char *root_path;
    size_t      expected_capacity;
    int         enable_key_expire;
    uint32_t    expired_in_seconds;
    int         enable_compare_before_set;
    int         recover_strategy;
    uint32_t    item_size_limit;
} MMKVOptions;

/** @brief [CN] MMKVOptions 默认初始化值 / [EN] Default initializer for MMKVOptions */
#define MMKV_OPTIONS_INIT {          \
    MMKV_MODE_SINGLE_PROCESS,        \
    NULL, 0, NULL, 0,                \
    -1, 0,                           \
    0,                               \
    -1,                              \
    0 }

/**
 * @brief  [CN] 获取全局默认 MMKV 实例。
 *         [EN] Get the global default MMKV instance.
 *
 * @param options [CN] 创建选项（NULL = 全部使用默认值）。
 *                [EN] Creation options (NULL = all defaults).
 *
 * @return [CN] MMKV 实例句柄；options 非法时仍返回有效句柄（使用默认配置）。
 *         [EN] MMKV instance handle; valid handle even with invalid options (fallback to defaults).
 */
MMKV_C_API MMKVHandle mmkv_default_instance(const MMKVOptions *options);

/**
 * @brief  [CN] 根据唯一 ID 获取或创建 MMKV 实例。
 *         [EN] Get or create an MMKV instance by its unique ID.
 *
 * @param mmap_id [CN] 实例唯一标识（如 "com.example.app.config"），不能为空。
 *                [EN] Unique instance identifier (e.g. "com.example.app.config"), must not be empty.
 * @param options [CN] 创建选项（NULL = 全部使用默认值）。
 *                [EN] Creation options (NULL = all defaults).
 *
 * @return [CN] MMKV 实例句柄；mmap_id 为空时返回 NULL。
 *         [EN] MMKV instance handle; NULL if mmap_id is empty.
 *
 * @note   [CN] 同一 mmap_id 重复调用返回同一实例（引用计数）。
 *         [EN] Repeated calls with the same mmap_id return the same instance (reference counted).
 */
MMKV_C_API MMKVHandle mmkv_instance_with_id(const char *mmap_id, const MMKVOptions *options);

/**
 * @brief  [CN] 关闭 MMKV 实例并释放资源。关闭后不能再使用该 handle。
 *         [EN] Close the MMKV instance and release resources. Handle becomes invalid after this call.
 *
 * @param handle [CN] MMKV 实例句柄。为 NULL 时无操作。
 *               [EN] MMKV instance handle. No-op if NULL.
 */
MMKV_C_API void mmkv_close(MMKVHandle handle);

/**
 * @brief  [CN] 获取实例的 mmap ID。
 *         [EN] Get the mmap ID of an instance.
 *
 * @param handle [CN] MMKV 实例句柄。
 *               [EN] MMKV instance handle.
 *
 * @return [CN] mmap ID 字符串（MMKV 内部持有，不可 free）；handle 为 NULL 时返回 NULL。
 *         [EN] mmap ID string (owned by MMKV, do not free); NULL if handle is NULL.
 */
MMKV_C_API const char *mmkv_mmap_id(MMKVHandle handle);

/* ═══════════════════════════════════════════════════════════════════
 * 写入 / Write
 *
 * 命名规则 / Naming:
 *   mmkv_set_<type>         不带过期时间 / without expiration
 *   mmkv_set_<type>_expire  带过期时间   / with expiration
 *
 * 返回值 / Return:  1 = 成功 / success, 0 = 失败 / failure
 * 失败原因 / Failure: handle 为 NULL, key 为空, 文件损坏, 磁盘满
 * ═══════════════════════════════════════════════════════════════════ */

/**
 * @brief [CN] 写入 bool 值。  / [EN] Store a bool value.
 * @param handle [CN] 实例句柄 / [EN] instance handle
 * @param key    [CN] 键名     / [EN] key name
 * @param value  [CN] bool 值  / [EN] bool value
 * @return [CN] 成功返回 1 / [EN] 1 on success
 */
MMKV_C_API int mmkv_set_bool(MMKVHandle handle, const char *key, int value);
MMKV_C_API int mmkv_set_bool_expire(MMKVHandle handle, const char *key, int value, uint32_t expire_seconds);
/**< @param expire_seconds [CN] 过期秒数，0 = 永不过期 / [EN] expiry in seconds, 0 = never */

/**
 * @brief [CN] 写入 int32_t 值。 / [EN] Store an int32_t value.
 */
MMKV_C_API int mmkv_set_int32(MMKVHandle handle, const char *key, int32_t value);
MMKV_C_API int mmkv_set_int32_expire(MMKVHandle handle, const char *key, int32_t value, uint32_t expire_seconds);

/**
 * @brief [CN] 写入 uint32_t 值。 / [EN] Store a uint32_t value.
 */
MMKV_C_API int mmkv_set_uint32(MMKVHandle handle, const char *key, uint32_t value);
MMKV_C_API int mmkv_set_uint32_expire(MMKVHandle handle, const char *key, uint32_t value, uint32_t expire_seconds);

/**
 * @brief [CN] 写入 int64_t 值。 / [EN] Store an int64_t value.
 */
MMKV_C_API int mmkv_set_int64(MMKVHandle handle, const char *key, int64_t value);
MMKV_C_API int mmkv_set_int64_expire(MMKVHandle handle, const char *key, int64_t value, uint32_t expire_seconds);

/**
 * @brief [CN] 写入 uint64_t 值。 / [EN] Store a uint64_t value.
 */
MMKV_C_API int mmkv_set_uint64(MMKVHandle handle, const char *key, uint64_t value);
MMKV_C_API int mmkv_set_uint64_expire(MMKVHandle handle, const char *key, uint64_t value, uint32_t expire_seconds);

/**
 * @brief [CN] 写入 float 值。  / [EN] Store a float value.
 */
MMKV_C_API int mmkv_set_float(MMKVHandle handle, const char *key, float value);
MMKV_C_API int mmkv_set_float_expire(MMKVHandle handle, const char *key, float value, uint32_t expire_seconds);

/**
 * @brief [CN] 写入 double 值。 / [EN] Store a double value.
 */
MMKV_C_API int mmkv_set_double(MMKVHandle handle, const char *key, double value);
MMKV_C_API int mmkv_set_double_expire(MMKVHandle handle, const char *key, double value, uint32_t expire_seconds);

/**
 * @brief [CN] 写入字符串。
 *         [EN] Store a string.
 *
 * @param value [CN] 字符串（NULL = 删除该 key）。字符串以 '\0' 结尾。
 *               [EN] String (NULL = remove the key). NUL-terminated.
 */
MMKV_C_API int mmkv_set_string(MMKVHandle handle, const char *key, const char *value);
MMKV_C_API int mmkv_set_string_expire(MMKVHandle handle, const char *key, const char *value, uint32_t expire_seconds);

/**
 * @brief [CN] 写入二进制数据。
 *         [EN] Store binary data.
 *
 * @param data   [CN] 数据指针（NULL 或 length=0 = 删除该 key）。
 *               [EN] Data pointer (NULL or length=0 = remove the key).
 * @param length [CN] 数据长度（字节）。
 *               [EN] Data length in bytes.
 *
 * @note   [CN] 数据在函数返回前被复制，调用方可立即释放原 buffer。
 *         [EN] Data is copied before return; caller may free the original buffer immediately.
 */
MMKV_C_API int mmkv_set_bytes(MMKVHandle handle, const char *key, const void *data, size_t length);
MMKV_C_API int mmkv_set_bytes_expire(MMKVHandle handle, const char *key, const void *data, size_t length, uint32_t expire_seconds);

/* ═══════════════════════════════════════════════════════════════════
 * 读取 / Read
 *
 * 返回值 / Return:
 *   - 基本类型：key 存在则返回对应的值，不存在则返回 default_value
 *     Primitive types: returns stored value if key exists, else default_value
 *   - String/Bytes：返回实际长度或 NULL
 *     String/Bytes: returns actual length or NULL
 * ═══════════════════════════════════════════════════════════════════ */

/**
 * @brief [CN] 读取 bool 值。    / [EN] Read a bool value.
 * @param default_value [CN] key 不存在时返回的默认值 / [EN] default if key not found
 */
MMKV_C_API int      mmkv_get_bool(MMKVHandle handle, const char *key, int default_value);
MMKV_C_API int32_t  mmkv_get_int32(MMKVHandle handle, const char *key, int32_t default_value);
MMKV_C_API uint32_t mmkv_get_uint32(MMKVHandle handle, const char *key, uint32_t default_value);
MMKV_C_API int64_t  mmkv_get_int64(MMKVHandle handle, const char *key, int64_t default_value);
MMKV_C_API uint64_t mmkv_get_uint64(MMKVHandle handle, const char *key, uint64_t default_value);
MMKV_C_API float    mmkv_get_float(MMKVHandle handle, const char *key, float default_value);
MMKV_C_API double   mmkv_get_double(MMKVHandle handle, const char *key, double default_value);

/**
 * @brief  [CN] 读取字符串。
 *         [EN] Read a string value.
 *
 * @param buffer      [CN] 输出缓冲区（可为 NULL 仅查询长度）。
 *                    [EN] Output buffer (may be NULL to query length only).
 * @param buffer_size [CN] 缓冲区大小（含 '\0' 终止符）。
 *                    [EN] Buffer size (including NUL terminator).
 *
 * @return [CN] 写入 buffer 的字符数（不含 '\0'），key 不存在返回 0；
 *              buffer 为 NULL 时仍返回所需长度。
 *         [EN] Number of characters written to buffer (excluding NUL), 0 if key not found;
 *              returns required length even if buffer is NULL.
 *
 * @note   [CN] buffer 太小时字符串会被截断，确保 buffer_size 至少为返回值+1。
 *         [EN] String is truncated if buffer is too small; ensure buffer_size >= return value + 1.
 */
MMKV_C_API size_t mmkv_get_string(MMKVHandle handle, const char *key, char *buffer, size_t buffer_size);

/**
 * @brief  [CN] 读取二进制数据。
 *         [EN] Read binary data.
 *
 * @param out_length [CN] 输出：数据长度（字节）。
 *                   [EN] Output: data length in bytes.
 *
 * @return [CN] 堆分配的缓冲区指针（调用方负责 free()）；key 不存在返回 NULL。
 *         [EN] Heap-allocated buffer (caller must free()); NULL if key not found.
 *
 * @note   [CN] 即使返回非 NULL，*out_length 也可能为 0（key 存在但值为空）。
 *         [EN] Even if non-NULL, *out_length may be 0 (key exists but value is empty).
 */
MMKV_C_API void *mmkv_get_bytes(MMKVHandle handle, const char *key, size_t *out_length);

/* ═══════════════════════════════════════════════════════════════════
 * 查询 / Query
 * ═══════════════════════════════════════════════════════════════════ */

/** @brief [CN] 检查 key 是否存在。 / [EN] Check if key exists. */
MMKV_C_API int     mmkv_contains_key(MMKVHandle handle, const char *key);

/**
 * @brief  [CN] 获取 key 总数。
 *         [EN] Get total key count.
 * @param filter_expire [CN] 1 = 排除已过期的 key，0 = 包含全部。
 *                      [EN] 1 = exclude expired keys, 0 = include all.
 */
MMKV_C_API size_t  mmkv_count(MMKVHandle handle, int filter_expire);

/** @brief [CN] 获取文件总大小（字节），包含无效空间。 / [EN] Total file size in bytes (including wasted space). */
MMKV_C_API size_t  mmkv_total_size(MMKVHandle handle);

/** @brief [CN] 获取有效数据大小（字节）。 / [EN] Actual data size in bytes. */
MMKV_C_API size_t  mmkv_actual_size(MMKVHandle handle);

/**
 * @brief  [CN] 获取某个 key 的 value 占用空间。
 *         [EN] Get the storage size of a key's value.
 * @param actual_size [CN] 1 = 返回实际占用，0 = 返回系统分配大小。
 *                    [EN] 1 = actual usage, 0 = system allocated size.
 */
MMKV_C_API size_t  mmkv_value_size(MMKVHandle handle, const char *key, int actual_size);

/* ═══════════════════════════════════════════════════════════════════
 * 遍历 / Key Iteration
 * ═══════════════════════════════════════════════════════════════════ */

/**
 * @brief  [CN] 获取所有 key。
 *         [EN] Get all keys.
 *
 * @param filter_expire [CN] 1 = 排除已过期的 key / [EN] 1 = exclude expired keys
 * @param out_keys      [CN] 输出：key 字符串数组（调用方调用 mmkv_free_keys 释放）。
 *                      [EN] Output: array of key strings (free with mmkv_free_keys).
 * @param out_lengths   [CN] 输出：每个 key 的长度数组（调用方调用 mmkv_free_keys 释放）。
 *                      [EN] Output: array of key lengths (free with mmkv_free_keys).
 *
 * @return [CN] key 数量，无 key 返回 0。
 *         [EN] Number of keys, 0 if empty.
 */
MMKV_C_API size_t mmkv_all_keys(MMKVHandle handle, int filter_expire, char ***out_keys, uint32_t **out_lengths);

/**
 * @brief [CN] 释放 mmkv_all_keys() 返回的内存。 / [EN] Free memory returned by mmkv_all_keys().
 */
MMKV_C_API void mmkv_free_keys(char **keys, uint32_t *lengths, size_t count);

/* ═══════════════════════════════════════════════════════════════════
 * 删除 / Delete
 * ═══════════════════════════════════════════════════════════════════ */

/** @brief [CN] 删除指定 key。  / [EN] Remove a key. */
MMKV_C_API void mmkv_remove_key(MMKVHandle handle, const char *key);

/**
 * @brief  [CN] 批量删除 key。
 *         [EN] Remove multiple keys.
 * @param keys    [CN] key 字符串数组   / [EN] array of key strings
 * @param lengths [CN] 每个 key 的长度  / [EN] length of each key
 * @param count   [CN] key 数量        / [EN] number of keys
 */
MMKV_C_API void mmkv_remove_keys(MMKVHandle handle, const char **keys, const uint32_t *lengths, size_t count);

/**
 * @brief  [CN] 清空所有数据。
 *         [EN] Clear all key-value pairs.
 * @param keep_space [CN] 1 = 保留文件空间（更快），0 = 释放空间。
 *                   [EN] 1 = keep file space (faster), 0 = release space.
 */
MMKV_C_API void mmkv_clear_all(MMKVHandle handle, int keep_space);

/* ═══════════════════════════════════════════════════════════════════
 * 生命周期 / Lifecycle
 * ═══════════════════════════════════════════════════════════════════ */

/**
 * @brief  [CN] 将内存数据同步到磁盘。
 *         [EN] Synchronize memory data to disk.
 * @param sync_flag [CN] 1 = 同步写入（立即刷盘），0 = 异步写入（由 OS 调度）。
 *                 [EN] 1 = sync (flush immediately), 0 = async (OS scheduled).
 * @note   [CN] MMKV 使用 mmap，OS 会自动回写；通常无需手动调用。
 *         [EN] MMKV uses mmap, OS auto-flushes; manual sync usually unnecessary.
 */
MMKV_C_API void mmkv_sync(MMKVHandle handle, int sync_flag);

/**
 * @brief  [CN] 压缩文件，回收已删除数据的空间。
 *         [EN] Trim the file, reclaiming space from deleted data.
 * @note   [CN] 大量删除后调用可减小文件体积。
 *         [EN] Call after bulk deletion to reduce file size.
 */
MMKV_C_API void mmkv_trim(MMKVHandle handle);

/** @brief [CN] 清除内存缓存，之后访问会从文件重新加载。 / [EN] Clear memory cache; subsequent access reloads from file. */
MMKV_C_API void mmkv_clear_memory_cache(MMKVHandle handle);

/* ═══════════════════════════════════════════════════════════════════
 * 锁 / Lock (跨线程/跨进程互斥)
 * ═══════════════════════════════════════════════════════════════════ */

/** @brief [CN] 获取独占锁（阻塞）。   / [EN] Acquire exclusive lock (blocking). */
MMKV_C_API void mmkv_lock(MMKVHandle handle);

/** @brief [CN] 释放独占锁。            / [EN] Release exclusive lock. */
MMKV_C_API void mmkv_unlock(MMKVHandle handle);

/** @brief [CN] 尝试获取独占锁（非阻塞）。/ [EN] Try to acquire exclusive lock (non-blocking).
 *  @return [CN] 1 = 获取成功，0 = 已被其他线程/进程持有。 / [EN] 1 = acquired, 0 = held by another.
 */
MMKV_C_API int  mmkv_try_lock(MMKVHandle handle);

/* ═══════════════════════════════════════════════════════════════════
 * 加密 / Encryption
 * ═══════════════════════════════════════════════════════════════════ */

/**
 * @brief  [CN] 获取当前加密密钥。
 *         [EN] Get the current encryption key.
 * @param out_length [CN] 输出：密钥长度（0 表示未加密）。
 *                   [EN] Output: key length (0 means not encrypted).
 * @return [CN] 密钥指针（MMKV 内部持有，不可 free），未加密返回 NULL。
 *         [EN] Key pointer (owned by MMKV, do not free), NULL if not encrypted.
 */
MMKV_C_API const char *mmkv_crypt_key(MMKVHandle handle, size_t *out_length);

/**
 * @brief  [CN] 修改或移除加密。
 *         [EN] Change or remove encryption.
 * @param key    [CN] 新密钥（NULL 或 length=0 = 移除加密）。
 *               [EN] New key (NULL or length=0 = remove encryption).
 * @param length [CN] 密钥长度（AES-128 = 16, AES-256 = 32）。
 *               [EN] Key length (AES-128 = 16, AES-256 = 32).
 * @param aes256 [CN] 1 = AES-256, 0 = AES-128。
 *               [EN] 1 = AES-256, 0 = AES-128.
 * @return [CN] 成功返回 1。注意：对已有数据的实例首次设置密钥会触发全量重写加密。
 *         [EN] 1 on success. Note: first-time encryption on non-empty instance triggers full re-encryption.
 */
MMKV_C_API int mmkv_rekey(MMKVHandle handle, const char *key, size_t length, int aes256);

/**
 * @brief  [CN] 同步加密密钥（用于多进程场景，其他进程修改了密钥后调用）。
 *         [EN] Re-sync crypt key (call after another process changed the key in multi-process mode).
 */
MMKV_C_API void mmkv_check_reset_crypt_key(MMKVHandle handle, const char *key, size_t length, int aes256);

/* ═══════════════════════════════════════════════════════════════════
 * 过期 / Expiration
 * ═══════════════════════════════════════════════════════════════════ */

/**
 * @brief  [CN] 启用全局 key 自动过期。
 *         [EN] Enable automatic key expiration.
 * @param expire_seconds [CN] 全局过期秒数（0 = 按 key 单独设置）。
 *                       [EN] Global expiration in seconds (0 = per-key).
 * @return [CN] 成功返回 1。
 *         [EN] 1 on success.
 */
MMKV_C_API int mmkv_enable_auto_key_expire(MMKVHandle handle, uint32_t expire_seconds);

/** @brief [CN] 关闭自动过期。 / [EN] Disable auto expiration. */
MMKV_C_API int mmkv_disable_auto_key_expire(MMKVHandle handle);

/* ═══════════════════════════════════════════════════════════════════
 * 写入优化 / Compare Before Set
 * ═══════════════════════════════════════════════════════════════════ */

/**
 * @brief [CN] 启用"写入前比较"：若新值与已存储值相同则跳过写入，减少文件膨胀。
 *         [EN] Enable compare-before-set: skip write if value unchanged, reducing file growth.
 */
MMKV_C_API void mmkv_enable_compare_before_set(MMKVHandle handle);

/** @brief [CN] 关闭"写入前比较"。 / [EN] Disable compare-before-set. */
MMKV_C_API void mmkv_disable_compare_before_set(MMKVHandle handle);

/* ═══════════════════════════════════════════════════════════════════
 * 导入 / Import
 * ═══════════════════════════════════════════════════════════════════ */

/**
 * @brief  [CN] 将 src 实例的所有 KV 数据导入到 handle 实例。
 *         [EN] Import all key-values from src into handle.
 * @return [CN] 成功导入的数量。
 *         [EN] Number of items successfully imported.
 */
MMKV_C_API size_t mmkv_import_from(MMKVHandle handle, MMKVHandle src);

/* ═══════════════════════════════════════════════════════════════════
 * 备份与恢复 / Backup & Restore
 * ═══════════════════════════════════════════════════════════════════ */

/**
 * @brief  [CN] 备份单个实例到指定目录。
 *         [EN] Backup a single instance to a directory.
 * @param root_path [CN] 实例所在根目录（NULL = 使用全局根目录）。
 *                  [EN] Root directory of the instance (NULL = global default).
 * @return [CN] 成功返回 1。源文件不存在时返回 0。
 *         [EN] 1 on success, 0 if source file does not exist.
 */
MMKV_C_API int mmkv_backup_one(const char *mmap_id, const char *dst_dir, const char *root_path);

/**
 * @brief [CN] 从备份目录恢复单个实例。 / [EN] Restore a single instance from a backup directory.
 */
MMKV_C_API int mmkv_restore_one(const char *mmap_id, const char *src_dir, const char *root_path);

/**
 * @brief  [CN] 备份所有实例。
 *         [EN] Backup all instances.
 * @return [CN] 成功备份的实例数量。
 *         [EN] Number of instances successfully backed up.
 */
MMKV_C_API size_t mmkv_backup_all(const char *dst_dir);

/**
 * @brief [CN] 恢复所有实例。 / [EN] Restore all instances.
 * @return [CN] 成功恢复的实例数量。 / [EN] Number of instances successfully restored.
 */
MMKV_C_API size_t mmkv_restore_all(const char *src_dir);

/* ═══════════════════════════════════════════════════════════════════
 * 文件工具 / File Utilities
 * ═══════════════════════════════════════════════════════════════════ */

/** @brief [CN] 检查 MMKV 文件是否有效（非损坏）。 / [EN] Check if MMKV file is valid (not corrupted). */
MMKV_C_API int mmkv_is_file_valid(const char *mmap_id, const char *root_path);

/** @brief [CN] 检查 MMKV 文件是否存在。 / [EN] Check if MMKV file exists. */
MMKV_C_API int mmkv_check_exist(const char *mmap_id, const char *root_path);

/**
 * @brief  [CN] 删除 MMKV 实例的存储文件（数据文件 + CRC 元文件）。
 *         [EN] Remove the storage files for an MMKV instance (data file + CRC meta file).
 * @note   [CN] 如果实例已打开，会先自动关闭再删除。
 *         [EN] If the instance is open, it will be closed before removal.
 */
MMKV_C_API int mmkv_remove_storage(const char *mmap_id, const char *root_path);

/** @brief [CN] 实例是否为多进程模式。 / [EN] Whether the instance is in multi-process mode. */
MMKV_C_API int mmkv_is_multi_process(MMKVHandle handle);

/** @brief [CN] 实例是否为只读模式。 / [EN] Whether the instance is in read-only mode. */
MMKV_C_API int mmkv_is_read_only(MMKVHandle handle);

/* ═══════════════════════════════════════════════════════════════════
 * 命名空间 / Namespace
 * ═══════════════════════════════════════════════════════════════════ */

/**
 * @brief  [CN] 注册一个命名空间（自定义根目录）。之后通过 mmkv_instance_with_id
 *               使用该 root_path 的实例都会存储在该目录下。
 *         [EN] Register a namespace (custom root directory). Subsequent instances
 *              created with this root_path will store files there.
 * @return [CN] 成功返回 1。root_path 为空时返回 0。
 *         [EN] 1 on success, 0 if root_path is empty.
 */
MMKV_C_API int mmkv_name_space(const char *root_path);

/* ═══════════════════════════════════════════════════════════════════
 * 退出 / Exit
 * ═══════════════════════════════════════════════════════════════════ */

/**
 * @brief  [CN] 应用退出时调用，释放所有全局资源。
 *         [EN] Call on application exit to release all global resources.
 * @note   [CN] 不调用也可以，OS 会回收资源。调用后不应再使用任何 MMKV 功能。
 *         [EN] Optional; the OS will reclaim resources. After calling, no MMKV functions should be used.
 */
MMKV_C_API void mmkv_on_exit(void);

#ifdef __cplusplus
}
#endif

#endif /* MMKV_C_API_H */
