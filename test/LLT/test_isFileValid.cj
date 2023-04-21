// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*

func test_isFileValid01(kv: MMKV): Int64 {
    for (i in 0..100) {
        var key = "key-" + i.toString()
        var value = "string-" + i.toString()
        var ret = kv.set(key, value)
        if (ret == false) {
            return -1
        }
    }

    if (!MMKV.isFileValid("test_isFileValid")) {
        return -1
    }

    kv.clearMemoryCache()
    MMKV.isFileValid("test_isFileValid")

    return 0
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_isFileValid")
    ret = test_isFileValid01(kv)
    if (ret == -1) {
        return ret
    }

    return ret
}
