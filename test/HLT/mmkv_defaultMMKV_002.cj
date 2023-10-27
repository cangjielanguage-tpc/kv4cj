//3rd_party_lib:kv4cj/build/kv4cj

from kv4cj import mmkv.*
from std import fs.*

@Test
public class mmkv_defaultMMKV_002{
    @TestCase
    public func mmkv_defaultMMKV_mode_005():Unit{
        println("---------------------------------mmkv_defaultMMKV_mode_005------------------------------")
        var eMessage = ""
        try{
            MMKV.defaultMMKV(0)
        } catch (e:MMKVException){
            println(e.message)
            eMessage = e.message
        }
        @Assert(eMessage,"You should Call MMKV.initializeMMKV() first.")
    }
    @TestCase
    public func mmkv_defaultMMKV_mode_001():Unit{
        println("---------------------------------mmkv_defaultMMKV_mode_001------------------------------")
        MMKV.initializeMMKV("defaultMMKV_009")
        MMKV.defaultMMKV(MMKV_SINGLE_PROCESS)
    }
    @TestCase
    public func mmkv_defaultMMKV_mode_002():Unit{
        println("---------------------------------mmkv_defaultMMKV_mode_002------------------------------")
        MMKV.initializeMMKV("defaultMMKV_010")
        MMKV.defaultMMKV(MMKV_MULTI_PROCESS)
    }
    @TestCase
    public func mmkv_defaultMMKV_mode_003():Unit{
        println("---------------------------------mmkv_defaultMMKV_mode_003------------------------------")
        MMKV.initializeMMKV("defaultMMKV_011")
        var eMessage = ""
        try{
            MMKV.defaultMMKV(3)
        } catch (e:MMKVException){
            println(e.message)
            eMessage = e.message
        }
        @Assert(eMessage,"MMKVMode [3] is illegal value!")
    }
    @TestCase
    public func mmkv_defaultMMKV_mode_004():Unit{
        println("---------------------------------mmkv_defaultMMKV_mode_004------------------------------")
        MMKV.initializeMMKV("defaultMMKV_012")
        var eMessage = ""
        try{
            MMKV.defaultMMKV(0)
        } catch (e:MMKVException){
            println(e.message)
            eMessage = e.message
        }
        @Assert(eMessage,"MMKVMode [0] is illegal value!")
    }

}