// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*

@TestCase
func test_close01(): Unit {
    var kv: MMKV = MMKV.mmkvWithID("test_sync")
    var ret = kv.set("NonEmptyKey", "Hello, world!")

    @Assert(ret,true)
    kv.sync()
    kv.async()

}

main() {
    MMKV.initializeMMKV("rootdir")
    test_close01()
}
