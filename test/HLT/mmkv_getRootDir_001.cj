//3rd_party_lib:kv4cj/target/release/kv4cj

import kv4cj.*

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