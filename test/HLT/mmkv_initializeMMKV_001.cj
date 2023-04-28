//3rd_party_lib:mmkv4cj/build/mmkv4cj

from mmkv4cj import mmkv.*
from std import fs.*
from std import os.*
from std import os.posix.*

@Test
public class mmkv_initializeMMKV_001{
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
    public func mmkv_initializeMMKV_001():Unit{
        println("---------------------------------mmkv_initializeMMKV_001------------------------------")

        println("Directory.exists(mmkv_initializeMMKV_001): ${Directory.exists("mmkv_initializeMMKV_001")}")
        @Assert(Directory.exists("mmkv_initializeMMKV_001"),false)
        MMKV.initializeMMKV("mmkv_initializeMMKV_001")
        println("Directory.exists(mmkv_initializeMMKV_001): ${Directory.exists("mmkv_initializeMMKV_001")}")
        @Assert(Directory.exists("mmkv_initializeMMKV_001"),true)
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
        Directory.delete(root)

        println("Directory.exists(${root}): ${Directory.exists("/home/mmkv_test")}")
        @Assert(Directory.exists(root),false)
        MMKV.initializeMMKV(root)
        println("Directory.exists(${root}): ${Directory.exists("/home/mmkv_test")}")
        @Assert(Directory.exists(root),true)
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
        Directory.delete(root)

        println("Directory.exists(${root}): ${Directory.exists(root)}")
        @Assert(Directory.exists(root),false)
        MMKV.initializeMMKV(root)
        println("Directory.exists(${root}): ${Directory.exists(root)}")
        @Assert(Directory.exists(root),true)
        MMKV.initializeMMKV(root)
        println("Directory.exists(${root}): ${Directory.exists(root)}")
        @Assert(Directory.exists(root),true)
    }
}
