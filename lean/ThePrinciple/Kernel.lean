module

public import Mathlib.Data.Set.Card
public import Mathlib.Data.ENat.Defs
public import Mathlib.Data.ENat.Basic

/-!
# Kernel — PTT 独立内核

事物原理自己的形式体系之**核**：表达层与证明层在**任意表达空间**
（任意 `Sys`/`St`/`V` 三元组）上成立，不依赖 `Env`（规范编码载体）、
不依赖任何公理字段。`Env` 范式中的 PTT 层是本内核的一个实例
（`ScaleFree.lean` 的桥：`PExpr`/`PDiffs`/`PDist`/`PProof` 逐项对应）。

内核内容：
- 表达：`KExpr`（系统 + 状态空间上的取值形态）
- 差异/等价：`KDiffs`/`KEq`（公理 0「存在即差异」之反面）
- 单步：`KStep`（恰一坐标改动 ∨ 无差异——禁止瞬移）
- 证明：`KProof`（单步链归纳闭包；`KProofN` 计数形）+ 传递性
- 距离：`KDist`（差异集广度伪度量）+ 三律 + 步数下界
- **无标度（内核半句）**：值重标注（`relabel`）不变性——证明/距离结构
  不依赖取值的尺度与标签；公理对任何表达空间适用（参数即任意三元组）。

表达演化、闭包、维度、流形、类型层映射留在上层（PTTSpace/PTTMapping）。
-/

@[expose] public section

/-- 内核表达：对事物及其关系的确定——系统状态空间上的取值形态
    （一个确定视角）。表达先于演绎。 -/
structure KExpr (Sys St V : Type) where
  sys : Sys
  shape : St → V

/-- 差异集合：两表达分歧之处。存在即差异（公理 0）→ 等即无差异。 -/
def KDiffs {Sys St V : Type} (a b : KExpr Sys St V) : Set St :=
  {σ | a.shape σ ≠ b.shape σ}

/-- Equality = 无差异关系：两表达处处不异即等。 -/
def KEq {Sys St V : Type} (a b : KExpr Sys St V) : Prop := KDiffs a b = ∅

/-- 单步（差异消除步）：恰一个状态的取值变化（坐标步），或无差异（等同步）。
    单步不得跨坐标——禁止瞬移。 -/
def KStep {Sys St V : Type} (a b : KExpr Sys St V) : Prop :=
  (∃ σ, a.shape σ ≠ b.shape σ ∧ ∀ τ, τ ≠ σ → a.shape τ = b.shape τ) ∨ KEq a b

/-- 证明是差异的收敛：自 a 经单步链抵达与 b 无差异处。轨迹不必单调
    （单条轨迹可有倒退，收敛看抵达）；瞬移（一步跨多个坐标）不是证明。 -/
inductive KProof {Sys St V : Type} : KExpr Sys St V → KExpr Sys St V → Prop where
  | refl (a : KExpr Sys St V) : KProof a a
  | tail (a b c : KExpr Sys St V) : KStep a b → KProof b c → KProof a c

/-- n 步证明（证明长度的命题化）：恰 n 个单步的证明链。 -/
inductive KProofN {Sys St V : Type} : KExpr Sys St V → KExpr Sys St V → ℕ → Prop where
  | refl (a : KExpr Sys St V) : KProofN a a 0
  | tail (a b c : KExpr Sys St V) (n : ℕ) :
      KStep a b → KProofN b c n → KProofN a c (n + 1)

/-! ## 可证事实 -/

/-- 自反性：零步即自证。 -/
theorem kproof_refl {Sys St V : Type} (a : KExpr Sys St V) : KProof a a :=
  KProof.refl a

/-- 差异关系对称。 -/
theorem kdiffs_symm {Sys St V : Type} (a b : KExpr Sys St V) :
    KDiffs a b = KDiffs b a := by
  ext σ
  simp [KDiffs, ne_comm]

/-- 无差异即证明（零步链）。 -/
theorem keq_kproof {Sys St V : Type} (a b : KExpr Sys St V) (h : KEq a b) :
    KProof a b :=
  KProof.tail a b b (Or.inr h) (KProof.refl b)

