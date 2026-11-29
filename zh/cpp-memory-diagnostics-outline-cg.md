# C/C++ 双模式内存诊断体系：设计大纲

## 1. 设计目标

- 不改变 C/C++ 语言语义。
- 不改变指针表示、对象布局、`sizeof` 和 ABI。
- 不要求修改业务源码。
- 通过编译器插桩与运行时元数据实现内存诊断。
- 兼顾诊断覆盖率与原生执行效率。

## 2. 总体架构

### 2.1 双模式编译
- Diagnostic Mode：启用诊断插桩。
- Native Mode：关闭诊断插桩。

### 2.2 双运行时
- Diagnostic Runtime
- Native Runtime

### 2.3 与 Debug / Release 的关系
- 编译模式与构建配置分离。
- 同一源码支持不同组合。

## 3. 统一对象模型

### 3.1 对象类型
- Heap
- Stack
- Global
- Static

### 3.2 对象身份
- Object ID
- 地址复用
- Generation Counter

### 3.3 对象元数据
- Base Address
- Size
- Site
- Free Site
- Storage Class
- State

### 3.4 对象生命周期
- ALLOCATED
- FREED
- QUARANTINED
- RECLAIMED

## 4. 指针追踪系统

### 4.1 Pointer Metadata
- Object ID
- Offset

### 4.2 Pointer Shadow
- 指针存储位置与元数据的映射。
- 寄存器和临时指针值的元数据传播。
- 内存中指针的元数据维护。

### 4.3 指针传播
- 赋值
- 偏移
- 函数参数传递
- 函数返回
- 指针字段读写
- 指针存储

### 4.4 指针来源丢失
- 整数与指针转换
- 内联汇编
- 外部未插桩代码
- 元数据恢复与警告

## 5. 内存操作同步

### 5.1 基本操作
- 指针赋值
- 结构体赋值
- 数组复制

### 5.2 内存函数
- memcpy
- memmove
- memset

### 5.3 特殊情况
- 部分覆盖
- 指针存储区域失效
- 外部函数修改
- 并发修改

## 6. 内存访问诊断

### 6.1 对象关联查询
- Pointer Metadata → Object ID
- Object ID → Object Metadata

### 6.2 边界检查
- 对象基地址
- 指针偏移
- 访问长度

### 6.3 生命周期检查
- Use After Free
- Use After Return
- 非法访问
- 重复释放
- 非法释放

### 6.4 初始化状态检查
- 未初始化读取
- 可选 Memory Shadow

## 7. 存储类型支持

### 7.1 Heap
- malloc/calloc/realloc/free
- new/delete
- 对象登记与释放
- 泄漏检测

### 7.2 Stack
- 局部变量
- 作用域生命周期
- 函数返回
- VLA 与 alloca
- 递归调用

### 7.3 Global / Static
- 对象登记
- 静态存储期
- 模块加载与卸载

## 8. C++ 对象模型支持

- 构造与析构
- placement new
- 对象存储复用
- 继承与多态
- 基类和派生类子对象
- 临时对象
- 异常展开
- 容器与迭代器
- 自定义分配器

## 9. 运行时数据结构

### 9.1 Object Table
对象身份与生命周期索引。

### 9.2 Pointer Shadow Table
指针存储位置与 Pointer Metadata 的映射。

### 9.3 Memory Shadow（待定）
内存有效性和初始化状态等辅助信息。

### 9.4 Site Table
源码位置与 Site ID 的映射。

## 10. 并发机制

- Object Table 并发访问
- Pointer Shadow 并发访问
- 原子指针
- 并发释放与访问
- 线程退出与栈对象生命周期
- 元数据一致性

## 11. 编译器与运行时集成

- LLVM/Clang 插桩框架
- IR 指针追踪
- 元数据传播
- 运行时接口
- 外部函数适配
- 第三方库兼容
- 错误报告与源码定位

## 12. 错误报告

- 错误类型
- 对象身份
- 对象大小与边界
- Site
- Free Site
- Access Site
- 指针来源丢失警告
- 报告格式与调用栈

## 13. 与现有工具的关系

- AddressSanitizer
- MemorySanitizer
- UndefinedBehaviorSanitizer
- LeakSanitizer
- Clang Lifetime Safety
- LLVM compiler-rt

评估机制复用与功能互补。

## 14. 实现路线

1. LLVM 插桩原型与双模式构建。
2. Object Table 与 Heap 生命周期追踪。
3. Pointer Metadata 与 Pointer Shadow。
4. 指针传播和内存操作同步。
5. 基本内存访问检查。
6. Stack、Global、Static 支持。
7. C++ 对象生命周期支持。
8. 多线程支持。
9. 性能、兼容性与覆盖率优化。

## 15. 测试与评估

- 错误检出率
- 误报率
- 定位精度
- 指针传播覆盖率
- 语言特性覆盖率
- 执行开销
- 内存开销
- 原生模式残留开销
- 工具链兼容性

## 16. TODO

集中管理：
- 设计待定事项
- 技术验证事项
- 工程实现事项

优先验证 Pointer Shadow、Object Table 和双模式编译这三个核心环节。
