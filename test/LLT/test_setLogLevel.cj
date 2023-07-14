// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*
from std import fs.*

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
