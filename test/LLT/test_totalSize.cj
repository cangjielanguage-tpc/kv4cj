// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*
from std import collection.*
from std import format.*

from std import core.*

@TestCase
public func totalSize_test00(kv:MMKV): Unit {
    kv.set("set0", Float64(6437347329.943287))
    kv.set("set1", "hello cangjie totalSize_00")
    kv.set("set2", Int32(-444))
    kv.set("set3", UInt64(8989898))
    var set: HashSet<String> = HashSet<String>()
    set.put("C")
    set.put("a")
    set.put("n")
    set.put("g")
    set.put("J")
    set.put("i")
    set.put("e")
    var ret = kv.set("set4", set)
    var totalSize_kv: UInt64 = kv.totalSize()
    @Assert(totalSize_kv,4096)

}

main() {
    MMKV.initializeMMKV("rootdirtotalSize")
    var kv: MMKV = MMKV.mmkvWithID("testtotalSize")
    totalSize_test00(kv)

}