// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import collection.*
from std import format.*

from std import core.*


public func actualSize_test00(kv:MMKV): Bool {
    kv.set("set0", "hello")
    
    var actualSizekv: UInt64 = kv.actualSize()
    if (actualSizekv <= 0) {
        return false
    }
    return true
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdiractualSize")
    var kv: MMKV = MMKV.mmkvWithID("testactualSize")
    if (actualSize_test00(kv) != true) {
        return -1
    }
    
    return ret
}