//3rd_party_lib:kv4cj/build/kv4cj

from kv4cj import mmkv.*
from std import fs.*
from std import math.*

@Test
public class mmkv_SetGet_007{
    var mmkv : MMKV
    init(){
        MMKV.initializeMMKV("mmkv_SetGet_007")
        mmkv = MMKV.defaultMMKV()
    }
    @TestCase
    public func mmkv_set_Float64_001():Unit{
        println("---------------------------------mmkv_set_Float64_001------------------------------")
        println("set: ${mmkv.set("mmkv_set_Float64_001",3.1415926)}")
        println("getFloat64: ${mmkv.getFloat64("mmkv_set_Float64_001")}")
        println("getFloat64: ${mmkv.getFloat64("mmkv_set_Float64_001",defaultValue:5.0)}")
        @Assert(mmkv.set("mmkv_set_Float64_001_2",3.1415926),true)
        @Assert(mmkv.getFloat64("mmkv_set_Float64_001_2"),3.1415926)
        @Assert(mmkv.getFloat64("mmkv_set_Float64_001_2",defaultValue:5.0),3.1415926)
    }
    @TestCase
    public func mmkv_set_Float64_002():Unit{
        println("---------------------------------mmkv_set_Float64_002------------------------------")
        println("set: ${mmkv.set("mmkv_set_Float64_002",Float64.Max)}")
        println("getFloat64: ${mmkv.getFloat64("mmkv_set_Float64_002")}")
        @Assert(mmkv.set("mmkv_set_Float64_002_2",Float64.Max),true)
        @Assert(mmkv.getFloat64("mmkv_set_Float64_002_2"),Float64.Max)
    }
    @TestCase
    public func mmkv_set_Float64_003():Unit{
        println("---------------------------------mmkv_set_Float64_003------------------------------")
        println("getFloat64: ${mmkv.getFloat64("mmkv_set_Float64_003")}")
        @Assert(mmkv.getFloat64("mmkv_set_Float64_003_2"),0.0)
    }
    @TestCase
    public func mmkv_set_Float64_004():Unit{
        println("---------------------------------mmkv_set_Float64_004------------------------------")
        println("getFloat64: ${mmkv.getFloat64("mmkv_set_Float64_004",defaultValue:0.1)}")
        @Assert(mmkv.getFloat64("mmkv_set_Float64_004_2",defaultValue:0.1),0.1)
    }
    @TestCase
    public func mmkv_set_Float64_005():Unit{
        println("---------------------------------mmkv_set_Float64_005------------------------------")
        println("getFloat64: ${mmkv.getFloat64("mmkv_set_Float64_005",defaultValue:-1.56789)}")
        @Assert(mmkv.getFloat64("mmkv_set_Float64_005_2",defaultValue:-1.56789),-1.56789)
    }
    @TestCase
    public func mmkv_set_Float64_006():Unit{
        println("---------------------------------mmkv_set_Float64_006------------------------------")
        println("set: ${mmkv.set("",-1.1)}")
        println("set: ${mmkv.set("",0.1)}")
        @Assert(mmkv.set("",-1.1),false)
        @Assert(mmkv.set("",0.1),false)
    }
    @TestCase
    public func mmkv_set_Float64_007():Unit{
        println("---------------------------------mmkv_set_Float64_007------------------------------")
        println("set: ${mmkv.set("mmkv_set_Float64_007",1.5)}")
        println("set: ${mmkv.set("mmkv_set_Float64_007",0.5)}")
        println("getFloat64: ${mmkv.getFloat64("mmkv_set_Float64_007")}")
        println("getFloat64: ${mmkv.getFloat64("mmkv_set_Float64_007")}")
        @Assert(mmkv.set("mmkv_set_Float64_007_2",1.5),true)
        @Assert(mmkv.set("mmkv_set_Float64_007_2",0.5),true)
        @Assert(mmkv.getFloat64("mmkv_set_Float64_007_2"),0.5)
        @Assert(mmkv.getFloat64("mmkv_set_Float64_007_2"),0.5)
    }
}