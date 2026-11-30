# Neora OS

**Global Existence-Centric Operating System**

设计纲要 v0.2

## 1. 核心定位

Neora 是一种以全局 Existence 为基本组织单位、以分布式同步和召回为核心机制的新型操作系统。

Neora 不以文件和目录作为基础组织模型，而是以稳定的全局 Existence 身份组织数据与资源。

核心目标：

1. Existence 身份与物理位置分离。
2. 以 Block 和 Stream 作为两种基本结构类型。
3. 以不可变 Existence 作为主要的全局共享形式。
4. 以同步、缓存和召回支持分布式 Existence 访问。
5. 将人类命名空间从系统 Existence 模型中分离。
6. 以 Existence 统一描述系统中的事物、属性、关系和运行实例。

## 2. 基本 Existence 模型

### 2.1 Existence

Neora 中的一切都是 Existence。

Existence 是系统描述和处理事物的统一基本单位。

系统中的数据、资源、属性、属性值以及运行实例，均以 Existence 表示。

例如：

- Tag
- Text
- Account
- Station
- Site
- Block
- Stream

每个 Existence 都具有唯一身份。

### 2.2 全局 Existence 身份

每个 Existence 具有全局唯一身份（Global Existence ID）。

基本原则：

- 身份不依赖名称。
- 身份不依赖路径。
- 身份不依赖物理位置。
- 物理位置可以随时间变化。
- 全局唯一不意味着全局可访问。

Existence ID 是稳定的逻辑身份，不直接承担访问授权职责。

Existence ID 的具体编码方式仍待定义。

### 2.3 两种基本结构类型

Existence 具有两种基本结构类型：

| Structure | 基本语义 |
|---|---|
| Block | 有界的数据结构 |
| Stream | 有序、可持续读写的数据流 |

两者在系统调用层分别定义。

底层如何存储和组织不属于 API 接口契约，上层也不被强制采用特定组织模型。

### 2.4 两种可变性状态

Existence 具有两种可变性状态：

| Mutability | 语义 |
|---|---|
| Mutable | 内容允许变化 |
| Immutable | 内容不可再变化 |

两种结构类型均可具有这两种状态。

可变 Existence 可以不可逆地锁定为不可变 Existence：

`Mutable → Immutable`

反向转换不存在。

### 2.5 Type

`type` 由两个独立维度组合而成：

- Mutability：Mutable / Immutable
- Structure：Block / Stream

Type 可以缺省，缺省时采用系统默认值。

Type 一旦存在，其值不可变。

具体编码和默认值仍待定义。

### 2.6 Existence 删除

Immutable 不等于永久保存。

Existence 可以删除。

删除、分布式删除传播、物理空间回收的具体语义仍需设计。

## 3. Tag 与 Class

### 3.1 Tag

Tag 用于描述 Existence 的属性。

Tag 本身也是 Existence，Tag 的值也都是 Existence。

一个 Existence 可以具有多个 Tag，每个 Tag 表达一种属性或关系。

Tag 的集合由 `tags` 表示。

### 3.2 通用 Tag

所有 Existence 共享以下通用 Tag：

| Tag | 必需性 | 说明 |
|---|---|---|
| `id` | 必需 | 唯一标识，不可变 |
| `tags` | 可选 | 表示该 Existence 的 Tag 集合 |
| `type` | 可选 | 表示 Existence 的类型，有系统默认值 |
| `owner` | 可选 | 表示归属关系；缺省表示系统所有 |
| `class` | 可选 | 标识 Existence 所属的 Class |
| `name` | 可选 | 名称 |

Tag 缺失表示该属性未被声明，不自动表示不适用。

### 3.3 Tag 集合

`tags` 本身也是一个 Tag，其值表示该 Existence 的 Tag 集合。

Tag 集合可以包含 `id`、`tags` 等 Tag，也可以包含 `tags` 自身。

具体集合表示方式仍待定义。

### 3.4 Class

Class 用于描述 Existence 的分类和语义。

Class 本身也属于 Existence 体系。

Class 与 Type 是不同概念：

- Type 描述 Existence 的结构和可变性。
- Class 描述 Existence 的语义类别。

### 3.5 Text

`Text` 是一个 Class，用于表示文本。

例如：

`name → Text("Alice")`

Text 的具体内部结构尚未定义。

## 4. Account

`Account` 是账户 Class。

### 4.1 User

`User` 不是独立 Class，而是 `Account` 的一种用法别名。

没有 `owner` Tag 的 Account 是 User。

User 的 `owner` 缺省表示系统所有。

