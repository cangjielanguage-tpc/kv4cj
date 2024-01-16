// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from kv4cj import mmkv.*
from std import collection.*
from std import format.*
from std import core.*

main(): Int64 {
    var callbackHandler: MMKVHandler = MMKVHandler()
    callbackHandler.mmkvLog = { level, file, line, function, message =>
        println("r-${level} <${file}:${line}:${function}> ${message}")
    }

    callbackHandler.onMMKVCRCCheckFail = { mmapID =>
        return OnErrorRecover
    }

    callbackHandler.onMMKVFileLengthError = { mmapID =>
        return OnErrorRecover
    }

    callbackHandler.onMMKVContentChange = { mmapID =>
        println("MMKV other process has changed content of :  ${mmapID}")
    }

    MMKV.registerHandler(callbackHandler)
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_handler")
    var ret = kv.set("registerHandler", "Hello, world!")
    if (ret == false) {
        return -1
    }

    MMKV.unregiserHandler()
    kv.clearMemoryCache()
    kv = MMKV.mmkvWithID("test_handler")
    ret = kv.set("unregiserHandler", "Hello, world!")
    if (ret == false) {
        return -1
    }

    return 0
}