// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import fs.*

func test_close01(): Int64 {
    var kv: MMKV = MMKV.mmkvWithID("test_close")
    var ret = kv.set("NonEmptyKey", "Hello, world!")
    if (ret == false) {
        return -1
    }

    kv.close()

    return 0
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdir")
    ret = test_close01()
    if (ret == -1) {
        return ret
    }

    return ret
}
