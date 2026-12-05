module

public import ThePrinciple.Quadruples

/-!
# Justice

`Just` (friction-lowering relative to a named baseline), the justice
measurement theorem, and the statement of Hegel's theorem.
-/

@[expose] public section
variable (E : Env)

/-! ### Justice -/

/--正义 = 效率 = 降低互动摩擦（the-6th-axiom.md 引语）：S 相对基准安排 S₀，
    在其边界 B 内降低社会交易成本。**显名条款**：判词必带基准——S₀ 不显名则
    判词不出，故判词即对（S | S₀）；B 按全称管辖取全（受害方成本入账——把
    受害者划出边界的「低摩擦」判为边界失效，不是正义）。正义是范畴，正义度
    （TC 比较）是工程层标注；目标是**可行下界，不是零**（零 TC = 零自由，
    见 `freedom_blocks_zero_tc`）。旧版的零 TC 合取束（PropertyRightsClear ∧
    TC = 0 ∧ Pareto）是科斯理想化条款的误用——产权明晰归第一公理（正确），
    正义只判降摩擦（好 = 效率）。 -/
def Just (s s₀ : E.System) : Prop :=
  E.SocialCost s < E.SocialCost s₀

/-- 正义度反比于社会交易成本（正义测量定理的内容面：`JusticeDegree`
    对 `SocialCost` 逆单调）. -/
theorem justice_degree_antitone (s₁ s₂ : E.System)
    (h : E.SocialCost s₁ ≤ E.SocialCost s₂) :
    E.JusticeDegree s₁ ≥ E.JusticeDegree s₂ :=
  E.justice_measurement_theorem s₁ s₂ h

/-! ## Hegel's theorem -/

/-- 黑格尔定理（陈述）：系统不从历史学习——代际尺度的兑现链断裂，
    是降摩擦趋势（第二公理）的 DDoS（the-6th-axiom.md §八、注 7）：
    攻击使趋势慢、非单调，不使趋势被驳倒。已兑现为 `Env.hegel_theorem`
    公理字段（定理层待遇，同爱智慧定律）；本 def 为陈述形，
    证明见 `Theorems.hegel_cashed`。 -/
def HegelTheorem (E : Env) : Prop := ∀ s, ¬ E.LearnsFromHistory s
