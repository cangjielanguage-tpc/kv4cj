// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.fs.*

@TestCase
func test_close01(): Unit {
    var kv: MMKV = MMKV.mmkvWithID("test_close")
    var ret = kv.set("NonEmptyKey", "Hello, world!")
    @Assert(ret, true)

    kv.close()

}

main() {
    MMKV.initializeMMKV("rootdir")
    test_close01()
}
