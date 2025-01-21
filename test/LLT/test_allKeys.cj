// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*

import std.core.*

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
        set.add("set0")
        set.add("set1")
        set.add("set2")
        set.add("set3")
        var allKeys_kv: HashSet<String> = kv.allKeys()
        var temp: Bool = true
        if (allKeys_kv != set) {
            temp = false
        }
        @Assert(temp,true)
    }
}