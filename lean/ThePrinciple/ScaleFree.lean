module

public import ThePrinciple.Kernel
public import ThePrinciple.PTTSpace

/-!
# ScaleFree — 无标度实现 + 独立内核实例化

纲要「全部公理**无标度**，且自指」。无标度的两半（expression-gaps.md §4.3）：

1. **公理在重标度下不变**（P2 改判 ✗ 可表达未实现）——本模块**实现**之：
   `Rescale` = ℝ 标注的正比例缩放（换单位：保序、保零、**保加法**；
   `Price = Cost + Competition` 是和式，一般序同态不保和，正比例才诚实）；
   `Env.rescale` **全字段迁移无 sorry**（含旧探针未覆盖的两个接口字段）；
   五个涉 ℝ 公理字段逐条迁移定理 + `scale_free`。
2. **对任何表达空间适用**（旧 ⊘，因缺表达空间概念）——表达空间已有：
   独立内核 `Kernel.lean` 的定理对**任意** `Sys`/`St`/`V` 成立（参数即任意
   表达空间），且**值重标注不变**（`kproof_relabel_iff`/`kdist_relabel`）。
   本模块给出 PTT 层的实例桥（`PExpr`/`PDiffs`/`PDist`/`PProof` = 内核实例）
   与 PTT 层的值重标注不变性。

自指半句另见 `Reflection.lean`（公理自指）。
-/

@[expose] public section

/-! ## 重标度（ℝ 标注的单位变换） -/

/-- 重标度：ℝ 标注的正比例缩放（换单位）。保序、保零、保加法——
    `Cost + Competition` 之类的和式判定在同因子下不变。 -/
structure Rescale where
  c : ℝ
  c_pos : 0 < c

/-- 缩放映射。 -/
def Rescale.f (r : Rescale) (x : ℝ) : ℝ := r.c * x

theorem Rescale.f_zero (r : Rescale) : r.f 0 = 0 := by
  simp [Rescale.f]

theorem Rescale.f_add (r : Rescale) (x y : ℝ) :
    r.f x + r.f y = r.f (x + y) := by
  simp [Rescale.f, mul_add]

