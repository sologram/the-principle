import ThePrinciple

/-!
Probe P17 — 步数下界 + 流形结构 + 归纳/依赖深语义自检

1. 步数下界：`pdist_le_steps`（n 步证明的距离至多 n——证明长度不得小于差异广度）。
2. 流形结构：`PChart`（状态即坐标）、`PBall`（度量球：`pball_self`/`pball_mono`）、
   `PGeodesic`（测地线=最短证明：`pgeodesic_refl`/`pgeodesic_step`）。
3. 归纳深语义：`pinduction_principle`（构造子+单步封闭 ⇒ 闭包内全满足）。
4. 依赖深语义：`PDepPair`（Σ 型元素）+ `PDepApp`（Π 型取值）+ `pdeppair_typed`。
-/

variable (E : Env)

/-- 步数下界：n 步证明的距离至多 n（证明长度 ≥ 差异广度）。 -/
example (a b : PExpr E) {n : ℕ} (h : PProofN E a b n) : PDist E a b ≤ n :=
  pdist_le_steps E h

/-- 流形三件：图册自反、度量球自含与单调、测地线两构造。 -/
example (a : PExpr E) {r s : ℕ∞} (hrs : r ≤ s) :
    PChart E a = a.shape ∧
    a ∈ PBall E a 0 ∧
    (PBall E a r ⊆ PBall E a s) :=
  ⟨rfl, pball_self E a, pball_mono E a hrs⟩

example (a : PExpr E) (b : PExpr E) (h : PReduce1 E a b) :
    PGeodesic E a a 0 ∧ PGeodesic E a b 1 :=
  ⟨pgeodesic_refl E a, pgeodesic_step E h⟩

/-- 归纳原理：构造子满足 Q、Q 对单步封闭 ⇒ 构造子闭包内皆满足 Q。 -/
example (i : PInductive E) (Q : PExpr E → Prop)
    (hctors : ∀ c, c ∈ i.ctors → Q c)
    (hstep : ∀ x y, Q x → PStep E x y → Q y)
    (a : PExpr E) (ha : PCtorClosure E i a) : Q a :=
  pinduction_principle E i Q hctors hstep a ha

/-- 归纳外延：构造子即闭包成员。 -/
example (i : PInductive E) (c : PExpr E) (hc : c ∈ i.ctors) :
    PCtorClosure E i c :=
  pctor_closure_mem E i c hc

/-- 依赖深语义：依赖对（Σ）+ 依赖应用（Π）+ 投影判断。 -/
example (F : PDepType E) (a b : PExpr E) (hb : PDepJudgment E F a b) :
    PDepJudgment E F a b ∧ (PDepPair.mk a b hb).base = a :=
  ⟨hb, rfl⟩

example (F : PDepType E) (f : PExpr E → PExpr E) (a : PExpr E)
    (h : PDepJudgment E F a (f a)) :
    PDepPair E F :=
  PDepApp E F f a h

example (F : PDepType E) (p : PDepPair E F) : PDepJudgment E F p.base p.fiber :=
  pdeppair_typed E F p
