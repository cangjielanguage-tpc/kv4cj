// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import collection.*
from std import format.*

from std import core.*


public func reKey_test00(kv:MMKV): Bool {

    var rekeybool: Bool = kv.reKey("rekeyrekey")
    if (!rekeybool) {
        return false
    }
    var reKey_kvStr1: String = kv.cryptKey()
    var s0 = String("rekeyrekey")
    if (reKey_kvStr1 != s0) {
        return false
    }
    var rekeybool1: Bool = kv.reKey("")
    if (!rekeybool1) {
        return false
    }
    var reKey_kvStr: String = kv.cryptKey()

    var s01 = String("")
    if (reKey_kvStr != s01) {
        return false
    }
    kv.checkReSetCryptKey("")
    var rekeybool11: Bool = kv.reKey("XXXxxxrekey")
    if (!rekeybool11) {
        return false
    }
    return true
}

public func reKey_test01(kv:MMKV): Bool {

    kv.reKey("")
    var rekeybool11: Bool = kv.reKey("XXXxxxrekey")
    if (!rekeybool11) {
        return false
    }
    var rekeybool: Bool = kv.reKey("XXXxxxrekey")
    if (!rekeybool) {
        return false
    }

    var reKey_kvStr1: String = kv.cryptKey()
    var s0 = String("XXXxxxrekey")
    if (reKey_kvStr1 != s0) {
        return false
    }


    return true
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdirreKey")

    var kv0: MMKV = MMKV.mmkvWithID("testreKey0")
    if (reKey_test00(kv0) != true) {
        return -1
    }
    var kv1: MMKV = MMKV.mmkvWithID("testreKey1", 1, "reKeyXXXX")
    if (reKey_test01(kv1) != true) {
        return -1
    }
    return ret
}