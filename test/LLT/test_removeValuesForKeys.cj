// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*

@TestCase
func test_removeValuesForKeys01(kv: MMKV): Unit {
    for (i in 0..100) {
        var key = "key-" + i.toString()
        var value = "string-" + i.toString()
        var ret = kv.set(key, value)

        @Assert(ret, true)
    }

    var keys = Array<String>(10, item: "")
    for (i in 0..10) {
        var key = "key-" + i.toString()
        keys[i] = key
    }

    kv.removeValuesForKeys(keys)

    var out: String = kv.getString("key")
    for (i in 0..10) {
        var key = "key-" + i.toString()
        var value = "string-" + i.toString()
        out = kv.getString(key)
        @Assert(out == value, false)
        
    }

    for (i in 10..10) {
        var key = "key-" + i.toString()
        var value = "string-" + i.toString()
        out = kv.getString(key)
        @Assert(out == value, true)
    }
}

main() {
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_removeValuesForKeys")
    test_removeValuesForKeys01(kv)
}
