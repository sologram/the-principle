# 纯 C 双后端内存诊断体系：架构总纲

## 1. 核心愿景与战略定位

本体系旨在为纯 C 语言（基准标准 **C17**，兼容 C89–C23）构建一套**零源码侵入、ABI 兼容、高精度指针溯源**的内存安全诊断基础设施。

为兼顾**早期规则验证的敏捷性**与**大型工程落地的原生性能**，本体系采用**“共享诊断内核 + 双执行后端”**的演进架构：
1. **第一阶段（探路与参考真值）**：构建轻量化 **LLVM IR 解释执行后端（Diagnostic Interpreter）**，快速验证指针溯源状态机与诊断规则的完备性。
2. **第二阶段（高性能生产主力）**：构建 **LLVM IR 原生插桩后端（Native Instrumentation Backend）**，直接编译为原生机器码（目标开销 **1.5x ~ 2.5x**），投入高并发与大型 C 基础设施实战。
3. **双端互验（Differential Testing）**：解释器作为“参考真值（Reference Oracle）”，持续对原生插桩后端进行差异测试，确保优化与插桩不引入误报或漏报。

---

## 2. 总体架构与单一 IR 管线

为避免重复造轮子（不自研 C 前端、不设计私有中间语言），整个体系以 **Clang + LLVM IR** 为唯一枢纽，两个后端共用同一套底层运行时内核（`libmemdiag_core`）：

```text
+-----------------------------------------------------------------------+

|                         C17 Source Code                               |
+-----------------------------------------------------------------------+
                                   |
                        Clang Frontend (-O0 / -O2)
                                   v
+-----------------------------------------------------------------------+

|                     LLVM IR (Unified Representation)                  |
+-----------------------------------------------------------------------+
                 /                                       \
   [Phase 1: 验证与单测路径]                   [Phase 2: 生产与压测路径]
               /                                           \
              v                                             v
+-------------------------------+           +-------------------------------+

|  LLVM IR Diagnostic VM        |           |  LLVM IR Instrumentation Pass |
|  - 虚拟寄存器槽位跟踪         |           |  - SSA 伴随寄存器传播         |
|  - 零并发撕裂干扰             |           |  - 支配树/循环外提静态消除    |
|  - 差异测试黄金标准 (Oracle)  |           |  - 原生机器码生成 (-O2/-O3)   |
+-------------------------------+           +-------------------------------+
               \                                           /
                \---> [ 共享诊断内核: libmemdiag_core ] <--/

                      | - Object Table (ID + Generation)  |
                      | - Pointer Shadow (32B Aligned)    |
                      | - Expected Address 惰性失效引擎   |
                      | - Deterministic Quarantine 隔离区 |
                      | - 无锁并发协议 & 报告生成器       |
                      +-----------------------------------+
```

---

## 3. 基本设计约束与能力边界

- **语言与 ABI 零破坏**：严格遵循目标平台 C17 ABI，不改变指针宽度（`sizeof(T*)`）与结构体内存布局；真实指针地址与宿主虚拟内存地址**严格 1:1 一致**，支持与未插桩的第三方 C 库无缝链接。
- **能力边界收敛**：专注于 **空间安全（Spatial Safety：越界读写）** 与 **时间安全（Temporal Safety：UAF / UAR / Double-Free / Invalid-Free）**。未初始化内存读取（UMR）交由 MSan 处理，本体系不引入位级 Memory Shadow 开销，亦不引入自动垃圾回收（GC）。
- **确定性时间隔离（Deterministic Quarantine）**：释放后的内存不立即交还系统分配器复用，而是进入隔离队列延迟回收，结合代际计数确保所有 UAF 在时间维度上 100% 转化为确定的状态/ID 失效。

---

## 4. 共享诊断内核规范（`libmemdiag_core`）

两个后端必须严格遵循以下统一的数据结构与状态机语义：

### 4.1 统一对象模型（Object Table）
- **覆盖存储期**：
  - **Heap**：`malloc` / `calloc` / `realloc` / `free` / `aligned_alloc`
  - **Stack**：局部数组、被取地址（Address-Taken）的局部变量、`alloca` / VLA
  - **Global / Static**：全局变量、静态变量、字符串字面量
  - **Custom Pool（可选扩展）**：提供 `DIAG_POOL_ALLOC` / `DIAG_POOL_FREE` 宏注解（Native 模式下展开为空操作），支持业务 Arena/Slab 内存池接入细粒度隔离。
