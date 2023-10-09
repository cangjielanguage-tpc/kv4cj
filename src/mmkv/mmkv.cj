/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */

package mmkv

from std import core.*
from std import format.*
from std import collection.*

public type MMKVMode = UInt32
/**
 * Single-process mode. The default mode on an MMKV instance.
 */
public let MMKV_SINGLE_PROCESS: MMKVMode = 0x1
/**
 * Multi-process mode.
 * To enable multi-process accessing of an MMKV instance, you must set this mode whenever you getting that instance.
 */
public let MMKV_MULTI_PROCESS: MMKVMode = 0x2

@C
struct ByteArray {
    var len: UIntNative = 0
    var data: CPointer<Byte> = CPointer<Byte>()
}

@C
struct DataList {
    var size: UIntNative = 0
    var data: CPointer<UIntNative> = CPointer<UIntNative>()
}

public class MMKV {
    var mmkv: UInt64
    let sizeofSize_t: Int64 = unsafe { getSizeofSize_t() }
    private static var gCallbackHandler: MMKVHandler = MMKVHandler()
    private static var rootDir: ?String = None

    init(kv: UInt64) {
        this.mmkv = kv
    }

    /**
     * Initialize MMKV with customize settings.
     * You must call one of the initializeMMKV() methods on App startup process before using MMKV.
     * @param rootDir The root folder of MMKV, defaults to $(FilesDir)/mmkv.
     */
    public static func initializeMMKV(rootDir: String): Unit {
        initializeMMKV(rootDir, MMKVLogInfo, gCallbackHandler)
    }

    /**
     * Initialize MMKV with customize settings.
     * You must call one of the initializeMMKV() methods on App startup process before using MMKV.
     * @param rootDir The root folder of MMKV.
     * @param logLevel The log level of MMKV, defaults to {@link MMKVLogLevel#LevelInfo}.
     */
    public static func initializeMMKV(rootDir: String, logLevel: MMKVLogLevel): Unit {
        initializeMMKV(rootDir, logLevel, gCallbackHandler)
    }

    /**
     * Initialize MMKV with customize settings.
     * You must call one of the initializeMMKV() methods on App startup process before using MMKV.
     * @param rootDir The root folder of MMKV.
     * @param handler The log Redirecting handler.
     */
    public static func initializeMMKV(rootDir: String, handler: MMKVHandler): Unit {
        gCallbackHandler = handler
        initializeMMKV(rootDir, MMKVLogInfo, gCallbackHandler)
    }

    /**
     * Initialize MMKV with customize settings.
     * You must call one of the initializeMMKV() methods on App startup process before using MMKV.
     * @param rootDir The root folder of MMKV.
     * @param logLevel The log level of MMKV, defaults to {@link MMKVLogLevel#LevelInfo}.
     * @param handler The log Redirecting handler.
     */
    public static func initializeMMKV(rootDir: String, logLevel: MMKVLogLevel, handler: MMKVHandler): Unit {
        gCallbackHandler = handler
        unsafe {
            let cstr = LibC.mallocCString(rootDir)
            initializeMMKV_c(cstr, logLevel, gCallbackHandler)
            LibC.free(cstr)
        }
        MMKV.rootDir = rootDir
    }

    /**
     * Notify MMKV that App is about to exit. It's totally fine not calling it at all.
     */
    public static func onExit(): Unit {
        unsafe { onExit_c() }
    }

    private static func checkMMKVHandle(kv: UInt64, mmapID: String): MMKV {
        if (kv == 0) {
            throw MMKVException("Fail to create an MMKV instance [${mmapID}] in native.")
        }
        return MMKV(kv)
    }

    private static func checkRootDir(): Unit {
        match (rootDir) {
            case None => throw MMKVException("You should Call MMKV.initializeMMKV() first.")
            case Some(_) => return
        }
    }

    /**
     * Create the default MMKV instance in single-process mode.
     * @return An MMKV instance.
     */
    public static func defaultMMKV(): MMKV {
        checkRootDir()
        let mode: UInt32 = MMKV_SINGLE_PROCESS
        let cryptKey = CPointer<UInt8>()
        let kv: UInt64 = unsafe { defaultMMKV_c(mode, CString(cryptKey)) }
        return checkMMKVHandle(kv, "mmkv.default")
    }

