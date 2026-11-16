# shared/bin — 哪一段跑哪几条命令（唯一索引）

> 所有脚本物理上只此一份。**从任何目录调用都要写绝对路径**：`$SUITE/shared/bin/xxx.py`。
> 五个脚本用 `abspath(__file__)` 推 `shared/schemas`、`shared/assets`；经软链路径调用时会去一个不存在的目录找文件（实测 `FileNotFoundError`）。`IIOT_SUITE_ROOT` 环境变量可覆盖根目录。

## 按段分工

| 段 | 脚本 | 用法 | 什么时候跑 |
|---|---|---|---|
| 01 业务分析 | `check_analysis.py` | `--init <目录> --product "..." --stage 1` / `--status` / `--stage 1` / `--hash` | 起骨架、每次进来、出口 |
| 02 需求分析 | `check_analysis.py` | `--stage 2` / `--stage 2 --seal` / `--stage all` | 出口；`--seal` 全绿才签收并冻结 protoHash + M4/M5/M6 指纹；`--verbose` 展开 A-67 的逐处清单 |
| 02 需求分析 | `check_contract.py` | `--half req <proto>` / `--plan <slices.json>` | 契约需求半边、切片计划 |
| 02 需求分析 | `build_prd.py` | `--proto <proto> --out <PRD.md>`（第 1~6 章有内容） | 给业务方签字的可读件 |
| 03 原型设计 | `check_contract.py` | `<proto>`（不带 `--half`） | 契约成立（全场） |
| 03 原型设计 | `check_parity.py` | `<proto> --html <dist>` | 契约 / 容器 DOM / 导出 MD 三处一致 |
| 03 原型设计 | `check_interact.py` | `--proto <proto> --html <dist>` | 无头浏览器真点一遍 |
| 03 原型设计 | `build_prd.py` + `build_prd_html.py` | `--proto ... --out ...` | 出完整 PRD（md + 单文件 html） |
| 03 原型设计 | `assets/container/src/build.py` | `--proto <abs> --out <abs>` | 重建容器（必须物理绝对路径） |

## 谁不该跑什么

- **01 不该跑** `check_contract` / `check_parity` / `check_interact` / `build_prd`：这一段还没有契约。
- **02 不该跑** `check_parity` / `check_interact`：没有组件树，一定红，红了也不代表需求有问题。
- **03 不该跑** `check_analysis --stage 1`：M1~M3 是输入，不是它要改的东西。

## 公共库（不单独调用）

`field_sites.py`（渲染位抽取，`check_contract`/`check_interact`/`check_parity`/`build_prd`/`retired/migrate_fields` 共用）、`render_common.py`（图片内联）、`mdast.py`（md 解析）、`render_figs.py`（mermaid → SVG，需 Chrome）。

## `--half` 与 `--stage` 都不是放宽

| 参数 | 语义 | 跳过什么 | 输出是否声明 |
|---|---|---|---|
| `check_analysis --stage 1` | 只查第 1 段 24 条 + 跨阶段 6 条 | 第 2 段的 20 条 | 标题行打印「第 1 段 24 条 + 跨阶段 6 条」 |
| `check_analysis --stage 2` | 只查第 2 段 20 条 + 跨阶段 6 条 | 第 1 段的 24 条 | 同上 |
| `check_contract --half req` | 02 出口 | 10 条页面/渲染向判据（`SKIP_IN_REQ`） | 结果行上方逐条打印被跳过的编号 |
| `check_contract --half render` | 只查渲染层 | 8 条需求语义判据（`SKIP_IN_RENDER`） | 同上 |
| `check_contract`（默认 `full`） | 一条不跳 | — | — |

**03 交付前必须跑不带 `--half` 的全场。** `--half req` 绿只等于「需求这一半没矛盾」。
