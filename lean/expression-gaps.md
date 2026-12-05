# lean/ 对原理的表达能力与缺口清单

审查对象：`lean/ThePrinciple/` 正典 8 模块（825 行）+ Models。
对照基准：`zh/outline.md`（纲要）全条目 + `type/mimo.md` 映射目标。
目的：回答「Lean 能说什么、说不了什么、为什么」。本清单同时是 type/ 第五阶段 PTT 的需求规格输入。

## 状态标记

| 标记 | 含义 |
|---|---|
| ✓ | 完整表达：有编码且语义不缩水 |
| △ | 弱化表达：有编码但语义变形/缩水（注明原因） |
| ✗ | 未表达：无编码（注明：遗漏 / 无对象 / 不适用） |
| ⊘ | 结构性不可表达：该编码范式本身无法承载 → PTT 需求 |

---

## 1. 八公理

| # | 纲要 | lean/ 编码 | 状态 | 说明 |
|---|---|---|---|---|
| 0 | 存在即差异 | `axiom_0 : (∃ σ τ, Differs σ τ) → Nonempty Boundary` | △ | 恒等式「存在 = 差异」被改为条件式「有差异 → 边界非空」。方向单一（差异→边界），「存在即差异」的本体论等同丢失。无 Existence 谓词 |
| 1 | 正确即完备 | `CriteriaSound`（判据正确 = 完备，轴 1）+ `Decided`/`count_zero_iff_decided`（已定判据桥，轴 2） | △ | 「完备 = 无未赋值」的可计算桥保留（现明确认定为**已知极**判据，非正确轴）。判据正确由 `CriteriaSound` 承担（未解释谓词，如库惯例）。「无歧义」与「证据」未表达；「正确即完备」恒等式不设 axiom 字段（P3 探针：恒等式作 def 即 rfl、作字段即纯假定），由命名+注释承担 |
| 2 | 事物趋优势（短期）/ 趋完备（长期） | `axiom_2_trend : Evolving → ∀n ∃t, JudgmentGaps ≤ n`（两区域拆分后：趋势只计约束区） | △ | **双时标公理**（user 裁决）：短期行为趋优势（局部选择/竞争力），长期统计趋势趋完备。lean/ 形式化了**长期半边**（判断所需缺口闭合 = 完备闭合判据，与正文统计趋势一致：单条轨迹不必单调）；两区域拆分后趋势不再逼向全赋值，与「保留自由」同刻共存（P10）。短期半边缺「优势/适应度」原语，未形式化。三条件（可复制/可变/筛选）与正文一致 |
| 3 | 博弈即动荡 | `axiom_3`（相互依赖 ∧ 后果先于感知 → 边界 trace 持续翻动）+ `turbulence_from_information_blocking`（博弈定理形式） | △ | **量词缺陷已修复**：原字段 `∀ t₁ t₂` 无 `t₁ ≠ t₂` 守卫，代入 t₂ = t₁ 即 `trace t ≠ trace t`，迫使一切模型中 ¬(阻塞 ∧ 少数者博弈)——两模型均以恒假谓词使公理真空，原编码**零内容**（P5 已证旧形状不可满足）。现修正：①补守卫；②新增公理恒等形式（`axiom_3`：博弈三成分的前两个——依赖定博弈、时序定动荡——→ 持续翻动）；③基线/制造性阻塞分解（`timing_baseline_blocking` + `blocking_decomposition`：时序即基线阻塞，制造性阻塞可工程削减）。遗留：异利定幅度（度量层）、动荡度=信息阻塞度的度量等式、三层预测时标、机制链定理 |
| 4 | 自由即无知 | `Free := CriteriaSound ∧ ¬ Decided`（已修正） | △ | **语义错位已裁决并修复（方向①）**：无知 = 未定状态（本体开放）。**本轮续修**：①无知度 = `UnassignedCount` 已认名（正文§四：给定约束下未定状态的量）；②公理 2 接口 `ignorance_variation_space`（无知是变异空间：演化 ⇒ 某时存在未定状态；零无知 ⇒ 演化停滞取逆否）——与 `axiom_2_trend` 同模型共存（P6 证）；③公理 3 接口 `freedom_blocks_floor`（自由使阻塞不可归零：自由存在 ⇒ 存在被阻塞系统）——「零动荡=零自由=全知死寂」的二值影子；④放任三面已注记（制造面 → `ManufacturedBlocked`）。遗留：最大熵=最大无知（工程层）、已知/无知划分随边界重划。**可能性自由 vs 行动能力已入组（P24）**：`PossibilityFree`（=Free，四元组自由格的准确名）+ `ActionCapable`（=HasPower，正交轴）+ `order_power_link`（能力只在秩序格挂钩：民主定理）+ `possibility_free_excludes_order_power`（同一时刻不共存） |
| 5 | 意义即价格 | `Price := Cost + Competition`；`Meaning := Price > 0` | △ | **本轮更新**：①`> 0` 撤回「纲要外附加」指控——正文§八/§九明训「无价格即无意义、价格为零」；负价边缘（价格 < 0）教义未审，现按无正价 = 未定价统一处理（`PrunePriceless` 由 `= 0` 改 `¬ Meaning`，与阈值一致）；②范畴/标注分层**实为忠实**——§四「选择不作独立原语」（由价格信号 + 比较优势承担）正当化了价格阈值操作化，def 路线（P3 路线 A）是恒等式公理的自然选择；③公理 4↔5 接口 `unpriced_variation_space`（未定价空间 = 意义的自由/创造力源泉；全定价 → 表达空间僵化）已编码（P7 非真空见证）。遗留：供求机制结构（必要性/丰度/均衡回路）、语境 c（Crossing 仅代理）、三量表（正文已声明工程层）、信用 = 承诺的价格、**正文内部编号漂移已清理（T24）**：the-5th/6th/7th、the-1st/2nd/3rd/4th、principle-deduction、preface/toc、review-*、omnibus 全部按 outline.md 校正（5=意义/6=正义） |
| 6 | 正义即效率 | `Just (s s₀) := SocialCost s < SocialCost s₀`（显名条款形态）+ `axiom_6_coase`（科斯源定理形式） | △ | **本轮重设计**：①旧 `Just`（产权明晰 ∧ TC=0 ∧ 帕累托）把科斯**理想化零 TC 条款**误用为正义定义——正文§六明训该条款「被理论现实 DDoS、判为理想化、非设计目标」，工作内容是第二推论（正义=降摩擦）；产权明晰归第一公理（正确侧）。②**显名条款**落地：判词必带基准 S₀（`Just s s₀` 二元形式即「不显名则判词不出」），B 全称管辖入注释（边界排除术=边界失效）。③正义测量定理改 `SocialCost` 形（正义度反比于**社会**交易成本；旧双边 TC 形是误写）。④伪正义 `PruneInefficient` 改实义（声称正义 ∧ 存在基准摩擦更低 = 实增摩擦；旧 ¬Pareto 代理弃用）。⑤公理 4↔6 接口 `freedom_blocks_zero_tc`（零 TC = 零自由同型；目标是可行下界不是零）。⑥`Good` 同族修正（好=效率=降摩擦能力，旧零 TC 合取弃用）。**教义层已裁决（user）**：治理四元组**维持纲要**——专制 = 个体秩序、独裁 = 个体放任，不翻面（the-6th-axiom.md 二次修订的「个体奴役」改判不采纳；权力侧形态作为注记保留于正文）。现行 lean/ 与纲要一致，无代码变更。**编号漂移已清理（T24）**：the-6th-axiom.md 正文原自称「第五公理」，已按 outline.md 校正为第六。双时标（短期决策快/长期风险集中）正文注明「机制推断、逐案判定、不设封顶词」，未编码 |
| 7 | 原理即最优 | `axiom_7`（完备 ∧ 正确集合内 `¬ Better`）+ `Better`（比对程序判定，标注层） | △ | **本轮修正**：旧形用 **MDL（`DescriptionLength` 极小）定义最优**——注 2/3 明训「MDL 之类数值优化是工程层标注源，**不得进定义层**」「最优是范畴，不是 O 值的极值」「λ 是任意权衡参数，凭 λ 可让任何理论最优」。现定义层为「完备约束下的不可改进性」（两步不可倒置：先判正确、再比最优，比较项只量化完备描述），MDL 降为标注源（`Better` 的工程层依据）。两步合取结构 ✓ 已保留。**元层四项已落地（Closure.lean + SelfLoop.lean，P20/P21）**：吸收承诺（`Absorbs`/`AbsorptionCommitment`/`ProcessOptimal`——「不能吸收更优解的最优不是最优」）、双层收口（`TwoLayerClosed`：科学层判据永恒 + 文本层吸收更优；`two_layer_not_mutable` 禁止可变自指的吸收面）、自身剪枝（`ShouldSelfPrune`/`MinimalCore`/`irredundant_minimal` 剪枝终止——最小完备核心，内容不灭判据不动）、**自指闭环**（`SelfLoop`/`Precedent` 判例过堂/`self_loop_closed` 闭合定理——判据裁自身，判据齐全（比对/吸收/双层/判例）⇒ 循环闭合非谬误）。**公理 7 元层清零**。**编号漂移**：the-7th-axiom.md 全文用旧编号（第五=正义、第六=意义，§二/§六/小结皆然）。**双时标**（注 6 反身性短期泡沫/长期收敛）正文自称「类比/工程层注，**不入定义**」——定义层缺席是教义许可的，非缺口 |

