// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*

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

func test_removeValueForKey2(kv: MMKV): Int64 {
    let key: String = "key"
    let value: String = "test_removeValueForKey2"

    var ret = kv.set(key, value)
    if (ret == false) {
        return -1
    }

    kv.removeValueForKey("")

    var out = kv.getString("key")
    if (out != value) {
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

    ret = test_removeValueForKey2(kv)
    if (ret == -1) {
        return ret
    }

    return ret
}
