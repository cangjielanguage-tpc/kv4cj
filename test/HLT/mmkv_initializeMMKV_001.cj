//3rd_party_lib:kv4cj/target/release/kv4cj

import kv4cj.*
import std.fs
import std.process.*
import std.posix.*

@Test
public class mmkv_initializeMMKV_001{
    var strOS = ""
    init (){
        strOS = "Linux"
        if (Process.current.environment.contains("OS")) {
            if (Process.current.environment["OS"] == "Windows_NT"){
                strOS = "Windows_NT"
            }
        }
        println("OS : ${strOS}")
    }
    @TestCase
    public func mmkv_initializeMMKV_001():Unit{
        println("---------------------------------mmkv_initializeMMKV_001------------------------------")

        println("fs.exists(mmkv_initializeMMKV_001): ${fs.exists("mmkv_initializeMMKV_001")}")
        @Assert(fs.exists("mmkv_initializeMMKV_001"),false)
        MMKV.initializeMMKV("mmkv_initializeMMKV_001")
        println("fs.exists(mmkv_initializeMMKV_001): ${fs.exists("mmkv_initializeMMKV_001")}")
        @Assert(fs.exists("mmkv_initializeMMKV_001"),true)
    }
    @TestCase
    public func mmkv_initializeMMKV_002():Unit{
        println("---------------------------------mmkv_initializeMMKV_002------------------------------")
        MMKV.initializeMMKV("")
    }
    @TestCase
    public func mmkv_initializeMMKV_003():Unit{
        println("---------------------------------mmkv_initializeMMKV_003------------------------------")
        var root = ""
        if (strOS == "Windows_NT") {
            root = "D:\\mmkv\\test"
        } else if (strOS == "Linux") {
            root = getcwd() + "/mmkv_test"
        }

        MMKV.initializeMMKV(root)
        fs.remove(root)

        println("fs.exists(${root}): ${fs.exists("/home/mmkv_test")}")
        @Assert(fs.exists(root),false)
        MMKV.initializeMMKV(root)
        println("fs.exists(${root}): ${fs.exists("/home/mmkv_test")}")
        @Assert(fs.exists(root),true)
    }
    @TestCase
    public func mmkv_initializeMMKV_004():Unit{
        println("---------------------------------mmkv_initializeMMKV_004------------------------------")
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
        MMKV.initializeMMKV(root)
        println("fs.exists(${root}): ${fs.exists(root)}")
        @Assert(fs.exists(root),true)
        MMKV.initializeMMKV(root)
        println("fs.exists(${root}): ${fs.exists(root)}")
        @Assert(fs.exists(root),true)
    }
}
