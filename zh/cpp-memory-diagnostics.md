# C/C++ 双模式内存诊断体系

## 1. 目标

在不改变 C/C++ 语言语义、源码句法、指针表示、对象布局、`sizeof` 结果和 ABI 的前提下，通过编译器插桩与运行时元数据，尽可能追踪和诊断程序中的内存错误。

体系采用**双模式编译、双运行时**设计：

- **诊断模式（Diagnostic Mode）**：编译器启用诊断插桩，生成由诊断运行时支持的程序，追踪内存对象、指针关联及对象生命周期，检测内存错误。
- **原生模式（Native Mode）**：编译器关闭本体系的诊断插桩，生成由原生运行时支持的程序，执行标准 C/C++ 程序。

两种模式使用相同的源码和语言语义，但采用不同的编译配置、生成代码和运行时。

诊断模式增加诊断能力，但不改变程序对象本身的布局；原生模式不承担本体系诊断机制的运行时开销。

本体系不是一种新的 C/C++ 语言，也不要求程序员采用新的内存管理规则。它通过编译器和运行时增强现有 C/C++ 程序的内存行为可观测性。

## 2. 基本原则

### 2.1 保留原生 C/C++ 语义

本体系不引入新的语言约束：

- 不引入 Rust 式所有权和借用规则。
- 不改变原生指针表示和指针运算语义。
- 不改变对象布局、结构体布局和 `sizeof` 结果。
- 不改变 ABI。
- 不要求修改现有业务源码。
- 保留显式 `malloc/free` 和 `new/delete`。
- 不限制程序正常使用指针转换、指针算术和动态内存分配。

诊断机制由编译器和运行时提供，而不是依赖程序员遵守新的编程规范。

### 2.2 诊断模式不使用 GC

诊断模式不采用垃圾回收机制。

它不通过可达性分析判断对象是否应该释放，也不自动释放仍未释放的对象。

主要机制是：

1. 对象创建时登记。
2. 显式释放时更新对象状态。
3. 释放后访问时检查并报告。
4. 必要时延迟物理回收，以保留错误现场。
5. 进程正常结束时检查仍未释放的堆对象并报告泄漏。

这里的结束指进程结束，而不是某个函数或作用域结束。

对于异常终止、强制终止等无法执行正常退出流程的情况，不保证完成泄漏扫描。

### 2.3 以诊断覆盖率为优先目标

本体系追求尽可能提高内存错误的检出率，而不是承诺绝对安全。

设计原则：

- 能静态确定的，尽量在编译期处理。
- 能动态追踪的，尽量在运行期处理。
- 能恢复指针关联的，尽量恢复。
- 无法可靠追踪的，给出编译警告。
- 不因为少数极端情况而放弃大部分可检测情形。
- 不为了理论上的完备性引入过高的实现复杂度。

### 2.4 诊断模式优先诊断覆盖率

诊断模式不以执行效率为首要目标。

例如，寄存器中的指针元数据可以采用直接、统一的传播方式，不必优先考虑 SSA 优化、逃逸分析或复杂的寄存器元数据优化。

诊断模式优先保证追踪逻辑简单、覆盖范围广、错误定位清晰。

性能优化主要由原生模式承担。

### 2.5 诊断元数据与程序数据分离

诊断元数据独立存储，不属于 C/C++ 对象布局。

因此：

- 指针大小不变。
- `sizeof(p)` 只计算原生指针大小。
- 结构体布局不变。
- 不向对象内部添加隐藏字段。
- 不改变现有二进制接口。

诊断元数据的存在与否，不应影响程序对原生对象布局的观察。

## 3. 双模式编译与双运行时

### 3.1 双模式编译

同一份 C/C++ 源码可以选择两种编译模式：

| 编译模式 | 编译器行为 | 生成程序 |
|---|---|---|
| Diagnostic Mode | 启用本体系的诊断插桩 | 诊断版本 |
| Native Mode | 关闭本体系的诊断插桩 | 原生版本 |

