// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import std.format.*
import std.core.*

@Test
public class getValueSizeTest {
    @BeforeAll
    func setup() {
        MMKV.initializeMMKV("rootdir")
    }
    @TestCase[kv in [ MMKV.mmkvWithID("test") ]]
    public func getValueSize_test00(kv: MMKV): Unit {
        kv.set("set0", "hello cangjie getValueSize_00")

        var length: UInt64 = kv.getValueSize("set0", true)

        var length1: UInt64 = kv.getValueSize("set0", false)
        var temp: Bool = true
        if (length != 29 && length1 != 30) {
            temp = false
        }
        @Assert(temp, true)
    }

    @TestCase[kv in [ MMKV.mmkvWithID("test") ]]
    public func getValueSize_test01(kv: MMKV): Unit {
        kv.set("set1", Float64(6437347329.943287))

        var length: UInt64 = kv.getValueSize("set1", true)

        var length1: UInt64 = kv.getValueSize("set1", false)
        var temp: Bool = true
        if (length != 8 && length1 != 8) {
            temp = false
        }
        @Assert(temp, true)
    }

    @TestCase[kv in [ MMKV.mmkvWithID("test") ]]
    public func getValueSize_test02(kv: MMKV): Unit {
        kv.set("set2", UInt64(1122334455667788))

        var length: UInt64 = kv.getValueSize("set2", true)

        var length1: UInt64 = kv.getValueSize("set2", false)
        var temp: Bool = true
        if (length != 8 && length1 != 8) {
            temp = false
        }
        @Assert(temp, true)
    }

    @TestCase[kv in [ MMKV.mmkvWithID("test") ]]
    public func getValueSize_test03(kv: MMKV): Unit {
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

        var length: UInt64 = kv.getValueSize("set3", true)

        var length1: UInt64 = kv.getValueSize("set3", false)
        var temp: Bool = true
        if (length != 23 && length1 != 24) {
            temp = false
        }
        @Assert(temp, true)
    }
}
