<div align="center">
<h1>mmkv4cj</h1>
</div>

<p align="center">
<img alt="" src="https://img.shields.io/badge/release-v0.0.1-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/build-pass-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjc-v0.38.2-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjcov-97.7%25-red" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/project-open-brightgreen" style="display: inline-block;" />
</p>

## 介绍

MMKV 是一个基于 mmap 的高性能 key-value 存储库，主要用于解决 SharedPreferences 存储性能和容量受限的问题

### 特性

- 🚀 特性1

  提供MMKV初始化接口

- 🚀 特性2

  加密key-value

- 💪 特性3

  存取key-value值

- 🛠️ 特性4

  获取内存相关信息

- 🌍 特性5

  清理删除关闭

- 💡  特性6

  上锁解锁

- 🚀 特性1

  获取mmkv根路径

- 🚀 特性2

  备份和恢复mmkv实例

- 💪 特性3

  内容更改和故障处理

- 🛠️ 特性4

  log打印处理

- 🌍 特性5

  检测MMKV文件是否有效


## 软件架构

### 源码目录

```shell
.
├─ doc
│  ├─ assets
│  ├─ cjcov
│  ├─ design.md
│  └─ feature_api.md
├─ mmkv_cpp
│  ├─ include
│  │  ├─ MemoryFile.h
│  │  ├─ MMBuffer.h
│  │  ├─ MMKV.h
│  │  ├─ MMKVLog.h
│  │  └─ MMKVPredef.h
│  └─ native-mmkv.cpp
├─ README.md
├─ src
│  └─ mmkv
│     ├─ mmkv.cj
│     ├─ MMKVHandler.cj
│     ├─ native.cj
│     └─ util.cj
└─ test
   ├─ HLT
   └─ LLT
```

- `doc`  文档目录，用于存放设计、API接口等文档
- `mmkv_cpp` `native`接口封装
- `src`  源码目录
- `test` 测试目录

### 接口说明

主要类和函数接口说明详见 [API](./doc/feature_api.md)


## 使用说明

### 编译构建

前提：参考 https://github.com/Tencent/MMKV 官网安装 `MMKV`，版本为 `V1.2.15`。

#### **MMKV编译**

进入MMKV/Core目录，在Linux中执行以下命令

```shell
var=`awk '/add_library.*/{print NR}' CMakeLists.txt` && sed -i ''"$var"',/STATIC/{s/STATIC/SHARED/}' CMakeLists.txt
```

1. linux x86_64 编译

   进入MMKV/Core目录，执行下面语句

   ```shell
   cmake -DCMAKE_BUILD_TYPE=Release
   make
   ```

#### **mmkv4cj编译**

1. linux x86_64 编译

   将上面生成文件 `libcore.so`，放入根目录的 `lib` 文件夹下，之后执行

   ```shell
   ./build_linux.sh
   ```

### 功能示例

#### initializeMMKV功能示例

功能示例描：设定 MMKV 的根目录

示例代码如下：

```cangjie
from mmkv4cj import mmkv.*

main() {
	MMKV.initializeMMKV("rootdir")
	return 0
}
```

执行结果如下：

```shell
0
```

#### defaultMMKV功能示例

功能示例描述：创建全局的实例

示例代码如下：

```cangjie
from mmkv4cj import mmkv.*

main() {
	MMKV.initializeMMKV("rootdir")
	var mmkv = MMKV.defaultMMKV()
	return 0
}
```

执行结果如下：

```shell
0
```

#### mmkvWithID功能示例

功能示例描述：创建自己的实例

示例代码如下：

```cangjie
from mmkv4cj import mmkv.*

main() {
	MMKV.initializeMMKV("rootdir")
	var mmkv = MMKV.mmkvWithID("MyID")
	return 0
}
```

执行结果如下：

```shell
0
```

#### 存取key-value

功能示例描述：存取key-value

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

## 开源协议

MMKV is published under the BSD 3-Clause license. For details check out the [LICENSE](./LICENSE).

## 参与贡献

欢迎给我们提交PR，欢迎给我们提交Issue，欢迎参与任何形式的贡献。