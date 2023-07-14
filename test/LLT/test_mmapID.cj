// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*
from std import collection.*
from std import format.*

from std import core.*

@TestCase
public func mmapID_test00(kv:MMKV): Unit {
    
    var mmapID_kvStr: String = kv.mmapID()
    var s0 = String("testmmapID")
    println(mmapID_kvStr)
    @Assert(mmapID_kvStr, s0)
}

main() {
    MMKV.initializeMMKV("rootdirmmapID")
    var kv: MMKV = MMKV.mmkvWithID("testmmapID")
    mmapID_test00(kv)
    
}