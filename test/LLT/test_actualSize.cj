// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import unittest.*
from std import unittest.testmacro.*
from std import collection.*
from std import format.*

from std import core.*

main(): Int64 {
    var ret = 0
    
    let actualSize_test = ActualSize_test()
    actualSize_test.actualSize_test00()
    return ret
}

@Test
public class ActualSize_test{
    @TestCase
    public func actualSize_test00(): Unit {
        MMKV.initializeMMKV("rootdiractualSize")
        var kv: MMKV = MMKV.mmkvWithID("testactualSize")
        kv.set("set0", "hello")
        var temp: Bool = true
        var actualSizekv: UInt64 = kv.actualSize()
        if (actualSizekv <= 0) {
            temp = false
        }
        @Assert(temp,true)
    }
}