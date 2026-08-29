import {requireCJLib} from "libark_interop_loader.so"

let lib = requireCJLib("libkv4cj.so") as CustomLib

export declare interface CustomLib {
  mmkvVersion(): string
  mmkvInitialize(rootDir: string, logLevel?: number): string
  mmkvOnExit(): void

  mmkvDefaultInstance(options?: Object): number
  mmkvInstanceWithId(mmapId: string, options?: Object): number

  mmkvMmapId(handle: number): string
  mmkvClose(handle: number): void
  mmkvIsMultiProcess(handle: number): boolean
  mmkvIsReadOnly(handle: number): boolean

  mmkvSetBool(handle: number, key: string, value: boolean, expireSeconds?: number): boolean
  mmkvSetInt32(handle: number, key: string, value: number, expireSeconds?: number): boolean
  mmkvSetUInt32(handle: number, key: string, value: number, expireSeconds?: number): boolean
  mmkvSetInt64(handle: number, key: string, value: number, expireSeconds?: number): boolean
  mmkvSetUInt64(handle: number, key: string, value: number, expireSeconds?: number): boolean
  mmkvSetFloat(handle: number, key: string, value: number, expireSeconds?: number): boolean
  mmkvSetDouble(handle: number, key: string, value: number, expireSeconds?: number): boolean
  mmkvSetString(handle: number, key: string, value: string, expireSeconds?: number): boolean
  mmkvSetBytes(handle: number, key: string, value: string, expireSeconds?: number): boolean

  mmkvGetBool(handle: number, key: string, defaultValue?: boolean): boolean
  mmkvGetInt32(handle: number, key: string, defaultValue?: number): number
  mmkvGetUInt32(handle: number, key: string, defaultValue?: number): number
  mmkvGetInt64(handle: number, key: string, defaultValue?: number): number
  mmkvGetUInt64(handle: number, key: string, defaultValue?: number): number
  mmkvGetFloat(handle: number, key: string, defaultValue?: number): number
  mmkvGetDouble(handle: number, key: string, defaultValue?: number): number
  mmkvGetString(handle: number, key: string, defaultValue?: string): string
  mmkvGetBytes(handle: number, key: string): string

  mmkvContainsKey(handle: number, key: string): boolean
  mmkvCount(handle: number, filterExpire?: boolean): number
  mmkvTotalSize(handle: number): number
  mmkvActualSize(handle: number): number
  mmkvValueSize(handle: number, key: string, actualSize?: boolean): number

  mmkvRemoveKey(handle: number, key: string): void
  mmkvRemoveKeys(handle: number, keys: string): void
  mmkvClearAll(handle: number, keepSpace?: boolean): void

  mmkvAllKeys(handle: number, filterExpire?: boolean): string

  mmkvSync(handle: number, syncFlag?: number): void
  mmkvTrim(handle: number): void
  mmkvClearMemoryCache(handle: number): void

  mmkvLock(handle: number): void
  mmkvUnlock(handle: number): void

  mmkvCryptKey(handle: number): string
  mmkvRekey(handle: number, key: string, aes256?: boolean): boolean
  mmkvCheckResetCryptKey(handle: number, key: string, aes256?: boolean): void

  mmkvEnableAutoKeyExpire(handle: number, expireSeconds: number): boolean
  mmkvDisableAutoKeyExpire(handle: number): boolean
  mmkvEnableCompareBeforeSet(handle: number): void
  mmkvDisableCompareBeforeSet(handle: number): void
  mmkvImportFrom(handle: number, srcHandle: number): number

  mmkvBackupOne(mmapId: string, dstDir: string, rootPath?: string): boolean
  mmkvRestoreOne(mmapId: string, srcDir: string, rootPath?: string): boolean
  mmkvBackupAll(dstDir: string): number
  mmkvRestoreAll(srcDir: string): number

  mmkvIsFileValid(mmapId: string, rootPath?: string): boolean
  mmkvCheckExist(mmapId: string, rootPath?: string): boolean
  mmkvRemoveStorage(mmapId: string, rootPath?: string): boolean
  mmkvNameSpace(rootPath: string): boolean
}

export class MMKVMode {
  static readonly SINGLE_PROCESS: number = 1
  static readonly MULTI_PROCESS: number = 2
  static readonly READ_ONLY: number = 32
}

