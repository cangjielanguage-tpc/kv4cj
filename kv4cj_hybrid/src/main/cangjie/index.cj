package kv4cj

internal import ohos.ark_interop.*

let EXPORT_MODULE = JSModule.registerModule {
    runtime, exports =>

    let reg = { name: String, fn: JSLambda =>
        exports[name] = runtime.function(fn).toJSValue()
    }

    reg("mmkvVersion", bridge_version)
    reg("mmkvInitialize", bridge_initialize)
    reg("mmkvOnExit", bridge_onExit)

    reg("mmkvDefaultInstance", bridge_defaultInstance)
    reg("mmkvInstanceWithId", bridge_instanceWithId)

    reg("mmkvMmapId", bridge_mmapId)
    reg("mmkvClose", bridge_close)
    reg("mmkvIsMultiProcess", bridge_isMultiProcess)
    reg("mmkvIsReadOnly", bridge_isReadOnly)

    reg("mmkvSetBool", bridge_setBool)
    reg("mmkvSetInt32", bridge_setInt32)
    reg("mmkvSetUInt32", bridge_setUInt32)
    reg("mmkvSetInt64", bridge_setInt64)
    reg("mmkvSetUInt64", bridge_setUInt64)
    reg("mmkvSetFloat", bridge_setFloat)
    reg("mmkvSetDouble", bridge_setDouble)
    reg("mmkvSetString", bridge_setString)
    reg("mmkvSetBytes", bridge_setBytes)

    reg("mmkvGetBool", bridge_getBool)
    reg("mmkvGetInt32", bridge_getInt32)
    reg("mmkvGetUInt32", bridge_getUInt32)
    reg("mmkvGetInt64", bridge_getInt64)
    reg("mmkvGetUInt64", bridge_getUInt64)
    reg("mmkvGetFloat", bridge_getFloat)
    reg("mmkvGetDouble", bridge_getDouble)
    reg("mmkvGetString", bridge_getString)
    reg("mmkvGetBytes", bridge_getBytes)

    reg("mmkvContainsKey", bridge_containsKey)
    reg("mmkvCount", bridge_count)
    reg("mmkvTotalSize", bridge_totalSize)
    reg("mmkvActualSize", bridge_actualSize)
    reg("mmkvValueSize", bridge_valueSize)

    reg("mmkvRemoveKey", bridge_removeKey)
    reg("mmkvRemoveKeys", bridge_removeKeys)
    reg("mmkvClearAll", bridge_clearAll)

    reg("mmkvAllKeys", bridge_allKeys)

    reg("mmkvSync", bridge_sync)
    reg("mmkvTrim", bridge_trim)
    reg("mmkvClearMemoryCache", bridge_clearMemoryCache)

    reg("mmkvLock", bridge_lock)
    reg("mmkvUnlock", bridge_unlock)

    reg("mmkvCryptKey", bridge_cryptKey)
    reg("mmkvRekey", bridge_rekey)
    reg("mmkvCheckResetCryptKey", bridge_checkResetCryptKey)

    reg("mmkvEnableAutoKeyExpire", bridge_enableAutoKeyExpire)
    reg("mmkvDisableAutoKeyExpire", bridge_disableAutoKeyExpire)
    reg("mmkvEnableCompareBeforeSet", bridge_enableCompareBeforeSet)
    reg("mmkvDisableCompareBeforeSet", bridge_disableCompareBeforeSet)
    reg("mmkvImportFrom", bridge_importFrom)

    reg("mmkvBackupOne", bridge_backupOne)
    reg("mmkvRestoreOne", bridge_restoreOne)
    reg("mmkvBackupAll", bridge_backupAll)
    reg("mmkvRestoreAll", bridge_restoreAll)

    reg("mmkvIsFileValid", bridge_isFileValid)
    reg("mmkvCheckExist", bridge_checkExist)
    reg("mmkvRemoveStorage", bridge_removeStorage)
    reg("mmkvNameSpace", bridge_nameSpace)
}
