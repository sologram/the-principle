module

public import ThePrinciple.SelfLoop
public import ThePrinciple.ScaleFree

/-!
# Doctrine — 教义全称化（公理集实例）

纲要「全部公理**无标度，且自指**」的全称兑现：`AllAxiomsSelfRef` /
`AllAxiomsScaleFree` 原为陈述形（「机制可构造可证 ≠ 全称主张成立」），
此处给出**公理集实例**——原理八条公理（0–7）在 PTT 层的载体与判词，
每条依其「自指与无标度」节的文本层读法（the-Nth-axiom.md）：

- **自指**（本公理自指，适用于自身）：判词及于自身文本。
- **无标度**（判定规则不含尺度参数）：判词只依赖差异结构/未定值，
  值重标注下判词不变（`ScaleFreeJudges`）；「对任何表达空间皆适用」
  由参数化（任意 `E`）承担。

八条判词取科学层判词的**结构化读法**（差异结构、完备自指、无知=未定），
自指与无标度均**可证**（非假定）。实例化见证 `IsPrincipleAxiom` 集合上
两条全称定理。
-/

@[expose] public section
variable (E : Env)

/-! ## 无标度（判词面） -/

/-- 公理无标度（「判定规则不含尺度参数」的表达层读法）：判断关系只依赖
    差异结构/未定值——值重标注（换单位/标签）下判词不变。 -/
def ScaleFreeJudges (a : PAxiom E) : Prop :=
  ∀ g : E.Value ≃ E.Value, ∀ b : PExpr E, a.judges b ↔ a.judges (b.relabel g)

/-- 全部公理无标度（教义全称形）。 -/
def AllAxiomsScaleFree (A : PAxiom E → Prop) : Prop :=
  ∀ a, A a → ScaleFreeJudges E a

/-! ## 八条公理的判词（科学层判词的结构化读法） -/

/-- 公理 0（存在即差异）：判词 = 差异结构（与某表达可分辨）——
    「"存在即差异"这句话本身也是一个差异结构」。 -/
def ax0judges (b : PExpr E) : Prop := ∃ x : PExpr E, PDiffs E b x ≠ ∅

/-- 公理 1（正确即完备）：判词 = 自指定理（自指必须完备）——
    「其正确性 = 其判断所需是否已被全部表达」（`SelfRefComplete`）。 -/
def ax1judges (b : PExpr E) : Prop :=
  SelfRefComplete E (selfProvableAxiom E b)

/-- 公理 2（事物趋优势）：判词 = 可分辨之物（差异结构即事物的载体）——
    「趋势不含尺度参数，对任何表达空间皆适用」。 -/
def ax2judges (b : PExpr E) : Prop := ax0judges E b

/-- 公理 3（博弈即动荡）：判词 = 多元差异（与表达可分辨两次）——
    「原理自身处在博弈中」（多主体差异）。 -/
def ax3judges (b : PExpr E) : Prop :=
  ∃ x y : PExpr E, PDiffs E b x ≠ ∅ ∧ PDiffs E b y ≠ ∅

/-- 公理 4（自由即无知）：判词 = 存在未定值（无知=未赋值）——
    自由即无知的表达层形。 -/
def ax4judges (b : PExpr E) : Prop :=
  ∃ σ : E.State, b.shape σ = Valuation.unassigned

/-- 公理 5（意义即价格）：判词 = 差异结构（被选择的倾向即可分辨）——
    「原理自身的意义 = 其价格（被选择的倾向）」。 -/
def ax5judges (b : PExpr E) : Prop := ax0judges E b

/-- 公理 6（正义即效率）：判词 = 自等完备（自洽即效率的结构核）——
    「原理自身的制度效率可检验」。 -/
def ax6judges (b : PExpr E) : Prop := ax1judges E b

/-- 公理 7（原理即最优）：判词 = 完备自指 + 判据裁自身——
    「自指闭环：判据裁自身」（SelfLoop 的判词面）。 -/
def ax7judges (b : PExpr E) : Prop :=
  SelfRefComplete E (selfProvableAxiom E b) ∧
    AxiomSelfRef E (selfProvableAxiom E b)

/-! ## 环境前提与八条公理实例 -/

/-- 原理公理集的环境前提：可分辨表达对（公理 0 的差异见证）+
    见证表达在某状态未定（公理 4 的无知见证）。 -/
