package kv4cj

@C
struct CMMKVOptions {
    var mode: Int32                   = 1 << 0
    var crypt_key: CPointer<UInt8>    = CPointer<UInt8>()
    var aes256: Int32                 = 0
    var root_path: CPointer<UInt8>   = CPointer<UInt8>()
    var expected_capacity: UIntNative = 0
    var enable_key_expire: Int32      = -1
    var expired_in_seconds: UInt32    = 0
    var enable_compare_before_set: Int32 = 0
    var recover_strategy: Int32       = -1
    var item_size_limit: UInt32       = 0
}

foreign func mmkv_version(): CString
foreign func mmkv_initialize(root_dir: CString, log_level: Int32): CString
foreign func mmkv_default_instance(options: CPointer<CMMKVOptions>): CPointer<Unit>
foreign func mmkv_instance_with_id(mmap_id: CString, options: CPointer<CMMKVOptions>): CPointer<Unit>
foreign func mmkv_close(handle: CPointer<Unit>): Unit
foreign func mmkv_mmap_id(handle: CPointer<Unit>): CString
foreign func mmkv_set_bool(handle: CPointer<Unit>, key: CString, value: Int32): Int32
foreign func mmkv_set_int32(handle: CPointer<Unit>, key: CString, value: Int32): Int32
foreign func mmkv_set_uint32(handle: CPointer<Unit>, key: CString, value: UInt32): Int32
foreign func mmkv_set_int64(handle: CPointer<Unit>, key: CString, value: Int64): Int32
foreign func mmkv_set_uint64(handle: CPointer<Unit>, key: CString, value: UInt64): Int32
foreign func mmkv_set_float(handle: CPointer<Unit>, key: CString, value: Float32): Int32
foreign func mmkv_set_double(handle: CPointer<Unit>, key: CString, value: Float64): Int32
foreign func mmkv_set_string(handle: CPointer<Unit>, key: CString, value: CString): Int32
foreign func mmkv_set_bytes(handle: CPointer<Unit>, key: CString, data: CPointer<Unit>, length: UIntNative): Int32
foreign func mmkv_set_bool_expire(handle: CPointer<Unit>, key: CString, value: Int32, expire_seconds: UInt32): Int32
foreign func mmkv_set_int32_expire(handle: CPointer<Unit>, key: CString, value: Int32, expire_seconds: UInt32): Int32
foreign func mmkv_set_uint32_expire(handle: CPointer<Unit>, key: CString, value: UInt32, expire_seconds: UInt32): Int32
foreign func mmkv_set_int64_expire(handle: CPointer<Unit>, key: CString, value: Int64, expire_seconds: UInt32): Int32
foreign func mmkv_set_uint64_expire(handle: CPointer<Unit>, key: CString, value: UInt64, expire_seconds: UInt32): Int32
foreign func mmkv_set_float_expire(handle: CPointer<Unit>, key: CString, value: Float32, expire_seconds: UInt32): Int32
foreign func mmkv_set_double_expire(handle: CPointer<Unit>, key: CString, value: Float64, expire_seconds: UInt32): Int32
foreign func mmkv_set_string_expire(handle: CPointer<Unit>, key: CString, value: CString, expire_seconds: UInt32): Int32
foreign func mmkv_set_bytes_expire(handle: CPointer<Unit>, key: CString, data: CPointer<Unit>, length: UIntNative, expire_seconds: UInt32): Int32
foreign func mmkv_get_bool(handle: CPointer<Unit>, key: CString, default_value: Int32): Int32
foreign func mmkv_get_int32(handle: CPointer<Unit>, key: CString, default_value: Int32): Int32
foreign func mmkv_get_uint32(handle: CPointer<Unit>, key: CString, default_value: UInt32): UInt32
foreign func mmkv_get_int64(handle: CPointer<Unit>, key: CString, default_value: Int64): Int64
foreign func mmkv_get_uint64(handle: CPointer<Unit>, key: CString, default_value: UInt64): UInt64
foreign func mmkv_get_float(handle: CPointer<Unit>, key: CString, default_value: Float32): Float32
foreign func mmkv_get_double(handle: CPointer<Unit>, key: CString, default_value: Float64): Float64
foreign func mmkv_get_string(handle: CPointer<Unit>, key: CString, buffer: CPointer<UInt8>, buffer_size: UIntNative): UIntNative
foreign func mmkv_get_bytes(handle: CPointer<Unit>, key: CString, out_length: CPointer<UIntNative>): CPointer<Unit>
foreign func mmkv_contains_key(handle: CPointer<Unit>, key: CString): Int32
foreign func mmkv_count(handle: CPointer<Unit>, filter_expire: Int32): UIntNative
foreign func mmkv_total_size(handle: CPointer<Unit>): UIntNative
foreign func mmkv_actual_size(handle: CPointer<Unit>): UIntNative
foreign func mmkv_value_size(handle: CPointer<Unit>, key: CString, actual_size: Int32): UIntNative
foreign func mmkv_all_keys(handle: CPointer<Unit>, filter_expire: Int32,
    out_keys: CPointer<CPointer<CPointer<UInt8>>>,
    out_lengths: CPointer<CPointer<UInt32>>): UIntNative
