//3rd_party_lib:kv4cj/target/release/kv4cj

import kv4cj.*
import std.fs.*

@Test
public class mmkv_trim_001 {
    var mmkv : MMKV
    init(){
        MMKV.initializeMMKV("mmkv_trim_001")
        mmkv = MMKV.defaultMMKV()
    }
    @TestCase
    public func mmkv_trim_001():Unit{
        println("---------------------------------mmkv_trim_001------------------------------")

        var value: Array<Byte> = Array<Byte>(MMKV.pageSize(), repeat: 0)
        mmkv.set("a1",value)
        println("MMKV.pageSize():${MMKV.pageSize()}")
        var fileInfo = FileInfo("mmkv_trim_001/mmkv.default")
        var beforeSize = fileInfo.length
        println("Before trim size is ${beforeSize}")

        // mmkv.removeValueForKey("a1")
        mmkv.trim()

        fileInfo = FileInfo("mmkv_trim_001/mmkv.default")
        var afterSize = fileInfo.length
        println("After trim size is ${afterSize}")
    }
    @TestCase
    public func mmkv_trim_002():Unit{
        println("---------------------------------mmkv_trim_002------------------------------")
        var mmkv2 = MMKV.mmkvWithID("aaa")

        var value: Array<Byte> = Array<Byte>(500, repeat: 0)
        mmkv2.set("a2",value)

        var fileInfo = FileInfo("mmkv_trim_001/aaa")
        var beforeSize = fileInfo.length
        println("Before trim size is ${beforeSize}")

        // mmkv.removeValueForKey("a1")
        // mmkv2.trim()

        fileInfo = FileInfo("mmkv_trim_001/aaa")
        var afterSize = fileInfo.length
        println("After trim size is ${afterSize}")
    }
}