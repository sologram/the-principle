import ThePrinciple

/-!
Probe P13 — PTT 地基 + 系统级并 + 剪枝定理自检

1. 剪枝定理：`ShouldPrune ↔ ¬ CriterionOk`（六剪 ↔ 六判据伪形，非 rfl）。
2. 系统级并：两完备系统之并仍完备（`system_superposition`）。
3. PTT：表达层原语的可证事实（自证、无差异即有证、不存在=错误恒等式）。
-/

/-- 剪枝定理：正用（失败判据 ⇒ 应剪）。 -/
example : ¬ CriterionOk nontrivialEnv false 0 →
    ShouldPrune nontrivialEnv false 0 :=
  (pruning_theorem nontrivialEnv false 0).2

/-- 剪枝定理：反用（应剪 ⇒ 某判据失败）。 -/
example : ShouldPrune nontrivialEnv true 0 →
    ¬ CriterionOk nontrivialEnv true 0 :=
  (pruning_theorem nontrivialEnv true 0).1

/-- 第六剪判定引理（不必要的表达 ⇒ 应剪）。 -/
example (s : nontrivialEnv.System) (h : PruneUnnecessary nontrivialEnv s) :
    ShouldPrune nontrivialEnv s 0 :=
  pruning_unnecessary nontrivialEnv s h 0

/-- 系统级叠加定理：Canonical 中两（同体）完备系统之并仍完备。
    注：Nontrivial 的 `false` 因保留自由（开放区永未定）而永非 Decided——
    这正是两区域拆分的教义面，系统级并见证改走 Canonical。 -/
example (t : canonicalEnv.Time) :
    Decided canonicalEnv (canonicalEnv.unionOf () ()) t :=
  system_superposition canonicalEnv () () t
    (by intro σ _ h; cases h)
    (by intro σ _ h; cases h)

/-- PTT：恒等链即自证。 -/
example (a : PExpr nontrivialEnv) : PProof nontrivialEnv a a :=
  pproof_refl nontrivialEnv a

/-- PTT：无差异即有证。 -/
example (a b : PExpr nontrivialEnv) (h : PEq nontrivialEnv a b) :
    PProof nontrivialEnv a b :=
  peq_pproof nontrivialEnv a b h

/-- PTT：不存在 = 错误（的存在）——表达层恒等式。 -/
example (a : PExpr nontrivialEnv) :
    PNonexistent nontrivialEnv a ↔ PWrong nontrivialEnv a :=
  nonexistent_is_wrong nontrivialEnv a

/-- PTT：差异对称。 -/
example (a b : PExpr nontrivialEnv) :
    PDiffs nontrivialEnv a b = PDiffs nontrivialEnv b a :=
  pdiffs_symm nontrivialEnv a b

/-- PTT：类型判断即边界判断。 -/
example (τ : PType nontrivialEnv) (a : PExpr nontrivialEnv) :
    PTyping nontrivialEnv τ a ↔ a.sys = τ.carrier :=
  typing_is_boundary_judgment nontrivialEnv τ a
