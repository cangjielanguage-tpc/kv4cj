/*
 * Tencent is pleased to support the open source community by making
 * MMKV available.
 *
 * Copyright (C) 2024 THL A29 Limited, a Tencent company.
 * All rights reserved.
 *
 * C API wrapper implementation by Piao GuanYu, 2026.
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

/*
 * ═══════════════════════════════════════════════════════════════════
 * MMKV C API 实现 / Implementation
 *
 * 设计原则 / Design:
 *   - MMKVHandle 即 MMKV* 的 opaque 包装
 *     MMKVHandle is an opaque wrapper around MMKV*
 *   - 所有函数在 handle/key 为 NULL 时安全返回，不会崩溃
 *     All functions handle NULL safely, no crash on invalid input
 *   - 字符串和二进制数据在 C/C++ 边界做转换
 *     Strings and binary data are converted at the C/C++ boundary
 *
 * 线程安全 / Thread Safety:
 *   - MMKV 内部使用 pthread_mutex 保护所有操作
 *     MMKV internally uses pthread_mutex for all operations
 *   - mmkv_crypt_key 使用 thread_local 存储返回值
 *     mmkv_crypt_key uses thread_local storage for return value
 * ═══════════════════════════════════════════════════════════════════
 */

#include "mmkv_c.h"
#include <MMKV/MMKV.h>
#include <MMKV/MMKVLog.h>
#include <cstdlib>
#include <cstring>

using namespace mmkv;

/*
 * ═══════════════════════════════════════════════════════════════════
 * 内部辅助函数 / Internal Helpers
 * ═══════════════════════════════════════════════════════════════════
 */

/*
 * [CN] 将 opaque handle 还原为 MMKV* 指针。
 * [EN] Cast opaque handle back to MMKV* pointer.
 *
 * [CN] handle 为 NULL 时返回 nullptr，调用方需检查。
 * [EN] Returns nullptr if handle is NULL; caller must check.
 */
static MMKV *unwrap(MMKVHandle h) { return static_cast<MMKV *>(h); }

/*
 * [CN] 将 C 的 MMKVOptions 转换为 C++ 的 MMKVConfig。
 * [EN] Convert C MMKVOptions to C++ MMKVConfig.
 *
 * [CN] crypt_key 通过 thread_local 存储，因为 MMKVConfig 内部只保存指针。
 *      因此 options 参数在 buildConfig 返回后即可释放。
 * [EN] crypt_key is stored via thread_local because MMKVConfig holds
 *      only a pointer. The options struct can be freed after this call.
 */
