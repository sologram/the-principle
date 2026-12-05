module

public import ThePrinciple.Epistemic

/-!
# Quadruples and concept definitions

Cultural-practice quadruple (science/philosophy/religion/engineering),
scientific quadruple, democratic quadruple, truth-goodness-beauty,
subjective/objective, credit and nonexistence, turbulence, meaning.
-/

@[expose] public section
variable (E : Env)

/-! ### Cultural-practice quadruple -/

def Science (s : E.System) : Prop := E.HasCommitment s ∧ E.HasFulfillment s
def Religion (s : E.System) : Prop := E.HasCommitment s ∧ ¬ E.HasFulfillment s
def Engineering (s : E.System) : Prop := ¬ E.HasCommitment s ∧ E.HasFulfillment s
def Philosophy (s : E.System) : Prop := ¬ E.HasCommitment s ∧ ¬ E.HasFulfillment s

theorem science_religion_exclusive (s : E.System) : ¬ (Science E s ∧ Religion E s) := by
  intro ⟨⟨_, hf⟩, ⟨_, hnf⟩⟩; exact hnf hf

theorem science_engineering_exclusive (s : E.System) : ¬ (Science E s ∧ Engineering E s) := by
  intro ⟨⟨hc, _⟩, ⟨hnc, _⟩⟩; exact hnc hc

theorem science_philosophy_exclusive (s : E.System) : ¬ (Science E s ∧ Philosophy E s) := by
  intro ⟨⟨hc, _⟩, ⟨hnc, _⟩⟩; exact hnc hc

/-! ### Scientific quadruple -/

def NaturalScience (s : E.System) : Prop := E.IsMaterial s ∧ E.IsEmpirical s
def SocialScience (s : E.System) : Prop := E.IsConscious s ∧ E.IsEmpirical s
def Mathematics (s : E.System) : Prop := E.IsMaterial s ∧ E.IsFormal s
def MetaScience (s : E.System) : Prop := E.IsConscious s ∧ E.IsFormal s

theorem natural_social_exclusive (s : E.System) :
    ¬ (NaturalScience E s ∧ SocialScience E s) := by
  intro ⟨⟨hm, _⟩, ⟨hc, _⟩⟩
  exact E.material_conscious_exclusive s ⟨hm, hc⟩

theorem math_meta_exclusive (s : E.System) :
    ¬ (Mathematics E s ∧ MetaScience E s) := by
  intro ⟨⟨hm, _⟩, ⟨hc, _⟩⟩
  exact E.material_conscious_exclusive s ⟨hm, hc⟩

theorem natural_math_exclusive (s : E.System) :
    ¬ (NaturalScience E s ∧ Mathematics E s) := by
  intro ⟨⟨_, he⟩, ⟨_, hf⟩⟩
  exact E.empirical_formal_exclusive s ⟨he, hf⟩

theorem social_meta_exclusive (s : E.System) :
    ¬ (SocialScience E s ∧ MetaScience E s) := by
  intro ⟨⟨_, he⟩, ⟨_, hf⟩⟩
  exact E.empirical_formal_exclusive s ⟨he, hf⟩

/-! ### Democratic quadruple -/

def Democracy (s : E.System) (t : E.Time) : Prop :=
  E.IsCollective s ∧ Order E s t
def Populism (s : E.System) (t : E.Time) : Prop :=
  E.IsCollective s ∧ License E s t
def Autocracy (s : E.System) (t : E.Time) : Prop :=
  E.IsIndividual s ∧ Order E s t
def Dictatorship (s : E.System) (t : E.Time) : Prop :=
  E.IsIndividual s ∧ License E s t

/-! ### Truth, goodness, beauty (simplified) -/

/-- 真 = 正确即完备 (axiom 1): criteria sound. -/
def Truthful (s : E.System) (t : E.Time) : Prop := E.CriteriaSound s t

/-- 好 = 效率（the-6th-axiom.md §三/§四）：制度效率 = 降低互动摩擦的能力，
    不是零摩擦（可行下界，不是零——零 TC = 零自由）也不是经济增长。逐案
    二值：存在基准 S₀ 使其社会交易成本更低。 -/
