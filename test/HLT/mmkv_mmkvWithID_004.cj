//3rd_party_lib:kv4cj/build/kv4cj

from kv4cj import mmkv.*
from std import fs.*

@Test
public class mmkv_mmkvWithID_004{
    @TestCase
    public func mmkv_mmkvWithID_mmapCrypt_001():Unit{
        println("---------------------------------mmkv_mmkvWithID_mmapCrypt_001------------------------------")
        MMKV.initializeMMKV("mmkvWithID_mmapCrypt_001")
        MMKV.mmkvWithID("mmapCrypt_001", 1, "12345678901234567")
        @Assert(File.exists("./mmkvWithID_mmapCrypt_001/mmapCrypt_001"),true)
    }
    @TestCase
    public func mmkv_mmkvWithID_mmapCrypt_002():Unit{
        println("---------------------------------mmkv_mmkvWithID_mmapCrypt_002------------------------------")
        MMKV.initializeMMKV("mmkvWithID_mmapRoot_002")
        MMKV.mmkvWithID("mmapCrypt_002", 2, "")
        @Assert(File.exists("./mmkvWithID_mmapRoot_002/mmapCrypt_002"),true)
    }
    @TestCase
    public func mmkv_mmkvWithID_mmapCrypt_003():Unit{
        println("---------------------------------mmkv_mmkvWithID_mmapCrypt_003------------------------------")
        MMKV.initializeMMKV("mmkvWithID_mmapCrypt_003")
        var eMessage = ""
        try{
            MMKV.mmkvWithID("mmapCrypt_003", 3, "1234567890123456")
        } catch (e:MMKVException){
            println(e.message)
            eMessage = e.message
        }
        @Assert(eMessage,"MMKVMode [3] is illegal value!")
    }
}