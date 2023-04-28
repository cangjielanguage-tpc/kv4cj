//3rd_party_lib:mmkv4cj/build/mmkv4cj

from mmkv4cj import mmkv.*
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
public class mmkv_initializeMMKV_003{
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
    public func mmkv_initializeMMKV_handler_001():Unit{
        println("---------------------------------mmkv_initializeMMKV_handler_001------------------------------")

        println("Directory.exists(mmkv_initializeMMKV_handler_001): ${Directory.exists("mmkv_initializeMMKV_handler_001")}")
        @Assert(Directory.exists("mmkv_initializeMMKV_handler_001"),false)
        MMKV.initializeMMKV("mmkv_initializeMMKV_handler_001",callbackHandler)
        println("Directory.exists(mmkv_initializeMMKV_handler_001): ${Directory.exists("mmkv_initializeMMKV_handler_001")}")
        @Assert(Directory.exists("mmkv_initializeMMKV_handler_001"),true)
    }
    @TestCase
    public func mmkv_initializeMMKV_handler_002():Unit{
        println("---------------------------------mmkv_initializeMMKV_handler_002------------------------------")
        MMKV.initializeMMKV("",callbackHandler)
    }
    @TestCase
    public func mmkv_initializeMMKV_handler_003():Unit{
        println("---------------------------------mmkv_initializeMMKV_handler_003------------------------------")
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
        MMKV.initializeMMKV(root,callbackHandler)
        println("Directory.exists(${root}): ${Directory.exists(root)}")
        @Assert(Directory.exists(root),true)
    }
    @TestCase
    public func mmkv_initializeMMKV_handler_004():Unit{
        println("---------------------------------mmkv_initializeMMKV_handler_004------------------------------")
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
        MMKV.initializeMMKV(root,callbackHandler)
        println("Directory.exists(${root}): ${Directory.exists(root)}")
        @Assert(Directory.exists(root),true)
        MMKV.initializeMMKV(root,callbackHandler)
        println("Directory.exists(${root}): ${Directory.exists(root)}")
        @Assert(Directory.exists(root),true)
    }
    @TestCase
    public func mmkv_initializeMMKV_handler_005():Unit{
        println("---------------------------------mmkv_initializeMMKV_handler_005------------------------------")
        MMKV.initializeMMKV("mmkv_initializeMMKV_handler_005",callbackHandler2)
    }
}