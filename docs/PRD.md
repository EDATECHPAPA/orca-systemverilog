# Product Requirements & Orchestration Plan: `orca-systemverilog`

## 1. 目标与背景

为 Orca 提供高质量、零审批（`execution: "data"`）的 **Verilog / SystemVerilog / UVM** 语法高亮与基础编辑体验，填补当前 Orca 商店仅包含 `stablyai.orca-vhdl`、缺乏主流数字前端 HDL 支持的空白。

## 2. 技术约束（Orca `manifestVersion: 2`）

- **Manifest ID 规范**：`id` 使用 `"systemverilog"`（禁止以保留前缀 `orca-` 开头）；不填写 `publisher` 字段（由 Orca 根据 GitHub owner 自动推导为 `edatechpapa`），`engines.orca` 设为 `">=1.4.246"`。
- **权限级别**：`execution: "data"`，`capabilities: []`，无需 `--approve` 即可安装。
- **离线验证门禁**：所有 PR 合并前必须通过：
  1. `orca plugin validate .`（exit code 0）
  2. `orca plugin check .`（exit code 0）
  3. 真实 `.sv` / `.svh` / `.v` 测试样例覆盖检查

## 3. 正规 PR 拆解与需求映射（1 Issue = 1 PR）

为保证并行开发不冲突且每个 PR 独立可审、可测，拆分为 **4 个原子 PR**：

| PR 编号 | 关联 Issue | 分支建议 | 负责内容 | 依赖关系 |
| :--- | :--- | :--- | :--- | :--- |
| **PR-1** | `#1` | `feat/manifest-lang-config` | `orca plugin create --template syntax` 初始化 `orca-plugin.json`（`id: "systemverilog"`）与 `syntaxes/language-configuration.json`（注释、括号、折叠规则） | 无（可并行） |
| **PR-2** | `#2` | `feat/tm-grammar` | `syntaxes/systemverilog.tmLanguage.json`：IEEE 1800-2017 关键字、SVA、UVM 宏、预处理器、进制数值、字符串与注释 | 无（可并行） |
| **PR-3** | `#3` | `feat/fixtures-and-ci` | `tests/fixtures/`（RTL `.sv`/`.v`、SVA、UVM 样例）+ `scripts/verify.sh` + `.github/workflows/validate.yml`（JSON/Grammar/Orca CLI 校验） | 无（可并行） |
| **PR-4** | `#4` | `chore/qa-and-release` | 合并 PR-1..3 后执行全量 `orca plugin validate` / `check`、真机截图/高亮抽检、生成 `orca plugin release-entry` 与更新 `README.md` | 依赖 PR-1, PR-2, PR-3 |

## 4. Orca Multi-Agent Orchestration 编排设计

```text
           ┌──► [W1 · PR-1] Manifest & Language Config (new-child worktree) ──┐
           │                                                                   │
[Coordinator] ──► [W2 · PR-2] TextMate Grammar (new-child worktree) ───────────┼──► [W4 · PR-4] QA Review + Validate + Release Entry
           │                                                                   │
           └──► [W3 · PR-3] Fixtures & CI Workflow (new-child worktree) ──────┘
```

### 编排原则
1. **Worktree 隔离**：W1 / W2 / W3 各自通过 `orca orchestration worker-start --worktree new-child --repo orca-systemverilog` 获取独立 Git worktree，零文件冲突。
2. **PR 验收标准**：每个 Worker 完成后在各自 worktree 提交规范 Commit，运行本地校验（JSON schema / `orca plugin validate`），并开启对应 `Closes #N` 的 PR（或汇报变更摘要由 Coordinator/Owner 审阅合入）。
3. **独立验收门（W4）**：PR-1..3 合入 `main` 后，由独立的 W4（QA Reviewer）拉取最新 `main` 执行端到端 `orca plugin validate`、`orca plugin check`、`orca plugin dev load` 实测并输出 `release-entry` JSON。