export class LogLevel {
  static readonly Debug: number = 0
  static readonly Info: number = 1
  static readonly Warning: number = 2
  static readonly Error: number = 3
  static readonly None: number = 4
}

export class SyncFlag {
  static readonly Async: number = 0
  static readonly Sync: number = 1
}

export class RecoveryStrategy {
  static readonly Discard: number = 0
  static readonly Recover: number = 1
}

export interface MMKVOptions {
  mode?: number
  cryptKey?: Uint8Array | null
  aes256?: boolean
  rootPath?: string | null
  expectedCapacity?: number
  enableKeyExpire?: boolean | null
  expiredInSeconds?: number
  enableCompareBeforeSet?: boolean
  recoverStrategy?: number | null
  itemSizeLimit?: number
}

function uint8ArrayToCsv(arr: Uint8Array): string {
  if (arr.length === 0) { return '' }
  let parts: string[] = []
  for (let i = 0; i < arr.length; i++) { parts.push(arr[i].toString()) }
  return parts.join(',')
}

function csvToUint8Array(csv: string): Uint8Array {
  if (csv.length === 0) { return new Uint8Array(0) }
  let parts = csv.split(',')
  let r = new Uint8Array(parts.length)
  for (let i = 0; i < parts.length; i++) {
    r[i] = (parseInt(parts[i]) & 0xFF)
  }
  return r
}

function cryptKeyContainsNul(key: Uint8Array): boolean {
  for (let i = 0; i < key.length; i++) {
    if (key[i] === 0) { return true }
  }
  return false
}

function strArrayToCsv(arr: string[]): string {
  if (arr.length === 0) { return '' }
  let out = ''
  for (let i = 0; i < arr.length; i++) {
    if (i > 0) { out += ',' }
    let k = arr[i]
    for (let j = 0; j < k.length; j++) {
      let ch = k.charAt(j)
      if (ch === '\\' || ch === ',') { out += '\\' }
      out += ch
    }
  }
  return out
}

function csvToStrArray(csv: string): string[] {
  if (csv.length === 0) { return [] }
  let result: string[] = []
  let cur = ''
  let i = 0
  while (i < csv.length) {
    let ch = csv.charAt(i)
    if (ch === '\\' && i + 1 < csv.length) {
      cur += csv.charAt(i + 1)
      i += 2
    } else if (ch === ',') {
      result.push(cur)
      cur = ''
      i++
    } else {
      cur += ch
      i++
    }
  }
  result.push(cur)
  return result
}

interface NativeOptions {
  mode?: number
  cryptKey?: string
  aes256?: boolean
  rootPath?: string
  expectedCapacity?: number
  enableKeyExpire?: boolean
  expiredInSeconds?: number
  enableCompareBeforeSet?: boolean
  recoverStrategy?: number
  itemSizeLimit?: number
}

function optionsToNative(opt?: MMKVOptions): NativeOptions {
  let n: NativeOptions = {}
  if (opt) {
    if (opt.mode !== undefined) n.mode = opt.mode
    if (opt.cryptKey) {
      if (cryptKeyContainsNul(opt.cryptKey)) {
        throw new Error('MMKV: cryptKey 选项密钥不得包含 0x00 字节')
      }
      n.cryptKey = uint8ArrayToCsv(opt.cryptKey)
    }
    if (opt.aes256 !== undefined) n.aes256 = opt.aes256
    if (opt.rootPath) n.rootPath = opt.rootPath
    if (opt.expectedCapacity !== undefined) n.expectedCapacity = opt.expectedCapacity
    if (opt.enableKeyExpire !== undefined && opt.enableKeyExpire !== null) n.enableKeyExpire = opt.enableKeyExpire
    if (opt.expiredInSeconds !== undefined) n.expiredInSeconds = opt.expiredInSeconds
    if (opt.enableCompareBeforeSet !== undefined) n.enableCompareBeforeSet = opt.enableCompareBeforeSet
    if (opt.recoverStrategy !== undefined && opt.recoverStrategy !== null) n.recoverStrategy = opt.recoverStrategy
    if (opt.itemSizeLimit !== undefined) n.itemSizeLimit = opt.itemSizeLimit
  }
  return n
}

export class MMKV {
  private handle: number
  private static _exited: boolean = false

