module

public import Mathlib.Basic.Real.Basic
public import Mathlib.Data.Set.Basic
public import Mathlib.Data.Nat.Basic

/-!
# The Principle — Basic layer

`Valuation` and the full environment `Env`: data carriers + axiom constraints.
All downstream modules (quadruples, justice, pruning, models, Gödel framework) depend on this module.
-/

@[expose] public section

inductive Valuation (α : Type) where
  | assigned : α → Valuation α
  | unassigned : Valuation α

/-- The full environment: data carriers + axiom constraints. -/
structure Env where
  State : Type
  Boundary : Type
  System : Type
  Time : Type
  Value : Type
  BoundarySig : Type
  Crossing : Type
  Description : Type

  hasBoundary : System → Boundary
  boundaryOf : Boundary → Boundary
  statesOf : System → Set State
  le : Time → Time → Prop
  valuationAt : System → Time → State → Valuation Value
  /-- 开放区未定数 (open-region undecided count, the-4th-axiom.md §七
      「闭合判据，开放状态」): unassigned states in the OPEN region
      (`¬ Constrained`) — the ignorance degree proper: 「判据正确的前提下，
      还开放着什么」. 与 `JudgmentGaps`（约束区未定数）构成两区域分离计数：
      全未定 = 约束区缺口 + 开放区未定. Zero ↔ 开放区已定. -/
  UnassignedCount : System → Time → ℕ
  /-- 约束区 (constraint region, the-4th-axiom.md §七「闭合判据，开放状态」):
      state σ is covered by the constraints at t — judgment-needed (判断所需).
      The open region is `¬ Constrained` (未约束状态 = 无知 = 意义的自由). -/
  Constrained : System → Time → State → Prop
  /-- 判断所需缺口 (judgment gaps): unassigned states within the constraint
      region — the completeness trend's measure (完备闭合判据). -/
  JudgmentGaps : System → Time → ℕ
  /-- 系统级并 (system-level union): the carrier of two systems' combined
      knowledge — superposition of extractions at system level
      (叠加定理的系统级形). -/
  unionOf : System → System → System
  /-- The union's state space is the union of the components'. -/
  union_states : ∀ s₁ s₂ : System,
    statesOf (unionOf s₁ s₂) = statesOf s₁ ∪ statesOf s₂
  /-- The union's valuation is left-biased: the first component's states take
      its values, the rest take the second's. -/
  union_val_left : ∀ (s₁ s₂ : System) (t : Time) (σ : State),
    σ ∈ statesOf s₁ → valuationAt (unionOf s₁ s₂) t σ = valuationAt s₁ t σ
  union_val_right : ∀ (s₁ s₂ : System) (t : Time) (σ : State),
    σ ∉ statesOf s₁ → valuationAt (unionOf s₁ s₂) t σ = valuationAt s₂ t σ
  traceOf : Boundary → Time → BoundarySig
  crossingsOf : Boundary → Set Crossing
  Cost : Crossing → ℝ
  Competition : Crossing → ℝ
  TransactionCost : System → System → ℝ
  /-- Aggregate transaction cost of a society (the "social friction"). -/
  SocialCost : System → ℝ
  /-- The system claims to be just. -/
  ClaimsJustice : System → Prop
  Knows : System → Time → State → Prop
  /-- Criteria soundness (判据正确 = 完备, axioms 0+1): the boundary is
      correctly drawn and the constraints are correctly expressed —
      the judgment-needed is fully expressed. This is the "correct" axis
      of the epistemic quadruple, NOT state-decidedness (see `Decided`). -/
  CriteriaSound : System → Time → Prop
  DescriptionLength : Description → ℝ
  DescribesCompletely : Description → System → Prop
  Principle : System → Description
  /-- 比对程序的判定（the-7th-axiom.md §三/§四）：`Better d d′` = d 优于 d′。
      优于/劣于是**标注**（工程层比较：简洁/覆盖/承诺兑现），供排序比对；
      判据在定义层（`axiom_7` 的不可改进性），不由标注定义。 -/
  Better : Description → Description → Prop
  Differs : State → State → Prop
  InformationBlocked : System → Time → Prop
  MinorityGame : System → Prop
  /-- 策略相互依赖: each agent's optimum depends on others' choices
      (依赖定博弈). -/
  Interdependent : System → Prop
  /-- 后果先于感知: others' consequences land before their perception
      (game-ness half 2; 时序定动荡 — the irreducibility of turbulence). -/
  ConsequencesPrecedePerception : System → Prop
  /-- 基线阻塞: structural blocking inherent in the game timing (irreducible). -/
  BaselineBlocked : System → Time → Prop
  /-- 制造性阻塞: manufactured blocking (withholding etc.), engineerable. -/
  ManufacturedBlocked : System → Time → Prop
  PropertyRightsClear : System → Prop
  ParetoEfficient : System → Prop
  IsCollective : System → Prop
  IsIndividual : System → Prop
  HasCommitment : System → Prop
  HasFulfillment : System → Prop
  IsMaterial : System → Prop
  IsConscious : System → Prop
  IsEmpirical : System → Prop
  IsFormal : System → Prop
  Judgment : System → System → Prop
  HasPower : System → Prop
  GovernedByPrinciple : System → Time → Prop
  LearnsFromHistory : System → Prop
  MassIgnoranceAuthorization : System → Prop
  DialecticalEffectiveness : System → Prop
  DialecticianPower : System → Prop
  TraceableToAxioms : System → Prop
  TrustworthyDeduction : System → Prop
  Contradicts : System → System → Prop
  ChallengesScience : System → System → Prop
  InflictsPhysicalPunishment : System → System → Prop
  JusticeDegree : System → ℝ
  SelfReferring : System → Prop

  /- Axiom 0: to exist is to differ. Direction per the text: difference is
      primary — distinguishable states give rise to a boundary. -/
  axiom_0 : ∀ (s : System),
    (∃ σ τ : State, σ ∈ statesOf s ∧ τ ∈ statesOf s ∧ Differs σ τ) →
      Nonempty Boundary
  /- 开放区计数桥（两区域分离计数的开放半句）：开放区未定数为零
     ↔ 开放区（`¬ Constrained`）内边界状态皆已定。约束区半句见
     `count_zero_criteria_closed`。全已定（`Decided`）= 两区同时闭合。 -/
  count_zero_iff_open_decided : ∀ (s : System) (t : Time),
    UnassignedCount s t = 0 ↔
      ∀ σ ∈ statesOf s, ¬ Constrained s t σ →
        valuationAt s t σ ≠ Valuation.unassigned
  /- The judgment-gap count bridge: gaps are zero iff every constrained state
     within the boundary is decided — the criteria are closed (完备闭合判据).
     两区域分离计数：约束区与开放区的计数桥同以 `statesOf` 为域。 -/
  count_zero_criteria_closed : ∀ (s : System) (t : Time),
    JudgmentGaps s t = 0 ↔
      ∀ σ ∈ statesOf s, Constrained s t σ →
        valuationAt s t σ ≠ Valuation.unassigned
  /- Axiom 2: things tend toward advantage (事物趋优势, outline).
     Two timescales: short-term behavior tends toward advantage (local
     selection / competitiveness); long-term it aggregates into a
     statistical trend toward completeness (事物趋完备, the-2nd-axiom.md).
     This field states the long-term half — via the two-region split
     (the-4th-axiom.md §七「闭合判据，开放状态」): the trend closes the
     JUDGMENT GAPS (the constraint region), it does NOT demand total
     determination. Per the text, a single trajectory need not be monotone;
     the trend applies to evolving systems only (copyable / mutable /
     selective). -/
  Evolving : System → Prop
  axiom_2_trend : ∀ (s : System), Evolving s →
    ∀ (n : ℕ), ∃ t : Time, JudgmentGaps s t ≤ n
  /- 判据正确 ⇒ 判断所需已表达 (the-4th-axiom.md §三/§七): sound criteria
     mean the constraints are correctly expressed — the judgment-needed is
     fully expressed, so the gaps are closed. One direction only: closed gaps
     do not by themselves make the criteria sound (the boundary must also be
     correctly drawn, axiom 0's part). -/
  criteria_sound_closes_gaps : ∀ (s : System) (t : Time),
    CriteriaSound s t → JudgmentGaps s t = 0
  /- Axiom 2 ↔ 4 interface (the-4th-axiom.md §七/§八): 无知是变异空间 /
     完备的结构必须保留足够的自由 — ignorance is the raw material of
     evolution; zero ignorance (open region fully determined) exhausts
     variation and stagnates evolution. Contrapositive, strengthened to the
     retention form: an evolving system has ignorance at EVERY moment.
     两区域分离计数下 `UnassignedCount` 即开放区未定数——本字段字面即
     「保留足够的自由」：演化系统的开放区每时保留未定状态。 -/
  ignorance_variation_space : ∀ (s : System), Evolving s →
    ∀ (t : Time), UnassignedCount s t > 0
  /- Axiom 3: games are turbulence (博弈即动荡). Structural form: interdependent
     multi-agent decision-making with consequences preceding perception
     (博弈 = 相互依赖 + 后果先于感知) produces persistent churn of the
     boundary trace (动荡 = 失败协调的持续翻动). Three components per the
     text: 依赖定博弈, 时序定动荡, 异利定幅度 (magnitude is engineering
     layer, not encoded). Prediction layer has three timescales —
     short-term predictable in a finite window / long-term prediction
     reflexively fails / statistical regularity at group level — not encoded. -/
  axiom_3 : ∀ (s : System),
    Interdependent s ∧ ConsequencesPrecedePerception s →
      ∀ (t₁ t₂ : Time), t₁ ≠ t₂ →
        traceOf (hasBoundary s) t₁ ≠ traceOf (hasBoundary s) t₂
  /- Axiom 3 (theorem form, 博弈定理): turbulence originates from information
     blocking. Quantifier guard `t₁ ≠ t₂` is required: turbulence is trace
     change across time; without the guard the statement forces
     `trace t ≠ trace t` and collapses to forbidding blocking ∧ minority-game
     outright — the old encoding was vacuous in every model. -/
  turbulence_from_information_blocking :
    ∀ (s : System) (t₁ t₂ : Time),
      InformationBlocked s t₁ → MinorityGame s → t₁ ≠ t₂ →
        traceOf (hasBoundary s) t₁ ≠ traceOf (hasBoundary s) t₂
  /- 基线阻塞内在于博弈定义: consequences preceding perception is itself
     baseline blocking (irreducible). Manufactured blocking (withholding
     etc.) stacks on top and is engineerable. -/
  timing_baseline_blocking : ∀ (s : System),
    ConsequencesPrecedePerception s → ∀ (t : Time), BaselineBlocked s t
  blocking_decomposition : ∀ (s : System) (t : Time),
    InformationBlocked s t ↔ BaselineBlocked s t ∨ ManufacturedBlocked s t
  /- Axiom 3 ↔ 4 interface (the-4th-axiom.md §八): 自由使阻塞不可归零 —
     another agent's free choices are necessarily invisible (that is their
     freedom, not withholding), so the blocking floor is held up by freedom.
     Binary shadow of 零动荡 = 零自由 = 全知死寂 (with the degree equality
     deferred to the engineering layer). -/
  freedom_blocks_floor : ∀ (t : Time),
    (∃ s : System, CriteriaSound s t ∧
      ∃ σ ∈ statesOf s, valuationAt s t σ = Valuation.unassigned) →
    ∃ s' : System, InformationBlocked s' t
  /- Axiom 4 ↔ 5 interface (the-5th-axiom.md §八): 未定价空间 = 意义的自由 —
     unpriced space is the meaning-layer freedom (source of creativity);
     if everything is priced, the expression space rigidifies
     (同「水至清则无鱼」). Contrapositive shadow: an evolving system retains
     unpriced crossings. "Unpriced" is `Price ≤ 0`, i.e. `¬ Meaning`
     (Price := Cost + Competition, Meaning := Price > 0, Quadruples.lean). -/
  unpriced_variation_space : ∀ (s : System), Evolving s →
    ∃ cr ∈ crossingsOf (hasBoundary s), Cost cr + Competition cr ≤ 0
  /- Axiom 4 ↔ 6 interface (the-6th-axiom.md 注 2): 零交易成本 = 零自由 —
     frictionless negotiation makes intentions fully visible (omniscience),
     the outcome unique, and the ignorance degree collapse to zero. Same type
     as 零动荡 = 零自由. Contrapositive shadow: freedom holds the TC floor up
     (the real target is 可行下界, not zero). -/
  freedom_blocks_zero_tc : ∀ (t : Time),
    (∃ s : System, CriteriaSound s t ∧
      ∃ σ ∈ statesOf s, valuationAt s t σ = Valuation.unassigned) →
    ∃ s₁ s₂ : System, TransactionCost s₁ s₂ > 0
  /- Axiom 6 (source-theorem form, 科斯定理): clear rights + zero TC →
     Pareto efficient. Per the-6th-axiom.md §六 this is the idealized
     zero-TC clause (「被理论现实 DDoS」，判为理想化、非设计目标); the
     working content is the second corollary — justice is friction-lowering —
     carried by the `Just` definition (Justice.lean). -/
  axiom_6_coase : ∀ s : System,
    PropertyRightsClear s → TransactionCost s s = 0 → ParetoEfficient s
  /- Axiom 7: the principle is optimality (原理即最优). Definition layer
     (the-7th-axiom.md §三, 注 3): 最优 = 完备约束下的不可改进性 — two
     steps, not invertible (两步不可倒置): first judge correct (completeness),
     then compare (no better within the correct set). MDL / description length
     is the engineering-layer annotation (注 2/3: 不得进定义层 — 最优不是
     O 值的极值; λ 是任意权衡参数), it sources the comparison procedure
     (`Better`) but does not define optimality. -/
  axiom_7 : ∀ s : System,
    DescribesCompletely (Principle s) s ∧
      ∀ d : Description, DescribesCompletely d s →
        ¬ Better d (Principle s)
  /- Boundary idempotence -/
  axiom_boundary_idempotent : ∀ b : Boundary,
    boundaryOf (boundaryOf b) = boundaryOf b
  /- Quadruple mutual exclusion: material/conscious -/
  material_conscious_exclusive :
    ∀ s : System, ¬ (IsMaterial s ∧ IsConscious s)
  /- Quadruple mutual exclusion: empirical/formal -/
  empirical_formal_exclusive :
    ∀ s : System, ¬ (IsEmpirical s ∧ IsFormal s)
  /- Justice measurement (正义测量定理): 社会的正义度反比于社会交易成本 —
     the society with lower social friction has the higher justice degree.
     Justice is a category; the degree is the engineering-layer annotation
     (TC comparison, relative to boundary B — 边界即尺度). -/
  justice_measurement_theorem :
    ∀ s₁ s₂ : System,
      SocialCost s₁ ≤ SocialCost s₂ →
        JusticeDegree s₁ ≥ JusticeDegree s₂
  /- Self-reference must be complete (自指必须完备): a self-referring system's
      criteria are sound at every time. No state-decidedness is demanded —
      a self-referring system may keep undecided states (freedom). -/
  self_reference_theorem :
    ∀ s : System, SelfReferring s → ∀ t : Time, CriteriaSound s t
  /- 科学永恒定律 (outline): 科学原理不得变化 — science is invariant
     (criteria and valuations do not drift across time). -/
  law_of_scientific_invariance :
    ∀ s : System, HasCommitment s → HasFulfillment s →
      ∀ t₁ t₂ : Time, ∀ σ ∈ statesOf s,
        valuationAt s t₁ σ = valuationAt s t₂ σ
  /- 科学世俗定律 (outline): 科学原理不直接惩罚非科学人士及行为 —
     secular science: no direct punishment. -/
  law_of_secular_science :
    ∀ s target : System, HasCommitment s → HasFulfillment s →
      ¬ InflictsPhysicalPunishment s target
  /- 科学真理定律 (outline): 科学原理必须绝对正确 — science is absolutely
     correct (criteria sound at every time; the absoluteness is structural:
     the statement conditions on no knower). -/
  law_of_scientific_truth :
    ∀ (s : System) (t : Time), HasCommitment s → HasFulfillment s →
      CriteriaSound s t
  /- 科学体系定律 (outline): 任何科学原理不得反对自身，也不得反对任何其他
     科学原理 — no contradiction among science (self included). -/
  law_of_scientific_consistency :
    ∀ s s' : System, HasCommitment s → HasFulfillment s →
      HasCommitment s' → HasFulfillment s' → ¬ Contradicts s s'
  /- 科学演绎定律 (outline): 不得以非科学演绎挑战科学 — non-science deduction
     cannot challenge science (the internal counterexample channel stays open:
     science may challenge science). -/
  law_of_scientific_deduction :
    ∀ s target : System, ¬ (HasCommitment s ∧ HasFulfillment s) →
      HasCommitment target → HasFulfillment target → ¬ ChallengesScience s target
  /- 可信任的演绎必须基于公理 (outline): trustworthy deduction must be
     traceable to explicit, stable basic principles. -/
  trustworthy_deduction_traceable :
    ∀ s : System, TrustworthyDeduction s → TraceableToAxioms s
  /- 爱智慧民主定理 (outline): 哲学合法性来自大众愚昧的授权. -/
  philosophical_democracy_law :
    ∀ s : System, (¬ HasCommitment s ∧ ¬ HasFulfillment s) →
      MassIgnoranceAuthorization s
  /- 爱智慧专制定理 (outline): 辩证法的有效性源自辩证者的权势. -/
  philosophical_autocracy_law :
    ∀ s : System, DialecticalEffectiveness s ↔ DialecticianPower s
  /- 爱智慧自由定理 (outline): 哲学没有对错 — philosophy receives no
     correctness verdict (outside the judgment jurisdiction). -/
  philosophical_freedom_law :
    ∀ (j s : System), (¬ HasCommitment s ∧ ¬ HasFulfillment s) → ¬ Judgment j s
  /- 达尔文边界原理 (outline): 调整事物边界，是向完备演进的有效手段 —
     either a different-boundary system has strictly fewer judgment gaps,
     or the gaps are already closed. Two-region measure. -/
  darwinian_boundary_principle :
    ∀ (s : System) (t : Time),
      (∃ s' : System, hasBoundary s' ≠ hasBoundary s ∧
        JudgmentGaps s' t < JudgmentGaps s t) ∨ JudgmentGaps s t = 0
  /- 民主定理 (outline): 虽然权势未必民主（如：学术），但民主就是权势 —
     democracy is power (the converse fails; power need not be democratic).
     Democracy is spelled out via its Env-level components (collective +
     criteria sound + both regions closed) since `Order`/`Decided` are
     downstream defs. 全已定 = 约束区闭合 ∧ 开放区闭合（两区域分离计数）. -/
  democracy_is_power :
    ∀ (s : System) (t : Time), IsCollective s → CriteriaSound s t →
      JudgmentGaps s t = 0 ∧ UnassignedCount s t = 0 → HasPower s
  /- 黑格尔定理 (outline): 人类从历史中学到的唯一教训，就是没有从历史中
     吸取到任何教训 — no system learns from history (the Hegel DDoS on the
     cost-decreasing trend; attacks slow the trend, they do not refute it).
     Doctrinally a theorem (1); formalized as a law-layer field per the
     theorem-layer convention (love-wisdom laws), both models satisfy it. -/
  hegel_theorem : ∀ s : System, ¬ LearnsFromHistory s

variable (E : Env)

/-- Decided: every state within the boundary has a value — the "known/decided"
    pole of the epistemic quadruple's second axis (无知度 = 0). This is a
    state-decision criterion, NOT "correctness"; the "correct" axis is
    `CriteriaSound` (判据正确 = 完备). -/
def Decided (s : E.System) (t : E.Time) : Prop :=
  ∀ σ ∈ E.statesOf s, E.valuationAt s t σ ≠ Valuation.unassigned