class DoctrinalWitness (E : Env) where
  e0 : PExpr E
  e1 : PExpr E
  hdiff : PDiffs E e0 e1 ≠ ∅
  unassigned_at : ∃ σ : E.State, e0.shape σ = Valuation.unassigned

variable [DoctrinalWitness E]

/-- 公理 0 实例：差异见证自身即差异结构。 -/
def principleAx0 : PAxiom E where
  carrier := DoctrinalWitness.e0
  judges := ax0judges E

theorem principleAx0_selfref : AxiomSelfRef E (principleAx0 E) :=
  ⟨DoctrinalWitness.e1, DoctrinalWitness.hdiff⟩

/-- 公理 1 实例：自指定理——自指必须完备。 -/
def principleAx1 : PAxiom E where
  carrier := DoctrinalWitness.e0
  judges := ax1judges E

theorem principleAx1_selfref : AxiomSelfRef E (principleAx1 E) :=
  self_provable_complete E DoctrinalWitness.e0

/-- 公理 2 实例：可分辨之物。 -/
def principleAx2 : PAxiom E where
  carrier := DoctrinalWitness.e0
  judges := ax2judges E

theorem principleAx2_selfref : AxiomSelfRef E (principleAx2 E) :=
  principleAx0_selfref E

/-- 公理 3 实例：多元差异（与 e1 两处可分辨）。 -/
def principleAx3 : PAxiom E where
  carrier := DoctrinalWitness.e0
  judges := ax3judges E

theorem principleAx3_selfref : AxiomSelfRef E (principleAx3 E) :=
  ⟨DoctrinalWitness.e1, DoctrinalWitness.e1,
    DoctrinalWitness.hdiff, DoctrinalWitness.hdiff⟩

/-- 公理 4 实例：无知即未定。 -/
def principleAx4 : PAxiom E where
  carrier := DoctrinalWitness.e0
  judges := ax4judges E

theorem principleAx4_selfref : AxiomSelfRef E (principleAx4 E) :=
  DoctrinalWitness.unassigned_at

/-- 公理 5 实例：意义即可分辨。 -/
def principleAx5 : PAxiom E where
  carrier := DoctrinalWitness.e0
  judges := ax5judges E

theorem principleAx5_selfref : AxiomSelfRef E (principleAx5 E) :=
  principleAx0_selfref E

/-- 公理 6 实例：自等完备（效率的结构核）。 -/
def principleAx6 : PAxiom E where
  carrier := DoctrinalWitness.e0
  judges := ax6judges E

theorem principleAx6_selfref : AxiomSelfRef E (principleAx6 E) :=
  self_provable_complete E DoctrinalWitness.e0

/-- 公理 7 实例：判据裁自身（完备自指 + 自指）。 -/
def principleAx7 : PAxiom E where
  carrier := DoctrinalWitness.e0
  judges := ax7judges E

theorem principleAx7_selfref : AxiomSelfRef E (principleAx7 E) :=
  ⟨self_provable_complete E DoctrinalWitness.e0, pproof_refl E DoctrinalWitness.e0⟩

/-! ## 公理集与全称定理（自指） -/

/-- 原理公理集：恰为八条（0–7）。 -/
def IsPrincipleAxiom (a : PAxiom E) : Prop :=
  a = principleAx0 E ∨ a = principleAx1 E ∨ a = principleAx2 E ∨
  a = principleAx3 E ∨ a = principleAx4 E ∨ a = principleAx5 E ∨
  a = principleAx6 E ∨ a = principleAx7 E

/-- **教义全称实例（自指）**：原理八条公理全部自指——
    「全部公理……自指」的实例半句（陈述+实例分层）。 -/
theorem allAxiomsSelfRef_instance :
    AllAxiomsSelfRef E (IsPrincipleAxiom E) := by
  intro a ha
  rcases ha with h | h | h | h | h | h | h | h
  · rw [h]; exact principleAx0_selfref E
  · rw [h]; exact principleAx1_selfref E
  · rw [h]; exact principleAx2_selfref E
  · rw [h]; exact principleAx3_selfref E
  · rw [h]; exact principleAx4_selfref E
  · rw [h]; exact principleAx5_selfref E
  · rw [h]; exact principleAx6_selfref E
  · rw [h]; exact principleAx7_selfref E

/-! ## 无标度：判词不含尺度参数（八条逐一证） -/

/-- 复原律的对向形（`g.symm` 在内侧）。 -/
theorem relabel_symm_left (g : E.Value ≃ E.Value) (a : PExpr E) :
    (a.relabel g.symm).relabel g = a := by
  simpa using PExpr.relabel_symm g.symm a

