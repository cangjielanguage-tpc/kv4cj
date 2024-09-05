// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*

let Dir = "rootdir"

@Test
public class GetRootDirTest {
    @TestCase
    func test_getRootDir01(): Unit {
        MMKV.initializeMMKV(Dir)
        var kv: MMKV = MMKV.mmkvWithID("test_getRootDir")
        @Assert(MMKV.getRootDir(),  Dir)
    }
}
