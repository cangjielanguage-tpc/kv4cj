//3rd_party_lib:kv4cj/build/kv4cj

from kv4cj import mmkv.*
from std import fs.*

@Test
public class mmkv_mmkvWithID_003{
    @TestCase
    public func mmkv_mmkvWithID_mmapRoot_001():Unit{
        println("---------------------------------mmkv_mmkvWithID_mmapRoot_001------------------------------")
        var eMessage = ""
        try{
            MMKV.mmkvWithID("mmkvWithID_mmapRoot_001","mmkvWithID_mmapRoot")
        } catch (e:MMKVException){
            println(e.message)
            eMessage = e.message
        }
        @Assert(eMessage,"You should Call MMKV.initializeMMKV() first.")
    }
    @TestCase
    @Skip
    public func mmkv_mmkvWithID_mmapRoot_002():Unit{
        println("---------------------------------mmkv_mmkvWithID_mmapRoot_002------------------------------")
        MMKV.initializeMMKV("mmkvWithID_mmapRoot_002")
        MMKV.mmkvWithID("bbb","")
        @Assert(File.exists("/bbb"),true)
    }
    @TestCase
    public func mmkv_mmkvWithID_mmapRoot_003():Unit{
        println("---------------------------------mmkv_mmkvWithID_mmapRoot_003------------------------------")
        MMKV.initializeMMKV("mmkvWithID_mmapRoot")
        MMKV.mmkvWithID("mmkvWithID_mmapRoot_003","aaa")
        @Assert(File.exists("./aaa/mmkvWithID_mmapRoot_003"),true)
    }
}