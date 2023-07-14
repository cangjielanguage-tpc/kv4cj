// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*
from std import fs.*
from std import os.posix.*

var rootDir = "/tmp/mmkv"
var backupDir = "/tmp/mmkv_backup"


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
    var backupAndRestore_test = BackupAndRestore_test()
    backupAndRestore_test.test_backupOneToDirectory01()
    backupAndRestore_test.test_backupAllToDirectory01()
    backupAndRestore_test.test_restoreOneFromDirectory01()
    backupAndRestore_test.test_restoreAllFromDirectory01()

    return ret
}

@Test
public class BackupAndRestore_test{
    @TestCase
    public func test_restoreAllFromDirectory01(): Unit {
        var count = MMKV.restoreAllFromDirectory(backupDir)
        var temp: Bool = true
        if (count != 3 && count != 2) {
            temp = false
        }
        @Assert(temp,true)
        var kv: MMKV = MMKV.mmkvWithID("test/Encrypt", rootDir)
        println(kv.getInt32("set1"))

        kv = MMKV.mmkvWithID("test1", rootDir)
        println(kv.getInt32("set1"))

        kv = MMKV.mmkvWithID("test2", rootDir)
        println(kv.getInt32("set1"))

    }

    @TestCase
    public func test_restoreOneFromDirectory01(): Unit {
        var mmkvID = "test/Encrypt"
        MMKV.restoreOneFromDirectory(mmkvID, backupDir)
        var kv: MMKV = MMKV.mmkvWithID(mmkvID)
        println(kv.getInt32("set1"))
    }

    @TestCase
    public func test_backupAllToDirectory01(): Unit {
        var count = MMKV.backupAllToDirectory(backupDir)
        var temp: Bool = true
        if (count != 3 && count != 2) {
            temp = false
        }
        @Assert(temp,true)
        var kv: MMKV = MMKV.mmkvWithID("test/Encrypt", backupDir)
        println(kv.getInt32("set1"))

        kv = MMKV.mmkvWithID("test1", backupDir)
        println(kv.getInt32("set1"))

        kv = MMKV.mmkvWithID("test2", backupDir)
        println(kv.getInt32("set1"))

    }

    @TestCase
    public func test_backupOneToDirectory01(): Unit {
        var mmkvID = "test/Encrypt"
        MMKV.backupOneToDirectory(mmkvID, backupDir)
        var kv: MMKV = MMKV.mmkvWithID(mmkvID, backupDir)
        println(kv.getInt32("set1"))
    }

}
