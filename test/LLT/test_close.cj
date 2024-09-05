// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.fs.*

@Test
public class CloseTest {
    @TestCase
    func test_close01(): Unit {
         MMKV.initializeMMKV("rootdir")
        var kv: MMKV = MMKV.mmkvWithID("test_close")
        var ret = kv.set("NonEmptyKey", "Hello, world!")
        @Assert(ret, true)

        kv.close()
    }
}
