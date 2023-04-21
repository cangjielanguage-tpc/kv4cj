// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import fs.*

func test_trim01(): Int64 {
    var kv: MMKV = MMKV.mmkvWithID("test_trim")
    var ret = kv.set("NonEmptyKey", "Hello, world!")
    if (ret == false) {
        return -1
    }

    var value: Array<Byte> = Array<Byte>(MMKV.pageSize(), item: 0)
    ret = kv.set("largeKV", value)
    if (ret == false) {
        return -1
    }

    var fileInfo = FileInfo("rootdir/test_trim")
    var beforeSize = fileInfo.length
    println("Before trim size is ${beforeSize}")

    kv.removeValueForKey("largeKV")
    kv.trim()

    fileInfo = FileInfo("rootdir/test_trim")
    var afterSize = fileInfo.length
    println("After trim size is ${afterSize}")

    if (afterSize > beforeSize) {
        return -1
    }

    return 0
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdir")
    ret = test_trim01()
    if (ret == -1) {
        return ret
    }

    return ret
}