双模式编译不要求维护两份业务源码。

### 3.2 双运行时

两种编译模式分别对应不同的运行时。

**Diagnostic Runtime（诊断运行时）**

负责：

- 对象登记与生命周期追踪。
- 指针关联与 Pointer Shadow 维护。
- 内存访问检查。
- 内存错误报告。
- 进程结束时的堆泄漏检查。

**Native Runtime（原生运行时）**

负责标准 C/C++ 程序所需的原生运行时支持，不包含本体系的诊断元数据维护和诊断检查。

### 3.3 架构

```text
                  C/C++ Source
                        |
                        v
                      Compiler
                        |
                +-------+-------+
                |               |
                v               v
         Diagnostic Mode    Native Mode
                |               |
                v               v
         Diagnostic Code    Native Code
                |               |
                v               v
       Diagnostic Runtime    Native Runtime
                |               |
                v               v
       Memory Diagnostics   Native Execution
```

### 3.4 与 Debug / Release 等构建配置的关系

Diagnostic / Native 是本体系定义的编译模式，不取代编译器已有的构建配置。

它与 Debug / Release、优化级别、调试符号等属于不同维度。

例如，可以组合为：

| 本体系编译模式 | 编译器构建配置 |
|---|---|
| Diagnostic | Debug |
| Diagnostic | Release |
| Native | Debug |
| Native | Release |

具体组合是否全部支持，取决于编译器实现。

### 3.5 一致性要求

两种模式应保持：

- 相同的源码。
- 相同的语言语义。
- 相同的对象布局。
- 相同的指针表示。
- 相同的 ABI 约定。

两种模式的差异在于编译插桩、生成代码和运行时支持。

原生模式的诊断开销目标为零，需要通过构建产物和基准测试验证。

## 4. 统一对象模型

将程序中的主要存储对象统一纳入对象模型：

- Heap
- Stack
- Global
- Static

不同存储类型使用不同的生命周期管理机制，但共享对象身份、源码位置、对象边界和访问检查等基础信息。

### 4.1 对象元数据

概念结构：

```c
struct ObjectMetadata {
    uintptr_t base;
    size_t size;
    uint64_t id;
    uint32_t site;
    uint32_t free_site;
    uint8_t storage_class;
    uint8_t state;
};
```

字段含义：

| 字段 | 含义 |
|---|---|
| `base` | 对象基地址 |
| `size` | 对象大小 |
| `id` | 对象身份标识 |
| `site` | 对象当前生命周期的起始源码位置 |
| `free_site` | 对象释放位置 |
| `storage_class` | 存储类型 |
| `state` | 对象生命周期状态 |

这是概念模型，不是最终实现约束。

### 4.2 Object ID

对象不能仅凭内存地址识别。

因为同一地址可能在不同时间被分配给不同对象，地址复用会造成身份混淆。

因此，对象需要独立的 Object ID。

例如：

```text
Object A:
    address = 0x1000
    object_id = 101

A is freed.

Object B:
    address = 0x1000
    object_id = 205
```

尽管地址相同，A 和 B 仍然是不同对象。

Object ID 可以采用唯一编号，也可以通过 generation counter 等机制实现地址复用后的身份区分。

### 4.3 对象生命周期状态

```text
ALLOCATED
    |
    | free / delete
    v
FREED / QUARANTINED
    |
    | physical reclamation
    v
RECLAIMED
```

状态说明：

- `ALLOCATED`：对象有效。
- `FREED`：对象已逻辑释放。
- `QUARANTINED`：对象已逻辑释放，但物理内存暂时保留。
- `RECLAIMED`：对象占用的物理内存已经回收。

逻辑释放与物理回收是两个不同的事件。

### 4.4 Site

Site 表示对象生命周期起始位置对应的源码位置。

包括：

- 源码文件。
- 行号。
- 列号。
- 所属函数。
- 所属模块等可选信息。

编译器可以生成 Site ID，运行时只保存 ID，诊断时再映射到源码位置。

不同存储类型的 Site 定义：

