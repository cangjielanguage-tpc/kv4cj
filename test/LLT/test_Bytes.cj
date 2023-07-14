// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*

main(): Int64 {
    var ret  = 0
    var testBytes = TestBytes()
    testBytes.testBytes1()
    testBytes.testBytes2()
    testBytes.testBytes3()
    testBytes.testBytes4()
    return ret
}

@Test
public class TestBytes{
    @TestCase
    public func testBytes1(): Unit {
        MMKV.initializeMMKV("rootdir")
        var kv: MMKV = MMKV.mmkvWithID("test")
        var arr: Array<UInt8> = [11, 22, 33, 44, 55, 66, 77, 88, 99]
        var ret = kv.set("arr1", arr)
        var temp: Bool = true
        if (ret == false) {
            temp = false
        }
        @Assert(temp,true)
        var value: Array<UInt8> = kv.getBytes("arr1")
        if (value != arr) {
            temp = false
        }
        @Assert(temp,true)
    }

    @TestCase
    public func testBytes2(): Unit {
        MMKV.initializeMMKV("rootdir")
        var kv: MMKV = MMKV.mmkvWithID("test")
        var arr: Array<UInt8> = Array<UInt8>()
        var ret = kv.set("arr2", arr)
        var temp: Bool = true
        if (ret == false) {
            temp = false
        }
        @Assert(temp,true)
        var value = kv.getBytes("arr2")
        if (value != arr) {
            temp = false
        }
        @Assert(temp,true)
    }

    @TestCase
    public func testBytes3(): Unit {
        MMKV.initializeMMKV("rootdir")
        var kv: MMKV = MMKV.mmkvWithID("test")
        var arr: Array<UInt8> = [11, 22, 33, 44, 55, 66, 77, 88, 99]
        var ret = kv.set("", arr)
        var temp: Bool = true
        if (ret != false) {
            temp = false
        }
        @Assert(temp,true)
        var value = kv.getBytes("")
        if (value == arr) {
            temp = false
        }
        @Assert(temp,true)
    }

    @TestCase
    public func testBytes4(): Unit {
        MMKV.initializeMMKV("rootdir")
        var kv: MMKV = MMKV.mmkvWithID("test")
        var arr: Array<UInt8> = Array<UInt8>()
        var ret = kv.set("", arr)
        var temp: Bool = true
        if (ret != false) {
            temp = false
        }
        @Assert(temp,true)
        var value = kv.getBytes("")
        if (!value.isEmpty()) {
            temp = false
        }
        @Assert(temp,true)
    }
}