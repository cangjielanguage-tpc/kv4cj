// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*

from std import unittest.*
from std import unittest.testmacro.*


@TestCase
func test_clearAll01(kv: MMKV): Unit {
    let key: String = "key"
    let value: String = "test_clearAll"

    for (i in 0..10) {
        var key = "key-" + i.toString()
        var value = "string-" + i.toString()
        var ret = kv.set(key, value)
        @Assert(ret, true)
        
    }

    var out: String
    for (i in 0..10) {
        var key = "key-" + i.toString()
        var value: String = "string-" + i.toString()
        out = kv.getString(key)
        @Assert(out, value)
        
    }

    kv.clearAll()

    for (i in 0..10) {
        var key = "key-" + i.toString()
        var value = "string-" + i.toString()
        out = kv.getString(key)
        var temp: Bool = true
        if (out == value) {
            temp = false
        }
        @Assert(temp, true)
    }

}

main() {
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_clearAll")
    test_clearAll01(kv)
   
}
