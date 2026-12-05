import ThePrinciple

/-!
Probe P4 — 公理 4 修正后的语义自检

验证目标（计划验证项 2）：
1. `Free E s t → UnassignedCount s t > 0`（两区域字面形：自由即开放区保留未定）。
2. `Free E s t → CriteriaSound E s t`（自由 ⇒ 判据正确）。
3. 自由的两区域字面：闭合判据（`JudgmentGaps = 0`）∧ 开放状态（`UnassignedCount > 0`）。
-/

theorem free_requires_ignorance (E : Env) (s : E.System) (t : E.Time)
    (h : Free E s t) : 0 < E.UnassignedCount s t :=
  h.2.2

theorem free_requires_sound_criteria (E : Env) (s : E.System) (t : E.Time)
    (h : Free E s t) : E.CriteriaSound s t := h.1

theorem free_closes_criteria (E : Env) (s : E.System) (t : E.Time)
    (h : Free E s t) : E.JudgmentGaps s t = 0 :=
  h.2.1

/-- Sanity: the Nontrivial model witnesses the new Free. -/
example : Free nontrivialEnv false 1 := nontrivial_free_exists
