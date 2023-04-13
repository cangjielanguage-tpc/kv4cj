// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import collection.*
from std import format.*

public func set_get_test(kv:MMKV): Bool {
    kv.set("set0", false)
    if (kv.getBool("set0") != false) {
        return false
    }

    kv.set("set1", Int32(-444))
    if (kv.getInt32("set1") != Int32(-444)) {
        return false
    }
    kv.set("set2", UInt32(555))
    var vvv = kv.getBool("set2")
    println(vvv)
    if (kv.getUInt32("set2") != UInt32(555)) {
        return false
    }
    kv.set("set3", Int64(-666))
    if (kv.getInt64("set3") != Int64(-666)) {
        return false
    }
    kv.set("set4", UInt64(777))
    if (kv.getUInt64("set4") != UInt64(777)) {
        return false
    }
    kv.set("set5", Float32(0.888))
    if (kv.getFloat32("set5") != Float32(0.888)) {
        return false
    }
    kv.set("set6", Float64(0.999))
    if (kv.getFloat64("set6") != Float64(0.999)) {
        return false
    }
    kv.set("set7", "hello cangjie")
    var string_get0: String = kv.getString("set7")
    var s2 = String("hello cangjie")
    if (!string_get0.equals(s2)) {
        return false
    }
    
    var string_get1: String = kv.getString("set8", "mmkv default string")
    var s3 = String("mmkv default string")
    if (!string_get1.equals(s3)) {
        return false
    }
    
    return true
}
main() {
    var ret: Int32 = -1
    MMKV.initializeMMKV("rootdir")

    var kv0: MMKV = MMKV.mmkvWithID("mmapID")
    if (set_get_test(kv0)) {
        ret = 0
    }

    var kv1: MMKV = MMKV.mmkvWithID("mmapID", 1)
    if (set_get_test(kv1)) {
        ret = 0
    }
    
    var kv2: MMKV = MMKV.mmkvWithID("mmapID", 1, "cryptKey")
    if (set_get_test(kv2)) {
        ret = 0
    }
    
    var kv3: MMKV = MMKV.mmkvWithID("mmapID", 1, "cryptKey", "rootdir")
    if (set_get_test(kv3)) {
        ret = 0
    }
    
    var kv4: MMKV = MMKV.mmkvWithID("mmapID", "rootdir")
    if (set_get_test(kv4)) {
        ret = 0
    }
    return ret
}