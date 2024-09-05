// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.fs.*

@Test
public class SetLogLevelTest {
    @TestCase
    func test_setLogLevel01(): Unit {
        MMKV.initializeMMKV("rootdir")
        MMKV.setLogLevel(MMKVLogNone)
        var kv: MMKV = MMKV.mmkvWithID("test_setLogLevel01")
        var ret = kv.set("NonEmptyKey", "Hello, world!")
        @Assert(ret, true)

        kv.close()
    }
}
