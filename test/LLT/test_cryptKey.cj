// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*
from std import collection.*
from std import format.*

from std import core.*

@TestCase
public func cryptKey_test00(kv:MMKV): Unit {

    var cryptKey_kvStr: String = kv.cryptKey()
    var s0 = String("")
    @Assert(cryptKey_kvStr, s0)
}
@TestCase
public func cryptKey_test01(kv:MMKV): Unit {

    var cryptKey_kvStr: String = kv.cryptKey()
    var s0 = String("cryptKeyXXXX")
    @Assert(cryptKey_kvStr, s0)
}

main() {
    MMKV.initializeMMKV("rootdircryptKey")

    var kv0: MMKV = MMKV.mmkvWithID("testcryptKey0")
    cryptKey_test00(kv0)
    var kv1: MMKV = MMKV.mmkvWithID("testcryptKey1", 1, "cryptKeyXXXX")
    cryptKey_test01(kv1)
}