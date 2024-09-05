// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*

@Test
public class StringSetTest {
    @BeforeAll
    func setup() {
        MMKV.initializeMMKV("rootdir")
    }
    @TestCase[kv in [ MMKV.mmkvWithID("test") ]]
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

    @TestCase[kv in [ MMKV.mmkvWithID("test") ]]
    func testStringSet2(kv: MMKV): Unit {
        var set: HashSet<String> = HashSet<String>()
        var ret = kv.set("set2", set)
        @Assert(ret,true)

        var value = kv.getStringSet("set2")
        @Assert(value,set)
    }

    @TestCase[kv in [ MMKV.mmkvWithID("test") ]]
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

    @TestCase[kv in [ MMKV.mmkvWithID("test") ]]
    func testStringSet4(kv: MMKV): Unit {
        var set: HashSet<String> = HashSet<String>()
        var ret = kv.set("", set)

        @Assert(ret,false)

        var value = kv.getStringSet("")
        @Assert(value == set, true)
    }
}
