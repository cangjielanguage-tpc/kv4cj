//3rd_party_lib:mmkv4cj/build/mmkv4cj

from mmkv4cj import mmkv.*

@Test
public class mmkv_removeValuesForKeys_001 {
    var mmkv : MMKV
    init(){
        MMKV.initializeMMKV("mmkv_removeValuesForKeys_001")
        mmkv = MMKV.defaultMMKV()
    }
    @TestCase
    public func mmkv_removeValuesForKeys_001():Unit{
        println("---------------------------------mmkv_removeValuesForKeys_001------------------------------")
        mmkv.set("a1","1")
        mmkv.set("a2","222222")
        mmkv.set("a2","333333333333")
        mmkv.set("a4","4444444444444444444444444444444")

        println("a1 : ${mmkv.getString("a1")}")
        println("a2 : ${mmkv.getString("a2")}")
        println("a4 : ${mmkv.getString("a4")}")
        println("---------------------------------Array<String> = [a1,a2]------------------------------")
        var array :Array<String> = ["a1","a2"]
        mmkv.removeValuesForKeys(array)
        println("a1 : ${mmkv.getString("a1")}")
        println("a2 : ${mmkv.getString("a2")}")
        println("a4 : ${mmkv.getString("a4")}")
        println("---------------------------------Array<String> = [a5]------------------------------")
        var array2 :Array<String> = ["a5"]
        mmkv.removeValuesForKeys(array2)
        println("a1 : ${mmkv.getString("a1")}")
        println("a2 : ${mmkv.getString("a2")}")
        println("a4 : ${mmkv.getString("a4")}")
        println("--------------------------------- Array<String> = Array<String>()------------------------------")
        var array3 :Array<String> = []
        mmkv.removeValuesForKeys(array3)
        println("a1 : ${mmkv.getString("a1")}")
        println("a2 : ${mmkv.getString("a2")}")
        println("a4 : ${mmkv.getString("a4")}")

    }
}