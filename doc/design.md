# mmkv库设计说明

## 1. 需求场景分析

1)	需求背景：MMKV 是基于 mmap 内存映射的 key-value 组件，操作 key-value组件，增删查改
2)	需求价值：MMKV 是一个基于 mmap 的高性能 key-value 存储库，主要用于解决 Android 平台上 SharedPreferences 存储性能和容量受限的问题

## 2. 三方库对外提供特性

1. 提供MMKV初始化接口
2. 加密key-value
3. 存取key-value值
4. 获取内存相关信息
5. 清理删除关闭
6. 上锁解锁
7. 获取mmkv根路径
8. 备份和恢复mmkv实例、
9. 内容更改和故障处理
10. log打印处理
11. 检测MMKV文件是否有效

## 3. License分析

Apache License 2.0

| Permissions    | Limitations   |
| -------------- | ------------- |
| Commercial use | Trademark use |
| Modification   | Liability     |
| Distribution   | Warranty      |
| Patent use     |               |
| Private use    |               |

## 4. 依赖分析

cangjie 标准库依赖

```
from crypto import crypto.SecureRandom
from std import log.*
from std import random.*
from serialization import serialization.*
from std import core.Comparator
```

其他三方库依赖

    from cryptocj import md5cj.*
    from cryptocj import sha1cj.*
    from protobuf-cj import protobuf-cj.*

## 5. 代码量（不计算用例/注释）

​    3500

## 6. 特性设计文档

![uuid_design](C:\Users\Administrator\Desktop\四期\三方库调研\三方库调研\uuid_design.PNG)

### 6.1  提供MMKV初始化接口

#### 6.1.1 特性介绍

​	1、提供MMKV初始化接口

​	2、通用用途实例

​	3、通过一个ID设置一个mmkv序列

​	4、获取mmap默认size



#### 6.1.2 实现方案

```
/*
* 提供MMKV初始化接口，设定 MMKV 的根目录，在获取任何MMKV实例之前调用此函数
* 
* 参数 - rootDir mmkv目录
* 参数 - logLevel log等级 默认MMKVLogInfo
* 
* 返回值 - Unit
*/
public static func initializeMMKV(rootDir: String, logLevel!: Int32 = MMKVLogInfo): Unit

/*
* 全局的实例  MMKV_SINGLE_PROCESS: UInt32 = 0x1
*let MMKV_MULTI_PROCESS: UInt32 = 0x2  这两种模式
*
* 
* 参数 - mode mmkv 模式 
* 参数 - cryptKey 加密秘钥 
* 
* 返回值 - MMKV
*/
public static func defaultMMKV(mode: UInt32, cryptKey: String): MMKV

/*
* 全局的实例
* 
* 参数 - mode mmkv 模式 
* 
* 返回值 - MMKV
*/
public static func defaultMMKV(mode: UInt32): MMKV

/*
* 全局的实例  mode mmkv 模式 默认MMKV_SINGLE_PROCESS
* 
* 返回值 - MMKV
*/
public static func defaultMMKV(): MMKV

/*
* 创建自己实例，设置key-value序列
* 
* 参数 - mmapID 
* 参数 - mode mmkv 模式 
* 参数 - cryptKey 加密秘钥 
* 参数 - rootPath mmkv路径 
* 
* 返回值 - MMKV
*/
public static func mmkvWithID(mmapID: String, mode: UInt32, cryptKey: String, rootPath: String): MMKV

/*
* 创建自己实例，设置key-value序列
* 
* 参数 - mmapID 
* 参数 - mode mmkv 模式 
* 参数 - cryptKey 加密秘钥 
* 
* 返回值 - MMKV
*/
public static func mmkvWithID(mmapID: String, mode: UInt32, cryptKey: String): MMKV

/*
* 创建自己实例，设置key-value序列
* 
* 参数 - mmapID 
* 参数 - mode mmkv 模式 
* 
* 返回值 - MMKV
*/
public static func mmkvWithID(mmapID: String, mode: UInt32): MMKV

/*
* 创建自己实例，设置key-value序列
* 
* 参数 - mmapID 
* 
* 返回值 - MMKV
*/
public static func mmkvWithID(mmapID: String): MMKV

/*
* 获取mmkv mmap size
* 
* 返回值 - UIntNative
*/
public func pageSize(): UIntNative

```

### 6.2 SR 加密key-value

#### 6.2.1 特性介绍

对key-value加密

#### 6.2.3 实现方案

