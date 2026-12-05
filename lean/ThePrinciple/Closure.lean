module

public import ThePrinciple.Reflection
public import ThePrinciple.PTTSpace

/-!
# Closure — 元层收口三件（公理 7 家族）

the-7th-axiom.md 的元层结构（expression-gaps.md 公理 7 行遗留三项，此处落地）：

1. **吸收承诺**：「如果有未来的更优，将立刻吸收至原理」——
   「一个不能吸收更优解的最优不是最优」（过程性最优）。
2. **双层收口**：全体系「永恒 vs 吸收」的**最终收口**——
   **科学层判据永恒，文本层表述吸收更优**。禁止可变自指：
   更新的是文本层表述，不是判据本身。
3. **自身剪枝**：「若七条公理中有可由其他公理导出者（不独立），应予剪除」
   ——原理保持为**最小完备核心**（无冗余，不指定理数量固定）。
   层归属：自身剪枝属**文本层重组**——被剪者的判据内容移为定理
   （内容不灭、判据不动），科学层判据不变。

分层诚实：「更优」以抽象谓词入参（比对程序是工程层标注源，
`Better` 在 Env 标注层；教义未给判定程序）。吸收步**定义**即判据不变
（`a'.judges = a.judges`），双层不冲突由此可证。
-/

@[expose] public section
variable (E : Env)

/-! ## 吸收承诺 -/

/-- 吸收步（发现更优怎么办）：文本更新——判断域（判据）不动，
    表达载体被更优者接替。「更优」为文本层比较（标注源：简洁/覆盖/
    承诺兑现，the-7th §三），以抽象谓词入参。 -/