/-- 传递性：单步链可衔接——演绎复合的基石。 -/
theorem kproof_trans {Sys St V : Type} {a b c : KExpr Sys St V}
    (hab : KProof a b) (hbc : KProof b c) : KProof a c := by
  have hgen : ∀ (x y : KExpr Sys St V), KProof x y →
      ∀ z : KExpr Sys St V, KProof y z → KProof x z := by
    intro x y hxy
    induction hxy with
    | refl u => intro z hz; exact hz
    | tail _ _ _ s _ ih => intro z hz; exact KProof.tail _ _ _ s (ih z hz)
  exact hgen a b hab c hbc

theorem kproofN_to_kproof {Sys St V : Type} {a b : KExpr Sys St V} {n : ℕ}
    (h : KProofN a b n) : KProof a b := by
  induction h with
  | refl => exact KProof.refl _
  | tail _ _ _ _ s _ ih => exact KProof.tail _ _ _ s ih

theorem kproof_to_kproofN {Sys St V : Type} (a b : KExpr Sys St V)
    (h : KProof a b) : ∃ n, KProofN a b n := by
  induction h with
  | refl => exact ⟨0, KProofN.refl _⟩
  | tail _ _ _ s _ ih =>
    obtain ⟨n, hn⟩ := ih
    exact ⟨n + 1, KProofN.tail _ _ _ _ s hn⟩

/-! ## 距离：差异集广度伪度量 -/

/-- 距离 = 差异集的广度（无标度：只数差异坐标，不问取值尺度）。 -/
noncomputable def KDist {Sys St V : Type} (a b : KExpr Sys St V) : ℕ∞ :=
  Set.encard (KDiffs a b)

theorem kdist_self {Sys St V : Type} (a : KExpr Sys St V) : KDist a a = 0 := by
  have h : KDiffs a a = ∅ := by
    ext σ
    simp [KDiffs]
  simp [KDist, h]

theorem kdist_symm {Sys St V : Type} (a b : KExpr Sys St V) :
    KDist a b = KDist b a := by
  simp [KDist, kdiffs_symm]

theorem kdist_triangle {Sys St V : Type} (a b c : KExpr Sys St V) :
    KDist a c ≤ KDist a b + KDist b c := by
  have hsub : KDiffs a c ⊆ KDiffs a b ∪ KDiffs b c := by
    intro σ hσ
    by_cases hab : a.shape σ = b.shape σ
    · exact Or.inr (by
        intro hbc
        apply hσ
        rw [hab, hbc])
    · exact Or.inl hab
  have hle := Set.encard_union_le (KDiffs a b) (KDiffs b c)
  have hmono := Set.encard_mono hsub
  simp only [KDist]
  exact le_trans hmono hle

/-- 单步的距离至多 1（单状态改动恰为 1，无差异为 0）。 -/
theorem kstep_dist_le_one {Sys St V : Type} {a b : KExpr Sys St V}
    (h : KStep a b) : KDist a b ≤ 1 := by
  rcases h with h1 | heq
  · obtain ⟨σ, hne, hrest⟩ := h1
    have hsub : KDiffs a b ⊆ {σ} := by
      intro τ hτ
      by_cases hτσ : τ = σ
      · exact hτσ
      · exact absurd (hrest τ hτσ) hτ
    have hle := Set.encard_mono hsub
    have hcard : Set.encard ({σ} : Set St) = 1 := Set.encard_singleton σ
    simp only [KDist]
    rw [hcard] at hle
    exact_mod_cast hle
  · rw [KDist, heq]
    simp

/-- **步数下界定理**：n 步证明的距离至多 n——证明长度不得小于差异广度。 -/
theorem kdist_le_steps {Sys St V : Type} {a b : KExpr Sys St V} {n : ℕ}
    (h : KProofN a b n) : KDist a b ≤ n := by
  induction h with
  | refl x => simp [kdist_self x]
  | tail x y z k s _ ih =>
    have hstep : KDist x y ≤ 1 := kstep_dist_le_one s
    have hsum : KDist x y + KDist y z ≤ (1 : ℕ∞) + k := add_le_add hstep ih
    have htri : KDist x z ≤ KDist x y + KDist y z := kdist_triangle x y z
    refine le_trans htri (le_trans hsum ?_)
    exact le_of_eq (add_comm _ _)

