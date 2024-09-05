// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.fs.*

@Test
public class ExitTest {
    @TestCase
    func test_onExit01(): Unit {
        MMKV.initializeMMKV("rootdir")
        var kv: MMKV = MMKV.mmkvWithID("test_onExit")
        for (i in 0..100) {
            var key = "key-" + i.toString()
            var value = "string-" + i.toString()
            var ret = kv.set(key, value)
            @Assert(ret, true)
        }

        MMKV.onExit()
    }
}
