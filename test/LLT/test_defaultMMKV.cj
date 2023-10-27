// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from kv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*

@TestCase
public func set_get_test(kv:MMKV): Unit {
    kv.set("set0", false)
    @Assert(kv.getBool("set0"), false)

    kv.set("set1", Int32(-444))
    @Assert(kv.getInt32("set1"), Int32(-444))

    kv.set("set2", UInt32(555))
    @Assert(kv.getUInt32("set2"), UInt32(555))

    kv.set("set3", Int64(-666))
    @Assert(kv.getInt64("set3"), Int64(-666))

    kv.set("set4", UInt64(777))
    @Assert(kv.getUInt64("set4"), UInt64(777))

    kv.set("set5", Float32(0.888))
    @Assert(kv.getFloat32("set5"), Float32(0.888))

    kv.set("set6", Float64(0.999))
    @Assert(kv.getFloat64("set6"), Float64(0.999))

    kv.set("set7", "hello cangjie")
    var string_get0: String = kv.getString("set7")
    var s2 = String("hello cangjie")
    @Assert(string_get0, s2)

    var string_get1: String = kv.getString("set8", defaultValue:"mmkv default string")
    var s3 = String("mmkv default string")
    @Assert(string_get1, s3)

}
main() {
    MMKV.initializeMMKV("rootdir")

    var kv0: MMKV = MMKV.defaultMMKV()
    set_get_test(kv0)

    var kv1: MMKV = MMKV.defaultMMKV(1)
    set_get_test(kv1)

    var kv2: MMKV = MMKV.defaultMMKV(1, "crypt00")
    set_get_test(kv2)
}