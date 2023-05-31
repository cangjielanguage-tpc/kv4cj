# mmkv4cj库

## 介绍

MMKV 是基于 mmap 内存映射的 key-value 组件，底层序列化/反序列化使用 protobuf 实现，性能高，稳定性强。参考地址：https://github.com/Tencent/MMKV

## MMKV

前置条件：NA

场景：

约束：

1. cryptKey 最大长度为 16个字节的字符串

性能：NA

可靠性：NA

### 1. 全局变量及类型

```
public type MMKVLogLevel = Int32
public let MMKVLogDebug: MMKVLogLevel = 0 // not available for release/product build
public let MMKVLogInfo: MMKVLogLevel = 1  // default level
public let MMKVLogWarning: MMKVLogLevel = 2
public let MMKVLogError: MMKVLogLevel = 3
public let MMKVLogNone: MMKVLogLevel = 4 // special level used to disable all log messages

public type MMKVMode = UInt32
public let MMKV_SINGLE_PROCESS: MMKVMode = 0x1
public let MMKV_MULTI_PROCESS: MMKVMode = 0x2

public type MMKVRecoverStrategic = Int32
public let OnErrorDiscard: MMKVRecoverStrategic = 0
public let OnErrorRecover: MMKVRecoverStrategic = 1

public type MMKVErrorType = Int32
public let MMKVCRCCheckFail: MMKVErrorType = 0
public let MMKVFileLength: MMKVErrorType = 1
```

### 2. 初始化

#### **2.1 主要接口**

