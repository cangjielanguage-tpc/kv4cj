// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import kv4cj.*

main() {
	MMKV.initializeMMKV("rootdir")
	var mmkv = MMKV.mmkvWithID("MyID")
	return 0
}