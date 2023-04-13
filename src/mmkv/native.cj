/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */

package mmkv

foreign {
    func initializeMMKV_c(rootDir: CString, logLevel: MMKVLogLevel, handler: MMKVHandler): Unit
    func defaultMMKV_c(mode: UInt32, cryptKey: CString): UInt64
    func mmkvWithID_c(mmapID: CString, mode: UInt32, cryptKey: CString, rootPath: CString): UInt64
    func setBool_c(kv: UInt64, key: CString, value: Bool): Bool
    func setBytes_c(kv: UInt64, key: CString, value: CPointer<ByteArray>): Bool
    func setStringSet_c(kv: UInt64, key: CString, value: CPointer<DataList>): Bool
    func getBool_c(kv: UInt64, key: CString, defaultValue: Bool): Bool
    func getBytes_c(kv: UInt64, key: CString): CPointer<ByteArray>
    func getStringSet_c(kv: UInt64, key: CString): CPointer<DataList>

    func getSizeofSize_t(): Int64
    func malloc(size: UIntNative): CPointer<Unit>
    func free(ptr: CPointer<Unit>): Unit
}