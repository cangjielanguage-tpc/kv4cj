package kv4cj

import std.collection.HashMap

foreign func malloc(size: UIntNative): CPointer<Unit>
foreign func memcpy(dest: CPointer<Unit>, src: CPointer<Unit>, n: UIntNative): CPointer<Unit>

private func toCString(s: String): CString {
    unsafe { LibC.mallocCString(s) }
}

private func fromCString(cs: CString): String {
    if (cs.isNull()) { "" } else { cs.toString() }
}

private func stringFromBytes(ptr: CPointer<UInt8>, len: UInt32): String {
    if (len == 0) { return "" }
    let buf = unsafe { malloc(UIntNative(len + 1)) }
    unsafe { memcpy(buf, CPointer<Unit>(ptr), UIntNative(len)) }
    unsafe { (CPointer<UInt8>(buf) + Int64(len)).write(0) }
    let result = CString(CPointer<UInt8>(buf)).toString()
    unsafe { LibC.free(buf) }
    result
}

private func bytesToPointer(data: Array<UInt8>): CPointer<Unit> {
    if (data.size == 0) { return CPointer<Unit>() }
    let buf = unsafe { malloc(UIntNative(data.size)) }
    let handle = unsafe { acquireArrayRawData(data) }
    unsafe { memcpy(buf, CPointer<Unit>(handle.pointer), UIntNative(data.size)) }
    unsafe { releaseArrayRawData(handle) }
    buf
}

private func pointerToBytes(ptr: CPointer<Unit>, len: UIntNative): Array<UInt8> {
    let n = Int64(len)
    if (n == 0) { return [] }
    let result = Array<UInt8>(n, { _ => UInt8(0) })
    let handle = unsafe { acquireArrayRawData(result) }
    unsafe { memcpy(CPointer<Unit>(handle.pointer), ptr, len) }
    unsafe { releaseArrayRawData(handle) }
    result
}

private class Entry {
    let kv: MMKV
    var refCount: Int64
    let rid: Int64
    init(kv: MMKV, rid: Int64) {
        this.kv = kv
        this.refCount = 1
        this.rid = rid
    }
}

class MMKV {
    private var handle: CPointer<Unit>
    private let id: String
    private var _closed: Bool = false

    private static var _byKey: HashMap<String, Entry> = HashMap<String, Entry>()
    private static var _byRid: HashMap<Int64, String> = HashMap<Int64, String>()
    private static var _nextRid: Int64 = 1
    private static var _exited: Bool = false

    private func _rid(): Int64 {
        match (_byKey.get(id)) {
            case Some(e) => e.rid
            case None => 0
        }
    }

    private static func acquire(key: String, handle: CPointer<Unit>): MMKV {
        match (_byKey.get(key)) {
            case Some(e) =>
                e.refCount += 1
                e.kv
            case None =>
                let rid = _nextRid; _nextRid += 1
                let kv = MMKV(handle, key)
                let e = Entry(kv, rid)
                _byKey[key] = e
                _byRid[rid] = key
                kv
        }
    }

    static func lookup(rid: Int64): ?MMKV {
        match (_byRid.get(rid)) {
            case Some(key) =>
                match (_byKey.get(key)) {
                    case Some(e) => Some(e.kv)
                    case None => None
                }
            case None => None
        }
    }

    static func currentRid(instance: MMKV): Int64 {
        instance._rid()
    }

    private static func release(rid: Int64): Unit {
        match (_byRid.get(rid)) {
            case Some(key) =>
                match (_byKey.get(key)) {
                    case Some(e) =>
                        e.refCount -= 1
                        if (e.refCount <= 0) {
                            _byKey.remove(key)
                            _byRid.remove(rid)
                            e.kv._forceCloseHandle()
                        }
                    case None => ()
                }
            case None => ()
        }
    }

    private static func invalidateKey(key: String): Unit {
        match (_byKey.get(key)) {
            case Some(e) =>
                _byKey.remove(key)
                _byRid.remove(e.rid)
                e.kv._forceCloseHandle()
            case None => ()
        }
    }

    private init(handle: CPointer<Unit>, id: String) {
        this.handle = handle
        this.id = id
        this._closed = false
    }

