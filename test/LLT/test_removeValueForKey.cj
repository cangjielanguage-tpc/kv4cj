// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*

@TestCase
func test_removeValueForKey1(kv: MMKV): Unit {
    let key: String = "key"
    let value: String = "test_removeValueForKey1"

    var ret = kv.set(key, value)
    @Assert(ret, true)
    
    kv.removeValueForKey(key)
    var out = kv.getString("key")
    @Assert(out == value, false)
}

@TestCase
func test_removeValueForKey2(kv: MMKV): Unit {
    let key: String = "key"
    let value: String = "test_removeValueForKey2"

    var ret = kv.set(key, value)
    @Assert(ret, true)

    kv.removeValueForKey("")

    var out = kv.getString("key")
    @Assert(out == value, true)
}

main() {
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_removeValueForKey")
    test_removeValueForKey1(kv)
    test_removeValueForKey2(kv)
}
