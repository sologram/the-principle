# C/C++ 双模式内存诊断体系方案大纲（重构版）

## 1. 核心目标与设计哲学

- 零语言侵入：不改变 C/C++ 语法、对象布局、sizeof 结果、指针宽度（保持 64-bit）及二进制接口（ABI）。
- 双模式与双运行时：
  1. 诊断模式（Diagnostic Mode）：启用编译器轻量插桩与诊断运行时，利用指针高位标签与紧凑对象能力表实现全生命周期监控。
  2. 原生模式（Native Mode）：完全关闭诊断逻辑，链接标准运行时，实现零额外开销。
- 以数据流代替影子同步：放弃高复杂度的外置 Pointer Shadow Table，将身份标签（Tag）直接编码进原生指针高位，使元数据随指针拷贝、结构体赋值、网络/库透传自然流动。

## 2. 指针编码与硬件适配层（Pointer Encoding Layer）

- 64-bit 指针位布局：
1. [63:48] 16-bit 世代标签（Generation Tag）：存储对象身份或栈帧世代编号（0x0000 保留给外部未追踪指针或内核指针，0xFFFF 保留为非法毒化标记）。
2. [47:0] 48-bit 规范虚拟地址（Canonical Address）：存储真实内存地址。
- 多平台硬件/软件寻址适配：
  1. 硬件忽略模式（首选）：启用 Intel LAM（Linear Address Masking）、AMD UAI 或 ARM64 TBI，CPU 解引用时自动忽略高 16 位，无需额外剥离指令。
  1. 软件掩码降级模式（兼容老旧 x86_64）：编译期在内存解引用前插入单条位与指令（ptr & 0x0000FFFFFFFFFFFF）剥离标签。
- 天然抗篡改特性：任何字节级部分覆盖（如 memset 踩踏局部字节）、野指针运算溢出均会破坏高 16 位 Tag 或使其与目标对象不匹配，无需昂贵的字节级写屏障。

## 3. 统一对象能力表（Object Capability Table）

替代原方案的“Object Table + Pointer Shadow Table”双表结构，全局仅维护一张按真实物理虚拟地址索引的紧凑对象表。

### 3.1 核心元数据 (ObjectCapability)

- base_addr (48-bit)：对象真实起始地址。
- size (48-bit)：对象字节长度。
- active_tag (16-bit)：当前有效世代标签（每次分配或 placement new 时原子递增）。
- state (8-bit)：ALLOCATED / FREED / QUARANTINED。
- storage_class (8-bit)：HEAP / STACK / GLOBAL / STATIC。
- alloc_site / free_site (32-bit Site ID)：压缩后的创建与释放源码位置。

### 3.2 存储结构选型

- 无锁三级基数树（Lock-Free 3-Level Radix Tree）：按虚拟地址高位分段索引，支持多线程无锁并发查询，且按页懒分配，极低内存占用。

## 4. 全存储类别生命周期管理

- 堆对象（Heap）：
1. malloc / new：分配内存，在能力表中登记区间，生成新 active_tag 并打入返回指针高 16 位。
1. free / delete：校验指针高位 Tag 与 base_addr 完全匹配（防止非法释放与 Double Free）；递增 active_tag 并将状态置为 FREED。地址立即复用时因 Tag 已变，旧指针自动失效。
1. realloc：原地扩容更新 size 与 alloc_site；异地重分配则旧对象置 FREED，新对象生成新 Tag。
- 栈对象（Stack - 惰性帧着色机制）：
  1. 函数级 Frame Tag：函数入口分配单调递增的 16-bit Frame Tag，嵌入所有局部取址指针高位；栈帧内相邻变量间插入最小对齐红区或独立子标签。
  1. 零清理退出：函数返回（ret）、异常展开（landingpad）或 longjmp 时，仅在全局 64K 大小的 Frame Status Bitmap 中将对应 Frame Tag 置为失效，彻底消除栈帧复用清理开销与 Use-After-Return 漏报。
- 全局与静态对象（Global / Static）：
  1. 模块加载（.init_array）时统一注册固定 active_tag 与边界；模块卸载时批量失效。
- C++ 复杂语义支持：
  1. 针对 placement new 和显式析构函数调用插入轻量级插桩，在不重新分配堆内存的情况下刷新 active_tag，捕获对象复用违规。

## 5. 内存访问与指针操作插桩规则

- 指针算术（GEP / 加减法）：原生执行。仅在发生实际内存读写（load / store / 原子操作）前执行一次内联检查。
- 解引用快速检查逻辑（Fast-Path Check）：
	1. 若 ptr_tag == 0（外部未追踪指针），直接放行（可选记录审计日志）。
	2. 通过 raw_addr 查询基数树获取 cap。
	3. 校验 (cap != nullptr) && (cap->state == ALLOCATED) && (cap->active_tag == ptr_tag)（拦截 UAF 与跨对象大步长越界）。
	4. 校验 (raw_addr >= cap->base_addr) && (raw_addr + access_width <= cap->base_addr + cap->size)（拦截精确边界越界）。
- 标准库与外部边界拦截器（Interceptors）：
  -- 剥离传入系统调用（如 read、write、ioctl）的指针高位 Tag（兼容未开启 LAM 的内核态接口），同时在拦截器内部校验缓冲区边界。
  -- 闭源动态库透传受控指针时，高 16 位 Tag 随 64 位寄存器/内存原样保留，返回后无缝恢复校验。

## 6. 诊断报告与可观测性输出

- 精准错误归因：当检查失败时，触发诊断运行时报告，一次性输出：
1. 错误类型：Use-After-Free、Heap/Stack/Global Buffer Overflow、Invalid/Double Free、Use-After-Return 或 Tag Mismatch (Corrupted Pointer)。
1. 三点定位堆栈：Access Site（当前访问堆栈）、Alloc Site（对象创建堆栈）、Free Site（若已释放，对象销毁堆栈）。
1. 偏差详情：期望 Tag vs 实际指针 Tag、访问地址与合法区间 [base, base + size) 的字节偏移差。

## 7. 演进路线（MVP 到完整体）

- Phase 1（堆与核心运行时）：实现 64-bit 指针位编码、无锁基数树能力表、malloc/free/new/delete 拦截与基础越界/UAF 检出。
- Phase 2（编译器插桩与栈着色）：开发 LLVM IR Pass，实现 load/store 读写检查插桩、函数 Frame Tag 惰性失效及标准库/内核调用 Tag 剥离适配。
- Phase 3（C++ 深度语义与硬件加速）：支持 placement new 世代刷新、多线程原子操作校验，并在支持 Intel LAM / ARM TBI 的平台上切换为无掩码硬件直通模式。
- Phase 4（双模式构建集成与基准测试）：接入构建系统（CMake/Clang Driver Flag，如 -fmem-diag=diagnostic|native），完成检出率、误报率与性能退化基准验收。
