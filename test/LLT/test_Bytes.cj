// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*

func testBytes1(kv: MMKV): Int64 {
    var arr: Array<UInt8> = [11, 22, 33, 44, 55, 66, 77, 88, 99]
    var ret = kv.set("arr1", arr)
    if (ret == false) {
        return -1
    }
    var value: Array<UInt8> = kv.getBytes("arr1")
    if (value != arr) {
        return -1
    }

    return 0
}

func testBytes2(kv: MMKV): Int64 {
    var arr: Array<UInt8> = Array<UInt8>()
    var ret = kv.set("arr2", arr)
    if (ret == false) {
        return -1
    }
    var value = kv.getBytes("arr2")
    if (value != arr) {
        return -1
    }

    return 0
}

func testBytes3(kv: MMKV): Int64 {
    var arr: Array<UInt8> = [11, 22, 33, 44, 55, 66, 77, 88, 99]
    var ret = kv.set("", arr)
    if (ret != false) {
        return -1
    }
    var value = kv.getBytes("")
    if (value == arr) {
        return -1
    }

    return 0
}

func testBytes4(kv: MMKV): Int64 {
    var arr: Array<UInt8> = Array<UInt8>()
    var ret = kv.set("", arr)
    if (ret != false) {
        return -1
    }
    var value = kv.getBytes("")
    if (!value.isEmpty()) {
        return -1
    }

    return 0
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test")
    ret = testBytes1(kv)
    if (ret == -1) {
        return ret
    }
    ret = testBytes2(kv)
    if (ret == -1) {
        return ret
    }
    ret = testBytes3(kv)
    if (ret == -1) {
        return ret
    }
    ret = testBytes4(kv)
    if (ret == -1) {
        return ret
    }

    return ret
}
