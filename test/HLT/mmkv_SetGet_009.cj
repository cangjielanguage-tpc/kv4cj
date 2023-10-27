//3rd_party_lib:kv4cj/build/kv4cj

from kv4cj import mmkv.*
from std import fs.*

@Test
public class mmkv_SetGet_009{
    var mmkv : MMKV
    init(){
        MMKV.initializeMMKV("mmkv_SetGet_009")
        mmkv = MMKV.defaultMMKV()
    }
    @TestCase
    public func mmkv_set_StringArray_001():Unit{
        println("---------------------------------mmkv_set_StringArray_001------------------------------")
        var array : Array<Byte> = "hello world".toUtf8Array()
        var array2 : Array<Byte> = "aaa".toUtf8Array()
        println("set: ${mmkv.set("mmkv_set_StringArray_001",array)}")
        println("getBytes: ${mmkv.getBytes("mmkv_set_StringArray_001")}")
        println("getBytes: ${mmkv.getBytes("mmkv_set_StringArray_001",defaultValue:array2)}")
        @Assert(mmkv.set("mmkv_set_StringArray_001_2",array),true)
        @Assert(mmkv.getBytes("mmkv_set_StringArray_001_2"),array)
        @Assert(mmkv.getBytes("mmkv_set_StringArray_001_2",defaultValue:array2),array)
    }
    @TestCase
    public func mmkv_set_StringArray_002():Unit{
        println("---------------------------------mmkv_set_StringArray_002------------------------------")
        var array : Array<Byte> = "StringStringStringStringStringStringStringStringStringStringStringStringString world".toUtf8Array()
        println("set: ${mmkv.set("mmkv_set_StringArray_002",array)}")
        println("getBytes: ${mmkv.getBytes("mmkv_set_StringArray_002")}")
        @Assert(mmkv.set("mmkv_set_StringArray_002_2",array),true)
        @Assert(mmkv.getBytes("mmkv_set_StringArray_002_2"),array)
    }
    @TestCase
    public func mmkv_set_StringArray_003():Unit{
        println("---------------------------------mmkv_set_StringArray_003------------------------------")
        println("getBytes: ${mmkv.getBytes("mmkv_set_StringArray_003")}")
        @Assert(mmkv.getBytes("mmkv_set_StringArray_003_2"),Array<Byte>())
    }
    @TestCase
    public func mmkv_set_StringArray_004():Unit{
        println("---------------------------------mmkv_set_StringArray_004------------------------------")
        var array2 : Array<Byte> = "aaa".toUtf8Array()
        println("getBytes: ${mmkv.getBytes("mmkv_set_StringArray_004",defaultValue:array2)}")
        @Assert(mmkv.getBytes("mmkv_set_StringArray_004_2",defaultValue:array2),array2)
    }
    @TestCase
    public func mmkv_set_StringArray_005():Unit{
        println("---------------------------------mmkv_set_StringArray_005------------------------------")
        var array2 : Array<Byte> = "".toUtf8Array()
        println("getBytes: ${mmkv.getBytes("mmkv_set_StringArray_005",defaultValue:array2)}")
        @Assert(mmkv.getBytes("mmkv_set_StringArray_005_2",defaultValue:array2),array2)
    }
    @TestCase
    public func mmkv_set_StringArray_006():Unit{
        println("---------------------------------mmkv_set_StringArray_006------------------------------")
        println("set: ${mmkv.set("","".toUtf8Array())}")
        println("set: ${mmkv.set("","aaa".toUtf8Array())}")
        @Assert(mmkv.set("","".toUtf8Array()),false)
        @Assert(mmkv.set("","aaa".toUtf8Array()),false)
    }
    @TestCase
    public func mmkv_set_StringArray_007():Unit{
        println("---------------------------------mmkv_set_StringArray_007------------------------------")
        println("set: ${mmkv.set("mmkv_set_StringArray_007","aaa".toUtf8Array())}")
        println("set: ${mmkv.set("mmkv_set_StringArray_007","hello world".toUtf8Array())}")
        println("getBytes: ${mmkv.getBytes("mmkv_set_StringArray_007")}")
        println("getBytes: ${mmkv.getBytes("mmkv_set_StringArray_007")}")
        @Assert(mmkv.set("mmkv_set_StringArray_007_2","aaa".toUtf8Array()),true)
        @Assert(mmkv.set("mmkv_set_StringArray_007_2","hello world".toUtf8Array()),true)
        @Assert(mmkv.getBytes("mmkv_set_StringArray_007_2"),"hello world".toUtf8Array())
        @Assert(mmkv.getBytes("mmkv_set_StringArray_007_2"),"hello world".toUtf8Array())
    }
}