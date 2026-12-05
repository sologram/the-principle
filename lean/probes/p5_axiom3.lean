import ThePrinciple

/-!
Probe P5 — 公理 3 修正后语义自检

1. 旧编码（无 `t₁ ≠ t₂` 守卫）在条件成立时不可满足：直接导出 `trace t ≠ trace t`。
2. 新 `axiom_3` 在 `nontrivialEnv` 中非真空见证：`true` 是博弈（相互依赖 + 后果先于感知），
   且其边界 trace 逐时翻动（`traceOf t = t`）。
-/

/-- The unguarded shape is self-contradictory whenever the conditions hold. -/
theorem old_shape_unsatisfiable (E : Env) (s : E.System) (t : E.Time)
    (_hib : E.InformationBlocked s t) (_hmg : E.MinorityGame s)
    (h : ∀ t₁ t₂ : E.Time,
      E.traceOf (E.hasBoundary s) t₁ ≠ E.traceOf (E.hasBoundary s) t₂) : False :=
  absurd rfl (h t t)

/-- Non-vacuous witness: `true` really is a game. -/
theorem true_is_a_game :
    nontrivialEnv.Interdependent true ∧
      nontrivialEnv.ConsequencesPrecedePerception true :=
  ⟨by simp [ntInterdependent], by simp [ntConsequencesPrecedePerception]⟩

/-- Non-vacuous witness: axiom 3 delivers real churn on `true`. -/
theorem churn_witness : ∀ t₁ t₂ : ℕ, t₁ ≠ t₂ →
    nontrivialEnv.traceOf (nontrivialEnv.hasBoundary true) t₁ ≠
      nontrivialEnv.traceOf (nontrivialEnv.hasBoundary true) t₂ :=
  nontrivialEnv.axiom_3 true true_is_a_game
