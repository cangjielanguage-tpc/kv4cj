// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class SyncTest {
    @TestCase
    func test_close01(): Unit {
        MMKV.initializeMMKV("rootdir")
        var kv: MMKV = MMKV.mmkvWithID("test_sync")
        var ret = kv.set("NonEmptyKey", "Hello, world!")

        @Assert(ret,true)
        kv.sync()
        kv.async()
    }
}
