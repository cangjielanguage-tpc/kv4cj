package kv4cj

enum LogLevel {
    | Debug
    | Info
    | Warning
    | Error
    | None
}

internal func logLevelToInt(level: LogLevel): Int32 {
    match (level) {
        case LogLevel.Debug => 0
        case LogLevel.Info => 1
        case LogLevel.Warning => 2
        case LogLevel.Error => 3
        case LogLevel.None => 4
    }
}

enum SyncFlag {
    | Async
    | Sync
}

internal func syncFlagToInt(flag: SyncFlag): Int32 {
    match (flag) {
        case SyncFlag.Async => 0
        case SyncFlag.Sync => 1
    }
}

enum RecoveryStrategy {
    | Discard
    | Recover
}

internal func recoveryStrategyToInt(strategy: RecoveryStrategy): Int32 {
    match (strategy) {
        case RecoveryStrategy.Discard => 0
        case RecoveryStrategy.Recover => 1
    }
}

class MMKVMode {
    static let SINGLE_PROCESS: Int32 = 1 << 0
    static let MULTI_PROCESS: Int32 = 1 << 1
    static let READ_ONLY: Int32 = 1 << 5
}

class MMKVOptions {
    var mode: Int32 = MMKVMode.SINGLE_PROCESS
    var cryptKey: ?Array<UInt8> = None
    var aes256: Bool = false
    var rootPath: ?String = None
    var expectedCapacity: UInt64 = 0
    var enableKeyExpire: ?Bool = None
    var expiredInSeconds: UInt32 = 0
    var enableCompareBeforeSet: Bool = false
    var recoverStrategy: ?RecoveryStrategy = None
    var itemSizeLimit: UInt32 = 0
}

struct OptionsContext {
    var opts: CMMKVOptions
    var cryptKeyPtr: CPointer<Unit>
    var rootPathStr: CString

    init(opts: CMMKVOptions, cryptKeyPtr: CPointer<Unit>, rootPathStr: CString) {
        this.opts = opts
        this.cryptKeyPtr = cryptKeyPtr
        this.rootPathStr = rootPathStr
    }
}

internal func buildCOptions(options: MMKVOptions): OptionsContext {
    var cOpts = CMMKVOptions()
    cOpts.mode = options.mode
    cOpts.aes256 = if (options.aes256) { 1 } else { 0 }
    cOpts.expected_capacity = UIntNative(options.expectedCapacity)
    cOpts.expired_in_seconds = options.expiredInSeconds
    cOpts.enable_compare_before_set = if (options.enableCompareBeforeSet) { 1 } else { 0 }
    cOpts.item_size_limit = options.itemSizeLimit

    cOpts.enable_key_expire = match (options.enableKeyExpire) {
        case None => -1
        case Some(true) => 1
        case Some(false) => 0
    }

    cOpts.recover_strategy = match (options.recoverStrategy) {
        case None => -1
        case Some(strategy) => recoveryStrategyToInt(strategy)
    }

    var cryptKeyPtr: CPointer<Unit> = CPointer<Unit>()
    match (options.cryptKey) {
        case Some(key) =>
            for (i in 0..key.size) {
                if (key[i] == UInt8(0)) {
                    throw MMKVException(-1, "cryptKey: 密钥不得包含 0x00 字节")
                }
            }
            if (key.size > 0) {
                let buf = unsafe { malloc(UIntNative(key.size)) }
                let handle = unsafe { acquireArrayRawData(key) }
                unsafe { memcpy(buf, CPointer<Unit>(handle.pointer), UIntNative(key.size)) }
                unsafe { releaseArrayRawData(handle) }
                cOpts.crypt_key = CPointer<UInt8>(buf)
                cryptKeyPtr = buf
            } else {
                cOpts.crypt_key = CPointer<UInt8>()
            }
        case None =>
            cOpts.crypt_key = CPointer<UInt8>()
    }

    var rootPathStr: CString = CString(CPointer<UInt8>())
    match (options.rootPath) {
        case Some(path) =>
            rootPathStr = unsafe { LibC.mallocCString(path) }
            cOpts.root_path = rootPathStr.getChars()
        case None =>
            cOpts.root_path = CPointer<UInt8>()
    }

    OptionsContext(cOpts, cryptKeyPtr, rootPathStr)
}

internal func freeCOptions(ctx: OptionsContext): Unit {
    unsafe {
        if (!ctx.cryptKeyPtr.isNull()) {
            LibC.free(ctx.cryptKeyPtr)
        }
        if (!ctx.rootPathStr.isNull()) {
            LibC.free(ctx.rootPathStr)
        }
    }
}
