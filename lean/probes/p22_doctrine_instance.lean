import ThePrinciple

/-!
Probe P22 — 教义全称化（公理集实例）自检

1. 环境前提：`DoctrinalWitness`（可分辨对 + 未定见证）在 `nontrivialEnv` 实例化。
2. 八条公理自指：`principleAxN_selfref` 逐一 + `allAxiomsSelfRef_instance`
   （「全部公理……自指」的实例半句）。
3. 八条判词无标度：`axNjudges_scaleFree` + `allAxiomsScaleFree_instance`
   （「全部公理无标度」的实例半句——判词不含尺度参数）。
-/

/-! ## 环境前提实例 -/

def d0 : PExpr nontrivialEnv where
  sys := false
  shape := fun _ => Valuation.unassigned

def d1 : PExpr nontrivialEnv where
  sys := false
  shape := fun s => if s then Valuation.assigned () else Valuation.unassigned

instance : DoctrinalWitness nontrivialEnv where
  e0 := d0
  e1 := d1
  hdiff := by
    intro h
    have hmem : true ∈ PDiffs nontrivialEnv d0 d1 := by
      simp [PDiffs, d0, d1]
    rw [h] at hmem
    simp at hmem
  unassigned_at := ⟨false, rfl⟩

/-! ## 全称实例（自指） -/

example : AllAxiomsSelfRef nontrivialEnv (IsPrincipleAxiom nontrivialEnv) :=
  allAxiomsSelfRef_instance nontrivialEnv

example :
    AxiomSelfRef nontrivialEnv (principleAx0 nontrivialEnv) ∧
    AxiomSelfRef nontrivialEnv (principleAx1 nontrivialEnv) ∧
    AxiomSelfRef nontrivialEnv (principleAx2 nontrivialEnv) ∧
    AxiomSelfRef nontrivialEnv (principleAx3 nontrivialEnv) ∧
    AxiomSelfRef nontrivialEnv (principleAx4 nontrivialEnv) ∧
    AxiomSelfRef nontrivialEnv (principleAx5 nontrivialEnv) ∧
    AxiomSelfRef nontrivialEnv (principleAx6 nontrivialEnv) ∧
    AxiomSelfRef nontrivialEnv (principleAx7 nontrivialEnv) :=
  ⟨principleAx0_selfref nontrivialEnv, principleAx1_selfref nontrivialEnv,
    principleAx2_selfref nontrivialEnv, principleAx3_selfref nontrivialEnv,
    principleAx4_selfref nontrivialEnv, principleAx5_selfref nontrivialEnv,
    principleAx6_selfref nontrivialEnv, principleAx7_selfref nontrivialEnv⟩

/-! ## 全称实例（无标度） -/

example : AllAxiomsScaleFree nontrivialEnv (IsPrincipleAxiom nontrivialEnv) :=
  allAxiomsScaleFree_instance nontrivialEnv

/-- 判词不含尺度参数：值重标注下判词不变（公理 0/4 抽查）。 -/
example (g : nontrivialEnv.Value ≃ nontrivialEnv.Value)
    (b : PExpr nontrivialEnv) :
    (ax0judges nontrivialEnv b ↔ ax0judges nontrivialEnv (b.relabel g)) ∧
    (ax4judges nontrivialEnv b ↔ ax4judges nontrivialEnv (b.relabel g)) :=
  ⟨ax0judges_scaleFree nontrivialEnv g b, ax4judges_scaleFree nontrivialEnv g b⟩

/-- 公理集成员资格：八条皆在集内。 -/
example : IsPrincipleAxiom nontrivialEnv (principleAx0 nontrivialEnv) ∧
    IsPrincipleAxiom nontrivialEnv (principleAx7 nontrivialEnv) :=
  ⟨Or.inl rfl, Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr rfl))))))⟩
