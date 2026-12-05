import ThePrinciple

/-!
Probe P8 — 公理 6 修正后语义自检

1. `Just` 的显名条款形态：判词带基准（S | S₀），`Just s s₀ ↔ SocialCost s < SocialCost s₀`。
2. 理想化零 TC 条款不再内嵌于正义定义：`Just true false` 成立而
   `TC true false = 1 ≠ 0`——正义判降摩擦，不判零摩擦。
3. `freedom_blocks_zero_tc` 非真空：`Free false 1` 推出存在正交易成本。
4. 伪正义剪枝是实义的：`false` 声称正义、比基准 `true` 摩擦更高。
-/

theorem just_iff_lowers_friction (s s₀ : nontrivialEnv.System) :
    Just nontrivialEnv s s₀ ↔ nontrivialEnv.SocialCost s < nontrivialEnv.SocialCost s₀ :=
  Iff.rfl

/-- Justice without the utopian zero-TC clause: `true` is just relative to
    `false` even though their mutual TC is 1 (nonzero). -/
theorem just_with_nonzero_tc :
    Just nontrivialEnv true false ∧ nontrivialEnv.TransactionCost true false ≠ 0 :=
  ⟨by simp [Just, ntSocialCost], by simp [ntTC]⟩

/-- Freedom raises the TC floor (零 TC = 零自由). -/
theorem tc_floor_instance :
    ∃ s₁ s₂ : nontrivialEnv.System, nontrivialEnv.TransactionCost s₁ s₂ > 0 :=
  nontrivialEnv.freedom_blocks_zero_tc 1
    ⟨false, nontrivial_free_exists.1, true, by simp, by simp [ntVal]⟩

/-- The pseudo-justice pruning is substantive. -/
example : PruneInefficient nontrivialEnv false := nontrivial_pseudo_just_pruned

/-- Measurement theorem runs on social cost (正义度反比于社会交易成本). -/
theorem measurement_on_social_cost :
    nontrivialEnv.JusticeDegree true ≥ nontrivialEnv.JusticeDegree false :=
  justice_degree_antitone nontrivialEnv true false
    (by simp [ntSocialCost])
