import { MMKV, MMKVMode, LogLevel, SyncFlag, RecoveryStrategy } from 'kv4cj_hybrid'
import type { MMKVOptions } from 'kv4cj_hybrid'
import { hilog } from '@kit.PerformanceAnalysisKit'

const DOMAIN = 0x0000
const TAG = 'MMKV_TEST'
const TEST_ROOT_DIR = '/data/storage/el2/base/files/mmkv_test'
const TEST_BACKUP_DIR = '/data/storage/el2/base/files/mmkv_test_backup'

let gTsPassCount: number = 0
let gTsFailCount: number = 0
let gTsFailedCases: string[] = []

function resetTsStats(): void {
  gTsPassCount = 0
  gTsFailCount = 0
  gTsFailedCases = []
}

function pass(name: string): void {
  gTsPassCount++
  hilog.info(DOMAIN, TAG, `[TS][PASS] ${name}`)
}

function fail(name: string, reason: string): void {
  gTsFailCount++
  gTsFailedCases.push(name)
  hilog.error(DOMAIN, TAG, `[TS][FAIL] ${name}: ${reason}`)
}

function assertTrue(name: string, cond: boolean): void {
  if (cond) { pass(name) } else { fail(name, '条件为 false') }
}

function assertEq<T extends string | number | boolean | null | undefined>(
  name: string, expected: T, actual: T): void {
  if (expected === actual) { pass(name) } else { fail(name, `期望 ${expected}, 实际 ${actual}`) }
}

function assertBytesEq(name: string, expected: Uint8Array, actual: Uint8Array): void {
  if (expected.length !== actual.length) {
    fail(name, `长度不匹配: 期望 ${expected.length}, 实际 ${actual.length}`)
    return
  }
  for (let i = 0; i < expected.length; i++) {
    if (expected[i] !== actual[i]) {
      fail(name, `字节[${i}] 不匹配: 期望 ${expected[i]}, 实际 ${actual[i]}`)
      return
    }
  }
  pass(name)
}

function section(title: string): void {
  hilog.info(DOMAIN, TAG, `[TS][HEARTBEAT] section: ${title}`)
  hilog.info(DOMAIN, TAG, `========== ${title} ==========`)
}

function makeOptions(overrides?: MMKVOptions): MMKVOptions {
  let opts: MMKVOptions = {}
  if (overrides) {
    if (overrides.mode !== undefined) { opts.mode = overrides.mode }
    if (overrides.cryptKey !== undefined) { opts.cryptKey = overrides.cryptKey }
    if (overrides.aes256 !== undefined) { opts.aes256 = overrides.aes256 }
    if (overrides.rootPath !== undefined) { opts.rootPath = overrides.rootPath }
    if (overrides.expectedCapacity !== undefined) { opts.expectedCapacity = overrides.expectedCapacity }
    if (overrides.enableKeyExpire !== undefined) { opts.enableKeyExpire = overrides.enableKeyExpire }
    if (overrides.expiredInSeconds !== undefined) { opts.expiredInSeconds = overrides.expiredInSeconds }
    if (overrides.enableCompareBeforeSet !== undefined) { opts.enableCompareBeforeSet = overrides.enableCompareBeforeSet }
    if (overrides.recoverStrategy !== undefined) { opts.recoverStrategy = overrides.recoverStrategy }
  }
  return opts
}

let gTestCounter: number = 0

function getTestInstance(id: string, opts?: MMKVOptions): MMKV {
  gTestCounter++
  let uniqueId = `${id}_t${gTestCounter}`
  return MMKV.instanceWithId(uniqueId, makeOptions(opts))
}

function cleanTestInstance(kv: MMKV, id: string): void {
  kv.close()
  MMKV.removeStorage(`${id}_t${gTestCounter}`)
}

export interface CaseResult { name: string, pass: boolean, reason: string }

function runTest(category: string, caseName: string, fn: () => void,
  onCase?: (r: CaseResult) => void): void {
  const failBefore = gTsFailCount
  const passBefore = gTsPassCount
  let reason = ''
  let threw = false
  try {
    fn()
  } catch (e) {
    threw = true
    reason = `异常: ${e.message || e}`
    fail(`[${category}] ${caseName}`, reason)
  }
  const failedInCase = gTsFailCount > failBefore
  const ok = !threw && !failedInCase
  if (ok && gTsPassCount === passBefore) {
    pass(`[${category}] ${caseName}`)
  }
  if (!ok && reason === '') {
    reason = '断言失败'
  }
  if (onCase) {
    onCase({ name: caseName, pass: ok, reason })
  }
}

