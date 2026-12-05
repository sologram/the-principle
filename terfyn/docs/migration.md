# 迁移审查：旧 Lean 项目 → Terfyn

第一阶段第 6 条（`engineering-plan.md` §17）：审查旧 Lean 项目，
迁移语义可靠的定义与证明。

**审查范围**：`sologram/the-principle` 仓库内的 Lean 项目（`lean/`）。

## 1. 审查结论

`lean/ThePrinciple/`（canonical）中与 Terfyn 概念直接对应且语义可靠的
定义如下。历史稿（`lean/the_principle_1..8.lean`）已冻结，不迁移。

| 旧定义（lean/） | Terfyn 对应 | 可靠性 | 迁移方式 |
| --- | --- | --- | --- |
| `PExpr`（表达：sys + shape） | `Foundation.Expr`（表达） | EXACT（概念层） | 原理层定义照搬语义；`Expr` 为占位（id），AsLean 充实句法面 |
| `PType`（边界之表达：b + carrier + bound） | `Boundary`（边界） | EQUIVALENT | `PType` 是「边界 + 载体 + 绑定证明」；Terfyn 的 `Boundary.covers` 取其适用范围面 |
| `PTyping`（边界判断：a.sys = τ.carrier） | `BoundaryJudgment` | EQUIVALENT | 判断形式一致（`Γ ⊢ e : B`） |
| `PDiffs`/`PEq`（差异/无差异） | （公理 0 语义） | EXACT | 等即无差异；AsLean 句法层立典范等价时用 |
| `PProof`（证明=差异收敛，单步链） | （M4 终止性/收敛） | APPROXIMATE | 证明收敛语义与终止性检查的关系在 M4 展开 |
| `PType.carrier` + `bound`（载体绑定） | `Boundary.covers` + 判断 | EQUIVALENT | 绑定证明 `hasBoundary carrier = b` 的对应在 M1 映射表 |

## 2. 不迁移的部分

| 旧定义 | 不迁移原因 |
| --- | --- |
| `Env`/`Valuation`（教义规范编码） | Terfyn 不编码教义公理（第零公理为元层前提）；Env 是母项目规范层 |
| `Free`/`Order`/`Slavery`/`License`（认识论四元组） | 教义概念，非形式系统概念 |
| `Prune*`/`ShouldPrune`（剪枝层） | 教义定理层 |
| `Kernel.lean`（独立内核候选） | **候选而非迁移**——B0 参考内核的基础（`engineering-plan.md` Part III）；届时以 Terfyn 自身定义重建，不直接搬 |
| `theorem` 族（叠加/自私/理性等） | 教义定理，依赖 `Env` 字段；Terfyn 研究形式系统结构，不搬教义定理 |

## 3. 迁移原则

1. **语义可靠优先**：只迁概念语义明确、无空洞（无 sorry）的定义。
2. **去 Env 化**：旧定义多参数化于 `Env`（教义规范载体）；Terfyn 的
   Foundation 独立于教义，迁移时剥离 Env 参数、保留概念核。
3. **不搬证明搬结构**：旧定义的**结构**（表达/边界/判断的三元关系）迁移；
   依赖 `Env` 字段的证明不迁移（在 Terfyn 中重建）。
4. **映射而非复制**：以映射表记录对应关系（`OnLean/Foundation/Mapping`），
   不以复制代替语义对齐（纪律 3）。
