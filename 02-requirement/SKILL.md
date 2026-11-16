---
name: iiot-req-analysis
version: 0.3.0
agent_created: true
description: 需求分析与契约落地（三段式第 2 段）：在已确认的 P0 场景上，把流程与泳道、状态机 from → to、异常 12 类与降级路径、四角色对抗评审依次做完，最后落契约——EARS 六字段需求、命令矩阵、字段主档、分批交付切片，写进 {产品}.proto.json 的需求半边。出口用 --stage 2 与 `check_contract --half req` 判红，不绿不许交给下一段。不做需求真伪判断、不重扫场景、不画页面、不写组件树。当用户说「继续做需求分析」「接着做」「把流程画一下」「梳理状态机」「异常怎么处理」「开评审会」「落成契约」「写需求清单」「分批上线怎么切」，或项目里已有 `M3` 场景表与 `_state.json` 时使用。触发词：需求分析、需求规格、接着做、继续做需求分析、流程梳理、泳道、状态流转、状态机、异常梳理、异常 12 类、降级路径、对抗评审、需求评审、落契约、EARS、需求清单、命令矩阵、字段主档、切片、分批交付、验收条件、非法路径、四眼原则、已有场景。要判断需求该不该做、从零扫场景用 iiot-business-analysis；要画界面出原型用 iiot-prototype。
---

# iiot-req-analysis — 需求分析与契约落地（第 2 段）

第 1 段回答"做不做"，这一段回答"**到底怎么做才算说清楚了**"。产物是三份 `.md` 加一份契约的需求半边——能判红、能交给下一段、能被业务方签字。

> **路径约定**：`$SUITE` = `/Users/yuxiufu/WorkBuddy/原型PRD/iiot-prd-suite`，进来先设一次：
>
> ```bash
> SUITE=/Users/yuxiufu/WorkBuddy/原型PRD/iiot-prd-suite
> ```
>
> 全部命令用绝对路径。这些脚本靠 `abspath(__file__)` 找 `shared/`，软链调用时它不解析软链。

## 一、进来先判断我在哪一段

| 现场 | 判定 | 动作 |
|---|---|---|
| 没有 `_state.json`，或 `stages["1"].status != "done"` | 上游没做完 | **不接活**。回一句"业务分析那三步还没签闸门"，给出 01 的命令 |
| `stage = 2` | 是我的段，可能做到一半 | 从第一个非 `done` 的步继续，不重开 |
| `stages["2"].status = done` | 本段已完成 | 不重做，念 §五 的交接话术，把 03 的命令给出去 |

两条不能通融的：

- **`stages["1"].status = done` 但 M3 的 `contentHash` 与当前 M3 文件不符** → 场景表被人改过，闸门作废，回 01 重签。不许"我顺手对齐一下"。
- 用户直接甩一句「帮我重新分析下这个需求」→ 那是 01 的活，**不要在本段重扫场景**。本段只消费 `export.p0` / `export.roles`；P1 清单从 M3 的优先级列直接读，不从 export 拿。

## 二、本段做什么

| 项 | 内容 |
|---|---|
| **入口读什么** | `M1-problem.md`（引用不重抄）、`M2-roles.md`、`M3-scenarios.md`、`_state.json` 的 `stages["1"].export`（`p0` / `roles` / `openQuestions`）；P1 清单不从这里拿，直接读 M3 的优先级列；输入是 Demo 或旧系统时另读 `05-demo-reverse` |
| **出口写什么** | `M4-flows.md`、`M5-exceptions.md`、`M6-review.md`、`{产品}.proto.json` 的**需求半边**、`slices.json`、`_state.json` 的 `stages["2"]` |
| **卡点** | ① M6 评审签署（WARN，旧称 A2）；② `check_analysis --stage 2` 全绿；③ `check_contract --half req` 全绿。**三个都过才算交付** |
| **下游拿它干什么** | 03 只读 `{产品}.proto.json`。它看不到 M4/M5/M6 的推理过程，所以需求半边里每个元素都带 `srcRef` 回指来源，03 有疑问时按回指找人，不许就地改 |

### 四步

| 步 | 做什么 | 产物 | 卡点 |
|---|---|---|---|
| **S4** | 主流程、分支、泳道、状态机（每行写成 `X → Y`，带 `F-编号`）、断点、**P1 未上流程专节** | `M4-flows.md` | — |
| **S5** | 异常 12 类（软件 8 + 外设硬件 / 追溯断链 / 标准版本 / 工艺配方）、影响量化、降级四件套、补数口径 | `M5-exceptions.md` | — |
| **S6** | 四角色各 ≥10 问（研发 / 测试 / 业务 / **现场使用者**）、风险恰 5 条、结论二选一 | `M6-review.md` | M6 签署 |
| **S7** | 落契约：EARS、命令矩阵、字段主档、数据源、业务规则、决策项、切片 | `{产品}.proto.json` + `slices.json` | `--half req` 绿 |

### 命令

