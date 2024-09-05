// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class IsFileVilidTest {
    @TestCase
    func test_isFileValid01(): Unit {
        MMKV.initializeMMKV("rootdir")
        var kv: MMKV = MMKV.mmkvWithID("test_isFileValid")
        for (i in 0..100) {
            var key = "key-" + i.toString()
            var value = "string-" + i.toString()
            var ret = kv.set(key, value)
            @Assert(ret, true)
        }
        var temp: Bool = true
        if (!MMKV.isFileValid("test_isFileValid")) {
            temp = false
        }
        @Assert(temp, true)
    }
}
