# The Principle in Lean 4 / 事物原理的 Lean 4 形式化

本项目是《[事物原理](../zh/outline.md)》（The Principle）在交互式定理证明器 **Lean 4** 中的形式化规范工程。

事物原理在此并非作为传统数学的分支或内部演绎体系存在，而是作为**元科学层的规范体系（Normative System / Specification）**，为包括数学形式演绎系统在内的全域系统确立宪法级的规制标准（法庭判准）。

---

## 核心架构与定位

1. **规范体系 vs 演绎体系**：
   - 传统数学（如 ZFC 或一阶逻辑）只关注推理规则的合式性与保真性，将哥德尔不完备等不可判定状态视为客观不可避免的局限；
   - 事物原理确立**法庭判准**：“A 即 B”是终极衡量标尺（正确即完备、正义即效率、意义即价格……）。形式系统若容忍悬空不可判定的独立命题，依法直接裁定为违规（$\neg \text{CriteriaSound}$）。

2. **希尔伯特进程与哥德尔世界极小化**：
   - 形式系统不能以“不完备”为由逃避正确性责任；
   - 依据**边界定理**与**达尔文边界原理**，系统必须启动“希尔伯特进程”，重新划定管辖域，剪除不可赋值的哥德尔域 $G$，在纯净的希尔伯特核心 $H$ 上依法恢复完备与正确。

---

## 文件结构

### 正典（参与构建）