    /**
     * Create the default MMKV instance in customize process mode, with an encryption key.
     * @param mode The process mode of the MMKV instance.
     * @return An MMKV instance.
     */
    public static func defaultMMKV(mode: UInt32): MMKV {
        checkRootDir()
        let cryptKey = CPointer<UInt8>()
        let kv: UInt64 = unsafe { defaultMMKV_c(mode, CString(cryptKey)) }
        return checkMMKVHandle(kv, "mmkv.default")
    }

    /**
     * Create the default MMKV instance in customize process mode, with an encryption key.
     * @param mode The process mode of the MMKV instance.
     * @param cryptKey The encryption key of the MMKV instance (no more than 16 bytes).
     * @return An MMKV instance.
     */
    public static func defaultMMKV(mode: UInt32, cryptKey: String): MMKV {
        var kv: UInt64 = 0
        unsafe {
            let cstr = LibC.mallocCString(cryptKey)
            kv = defaultMMKV_c(mode, cstr)
            LibC.free(cstr)
        }
        return checkMMKVHandle(kv, "mmkv.default")
    }

    /**
     * Create an MMKV instance with an unique ID (in single-process mode).
     * @param mmapID The unique ID of the MMKV instance.
     * @return An MMKV instance.
     */
    public static func mmkvWithID(mmapID: String): MMKV {
        checkRootDir()
        var kv: UInt64 = 0
        let mode: UInt32 = MMKV_SINGLE_PROCESS
        let cryptKey = CString(CPointer<UInt8>())
        let rootPath = CString(CPointer<UInt8>())
        unsafe {
            let cstr = LibC.mallocCString(mmapID)
            kv = mmkvWithID_c(cstr, mode, cryptKey, rootPath)
            LibC.free(cstr)
        }
        return checkMMKVHandle(kv, mmapID)
    }

    /**
     * Create an MMKV instance in single-process or multi-process mode.
     * @param mmapID The unique ID of the MMKV instance.
     * @param mode The process mode of the MMKV instance.
     * @return An MMKV instance.
     */
    public static func mmkvWithID(mmapID: String, mode: MMKVMode): MMKV {
        checkRootDir()
        var kv: UInt64 = 0
        let cryptKey = CString(CPointer<UInt8>())
        let rootPath = CString(CPointer<UInt8>())
        unsafe {
            let cstr = LibC.mallocCString(mmapID)
            kv = mmkvWithID_c(cstr, mode, cryptKey, rootPath)
            LibC.free(cstr)
        }
        return checkMMKVHandle(kv, mmapID)
    }

    /**
     * Create an MMKV instance in customize process mode, with an encryption key.
     * @param mmapID The unique ID of the MMKV instance.
     * @param mode The process mode of the MMKV instance.
     * @param cryptKey The encryption key of the MMKV instance (no more than 16 bytes).
     * @return An MMKV instance.
     */
    public static func mmkvWithID(mmapID: String, mode: MMKVMode, cryptKey: String): MMKV {
        checkRootDir()
        var kv: UInt64 = 0
        let rootPath = CString(CPointer<UInt8>())
        unsafe {
            let cstrMmapID = LibC.mallocCString(mmapID)
            let cstrCryptKey = LibC.mallocCString(cryptKey)
            kv = mmkvWithID_c(cstrMmapID, mode, cstrCryptKey, rootPath)
            LibC.free(cstrMmapID)
            LibC.free(cstrCryptKey)
        }
        return checkMMKVHandle(kv, mmapID)
    }

    /**
     * Create an MMKV instance in customize folder.
     * @param mmapID The unique ID of the MMKV instance.
     * @param rootPath The folder of the MMKV instance.
     * @return An MMKV instance.
     */
    public static func mmkvWithID(mmapID: String, rootPath: String): MMKV {
        checkRootDir()
        var kv: UInt64 = 0
        let mode: UInt32 = MMKV_SINGLE_PROCESS
        let cryptKey = CString(CPointer<UInt8>())
        unsafe {
            let cstrMmapID = LibC.mallocCString(mmapID)
            let cstrRootPath = LibC.mallocCString(rootPath)
            kv = mmkvWithID_c(cstrMmapID, mode, cryptKey, cstrRootPath)
            LibC.free(cstrMmapID)
            LibC.free(cstrRootPath)
        }
        return checkMMKVHandle(kv, mmapID)
    }

