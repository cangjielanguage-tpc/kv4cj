// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*
from std import os.posix.*
from std import os.*
from std import sync.sleep
from std import time.Duration

foreign func system(cmd: CString): Unit

@TestCase
func test_thread01(): Unit {
    var kv: MMKV = MMKV.mmkvWithID("test_thread01", MMKV_MULTI_PROCESS)
    var dir = getcwd()

    // 路径自己改
    var cmd = "cjc --import-path " + dir + "/../../../../build/mmkv4cj/.. -L " + dir +
        "/../../../../build/mmkv4cj -l core -l mmkv4cj_mmkv -l mymmkv " + dir +
        "/../../../../test/LLT/test_process_child.cj -o " + dir + "/test_process_child"
    unsafe { system(CString(cmd.getRaw().pointer)) }

    // 路径自己改
    cmd = "gcc " + dir + "/../../../../test/LLT/test_process.c -o " + dir + "/test_process_c"
    unsafe { system(CString(cmd.getRaw().pointer)) }
    var dir_test_process_c: String = dir + "/test_process_c"
    unsafe { system(CString(dir_test_process_c.getRaw().pointer)) }
    sleep(1000 * 1000 * 1000 * Duration.nanosecond)
    println(kv.tryLock())
    sleep(1500 * 1000 * 1000 * Duration.nanosecond)
    kv.checkContentChanged()
    if (kv.tryLock()) {
        var s = kv.getString("threadFunction1")
        println(s)
    }
    kv.unlock()
    @Assert(true, true)
}

main() {
    var callbackHandler: MMKVHandler = MMKVHandler()
    callbackHandler.onMMKVContentChange = { mmapID =>
        println("MMKV other process has changed content of : ${mmapID}")
    }
    MMKV.initializeMMKV("rootdir", MMKVLogNone, callbackHandler)
    test_thread01()
}
