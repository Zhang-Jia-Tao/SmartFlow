# Integration Architecture — SmartFlow

## 两套系统的融合方式

SmartFlow 定义 **编排拓扑**（哪个 phase、什么门禁、如何回退），ECC 提供 **基础设施密度**（运行护栏、安全扫描、对抗验证、记忆持久化、上下文审计）。

融合原则：「编排不膨胀，本事不看门。」每 phase 的能力注入有明确的 `fail-open` 降级——ECC 不可用时退到 SmartFlow 原始行为，绝不卡住。

### 所有权图

```
SmartFlow (编排器)
├── Phase 0-1: 识别 + 初始化 ········ 无 ECC 注入
├── Phase 2: 需求规范化 ············ 可选：ECC security-reviewer 威胁建模
├── Phase 3: 视觉基准 ············ 无 ECC 注入
├── Phase 4: 开发契约 ············ 无 ECC 注入
├── Phase 5: 人机门禁 ············ context-budget 审计（ECC 技能）
├── Phase 6: 并行编码 ············ ECC Hooks（strict）= 安全护栏
├── Phase 7: 代码审核 ············ security-gate + /orch-review（替代 /code-review）
└── Phase 8: 提交部署 ············ governance-capture + cost-tracker + memory-vault
```

### 数据流

SmartFlow 控制时序，ECC 控制特性：

```
SmartFlow:  phase0 → phase1 → ... → phase8 (state in tasks.md)
                  ↓         ↓              ↓
ECC hooks:    让我们开门 ─── 实时约束 ─── 最终扫 + 成本 + 记
ECC skills:    威胁建模 ── context-check ── 对抗审 + 安全门
```

SmartFlow 的 `tasks.md` 仍是恢复锚点。ECC memory vault 在每个 phase 完成时追加一条快照（可选失败），做跨 session 持久。

### 安装阵容

三种安装模式控制 ECC 整合度：

```
Minimal  → 只有 SmartFlow skill + agents + rules（0 ECC 本事）
Standard → Minimal + hooks（block-no-verify, config-protection, quality-gate, gateguard, governance-capture...）
Full     → Standard + ECC common rules + MCP 目录 + ecc-reference + 全量 doc
```

### ECC 不可用时的降级矩阵

| ECC 组件 | 依赖 | 降级行为 |
|---------|------|---------|
| hooks (via settings.json) | Node ≥ 18, 脚本文件存在 | 不加载或未配置 = `no-hooks`, 继续运行 |
| security-reviewer (agent) | ECC 安装 / ecc:security-reviewer agent 定义 | 不可用 = `no-security-review`, 跳过 |
| /orch-review (command) | ECC 安装 / orch-review.workflow.js | 不存在 = 回落 `/code-review` |
| context-budget (skill) | ECC 安装 / context-budget 技能 | 不可用 = 跳过上下文检查 |
| memory-vault (lib) | scripts/lib/memory-vault.js node 脚本 | 写失败 = `no-memory-persist`, 继续 |
| cost-tracker (hook) | 脚本 + ~/.claude/metrics/ 路径可写 | 写失败 = 静默跳过 |

### 基础模式 / ECC / 融合形态对比

| 能力维度 | 基础模式（无 ECC） | ECC 独立 | SmartFlow（本仓） |
|---------|----------------------|----------|---------------------|
| 全栈编排（分前后端） | ✅ 9-phase + 人机门禁 | ❌ PRP 流程无端分离 | ✅ 9-phase + 门禁保留 |
| 编码期实时护栏 | ❌ 无 | ✅ hooks（20+） | ✅ hooks（strict profile） |
| 安全扫描 | ❌ 无 | ✅ AgentShield 102 规则 | ✅ security-gate（Phase 7） |
| 代码审核 | /code-review 单次 | /orch-review 对抗验证 | **/orch-review 对抗验证**（升级） |
| 记忆持久化 | ❌ 纯 tasks.md | ✅ memory vault | ✅ tasks.md + memory vault（双轨） |
| 上下文审计 | ❌ 无 | ✅ context-budget | ✅ Phase 5 门禁前查 |
| 成本追踪 | ❌ 无 | ✅ cost-tracker hook | ✅ Phase 8 自动收役 |
| ECC 能力扩展 | ❌ 无 | 60+ agents, 290+ skills | ecc-reference 目录列出可扩展 |
| 安装团队 | 仅这笔 | 整 ECC 装很重 | 按需装——Minimal/Standard/Full |