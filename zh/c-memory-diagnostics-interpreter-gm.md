# C 语言双模式内存诊断体系：架构设计规范

## 1. 设计目标与体系边界

- **语言与 ABI 零破坏**：严格保持合法 C 程序（C89/C99/C11/C17/C23）的语言语义；不改变指针宽度（`sizeof(T*)`）、结构体内存对齐布局及函数调用 ABI，支持与未插桩的第三方 C 库及汇编代码无缝链接。
- **双模式与构建配置解耦**：将 `Diagnostic / Native` 编译模式与 `Debug / Release` 构建配置完全正交解耦。支持在 `-O2/-O3` 高优化级别下开启诊断以捕捉优化暴露的未定义行为（UB），同时确保 `Native Mode` 下零残留运行时开销。
- **确定性时间安全（Deterministic Quarantine）**：释放后的内存不立即交还系统分配器复用，而是进入隔离区延迟回收，配合代际计数确保所有 Use-After-Free（UAF）在时间维度上 100% 转化为确定的状态/ID 失效。
- **能力边界收敛**：本体系专注于 **空间安全（Spatial Safety，越界读写）** 与 **时间安全（Temporal Safety，UAF / UAR / 非法释放）**。未初始化内存读取（UMR）交由 MSan 或编译器静态分析处理，不引入位级 Memory Shadow 开销。

---

## 2. 总体架构

### 2.1 双模式编译机制
- **Diagnostic Mode**：开启定制 LLVM IR 插桩 Pass，注入对象生命周期登记、寄存器元数据传播、Pointer Shadow 同步与访存校验指令，链接 `libmemdiag_rt`。
- **Native Mode**：关闭所有诊断 Pass，将可选的自定义内存池注解宏展开为空操作（No-op），直接链接标准系统 `libc`，实现零额外开销。

### 2.2 核心组件拓扑
```text
+-------------------------------------------------------------------+

|                        C Source / LLVM IR                         |
|   [Alloc/Free Hooks]   [IR SSA Propagation]   [Static Optimizer]  |
+-------------------------------------------------------------------+

           |                       |                      |
           v                       v                      v
+--------------------+   +--------------------+   +-----------------+

|    Object Table    |   |   Pointer Shadow   |   |  Check Kernels  |
| (ID, Gen, Bounds,  |   | (ID, Offset,       |   | (Temporal &     |
|  State, CallSites) |   |  Expected Address) |   |  Spatial Guard) |
+--------------------+   +--------------------+   +-----------------+
```

---

## 3. 统一对象模型

### 3.1 覆盖的存储期类型
- **Heap**：拦截 `malloc`、`calloc`、`realloc`、`free`、`aligned_alloc`、`posix_memalign` 等标准内存管理函数。
- **Stack**：局部数组、被取地址（Address-Taken）的局部变量、`alloca` 及变长数组（VLA）。
- **Global / Static**：全局非静态变量、文件作用域静态变量、函数内局部静态变量及字符串字面量。
- **Custom Pool（可选扩展）**：提供轻量级 C 宏注解（`DIAG_POOL_ALLOC` / `DIAG_POOL_FREE`），支持业务层 Arena / Slab 内存池接入细粒度对象隔离。

### 3.2 对象身份（Object Identity）
- **Object ID（64-bit）**：由 `[40-bit Slot Index | 24-bit Generation Counter]` 拼接构成。
- 物理地址或槽位复用时，Generation Counter 单调递增，从根本上杜绝地址复用导致的“伪合法”漏报。

### 3.3 对象元数据（Object Table 条目）
- **Base Address**：对象分配时的起始虚拟地址。
- **Size**：对象合法字节长度。
- **State**：原子状态机，包含 `ALLOCATED` → `FREED` → `QUARANTINED` → `RECLAIMED`。
- **Storage Class**：`HEAP` | `STACK` | `GLOBAL` | `POOL`。
- **Alloc / Free Site ID**：压缩后的调用栈索引（关联至全局 `Site Table`）。

---

## 4. 指针追踪与惰性失效系统

### 4.1 Pointer Metadata（指针伴随元数据）
每个活跃指针在传播时关联一组元数据（单条逻辑大小 24 字节，内存对齐为 32 字节）：
- **Object ID（64-bit）**：目标对象的唯一标识（含 Generation）。
- **Offset（64-bit）**：当前指针相对于目标对象 `Base Address` 的有符号字节偏移。
- **Expected Address（64-bit）**：指针的预期字面地址快照（用于惰性失效校验与并发撕裂过滤）。

