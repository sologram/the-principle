import ThePrinciple

/-!
Probe P21 — 自指闭环（判据裁自身）自检

1. 判例过堂：`self_precedent_heard`——自身判例的更优接替必被吸收
   （「判例过堂、更优即吸收」）。
2. 自指闭环：`selfLoopWitness` 见证（自证公理 + 双层序列，四要素齐）。
3. 闭合定理：`self_loop_closed`（闭环是定义的自洽，非谬误）+
   判据永恒 + 自身剪枝无豁免 + 判据齐全（`SelfLoopComplete`）。
-/

/-! ## 1. 判例过堂 -/

example (Better : PExpr nontrivialEnv → PExpr nontrivialEnv → Prop)
    (seq : ℕ → PAxiom nontrivialEnv) (a a' : PAxiom nontrivialEnv)
    (h : Precedent nontrivialEnv Better seq a)
    (hb : Absorbs nontrivialEnv Better a a') :
    ∃ m, seq m = a' :=
  self_precedent_heard nontrivialEnv h hb

/-! ## 2. 自指闭环见证 -/

def c0 : PExpr nontrivialEnv where
  sys := false
  shape := fun _ => Valuation.unassigned

def c1 : PExpr nontrivialEnv where
  sys := false
  shape := fun s => if s then Valuation.assigned () else Valuation.unassigned

def jOk : PExpr nontrivialEnv → Prop := fun _ => True

/-- 见证：自证公理（判据裁自身）+ 双层序列（判例过堂、更优即吸收、判据不动）。 -/
def loopW : SelfLoop nontrivialEnv (pairBetter nontrivialEnv c0 c1) :=
  selfLoopWitness nontrivialEnv jOk c0 c1 (by simp [jOk]) (by simp [jOk])

example : AxiomSelfRef nontrivialEnv loopW.principle ∧
    Precedent nontrivialEnv (pairBetter nontrivialEnv c0 c1) loopW.seq loopW.principle ∧
    TwoLayerClosed nontrivialEnv (pairBetter nontrivialEnv c0 c1) loopW.seq :=
  ⟨loopW.self_judge, loopW.self_precedent, loopW.two_layer⟩

/-! ## 3. 闭合定理 -/

/-- 闭环闭合：自指 + 判据永恒 + 吸收开放 + 非可变自指（非谬误）。 -/
example :
    AxiomSelfRef nontrivialEnv loopW.principle ∧
    StableSelfRef nontrivialEnv loopW.seq ∧
    AbsorptionCommitment nontrivialEnv (pairBetter nontrivialEnv c0 c1) loopW.seq ∧
    ¬ MutableSelfRef nontrivialEnv loopW.seq :=
  self_loop_closed nontrivialEnv loopW

/-- 判据永恒面：循环中判据全同（科学层）。 -/
example (n : ℕ) : (loopW.seq n).judges = loopW.principle.judges :=
  self_loop_criteria_eternal nontrivialEnv loopW n

/-- 判例过堂于见证：更优接替必达（c1 吸收 c0）。 -/
example : ∃ m, loopW.seq m = ⟨c1, jOk⟩ :=
  self_precedent_heard nontrivialEnv loopW.self_precedent
    ⟨⟨rfl, rfl⟩, rfl⟩

/-- 判据齐全：见证的自指完备（自描述无遗漏）。 -/
example (hc : ∀ b : PExpr nontrivialEnv, PEq nontrivialEnv b c0 → jOk b) :
    SelfLoopComplete nontrivialEnv (pairBetter nontrivialEnv c0 c1) loopW :=
  selfLoopWitness_complete nontrivialEnv jOk c0 c1 (by simp [jOk]) (by simp [jOk]) hc

/-- 自身剪枝面：无豁免（内容不灭、判据不动）。 -/
example (P : Set (PAxiom nontrivialEnv))
    (h : ShouldSelfPrune nontrivialEnv loopW.principle P) :
    DerivableFrom nontrivialEnv loopW.principle (P \ {loopW.principle}) :=
  self_loop_prunable nontrivialEnv loopW h