User 不需要自我引用，也不需要额外的 owner 指向关系。

### 4.2 组织 Account

普通组织 Account 必须具有 `owner` Tag，指向另一个 Account。

所有 Account 构成以 User 为根的归属树。

### 4.3 Accounts

User 的 `Accounts` 缺省时，等效于：

`Accounts: [User.id]`

User 自身可以直接作为 Account 使用，不需要创建独立的默认 Account。

## 5. Station

`Station` 是设备或计算节点。

典型实例包括：

- 手机
- 工作站
- 服务器

一个 Station 可以承载多个 Site。

Station 是 Existence，其具体属性和关联 Tag 仍待定义。

## 6. Site

`Site` 是 User 登录到 Station 后建立的运行实例。

### 6.1 关联关系

一个 Site 对应：

- 一个 User；
- 一个 Station。

关系具有以下特征：

- 一个 User 可以有多个 Site。
- 一个 Station 可以承载多个 Site。
- User 具有 `Sites`，关联其 Site 集合。

### 6.2 生命周期

- User 登录到 Station 时，建立 Site。
- User 退出时，Site 结束。

Site 是运行实例，不是持久环境，也不是登录状态记录。

### 6.3 状态归属

User 的持久环境状态保存在 User，不保存在 Site。

Site 的结束不意味着 User 的持久环境状态随之消失。

## 7. 分布式 Existence 体系

Neora 的分布式架构围绕 Existence 身份，而不是目录树、文件路径或机器地址组织。

### 7.1 局部可变，全局共享

基本判断：

- 绝大多数 Mutable Existence 属于局部空间。
- Immutable Existence 适合在整个分布式空间传播。
- Mutable Existence 锁定后，可以成为全局共享 Existence。
- Existence 的逻辑身份不随物理位置变化。

局部可以是进程、机器、集群或其他管理域，不预先限定其边界。

### 7.2 同步（Synchronization）

同步主动维护分布式 Existence 的可用性与一致状态。

包括：

- Existence 创建事件传播；
- Existence 锁定事件传播；
- Existence 删除事件传播；
- 其他必要的状态维护。

同步范围、策略和故障恢复机制仍待定义。

### 7.3 召回（Retrieval）

召回根据全局 Existence ID 按需获取 Existence。

包括：

- 本地缓存命中；
- 远程节点获取；
- 分块读取；
- 并行获取。

召回不要求调用方了解 Existence 的物理存储位置。

### 7.4 缓存（Cache）

缓存是同步和召回共同使用的基础设施，而不是独立的 Existence 语义。

缓存可以存在于不同层级：

- 进程；
- 设备；
- 节点；
- 集群。

缓存策略和一致性机制仍待定义。

### 7.5 明确的系统边界

以下机制不属于 OS 的 Existence 管理职责：

- 应用 Existence 引用；
- 应用层 Existence 关系；
- Existence 复制；
- Existence 派生；
- 应用层依赖关系。

这些由应用或专业引擎自行管理。

## 8. 存储架构

Neora 面向两种不同规模的数据负载。

### 8.1 大量分布式细粒度 Existence

重点优化：

- Existence 数量和元数据开销；
- 全局身份查询；
- 随机读取；
- 缓存命中率；
- 批量同步；
- 存储密度。

### 8.2 少量大型 Existence

重点优化：

- 顺序吞吐量；
- 分块读取；
- 并行传输；
- 低拷贝访问；
- 跨节点数据传输。

逻辑 Existence 模型统一，物理存储可以采用不同策略。

## 9. 命名空间与人机交互

传统文件系统中的目录树和路径不再是 Existence 的基础身份机制。

Neora 将命名空间定位为人类使用的组织与发现界面。

它可以支持：

- 层级目录；
- Tag 和分类；
- 搜索；
- 集合视图；
- 多视图组织；
- 用户或任务专属空间。

同一个 Existence 可以出现在多个命名空间视图中，不产生新的 Existence 身份。

应用使用自己的 Existence 引用机制，不依赖人类命名空间。

## 10. 数据库与专业引擎

Neora 提供统一的 Existence 基础设施，不试图把所有数据模型都内置到 OS 中。

关系数据库可以直接构建在 Neora 的 Existence 体系之上，提供：

- 关系模型；
- SQL；
- 索引；
- 查询优化；
- 事务。

图数据库、搜索引擎、向量数据库、时序数据库等也可以采用类似方式。

**OS 提供 Existence 基础设施，专业引擎提供数据模型与计算能力。**

## 11. 传统接口兼容

Neora 不需要为每种历史资源保留独立的底层 Existence 结构类型。

