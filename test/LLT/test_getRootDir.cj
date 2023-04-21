// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*

let Dir = "rootdir"

func test_getRootDir01(kv: MMKV): Int64 {
    if (MMKV.getRootDir() != Dir) {
        return -1
    }

    return 0
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV(Dir)
    var kv: MMKV = MMKV.mmkvWithID("test_getRootDir")
    ret = test_getRootDir01(kv)
    if (ret == -1) {
        return ret
    }

    return ret
}