| 对象类型 | Site |
|---|---|
| Heap | 分配位置 |
| Stack | 声明位置 |
| Global | 定义位置 |
| Static | 定义位置 |

Site 表示对象当前生命周期的起始位置，不要求保存完整的历史操作轨迹。

例如，`realloc` 成功后，新的对象记录使用新的 Site；失败时原对象保持有效，Site 不变。

### 4.5 相关位置术语

- `Site`：对象生命周期起始位置。
- `Free Site`：对象释放位置。
- `Access Site`：发生内存访问的位置。

错误报告可以同时显示对象创建位置、释放位置和错误访问位置。

## 5. 分配与释放

### 5.1 基本规则

| 操作 | 诊断行为 |
|---|---|
| `malloc` | 创建对象记录，记录 Site |
| `calloc` | 创建对象记录，记录 Site，并标记内容已初始化 |
| `realloc` 成功 | 旧记录结束，建立新对象记录，更新 Site |
| `realloc` 失败 | 原对象保持有效，Site 不变 |
| `free` | 对象逻辑释放，记录 Free Site |
| `new` | 创建对象记录，记录 Site |
| `delete` | 对象逻辑释放，记录释放位置 |

### 5.2 释放后访问

对象释放后，其 Object ID 对应的状态立即更新。

后续访问通过指针关联找到对象记录，检查其状态。

如果对象已经释放，则报告 Use After Free。

释放对象时不需要遍历所有指向它的指针，也不需要逐个清除这些指针的关联。

所有仍然存在的指针都可以保留原有 Object ID。后续访问时，通过对象表判断其生命周期状态。

### 5.3 重复释放与非法释放

以下情况应报告：

- 对同一对象重复释放。
- 释放非分配对象。
- 释放对象内部地址，而非合法分配起始地址。
- 使用不匹配的分配和释放方式，例如 `malloc` 与 `delete` 混用。

具体检查范围需要结合 C/C++ 分配器和对象模型确定。

### 5.4 Realloc

`realloc` 需要特别处理。

成功时：

1. 旧对象生命周期结束。
2. 建立新的对象记录。
3. 新对象获得新的 Object ID。
4. 新对象 Site 更新为本次 `realloc` 的调用位置。
5. 更新返回指针的关联。

失败时：

1. 原对象保持有效。
2. 原 Object ID 不变。
3. 原 Site 不变。
4. 原指针仍然有效。

本体系只需要记录最后的 Site，不需要保存完整的 `realloc` 历史。

## 6. 指针追踪

指针追踪是整个体系的核心。

基本思路不是每次访问都仅凭地址反查对象，而是尽可能持续跟踪指针变量与对象之间的关联。

例如：

```c
char *p = malloc(100);
char *q = p;

q += 20;
```

运行时需要知道：

```text
p:
    object_id = 101
    offset = 0

q:
    object_id = 101
    offset = 20
```

即使 `p` 和 `q` 指向同一个对象的不同位置，也能够通过 Object ID 找到同一个对象记录。

### 6.1 Pointer Metadata

概念结构：

```c
struct PointerMetadata {
    uint64_t object_id;
    intptr_t offset;
};
```

它描述：

- 指针关联的对象身份。
- 指针相对于对象基地址的偏移。

指针实际数值仍然是原生 C/C++ 指针值。

Pointer Metadata 独立存储，不改变指针大小。

### 6.2 Pointer Shadow

Pointer Shadow 用于保存指针的关联元数据。

基本设计：

- 寄存器或临时指针值：通过编译器插桩同步传播元数据。
- 内存中的指针值：通过独立的 Pointer Shadow 按指针存储地址维护元数据。

例如：

```c
struct Node {
    char *data;
    char *next;
};
```

`node.data` 和 `node.next` 的实际指针值保持不变。

Pointer Shadow 以它们各自的存储地址为键，记录相应的 Object ID 和 Offset。

概念关系：

```text
Pointer Storage Address
          |
          v
    Pointer Shadow
          |
          v
       Object ID
          |
          v
      Object Table
          |
          v
   Object Metadata
```

