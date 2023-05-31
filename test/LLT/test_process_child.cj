// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mmkv4cj import mmkv.*

func test_thread01(): Int64 {
    var kv: MMKV = MMKV.mmkvWithID("test_thread01", MMKV_MULTI_PROCESS)
    kv.lock()
    kv.set("threadFunction1", "threadFunction1")
    var s = kv.getString("threadFunction1")
    println(s)
    sleep(2 * 1000 * 1000 * 1000)
    kv.unlock()

    return 0
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdir", MMKVLogNone)
    ret = test_thread01()
    if (ret == -1) {
        return ret
    }

    return ret
}