```bash
# 进来先看状态
python3 $SUITE/shared/bin/check_analysis.py analysis/<产品>/ --status --stage 2

# 本段判据（20 条 + 6 条跨阶段）
python3 $SUITE/shared/bin/check_analysis.py analysis/<产品>/ --stage 2

# 契约需求半边（10 条页面/渲染向判据跳过，其余 90 多条照跑；跳了哪几条会打印出来）
python3 $SUITE/shared/bin/check_contract.py --half req analysis/<产品>/{产品}.proto.json

# 切片：上限、依赖成环、可独立验收（--plan 读的是切片文件，不是 proto）
python3 $SUITE/shared/bin/check_contract.py --plan analysis/<产品>/slices.json

# 出口签收（全绿才落盘）：写 stages["2"].sealed = {at, protoHash, mdHashes}
python3 $SUITE/shared/bin/check_analysis.py analysis/<产品>/ --stage 2 --seal
```

三件事必须说清：

1. **`--half req` 绿不等于契约成立**，只等于"需求这一半没矛盾"。03 交付前要跑不带 `--half` 的全场。
2. **02 交出去的东西不只给机器看**。业务方要签字，就得有一份能读的：用 `build_prd.py`（属 03 的工具，弱依赖，`--shaping` 可不传）生成 md，第 1~6 章有效；页面章节因骨架未填 `prd` 而空，属预期，不要为了填满它去写页面。
3. `--stage 2` 之前先跑 `--status`。状态显示上游未完成时，**先停下来说清楚**，不要用"我补一份 M3"绕过。

## 三、落契约的六条硬线

契约是这一段唯一的下游接口，写歪一条，03 全部白做。

| # | 硬线 | 怎么写 | 谁判红 |
|---|---|---|---|
| 1 | **一个动作 = 一个状态 = 一条命令** | 待排查／待分析／待下发／措施执行中／待验证／待审批，各自一条 `capability`，各自带 `actor` | `L2-54`~`L2-58` |
| 2 | **状态机端点不许悬空** | 每条 `from`/`to` 都能在状态集里找到；非终态必须有出向命令，否则单据永久卡住 | `L2-57`、状态机端点 |
| 3 | **四眼原则** | `stage` 为 `submit` 与 `verify` 的命令，`actor` 交集必须为空；要一人多角色必须显式 `sameActorOk` | 四眼判据 |
| 4 | **EARS 六字段一个不能省，且必须有非法路径** | 角色（岗位不用人名）/ 触发 / 规则 / 状态机 / 预期（单一响应）/ 验收（≥1 条 `kind:"illegal"`：状态不符、权限不足、并发冲突） | `L2-34` |
| 5 | **字段主档只登记被人点名过的字段** | M1/M3/M5 里出现过的业务字段才进 `fieldCatalog`，`dataSources` 要能解析到源表 | 字段主档与取数链路 |
| 6 | **切片要能独立验收** | 每批有范围、有依赖、无成环；一次做完必然后几页糊 | `P-01`~`P-11` |

**两处是 03 的活，本段不许写**：

| 键 | 归属 | 理由 |
|---|---|---|
| `capabilities[].ui`（`kind` / `entry` / `title` / `fields`） | 03 | 判定的是"这个动作用什么界面承载"，属渲染决策（`L2-55` 归 03） |
| `pages[].componentTree`、`pages[].prd`、`pages[].interactions` | 03 | 本段只给页面**骨架**：`id` / `moduleId` / `target` / `route` / `title` / `layout` / `entity` |

### M4 必须有「P1 未上流程」专节

这是上一轮最容易漏的地方：01 只把 P0 交给本段，P1 场景就会在这里**静默消失**——不报错、没人问、上线才发现缺一块。

规矩：**允许不上流程，不许没有下落。** 每个 P1 场景只有两条去向，二选一：

| 去向 | 写在哪 | 要写什么 |
|---|---|---|
| 进流程 | `M4` 的流程或分支 | 正常写，不用额外解释 |
| 后置 | `M4` 的「P1 未上流程」专节，**或** `M6` 结论里的后置批次 | 为什么不在这批 + 落到哪一步兜底 |

```markdown
## P1 未上流程

| 场景 | 为什么不在这批 | 落到哪一步兜底 |
|---|---|---|
| S-11 退货复检 | 频次 2 次/月，本批只做日频 | 走线下纸质单，M5 异常 7 记录补录 |
| S-14 跨厂调拨检验 | 涉及另一套系统，二期 | 本批不做，M6 风险 3 已登记 |
```

判据 `A-35`（本段新增）：从 `M3` 场景表的 P1 行逐条找下落，**进流程或进后置清单，找不到就红**。P1 清单不另存一份——`M3` 的优先级列就是唯一源，复制一份到 `export` 里必然漂。

### 判据索引（20 条本段）

