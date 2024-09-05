// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class ClearMemoryCacheTest {
    @TestCase
    func test_clearMemoryCache01(): Unit {
        MMKV.initializeMMKV("rootdir")
        let kv: MMKV = MMKV.mmkvWithID("test_clearMemoryCache")
        for (i in 0..100) {
            var key = "key-" + i.toString()
            var value = "string-" + i.toString()
            var ret = kv.set(key, value)
            @Assert(ret, true)
        }

        kv.clearMemoryCache()
        MMKV.isFileValid("test_clearMemoryCache")
    }
}
