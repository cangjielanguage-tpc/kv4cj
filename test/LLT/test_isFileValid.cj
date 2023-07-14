// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*

@TestCase
func test_isFileValid01(kv: MMKV): Unit {
    for (i in 0..100) {
        var key = "key-" + i.toString()
        var value = "string-" + i.toString()
        var ret = kv.set(key, value)
        @Assert(ret, true)
       
    }
    var temp: Bool = true
    if (!MMKV.isFileValid("test_isFileValid")) {
        temp = false
    }
    @Assert(temp, true)
    kv.clearMemoryCache()
    MMKV.isFileValid("test_isFileValid")

}

main() {
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_isFileValid")
    test_isFileValid01(kv)
}
