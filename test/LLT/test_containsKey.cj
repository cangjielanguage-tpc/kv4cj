// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import collection.*
from std import format.*

from std import core.*

public func containsKey_test00(kv:MMKV): Bool {
    kv.set("set0", "hello cangjie containsKey_00")
    
    var ckey0:Bool = kv.containsKey("set0")

    var ckey1:Bool = kv.containsKey("set1")
    if (ckey1 || !ckey0) {
        return false
    }
    return true
}


public func containsKey_test01(kv:MMKV): Bool {
    kv.set("set2", Float64(6437347329.943287))
    
    
    var ckey0:Bool = kv.containsKey("set2")

    var ckey1:Bool = kv.containsKey("set0")
    var ckey2:Bool = kv.containsKey("set3")
    if (!ckey1 || !ckey0 || ckey2) {
        return false
    }
    return true
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdircontainsKey")
    var kv: MMKV = MMKV.mmkvWithID("testcontainsKey")
    if (containsKey_test00(kv) != true) {
        return -1
    }
    if (containsKey_test01(kv) != true) {
        return -1
    }
    return ret
}