module

public import Mathlib.Data.Set.Basic

/-!
# Foundation — 边界基本定义

Terfyn 的共享基础：**表达、边界、边界关系、边界作用、边界判断**
（`terfyn.md` §2.6、`README.md` §4.1）。

核心假说：**类型是边界在形式系统中的表达**——本模块以抽象边界立定义；
`OnLean/` 在 Lean 的类型系统上研究其实例化（M1–M5），
`AsLean/` 在此之上建立原生边界形式系统（B0–B3）。

**边界律**：边界作用取**幂等律** `B(B(x)) = B(x)`（闭包/内部语义），
不是 `∂∂ = 0`（链复形）——误用后者即走偏方向（`terfyn.md` §2.3）。
-/

@[expose] public section

/-- **表达**（Expression）：形式系统中可被判断的对象。 -/
structure Expr where
  /-- 表达的标识（句法面）；AsLean 起充实 -/
  id : Nat

/-- **边界**（Boundary）：表达的适用范围的划定——类型在形式系统中的对应物。
    `covers e` 表示表达 `e` 落在该边界的适用范围内。 -/
structure Boundary (E : Type) where
  /-- 适用范围 -/
  covers : E → Prop

/-- **边界关系**（边界包含）：`B₁ ⊆ B₂`——B₁ 的适用范围含于 B₂。
    子类型的原理语义（`terfyn.md` §2.6）。 -/
def Boundary.Subset {E : Type} (B₁ B₂ : Boundary E) : Prop :=
  ∀ e : E, B₁.covers e → B₂.covers e

/-- **边界作用**（Boundary action）：表达空间上的算子 `B : X → X`。 -/
def BoundaryAction (E : Type) : Type := E → E

/-- 幂等性（**边界律**）：`B(B(x)) = B(x)`。 -/
def BoundaryAction.Idempotent {E : Type} (B : BoundaryAction E) : Prop :=
  ∀ x : E, B (B x) = B x

/-- **边界判断**（Boundary judgment）：`Γ ⊢ e : B`——表达 `e` 满足边界 `B`
    （类型判断的原理语义）。 -/
def BoundaryJudgment {E : Type} (B : Boundary E) (e : E) : Prop :=
  B.covers e

/-! ## 闭包算子语义（`README.md` §4.2） -/

/-- 边界作用的集合形：`B : P(X) → P(X)`——闭包算子语义的研究对象。 -/
def SetAction (E : Type) : Type := Set E → Set E

/-- 闭包算子三公理：扩张、单调、幂等——边界作用解释为闭包算子的条件
    （不预先假定适用，须经定义和模型研究确定）。 -/
structure IsClosure {E : Type} (B : SetAction E) : Prop where
  /-- 扩张性：`A ⊆ B(A)` -/
  extensive : ∀ A : Set E, A ⊆ B A
  /-- 单调性：`A ⊆ C → B(A) ⊆ B(C)` -/
  monotone : ∀ {A C : Set E}, A ⊆ C → B A ⊆ B C
  /-- 幂等性（边界律）：`B(B(A)) = B(A)` -/
  idempotent : ∀ A : Set E, B (B A) = B A

end
