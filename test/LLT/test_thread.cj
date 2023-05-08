// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mmkv4cj import mmkv.*

func threadFunction1(): Unit {
    var kv: MMKV = MMKV.mmkvWithID("test_thread01", MMKV_MULTI_PROCESS)
    kv.lock()
    kv.set("threadFunction1", "threadFunction1")
    kv.getString("threadFunction1")
    kv.unlock()
}

func threadFunction2(): Unit {
    var kv: MMKV = MMKV.mmkvWithID("test_thread01", MMKV_MULTI_PROCESS)
    if (kv.tryLock()) {
        kv.set("threadFunction2", "threadFunction2")
        kv.getString("threadFunction2")
        kv.unlock()
    }
}

func test_thread01(): Int64 {
    var kv: MMKV = MMKV.mmkvWithID("test_thread01", MMKV_MULTI_PROCESS)

    spawn { =>
        threadFunction1()
        sleep(100 * 1000 * 1000)
    }

    spawn { =>
        threadFunction2()
        sleep(100 * 1000 * 1000)
    }

    sleep(100 * 1000 * 1000)
    kv.checkContentChanged()
    var ret = kv.set("test_thread01", "test_thread01")
    if (ret == false) {
        return -1
    }

    return 0
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdir")
    ret = test_thread01()
    if (ret == -1) {
        return ret
    }

    return ret
}
