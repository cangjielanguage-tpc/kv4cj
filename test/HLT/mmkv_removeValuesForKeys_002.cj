//3rd_party_lib:kv4cj/target/release/kv4cj

import kv4cj.*

@Test
public class mmkv_removeValuesForKeys_002 {
    var mmkv : MMKV
    init(){
        MMKV.initializeMMKV("mmkv_removeValuesForKeys_001")
        mmkv = MMKV.defaultMMKV()
    }
    @TestCase
    public func mmkv_removeValuesForKeys_002():Unit{
        println("---------------------------------mmkv_removeValuesForKeys_002------------------------------")
        mmkv.set("a1","1")
        mmkv.set("a2","222222")
        mmkv.set("a2","333333333333")
        mmkv.set("a4","4444444444444444444444444444444")

        println("a1 : ${mmkv.getString("a1")}")
        println("a2 : ${mmkv.getString("a2")}")
        println("a4 : ${mmkv.getString("a4")}")
        println("---------------------------------mmkv.removeValuesForKeys(a1)------------------------------")
        mmkv.removeValuesForKeys("a1")
        println("a1 : ${mmkv.getString("a1")}")
        println("a2 : ${mmkv.getString("a2")}")
        println("a4 : ${mmkv.getString("a4")}")
        println("---------------------------------mmkv.removeValuesForKeys(a5)------------------------------")
        mmkv.removeValuesForKeys("a5")
        println("a1 : ${mmkv.getString("a1")}")
        println("a2 : ${mmkv.getString("a2")}")
        println("a4 : ${mmkv.getString("a4")}")
        println("--------------------------------- mmkv.removeValuesForKeys(a2)------------------------------")
        mmkv.removeValuesForKeys("a2")
        println("a1 : ${mmkv.getString("a1")}")
        println("a2 : ${mmkv.getString("a2")}")
        println("a4 : ${mmkv.getString("a4")}")
        println("--------------------------------- mmkv.removeValuesForKeys('')------------------------------")
        mmkv.removeValuesForKeys("")
        println("a1 : ${mmkv.getString("a1")}")
        println("a2 : ${mmkv.getString("a2")}")
        println("a4 : ${mmkv.getString("a4")}")

    }
}