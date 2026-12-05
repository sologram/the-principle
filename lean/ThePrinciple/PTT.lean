module

public import ThePrinciple.Basic

/-!
# PTT — Principle Type Theory (foundation layer)

事物原理自己的形式体系（type/mimo.md 的第五阶段目标；此处兑现其地基）。
核心假说：**类型是边界在形式系统中的表达**。本模块兑现
**表达层**（表达先于演绎）与类型论映射表的核心对应：

| 类型论 | 原理术语 | 本模块 |
|---|---|---|
| Expression | 表达 | `PExpr` |
| Type | 边界 | `PType`（边界 + 其载体系统） |
| Typing | 边界判断 | `PTyping` |
| Proof | 差异收敛 | `PProof` |
| Equality | 无差异关系 | `PEq`（公理 0「存在即差异」之反面） |
| — | 不存在 = 错误（的存在） | `PNonexistent` = `PWrong`（表达层恒等式） |

开放项（PTT 必须超越 Env 字段范式的原因，见 expression-gaps.md §4）：
公理自指（P1：字段式编码中公理无载体可判）、定义与经验的统一（P3）、
完备自指/禁止可变自指、规范判决的元层。其余映射项（Context=已知条件、
Proposition=待判断表达、Function=转换、Dependent Type=条件边界等）待续。
-/

@[expose] public section
variable (E : Env)

/-- 表达 (Expression) — PTT 的原语：对事物及其关系的确定。此处取为
    系统状态空间上的取值形态（一个确定视角）。表达先于演绎。 -/
structure PExpr where
  sys : E.System
  shape : E.State → Valuation E.Value

/-- 差异集合：两表达分歧之处。存在即差异（公理 0）→ 等即无差异。 -/
def PDiffs (a b : PExpr E) : Set E.State := {σ | a.shape σ ≠ b.shape σ}

/-- Equality = 无差异关系：两表达处处不异即等。 -/
def PEq (a b : PExpr E) : Prop := PDiffs E a b = ∅

/-- 单步（差异消除步）：恰一个状态的取值变化（坐标步），或无差异（等同步）。
    单步不得跨坐标——禁止瞬移。 -/
def PStep (a b : PExpr E) : Prop :=
  (∃ σ, a.shape σ ≠ b.shape σ ∧ ∀ τ, τ ≠ σ → a.shape τ = b.shape τ) ∨ PEq E a b

/-- 证明是差异的收敛 (Proof = convergence of differences)：自 a 经单步链
    抵达与 b 无差异处。轨迹不必单调（单条轨迹可有倒退，收敛看抵达）；
    瞬移（一步跨多个坐标）不是证明。 -/
inductive PProof : PExpr E → PExpr E → Prop where
  | refl (a : PExpr E) : PProof a a
  | tail {a b c : PExpr E} : PStep E a b → PProof b c → PProof a c

/-- 类型是边界在形式系统中的表达：PType = 边界 + 其载体系统
    （该系统的边界恰是它）。 -/
structure PType where
  b : E.Boundary
  carrier : E.System
  bound : E.hasBoundary carrier = b

/-- Typing = 边界判断：表达落进类型的载体，即在界内。 -/
def PTyping (τ : PType E) (a : PExpr E) : Prop := a.sys = τ.carrier

/-- 表达层的「不存在」：对系统全部状态均无预定判定的表达。 -/
def PNonexistent (a : PExpr E) : Prop :=
  ∀ σ ∈ E.statesOf a.sys, a.shape σ = Valuation.unassigned

/-- 表达层的「错误（的存在）」。 -/
def PWrong (a : PExpr E) : Prop := PNonexistent E a

/-! ## 可证事实 -/

/-- 自反性：零步即自证。 -/
theorem pproof_refl (a : PExpr E) : PProof E a a :=
  PProof.refl a

/-- 等即无差异的对称性。 -/
theorem pdiffs_symm (a b : PExpr E) : PDiffs E a b = PDiffs E b a := by
  ext σ
  exact ⟨fun h => Ne.symm h, fun h => Ne.symm h⟩

/-- 无差异即有证：等同步即收敛。 -/
theorem peq_pproof (a b : PExpr E) (h : PEq E a b) : PProof E a b :=
  PProof.tail (Or.inr h) (PProof.refl b)

/-- 演绎复合（传递性）：a 证 b、b 证 c ⇒ a 证 c——单步链可衔接。 -/
theorem pproof_trans {a b c : PExpr E} (hab : PProof E a b) (hbc : PProof E b c) :
    PProof E a c := by
  have hgen : ∀ (x y : PExpr E), PProof E x y → ∀ z, PProof E y z → PProof E x z := by
    intro x y hxy
    induction hxy with
    | refl => intro z hz; exact hz
    | tail s _ ih => intro z hz; exact PProof.tail s (ih z hz)
  exact hgen a b hab c hbc

/-- n 步证明（证明长度的命题化）：恰 n 个单步的证明链。Prop 归纳不能
    大消去到 ℕ（不可从证明提取步数），故长度以计数谓词表达。 -/
inductive PProofN : PExpr E → PExpr E → ℕ → Prop where
  | refl (a : PExpr E) : PProofN a a 0
  | tail (a b c : PExpr E) (n : ℕ) :
      PStep E a b → PProofN b c n → PProofN a c (n + 1)

theorem pproofN_to_pproof {a b : PExpr E} {n : ℕ} (h : PProofN E a b n) :
    PProof E a b := by
  induction h with
  | refl => exact PProof.refl _
  | tail _ _ _ _ s _ ih => exact PProof.tail s ih

theorem pproof_to_pproofN (a b : PExpr E) (h : PProof E a b) :
    ∃ n, PProofN E a b n := by
  induction h with
  | refl => exact ⟨0, PProofN.refl _⟩
  | tail s _ ih =>
    obtain ⟨n, hn⟩ := ih
    exact ⟨n + 1, PProofN.tail _ _ _ _ s hn⟩

/-- **不存在 = 错误（的存在）**——表达层恒等式（principle-anecdotes.md §11）：
    表达可以存在而其所指不存在；本形式化取「全无预定判定的表达 = 错误存在」。 -/
theorem nonexistent_is_wrong (a : PExpr E) : PNonexistent E a ↔ PWrong E a :=
  Iff.rfl

/-- 类型判断即边界判断（映射表 Typing ↔ 边界判断 的字面化）。 -/
theorem typing_is_boundary_judgment (τ : PType E) (a : PExpr E) :
    PTyping E τ a ↔ a.sys = τ.carrier :=
  Iff.rfl

end
