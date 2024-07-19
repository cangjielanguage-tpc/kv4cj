// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import std.format.*

import std.core.*

@TestCase
public func mmapID_test00(kv:MMKV): Unit {

    var mmapID_kvStr: String = kv.mmapID()
    var s0 = "testmmapID"
    println(mmapID_kvStr)
    @Assert(mmapID_kvStr, s0)
}

main() {
    MMKV.initializeMMKV("rootdirmmapID")
    var kv: MMKV = MMKV.mmkvWithID("testmmapID")
    mmapID_test00(kv)

}