module

public import Terfyn.OnLean.Type.Basic

/-!
# OnLean M1 — 依赖类型（条件边界）

研究依赖类型中的**条件边界**（`engineering-plan.md` §4.1/4.2）：
依赖类型 `Π (x : A), B x` 的读法——边界随条件变化的边界族。

核心判断：依赖类型是**条件边界**——项的适用范围依赖于其他项的取值。
-/

@[expose] public section

/-- 依赖类型 = 条件边界族：`x : A` 处的边界 `B x : Boundary E`。 -/
def DepBoundary (A E : Type) : Type := A → Boundary E

/-- 依赖判断：`Γ ⊢ e : B x`——表达 e 满足条件边界族在 x 处的边界。 -/
def DepJudgment {A E : Type} (B : DepBoundary A E) (x : A) (e : E) : Prop :=
  BoundaryJudgment (B x) e

/-- 依赖对（Σ 型的边界读法）：基表达 + 其条件边界中的表达。 -/
structure DepPair {A E : Type} (B : DepBoundary A E) where
  base : A
  fiber : E
  typed : DepJudgment B base fiber

/-! ## 映射记录 -/

/-- M1 依赖类型映射。 -/
def depMappings : List Mapping :=
  [ ⟨"Π (x : A), B x（依赖函数类型）", "条件边界族", MappingStatus.equivalent,
      "边界随条件变化", "函数体的适用范围依赖入参" ⟩,
    ⟨"Σ (x : A), B x（依赖对类型）", "DepPair（基表达 + 条件边界中的表达）",
      MappingStatus.equivalent, "基 + 纤维", "DepPair 结构见证" ⟩,
    ⟨"x : A ⊢ B x : Type", "x 处的条件边界", MappingStatus.approximate,
      "上下文扩展", "边界族在上下文上的切片" ⟩,
    ⟨"等式类型（a = b）", "无差异关系", MappingStatus.equivalent,
      "原理层：等即无差异（公理 0）", "PTT.PEq ↔ Lean Eq 的读法在 Mapping.lean 记录" ⟩ ]

end