    static func version(): String {
        fromCString(unsafe { mmkv_version() })
    }

    static func initialize(rootDir: String, logLevel!: LogLevel = LogLevel.Info): String {
        let c = toCString(rootDir)
        let r = unsafe { mmkv_initialize(c, logLevelToInt(logLevel)) }
        unsafe { LibC.free(c) }
        fromCString(r)
    }

    static func onExit(): Unit {
        if (_exited) { return }
        for ((_, e) in _byKey) {
            e.kv._forceCloseHandle()
        }
        _byKey.clear()
        _byRid.clear()
        _nextRid = 1
        unsafe { mmkv_on_exit() }
        _exited = true
    }

    static func defaultInstance(): MMKV {
        defaultInstance(MMKVOptions())
    }

    static func defaultInstance(options: MMKVOptions): MMKV {
        let ctx = buildCOptions(options)
        var opts = ctx.opts
        let h = unsafe { mmkv_default_instance(inout opts) }
        freeCOptions(ctx)
        let key = fromCString(unsafe { mmkv_mmap_id(h) })
        acquire(key, h)
    }

    static func instanceWithId(mmapId: String): MMKV {
        instanceWithId(mmapId, MMKVOptions())
    }

    static func instanceWithId(mmapId: String, options: MMKVOptions): MMKV {
        let idC = toCString(mmapId)
        let ctx = buildCOptions(options)
        var opts = ctx.opts
        let h = unsafe { mmkv_instance_with_id(idC, inout opts) }
        freeCOptions(ctx)
        unsafe { LibC.free(idC) }
        if (h.isNull()) { throw MMKVException(-1, "无法创建 MMKV 实例: mmap_id=\"${mmapId}\"") }
        let key = fromCString(unsafe { mmkv_mmap_id(h) })
        acquire(key, h)
    }

    static func backupOne(mmapId: String, dstDir: String, rootPath!: String = ""): Bool {
        let a = toCString(mmapId)
        let b = toCString(dstDir)
        let c = toCString(rootPath)
        let r = unsafe { mmkv_backup_one(a, b, c) }
        unsafe { LibC.free(a) }
        unsafe { LibC.free(b) }
        unsafe { LibC.free(c) }
        r != 0
    }

    static func restoreOne(mmapId: String, srcDir: String, rootPath!: String = ""): Bool {
        let a = toCString(mmapId)
        let b = toCString(srcDir)
        let c = toCString(rootPath)
        let r = unsafe { mmkv_restore_one(a, b, c) }
        unsafe { LibC.free(a) }
        unsafe { LibC.free(b) }
        unsafe { LibC.free(c) }
        r != 0
    }

    static func backupAll(dstDir: String): UInt64 {
        let c = toCString(dstDir)
        let r = unsafe { mmkv_backup_all(c) }
        unsafe { LibC.free(c) }
        UInt64(r)
    }

    static func restoreAll(srcDir: String): UInt64 {
        let c = toCString(srcDir)
        let r = unsafe { mmkv_restore_all(c) }
        unsafe { LibC.free(c) }
        UInt64(r)
    }

    static func isFileValid(mmapId: String, rootPath!: String = ""): Bool {
        let a = toCString(mmapId)
        let b = toCString(rootPath)
        let r = unsafe { mmkv_is_file_valid(a, b) }
        unsafe { LibC.free(a) }
        unsafe { LibC.free(b) }
        r != 0
    }

    static func checkExist(mmapId: String, rootPath!: String = ""): Bool {
        let a = toCString(mmapId)
        let b = toCString(rootPath)
        let r = unsafe { mmkv_check_exist(a, b) }
        unsafe { LibC.free(a) }
        unsafe { LibC.free(b) }
        r != 0
    }

    static func removeStorage(mmapId: String, rootPath!: String = ""): Bool {
        invalidateKey(mmapId)
        let a = toCString(mmapId)
        let b = toCString(rootPath)
        let r = unsafe { mmkv_remove_storage(a, b) }
        unsafe { LibC.free(a) }
        unsafe { LibC.free(b) }
        r != 0
    }