```
/*
* 提供MMKV初始化接口，设定 MMKV 的根目录，在获取任何MMKV实例之前调用此函数
* 使用logLevel=MMKVLogInfo，handler为空初始化
*
* 参数 - rootDir mmkv目录
*
* 返回值 - Unit
*/
public static func initializeMMKV(rootDir: String): Unit

/*
* 提供MMKV初始化接口，设定 MMKV 的根目录，在获取任何MMKV实例之前调用此函数
* 使用handler为空初始化
*
* 参数 - rootDir mmkv目录
* 参数 - logLevel log等级
*
* 返回值 - Unit
*/
public static func initializeMMKV(rootDir: String, logLevel: Int32): Unit

/*
* 提供MMKV初始化接口，设定 MMKV 的根目录，在获取任何MMKV实例之前调用此函数
* 使用logLevel=MMKVLogInfo
*
* 参数 - rootDir mmkv目录
* 参数 - handler log处理函数
*
* 返回值 - Unit
*/
public static func initializeMMKV(rootDir: String, handler: MMKVHandler): Unit

/*
* 提供MMKV初始化接口，设定 MMKV 的根目录，在获取任何MMKV实例之前调用此函数
*
* 参数 - rootDir mmkv目录
* 参数 - logLevel log等级 默认MMKVLogInfo
* 参数 - handler log处理函数
*
* 返回值 - Unit
*/
public static func initializeMMKV(rootDir: String, logLevel: MMKVLogLevel, handler: MMKVHandler): Unit

/*
* 全局的实例
*
*
* 参数 - mode mmkv 模式 MMKV_SINGLE_PROCESS: UInt32 = 0x1
*                      MMKV_MULTI_PROCESS: UInt32 = 0x2  这两种模式
*
* 参数 - cryptKey 加密秘钥，最大16个字节，超过16个字节，截取前16个字节
*
* 异常 - 没有在此之前调用MMKV.initializeMMKV()将抛出异常
*        返回MMKV实例为空，抛出异常
*
* 返回值 - MMKV
*/
public static func defaultMMKV(mode: UInt32, cryptKey: String): MMKV

/*
* 创建全局的实例
* 使用cryptKey=null，创建实例
*
* 参数 - mode mmkv 模式
*
* 异常 - 没有在此之前调用MMKV.initializeMMKV()将抛出异常
*        返回MMKV实例为空，抛出异常
*
* 返回值 - MMKV
*/
public static func defaultMMKV(mode: UInt32): MMKV

/*
* 创建全局的实例  mode mmkv 模式 默认MMKV_SINGLE_PROCESS = 0x1，cryptKey=null
*
* 异常 - 没有在此之前调用MMKV.initializeMMKV()将抛出异常
*        返回MMKV实例为空，抛出异常
*
* 返回值 - MMKV
*/
public static func defaultMMKV(): MMKV

/*
* 创建自己实例，设置key-value序列
*
* 参数 - mmapID
* 参数 - mode mmkv 模式 MMKV_SINGLE_PROCESS: UInt32 = 0x1
*                      MMKV_MULTI_PROCESS: UInt32 = 0x2  这两种模式
* 参数 - cryptKey 加密秘钥，最大16个字节，超过16个字节，截取前16个字节
* 参数 - rootPath mmkv路径
*
* 异常 - 没有在此之前调用MMKV.initializeMMKV()将抛出异常
*        返回MMKV实例为空，抛出异常
*
* 返回值 - MMKV
*/
public static func mmkvWithID(mmapID: String, mode: MMKVMode, cryptKey: String, rootPath: String): MMKV

/*
* 创建自己实例，使用rootPath为null
*
* 参数 - mmapID
* 参数 - mode mmkv 模式 MMKV_SINGLE_PROCESS: UInt32 = 0x1
*                      MMKV_MULTI_PROCESS: UInt32 = 0x2  这两种模式
* 参数 - cryptKey 加密秘钥 ，最大16个字节，超过16个字节，截取前16个字节
*
* 异常 - 没有在此之前调用MMKV.initializeMMKV()将抛出异常
*        返回MMKV实例为空，抛出异常
*
* 返回值 - MMKV
*/
public static func mmkvWithID(mmapID: String, mode: MMKVMode, cryptKey: String): MMKV

/*
* 创建自己实例，使用 cryptKey = null，rootPath = null
*
* 参数 - mmapID
* 参数 - mode mmkv 模式
*
* 异常 - 没有在此之前调用MMKV.initializeMMKV()将抛出异常
*        返回MMKV实例为空，抛出异常
*
* 返回值 - MMKV
*/
public static func mmkvWithID(mmapID: String, mode: MMKVMode): MMKV

/*
* 创建自己实例，使用mode： MMKV_SINGLE_PROCESS= 0x1，cryptKey =null
*
* 参数 - mmapID
* 参数 - 参数 - rootPath mmkv路径
*
* 异常 - 没有在此之前调用MMKV.initializeMMKV()将抛出异常
*        返回MMKV实例为空，抛出异常
*
* 返回值 - MMKV
*/
public static func mmkvWithID(mmapID: String, rootPath: String): MMKV

/*
* 创建自己实例，使用mode： MMKV_SINGLE_PROCESS= 0x1， cryptKey =null，rootPath =null
*
* 参数 - mmapID
*
* 异常 - 没有在此之前调用MMKV.initializeMMKV()将抛出异常
*        返回MMKV实例为空，抛出异常
*
* 返回值 - MMKV
*/
public static func mmkvWithID(mmapID: String): MMKV
```

#### **2.2 示例**

```
from mmkv4cj import mmkv.*

main() {
	MMKV.initializeMMKV("rootdir")
	var mmkv = MMKV.mmkvWithID("MyID")
	return 0
}
```

运行结果如下：

```cangjie
0
```

### 3. 存取key-value

#### 3.1 主要接口

