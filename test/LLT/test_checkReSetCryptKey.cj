// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*
from std import collection.*
from std import format.*

from std import core.*


main(): Int64 {
    var ret = 0 
    MMKV.initializeMMKV("rootdirreKey")
    var checkReSetCryptKey_test = CheckReSetCryptKey_test()
    checkReSetCryptKey_test.checkReSetCryptKey_test00()
    checkReSetCryptKey_test.checkReSetCryptKey_test01()
    
    return ret
}

@Test
public class CheckReSetCryptKey_test{
    @TestCase
    public func checkReSetCryptKey_test00(): Unit {
        var kv: MMKV = MMKV.mmkvWithID("testcheckReSetCryptKey00")
        kv.checkReSetCryptKey("") // nothing to do
        kv.checkReSetCryptKey("rekeyrekey") // "setting new aes key"
        var reKey_kvStr1: String = kv.cryptKey()
        var s0 = String("rekeyrekey")
        @Assert(s0,reKey_kvStr1)
        kv.checkReSetCryptKey("rekeyrekey") // nothing to do
    }
    @TestCase
    public func checkReSetCryptKey_test01(): Unit {
        var kv: MMKV = MMKV.mmkvWithID("tescheckReSetCryptKey01", 1, "checkKeyXXXX")
        kv.checkReSetCryptKey("") // "reset aes key"
    
        var reKey_kvStr0: String = kv.cryptKey()
        var s0 = String("")
        @Assert(s0,reKey_kvStr0)
        
        kv.checkReSetCryptKey("XXXxxxrekey")

        var reKey_kvStr1: String = kv.cryptKey()
        var s1 = String("XXXxxxrekey")
        @Assert(s1,reKey_kvStr1)
    }
}