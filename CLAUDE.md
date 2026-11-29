# CLAUDE.md · SmartFlow — AI All-Stack Delivery Workflow（双模式）

> 用途：本文件给 Claude Code 读。记录这个仓库装了什么、依赖什么、怎么驱动。

## 一、仓库是什么

`SmartFlow` 是一个双模式的 AI 全栈交付编排仓库，原生打包了 ECC 的 agent/skill/hook/rule，不外部调用。

双模式架构：
- **基础模式（Base）**：写死 9 Phase，固定 agent/skill——稳定的经典交付流水线
- **智能模式（Smart）**：决策引擎驱动——先分类需求，再按 phase-agent-matrix.json 自适应选择最优 agent/skill 组合

安装时，技能、代理人、规范软链到 `~/.claude` 目录；Hooks 需手动配置到 Claude Code 的 `settings.json` 中。

## 二、驱动方式

用户提一个需求 → 触发 `smart-flow` skill → 弹出模式选择 → 按所选模式走完 9 阶段。

### 基础模式（Base Mode）

基础模式的 9 Phase 写死 agent/skill：

| Phase | 承担方 | 说明 |
|-------|--------|------|
| 0 模块识别 | `Skill("hido-router")` | 三层漏斗定位仓库 |
| 1 工程初始化 | 内联（clone + codegraph + UA） | 信息地基 |
| 2 需求规范化 | `/opsx:new` + `/opsx:continue` ×4 + UA | proposal → specs → design → tasks |
| 3 视觉基准 | pixso-reader / ui-prototype / 浏览器 MCP | 视觉基准 |
| 4 开发契约 | code-researcher + 内联 | 前后端接口对齐 |
| 5 ★人工审核 | AskUserQuestion 门禁 | 编码前拍板 |
| 6 并行编码 | code-agent ×1~2 + hooks strict | 前后端并行编码 |
| 7 代码审核 | dev-server + /orch-review + security-gate + design-verifier + /e2e + code-change-report | 多维度审核 |
| 8 提交部署 | commit-deploy + /opsx:archive + governance-capture + cost-tracker | 提交+归档 |

### 智能模式（Smart Mode）

在基础模式骨架之上，每个 Phase 执行前插入决策步骤：

1. **Phase 0 末尾**：`requirement-classifier` 分析需求 → 产出 `RequirementProfile` JSON
2. **Phase 1-8**：每 Phase 开始前读 `config/phase-agent-matrix.json`，按 (phase × 需求画像) 解析最优 agent/skill
3. **不可用则跳过**：fail-open 降级，不阻塞

核心自适应点：

| Phase | 自适应维度 |
|-------|----------|
| 1 工程初始化 | 按检测语言预加载编码技能（java=springboot-patterns, vue=vue-patterns...） |
| 2 需求规范 | 按复杂度选规划代理（low→无, medium→code-architect, high→planner+architect, critical→+blueprint） |
| 3 视觉基准 | stack=backend-only 跳过, frontend→design-system+frontend-a11y |
| 4 开发契约 | high/critical→code-architect+ADR, databaseChanges→database-migrations |
| 5 人工门禁 | low→skip context-budget, high→context-budget verbose |
| **6 ★ 并行编码** | **按语言注入技能到 code-agent prompt**，构建失败→自动匹配语言专属 build-resolver |
| **7 ★ 代码审核** | **按需求画像增删审核项**，语言匹配 /orch-review reviewer，安全敏感→security-reviewer+security-scan |
| 8 提交部署 | securitySensitive→production-audit, databaseChanges→database-migrations, critical→canary-watch |

## 三、仓库装了什么

### skills（→ `~/.claude/skills/<name>/`）— 83 个

| 类别 | 技能 |
|------|------|
| **编排器** | smart-flow（双模式入口）, requirement-classifier（需求分类）, hido-router（模块识别） |
| **交付流** | ui-prototype, commit-deploy, dev-server, hui-vue2-guide, code-change-report |
| **Java/Spring Boot** | springboot-patterns, springboot-tdd, springboot-security, springboot-verification, jpa-patterns, java-coding-standards |
| **Vue/React** | vue-patterns, vite-patterns, frontend-patterns, coding-standards, react-patterns, react-testing, react-performance |
| **Python** | python-patterns, python-testing, django-patterns, django-tdd, django-security, django-verification, fastapi-patterns |
| **Go/Rust/Kotlin** | golang-patterns, golang-testing, rust-patterns, rust-testing, kotlin-patterns, kotlin-testing, kotlin-coroutines-flows |
| **C++/.NET** | cpp-coding-standards, cpp-testing, dotnet-patterns, csharp-testing |
| **安全** | security-gate, security-review, security-scan, gateguard |
| **质量** | tdd-workflow, verification-loop, error-handling, santa-method, e2e-testing, ai-regression-testing |
| **架构** | blueprint, product-lens, hexagonal-architecture, architecture-decision-records, api-design, contract-first |
| **上下文** | context-budget, strategic-compact |
| **DevOps** | docker-patterns, kubernetes-patterns, deployment-patterns, database-migrations |
| **数据库** | postgres-patterns, mysql-patterns, prisma-patterns |
| **移动/其他** | swiftui-patterns, swift-concurrency-6-2, dart-flutter-patterns, laravel-patterns, laravel-tdd |

### agents（→ `~/.claude/agents/<name>.md`）— 46 个

