// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from kv4cj import mmkv.*
from std import collection.*
from std import format.*
from std import core.*

main() {
    MMKV.initializeMMKV("rootdir")
    var kv = MMKV.mmkvWithID("MyID")
    kv.set("bool", true)
    var value = kv.getBool("bool")
    println(value)

    kv.set("int32", 0x11223344)
    var iValue = kv.getInt32("int32")
    println(iValue)

    kv.set("string", "Hello from mmkv")
    var str = kv.getString("string")
    println(str)

    return 0
}
