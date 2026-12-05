module

public import ThePrinciple.PTT
public import ThePrinciple.Pruning

/-!
# Reflection layer — PTT 第五阶段正题

反射机制四件（expression-gaps.md §4 的 ⊘ 项，此处落地）：
**公理自指、定义-经验统一、完备自指、规范判决元层**。

关键跃迁：Env 字段范式中公理是 Prop（无载体），自指不可构造
（P1 探针：`Correct` 判公理——Prop 与 System 类型不配）。PTT 给公理以
**表达载体**（`PAxiom.carrier : PExpr E`），公理遂可被判断——包括被自身
判断，公理自指落地为可构造、可证的关系。相应地：

- **公理自指**：`AxiomSelfRef`（判断域包含自身）+ 构造例 `selfProvableAxiom`
- **完备自指**：`SelfRefComplete`（自描述无遗漏）+ 见证；**禁止可变自指**：
  `MutableSelfRef`/`StableSelfRef` + `stable_not_mutable`
- **定义-经验统一**：`PAxiomFull`（承诺/兑现/完备三角色一表达）+
  `DefExpUnited` + 见证——P3 强制二分（def=rfl 平凡 / axiom=纯假定）的解
- **规范判决元层**：`PVerdict`——判词在 PTT 层出，不是对象语言定理
  （法庭判准：判定全称、深究有限；域外执法）
-/

@[expose] public section
variable (E : Env)

/-! ## 公理自指 -/

/-- 公理（PTT 层）：判断形表达 + 其判断关系。与 Env 字段不同，公理在此
    有载体（表达），故可被判断——包括被自身判断。 -/
structure PAxiom where
  carrier : PExpr E
  judges : PExpr E → Prop

/-- 公理自指：公理的判断关系及于自身表达（判断域包含自身）。 -/
def AxiomSelfRef (a : PAxiom E) : Prop := a.judges a.carrier

/-- 全部公理自指（纲要：全部公理无标度，且自指）——教义断言形。 -/
def AllAxiomsSelfRef (A : PAxiom E → Prop) : Prop :=
  ∀ a, A a → AxiomSelfRef E a

/-! ## 完备自指 / 禁止可变自指 -/

/-- 完备自指：自指无遗漏——对与自身无差异（等同）的表达皆下判，
    自描述覆盖自身全部内容。 -/
def SelfRefComplete (a : PAxiom E) : Prop :=
  AxiomSelfRef E a ∧ ∀ b : PExpr E, PEq E b a.carrier → a.judges b

/-- 可变自指：自指成立但判断关系漂移（文本更新改变了判据）——禁止。 -/
def MutableSelfRef (seq : ℕ → PAxiom E) : Prop :=
  (∀ n, AxiomSelfRef E (seq n)) ∧ (∃ n, (seq n).judges ≠ (seq 0).judges)

/-- 稳定自指：自指成立且判据不动——表述可吸收，判据不移。 -/
def StableSelfRef (seq : ℕ → PAxiom E) : Prop :=
  (∀ n, AxiomSelfRef E (seq n)) ∧ (∀ n, (seq n).judges = (seq 0).judges)

/-! ## 定义-经验统一 -/

/-- 公理以承诺立，以兑现验，以完备判（the-2nd-axiom.md §三）：
    同一表达的三个角色，不分定义侧/经验侧。 -/
structure PAxiomFull where
  base : PAxiom E
  commit : PExpr E
  cash : PExpr E → Prop

/-- 定义-经验统一：承诺本身经得起兑现检验——同一表达既立意义（定义）
    又可检验（经验），公理资格不因该区分而变（P3 的 PTT 解）。 -/
def DefExpUnited (a : PAxiomFull E) : Prop :=
  a.cash a.commit ∧ a.base.judges a.commit

/-! ## 规范判决元层 -/

/-- 规范判决（元层）：原理对系统出判词。判词在 PTT 层渲染，不是对象
    语言定理（法庭判准：判定全称、深究有限；域外执法定理）。内容取剪枝
    判词——该剪即应判（`ShouldPrune`，其判据面见剪枝定理）。 -/
def PVerdict (s : E.System) (t : E.Time) : Prop := ShouldPrune E s t

/-! ## 可证事实：自指的构造、稳定性与判决内容 -/

/-- 自指公理构造例：以「可证于自身」为判断关系——判断域包含自身
    （`pproof_refl` 见证）。Env 范式中此构造不可能（P1）；PTT 以表达为
    公理载体，自指落地。 -/
def selfProvableAxiom (a : PExpr E) : PAxiom E where
  carrier := a
  judges := fun b => PProof E b a

theorem self_provable_selfref (a : PExpr E) :
    AxiomSelfRef E (selfProvableAxiom E a) :=
  pproof_refl E a

/-- 完备自指见证：对与自身无差异的表达皆下判（`peq_pproof`）。 -/
theorem self_provable_complete (a : PExpr E) :
    SelfRefComplete E (selfProvableAxiom E a) :=
  ⟨pproof_refl E a, fun b hb => peq_pproof E b a hb⟩

/-- 定义-经验统一见证：承诺 = 自身，兑现 = 可证于自身——同一表达既立又验。 -/
def selfProvableFull (a : PExpr E) : PAxiomFull E where
  base := selfProvableAxiom E a
  commit := a
  cash := fun b => PProof E b a

theorem self_provable_united (a : PExpr E) :
    DefExpUnited E (selfProvableFull E a) :=
  ⟨pproof_refl E a, pproof_refl E a⟩

/-- 禁止可变自指：稳定自指的序列不漂移——判据不动，表述可吸收。 -/
theorem stable_not_mutable (seq : ℕ → PAxiom E) (h : StableSelfRef E seq) :
    ¬ MutableSelfRef E seq := by
  intro hm
  obtain ⟨_, n, hne⟩ := hm
  exact hne (h.2 n)

/-- 恒等序列是稳定自指的（判据永不漂移）。 -/
theorem const_stable (a : PAxiom E) (h : AxiomSelfRef E a) :
    StableSelfRef E (fun _ => a) :=
  ⟨fun _ => h, fun _ => rfl⟩

/-- 规范判决的判据面：判词 = 判据失败（剪枝定理的 CriterionOk 形）。 -/
theorem verdict_content (s : E.System) (t : E.Time) :
    PVerdict E s t ↔ ¬ CriterionOk E s t :=
  pruning_theorem E s t

end