    static func nameSpace(rootPath: String): Bool {
        let c = toCString(rootPath)
        let r = unsafe { mmkv_name_space(c) }
        unsafe { LibC.free(c) }
        r != 0
    }

    func mmapId(): String {
        id
    }

    func isClosed(): Bool {
        _closed
    }

    func close(): Unit {
        let rid = _rid()
        if (rid == 0) {
            _closed = true
            return
        }
        MMKV.release(rid)
    }

    private func _forceCloseHandle(): Unit {
        _closed = true
        handle = CPointer<Unit>()
    }

    func isMultiProcess(): Bool {
        unsafe { mmkv_is_multi_process(handle) } != 0
    }

    func isReadOnly(): Bool {
        unsafe { mmkv_is_read_only(handle) } != 0
    }

    private var _expireEnabled: Bool = false

    private func ensureExpireEnabled(): Unit {
        if (_expireEnabled) { return }
        unsafe { mmkv_enable_auto_key_expire(handle, 0u32) }
        _expireEnabled = true
    }

    func setBool(key: String, value: Bool, expireSeconds!: UInt32 = 0): Bool {
        if (_closed) { return false }
        let k = toCString(key)
        let v: Int32 = if (value) { 1 } else { 0 }
        let r = if (expireSeconds > 0) {
            ensureExpireEnabled();
            unsafe { mmkv_set_bool_expire(handle, k, v, expireSeconds) }
        } else {
            unsafe { mmkv_set_bool(handle, k, v) }
        }
        unsafe { LibC.free(k) }
        r != 0
    }

    func setInt32(key: String, value: Int32, expireSeconds!: UInt32 = 0): Bool {
        if (_closed) { return false }
        let k = toCString(key)
        let r = if (expireSeconds > 0) {
            ensureExpireEnabled();
            unsafe { mmkv_set_int32_expire(handle, k, value, expireSeconds) }
        } else {
            unsafe { mmkv_set_int32(handle, k, value) }
        }
        unsafe { LibC.free(k) }
        r != 0
    }

    func setUInt32(key: String, value: UInt32, expireSeconds!: UInt32 = 0): Bool {
        if (_closed) { return false }
        let k = toCString(key)
        let r = if (expireSeconds > 0) {
            ensureExpireEnabled();
            unsafe { mmkv_set_uint32_expire(handle, k, value, expireSeconds) }
        } else {
            unsafe { mmkv_set_uint32(handle, k, value) }
        }
        unsafe { LibC.free(k) }
        r != 0
    }

    func setInt64(key: String, value: Int64, expireSeconds!: UInt32 = 0): Bool {
        if (_closed) { return false }
        let k = toCString(key)
        let r = if (expireSeconds > 0) {
            ensureExpireEnabled();
            unsafe { mmkv_set_int64_expire(handle, k, value, expireSeconds) }
        } else {
            unsafe { mmkv_set_int64(handle, k, value) }
        }
        unsafe { LibC.free(k) }
        r != 0
    }

    func setUInt64(key: String, value: UInt64, expireSeconds!: UInt32 = 0): Bool {
        if (_closed) { return false }
        let k = toCString(key)
        let r = if (expireSeconds > 0) {
            ensureExpireEnabled();
            unsafe { mmkv_set_uint64_expire(handle, k, value, expireSeconds) }
        } else {
            unsafe { mmkv_set_uint64(handle, k, value) }
        }
        unsafe { LibC.free(k) }
        r != 0
    }

    func setFloat(key: String, value: Float32, expireSeconds!: UInt32 = 0): Bool {
        if (_closed) { return false }
        let k = toCString(key)
        let r = if (expireSeconds > 0) {
            ensureExpireEnabled();
            unsafe { mmkv_set_float_expire(handle, k, value, expireSeconds) }
        } else {
            unsafe { mmkv_set_float(handle, k, value) }
        }
        unsafe { LibC.free(k) }
        r != 0
    }