```
/*
* 存储bool类型的key-value值
*
* 参数 - key
* 参数 - value
*
* 返回值 - bool 存储成功返回true   失败返回false(比如如果key为空，返回false)
*/
public func set(key: String, value: Bool): Bool

/*
* 读取bool类型的key-value值
*
* 参数 - key
* 参数 - defaultValue 默认返回值 默认false（如果key为空 返回默认值）
*
* 返回值 - bool
*/
public func getBool(key: String, defaultValue!: Bool = false): Bool

/*
* 存储Int32类型的key-value值
*
* 参数 - key
* 参数 - value
*
* 返回值 - bool
*/
public func set(key: String, value: Int32): Bool

/*
* 读取Int32类型的key-value值
*
* 参数 - key
* 参数 - defaultValue 默认返回值 默认0（如果key为空 返回默认值）
*
* 返回值 - Int32
*/
public func getInt32(key: String, defaultValue!: Int32 = 0): Int32

/*
* 存储UInt32类型的key-value值
*
* 参数 - key
* 参数 - value
*
* 返回值 - bool
*/
public func set(key: String, value: UInt32): Bool

/*
* 读取UInt32类型的key-value值
*
* 参数 - key
* 参数 - defaultValue 默认返回值 默认0（如果key为空 返回默认值）
*
* 返回值 - UInt32
*/
public func getUInt32(key: String, defaultValue!: UInt32 = 0): UInt32

/*
* 存储bool类型的key-value值
*
* 参数 - key
* 参数 - value
*
* 返回值 - bool
*/
public func set(key: String, value: Int64): Bool

/*
* 读取Int64类型的key-value值
*
* 参数 - key
* 参数 - defaultValue 默认返回值 默认0（如果key为空 返回默认值）
*
* 返回值 - Int64
*/
public func getInt64(key: String, defaultValue!: Int64 = 0): Int64

/*
* 存储UInt64类型的key-value值
*
* 参数 - key
* 参数 - value
*
* 返回值 - bool
*/
public func set(key: String, value: UInt64): Bool

/*
* 读取UInt64类型的key-value值
*
* 参数 - key
* 参数 - defaultValue 默认返回值 默认0（如果key为空 返回默认值）
*
* 返回值 - UInt64
*/
public func getUInt64(key: String, defaultValue!: UInt64 = 0): UInt64

/*
* 存储Float32类型的key-value值
*
* 参数 - key
* 参数 - value
*
* 返回值 - bool
*/
public func set(key: String, value: Float32): Bool

/*
* 读取Float32类型的key-value值
*
* 参数 - key
* 参数 - defaultValue 默认返回值 默认0（如果key为空 返回默认值）
*
* 返回值 - Float32
*/
public func getFloat32(key: String, defaultValue!: Float32 = 0.0): Float32

/*
* 存储Float64类型的key-value值
*
* 参数 - key
* 参数 - value
*
* 返回值 - bool
*/
public func set(key: String, value: Float64): Bool

/*
* 读取Float64类型的key-value值
*
* 参数 - key
* 参数 - defaultValue 默认返回值 默认0（如果key为空 返回默认值）
*
* 返回值 - Float64
*/
public func getFloat64(key: String, defaultValue!: Float64 = 0.0): Float64

/*
* 存储String类型的key-value值
*
* 参数 - key
* 参数 - value
*
* 返回值 - bool
*/
public func set(key: String, value: String): Bool

/*
* 读取string类型的key-value值 无默认值
*
* 参数 - key
*
* 返回值 - String
*/
public func getString(key: String): String
/*
* 读取string类型的key-value值
*
* 参数 - key
* 参数 - defaultValue 默认值（如果key为空 返回默认值）
*
* 返回值 - String
*/
public func getString(key: String, defaultValue: String): String

/*
* 存储Array<Byte>类型的key-value值
*
* 参数 - key
* 参数 - value
*
* 返回值 - bool，如果key为空返回false
*/
public func set(key: String, value: Array<Byte>): Bool

/*
* 读取getBytes类型的key-value值
*
* 参数 - key
*
* 返回值 - Array<Byte>
*/
public func getBytes(key: String): Array<Byte>

/*
* 读取getBytes类型的key-value值
*
* 参数 - key
*
* 返回值 - Array<Byte>，如果读取到value，返回value，如果没有读取到，返回defaultValue
*/
public func getBytes(key: String, defaultValue: Array<Byte>): Array<Byte>

/*
* 存储HashSet<String>类型的key-value值
*
* 参数 - key
* 参数 - value
*
* 返回值 - bool，如果key为空返回false
*/
public func set(key: String, value: HashSet<String>): Bool

/*
* 读取HashSet<String>类型的key-value值
*
* 参数 - key
*
* 返回值 - HashSet<String>
*/
public func getStringSet(key: String): HashSet<String>

/*
* 读取HashSet<String>类型的key-value值
*
* 参数 - key
*
* 返回值 - HashSet<String>，如果读取到value，返回value，如果没有读取到，返回defaultValue
*/
public func getStringSet(key: String, defaultValue: HashSet<String>): HashSet<String>
```

#### 3.2 示例

示例代码如下：

