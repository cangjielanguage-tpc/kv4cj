//3rd_party_lib:kv4cj/build/kv4cj

from kv4cj import mmkv.*
from std import fs.*

@Test
public class mmkv_SetGet_008{
    var mmkv : MMKV
    init(){
        MMKV.initializeMMKV("mmkv_SetGet_008")
        mmkv = MMKV.defaultMMKV()
    }
    @TestCase
    public func mmkv_set_String_001():Unit{
        println("---------------------------------mmkv_set_String_001------------------------------")
        println("set: ${mmkv.set("mmkv_set_String_001","3.1415926")}")
        println("getString: ${mmkv.getString("mmkv_set_String_001")}")
        println("getString: ${mmkv.getString("mmkv_set_String_001",defaultValue:"5.0")}")
        @Assert(mmkv.set("mmkv_set_String_001_2","3.1415926"),true)
        @Assert(mmkv.getString("mmkv_set_String_001_2"),"3.1415926")
        @Assert(mmkv.getString("mmkv_set_String_001_2",defaultValue:"5.0"),"3.1415926")
    }
    @TestCase
    public func mmkv_set_String_002():Unit{
        println("---------------------------------mmkv_set_String_002------------------------------")
        println("set: ${mmkv.set("mmkv_set_String_002","StringStringStringStringStringStringStringStringStringStringStringStringString")}")
        println("getString: ${mmkv.getString("mmkv_set_String_002")}")
        @Assert(mmkv.set("mmkv_set_String_002_2","StringStringStringStringStringStringStringStringStringStringStringStringString"),true)
        @Assert(mmkv.getString("mmkv_set_String_002_2"),"StringStringStringStringStringStringStringStringStringStringStringStringString")
    }
    @TestCase
    public func mmkv_set_String_003():Unit{
        println("---------------------------------mmkv_set_String_003------------------------------")
        println("getString: ${mmkv.getString("mmkv_set_String_003")}")
        @Assert(mmkv.getString("mmkv_set_String_003_2"),"")
    }
    @TestCase
    public func mmkv_set_String_004():Unit{
        println("---------------------------------mmkv_set_String_004------------------------------")
        println("getString: ${mmkv.getString("mmkv_set_String_004",defaultValue:"0.1")}")
        @Assert(mmkv.getString("mmkv_set_String_004_2",defaultValue:"0.1"),"0.1")
    }
    @TestCase
    public func mmkv_set_String_005():Unit{
        println("---------------------------------mmkv_set_String_005------------------------------")
        println("getString: ${mmkv.getString("mmkv_set_String_005",defaultValue:"-1.56789")}")
        @Assert(mmkv.getString("mmkv_set_String_005_2",defaultValue:"-1.56789"),"-1.56789")
    }
    @TestCase
    public func mmkv_set_String_006():Unit{
        println("---------------------------------mmkv_set_String_006------------------------------")
        println("set: ${mmkv.set("","-1.1")}")
        println("set: ${mmkv.set("","0.1")}")
        @Assert(mmkv.set("","-1.1"),false)
        @Assert(mmkv.set("","0.1"),false)
    }
    @TestCase
    public func mmkv_set_String_007():Unit{
        println("---------------------------------mmkv_set_String_007------------------------------")
        println("set: ${mmkv.set("mmkv_set_String_007","1.5")}")
        println("set: ${mmkv.set("mmkv_set_String_007","0.5")}")
        println("getString: ${mmkv.getString("mmkv_set_String_007")}")
        println("getString: ${mmkv.getString("mmkv_set_String_007")}")
        @Assert(mmkv.set("mmkv_set_String_007_2","1.5"),true)
        @Assert(mmkv.set("mmkv_set_String_007_2","0.5"),true)
        @Assert(mmkv.getString("mmkv_set_String_007_2"),"0.5")
        @Assert(mmkv.getString("mmkv_set_String_007_2"),"0.5")
    }
}