具体映射结构仍需技术验证。

### 6.3 指针传播

编译器插桩应覆盖主要指针操作。

| 操作 | 元数据处理 |
|---|---|
| 指针赋值 | 复制元数据 |
| 指针偏移 | 更新 Offset |
| 函数参数传递 | 传递元数据 |
| 函数返回 | 传递元数据 |
| 指针字段读取 | 读取对应 Pointer Shadow |
| 指针字段写入 | 更新对应 Pointer Shadow |
| 指针存储到内存 | 同步保存元数据 |
| `malloc/new` | 建立新对象关联 |
| `free/delete` | 更新对象生命周期 |
| `realloc` 成功 | 建立新的对象关联 |

诊断模式不必优先优化这些传播操作，首先保证覆盖率和一致性。

### 6.4 指针来源丢失

某些操作可能导致指针来源信息丢失：

- 整数构造指针。
- 指针与整数之间的转换。
- 内联汇编。
- 未插桩的外部代码。
- 无法可靠识别的指针存储和修改操作。

处理原则：

1. 尽可能恢复对象关联。
2. 无法可靠恢复时给出编译警告。
3. 不因少数无法追踪的指针而放弃其他对象的诊断。

警告示例：

```text
Pointer provenance lost.
Runtime object tracking may be incomplete.
```

不要求所有指针来源丢失的情况都立即放弃运行时检查。

## 7. 内存操作与影子元数据同步

实际内存变化与 Pointer Shadow 必须保持同步。

特别需要处理内存复制、移动和覆盖操作。

### 7.1 基本规则

| 操作 | Pointer Shadow 处理 |
|---|---|
| 指针赋值 | 复制关联 |
| 结构体赋值 | 同步复制其中的指针关联 |
| 数组复制 | 同步复制对应指针关联 |
| `memcpy` | 同步复制对应影子元数据 |
| `memmove` | 按重叠复制语义同步处理 |
| `memset` | 使被覆盖的指针存储位置上的旧关联失效 |
| 普通数据写入 | 不改变所指对象的生命周期元数据 |

### 7.2 Memset 的两种情形

情形一：覆盖指针变量本身。

```c
char *p = malloc(100);

memset(&p, 0, sizeof(p));
```

`memset` 修改的是指针变量 `p` 的实际存储区域。

因此，运行时必须使 `p` 原有的 Pointer Shadow 关联失效。

注意：

- `sizeof(p)` 仍然只是原生指针大小。
- `memset` 不会直接覆盖独立存储的 Pointer Shadow。
- 对象本身的 Object Metadata 不会因此被清除。
- 不能假定全零字节在所有平台上都代表合法空指针。

情形二：修改指针所指对象的内容。

```c
char *p = malloc(100);

memset(p, 0, 100);
```

这里修改的是 `p` 所指向对象的内容，而不是指针变量 `p` 的存储位置。

因此：

- 不改变 `p` 的 Pointer Shadow。
- 不改变对象的 Object ID。
- 不改变对象的生命周期状态。
- 不清除对象元数据。

两种情形必须严格区分。

### 7.3 部分覆盖

不能只处理完整指针写入。

例如：

```c
char *p = malloc(100);

memset((char *)&p + 1, 0, 1);
```

虽然只覆盖了指针存储区域的一部分，但原有指针值已经被破坏。

因此，运行时需要识别写入范围与已登记指针存储区域之间的重叠关系，并使相关 Pointer Shadow 失效。

具体实现需要考虑写入范围识别、结构体布局和并发访问。

### 7.4 外部内存操作

对于未插桩的外部函数，如果它们可能修改指针存储区域，运行时无法天然保证 Pointer Shadow 同步。

需要通过以下方式处理：

- 对常见内存操作提供专门的插桩或运行时实现。
- 对已知外部接口提供适配。
- 对无法追踪的修改给出警告。

## 8. 对象访问检查

通过指针元数据和对象表，可以对内存访问进行检查。

