module

public import ThePrinciple.Reflection
public import ThePrinciple.PTTSpace

/-!
# 映射项逐条兑现（type/ 映射表 → PTT 锚点）

type/mimo.md §5.1 映射表的逐条落地。20 项中 5 项已在 PTT.lean 立锚
（Expression/Term、Type、Typing、Proof、Equality），余 15 项在此兑现：

| 类型论 | 原理术语 | 锚点 | 原状态 → 现状 |
|---|---|---|---|
| Context | 已知条件 | `PContext` | APPROXIMATE → 锚点立 |
| Proposition | 待判断表达 | `PProp` | APPROXIMATE → 锚点立 |
| Judgment | 判断 | `PJudgment` | APPROXIMATE → 锚点立 |
| Inference | 演绎 | `PDerivable`（PTTSpace） | APPROXIMATE → 锚点立 |
| Function | 转换 | `PFunction` | APPROXIMATE → 锚点立 |
| Dependent Type | 条件边界 | `PDepType` | APPROXIMATE → 锚点立 |
| Inductive Type | 构造性边界 | `PInductive` | APPROXIMATE → 锚点立 |
| Subtype | 边界包含 | `PSubtype` | APPROXIMATE → 锚点立 |
| Universe | 边界层级 | `PUniverse` | APPROXIMATE → 锚点立 |
| Type Checking | 边界检查 | `PTypeCheck` | APPROXIMATE → 锚点立 |
| Type Inference | 边界识别 | `PTypeOf`/`PInfers` | APPROXIMATE → 锚点立 |
| Reduction | 表达演化 | `PReduce1`/`PReduce`（PTTSpace） | APPROXIMATE → 锚点立 |
| Normal Form | 收敛形式 | `PNormal`（PTTSpace） | APPROXIMATE → 锚点立 |
| Induction | 构造性演绎 | `PInduction` | APPROXIMATE → 锚点立 |

锚点立 ≠ 等价证明（§5.3 仍禁术语相似即等价）；各项的深内容
（如依赖类型的边界族语义、归纳类型的构造子语义）属后续展开。
-/

@[expose] public section
variable (E : Env)

/-- Term（→ 表达）：与 Expression 同载（映射表二者同归「表达」）。 -/
abbrev PTerm := PExpr E

/-- Context（→ 已知条件）：判断所依据的已知表达集。 -/
def PContext : Type := Set (PExpr E)

/-- Proposition（→ 待判断表达）：呈请判断的表达。 -/
abbrev PProp := PExpr E

/-- Judgment（→ 判断）：公理对表达下判（判断关系的应用）。 -/
def PJudgment (j : PAxiom E) (a : PExpr E) : Prop := j.judges a

/-- Function（→ 转换）：表达之间的转换。 -/
def PFunction : Type := PExpr E → PExpr E

/-- Dependent Type（→ 条件边界）：随表达而变的边界（边界族）。 -/
def PDepType : Type := PExpr E → PType E

/-- Inductive Type（→ 构造性边界）：由构造子表达建立的边界。 -/
structure PInductive where
  ctors : Set (PExpr E)
  typ : PType E

/-- Subtype（→ 边界包含）：子类型的载体状态集含于父类型。 -/
def PSubtype (τ₁ τ₂ : PType E) : Prop :=
  E.statesOf τ₁.carrier ⊆ E.statesOf τ₂.carrier

/-- Universe（→ 边界层级）：层级索引的边界族。 -/
structure PUniverse where
  levels : ℕ → PType E

/-- Type Checking（→ 边界检查）：判断表达是否落进类型载体。 -/
def PTypeCheck (τ : PType E) (a : PExpr E) : Prop := PTyping E τ a

/-- Type Inference（→ 边界识别）：自表达识别其边界——
    表达的类型即其载体系统的边界。 -/
def PTypeOf (a : PExpr E) : PType E where
  b := E.hasBoundary a.sys
  carrier := a.sys
  bound := rfl

def PInfers (a : PExpr E) (τ : PType E) : Prop := PTypeOf E a = τ

/-- Induction（→ 构造性演绎）：自前提构造性建立结论（演绎的构造性读法；
    构造子案例的归纳内容随 `PInductive` 展开）。 -/
def PInduction (P : Set (PExpr E)) (b : PExpr E) : Prop := PDerivable E P b

/-! ## 归纳类型的深语义：构造子闭包与归纳原理 -/

/-- 构造子闭包：自构造子可演绎出的表达——归纳类型的外延
    （「构造性边界」的成员资格 = 由构造子经单步链可达）。 -/
def PCtorClosure (i : PInductive E) (a : PExpr E) : Prop :=
  PDerivable E i.ctors a

theorem pctor_closure_mem (i : PInductive E) (c : PExpr E) (h : c ∈ i.ctors) :
    PCtorClosure E i c :=
  derivable_of_mem E i.ctors c h

/-- **归纳原理**（构造性演绎的深语义）：构造子皆满足性质 Q、Q 对单步封闭
    ⇒ 闭包内一切表达皆满足 Q——归纳类型的外延恰由构造子与单步生成。
    证明经 `PProofN`（构造子参数显式）的步链归纳。 -/
theorem pinduction_principle (i : PInductive E) (Q : PExpr E → Prop)
    (hctors : ∀ c, c ∈ i.ctors → Q c)
    (hstep : ∀ x y, Q x → PStep E x y → Q y) :
    ∀ a : PExpr E, PCtorClosure E i a → Q a := by
  intro a ha
  obtain ⟨c, hc, hproof⟩ := ha
  obtain ⟨n, hn⟩ := pproof_to_pproofN E c a hproof
  have hwalk : ∀ x y k, PProofN E x y k → Q x → Q y := by
    intro x y k hk
    induction hk with
    | refl d => intro h; exact h
    | tail p q r m s _ ih => intro hx; exact ih (hstep p q hx s)
  exact hwalk c a n hn (hctors c hc)

/-! ## 依赖类型的深语义：条件边界族与依赖判断 -/

/-- 依赖判断：纤维表达落在依赖边界（边界族）于基表达处的成员。 -/
def PDepJudgment (F : PDepType E) (a b : PExpr E) : Prop := PTyping E (F a) b

/-- 依赖对（Σ 型元素）：基表达 + 其纤维中的表达（条件边界的元素形）。 -/
structure PDepPair (F : PDepType E) where
  base : PExpr E
  fiber : PExpr E
  typed : PDepJudgment E F base fiber

theorem pdeppair_typed (F : PDepType E) (p : PDepPair E F) :
    PDepJudgment E F p.base p.fiber :=
  p.typed

/-- 依赖应用（Π 型元素的取值）：给定基表达，取纤维类型中的表达。 -/
def PDepApp (F : PDepType E) (f : ∀ a : PExpr E, PExpr E)
    (a : PExpr E) (h : PDepJudgment E F a (f a)) : PDepPair E F where
  base := a
  fiber := f a
  typed := h

/-! ## 可证事实 -/

/-- 边界识别的自反：自表达识别出的类型恰判它自己（`bound := rfl`）。 -/
theorem ptypeof_typing (a : PExpr E) : PTyping E (PTypeOf E a) a := rfl

/-- 子类型即边界包含的自反（包含关系自反）。 -/
theorem psubtype_refl (τ : PType E) : PSubtype E τ τ :=
  Set.Subset.refl _

end
