// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import std.format.*

import std.core.*

@TestCase
public func cryptKey_test00(kv:MMKV): Unit {

    var cryptKey_kvStr: String = kv.cryptKey()
    var s0 = ""
    @Assert(cryptKey_kvStr, s0)
}
@TestCase
public func cryptKey_test01(kv:MMKV): Unit {

    var cryptKey_kvStr: String = kv.cryptKey()
    var s0 = "cryptKeyXXXX"
    @Assert(cryptKey_kvStr, s0)
}

main() {
    MMKV.initializeMMKV("rootdircryptKey")

    var kv0: MMKV = MMKV.mmkvWithID("testcryptKey0")
    cryptKey_test00(kv0)
    var kv1: MMKV = MMKV.mmkvWithID("testcryptKey1", 1, "cryptKeyXXXX")
    cryptKey_test01(kv1)
}