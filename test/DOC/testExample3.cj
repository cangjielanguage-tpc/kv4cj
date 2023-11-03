// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from kv4cj import mmkv.*

main() {
	MMKV.initializeMMKV("rootdir")
	var mmkv = MMKV.mmkvWithID("MyID")
	return 0
}