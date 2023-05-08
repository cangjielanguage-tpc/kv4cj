// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import fs.*
from std import os.posix.*

var rootDir = "/tmp/mmkv"
var backupDir = "/tmp/mmkv_backup"

func test_backupOneToDirectory01(mmkvID: String): Int64 {
    MMKV.backupOneToDirectory(mmkvID, backupDir)
    var kv: MMKV = MMKV.mmkvWithID(mmkvID, backupDir)
    println(kv.getInt32("set1"))

    return 0
}

func test_backupAllToDirectory01(): Int64 {
    var count = MMKV.backupAllToDirectory(backupDir)
    if (count != 3) {
        return -1
    }
    var kv: MMKV = MMKV.mmkvWithID("test/Encrypt", backupDir)
    println(kv.getInt32("set1"))

    kv = MMKV.mmkvWithID("test1", backupDir)
    println(kv.getInt32("set1"))

    kv = MMKV.mmkvWithID("test2", backupDir)
    println(kv.getInt32("set1"))

    return 0
}

func test_restoreOneFromDirectory01(mmkvID: String): Int64 {
    MMKV.restoreOneFromDirectory(mmkvID, backupDir)
    var kv: MMKV = MMKV.mmkvWithID(mmkvID)
    println(kv.getInt32("set1"))

    return 0
}

func test_restoreAllFromDirectory01(): Int64 {
    var count = MMKV.restoreAllFromDirectory(backupDir)
    if (count != 3) {
        return -1
    }
    var kv: MMKV = MMKV.mmkvWithID("test/Encrypt", rootDir)
    println(kv.getInt32("set1"))

    kv = MMKV.mmkvWithID("test1", rootDir)
    println(kv.getInt32("set1"))

    kv = MMKV.mmkvWithID("test2", rootDir)
    println(kv.getInt32("set1"))

    return 0
}

func setValue(mmkvID: String): Unit {
    var kv: MMKV = MMKV.mmkvWithID(mmkvID)
    kv.set("set0", false)
    kv.set("set1", Int32(-444))
    kv.set("set2", UInt32(555))
    kv.set("set3", Int64(-666))
    kv.set("set4", UInt64(777))
    kv.set("set5", Float32(0.888))
    kv.set("set6", Float64(0.999))
    kv.set("set7", "hello cangjie")
}

main(): Int64 {
    var ret = 0
    rootDir = getcwd() + "/mmkv"
    backupDir = getcwd() + "/mmkv_backup"
    MMKV.initializeMMKV(rootDir)
    setValue("test/Encrypt")
    setValue("test1")
    setValue("test2")
    ret = test_backupOneToDirectory01("test/Encrypt")
    ret = test_backupAllToDirectory01()
    if (ret == -1) {
        return ret
    }

    ret = test_restoreOneFromDirectory01("test/Encrypt")
    ret = test_restoreAllFromDirectory01()
    if (ret == -1) {
        return ret
    }

    return ret
}
