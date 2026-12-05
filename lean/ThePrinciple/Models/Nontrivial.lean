module

public import ThePrinciple.Models.Canonical

/-!
# Nontrivial model

Two systems: `true` (order/democracy throughout — non-evolving, no open
region) and `false` (narrative arc: License @ t = 0 → Free @ t ≥ 1 — the
retention: the complete evolving structure stays Free, never Order).
-/

@[expose] public section

/-- Region split: for the evolving system `false`, only state `false` is
    constrained (judgment-needed); state `true` is its open region
    (未约束状态 = 无知 = 自由). The non-evolving `true` has no open region. -/
def ntConstrained (s : Bool) (_ : ℕ) (σ : Bool) : Prop := s = true ∨ σ = false

/-- Valuation: the open state `true` of `false` stays unassigned forever
    (最大无知 — no pre-judgment; the retention); the constrained state `false`
    is unassigned only at t = 0 (the judgment gap closes). The non-evolving
    system `true` is fully decided. -/
def ntVal (s : Bool) (t : ℕ) (σ : Bool) : Valuation Unit :=
  if s = false ∧ (σ = true ∨ t = 0) then Valuation.unassigned
  else Valuation.assigned ()

/-- 开放区未定数（纯开放区计数）：`false` 的开放状态 `true` 永未定
    （最大无知的保留），故恒为 1；`true` 无开放区故为 0。约束区缺口
    另计于 `ntJudgmentGaps`（两区域分离计数）。 -/
def ntUC (s : Bool) (t : ℕ) : ℕ :=
  if s = false then 1 else 0

/-- Judgment gaps = unassigned constrained states: `false` has one gap at
    t = 0, closed afterwards (the completeness trend). -/
def ntJudgmentGaps (s : Bool) (t : ℕ) : ℕ :=
  if s = false ∧ t = 0 then 1 else 0

/-- Criteria soundness: `true` is sound throughout; `false` is unsound only
    at t = 0 (then corrects). Narrative arc: false @ 0 = License (伪开放),
    false @ 1 = Free (真开放, still undecided), false @ ≥2 = Order. -/
def ntCriteriaSound (s : Bool) (t : ℕ) : Prop := s = true ∨ t > 0

def ntKnows (s : Bool) (_ : ℕ) (_ : Bool) : Prop := s = true

def ntTC : Bool → Bool → ℝ
  | true, true => 0
  | true, false => 1
  | false, true => 2
  | false, false => 0

def ntJD : Bool → ℝ
  | true => 1
  | false => 0

def ntSocialCost : Bool → ℝ
  | true => 0
  | false => 2

def ntClaimsJustice (_ : Bool) : Prop := True
def ntPareto (s : Bool) : Prop := s = true

def ntCollective (s : Bool) : Prop := s = true

theorem ntCollective_false : ¬ ntCollective false := by simp [ntCollective]
def ntIndividual (s : Bool) : Prop := s = false
def ntHasCommitment (s : Bool) : Prop := s = true
def ntHasFulfillment (s : Bool) : Prop := s = true
def ntIsMaterial (s : Bool) : Prop := s = true
def ntIsConscious (s : Bool) : Prop := s = false
def ntIsEmpirical (s : Bool) : Prop := s = true
def ntIsFormal (s : Bool) : Prop := s = false
def ntSelfRef (s : Bool) : Prop := s = true

def ntInformationBlocked (s : Bool) (_ : ℕ) : Prop := s = true
def ntMinorityGame (s : Bool) : Prop := s = true
def ntInterdependent (s : Bool) : Prop := s = true
def ntConsequencesPrecedePerception (s : Bool) : Prop := s = true
def ntBaselineBlocked (s : Bool) (_ : ℕ) : Prop := s = true
def ntManufacturedBlocked (_ : Bool) (_ : ℕ) : Prop := False
/-- Only `false` evolves (License → Free → Order arc); `true` is stable order. -/
def ntEvolving (s : Bool) : Prop := s = false
/-- Two crossings: `true` is priced (Cost + Competition = 2), `false` is
    unpriced (= 0) — the unpriced space (意义的自由) witnessed. -/
def ntCost (c : Bool) : ℝ := if c then 1 else 0
def ntCompetition (c : Bool) : ℝ := if c then 1 else 0
def ntInflictsPhysicalPunishment (_ _ : Bool) : Prop := False

/-- Nontrivial model:
- Two systems: `true` (order/democracy, non-evolving) and `false`
  (License → Free, evolving).
- Region split: `true` has no open region (all constrained, all decided);
  `false`'s state `true` is its open region (unassigned forever — the
  retention), state `false` is its constraint region (the judgment gap
  closes at t ≥ 1).
- Hence: false @ 0 = License (伪开放: criteria unsound), false @ ≥1 = Free
  (合法开放: criteria sound + ignorance retained — the complete evolving
  structure stays Free, never Order).
