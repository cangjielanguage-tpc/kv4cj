// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*

func test_clearAll01(kv: MMKV): Int64 {
    let key: String = "key"
    let value: String = "test_clearAll"

    for (i in 0..10) {
        var key = "key-" + i.toString()
        var value = "string-" + i.toString()
        var ret = kv.set(key, value)
        if (ret == false) {
            return -1
        }
    }

    var out: String
    for (i in 0..10) {
        var key = "key-" + i.toString()
        var value: String = "string-" + i.toString()
        out = kv.getString(key)
        if (out != value) {
            return -1
        }
    }

    kv.clearAll()

    for (i in 0..10) {
        var key = "key-" + i.toString()
        var value = "string-" + i.toString()
        out = kv.getString(key)
        if (out == value) {
            return -1
        }
    }

    return 0
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_clearAll")
    ret = test_clearAll01(kv)
    if (ret == -1) {
        return ret
    }

    return ret
}