  private constructor(handle: number) {
    this.handle = handle
  }

  static version(): string { return lib.mmkvVersion() }

  static initialize(rootDir: string, logLevel?: number): string {
    if (MMKV._exited) throw new Error('MMKV: 已 onExit，不可再使用（需重启进程）')
    return lib.mmkvInitialize(rootDir, logLevel ?? LogLevel.Info)
  }

  static onExit(): void {
    if (MMKV._exited) return
    lib.mmkvOnExit()
    MMKV._exited = true
  }

  static defaultInstance(options?: MMKVOptions): MMKV {
    if (MMKV._exited) throw new Error('MMKV: 已 onExit，不可再使用（需重启进程）')
    let handle = lib.mmkvDefaultInstance(optionsToNative(options) as Object)
    return new MMKV(handle)
  }

  static instanceWithId(mmapId: string, options?: MMKVOptions): MMKV {
    if (MMKV._exited) throw new Error('MMKV: 已 onExit，不可再使用（需重启进程）')
    const handle = lib.mmkvInstanceWithId(mmapId, optionsToNative(options) as Object)
    return new MMKV(handle)
  }

  static backupOne(mmapId: string, dstDir: string, rootPath?: string): boolean {
    return lib.mmkvBackupOne(mmapId, dstDir, rootPath ?? '')
  }

  static restoreOne(mmapId: string, srcDir: string, rootPath?: string): boolean {
    return lib.mmkvRestoreOne(mmapId, srcDir, rootPath ?? '')
  }

  static backupAll(dstDir: string): number { return lib.mmkvBackupAll(dstDir) }

  static restoreAll(srcDir: string): number { return lib.mmkvRestoreAll(srcDir) }

  static isFileValid(mmapId: string, rootPath?: string): boolean {
    return lib.mmkvIsFileValid(mmapId, rootPath ?? '')
  }

  static checkExist(mmapId: string, rootPath?: string): boolean {
    return lib.mmkvCheckExist(mmapId, rootPath ?? '')
  }

  static removeStorage(mmapId: string, rootPath?: string): boolean {
    return lib.mmkvRemoveStorage(mmapId, rootPath ?? '')
  }

  static nameSpace(rootPath: string): boolean {
    return lib.mmkvNameSpace(rootPath)
  }

  mmapId(): string { return lib.mmkvMmapId(this.handle) }

  close(): void {
    lib.mmkvClose(this.handle)
  }

  isMultiProcess(): boolean { return lib.mmkvIsMultiProcess(this.handle) }

  isReadOnly(): boolean { return lib.mmkvIsReadOnly(this.handle) }

  setBool(key: string, value: boolean, expireSeconds?: number): boolean {
    return lib.mmkvSetBool(this.handle, key, value, expireSeconds ?? 0)
  }
  setInt32(key: string, value: number, expireSeconds?: number): boolean {
    return lib.mmkvSetInt32(this.handle, key, value, expireSeconds ?? 0)
  }
  setUInt32(key: string, value: number, expireSeconds?: number): boolean {
    return lib.mmkvSetUInt32(this.handle, key, value, expireSeconds ?? 0)
  }
  setInt64(key: string, value: number, expireSeconds?: number): boolean {
    return lib.mmkvSetInt64(this.handle, key, value, expireSeconds ?? 0)
  }
  setUInt64(key: string, value: number, expireSeconds?: number): boolean {
    return lib.mmkvSetUInt64(this.handle, key, value, expireSeconds ?? 0)
  }
  setFloat(key: string, value: number, expireSeconds?: number): boolean {
    return lib.mmkvSetFloat(this.handle, key, value, expireSeconds ?? 0)
  }
  setDouble(key: string, value: number, expireSeconds?: number): boolean {
    return lib.mmkvSetDouble(this.handle, key, value, expireSeconds ?? 0)
  }
  setString(key: string, value: string, expireSeconds?: number): boolean {
    return lib.mmkvSetString(this.handle, key, value, expireSeconds ?? 0)
  }
  setBytes(key: string, value: Uint8Array, expireSeconds?: number): boolean {
    return lib.mmkvSetBytes(this.handle, key, uint8ArrayToCsv(value), expireSeconds ?? 0)
  }

