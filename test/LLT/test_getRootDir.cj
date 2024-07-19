// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*

let Dir = "rootdir"

@TestCase
func test_getRootDir01(kv: MMKV): Unit {
    @Assert(MMKV.getRootDir(),  Dir)
}

main() {
    MMKV.initializeMMKV(Dir)
    var kv: MMKV = MMKV.mmkvWithID("test_getRootDir")
    test_getRootDir01(kv)
}