    func setDouble(key: String, value: Float64, expireSeconds!: UInt32 = 0): Bool {
        if (_closed) { return false }
        let k = toCString(key)
        let r = if (expireSeconds > 0) {
            ensureExpireEnabled();
            unsafe { mmkv_set_double_expire(handle, k, value, expireSeconds) }
        } else {
            unsafe { mmkv_set_double(handle, k, value) }
        }
        unsafe { LibC.free(k) }
        r != 0
    }

    func setString(key: String, value: String, expireSeconds!: UInt32 = 0): Bool {
        if (_closed) { return false }
        let a = toCString(key)
        let b = toCString(value)
        let r = if (expireSeconds > 0) {
            ensureExpireEnabled();
            unsafe { mmkv_set_string_expire(handle, a, b, expireSeconds) }
        } else {
            unsafe { mmkv_set_string(handle, a, b) }
        }
        unsafe { LibC.free(a) }
        unsafe { LibC.free(b) }
        r != 0
    }

    func setBytes(key: String, value: Array<UInt8>, expireSeconds!: UInt32 = 0): Bool {
        if (_closed) { return false }
        let k = toCString(key)
        let p = bytesToPointer(value)
        let l = UIntNative(value.size)
        let r = if (expireSeconds > 0) {
            ensureExpireEnabled();
            unsafe { mmkv_set_bytes_expire(handle, k, p, l, expireSeconds) }
        } else {
            unsafe { mmkv_set_bytes(handle, k, p, l) }
        }
        unsafe { LibC.free(k) }
        if (!p.isNull()) { unsafe { LibC.free(p) } }
        r != 0
    }

    func getBool(key: String, defaultValue!: Bool = false): Bool {
        if (_closed) { return defaultValue }
        let k = toCString(key)
        let d: Int32 = if (defaultValue) { 1 } else { 0 }
        let r = unsafe { mmkv_get_bool(handle, k, d) }
        unsafe { LibC.free(k) }
        r != 0
    }

    func getInt32(key: String, defaultValue!: Int32 = 0): Int32 {
        if (_closed) { return defaultValue }
        let k = toCString(key)
        let r = unsafe { mmkv_get_int32(handle, k, defaultValue) }
        unsafe { LibC.free(k) }
        r
    }

    func getUInt32(key: String, defaultValue!: UInt32 = 0): UInt32 {
        if (_closed) { return defaultValue }
        let k = toCString(key)
        let r = unsafe { mmkv_get_uint32(handle, k, defaultValue) }
        unsafe { LibC.free(k) }
        r
    }

    func getInt64(key: String, defaultValue!: Int64 = 0): Int64 {
        if (_closed) { return defaultValue }
        let k = toCString(key)
        let r = unsafe { mmkv_get_int64(handle, k, defaultValue) }
        unsafe { LibC.free(k) }
        r
    }

    func getUInt64(key: String, defaultValue!: UInt64 = 0): UInt64 {
        if (_closed) { return defaultValue }
        let k = toCString(key)
        let r = unsafe { mmkv_get_uint64(handle, k, defaultValue) }
        unsafe { LibC.free(k) }
        r
    }

    func getFloat(key: String, defaultValue!: Float32 = 0.0): Float32 {
        if (_closed) { return defaultValue }
        let k = toCString(key)
        let r = unsafe { mmkv_get_float(handle, k, defaultValue) }
        unsafe { LibC.free(k) }
        r
    }

    func getDouble(key: String, defaultValue!: Float64 = 0.0): Float64 {
        if (_closed) { return defaultValue }
        let k = toCString(key)
        let r = unsafe { mmkv_get_double(handle, k, defaultValue) }
        unsafe { LibC.free(k) }
        r
    }

    func getString(key: String, defaultValue!: String = ""): String {
        if (_closed) { return defaultValue }
        let k = toCString(key)
        let len = unsafe { mmkv_get_string(handle, k, CPointer<UInt8>(), UIntNative(0)) }
        if (len == UIntNative(0)) {
            let exists = unsafe { mmkv_contains_key(handle, k) } != 0
            unsafe { LibC.free(k) }
            return if (exists) { "" } else { defaultValue }
        }
        let sz = len + UIntNative(1)
        let b = unsafe { malloc(sz) }
        let u = CPointer<UInt8>(b)
        unsafe { mmkv_get_string(handle, k, u, sz) }
        let r = CString(u).toString()
        unsafe { LibC.free(k) }
        unsafe { LibC.free(b) }
        r
    }

