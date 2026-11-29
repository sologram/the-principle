# C 语言双模式内存诊断体系：MVP 设计大纲

## 1. 设计目标与边界
- **语义与 ABI 兼容**：保持合法 C 程序的语言语义；不改变指针大小（`sizeof(T*)`）、结构体内存布局及函数调用 ABI，支持与未插桩的第三方 C 库直接链接。
- **零源码侵入**：完全通过 LLVM 编译器插桩与独立运行时库实现，无需修改业务代码。
- **双模式解耦**：支持在 `-O2/-O3` 等高优化级别下开启诊断模式，同时确保原生模式（Native Mode）零残留开销。
- **能力边界收敛（MVP 约束）**：本体系专注于 **空间安全（越界读写）** 与 **时间安全（UAF / UAR / 非法释放）**；未初始化内存读取（UMR）与 C++ 复杂对象生命周期暂不纳入 V1 范围。

---

## 2. 总体架构

### 2.1 双模式编译（与 Debug / Release 解耦）
- **Diagnostic Mode**：开启 LLVM IR 插桩 Pass，生成指针追踪与边界/生命周期校验逻辑，链接 Diagnostic Runtime。
- **Native Mode**：关闭所有诊断 Pass，链接零开销的 Native Runtime（或直接调用系统 `libc`）。

### 2.2 确定性隔离（Deterministic Quarantine）
- 释放后的内存不立即交还分配器复用，而是进入隔离队列延迟回收，结合代际计数确保时间维度上的 UAF 100% 转化为确定的状态/ID 失效。

---

## 3. 统一对象模型

### 3.1 覆盖的存储类型
- **Heap**：`malloc` / `calloc` / `realloc` / `free` / `aligned_alloc`
- **Stack**：局部数组、被取地址的局部变量、`alloca` / VLA
- **Global / Static**：全局变量、文件作用域静态变量、函数内局部静态变量

### 3.2 对象身份（Object Identity）
- **Object ID**：全局唯一标识符，由 `[Slot Index | Generation Counter]` 组成，彻底消除物理地址复用导致的误判。

### 3.3 对象元数据（Object Table 条目）
- **Base Address**：对象起始虚拟地址
- **Size**：对象合法字节长度
- **State**：`ALLOCATED` | `FREED` | `QUARANTINED` | `RECLAIMED`
- **Storage Class**：`HEAP` | `STACK` | `GLOBAL`
- **Alloc / Free Site ID**：分配与释放点的源码位置索引

---

## 4. 指针追踪与惰性失效系统

### 4.1 Pointer Metadata（指针伴随元数据）
每个活跃指针在传播时关联以下元数据：
- **Object ID**：目标对象的唯一标识（含 Generation）
- **Offset**：当前指针相对于 `Base Address` 的有符号字节偏移
- **Expected Address**：指针的预期字面值快照（用于惰性失效校验）

### 4.2 双层传播机制
- **寄存器 / SSA 值传播（IR 级）**：在 LLVM IR 层为指针类型的 SSA 变量维护伴随的虚拟寄存器元数据，处理指针赋值、GEP（`getelementptr`）偏移计算、函数参数传递与返回值。
- **内存驻留指针映射（Pointer Shadow Table）**：当指针被存入内存（`store`）或从内存加载（`load`）时，通过全局 Shadow 表按指针地址索引读写对应的 `Pointer Metadata`。

### 4.3 批量内存操作与惰性失效（Lazy Invalidation）
- **批量同步**：对 `memcpy` / `memmove` / 结构体整体赋值，按对齐粒度同步搬运源区间到目标区间的 `Pointer Shadow` 条目。
- **惰性失效机制（核心降本设计）**：
  - 当内存中的指针发生**部分字节覆盖**（如通过 `char*` 或 `union` 修改局部字节）、`memset` 覆写，或被**未插桩的外部函数**修改时，写入端无需费力同步清理 Shadow。
  - 在指针被加载（`load`）或解引用时，执行极简比对：**`Actual_Ptr == Expected_Address`**。一旦不一致，立即判定 Shadow 元数据过期，将指针状态降级为“来源丢失（Unknown Provenance）”。

### 4.4 指针来源丢失（Provenance Loss）处理
- 涵盖：整数强转指针（`intptr_t` → `T*`）、内联汇编返回指针、外部未插桩库返回指针、以及惰性校验失败的指针。
- 策略：记录降级警告，允许程序继续执行（防止未插桩库引发误报阻断），可选配置“严格模式”进行拦截。