| 传统资源 | Neora 对应模型 |
|---|---|
| 普通文件 | Block 或 Stream |
| Socket | Mutable Stream |
| Pipe | Mutable Stream |
| 实时数据通道 | Mutable Stream |
| 已封存日志 | Immutable Stream |

历史 API 可以通过兼容层映射到新的 Existence 模型。

Socket 在 Neora 内部不需要特殊的 Existence 地位。

## 12. 与 Nodra 的关系

目前分开设计。

- Nodra 是独立的系统编程语言。
- Neora 是独立的操作系统。
- 两者未来可以协同设计。
- 语言类型系统、原生 ABI、运行时与 OS Existence 模型的集成程度，留待双方架构成熟后决定。

现在不以 Neora 的需求反向约束 Nodra。

## 13. Class 清单

| Class | 定义 |
|---|---|
| `Existence` | Neora 中一切事物的统一基本单位 |
| `Tag` | 描述 Existence 属性的基本单位；Tag 本身也是 Existence |
| `Text` | 表示文本的 Existence；内部结构尚未定义 |
| `Account` | 账户；User 是 Account 的一种用法别名 |
| `Station` | 设备或计算节点 |
| `Site` | User 在 Station 上登录后建立的运行实例 |

`App` 曾作为 Class 名称的泛例出现，但尚未定义为本模型中的 Class。

## 14. 关系示例

```text
User U1 (class=Account)
├── Site S1 ── Station T1
└── Site S2 ── Station T2

User U2 (class=Account)
└── Site S3 ── Station T1
```

该示例表达：

- U1、U2 都是 Account。
- U1、U2 分别具有自己的 Site 集合。
- T1 同时承载来自不同 User 的 Site。
- Site 是 User 与 Station 之间的运行实例。

## 15. 待研究问题（TODO）

| 方向 | 待解决问题 |
|---|---|
| 全局身份 | UUID、内容哈希及版本身份的关系 |
| Tag | Tag 身份、值语义、集合表示和递归定义 |
| Class | Class 的定义、继承或组合机制 |
| Text | Text 的内部结构 |
| Type | Type 的编码、默认值及完整定义 |
| 对象权限 | 全局身份与访问授权如何分离 |
| Mutable Existence | 并发写入、状态一致性、锁定原子性 |
| Block | 创建、读取、写入、锁定和删除 API |
| Stream | 追加、读取、关闭、封存和删除 API |
| Immutable Existence | 删除传播与物理回收 |
| 分布式同步 | 同步范围、策略、故障恢复 |
| Existence 召回 | 位置发现、缓存选择、并行获取 |
| 缓存 | 本地缓存、跨节点缓存及淘汰策略 |
| 存储 | 小型 Existence 与大型 Existence 的物理布局 |
| 安全 | 隔离、权限、身份认证和信任边界 |
| Account | Accounts 集合的具体表示 |
| Site | Site 与 Station、User 的具体关联 Tag |
| Site | 运行实例创建、终止和异常恢复 |
| 计算 | 进程、任务、执行环境与 Existence 的关系 |
| 设备 | 设备资源如何映射到统一 Existence 模型 |
| 兼容 | POSIX、网络 API 和既有应用的适配 |

## 16. 当前架构的核心判断

1. Existence 取代传统 Object，成为系统唯一的基础事物单位。
2. 全局 Existence ID 取代路径成为 Existence 的稳定身份。
3. Block 与 Stream 成为系统调用层的两种基本结构类型。
4. Mutable 与 Immutable 成为 Existence 的两种可变性状态。
5. Mutable Existence 可以不可逆地锁定为 Immutable Existence。
6. Tag、Class、Account、Station、Site 和 Text 统一属于 Existence 体系。
7. 局部状态演化与全局 Immutable Existence 分发成为主要工作模式。
8. 分布式同步与召回成为系统核心机制。
9. 人类命名空间与机器 Existence 身份彻底分离。
10. OS 提供统一的 Existence 基础设施，专业引擎负责上层数据模型与计算。

## 17. 下一阶段

优先完整定义 Block API 和 Stream API。

重点包括：

- 创建；
- 读取；
- 写入；
- 锁定；
- 删除；
- Mutable 与 Immutable 的具体行为；
- 并发访问；
- 分布式召回。

设计原则：

**API 定义行为契约，不规定物理实现。**

在 API 契约确定后，再展开内核、存储、缓存、同步和分布式实现设计。

---

# Neora OS 架构补丁：Class、Action 与登录模型

**状态：设计讨论稿**  
**日期：2026-11-30**