def Good (s : E.System) : Prop :=
  ∃ s₀ : E.System, E.SocialCost s < E.SocialCost s₀

/-- 善 = 协作：产权明晰且对他者交易成本不高（可合作）. -/
def Cooperative (s : E.System) : Prop :=
  E.PropertyRightsClear s ∧ ∀ s₂ : E.System, E.TransactionCost s s₂ ≤ E.TransactionCost s₂ s

/-- 美 = 竞争力：在跨界上承受真实竞争而仍存活（工程层标注于 `Competition`）. -/
def Beautiful (s : E.System) : Prop :=
  ∃ cr ∈ E.crossingsOf (E.hasBoundary s), E.Competition cr > 0

/-! ### Subjective/objective -/

def Agree (s₁ s₂ : E.System) (t : E.Time) : Prop :=
  ∀ σ ∈ E.statesOf s₁, E.valuationAt s₁ t σ = E.valuationAt s₂ t σ
def Objective (s₁ s₂ : E.System) (t : E.Time) : Prop := Agree E s₁ s₂ t
def Subjective (s₁ s₂ : E.System) (t : E.Time) : Prop := ¬ Agree E s₁ s₂ t

/-! ### Credit and nonexistence -/

/-- 信用 = 承诺/兑现的记录：有承诺且兑现（工程层以二值记录起步）.
    第一价值 = 信用 (outline). -/
def Credit (s : E.System) : Prop := E.HasCommitment s ∧ E.HasFulfillment s

/-- AGI/ASI (outline 定义): 一个完备系统，能对任意问题给出正确的解答——
    元正确性（"所有的正确"）。完备侧（判据正确于每时）即此；能力侧
    （"对任意问题给出正确的解答/输出可落地方案"）需问答/方案原语，
    未入 Env/PTT——承重句取完备读法。 -/
def AGI (s : E.System) : Prop := ∀ t : E.Time, E.CriteriaSound s t
def Nonexistent (s : E.System) : Prop := ¬ (E.statesOf s).Nonempty
/-- 错误 = 判据不正确. Note: the identity 「不存在 = 错误」 lives at the
    expression level (a wrong existence: an expression that exists but
    misrefers — principle-anecdotes.md §11); at state level `Nonexistent`
    and `Wrong` are deliberately not equated. -/
def Wrong (s : E.System) (t : E.Time) : Prop := ¬ E.CriteriaSound s t

/-! ### Turbulence -/

def Turbulent (s : E.System) (t₁ t₂ : E.Time) : Prop :=
  E.traceOf (E.hasBoundary s) t₁ ≠ E.traceOf (E.hasBoundary s) t₂

theorem game_turbulence_theorem (s : E.System) (t₁ t₂ : E.Time)
    (hib : E.InformationBlocked s t₁) (hmg : E.MinorityGame s)
    (tne : t₁ ≠ t₂) :
    Turbulent E s t₁ t₂ :=
  E.turbulence_from_information_blocking s t₁ t₂ hib hmg tne

/-! ### Meaning -/

/-- 价格 = 供需均衡的工程层标注：成本（供给侧，比较优势/丰度）+ 竞争
    （需求侧约束）。正文（the-5th-axiom.md）：价格 =（语境 c 下的）供求
    均衡——均衡是截面（可操作的近似），非意义的静态本质。 -/
def Price (cr : E.Crossing) : ℝ := E.Cost cr + E.Competition cr

/-- 意义是范畴，价格是标注（正文§五）：定义层 = 是否产生选择倾向，逐案
    二值；价格（意义度）是工程层标注。§四「选择」不作独立原语——选择由
    价格信号（需求）+ 比较优势（供给）承担，故范畴以价格阈值操作化：
    产生选择倾向 ↔ 价格为正（无价格即无意义、价格为零即无选择）。
    边缘注记：负价（价格 < 0）教义未审；此处按无正价 = 未定价处理。 -/
def Meaning (cr : E.Crossing) : Prop := Price E cr > 0

theorem meaningful_of_price_pos (cr : E.Crossing) (h : Price E cr > 0) :
    Meaning E cr := h

theorem price_pos_of_meaning (cr : E.Crossing) (h : Meaning E cr) :
    Price E cr > 0 := h
