# SmartFlow · ECC 全量子目录分析 — 可配置功能清单

> 分析日期: 2026-10-09  
> 源目录: `C:\Users\zhangjiatao6\IdeaProjects\ECC`  
> 目标仓库: `C:\Users\zhangjiatao6\IdeaProjects\SmartFlow`  
> 方法: 对 ECC 全量 30+ 子目录进行深度分析，识别可配置（用户可自行决定是否启用）的功能模块

---

## 一、扫描范围总览

| 序号 | 目录 | 文件/子目录数 | 分析状态 | 可配置价值 |
|------|------|-------------|---------|-----------|
| 1 | `agents/` | 67 个 .md | ✅ 已分析 | HIGH |
| 2 | `commands/` | 88 个 .md | ✅ 全量分类 (34 CORE + 34 NICE + 20 NICHE) | HIGH |
| 3 | `skills/` | ~293 个子目录 | ✅ 分类分析 (22 CORE + 31 NICE + 余 NICHE) | HIGH |
| 4 | `agents/` | 67 个 .md | ✅ 全量分类 (12 CORE + 12 NICE + 43 NICHE) | HIGH |
| 5 | `rules/` | 22 个语言/框架规则集 | ✅ 已分析 | HIGH |
| 5 | `hooks/` + `scripts/hooks/` + `scripts/lib/` | 56 hooks + 92 libs | ✅ 已差异 | MEDIUM |
| 6 | `workflows/` | 1 个工作流脚本 | ✅ 已分析 | HIGH |
| 7 | `contexts/` | 3 个行为配置 | ✅ 已分析 | MEDIUM |
| 8 | `manifests/` | 7 个安装清单 | ✅ 已分析 | HIGH |
| 9 | `schemas/` | 16 个 JSON Schema | ✅ 已分析 | HIGH |
| 10 | `config/` | 2 个配置模板 | ✅ 已分析 | HIGH |
| 11 | `integrations/` | 1 个 (AURA) | ✅ 已分析 | MEDIUM |
| 12 | `scaffolds/` | 1 个 (Cursor) | ✅ 已分析 | LOW |
| 13 | `pi/core/` | 123 skills + 24 commands | ✅ 已分析 | MEDIUM |
| 14 | `ecc2/` | Rust 控制面 | ✅ 已分析 | HIGH (概念层) |
| 15 | `examples/` | 9 个 CLAUDE.md 模板 | ✅ 已分析 | LOW |
| 16 | `plugins/` | 1 个 (ecc 插件元数据) | ✅ 已分析 | LOW |
| 17 | `docker/` | 容器沙箱 | ✅ 已分析 | NICHE |
| 18 | `.claude/` | ECC 内部配置 | ✅ 已分析 | LOW |
| 19 | `.agents/`, `.codebuddy/`, `.hermes/` 等 | 多 AI 编辑器适配 | ✅ 已分析 | NICHE |
| 20 | `docs/` | 多语言文档 | ✅ 已分析 | 参考 |
| 21 | `tests/` | 测试套件 | ✅ 已分析 | 不导入 |
| 22 | `src/` | LLM 源码 | ✅ 已分析 | 不导入 |

---

## 二、SmartFlow 当前已具备 vs ECC 可补充

### 当前已集成

| 类别 | 已有内容 | 来源 |
|------|---------|------|
| Skills | smart-flow, hido-router, ui-prototype, commit-deploy, dev-server, hui-vue2-guide, code-change-report, security-gate (8 个) | SmartFlow + ECC |
| Agents | code-agent, code-researcher, design-verifier, pixso-reader, ecc-agents.md (5 个) | SmartFlow + ECC |
| Rules | common/, frontend.md, backend.md, README.md | SmartFlow + ECC |
| Hooks | hooks.json, 38 个 hook 脚本, 21 个 lib 模块 | ECC (选择性) |
| MCP | mcp-servers.json (28 个模板) | ECC |
| Config | settings.template.json, env.template | ECC |
| Install | install.ps1, install.sh (Minimal/Standard/Full 三模式) | 自制 |

