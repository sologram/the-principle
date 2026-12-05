# 表达能力探针实验记录

对 `expression-gaps.md` §4 结构性缺口（⊘）的实验检验。探针源码在 `probes/`，用
`lake env lean probes/<file>.lean` 运行。判据：陈述类型良构 = 可表达（✗）；类型/构造层面失败 = 结构性不可表达（⊘）。

## P1 公理自指 —— ⊘ 证实

`probes/p1_selfref.lean`：让公理陈述本身被 `Correct` 判定（公理 1 判定自身完备）。

```
error: Application type mismatch: The argument
  E.count_zero_iff_correct
has type
  ∀ (s : E.System) (t : E.Time), ...   of sort `Prop`
but is expected to have type
  E.System   of sort `Type`
```

公理是 Env 字段（命题），没有可作 System/State 的载体。错误是类型层面的，不是证明技巧问题——**结构性不可表达，证实**。

## P2 无标度 —— ⊘ 推翻（改判 ✗）

`probes/p2_scale.lean`：`Rescale`（保零单调变换）+ `Env.rescale`（ℝ 值字段经 f 重标度，其余载体不动）。

结果：**整体类型良构，编译通过**。仅三个涉 ℝ 公理需迁移证明（`sorry` 占位）：
`axiom_6_coase`（f 0 = 0 保 "TC s s = 0"）、`axiom_7`（单调 f 保 ≤）、`justice_measurement_theorem`（单调 f 保 ≤ / ≥）。

结论：「公理在重标度下不变」在该范式中**可表达**，只是未实现。`expression-gaps.md` 中无标度一项从 ⊘ 改判 ✗。拆分后遗留 ⊘ 的只剩「对任何表达空间皆适用」半句——它依赖尚不存在的表达空间概念。

## P3 定义与经验的统一 —— ⊘ 证实（带注记）

`probes/p3_unity.lean`：两条路线都良构，合并态不可达。

- **路线 A**（`Correct` 由定义给出）：`axiom1_as_definition : (Correct E s t) = (...) := rfl`——公理等式可证，但作为规律**无内容**（rfl）。
- **路线 B**（正确性谓词为未解释字段 `Correct'`）：`axiom_1_identity` 成为纯假定——作为定义**无约束**，词义依赖模型。

`unity_of_definition_and_experience`（要求两路线重合）只能取其一：要么退回 A（平凡），要么留在 B（模型相对）。「同一陈述既是意义构成（定义）又是可检验规律」在类型论中无单一构造，**证实**。

注记：纲要的弱主张「是定义还是经验陈述，不影响其公理资格」两条路线都满足——缺口只在「统一」这个强主张上。

## 历史尝试证据（the_principle_1.lean，前任正典）

非探针，但为 ⊘ 提供独立佐证：

1. **禁止可变自指的退化**（行 332-333）：
   ```lean
   axiom self_reference_theorem :
     ∀ s, SelfReferential s → (∀ t, Correct s t) ∧ (∀ _t₁ _t₂, env.statesOf s = env.statesOf s)
   ```
   第二合取项 `statesOf s = statesOf s` 是 `rfl` 重言——「自指语义稳定」的编码尝试退化为平凡相等。正典版已删去该合取项（只保留完备性半边），更诚实。
2. **绝对真理定理的模态丢失**（行 335-338）：`absolute_truth_theorem` 成了公理 0 的直接应用，「不以人的理解与接受为条件」的模态内容无对应物。
3. **叠加定理的空心化**（行 342-345）：`superposition_theorem` 仅重新应用前提 `h₁`，「完备知识提取之并保持正确」的内容全失。

模式一致：纲要定理被塞进 Env 字段范式后退化为重言或公理直接应用——**范式使教义定理失活**，这是比单项缺口更一般的发现。

## P4 公理 4 修正后语义自检 —— 通过

`probes/p4_free.lean`：公理 4 修正（方向①）后的验证探针。

- `free_requires_ignorance : Free E s t → 0 < UnassignedCount s t`——自由要求存在未定状态（旧定义下此命题与 `Correct` 矛盾、不可证；新定义下一行可证）。
- `free_requires_sound_criteria : Free E s t → CriteriaSound s t`。
- 非平凡模型见证 `Free nontrivialEnv false 1` 通过。

结果：`lake env lean probes/p4_free.lean` 零错误。四元组两轴（判据正确 × 未定状态）语义归位。

## P5 公理 3 修正后语义自检 —— 通过

`probes/p5_axiom3.lean`：公理 3 量词缺陷修复后的验证探针。

- `old_shape_unsatisfiable`：旧编码形状（`∀ t₁ t₂` 无守卫）在阻塞 ∧ 少数者博弈成立时直接导出 `trace t ≠ trace t`（`absurd rfl`）——**旧字段迫使两谓词永假，公理零内容**，这是修复的直接证据。
- `true_is_a_game` + `churn_witness`：`nontrivialEnv` 中 `true` 非真空地满足公理 3——相互依赖 ∧ 后果先于感知成立，边界 trace 逐时翻动（`traceOf t = t`），`axiom_3` 给出实义的持续动荡。

结果：`lake env lean probes/p5_axiom3.lean` 零错误。公理 3 从真空变为非真空可检验。

