//3rd_party_lib:kv4cj/build/kv4cj

from kv4cj import mmkv.*
from std import fs.*
from std import os.*
from std import os.posix.*

@Test
public class mmkv_initializeMMKV_002{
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
    public func mmkv_initializeMMKV_logLevel_001():Unit{
        println("---------------------------------mmkv_initializeMMKV_logLevel_001------------------------------")

        println("Directory.exists(mmkv_initializeMMKV_logLevel_001_1): ${Directory.exists("mmkv_initializeMMKV_logLevel_001_1")}")
        @Assert(Directory.exists("mmkv_initializeMMKV_logLevel_001_1"),false)
        MMKV.initializeMMKV("mmkv_initializeMMKV_logLevel_001_1",MMKVLogInfo)
        println("Directory.exists(mmkv_initializeMMKV_logLevel_001_1): ${Directory.exists("mmkv_initializeMMKV_logLevel_001_1")}")
        @Assert(Directory.exists("mmkv_initializeMMKV_logLevel_001_1"),true)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_002():Unit{
        println("---------------------------------mmkv_initializeMMKV_logLevel_002------------------------------")
        MMKV.initializeMMKV("",MMKVLogInfo)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_003():Unit{
        println("---------------------------------mmkv_initializeMMKV_logLevel_003------------------------------")
        var root = ""
        if (strOS == "Windows_NT") {
            root = "D:\\mmkv\\test"
        } else if (strOS == "Linux") {
            root = getcwd() + "/mmkv_test"
        }
        MMKV.initializeMMKV(root)
        Directory.delete(root)

        println("Directory.exists(${root}): ${Directory.exists(root)}")
        @Assert(Directory.exists(root),false)
        MMKV.initializeMMKV(root,MMKVLogInfo)
        println("Directory.exists(${root}): ${Directory.exists(root)}")
        @Assert(Directory.exists(root),true)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_004():Unit{
        println("---------------------------------mmkv_initializeMMKV_logLevel_004------------------------------")
        var root = ""
        if (strOS == "Windows_NT") {
            root = "D:\\mmkv\\test"
        } else if (strOS == "Linux") {
            root = getcwd() + "/mmkv_test"
        }
        MMKV.initializeMMKV(root)
        Directory.delete(root)

        println("Directory.exists(${root}): ${Directory.exists(root)}")
        @Assert(Directory.exists(root),false)
        MMKV.initializeMMKV(root,MMKVLogInfo)
        println("Directory.exists(${root}): ${Directory.exists(root)}")
        @Assert(Directory.exists(root),true)
        MMKV.initializeMMKV(root,MMKVLogInfo)
        println("Directory.exists(${root}): ${Directory.exists(root)}")
        @Assert(Directory.exists(root),true)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_005():Unit{
        println("---------------------------------mmkv_initializeMMKV_logLevel_005------------------------------")
        MMKV.initializeMMKV("mmkv_initializeMMKV_logLevel_001_5",MMKVLogInfo)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_006():Unit{
        println("---------------------------------mmkv_initializeMMKV_logLevel_006------------------------------")
        MMKV.initializeMMKV("mmkv_initializeMMKV_logLevel_001_6",MMKVLogWarning)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_007():Unit{
        println("---------------------------------mmkv_initializeMMKV_logLevel_007------------------------------")
        MMKV.initializeMMKV("mmkv_initializeMMKV_logLevel_001_7",MMKVLogError)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_008():Unit{
        println("---------------------------------mmkv_initializeMMKV_logLevel_008------------------------------")
        MMKV.initializeMMKV("mmkv_initializeMMKV_logLevel_001_8",MMKVLogNone)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_009():Unit{
        println("---------------------------------mmkv_initializeMMKV_logLevel_009------------------------------")
        MMKV.initializeMMKV("mmkv_initializeMMKV_logLevel_001_9",MMKVLogDebug)
    }
}