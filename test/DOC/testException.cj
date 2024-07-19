// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import kv4cj.*
import std.collection.*
import std.format.*
import std.core.*

main(): Unit {
    try {
        var kv = MMKV.mmkvWithID("test")
    } catch (e: MMKVException) {
        println(e)
    }
}