对于一个具有 Object ID 和 Offset 的指针：

1. 根据 Object ID 查询对象。
2. 检查对象是否仍然有效。
3. 根据 Offset 和访问长度检查边界。
4. 检查访问是否符合对象生命周期。
5. 在必要时检查初始化状态。

例如：

```c
char *p = malloc(100);

p[99] = 1;   // 合法
p[100] = 1;  // 越界
```

对象边界为：

```text
[base, base + 100)
```

有效偏移为：

```text
0 ... 99
```

访问检查需要考虑访问长度，而不仅是指针起始位置。

对于无法恢复来源的指针，不能假装已经完成对象边界验证。

## 9. 栈、全局和静态对象

统一对象模型不仅适用于堆对象。

### 9.1 Stack

例如：

```c
void process(void) {
    char buffer[1024];
    int value;
}
```

栈对象在声明位置登记，Site 对应声明位置。

生命周期由函数调用、作用域和语言规则决定。

可以检测：

- Stack Buffer Overflow。
- Use After Return。
- 作用域结束后的非法访问。
- 未初始化读取。

特殊情形：

- 递归调用：同一 Site 可以产生多个对象实例，需要独立实例 ID。
- VLA。
- `alloca`。
- `longjmp`。
- 线程退出。
- C++ 异常展开。
- C++ 临时对象与析构。

这些情况需要结合编译器生成的生命周期信息处理。

### 9.2 Global 和 Static

全局和静态对象也需要登记。

它们具有稳定的定义位置和较长的生命周期。

可以参与：

- 越界检查。
- 非法访问检查。
- 初始化状态检查。
- 生命周期检查。

它们通常不作为普通堆泄漏对象处理。

模块加载和卸载也需要纳入生命周期管理。

## 10. Object Table 与影子数据结构

目前主要涉及三类数据结构。

### 10.1 Object Table

保存对象身份和生命周期信息。

```text
Object ID
    |
    v
Object Metadata
    ├── Base Address
    ├── Size
    ├── Site
    ├── Free Site
    ├── Storage Class
    └── State
```

### 10.2 Pointer Shadow

保存指针存储位置与对象的关联。

```text
Pointer Storage Address
    |
    v
Pointer Metadata
    ├── Object ID
    └── Offset
```

### 10.3 Memory Shadow

Memory Shadow 是一种可选的辅助机制，用于按地址记录内存访问有效性、初始化状态、红区等信息。

它与 Pointer Shadow 的职责不同：

- Pointer Shadow 解决指针来源和对象关联问题。
- Object Table 解决对象身份和生命周期问题。
- Memory Shadow 可以辅助解决地址级别的访问状态检查。

是否需要独立的 Memory Shadow，以及它与 Pointer Shadow 如何协作，仍需进一步研究。

本设计不预设必须采用传统的全地址空间 Shadow Memory 方案。

## 11. C++ 特殊情况

C++ 对象生命周期比简单的堆分配和释放更复杂。

需要进一步覆盖：

- 构造函数与析构函数。
- placement new。
- 对象存储复用。
- 继承与多态。
- 基类与派生类子对象。
- 临时对象。
- 异常展开。
- 容器内部对象。
- 容器扩容与迭代器失效。
- 自定义分配器。

特别需要区分：

**内存对象生命周期**与**C++ 对象生命周期**。

同一块内存可能在不同时间承载不同的 C++ 对象。placement new 等操作可能在不重新分配内存的情况下开始新的对象生命周期。

因此，Object ID 和对象类型信息的更新规则需要符合 C++ 对象模型，不能简单等同于 `malloc/free`。

## 12. 多线程与并发

多线程环境需要保证诊断元数据的一致性。

主要问题：

- 多线程同时访问对象表。
- 指针影子元数据并发读写。
- 原子指针操作。
- 多线程释放和访问竞争。
- 线程退出时的栈对象生命周期。
- 内存复制与指针存储的并发修改。