```cangjie
from mmkv4cj import mmkv.*

main() {
	MMKV.initializeMMKV("rootdir")
	var kv = MMKV.mmkvWithID("MyID")
	kv.set("bool", true)
	var value = kv.getBool("bool")

    kv.set("int32", 0x11223344)
    var iValue = kv.getInt32("int32")

    kv.set("string", "Hello from mmkv")
    var str = kv.getString("string")

	return 0
}
```

执行结果如下：

```shell
0
```



### 4 清理删除关闭操作

#### 4.1 主要接口

```
/*
* 根据键值删除值，多个键值操作
* 
* 参数 - arrKeys 需要删除的key
*
* 返回值 - Unit
*/
public func removeValuesForKeys(arrKeys: Array<String>): Unit

/*
* 根据键值删除值，单个键值操作
* 
* 参数 - key 需要删除的key
*
* 返回值 - Unit
*/
public func removeValueForKey(key: String): Unit

/*
* 删除所有key-value对, 删除键值后MMKV的大小不会减小
* 
* 返回值 - Unit
*/
public func clearAll(): Unit

/*
* 清理mmkv磁盘占用
* 
* 返回值 - Unit
*/
public func trim(): Unit

/*
* 关闭实例，实例在不久的将来不再需要，则调用此方法
* 
* 返回值 - Unit
*/
public func close(): Unit

/*
* 清理内存缓存，如果面临内存警告，调用这个方法。任何对实例的后续调用将再次从file中加载所有key-value
* 
* 返回值 - Unit
*/
public func clearMemoryCache(): Unit

/*
* 同步内容，内存映射文件的方式将修改的内容同步到硬盘之上
* 
* 返回值 - Unit
*/
public func sync(): Unit

/*
* 同步内容，内存映射文件的方式将修改的内容同步到硬盘之上
* 
* 返回值 - Unit
*/
public func async(): Unit

/*
* 销毁mmkv,应用终止时调用
* 
* 返回值 - Unit
*/
public static func onExit(): Unit
```

#### 4.2 示例

```
from mmkv4cj import mmkv.*

func test_removeValueForKey1(kv: MMKV): Int64 {
    let key: String = "key"
    let value: String = "test_removeValueForKey1"

    var ret = kv.set(key, value)
    if (ret == false) {
        return -1
    }

    kv.removeValueForKey(key)
    var out = kv.getString("key")
    if (out == value) {
        return -1
    }

    return 0
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_removeValueForKey")
    ret = test_removeValueForKey1(kv)
    if (ret == -1) {
        return ret
    }

    return ret
}
```

运行结果如下：

```
0
```

### 5 获取mmkv根路径

#### 5.1 主要接口

```
/*
* 获取mmkv根路径
* 
* 返回值 - MMKVPath_t 
*/
 public static func getRootDir(): String
```

#### 5.2 示例

```
from mmkv4cj import mmkv.*

main(): Int64 {
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_getRootDir")
    if (MMKV.getRootDir() != "rootdir") {
        return -1
    }

    return 0
}

```

运行结果如下：

```
0
```

### 6 检测MMKV文件是否有效

#### 6.1 主要接口

```
/*
* 检测MMKV文件是否有效
* 参数 - mmapID mmkv实例
* 
* 返回值 - Bool
*/
public static func isFileValid(mmapID: String): Bool

/*
* 检测MMKV文件是否有效
* 参数 - mmapID mmkv实例
* 参数 - MMKV实例的文件夹
* 
* 返回值 - Bool
*/
public static func isFileValid(mmapID: String, rootPath: String): Bool
```

#### 6.2 示例

```
from mmkv4cj import mmkv.*

main(): Int64 {
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_isFileValid")
    for (i in 0..100) {
        var key = "key-" + i.toString()
        var value = "string-" + i.toString()
        var ret = kv.set(key, value)
        if (ret == false) {
            return -1
        }
    }

    if (!MMKV.isFileValid("test_isFileValid")) {
        return -1
    }

    kv.clearMemoryCache()
    if (MMKV.isFileValid("test_isFileValid")) {
        return -1
    }

    return 0
}
```

运行结果如下：

```
0
```



### 7  获取内存相关信息

#### 7.1 主要接口

