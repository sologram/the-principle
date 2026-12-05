import ThePrinciple

/-!
Probe P16 — PProof 传递性 + 演绎复合 + 维度结构自检

1. 传递性：`pproof_trans`（演绎复合的基石——旧链定义下瞬移可证、传递不可证）。
2. 演绎复合：`derivable_comp`（前提集可演绎 a、a 又证 b ⇒ 前提集证 b）；
   `closure_idem`（闭包幂等）。
3. 维度结构：`pdim_singleton`/`pdist_le_pdim`/`pdim_mono`。
4. 非平凡性：跨两状态的「瞬移」不是单步（禁止瞬移）——旧定义下瞬移链
   使 PProof 空心，新定义排除之。
-/

variable (E : Env)

/-- 传递性：a 证 b、b 证 c ⇒ a 证 c。 -/
example (a b c : PExpr E) (hab : PProof E a b) (hbc : PProof E b c) :
    PProof E a c :=
  pproof_trans E hab hbc

/-- 演绎复合 + 闭包幂等。 -/
example (P : Set (PExpr E)) (a b : PExpr E) (ha : PDerivable E P a)
    (hab : PProof E a b) :
    PDerivable E P b ∧ PClosure E (PClosure E P) = PClosure E P :=
  ⟨derivable_comp E ha hab, closure_idem E P⟩

/-- 维度结构三律：单点族维数 0、距离受族维数支配、维数单调。 -/
example (a b : PExpr E) (S T : Set (PExpr E)) (h : S ⊆ T) :
    PDim E {a} = 0 ∧ PDist E a b ≤ PDim E {a, b} ∧ PDim E S ≤ PDim E T :=
  ⟨pdim_singleton E a, pdist_le_pdim E a b, pdim_mono E h⟩

/-- 非平凡性：两状态皆异的表达对之间**不存在单步**（瞬移被禁止）。 -/
def twoStateExpr (u v : Valuation Unit) : PExpr nontrivialEnv where
  sys := false
  shape σ := if σ = true then u else v

def p16a : PExpr nontrivialEnv :=
  twoStateExpr (Valuation.assigned ()) Valuation.unassigned

def p16b : PExpr nontrivialEnv :=
  twoStateExpr Valuation.unassigned (Valuation.assigned ())

example : ¬ PStep nontrivialEnv p16a p16b := by
  intro h
  rcases h with hstep | heq
  · obtain ⟨σ, hne, hrest⟩ := hstep
    by_cases ht : σ = true
    · subst ht
      have := hrest false (by simp)
      simp [p16a, p16b, twoStateExpr] at this
    · have hσfalse : σ = false := by
        cases σ with
        | false => rfl
        | true => simp at ht
      subst hσfalse
      have := hrest true (by simp)
      simp [p16a, p16b, twoStateExpr] at this
  · have hne : p16a.shape true ≠ p16b.shape true := by
      simp [p16a, p16b, twoStateExpr]
    have hmem : true ∈ PDiffs nontrivialEnv p16a p16b := hne
    rw [heq] at hmem
    simp at hmem

/-- 单步即一步证明仍然成立（新定义兼容）。 -/
example (a b : PExpr nontrivialEnv) (h : PReduce1 nontrivialEnv a b) :
    PProof nontrivialEnv a b :=
  preduce1_pproof nontrivialEnv a b h
