// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import collection.*
from std import format.*

from std import core.*


public func cryptKey_test00(kv:MMKV): Bool {

    var cryptKey_kvStr: String = kv.cryptKey()
    var s0 = String("")
    if (cryptKey_kvStr != s0) {
        return false
    }
    return true
}

public func cryptKey_test01(kv:MMKV): Bool {

    var cryptKey_kvStr: String = kv.cryptKey()
    var s0 = String("cryptKeyXXXX")
    if (cryptKey_kvStr != s0) {
        return false
    }
    return true
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdircryptKey")

    var kv0: MMKV = MMKV.mmkvWithID("testcryptKey0")
    if (cryptKey_test00(kv0) != true) {
        return -1
    }
    var kv1: MMKV = MMKV.mmkvWithID("testcryptKey1", 1, "cryptKeyXXXX")
    if (cryptKey_test01(kv1) != true) {
        return -1
    }
    return ret
}