def Absorbs (Better : PExpr E → PExpr E → Prop) (a a' : PAxiom E) : Prop :=
  Better a.carrier a'.carrier ∧ a'.judges = a.judges

/-- 吸收步不动判据（层归属的定义面：更新的是表述，不是判据）。 -/
theorem absorbs_preserves_judges {Better : PExpr E → PExpr E → Prop}
    {a a' : PAxiom E} (h : Absorbs E Better a a') : a'.judges = a.judges :=
  h.2

/-- **吸收承诺**（「有更优即吸收」）：凡更优且判据不变的接替，
    文本序列必达之——文本层对更优永久开放。 -/
def AbsorptionCommitment (Better : PExpr E → PExpr E → Prop)
    (seq : ℕ → PAxiom E) : Prop :=
  ∀ n a', Absorbs E Better (seq n) a' → ∃ m ≥ n, seq m = a'

/-- **过程性最优**（「不能吸收更优解的最优不是最优」）：
    判据域内不可改进（最优的静态半句）+ 吸收开放（过程半句）。 -/
def ProcessOptimal (Better : PExpr E → PExpr E → Prop) (a : PAxiom E) : Prop :=
  (∀ b : PExpr E, a.judges b → ¬ Better a.carrier b) ∧
    (∃ seq : ℕ → PAxiom E, seq 0 = a ∧
      StableSelfRef E seq ∧ AbsorptionCommitment E Better seq)

/-! ## 双层收口 -/

/-- **双层收口**（the-7th §：「永恒 vs 吸收」的最终收口）：
    科学层判据永恒（`StableSelfRef`：judges 不动）+ 文本层表述吸收更优
    （载体经吸收步更新）。 -/
def TwoLayerClosed (Better : PExpr E → PExpr E → Prop)
    (seq : ℕ → PAxiom E) : Prop :=
  StableSelfRef E seq ∧ AbsorptionCommitment E Better seq

/-- 双层不冲突：吸收序列不漂移判据——禁止用「吸收更优」取消判据稳定性
    （禁止可变自指的吸收面）。 -/
theorem two_layer_not_mutable {Better : PExpr E → PExpr E → Prop}
    {seq : ℕ → PAxiom E} (h : TwoLayerClosed E Better seq) :
    ¬ MutableSelfRef E seq :=
  stable_not_mutable E seq h.1

/-- 科学层半句：双层收口下判据永恒（与 `seq 0` 全同）。 -/
theorem two_layer_criteria_eternal {Better : PExpr E → PExpr E → Prop}
    {seq : ℕ → PAxiom E} (h : TwoLayerClosed E Better seq) (n : ℕ) :
    (seq n).judges = (seq 0).judges :=
  h.1.2 n

/-- 双层收口见证：判据恒定、载体在第 0 步被 a1 接替（文本吸收、判据不动）。 -/
def twoLayerSeq (j : PExpr E → Prop) (a0 a1 : PExpr E) : ℕ → PAxiom E
  | 0 => ⟨a0, j⟩
  | _ + 1 => ⟨a1, j⟩

/-- 见证用的「更优」：只标记 a0 → a1 一步。 -/
def pairBetter (a0 a1 : PExpr E) : PExpr E → PExpr E → Prop :=
  fun x y => x = a0 ∧ y = a1

theorem twoLayerSeq_stable {j : PExpr E → Prop} {a0 a1 : PExpr E}
    (h0 : j a0) (h1 : j a1) : StableSelfRef E (twoLayerSeq E j a0 a1) := by
  refine ⟨fun n => ?_, fun n => ?_⟩
  · cases n with
    | zero => exact h0
    | succ m => exact h1
  · cases n with
    | zero => rfl
    | succ m => rfl

theorem twoLayerSeq_absorbs {j : PExpr E → Prop} {a0 a1 : PExpr E} :
    AbsorptionCommitment E (pairBetter E a0 a1) (twoLayerSeq E j a0 a1) := by
  intro n a' h
  cases n with
  | zero =>
    obtain ⟨hb, hj⟩ := h
    have hcar : a'.carrier = a1 := hb.2
    have hseq : twoLayerSeq E j a0 a1 1 = a' := by
      cases a' with
      | mk c g =>
        have hc : c = a1 := hcar
        have hg : g = j := hj
        simp only [twoLayerSeq]
        rw [← hc, ← hg]
    exact ⟨1, by norm_num, hseq⟩
  | succ m =>
    obtain ⟨hb, hj⟩ := h
    have hcar : a'.carrier = a1 := hb.2
    have hseq : twoLayerSeq E j a0 a1 (m + 1) = a' := by
      cases a' with
      | mk c g =>
        have hc : c = a1 := hcar
        have hg : g = j := hj
        simp only [twoLayerSeq]
        rw [← hc, ← hg]
    exact ⟨m + 1, by norm_num, hseq⟩

/-- 双层收口见证定理：恒定判据 + 单步吸收 = 收口成立。 -/
theorem two_layer_witness {j : PExpr E → Prop} {a0 a1 : PExpr E}
    (h0 : j a0) (h1 : j a1) :
    TwoLayerClosed E (pairBetter E a0 a1) (twoLayerSeq E j a0 a1) :=
  ⟨twoLayerSeq_stable E h0 h1, twoLayerSeq_absorbs E⟩

/-! ## 自身剪枝 -/

/-- 公理可由公理集导出：其载体可自集内载体经证明链建立
    （「可由其他公理导出」的 PTT 形）。 -/
def DerivableFrom (a : PAxiom E) (P : Set (PAxiom E)) : Prop :=
  PDerivable E (PAxiom.carrier '' P) a.carrier

theorem derivableFrom_mono {R S : Set (PAxiom E)} (h : R ⊆ S) {a : PAxiom E}
    (hd : DerivableFrom E a R) : DerivableFrom E a S := by
  obtain ⟨x, hx, hp⟩ := hd
  obtain ⟨r, hr, rfl⟩ := hx
  exact ⟨r.carrier, ⟨r, h hr, rfl⟩, hp⟩

/-- **自身剪枝**（the-7th §七）：公理可由其余公理导出（不独立）⇒ 剪除。 -/
def ShouldSelfPrune (a : PAxiom E) (P : Set (PAxiom E)) : Prop :=
  a ∈ P ∧ DerivableFrom E a (P \ {a})

/-- **最小完备核心**：无冗余——集内无元素可由其余导出
    （「不指定理数量固定」的形：只禁冗余，不数条目）。 -/
def MinimalCore (P : Set (PAxiom E)) : Prop :=
  ∀ a ∈ P, ¬ DerivableFrom E a (P \ {a})

/-- 自身剪枝不灭内容（层归属条款）：被剪者的载体仍可自剩余集导出——
    判据内容移为定理，科学层判据不动。 -/
theorem self_prune_preserves_content {a : PAxiom E} {P : Set (PAxiom E)}
    (h : ShouldSelfPrune E a P) : DerivableFrom E a (P \ {a}) :=
  h.2

/-- 剪尽冗余后的核心（文本层重组的结果）。 -/
def Irredundant (P : Set (PAxiom E)) : Set (PAxiom E) :=
  {a | a ∈ P ∧ ¬ DerivableFrom E a (P \ {a})}

/-- **自身剪枝终止定理**：剪尽可导出者后剩余集最小——
    元层剪枝（PruneUnnecessary 的公理层实例）在此收口。 -/
theorem irredundant_minimal (P : Set (PAxiom E)) :
    MinimalCore E (Irredundant E P) := by
  intro a ha
  have hn : ¬ DerivableFrom E a (P \ {a}) := ha.2
  intro hd
  have hsub : (Irredundant E P \ {a}) ⊆ (P \ {a}) := by
    intro x hx
    exact ⟨hx.1.1, hx.2⟩
  exact hn (derivableFrom_mono E hsub hd)

end