/-! ## 无标度（内核）：值重标注不变性

刻度/标签的变换取**等价**（`V ≃ W`，可逆重标注）：不可逆的嵌入会把
中间表达挤出像集，证明的逆向不成立；可逆才构成「换单位」。 -/

/-- 值重标注：对取值施以可逆映射（改换单位/标签）。 -/
def KExpr.relabel {Sys St V W : Type} (g : V ≃ W) (a : KExpr Sys St V) :
    KExpr Sys St W where
  sys := a.sys
  shape := fun σ => g (a.shape σ)

/-- 重标注复原。 -/
theorem KExpr.relabel_symm {Sys St V W : Type} (g : V ≃ W)
    (a : KExpr Sys St V) : (a.relabel g).relabel g.symm = a := by
  rcases a with ⟨sys, shape⟩
  simp [KExpr.relabel]

theorem kdiffs_relabel {Sys St V W : Type} (g : V ≃ W)
    (a b : KExpr Sys St V) :
    KDiffs (a.relabel g) (b.relabel g) = KDiffs a b := by
  ext σ
  simp [KDiffs, KExpr.relabel, g.injective.eq_iff]

theorem kdist_relabel {Sys St V W : Type} (g : V ≃ W)
    (a b : KExpr Sys St V) :
    KDist (a.relabel g) (b.relabel g) = KDist a b := by
  simp [KDist, kdiffs_relabel g]

theorem kstep_relabel_iff {Sys St V W : Type} (g : V ≃ W)
    (a b : KExpr Sys St V) :
    KStep (a.relabel g) (b.relabel g) ↔ KStep a b := by
  constructor
  · intro h
    rcases h with h1 | heq
    · obtain ⟨σ, hne, hrest⟩ := h1
      refine Or.inl ⟨σ, fun hh => hne (congrArg g hh), fun τ hτ => ?_⟩
      exact g.injective (hrest τ hτ)
    · refine Or.inr ?_
      have h : KDiffs (a.relabel g) (b.relabel g) = ∅ := heq
      rw [kdiffs_relabel g] at h
      exact h
  · intro h
    rcases h with h1 | heq
    · obtain ⟨σ, hne, hrest⟩ := h1
      refine Or.inl ⟨σ, g.injective.ne hne, fun τ hτ => ?_⟩
      exact congrArg g (hrest τ hτ)
    · refine Or.inr ?_
      have h : KDiffs a b = ∅ := heq
      rw [← kdiffs_relabel g] at h
      exact h

theorem kproof_relabel {Sys St V W : Type} (g : V ≃ W)
    {a b : KExpr Sys St V} (h : KProof a b) :
    KProof (a.relabel g) (b.relabel g) := by
  have hgen : ∀ (x y : KExpr Sys St V), KProof x y →
      KProof (x.relabel g) (y.relabel g) := by
    intro x y hxy
    induction hxy with
    | refl u => exact KProof.refl _
    | tail _ _ _ s _ ih => exact KProof.tail _ _ _ ((kstep_relabel_iff g _ _).mpr s) ih
  exact hgen a b h

/-- 证明在值重标注下不变（内核无标度的证明半句）：逆向由 `g.symm`
    的正向重标注 + 复原律给出，中间表达不需另造见证。 -/
theorem kproof_relabel_iff {Sys St V W : Type} (g : V ≃ W)
    (a b : KExpr Sys St V) :
    KProof (a.relabel g) (b.relabel g) ↔ KProof a b := by
  constructor
  · intro h
    have h' := kproof_relabel g.symm h
    rw [KExpr.relabel_symm, KExpr.relabel_symm] at h'
    exact h'
  · exact kproof_relabel g

end