## 1. 设计目标

明确 Existence 的行为定义机制，并进一步明确 Account、User、Station、Environment 和 Site 之间的关系。

核心原则：

- Existence 的操作由其 Class 确定。
- Class 通过 `Actions` Tag 声明支持的 Action。
- Action 是独立的 Existence。

## 2. Class 与 Action

### 2.1 Class 的 Actions Tag

Class 通过 `Actions` Tag 声明可用 Action。

`Actions` Tag 保存全局 Existence ID，每个 ID 指向一个独立的 Action Existence。

示意：

```yaml
Class: Account

Tags:
  Actions:
    - action_id_1
    - action_id_2
```

### 2.2 Action

Action 是独立的 Existence，表示一种可执行行为。

Action 的定义与其引用关系分离：

- Class 声明支持哪些 Action。
- Actions Tag 保存 Action ID。
- Action Existence 保存自身定义。

同一个 Action ID 可以被多个 Class 引用。

Action 的具体定义结构，包括参数、返回值、约束和实现形式，仍待设计。

## 3. 基础 Class

基础模型目前包含：

| Class | 职责 |
|---|---|
| Account | 账户 |
| Action | 可执行行为 |
| Class | Existence 的语义类别及可用 Action |
| Existence | 统一存在实体 |
| Site | 运行环境 |
| Tag | Existence 的属性与关系 |

其他基础 Class 是否需要扩充，继续根据具体系统需求研究。

## 4. Account

Account 表示账户实体，负责账户身份及账户管理。

候选 Actions：

- Create
- ChangeCredential
- Recover
- UpdateProfile
- Enable
- Disable
- Delete

这些 Action 的最终集合及具体定义仍待确认。

Authenticate 不必预设为独立 Action，可以作为 Station.SignIn 的内部认证步骤。

**User 是没有 `owner` Tag 的 Account。**

## 5. Station

Station 表示设备或计算节点，是用户登录的目标。

SignIn 和 SignOut 均属于 Station 的 Action。

候选接口：

```text
Station.SignIn(Account, Credential)
Station.SignOut(Site)
```

### 5.1 SignIn

SignIn 的基本语义：

1. 接收 Account 和认证凭证。
2. 验证 Account 身份及账户状态。
3. 获取 User 的 Environment。
4. 在 Station 上建立 Site。
5. 将 Environment 加载到 Site。
6. 返回 Site ID。

Authenticate 是 SignIn 过程中的认证行为，不预设为必须独立暴露的 Action。

### 5.2 SignOut

SignOut 的基本语义：

1. 接收目标 Site。
2. 确认其与当前登录关系相符。
3. 保存 Environment 状态。
4. 结束 Site 运行实例。
5. 释放相应运行资源。

SignOut 不等同于删除 Account 或 Environment。

## 6. Site

**Site 是一个运行环境的一次运行实例。**

基本关系：

```text
User
  │
  └── Environment
          │
          ├── Site A
          │     └── Station A
          │
          └── Site B
                └── Station B
```

Site 的候选生命周期行为：

- Start
- Terminate
- Suspend
- Resume

这些 Action 的归属及完整生命周期语义仍待确认。

SignOut 结束对应 Site 的运行实例，但不删除 User 的 Environment。

## 7. 当前设计结论

本次补丁确定：

1. Class 通过 `Actions` Tag 声明可用 Action。
2. Actions Tag 只保存 Action ID。
3. Action 是独立 Existence。
4. 同一 Action 可以被多个 Class 引用。
5. SignIn 和 SignOut 属于 Station。
6. User 是没有 `owner` Tag 的 Account。
7. Environment 是持久化运行环境。
8. Site 是 Environment 在 Station 上的一次运行实例。
9. SignOut 结束 Site，但保留 Environment。
10. 当前阶段不引入 Action Request、Execution、Handler 和 Runtime。

## 8. 后续待研究

- Action 的完整定义结构。
- Action 参数与返回值的表达方式。
- Action 的实现形式。
- Account 的最终 Actions 集合。
- Environment 的内部结构及 Class 归属。
- 多 Station、多 Site 情况下的 Environment 同步。
- Site 的完整生命周期。
- 基础 Class 体系的进一步扩充。

---

## Login, Recall, Read and Signout

### 1. Overview

Neora 的一次典型用户会话由以下阶段组成：

1. Signin：Station 发起认证并创建 Site。
2. Recall：召回 Station，获得资源访问权限。
3. Read：通过当前运行上下文访问 Existence。
4. Signout：保存会话历史并删除 Site。

基本关系：

