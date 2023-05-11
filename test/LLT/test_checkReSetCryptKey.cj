// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import collection.*
from std import format.*

from std import core.*


public func checkReSetCryptKey_test00(kv:MMKV): Bool {

    kv.checkReSetCryptKey("") // nothing to do
    kv.checkReSetCryptKey("rekeyrekey") // "setting new aes key"
    var reKey_kvStr1: String = kv.cryptKey()
    var s0 = String("rekeyrekey")
    if (reKey_kvStr1 != s0) {
        return false
    }
    kv.checkReSetCryptKey("rekeyrekey") // nothing to do
    return true
}

public func checkReSetCryptKey_test01(kv:MMKV): Bool {

    
    kv.checkReSetCryptKey("") // "reset aes key"
    
    var reKey_kvStr0: String = kv.cryptKey()
    var s0 = String("")
    if (reKey_kvStr0 != s0) {
        return false
    }
    kv.checkReSetCryptKey("XXXxxxrekey")

    var reKey_kvStr1: String = kv.cryptKey()
    var s1 = String("XXXxxxrekey")
    if (reKey_kvStr1 != s1) {
        
        return false
    }
    return true
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdirreKey")

    var kv0: MMKV = MMKV.mmkvWithID("testcheckReSetCryptKey00")
    if (checkReSetCryptKey_test00(kv0) != true) {
        return -1
    }
    var kv1: MMKV = MMKV.mmkvWithID("tescheckReSetCryptKey01", 1, "checkKeyXXXX")
    if (checkReSetCryptKey_test01(kv1) != true) {
        return -1
    }
    return ret
}