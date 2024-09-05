// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import std.format.*
import std.core.*

@Test
public class WriteValueToBufferTest {
    @BeforeAll
    func setup() {
        MMKV.initializeMMKV("rootdir")
    }

    @TestCase[kv in [ MMKV.mmkvWithID("test") ]]
    public func writeValueToBuffer_test00(kv: MMKV): Unit {
        kv.set("set0", "hello cangjie writeValueToBuffer_00")
        var nbuff = kv.creatBuffer(200)

        var size = kv.writeValueToBuffer("set0", nbuff)
        unsafe { CPointer<UInt8>(nbuff.pointer).write(Int64(size), 0) }
        var str: String = CString(CPointer<UInt8>(nbuff.pointer)).toString()
        var str_input = "hello cangjie writeValueToBuffer_00"
        kv.destoryBuffer(nbuff)

        let strBool = (str != str_input) && (size != 35)
        @Assert(strBool,false)
    }

    @TestCase[kv in [ MMKV.mmkvWithID("test") ]]
    public func writeValueToBuffer_test01(kv: MMKV): Unit {
        kv.set("set1", Float64(6437347329.943287))
        var nbuff = kv.creatBuffer(50)

        var size = kv.writeValueToBuffer("set1", nbuff)
        var i0 = kv.getFloat64("set1")
        let p2: Float64 = unsafe { CPointer<Float64>(nbuff.pointer).read() }
        kv.destoryBuffer(nbuff)

        let strBool = (p2 != i0 && size != 8)
        @Assert(strBool,false)
    }
}
