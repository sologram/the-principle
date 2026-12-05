import ThePrinciple

/-!
Probe P19 — Sologram 空间维度：塔结构 + 猜想层 + 维度演化自检

1. 可证结构：塔维数链（自然 ≤ 数学 ≤ 全空间）、`pdim_le_states`、`pdim_univ`。
2. 玩具塔见证（`nontrivialEnv`，State = Bool）：三族表达支撑 0/1/2，
   有限基维在此塔上**可证**（2 < ⊤）。
3. 维度演化：`GainsDimension`/`LosesDimension` 见证 + 严格维数变化。
4. 猜想层陈述形：`SologramDimConjecture`/`DimEvolutionConjecture` 类型良构
   （教义「约 50/100/600」与「创新⇒支撑变」保持陈述，不冒充证明）。
-/

/-- 玩具塔：三族表达，差异支撑 0/1/2 坐标。 -/
def eA : PExpr nontrivialEnv where
  sys := false
  shape := fun _ => Valuation.unassigned

def eB : PExpr nontrivialEnv where
  sys := false
  shape := fun s => if s then Valuation.assigned () else Valuation.unassigned

def eC : PExpr nontrivialEnv where
  sys := false
  shape := fun s => if s then Valuation.unassigned else Valuation.assigned ()

def toyTower : DimTower nontrivialEnv where
  natural := {eA}
  math := {eA, eB}
  full := {eA, eB, eC}
  natural_le_math := by
    intro x hx
    simp at hx ⊢
    exact Or.inl hx
  math_le_full := by
    intro x hx
    simp at hx ⊢
    rcases hx with h | h
    · exact Or.inl h
    · exact Or.inr (Or.inl h)

/-- 塔维数链：0 ≤ 1 ≤ 2。 -/
example :
    PDim nontrivialEnv toyTower.natural = 0 ∧
    PDim nontrivialEnv toyTower.math = 1 ∧
    PDim nontrivialEnv toyTower.full = 2 := by
  have hs0 : PDimSupport nontrivialEnv {eA} = (∅ : Set Bool) := by
    ext σ
    simp [PDimSupport, PDiffs, eA]
  have hs1 : PDimSupport nontrivialEnv {eA, eB} = ({true} : Set Bool) := by
    ext σ
    cases σ <;> simp [PDimSupport, PDiffs, eA, eB]
  have hs2 : PDimSupport nontrivialEnv {eA, eB, eC} = ({false, true} : Set Bool) := by
    ext σ
    cases σ <;> simp [PDimSupport, PDiffs, eA, eB, eC]
  have hd0 : PDim nontrivialEnv {eA} = 0 := by simp [PDim, hs0]
  have hd1 : PDim nontrivialEnv {eA, eB} = 1 := by simp [PDim, hs1]
  have hd2 : PDim nontrivialEnv {eA, eB, eC} = 2 := by
    have h2 : ({false, true} : Set Bool).encard = 2 := by
      rw [Set.encard_eq_coe_toFinset_card]
      decide
    simp [PDim, hs2, h2]
  exact ⟨hd0, hd1, hd2⟩

example : PDim nontrivialEnv toyTower.natural ≤ PDim nontrivialEnv toyTower.math ∧
    PDim nontrivialEnv toyTower.math ≤ PDim nontrivialEnv toyTower.full :=
  dimtower_pdim_mono nontrivialEnv toyTower

/-- 有限基维在玩具塔上成立（2 < ⊤）——猜想的「有限」半句有此见证。 -/
example : SologramFiniteBase nontrivialEnv toyTower := by
  have h : PDim nontrivialEnv toyTower.full < ⊤ := by
    have h2 : PDim nontrivialEnv toyTower.full = 2 := by
      have hs2 : PDimSupport nontrivialEnv toyTower.full = ({false, true} : Set Bool) := by
        ext σ
        cases σ <;> simp [PDimSupport, PDiffs, toyTower, eA, eB, eC]
      have hc : ({false, true} : Set Bool).encard = 2 := by
        rw [Set.encard_eq_coe_toFinset_card]
        decide
      simp [PDim, hs2, hc]
    rw [h2]
    exact ENat.natCast_lt_top 2
  exact h

/-- 维数受状态坐标数支配 + 全空间维数刻画。 -/
example (S : Set (PExpr nontrivialEnv)) :
    PDim nontrivialEnv S ≤ Set.encard (Set.univ : Set Bool) ∧
    PDim nontrivialEnv (Set.univ : Set (PExpr nontrivialEnv)) =
      Set.encard {σ : Bool | ∃ a b : PExpr nontrivialEnv, a.shape σ ≠ b.shape σ} :=
  ⟨pdim_le_states nontrivialEnv S, pdim_univ nontrivialEnv⟩

/-- 维度生长/消失：玩具见证（eA → eA∪eB 生长，反向消失）。 -/
example :
    GainsDimension nontrivialEnv {eA} {eA, eB} ∧
    LosesDimension nontrivialEnv {eA, eB} {eA} ∧
    PDim nontrivialEnv {eA} < PDim nontrivialEnv {eA, eB} := by
  have hg : GainsDimension nontrivialEnv {eA} {eA, eB} := by
    refine ⟨?_, ?_⟩
    · intro σ hσ
      simp [PDimSupport, PDiffs, eA] at hσ
    · intro hsub
      have htrue : true ∈ PDimSupport nontrivialEnv {eA, eB} := by
        refine ⟨eB, by simp, eA, by simp, ?_⟩
        simp [PDiffs, eA, eB]
      have := hsub htrue
      simp [PDimSupport, PDiffs, eA] at this
  have hl : LosesDimension nontrivialEnv {eA, eB} {eA} := by
    refine ⟨?_, ?_⟩
    · intro σ hσ
      simp [PDimSupport, PDiffs, eA] at hσ
    · intro hsub
      have htrue : true ∈ PDimSupport nontrivialEnv {eA, eB} := by
        refine ⟨eB, by simp, eA, by simp, ?_⟩
        simp [PDiffs, eA, eB]
      have := hsub htrue
      simp [PDimSupport, PDiffs, eA] at this
  have hfin : (PDimSupport nontrivialEnv {eA}).Finite := by
    have h : PDimSupport nontrivialEnv {eA} = (∅ : Set Bool) := by
      ext σ
      simp [PDimSupport, PDiffs, eA]
    rw [h]
    exact Set.finite_empty
  have hlt : PDim nontrivialEnv {eA} < PDim nontrivialEnv {eA, eB} :=
    pdim_lt_of_gains nontrivialEnv hfin hg
  exact ⟨hg, hl, hlt⟩

/-! ## 猜想层：陈述形（不证） -/

/-- 中心估计与演化猜想的陈述形类型良构（教义口径：「约」/工作估计）。 -/
example (T : DimTower nontrivialEnv) : Prop :=
  SologramDimConjecture nontrivialEnv T

example (_T : DimTower nontrivialEnv) : Prop :=
  DimEvolutionConjecture nontrivialEnv (fun S S' => GainsDimension nontrivialEnv S S')

example : sologram_natural_estimate = 50 ∧
    sologram_math_estimate = 100 ∧ sologram_full_estimate = 600 :=
  ⟨rfl, rfl, rfl⟩
