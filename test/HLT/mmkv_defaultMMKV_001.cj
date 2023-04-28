//3rd_party_lib:mmkv4cj/build/mmkv4cj

from mmkv4cj import mmkv.*
from std import fs.*

@Test
public class mmkv_defaultMMKV_001{
    @TestCase
    public func mmkv_defaultMMKV_mode_crypt_001():Unit{
        println("---------------------------------mmkv_defaultMMKV_mode_crypt_001------------------------------")
        MMKV.initializeMMKV("defaultMMKV_001")
        MMKV.initializeMMKV("defaultMMKV_001_2")
        MMKV.defaultMMKV(MMKV_SINGLE_PROCESS,"defaultMMKV_001")

    }
    @TestCase
    public func mmkv_defaultMMKV_mode_crypt_002():Unit{
        println("---------------------------------mmkv_defaultMMKV_mode_crypt_002------------------------------")
        MMKV.initializeMMKV("defaultMMKV_002")
        MMKV.defaultMMKV(MMKV_SINGLE_PROCESS,"")
    }
    @TestCase
    public func mmkv_defaultMMKV_mode_crypt_003():Unit{
        println("---------------------------------mmkv_defaultMMKV_mode_crypt_003------------------------------")
        MMKV.initializeMMKV("defaultMMKV_003")
        MMKV.defaultMMKV(MMKV_SINGLE_PROCESS,"12345678901234567")
    }
    @TestCase
    public func mmkv_defaultMMKV_mode_crypt_004():Unit{
        println("---------------------------------mmkv_defaultMMKV_mode_crypt_004------------------------------")
        MMKV.initializeMMKV("defaultMMKV_004")
        MMKV.defaultMMKV(MMKV_MULTI_PROCESS,"defaultMMKV_004")
    }
    @TestCase
    public func mmkv_defaultMMKV_mode_crypt_005():Unit{
        println("---------------------------------mmkv_defaultMMKV_mode_crypt_005------------------------------")
        MMKV.initializeMMKV("defaultMMKV_005")
        MMKV.defaultMMKV(3,"defaultMMKV_005")
    }
    @TestCase
    public func mmkv_defaultMMKV_mode_crypt_006():Unit{
        println("---------------------------------mmkv_defaultMMKV_mode_crypt_006------------------------------")
        MMKV.initializeMMKV("defaultMMKV_006")
        MMKV.defaultMMKV(0,"defaultMMKV_006")
    }
    @TestCase
    public func mmkv_defaultMMKV_mode_crypt_007():Unit{
        println("---------------------------------mmkv_defaultMMKV_mode_crypt_007------------------------------")
        MMKV.initializeMMKV("defaultMMKV_007")
        MMKV.defaultMMKV(MMKV_SINGLE_PROCESS,"1234567890123456")
    }
    @TestCase
    public func mmkv_defaultMMKV_mode_crypt_008():Unit{
        println("---------------------------------mmkv_defaultMMKV_mode_crypt_008------------------------------")
        MMKV.initializeMMKV("defaultMMKV_008")
        MMKV.defaultMMKV(MMKV_SINGLE_PROCESS,"1")
    }
}