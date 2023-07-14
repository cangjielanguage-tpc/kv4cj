// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*
from std import fs.*

@TestCase
func test_trim01(): Unit {
    var kv: MMKV = MMKV.mmkvWithID("test_trim")
    var ret = kv.set("NonEmptyKey", "Hello, world!")
    // if (ret == false) {
    //     return -1
    // }
    @Assert(ret,true)

    var value: Array<Byte> = Array<Byte>(MMKV.pageSize(), item: 0)
    ret = kv.set("largeKV", value)
    // if (ret == false) {
    //     return -1
    // }
    @Assert(ret,true)
    var fileInfo = FileInfo("rootdir/test_trim")
    var beforeSize = fileInfo.length
    println("Before trim size is ${beforeSize}")

    kv.removeValueForKey("largeKV")
    kv.trim()

    fileInfo = FileInfo("rootdir/test_trim")
    var afterSize = fileInfo.length
    println("After trim size is ${afterSize}")

    // if (afterSize > beforeSize) {
    //     return -1
    // }

    @Assert(afterSize > beforeSize,false)

}

main() {
    MMKV.initializeMMKV("rootdir")
    test_trim01()
}
