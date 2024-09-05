// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import std.format.*
import std.core.*

@Test
public class ContainsKeyTest {
    @BeforeAll
    func setup() {
        MMKV.initializeMMKV("rootdircontainsKey")
    }

    @TestCase
    public func containsKey_test00(): Unit {
        var kv: MMKV = MMKV.mmkvWithID("testcontainsKey")
        kv.set("set0", "hello cangjie containsKey_00")

        var ckey0: Bool = kv.containsKey("set0")

        var ckey1: Bool = kv.containsKey("set1")
        var temp: Bool = true
        if (ckey1 || !ckey0) {
            temp = false
        }
        @Assert(temp, true)
    }

    @TestCase
    public func containsKey_test01(): Unit {
        var kv: MMKV = MMKV.mmkvWithID("testcontainsKey")
        kv.set("set2", Float64(6437347329.943287))

        var ckey0: Bool = kv.containsKey("set2")

        var ckey1: Bool = kv.containsKey("set0")
        var ckey2: Bool = kv.containsKey("set3")
        var temp: Bool = true
        if (!ckey1 || !ckey0 || ckey2) {
            temp = false
        }
        @Assert(temp, true)
    }
}