```
/*
* 获取内存分页大小
* 
* 返回值 - Int64
*/
public static func pageSize(): Int64

/*
* 键值的大小消耗
* 
* 参数 - key 
* 参数 - actualSize 是否获取实际使用大小
* 返回值 - UInt64  返回的size大小
*/
public func getValueSize(key: String, actualSize: Bool): UInt64

/*
* 判断是否存在这个key-value
* 
* 参数 - key 
* 返回值 - Bool  返回是否存在这个key
*/
public func containsKey(key: String): Bool

/*
* 获取key-value的数量
* 
* 返回值 - UInt64  返回键值对个数
*/
public func count(): UInt64

/*
* 获取总共的内存大小，文件大小 
* 
* 返回值 - UInt64  返回总共的内存大小
*/
public func totalSize(): UInt64

/*
* 获取实际使用大小 重复执行对同一个testmmapID的文件大小会越来越大，程序结束不会置零
* 
* 返回值 - UInt64  返回实际使用大小
*/
public func actualSize(): UInt64

/*
* 获取所有的key
* 
* 返回值 - HashSet<String>  返回所有key的HashSet
*/
public func allKeys():HashSet<String>

/*
* 获取获取m_mmapID
* 
* 返回值 - String  返回m_mmapID
*/
public func mmapID(): String
```

#### 7.2 示例

```
from mmkv4cj import mmkv.*
public func allKeys_test00(kv:MMKV): Bool {
    kv.set("set0", Float64(6437347329.943287))
    kv.set("set1", "hello cangjie allKeys_00")
    kv.set("set2", Int32(-444))
    kv.set("set3", UInt64(8989898))
    var set: HashSet<String> = HashSet<String>()
    set.put("set0")
    set.put("set1")
    set.put("set2")
    set.put("set3")
    var allKeys_kv: HashSet<String> = kv.allKeys()
    
    if (allKeys_kv != set) {
        return false
    }
    return true
}
main(): Unit {
    MMKV.initializeMMKV("rootdir")
    var kv = MMKV.mmkvWithID("test")
    println(MMKV.pageSize())
    if (allKeys_test00(kv) != true) {
        println("false")
    } else {
    	print("true")
    }
}
```

运行结果如下：

```
4096
true
```

### 8. 上锁解锁

#### 8.1 主要接口

```
/*
* 锁定 MMKV 实例
*
* 返回值 - Unit
*/
public func lock(): Unit

/*
* 解锁 MMKV 实例
*
* 返回值 - Unit
*/
public func unlock(): Unit

/*
* 尝试锁定 MMKV 实例
* 
* 返回值 - Bool
* 如果成功锁定，则返回 true，否则立即返回 false
*/
public func tryLock(): Bool
```

#### 8.2 示例

```
func threadFunction1(): Unit {
    var kv: MMKV = MMKV.mmkvWithID("test_thread01", MMKV_MULTI_PROCESS)
    kv.lock()
    kv.set("threadFunction", "threadFunction1")
    println(kv.getString("threadFunction"))
    kv.unlock()
}

func threadFunction2(): Unit {
    var kv: MMKV = MMKV.mmkvWithID("test_thread01", MMKV_MULTI_PROCESS)
    if (kv.tryLock()) {
        kv.set("threadFunction", "threadFunction2")
        println(kv.getString("threadFunction"))
        kv.unlock()
    }
}

main(): Unit {
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test_thread01", MMKV_MULTI_PROCESS)

    spawn { =>
        threadFunction1()
        sleep(100 * 1000 * 1000)
    }

    spawn { =>
        threadFunction2()
        sleep(100 * 1000 * 1000)
    }

    sleep(100 * 1000 * 1000)
    println(kv.getString("threadFunction"))
}
```

运行结果如下：

```
threadFunction1
threadFunction2
threadFunction1
```

### 9. 备份和恢复mmkv实例

#### 9.1 主要接口

