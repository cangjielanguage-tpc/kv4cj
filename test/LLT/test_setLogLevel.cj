// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.fs.*

@TestCase
func test_setLogLevel01(): Unit {
    var kv: MMKV = MMKV.mmkvWithID("test_setLogLevel01")
    var ret = kv.set("NonEmptyKey", "Hello, world!")
    @Assert(ret, true)
    
    kv.close()
}

main() {
    MMKV.initializeMMKV("rootdir")
    MMKV.setLogLevel(MMKVLogNone)
    test_setLogLevel01()
}
