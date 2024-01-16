// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from kv4cj import mmkv.*
from std import collection.*
from std import format.*
from std import core.*

main(): Unit {
    try {
        var kv = MMKV.mmkvWithID("test")
    } catch (e: MMKVException) {
        println(e)
    }
}
