import ThePrinciple

/-!
Probe P14 — 反射机制四件自检（PTT 第五阶段正题）

1. 公理自指：`selfProvableAxiom` 构造例 + `AxiomSelfRef` 见证（P1 不可能性已被超越）。
2. 完备自指：`SelfRefComplete` 见证（对无差异表达皆下判）。
3. 禁止可变自指：`stable_not_mutable`（稳定序列不漂移）+ `const_stable`。
4. 定义-经验统一：`DefExpUnited` 见证（承诺=自身、兑现=可证于自身）。
5. 规范判决元层：`verdict_content`（判词 = 判据失败，判词在 PTT 层出）。
-/

variable (a : PExpr nontrivialEnv)

/-- 公理自指：判断域包含自身（P1 类型墙已被表达载体跨越）。 -/
example : AxiomSelfRef nontrivialEnv (selfProvableAxiom nontrivialEnv a) :=
  self_provable_selfref nontrivialEnv a

/-- 完备自指：自描述无遗漏。 -/
example : SelfRefComplete nontrivialEnv (selfProvableAxiom nontrivialEnv a) :=
  self_provable_complete nontrivialEnv a

/-- 定义-经验统一：同一表达既立意义又可检验（P3 强制二分的解）。 -/
example : DefExpUnited nontrivialEnv (selfProvableFull nontrivialEnv a) :=
  self_provable_united nontrivialEnv a

/-- 禁止可变自指：稳定序列的判据不漂移。 -/
example (seq : ℕ → PAxiom nontrivialEnv) (h : StableSelfRef nontrivialEnv seq) :
    ¬ MutableSelfRef nontrivialEnv seq :=
  stable_not_mutable nontrivialEnv seq h

/-- 恒等序列稳定（判据永不漂移）。 -/
example (b : PAxiom nontrivialEnv) (h : AxiomSelfRef nontrivialEnv b) :
    StableSelfRef nontrivialEnv (fun _ => b) :=
  const_stable nontrivialEnv b h

/-- 规范判决元层：判词 = 判据失败（法庭判准的判据面）。 -/
example (s : nontrivialEnv.System) (t : nontrivialEnv.Time) :
    PVerdict nontrivialEnv s t ↔ ¬ CriterionOk nontrivialEnv s t :=
  verdict_content nontrivialEnv s t

/-- 全部公理自指（教义断言形）：对自指公理族成立。 -/
example : AllAxiomsSelfRef nontrivialEnv
    (fun x => ∃ y, x = selfProvableAxiom nontrivialEnv y) := by
  intro x hx
  obtain ⟨y, rfl⟩ := hx
  exact self_provable_selfref nontrivialEnv y
