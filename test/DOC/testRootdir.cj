// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import kv4cj.*
import std.collection.*
import std.format.*
import std.core.*

main(): Int64 {
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_getRootDir")
    if (MMKV.getRootDir() != "rootdir") {
        return -1
    }

    return 0
}