### ECC 可补充的可配置模块 (按价值排序)

---

## 三、★ 一级可配置模块 (推荐立即加入，高价值)

### 3.1 工作流脚本 — `workflows/orch-review.workflow.js`

**ECC 路径**: `workflows/orch-review.workflow.js`

**功能**: 对抗性多维度代码审查工作流，支持 Workflow Tool 原生执行：
- **Review 阶段**: 并行启动 code-reviewer + 语言专属 reviewer (18 种语言) + 条件安全 reviewer
- **Dedup 阶段**: 按代码证据片段去重，保留最严格严重级别
- **Verify 阶段**: 每个 CRITICAL/HIGH 独立对抗性验证，fail-closed

**配置方式**: 用户可在 `smart-flow` Phase 7 中选择 `/code-review` (简单) 或 `/orch-review` (对抗性验证)，环境变量控制: `WORKFLOW_ORCH_REVIEW=on|off`

**降级**: orch-review 不可用 → 回落 `/code-review`

---

### 3.2 安装配置体系 — `manifests/` + `schemas/install-*`

**ECC 路径**: `manifests/install-profiles.json`, `manifests/install-components.json`, `manifests/install-modules.json`, `schemas/install-*.schema.json`

**功能**: 完整的模块化安装选择体系
- **7 种预设 profile**: `minimal`, `opencode`, `core`, `developer`, `security`, `research`, `full`
- **68 个可选组件**: 按 family 分组 (baseline/language/framework/capability/agent/skill/locale)
- **30 个安装模块**: 每个带 cost (light/medium/heavy) 和 stability (experimental/beta/stable)

**配置方式**: 作为 WF 安装器第四种模式 `.\install.ps1 -Custom`，用户可通过交互式选择决定装哪些模块

---

### 3.3 工程栈自动检测 — `config/project-stack-mappings.json`

**ECC 路径**: `config/project-stack-mappings.json`

**功能**: 20 种技术栈的自动识别与自动配置：
- **识别**: 检测项目文件 (tsconfig.json, go.mod, Cargo.toml...) 自动判断技术栈
- **自动应用**: 对应 rules + skills + commands + permissions 自动激活
- **涵盖栈**: TypeScript, JavaScript, React, Next.js, Go, Python, Rust, Java, Spring Boot, Kotlin, Swift, Dart/Flutter, PHP/Laravel, Ruby/Rails, C#, C/C++, Perl, Django, FastAPI, Android, Docker

**配置方式**: 作为 Phase 1 (工程初始化) 的可选增强，自动检测并建议 skills/rules 集。环境变量: `WORKFLOW_AUTO_DETECT_STACK=on|off`

---

### 3.4 行为上下文配置 — `contexts/`

**ECC 路径**: `contexts/dev.md`, `contexts/research.md`, `contexts/review.md`

**功能**: 三个轻量级行为导向配置文件，定义 Agent 在各阶段的"姿态"：
- `dev.md`: 偏向快速实现 (先写代码再解释，跑测试)
- `research.md`: 偏向调查理解 (广泛阅读再结论，不写代码)
- `review.md`: 偏向质量审查 (安全/正确性/可维护性检查清单)

**配置方式**: 在 smart-flow 各 Phase 自动切换: Phase 0-2 → research, Phase 6 → dev, Phase 7 → review。环境变量: `WORKFLOW_AUTO_CONTEXT=on|off`

---

### 3.5 语言/框架规则集 — `rules/`

**ECC 路径**: `rules/` 下 22 个子目录

**SmartFlow 当前**: 只有 common/, frontend.md, backend.md

**可补充** (按 smart-flow 技术栈优先级):

