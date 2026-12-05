module

public import ThePrinciple.Closure

/-!
# SelfLoop — 自指闭环（判据裁自身）

the-7th-axiom.md 的元层收官件（公理 7 行遗留最后一项，⊘ 族）：

> **自指闭环：判据裁自身**（§十表）。自指不是循环论证，是最优性定义的
> 必然要求——原理服从自己的择优程序，判例过堂、更优即吸收（§五）。
> 第七公理判定自身所需的要素（**比对程序、吸收规则、双层、判例**）
> 已被全部表达，**循环即闭合**（§注）。注意区分：**闭环是定义的自洽，
> 可变自指才是谬误**（禁止可变自指：判据不变，表述可吸收）。

分层：Env 字段范式中判据是字段，不能以自身为输入（P1 族 ⊘）；PTT 以
表达为公理载体后，`PAxiom.judges` 可及于自身 `carrier`（`AxiomSelfRef`）。
本模块在此之上收口**闭环**：判据裁自身 + 判例过堂（自身进择优程序）+
判据齐全（四要素皆表达）⇒ 循环闭合、非谬误。自身剪枝的接受面见
`Closure.ShouldSelfPrune`（无豁免，文本层重组、判据不动）。
-/

@[expose] public section
variable (E : Env)

/-! ## 判例过堂 -/

/-- 判例（择优程序的审理对象）：原理自身亦须过堂——文本在程序中，
    可被更优接替（无豁免）。过堂 = 自身为吸收序列的起点。 -/
def Precedent (Better : PExpr E → PExpr E → Prop)
    (seq : ℕ → PAxiom E) (a : PAxiom E) : Prop :=
  seq 0 = a ∧ AbsorptionCommitment E Better seq

/-- **判例过堂定理**：自身判例的更优接替必被吸收——原理服从自己的
    择优程序（「判例过堂、更优即吸收」）。 -/
theorem self_precedent_heard {Better : PExpr E → PExpr E → Prop}
    {seq : ℕ → PAxiom E} {a a' : PAxiom E}
    (h : Precedent E Better seq a) (hb : Absorbs E Better a a') :
    ∃ m, seq m = a' := by
  obtain ⟨m, _, hm⟩ := h.2 0 a' (by rw [h.1]; exact hb)
  exact ⟨m, hm⟩

/-! ## 自指闭环 -/

/-- **自指闭环**（判据裁自身）：判据对自身成立，且判定自身所需的要素
    ——比对程序（`Better` 入参）、吸收规则（`AbsorptionCommitment`）、
    双层（`TwoLayerClosed`）、判例（自身过堂）——全部表达。循环处
    判据齐全，闭环即闭合（非缺失循环、非谬误）。 -/
structure SelfLoop (Better : PExpr E → PExpr E → Prop) where
  principle : PAxiom E
  seq : ℕ → PAxiom E
  /-- 判据裁自身：判断域包含自身载体（`AxiomSelfRef`） -/
  self_judge : AxiomSelfRef E principle
  /-- 判例过堂：自身即择优程序的审理对象（序列起点） -/
  self_precedent : Precedent E Better seq principle
  /-- 双层收口（含吸收规则）：科学层判据永恒 + 文本层吸收更优 -/
  two_layer : TwoLayerClosed E Better seq

/-- **闭环闭合定理**（「闭环是定义的自洽」）：要素齐全且判据不动——
    自指闭环非谬误，可变自指才是。 -/
theorem self_loop_closed {Better : PExpr E → PExpr E → Prop}
    (L : SelfLoop E Better) :
    AxiomSelfRef E L.principle ∧
      StableSelfRef E L.seq ∧
      AbsorptionCommitment E Better L.seq ∧
      ¬ MutableSelfRef E L.seq :=
  ⟨L.self_judge, L.two_layer.1, L.two_layer.2, two_layer_not_mutable E L.two_layer⟩

/-- 闭环的判据永恒面：循环中判据全同（科学层）。 -/
theorem self_loop_criteria_eternal {Better : PExpr E → PExpr E → Prop}
    (L : SelfLoop E Better) (n : ℕ) :
    (L.seq n).judges = L.principle.judges := by
  have h := L.two_layer.1.2 n
  rw [L.self_precedent.1] at h
  exact h

/-- 闭环的自身剪枝面：无豁免——不独立即应剪（内容不灭、判据不动，
    见 `Closure.self_prune_preserves_content`）。 -/
theorem self_loop_prunable {Better : PExpr E → PExpr E → Prop}
    (L : SelfLoop E Better) {P : Set (PAxiom E)}
    (h : ShouldSelfPrune E L.principle P) :
    DerivableFrom E L.principle (P \ {L.principle}) :=
  self_prune_preserves_content E h

/-- **判据齐全**（自指定理的元层面：「自指必须完备」）：自指闭环处
    判据无遗漏——`SelfRefComplete`（自描述无遗漏）+ 四要素齐（结构
    字段即表达见证）。缺失要素的循环不是闭环。 -/
def SelfLoopComplete (Better : PExpr E → PExpr E → Prop)
    (L : SelfLoop E Better) : Prop :=
  SelfRefComplete E L.principle

/-- 闭环见证：自证公理（判据裁自身）+ 双层序列（判例过堂、更优即吸收、
    判据不动）——四要素齐，循环闭合。 -/
def selfLoopWitness (j : PExpr E → Prop) (a0 a1 : PExpr E)
    (h0 : j a0) (h1 : j a1) : SelfLoop E (pairBetter E a0 a1) where
  principle := ⟨a0, j⟩
  seq := twoLayerSeq E j a0 a1
  self_judge := h0
  self_precedent := ⟨rfl, twoLayerSeq_absorbs E⟩
  two_layer := two_layer_witness E h0 h1

/-- 见证的完备自指（判据齐全 + 自描述无遗漏）：见证闭环完整。 -/
theorem selfLoopWitness_complete (j : PExpr E → Prop) (a0 a1 : PExpr E)
    (h0 : j a0) (h1 : j a1)
    (hc : ∀ b : PExpr E, PEq E b a0 → j b) :
    SelfLoopComplete E (pairBetter E a0 a1) (selfLoopWitness E j a0 a1 h0 h1) :=
  ⟨h0, hc⟩

end