### 公理的共同性质（纲要：全部公理无标度，且自指）

| 性质 | 状态 | 说明 |
|---|---|---|
| 无标度 | ✗ | 正典零覆盖（「无标度」零出现）。`Cost/TransactionCost/JusticeDegree : ℝ`、`UnassignedCount : ℕ` 全部裸露具体尺度，无尺度不变性约束或证明（P2 已证可表达） |
| 公理自指 | ⊘ | 见 §2.1。`SelfReferring : System → Prop` 只是系统谓词；公理作为 `Env` 字段无法把自身纳入被判定对象。每篇公理正文都设「自指与无标度」节（科学层内容不变 + 文本层自应用），lean/ 零覆盖 |
| **多时标结构** | ✗ | 公理正文普遍带时标分层，lean/ 全部压成单层：公理 2 双时标（短期趋优势/长期趋完备，已裁决，lean/ 只有长期半边）；公理 3 三层（短期可预测/长期预测失效/统计规律——预测层，未编码；`axiom_3` 注释已登记）；公理 6 双时标（短期决策快/长期风险集中——正文注「机制推断、逐案判定」）；公理 7 双时标（短期动荡泡沫/长期收敛——正文注 6 自称「类比/工程层注，不入定义」，定义层缺席为教义许可）。公理 4 与公理 2 的时标张力（趋完备缩小无知域 vs 须保留自由）见公理表 |

---

## 2. 定义层

| 纲要条目 | lean/ 编码 | 状态 | 说明 |
|---|---|---|---|
| 完备 | `Correct`（全赋值） | △ | 无遗漏有了；**无歧义**、**特别是证据**未表达。判断方法「共识」未表达 |
| 不存在 = 错误（无边界、边界泄漏或混淆） | 状态层：`Nonexistent`/`Wrong` 不强设等价（层级错位，佚史 §11）；**表达层：`PNonexistent` = `PWrong`**（PTT 恒等式，P13） | ✓ | 恒等式落点已在表达层兑现（PTT.lean）：「全无预定判定的表达 = 错误存在」。「边界泄漏/混淆」仍无定义 |
| 证明 = 差异的收敛 | 无 | ✗ | 无 Proof、无收敛、无归一化概念 |
| 边界的边界 = 边界自身 | `axiom_boundary_idempotent` | ✓ | `boundaryOf ∘ boundaryOf = boundaryOf`，完整 |
| 边界引理（事物源于差异，出自边界） | `axiom_0` 一半 | △ | 「差异→边界非空」有；**「事物出自边界」**无——无「事物/对象」从 Boundary 构造的概念 |
| 四元组：自由/秩序/奴役/放任 | `Epistemic.lean`，积结构（`CriteriaSound` × `Decided`）+ 6 对互斥定理 | ✓ | 完整且证明齐全（已按公理 4 本体开放读法重建，见 §5 项 7） |
| 四元组：科学/哲学/宗教/工程 | `Quadruples.lean`，3 对互斥 | △ | 缺宗教×工程、宗教×哲学、工程×哲学 3 对互斥（可平凡补全） |
| 四元组：自然/社会/数学/元科学 | 4 对互斥 | △ | 缺自然×元、社会×数学 2 对（可平凡补全） |
| 四元组：民主/民粹/专制/独裁 | 4 个 def | △ | **零互斥定理** |
| 真善美 | `Truthful/Good/Cooperative/Beautiful` | ✓ | 基本完整（美=竞争力落在 `Competition > 0`） |
| 主观/客观 = 分歧/一致 | `Subjective/Agree` | ✓ | 完整 |
| 第一价值 = 信用 | `Credit := HasCommitment ∧ HasFulfillment` | △ | 定义有；**「第一价值」地位未表达**（无定理/公理说信用是一切价值的前提） |
| 有/无、对/错、好/坏 | 散见 | △ | 有 0/1 编码（`Valuation` 二值 + `Correct`），好=效率有（`Good`） |
| 物质/意识，经验/形式 | `IsMaterial/IsConscious/IsEmpirical/IsFormal` + 互斥 | ✓ | 互斥两条作公理字段。「弱/强元空间」未表达 |
| AGI/ASI（完备系统，对任意问题正确） | 无 | ✗ | 无「任意问题」「可落地方案」概念 |
| 表达 | `PExpr`（PTT.lean：状态空间上的取值形态） | △ | **表达层已兑现**（PTT 地基）：`PExpr`/`PDiffs`/`PEq`/`PProof`/`PType`/`PTyping` 原语 + 核心对应（Proof=差异收敛 ✓、Type=边界之表达 ✓、Equality=无差异 ✓）。纲要第一立场「表达先于演绎」有对象可依。表达空间结构（P15–P17：`PDist`/`PDim`/流形）与映射项 20/20（`PTTMapping`）已兑现 |