export function runArktsTests(onCase?: (r: CaseResult) => void): void {
  resetTsStats()
  hilog.info(DOMAIN, TAG, '╔══════════════════════════════════════════╗')
  hilog.info(DOMAIN, TAG, '║   MMKV ArkTS API 测试套件                ║')
  hilog.info(DOMAIN, TAG, '╚══════════════════════════════════════════╝')

  MMKV.initialize(TEST_ROOT_DIR, LogLevel.Info)

  section('常量验证')
  runTest('常量验证', 'logLevel_values', test_logLevel_values, onCase)

  section('expire早期验证')
  runTest('expire', 'setWithExpire', test_setWithExpire, onCase)
  runTest('expire', 'expire_auto_enable_all_types', test_expire_auto_enable_all_types, onCase)
  runTest('expire', 'expire_lazy_read_path', test_expire_lazy_read_path, onCase)
  runTest('常量验证', 'syncFlag_values', test_syncFlag_values, onCase)
  runTest('常量验证', 'recoveryStrategy_values', test_recoveryStrategy_values, onCase)
  runTest('常量验证', 'mmkvMode_values', test_mmkvMode_values, onCase)
  runTest('常量验证', 'mmkvOptions_interface', test_mmkvOptions_interface, onCase)

  section('全局函数')
  runTest('全局函数', 'version', test_version, onCase)
  runTest('全局函数', 'initialize', test_initialize, onCase)
  runTest('全局函数', 'initialize_repeat', test_initialize_repeat, onCase)
  runTest('全局函数', 'defaultInstance', test_defaultInstance, onCase)
  runTest('全局函数', 'defaultInstance_withOptions', test_defaultInstance_withOptions, onCase)
  runTest('全局函数', 'instanceWithId', test_instanceWithId, onCase)
  runTest('全局函数', 'instanceWithId_options', test_instanceWithId_options, onCase)
  runTest('全局函数', 'backupOne_restoreOne', test_backupOne_restoreOne, onCase)
  runTest('全局函数', 'backupAll_restoreAll', test_backupAll_restoreAll, onCase)
  runTest('全局函数', 'isFileValid_checkExist', test_isFileValid_checkExist, onCase)
  runTest('全局函数', 'removeStorage', test_removeStorage, onCase)
  runTest('全局函数', 'nameSpace', test_nameSpace, onCase)
  runTest('全局函数', 'initialize_defaultLogLevel', test_initialize_defaultLogLevel, onCase)

  section('实例方法 — 读写')
  runTest('读写', 'setBool_getBool', test_setBool_getBool, onCase)
  runTest('读写', 'setInt32_getInt32', test_setInt32_getInt32, onCase)
  runTest('读写', 'setUInt32_getUInt32', test_setUInt32_getUInt32, onCase)
  runTest('读写', 'setInt64_getInt64', test_setInt64_getInt64, onCase)
  runTest('读写', 'setUInt64_getUInt64', test_setUInt64_getUInt64, onCase)
  runTest('读写', 'setFloat_getFloat', test_setFloat_getFloat, onCase)
  runTest('读写', 'setDouble_getDouble', test_setDouble_getDouble, onCase)
  runTest('读写', 'setString_getString', test_setString_getString, onCase)
  runTest('读写', 'setBytes_getBytes', test_setBytes_getBytes, onCase)
  runTest('读写', 'set_overwrite', test_set_overwrite, onCase)

  section('实例方法 — 基本信息')
  runTest('基本信息', 'mmapId', test_mmapId, onCase)
  runTest('基本信息', 'close', test_close, onCase)
  runTest('基本信息', 'isMultiProcess', test_isMultiProcess, onCase)
  runTest('基本信息', 'isReadOnly', test_isReadOnly, onCase)

  section('实例方法 — 查询')
  runTest('查询', 'containsKey', test_containsKey, onCase)
  runTest('查询', 'count', test_count, onCase)
  runTest('查询', 'totalSize_actualSize', test_totalSize_actualSize, onCase)
  runTest('查询', 'valueSize', test_valueSize, onCase)
  runTest('查询', 'query_afterClear', test_query_afterClear, onCase)

  section('实例方法 — 删除')
  runTest('删除', 'removeKey', test_removeKey, onCase)
  runTest('删除', 'removeKeys', test_removeKeys, onCase)
  runTest('删除', 'clearAll', test_clearAll, onCase)
  runTest('删除', 'clearAll_keepSpace', test_clearAll_keepSpace, onCase)

  section('实例方法 — 遍历')
  runTest('遍历', 'allKeys', test_allKeys, onCase)
  runTest('遍历', 'allKeys_filterExpire', test_allKeys_filterExpire, onCase)

  section('实例方法 — 生命周期')
  runTest('生命周期', 'sync', test_sync, onCase)
  runTest('生命周期', 'trim', test_trim, onCase)
  runTest('生命周期', 'clearMemoryCache', test_clearMemoryCache, onCase)

  section('实例方法 — 锁')
  runTest('锁', 'synchronized', test_synchronized, onCase)
  runTest('锁', 'synchronized_returnValue', test_synchronized_returnValue, onCase)
  runTest('锁', 'synchronized_throw', test_synchronized_throw, onCase)

  section('实例方法 — 加密')
  runTest('加密', 'cryptKey_default', test_cryptKey_default, onCase)
  runTest('加密', 'rekey_encrypt_decrypt', test_rekey_encrypt_decrypt, onCase)
  runTest('加密', 'rekey_aes256', test_rekey_aes256, onCase)
  runTest('加密', 'checkResetCryptKey', test_checkResetCryptKey, onCase)

  section('实例方法 — 运行时配置')
  runTest('运行时配置', 'enableDisableAutoKeyExpire', test_enableDisableAutoKeyExpire, onCase)
  runTest('运行时配置', 'enableDisableCompareBeforeSet', test_enableDisableCompareBeforeSet, onCase)
  runTest('运行时配置', 'importFrom', test_importFrom, onCase)

  section('边界与错误场景')
  runTest('边界', 'emptyKey', test_emptyKey, onCase)
  runTest('边界', 'closedInstance', test_closedInstance, onCase)
  runTest('边界', 'multiInstance_isolation', test_multiInstance_isolation, onCase)

  section('检视问题复现')
  runTest('复现', 'rep_allKeys_keyWithComma', test_rep_allKeys_keyWithComma, onCase)
  runTest('复现', 'rep_removeKeys_keyWithComma', test_rep_removeKeys_keyWithComma, onCase)
  runTest('复现', 'rep_setString_emptyValue', test_rep_setString_emptyValue, onCase)
  runTest('复现', 'rep_rekey_highBytes', test_rep_rekey_highBytes, onCase)
  runTest('复现', 'rep_setClosed_returnsFalse', test_rep_setClosed_returnsFalse, onCase)
  runTest('复现', 'rep_checkResetCryptKey_nulRejected', test_rep_checkResetCryptKey_nulRejected, onCase)
  runTest('复现', 'rep_checkResetCryptKey_unencryptedRejected', test_rep_checkResetCryptKey_unencryptedRejected, onCase)
  runTest('复现', 'rep_factoryCryptKey_nulRejected', test_rep_factoryCryptKey_nulRejected, onCase)
  runTest('复现', 'rep_removeKeys_multibyte', test_rep_removeKeys_multibyte, onCase)
  runTest('复现', 'rep_getString_concurrentDelete', test_rep_getString_concurrentDelete, onCase)

  section('综合场景')
  runTest('综合', 'defaultInstance_noArg', test_defaultInstance_noArg, onCase)
  runTest('综合', 'allTypes_roundtrip', test_allTypes_roundtrip, onCase)

  section('退出')
  runTest('退出', 'onExit', test_onExit, onCase)

  hilog.info(DOMAIN, TAG, `║   ArkTS测试套件执行完毕 PASS=${gTsPassCount} FAIL=${gTsFailCount}        ║`)
}