```
/*
* 将一个 MMKV 实例备份到 dstDir
*
* 参数 - mmapID mmkv实例
* 参数 - dstDir 备份目标目录
*
* 返回值 - Bool 备份成功返回true，备份失败返回false
*/
public static func backupOneToDirectory(mmapID: String, dstDir: String): Bool

/*
* 将一个 MMKV 实例备份到 dstDir
*
* 参数 - mmapID mmkv实例
* 参数 - dstDir 备份目标目录
* 参数 - rootPath MMKV 自定义根路径
*
* 返回值 - Bool 备份成功返回true，备份失败返回false
*/
public static func backupOneToDirectory(mmapID: String, dstDir: String, rootPath: String): Bool

/*
* 从 srcDir 恢复一个 MMKV 实例
*
* 参数 - mmapID mmkv实例
* 参数 - srcDir 恢复源目录
*
* 返回值 - Bool 恢复成功返回true，恢复失败返回false
*/
public static func restoreOneFromDirectory(mmapID: String, srcDir: String): Bool

/*
* 从 srcDir 恢复一个 MMKV 实例
*
* 参数 - mmapID mmkv实例
* 参数 - srcDir 恢复源目录
* 参数 - rootPath MMKV 自定义根路径
*
* 返回值 - Bool 恢复成功返回true，恢复失败返回false
*/
public static func restoreOneFromDirectory(mmapID: String, srcDir: String, rootPath: String): Bool

/*
* 将所有 MMKV 实例备份到 dstDir
*
* 参数 - dstDir 备份目标目录
*
* 返回值 - UInt64 成功备份 MMKV 个数
*/
public static func backupAllToDirectory(dstDir: String): UInt64

/*
* 将所有 MMKV 实例备份到 dstDir
*
* 参数 - dstDir 备份目标目录
* 参数 - rootPath MMKV 自定义根路径
*
* 返回值 - UInt64 成功备份 MMKV 个数
*/
public static func backupAllToDirectory(dstDir: String, rootPath: String): UInt64

/*
* 从 srcDir 恢复所有 MMKV 实例
*
* 参数 - srcDir 恢复源目录
*
* 返回值 - UInt64 成功恢复 MMKV 个数
*/
public static func restoreAllFromDirectory(srcDir: String): UInt64

/*
* 从 srcDir 恢复所有 MMKV 实例
*
* 参数 - srcDir 恢复源目录
* 参数 - rootPath MMKV 自定义根路径
*
* 返回值 - UInt64 成功恢复 MMKV 个数
*/
public static func restoreAllFromDirectory(srcDir: String, rootPath: String): UInt64
```

#### 9.2 示例

```
from mmkv4cj import mmkv.*
from std import fs.*

func setValue(mmkvID: String): Unit {
    var kv: MMKV = MMKV.mmkvWithID(mmkvID)
    kv.set("set0", false)
    kv.set("set1", Int32(-444))
    kv.set("set2", UInt32(555))
    kv.set("set3", Int64(-666))
    kv.set("set4", UInt64(777))
    kv.set("set5", Float32(0.888))
    kv.set("set6", Float64(0.999))
    kv.set("set7", "hello cangjie")
}

main(): Int64 {
    var rootDir = "/tmp/mmkv"
    var backupDir = "/tmp/mmkv_backup"
    var ret = 0

    MMKV.initializeMMKV(rootDir)
    setValue("test/Encrypt")
    MMKV.backupOneToDirectory("test/Encrypt", backupDir)
    MMKV.restoreOneFromDirectory("test/Encrypt", backupDir)
    var kv: MMKV = MMKV.mmkvWithID("test/Encrypt")
    println(kv.getInt32("set1"))

    setValue("test1")
    setValue("test2")

    var count = MMKV.backupAllToDirectory(backupDir)
    if (count != 3) {
        return -1
    }
    count = MMKV.restoreAllFromDirectory(backupDir)
    if (count != 3) {
        return -1
    }
    kv = MMKV.mmkvWithID("test1")
    println(kv.getInt32("set1"))

    return ret
}
```

运行结果如下：

```
-444
-444
```

### 10. 手动检查进程更改内容

#### 10.1 主要接口

```
/*
* 手动检查进程更改内容
*/
public func checkContentChanged(): Unit
```

### 11. log打印处理

#### 11.1 主要接口