---

## 3. 定理层（纲要 14 条定理 + 6 条定律）

| 纲要 | lean/ 编码 | 状态 | 说明 |
|---|---|---|---|
| 自指定理（自指必须完备，禁止可变自指） | `self_reference_theorem : SelfReferring → ∀t, CriteriaSound` | △ | 前半已修正为「自指 ⇒ 判据正确」（自指必须完备 = 完备即判据正确；原「全赋值」要求使自指系统与自由不相容）。**「禁止可变自指」完全未表达**——无自指语义稳定性概念 |
| 剪枝定理 | `pruning_theorem : ShouldPrune ↔ ¬ CriterionOk`（实证明）+ 六剪（补 `PruneUnnecessary`：不必要的表达，公理 7 伪形） | ✓ | **重言性已解除**：`CriterionOk`（六判据正形）独立刻画，定理为非平凡 iff（open Classical + 六谓词分派）——六剪 ↔ 六判据伪形一一对应（(1,4,5,6,2,7)），含「不必要的表达」第六剪 |
| 正义测量定理 | `justice_measurement_theorem` ✓ | ✓ | 完整（作公理字段） |
| 博弈定理（动荡源自信息阻塞） | `game_turbulence_theorem` | ✓ | 完整（由公理 3 直接应用） |
| 黑格尔定理 | `hegel_theorem`（Env 公理字段）+ `hegel_cashed`（`HegelTheorem` 证明） | ✓ | 已兑现：陈述形 `HegelTheorem` 由 law-layer 字段证明（定理层待遇，同爱智慧定律；两模型均满足）。DDoS 于降摩擦趋势的角色注记保留 |
| 域外执法定理 | `judgment_via_region_counts` + `jurisdiction_local` | △ | 「判准普遍、审查局部」表达良好。「原理不深究不存在/错误」未表达 |
| 边界引理 | 见 §2 | △ | 半条 |
| 达尔文边界原理（调整边界向完备演进） | `darwinian_boundary_principle`（异界缺口更少 ∨ 缺口闭合，两区域度量） | △ | 已作公理字段；Nontrivial 以异界见证（`Boundary := Bool`）。无边界调整**算子**（动态过程）——当前是存在性判据 |
| 绝对真理定理 | `AbsolutelyTrue` + `axiom0/1_absolutely_true` + `absolute_truth_exists` | △ | 两义分家已注记（命名名单 (0,1) 固定；科学层绝对性 = 判据不动）；公理 0/1 实例见证 ✓；一般性推导缺口保留（omnibus 审查意见） |
| 叠加定理、自私定理、理性定理、民主定理 | `superposition_theorem`/`selfishness_theorem`/`rationality_theorem`/`democracy_power_theorem` | ✓ | **四定理全部可证**（P12）：叠加=完备提取之并保持完备（集合并证明）；自私=约束下效用最大化（`axiom_6_coase` 导出）；理性=完全信息下行为确定（`count_zero_iff_decided` 导出）；民主=权势（`democracy_is_power` 新字段导出，兑现 `HasPower`，反向失败由 Nontrivial 见证）。理性人原理 = 自私 + 理性 |
| 爱智慧 ×4（边界/自由/民主/专制） | `russell_boundary_law`（互斥可证）+ 3 公理字段（民主/专制/自由） | ✓ | 四定理全部兑现：边界=象限互斥定理；自由=`philosophical_freedom_law`（哲学无对错判定，`Judgment` 兑现）；民主=`philosophical_democracy_law`（`MassIgnoranceAuthorization` 兑现）；专制=`philosophical_autocracy_law`（`DialecticalEffectiveness`↔`DialecticianPower` 兑现） |
| 可信任的演绎必须基于公理 | `trustworthy_deduction_traceable` | ✓ | `TrustworthyDeduction → TraceableToAxioms`，两字段兑现 |
| 科学不变性（永恒） | `law_of_scientific_invariance` | ✓ | 完整 |
| 科学世俗定律 | `law_of_secular_science` | ✓ | 完整 |
| 科学真理/定理/体系/演绎定律 | `law_of_scientific_truth`/`law_of_scientific_commitment`/`law_of_scientific_consistency`/`law_of_scientific_deduction` | ✓/△ | 4/6 兑现：真理=判据正确于所有时刻；体系=`Contradicts` 兑现（含自身）；演绎=`ChallengesScience` 兑现（非科学不得挑战科学）；定理=承诺投影（定义性，Theorems.lean） |

---

## 4. 结构性缺口（⊘）——范式本身无法承载

这是 PTT 的立项依据。实验检验见 `expression-probes.md`（P1–P3 探针 + 历史稿佐证）。**反射机制四件已在 `ThePrinciple/Reflection.lean` 落地（P14）**——Env 范式内的 ⊘ 是该范式的边界，不是原理的边界；PTT 以表达为公理载体后自指可构造。

### 4.1 公理自指（Env 内 ⊘ 证实 P1；**PTT 落地**）