```
/*
* 纯文本转换为加密文本，反之亦然，cryptKey为空
* 
* 返回值 - Cstring
*/
public func cryptKey(): Cstring

/*
* 重置cryptKey(不会加密或解密任何东西)，可以用不同的cryptKey来改变现有的crypt key
* 
* 参数 - cryptKey 加密秘钥 
* 
* 返回值 - bool
*/
public func reKey(cryptKey: Cstring): bool

/*
* 检查是否被改了秘钥，比如被其他进程
* 
* 参数 - cryptKey 加密秘钥 
* 
* 返回值 - Unit
*/
public func checkReSetCryptKey(cryptKey: Cpoint<Ctring>: Unit
```
### 6.3 存取key-value值

#### 6.3.1 特性介绍

存储key-value值, 读取key-value值

#### 6.3.2  实现方案

```
/*
* 存储bool类型的key-value值
* 
* 参数 - value
* 参数 - key
*
* 返回值 - bool
*/
public func set(key: String, value: Bool): Bool

/*
* 存储Int32类型的key-value值
* 
* 参数 - value
* 参数 - key
*
* 返回值 - bool
*/
public func set(key: String, value: Int32): Bool

/*
* 存储UInt32类型的key-value值
* 
* 参数 - value
* 参数 - key
*
* 返回值 - bool
*/
public func set(key: String, value: UInt32): Bool

/*
* 存储bool类型的key-value值
* 
* 参数 - value
* 参数 - key
*
* 返回值 - bool
*/
public func set(key: String, value: Int64): Bool

/*
* 存储UInt64类型的key-value值
* 
* 参数 - value
* 参数 - key
*
* 返回值 - bool
*/
public func set(key: String, value: UInt64): Bool

/*
* 存储Float32类型的key-value值
* 
* 参数 - value
* 参数 - key
*
* 返回值 - bool
*/
public func set(key: String, value: Float32): Bool

/*
* 存储Float64类型的key-value值
* 
* 参数 - value
* 参数 - key
*
* 返回值 - bool
*/
public func set(key: String, value: Float64): Bool

/*
* 存储Cstring类型的key-value值
* 
* 参数 - value
* 参数 - key
*
* 返回值 - bool
*/
public func set(key: String, value: String): Bool

/*
* 存储Array<Cstring>类型的key-value值
* 
* 参数 - value
* 参数 - key
*
* 返回值 - bool
*/
public func set(value: Array<Cstring>, key: String): bool

/*
* 读取bool类型的key-value值
* 
* 参数 - key
* 参数 - defaultValue 默认返回值 默认false
*
* 返回值 - bool
*/
public func getBool(key: String, defaultValue!: Bool = false): Bool

/*
* 读取Int32类型的key-value值
* 
* 参数 - key
* 参数 - defaultValue 默认返回值 默认0
*
* 返回值 - Int32
*/
public func getInt32(key: String, defaultValue!: Int32 = 0): Int32

/*
* 读取UInt32类型的key-value值
* 
* 参数 - key
* 参数 - defaultValue 默认返回值 默认0
*
* 返回值 - UInt32
*/
public func getUInt32(key: String, defaultValue!: UInt32 = 0): UInt32

/*
* 读取Int64类型的key-value值
* 
* 参数 - key
* 参数 - defaultValue 默认返回值 默认0
*
* 返回值 - Int64
*/
public func getInt64(key: String, defaultValue!: Int64 = 0): Int64

/*
* 读取UInt64类型的key-value值
* 
* 参数 - key
* 参数 - defaultValue 默认返回值 默认0
*
* 返回值 - UInt64
*/
public func getUInt64(key: String, defaultValue!: UInt64 = 0): UInt64

/*
* 读取Float32类型的key-value值
* 
* 参数 - key
* 参数 - defaultValue 默认返回值 默认0
*
* 返回值 - Float32
*/
public func getFloat32(key: String, defaultValue!: Float32 = 0.0): Float32

/*
* 读取Float64类型的key-value值
* 
* 参数 - key
* 参数 - defaultValue 默认返回值 默认0
*
* 返回值 - Float64
*/
public func getFloat64(key: String, defaultValue!: Float64 = 0.0): Float64

/*
* 读取Cstring类型的key-value值
* 
* 参数 - key
* 参数 - defaultValue 默认值
*
* 返回值 - CString
*/
public func getString(key: String, defaultValue: String): CString

/*
* 读取Cstring类型的key-value值 无默认值
* 
* 参数 - key
*
* 返回值 - CString
*/
public func getString(key: String): CString

/*
* 读取Array<Cstring>类型的key-value值
* 
* 参数 - key
* 参数 - result 存放读取的值
*
* 返回值 - bool
*/
public func getVector(key: String, result: Array<Cstring>): bool

/*
* 按key获取值并写到ptr内存，返回写入的大小
* 
* 参数 - key
* 参数 - ptr 写入的地址
* 参数 - size 写入的大小
*
* 返回值 - Float64
*/
public func writeValueToBuffer(key: String, ptr: Cpoint<Unit>, size: Int32): Int32


```

