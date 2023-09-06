//3rd_party_lib:kv4cj/build/kv4cj

from kv4cj import mmkv.*
from std import fs.*
from std import math.*

@Test
public class mmkv_SetGet_006{
    var mmkv : MMKV
    init(){
        MMKV.initializeMMKV("mmkv_SetGet_006")
        mmkv = MMKV.defaultMMKV()
    }
    @TestCase
    public func mmkv_set_Float32_001():Unit{
        println("---------------------------------mmkv_set_Float32_001------------------------------")
        println("set: ${mmkv.set("mmkv_set_Float32_001",Float32(3.1415926))}")
        println("getFloat32: ${mmkv.getFloat32("mmkv_set_Float32_001")}")
        println("getFloat32: ${mmkv.getFloat32("mmkv_set_Float32_001",defaultValue:5.0)}")
        @Assert(mmkv.set("mmkv_set_Float32_001_2",Float32(3.1415926)),true)
        @Assert(mmkv.getFloat32("mmkv_set_Float32_001_2"),3.1415926)
        @Assert(mmkv.getFloat32("mmkv_set_Float32_001_2",defaultValue:5.0),3.1415926)
    }
    @TestCase
    public func mmkv_set_Float32_002():Unit{
        println("---------------------------------mmkv_set_Float32_002------------------------------")
        println("set: ${mmkv.set("mmkv_set_Float32_002",Float32.Max)}")
        println("getFloat32: ${mmkv.getFloat32("mmkv_set_Float32_002")}")
        @Assert(mmkv.set("mmkv_set_Float32_002_2",Float32.Max),true)
        @Assert(mmkv.getFloat32("mmkv_set_Float32_002_2"),Float32.Max)
    }
    @TestCase
    public func mmkv_set_Float32_003():Unit{
        println("---------------------------------mmkv_set_Float32_003------------------------------")
        println("getFloat32: ${mmkv.getFloat32("mmkv_set_Float32_003")}")
        @Assert(mmkv.getFloat32("mmkv_set_Float32_003_2"),0.0)
    }
    @TestCase
    public func mmkv_set_Float32_004():Unit{
        println("---------------------------------mmkv_set_Float32_004------------------------------")
        println("getFloat32: ${mmkv.getFloat32("mmkv_set_Float32_004",defaultValue:0.1)}")
        @Assert(mmkv.getFloat32("mmkv_set_Float32_004_2",defaultValue:0.1),0.1)
    }
    @TestCase
    public func mmkv_set_Float32_005():Unit{
        println("---------------------------------mmkv_set_Float32_005------------------------------")
        println("getFloat32: ${mmkv.getFloat32("mmkv_set_Float32_005",defaultValue:-1.56789)}")
        @Assert(mmkv.getFloat32("mmkv_set_Float32_005_2",defaultValue:-1.56789),-1.56789)
    }
    @TestCase
    public func mmkv_set_Float32_006():Unit{
        println("---------------------------------mmkv_set_Float32_006------------------------------")
        println("set: ${mmkv.set("",-1.1)}")
        println("set: ${mmkv.set("",0.1)}")
        @Assert(mmkv.set("",-1.1),false)
        @Assert(mmkv.set("",0.1),false)
    }
    @TestCase
    public func mmkv_set_Float32_007():Unit{
        println("---------------------------------mmkv_set_Float32_007------------------------------")
        println("set: ${mmkv.set("mmkv_set_Float32_007",Float32(1.5))}")
        println("set: ${mmkv.set("mmkv_set_Float32_007",Float32(0.5))}")
        println("getFloat32: ${mmkv.getFloat32("mmkv_set_Float32_007")}")
        println("getFloat32: ${mmkv.getFloat32("mmkv_set_Float32_007")}")
        @Assert(mmkv.set("mmkv_set_Float32_007_2",Float32(1.5)),true)
        @Assert(mmkv.set("mmkv_set_Float32_007_2",Float32(0.5)),true)
        @Assert(mmkv.getFloat32("mmkv_set_Float32_007_2"),0.5)
        @Assert(mmkv.getFloat32("mmkv_set_Float32_007_2"),0.5)
    }
}