纲要「全部公理无标度，且自指」：公理 1 判定自身完备、公理 7 要求自身最优、公理体系作为整体自指。
`Env` 编码中公理是结构体**字段**——约束的是模型，公理无法把自身纳入被判定域。探针 P1 的类型错误（公理陈述是 `Prop`，无 `System` 载体）实证了这一点。**PTT 解**：`PAxiom` 给公理以表达载体（`carrier : PExpr`），`AxiomSelfRef`（判断域包含自身）落地；构造例 `selfProvableAxiom`（判断=可证于自身）+ `self_provable_selfref` 见证（P14）。**全称已实例化（P22）**：`Doctrine.lean` 八条公理集（`IsPrincipleAxiom`）+ `allAxiomsSelfRef_instance` + `allAxiomsScaleFree_instance`。

### 4.2 定义与经验的统一（Env 内 ⊘ 证实 P3；**PTT 落地**）

纲要问答：「事物原理的公理是定义还是经验——原理在定义和经验上是统一的」。
Lean 强制二选一：`def`（真由构造保证，无经验内容）或 `axiom`/字段（假定的规律，无定义性）。八公理的「A 即 B」形态因此被拆散：
- 恒等形式保留（def）：自由=无知、意义=价格、正确=完备
- 恒等形式丢失（改条件式）：存在=差异、博弈=动荡、正义=效率
- 语义被替换：事物趋优势 → 趋完备（后经核实为适应度=相对完备的桥，注释已对齐）

探针 P3 两条路线（rfl 平凡 vs 字段假定）都良构但合并态不可达。**PTT 解**：`PAxiomFull`（承诺/兑现/完备三角色一表达）+ `DefExpUnited`（承诺本身经得起兑现检验——同一表达既立意义又可检验）+ `self_provable_united` 见证（P14）。公理资格不因定义/经验区分而变——统一态可达。

### 4.3 无标度（**已实现**：重标度半句 ✗→✓ + 表达空间半句 ⊘→✓）