  getBool(key: string, defaultValue?: boolean): boolean {
    return lib.mmkvGetBool(this.handle, key, defaultValue ?? false)
  }
  getInt32(key: string, defaultValue?: number): number {
    return lib.mmkvGetInt32(this.handle, key, defaultValue ?? 0)
  }
  getUInt32(key: string, defaultValue?: number): number {
    return lib.mmkvGetUInt32(this.handle, key, defaultValue ?? 0)
  }
  getInt64(key: string, defaultValue?: number): number {
    return lib.mmkvGetInt64(this.handle, key, defaultValue ?? 0)
  }
  getUInt64(key: string, defaultValue?: number): number {
    return lib.mmkvGetUInt64(this.handle, key, defaultValue ?? 0)
  }
  getFloat(key: string, defaultValue?: number): number {
    return lib.mmkvGetFloat(this.handle, key, defaultValue ?? 0)
  }
  getDouble(key: string, defaultValue?: number): number {
    return lib.mmkvGetDouble(this.handle, key, defaultValue ?? 0)
  }
  getString(key: string, defaultValue?: string): string {
    return lib.mmkvGetString(this.handle, key, defaultValue ?? '')
  }
  getBytes(key: string): Uint8Array {
    return csvToUint8Array(lib.mmkvGetBytes(this.handle, key))
  }

  containsKey(key: string): boolean { return lib.mmkvContainsKey(this.handle, key) }
  count(filterExpire?: boolean): number { return lib.mmkvCount(this.handle, filterExpire ?? false) }
  totalSize(): number { return lib.mmkvTotalSize(this.handle) }
  actualSize(): number { return lib.mmkvActualSize(this.handle) }
  valueSize(key: string, actualSize?: boolean): number {
    return lib.mmkvValueSize(this.handle, key, actualSize ?? true)
  }

  removeKey(key: string): void { lib.mmkvRemoveKey(this.handle, key) }
  removeKeys(keys: string[]): void { lib.mmkvRemoveKeys(this.handle, strArrayToCsv(keys)) }
  clearAll(keepSpace?: boolean): void { lib.mmkvClearAll(this.handle, keepSpace ?? false) }

  allKeys(filterExpire?: boolean): string[] {
    return csvToStrArray(lib.mmkvAllKeys(this.handle, filterExpire ?? false))
  }

  sync(syncFlag?: number): void { lib.mmkvSync(this.handle, syncFlag ?? SyncFlag.Async) }
  trim(): void { lib.mmkvTrim(this.handle) }
  clearMemoryCache(): void { lib.mmkvClearMemoryCache(this.handle) }

  synchronized<T>(block: () => T): T {
    lib.mmkvLock(this.handle)
    try {
      return block()
    } finally {
      lib.mmkvUnlock(this.handle)
    }
  }

  cryptKey(): Uint8Array { return csvToUint8Array(lib.mmkvCryptKey(this.handle)) }

  rekey(key: Uint8Array, aes256?: boolean): boolean {
    if (cryptKeyContainsNul(key)) { return false }
    return lib.mmkvRekey(this.handle, uint8ArrayToCsv(key), aes256 ?? false)
  }

  checkResetCryptKey(key: Uint8Array, aes256?: boolean): void {
    if (cryptKeyContainsNul(key)) {
      throw new Error('MMKV: checkResetCryptKey 密钥不得包含 0x00 字节')
    }
    if (key.length > 0 && this.cryptKey().length === 0) {
      throw new Error('MMKV: checkResetCryptKey 实例当前未加密，不能同步非空密钥。请先用 rekey 完成明文→密文转换')
    }
    lib.mmkvCheckResetCryptKey(this.handle, uint8ArrayToCsv(key), aes256 ?? false)
  }

  enableAutoKeyExpire(expireSeconds: number): boolean {
    return lib.mmkvEnableAutoKeyExpire(this.handle, expireSeconds)
  }
  disableAutoKeyExpire(): boolean { return lib.mmkvDisableAutoKeyExpire(this.handle) }
  enableCompareBeforeSet(): void { lib.mmkvEnableCompareBeforeSet(this.handle) }
  disableCompareBeforeSet(): void { lib.mmkvDisableCompareBeforeSet(this.handle) }

  importFrom(src: MMKV): number { return lib.mmkvImportFrom(this.handle, src.handle) }
}