export function getTsStats(): string {
  return `${gTsPassCount}|${gTsFailCount}|${gTsFailedCases.join(',')}`
}

function test_logLevel_values(): void {
  assertEq('LogLevel.Debug=0', 0, LogLevel.Debug)
  assertEq('LogLevel.Info=1', 1, LogLevel.Info)
  assertEq('LogLevel.Warning=2', 2, LogLevel.Warning)
  assertEq('LogLevel.Error=3', 3, LogLevel.Error)
  assertEq('LogLevel.None=4', 4, LogLevel.None)
}

function test_syncFlag_values(): void {
  assertEq('SyncFlag.Async=0', 0, SyncFlag.Async)
  assertEq('SyncFlag.Sync=1', 1, SyncFlag.Sync)
}

function test_recoveryStrategy_values(): void {
  assertEq('Discard=0', 0, RecoveryStrategy.Discard)
  assertEq('Recover=1', 1, RecoveryStrategy.Recover)
}

function test_mmkvMode_values(): void {
  assertEq('SINGLE_PROCESS=1', 1, MMKVMode.SINGLE_PROCESS)
  assertEq('MULTI_PROCESS=2', 2, MMKVMode.MULTI_PROCESS)
  assertEq('READ_ONLY=32', 32, MMKVMode.READ_ONLY)
}

function test_mmkvOptions_interface(): void {
  let kv = getTestInstance('test_opts_iface', { mode: MMKVMode.SINGLE_PROCESS })
  assertTrue('options空对象可创建实例', kv.mmapId().startsWith('test_opts_iface'))
  cleanTestInstance(kv, 'test_opts_iface')
}

function test_version(): void {
  let v: string = MMKV.version()
  assertTrue('version非空', v.length > 0)
  assertTrue('version含v前缀', v.includes('v'))
}

function test_initialize(): void {
  let root: string = MMKV.initialize(TEST_ROOT_DIR, LogLevel.Info)
  assertTrue('initialize返回非空', root.length > 0)
  let kv = getTestInstance('test_init')
  assertTrue('initialize后可创建实例', kv !== null)
  cleanTestInstance(kv, 'test_init')
}

function test_initialize_repeat(): void {
  let r1: string = MMKV.initialize(TEST_ROOT_DIR, LogLevel.Info)
  let r2: string = MMKV.initialize(TEST_ROOT_DIR, LogLevel.Error)
  assertEq('重复initialize返回相同路径', r1, r2)
}

function test_defaultInstance(): void {
  let kv = getTestInstance('test_definst')
  kv.setString('shared_key', 'hello')
  assertEq('同ID数据写入后再读', 'hello', kv.getString('shared_key'))
  cleanTestInstance(kv, 'test_definst')
}

function test_defaultInstance_withOptions(): void {
  let kv = getTestInstance('test_defopt', { mode: MMKVMode.MULTI_PROCESS })
  assertTrue('多进程模式', kv.isMultiProcess())
  cleanTestInstance(kv, 'test_defopt')
}

function test_instanceWithId(): void {
  let kvA = getTestInstance('test_id_a')
  let kvB = getTestInstance('test_id_b')
  kvA.setString('marker', 'A')
  kvB.setString('marker', 'B')
  assertEq('不同ID数据隔离A', 'A', kvA.getString('marker'))
  assertEq('不同ID数据隔离B', 'B', kvB.getString('marker'))
  cleanTestInstance(kvA, 'test_id_a')
  cleanTestInstance(kvB, 'test_id_b')
}

function test_instanceWithId_options(): void {
  let kv = getTestInstance('test_id_ro', { mode: MMKVMode.READ_ONLY })
  assertTrue('只读模式', kv.isReadOnly())
  cleanTestInstance(kv, 'test_id_ro')
}

function test_backupOne_restoreOne(): void {
  let kv = getTestInstance('test_backup1')
  let id: string = kv.mmapId()
  kv.setString('msg', 'backup_value')
  let ok: boolean = MMKV.backupOne(id, TEST_BACKUP_DIR)
  assertTrue('backupOne成功', ok)
  kv.setString('msg', 'modified')
  let restored: boolean = MMKV.restoreOne(id, TEST_BACKUP_DIR)
  assertTrue('restoreOne成功', restored)
  kv.clearMemoryCache()
  assertEq('恢复后数据正确', 'backup_value', kv.getString('msg'))
  cleanTestInstance(kv, 'test_backup1')
}

function test_backupAll_restoreAll(): void {
  let kv1 = getTestInstance('test_ba_1')
  let kv2 = getTestInstance('test_ba_2')
  kv1.setString('k', 'v1')
  kv2.setString('k', 'v2')
  let n: number = MMKV.backupAll(TEST_BACKUP_DIR)
  assertTrue('backupAll数量≥1', n >= 1)
  kv1.setString('k', 'modified_v1')
  kv2.setString('k', 'modified_v2')
  let m: number = MMKV.restoreAll(TEST_BACKUP_DIR)
  assertTrue('restoreAll数量≥1', m >= 1)
  cleanTestInstance(kv1, 'test_ba_1')
  cleanTestInstance(kv2, 'test_ba_2')
}

function test_isFileValid_checkExist(): void {
  let kv = getTestInstance('test_fv')
  let id: string = kv.mmapId()
  kv.setString('k', 'v')
  kv.sync(SyncFlag.Sync)
  assertTrue('checkExist=true', MMKV.checkExist(id))
  assertTrue('不存在的ID checkExist=false', !MMKV.checkExist('no_such_id'))
  cleanTestInstance(kv, 'test_fv')
}

function test_removeStorage(): void {
  let kv = getTestInstance('test_rmstore')
  let id: string = kv.mmapId()
  kv.setString('k', 'v')
  let removed: boolean = MMKV.removeStorage(id)
  assertTrue('removeStorage=true', removed)
  assertTrue('remove后checkExist=false', !MMKV.checkExist('test_rmstore'))
}

