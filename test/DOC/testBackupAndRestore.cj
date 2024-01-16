// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from kv4cj import mmkv.*
from std import collection.*
from std import format.*
from std import core.*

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
    var rootDir = "/tmp/mmkv"
    var backupDir = "/tmp/mmkv_backup"
    var ret = 0

    MMKV.initializeMMKV(rootDir)
    setValue("test/Encrypt")
    MMKV.backupOneToDirectory("test/Encrypt", backupDir)
    MMKV.restoreOneFromDirectory("test/Encrypt", backupDir)
    var kv: MMKV = MMKV.mmkvWithID("test/Encrypt")
    println(kv.getInt32("set1"))

    setValue("test1")
    setValue("test2")

    var count = MMKV.backupAllToDirectory(backupDir)
    if (count != 3) {
        return -1
    }
    count = MMKV.restoreAllFromDirectory(backupDir)
    if (count != 3) {
        return -1
    }
    kv = MMKV.mmkvWithID("test1")
    println(kv.getInt32("set1"))

    return ret
}