| 规则集 | 用途 | 默认启用 |
|--------|------|---------|
| `rules/vue/` | Vue 3 规范 (smart-flow 前端用 HUI + Vue) | ✅ Full 模式 |
| `rules/java/` | Java 规范 (smart-flow 后端用 Spring) | ✅ Full 模式 |
| `rules/typescript/` | TypeScript 规范 | ✅ Full 模式 |
| `rules/web/` | Web 前端通用规范 | ✅ Full 模式 |
| `rules/react/` | React 规范 (备用) | 🔧 可选 |
| `rules/python/` | Python 规范 (工具链) | 🔧 可选 |
| `rules/golang/` | Go 规范 | 🔧 可选 |

**配置方式**: 安装时选择技术栈自动匹配，或手动 `.\install.ps1 -Full` 全装

---

### 3.6 命令集 — `commands/` (精选 CORE 34 个)

**ECC 路径**: `commands/`

**功能**: 94 个斜杠命令，其中 34 个为 CORE 级别（直接可用于交付流水线）。

**SmartFlow 当前**: smart-flow 内置 phase 调度，不直接暴露独立命令。但以下命令可作为 smart-flow 内部 phase 的实现层或独立工具暴露：

**推荐加入的命令** (按 Phase 映射):

| Phase | 推荐命令 | 用途 |
|-------|---------|------|
| 1 初始化 | `/project-init` | 检测项目栈并生成 ECC 接入方案 |
| 2 需求 | `/plan-prd`, `/plan` | PRD 生成 + 实现计划 |
| 5 门禁 | `/plan-canvas` | 浏览器端审核标注 |
| 6 编码 | `/build-fix`, `/quality-gate` | 构建修复 + 格式化质量门 |
| 7 审核 | `/orch-review`, `/security-scan`, `/test-coverage` | 对抗性审查 + 安全扫描 + 覆盖率 |
| 8 提交 | `/pr`, `/checkpoint` | PR 创建 + 检查点 |
| 跨 phase | `/save-session`, `/resume-session` | 会话保存/恢复 |
| 协调 | `/epic-*` (7 个) | GitHub 多 Agent 协调协议 |

**配置方式**: 安装时选择 `capability:commands-core` 组件

---

### 3.7 Agent 集 — `agents/`

**ECC 路径**: `agents/` (67 个 agent 定义)

**SmartFlow 当前**: 5 个 agent (code-agent, code-researcher, design-verifier, pixso-reader, ecc-agents)

**可选择性加入** (按用途):

| 用途 | Agent | 默认 |
|------|-------|------|
| 代码审查 | `code-reviewer`, `code-simplifier`, `silent-failure-hunter`, `type-design-analyzer` | ✅ |
| 安全 | `security-reviewer` | ✅ |
| 测试 | `tdd-guide`, `e2e-runner`, `pr-test-analyzer` | ✅ |
| 架构 | `architect`, `code-architect` | 🔧 |
| 构建 | `build-error-resolver`, `react-build-resolver` | 🔧 |
| 性能 | `performance-optimizer` | 🔧 |
| 文档 | `doc-updater`, `spec-miner` | 🔧 |
| 语言专用 | `vue-reviewer`, `java-reviewer`, `typescript-reviewer` 等 30+ | 🔧 |
| 运营 | `loop-operator`, `agent-evaluator` | 🔧 |

**配置方式**: 安装时选择 `capability:agents-language` + `capability:security` + `capability:quality` 组件

---

### 3.8 Skills 集 — `skills/` (精选 ~25 个)

**ECC 路径**: `skills/` (~293 个 skill)

**SmartFlow 当前**: 8 个 skills

**按类别可选择性加入**:

**A. 质量工程类** (推荐全部加入):
| Skill | 用途 |
|-------|------|
| `tdd-workflow` | TDD 红-绿-重构流程 |
| `verification-loop` | 实现后验证闭环 |
| `coding-standards` | 编码规范基线 (KISS/DRY/YAGNI) |
| `error-handling` | 错误处理模式 |
| `code-tour` | 代码结构导读 |

**B. 安全类** (推荐全部加入):
| Skill | 用途 |
|-------|------|
| `security-review` | OWASP 安全审查 |
| `security-scan` | 密钥泄漏 / 注入扫描 |
| `gateguard` | 首次写文件护栏 |

