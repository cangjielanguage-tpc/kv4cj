// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*
from std import collection.*
from std import format.*

from std import core.*



main(): Int64 {
    var ret = 0
    var allKeys_test = AllKeys_test()
    allKeys_test.allKeys_test00()
    return ret
}

@Test
public class AllKeys_test{
    @TestCase
    public func allKeys_test00(): Unit {
        MMKV.initializeMMKV("rootdirallKeys")
        var kv: MMKV = MMKV.mmkvWithID("testallKeys")
        kv.set("set0", Float64(6437347329.943287))
        kv.set("set1", "hello cangjie allKeys_00")
        kv.set("set2", Int32(-444))
        kv.set("set3", UInt64(8989898))
        var set: HashSet<String> = HashSet<String>()
        set.put("set0")
        set.put("set1")
        set.put("set2")
        set.put("set3")
        var allKeys_kv: HashSet<String> = kv.allKeys()
        var temp: Bool = true
        if (allKeys_kv != set) {
            temp = false
        }
        @Assert(temp,true)
    }
}