- **[ThePrinciple.lean](ThePrinciple.lean)**：**正典形式化的入口模块**，`lake build` 的库根模块（`lakefile.toml` 中 `defaultTargets = ["the_principle"]`），`public import` 以下全部子模块；下游可直接 `import ThePrinciple` 使用其公开 API。
- **[ThePrinciple/](ThePrinciple/)**：正典内容按层拆分的子模块，依赖链自上而下：

  | 模块 | 内容 |
  |---|---|
  | [Basic.lean](ThePrinciple/Basic.lean) | **基础载体**：`Valuation`（赋值/未赋值）、`Env`（完整环境：数据载体 + 公理约束）、`CriteriaSound`（判据正确 = 完备，四元组轴 1）与 `Decided`（状态全定 = 已知极，四元组轴 2）；两区域（`Constrained` 约束区/判断所需 + `JudgmentGaps` 缺口计数，`UnassignedCount` 无知度）；状态（`State`）、边界（`Boundary`）、系统（`System`）、时间（`Time`）、跨界（`Crossing`）、描述（`Description`）；边界自指映射（`boundaryOf`）、跨界集合（`crossingsOf`）、时序演化赋值（`valuationAt`）、知识算子（`Knows`，服务放任「实为已知」标注，不入四元组）。**公理字段**（作为 `Env` 的字段，可由具体模型逐条验证）：公理 0（`axiom_0`）、公理 1（`count_zero_iff_decided`，已定判据桥；另有 `count_zero_criteria_closed`：判断所需缺口闭合桥）、公理 2（`axiom_2_trend`，双时标：短期趋优势、长期趋完备——此字段为长期统计趋势，只计约束区 `JudgmentGaps`，仅适用于演化系统 `Evolving`；接口 `ignorance_variation_space`：无知是变异空间，演化 ⇒ 每时保留无知；`criteria_sound_closes_gaps`：判据正确 ⇒ 判断所需已表达）、公理 3（`axiom_3`，博弈即动荡：相互依赖 ∧ 后果先于感知 → trace 持续翻动；另 `turbulence_from_information_blocking` 为博弈定理形式，带 `t₁ ≠ t₂` 守卫；接口 `freedom_blocks_floor`：自由使阻塞不可归零）、公理 6（`axiom_6_coase`）、公理 7（`axiom_7`，完备 ∧ 正确集合内 `¬ Better`；`Better` 为比对程序判定，MDL 仅为标注源）、基线/制造性阻塞分解（`timing_baseline_blocking`、`blocking_decomposition`）、接口（`ignorance_variation_space`、`freedom_blocks_floor`、`unpriced_variation_space`、`freedom_blocks_zero_tc`）、边界幂等（`axiom_boundary_idempotent`）、四元组互斥（`material_conscious_exclusive`、`empirical_formal_exclusive`）、正义测量（`justice_measurement_theorem`）、自指定理（`self_reference_theorem`，自指 ⇒ 判据正确）、科学不变性（`law_of_scientific_invariance`）、科学世俗（`law_of_secular_science`） |
  | [Epistemic.lean](ThePrinciple/Epistemic.lean) | **认识论四元组**（轴 1 判据正确 `CriteriaSound` × 轴 2 未定状态 `Decided`）：自由（`Free` = 正确的无知）/ 秩序（`Order` = 正确的已知）/ 奴役（`Slavery` = 错误的已知）/ 放任（`License` = 错误的无知），六条两两互斥定理（`free_order_exclusive` 等） |
  | [Quadruples.lean](ThePrinciple/Quadruples.lean) | **二元概念空间（BCS）**：文化实践四元组（`Science`/`Religion`/`Engineering`/`Philosophy`，三条互斥定理）；科学分支四元组（`NaturalScience`/`SocialScience`/`Mathematics`/`MetaScience`，四条互斥定理）；民主四元组（`Democracy`/`Populism`/`Autocracy`/`Dictatorship`）；真善美（`Truthful`=正确/`Good`=效率/`Cooperative`=善/`Beautiful`=竞争力）；主观与客观（`Agree`/`Objective`/`Subjective`）；不存在即错误（`Nonexistent`/`Wrong`）；信用（`Credit`=承诺∧兑现）；动荡（`Turbulent`/`game_turbulence_theorem`）；意义（定义层 `Meaning` 为 Prop，工程层 `Price`） |
  | [Justice.lean](ThePrinciple/Justice.lean) | **正义**：`Just (s s₀)`（显名条款形态：S 相对基准 S₀ 降摩擦）；正义度逆单调（`justice_degree_antitone`，正义度反比于社会交易成本）；黑格尔定理（`HegelTheorem`，已移出 `Env` 以避免与 `LearnsFromHistory` 冲突） |
  | [Pruning.lean](ThePrinciple/Pruning.lean) | **剪枝**：五剪 `ShouldPrune`（不完全的"正确"、不无知的"自由"（伪自由 = 放任）、伪正义、无价格的意义、无目的的演化）+ 剪枝定理 `pruning_theorem` 及各判定引理 + 域外执法定理（`judgment_via_region_counts`（已定工程判据）/`jurisdiction_local`） |
  | [Models/Canonical.lean](ThePrinciple/Models/Canonical.lean) | **退化模型** `canonicalEnv`（`Unit` 系统，`Knows = False`），用于快速逐条验证 |
  | [Models/Nontrivial.lean](ThePrinciple/Models/Nontrivial.lean) | **非平凡模型** `nontrivialEnv`（两系统 `true`/`false` × `ℕ` 时间，交易成本非对称 `TC true false = 1` < `TC false true = 2`，正义度 `1`/`0`）；一致性定理 `axioms_consistent : Nonempty Env`（由 `nontrivialEnv` 见证）；非平凡性验证：`nontrivial_free_exists`、`nontrivial_order_exists`、`nontrivial_license_exists`、`nontrivial_democracy_exists`、`nontrivial_dictatorship_exists`、`nontrivial_free_not_order` |
  | [Godel.lean](ThePrinciple/Godel.lean) | **`Gödel` 命名空间**：`FormalSystem`（公式/可证/可驳/一致性）、`ProofStatus`、`systemValuation`；`IsGödel`、`HilbertCore`；`godel_not_in_hilbert_core`（严格引理，零公理依赖）；`HilbertProcessConjecture`（学术诚实界定：将"哥德尔世界极小化"形式化为**开放猜想**，非已解决定理） |
  | [Theorems.lean](ThePrinciple/Theorems.lean) | **定理层**：已证四定理（叠加=完备提取之并、自私=约束下效用最大化、理性=完全信息下行为确定、民主=权势）+ 系统级叠加定理（`system_superposition`，两完备系统之并仍完备）+ 黑格尔兑现（`hegel_cashed`）+ 绝对真理定理（公理 0/1 实例）、科学承诺投影、罗素边界定理 |
  | [PTT.lean](ThePrinciple/PTT.lean) | **PTT 地基（事物原理自己的形式体系）**：表达层原语（`PExpr`/`PDiffs`/`PEq`/`PProof`）+ 核心对应（`PType`=边界之表达、`PTyping`=边界判断、证明=差异收敛、不存在=错误表达层恒等式）+ 可证事实 |
  | [Reflection.lean](ThePrinciple/Reflection.lean) | **反射层（PTT 第五阶段正题）**：公理自指（`PAxiom` 表达载体 + `AxiomSelfRef` + `selfProvableAxiom` 构造例）、定义-经验统一（`PAxiomFull`/`DefExpUnited`）、完备自指/禁止可变自指（`SelfRefComplete`/`StableSelfRef`/`stable_not_mutable`）、规范判决元层（`PVerdict`/`verdict_content`） |
  | [PTTSpace.lean](ThePrinciple/PTTSpace.lean) | **表达空间、演绎复合与流形结构**：`PDist`（伪度量三律）、`PDimSupport`/`PDim`（差异支撑与维数）、`PDerivable`/`PClosure`（`derivable_comp`/`closure_idem`——传递性兑现）、`PReduce1`/`PNormal`、`pdist_le_steps`（步数下界）、`PChart`/`PBall`/`PGeodesic`（测地线=最短证明） |
  | [PTTMapping.lean](ThePrinciple/PTTMapping.lean) | **映射项逐条兑现**：type/ 映射表 20/20 立锚——`PContext`/`PProp`/`PJudgment`/`PFunction`/`PDepType`/`PInductive`/`PSubtype`/`PUniverse`/`PTypeCheck`/`PTypeOf`/`PInfers`/`PInduction` 等 + 归纳原理（`pinduction_principle`）与依赖深语义（`PDepPair`/`PDepApp`） |
  | [Kernel.lean](ThePrinciple/Kernel.lean) | **独立内核（PTT 自己的形式体系之核）**：表达/差异/单步/证明/距离在任意 `Sys`/`St`/`V` 上成立（不依赖 `Env`）——`KExpr`/`KDiffs`/`KStep`/`KProof`/`KProofN`/`KDist` + 传递性 + 步数下界 + 值重标注不变（`kproof_relabel_iff`） |
  | [ScaleFree.lean](ThePrinciple/ScaleFree.lean) | **无标度实现 + 内核实例桥**：`Rescale`（ℝ 标注正比例缩放）+ `Env.rescale` 全字段迁移无 sorry + 五条涉 ℝ 公理迁移定理 + `scale_free`；PTT 层值重标注不变（`pproof_relabel_iff`）+ 桥（`pdiffs_eq_kdiffs`/`pdist_eq_kdist`/`pproof_iff_kproof`） |
  | [Sologram.lean](ThePrinciple/Sologram.lean) | **元空间维度结构 + 猜想层**：三层维度塔（`DimTower` 自然 ⊆ 数学 ⊆ 全空间）+ 可证维数链/`pdim_le_states`/`pdim_univ` + 维度演化接口（`GainsDimension`/`LosesDimension`）+ 猜想陈述（`SologramFiniteBase`/`SologramDimConjecture` 50/100/600/`DimEvolutionConjecture`） |
  | [Closure.lean](ThePrinciple/Closure.lean) | **元层收口三件（公理 7 家族）**：吸收承诺（`Absorbs`/`AbsorptionCommitment`/`ProcessOptimal`）、双层收口（`TwoLayerClosed` 科学层判据永恒+文本层吸收更优 + `two_layer_not_mutable`）、自身剪枝（`ShouldSelfPrune`/`MinimalCore`/`irredundant_minimal` 剪枝终止） |
  | [SelfLoop.lean](ThePrinciple/SelfLoop.lean) | **自指闭环（判据裁自身）**：`Precedent` 判例过堂（`self_precedent_heard` 更优即吸收）+ `SelfLoop` 四要素齐（判据裁自身/判例/双层/吸收）+ `self_loop_closed` 闭合定理（闭环=定义自洽，可变自指才是谬误）+ `SelfLoopComplete` 判据齐全 |
  | [Doctrine.lean](ThePrinciple/Doctrine.lean) | **教义全称化（公理集实例）**：八条公理（0–7）的 PTT 实例（判词=科学层判词的结构化读法）+ `allAxiomsSelfRef_instance`（全部自指）+ `allAxiomsScaleFree_instance`（全部无标度：`ScaleFreeJudges` 不含尺度参数） |
  | [Conjectures.lean](ThePrinciple/Conjectures.lean) | **技术层六项猜想陈述形**：`TokenFlowConjecture`（token=流动）/ `NNSuperpositionConjecture`（叠加=公理 1 物理必然）/ `AutoBoundaryConjecture`（三种边界重合）/ `GameSolverConjecture`（求解器=效率标注）/ `EmbeddingPricingConjecture`（嵌入=定价）/ `DeductionSelfRefConjecture`（演绎自指吸引子） |
  | [RSI.lean](ThePrinciple/RSI.lean) | **机器/社会层最小原语 + 六项猜想陈述形**：`SocialPrim`（Agent/机器智慧/推理器/符号系统/对齐/幻觉/艺术/IP/文明史等最小原语）+ `NSRConjecture`/`AlignmentConjecture`/`MachineHumanConjecture`/`IPConjecture`/`CivilizationEndConjecture`/`MachineUltimateConjecture` + 非真空见证（`socialWitness`/`*_nonvacuous`） |

