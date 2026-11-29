# Phase Integration Map — ECC 本事逐个 Phase 注入点

> 每个 phase 的核心动作不变（与独立 SmartFlow 相同），ECC 本事仅增强特定的安全/质量/审计维度。

## Phase 0: 模块识别

| 原有的 | 承担方 | ECC 增强 | 降级（ECC 不可用） |
|--------|--------|---------|------------------|
| 需求 → 前后端仓库 | hido-router | — | — |

## Phase 1: 工程初始化

| 原有的 | 承担方 | ECC 增强 | 降级 |
|--------|--------|---------|------|
| clone/pull + codegraph + UA | 内联 | — | — |

## Phase 2: 需求规范化

| 原有的 | 承担方 | ECC 增强 | 降级 |
|--------|--------|---------|------|
| OpenSpec proposal/specs/design/tasks + UA | /opsx + UA subagent | **可选项**：ECC security-reviewer 对 proposal 做安全威胁建模（如涉及认证、支付、外部 API） | ecc:security-reviewer 不存在 → 跳过 |
| proposal 确认门禁 | AskUserQuestion | — | — |

## Phase 3: 视觉基准

| 原有的 | 承担方 | ECC 增强 | 降级 |
|--------|--------|---------|------|
| Pixso 读片 / 截图扩展 / 从零原型 | pixso-reader / ui-prototype / 浏览器 MCP | — | — |

## Phase 4: 开发契约

| 原有的 | 承担方 | ECC 增强 | 降级 |
|--------|--------|---------|------|
| code-researcher 查接口模式 + 内联写契约 | code-researcher + 编排器 | — | — |

## Phase 5: 人机门禁

| 原有的 | 承担方 | ECC 增强 | 降级 |
|--------|--------|---------|------|
| 打开产物文件 + AskUserQuestion | 内联 | **context-budget 审计**：门禁前检查上下文消耗量，避免窗口溢出导致审核不充分 | context-budget 技能不可用 → 跳过 |
| 不通过回 P2/P3/P4 | — | — | — |

## Phase 6: 并行编码

| 原有的 | 承担方 | ECC 增强 | 降级 |
|--------|--------|---------|------|
| code-agent ×1~2 前后端并行 | code-agent | **ECC hooks（strict 模式）**：code-agent 写每一行代码时自动——<br>1. **block-no-verify** → 阻止绕过 git hooks<br>2. **config-protection** → 阻止改 linter 配置<br>3. **quality-gate** → 编辑后自动 format<br>4. **gateguard-fact-force** → 每次首次改文件先调查<br>5. **governance-capture** → 扫描密钥泄漏<br>6. **mcp-health-check** → MCP 前验证存活 | 任一 hook 不可用 → 降低该 hook；全不可用 → `no-hooks` 标记但 code-agent 继续 |

## Phase 7: 代码审核

| 原有的 | 承担方 | ECC 增强 | 降级 |
|--------|--------|---------|------|
| 页面可跑 | dev-server | — | 无 |
| 代码质量 | /code-review | **升级为 /orch-review**：平行审查 + 去重 + 对抗性验证（多个审查者互相质疑发现的 issue） | /orch-review 不存在 → 回落 `/code-review` |
| 影响面 | code-researcher blast-radius | — | — |
| 视觉一致性 | design-verifier | — | — |
| **安全维度（新增）** | — | **security-gate**：委托 `ecc:security-reviewer` 扫描 OWASP — CRITICAL/HIGH 退回 Phase 6 | security-reviewer 不可用 → `no-security-review` |
| 功能验证 | /e2e-test | — | — |
| 简化 | /simplify | — | — |
| **变更报告（新增）** | — | **code-change-report**：生成结构化变更报告（改动摘要 + 数据流变化 + 影响范围 + 验证情况） | code-change-report 不可用 → 跳过报告 |

## Phase 8: 提交部署

| 原有的 | 承担方 | ECC 增强 | 降级 |
|--------|--------|---------|------|
| 前端 commit-deploy / 后端 commit+merge+push | commit-deploy skill / git 内联 | **governance-capture**：提交前最后一次密钥/策略扫描<br>**cost-tracker**：部署后记录本次交付 token 成本 | 各自不可用时静默跳过 |
| OpenSpec 归档 | /opsx:archive | **memory vault**：持久化本次交付的关键决策 + 产物路径 | 写失败 → 标记 |
| 完成确认 | — | — | — |

## 穿层本事（跨 Phase）

| ECC 本事 | 触发 | 行为 |
|---------|------|------|
| **memory vault** | 每个 phase 完成后 | 写一条 `phaseN:done` + 关键产物路径。下个 session 恢复上下文时用。 |
| **skill-run-tracker** | 每次 skill 调用后 | PostToolUseFailure 录 skill 运行状况。 |
| **ecc-context-monitor** | PostToolUse 自动 | 监控 context 窗口 token 消耗，接近限时告警。 |
| **suggest-compact** | 约 50 次工具调用后 | 建议压缩上下文释放空间。 |