// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import collection.*
from std import format.*

from std import core.*


public func totalSize_test00(kv:MMKV): Bool {
    kv.set("set0", Float64(6437347329.943287))
    kv.set("set1", "hello cangjie totalSize_00")
    kv.set("set2", Int32(-444))
    kv.set("set3", UInt64(8989898))
    var set: HashSet<String> = HashSet<String>()
    set.put("C")
    set.put("a")
    set.put("n")
    set.put("g")
    set.put("J")
    set.put("i")
    set.put("e")
    var ret = kv.set("set4", set)
    var totalSize_kv: UInt64 = kv.totalSize()
    if (totalSize_kv != 4096) {
        return false
    }
    return true
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdirtotalSize")
    var kv: MMKV = MMKV.mmkvWithID("testtotalSize")
    if (totalSize_test00(kv) != true) {
        return -1
    }
    
    return ret
}