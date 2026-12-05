module

public import Terfyn.OnLean.Type.Basic

/-!
# OnLean M1 — 类型类与结构约束（边界约束）

研究类型类和结构约束（`engineering-plan.md` §4.1/4.2）：
类型类的读法——**边界上的约束**（结构约束限定边界内表达的形态）。

核心判断：类型类是**边界约束**——在边界之上附加结构要求。
-/

@[expose] public section

/-- 边界约束：边界上的附加结构要求（类型类的读法）。 -/
structure BoundaryConstraint (E : Type) where
  /-- 所属边界 -/
  base : Boundary E
  /-- 约束：边界内表达须满足的附加性质 -/
  require : E → Prop
  /-- 约束仅及边界内 -/
  only_within : ∀ e : E, require e → base.covers e

/-- 约束判断：表达满足边界约束（类型类实例的读法）。 -/
def ConstraintJudgment {E : Type} (C : BoundaryConstraint E) (e : E) : Prop :=
  C.base.covers e ∧ C.require e

/-- 结构约束：边界约束的形态面（字段结构的要求）。 -/
structure StructConstraint (E : Type) extends BoundaryConstraint E where
  /-- 形态要求（结构子类型的读法） -/
  shape : E → Prop
  shape_scoped : ∀ e : E, shape e → require e

/-! ## 映射记录 -/

/-- M1 类型类映射。 -/
def classMappings : List Mapping :=
  [ ⟨"Typeclass（类型类）", "BoundaryConstraint（边界约束）", MappingStatus.equivalent,
      "边界上的附加要求", "约束仅及边界内（scoped）" ⟩,
    ⟨"Instance（实例）", "ConstraintJudgment 的见证", MappingStatus.equivalent,
      "表达满足约束", "" ⟩,
    ⟨"Structure（结构体）", "StructConstraint（形态约束）", MappingStatus.approximate,
      "字段形态要求", "结构子类型 = 边界包含 + 形态约束" ⟩,
    ⟨"Type class resolution（类型类推断）", "约束求解", MappingStatus.approximate,
      "机器求解面", "M1 不展开求解机制" ⟩ ]

end
