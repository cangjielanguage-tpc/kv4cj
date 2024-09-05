// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import std.format.*
import std.core.*

@Test
public class CheckReSetCryptKey_test {
    @BeforeAll
    func setup() {
        MMKV.initializeMMKV("rootdirreKey")
    }

    @TestCase
    public func checkReSetCryptKey_test00(): Unit {
        var kv: MMKV = MMKV.mmkvWithID("testcheckReSetCryptKey00")
        kv.checkReSetCryptKey("") // nothing to do
        kv.checkReSetCryptKey("rekeyrekey") // "setting new aes key"
        var reKey_kvStr1: String = kv.cryptKey()
        var s0 = "rekeyrekey"
        @Assert(s0,reKey_kvStr1)
        kv.checkReSetCryptKey("rekeyrekey") // nothing to do
    }
    @TestCase
    public func checkReSetCryptKey_test01(): Unit {
        var kv: MMKV = MMKV.mmkvWithID("tescheckReSetCryptKey01", 1, "checkKeyXXXX")
        kv.checkReSetCryptKey("") // "reset aes key"

        var reKey_kvStr0: String = kv.cryptKey()
        var s0 = ""
        @Assert(s0,reKey_kvStr0)

        kv.checkReSetCryptKey("XXXxxxrekey")

        var reKey_kvStr1: String = kv.cryptKey()
        var s1 = "XXXxxxrekey"
        @Assert(s1,reKey_kvStr1)
    }
}
