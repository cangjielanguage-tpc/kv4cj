// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from kv4cj import mmkv.*
from std import collection.*
from std import format.*
from std import core.*

main(): Int64 {
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_getRootDir")
    if (MMKV.getRootDir() != "rootdir") {
        return -1
    }

    return 0
}