foreign func mmkv_free_keys(keys: CPointer<CPointer<UInt8>>,
    lengths: CPointer<UInt32>, count: UIntNative): Unit
foreign func mmkv_remove_key(handle: CPointer<Unit>, key: CString): Unit
foreign func mmkv_remove_keys(handle: CPointer<Unit>, keys: CPointer<CPointer<UInt8>>, lengths: CPointer<UInt32>, count: UIntNative): Unit
foreign func mmkv_clear_all(handle: CPointer<Unit>, keep_space: Int32): Unit
foreign func mmkv_sync(handle: CPointer<Unit>, sync_flag: Int32): Unit
foreign func mmkv_trim(handle: CPointer<Unit>): Unit
foreign func mmkv_clear_memory_cache(handle: CPointer<Unit>): Unit
foreign func mmkv_lock(handle: CPointer<Unit>): Unit
foreign func mmkv_unlock(handle: CPointer<Unit>): Unit
foreign func mmkv_crypt_key(handle: CPointer<Unit>, out_length: CPointer<UIntNative>): CString
foreign func mmkv_rekey(handle: CPointer<Unit>, key: CString, length: UIntNative, aes256: Int32): Int32
foreign func mmkv_check_reset_crypt_key(handle: CPointer<Unit>, key: CString,
    length: UIntNative, aes256: Int32): Unit
foreign func mmkv_enable_auto_key_expire(handle: CPointer<Unit>, expire_seconds: UInt32): Int32
foreign func mmkv_disable_auto_key_expire(handle: CPointer<Unit>): Int32
foreign func mmkv_enable_compare_before_set(handle: CPointer<Unit>): Unit
foreign func mmkv_disable_compare_before_set(handle: CPointer<Unit>): Unit
foreign func mmkv_import_from(handle: CPointer<Unit>, src: CPointer<Unit>): UIntNative
foreign func mmkv_backup_one(mmap_id: CString, dst_dir: CString, root_path: CString): Int32
foreign func mmkv_restore_one(mmap_id: CString, src_dir: CString, root_path: CString): Int32
foreign func mmkv_backup_all(dst_dir: CString): UIntNative
foreign func mmkv_restore_all(src_dir: CString): UIntNative
foreign func mmkv_is_file_valid(mmap_id: CString, root_path: CString): Int32
foreign func mmkv_check_exist(mmap_id: CString, root_path: CString): Int32
foreign func mmkv_remove_storage(mmap_id: CString, root_path: CString): Int32
foreign func mmkv_is_multi_process(handle: CPointer<Unit>): Int32
foreign func mmkv_is_read_only(handle: CPointer<Unit>): Int32
foreign func mmkv_name_space(root_path: CString): Int32
foreign func mmkv_on_exit(): Unit
