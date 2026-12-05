module

public import ThePrinciple.Justice

/-!
# Theorems

Proven theorems of the theorem layer (outline.md 定理层): superposition,
selfishness, rationality, democracy-power — each derived from the axiom
fields rather than asserted — plus the cashed Hegel theorem and the
statement-level items (absolute truth instances, scientific-commitment
projection, Russell's boundary law, and the second-tier statements that
remain open). Proof notes:
- superposition: union of complete knowledge extractions preserves
  extraction-completeness (set union of decided sets); a system-level
  union is unavailable in the formalism, see the gap ledger.
- selfishness: constrained utility maximization = the Coase direction
  (axiom 6's source theorem).
- rationality: complete information determines behavior
  (decided_iff_both_closed, 两区域分离计数；信息齐则选择定).
- democracy-power: democracy is power — the converse fails (power need
  not be democratic; witnessed in `nontrivialEnv`).
-/

@[expose] public section
variable (E : Env)

/-! ## 已证定理 -/

/-- 叠加定理 (outline): 知识提取的工程方法 — the union of complete
    knowledge extractions preserves correctness (here: extraction-
    completeness — every state in the union stays decided). -/
theorem superposition_theorem (s : E.System) (t : E.Time)
    (A B : Set E.State)
    (hA : ∀ σ ∈ A, E.valuationAt s t σ ≠ Valuation.unassigned)
    (hB : ∀ σ ∈ B, E.valuationAt s t σ ≠ Valuation.unassigned) :
    ∀ σ ∈ A ∪ B, E.valuationAt s t σ ≠ Valuation.unassigned := by
  intro σ hσ
  cases hσ with
  | inl h => exact hA σ h
  | inr h => exact hB σ h

/-- 自私定理 (outline): 约束下的效用最大化 — under the constraints
    (clear property rights, zero transaction cost) the system reaches
    Pareto efficiency. The microeconomic foundation; paired with the
    rationality theorem as the 理性人原理. -/
theorem selfishness_theorem (s : E.System)
    (h1 : E.PropertyRightsClear s) (h2 : E.TransactionCost s s = 0) :
    E.ParetoEfficient s :=
  E.axiom_6_coase s h1 h2

/-- 系统级叠加定理 (superposition at system level): the union of two
    complete (fully decided) knowledge extractions is complete — the
    system-level form of `superposition_theorem` (set-level). -/
theorem system_superposition (s₁ s₂ : E.System) (t : E.Time)
    (h1 : Decided E s₁ t) (h2 : Decided E s₂ t) :
    Decided E (E.unionOf s₁ s₂) t := by
  intro σ hmem
  have hσ : σ ∈ E.statesOf s₁ ∪ E.statesOf s₂ := by
    rw [← E.union_states s₁ s₂]
    exact hmem
  by_cases hm : σ ∈ E.statesOf s₁
  · rw [E.union_val_left s₁ s₂ t σ hm]
    exact h1 σ hm
  · have h2' : σ ∈ E.statesOf s₂ := by
      rcases hσ with h | h
      · exact absurd h hm
      · exact h
    rw [E.union_val_right s₁ s₂ t σ hm]
    exact h2 σ h2'

/-- 理性定理 (outline): 当人类个体获取到完全信息，其行为是确定的 —
    complete information (both regions closed) determines behavior.
    Mirror of the axiom-7 note 9 (信息齐则选择定). 两区域分离计数下
    「完全信息」= 约束区无缺口 ∧ 开放区无未定. -/
theorem rationality_theorem (s : E.System) (t : E.Time)
    (h : E.JudgmentGaps s t = 0 ∧ E.UnassignedCount s t = 0) : Decided E s t :=
  (decided_iff_both_closed E s t).2 h

/-- 民主定理 (outline): 虽然权势未必民主，但民主就是权势 — democracy
    (collective + order) is power. The converse fails: power need not be
    democratic (e.g. academic power). -/
theorem democracy_power_theorem (s : E.System) (t : E.Time)
    (h : E.IsCollective s ∧ Order E s t) : E.HasPower s :=
  E.democracy_is_power s t h.1 h.2.1 ((decided_iff_both_closed E s t).1 h.2.2)

/-- 黑格尔定理 (outline): 系统不从历史学习 — cashed from the law-layer
    field `hegel_theorem`; the statement form `HegelTheorem` (Justice.lean)
    is therefore proven. -/
theorem hegel_cashed : HegelTheorem E := E.hegel_theorem

/-! ## 绝对真理定理 -/

/-- Absolute truth = a claim that holds in every Env (every model), not
    conditioned on any system's knowledge or acceptance. -/
def AbsolutelyTrue (P : Env → Prop) : Prop := ∀ E : Env, P E

/-- 绝对真理定理 (0, 1) (the-axioms-omnibus §八): absolute truth exists —
    axioms 0 and 1 are instances. Two-sense account (the-7th-axiom.md 注 8):
    the naming list (0, 1) is fixed and does not expand; scientific-layer
    absoluteness (= criteria immovable) is shared by all seven axioms. The
    derivation from inexpressibility to universality has a documented gap
    (axioms-omnibus-systematic-review) — statement + instances, not a proof
    of the general claim. -/
theorem axiom0_absolutely_true :
    AbsolutelyTrue (fun E => ∀ s : E.System,
      (∃ σ τ : E.State, σ ∈ E.statesOf s ∧ τ ∈ E.statesOf s ∧
        E.Differs σ τ) → Nonempty E.Boundary) :=
  fun E => E.axiom_0

theorem axiom1_absolutely_true :
    AbsolutelyTrue (fun E => ∀ (s : E.System) (t : E.Time),
      E.JudgmentGaps s t = 0 ↔
        ∀ σ ∈ E.statesOf s, E.Constrained s t σ →
          E.valuationAt s t σ ≠ Valuation.unassigned) :=
  fun E s t => E.count_zero_criteria_closed s t

theorem absolute_truth_exists :
    (∃ P : Env → Prop, AbsolutelyTrue P) :=
  ⟨_, axiom0_absolutely_true⟩

/-! ## 边界引理 -/

/-- 边界引理 (outline: 事物虽源于差异，但出自边界): differences give
    rise to a boundary (公理 0 的方向——可分辨状态对 ⇒ 非空边界);
    things come *from* boundaries — a thing's independent scope is read
    off its boundary (the determination side is structural: `PType.bound`
    in PTT.lean binds carrier to its boundary). -/
theorem boundary_lemma (s : E.System)
    (h : ∃ σ τ : E.State, σ ∈ E.statesOf s ∧ τ ∈ E.statesOf s ∧
      E.Differs σ τ) : Nonempty E.Boundary :=
  E.axiom_0 s h

/-! ## 科学定理定律（承诺投影） -/

/-- 科学定理定律: 科学原理必须被承诺正确 — the commitment dimension is
    carried by the `HasCommitment` component of `Science` (以承诺立).
    Definition-level projection, not independent content; the fact of
    absolute correctness is `law_of_scientific_truth`. -/
theorem law_of_scientific_commitment (s : E.System)
    (h : E.HasCommitment s ∧ E.HasFulfillment s) : E.HasCommitment s :=
  h.1

/-! ## 爱智慧边界定理 -/

/-- 爱智慧边界定理 (罗素边界定律): 从不确定到确定，是哲学与科学的边界 —
    no system is both philosophy (no commitment, no fulfillment) and science
    (commitment and fulfillment). Exclusivity from the quadrant definitions. -/
theorem russell_boundary_law (s : E.System) :
    (¬ E.HasCommitment s ∧ ¬ E.HasFulfillment s) →
      ¬ (E.HasCommitment s ∧ E.HasFulfillment s) := by
  intro hphil hsci
  exact hphil.1 hsci.1

end
