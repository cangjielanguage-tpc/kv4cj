//3rd_party_lib:kv4cj/build/kv4cj

from kv4cj import mmkv.*
from std import fs.*
from std import collection.*

@Test
public class mmkv_SetGet_010{
    var mmkv : MMKV
    init(){
        MMKV.initializeMMKV("mmkv_SetGet_010")
        mmkv = MMKV.defaultMMKV()
    }
    @TestCase
    public func mmkv_set_StringHashSet_001():Unit{
        println("---------------------------------mmkv_set_StringHashSet_001------------------------------")
        var hashSet : HashSet<String> = HashSet<String>(["aaa","bbb","ccc"])
        var hashSet2 : HashSet<String> = HashSet<String>(["111"])
        println("set: ${mmkv.set("mmkv_set_StringHashSet_001",hashSet)}")
        println("getStringSet: ${mmkv.getStringSet("mmkv_set_StringHashSet_001")}")
        println("getStringSet: ${mmkv.getStringSet("mmkv_set_StringHashSet_001",defaultValue:hashSet2)}")
        @Assert(mmkv.set("mmkv_set_StringHashSet_001_2",hashSet),true)
        @Assert(mmkv.getStringSet("mmkv_set_StringHashSet_001_2"),hashSet)
        @Assert(mmkv.getStringSet("mmkv_set_StringHashSet_001_2",defaultValue:hashSet2),hashSet)
    }
    @TestCase
    public func mmkv_set_StringHashSet_002():Unit{
        println("---------------------------------mmkv_set_StringHashSet_002------------------------------")
        var hashSet : HashSet<String> = HashSet<String>(["aaa","bbb","ccc"])
        for (i in 0..100){
            hashSet.put("aaa ${i}")
        }
        println("set: ${mmkv.set("mmkv_set_StringHashSet_002",hashSet)}")
        println("getStringSet: ${mmkv.getStringSet("mmkv_set_StringHashSet_002")}")
        @Assert(mmkv.set("mmkv_set_StringHashSet_002_2",hashSet),true)
        @Assert(mmkv.getStringSet("mmkv_set_StringHashSet_002_2"),hashSet)
    }
    @TestCase
    public func mmkv_set_StringHashSet_003():Unit{
        println("---------------------------------mmkv_set_StringHashSet_003------------------------------")
        println("getStringSet: ${mmkv.getStringSet("mmkv_set_StringHashSet_003")}")
        @Assert(mmkv.getStringSet("mmkv_set_StringHashSet_003_2"),HashSet<String>())
    }
    @TestCase
    public func mmkv_set_StringHashSet_004():Unit{
        println("---------------------------------mmkv_set_StringHashSet_004------------------------------")
        var hashSet2 : HashSet<String> = HashSet<String>(["aaa","bbb","ccc"])
        println("getStringSet: ${mmkv.getStringSet("mmkv_set_StringHashSet_004",defaultValue:hashSet2)}")
        @Assert(mmkv.getStringSet("mmkv_set_StringHashSet_004_2",defaultValue:hashSet2),hashSet2)
    }
    @TestCase
    public func mmkv_set_StringHashSet_005():Unit{
        println("---------------------------------mmkv_set_StringHashSet_005------------------------------")
        var hashSet2 : HashSet<String> = HashSet<String>()
        println("getStringSet: ${mmkv.getStringSet("mmkv_set_StringHashSet_005",defaultValue:hashSet2)}")
        @Assert(mmkv.getStringSet("mmkv_set_StringHashSet_005_2",defaultValue:hashSet2),hashSet2)
    }
    @TestCase
    public func mmkv_set_StringHashSet_006():Unit{
        println("---------------------------------mmkv_set_StringHashSet_006------------------------------")
        println("set: ${mmkv.set("",HashSet<String>())}")
        println("set: ${mmkv.set("",HashSet<String>(["aaa"]))}")
        @Assert(mmkv.set("",HashSet<String>()),false)
        @Assert(mmkv.set("",HashSet<String>(["aaa"])),false)
    }
    @TestCase
    public func mmkv_set_StringHashSet_007():Unit{
        println("---------------------------------mmkv_set_StringHashSet_007------------------------------")
        println("set: ${mmkv.set("mmkv_set_StringHashSet_007",HashSet<String>(["aaa"]))}")
        println("set: ${mmkv.set("mmkv_set_StringHashSet_007",HashSet<String>(["bbb"]))}")
        println("getStringSet: ${mmkv.getStringSet("mmkv_set_StringHashSet_007")}")
        println("getStringSet: ${mmkv.getStringSet("mmkv_set_StringHashSet_007")}")
        @Assert(mmkv.set("mmkv_set_StringHashSet_007_2",HashSet<String>(["aaa"])),true)
        @Assert(mmkv.set("mmkv_set_StringHashSet_007_2",HashSet<String>(["bbb"])),true)
        @Assert(mmkv.getStringSet("mmkv_set_StringHashSet_007_2"),HashSet<String>(["bbb"]))
        @Assert(mmkv.getStringSet("mmkv_set_StringHashSet_007_2"),HashSet<String>(["bbb"]))
    }
}