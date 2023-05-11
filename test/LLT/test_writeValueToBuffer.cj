// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import collection.*
from std import format.*

from std import core.*

public func writeValueToBuffer_test00(kv:MMKV): Bool {
    kv.set("set0", "hello cangjie writeValueToBuffer_00")
    var p0 = kv.creatBuffer(200)
    
    var size = kv.writeValueToBuffer("set0", p0, 100)
    var p0Temp = kv.CPtrCoercion(p0)
    var p2:CString = CString(CPointer<UInt8>(p0Temp))
    var str:String = p2.toString()
    var str_input = String("hello cangjie writeValueToBuffer_00")
    kv.destoryBuffer(p0)
    if ((!str.equals(str_input)) && (size != 35)) {
        return false
    }
    return true
}

public func writeValueToBuffer_test01(kv:MMKV): Bool {
    kv.set("set1", Float64(6437347329.943287))
    var p0 = kv.creatBuffer(50)
    
    var size = kv.writeValueToBuffer("set1", p0, 50)
    var p0Temp = kv.CPtrCoercion(p0)
    var p1 = unsafe { CPointer<Float64>(p0Temp) }
    var i0 = kv.getFloat64("set1")
    let p2: Float64 = unsafe { p1.read() }
    kv.destoryBuffer(p0)
    if (p2 != 6437347329.943287 && size != 8) {
        return false
    }
    return true
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test")
    if (writeValueToBuffer_test00(kv) != true) {
        return -1
    }
    if (writeValueToBuffer_test01(kv) != true) {
        return -1
    }
    
    return ret
}