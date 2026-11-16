# iiot-prd-suite · 三段式工业需求工作台

> 一句话：把「这块需求到底该不该做」到「能点、能审、能交给开发的原型」拆成三段，**一段一签，签完才准进下一段**。
> 三段共享一份脚本与契约，不复制、不分叉。

**不知道怎么用先看 [USAGE.md](USAGE.md)** —— 那份是给人看的（只说三句话、只签一次字），这份是给脚本看的。

| 段 | skill 名 | 回答什么 | 出口 |
|---|---|---|---|
| 01 业务分析 | `iiot-business-analysis` | 该不该做、谁在用、有多少种情况 | `M1` `M2` `M3` + `_state.json`（M3 硬闸门） |
| 02 需求分析 | `iiot-req-analysis` | 系统怎么接：流程、状态机、异常、评审 | `M4` `M5` `M6` + `{产品}.proto.json` 需求半边 |
| 03 原型设计 | `iiot-prototype` | 长什么样、点下去有没有反应、PRD 能否导出 | 容器 html + 页面标注 + PRD(md/html) |

**01 是默认入口。** 用户只说「分析一下这个需求」，就落到 01。

## 装

```bash
SUITE=/Users/yuxiufu/WorkBuddy/原型PRD/iiot-prd-suite
ln -s $SUITE/01-business   ~/.workbuddy/skills/iiot-business-analysis
ln -s $SUITE/02-requirement ~/.workbuddy/skills/iiot-req-analysis
ln -s $SUITE/03-prototype   ~/.workbuddy/skills/iiot-prototype
```

**只有三根软链。** 不建 router：技能触发靠 description 竞争，router 会和三段抢同一句话。每段 SKILL.md 开头自带「我在哪一段」判定表，谁来都能自己判断该不该干活。

## 跑

```bash
SUITE=/Users/yuxiufu/WorkBuddy/原型PRD/iiot-prd-suite

# 01
python3 $SUITE/shared/bin/check_analysis.py --init analysis/<产品>/ --product "<产品名>" --stage 1
python3 $SUITE/shared/bin/check_analysis.py analysis/<产品>/ --stage 1

# 02
python3 $SUITE/shared/bin/check_analysis.py analysis/<产品>/ --stage 2
python3 $SUITE/shared/bin/check_analysis.py analysis/<产品>/ --stage all      # 出口再跑一次
python3 $SUITE/shared/bin/check_contract.py --half req analysis/<产品>/<产品>.proto.json

# 03
python3 $SUITE/shared/assets/container/src/build.py --proto $PWD/<产品>.proto.json --out $PWD/dist/index.html
python3 $SUITE/shared/bin/check_contract.py <产品>.proto.json                 # 不带 --half
python3 $SUITE/shared/bin/check_parity.py <产品>.proto.json --html dist/index.html
python3 $SUITE/shared/bin/check_interact.py --proto <产品>.proto.json --html dist/index.html
```

`SKIP`/`--half` 跳过了什么，脚本会自己打印出来，不静默。

## 状态文件：`_state.json`

产物目录里只有一个进度真相，模型不许凭记忆说「上次做到第几步」。

| 字段 | 谁写 | 说明 |
|---|---|---|
| `steps[].status` / `rows` | 人或模型 | 六步的进度与主表行数 |
| `confirmations.M1/M3/M6` | 用户确认后写 | `by` 必须是真人、`at` 不许在未来、M3 还要 `contentHash` 与 `quote` |
| `stage` / `current` / `stages` / `artifacts` | **脚本派生并回写** | 别手改；改了下次跑就被覆盖 |
| `stages["1"].export` | 脚本派生 | 给 02 的 `p0` / `p1` / `roles` / `openQuestions`，02 不重扫场景 |

旧格式 `_gate.json`（`gateVersion: 1.0`）**自动升级**：跑任何命令时生成 `_state.json`（`stateVersion 2.0`），原文件保留不动，并打印一行 `[state] 检测到旧格式…`。只想升级不校验：`--upgrade`。

## 目录

```
iiot-prd-suite/
├─ 01-business/{SKILL.md, references/}
├─ 02-requirement/{SKILL.md, references/}
├─ 03-prototype/{SKILL.md, references/}
├─ shared/
│  ├─ bin/            11 个脚本 + README.md（哪段跑哪条的唯一索引）
│  ├─ schemas/        _state / proto / catalog / slice
│  ├─ assets/         container(720KB) · vendor/mermaid(5.2MB) · templates(M1~M6)
│  ├─ references/     跨段共用：00-method-map / 07-domain-map / 09-pitfalls / talk-to-user
│  └─ retired/        check_gate.py · migrate_fields.py（见其 README）
├─ examples/          qms-incoming（端到端正向样例）+ 4 份契约 + 容器/PRD 产物
├─ retire/            两份旧资产的 git 历史、旧样例、旧 SKILL/README 快照
└─ _design/           ARCH.md（架构）· TECH.md（拆分勘察）
```

## 回滚到旧版

```bash
mv ~/.workbuddy/skills/.IIOT-PRD.bak-* ~/.workbuddy/skills/IIOT-PRD
mv ~/.workbuddy/skills/.mfg-req-analysis.bak-* ~/.workbuddy/skills/mfg-req-analysis
```

两份旧资产物理目录一直在 `原型PRD/IIOT-PRD`、`原型PRD/mfg-req-analysis`，本套件只读复制过它们，一个字节都没改。

## 本批未做（下一批）

| 项 | 现状 | 为什么先不做 |
|---|---|---|
| `references` 的改写 | 18 份原样搬齐，但 ARCH 里要求的「加状态机交接小节」「异常类 → 非法验收」还没写 | 文档改写不影响任何判据；先把可执行的骨架跑通 |
| `00-method.md` 拆三份 | 已拆出 `00-method-map.md` + 两份 overview；原文留在 `shared/references/00-method-v0.1.0.md` 作对照 | 三份概述已能独立阅读，原文留着防漏 |
| `talk-to-user.md` 合并 | mfg 的 10 与 IIOT 的 07 都在 `shared/references/`，尚未合成一份 | 合并要重写话术，属于产品或幻神的判断，不是工程活 |
| `proto.core/render.schema.json` | 未拆，只留全量 `proto.schema.json` | `check_contract` 自带的 100+ 条判据才是实际闸门；拆 schema 只服务 IDE 补全，无人校验等于摆设 |
| P1 去向判据 `A-35` | 未实现 | 新增判据要幻神定口径（见 `_design/TECH.md` §7.2b） |
