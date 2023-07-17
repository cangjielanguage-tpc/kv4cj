//3rd_party_lib:kv4cj/build/kv4cj

from kv4cj import mmkv.*

@Test
public class mmkv_onExit_001 {
    var mmkv : MMKV
    init(){
        MMKV.initializeMMKV("mmkv_onExit_001")
        mmkv = MMKV.mmkvWithID("aaa")
    }
    @TestCase
    public func mmkv_onExit_001():Unit{
        println("---------------------------------mmkv_onExit_001------------------------------")
        mmkv.set("a1","1")
        mmkv.set("a2","222222")
        mmkv.set("a2","333333333333")
        mmkv.set("a4","4444444444444444444444444444444")

        println("a1 : ${mmkv.getString("a1")}")
        println("a2 : ${mmkv.getString("a2")}")
        println("a4 : ${mmkv.getString("a4")}")
        println("---------------------------------mmkv.clearAll()------------------------------")
        
        MMKV.onExit()
    }
}