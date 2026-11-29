# SmartFlow — AI 全栈交付工作流（双模式 · 决策引擎驱动）

从需求到交付的 AI 全栈开发工作流。**双模式架构**：基础模式（写死 9 Phase、固定 agent/skill）+ 智能模式（决策引擎驱动，根据需求特征自动从 46 agent + 83 skill 中选最优组合）。

## 一句话

design → code → review → verify — 在人工确认的那一刻前，机器把所有准备工作做完。

**智能模式更进一步**：机器不仅准备工作，还根据需求的大小、技术栈、安全敏感度，自动选择最合适的 agent 和 skill。

## 架构组成

SmartFlow 是一个双模式的全栈交付编排器，并原生打包 ECC 的精选 agent/skill：

| 组件 | 定位 | 说明 |
|------|------|------|
| **基础模式（Base）** | 固定 9 Phase、写死 agent/skill | 稳定的经典交付流水线 |
| **智能模式（Smart）** | 决策引擎驱动 | 按需求画像自适应选择最优 agent/skill 组合 |
| **ECC** | Agent 操作系统（71 agents、293 skills、50+ hooks） | 精选 agent/skill **原生打包**进本项目，不外部调用 |

## 核心设计

```
用户需求
│
├─ AskUserQuestion: "基础模式 (Base)" vs "智能模式 (Smart)"
│
├─ 基础模式（Base Mode）── 固定 9 Phase、写死 agent/skill
│   │
│   ├─ Phase 0: 模块识别（hido-router）
│   ├─ Phase 1: 工程初始化（clone + codegraph + UA）
│   ├─ Phase 2: 需求规范化（OpenSpec + UA）
│   ├─ Phase 3: 视觉基准（Pixso / 截图 / 原型）
│   ├─ Phase 4: 开发契约（code-researcher）
│   ├─ ★ Phase 5: 人工审核（硬门禁）
│   ├─ Phase 6: 并行编码（code-agent ×1~2）
│   ├─ Phase 7: 代码审核（/orch-review + security-gate + /e2e）
│   └─ Phase 8: 提交部署（commit-deploy + /opsx:archive）
│
└─ 智能模式（Smart Mode）── 决策引擎自适应
    │
    ├─ Phase 0: hido-router + requirement-classifier → 产出 RequirementProfile
    │
    ├─ Phase 1-8: 每个 Phase 开始前：
    │   1. 读 .smartflow/requirement-profile.json
    │   2. 查 config/phase-agent-matrix.json
    │   3. 按 (phase × 需求画像) 解析最优 agent/skill 组合
    │   4. 按需调用，不可用则跳过
    │   5. tasks.md 标记 phaseN:done
```

### 决策引擎核心能力

| 能力 | 说明 |
|------|------|
| **需求分类** | 自动分析 scope × stack × complexity × securitySensitive × databaseChanges |
| **语言感知** | 检测 15+ 语言/框架组合，自动注入对应编码技能 |
| **复杂度路由** | low→haiku(轻量), medium→sonnet, high/critical→opus(深度) |
| **安全自适应** | 安全敏感需求自动激活 security-reviewer + security-scan + security-gate |
| **栈跳过** | backend-only → 自动跳过 Phase 3（视觉基准）、design-verifier、e2e |
| **build-resolver 匹配** | 构建失败自动匹配语言专属 resolver（java→java-build-resolver 等） |
| **Fail-open 降级** | 任何 agent/skill 不可用 → 静默跳过，不阻塞流程 |

## 安装

### 前置依赖

| 依赖 | 用途 | 安装 |
|------|------|------|
| Node.js ≥ 18 | Runtime | `https://nodejs.org` |
| codegraph | 符号级代码结构 | `npm i -g @colbymchenry/codegraph` |
| understand-anything | 语义级架构理解 | Claude 插件市场安装 `Egonex-AI/Understand-Anything` |
| OpenSpec（opsx） | 需求规范 | `npm i -g @fission-ai/openspec@latest` |
| chrome-devtools MCP | 浏览器操作 / 截图 | Claude 官方插件市场 |
| Pixso MCP（按需） | 读 Pixso 设计稿 | `git clone https://github.com/PixsoLtd/pixso-ai-integration.git` |
| code-review / e2e-test / simplify | Code 审核 | Claude 官方插件市场 |

