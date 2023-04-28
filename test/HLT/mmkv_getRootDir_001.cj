//3rd_party_lib:mmkv4cj/build/mmkv4cj

from mmkv4cj import mmkv.*

@Test
public class mmkv_getRootDir_001 {
    var mmkv : MMKV
    init(){
        MMKV.initializeMMKV("mmkv_getRootDir_001")
        MMKV.initializeMMKV("mmkv_getRootDir_002")
        mmkv = MMKV.mmkvWithID("aaa")
    }
    @TestCase
    public func mmkv_getRootDir_001():Unit{
        println("---------------------------------mmkv_getRootDir_001------------------------------")
        mmkv.set("a1","1")
        mmkv.set("a2","222222")
        mmkv.set("a2","333333333333")
        mmkv.set("a4","4444444444444444444444444444444")

        println("getRootDir : ${MMKV.getRootDir()}")
    }
}