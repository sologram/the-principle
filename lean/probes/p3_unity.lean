import ThePrinciple

/-!
Probe P3 — 定义与经验的统一（公理既是定义又是规律）

问题：纲要立场「公理不区分定义与经验规律」可表达吗？
测试：若 `Correct` 由定义给出，则「正确即完备」的公理等式是 `rfl`
（作为规律无内容）；若正确性谓词是未解释字段，则该等式只是假定
（作为定义无约束）。二者不可兼得。
-/

/-- Route A — the "axiom" as a definitional equation: provable by rfl,
    carrying no empirical content beyond the definition. -/
theorem axiom1_as_definition (E : Env) (s : E.System) (t : E.Time) :
    (Correct E s t) =
      (∀ σ ∈ E.statesOf s, E.valuationAt s t σ ≠ Valuation.unassigned) :=
  rfl

/-- Route B — correctness as an uninterpreted field: the identity becomes a
    pure assumption. The word `Correct'` has no fixed meaning until a model
    is chosen; meaning-constitutive force is lost. -/
structure Env' where
  Correct' : (E : Env) → E.System → E.Time → Prop
  axiom_1_identity : ∀ (E : Env) (s : E.System) (t : E.Time),
    Correct' E s t =
      (∀ σ ∈ E.statesOf s, E.valuationAt s t σ ≠ Valuation.unassigned)

/-- Marker for the disjunction: the two routes cannot be fused —
    any candidate meaning-both must equal `Correct` (Route A, trivial)
    or be model-relative (Route B). -/
def unity_of_definition_and_experience : Prop :=
  ∀ (E' : Env') (E : Env) (s : E.System) (t : E.Time),
    E'.Correct' E s t = Correct E s t
