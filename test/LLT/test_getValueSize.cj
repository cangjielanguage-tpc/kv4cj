// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import collection.*
from std import format.*

from std import core.*

public func getValueSize_test00(kv:MMKV): Bool {
    kv.set("set0", "hello cangjie getValueSize_00")
    
    var length:UInt64 = kv.getValueSize("set0", true)

    var length1:UInt64 = kv.getValueSize("set0", false)
    if (length != 29 && length1 != 30) {
        return false
    }
    return true
}


public func getValueSize_test01(kv:MMKV): Bool {
    kv.set("set1", Float64(6437347329.943287))
    
    
    var length:UInt64 = kv.getValueSize("set1", true)

    var length1:UInt64 = kv.getValueSize("set1", false)
    if (length != 8 && length1 != 8) {
        return false
    }
    return true
}

public func getValueSize_test02(kv:MMKV): Bool {
    kv.set("set2", UInt64(1122334455667788))
    
    
    var length:UInt64 = kv.getValueSize("set2", true)
    
    var length1:UInt64 = kv.getValueSize("set2", false)
    if (length != 8 && length1 != 8) {
        return false
    }
    return true
}

public func getValueSize_test03(kv:MMKV): Bool {
    var set: HashSet<String> = HashSet<String>()
    set.put("C1")
    set.put("a1")
    set.put("n1")
    set.put("g")
    set.put("J")
    set.put("i1")
    set.put("e")
    set.put("123e")
    var ret = kv.set("set3", set)
    
    
    var length:UInt64 = kv.getValueSize("set3", true)
    
    var length1:UInt64 = kv.getValueSize("set3", false)

    if (length != 23 && length1 != 24) {
        return false
    }
    return true
}
main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test")
    if (getValueSize_test00(kv) != true) {
        return -1
    }
    if (getValueSize_test01(kv) != true) {
        return -1
    }
    if (getValueSize_test02(kv) != true) {
        return -1
    }
    if (getValueSize_test03(kv) != true) {
        return -1
    }
    return ret
}