**C. Spring/Java 后端类** (HiDO 相关，推荐加入):
| Skill | 用途 |
|-------|------|
| `springboot-patterns` | Spring Boot 模式 |
| `springboot-security` | Spring Security |
| `springboot-tdd` | Spring Boot TDD |
| `springboot-verification` | Spring Boot 验证 |
| `jpa-patterns` | JPA/Hibernate 模式 |
| `java-coding-standards` | Java 编码规范 |

**D. Vue 前端类** (HiDO 相关，推荐加入):
| Skill | 用途 |
|-------|------|
| `vue-patterns` | Vue 3 Composition API 模式 |
| `vite-patterns` | Vite 构建模式 |
| `frontend-patterns` | 通用前端模式 |
| `frontend-a11y` | 前端无障碍 |

**E. 架构/设计类**:
| Skill | 用途 |
|-------|------|
| `architecture-decision-records` | 架构决策记录 |
| `backend-patterns` | 后端通用模式 |
| `api-design` | API 设计规范 |
| `contract-first` | 契约优先开发 |

**F. 运维/DevOps 类**:
| Skill | 用途 |
|-------|------|
| `git-workflow` | Git 工作流 |
| `deployment-patterns` | 部署模式 |
| `database-migrations` | 数据库迁移 |

**G. 上下文管理类**:
| Skill | 用途 |
|-------|------|
| `context-budget` | 上下文预算监控 |
| `strategic-compact` | 策略性压缩 |
| `config-gc` | 上下文垃圾回收 |

**配置方式**: 安装时选择 `capability:quality` + `capability:security` + `lang:java` + `framework:springboot` + `framework:vue` + `capability:architecture` + `capability:devops`

---

### 3.9 JSON Schema 体系 — `schemas/`

**ECC 路径**: `schemas/` (16 个 JSON Schema)

**SmartFlow 当前**: 无

**推荐加入** (HIGH 价值):

| Schema | 用途 | 配置方式 |
|--------|------|---------|
| `state-store.schema.json` | 统一运行时状态 (sessions, skillRuns, decisions, workItems) | 作为 WF 内部状态格式 |
| `memory.schema.json` | 跨 session 记忆/决策/交接格式 | Memory Vault 数据契约 |
| `hooks.schema.json` | Hook 行为契约 (18 事件 × 3 hook 类型) | Hook 配置校验 |
| `capsule-envelope.schema.json` | 防篡改执行日志 (SHA-256 链式哈希) | 审计追踪 |
| `install-state.schema.json` | 安装审计追踪 (内容哈希 + 管理 hooks) | 安装状态持久化 |
| `install-profiles.schema.json` | 安装预设定义 | 安装器配置 |
| `install-modules.schema.json` | 模块目录 (cost/stability) | 安装器数据 |
| `ecc-install-config.schema.json` | 用户安装配置面 | 安装器输入 |

---

### 3.10 GitHub 多 Agent 协调协议 — `config/github-native-coordination.json`

**ECC 路径**: `config/github-native-coordination.json`

**功能**: 通过 GitHub Issues + Labels 实现多 Agent 任务协调：
- 11 种标签状态: epic, available, claimed, ready, blocked, validated, review-requested, review-approved, review-changes-requested, published, synced
- 审查/验证门禁 (required, defaultMode: required)
- Epic-only 分支模型

**配置方式**: 多人协作场景下启用。环境变量: `WORKFLOW_COORDINATION=github`

---

## 四、★ 二级可配置模块 (推荐加入，中等价值)

### 4.1 上下文预算控制 — `contexts/` + `skills/context-budget`

**功能**: 
- Token 预算监控 (lean@1: blocking mode 8000 tokens / full@1: report-only)
- 在 Phase 5 (人工门禁) 前自动检查上下文消耗
- 超过阈值时建议压缩

**配置方式**: `WORKFLOW_CONTEXT_BUDGET=on|off`, `WORKFLOW_CONTEXT_BUDGET_LIMIT=8000`

