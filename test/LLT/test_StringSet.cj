// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*
from std import collection.*

@TestCase
func testStringSet1(kv: MMKV): Unit {
    var set: HashSet<String> = HashSet<String>()
    set.put("C")
    set.put("a")
    set.put("n")
    set.put("g")
    set.put("J")
    set.put("i")
    set.put("e")
    var ret = kv.set("set1", set)

    @Assert(ret,true)
    var value = kv.getStringSet("set1")
    @Assert(value,set)

}

@TestCase
func testStringSet2(kv: MMKV): Unit {
    var set: HashSet<String> = HashSet<String>()
    var ret = kv.set("set2", set)
    @Assert(ret,true)

    var value = kv.getStringSet("set2")
    @Assert(value,set)

}

@TestCase
func testStringSet3(kv: MMKV): Unit {
    var set: HashSet<String> = HashSet<String>()
    set.put("C")
    set.put("a")
    set.put("n")
    set.put("g")
    set.put("J")
    set.put("i")
    set.put("e")
    var ret = kv.set("", set)
    @Assert(ret,false)

    var value = kv.getStringSet("")
    @Assert(value == set, false)
}

@TestCase
func testStringSet4(kv: MMKV): Unit {
    var set: HashSet<String> = HashSet<String>()
    var ret = kv.set("", set)
        
    @Assert(ret,false)
    
    var value = kv.getStringSet("")
    @Assert(value == set, true)

}

main() {
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test")
    testStringSet1(kv)
    
    testStringSet2(kv)
   
    testStringSet3(kv)
    
    testStringSet4(kv)
}
