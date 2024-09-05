// EXEC: cjc %import-path %L %l %f --test
// EXEC: ./main

import kv4cj.*
import std.fs.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class HandlerTest {
    @TestCase
    func test_handler01() {
        var callbackHandler: MMKVHandler = MMKVHandler()
        callbackHandler.mmkvLog = {
            level, file, line, function, message =>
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

        callbackHandler.onMMKVCRCCheckFail = {
            mmapID => return OnErrorRecover
        }

        callbackHandler.onMMKVFileLengthError = {
            mmapID => return OnErrorRecover
        }

        callbackHandler.onMMKVContentChange = {
            mmapID => println("MMKV other process has changed content of :  ${mmapID}")
        }

        MMKV.registerHandler(callbackHandler)
        MMKV.initializeMMKV("rootdir")
        var kv: MMKV = MMKV.mmkvWithID("test_handler")
        var ret = kv.set("registerHandler", "Hello, world!")

        @Assert(ret,true)

        MMKV.unregiserHandler()
        kv.clearMemoryCache()
        kv = MMKV.mmkvWithID("test_handler")
        ret = kv.set("unregiserHandler", "Hello, world!")
        @Assert(ret,true)
    }
}
