//3rd_party_lib:mmkv4cj/build/mmkv4cj

from mmkv4cj import mmkv.*
from std import fs.*
from std import os.*

@Test
public class mmkv_mmkvWithID_001{
    var strOS = ""
    init (){
        strOS = "Linux"
        if (envVars().contains("OS")) {
            if (envVars()["OS"] == "Windows_NT"){
                strOS = "Windows_NT"
            }
        }
        println("OS : ${strOS}")
    }
    @TestCase
    public func mmkv_mmkvWithID_mmapID_006():Unit{
        println("---------------------------------mmkv_mmkvWithID_mmapID_006------------------------------")
        var eMessage = ""
        try{
            MMKV.mmkvWithID("mmkv_mmkvWithID_mmapID_006")
        } catch (e:MMKVException){
            println(e.message)
            eMessage = e.message
        }
        @Assert(eMessage,"You should Call MMKV.initializeMMKV() first.")
    }
    @TestCase
    public func mmkv_mmkvWithID_mmapID_001():Unit{
        println("---------------------------------mmkv_mmkvWithID_mmapID_001------------------------------")
        MMKV.initializeMMKV("mmkv_mmkvWithID_mmapID_001")
        var eMessage = ""
        try{
            MMKV.mmkvWithID("")
        } catch (e:MMKVException){
            println(e.message)
            eMessage = e.message
        }
        @Assert(eMessage,"Fail to create an MMKV instance [] in native.")
    }
    @TestCase
    public func mmkv_mmkvWithID_mmapID_002():Unit{
        println("---------------------------------mmkv_mmkvWithID_mmapID_002------------------------------")
        var root = ""
        if (strOS != "Windows_NT") {
            MMKV.initializeMMKV("mmkv_mmkvWithID_mmapID_002")
            MMKV.mmkvWithID("!@#￥%……&")
            @Assert(File.exists("./mmkv_mmkvWithID_mmapID_002/!@#￥%……&"),true)
        }
    }
    @TestCase
    public func mmkv_mmkvWithID_mmapID_003():Unit{
        println("---------------------------------mmkv_mmkvWithID_mmapID_003------------------------------")
        MMKV.initializeMMKV("mmkv_mmkvWithID_mmapID_003")
        MMKV.mmkvWithID("1234567890123456789012345678901")
        @Assert(File.exists("./mmkv_mmkvWithID_mmapID_003/1234567890123456789012345678901"),true)
    }
    @TestCase
    public func mmkv_mmkvWithID_mmapID_004():Unit{
        println("---------------------------------mmkv_mmkvWithID_mmapID_004------------------------------")
        MMKV.initializeMMKV("mmkv_mmkvWithID_mmapID_004")
        MMKV.mmkvWithID("mmkv_mmkvWithID_mmapID_004")
        @Assert(File.exists("./mmkv_mmkvWithID_mmapID_004/mmkv_mmkvWithID_mmapID_004"),true)
    }
    @TestCase
    public func mmkv_mmkvWithID_mmapID_005():Unit{
        println("---------------------------------mmkv_mmkvWithID_mmapID_005------------------------------")
        MMKV.initializeMMKV("mmkv_mmkvWithID_mmapID_005")
        MMKV.mmkvWithID("mmkv_mmkvWithID_mmapID_005")
        @Assert(File.exists("./mmkv_mmkvWithID_mmapID_005/mmkv_mmkvWithID_mmapID_005"),true)
        MMKV.mmkvWithID("mmkv_mmkvWithID_mmapID_005")
    }
}