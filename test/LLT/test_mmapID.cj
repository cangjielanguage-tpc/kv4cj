// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import std.format.*
import std.core.*

@Test
public class MmapIDTest {
    @TestCase
    public func mmapID_test00(): Unit {
        MMKV.initializeMMKV("rootdirmmapID")
        var kv: MMKV = MMKV.mmkvWithID("testmmapID")
        var mmapID_kvStr: String = kv.mmapID()
        var s0 = "testmmapID"
        println(mmapID_kvStr)
        @Assert(mmapID_kvStr, s0)
    }
}
