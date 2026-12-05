module

public import Terfyn.Foundation.Basic

/-!
# OnLean Foundation — 映射研究的共享词汇

Terfyn-on-Lean 的研究基础（`type/mimo.md` 映射规范）：映射状态分级、
映射记录结构。**不以术语相似代替语义等价**（terfyn.md §6 纪律 3）——
每条映射须带适用条件与状态判定。
-/

@[expose] public section

/-- 映射状态（`type/mimo.md` 映射规范）：
    EXACT（逐字）/ EQUIVALENT（等价重述）/ APPROXIMATE（近似）/
    UNMAPPED（无对应）/ CONFLICT（冲突）。 -/
inductive MappingStatus where
  | exact : MappingStatus
  | equivalent : MappingStatus
  | approximate : MappingStatus
  | unmapped : MappingStatus
  | conflict : MappingStatus

/-- 映射记录：Lean 侧概念 ↔ 原理侧概念，带状态与适用条件。 -/
structure Mapping where
  /-- Lean 侧：类型论概念 -/
  leanSide : String
  /-- 原理侧：边界概念 -/
  principleSide : String
  /-- 映射状态 -/
  status : MappingStatus
  /-- 适用条件（映射成立的前提） -/
  condition : String
  /-- 备注（不能映射部分的记录、冲突说明） -/
  note : String

end