```
全局类型

public type MMKVLogLevel = Int32
public type MMKVRecoverStrategic = Int32
public type MMKVErrorType = Int32

全局变量
public let MMKVLogDebug: MMKVLogLevel = 0 // not available for release/product build
public let MMKVLogInfo: MMKVLogLevel = 1  // default level
public let MMKVLogWarning: MMKVLogLevel = 2
public let MMKVLogError: MMKVLogLevel = 3
public let MMKVLogNone: MMKVLogLevel = 4 // special level used to disable all log messages

/**
 * The default strategic is to discard everything on errors.
 */
public let OnErrorDiscard: MMKVRecoverStrategic = 0
/**
 * The recover strategic will try to recover as much data as possible.
 */
public let OnErrorRecover: MMKVRecoverStrategic = 1

/*
* 设置 log 等级
* 
* 参数 - level log 等级
*/
public static func setLogLevel(level: MMKVLogLevel): Unit

public let MMKVCRCCheckFail: MMKVErrorType = 0
public let MMKVFileLength: MMKVErrorType = 1

/*
* 注册用于 MMKV 日志处理程序
* 
* 参数 - handler MMKV 的日志回调处理程序
*/
public static func registerHandler(handler: MMKVHandler): Unit

/*
* 注销 MMKV 日志处理程序
*/
public static func unregiserHandler(): Unit
```

#### 11.2 示例

```
func main(): Int64 {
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
```

运行结果如下：

```
Redirect logging [I] <MMKV.cpp:165:initialize> version v1.2.15, page size 4096, arch x86_64
Redirect logging [I] <MMKV.cpp:208:initializeMMKV> root dir: rootdir
Redirect logging [I] <MemoryFile.cpp:97:open> open fd[0x3], rootdir/test_handler
Redirect logging [I] <MemoryFile.cpp:97:open> open fd[0x4], rootdir/test_handler.crc
Redirect logging [I] <MMKV_IO.cpp:81:loadFromFile> loading [test_handler] with 67 actual size, file size 4096, InterProcess 0, meta info version:3
Redirect logging [I] <MMKV_IO.cpp:86:loadFromFile> loading [test_handler] with crc 4287307393 sequence 1 version 3
Redirect logging [I] <MMKV_IO.cpp:130:loadFromFile> loaded [test_handler] with 2 key-values
[I] <MMKV.cpp:290::clearMemoryCache> clearMemoryCache [test_handler]
[I] <MemoryFile.cpp:103::close> closing fd[0x3], rootdir/test_handler
[I] <MemoryFile.cpp:97::open> open fd[0x3], rootdir/test_handler
[I] <MMKV_IO.cpp:81::loadFromFile> loading [test_handler] with 98 actual size, file size 4096, InterProcess 0, meta info version:3
[I] <MMKV_IO.cpp:86::loadFromFile> loading [test_handler] with crc 3682461911 sequence 1 version 3
[I] <MMKV_IO.cpp:130::loadFromFile> loaded [test_handler] with 2 key-values
```

### 12. 异常处理

#### 12.1 主要接口

```
public class MMKVException <: Exception {
    public init() {
        super()
    }
    public init(messages: String) {
        super(messages)
    }
}
```

#### 12.2 示例

```
main(): Unit {
    try {
        var kv = MMKV.mmkvWithID("test")
    } catch (e: MMKVException) {
        println(e)
    }
}
```

运行结果如下：

```
Exception: You should Call MMKV.initializeMMKV() first.
```

### 13 . 按key获取值并写到ptr内存

#### 13.1 主要接口

```
/*
* 开辟内存空间
* 
* 参数 - size  申请内存大小
* 返回值 - UIntNative  开辟空间的首地址
*/
public func creatBuffer(size: UIntNative): UIntNative 

/*
* 根据key获取的值写到内存中。如果内存不够直接返回-1
* 
* 参数 - key 
* 参数 - UIntPtrAddr 待写入的内存块地址 指针类型UIntNative整型地址
* 参数 - size 内存大小
* 返回值 - Int32  写入的大小
*/
public func writeValueToBuffer(key: String, UIntPtrAddr: UIntNative, size: Int32): Int32 

/*
* 释放内存空间
* 
* 参数 - UIntPtrAddr  释放内存的地址
* 返回值 - Unit
*/
public func destoryBuffer(UIntPtrAddr: UIntNative): Unit

/*
* 把UIntNative类型的地址转换为CPointer<Unit>
* 
* 参数 - UIntPtrAddr 整型地址
* 返回值 - CPointer<Unit>  返回的CPointer<Unit>类型地址
*/
public func CPtrCoercion(UIntPtrAddr: UIntNative): CPointer<Unit>
```