| 类别 | Agent |
|------|-------|
| **核心交付流** | code-agent, code-researcher, design-verifier, pixso-reader |
| **ECC 核心** | architect, code-reviewer, security-reviewer, tdd-guide, build-error-resolver, e2e-runner, spec-miner, database-reviewer |
| **语言 Reviewer** | java-reviewer, python-reviewer, django-reviewer, fastapi-reviewer, go-reviewer, rust-reviewer, vue-reviewer, react-reviewer, typescript-reviewer, kotlin-reviewer, swift-reviewer, csharp-reviewer, cpp-reviewer, flutter-reviewer, php-reviewer, fsharp-reviewer |
| **构建修复器** | java-build-resolver, go-build-resolver, rust-build-resolver, react-build-resolver, django-build-resolver, cpp-build-resolver, kotlin-build-resolver, swift-build-resolver, dart-build-resolver, pytorch-build-resolver |
| **专项 Agent** | planner, code-architect, code-explorer, silent-failure-hunter, type-design-analyzer, performance-optimizer, refactor-cleaner |

### rules（→ `~/.claude/rules/`）

- 前端：`frontend.md`（Vue/React 共用规范）
- 后端：`backend.md`（Java Spring + JPA 规范）
- 通用：`common/`（coding-style, security, testing, agents, hooks, git-workflow, patterns, performance）
- 语言/框架：`vue/`, `java/`, `typescript/`, `web/`, `react/`, `python/`

### config（决策引擎核心）

- `phase-agent-matrix.json` — ★ 决策矩阵（phase × 需求画像 → agent/skill 映射）
- `project-stack-mappings.json` — 技术栈自动检测规则（pom.xml → java+spring-boot, go.mod → go...）
- `settings.template.json` — Claude Code 设置模板
- `env.template` — 环境变量参考（含 `WORKFLOW_SMART_MODE` 开关）

### workflows / schemas / contexts（Full/Smart 模式）

- `orch-review.workflow.js` — 对抗性多维度代码审查
- 8 个 JSON Schema + 3 个行为上下文（research/dev/review）

## 四、前置依赖

| 依赖 | 安装命令 | 使用 Phase |
|------|---------|-----------|
| codegraph | `npm i -g @colbymchenry/codegraph` | 1,4 |
| understand-anything | Claude 插件市场 `Egonex-AI/Understand-Anything` | 1,2 |
| OpenSpec | `npm i -g @fission-ai/openspec@latest` | 2,8 |
| Pixso MCP（按需） | `git clone https://github.com/PixsoLtd/pixso-ai-integration.git` | 3 |
| chrome-devtools MCP | Claude 官方插件市场 | 3,7 |
| code-review / e2e-test / simplify | Claude 官方插件市场 | 7 |

## 五、安装阵容

```powershell
.\install.ps1 -Minimal   # 只有 smart-flow skill + agents + rules
.\install.ps1             # 标准 = Minimal + Hooks
.\install.ps1 -Full       # 全量 = 标准 + ECC rules + 22 技能 + 8 代理 + workflows + schemas + contexts
.\install.ps1 -Smart      # ★ 智能 = 全量 + 决策引擎 + 全部语言 agent/skill（46 agent + 83 skill）
```

软链策略：安装后修改仓库文件直接生效（`git pull` 即拉新）。

## 六、Hooks 运行时控制

| 变量 | 作用 | 默认值 |
|------|------|--------|
| `ECC_HOOKS_ENABLED` | 全 master 开关 | `1` |
| `ECC_HOOK_PROFILE` | 启用级别：`minimal` / `standard` / `strict` | `standard`（Phase 6 = `strict`） |
| `ECC_DISABLED_HOOKS` | 禁用的 hook ID 列表（逗号分隔） | — |
| `ECC_GATEGUARD` | GateGuard 专属开关 | `on` |
| `WORKFLOW_SMART_MODE` | ★ 智能模式开关 | `on` |
| `WORKFLOW_ECC_ENHANCEMENTS` | ECC 增强开关 | `on` |

## 七、失败处理总则

ECC 和决策引擎都是**增强项**，不是**硬依赖**。任一项不可用时：

1. 跳过该 ECC/决策引擎注入
2. 在 deliverables 标注缺失标记（`no-hooks`、`no-security-review`、`no-orch-review`、`skipped:agent-name`）
3. 继续流程不阻断

tasks.md 断点续跑是恢复锚点：每个 phase 完成后追加 `phaseN:done`，context 丢失后重读最后 done 的 phase 继续。

## 八、决策引擎使用

智能模式下，每个 Phase 执行时：

1. 读 `.smartflow/requirement-profile.json`（Phase 0 末尾产出）
2. 查 `config/phase-agent-matrix.json`，定位当前 Phase 的 `smart` 配置块
3. 解析：base/固有项（始终执行）→ conditionalSkills/conditionalAdd（按画像维度匹配）→ conditionalSkip/conditionalPhaseSkip（按画像跳过）→ languageSkills/languageReviewers（按语言精确匹配）
4. 按列表调用 agent/skill；不存在 → 静默跳过
5. 实际执行的 agent/skill 列表记入 tasks.md

## 九、关键设计原则

1. **ECC 原生打包，不外部调用** — 所有 agent .md、skill 目录都在 SmartFlow 仓库内
2. **决策矩阵外部化** — 规则在 JSON 配置文件里，修改映射不需要改 Skill 代码
3. **基础模式稳定** — 九个 Phase 写死固定 agent/skill，保持稳定
4. **智能模式 fail-open** — 矩阵要求的 agent/skill 不存在时跳过，不阻塞
5. **一个 Skill，两个分支** — `/smart-flow` skill 文件包含两个完整 Phase 描述，首个 AskUserQuestion 分叉