诊断运行时需要定义并发语义，避免元数据竞争造成错误报告或漏报。

诊断模式可以接受一定的同步开销，但不能因诊断机制本身引入未定义的数据竞争。

## 13. 与现有工具的关系

本体系可以借鉴并评估现有工具的技术。

| 工具 | 主要能力 | 可借鉴方向 |
|---|---|---|
| AddressSanitizer | 地址越界、释放后使用等 | 内存访问检查、隔离区 |
| MemorySanitizer | 未初始化读取 | 初始化状态追踪 |
| UndefinedBehaviorSanitizer | 多种未定义行为检查 | 编译期与运行期检查框架 |
| LeakSanitizer | 内存泄漏检测 | 进程结束时的泄漏报告 |
| Clang Lifetime Safety | 生命周期静态分析 | 编译期生命周期诊断 |
| LLVM compiler-rt | 编译器运行时基础设施 | 运行时实现与集成 |

参考资料：

- AddressSanitizer：https://clang.llvm.org/docs/AddressSanitizer.html
- MemorySanitizer：https://clang.llvm.org/docs/MemorySanitizer.html
- UndefinedBehaviorSanitizer：https://clang.llvm.org/docs/UndefinedBehaviorSanitizer.html
- Clang Lifetime Safety：https://clang.llvm.org/docs/LifetimeSafety.html
- LLVM compiler-rt：https://github.com/llvm/llvm-project/tree/main/compiler-rt

本体系不要求重复实现现有工具已经成熟的所有功能。应评估哪些机制可以复用，哪些需要针对 Pointer Shadow 和统一对象模型重新设计。

## 14. 实现路线

### 14.1 第一阶段：对象生命周期

实现：

- Heap 对象登记。
- `malloc/free`。
- `new/delete`。
- Object ID。
- Object Table。
- Site。
- 释放后访问检测。
- 进程结束时堆泄漏报告。

首先建立可工作的对象追踪系统。

### 14.2 第二阶段：指针追踪

实现：

- 指针赋值传播。
- 指针偏移传播。
- 函数参数和返回值传播。
- 寄存器与临时值元数据。
- Pointer Shadow。
- 结构体指针字段。
- 堆对象内部的指针字段。

这一阶段是整个设计的关键技术验证。

### 14.3 第三阶段：内存操作同步

实现：

- `memcpy`。
- `memmove`。
- `memset`。
- 结构体复制。
- 数组复制。
- 部分覆盖。
- 常见外部内存操作适配。

### 14.4 第四阶段：完整对象模型

扩展到：

- Stack。
- Global。
- Static。
- VLA。
- `alloca`。
- C++ 构造与析构。
- 异常展开。
- placement new。
- 多线程。

### 14.5 第五阶段：双模式构建与性能验证

实现 Diagnostic Mode 与 Native Mode 的双模式编译，以及对应的双运行时。

验证：

- 相同源码的语义一致性。
- 诊断模式的诊断覆盖率。
- 诊断模式的执行开销。
- 原生模式的残留开销。
- 与现有编译器工具链的兼容性。
- Diagnostic / Native 与 Debug / Release 等构建配置的组合兼容性。

## 15. 测试指标

不能只以是否能够运行作为成功标准。

需要建立系统化测试集。

| 指标 | 目标 |
|---|---|
| 检出率 | 尽可能发现真实内存错误 |
| 误报率 | 避免错误诊断 |
| 定位精度 | 准确报告对象 Site、Free Site 和 Access Site |
| 覆盖率 | 统计不同语言结构和内存操作的支持程度 |
| 诊断模式开销 | 衡量诊断对执行效率的影响 |
| 内存开销 | 衡量对象表与影子元数据占用 |
| 原生模式残留开销 | 验证诊断机制是否完全退出 |
| 兼容性 | 验证常见 C/C++ 项目和工具链 |

测试应包括人工构造的错误案例、真实项目以及不同编译优化级别下的表现。

## 16. 当前关键技术问题

目前最需要验证的不是对象表本身，而是 Pointer Shadow 的实现。