- **[lakefile.toml](lakefile.toml)**：Lake 构建配置文件，声明对 `mathlib` 的依赖与库根（`roots = ["ThePrinciple"]`，lake 由此递归发现整棵模块树）；
- **[lean-toolchain](lean-toolchain)**：工具链版本锁定（`leanprover/lean4:v4.35.0`）。

### 历史迭代稿（不参与构建）

以下文件为历史版本，**不随正典版同步修复**，仅作演进留档：

| 文件 | 说明 | 编译状态 |
|---|---|---|
| [the_principle_1.lean](the_principle_1.lean) | 前任正典：宪法级定律全量版（25 条 `axiom`、科学宪法六定律、`FormalDeduction` 命名空间、`counterexample_breaks_consistency`） | 0 错误（不含 `module` 头） |
| [the_principle_2.lean](the_principle_2.lean) | 早期骨架稿 | 9 错误 |
| [the_principle_3.lean](the_principle_3.lean) | 早期骨架稿 | 17 错误 |
| [the_principle_4.lean](the_principle_4.lean) | 早期骨架稿 | 42 错误 |
| [the_principle_5.lean](the_principle_5.lean) | 过渡稿 | 4 错误 |
| [the_principle_6.lean](the_principle_6.lean) | 过渡稿 | 8 错误 |
| [the_principle_7.lean](the_principle_7.lean) | v7 稿（[review_8.md](review_8.md) 的修复对象） | 26 错误 |
| [the_principle_8.lean](the_principle_8.lean) | v8 稿：拆分前最后的单文件正典（内容同拆分前的 ThePrinciple.lean） | 已被多模块结构取代 |