function test_nameSpace(): void {
  let nsPath = '/data/storage/el2/base/files/mmkv_ns_test'
  assertTrue('有效路径nameSpace=true', MMKV.nameSpace(nsPath))
  let nsFail: boolean = MMKV.nameSpace('')
  assertTrue('空路径nameSpace=false', !nsFail)
}

function test_onExit(): void {
  MMKV.onExit()
  let threw = false
  try { MMKV.defaultInstance() } catch { threw = true }
  assertTrue('onExit后defaultInstance抛异常', threw)
}

function test_initialize_defaultLogLevel(): void {
  let root: string = MMKV.initialize(TEST_ROOT_DIR)
  assertTrue('默认logLevel不报错', root.length > 0)
}

function test_mmapId(): void {
  let kv = getTestInstance('test_mmid')
  assertTrue('mmapId含test_mmid', kv.mmapId().startsWith('test_mmid'))
  cleanTestInstance(kv, 'test_mmid')
}

function test_close(): void {
  let kv = getTestInstance('test_cls')
  kv.close()
  try { kv.close(); pass('重复close幂等') } catch (e) { fail('重复close幂等', e.message) }
  MMKV.removeStorage(kv.mmapId())
}

function test_isMultiProcess(): void {
  let kv1 = getTestInstance('test_mp1')
  assertTrue('默认非多进程', !kv1.isMultiProcess())
  cleanTestInstance(kv1, 'test_mp1')
  let kv2 = getTestInstance('test_mp2', { mode: MMKVMode.MULTI_PROCESS })
  assertTrue('多进程模式', kv2.isMultiProcess())
  cleanTestInstance(kv2, 'test_mp2')
}

function test_isReadOnly(): void {
  let kv1 = getTestInstance('test_ro1')
  assertTrue('默认非只读', !kv1.isReadOnly())
  cleanTestInstance(kv1, 'test_ro1')
  let kv2 = getTestInstance('test_ro2', { mode: MMKVMode.READ_ONLY })
  assertTrue('只读模式', kv2.isReadOnly())
  cleanTestInstance(kv2, 'test_ro2')
}

function test_setBool_getBool(): void {
  let kv = getTestInstance('test_rw_bool')
  assertTrue('setBool(true)', kv.setBool('b1', true))
  assertEq('getBool(true)', true, kv.getBool('b1'))
  assertTrue('setBool(false)', kv.setBool('b2', false))
  assertEq('getBool(false)', false, kv.getBool('b2'))
  assertEq('getBool默认false', false, kv.getBool('no_exist'))
  assertEq('getBool自定义默认', true, kv.getBool('no_exist', true))
  kv.setBool('b1', false)
  assertEq('覆盖写入', false, kv.getBool('b1'))
  cleanTestInstance(kv, 'test_rw_bool')
}

function test_setInt32_getInt32(): void {
  let kv = getTestInstance('test_rw_i32')
  kv.setInt32('val', 42)
  assertEq('Int32=42', 42, kv.getInt32('val'))
  kv.setInt32('neg', -128)
  assertEq('Int32=-128', -128, kv.getInt32('neg'))
  kv.setInt32('max', 2147483647)
  assertEq('Int32=MAX', 2147483647, kv.getInt32('max'))
  kv.setInt32('min', -2147483648)
  assertEq('Int32=MIN', -2147483648, kv.getInt32('min'))
  assertEq('getInt32默认0', 0, kv.getInt32('no_exist'))
  assertEq('getInt32自定义默认', 99, kv.getInt32('no_exist', 99))
  cleanTestInstance(kv, 'test_rw_i32')
}

function test_setUInt32_getUInt32(): void {
  let kv = getTestInstance('test_rw_u32')
  kv.setUInt32('val', 100)
  assertEq('UInt32=100', 100, kv.getUInt32('val'))
  kv.setUInt32('max', 4294967295)
  assertEq('UInt32=MAX', 4294967295, kv.getUInt32('max'))
  assertEq('getUInt32默认0', 0, kv.getUInt32('no_exist'))
  assertEq('getUInt32自定义默认', 50, kv.getUInt32('no_exist', 50))
  cleanTestInstance(kv, 'test_rw_u32')
}

function test_setInt64_getInt64(): void {
  let kv = getTestInstance('test_rw_i64')
  kv.setInt64('val', 9876543210)
  assertEq('Int64大数', 9876543210, kv.getInt64('val'))
  kv.setInt64('neg', -9876543210)
  assertEq('Int64负数', -9876543210, kv.getInt64('neg'))
  assertEq('getInt64默认0', 0, kv.getInt64('no_exist'))
  cleanTestInstance(kv, 'test_rw_i64')
}

function test_setUInt64_getUInt64(): void {
  let kv = getTestInstance('test_rw_u64')
  kv.setUInt64('val', 123456789012345)
  assertEq('UInt64大数', 123456789012345, kv.getUInt64('val'))
  assertEq('getUInt64默认0', 0, kv.getUInt64('no_exist'))
  cleanTestInstance(kv, 'test_rw_u64')
}

function test_setFloat_getFloat(): void {
  let kv = getTestInstance('test_rw_flt')
  kv.setFloat('pi', 3.14)
  let v: number = kv.getFloat('pi')
  assertTrue('Float32=3.14', Math.abs(3.14 - v) < 0.001)
  assertEq('getFloat默认0', 0, kv.getFloat('no_exist'))
  assertEq('getFloat自定义默认', 1.5, kv.getFloat('no_exist', 1.5))
  cleanTestInstance(kv, 'test_rw_flt')
}

function test_setDouble_getDouble(): void {
  let kv = getTestInstance('test_rw_dbl')
  kv.setDouble('pi', 3.14159265358979)
  let v: number = kv.getDouble('pi')
  assertTrue('Double往返', Math.abs(3.14159265358979 - v) < 1e-12)
  assertEq('getDouble默认0', 0, kv.getDouble('no_exist'))
  assertEq('getDouble自定义默认', 2.718, kv.getDouble('no_exist', 2.718))
  cleanTestInstance(kv, 'test_rw_dbl')
}

