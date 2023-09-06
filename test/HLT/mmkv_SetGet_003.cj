//3rd_party_lib:kv4cj/build/kv4cj

from kv4cj import mmkv.*
from std import fs.*
from std import math.*

@Test
public class mmkv_SetGet_003{
    var mmkv : MMKV
    init(){
        MMKV.initializeMMKV("mmkv_SetGet_003")
        mmkv = MMKV.defaultMMKV()
    }
    @TestCase
    public func mmkv_set_UInt32_001():Unit{
        println("---------------------------------mmkv_set_UInt32_001------------------------------")
        println("set: ${mmkv.set("mmkv_set_UInt32_001",1)}")
        println("getUInt32: ${mmkv.getUInt32("mmkv_set_UInt32_001")}")
        println("getUInt32: ${mmkv.getUInt32("mmkv_set_UInt32_001",defaultValue:5)}")
        @Assert(mmkv.set("mmkv_set_UInt32_001_2",1),true)
        @Assert(mmkv.getUInt32("mmkv_set_UInt32_001_2"),1)
        @Assert(mmkv.getUInt32("mmkv_set_UInt32_001_2",defaultValue:5),1)
    }
    @TestCase
    public func mmkv_set_UInt32_002():Unit{
        println("---------------------------------mmkv_set_UInt32_002------------------------------")
        println("set: ${mmkv.set("mmkv_set_UInt32_002",UInt32.Max)}")
        println("getUInt32: ${mmkv.getUInt32("mmkv_set_UInt32_002")}")
        @Assert(mmkv.set("mmkv_set_UInt32_002_2",UInt32.Max),true)
        @Assert(mmkv.getUInt32("mmkv_set_UInt32_002_2"),UInt32.Max)
    }
    @TestCase
    public func mmkv_set_UInt32_003():Unit{
        println("---------------------------------mmkv_set_UInt32_003------------------------------")
        println("getUInt32: ${mmkv.getUInt32("mmkv_set_UInt32_003")}")
        @Assert(mmkv.getUInt32("mmkv_set_UInt32_003_2"),0)
    }
    @TestCase
    public func mmkv_set_UInt32_004():Unit{
        println("---------------------------------mmkv_set_UInt32_004------------------------------")
        println("getUInt32: ${mmkv.getUInt32("mmkv_set_UInt32_004",defaultValue:0)}")
        @Assert(mmkv.getUInt32("mmkv_set_UInt32_004_2",defaultValue:0),0)
    }
    @TestCase
    public func mmkv_set_UInt32_005():Unit{
        println("---------------------------------mmkv_set_UInt32_005------------------------------")
        println("getUInt32: ${mmkv.getUInt32("mmkv_set_UInt32_005",defaultValue:1)}")
        @Assert(mmkv.getUInt32("mmkv_set_UInt32_005_2",defaultValue:1),1)
    }
    @TestCase
    public func mmkv_set_UInt32_006():Unit{
        println("---------------------------------mmkv_set_UInt32_006------------------------------")
        println("set: ${mmkv.set("",-1)}")
        println("set: ${mmkv.set("",0)}")
        @Assert(mmkv.set("",-1),false)
        @Assert(mmkv.set("",0),false)
    }
    @TestCase
    public func mmkv_set_UInt32_007():Unit{
        println("---------------------------------mmkv_set_UInt32_007------------------------------")
        println("set: ${mmkv.set("mmkv_set_UInt32_007",1)}")
        println("set: ${mmkv.set("mmkv_set_UInt32_007",2)}")
        println("getUInt32: ${mmkv.getUInt32("mmkv_set_UInt32_007")}")
        println("getUInt32: ${mmkv.getUInt32("mmkv_set_UInt32_007")}")
        @Assert(mmkv.set("mmkv_set_UInt32_007_2",1),true)
        @Assert(mmkv.set("mmkv_set_UInt32_007_2",2),true)
        @Assert(mmkv.getUInt32("mmkv_set_UInt32_007_2"),2)
        @Assert(mmkv.getUInt32("mmkv_set_UInt32_007_2"),2)
    }
}