## P6 公理 4 接口公理非真空见证 —— 通过

`probes/p6_axiom4_interfaces.lean`：公理 2/3 ↔ 4 接口公理的验证探针。

- `variation_space_witness`：无知是变异空间——演化系统 `false` 在 t = 0 有未定状态（`ignorance_variation_space` 给出实义见证）。
- `trend_and_variation_coexist`：`axiom_2_trend`（完备趋势）与 `ignorance_variation_space`（变异空间）在同一模型中共存——二者无矛盾（完整两区域拆分仍是遗留项）。
- `freedom_floor_instance`：`Free false 1` 实例经 `freedom_blocks_floor` 推出存在被阻塞系统（`true` 基线阻塞）——「自由使阻塞不可归零」非真空。
- 双侧实例：`Free false 1 ∧ InformationBlocked true 1` 同时成立。

结果：`lake env lean probes/p6_axiom4_interfaces.lean` 零错误。

## P7 公理 5 修正后语义自检 —— 通过

`probes/p7_axiom5.lean`：公理 5（意义即价格）修正后的验证探针。

- `meaning_iff_price_pos`：`Meaning` 清理（去 deprecated `setOf`）后恒等成立。
- `unpriced_witness` + `priced_witness`：演化系统 `false` 同时见证未定价跨界（意义的自由）与已定价跨界（意义的秩序）——`unpriced_variation_space` 非真空。
- `priceless_iff_unpriced`：`PrunePriceless`（由 `= 0` 改 `¬ Meaning`）与 `Meaning` 阈值一致。

结果：`lake env lean probes/p7_axiom5.lean` 零错误。

## P8 公理 6 修正后语义自检 —— 通过

`probes/p8_axiom6.lean`：公理 6（正义即效率）重设计后的验证探针。

- `just_iff_lowers_friction`：显名条款形态——`Just s s₀ ↔ SocialCost s < SocialCost s₀`。
- `just_with_nonzero_tc`：**理想化零 TC 条款不再内嵌于正义定义**——`Just true false` 成立而 `TC true false = 1 ≠ 0`（正义判降摩擦，不判零摩擦）。
- `tc_floor_instance`：`Free false 1` 经 `freedom_blocks_zero_tc` 推出存在正交易成本（零 TC = 零自由）。
- `nontrivial_pseudo_just_pruned` 实义成立（`false` 声称正义、比基准 `true` 摩擦更高）；`measurement_on_social_cost` 走 SocialCost 形。

结果：`lake env lean probes/p8_axiom6.lean` 零错误。

## P9 公理 7 修正后语义自检 —— 通过

`probes/p9_axiom7.lean`：公理 7（原理即最优）修正后的验证探针。

- `axiom7_step1`/`axiom7_step2`：两步不可倒置的形态——先判正确（完备）、再比最优（正确集合内无更优），比较项只量化完备描述。
- `MdlAnnotation`：旧 MDL 形状被**单独定义为标注谓词**——`axiom_7` 不再断言它，定义层判定（不可改进性）与标注源（描述长度）分离（注 2/3：最优是范畴，不是 O 值的极值）。
- 两模型满足定义层形式（`Better` 为空——描述空间为 `Unit`，比较空间平凡，见玩具模型注记）。

结果：`lake env lean probes/p9_axiom7.lean` 零错误。

## P10 两区域拆分自检 —— 通过

`probes/p10_two_regions.lean`：约束区/开放区计数分离（公理 2/4 张力）的验证探针。

- `tension_resolved`：**同刻共存**——`JudgmentGaps false 1 = 0`（判断所需缺口闭合）∧ `UnassignedCount false 1 > 0`（无知度保留）。旧单一计数下二者不可兼得（趋势逼向全赋值），拆分后（趋势只计 `JudgmentGaps`、自由看 `UnassignedCount`）同刻成立——张力解决。
- `gaps_close` + `retention_all_times`：趋势闭合缺口（`axiom_2_trend`）与 ∀t 保留无知（`ignorance_variation_space` 强化形）共存。
- `sound_closes_gaps`：判据正确 ⇒ 判断所需已表达（`criteria_sound_closes_gaps`）。
- `region_split_at_sound_moment`：判据正确时刻的区域归属实义——未定者恰是开放区状态（`¬ Constrained`），约束区状态全部已定。
- `free_forever_after`：完备的演化结构永驻 Free（License@0 → Free@≥1，不达 Order）——保留公理的四元组面。

结果：`lake env lean probes/p10_two_regions.lean` 零错误。P6 已同步为新陈述形状。

## 汇总

| 缺口 | 原分类 | 探针结论 | 现分类 |
|---|---|---|---|
| 公理自指 | ⊘ | P1 类型错误 | ⊘ 证实 |
| 定义与经验的统一 | ⊘ | P3 强制二分 | ⊘ 证实（弱主张可满足） |
| 无标度 | ⊘ | P2 编译通过 | ✗ 改判（可表达未实现；表达空间半句仍 ⊘） |
| 完备自指/禁止可变自指 | ⊘ | 历史稿退化佐证 | ⊘ 证实 |
| 表达先于演绎 | ⊘ | 无对象可试 | ⊘ 维持（概念缺席） |
| 规范判决元层 | ⊘ | 未探 | ⊘ 维持（论证成立） |
