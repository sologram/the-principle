module

public import ThePrinciple.Justice

/-!
# Pruning

`ShouldPrune`: prune the incomplete "correct", the non-ignorant "free",
and the inefficient "just".
-/

@[expose] public section
variable (E : Env)

/-! ### Pruning -/

/-- Prune the incomplete "correct": anything whose criteria are unsound
(= 不完备的"正确", per Axiom 1: claimed correct but judgment-needed leaked). -/
def PruneIncorrect (s : E.System) (t : E.Time) : Prop := ¬ E.CriteriaSound s t

/-- Prune the pseudo-freedom (伪自由): 放任 — claims openness while the
criteria are unsound (声称开放、实为扣留). Per the-4th-axiom.md §九 the
pruning target of "不无知的'自由'" is 放任 (License), not 秩序. -/
def PrunePseudoFree (s : E.System) (t : E.Time) : Prop := License E s t

/-- Prune the pseudo-justice (伪正义, the-6th-axiom.md §九): 声称正义、实增摩擦 —
    claims justice while actually raising friction (some baseline arrangement
    has strictly lower social cost). The 显名条款 baseline is given by the
    witness; the zero-TC/Pareto proxy of the old version is dropped. -/
def PruneInefficient (s : E.System) : Prop :=
  E.ClaimsJustice s ∧ ∃ s₀ : E.System, E.SocialCost s₀ < E.SocialCost s

/-- Prune the priceless "meaning" (无价格的"意义" = 伪意义, the-5th-axiom.md §九):
    claimed meaning without price — an in-boundary crossing with no positive
    price (unpriced: `Price ≤ 0`, i.e. `¬ Meaning`; the doctrine's named case
    is 价格为零, the ≤ extends the threshold consistently to the negative edge). -/
def PrunePriceless (s : E.System) (cr : E.Crossing) : Prop :=
  cr ∈ E.crossingsOf (E.hasBoundary s) ∧ ¬ Meaning E cr

/-- Prune the unnecessary "expression" (不必要的表达 = 伪最优, outline
    剪枝定理第六项 / 公理 7 伪形): the principle expression is not a minimal
    complete core — a strictly shorter complete description exists. Pruning
    here is 文本层重组 (the-7th-axiom.md §六): the redundant content is cut
    (moved to theorems), the criteria stay put. -/
def PruneUnnecessary (s : E.System) : Prop :=
  ∃ d : E.Description, E.DescribesCompletely d s ∧
    E.DescriptionLength d < E.DescriptionLength (E.Principle s)

/-- Auxiliary: the first three prunings (outline item order 1, 4, 5), used to
define `PruneAimless` without circularity. -/
def ShouldPruneCore (s : E.System) (t : E.Time) : Prop :=
  PruneIncorrect E s t ∨
  PrunePseudoFree E s t ∨
  (∃ cr, PrunePriceless E s cr)

/-- Prune the aimless "evolution" (无目的的"演化", 公理 2 伪形): no principle
governs, and nothing is pruned. -/
def PruneAimless (s : E.System) (t : E.Time) : Prop :=
  ¬ E.GovernedByPrinciple s t ∧ ¬ ShouldPruneCore E s t

/-- The six prunings in outline item order (outline 剪枝定理 (1, 4, 5, 6, 2, 7)
    — the pseudo-forms of axioms 1, 4, 5, 6, 2, 7 respectively:
    不完备的正确/不无知的自由/无价格的意义/不效率的正义/无目的的演化/不必要的表达). -/
def ShouldPrune (s : E.System) (t : E.Time) : Prop :=
  PruneIncorrect E s t ∨
  PrunePseudoFree E s t ∨
  (∃ cr, PrunePriceless E s cr) ∨
  PruneInefficient E s ∨
  PruneAimless E s t ∨
  PruneUnnecessary E s

