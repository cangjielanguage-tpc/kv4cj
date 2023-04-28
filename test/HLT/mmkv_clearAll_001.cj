//3rd_party_lib:mmkv4cj/build/mmkv4cj

from mmkv4cj import mmkv.*

@Test
public class mmkv_clearAll_001 {
    var mmkv : MMKV
    init(){
        MMKV.initializeMMKV("mmkv_clearAll_001")
        mmkv = MMKV.defaultMMKV()
    }
    @TestCase
    public func mmkv_clearAll_001():Unit{
        println("---------------------------------mmkv_clearAll_001------------------------------")
        mmkv.set("a1","1")
        mmkv.set("a2","222222")
        mmkv.set("a2","333333333333")
        mmkv.set("a4","4444444444444444444444444444444")

        println("a1 : ${mmkv.getString("a1")}")
        println("a2 : ${mmkv.getString("a2")}")
        println("a4 : ${mmkv.getString("a4")}")
        println("---------------------------------mmkv.clearAll()------------------------------")
        mmkv.clearAll()
        println("a1 : ${mmkv.getString("a1")}")
        println("a2 : ${mmkv.getString("a2")}")
        println("a4 : ${mmkv.getString("a4")}")
    }
    @TestCase
    public func mmkv_clearAll_002():Unit{
        println("---------------------------------mmkv_clearAll_002------------------------------")
        MMKV.initializeMMKV("mmkv_clearAll_002")

        println("a1 : ${mmkv.getString("a1")}")
        println("a2 : ${mmkv.getString("a2")}")
        println("a4 : ${mmkv.getString("a4")}")
        println("---------------------------------mmkv.clearAll()------------------------------")
        mmkv.clearAll()
        println("a1 : ${mmkv.getString("a1")}")
        println("a2 : ${mmkv.getString("a2")}")
        println("a4 : ${mmkv.getString("a4")}")
    }
}