- **64-bit Object ID**：由 `[40-bit Slot Index | 24-bit Generation Counter]` 拼接构成，彻底杜绝物理地址复用导致的漏报。
- **Object Metadata 条目**：
  - `Base_Address`（真实虚拟基址）与 `Size`（合法字节数）
  - `State`（原子状态机）：`ALLOCATED` → `FREED` → `QUARANTINED` → `RECLAIMED`
  - `Storage_Class`：`HEAP` | `STACK` | `GLOBAL` | `POOL`
  - `Alloc_Site_ID` & `Free_Site_ID`（压缩调用栈索引，关联至 `Site Table`）

### 4.2 指针元数据与惰性失效（Pointer Shadow）
每个活跃指针关联一条逻辑 24 字节、内存对齐 **32 字节**的 `Pointer Metadata`：
- **`Object_ID`（64-bit）**：目标对象唯一标识（含 Generation）。
- **`Offset`（64-bit）**：当前指针相对于目标对象 `Base_Address` 的有符号字节偏移。
- **`Expected_Address`（64-bit）**：指针的预期字面值快照。

**惰性失效机制（Lazy Invalidation）**：
- 当内存中的指针发生**部分字节覆盖**（`char*` 字节修改或 `union` 覆写）、`memset` 清零或被**未插桩外部库（FFI）**修改时，写入端无需同步清理 Shadow。
- 在指针加载（`load`）或解引用时，仅执行单条位掩码比对：**`(Actual_Ptr & Ptr_Mask) == (Expected_Address & Ptr_Mask)`**。一旦不一致，立即判定 Shadow 元数据过期，将指针状态降级为 `UNKNOWN_PROVENANCE`。

### 4.3 C 语言惯用法专项兼容
- **Tagged Pointer（指针低位标签）**：支持配置有效地址掩码（`Ptr_Mask`，如 `~0x7ULL`），自动忽略指针低位对齐标志位，防止误报。
- **结构体首成员模拟继承**：允许嵌套结构体首成员指针向上强转为外层结构体指针，基于底层同一 `Object ID` 进行边界校验。
- **未知来源降级（`UNKNOWN_PROVENANCE`）**：针对 `intptr_t` 强转指针、内联汇编返回指针、未插桩外部库返回指针及惰性校验失败指针，默认记录降级警告并放行（防外部库误报），支持配置 `STRICT_PROVENANCE=1` 强制拦截。

### 4.4 统一内存访问校验规则
1. **生命周期校验**：通过 `Object_ID` 查 `Object Table`，校验 Generation 匹配且 `State == ALLOCATED`，否则报 **UAF / UAR**。
2. **空间边界校验**：校验访问区间 `[Offset, Offset + Access_Size)` 是否完全落入 `[0, Object.Size)`；支持编译期静态类型收窄（防止结构体内部数组越界踩踏相邻字段）。
3. **释放合法性校验**：`free(ptr)` 必须满足 `Storage_Class == HEAP`、`State == ALLOCATED` 且 `Offset == 0`，拦截 **Double-Free** 与 **Invalid-Free**。

---

## 5. 双后端执行规范

### 5.1 第一阶段后端：轻量化 LLVM IR 解释器（Diagnostic Interpreter）
- **输入规格**：直接加载 `clang -O0 -Xclang -disable-O0-optnone -g -emit-llvm` 生成的未优化 LLVM IR，完整保留 `alloca` 栈变量、`getelementptr` 字段偏移与 DWARF 源码调试信息。
- **寄存器模型**：采用基于 SSA 虚拟寄存器槽位表（`ValueSlot[]`）的寄存器 VM，每个槽位天然绑定 `(Actual_Value, Pointer_Metadata)`，无需处理硬件寄存器分配。
- **真实内存与 Native FFI 边界**：
  - 解释器分配的 Heap/Stack 均向宿主 OS 申请真实虚拟地址，跨越 FFI 调用系统 `libc`（如 `printf`、`read`、`qsort`）时**零地址转换**。
  - 外部函数返回指针或修改内存后，通过 `Object Table` 地址区间树反查恢复 `Object_ID`，或触发 `Expected_Address` 惰性失效。
