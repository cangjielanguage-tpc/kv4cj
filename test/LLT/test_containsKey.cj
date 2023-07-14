// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*
from std import collection.*
from std import format.*

from std import core.*
@TestCase
public func containsKey_test00(kv:MMKV): Unit {
    kv.set("set0", "hello cangjie containsKey_00")
    
    var ckey0:Bool = kv.containsKey("set0")

    var ckey1:Bool = kv.containsKey("set1")
    var temp: Bool = true
    if (ckey1 || !ckey0) {
        temp = false
    }
    @Assert(temp, true)
}

@TestCase
public func containsKey_test01(kv:MMKV): Unit {
    kv.set("set2", Float64(6437347329.943287))
    
    
    var ckey0:Bool = kv.containsKey("set2")

    var ckey1:Bool = kv.containsKey("set0")
    var ckey2:Bool = kv.containsKey("set3")
    var temp: Bool = true
    if (!ckey1 || !ckey0 || ckey2) {
        temp = false
    }
    @Assert(temp, true)
}

main() {
    MMKV.initializeMMKV("rootdircontainsKey")
    var kv: MMKV = MMKV.mmkvWithID("testcontainsKey")
    containsKey_test00(kv)
    containsKey_test01(kv)
}