- Account 承载持久身份、持久环境状态和历史日志。
- Station 决定登录认证，并负责创建 Site。
- Site 表示当前运行实例。
- Recall 负责资源召回及访问权限的获得。
- 被访问的 Existence 保持独立存在，不因访问而复制到 Site。

### 2. Signin

用户通过 Station 发起登录。

    T1.signin(Account U1)

Signin 由 Station 提供并决定认证过程。

认证成功后，由 `T1.signin` 创建 Site。

新建的 Site：

    Site S1
      class = Site
      id = S1
      user = U1
      station = T1

同时更新 User 的 Site 关联集合：

    U1
      Sites = [S1]

设计约束：

- Account 不负责定义统一认证机制。
- 认证由 Station 的 `signin` 决定。
- Site 由 `signin` 创建。
- 一个 Site 对应一个 User 和一个 Station。
- 一个 User 可以有多个 Site。
- 一个 Station 可以承载多个 Site。

### 3. Recall

登录成功后，执行 Station 召回：

    Recall(T1)

召回 T1 时获得 Text 的访问权限。

设计约束：

- Site 创建时不预先授予 Text 访问权限。
- 访问权限在 Recall(T1) 时获得。
- Site 是运行实例，不是权限集合本身。
- Recall 的具体实现和权限表示方式尚未定义。

### 4. Read

用户通过当前运行上下文访问 Text Existence。

例如：

    Text X1
      class = Text
      id = X1
      content = "Hello, Neora!"

读取操作：

    Read(X1)

读取结果：

    Hello, Neora!

设计约束：

- Text 是独立的 Existence。
- Read 不意味着将 Text 复制到 Site。
- 被读取的 Existence 不因访问而改变其持久身份。
- 访问必须满足 Recall 所获得的权限条件。

### 5. Signout

用户退出时执行 Signout：

    Signout(S1)

Signout 包含两个结果：

1. 将本次 Site 会话的历史记录保存到对应 Account 的日志。
2. 删除 Site Existence。

    Signout(S1)
        |
        +-- Save session history to Account U1
        |
        +-- Delete(S1)

设计约束：

- Site 结束采用删除 Existence 的方式。
- 不通过修改 Site 的生命周期状态表示结束。
- 删除 Site 后，历史记录由 Account 日志保存。
- User 的持久环境状态不随 Site 删除。
- Station 和被访问的 Text 不受影响。

删除 Site 后，User 的 Site 集合移除对应关联：

    U1
      Sites = []

### 6. Complete Example

初始 Existence：

    Account U1
      class = Account
      id = U1

    Station T1
      class = Station
      id = T1

    Text X1
      class = Text
      id = X1
      content = "Hello, Neora!"

执行流程：

    T1.signin(U1)
        |
        +-- Authenticate U1
        |
        +-- Create Site S1
              |
              +-- user = U1
              +-- station = T1
              |
              +-- U1.Sites = [S1]
                        |
                        v
                   Recall(T1)
                        |
                        +-- Obtain Text access
                        |
                        v
                     Read(X1)
                        |
                        v
                  "Hello, Neora!"
                        |
                        v
                    Signout(S1)
                        |
                        +-- Save session history to U1
                        |
                        +-- Delete(S1)
                        |
                        +-- U1.Sites = []

最终状态：

| Existence | 最终状态 |
|---|---|
| Account U1 | 持续存在 |
| Station T1 | 持续存在 |
| Text X1 | 持续存在 |
| Site S1 | 已删除 |
| Account U1 的日志 | 保存本次会话历史 |
| Account U1 的持久环境 | 保留 |

### 7. Lifecycle and Responsibility

| 操作 | 负责实体或机制 | 结果 |
|---|---|---|
| Signin | Station | 发起认证 |
| Authenticate | Station.signin | 确定登录 Account |
| Create Site | Station.signin | 创建运行实例 |
| Recall | Recall(Station) | 获得资源访问权限 |
| Read | Read(Existence) | 读取 Existence |
| Signout | Signout | 结束当前会话 |
| Save History | Account | 保存会话历史 |
| Delete Site | Delete | 删除运行实例 |

### 8. Pending Design

以下实现细节尚未定义：

- Station 的认证机制和认证数据结构。
- Signin、Signout 的完整接口。
- Recall 的召回范围、执行机制和权限表示。
- Read 的具体访问协议。
- Account 日志的结构、粒度及保存策略。
- Site 与 User、Station 之间关联关系的具体 Tag 表示。
- `Sites` 集合的具体表示方式。

以上事项不影响当前已经确定的生命周期与职责划分。
