// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*
from std import collection.*
from std import format.*

from std import core.*

@TestCase
public func getValueSize_test00(kv:MMKV): Unit {
    kv.set("set0", "hello cangjie getValueSize_00")
    
    var length:UInt64 = kv.getValueSize("set0", true)

    var length1:UInt64 = kv.getValueSize("set0", false)
    var temp: Bool = true
    if (length != 29 && length1 != 30) {
        temp = false
    }
    @Assert(temp, true)
}


@TestCase
public func getValueSize_test01(kv:MMKV): Unit {
    kv.set("set1", Float64(6437347329.943287))
    
    
    var length:UInt64 = kv.getValueSize("set1", true)

    var length1:UInt64 = kv.getValueSize("set1", false)
    var temp: Bool = true
    if (length != 8 && length1 != 8) {
        temp = false
    }
   @Assert(temp, true)
}

@TestCase
public func getValueSize_test02(kv:MMKV): Unit {
    kv.set("set2", UInt64(1122334455667788))
    
    
    var length:UInt64 = kv.getValueSize("set2", true)
    
    var length1:UInt64 = kv.getValueSize("set2", false)
    var temp: Bool = true
    if (length != 8 && length1 != 8) {
        temp = false
    }
    @Assert(temp, true)
}

@TestCase
public func getValueSize_test03(kv:MMKV): Unit {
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
    
    
    var length:UInt64 = kv.getValueSize("set3", true)
    
    var length1:UInt64 = kv.getValueSize("set3", false)
    var temp: Bool = true
    if (length != 23 && length1 != 24) {
        temp = false
    }
    @Assert(temp, true)
}
main() {
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test")
    getValueSize_test00(kv)
    getValueSize_test01(kv)
    getValueSize_test02(kv)
    getValueSize_test03(kv)
}