### 4.2 双层传播机制
1. **寄存器 / SSA 值传播（IR 级）**：
   - 在 LLVM IR 层为所有指针类型 SSA 变量分配伴随的虚拟寄存器三元组 `(ID, Offset, Expected_Addr)`。
   - 在指针算术（`getelementptr`）、类型强转（`bitcast`）、`select` / `phi` 节点及函数传参/返回时无损传递并更新 `Offset`。
2. **内存驻留指针映射（Pointer Shadow Table）**：
   - 当指针被写入内存（`store`）或从内存读取（`load`）时，通过虚拟内存直接映射或两级页表，按指针对齐地址索引读写对应的 32 字节 `Pointer Shadow` 条目。

### 4.3 批量内存操作与惰性失效（Lazy Invalidation）
- **批量块同步**：执行 `memcpy`、`memmove` 或结构体整体赋值时，按指针对齐粒度将源地址区间对应的 `Pointer Shadow` 条目批量复制至目标区间。
- **惰性失效机制（核心降本设计）**：
  - 当内存中的指针发生**部分字节覆盖**（如通过 `char*` 或 `union` 修改局部字节）、`memset` 覆写，或被**未插桩的外部函数**直接修改时，写入端无需同步清理对应的 Shadow。
  - 在指针加载（`load`）或解引用时，执行极简比对：**`(Actual_Ptr & Ptr_Mask) == (Expected_Address & Ptr_Mask)`**。一旦不一致，立即判定 Shadow 元数据过期，将指针状态降级为 `UNKNOWN_PROVENANCE`。

### 4.4 C 语言惯用法专项兼容
- **Tagged Pointer（指针低位标签）**：支持通过编译选项或配置文件指定有效地址掩码（`Ptr_Mask`，如忽略低 3 位对齐冗余位 `~0x7ULL`），避免将 C 代码中常见的指针低位标志位误判为指针篡改。
- **结构体首成员模拟继承（Struct Embedding）**：允许指向嵌套结构体首成员的指针向上强转为外层结构体指针，基于底层同一 `Object ID` 的物理边界进行合法性校验。
- **指针来源丢失（`UNKNOWN_PROVENANCE`）**：涵盖整数强转指针（`intptr_t` → `T*`）、内联汇编返回指针、未插桩外部库返回指针及惰性校验失败的指针。默认策略为记录降级警告并放行，避免外部库引发误报阻断；支持开启 `STRICT_PROVENANCE` 模式强制拦截。

---

## 5. 内存访问诊断规则

在每次内存读/写（`load` / `store`）及释放操作前，对未被静态优化消除的检查点执行以下校验：

1. **生命周期检查（Temporal Check）**：
   - 携带合法 `Object ID` 时，查询 `Object Table` 并比对 Generation 与原子状态。
   - 若 `State != ALLOCATED`，立即报告 **Use-After-Free (UAF)** 或 **Use-After-Return (UAR)**。
2. **空间边界检查（Spatial Check）**：
   - 验证访问区间 `[Offset, Offset + Access_Size)` 是否完全落入 `[0, Object.Size)`。
   - **静态子对象边界收窄**：当访问结构体内部数组字段（如 `struct S { int arr[4]; int flag; }`）时，编译器利用静态类型信息将 `arr` 访问的合法边界临时收窄为 `sizeof(arr)`，拦截结构体内部相邻字段踩踏。
3. **释放合法性检查（Deallocation Check）**：
   - 调用 `free(ptr)` 时，严格校验 `Storage Class == HEAP`、`State == ALLOCATED` 且 `Offset == 0`。
   - 拦截 **Double Free**、**Invalid Free（非分配首地址释放）** 以及误释放栈/全局变量的错误。

---

## 6. 并发一致性与无锁协议

