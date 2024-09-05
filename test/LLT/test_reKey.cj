// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import std.format.*
import std.core.*

@Test
public class ReKeyTest {
    @BeforeAll
    func setup() {
        MMKV.initializeMMKV("rootdirreKey")
    }
    @TestCase[kv in [ MMKV.mmkvWithID("testreKey0") ]]
    public func reKey_test00(kv: MMKV): Unit {
        var rekeybool: Bool = kv.reKey("rekeyrekey")
        @Assert(rekeybool, true)

        var reKey_kvStr1: String = kv.cryptKey()
        var s0 = "rekeyrekey"

        @Assert(reKey_kvStr1 == s0, true)

        var rekeybool1: Bool = kv.reKey("")
        @Assert(rekeybool1, true)
        var reKey_kvStr: String = kv.cryptKey()

        var s01 = ""
        @Assert(reKey_kvStr == s01, true)

        kv.checkReSetCryptKey("")
        var rekeybool11: Bool = kv.reKey("XXXxxxrekey")
        @Assert(rekeybool11, true)
    }

    @TestCase[kv in [ MMKV.mmkvWithID("testreKey1", 1, "reKeyXXXX") ]]
    public func reKey_test01(kv: MMKV): Unit {
        kv.reKey("")
        var rekeybool11: Bool = kv.reKey("XXXxxxrekey")
        @Assert(rekeybool11, true)

        var rekeybool: Bool = kv.reKey("XXXxxxrekey")
        @Assert(rekeybool, true)

        var reKey_kvStr1: String = kv.cryptKey()
        var s0 = "XXXxxxrekey"
        @Assert(reKey_kvStr1 == s0, true)
    }
}
