import ThePrinciple

/-!
Probe P15 — 表达空间结构 + 演绎原语 + 映射项兑现自检

1. 度量：`pdist_self`/`pdist_symm`/`pdist_triangle`（伪度量三律）。
2. 演绎：`derivable_of_mem`/`closure_mono`（演绎闭包单调）。
3. 演化：`preduce1_dist`（单步距离 = 1）/`preduce1_pproof`（单步即一步演绎）。
4. 映射锚点：`ptypeof_typing`（边界识别自反）/`psubtype_refl`（边界包含自反）
   及 15 项锚点的实例化。
-/

variable (E : Env)

/-- 度量三律。 -/
example (a b c : PExpr E) :
    PDist E a a = 0 ∧ PDist E a b = PDist E b a ∧
      PDist E a c ≤ PDist E a b + PDist E b c :=
  ⟨pdist_self E a, pdist_symm E a b, pdist_triangle E a b c⟩

/-- 演绎：前提集内的表达可演绎出自己；闭包单调。 -/
example (P Q : Set (PExpr E)) (a : PExpr E) (ha : a ∈ P) (h : P ⊆ Q) :
    PDerivable E P a ∧ PClosure E P ⊆ PClosure E Q :=
  ⟨derivable_of_mem E P a ha, closure_mono E h⟩

/-- 演化一步：距离为 1，且是合法的演绎步。 -/
example (a b : PExpr E) (h : PReduce1 E a b) :
    PDist E a b = 1 ∧ PProof E a b :=
  ⟨preduce1_dist E a b h, preduce1_pproof E a b h⟩

/-- 映射锚点：边界识别自反 + 边界包含自反 + 检查=判断。 -/
example (a : PExpr E) (τ : PType E) :
    PTyping E (PTypeOf E a) a ∧ PSubtype E τ τ :=
  ⟨ptypeof_typing E a, psubtype_refl E τ⟩

example (τ : PType E) (a : PExpr E) :
    PTypeCheck E τ a ↔ PTyping E τ a :=
  Iff.rfl

/-- 15 项锚点实例化（映射兑现的存在性见证）。 -/
example (a : PExpr E) (τ : PType E) (j : PAxiom E) :
    let _ : PTerm E := a
    let _ : PProp E := a
    let _ : PContext E := (∅ : Set (PExpr E))
    let _ : PFunction E := id
    let _ : PDepType E := fun _ => τ
    (∃ i : PInductive E, i.typ = τ) ∧
    (∃ u : PUniverse E, u.levels 0 = τ) ∧
    (PJudgment E j a ∨ ¬ PJudgment E j a) ∧
    PInfers E a (PTypeOf E a) ∧
    (PNormal E a ∨ ¬ PNormal E a) :=
  ⟨⟨⟨∅, τ⟩, rfl⟩, ⟨⟨fun _ => τ⟩, rfl⟩, Classical.em _, rfl, Classical.em _⟩

example (a : PExpr E) (h : PInduction E ∅ a) : False := by
  obtain ⟨x, hx, _⟩ := h
  exact absurd hx (by simp)

/-- 收敛形式：跳变目标 b 在 b 自身处无演化步（自反即正规）。 -/
example (b : PExpr E) : PNormal E b → ¬ PReduce1 E b b := fun h hp => h ⟨b, hp⟩
