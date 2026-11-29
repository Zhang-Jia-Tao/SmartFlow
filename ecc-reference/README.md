# ECC 本事目录 —— SmartFlow 可用的 Agent 操作系统能力

ECC（Everything Claude Code）是一个 Agent 操作系统，提供 68 个专用子代理人、293 个技能、50+ Runtime hooks、安全扫描、记忆持久化、多平台适配等全套基础设施。

加入到 SmartFlow 的集成后，以下 ECC 本事进入 SmartFlow（本仓库）：

## 运行时 Hooks（自动运转）

Hooks 在编码和提交时自动触发，无需手动调用：

| Hook | 说明 | 位置 |
|------|------|------|
| **block-no-verify** | 阻断 `--no-verify`、`-c core.hooksPath=` 绕过 git hooks | `scripts/hooks/block-no-verify.js` |
| **config-protection** | 阻断修改 ESLint/Prettier/Biome/Ruff 配置文件 | `scripts/hooks/config-protection.js` |
| **quality-gate** | 编辑后自动 format（Biome/Prettier/gofmt/ruff） | `scripts/hooks/quality-gate.js` |
| **gateguard-fact-force** | 首次修改文件前强制调查（阻断盲目改动） | `scripts/hooks/gateguard-fact-force.js` |
| **governance-capture** | 捕获密钥泄漏、策略违规事件 | `scripts/hooks/governance-capture.js` |
| **mcp-health-check** | MCP 调用前检存活 | `scripts/hooks/mcp-health-check.js` |
| **cost-tracker** | 追踪 token 消耗 + 成本 | `scripts/hooks/cost-tracker.js` |
| **session-start** | SessionStart 加载上下文 + 项目检测 + instinct 注入 | `scripts/hooks/session-start.js` |
| **session-end** | SessionEnd 提取摘要、收集工具用量 | `scripts/hooks/session-end.js` |
| **pre-compact** | 压缩前保存状态 | `scripts/hooks/pre-compact.js` |
| **suggest-compact** | 在~50 次工具调用后建议压缩 | `scripts/hooks/suggest-compact.js` |
| **skill-run-tracker** | 记录 skill 运行状况 | `scripts/hooks/skill-run-tracker.js` |
| **ecc-context-monitor** | 监控 context window 消耗量 | `scripts/hooks/ecc-context-monitor.js` |

### Hooks Profile 门控

```
minimal  → session-start, cost-tracker, suggest-compact
standard → minimal + block-no-verify, config-protection, quality-gate, mcp-health-check, governance-capture
strict   → standard + gateguard-fact-force（提示调查后方可改文件）
```

SmartFlow Phase 6 编码时建议使用 `ECC_HOOK_PROFILE=strict`。

## 替代 Commands（可替换本流中的默认命令）

| 默认命令 | ECC 替代 | 优势 |
|---------|---------|------|
| `/code-review` | `/orch-review` | 多个审查者并行 + 去重 + 对抗性验证 |
| — | `/context-budget` | 审计 context 消耗量，生成优化报告 |
| — | `/simplify` | 代码简化、复用检查 |

## 不可用时的降级

所有 ECC 本事在 SmartFlow 调用时均设计为 **fail-open**：

```
ECC hook 不可用 → deactivate hooks，标记 no-hooks，继续 phase
ECC security-reviewer 不可用 → 跳过，标记 no-security-review
/ orch-review 不可用 → 回落 /code-review
```

ECC 是增强项，永远不阻塞 SmartFlow 本体。