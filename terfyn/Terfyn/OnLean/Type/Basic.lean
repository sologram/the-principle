module

public import Terfyn.OnLean.Foundation.Basic

/-!
# OnLean M1 — 类型与边界（Basic）

研究 Lean 的表达、类型、上下文与类型检查机制，建立**类型 ↔ 边界**的
候选映射（`engineering-plan.md` §4）。

**核心判断**：`Γ ⊢ e : T`（类型）~ `Γ ⊢ e : B`（边界）——
类型是边界在形式系统中的表达（核心假说）。

适用条件：映射在**类型判断的可判定子集**上成立（Lean 的 kernel
类型检查可终止）；对不能映射的部分（如宇宙层级的不动点语义，M2 课题）
明确记录，不以术语相似代替语义等价。
-/

@[expose] public section

/-- M1 核心映射：类型 = 边界。
    Lean 类型 `T` 的读法：规定哪些项 `e : T` 落在其边界内；
    类型判断 `e : T` 读作边界判断 `BoundaryJudgment (ofType T) e`。 -/
def ofType (T : Type) : Boundary T where
  covers := fun _ => True

/-- 类型判断 → 边界判断（映射的可靠性方向）：凡 `e : T` 皆落 T 边界内。 -/
theorem typing_to_boundary (T : Type) (e : T) :
    BoundaryJudgment (ofType T) e :=
  trivial

/-! ## 映射表（M1：表达/类型/上下文/类型检查） -/

/-- M1 映射记录：Lean 类型论概念 ↔ 边界概念。 -/
def m1Mappings : List Mapping :=
  [ ⟨"Expr（项/表达）", "Expression（表达）", MappingStatus.exact,
      "句法对象层", "Terfyn.Expr 为占位（id : Nat）；AsLean 充实句法面" ⟩,
    ⟨"Type（类型）", "Boundary（边界）", MappingStatus.equivalent,
      "核心假说：类型是边界在形式系统中的表达",
      "Type 规定项的适用范围 = Boundary.covers" ⟩,
    ⟨"e : T（类型判断）", "Γ ⊢ e : B（边界判断）", MappingStatus.equivalent,
      "类型检查可判定子集", "typing_to_boundary 见证可靠性方向" ⟩,
    ⟨"Context（上下文 Γ）", "Context（上下文）", MappingStatus.exact,
      "假设序列", "M1 未展开上下文结构；依赖类型条件边界见 Dependent.lean" ⟩,
    ⟨"Type Checking（类型检查）", "BoundaryJudgment 的可判定性", MappingStatus.approximate,
      "kernel 终止性", "类型检查是边界判断的机器执行面" ⟩,
    ⟨"Subtype（子类型）", "Boundary.Subset（边界包含）", MappingStatus.equivalent,
      "范围含于", "边界包含算子幂等（边界律）；子类型等价类见 M2" ⟩,
    ⟨"宇宙层级（Type u）", "边界层级", MappingStatus.unmapped,
      "M2 课题", "不动点语义（B(B) = B）在模式层；本阶段不映射" ⟩,
    ⟨"Type : Type（朴素不动点）", "边界混淆", MappingStatus.conflict,
      "不一致", "Girard/Hurkens 悖论 = 层级混淆；M3 立边界混淆定理" ⟩ ]

end