### 6.4  获取内存相关信息

#### 6.4.1 特性介绍

获取内存相关信息

#### 6.4.2  实现方案

```

/*
* 获取某键值的实际大小消耗
* 
* 参数 - key
* 参数 - actualSize 是否存在实际大小
*
* 返回值 - UIntNative
*/
public func getValueSize(key: MMKVKey_t, actualSize: bool): UIntNative

/*
* 判断是否存在这个key-value
* 
* 参数 - key
*
* 返回值 - bool
*/
public func containsKey(MMKVKey_t key): bool

/*
* 返回key-value的数量
* 
* 返回值 - UIntNative
*/
public func count(): UIntNative

/*
* 获取总共的内存大小，文件大小
* 
* 返回值 - UIntNative
*/
public func totalSize(): UIntNative

/*
* 获取实际使用大小
* 
* 返回值 - UIntNative
*/
public func actualSize(): UIntNative

/*
* 获取所有的key
* 
* 返回值 - Array<Cstring>
*/
public func allKeys(): Array<Cstring>

/*
* 获取m_mmapID
* 
* 返回值 - Cstring
*/
public func &mmapID(): Cstring

```

### 6.5 清理删除关闭操作

#### 6.5.1 特性介绍

清理删除关闭操作

#### 6.5.2  实现方案

```
/*
* 根据键值删除值，多个操作
* 
* 参数 - arrKeys 需要删除的key
*
* 返回值 - Unit
*/
public func removeValuesForKeys(arrKeys: Array<Cstring>): Unit

/*
* 根据键值删除值，单个操作
* 
* 参数 - key 需要删除的key
*
* 返回值 - Unit
*/
public func removeValueForKey(MMKVKey_t key): Unit

/*
* 删除所有key-value对, 删除键值后MMKV的大小不会减小
* 
* 返回值 - Unit
*/
public func clearAll(): Unit

/*
* 裁剪内存块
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
* 参数 - flag 同步标志位 默认MMKV_SYNC
*
* 返回值 - Unit
*/
public func sync(flag: SyncFlag): Unit

/*
* 销毁mmkv,应用终止时调用
* 
* 返回值 - Unit
*/
public static func onExit(): Unit


```

### 6.6 上锁解锁

#### 6.6.1 特性介绍

多线程操作下，内存块上锁和解锁， 获得单独访问权

#### 6.6.2  实现方案

```
/*
* 阻塞锁住文件内存块
* 
* 返回值 - Unit
*/
public static func lock(): Unit

/*
* 解锁文件内存块
* 
* 返回值 - Unit
*/
public static func unlock(): Unit

/*
* 非阻塞锁住文件内存块
* 
* 返回值 - bool 上锁失败则返回FALSE
*/
public static func lock(): bool


```


### 6.7获取mmkv根路径

#### 6.7.1 特性介绍

获取mmkv根路径

#### 6.7.2  实现方案

```
/*
* 获取mmkv根路径
* 
* 返回值 - MMKVPath_t 
*/
publlic static func getRootDir(): MMKVPath_t
```


### 6.8 备份和恢复mmkv实例

#### 6.8.1 特性介绍

1.从srcDir备份MMKV实例到dstDir
2.将MMKV实例从srcDir恢复到dstDir

#### 6.8.2  实现方案

```
/*
* 从srcDir备份一个MMKV实例到dstDir
* 
* 参数 - mmapID
* 参数 - dstDir 目标地址目录
* 参数 - srcDir 源地址目录 默认为空nullptr
* 
* 返回值 - bool
*/
public static func backupOneToDirectory(mmapID: Ctring, dstDir: MMKVPath_t, srcDir: Cpoint<MMKVPath_t>): bool

/*
* 将一个MMKV实例从srcDir恢复到dstDir
* 
* 参数 - mmapID
* 参数 - srcDir 源地址目录
* 参数 - dstDir 目标地址目录 默认为空nullptr
* 
* 返回值 - bool
*/
public static func restoreOneFromDirectory(mmapID: Ctring, srcDir: MMKVPath_t, dstDir: Cpoint<MMKVPath_t>): bool

/*
* 从srcDir备份所有MMKV实例到dstDir
* 
* 参数 - dstDir 目标地址目录
* 参数 - srcDir 源地址目录 默认为空nullptr
* 
* 返回值 - UIntNative key-value数量
*/
public static func backupAllToDirectory(dstDir: MMKVPath_t, srcDir: Cpoint<MMKVPath_t>): UIntNative

/*
* 将所有MMKV实例从srcDir恢复到dstDir
* 
* 参数 - srcDir 源地址目录
* 参数 - dstDir 目标地址目录 默认为空nullptr
* 
* 返回值 - UIntNative key-value数量
*/
public static func restoreAllFromDirectory(srcDir: MMKVPath_t, dstDir: Cpoint<MMKVPath_t>): UIntNative
```


