# ECC Agents Reference

> 本文件提供 ECC 子代理人目录，供 SmartFlow 各 phase 引用。

## 如何调用 ECC 代理人

在 SmartFlow 编排过程中，当某个 phase 需要调用 ECC 代理人时：

```
Agent(subagent_type:"ecc:<agent-name>")
```

如：`Agent(subagent_type:"ecc:security-reviewer")` — 安全审核。

## 本仓库已绑定的 ECC 代理人

| ECC 代理人 | 用途 | 调用 Phase | 安装模式 |
|-----------|------|-----------|---------|
| `ecc:security-reviewer` | OWASP Top 10、密钥检测、注入防御 | Phase 7（通过 security-gate） | Full |
| `ecc:code-reviewer` | 综合代码审核（置信度过滤） | Phase 7 备选 | Full |
| `ecc:planner` | 实现计划编排 | Phase 2 补充 | Full |
| `ecc:architect` | 系统设计 / ADR 生成 | Phase 2 补充 | Full |
| `ecc:tdd-guide` | 测试驱动开发（Red-Green-Refactor） | Phase 6 编码期 | Full |
| `ecc:build-error-resolver` | 构建错误最小差异修复 | Phase 6/7 构建失败时 | Full |
| `ecc:e2e-runner` | E2E 测试（Playwright） | Phase 7 验收 | Full |
| `ecc:spec-miner` | 从代码库自动提取行为规约 | Phase 2/4 契约阶段 | Full |
| `ecc:database-reviewer` | 数据库查询/规约/安全审查 | Phase 7 数据层审查 | Full |

## 不在本仓库但可用的 ECC 本事（需额外安装完整 ECC）

完整 ECC 安装后额外的 60+ 代理人（语言专属审核、GAN 生成器-评判器、自主循环等）可在 `https://github.com/affaan-m/ECC` 查看。

## ECC 可配置功能运行时开关

Full 模式安装后可通过环境变量按需启用/禁用：

| 功能 | 环境变量 | 默认值 |
|------|---------|--------|
| ECC 增强总开关 | `WORKFLOW_ECC_ENHANCEMENTS` | `on` |
| 对抗性审查工作流 | `WORKFLOW_ORCH_REVIEW` | `on` |
| 技术栈自动检测 | `WORKFLOW_AUTO_DETECT_STACK` | `on` |
| 上下文行为切换 | `WORKFLOW_AUTO_CONTEXT` | `on` |
| 多 Agent 协调 | `WORKFLOW_COORDINATION` | `off` |

> 在仓库根目录 `.env` 文件中配置这些变量，或直接设置系统环境变量。

## ECC 配置参考

完整 ECC JSON 配置。将钩子激活后放入 `~/.claude/settings.json` 的 `hooks` 字段（仅列出标准 profile 用的）：

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [{ "type": "command", "command": "node <workflow-root>/scripts/hooks/pre-bash-dispatcher.js" }]
      },
      {
        "matcher": "Edit|Write|MultiEdit",
        "hooks": [{ "type": "command", "command": "node <workflow-root>/scripts/hooks/gateguard-fact-force.js" }]
      }
    ],
    "PostToolUse": [
      {
        "matcher": ".*",
        "hooks": [{ "type": "command", "command": "node <workflow-root>/scripts/hooks/posttooluse-dispatcher.js" }]
      }
    ],
    "SessionStart": [
      {
        "matcher": ".*",
        "hooks": [{ "type": "command", "command": "node <workflow-root>/scripts/hooks/session-start-bootstrap.js" }]
      }
    ],
    "Stop": [
      {
        "matcher": ".*",
        "hooks": [{ "type": "command", "command": "node <workflow-root>/scripts/hooks/lifecycle-hook-bootstrap.js" }]
      }
    ]
  }
}
```

> 实际配置由安装器自动生成（`install.ps1 -Standard` 或 `install.ps1 -Full`），填入正确的 `<workflow-root>` 路径。