static MMKVConfig buildConfig(const MMKVOptions *opt) {
    /* [CN] NULL = 使用全部默认值 / [EN] NULL = use all defaults */
    MMKVConfig cfg;
    if (!opt) return cfg;

    cfg.mode              = static_cast<MMKVMode>(opt->mode);
    cfg.aes256            = (opt->aes256 != 0);
    cfg.expectedCapacity  = opt->expected_capacity;
    cfg.expiredInSeconds  = opt->expired_in_seconds;
    cfg.enableCompareBeforeSet = (opt->enable_compare_before_set != 0);
    cfg.itemSizeLimit     = opt->item_size_limit;

    if (opt->recover_strategy >= 0) {
        cfg.recover = static_cast<MMKVRecoverStrategic>(opt->recover_strategy);
    }
    if (opt->enable_key_expire >= 0) {
        cfg.enableKeyExpire = (opt->enable_key_expire != 0);
    }
    if (opt->root_path && opt->root_path[0] != '\0') {
        cfg.rootPath = reinterpret_cast<const MMKVPath_t *>(opt->root_path);
    }
    /*
     * [CN] crypt_key 需确保生命周期长于 config，用 thread_local 中转
     * [EN] crypt_key must outlive config; use thread_local as intermediary
     */
    if (opt->crypt_key && opt->crypt_key[0] != '\0') {
        static thread_local std::string s_crypt_key_storage;
        s_crypt_key_storage.assign(opt->crypt_key,
                                   opt->aes256 ? AES256_KEY_LEN : AES_KEY_LEN);
        cfg.cryptKey = &s_crypt_key_storage;
    }
    return cfg;
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 版本与初始化 / Version & Initialization
 * ═══════════════════════════════════════════════════════════════════
 */

const char *mmkv_version(void) {
    return MMKV_VERSION;
}

const char *mmkv_initialize(const char *root_dir, int log_level) {
    /*
     * [CN] root_dir 为 NULL 是严重错误，返回 NULL
     * [EN] NULL root_dir is a fatal error, return NULL
     */
    if (!root_dir) return nullptr;
    MMKV::initializeMMKV(root_dir, static_cast<MMKVLogLevel>(log_level));
    /*
     * [CN] 返回内部持有的路径，不可 free
     * [EN] Returns internally held path, do not free
     */
    return MMKV::getRootDir().c_str();
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 实例管理 / Instance Management
 * ═══════════════════════════════════════════════════════════════════
 */

MMKVHandle mmkv_default_instance(const MMKVOptions *options) {
    MMKVConfig cfg = buildConfig(options);
    /*
     * [CN] defaultMMKV 内部保证始终返回有效实例，不会返回 NULL
     * [EN] defaultMMKV internally guarantees a valid instance, never returns NULL
     */
    return MMKV::defaultMMKV(cfg);
}

MMKVHandle mmkv_instance_with_id(const char *mmap_id, const MMKVOptions *options) {
    /*
     * [CN] mmap_id 为空时无法创建实例，返回 NULL
     * [EN] Cannot create instance with empty mmap_id, return NULL
     */
    if (!mmap_id || mmap_id[0] == '\0') return nullptr;
    MMKVConfig cfg = buildConfig(options);
    return static_cast<MMKVHandle>(MMKV::mmkvWithID(mmap_id, cfg));
}

void mmkv_close(MMKVHandle handle) {
    /*
     * [CN] close 后 handle 变为无效，但调用方需自行避免再次使用
     * [EN] Handle becomes invalid after close; caller must avoid reuse
     */
    if (handle) unwrap(handle)->close();
}

const char *mmkv_mmap_id(MMKVHandle handle) {
    if (!handle) return nullptr;
    /*
     * [CN] 返回内部持有的字符串，不可 free
     * [EN] Returns internally held string, do not free
     */
    return unwrap(handle)->mmapID().c_str();
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 写入 / Write
 *
 * [CN] 所有写入函数遵循统一模式：
 *      1. 校验 handle 和 key 有效性
 *      2. 构造合适的 C++ 类型（string/bool/int...）
 *      3. 调用 MMKV::set()，返回 1(成功)/0(失败)
 *
 * [EN] All write functions follow the same pattern:
 *      1. Validate handle and key
 *      2. Construct appropriate C++ type
 *      3. Call MMKV::set(), return 1 (success) / 0 (failure)
 *
 * [CN] _expire 变体额外传入过期时间（秒）。
 * [EN] _expire variants additionally pass an expiration time in seconds.
 * ═══════════════════════════════════════════════════════════════════
 */

int mmkv_set_bool(MMKVHandle handle, const char *key, int value) {
    if (!handle || !key) return 0;
    return unwrap(handle)->set(value != 0, key) ? 1 : 0;
}
int mmkv_set_bool_expire(MMKVHandle handle, const char *key, int value, uint32_t expire_seconds) {
    if (!handle || !key) return 0;
    return unwrap(handle)->set(value != 0, key, expire_seconds) ? 1 : 0;
}

int mmkv_set_int32(MMKVHandle handle, const char *key, int32_t value) {
    if (!handle || !key) return 0;
    return unwrap(handle)->set(value, key) ? 1 : 0;
}
int mmkv_set_int32_expire(MMKVHandle handle, const char *key, int32_t value, uint32_t expire_seconds) {
    if (!handle || !key) return 0;
    return unwrap(handle)->set(value, key, expire_seconds) ? 1 : 0;
}

int mmkv_set_uint32(MMKVHandle handle, const char *key, uint32_t value) {
    if (!handle || !key) return 0;
    return unwrap(handle)->set(value, key) ? 1 : 0;
}
int mmkv_set_uint32_expire(MMKVHandle handle, const char *key, uint32_t value, uint32_t expire_seconds) {
    if (!handle || !key) return 0;
    return unwrap(handle)->set(value, key, expire_seconds) ? 1 : 0;
}

int mmkv_set_int64(MMKVHandle handle, const char *key, int64_t value) {
    if (!handle || !key) return 0;
    return unwrap(handle)->set(value, key) ? 1 : 0;
}
int mmkv_set_int64_expire(MMKVHandle handle, const char *key, int64_t value, uint32_t expire_seconds) {
    if (!handle || !key) return 0;
    return unwrap(handle)->set(value, key, expire_seconds) ? 1 : 0;
}

int mmkv_set_uint64(MMKVHandle handle, const char *key, uint64_t value) {
    if (!handle || !key) return 0;
    return unwrap(handle)->set(value, key) ? 1 : 0;
}
int mmkv_set_uint64_expire(MMKVHandle handle, const char *key, uint64_t value, uint32_t expire_seconds) {
    if (!handle || !key) return 0;
    return unwrap(handle)->set(value, key, expire_seconds) ? 1 : 0;
}

int mmkv_set_float(MMKVHandle handle, const char *key, float value) {
    if (!handle || !key) return 0;
    return unwrap(handle)->set(value, key) ? 1 : 0;
}
int mmkv_set_float_expire(MMKVHandle handle, const char *key, float value, uint32_t expire_seconds) {
    if (!handle || !key) return 0;
    return unwrap(handle)->set(value, key, expire_seconds) ? 1 : 0;
}

int mmkv_set_double(MMKVHandle handle, const char *key, double value) {
    if (!handle || !key) return 0;
    return unwrap(handle)->set(value, key) ? 1 : 0;
}
int mmkv_set_double_expire(MMKVHandle handle, const char *key, double value, uint32_t expire_seconds) {
    if (!handle || !key) return 0;
    return unwrap(handle)->set(value, key, expire_seconds) ? 1 : 0;
}

int mmkv_set_string(MMKVHandle handle, const char *key, const char *value) {
    if (!handle || !key) return 0;
    /*
     * [CN] value 为 NULL 时视为删除操作
     * [EN] NULL value is treated as a remove operation
     */
    if (!value) { unwrap(handle)->removeValueForKey(key); return 1; }
    return unwrap(handle)->set(std::string(value), key) ? 1 : 0;
}
int mmkv_set_string_expire(MMKVHandle handle, const char *key, const char *value, uint32_t expire_seconds) {
    if (!handle || !key) return 0;
    if (!value) { unwrap(handle)->removeValueForKey(key); return 1; }
    return unwrap(handle)->set(std::string(value), key, expire_seconds) ? 1 : 0;
}

int mmkv_set_bytes(MMKVHandle handle, const char *key, const void *data, size_t length) {
    if (!handle || !key) return 0;
    /*
     * [CN] data 为空或长度为 0 时视为删除操作
     * [EN] NULL data or zero length is treated as a remove operation
     */
    if (!data || length == 0) { unwrap(handle)->removeValueForKey(key); return 1; }
    /*
     * [CN] MMBufferNoCopy 表示 MMKV 内部会复制数据，调用方可立即释放原 buffer
     * [EN] MMBufferNoCopy means MMKV will copy the data; caller may free original buffer
     */
    auto buf = MMBuffer((void *)data, length, MMBufferNoCopy);
    return unwrap(handle)->set(std::move(buf), key) ? 1 : 0;
}
int mmkv_set_bytes_expire(MMKVHandle handle, const char *key, const void *data, size_t length, uint32_t expire_seconds) {
    if (!handle || !key) return 0;
    if (!data || length == 0) { unwrap(handle)->removeValueForKey(key); return 1; }
    auto buf = MMBuffer((void *)data, length, MMBufferNoCopy);
    return unwrap(handle)->set(std::move(buf), key, expire_seconds) ? 1 : 0;
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 读取 / Read
 *
 * [CN] 基本类型读取：C++ 返回值和 hasValue 标志合并处理
 *         - hasValue=true  → 返回实际值
 *         - hasValue=false → 返回 default_value
 * [EN] Primitive reads: C++ return value + hasValue flag combined
 *
 * [CN] 注意：getBool/getInt32 等方法在 hasValue=false 时不修改返回值，
 *              因此 default_value 被原样返回。
 * [EN] Note: getBool/getInt32 etc. don't modify the return value when
 *            hasValue=false, so default_value is returned as-is.
 * ═══════════════════════════════════════════════════════════════════
 */

int mmkv_get_bool(MMKVHandle handle, const char *key, int default_value) {
    if (!handle || !key) return default_value;
    return unwrap(handle)->getBool(key, default_value != 0) ? 1 : 0;
}

int32_t mmkv_get_int32(MMKVHandle handle, const char *key, int32_t default_value) {
    if (!handle || !key) return default_value;
    return unwrap(handle)->getInt32(key, default_value);
}

uint32_t mmkv_get_uint32(MMKVHandle handle, const char *key, uint32_t default_value) {
    if (!handle || !key) return default_value;
    return unwrap(handle)->getUInt32(key, default_value);
}

int64_t mmkv_get_int64(MMKVHandle handle, const char *key, int64_t default_value) {
    if (!handle || !key) return default_value;
    return unwrap(handle)->getInt64(key, default_value);
}

uint64_t mmkv_get_uint64(MMKVHandle handle, const char *key, uint64_t default_value) {
    if (!handle || !key) return default_value;
    return unwrap(handle)->getUInt64(key, default_value);
}

float mmkv_get_float(MMKVHandle handle, const char *key, float default_value) {
    if (!handle || !key) return default_value;
    return unwrap(handle)->getFloat(key, default_value);
}

double mmkv_get_double(MMKVHandle handle, const char *key, double default_value) {
    if (!handle || !key) return default_value;
    return unwrap(handle)->getDouble(key, default_value);
}

size_t mmkv_get_string(MMKVHandle handle, const char *key, char *buffer, size_t buffer_size) {
    if (!handle || !key) return 0;
    std::string result;
    /*
     * [CN] getString 使用 inplaceModification=true 提高性能
     * [EN] getString uses inplaceModification=true for better performance
     */
    if (!unwrap(handle)->getString(key, result)) return 0;
    size_t len = result.size();
    if (buffer && buffer_size > 0) {
        /*
         * [CN] 安全拷贝，确保不以 buffer_size 为界产生截断且补 '\0'
         * [EN] Safe copy with truncation protection and NUL termination
         */
        size_t copy_len = (len < buffer_size - 1) ? len : (buffer_size - 1);
        memcpy(buffer, result.data(), copy_len);
        buffer[copy_len] = '\0';
    }
    /*
     * [CN] 无论 buffer 是否为 NULL，都返回实际需要的长度
     * [EN] Returns actual length even if buffer is NULL
     */
    return len;
}

void *mmkv_get_bytes(MMKVHandle handle, const char *key, size_t *out_length) {
    if (!handle || !key || !out_length) return nullptr;
    mmkv::MMBuffer value;
    if (!unwrap(handle)->getBytes(key, value)) {
        *out_length = 0;
        return nullptr;  /* [CN] key 不存在 / [EN] key not found */
    }
    if (value.length() == 0) {
        /*
         * [CN] key 存在但 value 为空，返回非 NULL 哨兵表示"存在"
         * [EN] Key exists with empty value; return non-NULL sentinel
         *
         * [CN] 注意：必须分配独立内存而非返回局部 MMBuffer 的内部指针，
         *       否则函数返回后 MMBuffer 析构导致悬垂指针。
         * [EN] Note: must allocate independent memory instead of returning
         *       the local MMBuffer's internal pointer, which would dangle
         *       after the MMBuffer goes out of scope.
         */
        *out_length = 0;
        void *sentinel = malloc(1);
        return sentinel;
    }
    /*
     * [CN] 堆分配并拷贝数据，调用方负责 free()
     * [EN] Heap-allocate and copy; caller owns the memory
     */
    *out_length = 0;
    void *result = malloc(value.length());
    if (result) {
        memcpy(result, value.getPtr(), value.length());
        *out_length = value.length();
    }
    /*
     * [CN] malloc 失败时返回 NULL + *out_length=0（极端情况）
     * [EN] Returns NULL + *out_length=0 on malloc failure (extreme edge case)
     */
    return result;
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 查询 / Query
 * ═══════════════════════════════════════════════════════════════════
 */

int mmkv_contains_key(MMKVHandle handle, const char *key) {
    if (!handle || !key) return 0;
    return unwrap(handle)->containsKey(key) ? 1 : 0;
}

size_t mmkv_count(MMKVHandle handle, int filter_expire) {
    if (!handle) return 0;
    /*
     * [CN] filter_expire=1 时会遍历所有 key 检查过期，可能有性能开销
     * [EN] filter_expire=1 iterates all keys to check expiration, may be costly
     */
    return unwrap(handle)->count(filter_expire != 0);
}

size_t mmkv_total_size(MMKVHandle handle) {
    if (!handle) return 0;
    return unwrap(handle)->totalSize();
}

size_t mmkv_actual_size(MMKVHandle handle) {
    if (!handle) return 0;
    return unwrap(handle)->actualSize();
}

size_t mmkv_value_size(MMKVHandle handle, const char *key, int actual_size) {
    if (!handle || !key) return 0;
    return unwrap(handle)->getValueSize(key, actual_size != 0);
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 遍历 / Key Iteration
 * ═══════════════════════════════════════════════════════════════════
 */

size_t mmkv_all_keys(MMKVHandle handle, int filter_expire,
                     char ***out_keys, uint32_t **out_lengths) {
    if (!handle || !out_keys || !out_lengths) return 0;
    auto keys = unwrap(handle)->allKeys(filter_expire != 0);
    size_t count = keys.size();
    if (count == 0) return 0;

    /*
     * [CN] 分配两个数组：key 字符串数组 + 长度数组
     * [EN] Allocate two arrays: key string array + length array
     */
    auto key_array = (char **)malloc(count * sizeof(char *));
    auto size_array = (uint32_t *)malloc(count * sizeof(uint32_t));
    if (!key_array || !size_array) {
        /*
         * [CN] 分配失败，释放已分配的资源
         * [EN] Allocation failed; free what was allocated
         */
        free(key_array);
        free(size_array);
        return 0;
    }

    for (size_t i = 0; i < count; i++) {
        auto &k = keys[i];
        size_array[i] = static_cast<uint32_t>(k.length());
        key_array[i] = (char *)malloc(k.length());
        if (!key_array[i]) {
            /*
             * [CN] 单个 key 分配失败：回滚已分配的全部 key，返回 0
             * [EN] Per-key allocation failed: roll back all allocated keys, return 0
             */
            for (size_t j = 0; j < i; j++) { free(key_array[j]); }
            free(key_array);
            free(size_array);
            return 0;
        }
        memcpy(key_array[i], k.data(), k.length());
        /*
         * [CN] 注意：key 不是以 '\0' 结尾的 C 字符串！
         *         调用方必须使用 out_lengths[i] 来确定每个 key 的长度。
         * [EN] Note: keys are NOT NUL-terminated C strings!
         *           Caller must use out_lengths[i] to determine each key's length.
         */
    }

    *out_keys = key_array;
    *out_lengths = size_array;
    return count;
}

void mmkv_free_keys(char **keys, uint32_t *lengths, size_t count) {
    if (keys) {
        for (size_t i = 0; i < count; i++) free(keys[i]);
        free(keys);
    }
    free(lengths);
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 删除 / Delete
 * ═══════════════════════════════════════════════════════════════════
 */

void mmkv_remove_key(MMKVHandle handle, const char *key) {
    if (handle && key) unwrap(handle)->removeValueForKey(key);
}

void mmkv_remove_keys(MMKVHandle handle,
                      const char **keys, const uint32_t *lengths, size_t count) {
    if (!handle || !keys || !lengths || count == 0) return;
    /*
     * [CN] 将 C 风格 key 数组转换为 C++ vector<string>
     * [EN] Convert C-style key arrays to C++ vector<string>
     */
    std::vector<std::string> vec;
    vec.reserve(count);
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] > 0 && keys[i]) {
            vec.emplace_back(keys[i], lengths[i]);
        }
    }
    if (!vec.empty()) unwrap(handle)->removeValuesForKeys(vec);
}

void mmkv_clear_all(MMKVHandle handle, int keep_space) {
    if (handle) unwrap(handle)->clearAll(keep_space != 0);
    /*
     * [CN] keep_space=1 时仅清除数据但保留文件大小，后续写入更快
     * [EN] keep_space=1 clears data but keeps file size; subsequent writes are faster
     */
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 生命周期 / Lifecycle
 * ═══════════════════════════════════════════════════════════════════
 */

void mmkv_sync(MMKVHandle handle, int sync_flag) {
    if (handle) unwrap(handle)->sync(sync_flag ? MMKV_SYNC : MMKV_ASYNC);
}

void mmkv_trim(MMKVHandle handle) {
    if (handle) unwrap(handle)->trim();
}

void mmkv_clear_memory_cache(MMKVHandle handle) {
    if (handle) unwrap(handle)->clearMemoryCache();
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 锁 / Lock
 * ═══════════════════════════════════════════════════════════════════
 */

void mmkv_lock(MMKVHandle handle) {
    if (handle) unwrap(handle)->lock();
    /*
     * [CN] 阻塞等待直到获取锁。多进程模式下为跨进程锁。
     * [EN] Blocks until lock is acquired. Cross-process in multi-process mode.
     */
}

void mmkv_unlock(MMKVHandle handle) {
    if (handle) unwrap(handle)->unlock();
}

int mmkv_try_lock(MMKVHandle handle) {
    if (!handle) return 0;
    /*
     * [CN] 非阻塞，立即返回。适合需要快速放弃的场景。
     * [EN] Non-blocking, returns immediately. Suitable for fast-fail scenarios.
     */
    return unwrap(handle)->try_lock() ? 1 : 0;
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 加密 / Encryption
 * ═══════════════════════════════════════════════════════════════════
 */

const char *mmkv_crypt_key(MMKVHandle handle, size_t *out_length) {
    if (!handle || !out_length) return nullptr;
    /*
     * [CN] thread_local 存储确保返回指针在下次调用前有效
     * [EN] thread_local storage keeps the returned pointer valid until next call
     */
    static thread_local std::string s_key;
    s_key = unwrap(handle)->cryptKey();
    *out_length = s_key.size();
    return s_key.empty() ? nullptr : s_key.data();
}

int mmkv_rekey(MMKVHandle handle, const char *key, size_t length, int aes256) {
    if (!handle) return 0;
    if (key && length > 0) {
        return unwrap(handle)->reKey(std::string(key, length), aes256 != 0) ? 1 : 0;
    }
    /*
     * [CN] key 为空 = 移除加密
     * [EN] Empty key = remove encryption
     */
    return unwrap(handle)->reKey(std::string(), aes256 != 0) ? 1 : 0;
}

void mmkv_check_reset_crypt_key(MMKVHandle handle,
                                const char *key, size_t length, int aes256) {
    if (!handle) return;
    if (key && length > 0) {
        std::string k(key, length);
        unwrap(handle)->checkReSetCryptKey(&k, aes256 != 0);
    } else {
        unwrap(handle)->checkReSetCryptKey(nullptr, aes256 != 0);
    }
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 过期 / Expiration
 * ═══════════════════════════════════════════════════════════════════
 */

int mmkv_enable_auto_key_expire(MMKVHandle handle, uint32_t expire_seconds) {
    if (!handle) return 0;
    return unwrap(handle)->enableAutoKeyExpire(expire_seconds) ? 1 : 0;
}

int mmkv_disable_auto_key_expire(MMKVHandle handle) {
    if (!handle) return 0;
    return unwrap(handle)->disableAutoKeyExpire() ? 1 : 0;
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 写入优化 / Compare Before Set
 * ═══════════════════════════════════════════════════════════════════
 */

void mmkv_enable_compare_before_set(MMKVHandle handle) {
    if (handle) unwrap(handle)->enableCompareBeforeSet();
    /*
     * [CN] 启用后，写入前会比较新旧值，相同时跳过写入，减少文件膨胀
     * [EN] When enabled, writes compare old/new values; unchanged values are skipped
     */
}

void mmkv_disable_compare_before_set(MMKVHandle handle) {
    if (handle) unwrap(handle)->disableCompareBeforeSet();
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 导入 / Import
 * ═══════════════════════════════════════════════════════════════════
 */

size_t mmkv_import_from(MMKVHandle handle, MMKVHandle src) {
    if (!handle || !src) return 0;
    /*
     * [CN] 将 src 实例的全部数据复制到 handle 实例，返回成功导入的数量
     * [EN] Copy all data from src to handle; returns count imported
     */
    return unwrap(handle)->importFrom(unwrap(src));
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 备份与恢复 / Backup & Restore
 * ═══════════════════════════════════════════════════════════════════
 */

int mmkv_backup_one(const char *mmap_id, const char *dst_dir, const char *root_path) {
    if (!mmap_id || !dst_dir) return 0;
    /*
     * [CN] root_path 为空时使用全局根目录
     * [EN] NULL root_path means global root directory
     */
    if (root_path && root_path[0]) {
        std::string rp(root_path);
        return MMKV::backupOneToDirectory(mmap_id, dst_dir, &rp) ? 1 : 0;
    }
    return MMKV::backupOneToDirectory(mmap_id, dst_dir) ? 1 : 0;
}

int mmkv_restore_one(const char *mmap_id, const char *src_dir, const char *root_path) {
    if (!mmap_id || !src_dir) return 0;
    if (root_path && root_path[0]) {
        std::string rp(root_path);
        return MMKV::restoreOneFromDirectory(mmap_id, src_dir, &rp) ? 1 : 0;
    }
    return MMKV::restoreOneFromDirectory(mmap_id, src_dir) ? 1 : 0;
}

size_t mmkv_backup_all(const char *dst_dir) {
    if (!dst_dir) return 0;
    return MMKV::backupAllToDirectory(dst_dir);
}

size_t mmkv_restore_all(const char *src_dir) {
    if (!src_dir) return 0;
    return MMKV::restoreAllFromDirectory(src_dir);
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 文件工具 / File Utilities
 * ═══════════════════════════════════════════════════════════════════
 */

int mmkv_is_file_valid(const char *mmap_id, const char *root_path) {
    if (!mmap_id) return 0;
    if (root_path && root_path[0]) {
        std::string rp(root_path);
        return MMKV::isFileValid(mmap_id, &rp) ? 1 : 0;
    }
    return MMKV::isFileValid(mmap_id) ? 1 : 0;
}

int mmkv_check_exist(const char *mmap_id, const char *root_path) {
    if (!mmap_id) return 0;
    if (root_path && root_path[0]) {
        std::string rp(root_path);
        return MMKV::checkExist(mmap_id, &rp) ? 1 : 0;
    }
    return MMKV::checkExist(mmap_id) ? 1 : 0;
}

int mmkv_remove_storage(const char *mmap_id, const char *root_path) {
    if (!mmap_id) return 0;
    /*
     * [CN] 如果实例已打开会先自动关闭再删除文件
     * [EN] If instance is open, it will be auto-closed before file removal
     */
    if (root_path && root_path[0]) {
        std::string rp(root_path);
        return MMKV::removeStorage(mmap_id, &rp) ? 1 : 0;
    }
    return MMKV::removeStorage(mmap_id) ? 1 : 0;
}

int mmkv_is_multi_process(MMKVHandle handle) {
    if (!handle) return 0;
    return unwrap(handle)->isMultiProcess() ? 1 : 0;
}

int mmkv_is_read_only(MMKVHandle handle) {
    if (!handle) return 0;
    return unwrap(handle)->isReadOnly() ? 1 : 0;
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 命名空间 / Namespace
 * ═══════════════════════════════════════════════════════════════════
 */

int mmkv_name_space(const char *root_path) {
    if (!root_path || root_path[0] == '\0') return 0;
    MMKV::nameSpace(root_path);
    return 1;
}

/*
 * ═══════════════════════════════════════════════════════════════════
 * 退出 / Exit
 * ═══════════════════════════════════════════════════════════════════
 */

void mmkv_on_exit(void) {
    MMKV::onExit();
    /*
     * [CN] 调用后不应再使用任何 MMKV 功能
     * [EN] After calling, no MMKV functions should be used
     */
}
