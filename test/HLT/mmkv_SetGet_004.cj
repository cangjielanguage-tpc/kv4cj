//3rd_party_lib:kv4cj/build/kv4cj

from kv4cj import mmkv.*
from std import fs.*
from std import math.*

@Test
public class mmkv_SetGet_004{
    var mmkv : MMKV
    init(){
        MMKV.initializeMMKV("mmkv_SetGet_004")
        mmkv = MMKV.defaultMMKV()
    }
    @TestCase
    public func mmkv_set_Int64_001():Unit{
        println("---------------------------------mmkv_set_Int64_001------------------------------")
        println("set: ${mmkv.set("mmkv_set_Int64_001",-1)}")
        println("getInt64: ${mmkv.getInt64("mmkv_set_Int64_001")}")
        println("getInt64: ${mmkv.getInt64("mmkv_set_Int64_001",defaultValue:5)}")
        @Assert(mmkv.set("mmkv_set_Int64_001_2",-1),true)
        @Assert(mmkv.getInt64("mmkv_set_Int64_001_2"),-1)
        @Assert(mmkv.getInt64("mmkv_set_Int64_001_2",defaultValue:5),-1)
    }
    @TestCase
    public func mmkv_set_Int64_002():Unit{
        println("---------------------------------mmkv_set_Int64_002------------------------------")
        println("set: ${mmkv.set("mmkv_set_Int64_002",Int64.Max)}")
        println("getInt64: ${mmkv.getInt64("mmkv_set_Int64_002")}")
        @Assert(mmkv.set("mmkv_set_Int64_002_2",Int64.Max),true)
        @Assert(mmkv.getInt64("mmkv_set_Int64_002_2"),Int64.Max)
    }
    @TestCase
    public func mmkv_set_Int64_003():Unit{
        println("---------------------------------mmkv_set_Int64_003------------------------------")
        println("getInt64: ${mmkv.getInt64("mmkv_set_Int64_003")}")
        @Assert(mmkv.getInt64("mmkv_set_Int64_003_2"),0)
    }
    @TestCase
    public func mmkv_set_Int64_004():Unit{
        println("---------------------------------mmkv_set_Int64_004------------------------------")
        println("getInt64: ${mmkv.getInt64("mmkv_set_Int64_004",defaultValue:0)}")
        @Assert(mmkv.getInt64("mmkv_set_Int64_004_2",defaultValue:0),0)
    }
    @TestCase
    public func mmkv_set_Int64_005():Unit{
        println("---------------------------------mmkv_set_Int64_005------------------------------")
        println("getInt64: ${mmkv.getInt64("mmkv_set_Int64_005",defaultValue:1)}")
        @Assert(mmkv.getInt64("mmkv_set_Int64_005_2",defaultValue:1),1)
    }
    @TestCase
    public func mmkv_set_Int64_006():Unit{
        println("---------------------------------mmkv_set_Int64_006------------------------------")
        println("set: ${mmkv.set("",-1)}")
        println("set: ${mmkv.set("",0)}")
        @Assert(mmkv.set("",-1),false)
        @Assert(mmkv.set("",0),false)
    }
    @TestCase
    public func mmkv_set_Int64_007():Unit{
        println("---------------------------------mmkv_set_Int64_007------------------------------")
        println("set: ${mmkv.set("mmkv_set_Int64_007",1)}")
        println("set: ${mmkv.set("mmkv_set_Int64_007",2)}")
        println("getInt64: ${mmkv.getInt64("mmkv_set_Int64_007")}")
        println("getInt64: ${mmkv.getInt64("mmkv_set_Int64_007")}")
        @Assert(mmkv.set("mmkv_set_Int64_007_2",1),true)
        @Assert(mmkv.set("mmkv_set_Int64_007_2",2),true)
        @Assert(mmkv.getInt64("mmkv_set_Int64_007_2"),2)
        @Assert(mmkv.getInt64("mmkv_set_Int64_007_2"),2)
    }
}