//3rd_party_lib:mmkv4cj/build/mmkv4cj

from mmkv4cj import mmkv.*
from std import fs.*

@Test
public class mmkv_SetGet_001{
    var mmkv : MMKV
    init(){
        MMKV.initializeMMKV("mmkv_SetGet_001")
        mmkv = MMKV.defaultMMKV()
    }
    @TestCase
    public func mmkv_set_Bool_001():Unit{
        println("---------------------------------mmkv_set_Bool_001------------------------------")
        println("set: ${mmkv.set("mmkv_set_Bool_001",true)}")
        println("getBool: ${mmkv.getBool("mmkv_set_Bool_001")}")
        @Assert(mmkv.set("mmkv_set_Bool_001_2",true),true)
        @Assert(mmkv.getBool("mmkv_set_Bool_001_2"),true)
    }
    @TestCase
    public func mmkv_set_Bool_002():Unit{
        println("---------------------------------mmkv_set_Bool_002------------------------------")
        println("set: ${mmkv.set("mmkv_set_Bool_002",false)}")
        println("getBool: ${mmkv.getBool("mmkv_set_Bool_002")}")
        @Assert(mmkv.set("mmkv_set_Bool_002_2",false),true)
        @Assert(mmkv.getBool("mmkv_set_Bool_002_2"),false)
    }
    @TestCase
    public func mmkv_set_Bool_003():Unit{
        println("---------------------------------mmkv_set_Bool_003------------------------------")
        println("getBool: ${mmkv.getBool("mmkv_set_Bool_003")}")
        @Assert(mmkv.getBool("mmkv_set_Bool_003_2"),false)
    }
    @TestCase
    public func mmkv_set_Bool_004():Unit{
        println("---------------------------------mmkv_set_Bool_004------------------------------")
        println("getBool: ${mmkv.getBool("mmkv_set_Bool_004",defaultValue:false)}")
        @Assert(mmkv.getBool("mmkv_set_Bool_004_2",defaultValue:false),false)
    }
    @TestCase
    public func mmkv_set_Bool_005():Unit{
        println("---------------------------------mmkv_set_Bool_005------------------------------")
        println("getBool: ${mmkv.getBool("mmkv_set_Bool_005",defaultValue:true)}")
        @Assert(mmkv.getBool("mmkv_set_Bool_005_2",defaultValue:true),true)
    }
    @TestCase
    public func mmkv_set_Bool_006():Unit{
        println("---------------------------------mmkv_set_Bool_006------------------------------")
        println("set: ${mmkv.set("",true)}")
        println("set: ${mmkv.set("",false)}")
        @Assert(mmkv.set("",true),false)
        @Assert(mmkv.set("",false),false)
    }
    @TestCase
    public func mmkv_set_Bool_007():Unit{
        println("---------------------------------mmkv_set_Bool_007------------------------------")
        println("set: ${mmkv.set("mmkv_set_Bool_007",true)}")
        println("set: ${mmkv.set("mmkv_set_Bool_007",false)}")
        println("getBool: ${mmkv.getBool("mmkv_set_Bool_007")}")
        println("getBool: ${mmkv.getBool("mmkv_set_Bool_007")}")
        @Assert(mmkv.set("mmkv_set_Bool_007_2",true),true)
        @Assert(mmkv.set("mmkv_set_Bool_007_2",false),true)
        @Assert(mmkv.getBool("mmkv_set_Bool_007_2"),false)
        @Assert(mmkv.getBool("mmkv_set_Bool_007_2"),false)
    }
}