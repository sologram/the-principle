import ThePrinciple

/-!
Probe P12 — 四定理证明 + 黑格尔兑现自检

验证：叠加/自私/理性/民主四定理从公理字段**导出**（非断言），
黑格尔定理由 `hegel_theorem` 字段兑现为可证命题。
-/

/-- 叠加定理：完备知识提取之并保持完备（决定集之并仍全部决定）。 -/
example (s : nontrivialEnv.System) (t : nontrivialEnv.Time)
    (A B : Set nontrivialEnv.State)
    (hA : ∀ σ ∈ A, nontrivialEnv.valuationAt s t σ ≠ Valuation.unassigned)
    (hB : ∀ σ ∈ B, nontrivialEnv.valuationAt s t σ ≠ Valuation.unassigned) :
    ∀ σ ∈ A ∪ B, nontrivialEnv.valuationAt s t σ ≠ Valuation.unassigned :=
  superposition_theorem nontrivialEnv s t A B hA hB

/-- 自私定理：约束下效用最大化（科斯方向，由 axiom_6_coase 导出）。 -/
example (s : nontrivialEnv.System)
    (h1 : nontrivialEnv.PropertyRightsClear s)
    (h2 : nontrivialEnv.TransactionCost s s = 0) :
    nontrivialEnv.ParetoEfficient s :=
  selfishness_theorem nontrivialEnv s h1 h2

/-- 理性定理：完全信息下行为确定（两区域同时闭合 = 全已定）。 -/
example (s : nontrivialEnv.System) (t : nontrivialEnv.Time)
    (h : nontrivialEnv.JudgmentGaps s t = 0 ∧ nontrivialEnv.UnassignedCount s t = 0) :
    Decided nontrivialEnv s t :=
  rationality_theorem nontrivialEnv s t h

/-- 民主定理：民主就是权势（由 democracy_is_power 字段导出）。 -/
example (t : nontrivialEnv.Time) :
    (nontrivialEnv.IsCollective true ∧ Order nontrivialEnv true t) →
      nontrivialEnv.HasPower true :=
  democracy_power_theorem nontrivialEnv true t

/-- 黑格尔定理兑现：陈述形 HegelTheorem 由字段证明。 -/
example : HegelTheorem nontrivialEnv := hegel_cashed nontrivialEnv

/-- 反向失败见证（权势未必民主）：false 有权势但非民主。 -/
example :
    nontrivialEnv.HasPower false ∧
      ¬ (nontrivialEnv.IsCollective false ∧ Order nontrivialEnv false 0) :=
  ⟨trivial, fun h => (by simp [ntCollective] : ¬ nontrivialEnv.IsCollective false) h.1⟩

/-- 四定理合体（理性人原理：自私 + 理性）。 -/
example (s : nontrivialEnv.System) (t : nontrivialEnv.Time)
    (h1 : nontrivialEnv.PropertyRightsClear s)
    (h2 : nontrivialEnv.TransactionCost s s = 0)
    (h3 : nontrivialEnv.JudgmentGaps s t = 0 ∧ nontrivialEnv.UnassignedCount s t = 0) :
    nontrivialEnv.ParetoEfficient s ∧ Decided nontrivialEnv s t :=
  ⟨selfishness_theorem nontrivialEnv s h1 h2, rationality_theorem nontrivialEnv s t h3⟩
