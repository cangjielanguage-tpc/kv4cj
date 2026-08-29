package kv4cj

internal import ohos.ark_interop.*
import kit.PerformanceAnalysisKit.Hilog

private let SB_DOMAIN: UInt32 = 0x0000
private let SB_TAG: String = "KV4CJ"

private func safeBridge(
    name: String,
    body: () -> JSValue
): JSValue {
    try {
        body()
    } catch (e: Exception) {
        Hilog.error(SB_DOMAIN, SB_TAG, "[KV4CJ] ${name} 异常: ${e.toString()}")
        let frames = e.getStackTrace()
        for (i in 0..frames.size) {
            let f = frames[i]
            Hilog.error(SB_DOMAIN, SB_TAG,
                "[KV4CJ]     at ${f.declaringClass}.${f.methodName}(${f.fileName}:${f.lineNumber})")
        }
        throw e
    }
}

private func F64_I32(v: Float64): Int32 { Int32(Int64(v)) }
private func F64_U32(v: Float64): UInt32 { UInt32(Int64(v)) }
private func F64_I64(v: Float64): Int64 { Int64(v) }
private func F64_U64(v: Float64): UInt64 { UInt64(Int64(v)) }
private func F64_F32(v: Float64): Float32 { Float32(v) }

private func getHandle(info: JSCallInfo): Int64 { F64_I64(info[0].toNumber()) }
private func logLevelFromInt(v: Int32): LogLevel { if (v == 0) { LogLevel.Debug } else if (v == 2) { LogLevel.Warning } else if (v == 3) { LogLevel.Error } else if (v == 4) { LogLevel.None } else { LogLevel.Info } }

private func csvToBytes(s: String): Array<UInt8> {
    if (s.size == 0) { return [] }
    let COMMA: UInt8 = 44; let ZERO: UInt8 = 48; let NINE: UInt8 = 57
    var count = 1
    for (i in 0..s.size) { if (s[i] == COMMA) { count += 1 } }
    let r = Array<UInt8>(count, { _ => UInt8(0) })
    var start = 0; var idx = 0
    for (j in 0..s.size) {
        if (s[j] == COMMA || j == s.size - 1) {
            let end = if (j == s.size - 1) { s.size } else { j }
            var num: Int64 = 0
            for (k in start..end) {
                let byteVal = s[k]
                if (byteVal >= ZERO && byteVal <= NINE) { num = num * 10 + Int64(Int32(byteVal) - Int32(ZERO)) }
            }
            r[idx] = UInt8(num & 0xFF); idx += 1; start = j + 1
        }
    }
    r
}
private func bytesToCsv(data: Array<UInt8>): String {
    if (data.size == 0) { return "" }
    var s = (data[0] & 0xFFu8).toString()
    for (i in 1..data.size) { s = "${s},${(data[i] & 0xFFu8)}" }
    s
}

private let COMMA_B: UInt8 = 44
private let BACKSLASH_B: UInt8 = 92

private func stringsToCsv(arr: Array<String>): String {
    if (arr.size == 0) { return "" }
    var cap = 0
    for (i in 0..arr.size) { cap += arr[i].size * 2 + 1 }
    let buf = unsafe { malloc(UIntNative(cap)) }
    var w = 0
    for (i in 0..arr.size) {
        if (i > 0) { unsafe { (CPointer<UInt8>(buf) + Int64(w)).write(COMMA_B) }; w += 1 }
        let k = arr[i]
        for (b in 0..k.size) {
            let c = k[b]
            if (c == BACKSLASH_B || c == COMMA_B) {
                unsafe { (CPointer<UInt8>(buf) + Int64(w)).write(BACKSLASH_B) }; w += 1
            }
            unsafe { (CPointer<UInt8>(buf) + Int64(w)).write(c) }; w += 1
        }
    }
    unsafe { (CPointer<UInt8>(buf) + Int64(w)).write(UInt8(0)) }
    let s = CString(CPointer<UInt8>(buf)).toString()
    unsafe { LibC.free(buf) }
    s
}