    func getBytes(key: String): Array<UInt8> {
        if (_closed) { return [] }
        let k = toCString(key)
        var o: UIntNative = 0
        let p = unsafe { mmkv_get_bytes(handle, k, inout o) }
        unsafe { LibC.free(k) }
        if (p.isNull()) { return [] }
        let r = pointerToBytes(p, o)
        unsafe { LibC.free(p) }
        r
    }

    func containsKey(key: String): Bool {
        if (_closed) { return false }
        let k = toCString(key)
        let r = unsafe { mmkv_contains_key(handle, k) }
        unsafe { LibC.free(k) }
        r != 0
    }

    func count(filterExpire!: Bool = false): UInt64 {
        if (_closed) { return 0 }
        UInt64(unsafe { mmkv_count(handle, if (filterExpire) { 1 } else { 0 }) })
    }

    func totalSize(): UInt64 {
        if (_closed) { return 0 }
        UInt64(unsafe { mmkv_total_size(handle) })
    }

    func actualSize(): UInt64 {
        if (_closed) { return 0 }
        UInt64(unsafe { mmkv_actual_size(handle) })
    }

    func valueSize(key: String, actualSize!: Bool = true): UInt64 {
        if (_closed) { return 0 }
        let k = toCString(key)
        let r = unsafe { mmkv_value_size(handle, k, if (actualSize) { 1 } else { 0 }) }
        unsafe { LibC.free(k) }
        UInt64(r)
    }

    func removeKey(key: String): Unit {
        if (_closed) { return }
        let k = toCString(key)
        unsafe { mmkv_remove_key(handle, k) }
        unsafe { LibC.free(k) }
    }

    func removeKeys(keys: Array<String>): Unit {
        if (_closed) { return }
        let n = keys.size
        if (n == 0) { return }
        let un = UIntNative(n)
        let kb = unsafe { malloc(un * sizeOf<CPointer<UInt8>>()) }
        let ka = CPointer<CPointer<UInt8>>(kb)
        let lb = unsafe { malloc(un * sizeOf<UInt32>()) }
        let la = CPointer<UInt32>(lb)
        for (i in 0..n) {
            let cs = toCString(keys[i])
            unsafe { (ka + i).write(cs.getChars()) }
            unsafe { (la + i).write(UInt32(keys[i].size)) }
        }
        unsafe { mmkv_remove_keys(handle, ka, la, un) }
        for (i in 0..n) { unsafe { LibC.free(CString(unsafe { (ka + i).read() })) } }
        unsafe { LibC.free(kb) }
        unsafe { LibC.free(lb) }
    }

    func clearAll(keepSpace!: Bool = false): Unit {
        if (_closed) { return }
        unsafe { mmkv_clear_all(handle, if (keepSpace) { 1 } else { 0 }) }
    }

    func allKeys(filterExpire!: Bool = false): Array<String> {
        if (_closed) { return [] }
        var ok = CPointer<CPointer<UInt8>>()
        var ol = CPointer<UInt32>()
        let cnt = unsafe { mmkv_all_keys(handle, if (filterExpire) { 1 } else { 0 }, inout ok, inout ol) }
        let n = Int64(cnt)
        if (n == 0) { return [] }
        var maxLen: UInt32 = 0
        for (i in 0..n) { maxLen = max(maxLen, unsafe { (ol + i).read() }) }
        let keyBuf = unsafe { malloc(UIntNative(maxLen + 1)) }
        var r = Array<String>(n, { _ => "" })
        for (i in 0..n) {
            let kp = unsafe { (ok + i).read() }
            let keyLen = unsafe { (ol + i).read() }
            unsafe { memcpy(keyBuf, CPointer<Unit>(kp), UIntNative(keyLen)) }
            unsafe { (CPointer<UInt8>(keyBuf) + Int64(keyLen)).write(0) }
            r[i] = CString(CPointer<UInt8>(keyBuf)).toString()
        }
        unsafe { LibC.free(keyBuf) }
        unsafe { mmkv_free_keys(ok, ol, cnt) }
        r
    }

