import ThePrinciple

/-!
Probe P9 — 公理 7 修正后语义自检

1. 两步不可倒置：`axiom_7` 给出「先判正确（完备）、再比最优（正确集合内无更优）」
   两个合取项，比较项只量化**完备**描述。
2. MDL 只是工程层标注：旧形状（`DescriptionLength` 极小）被单独定义为
   `MdlAnnotation`——`axiom_7` 不再断言它，定义层判定与标注源分离
   （注 2/3：最优是范畴，不是 O 值的极值）。
-/

/-- Step 1: judge correct first (completeness). -/
theorem axiom7_step1 (E : Env) (s : E.System) :
    E.DescribesCompletely (E.Principle s) s :=
  (E.axiom_7 s).1

/-- Step 2: then compare — no better within the correct set. -/
theorem axiom7_step2 (E : Env) (s : E.System)
    (d : E.Description) (hd : E.DescribesCompletely d s) :
    ¬ E.Better d (E.Principle s) :=
  (E.axiom_7 s).2 d hd

/-- The MDL shape is only the engineering-layer annotation (注 2/3),
    deliberately kept as a separate predicate — not what axiom 7 asserts. -/
def MdlAnnotation (E : Env) (s : E.System) : Prop :=
  ∀ d : E.Description, E.DescribesCompletely d s →
    E.DescriptionLength (E.Principle s) ≤ E.DescriptionLength d

/-- Both models satisfy the definition-layer form (their `Better` is empty). -/
example : nontrivialEnv.DescribesCompletely (nontrivialEnv.Principle true) true ∧
    ∀ d, nontrivialEnv.DescribesCompletely d true →
      ¬ nontrivialEnv.Better d (nontrivialEnv.Principle true) :=
  nontrivialEnv.axiom_7 true