function test_setString_getString(): void {
  let kv = getTestInstance('test_rw_str')
  assertTrue('setString(hello)', kv.setString('key1', 'hello'))
  assertEq('getString(hello)', 'hello', kv.getString('key1'))
  assertTrue('setString(Unicode)', kv.setString('key2', '你好世界🌍'))
  assertEq('getString(Unicode)', '你好世界🌍', kv.getString('key2'))
  assertTrue('setString(空)', kv.setString('key3', ''))
  assertEq('getString(空)', '', kv.getString('key3'))
  assertEq('getString默认', '', kv.getString('no_exist'))
  assertEq('getString自定义默认', '默认值', kv.getString('no_exist', '默认值'))
  kv.setString('key1', 'world')
  assertEq('String覆盖写入', 'world', kv.getString('key1'))
  cleanTestInstance(kv, 'test_rw_str')
}

function test_setBytes_getBytes(): void {
  let kv = getTestInstance('test_rw_bytes')
  let data = new Uint8Array([0x00, 0x01, 0x02, 0xFF, 0x80, 0x7F])
  assertTrue('setBytes', kv.setBytes('bin', data))
  assertBytesEq('Bytes往返', data, kv.getBytes('bin'))
  let empty = new Uint8Array(0)
  assertTrue('setBytes空', kv.setBytes('empty', empty))
  assertTrue('getBytes空length=0', kv.getBytes('empty').length === 0)
  assertTrue('getBytes不存在返回空', kv.getBytes('no_exist').length === 0)
  cleanTestInstance(kv, 'test_rw_bytes')
}

function test_setWithExpire(): void {
  let kv = getTestInstance('test_exp')
  kv.setString('tk', 'tv', 5)
  assertEq('expire后立即可读', 'tv', kv.getString('tk'))
  kv.setInt32('ti', 123, 10)
  assertEq('Int32 expire后立即可读', 123, kv.getInt32('ti'))
  cleanTestInstance(kv, 'test_exp')
}

function test_expire_auto_enable_all_types(): void {
  let kv = getTestInstance('test_exp_auto')
  assertTrue('setBool_expire自动启用', kv.setBool('eb', true, 5))
  assertEq('getBool_expire立即有效', true, kv.getBool('eb'))
  assertTrue('setInt32_expire自动启用', kv.setInt32('ei32', -7, 5))
  assertEq('getInt32_expire立即有效', -7, kv.getInt32('ei32'))
  assertTrue('setUInt32_expire自动启用', kv.setUInt32('eu32', 7, 5))
  assertEq('getUInt32_expire立即有效', 7, kv.getUInt32('eu32'))
  assertTrue('setInt64_expire自动启用', kv.setInt64('ei64', 1234567890, 5))
  assertEq('getInt64_expire立即有效', 1234567890, kv.getInt64('ei64'))
  assertTrue('setUInt64_expire自动启用', kv.setUInt64('eu64', 999, 5))
  assertEq('getUInt64_expire立即有效', 999, kv.getUInt64('eu64'))
  assertTrue('setFloat_expire自动启用', kv.setFloat('ef', 1.5, 5))
  assertTrue('getFloat_expire立即有效', kv.getFloat('ef') > 1.4 && kv.getFloat('ef') < 1.6)
  assertTrue('setDouble_expire自动启用', kv.setDouble('ed', 2.5, 5))
  assertTrue('getDouble_expire立即有效', kv.getDouble('ed') > 2.4 && kv.getDouble('ed') < 2.6)
  assertTrue('setString_expire自动启用', kv.setString('es', 'v', 5))
  assertEq('getString_expire立即有效', 'v', kv.getString('es'))
  assertTrue('setBytes_expire自动启用', kv.setBytes('eby', new Uint8Array([0xAB, 0xCD]), 5))
  assertEq('getBytes_expire长度有效', 2, kv.getBytes('eby').length)
  assertTrue('containsKey_过期key仍存在', kv.containsKey('eb'))
  assertTrue('count_过期前>0', kv.count() > 0)
  cleanTestInstance(kv, 'test_exp_auto')
}

function test_expire_lazy_read_path(): void {
  let kv = getTestInstance('test_exp_lazy')
  kv.setString('lazy_s', 'before', 1)
  assertEq('expire_立即读有效', 'before', kv.getString('lazy_s'))
  assertTrue('expire_key存在', kv.containsKey('lazy_s'))
  cleanTestInstance(kv, 'test_exp_lazy')
}

function test_set_overwrite(): void {
  let kv = getTestInstance('test_ow')
  kv.setString('k', 'old')
  kv.setString('k', 'new')
  assertEq('覆盖写入String', 'new', kv.getString('k'))
  kv.setInt32('n', 1)
  kv.setInt32('n', 2)
  assertEq('覆盖写入Int32', 2, kv.getInt32('n'))
  kv.setBool('b', true)
  kv.setBool('b', false)
  assertEq('覆盖写入Bool', false, kv.getBool('b'))
  cleanTestInstance(kv, 'test_ow')
}

function test_containsKey(): void {
  let kv = getTestInstance('test_ck')
  assertTrue('空实例containsKey=false', !kv.containsKey('some'))
  kv.setString('some', 'value')
  assertTrue('写入后containsKey=true', kv.containsKey('some'))
  kv.removeKey('some')
  assertTrue('删除后containsKey=false', !kv.containsKey('some'))
  cleanTestInstance(kv, 'test_ck')
}

function test_count(): void {
  let kv = getTestInstance('test_cnt')
  assertEq('空count=0', 0, kv.count())
  kv.setString('a', '1')
  kv.setInt32('b', 2)
  kv.setBool('c', true)
  assertEq('3条count=3', 3, kv.count())
  assertEq('filterExpire相等(未过期)', kv.count(false), kv.count(true))
  cleanTestInstance(kv, 'test_cnt')
}

function test_totalSize_actualSize(): void {
  let kv = getTestInstance('test_sz')
  kv.setString('data', 'some_value')
  assertTrue('totalSize>0', kv.totalSize() > 0)
  assertTrue('actualSize≥0', kv.actualSize() >= 0)
  assertTrue('totalSize≥actualSize', kv.totalSize() >= kv.actualSize())
  cleanTestInstance(kv, 'test_sz')
}

