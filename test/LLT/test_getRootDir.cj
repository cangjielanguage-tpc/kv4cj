// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*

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
