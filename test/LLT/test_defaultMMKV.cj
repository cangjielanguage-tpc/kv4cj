// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class SetAndGetTest {
    @BeforeAll
    func setup() {
        MMKV.initializeMMKV("rootdir")
    }

    @TestCase[kv in [ MMKV.defaultMMKV(), MMKV.defaultMMKV(1), MMKV.defaultMMKV(1, "crypt00") ]]
    func set_get_test(kv: MMKV): Unit {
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
        var s2 = "hello cangjie"
        @Assert(string_get0, s2)

        var string_get1: String = kv.getString("set8", defaultValue: "mmkv default string")
        var s3 = "mmkv default string"
        @Assert(string_get1, s3)
    }
}
