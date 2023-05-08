// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import fs.*

func test_handler01(): Int64 {
    var callbackHandler: MMKVHandler = MMKVHandler()
    callbackHandler.mmkvLog = { level, file, line, function, message =>
        let levelDesc: String
        if (level == MMKVLogDebug) {
            levelDesc = "D"
        } else if (level == MMKVLogInfo) {
            levelDesc = "I"
        } else if (level == MMKVLogWarning) {
            levelDesc = "W"
        } else if (level == MMKVLogError) {
            levelDesc = "E"
        } else {
            levelDesc = "N"
        }
        println("Redirect logging [${levelDesc}] <${file}:${line}:${function}> ${message}")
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

main(): Int64 {
    var ret = 0
    ret = test_handler01()
    if (ret == -1) {
        return ret
    }

    return ret
}
