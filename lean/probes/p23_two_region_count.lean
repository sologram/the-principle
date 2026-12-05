import ThePrinciple

/-!
Probe P23 — 两区域 UnassignedCount 精化自检（可分辨 vs 未定的分离计数）

1. 分离计数：`UnassignedCount` = 纯开放区未定数（`ntUC false t = 1` 恒立），
   `JudgmentGaps` = 约束区缺口（t=0 为 1，随后闭合）——两数各司其域。
2. 全已定 = 两区同时闭合（`decided_iff_both_closed`）。
3. 四元组字面形：Free = 「闭合判据，开放状态」（`CriteriaSound ∧
   JudgmentGaps = 0 ∧ UnassignedCount > 0`），旧形等价（`free_iff_sound_ignorant`）。
4. 保留自由的字面化：`ignorance_variation_space` 即开放区每时未定。
-/

/-- 分离计数：开放区恒 1 未定，约束区缺口闭合于 t=1。 -/
example :
    (nontrivialEnv.UnassignedCount false 0 = 1 ∧
      nontrivialEnv.JudgmentGaps false 0 = 1) ∧
    (nontrivialEnv.UnassignedCount false 1 = 1 ∧
      nontrivialEnv.JudgmentGaps false 1 = 0) := by
  simp [ntUC, ntJudgmentGaps]

/-- 全已定 ↔ 两区同时闭合。 -/
example (s : nontrivialEnv.System) (t : nontrivialEnv.Time) :
    Decided nontrivialEnv s t ↔
      nontrivialEnv.JudgmentGaps s t = 0 ∧ nontrivialEnv.UnassignedCount s t = 0 :=
  decided_iff_both_closed nontrivialEnv s t

/-- 全已定 ⇒ 开放区无未定。 -/
example (s : nontrivialEnv.System) (t : nontrivialEnv.Time)
    (h : Decided nontrivialEnv s t) : nontrivialEnv.UnassignedCount s t = 0 :=
  decided_open_zero nontrivialEnv s t h

/-- 自由字面形：闭合判据 + 开放状态（分项）。 -/
example (s : nontrivialEnv.System) (t : nontrivialEnv.Time)
    (h : Free nontrivialEnv s t) :
    nontrivialEnv.CriteriaSound s t ∧
      nontrivialEnv.JudgmentGaps s t = 0 ∧
      nontrivialEnv.UnassignedCount s t > 0 :=
  h

/-- 与旧形（CriteriaSound ∧ ¬Decided）等价。 -/
example (s : nontrivialEnv.System) (t : nontrivialEnv.Time) :
    (Free nontrivialEnv s t ↔
      nontrivialEnv.CriteriaSound s t ∧ ¬ Decided nontrivialEnv s t) :=
  free_iff_sound_ignorant nontrivialEnv s t

/-- 保留自由（演化系统开放区每时未定）——两区域下的字面读法。 -/
example (t : ℕ) : nontrivialEnv.UnassignedCount false t > 0 :=
  nontrivialEnv.ignorance_variation_space false (by simp [ntEvolving]) t

/-- 同刻共存（P10 张力）在分离计数下直接可见：缺口 0 ∧ 开放 1。 -/
example :
    nontrivialEnv.JudgmentGaps false 1 = 0 ∧
      nontrivialEnv.UnassignedCount false 1 > 0 ∧
      Free nontrivialEnv false 1 :=
  ⟨by simp [ntJudgmentGaps], by simp [ntUC], nontrivial_free_exists⟩
