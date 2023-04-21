// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*

func test_removeValuesForKeys01(kv: MMKV): Int64 {
    for (i in 0..100) {
        var key = "key-" + i.toString()
        var value = "string-" + i.toString()
        var ret = kv.set(key, value)
        if (ret == false) {
            return -1
        }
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
        if (out == value) {
            return -1
        }
    }

    for (i in 10..100) {
        var key = "key-" + i.toString()
        var value = "string-" + i.toString()
        out = kv.getString(key)
        if (out != value) {
            return -1
        }
    }

    return 0
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_removeValuesForKeys")
    ret = test_removeValuesForKeys01(kv)
    if (ret == -1) {
        return ret
    }

    return ret
}
