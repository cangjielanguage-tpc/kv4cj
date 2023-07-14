// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*
from std import time.*
from std import sync.*

@TestCase
func test_thread01(): Unit {
    var kv: MMKV = MMKV.mmkvWithID("test_thread01", MMKV_MULTI_PROCESS)
    kv.lock()
    kv.set("threadFunction1", "threadFunction1")
    var s = kv.getString("threadFunction1")
    println(s)
    sleep(2 * Duration.second)
    kv.unlock()

    @Assert(true, true)
}

main() {
    MMKV.initializeMMKV("rootdir", MMKVLogNone)
    test_thread01()
}