private func csvToStrings(s: String): Array<String> {
    if (s.size == 0) { return [] }
    var count = 1
    var i = 0
    while (i < s.size) {
        if (s[i] == BACKSLASH_B) { i += 2; continue }
        if (s[i] == COMMA_B) { count += 1 }
        i += 1
    }
    let r = Array<String>(count, { _ => "" })
    var idx = 0
    var start = 0
    i = 0
    while (i <= s.size) {
        if (i < s.size && s[i] == BACKSLASH_B) { i += 2; continue }
        if (i == s.size || s[i] == COMMA_B) {
            let segEnd = i
            let buf = unsafe { malloc(UIntNative(segEnd - start + 1)) }
            var w = 0
            var j = start
            while (j < segEnd) {
                if (s[j] == BACKSLASH_B && j + 1 < segEnd) {
                    unsafe { (CPointer<UInt8>(buf) + Int64(w)).write(s[j + 1]) }
                    w += 1; j += 2
                } else {
                    unsafe { (CPointer<UInt8>(buf) + Int64(w)).write(s[j]) }
                    w += 1; j += 1
                }
            }
            unsafe { (CPointer<UInt8>(buf) + Int64(w)).write(UInt8(0)) }
            r[idx] = CString(CPointer<UInt8>(buf)).toString()
            unsafe { LibC.free(buf) }
            idx += 1
            start = i + 1
            if (i == s.size) { break }
        }
        i += 1
    }
    r
}

private func jsToOptions(ctx: JSContext, v: JSValue): MMKVOptions {
    let opt = MMKVOptions()
    if (!v.isObject()) { return opt }
    let obj = v.asObject()
    if (obj.hasProperty("mode") && obj["mode"].isNumber()) { opt.mode = F64_I32(obj["mode"].toNumber()) }
    if (obj.hasProperty("cryptKey") && obj["cryptKey"].isString()) { let kb = csvToBytes(obj["cryptKey"].toString(ctx)); if (kb.size > 0) { opt.cryptKey = Some(kb) } }
    if (obj.hasProperty("aes256") && obj["aes256"].isBoolean()) { opt.aes256 = obj["aes256"].toBoolean() }
    if (obj.hasProperty("rootPath") && obj["rootPath"].isString()) { opt.rootPath = Some(obj["rootPath"].toString(ctx)) }
    if (obj.hasProperty("expectedCapacity") && obj["expectedCapacity"].isNumber()) { opt.expectedCapacity = UInt64(F64_I64(obj["expectedCapacity"].toNumber())) }
    if (obj.hasProperty("enableKeyExpire") && obj["enableKeyExpire"].isBoolean()) { opt.enableKeyExpire = Some(obj["enableKeyExpire"].toBoolean()) }
    if (obj.hasProperty("expiredInSeconds") && obj["expiredInSeconds"].isNumber()) { opt.expiredInSeconds = F64_U32(obj["expiredInSeconds"].toNumber()) }
    if (obj.hasProperty("enableCompareBeforeSet") && obj["enableCompareBeforeSet"].isBoolean()) { opt.enableCompareBeforeSet = obj["enableCompareBeforeSet"].toBoolean() }
    if (obj.hasProperty("recoverStrategy") && obj["recoverStrategy"].isNumber()) { let rv = F64_I32(obj["recoverStrategy"].toNumber()); if (rv == 0) { opt.recoverStrategy = Some(RecoveryStrategy.Discard) } else if (rv == 1) { opt.recoverStrategy = Some(RecoveryStrategy.Recover) } }
    if (obj.hasProperty("itemSizeLimit") && obj["itemSizeLimit"].isNumber()) { opt.itemSizeLimit = F64_U32(obj["itemSizeLimit"].toNumber()) }
    opt
}

func bridge_version(ctx: JSContext, info: JSCallInfo): JSValue { ctx.string(MMKV.version()).toJSValue() }
func bridge_initialize(ctx: JSContext, info: JSCallInfo): JSValue {
    let rootDir = info[0].toString(ctx)
    let logLevel: Int32 = if (!info[1].isUndefined() && info[1].isNumber()) { F64_I32(info[1].toNumber()) } else { 1 }
    return safeBridge("initialize") {
        ctx.string(MMKV.initialize(rootDir, logLevel: logLevelFromInt(logLevel))).toJSValue()
    }
}
func bridge_onExit(ctx: JSContext, info: JSCallInfo): JSValue {
    MMKV.onExit()
    ctx.undefined().toJSValue()
}