重点包括：

1. 如何在 LLVM IR 中追踪指针值。
2. 如何统一处理寄存器和内存中的指针。
3. 如何维护指针存储地址与 Pointer Shadow 的映射。
4. 如何处理结构体、数组和堆对象内部的指针。
5. 如何使 `memcpy`、`memmove` 和 `memset` 与影子元数据保持同步。
6. 如何识别部分覆盖。
7. 如何处理指针来源丢失。
8. 如何避免栈地址复用导致旧 Pointer Shadow 污染。
9. 如何处理原子指针和多线程并发。
10. 如何在不改变原生指针表示的前提下保持诊断准确性。

这些问题应通过最小原型和测试逐项验证，而不是先建立复杂的完整系统。

## 17. 术语表

| 术语 | 中文名称 | 定义 |
|---|---|---|
| Dual-Mode Compilation | 双模式编译 | 同一份源码可以分别采用诊断模式或原生模式进行编译。 |
| Dual Runtime | 双运行时 | 诊断模式和原生模式分别使用不同的运行时。 |
| Diagnostic Mode | 诊断模式 | 启用本体系诊断插桩的编译模式。 |
| Native Mode | 原生模式 | 关闭本体系诊断插桩的编译模式。 |
| Diagnostic Runtime | 诊断运行时 | 提供内存对象追踪、指针关联和错误诊断的运行时。 |
| Native Runtime | 原生运行时 | 不包含本体系诊断元数据维护和诊断检查的原生运行时。 |
| Debug Build | 调试构建 | 编译器用于调试的构建配置，与本体系的诊断模式属于不同维度。 |
| Release Build | 发布构建 | 编译器用于发布的构建配置，与本体系的原生模式并非同义词。 |
| Instrumentation | 编译器插桩 | 编译器自动插入用于追踪和检查程序行为的代码。 |
| Object | 内存对象 | 一段具有确定边界和生命周期的内存实体。 |
| Object Metadata | 对象元数据 | 描述对象地址、大小、身份、Site、存储类型和状态的信息。 |
| Object Table | 对象表 | 保存和索引对象元数据的数据结构。 |
| Object ID | 对象标识 | 区分不同对象生命周期的标识，不依赖地址唯一性。 |
| Pointer | 指针 | C/C++ 原生指针值，不改变其表示、大小和 ABI。 |
| Pointer Metadata | 指针元数据 | 描述指针值与其所指对象之间关联的信息。 |
| Pointer Shadow | 指针影子元数据 | 独立于程序内存存储的 Pointer Metadata。 |
| Pointer Shadow Table | 指针影子表 | 根据指针存储位置查找和维护 Pointer Shadow 的数据结构。 |
| Object Association | 对象关联 | 指针值与某个 Object ID 之间的关联。 |
| Offset | 对象偏移 | 指针相对于所关联对象起始地址的偏移量。 |
| Base Address | 基地址 | 对象所占内存范围的起始地址。 |
| Size | 对象大小 | 对象所占内存的字节数。 |
| Site | 源码位置 | 对象生命周期起始位置对应的源码位置。 |
| Free Site | 释放位置 | 对象被显式释放时对应的源码位置。 |
| Access Site | 访问位置 | 发生内存访问时对应的源码位置。 |
| Storage Class | 存储类型 | 对象的存储类别，包括 Heap、Stack、Global 和 Static。 |
| Heap | 堆 | 动态分配对象的存储区域。 |
| Stack | 栈 | 自动存储期对象通常使用的存储区域。 |
| Global | 全局对象 | 在全局作用域定义的静态存储期对象。 |
| Static | 静态对象 | 具有静态存储期的对象，包括静态局部对象等。 |
| Object Lifetime | 对象生命周期 | 对象从生命周期开始到生命周期结束的有效区间。 |
| ALLOCATED | 已分配 | 对象当前处于有效分配状态。 |
| FREED | 已释放 | 对象已经逻辑释放，不允许继续访问。 |
| QUARANTINED | 隔离 | 对象已逻辑释放，但物理内存暂时保留。 |
| RECLAIMED | 已回收 | 对象占用的物理内存已经回收。 |
| Memory Shadow | 内存影子元数据 | 独立记录内存有效性、初始化状态等信息的辅助数据。 |
| Shadow Memory | 影子内存 | 用于存储影子元数据的独立内存区域及映射机制。 |
| Address Index | 地址索引 | 根据内存地址查找对象或元数据的索引结构。 |
| Provenance | 指针来源 | 指针与其来源对象之间的关联信息。 |
| Use After Free | 释放后使用 | 对象生命周期结束后仍通过指针访问该对象。 |
| Use After Return | 返回后使用 | 函数返回后仍访问其栈帧中生命周期已结束的对象。 |
| Buffer Overflow | 缓冲区越界 | 访问超出对象有效边界的内存。 |
| Memory Leak | 内存泄漏 | 进程结束时仍存在未显式释放的动态分配对象。 |
| Realloc | 重新分配 | 调整动态分配对象大小的操作。 |
| Quarantine | 延迟回收区 | 保存已经逻辑释放、但尚未物理回收的内存区域。 |
| GC | 垃圾回收 | 根据可达性等规则自动回收内存；本设计不采用 GC。 |
| ABI | 应用二进制接口 | 定义二进制模块之间调用、数据布局和链接约定的接口规范。 |
| UB | 未定义行为 | C/C++ 标准未规定行为结果的程序行为。 |

