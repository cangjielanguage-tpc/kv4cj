// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import collection.*
from std import format.*

from std import core.*


public func mmapID_test00(kv:MMKV): Bool {
    
    var mmapID_kvStr: String = kv.mmapID()
    var s0 = String("testmmapID")
    println(mmapID_kvStr)
    if (mmapID_kvStr != s0) {
        return false
    }
    return true
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdirmmapID")
    var kv: MMKV = MMKV.mmkvWithID("testmmapID")
    if (mmapID_test00(kv) != true) {
        return -1
    }
    
    return ret
}