// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.unittest.*
import std.unittest.testmacro.*
import std.fs.*

@Test
public class TrimTest {
    @TestCase
    func test_trim01(): Unit {
        MMKV.initializeMMKV("rootdir")
        var kv: MMKV = MMKV.mmkvWithID("test_trim")
        var ret = kv.set("NonEmptyKey", "Hello, world!")

        @Assert(ret,true)

        var value: Array<Byte> = Array<Byte>(MMKV.pageSize(), repeat: 0)
        ret = kv.set("largeKV", value)

        @Assert(ret,true)
        var fileInfo = FileInfo("rootdir/test_trim")
        var beforeSize = fileInfo.length
        println("Before trim size is ${beforeSize}")

        kv.removeValueForKey("largeKV")
        kv.trim()

        fileInfo = FileInfo("rootdir/test_trim")
        var afterSize = fileInfo.length
        println("After trim size is ${afterSize}")

        @Assert(afterSize > beforeSize,false)
    }
}