### 安装阵容

四种安装模式，按团队力道选择：

```powershell
# 克隆到本地
git clone <this-repo>
cd SmartFlow

# 最简模式：只有 smart-flow skill + agents + 规则
.\install.ps1 -Minimal

# 标准模式（默认）：smart-flow + ECC hooks 实时看护
.\install.ps1

# 全量模式：Standard + ECC rules + workflows + schemas + contexts
.\install.ps1 -Full

# 智能模式（★ 推荐）：Full + 决策引擎 + 全部语言 agent/skill
.\install.ps1 -Smart
```

mac / Linux 用 `./install.sh`，参数一样（`--minimal`, `--full`, `--smart`）。

| 模式 | skills | agents | 决策引擎 | 语言 agent/skill | Hooks |
|------|--------|--------|---------|-----------------|-------|
| Minimal | ~8 | 5 | ❌ | ❌ | ❌ |
| Standard | ~8 | 5 | ❌ | ❌ | ✅ |
| Full | ~31 | 13 | ❌ | ❌ | ✅ |
| **Smart** | **~62** | **~46** | **✅** | **✅ 全量** | ✅ |

### 同步

软链安装：`git pull` 即拉新，`git push` 即分享。

### 特殊介质

```powershell
# 用工作区版括原有同名项
.\install.ps1 -Smart -Replace

# 删净
# 反向操作：手动 rm -Force ~/.claude/skills/smart-flow 等
```

## 仓库结构

```
SmartFlow/
├── README.md                         # 本文档
├── CLAUDE.md                         # AI 用指引
├── .gitignore                        # 忽略规则
├── install.ps1 / install.sh          # 统一安装器
│
├── skills/                           # 技能库（62 个）
│   ├── smart-flow/                   # ★ 主编排器（双模式入口）
│   ├── requirement-classifier/       # ★ 需求分类器（智能模式专用）
│   ├── hido-router/                  # Phase 0 模块识别
│   ├── ui-prototype/                 # Phase 3 视觉基准
│   ├── commit-deploy/                # Phase 8 提交部署
│   ├── dev-server/                   # Phase 7 dev server
│   ├── hui-vue2-guide/               # Phase 6 HUI 组件规范
│   ├── code-change-report/           # 变更报告
│   ├── [ECC 编码技能]                # jpa-patterns, java-coding-standards, vue-patterns...
│   ├── [语言技能]                    # python-patterns, golang-patterns, rust-patterns, kotlin-*...
│   ├── [框架技能]                    # django-*, fastapi-patterns, react-testing, react-performance...
│   ├── [安全技能]                    # security-gate, security-review, security-scan, gateguard
│   ├── [质量技能]                    # tdd-workflow, verification-loop, error-handling, santa-method
│   ├── [架构技能]                    # blueprint, product-lens, hexagonal-architecture, architecture-decision-records
│   ├── [运维技能]                    # docker-patterns, kubernetes-patterns, deployment-patterns
│   └── [数据库/基础设施]             # database-migrations, postgres-patterns, mysql-patterns, prisma-patterns
│
├── agents/                           # 代理定义（46 个）
│   ├── [核心代理]                    # code-agent, code-researcher, design-verifier, pixso-reader
│   ├── [ECC 代理]                    # architect, code-reviewer, security-reviewer, tdd-guide, build-error-resolver, e2e-runner, spec-miner, database-reviewer
│   ├── [语言专属 Reviewer 17 个]     # java-reviewer, python-reviewer, go-reviewer, rust-reviewer, vue-reviewer, react-reviewer, typescript-reviewer, kotlin-reviewer, swift-reviewer, csharp-reviewer, cpp-reviewer, django-reviewer, fastapi-reviewer, flutter-reviewer, php-reviewer, fsharp-reviewer
│   ├── [构建修复器 10 个]            # java-build-resolver, go-build-resolver, rust-build-resolver, react-build-resolver, django-build-resolver, cpp-build-resolver, kotlin-build-resolver, swift-build-resolver, dart-build-resolver, pytorch-build-resolver
│   └── [专项 Agent 7 个]             # planner, code-architect, code-explorer, silent-failure-hunter, type-design-analyzer, performance-optimizer, refactor-cleaner
│
├── rules/                            # 编码规范（7 套规则集）
│   ├── frontend.md                   # 前端规范
│   ├── backend.md                    # Java 后端规范
│   ├── common/                       # 跨语言规范（KISS/DRY/YAGNI、安全、测试、Git 工作流）
│   ├── vue/                          # Vue 3 规范
│   ├── java/                         # Java 规范
│   ├── typescript/                   # TypeScript 规范
│   ├── web/                          # Web 前端通用规范
│   ├── react/                        # React 规范
│   └── python/                       # Python 规范
│
├── hooks/ + scripts/                 # Runtime 自动化（来自 ECC）
│
├── config/                           # 配置文件
│   ├── phase-agent-matrix.json       # ★ 决策矩阵（核心配置——phase × 需求画像 → agent/skill 映射）
│   ├── project-stack-mappings.json   # 技术栈自动检测规则
│   ├── settings.template.json        # Claude Code 设置模板
│   └── env.template                  # 环境变量参考
│
├── workflows/                        # 工作流脚本
├── schemas/                          # JSON Schema
├── contexts/                         # 行为上下文配置
│
└── docs/                             # 文档中心
    ├── INTEGRATION-ARCHITECTURE.md
    ├── PHASE-INTEGRATION-MAP.md
    └── HOOKS-INTEGRATION.md
```

