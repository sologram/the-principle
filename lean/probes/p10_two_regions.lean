import ThePrinciple

/-!
Probe P10 — 两区域拆分（公理 2/4 张力）自检

核心验证：**同一时刻**判断所需缺口闭合（完备）且无知度 > 0（自由保留）——
旧单一计数下二者不可兼得（`axiom_2_trend` 逼向全赋值），拆分后（趋势只计
约束区 `JudgmentGaps`、自由看 `UnassignedCount`）同刻共存。
-/

/-- The tension resolution: at the SAME time, the judgment gaps are closed
    and ignorance is retained (完备的结构保留足够的自由). -/
theorem tension_resolved :
    nontrivialEnv.JudgmentGaps false 1 = 0 ∧
      nontrivialEnv.UnassignedCount false 1 > 0 :=
  ⟨by simp [ntJudgmentGaps], by simp [ntUC]⟩

/-- The trend closes the gaps (toward completeness). -/
theorem gaps_close :
    ∀ n : ℕ, ∃ t : ℕ, nontrivialEnv.JudgmentGaps false t ≤ n :=
  nontrivialEnv.axiom_2_trend false (by simp [ntEvolving])

/-- The retention holds at every moment (无知是变异空间, ∀t form). -/
theorem retention_all_times :
    ∀ t : ℕ, nontrivialEnv.UnassignedCount false t > 0 :=
  nontrivialEnv.ignorance_variation_space false (by simp [ntEvolving])

/-- At criteria-sound moments the gaps are closed (判据正确 ⇒ 判断所需已表达). -/
theorem sound_closes_gaps :
    ∀ t : ℕ, nontrivialEnv.CriteriaSound false t →
      nontrivialEnv.JudgmentGaps false t = 0 :=
  nontrivialEnv.criteria_sound_closes_gaps false

/-- At the criteria-sound moment t = 1 the region split is concrete: the
    unassigned state is the OPEN one (¬ Constrained), while every constrained
    state is decided (the gaps are closed). -/
theorem region_split_at_sound_moment :
    ¬ nontrivialEnv.Constrained false 1 true ∧
      nontrivialEnv.valuationAt false 1 true = Valuation.unassigned ∧
      ∀ σ, nontrivialEnv.Constrained false 1 σ →
        nontrivialEnv.valuationAt false 1 σ ≠ Valuation.unassigned :=
  ⟨by simp [ntConstrained], by simp [ntVal],
    fun σ h => by cases σ <;> simp [ntConstrained, ntVal] at h ⊢⟩

/-- The complete evolving structure stays Free (License@0 → Free@≥1, never
    Order) — the retention's four-tuple face. 两区域字面形：闭合判据 + 开放状态. -/
theorem free_forever_after :
    ∀ t : ℕ, t > 0 → Free nontrivialEnv false t :=
  fun t ht => ⟨Or.inr ht, by simp [ntJudgmentGaps, ne_of_gt ht], by simp [ntUC]⟩
