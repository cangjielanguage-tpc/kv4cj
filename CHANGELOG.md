# V1.0.3
适配cangjie-1.0.0

# V1.0.2
适配cangjie-0.60.5

# V1.0.1
适配cangjie-0.58.3

# V1.0.0

- 存取key-value值
  - 存储XXX类型的key-value值
  - 读取XXX类型的key-value值
- 清理删除关闭操作
  - 根据键值删除值，多个操作
  - 根据键值删除值，单个操作
  - 删除所有key-value对
  - 裁剪内存块
  - 关闭实例，实例在不久的将来不再需要，则调用此方法
  - 同步内容，内存映射文件的方式将修改的内容同步到硬盘之上
  - 同步内容，内存映射文件的方式将修改的内容同步到硬盘之上
  - 清理内存缓存，如果面临内存警告，调用这个方法。任何对实例的后续调用将再次从file中加载所有key-value
  - 销毁mmkv
- 获取内存相关信息
  - 获取内存分页大小
- 获取mmkv根路径
- 检测MMKV文件是否有效
- 存取key-value值
  - 开辟内存空间
  - 地址从整型转换为CPointer型
  - 释放内存空间
  - 按key获取值并写到ptr内存，返回写入的大小
- 加密key-value
  - 获取加密密钥
  - 重置加密密钥，并用新秘钥重置mmkv实例
  - 重置加密密钥，不修改mmkv实例中已保存内容
- 获取内存相关信息
  - 键值的实际大小
  - 判断是否存在这个key-value
  - 返回key-value的数量
  - 获取总共的内存大小，文件大小
  - 获取实际使用大小
  - 获取所有的key
  - 获取m_mmapID
- 上锁解锁
  - 锁定MMKV实例
  - 解锁MMKV实例
  - 尝试锁定MMKV实例
- 备份和恢复mmkv实例
  - 从srcDir备份一个MMKV实例到dstDir
  - 将一个MMKV实例从srcDir恢复到dstDir
  - 从srcDir备份所有MMKV实例到dstDir
  - 将所有MMKV实例从srcDir恢复到dstDir
- 手动检查进程更改mmkv实例
- log打印处理
  - 设置log打印等级
  - 注册MMKV日志函数
  - 注销MMKV日志函数