### 6.9 内容更改和故障处理

#### 6.9.1 特性介绍

1.当内容被其他进程改变时
2.MMKV在故障时处理

#### 6.9.2  实现方案

```
/*
* 检查内容是否被其他进程更改,打印log，并通知内容更改处理程序
* 
* 返回值 - Unit
*/
public func checkContentChanged(): Unit

/*
* 内容更改处理程序，当内容被其他进程改变时，调用handle处理程序
* 
* 参数 - handler 处理程序
* 
* 返回值 - Unit
*/
public static func registerContentChangeHandler(handler: ContentChangeHandler): Unit

/*
* 当内容被其他进程改变时，不做处理
* 
* 返回值 - Unit
*/
public static func unRegisterContentChangeHandler(): Unit

/*
* 故障处理程序，当发生故障时，调用handle处理程序。默认情况下，MMKV将在故障时丢弃所有数据
* 
* 参数 - handler 处理程序
* 
* 返回值 - Unit
*/
public static func registerErrorHandler(handler: ErrorHandler): Unit

/*
* 当出现故障时，不做处理
* 
* 返回值 - Unit
*/
public static func unRegisterErrorHandler(): Unit

```


### 6.10 log打印处理

#### 6.10.1 特性介绍

log打印处理

#### 6.10.2  实现方案

```
/*
* 设置log打印等级
* 
* 参数 - level 设置等级
* 
* 返回值 - Unit
*/
public static func setLogLevel(level: MMKVLogLevel): Unit

/*
* 默认情况下MMKV将打印日志到控制台，实现这个方法重定向MMKV的日志
* 
* 参数 - level 设置等级
* 
* 返回值 - Unit
*/
public static func registerLogHandler(handler: LogHandler): Unit

/*
* 默认MMKV将打印日志到控制台
* 
* 返回值 - Unit
*/
public static func unRegisterLogHandler(): Unit
```

### 6.11 检测MMKV文件是否有效

#### 6.11.1 特性介绍

检测MMKV文件是否有效

#### 6.11.2 实现方案

```

/*
* 检测MMKV文件是否有效.不要用这个来检查实例是否存在
* 
* 参数 - mmapID 内存块ID
* 参数 - relatePath 文件路径
* 返回值 - Unit
*/
public static func isFileValid(mmapID: Cstring, relatePath: Cpoint<MMKVPath_t>): bool
```

### 6.12 Android独有接口

#### 6.12.1 特性介绍

1. malloc一个buff
2. free一个buff
3. 检查进程模式
4. 获取ASHMEM为此使用文件描述符（ashmemFD），而MMKV使用键值存储方法来存储数据
5. 获取ashmem区域元数据的文件描述符，其中包含ashmem区的大小、用户数量和其他元数据
6. 通过AshmemFD创建mmkv实例

#### 6.12.2 实现方案

```
/*
* malloc一个buff
* 
* 参数 - size 需要开辟内存的大小
*
* 返回值 - UInt64
*/
public func createNB(size: UIntNative): UInt64

/*
* free一个buff
* 
* 参数 - size 需要开辟内存的大小
* 参数 - addr 地址
* 
* 返回值 - Unit
*/
public func createNB(size: UIntNative, addr: UInt64): Unit

/*
* 查看进程模式
*
* 返回值 - bool
*/
public func checkProcessMode(): bool

/*
* 获取ASHMEM为此使用文件描述符（ashmemFD），而MMKV使用键值存储方法来存储数据
*
* 返回值 - Int32
*/
public func ashmemFD(): Int32

/*
* 获取ashmem区域元数据的文件描述符，其中包含ashmem区的大小、用户数量和其他元数据
*
* 返回值 - Int32
*/
public func ashmemMetaFD(): Int32

/*
* 通过AshmemFD创建mmkv实例
* 
* 参数 - mmapID 内存ID
* 参数 - fd
* 参数 - metaFD
* 参数 - 秘钥
* 
* 返回值 - Unit
*/
public func mmkvWithAshmemFD(mmapID: Cstring, fd: Int32, metaFD: Int32, cryptKey: Cpoint<Cstring>): Cpoint<MMKV>

```

