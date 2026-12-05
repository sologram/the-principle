module

public import Terfyn.OnLean.Type.Basic
public import Terfyn.OnLean.Type.Dependent
public import Terfyn.OnLean.Type.Inductive
public import Terfyn.OnLean.Type.Class

/-!
# Terfyn — 类型原理的形式化与工程实现

根模块（`terfyn.md`）。双面：**Terfyn-on-Lean**（在 Lean 上研究类型/边界）
与 **Terfyn-as-Lean**（原生边界形式系统，B0 起）。

当前进度（第一阶段）：
- `Foundation/`：表达/边界/边界关系/边界作用/边界判断（五定义）
- `OnLean/Foundation/`：映射状态与映射记录
- `OnLean/Type/`：M1 类型与边界（Basic/Dependent/Inductive/Class）

核心假说：**类型是边界在形式系统中的表达**。
-/