    func sync(syncFlag!: SyncFlag = SyncFlag.Async): Unit {
        if (_closed) { return }
        unsafe { mmkv_sync(handle, syncFlagToInt(syncFlag)) }
    }

    func trim(): Unit {
        if (_closed) { return }
        unsafe { mmkv_trim(handle) }
    }

    func clearMemoryCache(): Unit {
        if (_closed) { return }
        unsafe { mmkv_clear_memory_cache(handle) }
    }

    func lock(): Unit {
        if (_closed) { return }
        unsafe { mmkv_lock(handle) }
    }

    func unlock(): Unit {
        if (_closed) { return }
        unsafe { mmkv_unlock(handle) }
    }

    func cryptKey(): Array<UInt8> {
        if (_closed) { return [] }
        var o: UIntNative = 0
        let cs = unsafe { mmkv_crypt_key(handle, inout o) }
        if (cs.isNull() || o == UIntNative(0)) { return [] }
        pointerToBytes(CPointer<Unit>(cs.getChars()), o)
    }

    func rekey(key: Array<UInt8>, aes256!: Bool = false): Bool {
        if (_closed) { return false }
        for (i in 0..key.size) {
            if (key[i] == UInt8(0)) { return false }
        }
        let cs = if (key.size > 0) {
            let b = unsafe { malloc(UIntNative(key.size) + UIntNative(1)) }
            let u = CPointer<UInt8>(b)
            for (i in 0..key.size) { unsafe { (u + i).write(key[i]) } }
            unsafe { (u + key.size).write(UInt8(0)) }
            CString(u)
        } else { CString(CPointer<UInt8>()) }
        let r = unsafe { mmkv_rekey(handle, cs, UIntNative(key.size), if (aes256) { 1 } else { 0 }) }
        if (!cs.isNull()) { unsafe { LibC.free(cs) } }
        r != 0
    }

    func checkResetCryptKey(key: Array<UInt8>, aes256!: Bool = false): Unit {
        if (_closed) { return }
        for (i in 0..key.size) {
            if (key[i] == UInt8(0)) {
                throw MMKVException(-1, "checkResetCryptKey: 密钥不得包含 0x00 字节")
            }
        }
        if (key.size > 0 && cryptKey().size == 0) {
            throw MMKVException(-1, "checkResetCryptKey: 实例当前未加密，不能同步非空密钥。请先用 rekey 完成明文→密文转换")
        }
        let cs = if (key.size > 0) {
            let b = unsafe { malloc(UIntNative(key.size) + UIntNative(1)) }
            let u = CPointer<UInt8>(b)
            for (i in 0..key.size) { unsafe { (u + i).write(key[i]) } }
            unsafe { (u + key.size).write(UInt8(0)) }
            CString(u)
        } else { CString(CPointer<UInt8>()) }
        unsafe { mmkv_check_reset_crypt_key(handle, cs, UIntNative(key.size), if (aes256) { 1 } else { 0 }) }
        if (!cs.isNull()) { unsafe { LibC.free(cs) } }
    }

    func enableAutoKeyExpire(expireSeconds: UInt32): Bool {
        if (_closed) { return false }
        let ok = unsafe { mmkv_enable_auto_key_expire(handle, expireSeconds) } != 0
        if (ok) { _expireEnabled = true }
        ok
    }

    func disableAutoKeyExpire(): Bool {
        if (_closed) { return false }
        let ok = unsafe { mmkv_disable_auto_key_expire(handle) } != 0
        if (ok) { _expireEnabled = false }
        ok
    }

    func enableCompareBeforeSet(): Unit {
        if (_closed) { return }
        unsafe { mmkv_enable_compare_before_set(handle) }
    }

    func disableCompareBeforeSet(): Unit {
        if (_closed) { return }
        unsafe { mmkv_disable_compare_before_set(handle) }
    }

    func importFrom(src: MMKV): UInt64 {
        if (_closed) { return 0 }
        UInt64(unsafe { mmkv_import_from(handle, src.handle) })
    }
}
