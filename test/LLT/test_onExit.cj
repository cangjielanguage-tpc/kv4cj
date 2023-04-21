// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import fs.*

func test_onExit01(kv: MMKV): Int64 {
    for (i in 0..100) {
        var key = "key-" + i.toString()
        var value = "string-" + i.toString()
        var ret = kv.set(key, value)
        if (ret == false) {
            return -1
        }
    }

    MMKV.onExit()

    return 0
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_onExit")
    ret = test_onExit01(kv)
    if (ret == -1) {
        return ret
    }

    return ret
}
