// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import std.format.*
import std.core.*

@Test
public class ActualSize_test {
    @TestCase
    public func actualSize_test00(): Unit {
        MMKV.initializeMMKV("rootdiractualSize")
        var kv: MMKV = MMKV.mmkvWithID("testactualSize")
        kv.set("set0", "hello")
        var temp: Bool = true
        var actualSizekv: UInt64 = kv.actualSize()
        if (actualSizekv <= 0) {
            temp = false
        }
        @Assert(temp,true)
    }
}