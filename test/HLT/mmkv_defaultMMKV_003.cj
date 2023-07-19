//3rd_party_lib:kv4cj/build/kv4cj

from kv4cj import mmkv.*
from std import fs.*

@Test
public class mmkv_defaultMMKV_003{
    @TestCase
    public func mmkv_defaultMMKV_001():Unit{
        println("---------------------------------mmkv_defaultMMKV_005------------------------------")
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
    public func mmkv_defaultMMKV_002():Unit{
        println("---------------------------------mmkv_defaultMMKV_002------------------------------")
        MMKV.initializeMMKV("defaultMMKV_013")
        MMKV.defaultMMKV()
    }    
}