| 组 | 编号 | 管什么 |
|---|---|---|
| M4 | `A-30`~`A-34` | `X → Y`、状态集闭合、P0 上流程、批量粒度、断点 |
| M5 | `A-40`~`A-44` | 12 类覆盖（按行首列）、影响量化、降级动作、可追溯、补数口径 |
| M6 | `A-50`、`A-50b`、`A-51`~`A-54` | 四角色 ≥10 问、疑问句、风险恰 5 条、结论二选一 |
| 本段新增 | `A-35` | M3 的 P1 行逐条有下落（进流程 / 进后置清单） |
| 本段新增 | `A-36` | 落契约不许早于评审签署：proto 的 mtime ≥ `confirmations.M6.at`（旧格式里叫 A2）且 ≥ `M6-review.md` 的 mtime |
| 本段新增 | `A-67` | **语义半边纯净度**：proto 顶层键、`pages[]`、`contract`、`capabilities[]` 走白名单；`modules[].pageGroups`、`ui`、`componentTree` 等渲染键。**先判内容再判出处**：无渲染键不报；有键但没 `sealed` → ERROR；有 `sealed` 且 hash 不等 → WARN（03 追加的就是这类）；hash 相等却仍含键 → ERROR（sealed 不可信） |
| 本段新增 | `A-68` | 签收后 M4/M5/M6 又被改过 → WARN「契约需重出并重签」。和 `A-67` 共用同一个 `sealed` 快照：**判据守的时点只能有一个开关** |

## 四、references 索引

| 文件 | 什么时候读 |
|---|---|
| `references/00-stage2-overview.md` | 开工先读；四步各自防什么、每步的输入从哪来 |
| `references/04-flow.md` | 写 M4 时；`from → to` 写法、状态集闭合、断点、批量粒度 |
| `references/05-exceptions.md` | 写 M5 时；12 类逐类、影响量化、降级四件套、可追溯与补数口径 |
| `references/06-review.md` | 写 M6 时；四角色各问什么、疑问句怎么算合格、风险怎么排序 |
| `references/02-ear-spec.md` | 写 `requirements[]` 时；★ EARS 六字段逐字段、五句式映射、常见写错五类 |
| `references/05-demo-reverse.md` | 输入是 Demo／旧系统时；从分支抽规则、从状态变化抽状态机 |
| `$SUITE/shared/references/07-domain-map.md` | 写 M4 交接点表时；17 个断点里哪些会发生在本段 |
| `$SUITE/shared/references/talk-to-user.md` | 写 M6 评审汇报、切片确认汇报时；三段汇报的大白话模板与术语对照 |
| `$SUITE/shared/references/09-pitfalls.md` | 每步收尾前；只读标了 `stage: 2` 的那些条 |
| `$SUITE/shared/references/00-method-map.md` | 需要对齐步骤编号时；S1~S8 与旧六步、旧七步的对照 |
| `$SUITE/shared/schemas/proto.schema.json` | 落契约前；字段名以 schema 为准，不凭记忆 |

## 五、本段不做

| 交给谁 | 什么事 | 为什么不是我 |
|---|---|---|
| `iiot-business-analysis` | 需求真伪、值不值做、重扫十一维、角色表 | 这些是上游的产物，我改了就等于改已签的事实（hash 会红） |
| `iiot-prototype` | 页面切分、组件树、`ui.kind`、视觉令牌、容器、导出文档 | 页面结构由我的命令矩阵与切片决定，但"画成什么样"不是契约的一部分 |

三条自检：

1. 状态变化写成「提交后状态更新」——空话，`A-30` 直接红。要写成「待取样 → 已取样」。
2. 评审写成「建议加强权限校验」——含"建议/优化/提升/加强"且没有问号，`A-52` 直接红。
3. 六份 md 里写出 `componentTree`、`interactions`、`ui.kind`、`pages[].prd`——`A-63` 红（**它只扫 md，不扫 proto**）。
4. proto 里替 03 写页面结构——`A-67` 红（顶层键与 `pages[]` 项走白名单）。这两条各管一头：`A-63` 管文档措辞，`A-67` 管契约结构，谁也替不了谁。
5. **`A-67` 的时点基准是 `--seal`**。签收那一刻契约是干净的；03 之后追加渲染键只会让它变 WARN，不会变红。要恢复严格判定：清干净后重签（`--stage 2 --seal`）。
6. **交付 02 必须签收**：`--stage 2 --seal` 全绿才落盘，有 ERROR 会被拒绝——**能带病签收的签收等于没有签收**。

**`A-63` 的边界（别照着错的用例去扩词表）**：

```
反例（应放行）：M4 写「页面组件树与交互由第 3 段补」        → ERROR=0
正例（应红）：  M4 写「componentTree 按状态拆三块」          → A-63 ERROR
说明：判据只认结构键名。中文提到渲染层是正常交接，不判。
```

判据该判的是**有没有把渲染层结构写进来**，不是**有没有提到渲染层的词**。词表里每加一个中文词，就得能举出一个「正确但会被误伤」的句子——举不出来，就别加。完整案例见 `$SUITE/shared/references/09-pitfalls.md` 案例 3。

**交接话术**（逐字念）：

> 需求契约已成立（N 条命令 / M 个状态）。下一步说「画原型」，我按契约出容器。
