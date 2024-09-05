// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import std.format.*
import std.core.*

@Test
public class CryptKeyTest {
    @BeforeAll
    func setup() {
        MMKV.initializeMMKV("rootdircryptKey")
    }
    @TestCase
    public func cryptKey_test00(): Unit {
        var kv: MMKV = MMKV.mmkvWithID("testcryptKey0")
        var cryptKey_kvStr: String = kv.cryptKey()
        var s0 = ""
        @Assert(cryptKey_kvStr, s0)
    }

    @TestCase
    public func cryptKey_test01(): Unit {
        var kv: MMKV = MMKV.mmkvWithID("testcryptKey1", 1, "cryptKeyXXXX")
        var cryptKey_kvStr: String = kv.cryptKey()
        var s0 = "cryptKeyXXXX"
        @Assert(cryptKey_kvStr, s0)
    }
}