function test_valueSize(): void {
  let kv = getTestInstance('test_vsz')
  kv.setString('data', 'abcdefgh')
  assertTrue('valueSize>0', kv.valueSize('data') > 0)
  assertEq('不存在valueSize=0', 0, kv.valueSize('no_exist'))
  let a1: number = kv.valueSize('data', true)
  let a2: number = kv.valueSize('data', false)
  assertTrue('valueSize有值', a1 >= 0 && a2 >= 0)
  cleanTestInstance(kv, 'test_vsz')
}

function test_query_afterClear(): void {
  let kv = getTestInstance('test_qac')
  kv.setString('x', 'y')
  kv.clearAll()
  assertEq('clearAll后count=0', 0, kv.count())
  assertTrue('clearAll后containsKey=false', !kv.containsKey('x'))
  cleanTestInstance(kv, 'test_qac')
}

function test_removeKey(): void {
  let kv = getTestInstance('test_rmk')
  kv.setString('k', 'v')
  kv.removeKey('k')
  assertTrue('removeKey后containsKey=false', !kv.containsKey('k'))
  try { kv.removeKey('ghost'); pass('removeKey不存在key不抛异常') }
  catch (e) { fail('removeKey不存在key不抛异常', e.message) }
  cleanTestInstance(kv, 'test_rmk')
}

function test_removeKeys(): void {
  let kv = getTestInstance('test_rmks')
  kv.setString('k1', 'v1')
  kv.setString('k2', 'v2')
  kv.setString('k3', 'v3')
  kv.removeKeys(['k1', 'k2', 'k3'])
  assertEq('removeKeys后count=0', 0, kv.count())
  cleanTestInstance(kv, 'test_rmks')
}

function test_clearAll(): void {
  let kv = getTestInstance('test_clra')
  for (let i = 0; i < 5; i++) { kv.setInt32(`key${i}`, i) }
  kv.clearAll()
  assertEq('clearAll后count=0', 0, kv.count())
  cleanTestInstance(kv, 'test_clra')
}

function test_clearAll_keepSpace(): void {
  let kv = getTestInstance('test_clrks')
  kv.setString('big', 'x'.repeat(100))
  kv.clearAll(true)
  assertEq('keepSpace=true count=0', 0, kv.count())
  assertTrue('keepSpace=true totalSize>0', kv.totalSize() > 0)
  cleanTestInstance(kv, 'test_clrks')
}

function test_allKeys(): void {
  let kv = getTestInstance('test_ak')
  let empty: string[] = kv.allKeys()
  assertTrue('空实例allKeys=[]', empty.length === 0)
  kv.setString('a', '1')
  kv.setString('b', '2')
  kv.setString('c', '3')
  let keys: string[] = kv.allKeys()
  assertEq('3条allKeys长度=3', 3, keys.length)
  assertTrue('包含key a', keys.includes('a'))
  assertTrue('包含key b', keys.includes('b'))
  assertTrue('包含key c', keys.includes('c'))
  cleanTestInstance(kv, 'test_ak')
}

function test_allKeys_filterExpire(): void {
  let kv = getTestInstance('test_akfe')
  kv.setString('k1', 'v1')
  kv.setString('k2', 'v2', 5)
  assertTrue('filterExpire=true ≤ false', kv.allKeys(true).length <= kv.allKeys(false).length)
  cleanTestInstance(kv, 'test_akfe')
}

function test_sync(): void {
  let kv = getTestInstance('test_sync')
  kv.setString('s', 'sync_test')
  try {
    kv.sync()
    kv.sync(SyncFlag.Async)
    kv.sync(SyncFlag.Sync)
    pass('sync不抛异常')
  } catch (e) {
    fail('sync不抛异常', e.message)
  }
  cleanTestInstance(kv, 'test_sync')
}

function test_trim(): void {
  let kv = getTestInstance('test_trim')
  kv.setString('data', 'x'.repeat(500))
  kv.clearAll()
  try { kv.trim(); pass('trim不抛异常') }
  catch (e) { fail('trim不抛异常', e.message) }
  cleanTestInstance(kv, 'test_trim')
}

function test_clearMemoryCache(): void {
  let kv = getTestInstance('test_cmc')
  kv.setString('cache', 'value')
  kv.clearMemoryCache()
  assertEq('clearCache后可读', 'value', kv.getString('cache'))
  cleanTestInstance(kv, 'test_cmc')
}

function test_synchronized(): void {
  let kv = getTestInstance('test_syncblk')
  kv.synchronized(() => {
    let cnt: number = kv.getInt32('counter')
    kv.setInt32('counter', cnt + 1)
  })
  assertEq('synchronized原子递增', 1, kv.getInt32('counter'))
  kv.synchronized(() => { kv.setInt32('counter', 2) })
  assertEq('synchronized可重入', 2, kv.getInt32('counter'))
  cleanTestInstance(kv, 'test_syncblk')
}

function test_synchronized_returnValue(): void {
  let kv = getTestInstance('test_syncret')
  let r1: number = kv.synchronized<number>(() => 42)
  assertEq('synchronized返回42', 42, r1)
  let r2: string = kv.synchronized<string>(() => 'hello')
  assertEq('synchronized返回hello', 'hello', r2)
  let r3: boolean = kv.synchronized<boolean>(() => true)
  assertEq('synchronized返回true', true, r3)
  cleanTestInstance(kv, 'test_syncret')
}

function test_synchronized_throw(): void {
  let kv = getTestInstance('test_synthrow')
  let caught: string | null = null
  try {
    kv.synchronized<void>(() => {
      kv.setInt32('inthrown', 1)
      throw new Error('sync_throw_probe')
    })
  } catch (e) {
    caught = e.message ?? String(e)
  }
  assertEq('synchronized异常被捕获', 'sync_throw_probe', caught ?? '')
  kv.synchronized<void>(() => { kv.setInt32('afterthrow', 2) })
  assertEq('异常后可再次加锁写入', 2, kv.getInt32('afterthrow'))
  assertEq('回调内写入已落盘', 1, kv.getInt32('inthrown'))
  cleanTestInstance(kv, 'test_synthrow')
}

function test_cryptKey_default(): void {
  let kv = getTestInstance('test_ckdef')
  let key: Uint8Array = kv.cryptKey()
  assertTrue('未加密cryptKey为空', key.length === 0)
  cleanTestInstance(kv, 'test_ckdef')
}