func bridge_defaultInstance(ctx: JSContext, info: JSCallInfo): JSValue {
    let hasOpts = !info[0].isUndefined()
    return safeBridge("defaultInstance") {
        let kv = if (hasOpts) { MMKV.defaultInstance(jsToOptions(ctx, info[0])) } else { MMKV.defaultInstance() }
        ctx.number(Float64(MMKV.currentRid(kv))).toJSValue()
    }
}
func bridge_instanceWithId(ctx: JSContext, info: JSCallInfo): JSValue {
    if (!info[0].isString()) { return ctx.number(-1.0).toJSValue() }
    let id = info[0].toString(ctx)
    let hasOpts = !info[1].isUndefined()
    return safeBridge("instanceWithId") {
        let kv = if (hasOpts) { MMKV.instanceWithId(id, jsToOptions(ctx, info[1])) } else { MMKV.instanceWithId(id) }
        ctx.number(Float64(MMKV.currentRid(kv))).toJSValue()
    }
}

func bridge_mmapId(ctx: JSContext, info: JSCallInfo): JSValue {
    match (MMKV.lookup(getHandle(info))) { case None => ctx.string("").toJSValue(); case Some(kv) => ctx.string(kv.mmapId()).toJSValue() }
}
func bridge_close(ctx: JSContext, info: JSCallInfo): JSValue {
    match (MMKV.lookup(getHandle(info))) { case Some(kv) => kv.close(); case None => () }
    ctx.undefined().toJSValue()
}
func bridge_isMultiProcess(ctx: JSContext, info: JSCallInfo): JSValue {
    match (MMKV.lookup(getHandle(info))) { case None => ctx.boolean(false).toJSValue(); case Some(kv) => ctx.boolean(kv.isMultiProcess()).toJSValue() }
}
func bridge_isReadOnly(ctx: JSContext, info: JSCallInfo): JSValue {
    match (MMKV.lookup(getHandle(info))) { case None => ctx.boolean(false).toJSValue(); case Some(kv) => ctx.boolean(kv.isReadOnly()).toJSValue() }
}

