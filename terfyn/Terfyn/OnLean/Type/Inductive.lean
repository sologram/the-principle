module

public import Terfyn.OnLean.Type.Basic

/-!
# OnLean M1 — 归纳类型（构造性边界）

研究归纳类型的**构造性边界**读法（`engineering-plan.md` §4.1/4.2）：
归纳类型的外延由构造子生成——边界的适用范围由构造子封闭。

核心判断：归纳类型是**构造性边界**——边界由构造子生成并封闭。
（简化形：边界 = 构造子集；生成闭包的归纳原理随 AsLean 充实。）
-/

@[expose] public section

/-- 构造性边界：边界 = 构造子集（归纳类型外延的简化读法）。 -/
structure CtorBoundary (E : Type) where
  /-- 构造子（生成边界的基础表达） -/
  ctors : Set E

/-- 适用范围：构造子集。 -/
def CtorBoundary.covers {E : Type} (B : CtorBoundary E) (e : E) : Prop :=
  e ∈ B.ctors

/-- 归纳判断：表达由构造子生成——落在构造性边界内。 -/
def InductiveJudgment {E : Type} (B : CtorBoundary E) (e : E) : Prop :=
  B.covers e

/-- 归纳原理（构造性演绎的深语义；简化形）：构造子满足性质 Q
    ⇒ 边界内满足 Q。生成规则闭包的归纳原理（真归纳）随 AsLean 充实。 -/
theorem induction_principle {E : Type} (B : CtorBoundary E)
    (Q : E → Prop) (hq : ∀ c, c ∈ B.ctors → Q c) :
    ∀ e, B.covers e → Q e :=
  hq

/-- 构造子被边界覆盖（归纳外延的生成面）。 -/
theorem ctor_covered {E : Type} (B : CtorBoundary E) (c : E)
    (h : c ∈ B.ctors) : B.covers c :=
  h

/-! ## 映射记录 -/

/-- M1 归纳类型映射。 -/
def indMappings : List Mapping :=
  [ ⟨"Inductive（归纳类型）", "CtorBoundary（构造性边界）", MappingStatus.equivalent,
      "外延由构造子封闭", "induction_principle/ctor_covered 见证" ⟩,
    ⟨"构造子（constructor）", "边界生成元", MappingStatus.exact,
      "生成边界的基础表达", "" ⟩,
    ⟨"归纳原理（induction）", "构造性演绎", MappingStatus.equivalent,
      "构造子 ⇒ 全称", "简化形；闭包版随 AsLean" ⟩,
    ⟨"递归定义（recursion）", "边界作用的迭代", MappingStatus.approximate,
      "结构递归 = 边界内的良基展开", "终止性见 M4" ⟩ ]

end