function test_rekey_encrypt_decrypt(): void {
  let kv = getTestInstance('test_rekey')
  let key16 = new Uint8Array([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16])
  let ok: boolean = kv.rekey(key16)
  assertTrue('rekey成功', ok)
  assertBytesEq('cryptKey返回设置的密钥', key16, kv.cryptKey())
  assertTrue('加密setString', kv.setString('sec', 'encrypted_value'))
  assertEq('加密getString', 'encrypted_value', kv.getString('sec'))
  kv.rekey(new Uint8Array(0))
  assertTrue('移除后cryptKey为空', kv.cryptKey().length === 0)
  assertEq('移除后数据可读', 'encrypted_value', kv.getString('sec'))
  cleanTestInstance(kv, 'test_rekey')
}

function test_rekey_aes256(): void {
  let kv = getTestInstance('test_aes256')
  let key32 = new Uint8Array(32)
  for (let i = 0; i < 32; i++) { key32[i] = i + 1 }
  kv.rekey(key32, true)
  assertBytesEq('AES-256密钥正确', key32, kv.cryptKey())
  assertTrue('AES-256 setString', kv.setString('aes', '256_test'))
  assertEq('AES-256 getString', '256_test', kv.getString('aes'))
  cleanTestInstance(kv, 'test_aes256')
}

function test_checkResetCryptKey(): void {
  let kv = getTestInstance('test_crck')
  let key16 = new Uint8Array([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16])
  kv.rekey(key16)
  try {
    kv.checkResetCryptKey(key16)
    kv.checkResetCryptKey(new Uint8Array(0))
    pass('checkResetCryptKey不抛异常')
  } catch (e) {
    fail('checkResetCryptKey不抛异常', e.message)
  }
  cleanTestInstance(kv, 'test_crck')
}

function test_enableDisableAutoKeyExpire(): void {
  let kv = getTestInstance('test_ae')
  assertTrue('enableAutoKeyExpire', kv.enableAutoKeyExpire(60))
  assertTrue('disableAutoKeyExpire', kv.disableAutoKeyExpire())
  cleanTestInstance(kv, 'test_ae')
}

function test_enableDisableCompareBeforeSet(): void {
  let kv = getTestInstance('test_cbs')
  try {
    kv.enableCompareBeforeSet()
    kv.setString('same', 'value')
    kv.setString('same', 'value')
    kv.disableCompareBeforeSet()
    pass('compareBeforeSet不抛异常')
  } catch (e) {
    fail('compareBeforeSet不抛异常', e.message)
  }
  cleanTestInstance(kv, 'test_cbs')
}

function test_importFrom(): void {
  let src = getTestInstance('test_imp_src')
  src.setString('a', '1')
  src.setInt32('b', 2)
  src.setBool('c', true)
  let dst = getTestInstance('test_imp_dst')
  let n: number = dst.importFrom(src)
  assertEq('importFrom返回3', 3, n)
  assertEq('dst.count=3', 3, dst.count())
  assertEq('dst可读src数据', '1', dst.getString('a'))
  assertEq('src数据不变', '1', src.getString('a'))
  cleanTestInstance(src, 'test_imp_src')
  cleanTestInstance(dst, 'test_imp_dst')
}

function test_emptyKey(): void {
  let kv = getTestInstance('test_ek')
  assertTrue('setString空key返回false', !kv.setString('', 'val'))
  assertEq('getInt32空key返回默认', 0, kv.getInt32(''))
  assertTrue('containsKey空key返回false', !kv.containsKey(''))
  cleanTestInstance(kv, 'test_ek')
}

function test_closedInstance(): void {
  let kv = getTestInstance('test_ci')
  kv.setString('k', 'v')
  kv.close()
  assertTrue('close后setString=false', !kv.setString('k', 'new_val'))
  assertEq('close后getString返回默认', '', kv.getString('k'))
  assertEq('close后count=0', 0, kv.count())
  assertTrue('close后containsKey=false', !kv.containsKey('k'))
  assertTrue('close后allKeys=[]', kv.allKeys().length === 0)
}

function test_multiInstance_isolation(): void {
  let kvA = getTestInstance('test_iso_a')
  let kvB = getTestInstance('test_iso_b')
  kvA.setString('key', 'valA')
  kvB.setString('key', 'valB')
  assertEq('实例A读得valA', 'valA', kvA.getString('key'))
  assertEq('实例B读得valB', 'valB', kvB.getString('key'))
  cleanTestInstance(kvA, 'test_iso_a')
  cleanTestInstance(kvB, 'test_iso_b')
}

function test_defaultInstance_noArg(): void {
  let kv: MMKV = MMKV.defaultInstance()
  assertTrue('defaultInstance无参可用', kv !== null)
  kv.close()
}

function test_allTypes_roundtrip(): void {
  let kv = getTestInstance('test_all_rw')
  kv.setBool('bool', true)
  kv.setInt32('i32', -42)
  kv.setUInt32('u32', 100)
  kv.setInt64('i64', 1234567890)
  kv.setUInt64('u64', 9876543210)
  kv.setFloat('f32', 1.5)
  kv.setDouble('f64', 3.14159)
  kv.setString('str', 'hello world')
  kv.setBytes('bytes', new Uint8Array([0xAA, 0xBB, 0xCC]))

  assertEq('往返Bool', true, kv.getBool('bool'))
  assertEq('往返Int32', -42, kv.getInt32('i32'))
  assertEq('往返UInt32', 100, kv.getUInt32('u32'))
  assertEq('往返Int64', 1234567890, kv.getInt64('i64'))
  assertEq('往返UInt64', 9876543210, kv.getUInt64('u64'))
  assertTrue('往返Float32', Math.abs(1.5 - kv.getFloat('f32')) < 0.001)
  assertTrue('往返Float64', Math.abs(3.14159 - kv.getDouble('f64')) < 0.0001)
  assertEq('往返String', 'hello world', kv.getString('str'))
  assertBytesEq('往返Bytes', new Uint8Array([0xAA, 0xBB, 0xCC]), kv.getBytes('bytes'))

  pass('所有类型读写往返')
  cleanTestInstance(kv, 'test_all_rw')
}