### 6.1 无锁并发写入序列化协议（防撕裂误报）
为避免多线程并发更新同一内存指针时出现“读取到新指针 + 旧 `Object ID`”的竞态误报（False Positive），规定写指针指令（`store ptr`）必须严格遵循以下原子序（配合 Release/Acquire 内存屏障）：
1. **作废快照**：原子写入 `Shadow.Expected_Address = INVALID_SENTINEL (0x0)`（Release 语义）。
2. **写入真实指针与元数据**：写入内存中的 `Actual_Ptr`，同时更新 `Shadow.Object_ID` 与 `Shadow.Offset`。
3. **提交快照**：原子写入 `Shadow.Expected_Address = Actual_Ptr`（Release 语义）。

读取端（`load ptr`）采用乐观无锁校验：先读取 `Actual_Ptr`，再读取 `Shadow`（Acquire 语义），仅当 `Actual_Ptr == Shadow.Expected_Address`（且非哨兵值）时信任该元数据；否则自动降级为 `UNKNOWN_PROVENANCE`，彻底消除锁竞争与竞态误报。

### 6.2 隔离区与线程栈并发安全
- **Object Table**：槽位分配使用无锁空闲链表（Lock-Free Freelist），状态切换使用原子 CAS 操作。
- **线程隔离区**：每个工作线程维护独立的本地 Quarantine 队列，队列满时批量回收并推进 Generation，降低全局锁争用。
- **线程栈回收**：线程正常退出或通过 `pthread_cleanup` 退出时，批量注销该线程栈帧关联的所有 `STACK` 对象。

---

## 7. 编译期静态优化（性能保障）

为将运行时性能开销控制在 **1.5x ~ 2.5x** 目标区间，LLVM Pass 管线集成以下静态消除优化：
- **局部未逃逸指针消除**：通过支配树（Dominator Tree）与别名分析，证明局部指针未逃逸出当前函数且所有访存偏移均为编译期常量且在合法边界内，直接移除所有运行时检查。
- **循环边界检查外提（Loop Bounds Hoisting）**：识别循环体内的线性递增指针访问，将逐次边界检查合并外提至循环入口（Preheader）进行首尾极值预检。
- **相邻访问检查合并**：同一基本块内对同一基址指针的多次偏移读写，合并为单次 `[Min_Offset, Max_Offset + Size)` 宽边界校验。

---

## 8. 错误报告与调试定位

触发内存违规时，输出结构化诊断报告（支持配置 `halt_on_error=1` 立即中止或 `0` 持续收集）：
- **违规类型**：`OUT_OF_BOUNDS_READ` / `OUT_OF_BOUNDS_WRITE` / `USE_AFTER_FREE` / `USE_AFTER_RETURN` / `DOUBLE_FREE` / `INVALID_FREE`
- **地址与越界细节**：目标地址、合法对象范围 `[Base, Base + Size)`、越界偏移量及访问字节长度
- **全生命周期调用栈回溯**：
  - **Access / Invalid-Free Stack**：当前触发违规的代码位置与完整调用栈
  - **Allocation Stack**：目标对象的原始分配位置与调用栈
  - **Deallocation Stack**（适用于 UAF / Double-Free）：对象先前被释放的位置与调用栈

---

## 9. 分阶段实现路线

1. **Phase 1：基础双模式闭环**
   - 搭建 Clang/LLVM 双模式编译参数（`-fmemdiag` / `-fno-memdiag`）及基础运行时框架。
   - 实现 `Object Table`、`Site Table` 与堆分配函数拦截，完成寄存器级指针传播与基础越界/UAF 检测。
2. **Phase 2：Pointer Shadow 与无锁并发协议**
   - 实现 32 字节对齐的 `Pointer Shadow Table`（虚拟内存映射）、三步无锁写入序列化协议及 `Expected Address` 惰性失效校验。
   - 接入 `memcpy` / `memmove` / 结构体赋值的批量 Shadow 同步。
3. **Phase 3：静态消除优化与性能基线校准**
   - 在 LLVM Pass 中落地局部未逃逸消除与循环外提优化，在标准 C 基准测试集（SPEC CPU / Juliet Test Suite）上校准性能开销与检出率。
4. **Phase 4：全存储期与 C 惯用法支持**
   - 补全栈变量作用域注册（UAR 检测）、全局/静态变量注册、Tagged Pointer 掩码及结构体首成员强转兼容。
5. **Phase 5：真实基础设施代码库验证**
   - 在 SQLite、Redis、Nginx 等高并发、高复杂度真实 C 代码库上完成兼容性与压力测试，固化生产可用版本。
