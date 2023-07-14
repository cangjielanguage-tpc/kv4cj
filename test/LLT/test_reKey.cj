// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*
from std import collection.*
from std import format.*

from std import core.*

@TestCase
public func reKey_test00(kv:MMKV): Unit {

    var rekeybool: Bool = kv.reKey("rekeyrekey")
    @Assert(rekeybool, true)
   
    var reKey_kvStr1: String = kv.cryptKey()
    var s0 = String("rekeyrekey")
    
    @Assert(reKey_kvStr1 == s0, true)
    
    var rekeybool1: Bool = kv.reKey("")
    @Assert(rekeybool1, true)
    var reKey_kvStr: String = kv.cryptKey()

    var s01 = String("")
    @Assert(reKey_kvStr == s01, true)
    
    kv.checkReSetCryptKey("")
    var rekeybool11: Bool = kv.reKey("XXXxxxrekey")
    @Assert(rekeybool11, true)
    
}

@TestCase
public func reKey_test01(kv:MMKV): Unit {

    kv.reKey("")
    var rekeybool11: Bool = kv.reKey("XXXxxxrekey")
    @Assert(rekeybool11, true)
    
    var rekeybool: Bool = kv.reKey("XXXxxxrekey")
    @Assert(rekeybool, true)

    var reKey_kvStr1: String = kv.cryptKey()
    var s0 = String("XXXxxxrekey")
    @Assert(reKey_kvStr1 == s0, true)
    
}

main() {
    MMKV.initializeMMKV("rootdirreKey")

    var kv0: MMKV = MMKV.mmkvWithID("testreKey0")
    reKey_test00(kv0)
    var kv1: MMKV = MMKV.mmkvWithID("testreKey1", 1, "reKeyXXXX")
    reKey_test01(kv1)
}