// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from kv4cj import mmkv.*
from std import collection.*
from std import format.*
from std import core.*

func test_removeValueForKey1(kv: MMKV): Int64 {
    let key: String = "key"
    let value: String = "test_removeValueForKey1"

    var ret = kv.set(key, value)
    if (ret == false) {
        return -1
    }

    kv.removeValueForKey(key)
    var out = kv.getString("key")
    if (out == value) {
        return -1
    }

    return 0
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_removeValueForKey")
    ret = test_removeValueForKey1(kv)
    if (ret == -1) {
        return ret
    }

    return ret
}