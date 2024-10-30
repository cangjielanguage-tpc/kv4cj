//3rd_party_lib:kv4cj/target/release/kv4cj

import kv4cj.*
import std.fs
import std.process.*
import std.posix.*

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
        if (Process.current.environment.contains("OS")) {
            if (Process.current.environment["OS"] == "Windows_NT"){
                strOS = "Windows_NT"
            }
        }
        println("OS : ${strOS}")
        initHandler()
    }
    @TestCase
    public func mmkv_initializeMMKV_handler_001():Unit{
        println("---------------------------------mmkv_initializeMMKV_handler_001------------------------------")

        println("fs.exists(mmkv_initializeMMKV_handler_001): ${fs.exists("mmkv_initializeMMKV_handler_001")}")
        @Assert(fs.exists("mmkv_initializeMMKV_handler_001"),false)
        MMKV.initializeMMKV("mmkv_initializeMMKV_handler_001",callbackHandler)
        println("fs.exists(mmkv_initializeMMKV_handler_001): ${fs.exists("mmkv_initializeMMKV_handler_001")}")
        @Assert(fs.exists("mmkv_initializeMMKV_handler_001"),true)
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
        fs.remove(root)

        println("fs.exists(${root}): ${fs.exists(root)}")
        @Assert(fs.exists(root),false)
        MMKV.initializeMMKV(root,callbackHandler)
        println("fs.exists(${root}): ${fs.exists(root)}")
        @Assert(fs.exists(root),true)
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
        fs.remove(root)

        println("fs.exists(${root}): ${fs.exists(root)}")
        @Assert(fs.exists(root),false)
        MMKV.initializeMMKV(root,callbackHandler)
        println("fs.exists(${root}): ${fs.exists(root)}")
        @Assert(fs.exists(root),true)
        MMKV.initializeMMKV(root,callbackHandler)
        println("fs.exists(${root}): ${fs.exists(root)}")
        @Assert(fs.exists(root),true)
    }
    @TestCase
    public func mmkv_initializeMMKV_handler_005():Unit{
        println("---------------------------------mmkv_initializeMMKV_handler_005------------------------------")
        MMKV.initializeMMKV("mmkv_initializeMMKV_handler_005",callbackHandler2)
    }
}