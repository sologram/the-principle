import ThePrinciple

/-!
Probe P24 — 可能性自由 vs 实际行动能力（佚史区分入组）自检

1. 命名面：四元组「自由」格 = 可能性自由（`freedom_is_possibility`）；
   行动能力 = `ActionCapable`（`HasPower`）。
2. 挂钩面：能力只在**秩序格**挂钩（`order_power_link`：集体 + 判据正确 +
   全定 ⇒ 权势——民主定理的四元组读法）。
3. 分离面：同一时刻可能性自由与秩序格能力不共存
   （`possibility_free_excludes_order_power`）。
4. Nontrivial 见证：false@1 = 可能性自由；true@0 = 秩序 ∧ 集体 ⇒ 能力。
-/

/-- 可能性自由 = 四元组自由格（命名面）。 -/
example (s : nontrivialEnv.System) (t : nontrivialEnv.Time) :
    Free nontrivialEnv s t ↔ PossibilityFree nontrivialEnv s t :=
  freedom_is_possibility nontrivialEnv s t

/-- 能力在秩序格挂钩（民主定理读法）。 -/
example (t : nontrivialEnv.Time)
    (h : nontrivialEnv.IsCollective true ∧ Order nontrivialEnv true t) :
    ActionCapable nontrivialEnv true :=
  order_power_link nontrivialEnv true t h

/-- 分离面：可能性自由与秩序格能力不共存。 -/
example (s : nontrivialEnv.System) (t : nontrivialEnv.Time)
    (h : PossibilityFree nontrivialEnv s t) :
    ¬ (nontrivialEnv.IsCollective s ∧ Order nontrivialEnv s t) :=
  possibility_free_excludes_order_power nontrivialEnv s t h

/-- Nontrivial 见证：false@1 是可能性自由（闭合判据 + 开放状态）。 -/
example : PossibilityFree nontrivialEnv false 1 :=
  nontrivial_free_exists

/-- Nontrivial 见证：true@0 是秩序 ∧ 集体 ⇒ 行动能力。 -/
example : nontrivialEnv.IsCollective true ∧ Order nontrivialEnv true 0 →
    ActionCapable nontrivialEnv true :=
  order_power_link nontrivialEnv true 0