    /**
     * Create an MMKV instance with customize settings all in one.
     * @param mmapID The unique ID of the MMKV instance.
     * @param mode The process mode of the MMKV instance.
     * @param cryptKey The encryption key of the MMKV instance (no more than 16 bytes).
     * @param rootPath The folder of the MMKV instance.
     * @return An MMKV instance.
     */
    public static func mmkvWithID(mmapID: String, mode: MMKVMode, cryptKey: String, rootPath: String): MMKV {
        checkRootDir()
        var kv: UInt64 = 0
        unsafe {
            let cstrMmapID = LibC.mallocCString(mmapID)
            let cstrCryptKey = LibC.mallocCString(cryptKey)
            let cstrRootPath = LibC.mallocCString(rootPath)
            kv = mmkvWithID_c(cstrMmapID, mode, cstrCryptKey, cstrRootPath)
            LibC.free(cstrMmapID)
            LibC.free(cstrCryptKey)
            LibC.free(cstrRootPath)
        }
        return checkMMKVHandle(kv, mmapID)
    }

    public func set(key: String, value: Bool): Bool {
        var ret: Bool
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = setBool_c(mmkv, cstr, value)
            LibC.free(cstr)
        }
        return ret
    }

    public func set(key: String, value: Int32): Bool {
        var ret: Bool
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = setInt32_t_c(mmkv, cstr, value)
            LibC.free(cstr)
        }
        return ret
    }

    public func set(key: String, value: UInt32): Bool {
        var ret: Bool
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = setUint32_t_c(mmkv, cstr, value)
            LibC.free(cstr)
        }
        return ret
    }

    public func set(key: String, value: Int64): Bool {
        var ret: Bool
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = setInt64_t_c(mmkv, cstr, value)
            LibC.free(cstr)
        }
        return ret
    }

    public func set(key: String, value: UInt64): Bool {
        var ret: Bool
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = setUint64_t_c(mmkv, cstr, value)
            LibC.free(cstr)
        }
        return ret
    }

    public func set(key: String, value: Float32): Bool {
        var ret: Bool
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = setFloat_c(mmkv, cstr, value)
            LibC.free(cstr)
        }
        return ret
    }

    public func set(key: String, value: Float64): Bool {
        var ret: Bool
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = setDouble_c(mmkv, cstr, value)
            LibC.free(cstr)
        }
        return ret
    }

    public func set(key: String, value: String): Bool {
        var ret: Bool
        unsafe {
            let cstrKey = LibC.mallocCString(key)
            let cstrValue =LibC.mallocCString(value)
            ret = setString_c(mmkv, cstrKey, cstrValue)
            LibC.free(cstrKey)
            LibC.free(cstrValue)
        }
        return ret
    }

    public func set(key: String, value: Array<Byte>): Bool {
        let ptrValue = unsafe { acquireArrayRawData(value) }
        var ptrArr = CPointer<ByteArray>(unsafe { malloc(UIntNative(sizeofSize_t * 2)) }) // arr
        if (ptrArr.isNull()) {
            throw MMKVException("Malloc failed!")
        }
        var arr = ByteArray()
        arr.len = UIntNative(value.size)
        arr.data = CPointer<Byte>(ptrValue.pointer)
        unsafe { ptrArr.write(arr) }

        var ret: Bool
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = setBytes_c(mmkv, cstr, ptrArr)
            LibC.free(cstr)
            releaseArrayRawData(ptrValue)
            free(CPointer<Unit>(ptrArr))
        }

        return ret
    }

    public func set(key: String, value: HashSet<String>): Bool {
        var pDataList: CPointer<DataList> = CPointer<DataList>()

        if (!value.isEmpty()) {
            var itset = value.iterator()
            let size = value.size
            pDataList = CPointer<DataList>(unsafe { malloc(UIntNative(sizeofSize_t * (size + 1))) })
            if (pDataList.isNull()) {
                throw MMKVException("Malloc failed!")
            }
            var pList = CPointer<UIntNative>(pDataList)
            unsafe { pList.write(0, UIntNative(size)) }
            for (i in 0..size) {
                var element = itset.next()
                match (element) {
                    case Some(v) =>
                        unsafe {
                            let cstr = LibC.mallocCString(v)
                            var ptr = cstr.getChars()
                            pList.write(i + 1, ptr.toUIntNative())
                        }
                    case None => break
                }
            }
        } else {
            pDataList = CPointer<DataList>(unsafe { malloc(UIntNative(sizeofSize_t * 2)) })
            if (pDataList.isNull()) {
                throw MMKVException("Malloc failed!")
            }
            let dataList = DataList()
            unsafe { pDataList.write(dataList) }
        }

        var ret: Bool
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = setStringSet_c(mmkv, cstr, pDataList)
            LibC.free(cstr)
        }

        if (!value.isEmpty()) {
            for (i in 0..value.size) {
                var pList = CPointer<CPointer<UIntNative>>(pDataList)
                unsafe { pList.read(i + 1).asResource().close() }
            }
        }
        unsafe{ free(CPointer<Unit>(pDataList)) }

        return ret

    }

    public func getBool(key: String, defaultValue!: Bool = false): Bool {
        var ret: Bool
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = getBool_c(mmkv, cstr, defaultValue)
            LibC.free(cstr)
        }
        return ret
    }

    public func getInt32(key: String, defaultValue!: Int32 = 0): Int32 {
        var ret: Int32
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = getInt32_c(mmkv, cstr, defaultValue)
            LibC.free(cstr)
        }
        return ret
    }

    public func getUInt32(key: String, defaultValue!: UInt32 = 0): UInt32 {
        var ret: UInt32
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = getUInt32_c(mmkv, cstr, defaultValue)
            LibC.free(cstr)
        }
        return ret
    }

    public func getInt64(key: String, defaultValue!: Int64 = 0): Int64 {
        var ret: Int64
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = getInt64_c(mmkv, cstr, defaultValue)
            LibC.free(cstr)
        }
        return ret
    }

    public func getUInt64(key: String, defaultValue!: UInt64 = 0): UInt64 {
        var ret: UInt64
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = getUInt64_c(mmkv, cstr, defaultValue)
            LibC.free(cstr)
        }
        return ret
    }

    public func getFloat32(key: String, defaultValue!: Float32 = 0.0): Float32 {
        var ret: Float32
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = getFloat_c(mmkv, cstr, defaultValue)
            LibC.free(cstr)
        }
        return ret
    }

    public func getFloat64(key: String, defaultValue!: Float64 = 0.0): Float64 {
        var ret: Float64
        unsafe {
            let cstr = LibC.mallocCString(key)
            ret = getDouble_c(mmkv, cstr, defaultValue)
            LibC.free(cstr)
        }
        return ret
    }

    public func getString(key: String, defaultValue: String): String {
        var ptr: CString
        unsafe {
            let cstr = LibC.mallocCString(key)
            ptr = getString_c(mmkv, cstr)
            LibC.free(cstr)
        }
        // var ptr: CString = unsafe { getString_c(mmkv, CString(key)) }
        if (!ptr.isNull()) {
            var str = ptr.toString()
            unsafe { ptr.asResource().close() }
            return str
        } else {
            return defaultValue
        }
    }

    public func getString(key: String): String {
        var defaultValue: String = ""
        return getString(key, defaultValue)
    }

    public func getBytes(key: String): Array<Byte> {
        var array: Array<Byte> = Array<Byte>()
        return getBytes(key, array)
    }

    public func getBytes(key: String, defaultValue: Array<Byte>): Array<Byte> {
        var array: Array<Byte> = Array<Byte>()
        var ptrArr: CPointer<ByteArray>
        unsafe {
            let cstr = LibC.mallocCString(key)
            ptrArr = getBytes_c(mmkv, cstr)
            LibC.free(cstr)
        }
        if (ptrArr.isNotNull()) {
            var arr = unsafe { ptrArr.read() }
            var len: Int64 = Int64(arr.len)
            var ptrArrData = CPointer<Byte>(arr.data)

            array = Array<Byte>(len, item: 0)
            for (i in 0..len) {
                array[i] = unsafe { ptrArrData.read(i) }
            }

            if (len > 0) {
                unsafe { free(CPointer<Unit>(ptrArrData)) }
            }
            unsafe { free(CPointer<Unit>(ptrArr)) }

            return array
        } else {
            return defaultValue
        }
    }

    public func getStringSet(key: String): HashSet<String> {
        var set = HashSet<String>()
        return getStringSet(key, set)
    }

    public func getStringSet(key: String, defaultValue: HashSet<String>): HashSet<String> {
        var set = HashSet<String>()
        var pDataList: CPointer<DataList>
        unsafe {
            let cstr = LibC.mallocCString(key)
            pDataList = getStringSet_c(mmkv, cstr)
            LibC.free(cstr)
        }
        if (pDataList.isNotNull()) {
            var dataList = unsafe { pDataList.read() }
            let size: Int64 = Int64(dataList.size)
            var ptr = unsafe { CPointer<CPointer<UIntNative>>(pDataList) + 1 }
            for (i in 0..size) {
                var pcstr = unsafe { CPointer<UInt8>(ptr.read(i)) }
                set.put(CString(pcstr).toString())
                unsafe { free(CPointer<Unit>(pcstr)) }
            }

            unsafe { free(CPointer<Unit>(pDataList)) }

            return set
        } else {
            return defaultValue
        }
    }

    /**
     * Batch remove some keys from the MMKV instance.
     * @param arrKeys The keys to be removed.
     */
    public func removeValuesForKeys(arrKeys: Array<String>): Unit {
        if (!arrKeys.isEmpty()) {
            var size: Int64 = arrKeys.size
            var ptr: CPointer<UIntNative> = CPointer<UIntNative>(unsafe { malloc(UIntNative(sizeofSize_t * (size + 1))) })
            if (ptr.isNull()) {
                throw MMKVException("Malloc failed!")
            }
            unsafe { ptr.write(0, UIntNative(size)) }
            for (i in 0..size) {
                unsafe {
                    let cstr = LibC.mallocCString(arrKeys[i])
                    ptr.write(i + 1, cstr.getChars().toUIntNative())
                }
            }
            var dataList: CPointer<DataList> = CPointer<DataList>(ptr)
            unsafe { removeValuesForKeys_c(mmkv, dataList) }
            unsafe {
                let p = CPointer<CPointer<UIntNative>>(ptr)
                for (i in 0..size) {
                    p.read(i + 1).asResource().close()
                }
                free(CPointer<Unit>(ptr))
            }
        }
    }

    public func removeValueForKey(key: String): Unit {
        unsafe {
            let cstr = LibC.mallocCString(key)
            removeValueForKey_c(mmkv, cstr)
            LibC.free(cstr)
        }
    }

    /**
     * Clear all the key-values inside the MMKV instance.
     */
    public func clearAll(): Unit {
        unsafe { clearAll_c(mmkv) }
    }

    /**
     * The {@link #totalSize()} of an MMKV instance won't reduce after deleting key-values,
     * call this method after lots of deleting if you care about disk usage.
     * Note that {@link #clearAll()}  has a similar effect.
     */
    public func trim(): Unit {
        unsafe { trim_c(mmkv) }
    }

    /**
     * Call this method if the MMKV instance is no longer needed in the near future.
     * Any subsequent call to any MMKV instances with the same ID is undefined behavior.
     */
    public func close(): Unit {
        unsafe { close_c(mmkv) }
    }

    /**
     * Save all mmap memory to file synchronously.
     * You don't need to call this, really, I mean it.
     * Unless you worry about the device running out of battery.
     */
    public func sync(): Unit {
        unsafe { sync_c(mmkv, true) }
    }

    /**
     * Save all mmap memory to file asynchronously.
     * No need to call this unless you worry about the device running out of battery.
     */
    public func async(): Unit {
        unsafe { sync_c(mmkv, false) }
    }

    /**
     * Clear memory cache of the MMKV instance.
     * You can call it on memory warning.
     * Any subsequent call to the MMKV instance will trigger all key-values loading from the file again.
     */
    public func clearMemoryCache(): Unit {
        unsafe { clearMemoryCache_c(mmkv) }
    }

    /**
     * Exclusively inter-process lock the MMKV instance.
     * It will block and wait until it successfully locks the file.
     * It will make no effect if the MMKV instance is created with {@link #SINGLE_PROCESS_MODE}.
     */
    public func lock(): Unit {
        unsafe { lock_c(mmkv) }
    }

    /**
     * Exclusively inter-process unlock the MMKV instance.
     * It will make no effect if the MMKV instance is created with {@link #SINGLE_PROCESS_MODE}.
     */
    public func unlock(): Unit {
        unsafe { unlock_c(mmkv) }
    }

    /**
     * Try exclusively inter-process lock the MMKV instance.
     * It will not block if the file has already been locked by another process.
     * It will make no effect if the MMKV instance is created with {@link #SINGLE_PROCESS_MODE}.
     * @return True if successfully locked, otherwise return immediately with False.
     */
    public func tryLock(): Bool {
        unsafe { tryLock_c(mmkv) }
    }

    /**
     * @return The root folder of MMKV, defaults to $(FilesDir)/mmkv.
     */
    public static func getRootDir(): String {
        return rootDir.getOrThrow()
    }

    /**
     * backup one MMKV instance to dstDir
     * @param mmapID the MMKV ID to backup
     * @param dstDir the backup destination directory
     */
    public static func backupOneToDirectory(mmapID: String, dstDir: String): Bool {
        let ret: Bool
        unsafe {
            let cstrMmapID = LibC.mallocCString(mmapID)
            let cstrDstDir = LibC.mallocCString(dstDir)
            ret = backupOne(cstrMmapID, cstrDstDir, CString(CPointer<UInt8>()))
            LibC.free(cstrMmapID)
            LibC.free(cstrDstDir)
        }
        return ret
    }

    /**
     * backup one MMKV instance to dstDir
     * @param mmapID the MMKV ID to backup
     * @param rootPath the customize root path of the MMKV, if null then backup from the root dir of MMKV
     * @param dstDir the backup destination directory
     */
    public static func backupOneToDirectory(mmapID: String, dstDir: String, rootPath: String): Bool {
        let ret: Bool
        unsafe {
            let cstrMmapID = LibC.mallocCString(mmapID)
            let cstrDstDir = LibC.mallocCString(dstDir)
            let cstrRootPath = LibC.mallocCString(rootPath)
            ret = backupOne(cstrMmapID, cstrDstDir, cstrRootPath)
            LibC.free(cstrMmapID)
            LibC.free(cstrDstDir)
            LibC.free(cstrRootPath)
        }
        return ret
    }

    /**
     * restore one MMKV instance from srcDir
     * @param mmapID the MMKV ID to restore
     * @param srcDir the restore source directory
     */
    public static func restoreOneFromDirectory(mmapID: String, srcDir: String): Bool {
        let ret: Bool
        unsafe {
            let cstrMmapID = LibC.mallocCString(mmapID)
            let cstrSrcDir = LibC.mallocCString(srcDir)
            ret = restoreOne(cstrMmapID, cstrSrcDir, CString(CPointer<UInt8>()))
            LibC.free(cstrMmapID)
            LibC.free(cstrSrcDir)
        }
        return ret
    }

    /**
     * restore one MMKV instance from srcDir
     * @param mmapID the MMKV ID to restore
     * @param srcDir the restore source directory
     * @param rootPath the customize root path of the MMKV, if null then restore to the root dir of MMKV
     */
    public static func restoreOneFromDirectory(mmapID: String, srcDir: String, rootPath: String): Bool {
        let ret: Bool
        unsafe {
            let cstrMmapID = LibC.mallocCString(mmapID)
            let cstrSrcDir = LibC.mallocCString(srcDir)
            let cstrRootPath = LibC.mallocCString(rootPath)
            ret = restoreOne(cstrMmapID, cstrSrcDir, cstrRootPath)
            LibC.free(cstrMmapID)
            LibC.free(cstrSrcDir)
            LibC.free(cstrRootPath)
        }
        return ret
    }

    /**
     * backup all MMKV instance to dstDir
     * @param dstDir the backup destination directory
     * @return count of MMKV successfully backuped
     */
    public static func backupAllToDirectory(dstDir: String): UInt64 {
        let ret: UInt64
        unsafe {
            let cstrDstDir = LibC.mallocCString(dstDir)
            ret = backupAll(cstrDstDir, CString(CPointer<UInt8>()))
            LibC.free(cstrDstDir)
        }
        return ret
    }

    /**
     * backup all MMKV instance to dstDir
     * @param dstDir the backup destination directory
     * @param rootPath the customize root path of the MMKV, if null then backup from the root dir of MMKV
     * @return count of MMKV successfully backuped
     */
    public static func backupAllToDirectory(dstDir: String, rootPath: String): UInt64 {
        let ret: UInt64
        unsafe {
            let cstrDstDir = LibC.mallocCString(dstDir)
            let cstrRootPath = LibC.mallocCString(rootPath)
            ret = backupAll(cstrDstDir, cstrRootPath)
            LibC.free(cstrDstDir)
            LibC.free(cstrRootPath)
        }
        return ret
    }

    /**
     * restore all MMKV instance from srcDir
     * @param srcDir the restore source directory
     * @return count of MMKV successfully restored
     */
    public static func restoreAllFromDirectory(srcDir: String): UInt64 {
        let ret: UInt64
        unsafe {
            let cstrSrcDir = LibC.mallocCString(srcDir)
            ret = restoreAll(cstrSrcDir, CString(CPointer<UInt8>()))
            LibC.free(cstrSrcDir)
        }
        return ret
    }

    /**
     * restore all MMKV instance from srcDir
     * @param srcDir the restore source directory
     * @param rootPath the customize root path of the MMKV, if null then restore to the root dir of MMKV
     * @return count of MMKV successfully restored
     */
    public static func restoreAllFromDirectory(srcDir: String, rootPath: String): UInt64 {
        let ret: UInt64
        unsafe {
            let cstrSrcDir = LibC.mallocCString(srcDir)
            let cstrRootPath = LibC.mallocCString(rootPath)
            ret = restoreAll(cstrSrcDir, cstrRootPath)
            LibC.free(cstrSrcDir)
            LibC.free(cstrRootPath)
        }
        return ret
    }

    /**
     * Check inter-process content change manually.
     */
    public func checkContentChanged(): Unit {
        unsafe { checkContentChanged_c(mmkv) }
    }

    static func checkLogLevel(level: MMKVLogLevel): MMKVLogLevel {
        if (level >= MMKVLogDebug && level <= MMKVLogNone) {
            return level
        } else {
            throw MMKVException("Log level ${level} is illegal value!")
        }
    }

    /**
     * Set the log level of MMKV.
     * @param level Defaults to {@link MMKVLogLevel#LevelInfo}.
     */
    public static func setLogLevel(level: MMKVLogLevel): Unit {
        let logLevel = checkLogLevel(level)
        unsafe { setLogLevel_c(logLevel) }
    }

    /**
     * Register a handler for MMKV log redirecting, and error handling.
     * @deprecated This method is deprecated.
     * Use the {@link #initialize(Context, String, LibLoader, MMKVLogLevel, MMKVHandler)} method instead.
     */
    public static func registerHandler(handler: MMKVHandler): Unit {
        gCallbackHandler = handler
        unsafe { setCallbackHandler(gCallbackHandler) }
    }

    /**
     * Unregister the handler for MMKV.
     */
    public static func unregiserHandler(): Unit {
        gCallbackHandler = MMKVHandler()
        unsafe { setCallbackHandler(gCallbackHandler) }
    }

    /**
     * Check whether the MMKV file is valid or not.
     * Note: Don't use this to check the existence of the instance, the result is undefined on nonexistent files.
     */
    public static func isFileValid(mmapID: String): Bool {
        let ret: Bool
        unsafe {
            let cstrMmapID = LibC.mallocCString(mmapID)
            ret = isFileValid_c(cstrMmapID, CString(CPointer<UInt8>()))
            LibC.free(cstrMmapID)
        }
        return ret
    }

    /**
     * Check whether the MMKV file is valid or not on customize folder.
     * @param mmapID The unique ID of the MMKV instance.
     * @param rootPath The folder of the MMKV instance, defaults to $(FilesDir)/mmkv.
     */
    public static func isFileValid(mmapID: String, rootPath: String): Bool {
        let ret: Bool
        unsafe {
            let cstrMmapID = LibC.mallocCString(mmapID)
            let cstrRootPath = LibC.mallocCString(rootPath)
            ret = isFileValid_c(cstrMmapID, cstrRootPath)
            LibC.free(cstrMmapID)
            LibC.free(cstrRootPath)
        }
        return ret
    }

    public static func pageSize(): Int64 {
        unsafe { pageSize_c() }
    }

    public func creatBuffer(size: UIntNative): UIntNative {
        var CPtrAddr: CPointer<Unit> = unsafe { malloc(size) }
        if (CPtrAddr.isNull()) {
                throw MMKVException("Malloc failed!")
            }
        var UIntPtrAddr: UIntNative = CPtrAddr.toUIntNative()
        return UIntPtrAddr
    }

    public func CPtrCoercion(UIntPtrAddr: UIntNative): CPointer<Unit> {
        return unsafe { CPtrCoercion_c(UIntPtrAddr) }
    }
    public func destoryBuffer(UIntPtrAddr: UIntNative): Unit {
        var CPtrAddr: CPointer<Unit> = CPtrCoercion(UIntPtrAddr)
        unsafe { free(CPtrAddr) }
    }

    /**
     * Write the value of the key to the native buffer.
     * @return The size written. Return -1 on any error.
     */
    public func writeValueToBuffer(key: String, UIntPtrAddr: UIntNative, size: Int32): Int32 {
        var CPtrAddr: CPointer<Unit> = CPtrCoercion(UIntPtrAddr)
        unsafe {
            var cstr = LibC.mallocCString(key)
            var ret = writeValueToBuffer_c(mmkv, cstr, CPtrAddr, size)
            LibC.free(cstr)
            return ret
        }
    }

    /**
     * Get the size consumption of the key's value.
     * Note: might be a little bigger than value's length.
     * @param key The key of the value.
     * @param actualSize whether or not actual Size
     */
    public func getValueSize(key: String, actualSize: Bool): UInt64 {
        unsafe {
            var cstr = LibC.mallocCString(key)
            var ret = getValueSize_c(mmkv, cstr, actualSize)
            LibC.free(cstr)
            return ret
        }
    }

    /**
     * Check whether or not MMKV contains the key.
     * @param key The key of the value.
     */
    public func containsKey(key: String): Bool {
        unsafe {
            var cstr = LibC.mallocCString(key)
            var ret = containsKey_c(mmkv, cstr)
            LibC.free(cstr)
            return ret
        }
    }

    /**
     * @return The total count of all the keys.
     */
    public func count(): UInt64 {
        return unsafe {count_c(mmkv)}
    }

    /**
     * Get the size of the underlying file. Align to the disk block size, typically 4K for an Android device.
     */
    public func totalSize(): UInt64 {
        return unsafe {totalSize_c(mmkv)}
    }

    /**
     * Get the actual used size of the MMKV instance.
     * This size might increase and decrease as MMKV doing insertion and full write back.
     */
    public func actualSize(): UInt64 {
        return unsafe {actualSize_c(mmkv)}
    }

    /**
     * @return All the keys.
     */
    public func allKeys():HashSet<String> {
        var set = HashSet<String>()
        let pDataList: CPointer<DataList> = unsafe { allKeys_c(mmkv) }
        if (pDataList.isNotNull()) {
            var dataList = unsafe { pDataList.read() }
            let len: Int64 = Int64(dataList.size)
            var ptr = unsafe { CPointer<CPointer<UIntNative>>(pDataList) + 1 }
            for (i in 0..len) {
                var pcstr = unsafe { CPointer<UInt8>(ptr.read(i)) }
                set.put(CString(pcstr).toString())
                unsafe { free(CPointer<Unit>(pcstr)) }
            }

            unsafe { free(CPointer<Unit>(pDataList)) }
            return set
        } else {
            return set //HashSet<None<String>>
        }
    }

    /**
     * @return The unique ID of the MMKV instance.
     */
    public func mmapID(): String {
        var ret_str: CString = unsafe {mmapID_c(mmkv)}
        return ret_str.toString()
    }

    /**
     * @return The encryption key (no more than 16 bytes).
     */
    public func cryptKey(): String {
        var ret_str: CString = unsafe {cryptKey_c(mmkv)}
        return ret_str.toString()
    }

    /**
     * Transform plain text into encrypted text, or vice versa by passing a null encryption key.
     * You can also change existing crypt key with a different cryptKey.
     * @param cryptKey The new encryption key (no more than 16 bytes).
     * @return True if success, otherwise False.
     */
    public func reKey(cryptKey: String): Bool {
        unsafe {
            var cstr = LibC.mallocCString(cryptKey)
            var ret = reKey_c(mmkv, cstr)
            LibC.free(cstr)
            return ret
        }
    }

    /**
     * Just reset the encryption key (will not encrypt or decrypt anything).
     * Usually you should call this method after another process has {@link #reKey(String)} the multi-process MMKV instance.
     * @param cryptKey The new encryption key (no more than 16 bytes).
     */
    public func checkReSetCryptKey(cryptKey: String): Unit {
        unsafe {
            var cstr = LibC.mallocCString(cryptKey)
            checkReSetCryptKey_c(mmkv, cstr)
            LibC.free(cstr)
        }
    }

}