//3rd_party_lib:kv4cj/build/kv4cj

from kv4cj import mmkv.*
from std import fs.*
from std import os.*
from std import os.posix.*

var callbackHandler: MMKVHandler = MMKVHandler()
var callbackHandler2: MMKVHandler = MMKVHandler()
func initHandler(): Unit {
    callbackHandler.mmkvLog = { level, file, line, function, message =>
        println("r-${level} <${file}:${line}:${function}> ${message}")
    }
}

@Test
public class mmkv_initializeMMKV_004{
    var strOS = ""
    init (){
        strOS = "Linux"
        if (envVars().contains("OS")) {
            if (envVars()["OS"] == "Windows_NT"){
                strOS = "Windows_NT"
            }
        }
        println("OS : ${strOS}")
        initHandler()
    }

    @TestCase
    public func mmkv_initializeMMKV_logLevel_handler_001_4():Unit{
        println("---------------------------------mmkv_initializeMMKV_logLevel_handler_001_4------------------------------")

        println("Directory.exists(mmkv_initializeMMKV_logLevel_handler_001_4): ${Directory.exists("mmkv_initializeMMKV_logLevel_handler_001_4")}")
        @Assert(Directory.exists("mmkv_initializeMMKV_logLevel_handler_001_4"),false)
        MMKV.initializeMMKV("mmkv_initializeMMKV_logLevel_handler_001_4",MMKVLogInfo,callbackHandler)
        println("Directory.exists(mmkv_initializeMMKV_logLevel_handler_001_4): ${Directory.exists("mmkv_initializeMMKV_logLevel_handler_001_4")}")
        @Assert(Directory.exists("mmkv_initializeMMKV_logLevel_handler_001_4"),true)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_handler_002():Unit{
        println("---------------------------------mmkv_initializeMMKV_logLevel_handler_002------------------------------")
        MMKV.initializeMMKV("",MMKVLogInfo,callbackHandler)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_handler_003():Unit{
        println("---------------------------------mmkv_initializeMMKV_logLevel_handler_003------------------------------")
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
        MMKV.initializeMMKV(root,MMKVLogInfo,callbackHandler)
        println("Directory.exists(${root}): ${Directory.exists(root)}")
        @Assert(Directory.exists(root),true)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_handler_004():Unit{
        println("---------------------------------mmkv_initializeMMKV_logLevel_handler_004------------------------------")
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
        MMKV.initializeMMKV(root,MMKVLogInfo,callbackHandler)
        println("Directory.exists(${root}): ${Directory.exists(root)}")
        @Assert(Directory.exists(root),true)
        MMKV.initializeMMKV(root,MMKVLogInfo,callbackHandler)
        println("Directory.exists(${root}): ${Directory.exists(root)}")
        @Assert(Directory.exists(root),true)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_handler_005():Unit{
        println("---------------------------------func mmkv_initializeMMKV_logLevel_handler_005------------------------------")
        MMKV.initializeMMKV("mmkv_initializeMMKV_logLevel_001_",MMKVLogInfo,callbackHandler2)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_handler_006():Unit{
        println("---------------------------------func mmkv_initializeMMKV_logLevel_handler_006------------------------------")
        MMKV.initializeMMKV("mmkv_initializeMMKV_logLevel_001",MMKVLogWarning,callbackHandler2)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_handler_007():Unit{
        println("---------------------------------func mmkv_initializeMMKV_logLevel_handler_007------------------------------")
        MMKV.initializeMMKV("mmkv_initializeMMKV_logLevel_001",MMKVLogError,callbackHandler2)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_handler_008():Unit{
        println("---------------------------------func mmkv_initializeMMKV_logLevel_handler_008------------------------------")
        MMKV.initializeMMKV("mmkv_initializeMMKV_logLevel_001",MMKVLogNone,callbackHandler2)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_handler_009():Unit{
        println("---------------------------------func mmkv_initializeMMKV_logLevel_handler_009------------------------------")
        MMKV.initializeMMKV("mmkv_initializeMMKV_logLevel_001",MMKVLogDebug,callbackHandler2)
    }
    @TestCase
    public func mmkv_initializeMMKV_logLevel_handler_handler_010():Unit{
        println("---------------------------------func mmkv_initializeMMKV_logLevel_handler_handler_010------------------------------")
        MMKV.initializeMMKV("mmkv_initializeMMKV_logLevel_handler_005",callbackHandler2)
    }
}