- **定位限制**：MVP 阶段聚焦**单线程执行与标准静态链接**，作为诊断规则与边界用例的精确验证沙盒。

### 5.2 第二阶段后端：LLVM IR 原生插桩（Native Instrumentation）
- **双模式构建解耦**：支持在 `-O2/-O3` 下通过 `-fmemdiag` 开启诊断插桩，链接 `libmemdiag_rt`；关闭开关（`-fno-memdiag`）时零残留开销。
- **SSA 伴随传播**：在 LLVM IR Pass 中为指针 SSA 值分配伴随虚拟寄存器三元组，在 `store` / `load` / `memcpy` 时同步读写 32 字节对齐的 `Pointer Shadow Table`。
- **无锁并发写入序列化协议**（防多线程读到“新指针 + 旧 ID”撕裂误报）：
  1. 写端原子置 `Shadow.Expected_Address = 0x0`（Release 屏障）；
  2. 写端更新内存真实指针 `Actual_Ptr` 及 `Shadow.Object_ID`、`Shadow.Offset`；
  3. 写端原子提交 `Shadow.Expected_Address = Actual_Ptr`（Release 屏障）。
  4. 读端先读 `Actual_Ptr` 再读 `Shadow`（Acquire 屏障），仅当两者匹配且非 `0x0` 时信任元数据。
- **编译期静态消除优化**（保障 1.5x ~ 2.5x 性能目标）：
  - **局部未逃逸指针消除**：支配树与别名分析证明安全且无逃逸的局部指针，直接移除运行时检查。
  - **循环边界检查外提（Loop Hoisting）**：将循环体内线性指针访问合并外提至循环入口做首尾极值预检。
  - **相邻访问合并**：同一基本块内对同一基址的多次偏移读写合并为单次宽边界校验。

---

## 6. 差异测试与质量度量体系（Differential Testing）

建立自动化双向验证管线，对同一组测试程序同时运行 **解释器后端** 与 **原生插桩后端**：
- **语义一致性基线**：所有合法 C17 程序在两个后端下的可观察行为（标准输出、返回值、内存终态）必须与 `clang -O0` 原生执行完全一致。
- **诊断规则等价性**：对 Juliet Test Suite 及自定义内存错误用例集，解释器捕获的所有违规，原生插桩后端必须同等捕获（或明确归类为受控的 `UNKNOWN_PROVENANCE` 降级），严禁出现静默漏报或并发误报。

---

## 7. 分阶段实施路线图

1. **Milestone 1：共享内核 `libmemdiag_core` 实现（第 1–2 周）**
   - 完成 `Object Table`、`Site Table`、32 字节对齐 `Pointer Shadow` 映射表及隔离队列（Quarantine）的纯 C 实现与单元测试。
2. **Milestone 2：轻量化 LLVM IR 解释器闭环（第 3–6 周）**
   - 基于 LLVM C++ API 解析未优化 IR，实现核心指令执行循环（`alloca`/`gep`/`load`/`store`/`call`）、基础 `libc` FFI 桥接，跑通单线程下 UAF/UAR/OOB/Double-Free 全量诊断验证。
3. **Milestone 3：原生插桩 Pass 与无锁并发协议（第 7–11 周）**
   - 编写 LLVM IR 插桩 Pass，实现 SSA 伴随寄存器传播、三步无锁 Shadow 写入协议与批量 `memcpy` 同步；接入双后端差异测试管线。
4. **Milestone 4：静态消除优化与性能调优（第 12–15 周）**
   - 落地局部未逃逸消除、循环边界外提与相邻访问合并，将 SPEC CPU 基准测试的运行时开销压降至 **1.5x ~ 2.5x** 区间。
5. **Milestone 5：真实 C 基础设施实战验证（第 16 周+）**
   - 在 SQLite、Redis、Nginx 等高并发工业级 C 代码库上完成全量编译与压力测试，发布 V1.0 正式版。