## 智能模式触发词

智能模式支持以下触发方式：

| 触发词 | 行为 |
|--------|------|
| "帮我开发一个功能" | 触发 smart-flow，弹出模式选择 |
| "smart flow" | 直接触发智能模式 |
| "全流程开发" | 触发智能模式 |
| "从需求到交付" | 触发智能模式 |
| "按流程开发" | 触发弹出模式选择 |

## 决策示例

### Bug 修复（Java 后端，简单）

```
需求画像：scope=bug-fix, stack=backend-only, languages=[java], frameworks=[spring-boot],
          complexity=low, securitySensitive=false, databaseChanges=false, modelTier=haiku

跳过的 Phase：Phase 3（backend-only），Phase 5 context-budget（low），
              Phase 7 design-verifier + e2e（backend-only）

注入的技能：jpa-patterns, java-coding-standards
编码 Agent 数：1
语言 Reviewer：java-reviewer
```

### OAuth2 全栈新功能

```
需求画像：scope=new-feature, stack=full-stack, languages=[java,typescript,vue],
          frameworks=[spring-boot,vue3], complexity=high,
          securitySensitive=true, databaseChanges=true, modelTier=opus

注入的技能：
  前端：vue-patterns, vite-patterns, frontend-patterns, coding-standards
  后端：springboot-patterns, springboot-tdd, springboot-security, jpa-patterns, java-coding-standards

编码 Agent 数：2 并行
规划 Agent：planner(opus) + architect(opus) + product-lens + security-review
审核 Agent：java-reviewer + vue-reviewer + security-reviewer + security-scan + security-gate
          + database-reviewer + silent-failure-hunter + type-design-analyzer
产出附加：production-audit, database-migrations 验证
```

## 失败时降级（不卡）

ECC 和决策引擎都是**增强项**，不是**硬依赖**。不可用时：

| 不可用项 | 线上行为 |
|---------|---------|
| hooks 无法激活 | 跳过 hooks，标记 `no-hooks` |
| 决策引擎 config 读失败 | 降为基础模式行为（每个 Phase 固定 agent/skill） |
| requirement-classifier 失败 | 默认画像（new-feature, full-stack, medium, sonnet） |
| 语言专属 reviewer 不可用 | /orch-review 回落通用 `code-reviewer` |
| 语言专属 build-resolver 不可用 | 回落通用 `build-error-resolver` |
| 矩阵要求的 agent/skill 不存在 | 静默跳过，不阻塞流程 |
| /orch-review 不可用 | 回落 `/code-review` |
| memory vault 写失败 | 继续，标记 `no-memory-persist` |

## 日常协作（纯 git）

```powershell
cd SmartFlow
git pull            # 拉新，软链跟随
git add -A
git commit -m "feat(smart-flow): ..."
git push
```

## License

MIT — 本项目以 MIT 协议开源。