### 17.1 术语关系

```text
Dual-Mode Compilation
    |
    +-- Diagnostic Mode
    |       |
    |       +-- Diagnostic Code
    |       |
    |       +-- Diagnostic Runtime
    |               |
    |               +-- Object Table
    |               |
    |               +-- Pointer Shadow
    |               |
    |               +-- Memory Diagnostics
    |
    +-- Native Mode
            |
            +-- Native Code
            |
            +-- Native Runtime
```

对象与指针元数据之间的关系：

```text
Object
 ├── Object ID
 ├── Object Metadata
 │    ├── Base Address
 │    ├── Size
 │    ├── Site
 │    ├── Storage Class
 │    └── State
 │
 └── Object Association
      ↑
    Pointer
      └── Pointer Metadata
           ├── Object ID
           └── Offset

Pointer Shadow Table
 └── Pointer Storage Address → Pointer Metadata

Object Table
 └── Object ID → Object Metadata
```

### 17.2 命名约定

1. `Diagnostic Mode` 和 `Native Mode` 是本体系定义的编译模式。
2. `Debug` 和 `Release` 是编译器已有的构建配置，不与上述模式混用。
3. `Object` 专指被追踪的内存对象，不指针变量。
4. `Pointer` 专指程序中的原生指针值。
5. `Pointer Metadata` 描述指针值与对象的关联。
6. `Pointer Shadow` 指上述元数据在独立存储中的表示。
7. `Site` 统一表示对象生命周期起始源码位置，不再使用 `Allocation Site` 作为术语。
8. `Object ID` 表示对象身份；地址只是对象当前所在的位置。
9. `FREED` 表示逻辑释放，`RECLAIMED` 表示物理内存回收，两者不能混用。

## 18. 总结

本体系的核心思想是：

**不改变 C/C++，通过编译器和运行时尽可能理解、追踪和检查 C/C++ 的内存行为。**

以双模式编译和双运行时构成整体架构：

- 诊断模式通过编译器插桩和诊断运行时提高内存行为的可观测性。
- 原生模式关闭诊断插桩，通过原生运行时恢复正常执行。

以统一对象模型管理 Heap、Stack、Global 和 Static，以 Object ID 标识对象身份，以 Pointer Shadow 追踪指针与对象之间的关联，并通过编译器插桩同步维护元数据。

诊断模式优先提高诊断覆盖率，原生模式追求零诊断开销。整个体系不追求绝对安全保证，而是追求高检出率、高定位精度和可接受的工程复杂度。
