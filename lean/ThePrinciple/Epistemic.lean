module

public import ThePrinciple.Basic

/-!
# Epistemic quadruple

Free / order / slavery / license on the two doctrine axes:
- axis 1 判据正确 (`CriteriaSound` = 完备, axiom 0+1);
- axis 2 未定状态 (`Decided` = 全已定 vs ¬ Decided = 存在未定).

两区域分离计数（the-4th-axiom.md §七「闭合判据，开放状态」）：
约束区缺口 `JudgmentGaps` + 开放区未定 `UnassignedCount`。全已定 =
两区同时闭合（`decided_iff_both_closed`）。自由的**字面形**即
「闭合判据，开放状态」：判据正确 + 约束区闭合 + 开放区保留未定。

Doctrine (the-4th-axiom.md): 无知 = 对未约束状态无预定判定（本体开放）;
自由 = 正确的无知. Evidence chain: Jaynes transfer
(principle-deduction.md §6) and the possibility-space intuition
(principle-anecdotes.md §3). **可能性自由 vs 实际行动能力**（§3 佚史区分）：
四元组的「自由」格是**可能性自由**（可能性空间开放），不是行动能力
（`ActionCapable`/`HasPower`）——二者正交，能力只在秩序格挂钩
（民主定理）。`Knows` is not used here; it serves
the "实为已知" annotations (放任's withholding face) elsewhere.
-/

@[expose] public section
variable (E : Env)

/-! ### 两区域分离计数的桥 -/

/-- 全已定 ↔ 两区同时闭合（约束区无缺口 ∧ 开放区无未定）——
    分离计数下的 `Decided` 刻画。 -/
theorem decided_iff_both_closed (s : E.System) (t : E.Time) :
    Decided E s t ↔ E.JudgmentGaps s t = 0 ∧ E.UnassignedCount s t = 0 := by
  constructor
  · intro h
    exact ⟨(E.count_zero_criteria_closed s t).2 (fun σ hin _ => h σ hin),
      (E.count_zero_iff_open_decided s t).2 (fun σ hin _ => h σ hin)⟩
  · intro ⟨hg, hu⟩
    intro σ hin
    by_cases hc : E.Constrained s t σ
    · exact (E.count_zero_criteria_closed s t).1 hg σ hin hc
    · exact (E.count_zero_iff_open_decided s t).1 hu σ hin hc

/-- 全已定 ⇒ 开放区无未定。 -/
theorem decided_open_zero (s : E.System) (t : E.Time) (h : Decided E s t) :
    E.UnassignedCount s t = 0 :=
  (decided_iff_both_closed E s t).1 h |>.2

/-! ### Epistemic quadruple -/

/-- 自由 = 正确的无知（合法开放）——「闭合判据，开放状态」字面形：
    判据正确 + 约束区闭合（判断所需已表达）+ 开放区保留未定
    （「判据正确的前提下，还开放着什么」）。**此即可能性自由**
    （principle-anecdotes.md §3）——不是实际行动能力（`ActionCapable`）。 -/
def Free (s : E.System) (t : E.Time) : Prop :=
  E.CriteriaSound s t ∧ E.JudgmentGaps s t = 0 ∧ E.UnassignedCount s t > 0

/-- 秩序 = 正确的已知（合法确定）：判据正确 ∧ 两区全定。 -/
def Order (s : E.System) (t : E.Time) : Prop :=
  E.CriteriaSound s t ∧ Decided E s t

/-- 奴役 = 错误的已知（补全冒充）：判据不正确 ∧ 两区全定。 -/
def Slavery (s : E.System) (t : E.Time) : Prop :=
  ¬ E.CriteriaSound s t ∧ Decided E s t

/-- 放任 = 错误的无知（伪开放）：判据不正确 ∧ 存在未定。
    三面（the-4th-axiom.md §五）：主体面（明知而装作不知）、制造面
    （审讯者式：为他人制造错误无知——对应 `ManufacturedBlocked`）、
    后果面（被隐性规则支配）。剪枝目标（§九：伪自由 = 放任）。 -/
def License (s : E.System) (t : E.Time) : Prop :=
  ¬ E.CriteriaSound s t ∧ ¬ Decided E s t

/-- 自由的旧形（CriteriaSound ∧ ¬Decided）与字面形等价——
    判据正确时刻经「判据正确 ⇒ 缺口闭合」桥（`criteria_sound_closes_gaps`）。 -/
theorem free_iff_sound_ignorant (s : E.System) (t : E.Time) :
    Free E s t ↔ E.CriteriaSound s t ∧ ¬ Decided E s t := by
  constructor
  · intro ⟨hs, hg, hu⟩
    refine ⟨hs, ?_⟩
    intro hd
    exact absurd (decided_open_zero E s t hd) (Nat.ne_of_gt hu)
  · intro ⟨hs, hnd⟩
    refine ⟨hs, E.criteria_sound_closes_gaps s t hs, ?_⟩
    by_contra hn
    apply hnd
    have hu : E.UnassignedCount s t = 0 := by
      have hle : ¬ (0 < E.UnassignedCount s t) := hn
      exact Nat.eq_zero_of_not_pos hle
    exact (decided_iff_both_closed E s t).2
      ⟨E.criteria_sound_closes_gaps s t hs, hu⟩

theorem free_order_exclusive (s : E.System) (t : E.Time) :
    ¬ (Free E s t ∧ Order E s t) := by
  intro ⟨hf, ho⟩
  exact absurd (decided_open_zero E s t ho.2) (Nat.ne_of_gt hf.2.2)

theorem free_slavery_exclusive (s : E.System) (t : E.Time) :
    ¬ (Free E s t ∧ Slavery E s t) := by
  intro ⟨hf, hs⟩
  exact absurd (decided_open_zero E s t hs.2) (Nat.ne_of_gt hf.2.2)

theorem free_license_exclusive (s : E.System) (t : E.Time) :
    ¬ (Free E s t ∧ License E s t) := by
  intro ⟨hf, hl⟩
  exact hl.1 hf.1

theorem order_slavery_exclusive (s : E.System) (t : E.Time) :
    ¬ (Order E s t ∧ Slavery E s t) := by
  intro ⟨ho, hs⟩
  exact hs.1 ho.1

theorem order_license_exclusive (s : E.System) (t : E.Time) :
    ¬ (Order E s t ∧ License E s t) := by
  intro ⟨ho, hl⟩
  exact hl.2 ho.2

theorem slavery_license_exclusive (s : E.System) (t : E.Time) :
    ¬ (Slavery E s t ∧ License E s t) := by
  intro ⟨hs, hl⟩
  exact hl.2 hs.2

/-! ### 可能性自由 vs 实际行动能力（佚史区分入组） -/

/-- **可能性自由**（principle-anecdotes.md §3：「自由即无知」的准确义）：
    可能性空间的开放——「缺少相关信息时，人们无法确定结果，也就保留了
    更多可能性」。四元组的「自由」格即此。 -/
def PossibilityFree (s : E.System) (t : E.Time) : Prop :=
  Free E s t

/-- **实际行动能力**（principle-anecdotes.md §3 区分项）：行动的现实能力
    ——与可能性自由**正交**（有自由无能力、有能力无自由皆可能）。
    教义只在**秩序格**挂钩（民主定理：集体 + 判据正确 + 全定 ⇒ 权势），
    不在自由格——「自由即无知」捕捉的是可能性自由，不是能力。 -/
def ActionCapable (s : E.System) : Prop := E.HasPower s

/-- 四元组「自由」格 = 可能性自由（命名面）。 -/
theorem freedom_is_possibility (s : E.System) (t : E.Time) :
    Free E s t ↔ PossibilityFree E s t :=
  Iff.rfl

/-- 能力在**秩序格**挂钩（民主定理的四元组读法）：集体 + 判据正确 +
    全定 ⇒ 实际行动能力。自由格无此挂钩——区分由此入组。 -/
theorem order_power_link (s : E.System) (t : E.Time)
    (h : E.IsCollective s ∧ Order E s t) : ActionCapable E s :=
  E.democracy_is_power s t h.1 h.2.1 ((decided_iff_both_closed E s t).1 h.2.2)

/-- 四元组分离面：同一时刻可能性自由与秩序格能力**不共存**——
    自由格报可能性空间的开放，能力随秩序格（权势）判定，    「可能性自由 vs 实际行动能力」在四元组上互斥定位。 -/
theorem possibility_free_excludes_order_power (s : E.System) (t : E.Time)
    (h : PossibilityFree E s t) : ¬ (E.IsCollective s ∧ Order E s t) :=
  fun hp => free_order_exclusive E s t ⟨h, hp.2⟩