func bridge_setBool(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let expire = if (info[3].isNumber()) { F64_U32(info[3].toNumber()) } else { 0u32 }
    return safeBridge("setBool") {
        match (MMKV.lookup(id)) {
            case None => ctx.boolean(false).toJSValue()
            case Some(kv) => ctx.boolean(kv.setBool(info[1].toString(ctx), info[2].toBoolean(), expireSeconds: expire)).toJSValue()
        }
    }
}
func bridge_setInt32(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let expire = if (info[3].isNumber()) { F64_U32(info[3].toNumber()) } else { 0u32 }
    return safeBridge("setInt32") {
        match (MMKV.lookup(id)) { case None => ctx.boolean(false).toJSValue(); case Some(kv) => ctx.boolean(kv.setInt32(info[1].toString(ctx), F64_I32(info[2].toNumber()), expireSeconds: expire)).toJSValue() }
    }
}
func bridge_setUInt32(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let expire = if (info[3].isNumber()) { F64_U32(info[3].toNumber()) } else { 0u32 }
    return safeBridge("setUInt32") {
        match (MMKV.lookup(id)) { case None => ctx.boolean(false).toJSValue(); case Some(kv) => ctx.boolean(kv.setUInt32(info[1].toString(ctx), F64_U32(info[2].toNumber()), expireSeconds: expire)).toJSValue() }
    }
}
func bridge_setInt64(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let expire = if (info[3].isNumber()) { F64_U32(info[3].toNumber()) } else { 0u32 }
    return safeBridge("setInt64") {
        match (MMKV.lookup(id)) { case None => ctx.boolean(false).toJSValue(); case Some(kv) => ctx.boolean(kv.setInt64(info[1].toString(ctx), F64_I64(info[2].toNumber()), expireSeconds: expire)).toJSValue() }
    }
}
func bridge_setUInt64(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let expire = if (info[3].isNumber()) { F64_U32(info[3].toNumber()) } else { 0u32 }
    return safeBridge("setUInt64") {
        match (MMKV.lookup(id)) { case None => ctx.boolean(false).toJSValue(); case Some(kv) => ctx.boolean(kv.setUInt64(info[1].toString(ctx), F64_U64(info[2].toNumber()), expireSeconds: expire)).toJSValue() }
    }
}
func bridge_setFloat(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let expire = if (info[3].isNumber()) { F64_U32(info[3].toNumber()) } else { 0u32 }
    return safeBridge("setFloat") {
        match (MMKV.lookup(id)) { case None => ctx.boolean(false).toJSValue(); case Some(kv) => ctx.boolean(kv.setFloat(info[1].toString(ctx), F64_F32(info[2].toNumber()), expireSeconds: expire)).toJSValue() }
    }
}
func bridge_setDouble(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let expire = if (info[3].isNumber()) { F64_U32(info[3].toNumber()) } else { 0u32 }
    return safeBridge("setDouble") {
        match (MMKV.lookup(id)) { case None => ctx.boolean(false).toJSValue(); case Some(kv) => ctx.boolean(kv.setDouble(info[1].toString(ctx), info[2].toNumber(), expireSeconds: expire)).toJSValue() }
    }
}
func bridge_setString(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let expire = if (info[3].isNumber()) { F64_U32(info[3].toNumber()) } else { 0u32 }
    return safeBridge("setString") {
        match (MMKV.lookup(id)) { case None => ctx.boolean(false).toJSValue(); case Some(kv) => ctx.boolean(kv.setString(info[1].toString(ctx), info[2].toString(ctx), expireSeconds: expire)).toJSValue() }
    }
}
func bridge_setBytes(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let expire = if (info[3].isNumber()) { F64_U32(info[3].toNumber()) } else { 0u32 }
    let bytes: Array<UInt8> = if (info[2].isString()) { csvToBytes(info[2].toString(ctx)) } else { Array<UInt8>() }
    return safeBridge("setBytes") {
        match (MMKV.lookup(id)) { case None => ctx.boolean(false).toJSValue(); case Some(kv) => ctx.boolean(kv.setBytes(info[1].toString(ctx), bytes, expireSeconds: expire)).toJSValue() }
    }
}

