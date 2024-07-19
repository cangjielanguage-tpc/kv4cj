/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights reserved.
 */

package kv4cj

public type MMKVLogLevel = Int32
public let MMKVLogDebug: MMKVLogLevel = 0 // not available for release/product build
public let MMKVLogInfo: MMKVLogLevel = 1  // default level
public let MMKVLogWarning: MMKVLogLevel = 2
public let MMKVLogError: MMKVLogLevel = 3
public let MMKVLogNone: MMKVLogLevel = 4 // special level used to disable all log messages

/**
 * The recover strategic of MMKV on errors. {@link MMKV#registerHandler}
 */
public type MMKVRecoverStrategic = Int32
/**
 * The default strategic is to discard everything on errors.
 */
public let OnErrorDiscard: MMKVRecoverStrategic = 0
/**
 * The recover strategic will try to recover as much data as possible.
 */
public let OnErrorRecover: MMKVRecoverStrategic = 1

public type MMKVErrorType = Int32
public let MMKVCRCCheckFail: MMKVErrorType = 0
public let MMKVFileLength: MMKVErrorType = 1

public type LogHandler = CFunc<(MMKVLogLevel, CString, Int32, CString, CString) -> Unit>
public type ErrorHandler = CFunc<(CString) -> Int32>
public type ContentChangeHandler = CFunc<(CString) -> Unit>

/**
 * Callback handler for MMKV.
 * Callback is called on the operating thread of the MMKV instance.
 */
@C
public struct MMKVHandler {
    /**
     * Log Redirecting.
     * @param level The level of this log.
     * @param file The file name of this log.
     * @param line The line of code of this log.
     * @param function The function name of this log.
     * @param message The content of this log.
     */
    public var mmkvLog: LogHandler = CFunc<(MMKVLogLevel, CString, Int32, CString, CString) -> Unit>(CPointer<Int8>())

    /**
     * By default MMKV will discard all data on crc32-check failure. {@link MMKVRecoverStrategic#OnErrorDiscard}
     * @param mmapID The unique ID of the MMKV instance.
     * @return Return {@link MMKVRecoverStrategic#OnErrorRecover} to recover any data on the file.
     */
    public var onMMKVCRCCheckFail: ErrorHandler = CFunc<(CString) -> MMKVRecoverStrategic>(CPointer<Int8>())

    /**
     * By default MMKV will discard all data on file length mismatch. {@link MMKVRecoverStrategic#OnErrorDiscard}
     * @param mmapID The unique ID of the MMKV instance.
     * @return Return {@link MMKVRecoverStrategic#OnErrorRecover} to recover any data on the file.
     */
    public var onMMKVFileLengthError: ErrorHandler = CFunc<(CString) -> MMKVRecoverStrategic>(CPointer<Int8>())

    /**
     * Inter-process content change notification.
     * Triggered by any method call, such as getXXX() or setXXX() or {@link MMKV#onMMKVContentChange()}.
     * @param mmapID The unique ID of the changed MMKV instance.
     */
    public var onMMKVContentChange: ContentChangeHandler = CFunc<(CString) -> Unit>(CPointer<Int8>())
}