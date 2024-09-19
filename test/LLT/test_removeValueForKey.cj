// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class RemoveValueForKeyTest {
    @BeforeAll
    func setup() {
        MMKV.initializeMMKV("rootdir")
    }
    @TestCase[kv in [ MMKV.mmkvWithID("test_removeValueForKey") ]]
    func test_removeValueForKey1(kv: MMKV): Unit {
        let key: String = "key"
        let value: String = "test_removeValueForKey1"

        var ret = kv.set(key, value)
        @Assert(ret, true)

        kv.removeValueForKey(key)
        var out = kv.getString("key")
        @Assert(out == value, false)
    }

    @TestCase[kv in [ MMKV.mmkvWithID("test_removeValueForKey") ]]
    func test_removeValueForKey2(kv: MMKV): Unit {
        let key: String = "key"
        let value: String = "test_removeValueForKey2"

        var ret = kv.set(key, value)
        @Assert(ret, true)

        kv.removeValueForKey("")

        var out = kv.getString("key")
        @Assert(out == value, true)
    }

    @TestCase[kv in [ MMKV.mmkvWithID("test_removeValuesForKeys") ]]
    func test_removeValuesForKeys01(kv: MMKV): Unit {
        for (i in 0..100) {
            var key = "key-" + i.toString()
            var value = "string-" + i.toString()
            var ret = kv.set(key, value)

            @Assert(ret, true)
        }

        var keys = Array<String>(10, repeat: "")
        for (i in 0..10) {
            var key = "key-" + i.toString()
            keys[i] = key
        }

        kv.removeValuesForKeys(keys)

        var out: String = kv.getString("key")
        for (i in 0..10) {
            var key = "key-" + i.toString()
            var value = "string-" + i.toString()
            out = kv.getString(key)
            @Assert(out == value, false)
        }

        for (i in 10..10) {
            var key = "key-" + i.toString()
            var value = "string-" + i.toString()
            out = kv.getString(key)
            @Assert(out == value, true)
        }
    }
}