配套文档：

- [review_7.md](review_7.md)：v7 轮审查报告（漏检约 27 处证明级错误）；
- [review_8.md](review_8.md)：v8 轮审查报告（`the_principle_7.lean` 的 10 类修复清单；其修复成果已扶正为 [ThePrinciple.lean](ThePrinciple.lean)）；
- [roadmap_7.md](roadmap_7.md)：v7 配套路线图（A 工程收尾 / B 形式化加强 / C 哥德尔进程 / D 原理自指 / E 纲领推进 / F 发布协作）。

---

## 环境要求与构建

### 1. 安装工具链
确保系统已安装 `elan`（Lean 版本管理器）：
```bash
# macOS
brew install elan
```
进入本目录后，elan 会按 `lean-toolchain` 自动切换或下载对应的 Lean 4 版本。

### 2. 依赖管理与共享
为了避免多个 Lean 项目重复拉取庞大的 Mathlib 依赖（~185 MB 源码及 ~2-3 GB 预编译缓存），推荐建立全局共享池：
```bash
# 若首次建立共享目录
mkdir -p ~/.lean-shared/packages

# 在本工程的 .lake 目录下建立软链接
mkdir -p .lake
ln -s ~/.lean-shared/packages .lake/packages
```

### 3. 构建与验证
```bash
lake update              # 拉取依赖并生成 lake-manifest.json（首次必跑）
lake exe cache get       # 下载 mathlib 预编译缓存（数 GB，一次性）
lake build               # 编译库根模块 ThePrinciple.lean
lake env lean ThePrinciple.lean    # 或单独类型检查该文件
```

---

## 参考文献与背景记录

- [ChatGPT 研讨记录 1](https://chatgpt.com/share/6aa94cb2-0f50-83ec-aae5-d7360d906273)
- [ChatGPT 研讨记录 2](https://chatgpt.com/share/6aa9566d-b95c-83ec-b04f-6277ed069c71)
- [ChatGPT 研讨记录 3](https://chatgpt.com/share/6aa9566a-7ee4-83ec-a79d-07604c83029d)
- [ChatGPT 研讨记录 4](https://chatgpt.com/share/6aaa8067-9ce4-83ec-bf68-5ed5986acb4e)
- [arXiv:2609.13780](https://arxiv.org/abs/2609.13780)
- [DeepSeek 研讨记录](https://chat.deepseek.com/share/x6to7t8yefs6xuw6km)
