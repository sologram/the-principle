module

public import ThePrinciple.PTT
public import Mathlib.Data.Set.Card
public import Mathlib.Data.ENat.Defs
public import Mathlib.Data.ENat.Basic

/-!
# PTT 表达空间、演绎复合、维度与流形结构

- **维度结构**：差异支撑（`PDimSupport`）与维数（`PDim`）——单点族维数 0、
  距离受族维数支配。Sologram 空间维度（约 600/100/50）为猜想层注记。
- **演绎复合**：`pproof_trans`（PTT.lean）→ `derivable_comp`/`closure_idem`。
- **表达演化**：单步（`PReduce1`）距离为 1；单步即一步证明。
- **流形结构**：图册（`PChart`：状态即坐标）+ 度量球（`PBall`）+ 测地线
  （`PGeodesic`：长度恰等于距离）——**步数下界定理** `pdist_le_steps`
  （证明长度不得小于差异广度）。语言流形/曲率实验属纲要猜想区。
-/

@[expose] public section
variable (E : Env)

/-! ## 表达空间的度量与维度 -/

/-- 表达间距离（差异度量）：两表达分歧状态的广度。差异即存在
    （公理 0）→ 距离即差异的量。 -/
noncomputable def PDist (a b : PExpr E) : ℕ∞ := Set.encard (PDiffs E a b)

theorem pdiffs_self (a : PExpr E) : PDiffs E a a = ∅ := by
  ext σ
  simp [PDiffs]

theorem pdist_self (a : PExpr E) : PDist E a a = 0 := by
  simp [PDist, pdiffs_self E a]

theorem pdist_symm (a b : PExpr E) : PDist E a b = PDist E b a := by
  simp [PDist, pdiffs_symm E a b]

/-- 三角不等式：`PDiffs a c ⊆ PDiffs a b ∪ PDiffs b c`。 -/
theorem pdist_triangle (a b c : PExpr E) :
    PDist E a c ≤ PDist E a b + PDist E b c := by
  have hsub : PDiffs E a c ⊆ PDiffs E a b ∪ PDiffs E b c := by
    intro σ hσ
    have hd : a.shape σ ≠ c.shape σ := hσ
    by_cases h1 : a.shape σ = b.shape σ
    · exact Or.inr (fun hc => hd (h1.trans hc))
    · exact Or.inl h1
  calc PDist E a c = Set.encard (PDiffs E a c) := rfl
    _ ≤ Set.encard (PDiffs E a b ∪ PDiffs E b c) := Set.encard_le_encard hsub
    _ ≤ Set.encard (PDiffs E a b) + Set.encard (PDiffs E b c) :=
      Set.encard_union_le _ _
    _ = PDist E a b + PDist E b c := rfl

/-- 差异支撑：表达族变化所及的状态坐标。 -/
def PDimSupport (S : Set (PExpr E)) : Set E.State :=
  {σ | ∃ a ∈ S, ∃ b ∈ S, σ ∈ PDiffs E a b}

/-- 维度：差异支撑的广度——表达族在其中变化的坐标数。 -/
noncomputable def PDim (S : Set (PExpr E)) : ℕ∞ := Set.encard (PDimSupport E S)

theorem pdim_singleton (a : PExpr E) : PDim E {a} = 0 := by
  have h : PDimSupport E {a} = (∅ : Set E.State) := by
    ext σ
    constructor
    · intro hσ
      obtain ⟨x, hx, y, hy, hd⟩ := hσ
      rw [show x = a from hx, show y = a from hy] at hd
      simp [pdiffs_self E a] at hd
    · intro hσ
      simp at hσ
  simp [PDim, h]

theorem pdist_le_pdim (a b : PExpr E) : PDist E a b ≤ PDim E {a, b} := by
  have hsub : PDiffs E a b ⊆ PDimSupport E {a, b} := by
    intro σ hσ
    exact ⟨a, by simp, b, by simp, hσ⟩
  calc PDist E a b = Set.encard (PDiffs E a b) := rfl
    _ ≤ Set.encard (PDimSupport E {a, b}) := Set.encard_le_encard hsub
    _ = PDim E {a, b} := rfl

theorem pdim_mono {S T : Set (PExpr E)} (h : S ⊆ T) :
    PDim E S ≤ PDim E T := by
  apply Set.encard_le_encard
  intro σ hσ
  obtain ⟨a, ha, b, hb, hd⟩ := hσ
  exact ⟨a, h ha, b, h hb, hd⟩

/-! ## 演绎复合 -/

/-- 演绎 (Deduction)：结论自前提集经单步链建立。 -/
def PDerivable (P : Set (PExpr E)) (b : PExpr E) : Prop :=
  ∃ a ∈ P, PProof E a b

/-- 演绎闭包：前提集的全部演绎结论。 -/
def PClosure (P : Set (PExpr E)) : Set (PExpr E) := {b | PDerivable E P b}

theorem derivable_of_mem (P : Set (PExpr E)) (a : PExpr E) (h : a ∈ P) :
    PDerivable E P a :=
  ⟨a, h, pproof_refl E a⟩