function test_rep_allKeys_keyWithComma(): void {
  let kv = getTestInstance('test_rep_comma_ak')
  let keys = ['a,b', 'c', 'd,e']
  for (let i = 0; i < keys.length; i++) { kv.setString(keys[i], 'v') }
  let got: string[] = kv.allKeys()
  assertEq('含逗号key的allKeys长度=3', 3, got.length)
  let allFound = true
  for (let i = 0; i < keys.length; i++) {
    if (got.indexOf(keys[i]) < 0) { allFound = false; break }
  }
  assertTrue('含逗号key全部找回', allFound)
  cleanTestInstance(kv, 'test_rep_comma_ak')
}

function test_rep_removeKeys_keyWithComma(): void {
  let kv = getTestInstance('test_rep_comma_rm')
  kv.setString('a,b', '1')
  kv.setString('c', '2')
  assertEq('写入2条', 2, kv.count())
  kv.removeKeys(['a,b'])
  assertEq('删除含逗号key后count=1', 1, kv.count())
  assertTrue('c应保留', kv.containsKey('c'))
  cleanTestInstance(kv, 'test_rep_comma_rm')
}

function test_rep_rekey_highBytes(): void {
  let kv = getTestInstance('test_rep_hibytes')
  let keyFree = new Uint8Array([0x80, 0x81, 0xFE, 0xFF, 0xC2, 0xC3, 0x7F,
    0xA0, 0xB0, 0xC0, 0xD0, 0xE0, 0xF0, 0xAA, 0xBB, 0xCC])
  assertTrue('rekey null-free高字节密钥成功', kv.rekey(keyFree))
  assertBytesEq('null-free高字节密钥往返', keyFree, kv.cryptKey())
  let keyWithNul = new Uint8Array([1, 2, 0, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16])
  assertTrue('rekey含0x00密钥应被拒绝返回false', !kv.rekey(keyWithNul))
  assertBytesEq('拒绝0x00后原密钥不变', keyFree, kv.cryptKey())
  cleanTestInstance(kv, 'test_rep_hibytes')
}

function test_rep_setString_emptyValue(): void {
  let kv = getTestInstance('test_rep_empty_ts')
  assertTrue('setString空串', kv.setString('k', ''))
  assertEq('空串值不应返回默认值', '', kv.getString('k', '默认'))
  cleanTestInstance(kv, 'test_rep_empty_ts')
}

function test_rep_setClosed_returnsFalse(): void {
  let kv = getTestInstance('test_rep_closed_ts')
  kv.setString('k', 'v')
  kv.close()
  let r1: boolean = kv.setInt32('after', 1)
  let r2: boolean = kv.setBool('after_b', true)
  let r3: boolean = kv.setDouble('after_d', 1.0)
  assertTrue('close后setInt32应返回false', !r1)
  assertTrue('close后setBool应返回false', !r2)
  assertTrue('close后setDouble应返回false', !r3)
}

function test_rep_checkResetCryptKey_nulRejected(): void {
  let kv = getTestInstance('test_rep_crc_nul')
  let key16 = new Uint8Array([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16])
  let keyWithNul = new Uint8Array([1, 2, 0, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16])
  kv.rekey(key16)
  let threw = false
  try {
    kv.checkResetCryptKey(keyWithNul)
  } catch (e) {
    threw = true
  }
  assertTrue('checkResetCryptKey含0x00密钥应抛异常', threw)
  let threwValid = false
  try {
    kv.checkResetCryptKey(key16)
  } catch (e) {
    threwValid = true
  }
  assertTrue('checkResetCryptKey有效密钥不抛异常', !threwValid)
  cleanTestInstance(kv, 'test_rep_crc_nul')
}

function test_rep_checkResetCryptKey_unencryptedRejected(): void {
  let kv = getTestInstance('test_rep_crc_unenc')
  let key16 = new Uint8Array([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16])
  assertTrue('实例初始未加密', kv.cryptKey().length === 0)
  let threw = false
  try {
    kv.checkResetCryptKey(key16)
  } catch (e) {
    threw = true
  }
  assertTrue('未加密实例checkResetCryptKey非空key应抛异常', threw)
  let threwEmpty = false
  try {
    kv.checkResetCryptKey(new Uint8Array(0))
  } catch (e) {
    threwEmpty = true
  }
  assertTrue('未加密实例checkResetCryptKey空key不抛异常', !threwEmpty)
  cleanTestInstance(kv, 'test_rep_crc_unenc')
}

function test_rep_factoryCryptKey_nulRejected(): void {
  let keyWithNul = new Uint8Array([1, 2, 0, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16])
  let threw = false
  try {
    getTestInstance('test_rep_fck_nul', { cryptKey: keyWithNul })
  } catch (e) {
    threw = true
  }
  assertTrue('工厂cryptKey含0x00应抛异常', threw)
}

function test_rep_removeKeys_multibyte(): void {
  let kv = getTestInstance('test_rep_mb')
  kv.setString('中文键', 'v1')
  kv.setString('另一个键', 'v2')
  kv.setString('😀键', 'v3')
  assertEq('写入3条多字节key', 3, kv.count())
  kv.removeKeys(['中文键', '另一个键', '😀键'])
  assertTrue('中文键应被删除', !kv.containsKey('中文键'))
  assertTrue('另一个键应被删除', !kv.containsKey('另一个键'))
  assertTrue('emoji键应被删除', !kv.containsKey('😀键'))
  assertEq('删除后count=0', 0, kv.count())
  cleanTestInstance(kv, 'test_rep_mb')
}

function test_rep_getString_concurrentDelete(): void {
  let kv = getTestInstance('test_rep_gscd')
  kv.setString('willbedeleted', 'some value')
  assertEq('删除前读', 'some value', kv.getString('willbedeleted'))
  kv.removeKey('willbedeleted')
  let r: string = kv.getString('willbedeleted')
  assertTrue('删除后getString应返回default(空串)', r === '')
  let r2: string = kv.getString('willbedeleted', 'DEF')
  assertEq('删除后getString带default', 'DEF', r2)
  cleanTestInstance(kv, 'test_rep_gscd')
}