/-- The six positive criteria (the axioms' good forms), in outline item order:
    正确即完备 (1), 自由即无知 (4), 意义即价格 (5), 正义即效率 (6),
    有目的的演化 (2), 最小完备核 (7) — positionally matching `ShouldPrune`
    and the outline's (1, 4, 5, 6, 2, 7). Defined independently of the
    pruning predicates, so the correspondence below is a theorem, not a
    definition rewrite. -/
def CriterionOk (s : E.System) (t : E.Time) : Prop :=
  E.CriteriaSound s t ∧
    ¬ License E s t ∧
    (∀ cr ∈ E.crossingsOf (E.hasBoundary s), Meaning E cr) ∧
    ¬ PruneInefficient E s ∧
    E.GovernedByPrinciple s t ∧
    ¬ PruneUnnecessary E s

theorem pruning_incorrect (s : E.System) (t : E.Time)
    (h : ¬ E.CriteriaSound s t) : ShouldPrune E s t :=
  Or.inl h

/-- Pruning theorem (fifth judgment, engineering layer): the pseudo-just is cut. -/
theorem pruning_pseudo_just (s : E.System) (t : E.Time)
    (h : E.ClaimsJustice s) (hpe : ∃ s₀ : E.System, E.SocialCost s₀ < E.SocialCost s) :
    ShouldPrune E s t :=
  Or.inr (Or.inr (Or.inr (Or.inl ⟨h, hpe⟩)))

/-- 秩序 (order) is not cut by the second judgment — only 伪自由 (放任,
criteria-unsound openness) is. -/
theorem order_not_pruned_as_free (s : E.System) (t : E.Time)
    (h : Order E s t) : ¬ PrunePseudoFree E s t := fun hp =>
  order_license_exclusive E s t ⟨h, hp⟩

/-! ### 剪枝定理 (the pruning theorem) -/

/-- 剪枝定理 (outline: 高效的探索工程，必须剪除……以及不必要的表达
    (1, 4, 5, 6, 2, 7)): a system needs pruning **iff** it fails the six
    positive criteria (`CriterionOk`, defined independently of the pruning
    predicates) — the six prunings are exactly the six axioms' pseudo-forms,
    one-to-one. This is a theorem, not a definition rewrite; the
    anti-degeneration clause (剪枝以界内为准，不以难易为准) rides on the
    criteria being boundary-relative. -/
theorem pruning_theorem (s : E.System) (t : E.Time) :
    ShouldPrune E s t ↔ ¬ CriterionOk E s t := by
  constructor
  · intro h hok
    rcases h with hi | hf | ⟨cr, hpr⟩ | hin | ⟨hng, _⟩ | hu
    · exact hi hok.1
    · exact hok.2.1 hf
    · exact hpr.2 (hok.2.2.1 cr hpr.1)
    · exact hok.2.2.2.1 hin
    · exact hng hok.2.2.2.2.1
    · exact hok.2.2.2.2.2 hu
  · intro hnc
    open Classical in
    by_cases hi : PruneIncorrect E s t
    · exact Or.inl hi
    · by_cases hf : PrunePseudoFree E s t
      · exact Or.inr (Or.inl hf)
      · by_cases hp : ∃ cr, PrunePriceless E s cr
        · exact Or.inr (Or.inr (Or.inl hp))
        · by_cases hin : PruneInefficient E s
          · exact Or.inr (Or.inr (Or.inr (Or.inl hin)))
          · by_cases hu : PruneUnnecessary E s
            · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr hu))))
            · by_cases hg : E.GovernedByPrinciple s t
              · refine absurd ⟨?_, hf, ?_, hin, hg, hu⟩ hnc
                · exact Classical.byContradiction fun hcs => hi hcs
                · exact fun cr hmem => Classical.byContradiction
                    fun hnm => hp ⟨cr, hmem, hnm⟩
              · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl ⟨hg,
                  fun hc => hc.elim hi (fun h => h.elim hf hp)⟩))))

theorem pruning_pseudo_free (s : E.System) (t : E.Time)
    (h : License E s t) : ShouldPrune E s t :=
  Or.inr (Or.inl h)

theorem pruning_priceless (s : E.System) (cr : E.Crossing)
    (h : PrunePriceless E s cr) : ∀ t : E.Time, ShouldPrune E s t :=
  fun _ => Or.inr (Or.inr (Or.inl ⟨cr, h⟩))

theorem pruning_aimless (s : E.System) (t : E.Time)
    (h : PruneAimless E s t) : ShouldPrune E s t :=
  Or.inr (Or.inr (Or.inr (Or.inr (Or.inl h))))

theorem pruning_unnecessary (s : E.System)
    (h : PruneUnnecessary E s) : ∀ t : E.Time, ShouldPrune E s t :=
  fun _ => Or.inr (Or.inr (Or.inr (Or.inr (Or.inr h))))

/-! ### 域外执法定理 (extraterritorial enforcement) -/

/-- The state-decision criterion is universal: every system is measured by
the same two-region test (约束区缺口 = 0 ∧ 开放区未定 = 0), wherever it
stands. Engineering-layer companion of the court criterion proper
(判据正确 = `CriteriaSound`). -/
theorem judgment_via_region_counts (s : E.System) (t : E.Time) :
    Decided E s t ↔ E.JudgmentGaps s t = 0 ∧ E.UnassignedCount s t = 0 :=
  decided_iff_both_closed E s t

/-- Yet enquiry is local: a system's correctness only quantifies over its own
states — no system is judged by another's states. Enforcement of the criterion
is universal; the enquiry that satisfies it is bounded by each system's own
boundary. -/
theorem jurisdiction_local (s₁ s₂ : E.System) (t : E.Time)
    (hσ : ∀ σ, σ ∉ E.statesOf s₁) :
    (∀ σ ∈ E.statesOf s₂, E.valuationAt s₂ t σ ≠ Valuation.unassigned) →
    ∀ σ ∈ E.statesOf s₁, E.valuationAt s₁ t σ ≠ Valuation.unassigned := by
  intro _ σ hσ₁
  exact absurd hσ₁ (hσ σ)