- Asymmetric transaction costs: `TC true false = 1`, `TC false true = 2`.
- Justice degrees: `JD true = 1`, `JD false = 0`. -/
@[reducible]
def nontrivialEnv : Env where
  State := Bool
  Boundary := Bool
  System := Bool
  Time := ℕ
  Value := Unit
  BoundarySig := ℕ
  Crossing := Bool
  Description := Unit

  hasBoundary s := s
  boundaryOf b := b
  statesOf _ := {true, false}
  le := (· ≤ ·)
  valuationAt := ntVal
  UnassignedCount := ntUC
  Constrained := ntConstrained
  JudgmentGaps := ntJudgmentGaps
  unionOf := fun a _ => a
  union_states := by simp
  union_val_left := by intro _ _ _ _ _; rfl
  union_val_right := by intro _ _ _ _ h; exact absurd h (by simp)
  traceOf _ t := t
  crossingsOf _ := {true, false}
  Cost := ntCost
  Competition := ntCompetition
  TransactionCost := ntTC
  SocialCost := ntSocialCost
  ClaimsJustice := ntClaimsJustice
  Knows := ntKnows
  CriteriaSound := ntCriteriaSound
  DescriptionLength _ := 0
  DescribesCompletely _ _ := True
  Principle _ := ()
  Better _ _ := False
  Differs a b := a ≠ b
  Evolving := ntEvolving
  InformationBlocked := ntInformationBlocked
  MinorityGame := ntMinorityGame
  Interdependent := ntInterdependent
  ConsequencesPrecedePerception := ntConsequencesPrecedePerception
  BaselineBlocked := ntBaselineBlocked
  ManufacturedBlocked := ntManufacturedBlocked
  PropertyRightsClear := ntCollective
  ParetoEfficient := ntPareto
  IsCollective := ntCollective
  IsIndividual := ntIndividual
  HasCommitment := ntHasCommitment
  HasFulfillment := ntHasFulfillment
  IsMaterial := ntIsMaterial
  IsConscious := ntIsConscious
  IsEmpirical := ntIsEmpirical
  IsFormal := ntIsFormal
  Judgment _ _ := False
  HasPower _ := True
  GovernedByPrinciple _ _ := True
  LearnsFromHistory _ := False
  MassIgnoranceAuthorization _ := True
  DialecticalEffectiveness _ := False
  DialecticianPower _ := False
  TraceableToAxioms _ := True
  TrustworthyDeduction _ := True
  Contradicts _ _ := False
  ChallengesScience _ _ := False
  InflictsPhysicalPunishment := ntInflictsPhysicalPunishment
  JusticeDegree := ntJD
  SelfReferring := ntSelfRef

  axiom_0 := fun _ _ => ⟨true⟩
  count_zero_iff_open_decided := by
    intro s t
    by_cases h : s = false
    · have huc : ntUC s t = (1 : ℕ) := by simp [ntUC, h]
      rw [huc]
      constructor
      · intro hh; omega
      · intro hh
        have hopen : ¬ ntConstrained s t true := by
          simp [ntConstrained, h]
        have hval : ntVal s t true = Valuation.unassigned := by
          simp [ntVal, h]
        have := hh true (by simp) hopen
        simp [hval] at this
    · have huc : ntUC s t = (0 : ℕ) := by simp [ntUC, h]
      rw [huc]
      constructor
      · intro _ σ _ hopen
        exact absurd hopen (by simp [ntConstrained, h])
      · intro _; rfl
  count_zero_criteria_closed := by
    intro s t
    by_cases h : s = false
    · by_cases h0 : t = 0
      · simp [ntJudgmentGaps, ntConstrained, ntVal, h, h0]
      · simp [ntJudgmentGaps, ntConstrained, ntVal, h, h0]
    · simp [ntJudgmentGaps, ntConstrained, ntVal, h]
  criteria_sound_closes_gaps := by
    intro s t hcs
    cases s
    · simp [ntCriteriaSound] at hcs
      have hne : t ≠ 0 := by omega
      simp [ntJudgmentGaps, hne]
    · simp [ntJudgmentGaps]
  axiom_2_trend := by
    intro s _ n
    refine ⟨1, ?_⟩
    simp [ntJudgmentGaps]
  ignorance_variation_space := by
    intro s h t
    cases s
    · by_cases h0 : t = 0 <;> simp [ntUC, h0]
    · exact absurd h (by simp [ntEvolving])
  axiom_3 := by
    intro s h t₁ t₂ tne
    cases s
    · exact absurd h.1 (by simp [ntInterdependent])
    · exact tne
  turbulence_from_information_blocking := by
    intro s t₁ t₂ hib _ tne
    cases s
    · exact absurd hib (by simp [ntInformationBlocked])
    · exact tne
  timing_baseline_blocking := by
    intro s h t
    cases s
    · exact absurd h (by simp [ntConsequencesPrecedePerception])
    · simp [ntBaselineBlocked]
  blocking_decomposition := by
    intro s t
    cases s
    · simp [ntInformationBlocked, ntBaselineBlocked, ntManufacturedBlocked]
    · simp [ntInformationBlocked, ntBaselineBlocked, ntManufacturedBlocked]
  freedom_blocks_floor := by
    intro t _
    exact ⟨true, by simp [ntInformationBlocked]⟩
  unpriced_variation_space := by
    intro s h
    cases s
    · exact ⟨false, by simp, by simp [ntCost, ntCompetition]⟩
    · exact absurd h (by simp [ntEvolving])
  freedom_blocks_zero_tc := by
    intro t _
    exact ⟨true, false, by simp [ntTC]⟩
  axiom_6_coase := by
    intro s hpr _
    cases s
    · exact absurd hpr ntCollective_false
    · rfl
  axiom_7 := by
    intro _
    exact ⟨trivial, fun _ _ h => False.elim h⟩
  axiom_boundary_idempotent := by
    intro _; rfl
  material_conscious_exclusive := by
    intro s ⟨hm, hc⟩
    cases s
    · cases hm
    · cases hc
  empirical_formal_exclusive := by
    intro s ⟨he, hf⟩
    cases s
    · cases he
    · cases hf
  justice_measurement_theorem := by
    intro s₁ s₂ h
    cases s₁ <;> cases s₂ <;> simp [ntSocialCost, ntJD] at h ⊢
    · exact absurd h (by simp)
  self_reference_theorem := by
    intro s h t
    cases s
    · cases h
    · simp [ntCriteriaSound]
  law_of_scientific_invariance := by
    intro s hc hf t₁ t₂ σ _
    cases s
    · cases hc
    · simp [ntVal]
  law_of_secular_science := by
    intro _ _ _ _ h; exact False.elim h
  law_of_scientific_truth := by
    intro s t hc _
    cases s
    · exact absurd hc (by simp [ntHasCommitment])
    · simp [ntCriteriaSound]
  law_of_scientific_consistency := by
    intro _ _ _ _ _ _ h; exact h
  law_of_scientific_deduction := by
    intro _ _ _ _ _ hc; exact hc
  trustworthy_deduction_traceable := by
    intro _ _; trivial
  philosophical_democracy_law := by
    intro s h
    cases s
    · trivial
    · exact absurd h.1 (by simp [ntHasCommitment])
  philosophical_autocracy_law := by
    intro _; exact ⟨fun h => False.elim h, fun h => False.elim h⟩
  philosophical_freedom_law := by
    intro _ s h
    cases s
    · trivial
    · exact absurd h.1 (by simp [ntHasCommitment])
  darwinian_boundary_principle := by
    intro s t
    by_cases h : s = false ∧ t = 0
    · obtain ⟨hs, ht⟩ := h
      subst hs; subst ht
      refine Or.inl ⟨true, ?_, ?_⟩
      · decide
      · simp [ntJudgmentGaps]
    · by_cases hs : s = false <;> by_cases ht : t = 0 <;>
        simp [ntJudgmentGaps, hs, ht, h]
  democracy_is_power := by
    intro s t hc _ _
    cases s
    · exact absurd hc (by simp [ntCollective])
    · trivial
  hegel_theorem := by
    intro _ h; exact h

