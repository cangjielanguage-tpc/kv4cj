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

### 1. 全局变量

```
public type MMKVLogLevel = Int32
public let MMKVLogDebug: MMKVLogLevel = 0 // not available for release/product build
public let MMKVLogInfo: MMKVLogLevel = 1  // default level
public let MMKVLogWarning: MMKVLogLevel = 2
public let MMKVLogError: MMKVLogLevel = 3
public let MMKVLogNone: MMKVLogLevel = 4 // special level used to disable all log messages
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
public static func mmkvWithID(mmapID: String, mode: UInt32, cryptKey: String, rootPath: String): MMKV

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
public static func mmkvWithID(mmapID: String, mode: UInt32, cryptKey: String): MMKV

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
public static func mmkvWithID(mmapID: String, mode: UInt32): MMKV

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



### 7  获取内存分页大小

#### 7.1 主要接口

```
/*
* 获取内存分页大小
* 
* 返回值 - Int64
*/
public static func pageSize(): Int64
```

#### 7.2 示例

```
from mmkv4cj import mmkv.*

main(): Unit {
    MMKV.initializeMMKV("rootdir")
    var kv = MMKV.mmkvWithID("test")
    println(MMKV.pageSize())
}
```

运行结果如下：

```
4096
```

