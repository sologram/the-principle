import ThePrinciple

/-!
Probe P20 — 元层收口三件自检（公理 7 家族）

1. 吸收承诺：`Absorbs` 不动判据 + `AbsorptionCommitment` 序列必达更优 +
   `ProcessOptimal`（静态不可改进 + 吸收开放）。
2. 双层收口：`TwoLayerClosed`（科学层判据永恒 + 文本层吸收更优）+
   `two_layer_not_mutable`（禁止可变自指的吸收面）+ `two_layer_witness` 见证。
3. 自身剪枝：`ShouldSelfPrune`/`MinimalCore` + 内容不灭（`self_prune_preserves_content`）
   + 剪枝终止（`irredundant_minimal`）。
-/

variable (E : Env)

/-! ## 1. 吸收承诺 -/

/-- 吸收步不动判据（层归属的定义面）。 -/
example (Better : PExpr E → PExpr E → Prop) (a a' : PAxiom E)
    (h : Absorbs E Better a a') : a'.judges = a.judges :=
  absorbs_preserves_judges E h

/-- 双层见证序列的吸收承诺：更优必达。 -/
example (j : PExpr E → Prop) (a0 a1 : PExpr E) :
    AbsorptionCommitment E (pairBetter E a0 a1) (twoLayerSeq E j a0 a1) :=
  twoLayerSeq_absorbs E

/-! ## 2. 双层收口 -/

/-- 收口见证：恒定判据 + 单步吸收。 -/
example (j : PExpr E → Prop) (a0 a1 : PExpr E) (h0 : j a0) (h1 : j a1) :
    TwoLayerClosed E (pairBetter E a0 a1) (twoLayerSeq E j a0 a1) ∧
    ¬ MutableSelfRef E (twoLayerSeq E j a0 a1) ∧
    (twoLayerSeq E j a0 a1 2).judges = (twoLayerSeq E j a0 a1 0).judges := by
  have hc : TwoLayerClosed E (pairBetter E a0 a1) (twoLayerSeq E j a0 a1) :=
    two_layer_witness E h0 h1
  exact ⟨hc, two_layer_not_mutable E hc, two_layer_criteria_eternal E hc 2⟩

/-- 过程性最优陈述形（判据域内不可改进 + 吸收开放）。 -/
example (Better : PExpr E → PExpr E → Prop) (a : PAxiom E) : Prop :=
  ProcessOptimal E Better a

/-! ## 3. 自身剪枝 -/

/-- 内容不灭：被剪者仍可自剩余集导出（判据内容移为定理）。 -/
example (a : PAxiom E) (P : Set (PAxiom E)) (h : ShouldSelfPrune E a P) :
    DerivableFrom E a (P \ {a}) :=
  self_prune_preserves_content E h

/-- 剪枝终止：剪尽冗余后最小。 -/
example (P : Set (PAxiom E)) : MinimalCore E (Irredundant E P) :=
  irredundant_minimal E P

/-- 冗余公理的具体见证：b 可自 {a} 导出则 b 应自 {a,b} 剪除。 -/
def cA : PExpr nontrivialEnv where
  sys := false
  shape := fun _ => Valuation.unassigned

def cB : PExpr nontrivialEnv where
  sys := false
  shape := fun _ => Valuation.unassigned

def jTrue : PExpr nontrivialEnv → Prop := fun _ => True

def axA : PAxiom nontrivialEnv where
  carrier := cA
  judges := jTrue

def axB : PAxiom nontrivialEnv where
  carrier := cB
  judges := jTrue

example : DerivableFrom nontrivialEnv axB {axA, axB} := by
  refine ⟨cB, ?_, PProof.refl _⟩
  exact ⟨axB, by simp, rfl⟩

example (h : DerivableFrom nontrivialEnv axB ({axA, axB} \ {axB})) :
    ShouldSelfPrune nontrivialEnv axB {axA, axB} := by
  refine ⟨by simp, ?_⟩
  exact h

/-- 最小核心：单元素集无冗余（无其余可导出）。 -/
example (a : PAxiom nontrivialEnv) : MinimalCore nontrivialEnv ({a} : Set (PAxiom nontrivialEnv)) := by
  intro x hx h
  have hmem : x = a := by
    simp at hx
    exact hx
  rw [hmem] at h
  obtain ⟨y, hy, _⟩ := h
  simp at hy