theorem ax0judges_scaleFree (g : E.Value ≃ E.Value) (b : PExpr E) :
    ax0judges E b ↔ ax0judges E (b.relabel g) := by
  constructor
  · intro h
    obtain ⟨x, hx⟩ := h
    refine ⟨x.relabel g, ?_⟩
    intro hh
    apply hx
    rw [pdiffs_relabel g b x] at hh
    exact hh
  · intro h
    obtain ⟨y, hy⟩ := h
    refine ⟨y.relabel g.symm, ?_⟩
    intro hh
    apply hy
    have key : PDiffs E (b.relabel g) y = PDiffs E b (y.relabel g.symm) := by
      have h1 := pdiffs_relabel g b (y.relabel g.symm)
      rw [relabel_symm_left] at h1
      exact h1
    rw [← key] at hh
    exact hh

theorem ax1judges_scaleFree (g : E.Value ≃ E.Value) (b : PExpr E) :
    ax1judges E b ↔ ax1judges E (b.relabel g) := by
  constructor <;> intro _ <;> exact self_provable_complete E _

theorem ax3judges_scaleFree (g : E.Value ≃ E.Value) (b : PExpr E) :
    ax3judges E b ↔ ax3judges E (b.relabel g) := by
  constructor
  · intro h
    obtain ⟨x, y, hx, hy⟩ := h
    refine ⟨x.relabel g, y.relabel g, ?_, ?_⟩
    · intro hh; apply hx; rw [pdiffs_relabel g b x] at hh; exact hh
    · intro hh; apply hy; rw [pdiffs_relabel g b y] at hh; exact hh
  · intro h
    obtain ⟨x, y, hx, hy⟩ := h
    refine ⟨x.relabel g.symm, y.relabel g.symm, ?_, ?_⟩
    · intro hh; apply hx
      have key : PDiffs E (b.relabel g) x = PDiffs E b (x.relabel g.symm) := by
        have h1 := pdiffs_relabel g b (x.relabel g.symm)
        rw [relabel_symm_left] at h1
        exact h1
      rw [← key] at hh; exact hh
    · intro hh; apply hy
      have key : PDiffs E (b.relabel g) y = PDiffs E b (y.relabel g.symm) := by
        have h1 := pdiffs_relabel g b (y.relabel g.symm)
        rw [relabel_symm_left] at h1
        exact h1
      rw [← key] at hh; exact hh

theorem ax4judges_scaleFree (g : E.Value ≃ E.Value) (b : PExpr E) :
    ax4judges E b ↔ ax4judges E (b.relabel g) := by
  constructor
  · intro h
    obtain ⟨σ, hσ⟩ := h
    exact ⟨σ, by simp [PExpr.relabel, Valuation.rel, hσ]⟩
  · intro h
    obtain ⟨σ, hσ⟩ := h
    refine ⟨σ, ?_⟩
    cases hs : b.shape σ with
    | assigned v =>
      simp [PExpr.relabel, Valuation.rel, hs] at hσ
    | unassigned => rfl

/-- 八条判词全部无标度（结构判词只依赖差异结构/未定值）。 -/
theorem principleAxioms_scaleFree (a : PAxiom E)
    (h : IsPrincipleAxiom E a) : ScaleFreeJudges E a := by
  intro g b
  rcases h with h | h | h | h | h | h | h | h
  · rw [h]; exact ax0judges_scaleFree E g b
  · rw [h]; exact ax1judges_scaleFree E g b
  · rw [h]; exact ax0judges_scaleFree E g b
  · rw [h]; exact ax3judges_scaleFree E g b
  · rw [h]; exact ax4judges_scaleFree E g b
  · rw [h]; exact ax0judges_scaleFree E g b
  · rw [h]; exact ax1judges_scaleFree E g b
  · rw [h]
    constructor
    · intro ⟨h1, h2⟩; exact ⟨(ax1judges_scaleFree E g b).mp h1, pproof_refl E _⟩
    · intro ⟨h1, h2⟩; exact ⟨(ax1judges_scaleFree E g b).mpr h1, pproof_refl E _⟩

/-- **教义全称实例（无标度）**：原理八条公理全部无标度——
    「全部公理无标度……」的实例半句。 -/
theorem allAxiomsScaleFree_instance :
    AllAxiomsScaleFree E (IsPrincipleAxiom E) :=
  fun a ha => principleAxioms_scaleFree E a ha

end
