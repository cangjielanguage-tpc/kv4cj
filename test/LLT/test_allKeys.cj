// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import collection.*
from std import format.*

from std import core.*


public func allKeys_test00(kv:MMKV): Bool {
    kv.set("set0", Float64(6437347329.943287))
    kv.set("set1", "hello cangjie allKeys_00")
    kv.set("set2", Int32(-444))
    kv.set("set3", UInt64(8989898))
    var set: HashSet<String> = HashSet<String>()
    set.put("set0")
    set.put("set1")
    set.put("set2")
    set.put("set3")
    var allKeys_kv: HashSet<String> = kv.allKeys()
    
    if (allKeys_kv != set) {
        return false
    }
    return true
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdirallKeys")
    var kv: MMKV = MMKV.mmkvWithID("testallKeys")
    if (allKeys_test00(kv) != true) {
        return -1
    }
    
    return ret
}