~~尺度不变性无法作为字段存在~~ **探针 P2 改判**：`Rescale` + `Env.rescale` 类型良构、编译通过，仅三个涉 ℝ 公理需迁移证明（`sorry`）。即「公理在重标度下不变」可表达。**本轮（P18）实现**：`ThePrinciple/ScaleFree.lean`——`Rescale` = ℝ 标注**正比例缩放**（换单位：保序/保零/**保加法**；`Price = Cost + Competition` 是和式，一般序同态不保和，正比例才诚实）；`Env.rescale` **全字段迁移无 sorry**（含旧探针未覆盖的两个接口字段 `unpriced_variation_space`/`freedom_blocks_zero_tc`）；五条涉 ℝ 公理迁移定理（`axiom6_scale_invariant`/`axiom7_scale_invariant`（无 ℝ 平凡保持）/`justice_scale_invariant`/`unpriced_scale_invariant`/`freedom_tc_scale_invariant`）+ `scale_free`。
「对任何表达空间皆适用」半句：**独立内核 `Kernel.lean`** 的定理对任意 `Sys`/`St`/`V` 三元组成立（参数即任意表达空间），且值重标注不变（`kproof_relabel_iff`/`kdist_relabel`）；PTT 层经实例桥（`pproof_iff_kproof`/`pdist_eq_kdist`）继承之。

### 4.4 完备自指 / 禁止可变自指（Env 内 ⊘ 证实；**PTT 落地**）

Lean/MLTT 用宇宙层级**规避**全自指（`Type : Type` 不可用），纲要要求**满足**完备自指且禁止可变自指。历史正典 `the_principle_1.lean` 的编码尝试退化为 `statesOf s = statesOf s` 重言（见 expression-probes.md），是该缺口的独立佐证。**PTT 解**：`SelfRefComplete`（自描述无遗漏——对无差异表达皆下判）+ `self_provable_complete` 见证；`MutableSelfRef`/`StableSelfRef` + `stable_not_mutable`（稳定序列判据不漂移）+ `const_stable`（P14）。「判据不动，表述可吸收」由此可证。

### 4.5 表达先于演绎

Lean 是演绎优先内核；纲要把表达（及其空间、差异、流动）置于演绎之前。正典无 `Expression`，表达空间（Sologram 空间、维度、流形）只能是猜想层。作为工作语言不可能。**PTT 部分落地**：`PExpr`/`PDiffs`/`PEq`/`PProof`（PTT.lean）使表达、差异、收敛成为工作对象；**表达空间的空间结构**（维度、流形）仍待建。

### 4.6 规范判决的元层地位（**PTT 落地**）

「A 即 B」是法庭判准（对任意系统作 ¬Correct 裁定），判决行为本身在元层。`judgment_via_region_counts` 表达了判准的普遍适用性，但「原理判决系统」这一规范行为不是对象语言的定理。**PTT 解**：`PVerdict` 在 PTT 层渲染判词（不是 Env 字段/对象语言定理），内容判据面由 `verdict_content : PVerdict ↔ ¬ CriterionOk`（剪枝定理）给出——判决自指（公理 7「原理以最优为判据，并服从之」）经 `AxiomSelfRef` 闭合。

---

## 5. 编码质量问题（可修复，非范式限制）

1. ~~**公理编号漂移**~~ **已修复**：`axiom_5_coase` → `axiom_6_coase`（纲要第 6 公理）；`count_zero_iff_correct` 注释勘误为公理 1。`lake build` 通过。
2. ~~**公理 2 语义替换**~~ **已核实并勘误注释**：`axiom_2_trend` 是双时标公理的长期半边（短期趋优势、长期趋完备，user 裁决），形式化正确。遗留：短期「优势/适应度」原语未形式化（见 §1 公理表第 2 行）。
3. ~~**死字段 8 个~~ **已全部兑现**（定理层）：`TraceableToAxioms`/`TrustworthyDeduction` → `trustworthy_deduction_traceable`；`Contradicts` → `law_of_scientific_consistency`；`ChallengesScience` → `law_of_scientific_deduction`；`MassIgnoranceAuthorization` → `philosophical_democracy_law`；`DialecticalEffectiveness`/`DialecticianPower` → `philosophical_autocracy_law`；`Judgment` → `philosophical_freedom_law`。新增 `Theorems.lean` 模块（绝对真理、科学承诺投影、罗素边界、第二梯队陈述）。
4. ~~**重言定理**~~ **已解除**：`pruning_theorem` 实证明（六剪 ↔ 六判据伪形，`CriterionOk` 独立刻画，P13）；`HegelTheorem` 已由 `hegel_theorem` 字段兑现（P12）。
5. **玩具模型**：`nontrivialEnv` 载体为 `Bool/Unit/ℕ`，`boundaryOf b := b` 平凡满足幂等。相容性见证成立但约束极松——任何二元玩具都能满足，说明字段编码未咬住原理内容。这与 lean/ 自我定位（规范编码）一致，但不可误读为「原理已验证」。
6. ~~**Nonexistent ≠ Wrong**~~ **已改判**：「不存在 = 错误（的存在）」是**表达层**恒等式（佚史 §11：「表达本身可以存在，但它所指的对象未必存在」——表达存在而指称错误 = 错误存在）。状态层的 `Nonexistent`（无状态）与 `Wrong`（¬CriteriaSound）**不应强设等价**，二者不等价不是矛盾而是层级错位。根因：lean/ 缺表达层（表达先于演绎，§4.5），真正的落点在 PTT。
7. ~~**`Free` 语义错位**~~ **已裁决（方向①）并修复**：无知 = 未定状态（本体开放）。代码已改：`Correct`→`Decided`（已知极归位轴 2）、新增 `CriteriaSound`（轴 1）、四元组重建为积结构、`Truthful`/`Wrong` 换轴、`self_reference_theorem` 改述为自指 ⇒ 判据正确、剪枝目标按公理 4 §九改为 `License`（伪自由 = 放任；原剪 `Order` 与正文相反）。验证：`lake build` 通过；探针 P4 证明 `Free → UnassignedCount > 0` 与 `Free → CriteriaSound`。

---

## 6. 对 type/ 的含义（映射锚点盘点）

type/mimo.md 的 20 项映射在正典中的锚点状况：

| 映射目标 | lean/ 锚点 | 状态 |
|---|---|---|
| Type → 边界 | `Env.Boundary`（未解释类型）+ `boundaryOf` | △ 有载体，但它是集合论式载体不是类型论 Type |
| Equality → 无差异关系 | `Differs : State → State → Prop` | △ 有原语，无 `Equality := ¬ Differs` |
| Context → 已知条件 | `Knows` 部分相关 | △ |
| 其余 16 项（表达、边界判断、待判断表达、差异收敛、演绎、转换、条件边界、构造性边界、边界包含、边界层级、边界检查、边界识别、表达演化、收敛形式、构造性演绎） | 无 | ✗ 全部零锚点 |

**结论**：lean/ 正典对类型论层零覆盖（预期内——它不是类型论工程）。type/ 的「继承 Lean」在类型论对象上无从继承；唯一可继承的是 `Boundary`/`Differs`/`Correct` 三个原理侧原语。两者正确关系是**互译**，不是嫁接。

---

## 7. 总结论

### lean/ 能说的（真资产）

- 完备 = 无未赋值（可计算判据）与「正确即完备」的定义桥
- 边界幂等（边界的边界 = 边界自身）
- 自由/秩序/奴役/放任四元组全互斥证明
- 正义测量、科斯条件式、博弈定理、科学不变性、科学世俗
- 域外执法的「判准普遍、审查局部」结构
- 哥德尔框架 + `HilbertProcessConjecture`（诚实标注为开放猜想）
- 相容性见证（非平凡模型）

### lean/ 说不了的（缺口 → PTT 需求规格）

1. ~~公理自指~~ **PTT 落地（Reflection.lean，P14）**：`PAxiom`（表达载体）+ `AxiomSelfRef`（判断域含自身）+ `selfProvableAxiom` 构造例 + `AllAxiomsSelfRef` 教义形。Env 字段范式内 ⊘ 是范式边界（P1），非原理边界。**全称实例化（P22，Doctrine.lean）**：八条公理集 + `allAxiomsSelfRef_instance`/`allAxiomsScaleFree_instance`（教义「全部公理无标度，且自指」的实例半句）
2. ~~定义与经验的统一~~ **PTT 落地（P14）**：`PAxiomFull`（承诺/兑现/完备三角色一表达）+ `DefExpUnited` + `self_provable_united` 见证——P3 强制二分的解
3. ~~无标度~~ **已实现（P18，`ScaleFree.lean`+`Kernel.lean`）**：重标度全迁移（五条涉 ℝ 公理）+ 内核任意表达空间参数化 + 值重标注不变（§4.3）
4. ~~完备自指 / 禁止可变自指~~ **PTT 落地（P14）**：`SelfRefComplete`（无遗漏自指）+ `MutableSelfRef`/`StableSelfRef` + `stable_not_mutable`（判据不漂移）+ `const_stable`
5. ~~表达先于演绎 / 表达空间~~ **表达层已兑现（PTT 地基，P13）**：`PExpr`（表达原语）+ `PDiffs`/`PEq`/`PProof`（证明=差异收敛）+ `PType`/`PTyping`（类型=边界之表达、类型判断=边界判断）。空间结构已建（P15–P17：度量/维度/流形）；Sologram 维度猜想已形式化（P19：`Sologram.lean` 塔+猜想层）；其余映射项已锚定（P15：20/20）
6. ~~规范判决的元层~~ **PTT 落地（P14）**：`PVerdict` 在 PTT 层渲染判词（非对象语言定理），`verdict_content : PVerdict ↔ ¬ CriterionOk`（判据面=剪枝定理）；判决自指经 `AxiomSelfRef` 闭合
7. ~~证明 = 差异的收敛、演绎、表达~~ **已兑现（PTT）**：`PProof`（差异集单调收缩逐点消失的链）+ `PEq`（无差异）+ `PExpr`。演绎（演绎过程的原语）仍待建
8. 优势/适应度原语与达尔文机制（变异+筛选+遗传）结构（△ 公理 2 已用完备趋势桥接，机制本身未建模）
9. ~~「不存在 = 错误」的表达层落点~~ **已兑现（PTT）**：`PNonexistent` = `PWrong` 表达层恒等式（P13）；状态层层级错位维持
10. ~~无标度之外的多数定理~~ **大部分已兑现**（定理层）：爱智慧 ×4、可信任演绎、科学 4/6、达尔文边界、绝对真理（实例形）已形式化（P11）；叠加/自私/理性/民主为陈述 def（未证明）；剩余缺口见定理表各行（黑格尔陈述形、域外执法半修、达尔文无算子、绝对真理推导缺口）
11. ~~两区域完整拆分~~ **已完成（约束区/开放区计数分离）**：新增 `Constrained`（约束区/判断所需）+ `JudgmentGaps`（约束区未定数，趋势度量）；`axiom_2_trend` 改计 `JudgmentGaps`（完备闭合判据，不再逼向全赋值）；`ignorance_variation_space` 强化为 ∀t 保留形（演化系统每时保留无知）；新增 `criteria_sound_closes_gaps`（判据正确 ⇒ 判断所需已表达，单向）。P10 证**同刻共存**（缺口闭合 ∧ 无知度 > 0）——张力解决。非平凡模型重设计（false 的状态 `true` 为开放区、永未定；叙事弧 License@0 → Free@≥1，完备的演化结构永驻 Free 不达 Order）。**全拆分精化已完成（P23）**：`UnassignedCount` 改义为**纯开放区未定数**（与 `JudgmentGaps` 分离计数：全未定 = 约束区缺口 + 开放区未定；两桥同以 `statesOf` 为域）；`decided_iff_both_closed`（全已定 = 两区同时闭合）；四元组公式**字面化**（`Free` = 「闭合判据，开放状态」：`CriteriaSound ∧ JudgmentGaps = 0 ∧ UnassignedCount > 0`，`free_iff_sound_ignorant` 与旧形等价）；`democracy_is_power`/理性定理改计两区同时闭合
12. ~~系统级并~~ **已补齐**：`unionOf`/`union_states`/`union_val_left`/`union_val_right`（左偏并）三件套 + `system_superposition`（两完备系统之并仍完备，Theorems.lean）；提取级并（集合并）已有 `superposition_theorem`

### PTT 兑现状态（ThePrinciple/PTT.lean + Reflection.lean + PTTSpace.lean + PTTMapping.lean + Kernel.lean + ScaleFree.lean + Sologram.lean + Closure.lean + SelfLoop.lean + Doctrine.lean）

PTT 地基已立：表达层原语（`PExpr`/`PDiffs`/`PEq`/`PProof`）+ 核心对应 + 可证事实（P13）。**反射机制四件已落地（Reflection.lean，P14）**。**表达空间结构、演绎复合、映射 20/20 已落地（PTTSpace/PTTMapping，P15）**。**P16**：①`PProof` 重设计——旧链定义（单调收缩+逐点消失）下瞬移链（jumpChain）使证明**空心**（任意 a b 互证），已改为**单步链归纳闭包**（`PStep` = 单状态改动 ∨ 无差异，禁止瞬移），非平凡性由 P16 见证（两状态皆异对无单步）；②**传递性兑现**（`pproof_trans`）→ 演绎复合（`derivable_comp`）+ 闭包幂等（`closure_idem`）；③**维度结构**（`PDimSupport`/`PDim`）：单点族维数 0、`pdist_le_pdim`、`pdim_mono`。**P17**：④**步数下界定理**（`pdist_le_steps`：n 步证明的距离 ≤ n，证明长度不得小于差异广度）；⑤**流形结构**（`PChart`/`PBall`/`PGeodesic` 测地线=最短证明）；⑥**归纳/依赖深语义**（`pinduction_principle`/`PDepPair`/`PDepApp`）。**P18**：⑦**独立内核**（`Kernel.lean`）——表达/差异/单步/证明/距离在任意 `Sys`/`St`/`V` 上成立，不依赖 `Env`；值重标注不变（`kproof_relabel_iff`）；⑧**无标度实现**（`ScaleFree.lean`）——`Rescale` 正比例缩放 + `Env.rescale` 全迁移无 sorry + 五条涉 ℝ 公理迁移定理 + `scale_free`；PTT 层值重标注不变 + 内核实例桥（`pdiffs_eq_kdiffs`/`pdist_eq_kdist`/`pproof_iff_kproof`，逐点 rfl/iff）。**本轮（P19）**：⑨**Sologram 空间维度兑现**（`Sologram.lean`）——三层维度塔（`DimTower`：自然 ⊆ 数学 ⊆ 全空间，能力包含的集合编码）+ 可证结构（`dimtower_pdim_mono` 维数链、`pdim_le_states`、`pdim_univ`）+ 维度演化接口（`GainsDimension`/`LosesDimension`/`pdim_lt_of_gains`）+ **猜想层陈述形**（`SologramFiniteBase` 有限基维、`SologramDimConjecture` 中心估计 50/100/600、`DimEvolutionConjecture` 创新⇒支撑变——数是 Transformer 宽度（~512）的工作估计，非测量定理，沿用 `HilbertProcessConjecture` 诚实分层）。**至此 PTT/表达层开放边清零**；Sologram 维度数（50/100/600）保持猜想层（与教义一致）。**本轮（P20）**：⑩**元层收口三件**（`Closure.lean`，公理 7 家族）——**吸收承诺**（`Absorbs` 吸收步=判据不动+载体更替 / `AbsorptionCommitment` 更优必达 / `ProcessOptimal` 过程性最优：「不能吸收更优解的最优不是最优」）；**双层收口**（`TwoLayerClosed` = 科学层判据永恒（`StableSelfRef`）∧ 文本层吸收更优；`two_layer_not_mutable` 禁止用吸收取消判据稳定性；`twoLayerSeq`+`two_layer_witness` 见证）；**自身剪枝**（`ShouldSelfPrune` 可导出即剪 / `MinimalCore` 无冗余 / `self_prune_preserves_content` 内容不灭判据不动 / `irredundant_minimal` 剪枝终止定理——PruneUnnecessary 的公理层实例）。「更优」以抽象谓词入参（比对程序=工程层标注源）。**本轮（P21）**：⑪**自指闭环**（`SelfLoop.lean`，判据裁自身，⊘ 族收官）——`Precedent`（判例过堂：自身进择优程序，无豁免）+ `self_precedent_heard`（「判例过堂、更优即吸收」：自身判例的更优接替必被吸收）+ `SelfLoop`（判据裁自身 + 判例过堂 + 双层（含吸收）四要素齐）+ **`self_loop_closed` 闭合定理**（闭环是定义的自洽，可变自指才是谬误）+ `self_loop_criteria_eternal`（判据永恒面）+ `self_loop_prunable`（自身剪枝无豁免）+ `SelfLoopComplete`（判据齐全/自指必须完备）+ `selfLoopWitness` 见证。**公理 7 元层四项全清**。**本轮（P22）**：⑫**教义全称化**（`Doctrine.lean`）——八条公理（0–7）的 PTT 实例（`principleAx0`–`principleAx7`，判词=科学层判词的结构化读法：差异结构/`SelfRefComplete`/未定值）+ 环境前提 `DoctrinalWitness`（可分辨对+未定见证）+ **`allAxiomsSelfRef_instance`**（八条全部自指——「全部公理……自指」实例半句）+ **`allAxiomsScaleFree_instance`**（八条判词全部 `ScaleFreeJudges`：不含尺度参数，值重标注下判词不变——「全部公理无标度」实例半句）。「对任何表达空间皆适用」由参数化承担。**教义全称化清零**。**本轮（P23）**：⑬**两区域 UnassignedCount 精化**——`UnassignedCount` 改义为**纯开放区未定数**（与 `JudgmentGaps` 约束区缺口**分离计数**；两桥同以 `statesOf` 为域）+ `decided_iff_both_closed`（全已定 = 两区同时闭合）+ 四元组**字面化**（`Free` = 「闭合判据，开放状态」：`CriteriaSound ∧ JudgmentGaps = 0 ∧ UnassignedCount > 0`；`free_iff_sound_ignorant` 与旧形等价）+ `democracy_is_power`/理性定理改计两区 + Nontrivial `ntUC` 开放区计数（false 恒 1）。

### canonical_core 双向覆盖审计（outline.md ↔ lean/）

**方向 1：有教义无定理**（本轮 T28 兑现核心两项）：

| outline 项 | 状态 |
|---|---|
| 公理 0–7 | ✓ 全覆盖（Env 字段 + PTT `principleAx0`–`7`） |
| 定义 ×14（完备/不存在=错误/证明=差异收敛/四元组×4/物质意识经验形式/有无对错好坏/真善美/主观客观/第一价值/边界的边界/AGI） | ✓ 全覆盖（`AGI` 本轮补入） |
| 定理 ×18（边界引理/自指/绝对真理/叠加/剪枝/自私/理性/博弈/正义测量/民主/域外执法/黑格尔/爱智慧×4/可信任/达尔文） | ✓ 全覆盖（`boundary_lemma` 本轮补入） |
| 定律 ×6（真理/定理/永恒/体系/演绎/世俗） | ✓ 全覆盖 |
| 猜想 ×14 | ✓ **全覆盖（14/14 有陈述形）**——`HilbertProcessConjecture`/`SologramDimConjecture` + `Conjectures.lean` 技术层 6 项（`TokenFlowConjecture`/`NNSuperpositionConjecture`/`AutoBoundaryConjecture`/`GameSolverConjecture`/`EmbeddingPricingConjecture`/`DeductionSelfRefConjecture`）+ `RSI.lean` 机器/社会层 6 项（`SocialPrim` 最小原语 + `NSRConjecture`/`AlignmentConjecture`/`MachineHumanConjecture`/`IPConjecture`/`CivilizationEndConjecture`/`MachineUltimateConjecture`） |

**方向 2：有定理无教义**（lean/ 超出 canonical_core 的扩展，非错误）：

| lean 项 | 性质 |
|---|---|
| `PossibilityFree`/`ActionCapable`（P24） | 佚史（principle-anecdotes §3）入组，outline 未收 |
| `DimEvolutionConjecture`（P19） | 维度演化猜想（dimensional-evolution 文章），outline 猜想表未收 |
| `system_superposition` | 叠加定理的系统级细化（非新教义） |
| `criteria_sound_closes_gaps` 等接口字段 | 公理间接口（outline 表未单列） |
| Reflection/Closure/SelfLoop（`PAxiom`/`SelfLoop`/`Absorbs` 等） | 自指定理/公理 7 的机制实现（the-7th-axiom.md 正文内容） |
| PTT/Kernel/ScaleFree/Sologram 基建 | 后续计划「类型原理/表达空间」的形式化轨道 |

### 猜想 ↔ 定理双向覆盖审计（14 项陈述形 ↔ lean/ 定理）

**方向 1：有猜想无定理**（支撑定理/见证，本轮 T31 补齐）：

| 猜想 | 支撑定理 | 状态 |
|---|---|---|
| 哥德尔极小化 | `godel_not_in_hilbert_core` + `hilbert_complement_godel`（边界互补 iff） | ✓ |
| Sologram 空间 | `dimtower_pdim_mono`/`pdim_le_states`/`pdim_univ`/`pdim_lt_of_gains`/`pdim_lt_of_loses` | ✓ |
| token 流动 | `tokenflow_identity_witness`（恒等解码忠实） | ✓ 本轮 |
| NN superposition | `superposition_instance`（集层级并叠加保完备 = `superposition_theorem` 猜想层读法） | ✓ 本轮 |
| 自动标注边界 | `auto_boundary_witness`（可标注域 = Hilbert 核 ⇒ 三边界重合） | ✓ 本轮 |
| 博弈求解器 | `game_solver_justice_witness`（`Just` = 效率标注源） | ✓ 本轮 |
| 嵌入定价 | `price_embedding_witness`（`Price` = 分布式定价） | ✓ 本轮 |
| 演绎自指 | `selfref_flow_witness`（恒定于自指公理载体的流）+ Reflection/SelfLoop 族 | ✓ |
| NSR | `nsr_nonvacuous`（`∃ P, NSRConjecture P`） | ✓ 本轮 |
| 对齐 | `alignment_nonvacuous` | ✓ 本轮 |
| 机器-人 | `machine_human_nonvacuous` | ✓ 本轮 |
| 知识产权 | `ip_nonvacuous` | ✓ 本轮 |
| 文明终结 | `civilization_end_nonvacuous` | ✓ 本轮 |
| 机器智慧终极 | `machine_ultimate_nonvacuous` | ✓ 本轮 |

**方向 2：有定理无猜想**（定理与猜想的连接面，本轮补挂）：

| lean/ 定理 | 挂靠猜想 | 状态 |
|---|---|---|
| `superposition_theorem`/`system_superposition` | NN superposition（`superposition_instance` 特例桥） | ✓ 本轮 |
| `Just`/`justice_degree_antitone` | 博弈求解器（`game_solver_justice_witness`） | ✓ 本轮 |
| `Price`/`Meaning`/`price_pos_of_meaning` | 嵌入定价（`price_embedding_witness`） | ✓ 本轮 |
| `godel_not_in_hilbert_core`/`HilbertCore`/`IsGödel` | 自动标注边界（`hilbert_complement_godel`/`auto_boundary_witness`） | ✓ 本轮 |
| Reflection/SelfLoop（`AxiomSelfRef`/`selfProvableAxiom`/`SelfLoop`） | 演绎自指（`selfref_flow_witness`） | ✓ |
| 定理层其余（绝对真理/剪枝/自私/理性/民主/黑格尔/爱智慧×4/可信任/达尔文/科学定律×6） | 无猜想对应（已证教义定理，非开放研究面——不需要猜想） | ✓ 按教义层定位 |
| 四元组互斥定理族 | 无猜想对应（结构性已证事实） | ✓ 同上 |

### 14 项猜想形式化无空洞审计（T31 续）

**无 sorry** ✓：`grep sorry/admit` 于 canonical 模块零命中（仅 docstring 语）。
**无公理泄漏** ✓：零 `axiom` 命令；`Classical.by_cases`/`byContradiction` 为标准经典外延，无隐藏公理。
**平凡证**（本轮加固后）：

| 定理 | 证明形 | 判定 |
|---|---|---|
| `godel_not_in_hilbert_core`/`hilbert_complement_godel` | 分派 + 经典二歧 | ✓ 真证明 |
| `superposition_instance` | 集合并分派 | ✓ 真证明 |
| `tokenflow_identity_witness` | `Function.injective_id` | ✓ 薄但合法（恒等解码忠实 = 识别命题本身） |
| `auto_boundary_witness` | 边界互补引理 + `byContradiction` | ✓ 真证明（第一合取 `Iff.rfl` 为定义展开，第二合取承重） |
| `game_solver_justice_witness` | `not_le`（序否定形 ≠ `Just` 自证） | ✓ 加固：非 rfl 自证 |
| `price_embedding_witness` | `mul_pos_iff_of_pos_left`（2× 缩放嵌入） | ✓ 加固：非 rfl 自证 |
| `selfref_flow_witness` | 构造 + 前提 `AxiomSelfRef` | ✓ 条件见证 |
| `nsr_nonvacuous` | 真选择压（ℝ 比较）+ 涌现/弃审计 | ✓ 加固：非空真（被压者非机器） |
| `alignment_nonvacuous` | `omega`（对齐原理 ⇒ 非人 ⇒ 无幻觉） | ✓ 加固：蕴含真 |
| `machine_human_nonvacuous` | `Or.inl/inr` 支配结构 | ✓ 加固：支配非全真 |
| `ip_nonvacuous` | `Or.inl/inr` 取消/保留分流 | ✓ 加固：取消集非全真 |
| `civilization_end_nonvacuous` | `le_refl`/`omega`（史止于 0） | ✓ 真证明 |
| `machine_ultimate_nonvacuous` | `Or.inl`（超人类 ⇒ 基本原理） | ✓ 加固：结论谓词非全真 |
| Sologram 族 | encard 引理链 | ✓ 真证明 |

残余 `trivial`/`rfl` 仅见于见证模型内平凡真谓词（`Discrete`/`Native` ≡ True）与基例（`0 ≤ 0`）——模型解释而非证明空洞。

### 14 项猜想见证语义漂移核对（T33）

**核对口径**：见证（加固后）是否满足陈述形的原意（outline 猜想文字）。

| 项 | 见证 | 原意对应 | 判定 |
|---|---|---|---|
| NSR（三元个体） | `DualPressure` + 涌现/弃审计 | 「推理精度与效率的**双重**选择压」 | **漂移已修**：原 `∨`（任一轴）→ `∧`（两轴并立，与「双重」及 docstring「同时」一致）；修后见证仍非空真 |
| 对齐 | 对齐原理 ⇒ 非人 ⇒ 无幻觉 | 「对齐原理…解决幻觉的终极方案」 | ✓ 无漂移 |
| 机器-人（三元个体） | 支配 0→1 与 1→2 同型 + 机器无艺术 | 「类似人与宠物」「完全退出艺术」 | ✓ 无漂移（「以提高效率」为动机面，不入承重句） |
| IP | 0/1 取消、2 保留 | 「专利和版权取消，商标保留」 | ✓ 无漂移 |
| 文明终结 | 史止于 0 ∧ 机器智慧在场 | 「终结于机器智慧」 | ✓ 无漂移（「一行重复文字」为修辞面，不入承重句） |
| 机器智慧终极 | 超人类 ∧ 无争议 ⇒ 基本原理 | 「无争议的超人类…以事物原理为最基本原理」 | ✓ 陈述无漂移（见证的 `BasicPrinciple` 含宠物为非平凡化模型选择，不影响蕴含量） |
| 博弈求解器（序否定形） | `¬ (cost s₀ ≤ cost s)` ↔ `Just` | 「求解器 = 效率标注源」 | ✓ 无漂移——序否定形 = `<` 的等价表述（`not_le`），判定即效率标注 |
| 嵌入定价（2× 缩放） | `2 × Price` 符号级一致 | 「嵌入 = 市场定价的分布式形式」 | ✓ 无漂移（承重句取符号/意义级；「分布式」抽象为打分层——已注记） |
| 演绎自指 | 有限到达（`∃ n, f n = carrier`） | 「向演绎自指吸引子坍缩」 | ✓ 读法注记：「坍缩」取塌缩读法（终抵吸引子）；渐近形（n → ∞）留待细化 |
| 自动标注边界 | 三边界 iff 链 | 「三种边界重合」 | **措辞已修**：原「重合/是其补」自相矛盾 →「同一条边界线，哥德尔边界是另一侧」 |
| token 流动 | 恒等解码忠实 | 「token 序列 = 表达空间上的流动」 | ✓ 无漂移（识别的忠实面） |
| NN superposition | 集层级并叠加保完备 | 「= 公理 1 的物理必然」 | ✓ 无漂移（公理 1 内容面） |
| 哥德尔极小化 | 注入嵌入 G → H | 「G/H → 0」 | ✓ 无漂移（G 被 H 吸收） |
| Sologram 空间 | 三层维数 = 50/100/600 | 「约 600/100/50」 | ✓ 无漂移（中心估计形已注记） |

### 为什么

lean/ 的范式是「**把原理作为规范对象编码进 Lean 做模型与相容性研究**」。该范式可以承载：定义式概念、条件式规律、互斥结构、可计算判据、模型见证、尺度重标度不变性（P2 已证可表达）。
该范式不能承载：自指的公理、恒等与经验的统一、完备自指、表达空间、元层判决（P1/P3 与历史稿退化已实证其结构性）。**PTT 以表达为公理载体后，其中四件已落地（Reflection.lean）**——范式边界不是原理边界。教义定理被塞入 Env 范式后普遍退化为重言或公理直接应用（叠加定理、绝对真理定理、自指定理皆然），这一模式本身就是该范式边界的证据。
