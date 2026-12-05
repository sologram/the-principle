import ThePrinciple

/-!
Probe P1 — 公理自指（axiom self-reference）

尝试：让公理的陈述本身成为被 `Correct` 判定的对象（公理 1 判定自身完备）。
预期：类型错误——公理是 Env 字段（命题），没有可作 System 的载体。
-/

/-- Attempt: judge the axiom statement itself with the completeness predicate. -/
def axiom_self_judged (E : Env) (t : E.Time) : Prop :=
  Correct E (E.count_zero_iff_correct) t
