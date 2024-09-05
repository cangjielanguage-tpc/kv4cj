// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class ClearTest {
    @TestCase
    func test_clearAll01(): Unit {
        MMKV.initializeMMKV("rootdir")
        var kv: MMKV = MMKV.mmkvWithID("test_clearAll")
        let key: String = "key"
        let value: String = "test_clearAll"

        for (i in 0..10) {
            var key = "key-" + i.toString()
            var value = "string-" + i.toString()
            var ret = kv.set(key, value)
            @Assert(ret, true)
        }

        var out: String
        for (i in 0..10) {
            var key = "key-" + i.toString()
            var value: String = "string-" + i.toString()
            out = kv.getString(key)
            @Assert(out, value)
        }

        kv.clearAll()

        for (i in 0..10) {
            var key = "key-" + i.toString()
            var value = "string-" + i.toString()
            out = kv.getString(key)
            var temp: Bool = true
            if (out == value) {
                temp = false
            }
            @Assert(temp, true)
        }
    }
}