func bridge_getBool(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let key = info[1].toString(ctx); let def = if (info[2].isBoolean()) { info[2].toBoolean() } else { false }
    return safeBridge("getBool") {
        match (MMKV.lookup(id)) { case None => ctx.boolean(def).toJSValue(); case Some(kv) => ctx.boolean(kv.getBool(key, defaultValue: def)).toJSValue() }
    }
}
func bridge_getInt32(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let key = info[1].toString(ctx); let def: Int32 = if (info[2].isNumber()) { F64_I32(info[2].toNumber()) } else { 0 }
    return safeBridge("getInt32") {
        match (MMKV.lookup(id)) { case None => ctx.number(Float64(def)).toJSValue(); case Some(kv) => ctx.number(Float64(kv.getInt32(key, defaultValue: def))).toJSValue() }
    }
}
func bridge_getUInt32(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let key = info[1].toString(ctx); let def = if (info[2].isNumber()) { F64_U32(info[2].toNumber()) } else { 0u32 }
    return safeBridge("getUInt32") {
        match (MMKV.lookup(id)) { case None => ctx.number(Float64(Int64(def))).toJSValue(); case Some(kv) => ctx.number(Float64(Int64(kv.getUInt32(key, defaultValue: def)))).toJSValue() }
    }
}
func bridge_getInt64(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let key = info[1].toString(ctx); let def = if (info[2].isNumber()) { F64_I64(info[2].toNumber()) } else { 0 }
    return safeBridge("getInt64") {
        match (MMKV.lookup(id)) { case None => ctx.number(Float64(def)).toJSValue(); case Some(kv) => ctx.number(Float64(kv.getInt64(key, defaultValue: def))).toJSValue() }
    }
}
func bridge_getUInt64(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let key = info[1].toString(ctx); let def = if (info[2].isNumber()) { F64_U64(info[2].toNumber()) } else { 0u64 }
    return safeBridge("getUInt64") {
        match (MMKV.lookup(id)) { case None => ctx.number(Float64(def)).toJSValue(); case Some(kv) => ctx.number(Float64(Int64(kv.getUInt64(key, defaultValue: def)))).toJSValue() }
    }
}
func bridge_getFloat(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let key = info[1].toString(ctx); let def = if (info[2].isNumber()) { F64_F32(info[2].toNumber()) } else { 0.0f32 }
    return safeBridge("getFloat") {
        match (MMKV.lookup(id)) { case None => ctx.number(Float64(def)).toJSValue(); case Some(kv) => ctx.number(Float64(kv.getFloat(key, defaultValue: def))).toJSValue() }
    }
}
func bridge_getDouble(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let key = info[1].toString(ctx); let def = if (info[2].isNumber()) { info[2].toNumber() } else { 0.0 }
    return safeBridge("getDouble") {
        match (MMKV.lookup(id)) { case None => ctx.number(def).toJSValue(); case Some(kv) => ctx.number(kv.getDouble(key, defaultValue: def)).toJSValue() }
    }
}
func bridge_getString(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let key = info[1].toString(ctx); let def = if (info[2].isString()) { info[2].toString(ctx) } else { "" }
    return safeBridge("getString") {
        match (MMKV.lookup(id)) { case None => ctx.string(def).toJSValue(); case Some(kv) => ctx.string(kv.getString(key, defaultValue: def)).toJSValue() }
    }
}
func bridge_getBytes(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let key = info[1].toString(ctx)
    return safeBridge("getBytes") {
        match (MMKV.lookup(id)) { case None => ctx.string("").toJSValue(); case Some(kv) => ctx.string(bytesToCsv(kv.getBytes(key))).toJSValue() }
    }
}

func bridge_containsKey(ctx: JSContext, info: JSCallInfo): JSValue {
    return safeBridge("containsKey") {
        match (MMKV.lookup(getHandle(info))) { case None => ctx.boolean(false).toJSValue(); case Some(kv) => ctx.boolean(kv.containsKey(info[1].toString(ctx))).toJSValue() }
    }
}
func bridge_count(ctx: JSContext, info: JSCallInfo): JSValue {
    match (MMKV.lookup(getHandle(info))) { case None => ctx.number(0.0).toJSValue(); case Some(kv) => ctx.number(Float64(Int64(kv.count(filterExpire: if (info[1].isBoolean()) { info[1].toBoolean() } else { false })))).toJSValue() }
}
func bridge_totalSize(ctx: JSContext, info: JSCallInfo): JSValue {
    match (MMKV.lookup(getHandle(info))) { case None => ctx.number(0.0).toJSValue(); case Some(kv) => ctx.number(Float64(Int64(kv.totalSize()))).toJSValue() }
}
func bridge_actualSize(ctx: JSContext, info: JSCallInfo): JSValue {
    match (MMKV.lookup(getHandle(info))) { case None => ctx.number(0.0).toJSValue(); case Some(kv) => ctx.number(Float64(Int64(kv.actualSize()))).toJSValue() }
}
func bridge_valueSize(ctx: JSContext, info: JSCallInfo): JSValue {
    return safeBridge("valueSize") {
        match (MMKV.lookup(getHandle(info))) { case None => ctx.number(0.0).toJSValue(); case Some(kv) => ctx.number(Float64(Int64(kv.valueSize(info[1].toString(ctx), actualSize: if (info[2].isBoolean()) { info[2].toBoolean() } else { true })))).toJSValue() }
    }
}

