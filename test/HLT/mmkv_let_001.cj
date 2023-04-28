//3rd_party_lib:mmkv4cj/build/mmkv4cj

from mmkv4cj import mmkv.*

@Test
public class mmkv_let_001{
    @TestCase
    public func mmkv_let_001():Unit{
        println("---------------------------------mmkv_let_001------------------------------")
        
        println("MMKVLogDebug is MMKVLogLevel: ${MMKVLogDebug is MMKVLogLevel}")
        println("MMKVLogInfo is MMKVLogLevel: ${MMKVLogInfo is MMKVLogLevel}")
        println("MMKVLogWarning is MMKVLogLevel: ${MMKVLogWarning is MMKVLogLevel}")
        println("MMKVLogError is MMKVLogLevel: ${MMKVLogError is MMKVLogLevel}")
        println("MMKVLogNone is MMKVLogLevel: ${MMKVLogNone is MMKVLogLevel}")

        @Assert(MMKVLogDebug is MMKVLogLevel,true)
        @Assert(MMKVLogInfo is MMKVLogLevel,true)
        @Assert(MMKVLogWarning is MMKVLogLevel,true)
        @Assert(MMKVLogError is MMKVLogLevel,true)
        @Assert(MMKVLogNone is MMKVLogLevel,true)

        println("MMKVLogDebug : ${MMKVLogDebug}")
        println("MMKVLogInfo : ${MMKVLogInfo}")
        println("MMKVLogWarning: ${MMKVLogWarning}")
        println("MMKVLogError: ${MMKVLogError}")
        println("MMKVLogNone: ${MMKVLogNone}")

        @Assert(MMKVLogDebug,0)
        @Assert(MMKVLogInfo,1)
        @Assert(MMKVLogWarning,2)
        @Assert(MMKVLogError,3)
        @Assert(MMKVLogNone,4)
        
    }
}