/-! ## Consistency theorem -/

/-- The axiom set is satisfiable, witnessed clause-by-clause by `nontrivialEnv`. -/
theorem axioms_consistent : Nonempty Env := ⟨nontrivialEnv⟩

/-! ## Nontriviality checks -/

theorem nontrivial_free_exists : Free nontrivialEnv false 1 := by
  refine ⟨?_, ?_, ?_⟩
  · simp [ntCriteriaSound]
  · simp [ntJudgmentGaps]
  · simp [ntUC]

theorem nontrivial_order_exists : Order nontrivialEnv true 0 := by
  constructor
  · simp [ntCriteriaSound]
  · intro σ _ h; cases h

theorem nontrivial_license_exists : License nontrivialEnv false 0 := by
  constructor
  · simp [ntCriteriaSound]
  · intro h
    have := h true (by simp)
    simp [nontrivialEnv, ntVal] at this

theorem nontrivial_democracy_exists : Democracy nontrivialEnv true 0 :=
  ⟨by simp [ntCollective], nontrivial_order_exists⟩

theorem nontrivial_dictatorship_exists : Dictatorship nontrivialEnv false 0 :=
  ⟨by simp [ntIndividual], nontrivial_license_exists⟩

theorem nontrivial_free_not_order :
    ¬ (Free nontrivialEnv false 1 ∧ Order nontrivialEnv false 1) :=
  free_order_exclusive nontrivialEnv false 1

/-- The pseudo-just `false` (claims justice, raises friction vs baseline `true`) is pruned. -/
theorem nontrivial_pseudo_just_pruned : PruneInefficient nontrivialEnv false :=
  ⟨True.intro, ⟨true, by simp [ntSocialCost]⟩⟩

/-- The license state `false @ t = 0` is cut by both the first judgment
(criteria-unsound = 不完备的"正确") and the second (伪自由 = 放任). -/
theorem nontrivial_license_pruned_incorrect :
    PruneIncorrect nontrivialEnv false 0 := nontrivial_license_exists.1
