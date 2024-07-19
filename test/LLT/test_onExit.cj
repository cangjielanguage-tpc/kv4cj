// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.fs.*

@TestCase
func test_onExit01(kv: MMKV): Unit {
    for (i in 0..100) {
        var key = "key-" + i.toString()
        var value = "string-" + i.toString()
        var ret = kv.set(key, value)
        @Assert(ret, true)
    }

    MMKV.onExit()
}

main() {
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_onExit")
    test_onExit01(kv)
}
