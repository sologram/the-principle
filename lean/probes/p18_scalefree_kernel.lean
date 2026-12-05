import ThePrinciple

/-!
Probe P18 — 无标度实现 + 独立内核自检

1. 独立内核：`Kernel.lean` 在任意 `Sys`/`St`/`V` 三元组上成立（此处
   `Unit`/`Bool`/`Bool`）——`kdist_*`/`kproof_trans`/`kdist_le_steps` 不依赖 `Env`。
2. 内核无标度：值重标注（`Bool` 翻转等价）下 `kdist_relabel`/
   `kproof_relabel_iff` 不变；「对任何表达空间适用」由参数化见证。
3. 无标度实现（Env 侧）：`Env.rescale` 全迁移无 sorry；`scale_free`；
   五条涉 ℝ 公理迁移定理（含旧探针未覆盖的两个接口字段）。
4. 内核实例桥：`pdiffs_eq_kdiffs`/`pdist_eq_kdist`/`pproof_iff_kproof`
   逐点对应；PTT 层值重标注不变。
-/

/-! ## 1. 独立内核：任意表达空间 -/

def k0 : KExpr Unit Bool Bool where
  sys := ()
  shape := fun _ => false

def k1 : KExpr Unit Bool Bool where
  sys := ()
  shape := fun s => s

def k2 : KExpr Unit Bool Bool where
  sys := ()
  shape := fun _ => true

/-- 差异广度即距离：k0/k1 差一坐标（单步），k0/k2 差两坐标。 -/
example : KDist k0 k1 = 1 ∧ KDist k0 k2 = 2 := by
  constructor
  · have h : KDiffs k0 k1 = ({true} : Set Bool) := by
      ext s
      cases s <;> simp [KDiffs, k0, k1]
    simp [KDist, h]
  · have h : KDiffs k0 k2 = ({false, true} : Set Bool) := by
      ext s
      cases s <;> simp [KDiffs, k0, k2]
    have h2 : ({false, true} : Set Bool).encard = 2 := by
      rw [Set.encard_eq_coe_toFinset_card]
      decide
    simp [KDist, h, h2]

/-- 单步即一步证明；步数下界：距离 ≤ 步数。 -/
example : KStep k0 k1 ∧ KProofN k0 k1 1 ∧ KDist k0 k1 ≤ 1 := by
  have hstep : KStep k0 k1 := by
    refine Or.inl ⟨true, ?_, ?_⟩
    · simp [k0, k1]
    · intro τ hτ
      have hτfalse : τ = false := by
        cases τ with
        | false => rfl
        | true => simp at hτ
      simp [k0, k1, hτfalse]
  have hn : KProofN k0 k1 1 := KProofN.tail k0 k1 k1 0 hstep (KProofN.refl k1)
  exact ⟨hstep, hn, kdist_le_steps hn⟩

/-- 传递性（内核版演绎复合）。 -/
example (a b c : KExpr Unit Bool Bool)
    (hab : KProof a b) (hbc : KProof b c) : KProof a c :=
  kproof_trans hab hbc

/-! ## 2. 内核无标度：值重标注不变 -/

def swapBool : Bool ≃ Bool where
  toFun := not
  invFun := not
  left_inv := by
    intro b
    cases b <;> rfl
  right_inv := by
    intro b
    cases b <;> rfl

/-- 翻转取值后距离不变（k0/k2 互换仍差两坐标）。 -/
example : KDist (k0.relabel swapBool) (k2.relabel swapBool) = KDist k0 k2 :=
  kdist_relabel swapBool k0 k2

/-- 证明在值重标注下不变。 -/
example (a b : KExpr Unit Bool Bool) :
    KProof (a.relabel swapBool) (b.relabel swapBool) ↔ KProof a b :=
  kproof_relabel_iff swapBool a b

/-! ## 3. 无标度实现：Env 重标度全迁移 -/

def r2 : Rescale where
  c := 2
  c_pos := by norm_num

/-- 重标度环境整体成立（构造无 sorry）。 -/
example : Nonempty Env := ⟨nontrivialEnv.rescale r2⟩

example : ScaleFree nontrivialEnv := scale_free nontrivialEnv

/-- 五个涉 ℝ 公理字段的迁移内容（含两个接口字段）。 -/
example (s : nontrivialEnv.System)
    (h : nontrivialEnv.PropertyRightsClear s)
    (htc : r2.f (nontrivialEnv.TransactionCost s s) = 0) :
    nontrivialEnv.ParetoEfficient s :=
  axiom6_scale_invariant r2 s h htc

example (s : nontrivialEnv.System) :
    nontrivialEnv.DescribesCompletely (nontrivialEnv.Principle s) s ∧
      ∀ d : nontrivialEnv.Description,
        nontrivialEnv.DescribesCompletely d s →
          ¬ nontrivialEnv.Better d (nontrivialEnv.Principle s) :=
  axiom7_scale_invariant r2 s

example (s₁ s₂ : nontrivialEnv.System)
    (h : r2.f (nontrivialEnv.SocialCost s₁) ≤ r2.f (nontrivialEnv.SocialCost s₂)) :
    r2.f (nontrivialEnv.JusticeDegree s₁) ≥ r2.f (nontrivialEnv.JusticeDegree s₂) :=
  justice_scale_invariant r2 s₁ s₂ h

example (s : nontrivialEnv.System) (h : nontrivialEnv.Evolving s) :
    ∃ cr ∈ nontrivialEnv.crossingsOf (nontrivialEnv.hasBoundary s),
      r2.f (nontrivialEnv.Cost cr) + r2.f (nontrivialEnv.Competition cr) ≤ 0 :=
  unpriced_scale_invariant r2 s h

example (t : nontrivialEnv.Time)
    (h : (∃ s : nontrivialEnv.System, nontrivialEnv.CriteriaSound s t ∧
      ∃ σ ∈ nontrivialEnv.statesOf s,
        nontrivialEnv.valuationAt s t σ = Valuation.unassigned)) :
    ∃ s₁ s₂ : nontrivialEnv.System, r2.f (nontrivialEnv.TransactionCost s₁ s₂) > 0 :=
  freedom_tc_scale_invariant r2 t h

/-! ## 4. 内核实例桥 + PTT 层无标度 -/

example (a b : PExpr nontrivialEnv) :
    PDiffs nontrivialEnv a b =
      KDiffs (PExpr.toKernel a) (PExpr.toKernel b) ∧
    PDist nontrivialEnv a b =
      KDist (PExpr.toKernel a) (PExpr.toKernel b) ∧
    (PProof nontrivialEnv a b ↔
      KProof (PExpr.toKernel a) (PExpr.toKernel b)) :=
  ⟨pdiffs_eq_kdiffs a b, pdist_eq_kdist a b, pproof_iff_kproof a b⟩

/-- PTT 层值重标注不变（表达空间半句）。 -/
def swapVal (E : Env) : E.Value ≃ E.Value := Equiv.refl _

example (g : nontrivialEnv.Value ≃ nontrivialEnv.Value)
    (a b : PExpr nontrivialEnv) :
    PDist nontrivialEnv (a.relabel g) (b.relabel g) = PDist nontrivialEnv a b ∧
    (PProof nontrivialEnv (a.relabel g) (b.relabel g) ↔
      PProof nontrivialEnv a b) :=
  ⟨pdist_relabel g a b, pproof_relabel_iff g a b⟩