func bridge_removeKey(ctx: JSContext, info: JSCallInfo): JSValue {
    return safeBridge("removeKey") {
        match (MMKV.lookup(getHandle(info))) { case None => (); case Some(kv) => kv.removeKey(info[1].toString(ctx)) }
        ctx.undefined().toJSValue()
    }
}
func bridge_removeKeys(ctx: JSContext, info: JSCallInfo): JSValue {
    return safeBridge("removeKeys") {
        match (MMKV.lookup(getHandle(info))) { case None => (); case Some(kv) => kv.removeKeys(csvToStrings(info[1].toString(ctx))) }
        ctx.undefined().toJSValue()
    }
}
func bridge_clearAll(ctx: JSContext, info: JSCallInfo): JSValue {
    match (MMKV.lookup(getHandle(info))) { case None => (); case Some(kv) => kv.clearAll(keepSpace: if (info[1].isBoolean()) { info[1].toBoolean() } else { false }) }
    ctx.undefined().toJSValue()
}

func bridge_allKeys(ctx: JSContext, info: JSCallInfo): JSValue {
    return safeBridge("allKeys") {
        match (MMKV.lookup(getHandle(info))) { case None => ctx.string("").toJSValue(); case Some(kv) => ctx.string(stringsToCsv(kv.allKeys(filterExpire: if (info[1].isBoolean()) { info[1].toBoolean() } else { false }))).toJSValue() }
    }
}

func bridge_sync(ctx: JSContext, info: JSCallInfo): JSValue {
    match (MMKV.lookup(getHandle(info))) { case None => (); case Some(kv) => kv.sync(syncFlag: if (info[1].isNumber() && F64_I32(info[1].toNumber()) == 1) { SyncFlag.Sync } else { SyncFlag.Async }) }
    ctx.undefined().toJSValue()
}
func bridge_trim(ctx: JSContext, info: JSCallInfo): JSValue { match (MMKV.lookup(getHandle(info))) { case None => (); case Some(kv) => kv.trim() }; ctx.undefined().toJSValue() }
func bridge_clearMemoryCache(ctx: JSContext, info: JSCallInfo): JSValue { match (MMKV.lookup(getHandle(info))) { case None => (); case Some(kv) => kv.clearMemoryCache() }; ctx.undefined().toJSValue() }
func bridge_lock(ctx: JSContext, info: JSCallInfo): JSValue { match (MMKV.lookup(getHandle(info))) { case None => (); case Some(kv) => kv.lock() }; ctx.undefined().toJSValue() }
func bridge_unlock(ctx: JSContext, info: JSCallInfo): JSValue { match (MMKV.lookup(getHandle(info))) { case None => (); case Some(kv) => kv.unlock() }; ctx.undefined().toJSValue() }
func bridge_cryptKey(ctx: JSContext, info: JSCallInfo): JSValue {
    return safeBridge("cryptKey") {
        match (MMKV.lookup(getHandle(info))) { case None => ctx.string("").toJSValue(); case Some(kv) => ctx.string(bytesToCsv(kv.cryptKey())).toJSValue() }
    }
}
func bridge_rekey(ctx: JSContext, info: JSCallInfo): JSValue {
    return safeBridge("rekey") {
        match (MMKV.lookup(getHandle(info))) { case None => ctx.boolean(false).toJSValue(); case Some(kv) => ctx.boolean(kv.rekey(if (info[1].isString()) { csvToBytes(info[1].toString(ctx)) } else { [] }, aes256: if (info[2].isBoolean()) { info[2].toBoolean() } else { false })).toJSValue() }
    }
}
func bridge_checkResetCryptKey(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info)
    let key: Array<UInt8> = if (info[1].isString()) { csvToBytes(info[1].toString(ctx)) } else { [] }
    let aes256 = if (info[2].isBoolean()) { info[2].toBoolean() } else { false }
    return safeBridge("checkResetCryptKey") {
        match (MMKV.lookup(id)) {
            case None => ()
            case Some(kv) => kv.checkResetCryptKey(key, aes256: aes256)
        }
        ctx.undefined().toJSValue()
    }
}
func bridge_enableAutoKeyExpire(ctx: JSContext, info: JSCallInfo): JSValue { match (MMKV.lookup(getHandle(info))) { case None => ctx.boolean(false).toJSValue(); case Some(kv) => ctx.boolean(kv.enableAutoKeyExpire(F64_U32(info[1].toNumber()))).toJSValue() } }
func bridge_disableAutoKeyExpire(ctx: JSContext, info: JSCallInfo): JSValue { match (MMKV.lookup(getHandle(info))) { case None => ctx.boolean(false).toJSValue(); case Some(kv) => ctx.boolean(kv.disableAutoKeyExpire()).toJSValue() } }
func bridge_enableCompareBeforeSet(ctx: JSContext, info: JSCallInfo): JSValue { match (MMKV.lookup(getHandle(info))) { case None => (); case Some(kv) => kv.enableCompareBeforeSet() }; ctx.undefined().toJSValue() }
func bridge_disableCompareBeforeSet(ctx: JSContext, info: JSCallInfo): JSValue { match (MMKV.lookup(getHandle(info))) { case None => (); case Some(kv) => kv.disableCompareBeforeSet() }; ctx.undefined().toJSValue() }
func bridge_importFrom(ctx: JSContext, info: JSCallInfo): JSValue {
    let id = getHandle(info); let srcId = F64_I64(info[1].toNumber())
    match (MMKV.lookup(id)) {
        case None => ctx.number(0.0).toJSValue()
        case Some(kv) => match (MMKV.lookup(srcId)) {
            case None => ctx.number(0.0).toJSValue()
            case Some(src) => ctx.number(Float64(Int64(kv.importFrom(src)))).toJSValue()
        }
    }
}

