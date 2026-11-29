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

---

# 一、 核心机制补全（填补设计盲区）

## 1. 在 4.1 Pointer Metadata 与 4.2 Pointer Shadow 中引入“指针值快照（Expected Pointer）”

- 现状问题：大纲在 5.3 提到了“部分覆盖（Partial Overwrite）”和“外部函数修改”，但 4.1 的元数据只有 Object ID 和 Offset。如果用字节操作改写了指针的某几个字节，或者未插桩的第三方库覆盖了内存里的指针，常规同步机制无法感知，会导致读取到陈旧的元数据。
- 修改建议：
  1。在 Pointer Metadata（或 Pointer Shadow 条目）中增加 Expected Address（预期指针地址） 字段。
  1. 引入惰性失效（Lazy Invalidation）策略：指针被字节级覆盖或外部修改时，无需在写入端费力同步清理 Shadow；只需在指针加载（Load）或解引用时比对 Actual_Ptr == Expected_Address。一旦不一致，立即判定元数据已失效，按“来源丢失”降级处理。

## 2. 在 8. C++ 对象模型支持 中明确“子对象检查边界”

- 现状问题：列出了“基类和派生类子对象”、“placement new”、“容器与迭代器”，但没有界定检查粒度（Granularity）。如果为每个成员变量都分配 Object ID，内存和性能开销会直接爆炸。
- 修改建议：
  1. 明确采用 “物理分配块为基本 Object ID + 静态类型收窄（Bounds Narrowing）” 的混合策略。
	1. 新增小节 8.1 检查粒度与子对象边界：规定 Object Table 只管理独立的内存分配单元（Heap 块、独立栈变量、Global 变量）；当通过指针访问结构体成员或派生类子对象时，由编译器在寄存器传播阶段动态收窄 Offset 的合法区间，不额外注册子对象 ID。

## 3. 强化 10. 并发机制 的具体一致性模型

• 现状问题：只列了“并发访问”、“原子指针”、“元数据一致性”等名词，但指针写入与 Shadow 写入天然不是原子的。
• 修改建议：
	• 明确提出 乐观无锁校验（Optimistic Lock-Free Validation） 或 SeqLock（序列锁）机制：在 Pointer Shadow 条目中嵌入版本位/校验位，读取端采用“先读指针 → 读 Shadow → 校验指针与版本一致性”的流程，避免在高频指针读写路径上引入重型互斥锁。

二、 结构精简与职责收敛（避免过度设计）


1. 砍掉或剥离 6.4 初始化状态检查 与 9.3 Memory Shadow

• 现状问题：大纲把未初始化读取（UMR）和 Memory Shadow（待定）也塞了进来。这属于 MemorySanitizer (MSan) 的领域，需要按位（Bit）级跟踪内存状态，与本体系的指针（Word）级跟踪架构完全正交。硬塞进来会让内存开销翻倍（Shadow 内存膨胀），且大幅拖慢原型进度。
• 修改建议：
	• 直接移除 6.4 和 9.3，在 13. 与现有工具的关系 中明确声明：本体系专注解决“空间越界（Spatial）”与“时间生命周期（Temporal）”问题，未初始化内存检测交由 MSan 或编译器静态警告处理。

2. 合并 5. 内存操作同步 到 4. 指针追踪系统

• 现状问题：4.3 指针传播 讲了赋值和读写，5. 内存操作同步 又单独列了一章讲指针赋值、结构体赋值、memcpy。这两者在底层实现上是同一件事（即指针在内存中的搬运与失效）。
• 修改建议：
	• 将第 5 章合并为第 4 章下的 4.4 块内存操作与批量同步（memcpy/memmove/结构体赋值），逻辑更紧凑，减少概念冗余。

三、 调整实现路线（第 14 节）与第 1 节目标


1. 修正第 1 节的理想化表述

• 修改建议：将 1. 设计目标 中的“不改变 C/C++ 语言语义”微调为 “保持合法 C/C++ 程序的语言语义（仅拦截未定义行为 UB）”；同时增加一条核心非功能目标：“确定性隔离（Deterministic Quarantine）：延迟释放内存复用，确保时间维度 UAF 100% 转化为 ID 失效”。

2. 重排 14. 实现路线（尽早暴露核心风险）

• 现状问题：目前的路线把 Stack / Global 放在第 6 步，把 多线程 放在第 8 步，把 性能优化 放在最后第 9 步。如果到第 8 步才考虑多线程，前面设计的 Pointer Shadow Table 布局大概率要推倒重来。
• 修改建议（按风险前置原则重排）：
	1. Phase 1：最小闭环原型（双模式构建 + Object Table + 仅针对 Heap 的元数据创建与检查）。
	2. Phase 2：指针传播与惰性失效（寄存器传播 + Pointer Shadow + 含 Expected Address 校验的批量内存操作同步）。
	3. Phase 3：静态冗余消除优化（提前介入！引入支配树与逃逸分析，剔除局部安全指针的插桩，验证基础开销是否可控）。
	4. Phase 4：全存储期与 C++ 支持（Stack 作用域生命周期、Global、构造/析构、placement new）。
	5. Phase 5：并发安全与外部库兼容（多线程无锁 Shadow 同步、未插桩外部库边界的指针来源降级处理）。

附：可直接替换的修订版核心章节示例（第 4 & 14 节）

如果你需要直接更新仓库里的 Markdown 文件，可以参考以下精简后的结构片段：
markdown
## 4. 指针追踪与同步系统

### 4.1 Pointer Metadata（含惰性校验）
- Object ID（全局唯一对象标识，含 Generation）
- Offset（相对对象基地址的字节偏移）
- Expected Address（指针值快照，用于惰性校验外部修改与部分覆盖）

### 4.2 Pointer Shadow 映射
- 内存地址到 Pointer Metadata 的映射表（按指针对齐粒度索引）
- 寄存器/SSA 值的元数据伴随传播（LLVM IR 层面）

### 4.3 传播、批量搬运与惰性失效
- 标量传播：赋值、指针算术、函数传参/返回
- 批量内存同步：结构体拷贝、memcpy / memmove 时的 Shadow 区间复制
- 惰性失效机制：发生部分字节覆盖、memset 或外部未插桩库修改时，不强制同步清理 Shadow；在指针加载时校验 Actual_Ptr == Expected_Address，不匹配则自动降级为“来源丢失”
Use code with caution.
我可以为你提供以下进一步的协助：
• 直接生成一份完整的修订版 cpp-memory-diagnostics-outline-cg.md Markdown 文档供你替换提交
• 针对修订后的 Pointer Shadow Table（含 Expected Address 与并发版本位），设计具体的内存布局与查找算法
Try without personalization
