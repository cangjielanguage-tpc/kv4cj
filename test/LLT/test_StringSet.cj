// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import collection.*

func testStringSet1(kv: MMKV): Int64 {
    var set: HashSet<String> = HashSet<String>()
    set.put("C")
    set.put("a")
    set.put("n")
    set.put("g")
    set.put("J")
    set.put("i")
    set.put("e")
    var ret = kv.set("set1", set)
    if (ret == false) {
        return -1
    }
    var value = kv.getStringSet("set1")
    if (value != set) {
        return -1
    }

    return 0
}

func testStringSet2(kv: MMKV): Int64 {
    var set: HashSet<String> = HashSet<String>()
    var ret = kv.set("set2", set)
    if (ret == false) {
        return -1
    }
    var value = kv.getStringSet("set2")
    if (value != set) {
        return -1
    }

    return 0
}

func testStringSet3(kv: MMKV): Int64 {
    var set: HashSet<String> = HashSet<String>()
    set.put("C")
    set.put("a")
    set.put("n")
    set.put("g")
    set.put("J")
    set.put("i")
    set.put("e")
    var ret = kv.set("", set)
    if (ret != false) {
        return -1
    }
    var value = kv.getStringSet("")
    if (value == set) {
        return -1
    }

    return 0
}

func testStringSet4(kv: MMKV): Int64 {
    var set: HashSet<String> = HashSet<String>()
    var ret = kv.set("", set)
    if (ret != false) {
        return -1
    }
    var value = kv.getStringSet("")
    if (value != set) {
        return -1
    }

    return 0
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test")
    ret = testStringSet1(kv)
    if (ret == -1) {
        return ret
    }
    ret = testStringSet2(kv)
    if (ret == -1) {
        return ret
    }
    ret = testStringSet3(kv)
    if (ret == -1) {
        return ret
    }
    ret = testStringSet4(kv)
    if (ret == -1) {
        return ret
    }

    return ret
}
