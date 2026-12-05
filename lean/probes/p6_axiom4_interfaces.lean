import ThePrinciple

/-!
Probe P6 — 公理 4 接口公理非真空见证

1. 无知是变异空间（公理 2 ↔ 4）：`false` 演化且 t = 0 有未定状态——
   与 `axiom_2_trend`（完备趋势）在同一模型中共存，无矛盾。
2. 自由使阻塞不可归零（公理 3 ↔ 4）：`Free false 1` 实例推出
   存在被阻塞系统（`true` 基线阻塞）。
-/

/-- Ignorance is the variation space (retention form, ∀t): the evolving
    system `false` has an undecided state at every moment. -/
theorem variation_space_witness :
    ∀ t : ℕ, nontrivialEnv.UnassignedCount false t > 0 :=
  nontrivialEnv.ignorance_variation_space false (by simp [ntEvolving])

/-- The completeness trend (on judgment gaps) coexists with the retention
    (on the open region) — the two-region split resolves the tension. -/
theorem trend_and_variation_coexist :
    (∀ n : ℕ, ∃ t : ℕ, nontrivialEnv.JudgmentGaps false t ≤ n) ∧
      (∀ t : ℕ, nontrivialEnv.UnassignedCount false t > 0) :=
  ⟨nontrivialEnv.axiom_2_trend false (by simp [ntEvolving]),
    nontrivialEnv.ignorance_variation_space false (by simp [ntEvolving])⟩

/-- Freedom raises the blocking floor: the Free instance at `false @ 1`
    forces an information-blocked system (here: `true`, baseline-blocked). -/
theorem freedom_floor_instance :
    ∃ s' : Bool, nontrivialEnv.InformationBlocked s' 1 :=
  nontrivialEnv.freedom_blocks_floor 1
    ⟨false, nontrivial_free_exists.1, true, by simp, by simp [ntVal]⟩

/-- The instance is real on both sides. -/
example :
    Free nontrivialEnv false 1 ∧ nontrivialEnv.InformationBlocked true 1 :=
  ⟨nontrivial_free_exists, by simp [ntInformationBlocked]⟩