/-- 演绎可复合：前提集可演绎出 a，a 又证 b ⇒ 前提集可演绎出 b。 -/
theorem derivable_comp {P : Set (PExpr E)} {a b : PExpr E}
    (ha : PDerivable E P a) (hab : PProof E a b) : PDerivable E P b := by
  obtain ⟨x, hx, hxa⟩ := ha
  exact ⟨x, hx, pproof_trans E hxa hab⟩

theorem closure_mono {P Q : Set (PExpr E)} (h : P ⊆ Q) :
    PClosure E P ⊆ PClosure E Q := by
  intro b hb
  obtain ⟨a, ha, hp⟩ := hb
  exact ⟨a, h ha, hp⟩

/-- 演绎闭包幂等：闭包之闭包即闭包（传递性 + 自反性的直接后果）。 -/
theorem closure_idem (P : Set (PExpr E)) :
    PClosure E (PClosure E P) = PClosure E P := by
  ext b
  constructor
  · intro hb
    obtain ⟨a, ha, hp⟩ := hb
    obtain ⟨x, hx, hxa⟩ := ha
    exact ⟨x, hx, pproof_trans E hxa hp⟩
  · intro hb
    exact Exists.intro b (And.intro hb (pproof_refl E b))

/-! ## 表达演化与收敛形式 -/

/-- 表达演化一步 (one-step reduction)：恰一个状态的取值变化
    （差异集恰为单点）——`PStep` 的严格分支。 -/
def PReduce1 (a b : PExpr E) : Prop :=
  ∃ σ, a.shape σ ≠ b.shape σ ∧ ∀ τ, τ ≠ σ → a.shape τ = b.shape τ

/-- 表达演化 (Reduction)：演化链即证明（差异收敛的过程读法）。 -/
def PReduce (a b : PExpr E) : Prop := PProof E a b

/-- 收敛形式 (Normal Form)：无演化步可走的表达（不可再约）。 -/
def PNormal (a : PExpr E) : Prop := ¬ ∃ b, PReduce1 E a b

/-- 单步演化的距离恰为 1（差异集为单点）。 -/
theorem preduce1_dist (a b : PExpr E) (h : PReduce1 E a b) :
    PDist E a b = 1 := by
  obtain ⟨σ, hne, hrest⟩ := h
  have hset : PDiffs E a b = {σ} := by
    ext τ
    constructor
    · intro hτ
      have hneq : a.shape τ ≠ b.shape τ := hτ
      by_contra hτ'
      exact hneq (hrest τ hτ')
    · intro hτ
      have : τ = σ := hτ
      rw [this]
      exact hne
  simp [PDist, hset]

/-- 单步演化即一步证明（禁止瞬移的单步本身就是合法证明步）。 -/
theorem preduce1_pproof (a b : PExpr E) (h : PReduce1 E a b) :
    PProof E a b :=
  PProof.tail (Or.inl h) (PProof.refl b)

/-! ## 流形结构：图册、度量球与测地线 -/

/-- 图册（chart）：状态即坐标——表达由其在各状态上的取值刻画。 -/
def PChart (a : PExpr E) : E.State → Valuation E.Value := a.shape

/-- 度量球：以 a 为心、r 为半径的表达邻域。 -/
def PBall (a : PExpr E) (r : ℕ∞) : Set (PExpr E) := {b | PDist E a b ≤ r}

theorem pball_self (a : PExpr E) : a ∈ PBall E a 0 := by
  simp [PBall, pdist_self E a]

theorem pball_mono {r s : ℕ∞} (a : PExpr E) (h : r ≤ s) :
    PBall E a r ⊆ PBall E a s := by
  intro b hb
  exact le_trans hb h

/-- 单步的距离至多 1（单状态改动或无差异）。 -/
theorem pstep_dist_le_one {a b : PExpr E} (h : PStep E a b) :
    PDist E a b ≤ 1 := by
  rcases h with h1 | heq
  · exact le_of_eq (preduce1_dist E a b h1)
  · rw [PDist, heq]
    simp

/-- **步数下界定理**：n 步证明的距离至多 n——每步至多消除一个坐标差异，
    证明长度不得小于差异广度。 -/
theorem pdist_le_steps {a b : PExpr E} {n : ℕ} (h : PProofN E a b n) :
    PDist E a b ≤ n := by
  induction h with
  | refl x => simp [pdist_self E x]
  | tail x y z k s _ ih =>
    have hstep : PDist E x y ≤ 1 := pstep_dist_le_one E s
    have hsum : PDist E x y + PDist E y z ≤ (1 : ℕ∞) + k := add_le_add hstep ih
    have htri : PDist E x z ≤ PDist E x y + PDist E y z := pdist_triangle E x y z
    refine le_trans htri (le_trans hsum ?_)
    exact le_of_eq (add_comm _ _)

/-- 测地线：长度恰等于距离的证明（最短证明）。 -/
def PGeodesic (a b : PExpr E) (n : ℕ) : Prop :=
  PProofN E a b n ∧ PDist E a b = n

theorem pgeodesic_refl (a : PExpr E) : PGeodesic E a a 0 :=
  ⟨PProofN.refl a, pdist_self E a⟩

theorem pgeodesic_step {a b : PExpr E} (h : PReduce1 E a b) :
    PGeodesic E a b 1 :=
  ⟨PProofN.tail a b b 0 (Or.inl h) (PProofN.refl b), preduce1_dist E a b h⟩

end