### 4.2 AURA 信任检查 — `integrations/aura/`

**功能**: 零依赖的去中心化 Agent 信誉查询
- Fail-closed 默认: 不可达则阻断受保护操作
- 可配置: allow_list, fail_open, base_url, timeout
- 5 级判定: trusted / caution / high_risk / new / unknown

**配置方式**: `WORKFLOW_AURA_ENABLED=on|off`, 适用于 Phase 8 最终安全检查

### 4.3 持续学习系统 — `commands/learn*` + `commands/evolve*` + `skills/continuous-learning*`

**功能**:
- `/learn`: 从会话提取可复用模式生成 skill
- `/evolve`: 分析 instincts 聚类生成更高级命令/skill
- `continuous-learning-v2`: instinct 生命周期管理

**配置方式**: `WORKFLOW_LEARNING=on|off`

### 4.4 会话持久化 — `commands/save-session` + `commands/resume-session` + `commands/sessions`

**功能**: 
- 保存当前会话状态到日期文件
- 加载最近会话恢复工作
- 会话别名/历史管理

**配置方式**: 安装时包含 `capability:sessions`

### 4.5 pi/core 精选技能包 — `pi/core/`

**功能**: 123 个离线安全工程 skills + 24 个纯 prompt 命令
- 零网络依赖、零 API key、零 SaaS 包装器
- 语言全覆盖 (Python, Go, Rust, Java, Kotlin, Swift, PHP, C#...)
- 框架全覆盖 (React, Vue, Angular, Django, Laravel, Spring Boot...)

**适用场景**: 离线环境或网络受限的开发场景

**配置方式**: `.\install.ps1 -PiCore` (独立安装模式)

---

## 五、★ 三级可配置模块 (可选，特定场景)

### 5.1 ecc2 控制面概念 — `ecc2/`

**状态**: Alpha，不适合直接集成，但以下设计概念可借鉴：
- **Orchestration Templates**: `{{variable}}` 插值的多步骤任务模板
- **Agent Profiles with Inheritance**: 每 phase 独立 agent 配置 (model, tools, budget)
- **Risk Scoring**: 工具调用风险评估 (文件敏感度、影响范围、不可逆性)
- **Inter-Agent Messaging**: TaskHandoff / Query / Conflict 结构化消息
- **Worktree per Session**: 每任务独立 Git worktree 隔离

### 5.2 Cursor 适配 — `scaffolds/cursor/`

**功能**: Cursor 编辑器的 ECC 集成 (独立 memory 根、sessionStart hook)

**适用**: 使用 Cursor 编辑器的用户

### 5.3 示例 CLAUDE.md 模板 — `examples/`

**功能**: 9 个不同技术栈的 CLAUDE.md 模板 (django, go, laravel, rails, rust, nextjs, harmonyos)

**适用**: 初始化新项目时自动选择对应模板

### 5.4 多 AI 编辑器适配 — `.agents/`, `.codebuddy/`, `.codex/`, `.cursor/`, `.gemini/`, `.kiro/`, `.openclaw/`, `.opencode/`, `.qwen/`, `.trae/`, `.zed/`

**功能**: 为 11 个 AI 编程工具提供 ECC 适配

**适用**: 团队使用多种 AI 编辑器的场景

---

## 六、Hook 脚本增量 (差异已分析，按需补全)

### 6.1 SmartFlow 缺少的 Hook 脚本 (18 个)

| Hook | 用途 | 推荐 |
|------|------|------|
| `post-edit-format.js` | 编辑后自动格式化 | ✅ |
| `post-edit-typecheck.js` | 编辑后类型检查 | ✅ (TS 项目) |
| `check-console-log.js` | 阻止 console.log 提交 | ✅ |
| `desktop-notify.js` | 桌面通知 (长时间任务完成) | 🔧 |
| `ecc-statusline.js` | 状态栏信息 | 🔧 |
| `stop-format-typecheck.js` | 停止前 format+typecheck | 🔧 |
| `pre-bash-dev-server-block.js` | 阻断生产环境 dev server | ✅ |
| `doc-file-warning.js` | 修改文档时警告 | 🔧 |
| `pre-write-doc-warn.js` | 写文档前警告 | 🔧 |
| `plan-canvas-pending.js` | 待处理计划检查 | 🔧 |
| `plan-canvas-sessions.js` | 计划会话管理 | 🔧 |
| `evaluate-session.js` | 会话评估 | 🔧 |
| `session-end-marker.js` | 会话结束标记 | ✅ |
| `cursor-session-env.js` | Cursor 环境设置 | NICHE |
| `check-hook-enabled.js` | Hook 启用检查 | 🔧 |
| `insaits-security-*` (2) | 安全监控 (Python) | NICHE |
| `run-with-flags-shell.sh` | Shell 版 run-with-flags | NICHE |

### 6.2 SmartFlow 缺少的 Lib 模块 (50+)

已在之前的 diff 中分析。大部分是 ECC 专属功能 (context-profiles, github-coordination, install-*, cursor-*, codex-*, multi-harness, worktree) 的支撑库。SmartFlow 不需要这些。

**值得加入的**:
- `memory-vault.js` + `memory-vault-format.js` — 记忆持久化
- `state-store/` — 状态存储
- `agent-compress.js` — 上下文压缩
- `invocation-environment.js` — 调用环境检测
- `harness-capabilities.js` — 平台能力检测
- `loopback-guard.js` — 循环防护

---

## 七、推荐的配置层级架构

基于以上分析，建议 SmartFlow 采用**分层可配置**架构：

```
安装层 (Install Layer)
├── 模式选择: Minimal / Standard / Full / Custom
├── 组件选择: 按 family 选择 (capability, lang, framework)
└── 栈自动检测: project-stack-mappings.json

运行层 (Runtime Layer)
├── 上下文行为: research / dev / review (per-phase 切换)
├── ECC 增强: WORKFLOW_ECC_ENHANCEMENTS=on|off
├── 审查模式: /code-review / /orch-review
├── 上下文预算: context-budget + 阈值
├── Hook profile: minimal / standard / strict
└── 安全门禁: security-gate / security-scan

扩展层 (Extension Layer)
├── 多 Agent 协调: github-coordination
├── Agent 信誉: aura
├── 持续学习: learn + evolve
├── 离线模式: pi/core
└── 多编辑器: cursor / codebuddy / ...
```

---

## 八、实施优先级建议

### 第一批 (立即加入，高价值低风险)

1. **`config/project-stack-mappings.json`** — 自动检测技术栈
2. **`workflows/orch-review.workflow.js`** — 对抗性审查工作流
3. **精选 Skills (~25 个)** — 安全/质量/Spring/Vue/架构
4. **精选 Agents (~8 个)** — code-reviewer, security-reviewer, tdd-guide, architect, build-error-resolver, e2e-runner
5. **语言规则集 (~6 个)** — vue, java, typescript, web, react, python

### 第二批 (短期加入，中等价值)

6. **`contexts/` (3 个行为配置)** — per-phase 上下文切换
7. **`schemas/state-store` + `schemas/memory`** — 状态和记忆契约
8. **精选 Commands (~15 个)** — /plan, /code-review, /tdd, /e2e, /build-fix, /security-scan 等
9. **安装体系完善** — Custom 模式 + 组件选择器
10. **Hook 增量 (~6 个)** — post-edit-format, post-edit-typecheck, check-console-log, session-end-marker, pre-bash-dev-server-block, desktop-notify

### 第三批 (长期规划，场景化)

11. **`config/github-native-coordination.json`** — 多人协调
12. **`integrations/aura/`** — Agent 信誉
13. **`pi/core`** — 离线模式
14. **持续学习系统** — learn + evolve
15. **会话持久化** — save-session + resume-session
16. **ecc2 设计概念** — orchestration templates, agent profiles