#### 13.2 示例

```
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import collection.*
from std import format.*

from std import core.*

public func writeValueToBuffer_test00(kv:MMKV): Bool {
    kv.set("set0", "hello cangjie writeValueToBuffer_00")
    var p0 = kv.creatBuffer(200)
    
    var size = kv.writeValueToBuffer("set0", p0, 100)
    var p0Temp = kv.CPtrCoercion(p0)
    var p2:CString = CString(CPointer<UInt8>(p0Temp))
    var str:String = p2.toString()
    var str_input = String("hello cangjie writeValueToBuffer_00")
    kv.destoryBuffer(p0)
    if ((!str.equals(str_input)) && (size != 35)) {
        return false
    }
    return true
}

public func writeValueToBuffer_test01(kv:MMKV): Bool {
    kv.set("set1", Float64(6437347329.943287))
    var p0 = kv.creatBuffer(50)
    
    var size = kv.writeValueToBuffer("set1", p0, 50)
    var p0Temp = kv.CPtrCoercion(p0)
    var p1 = unsafe { CPointer<Float64>(p0Temp) }
    var i0 = kv.getFloat64("set1")
    let p2: Float64 = unsafe { p1.read() }
    kv.destoryBuffer(p0)
    if (p2 != 6437347329.943287 && size != 8) {
        return false
    }
    return true
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdir")
    var kv: MMKV = MMKV.mmkvWithID("test")
    if (writeValueToBuffer_test00(kv) != true) {
        return -1
    }
    if (writeValueToBuffer_test01(kv) != true) {
        return -1
    }
    return ret
}
```

运行结果如下：

```
return 0
```

### 14 . 加密key-value

#### 14.1 主要接口

```
/*
* 获取加密秘钥
* 
* 返回值 - String  返回加密秘钥
*/
public func cryptKey(): String

/*
* 重置cryptKey加密密钥
* 
* 参数 - cryptKey 新的秘钥
* 返回值 - Bool  返回是否重置成功
*/
public func reKey(cryptKey: String): Bool

/*
* 检查是否被改了秘钥，如果被改了，那么重置加密秘钥
* 
* 参数 - cryptKey 需要判断的秘钥
* 返回值 - Unit
*/
public func checkReSetCryptKey(cryptKey: String): Unit
```

#### 14.2 示例

```
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from mmkv4cj import mmkv.*
from std import collection.*
from std import format.*

from std import core.*


public func checkReSetCryptKey_test00(kv:MMKV): Bool {

    kv.checkReSetCryptKey("") // nothing to do
    kv.checkReSetCryptKey("rekeyrekey") // "setting new aes key"
    var reKey_kvStr1: String = kv.cryptKey()
    var s0 = String("rekeyrekey")
    if (reKey_kvStr1 != s0) {
        return false
    }
    kv.checkReSetCryptKey("rekeyrekey") // nothing to do
    return true
}

public func checkReSetCryptKey_test01(kv:MMKV): Bool {

    
    kv.checkReSetCryptKey("") // "reset aes key"
    
    var reKey_kvStr0: String = kv.cryptKey()
    var s0 = String("")
    if (reKey_kvStr0 != s0) {
        return false
    }
    kv.checkReSetCryptKey("XXXxxxrekey")

    var reKey_kvStr1: String = kv.cryptKey()
    var s1 = String("XXXxxxrekey")
    if (reKey_kvStr1 != s1) {
        
        return false
    }
    return true
}

main(): Int64 {
    var ret = 0
    MMKV.initializeMMKV("rootdirreKey")

    var kv0: MMKV = MMKV.mmkvWithID("testcheckReSetCryptKey00")
    if (checkReSetCryptKey_test00(kv0) != true) {
        return -1
    }
    var kv1: MMKV = MMKV.mmkvWithID("tescheckReSetCryptKey01", 1, "checkKeyXXXX")
    if (checkReSetCryptKey_test01(kv1) != true) {
        return -1
    }
    return ret
}
```

运行结果如下：

```
return 0
```

### 