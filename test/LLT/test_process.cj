// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mmkv4cj import mmkv.*
from std import os.posix.*
from std import os.*

foreign func system(cmd: CString): Unit

func test_thread01(): Int64 {
    var kv: MMKV = MMKV.mmkvWithID("test_thread01", MMKV_MULTI_PROCESS)
    var dir = getcwd()

    // 路径自己改
    var cmd = "cjc --import-path " + dir + "/../../../../build/mmkv4cj/.. -L " + dir +
        "/../../../../build/mmkv4cj -l core -l mmkv4cj_mmkv -l mymmkv " + dir +
        "/../../../../test/LLT/test_process_child.cj -o " + dir + "/test_process_child"
    unsafe { system(CString(cmd)) }

    // 路径自己改
    cmd = "gcc " + dir + "/../../../../test/LLT/test_process.c -o " + dir + "/test_process_c"
    unsafe { system(CString(cmd)) }

    unsafe { system(CString(dir + "/test_process_c")) }
    sleep(1000 * 1000 * 1000)
    println(kv.tryLock())
    sleep(1500 * 1000 * 1000)
    kv.checkContentChanged()
    if (kv.tryLock()) {
        var s = kv.getString("threadFunction1")
        println(s)
    }
    kv.unlock()

    return 0
}

main(): Int64 {
    var ret = 0
    var callbackHandler: MMKVHandler = MMKVHandler()
    callbackHandler.onMMKVContentChange = { mmapID =>
        println("MMKV other process has changed content of : ${mmapID}")
    }
    MMKV.initializeMMKV("rootdir", MMKVLogNone, callbackHandler)
    ret = test_thread01()
    if (ret == -1) {
        return ret
    }

    return ret
}
