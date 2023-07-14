// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*

@TestCase
public func set_get_test(kv:MMKV): Unit {
    kv.set("set0", false)
    @Assert(kv.getBool("set0"), false)

    kv.set("set1", Int32(-444))
    @Assert(kv.getInt32("set1"), Int32(-444))
    
    kv.set("set2", UInt32(555))
    var vvv = kv.getBool("set2")
    println(vvv)
    @Assert(kv.getUInt32("set2"), UInt32(555))

    kv.set("set3", Int64(-666))
    @Assert(kv.getInt64("set3"), Int64(-666))

    kv.set("set4", UInt64(777))
    @Assert(kv.getUInt64("set4"), UInt64(777))

    kv.set("set5", Float32(0.888))
    @Assert(kv.getFloat32("set5"),  Float32(0.888))

    kv.set("set6", Float64(0.999))
    @Assert(kv.getFloat64("set6"), Float64(0.999))
    
    kv.set("set7", "hello cangjie")
    var string_get0: String = kv.getString("set7")
    var s2 = String("hello cangjie")
    @Assert(string_get0.equals(s2), true)

    var string_get1: String = kv.getString("set8", "mmkv default string")
    var s3 = String("mmkv default string")
    @Assert(string_get1.equals(s3), true)
}
@TestCase
public func test_MMKVException01(): Unit {
    try{
            MMKVException()
            MMKV.mmkvWithID("mmapID")
        } catch (e:MMKVException){
            println(e.message)
        }
}
main() {
    test_MMKVException01()
    MMKV.initializeMMKV("rootdir")
    var kv0: MMKV = MMKV.mmkvWithID("mmapID")
    set_get_test(kv0)

    var kv1: MMKV = MMKV.mmkvWithID("mmapID", 1)
    set_get_test(kv1)
    
    var kv2: MMKV = MMKV.mmkvWithID("mmapID", 1, "cryptKey")
    set_get_test(kv2)
    
    var kv3: MMKV = MMKV.mmkvWithID("mmapID", 1, "cryptKey", "rootdir")
    set_get_test(kv3)

    var kv4: MMKV = MMKV.mmkvWithID("mmapID", "rootdir")
    set_get_test(kv4)
}