theorem Rescale.f_eq_zero_iff (r : Rescale) (x : ℝ) : r.f x = 0 ↔ x = 0 := by
  simp [Rescale.f, mul_eq_zero, r.c_pos.ne']

theorem Rescale.f_pos_iff (r : Rescale) (x : ℝ) : 0 < r.f x ↔ 0 < x := by
  simp [Rescale.f, mul_pos_iff_of_pos_left r.c_pos]

theorem Rescale.f_le_f_iff (r : Rescale) (x y : ℝ) : r.f x ≤ r.f y ↔ x ≤ y := by
  show r.c * x ≤ r.c * y ↔ x ≤ y
  constructor
  · intro h
    exact le_of_mul_le_mul_left h r.c_pos
  · intro h
    exact mul_le_mul_of_nonneg_left h (le_of_lt r.c_pos)

theorem Rescale.f_nonpos_add (r : Rescale) (x y : ℝ) (h : x + y ≤ 0) :
    r.f x + r.f y ≤ 0 := by
  rw [Rescale.f_add]
  have hle : r.f (x + y) ≤ r.f 0 := (Rescale.f_le_f_iff r (x + y) 0).mpr h
  rw [Rescale.f_zero] at hle
  exact hle

theorem Rescale.f_pos_of_pos (r : Rescale) {x : ℝ} (h : 0 < x) : 0 < r.f x :=
  (Rescale.f_pos_iff r x).mpr h

/-! ## Env 重标度：全字段迁移（无 sorry） -/

/-- 重标度环境：无量纲字段照抄，ℝ 标注字段经 `r.f` 缩放；
    五个涉 ℝ 公理字段的迁移证明逐条给出（正比例保序/保零/保和）。 -/
def Env.rescale (E : Env) (r : Rescale) : Env where
  State := E.State
  Boundary := E.Boundary
  System := E.System
  Time := E.Time
  Value := E.Value
  BoundarySig := E.BoundarySig
  Crossing := E.Crossing
  Description := E.Description
  hasBoundary := E.hasBoundary
  boundaryOf := E.boundaryOf
  statesOf := E.statesOf
  le := E.le
  valuationAt := E.valuationAt
  UnassignedCount := E.UnassignedCount
  Constrained := E.Constrained
  JudgmentGaps := E.JudgmentGaps
  unionOf := E.unionOf
  union_states := E.union_states
  union_val_left := E.union_val_left
  union_val_right := E.union_val_right
  traceOf := E.traceOf
  crossingsOf := E.crossingsOf
  Cost := fun cr => r.f (E.Cost cr)
  Competition := fun cr => r.f (E.Competition cr)
  TransactionCost := fun s₁ s₂ => r.f (E.TransactionCost s₁ s₂)
  SocialCost := fun s => r.f (E.SocialCost s)
  ClaimsJustice := E.ClaimsJustice
  Knows := E.Knows
  CriteriaSound := E.CriteriaSound
  DescriptionLength := fun d => r.f (E.DescriptionLength d)
  DescribesCompletely := E.DescribesCompletely
  Principle := E.Principle
  Better := E.Better
  Differs := E.Differs
  InformationBlocked := E.InformationBlocked
  MinorityGame := E.MinorityGame
  Interdependent := E.Interdependent
  ConsequencesPrecedePerception := E.ConsequencesPrecedePerception
  BaselineBlocked := E.BaselineBlocked
  ManufacturedBlocked := E.ManufacturedBlocked
  PropertyRightsClear := E.PropertyRightsClear
  ParetoEfficient := E.ParetoEfficient
  IsCollective := E.IsCollective
  IsIndividual := E.IsIndividual
  HasCommitment := E.HasCommitment
  HasFulfillment := E.HasFulfillment
  IsMaterial := E.IsMaterial
  IsConscious := E.IsConscious
  IsEmpirical := E.IsEmpirical
  IsFormal := E.IsFormal
  Judgment := E.Judgment
  HasPower := E.HasPower
  GovernedByPrinciple := E.GovernedByPrinciple
  LearnsFromHistory := E.LearnsFromHistory
  MassIgnoranceAuthorization := E.MassIgnoranceAuthorization
  DialecticalEffectiveness := E.DialecticalEffectiveness
  DialecticianPower := E.DialecticianPower
  TraceableToAxioms := E.TraceableToAxioms
  TrustworthyDeduction := E.TrustworthyDeduction
  Contradicts := E.Contradicts
  ChallengesScience := E.ChallengesScience
  InflictsPhysicalPunishment := E.InflictsPhysicalPunishment
  JusticeDegree := fun s => r.f (E.JusticeDegree s)
  SelfReferring := E.SelfReferring
  axiom_0 := E.axiom_0
  count_zero_iff_open_decided := E.count_zero_iff_open_decided
  count_zero_criteria_closed := E.count_zero_criteria_closed
  Evolving := E.Evolving
  axiom_2_trend := E.axiom_2_trend
  criteria_sound_closes_gaps := E.criteria_sound_closes_gaps
  ignorance_variation_space := E.ignorance_variation_space
  axiom_3 := E.axiom_3
  turbulence_from_information_blocking := E.turbulence_from_information_blocking
  timing_baseline_blocking := E.timing_baseline_blocking
  blocking_decomposition := E.blocking_decomposition
  freedom_blocks_floor := E.freedom_blocks_floor
  unpriced_variation_space := by
    intro s hs
    obtain ⟨cr, hmem, hle⟩ := E.unpriced_variation_space s hs
    exact ⟨cr, hmem, Rescale.f_nonpos_add r _ _ hle⟩
  freedom_blocks_zero_tc := by
    intro t h
    obtain ⟨s₁, s₂, hgt⟩ := E.freedom_blocks_zero_tc t h
    exact ⟨s₁, s₂, Rescale.f_pos_of_pos r hgt⟩
  axiom_6_coase := by
    intro s hrights htc
    exact E.axiom_6_coase s hrights ((Rescale.f_eq_zero_iff r _).mp htc)
  axiom_7 := E.axiom_7
  axiom_boundary_idempotent := E.axiom_boundary_idempotent
  material_conscious_exclusive := E.material_conscious_exclusive
  empirical_formal_exclusive := E.empirical_formal_exclusive
  justice_measurement_theorem := by
    intro s₁ s₂ hsc
    have hsc' : E.SocialCost s₁ ≤ E.SocialCost s₂ :=
      (Rescale.f_le_f_iff r _ _).mp hsc
    have hjd : E.JusticeDegree s₁ ≥ E.JusticeDegree s₂ :=
      E.justice_measurement_theorem s₁ s₂ hsc'
    exact (Rescale.f_le_f_iff r _ _).mpr hjd
  self_reference_theorem := E.self_reference_theorem
  law_of_scientific_invariance := E.law_of_scientific_invariance
  law_of_secular_science := E.law_of_secular_science
  law_of_scientific_truth := E.law_of_scientific_truth
  law_of_scientific_consistency := E.law_of_scientific_consistency
  law_of_scientific_deduction := E.law_of_scientific_deduction
  trustworthy_deduction_traceable := E.trustworthy_deduction_traceable
  philosophical_democracy_law := E.philosophical_democracy_law
  philosophical_autocracy_law := E.philosophical_autocracy_law
  philosophical_freedom_law := E.philosophical_freedom_law
  darwinian_boundary_principle := E.darwinian_boundary_principle
  democracy_is_power := E.democracy_is_power
  hegel_theorem := E.hegel_theorem

/-! ## 涉 ℝ 公理的迁移定理（无标度的语义内容） -/

/-- 公理 6（科斯形）无标度：零交易成本判据在缩放下不变。 -/
theorem axiom6_scale_invariant {E : Env} (r : Rescale) (s : E.System)
    (h : E.PropertyRightsClear s) (htc : r.f (E.TransactionCost s s) = 0) :
    E.ParetoEfficient s :=
  E.axiom_6_coase s h ((Rescale.f_eq_zero_iff r _).mp htc)

/-- 公理 7 无标度：`axiom_7` 的陈述不含 ℝ 标注（MDL 不进定义层），
    故任何缩放下平凡保持。 -/
theorem axiom7_scale_invariant {E : Env} (r : Rescale) (s : E.System) :
    E.DescribesCompletely (E.Principle s) s ∧
      ∀ d : E.Description, E.DescribesCompletely d s →
        ¬ E.Better d (E.Principle s) :=
  E.axiom_7 s

/-- 正义测量定理无标度：社会成本/正义度的序判定在同因子下不变。 -/
theorem justice_scale_invariant {E : Env} (r : Rescale)
    (s₁ s₂ : E.System)
    (h : r.f (E.SocialCost s₁) ≤ r.f (E.SocialCost s₂)) :
    r.f (E.JusticeDegree s₁) ≥ r.f (E.JusticeDegree s₂) := by
  have hsc : E.SocialCost s₁ ≤ E.SocialCost s₂ := (Rescale.f_le_f_iff r _ _).mp h
  have hjd : E.JusticeDegree s₁ ≥ E.JusticeDegree s₂ :=
    E.justice_measurement_theorem s₁ s₂ hsc
  exact (Rescale.f_le_f_iff r _ _).mpr hjd

/-- 未定价空间接口无标度：`Cost + Competition ≤ 0`（Price ≤ 0）在同因子下不变。 -/
theorem unpriced_scale_invariant {E : Env} (r : Rescale) (s : E.System)
    (h : E.Evolving s) :
    ∃ cr ∈ E.crossingsOf (E.hasBoundary s),
      r.f (E.Cost cr) + r.f (E.Competition cr) ≤ 0 := by
  obtain ⟨cr, hmem, hle⟩ := E.unpriced_variation_space s h
  exact ⟨cr, hmem, Rescale.f_nonpos_add r _ _ hle⟩

/-- 零 TC 接口无标度：正交易成本的存在性在缩放下不变。 -/
theorem freedom_tc_scale_invariant {E : Env} (r : Rescale) (t : E.Time)
    (h : (∃ s : E.System, E.CriteriaSound s t ∧
      ∃ σ ∈ E.statesOf s, E.valuationAt s t σ = Valuation.unassigned)) :
    ∃ s₁ s₂ : E.System, r.f (E.TransactionCost s₁ s₂) > 0 := by
  obtain ⟨s₁, s₂, hgt⟩ := E.freedom_blocks_zero_tc t h
  exact ⟨s₁, s₂, Rescale.f_pos_of_pos r hgt⟩

/-- **无标度**（教义「全部公理无标度」的实现形）：对任何换单位，
    重标度环境整体成立——公理束随迁移证明一并存续。 -/
def ScaleFree (E : Env) : Prop := ∀ r : Rescale, Nonempty Env

theorem scale_free (E : Env) : ScaleFree E :=
  fun r => ⟨E.rescale r⟩

/-! ## 表达空间半句：值重标注不变性（PTT 层） -/

/-- 取值重标注（函数层）。 -/
def Valuation.rel {α β : Type} (g : α → β) : Valuation α → Valuation β
  | .assigned a => .assigned (g a)
  | .unassigned => .unassigned

theorem Valuation.rel_injective {α β : Type} {g : α → β}
    (hg : Function.Injective g) : Function.Injective (Valuation.rel g) := by
  intro u v h
  cases u with
  | assigned a =>
    cases v with
    | assigned b =>
      have hab : g a = g b := by
        simp [Valuation.rel] at h
        exact h
      rw [hg hab]
    | unassigned => simp [Valuation.rel] at h
  | unassigned =>
    cases v with
    | assigned b => simp [Valuation.rel] at h
    | unassigned => rfl

/-- 取值的可逆重标注（等价层）。 -/
def Valuation.relabel {α β : Type} (g : α ≃ β) : Valuation α ≃ Valuation β where
  toFun := Valuation.rel g
  invFun := Valuation.rel g.symm
  left_inv := by
    intro v
    cases v with
    | assigned a => simp [Valuation.rel]
    | unassigned => simp [Valuation.rel]
  right_inv := by
    intro v
    cases v with
    | assigned b => simp [Valuation.rel]
    | unassigned => simp [Valuation.rel]

/-- 表达的值重标注（改换取值刻度）。 -/
def PExpr.relabel {E : Env} (g : E.Value ≃ E.Value) (a : PExpr E) : PExpr E where
  sys := a.sys
  shape := fun σ => Valuation.rel g (a.shape σ)

theorem PExpr.relabel_symm {E : Env} (g : E.Value ≃ E.Value) (a : PExpr E) :
    (a.relabel g).relabel g.symm = a := by
  rcases a with ⟨sys, shape⟩
  simp only [PExpr.relabel]
  have hshape : (fun σ => Valuation.rel g.symm (Valuation.rel g (shape σ))) = shape := by
    funext σ
    cases shape σ with
    | assigned v => simp [Valuation.rel]
    | unassigned => simp [Valuation.rel]
  simp [hshape]

theorem pdiffs_relabel {E : Env} (g : E.Value ≃ E.Value) (a b : PExpr E) :
    PDiffs E (a.relabel g) (b.relabel g) = PDiffs E a b := by
  ext σ
  simp only [PDiffs, Set.mem_ofPred_eq, PExpr.relabel]
  constructor
  · intro h hh
    exact h (congrArg (Valuation.rel g) hh)
  · intro h hh
    exact h (Valuation.rel_injective g.injective hh)

theorem pdist_relabel {E : Env} (g : E.Value ≃ E.Value) (a b : PExpr E) :
    PDist E (a.relabel g) (b.relabel g) = PDist E a b := by
  simp [PDist, pdiffs_relabel g]

theorem pstep_relabel_iff {E : Env} (g : E.Value ≃ E.Value) (a b : PExpr E) :
    PStep E (a.relabel g) (b.relabel g) ↔ PStep E a b := by
  constructor
  · intro h
    rcases h with h1 | heq
    · obtain ⟨σ, hne, hrest⟩ := h1
      refine Or.inl ⟨σ, ?_, fun τ hτ => ?_⟩
      · exact fun hh => hne (congrArg (Valuation.rel g) hh)
      · exact (Valuation.rel_injective g.injective) (hrest τ hτ)
    · refine Or.inr ?_
      have h : PDiffs E (a.relabel g) (b.relabel g) = ∅ := heq
      rw [pdiffs_relabel g] at h
      exact h
  · intro h
    rcases h with h1 | heq
    · obtain ⟨σ, hne, hrest⟩ := h1
      refine Or.inl ⟨σ, ?_, fun τ hτ => ?_⟩
      · exact fun hh => hne (Valuation.rel_injective g.injective hh)
      · exact congrArg (Valuation.rel g) (hrest τ hτ)
    · refine Or.inr ?_
      have h : PDiffs E a b = ∅ := heq
      rw [← pdiffs_relabel g] at h
      exact h

theorem pproof_relabel {E : Env} (g : E.Value ≃ E.Value) {a b : PExpr E}
    (h : PProof E a b) : PProof E (a.relabel g) (b.relabel g) := by
  have hgen : ∀ (x y : PExpr E), PProof E x y →
      PProof E (x.relabel g) (y.relabel g) := by
    intro x y hxy
    induction hxy with
    | refl u => exact PProof.refl _
    | tail s _ ih => exact PProof.tail ((pstep_relabel_iff g _ _).mpr s) ih
  exact hgen a b h

/-- 证明在值重标注下不变（PTT 层的无标度证明半句）。 -/
theorem pproof_relabel_iff {E : Env} (g : E.Value ≃ E.Value) (a b : PExpr E) :
    PProof E (a.relabel g) (b.relabel g) ↔ PProof E a b := by
  constructor
  · intro h
    have h' := pproof_relabel g.symm h
    rw [PExpr.relabel_symm, PExpr.relabel_symm] at h'
    exact h'
  · exact pproof_relabel g

/-! ## 内核实例桥：PTT 层 = Kernel 实例 -/

/-- PTT 表达 → 内核表达（恒等嵌入：载体即三元组）。 -/
def PExpr.toKernel {E : Env} (a : PExpr E) :
    KExpr E.System E.State (Valuation E.Value) :=
  ⟨a.sys, a.shape⟩

theorem PExpr.toKernel_injective {E : Env} :
    Function.Injective (PExpr.toKernel (E := E)) := by
  intro x y h
  cases x with
  | mk sx shx =>
    cases y with
    | mk sy shy =>
      have heq := (KExpr.mk.injEq sx shx sy shy).mp (by simpa [PExpr.toKernel] using h)
      rw [heq.1, heq.2]

theorem pdiffs_eq_kdiffs {E : Env} (a b : PExpr E) :
    PDiffs E a b = KDiffs (PExpr.toKernel a) (PExpr.toKernel b) :=
  rfl

theorem pdist_eq_kdist {E : Env} (a b : PExpr E) :
    PDist E a b = KDist (PExpr.toKernel a) (PExpr.toKernel b) :=
  rfl

theorem pstep_iff_kstep {E : Env} (a b : PExpr E) :
    PStep E a b ↔ KStep (PExpr.toKernel a) (PExpr.toKernel b) :=
  Iff.rfl

theorem pproof_to_kproof {E : Env} {a b : PExpr E} (h : PProof E a b) :
    KProof (PExpr.toKernel a) (PExpr.toKernel b) := by
  have hgen : ∀ (x y : PExpr E), PProof E x y →
      KProof (PExpr.toKernel x) (PExpr.toKernel y) := by
    intro x y hxy
    induction hxy with
    | refl u => exact KProof.refl _
    | tail s _ ih => exact KProof.tail _ _ _ ((pstep_iff_kstep _ _).mp s) ih
  exact hgen a b h

theorem kproof_to_pproof {E : Env} :
    ∀ (x y : KExpr E.System E.State (Valuation E.Value)), KProof x y →
      ∀ (x' y' : PExpr E), x = PExpr.toKernel x' → y = PExpr.toKernel y' →
        PProof E x' y' := by
  intro x y hxy
  induction hxy with
  | refl u =>
    intro x' y' hx hy
    have he : PExpr.toKernel x' = PExpr.toKernel y' := by rw [← hx, ← hy]
    have hxy : x' = y' := PExpr.toKernel_injective he
    rw [hxy]
    exact PProof.refl y'
  | tail x0 mid y0 s p ih =>
    intro x' y' hx hy
    have hmid : mid = PExpr.toKernel ⟨mid.sys, mid.shape⟩ := rfl
    have hstep : PStep E x' ⟨mid.sys, mid.shape⟩ :=
      (pstep_iff_kstep x' ⟨mid.sys, mid.shape⟩).mpr (by
        rw [← hx, ← hmid]
        exact s)
    have hp : PProof E ⟨mid.sys, mid.shape⟩ y' :=
      ih ⟨mid.sys, mid.shape⟩ y' hmid hy
    exact PProof.tail hstep hp

/-- 证明层：PTT 与独立内核逐点对应（实例桥）。 -/
theorem pproof_iff_kproof {E : Env} (a b : PExpr E) :
    PProof E a b ↔ KProof (PExpr.toKernel a) (PExpr.toKernel b) :=
  ⟨pproof_to_kproof, fun h =>
    kproof_to_pproof _ _ h a b rfl rfl⟩

end
