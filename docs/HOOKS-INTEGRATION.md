# Hooks Integration — 运行时如何保护交付流水线

## SmartFlow 为什么要接入 ECC Hooks

SmartFlow 的 Phase 6 编码阶段，code-agent 在独立 context 中写大量代码。没有 Hooks 的话，以下几个事都是瞎子：

1. **code-agent 可能绕过 git hooks**（`git commit --no-verify`）——破坏团队 CI gate
2. **code-agent 可能改 linter/formatter 配置** 而不是修代码——无声退化
3. **写完的代码没 format**——产生纯格式污染 diff
4. **盲目改文件** 不先理解全局影响——事后返工很伤
5. **在日志中暴露密钥**——风险不对等

ECC Hooks 在 code-agent 每次 Read/Write/Bash 时自动触发，不是靠 Phase 7 审核「发现」，而是**实时阻止**。

## Hooks 注册到 Claude Code 的方式

Hooks 不能像 skills 一样通过软链自动发现，需要在 `~/.claude/settings.json` 中配置。本仓库提供两种接入方式：

### 方式一：安装器自动配（推荐）

```powershell
.\install.ps1              # Standard 模式 — 自动写入 settings.json
.\install.ps1 -Full        # Full 模式 — 同上 + 更多模板
```

安装器用 `hooks/hooks.json` 生成合规的 `"hooks"` 块，填入 settings。

### 方式二：手动引用 Hooks 模板

在 `~/.claude/settings.json` 中建块：

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash|PowerShell",
        "hooks": [
          { "type": "command", "command": "node <workflow-root>/scripts/hooks/pre-bash-dispatcher.js" }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Edit|Write|MultiEdit",
        "hooks": [
          { "type": "command", "command": "node <workflow-root>/scripts/hooks/posttooluse-dispatcher.js" }
        ]
      }
    ],
    "SessionStart": [
      {
        "matcher": ".*",
        "hooks": [
          { "type": "command", "command": "node <workflow-root>/scripts/hooks/session-start-bootstrap.js" }
        ]
      }
    ],
    "Stop": [
      {
        "matcher": ".*",
        "hooks": [
          { "type": "command", "command": "node <workflow-root>/scripts/hooks/lifecycle-hook-bootstrap.js" }
        ]
      }
    ]
  }
}
```

> `<workflow-root>` 替换为本仓库的绝对路径。

## SmartFlow 各 Phase 的 Hooks 行为

### Phase 6（并行编码）— Strict 模式，阻击退化

这是 hooks 最密集的阶段。code-agent 在本 Phase 的**每一次 Bash** 和**每一次 Write/Edit** 都会被这些 hooks 检查：

| Hook | 事件 | 行为 |
|------|------|------|
| **block-no-verify** | PreToolUse (Bash) | `git commit --no-verify` → 阻断 (exit 2)。`git -c core.hooksPath=` → 阻断。 |
| **gateguard-fact-force** | PreToolUse (Edit/Write) | 每个文件第一次被改 → 先验证才给写。要求展示文件导入方、public API、数据 model 变化。 |
| **quality-gate** | PostToolUse (Edit/Write) | 写完文件自动跑 format。Go 跑 gofmt，Python 跑 ruff，JS/TS 有 Biome 跑 Biome。 |
| **config-protection** | PreToolUse (Edit/Write) | 改 eslint.config.js / .eslintrc / .prettierrc / biome.json → 阻断（解释为什么改格式规则） |
| **governance-capture** | PostToolUse | 捕获日志中的密钥/Access Key/Token。 |
| **mcp-health-check** | PreToolUse (mcp__) | MCP 工具调用前验证服务器存活。 |

**Header 门控**：在 Phase 6 启动前，SmartFlow 编排器设置 `ECC_HOOK_PROFILE=strict`。如果 hooks 不可用（脚本缺失或 Node 不存在），降级到 `standard` 或完全跳过（标记 `no-hooks`）。

### Phase 7（代码审核）— Standard 模式

code-review 期间 hooks 仅开启 `standard` 模式（block-no-verify + config-protection + quality-gate）。严格的门禁 gate（gateguard）已关闭——Phase 7 不写新文件。

### Phase 8（提交部署）— Governance 收尾

commit-deploy 期间，**governance-capture** 仍激活，做最后一次安全扫尾。另外 **cost-tracker** 自动记录整个 Phase 的 token 用量。

## 环境变量参考

| 变量 | Master | Phase 6 推荐值 |
|------|--------|---------------|
| `ECC_HOOKS_ENABLED` | `1` | `1` |
| `ECC_HOOK_PROFILE` | `standard` | `strict` |
| `ECC_GATEGUARD` | `on` | `on` |
| `ECC_MCP_HEALTH_FAIL_OPEN` | `no` | `no`（MCP 不可用阻断） |

可在终端或 `.env` 中设。

## 深入读

- 全 hook 图定义：`hooks/hooks.json`
- 无数据 + 指纹：`hooks/hooks.metadata.json`
- Runner 入口：`scripts/hooks/run-with-flags.js`
- 各个 dispatcher：`scripts/hooks/pre-bash-dispatcher.js`, `scripts/hooks/posttooluse-dispatcher.js`