---

## 5. 内存访问诊断规则

在每次内存读/写（`load` / `store`）及 `free` 操作前，基于静态消除优化后的残留检查点执行：

1. **生命周期检查（Temporal Check）**：
   - 通过 `Pointer Metadata` 中的 `Object ID` 检索 `Object Table`（带 Generation 校验）。
   - 若状态不为 `ALLOCATED`，立即触发 **Use-After-Free** 或 **Use-After-Return** 报告。
2. **空间边界检查（Spatial Check）**：
   - 校验访问区间 `[Offset, Offset + Access_Size)` 是否完全落在 `[0, Object.Size)` 内。
   - **子对象边界收窄**：访问结构体数组或嵌套字段时，允许编译器根据静态类型信息临时收窄合法偏移边界，防止结构体内部字段越界踩踏相邻字段。
3. **释放合法性检查（Deallocation Check）**：
   - `free(ptr)` 时校验 `Offset == 0` 且状态为 `ALLOCATED`，拦截 **Double Free**、**Invalid Free（非首地址释放）** 以及释放 Stack/Global 指针的错误。

---

## 6. 并发一致性设计

- **Object Table 无锁读取**：采用分段数组 + 原子状态位（Atomic State & Generation），读操作无锁化，释放操作通过 CAS 切换状态。
- **Pointer Shadow 撕裂防护（Tearing Prevention）**：
  - 针对多线程同时读写同一内存指针导致的“新指针 + 旧 Shadow”不一致问题，在 Shadow 条目中嵌入 `Expected Address` 与轻量版本标记（SeqLock 思想）。
  - 读取端校验 `Actual_Ptr == Expected_Address` 即可天然过滤绝大多数并发写入撕裂，避免在高频路径引入全局互斥锁。
- **线程栈隔离**：线程退出时批量将当前线程关联的 Stack 对象状态置为 `RECLAIMED`。

---

## 7. 编译期静态优化（控制运行时开销）

为避免全量插桩导致性能严重退化，LLVM Pass 必须包含以下消除策略：
- **局部未逃逸指针消除**：通过支配树（Dominator Tree）与别名分析，若局部指针在当前函数内分配、未逃逸且所有访问偏移均为编译期常量且合法，直接移除运行时检查。
- **循环边界检查外提（Loop Hoisting）**：将循环体内递增指针的逐次边界检查，合并外提为循环入口处的首尾边界预检。
- **冗余检查合并**：同一基本块内对同一基址指针的多次相邻偏移访问，合并为单次最大跨度边界检查。

---

## 8. 错误报告与定位

错误触发时输出结构化诊断报告（支持退出或继续执行配置）：
- **错误类别**：Out-of-Bounds (Read/Write) / Use-After-Free / Use-After-Return / Double-Free / Invalid-Free
- **冲突详情**：越界偏移量、访问字节数、对象合法大小
- **全生命周期调用栈**：
  - **Access / Free Site**：当前触发错误的源码位置与调用栈
  - **Alloc Site**：目标对象的分配位置与调用栈
  - **Prior Free Site**（若为 UAF / Double Free）：对象先前被释放的位置与调用栈

---

## 9. 分阶段实现路线（MVP 推进计划）

1. **Phase 1：最小闭环（Heap + 标量传播）**
   - 搭建 Clang/LLVM 双模式编译驱动与 `Object Table`、`Site Table`。
   - 拦截 `malloc`/`free`，实现纯寄存器级指针传播与基础越界/UAF 检测。
2. **Phase 2：内存驻留与惰性失效**
   - 实现 `Pointer Shadow Table`、指针 `load`/`store` 同步及 `Expected Address` 惰性失效校验。
   - 接入 `memcpy` / `memmove` / 结构体拷贝的批量 Shadow 同步。
3. **Phase 3：全存储期支持（Stack & Global）**
   - 在函数入口/出口插入局部取址变量的栈帧注册与注销（支持 UAR 检测）；注册全局/静态变量。
4. **Phase 4：静态消除优化与基准测试**
   - 实现局部安全指针消除与循环外提，在标准 C 基准测试集（如 SPEC CPU / Juliet Test Suite）上评估误报率与性能开销。
5. **Phase 5：多线程并发加固与真实项目验证**
   - 完善并发读写下的 Shadow 一致性校验，在 SQLite / Redis / Nginx 等真实 C 代码库上完成兼容性验证。