func bridge_backupOne(ctx: JSContext, info: JSCallInfo): JSValue {
    return safeBridge("backupOne") {
        ctx.boolean(MMKV.backupOne(info[0].toString(ctx), info[1].toString(ctx), rootPath: if (!info[2].isUndefined() && info[2].isString()) { info[2].toString(ctx) } else { "" })).toJSValue()
    }
}
func bridge_restoreOne(ctx: JSContext, info: JSCallInfo): JSValue {
    return safeBridge("restoreOne") {
        ctx.boolean(MMKV.restoreOne(info[0].toString(ctx), info[1].toString(ctx), rootPath: if (!info[2].isUndefined() && info[2].isString()) { info[2].toString(ctx) } else { "" })).toJSValue()
    }
}
func bridge_backupAll(ctx: JSContext, info: JSCallInfo): JSValue {
    return safeBridge("backupAll") {
        ctx.number(Float64(Int64(MMKV.backupAll(info[0].toString(ctx))))).toJSValue()
    }
}
func bridge_restoreAll(ctx: JSContext, info: JSCallInfo): JSValue {
    return safeBridge("restoreAll") {
        ctx.number(Float64(Int64(MMKV.restoreAll(info[0].toString(ctx))))).toJSValue()
    }
}
func bridge_isFileValid(ctx: JSContext, info: JSCallInfo): JSValue {
    return safeBridge("isFileValid") {
        if (!info[1].isUndefined() && info[1].isString() && info[1].toString(ctx) != "") { ctx.boolean(MMKV.isFileValid(info[0].toString(ctx), rootPath: info[1].toString(ctx))).toJSValue() }
        else { ctx.boolean(MMKV.isFileValid(info[0].toString(ctx))).toJSValue() }
    }
}
func bridge_checkExist(ctx: JSContext, info: JSCallInfo): JSValue {
    return safeBridge("checkExist") {
        if (!info[1].isUndefined() && info[1].isString() && info[1].toString(ctx) != "") { ctx.boolean(MMKV.checkExist(info[0].toString(ctx), rootPath: info[1].toString(ctx))).toJSValue() }
        else { ctx.boolean(MMKV.checkExist(info[0].toString(ctx))).toJSValue() }
    }
}
func bridge_removeStorage(ctx: JSContext, info: JSCallInfo): JSValue {
    return safeBridge("removeStorage") {
        if (!info[1].isUndefined() && info[1].isString() && info[1].toString(ctx) != "") { ctx.boolean(MMKV.removeStorage(info[0].toString(ctx), rootPath: info[1].toString(ctx))).toJSValue() }
        else { ctx.boolean(MMKV.removeStorage(info[0].toString(ctx))).toJSValue() }
    }
}
func bridge_nameSpace(ctx: JSContext, info: JSCallInfo): JSValue {
    return safeBridge("nameSpace") {
        ctx.boolean(MMKV.nameSpace(info[0].toString(ctx))).toJSValue()
    }
}
