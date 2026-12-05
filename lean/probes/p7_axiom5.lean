import ThePrinciple

/-!
Probe P7 — 公理 5 修正后语义自检

1. `Meaning` 清理后恒等成立：`Meaning cr ↔ Price cr > 0`。
2. `unpriced_variation_space` 非真空：演化系统 `false` 保留未定价跨界
   （意义的自由——创造力源泉）；同一模型亦有已定价跨界（意义的秩序）。
3. `PrunePriceless` 与 `Meaning` 阈值一致：边界内 `¬ Meaning ↔ 伪意义剪枝`。
-/

theorem meaning_iff_price_pos (cr : nontrivialEnv.Crossing) :
    Meaning nontrivialEnv cr ↔ Price nontrivialEnv cr > 0 :=
  Iff.rfl

/-- The unpriced space is witnessed on the evolving system. -/
theorem unpriced_witness :
    ∃ cr ∈ nontrivialEnv.crossingsOf (nontrivialEnv.hasBoundary false),
      Price nontrivialEnv cr ≤ 0 :=
  nontrivialEnv.unpriced_variation_space false (by simp [ntEvolving])

/-- The priced side exists too (意义的秩序). -/
theorem priced_witness :
    ∃ cr ∈ nontrivialEnv.crossingsOf (nontrivialEnv.hasBoundary false),
      Meaning nontrivialEnv cr :=
  ⟨true, by simp, by simp [Meaning, Price, ntCost, ntCompetition]⟩

/-- Priceless-pruning and Meaning agree on the threshold. -/
theorem priceless_iff_unpriced (cr : nontrivialEnv.Crossing) :
    (cr ∈ nontrivialEnv.crossingsOf (nontrivialEnv.hasBoundary false) ∧
      ¬ Meaning nontrivialEnv cr) ↔
    PrunePriceless nontrivialEnv false cr :=
  Iff.rfl
