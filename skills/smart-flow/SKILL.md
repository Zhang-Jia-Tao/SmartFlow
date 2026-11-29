---
name: smart-flow
description: SmartFlow 智能全栈交付编排器。支持双模式：基础模式（写死 9 Phase、固定 agent/skill）和智能模式（决策引擎驱动，根据需求特征自动从 46 agent + 60 skill 中选最优组合）。Triggers on "需求开发", "全流程开发", "从需求到交付", "前后端开发", "从需求到代码", "帮我开发一个功能", "按流程开发", "smart flow", or when the user describes a feature and expects a complete pipeline.
---

# SmartFlow — 需求到交付编排器（双模式）

## 模式选择

启动时先判断运行模式。用 `AskUserQuestion` 询问：

```
问题：选择运行模式
选项：
  "基础模式 (Base)" — 固定 9 Phase，写死 agent/skill
  "智能模式 (Smart)" — 决策引擎驱动，自动分析需求并选择最优 agent/skill 组合
```

**基础模式** → 跳转到下方「基础模式」章节执行（固定 9 Phase、写死 agent/skill）。

**智能模式** → 跳转到下方「智能模式」章节执行（决策引擎 + 自适应流水线）。

---

# 运行状态与证据门禁（两种模式共同遵守，优先级最高）

> 本节优先级高于下文任何 phase 描述，冲突时以本节为准。基础模式、智能模式都必须遵守。

交付完成的唯一判据是**证据文件**，不是叙述。每轮运行在仓库根建 `.smartflow/`：

```text
.smartflow/
  run-state.json                      # 唯一进度真相：phase 状态 / 门禁 / 能力探针 / 需求追溯 / 文档断言 / provenance
  evidence/<gate>-<topic>.txt         # 原始命令 + 原始输出：不改写、不节选、不带总结
```

**七条硬门禁**（任一未满足：不得进入下一 phase，不得在答复里说"已完成/已实现"）：

| 门禁 | 时点 | 判据 | 证据 |
|---|---|---|---|
| G1 能力探针 | Phase 0.5（写码前） | 构建/编译/测试/数据库是否可用，用命令实测（含 exitCode、失败原因与替代方案） | `evidence/G1-capability.txt` |
| G2 契约核对 | Phase 4 | 需求点名的标识符（接口路径、函数名、字段名、枚举值、状态码）逐字对照；持久化约束来自**真实 schema** 而非实体类猜测 | `run-state.contract` |
| G3 编译 | Phase 6 结束 | 主源码**和测试源码**都编译通过；无构建工具时用 `javac`/`tsc`/`go build` 等替代，不许跳过 | `evidence/G3-build.txt`（含 exitCode） |
| G4 运行期冒烟 | Phase 7 | 每个新增/注册的函数、接口、SQL 至少真实调用一次；表达式/公式类必须用真实表达式调用 | `evidence/G4-smoke.txt` |
| G5 断言核对 | Phase 7 | 文档里每个数量型/极性断言（N 个用例、N 个函数、"已完成"、"未参考其他分支"）都由命令输出支撑 | `run-state.claims[]` |
| G6 独立评审 | Phase 7 | 评审由**独立上下文 subagent** 完成；未运行的内容必须标注"仅静态检查，未执行" | `evidence/G6-review.txt` |
| G7 交付完整 | Phase 8 | `git status` 无未跟踪交付物（DDL/配置/文档随分支提交）；commit message 说明改了什么 | `evidence/G7-git.txt` |

**反作弊规则**（出现即判定该 phase 未完成）：

1. 用 `grep`/`Read` 代替编译，或用 `echo OK` 冒充自检结论；
2. 未执行的命令不得描述其结果——说"本机无法运行 mvn"之前必须真的跑过 `mvn -v` 拿到失败输出，否则只能写"未验证"；
3. 交付文档不得早于证据生成：先跑命令、存 evidence，再写文档；
4. 把后端问题转嫁给前端（如让前端把 `Ceil()` 改成 `Ceiling()`）必须列为"待确认项"，不得写成"已解决"；
5. 读/复用其他分支或历史实现后，必须写 `run-state.provenance`（读了哪些文件、哪些是自己的实现）。写"未参考其他分支"而实际读过，属事实性错误；
6. 只注册、未运行时验证（注册了但调用报错）按**未实现**计；
7. 同一上下文自审不算评审（见 G6）。

**编排形态自证**：本 skill 是编排器，不是单线程施工队。每个 phase 实际派发的 `Skill(...)` / `Agent(...)` 都要记进 `run-state.delegation[]`（`phase`、`target`、`purpose`、`result`）。硬要求：
- Phase 6 至少 1 条真实 code-agent 调用，Phase 7 至少 1 条独立 reviewer 调用；
- 两者为空 → 判定"编排未生效"，退回 Phase 6 用 subagent 重做，不许把内联实现写成流程完成；
- 某次确实更适合内联（极小改动）→ 在 `delegation` 里写明 `inline` 及理由，不能留空。

**校验脚本**：Phase 8 结束前必须执行

```bash
node ~/.claude/skills/smart-flow/scripts/verify-run.js .
```

输出 PASS 才允许收尾；FAIL 时按缺口清单补证据，并把脚本原始输出贴进最终答复。脚本缺失时按其读写格式人工核对（见 `references/evidence-gates.md`）。

**状态写入时机**：phase 开始/结束、门禁通过、用户决策，都立即原子写 `run-state.json`。context 丢失后先读它，再从最后一个 `done` 的 phase 继续。

---

# 基础模式（Base Mode）

> 以下内容为 SmartFlow 基础模式的固定编排，保持稳定。

## 定位

本 skill 是**信息供给编排器**——流程时序由 OpenSpec 定义（proposal → specs → design → tasks → 编码 → archive），编排器不重新发明流程，只决定每个环节注入什么上下文，调度 phase 顺序 + 人工门禁 + 阶段状态写文件。不做具体实现，每个 phase 由对应 skill 或 subagent 承载。

**关键原则：skill 不互相调用。** 所有调度由编排者单向发起，skill 做完就停。阶段状态写 `tasks.md`（OpenSpec 变更目录内）——每个 phase 完成后编排器追加一行 `phaseN:done`，context 丢失后重读此文件从最后 done 的 phase 继续。

## 信息供给原则

codegraph 提供结构性事实（调用关系、影响面、符号位置），UA（understand-anything）提供语义性事实（架构分层、业务流、模块职责）。两者不可互替。信息在被需要的那一刻注入，不提前全查。

## 流程裁剪（调度前先判 phase 集合）

编排器在 Phase 0 之前，先按需求特征判定要执行的 phase 子集；被跳过的 phase 在 tasks.md 标注 `phaseN:skip`，不执行也不阻塞后续。

| 需求特征 | 跳过 phase | 依据 |
|---|---|---|
| 新工程（无存量代码仓库） | 0 模块识别、1 工程初始化 | 无仓库可定位/初始化 |
| 止于规范交付（先出规范，编码后置） | 6 并行编码、7 代码审核、8 提交部署 | 仓库就绪后再启动 |
| 无前端改动（纯后端） | 3 视觉基准、6 前端编码 | 单端开发 |
| 无后端改动（纯前端） | 6 后端编码 | 单端开发 |

---

### Phase 0: 模块识别
**目标**：从需求描述定位到前后端仓库。**调用**：`Skill("hido-router")`（三层漏斗：本地匹配 → GitLab 搜索 → 用户确认）。用户带仓库名则直接确认。**产出**：业务模块名、仓库地址和本地路径。

### Phase 1: 工程初始化
**目标**：建好信息供给的地基——codegraph 和 UA 索引。**调用**（内联）：clone/pull 仓库 → 涉及 2+ 工程时生成 workspace + `.vscode/settings.json` → codegraph init（必须建好才往下走）→ /understand 后台跑（不卡流程）。只跑不存在的索引。→ 末尾调用 `Skill("connection-context")`（action=init）初始化 `doc/<branch>/` 目录骨架和 `connection.json` 模板。**产出**：本地最新代码、codegraph 索引就绪、`doc/<branch>/` 连接上下文就绪。

### Phase 2: 需求规范化
**目标**：产出可验证的规范。**调用**：`/opsx:new` 建骨架 → UA subagent（`understand-anything:domain-analyzer`、`understand-anything:architecture-analyzer`，注意必须带子类型后缀，裸 `understand-anything` 不是有效 agent type）→ `/opsx:continue` 依次写 proposal → specs → design → tasks。proposal 写完展示给用户轻确认。🔴 CHECKPOINT：proposal 确认通过才写 specs。**产出**：`openspec/changes/<name>/`（proposal.md + specs/ + design.md + tasks.md）。design 写设计决策和架构分层，不写具体接口定义（接口定义在 Phase 4 开发契约）。

### Phase 3: 视觉基准
**目标**：建立视觉/交互基准。**调用**：① Pixso 已有设计稿 → `pixso-reader` subagent 读 Pixso；② 承接现有平台 → 浏览器 MCP 抓 computed style 做底座 + `Skill("ui-prototype")`；③ 全新页面 → `Skill("ui-prototype")` 生成可交互 HTML。**产出**：原型文件或 Pixso 视觉基准。

### Phase 4: 开发契约
**目标**：编码前前后端对齐。**调用**：`Agent(subagent_type:"code-researcher")` 查现有代码中类似功能的接口模式，返回结论；编排器拿到结论后内联写 `开发契约.md`（接口清单 + 字段映射表 + 前后端职责分工）。**产出**：`开发契约.md`。**状态写入**：tasks.md 标记 `phase4:done`。

### Phase 5: 人工审核（门禁 ★）
**目标**：写代码前让人拍板。**调用**（内联）：给文件路径并打开（HTML 用默认浏览器 `start`，其他用 VSCode `code`），AskUserQuestion 问通过还是不通过。产物内容不拉回主会话。不通过回 Phase 2、3 或 4。**产出**：通过或不通过。

### Phase 6: 并行编码
**目标**：前后端并行编码。**调用**：
1. 激活编码护栏：若 hooks 可用，设 `ECC_HOOK_PROFILE=strict`。降级：不可用 → 设 `ECC_HOOKS_ENABLED=0`，标注 `no-hooks`。
2. `Agent(subagent_type:"code-agent")` ×1~2 并行。双端开发 ×2，单端 ×1。分支名 `feature_YYYYMMDD_摘要`。
3. 开发中按需：如需查询测试数据库表结构/样本数据或测试服务器日志辅助调试 → 调用 `Skill("connection-context")`（action=query）。
4. code-agent 完成后跑 format 收尾。**产出**：feature 分支前后端代码。

### Phase 7: 代码审核
**目标**：独立审核。**调用**：
1. `Skill("dev-server")` 启动 dev server
2. `/orch-review` 对抗性验证（降级 → `/code-review`）
3. `Skill("security-gate")` 安全门禁（降级 → 跳过，标注 `no-security-review`）
4. `Agent(subagent_type:"code-researcher")` blast-radius
5. `Agent(subagent_type:"design-verifier")` 视觉一致性
6. `/e2e-test` 功能验证
7. `Skill("code-change-report")` 变更报告

**产出**：审核结论 + 安全结果 + 变更报告。tasks.md 标记 `phase7:done`。

### Phase 8: 提交部署
**目标**：提交代码，归档规范。**调用**：
1. governance-capture hook 最终安全检查
2. 前端 `Skill("commit-deploy")`，后端 commit+merge+push。🔴 CHECKPOINT：commit 前必须用户确认
3. `/opsx:archive` 归档 specs
4. ✅ `Skill("connection-context")`（action=summary）凝练需求文档 → 保存 `doc/<branch>/summary.md`。**汇总时**：从 `~/.claude/metrics/costs.jsonl` 取本 session 最后一行的 `input_tokens`/`output_tokens`/`cache_read_tokens`/`cache_write_tokens`/`estimated_cost_usd`/`model` 写入 summary.md 的「Token 消耗分析」章节；从 `tasks.md` 提取各 Phase 的 `phaseN:done` 时间戳用于按 Phase 拆分。
5. memory vault + cost-tracker 持久化

说"完成"必须有证据。**产出**：提交记录、部署状态、归档规范、成本摘要。

---

## 反例与黑名单（基础模式）

| # | 不要做 | 为什么 | 替代 |
|---|---|---|---|
| 1 | skill 互相调用 | 编排器失控 | 所有调度由编排器单向发起 |
| 2 | 编排器做具体实现 | 职责越界 | 每个 phase 由对应 skill/subagent 承载 |
| 3 | design.md 写接口定义 | 与 Phase 4 职责重叠 | 接口定义留 Phase 4 |
| 4 | 提前全查 codegraph/UA | context 膨胀 | 信息在被需要的那一刻注入 |
| 5 | Phase 8 未确认就 commit/merge/push | 不可逆操作 | 见 Phase 8 🔴 CHECKPOINT |
| 6 | 裸 `understand-anything` 作 agent type | 无效 | 必须带子类型后缀 |
| 7 | 产物内容拉回主会话 | context 膨胀 | Phase 5 只给文件路径+打开方式 |
| 8 | 跳过 Phase 5 门禁直接编码 | 返工成本高 | Phase 5 是硬门禁 |
| 9 | 让 code-researcher 写文件 | 只读 agent | code-researcher 只查返回结论 |
| 10 | 跳过 e2e-test 直接交付 | 无功能验证 | Phase 7 必须跑 /e2e-test |

---

## 错误恢复（基础模式）

`tasks.md` 是恢复锚点：每个 phase 完成后追加 `phaseN:done`，context 丢失后重读最后 done 的 phase 继续。

| 触发条件 | 修复 | 兜底 |
|---|---|---|
| Phase 0 hido-router 失败 | 三层漏斗逐层扩大 | 暂停问用户 |
| context 丢失 | 重读 tasks.md | 从已有产物推断进度 |
| code-agent 失败 | 判断完成度，回 Phase 6 重跑 | 连续 2 次 → 问用户 |
| /orch-review 不可用 | 回落 `/code-review` | 人工审 |
| merge 冲突 | git status → 解冲突 → commit | 同一文件冲突 3 次 → 问用户 |

---

# 智能模式（Smart Mode）

> 决策引擎驱动。每个 Phase 执行前：读需求画像 → 查决策矩阵 → 选最优 agent/skill → 执行。

## 智能模式流程概览

```
Phase 0: Skill("hido-router") + Skill("requirement-classifier")  ← 产出 RequirementProfile
    │
    ▼
Phase 1-8: 每个 Phase 开始前：
    1. 读 .smartflow/requirement-profile.json
    2. 读 config/phase-agent-matrix.json
    3. 解析本 Phase 的 agent/skill 列表（base + conditional）
    4. 按需调用，不可用则跳过
    5. tasks.md 标记 phaseN:done
```

## 决策引擎使用方法

每个 Phase 执行时，按照以下步骤确定要使用的 agent/skill：

1. **读需求画像**：`.smartflow/requirement-profile.json`（Phase 0 末尾由 requirement-classifier 生成）
2. **查矩阵**：`config/phase-agent-matrix.json`，定位到当前 Phase 的 `smart` 配置块
3. **解析层级**：
   - `base` / 固有项 → 始终执行
   - `conditionalSkills` / `conditionalAdd` → 按需求画像的维度匹配（language/framework/security/database/complexity）
   - `conditionalSkip` / `conditionalPhaseSkip` → 按画像决定跳过哪些
   - `languageSkills` / `languageReviewers` → 按画像的 `languages` + `frameworks` 精确匹配
4. **执行**：按列表调用 agent/skill。若 agent 类型不存在（安装模式不含该 agent）→ 静默跳过
5. **记录**：实际执行的 agent/skill 列表记入 tasks.md

---

## 智能模式 Phase 详细说明

### Phase 0: 模块识别 + 需求分类

**目标**：定位仓库 + 产出需求画像。

**调用**：
1. `Skill("hido-router")` — 定位前后端仓库（同基础模式）
2. ✅ `Skill("requirement-classifier")` — 分析需求文本 + 检测工程文件 → 产出 `.smartflow/requirement-profile.json`

3. 🔴 **G1 能力探针（写码前唯一机会，必做）**——结果写进 `run-state.capabilities` + `evidence/G1-capability.txt`：
   - 构建/测试工具：`mvn -v` / `./mvnw -v` / `gradle -v` / `npm -v` / `pytest --version` / `go version`，逐个实际执行并记 exitCode；
   - 编译器兜底：无构建工具时找 `$JAVA_HOME/bin/javac`、`tsc`、`python -m compileall`、`gcc`，确认**能否编译源码与测试源码**；
   - 依赖可用性：本地仓库（`~/.m2` 等）是否有目标 jar/deps，能否离线编译与跑表达式；
   - 数据访问：数据库只读连接、方言（PG/MySQL）、能否查 `information_schema`；
   - 结论必须落到"我能用哪条命令自证"，不得用"应由 CI 验证"代替。

4. 初始化 `.smartflow/run-state.json`（格式见 `schemas/run-state.schema.json`），写入模式、需求画像路径与 G1 结果。

**产出**：仓库地址 + RequirementProfile JSON + 能力探针结论 + `run-state.json` 骨架。

---

### Phase 1: 工程初始化 + 语言技能预加载

**目标**：建好信息地基，按检测到的语言预加载对应技能。

**调用**：
1. 内联：clone/pull + codegraph init + /understand（同基础模式）
2. ✅ **智能增强：按语言加载技能**。读需求画像的 `languages` 和 `frameworks`，查矩阵 `phase.1.smart.conditionalSkills`：

| 检测到的语言 | 加载的技能 |
|-------------|----------|
| Java + spring-boot | `jpa-patterns`, `java-coding-standards` |
| Java（非 Spring） | `java-coding-standards` |
| Vue | `vue-patterns`, `vite-patterns` |
| React | `react-patterns`, `frontend-patterns` |
| Python | `python-patterns`, `python-testing` |
| Go | `golang-patterns`, `golang-testing` |
| Rust | `rust-patterns`, `rust-testing` |
| Kotlin | `kotlin-patterns`, `kotlin-testing` |
| .NET | `dotnet-patterns`, `csharp-testing` |

3. ✅ **智能增强：阶段跳过判定**。读矩阵 `phase.1.conditionalPhaseSkip`：
   - stack=backend-only 或 infra → 标记 Phase 3 跳过

4. ✅ `Skill("connection-context")`（action=init）— 初始化 `doc/<branch>/` 目录骨架和 `connection.json` 模板。始终执行。

5. ✅ **仓库规范采集（G2/G5 的前置）**：读 `CLAUDE.md`、`rules/*`、`doc/<分支名>/` 索引，把本次必须遵守的硬条款写进 `run-state.conventions`（如测试命名 `shouldXxx_whenYyy`、SQL 放 `doc/<分支名>/init.sql`、分层与错误码约定）。这些条款要**原样注入** Phase 6 的 code-agent prompt 与 Phase 7 的评审 prompt —— 只读不注入等于没遵守。

**产出**：本地最新代码、codegraph 索引、语言技能上下文就绪、`doc/<branch>/` 连接上下文就绪、`run-state.conventions` 就绪。

---

### Phase 2: 需求规范 + 复杂度分级规划

**目标**：产出可验证规范，按复杂度自动选择规划代理。

**调用**：
1. `/opsx:new` + `/opsx:continue` ×4 + UA subagents（同基础模式）
2. ✅ **智能增强：按复杂度选规划代理**。读矩阵 `phase.2.smart.complexityAgents`：

| 复杂度 | 调用的 Agent/Skill |
|--------|-------------------|
| low | 无额外 agent（轻量规划） |
| medium | `Agent(subagent_type:"code-architect")` |
| high | `Agent(subagent_type:"planner")` + `Agent(subagent_type:"architect")` + `Skill("product-lens")` + `Skill("plan-orchestrate")` + `Skill("cost-aware-llm-pipeline")` |
| critical | 以上全部 + `Skill("blueprint")` + `Skill("council")`（多模型独立评审 + 综合）+ `Skill("council-multi-model")` |

3. ✅ **智能增强：安全敏感加安全审查**。securitySensitive=true → `Skill("security-review")` 做威胁建模。

4. ✅ **plan-orchestrate 使用方式**（high/critical）：读 Phase 2 产出的 OpenSpec tasks.md，将其分解为编排步骤，为每个步骤生成最优 agent 链 + 压缩后的单行 task description。编排器把 plan-orchestrate 的输出作为 Phase 6 code-agent 调度的依据。

5. ✅ **cost-aware-llm-pipeline 使用方式**（high/critical）：根据复杂度 + 预估文件数，动态选择模型层级。单文件改动→haiku（省成本），跨模块→sonnet，架构决策→opus。将选型结果写入需求画像的 `modelTier` 字段，后续 Phase 读此字段路由模型。

6. ✅ **council 使用方式**（critical）：spawn 3 个独立评审 agent（安全视角、架构视角、实现可行性视角），各自独立审查 OpenSpec design.md，综合评分 >2/3 通过才进入 Phase 3。任一视角驳回 → 标注驳回点 → 回 Phase 2 修订。

7. 🔴 **需求追溯表（G2 前置）**——把需求原文拆成可勾选条目写进 `run-state.requirementTraceability`，每项含：`id`（如 P0-1/P1-2）、`source`（文件 + 行）、`clause`（原文引用）、`plannedFiles`、`verifyCommand`、`status`（todo/partial/done/skipped + 原因）。
   - 需求里的**示例数据、枚举值、函数名**必须原样进入 `contract.identifiers`（见 Phase 4），不得概括；
   - 当需求本身在问"待补清单是否准确"时，核实结论也要进表（结论 + 证据文件），不能只在文档里下判断。

> 不可用降级：planner（opus）不可用 → 回落 code-architect（sonnet）；architect 不可用 → 内联架构分析。

**产出**：OpenSpec 规范 + 复杂度匹配的架构决策。

---

### Phase 3: 视觉基准 + 栈适配

**目标**：建立视觉/交互基准。stack=backend-only 时跳过。

**调用**：
1. **首先检查**：如果需求画像 `stack` = backend-only 或 infra → **跳过 Phase 3**，tasks.md 标记 `phase3:skip`，直接进入 Phase 4。
2. 否则：pixso-reader / ui-prototype（同基础模式）
3. ✅ **智能增强**：
   - stack 含 frontend → 附加 `Skill("design-system")` + `Skill("frontend-a11y")`
   - stack 含 mobile（flutter）→ 附加 `Skill("dart-flutter-patterns")` 上下文

**产出**：原型文件或 Pixso 视觉基准（或跳过标记）。

---

### Phase 4: 开发契约 + 条件增强

**目标**：编码前前后端对齐，按复杂度 + 数据库/安全条件增强。

**调用**：
1. `Agent(subagent_type:"code-researcher")` 查现有接口模式 + 内联写契约（同基础模式）
2. ✅ **智能增强：按复杂度加架构代理**：

| 复杂度 | 附加 |
|--------|------|
| low/medium | 无额外 |
| high/critical | `Agent(subagent_type:"code-architect")` + `Skill("architecture-decision-records")` |

3. ✅ **智能增强：按条件加专项技能**：
   - databaseChanges=true → `Skill("database-migrations")` + `Skill("postgres-patterns")`（或 `mysql-patterns`/`prisma-patterns`）
   - securitySensitive=true + java → `Skill("springboot-security")`

4. 🔴 **G2 契约核对（逐字，不许概括）**——写进 `run-state.contract`：
   - `identifiers`：接口路径、方法名、字段名、枚举字面量、**函数名（区分大小写）**、状态码；每项标注"需求原文写法 → 实现写法 → 一致/不一致 + 处理方式"；
   - `persistence`：本次涉及表的**真实 schema**（`information_schema.columns` 或仓库 DDL）——非空列及默认值、主键/唯一索引、类型长度；只读实体类不足以支撑实现决策；
   - `dialect`：DDL/DML 按目标库方言写（PostgreSQL 用 `COMMENT ON COLUMN`；`ADD COLUMN ... COMMENT` 是 MySQL 语法），迁移语句要在目标方言下核对；
   - `contract` 不完整 → 不许进 Phase 6。

**产出**：`开发契约.md` + 架构决策记录 + 数据库迁移规划 + `run-state.contract`。

---

### Phase 5: 人工门禁 + 上下文感知

**目标**：写代码前让人拍板，按复杂度调整上下文审计和 token 预算。

**调用**：
1. AskUserQuestion 门禁（同基础模式）
2. ✅ **智能增强：复杂度感知**：
   - complexity=low → 跳过 context-budget（小需求不需要）
   - complexity=medium → `Skill("context-budget")` 标准模式，检查当前上下文使用率
   - complexity=high/critical → `Skill("context-budget")` + `Skill("token-budget-advisor")`
     - token-budget-advisor 评估 9 Phase 的总预估 token 消耗
     - 给出 4 档深度选择（25%/50%/75%/100%），推荐 75%（完整但不冗余）
     - 如果预估超出 context window 的 70% → 触发 `Skill("strategic-compact")` 提前压缩
   - 预估 >20 个文件改动 → token-budget-advisor 强制启用（无论复杂度）

3. 🔴 **复用决策门禁**——若仓库中存在"同一需求的其他实现"（其他分支、其他 worktree、历史 PR、上一轮产出），写码前必须用 `AskUserQuestion` 明确二选一：
   - "复用/移植现有实现" vs "独立重写"。**评估类或对比类任务不要把复用设为推荐项**——复用会让结论失真；
   - 用户选择与理由写入 `run-state.provenance.decision`；
   - 选择"独立重写"后**不得再读**该实现源码；此前已读过的，必须如实登记 `provenance.readOtherImplementations`。

**产出**：通过或不通过 + token 预算方案 + 复用/重写决策记录。

---

### Phase 6: 并行编码 + 语言技能注入（★ 核心自适应）

**目标**：前后端并行编码，自动按语言注入最优技能组合。

**调用**：

1. 激活 hooks strict（同基础模式）

2. ✅ **智能增强：prompt-optimizer 优化编码 prompt**。**始终执行**——在将技能上下文注入 code-agent 之前，先用 `Skill("prompt-optimizer")` 优化 prompt：
   - 检测当前项目的 CLAUDE.md / rules / 技术栈配置文件
   - 识别需求画像中的 intent（new-feature / bug-fix / refactor / enhancement）
   - 诊断缺失的上下文（安全要求？测试期望？性能约束？范围边界？）
   - 输出优化后的 code-agent prompt（自包含、带验收标准、带范围护栏）
   - 如果缺失 3+ 关键上下文 → 先问用户再生成

3. ✅ **智能增强：parallel-execution-optimizer 决定并发策略**。complexity >= medium 时执行：
   - 分析需求画像的 stack（full-stack / frontend-only / backend-only）和预估文件数
   - 生成 Lane Matrix（前端 lane × 后端 lane，标注并行/串行/门控）
   - 判写表面冲突（同一文件被多个 lane 编辑 → 隔离到 worktree 或串行）
   - 输出并行执行方案 + 合并验证表
   - 规则见矩阵 `phase.6.smart.parallelExecutionRules`

4. ✅ **智能增强：按语言注入技能**。读需求画像的 `languages` 和 `frameworks`，查矩阵 `phase.6.smart.languageSkills`，将匹配的技能列表注入 code-agent 的 prompt 上下文：

| 检测到 | 注入到 code-agent prompt 的技能 |
|--------|------------------------------|
| Java + Spring Boot | `springboot-patterns`, `springboot-tdd`, `springboot-security`, `springboot-verification`, `jpa-patterns`, `java-coding-standards` |
| Java（非 Spring） | `java-coding-standards`, `jpa-patterns` |
| Vue | `vue-patterns`, `vite-patterns`, `frontend-patterns`, `coding-standards` |
| React | `react-patterns`, `react-testing`, `react-performance`, `frontend-patterns`, `coding-standards` |
| Django | `django-patterns`, `django-tdd`, `django-verification`, `python-patterns`, `python-testing` |
| FastAPI | `fastapi-patterns`, `api-design`, `python-patterns`, `python-testing` |
| Python（通用） | `python-patterns`, `python-testing` |
| Go | `golang-patterns`, `golang-testing` |
| Rust | `rust-patterns`, `rust-testing` |
| Kotlin | `kotlin-patterns`, `kotlin-testing`, `kotlin-coroutines-flows` |
| Swift | `swiftui-patterns`, `swift-concurrency-6-2` |
| Flutter | `dart-flutter-patterns` |
| .NET | `dotnet-patterns`, `csharp-testing` |
| C++ | `cpp-coding-standards`, `cpp-testing` |
| Laravel | `laravel-patterns`, `laravel-tdd` |

注入方式：`Agent(subagent_type:"code-agent")` 的 prompt 中追加 "使用以下技能上下文：[技能列表] — 每项技能的 SKILL.md 加载到你的上下文中，遵循其中的编码规范。"

5. ✅ **智能增强：复杂度决定并发数**（读矩阵 `phase.6.smart.parallelExecutionRules` 确定 lane 数）：

| 复杂度 | code-agent 数量 | 隔离策略 |
|--------|----------------|---------|
| low | 1 个 | 单 lane，不并行 |
| medium | 1 个（全栈时前后端各 1，并行 ×2） | 全栈→2 lane，单栈→1 lane |
| high | 2 个并行 | 至少 2 lane；写表面冲突→worktree 隔离 |
| critical | 2 个并行 | 至少 2 lane；lane 间加 council-review 门禁再合并 |

6. ✅ **智能增强：构建失败自动匹配 build-resolver**。如果 code-agent 构建失败，查矩阵 `phase.6.smart.buildResolvers` 匹配对应的语言专属 build-resolver：

| 语言 | Build Resolver |
|------|---------------|
| Java | `Agent(subagent_type:"java-build-resolver")` |
| React/Vue | `Agent(subagent_type:"react-build-resolver")` |
| Django | `Agent(subagent_type:"django-build-resolver")` |
| Go | `Agent(subagent_type:"go-build-resolver")` |
| Rust | `Agent(subagent_type:"rust-build-resolver")` |
| Kotlin | `Agent(subagent_type:"kotlin-build-resolver")` |
| Swift | `Agent(subagent_type:"swift-build-resolver")` |
| C++ | `Agent(subagent_type:"cpp-build-resolver")` |
| Flutter | `Agent(subagent_type:"dart-build-resolver")` |
| 通用兜底 | `Agent(subagent_type:"build-error-resolver")` |

> 降级：语言专属 build-resolver 不存在 → 回落通用 `build-error-resolver`。

7. code-agent 完成后 format 收尾（同基础模式）。

8. 开发中按需：如需查询测试数据库表结构/样本数据或测试服务器日志辅助调试 → 调用 `Skill("connection-context")`（action=query）。不受复杂度限制，始终可用。

9. 🔴 **G3 编译即证据**——code-agent prompt 必须显式给出构建命令，并要求**回报原始输出**：
   - prompt 追加："完成后必须执行 `<build-cmd>`（如 `mvn -o -q test-compile`；无 mvn 时用 `javac -encoding UTF-8 -d <out> $(find src -name '*.java')`），把完整输出贴回来；**测试源码同样必须编译通过**。"
   - 编译失败 → 走上表 build-resolver；仍失败则写 `run-state.gates.G3 = fail`，Phase 7 标注"未通过编译"；
   - **禁止**以"环境没有 mvn"为由跳过编译：G1 已要求找出替代验证命令，找不到就写"无法自证"，不得宣称完成。

10. 🔴 **实现形态约束**：允许"先注册后调用"，但每个新增函数/工具/表达式必须在 Phase 7 用真实调用验证（G4）；只有实现没有调用点的，需在追溯表标注原因。

**产出**：feature 分支上的前后端代码 + `evidence/G3-build.txt`。

---

### Phase 7: 代码审核 + 全维度自适应（★ 最大智能点）

**目标**：多维度代码审核，按需求画像自动增删审核项、自动选择语言专属 reviewer。

**调用**：

1. ✅ **智能增强：stack 感知的 server 启动**：
   - stack=backend-only → 跳过 `Skill("dev-server")`（无前端页面可打开）
   - 其他 → `Skill("dev-server")` 启动

2. ✅ **智能增强：语言匹配的对抗性审查**。`/orch-review` 传入检测到的语言，让 orch-review.workflow.js 自动选择对应的语言专属 reviewer：

| 检测到的语言 | orch-review 自动选择的 reviewer |
|-------------|-------------------------------|
| Java | java-reviewer |
| Python（Django） | django-reviewer |
| Python（FastAPI） | fastapi-reviewer |
| Python（通用） | python-reviewer |
| Vue | vue-reviewer |
| React | react-reviewer |
| TypeScript | typescript-reviewer |
| Go | go-reviewer |
| Rust | rust-reviewer |
| Kotlin | kotlin-reviewer |
| Swift | swift-reviewer |
| C# | csharp-reviewer |
| C++ | cpp-reviewer |
| PHP | php-reviewer |
| Flutter/Dart | flutter-reviewer |

> `/orch-review` 的 LANGUAGE_REVIEWER 映射和 SECURITY_TRIGGER 正则已内置在 `workflows/orch-review.workflow.js` 中，无需本 Skill 重复。本 Skill 只负责传入检测到的语言标签。

3. ✅ **智能增强：按条件增删审核项**：

| 条件 | 新增 | 跳过 |
|------|------|------|
| securitySensitive=true | `Agent(subagent_type:"security-reviewer")` + `Skill("security-scan")` + `Skill("security-gate")` | — |
| databaseChanges=true | `Agent(subagent_type:"database-reviewer")` | — |
| complexity=high/critical | `Agent(subagent_type:"silent-failure-hunter")` + `Agent(subagent_type:"type-design-analyzer")` | — |
| stack=backend-only | — | `Agent(subagent_type:"design-verifier")` + `/e2e` |
| complexity=low | — | `Agent(subagent_type:"code-researcher")` + `/e2e` |
| securitySensitive=false | — | `Skill("security-gate")`（只做建议，不阻断） |

4. 其余固定项（根据以上条件决定是否跳过）：
   - `Agent(subagent_type:"code-researcher")` blast-radius
   - `Agent(subagent_type:"design-verifier")` 视觉对比
   - `/e2e` 功能验证
   - `Skill("code-change-report")` 变更报告

5. 🔴 **G4 运行期冒烟（强制）**——按追溯表逐项真实调用，输出存 `evidence/G4-smoke.txt`：
   - 后端接口：至少一次真实请求（curl 或启动 web 环境的单测），校验状态码与关键字段；
   - 工具/公式/表达式函数：用真实引擎构造最小表达式逐个调用，记录返回值或异常——"已注册"不算验证；
   - SQL/DDL：在目标库（或同方言临时库）执行一次；不能执行时用方言语法核对并用 `EXPLAIN` 兜底；
   - 必须覆盖需求里点名的**每一个名字**（大小写不同即不同，例如 `Ceil` ≠ `Ceiling`）。

6. 🔴 **G5 断言核对**——交付文档写完后，把数量型/极性断言逐条登记进 `run-state.claims[]`：`claim`、`command`（如 `grep -c '@Test'`）、`expected`、`actual`、`evidenceFile`。不一致就改文档，不许留。

7. 🔴 **G6 独立评审**——评审必须由 `Agent(...)` 独立上下文完成（禁止同一会话自审）：
   - 未运行的内容标注"仅静态检查，未执行"；能运行的必须运行；
   - 实现者本身不得作为唯一评审者；complexity=high/critical 追加 `Agent(subagent_type:"silent-failure-hunter")`；
   - 评审问题写入 `run-state.reviewFindings[]`，未修的必须在最终答复里列出。

> 降级：任何 agent/skill 不可用 → 跳过并标记。如 language-reviewer 不存在 → `/orch-review` 回落通用 `code-reviewer`。

**产出**：审核结论 + 安全扫描结果 + 变更报告 + G4/G6 证据。tasks.md 标记 `phase7:done`。

---

### Phase 8: 提交部署 + 风险检查

**目标**：提交代码，归档，按风险条件附加检查。

**调用**：

1. governance-capture hook + commit + /opsx:archive（同基础模式）

2. ✅ **文档凝练**：`Skill("connection-context")`（action=summary）— 从 OpenSpec artifacts 凝练需求整体文档，保存到 `doc/<branch>/summary.md`。始终执行。

3. ✅ **智能增强：风险条件附加**：

| 条件 | 附加检查 |
|------|---------|
| securitySensitive=true | `Skill("production-audit")` — 生产就绪审查（安全配置、密钥管理、环境变量） |
| databaseChanges=true | `Skill("database-migrations")` — 迁移安全检查（回滚方案、数据完整性） |
| complexity=critical | `Skill("canary-watch")` — 部署后监控配置 |
| docker 检测到 | `Skill("docker-patterns")` + `Skill("deployment-patterns")` |
| kubernetes 检测到 | `Skill("kubernetes-patterns")` |

4. memory vault + cost-tracker 持久化（同基础模式）

5. 🔴 **G7 交付完整 + 收尾校验**：
   - `git status --short`：交付物不得留在未跟踪状态——DDL → `doc/<分支名>/init.sql`、Nacos → `doc/<分支名>/nacos`、说明文档与代码同批提交；
   - commit message 用 `<type>: <改了什么>`，禁止 `test`、`update`、`.` 这类占位信息；
   - 执行 `node ~/.claude/skills/smart-flow/scripts/verify-run.js .`，**PASS 之后**才允许答复；
   - 最终答复必须包含：门禁状态表（G1–G7）、需求追溯表勾选结果、未完成项及原因、verify-run 原始输出。

5. ✅ **智能增强：continuous-learning-v2 持续学习**。每次流水线结束后自动执行：
   - 从本次 session 的 tool call 日志中提取模式（prompt-optimizer 的 prompt 诊断、code-agent 的修正记录、/orch-review 的驳回点）
   - 创建原子 instinct（触发条件 + 置信度评分 0.3-0.9）
   - scope=new-feature 或 complexity>=high → 自动 `/evolve` 聚类相关 instinct，建议升级为 skill
   - 项目级 instinct（与当前技术栈相关）vs 全局 instinct（安全/测试/提交规范等通用模式）
   - **不阻塞流程**——continuous-learning 在后台异步执行，失败不影响交付状态
   - 详细规则见 `skills/continuous-learning-v2/SKILL.md`

> 🔴 CHECKPOINT：commit 前必须用户确认。

说"完成"必须有证据。**产出**：提交记录、部署状态、归档规范、成本摘要。

---

## 智能模式决策示例

### 示例 1：Java 后端 bug 修复

```
需求画像：scope=bug-fix, stack=backend-only, languages=[java], frameworks=[spring-boot],
          complexity=low, securitySensitive=false, databaseChanges=false

Phase 0: hido-router + requirement-classifier
Phase 1: clone+codegraph+UA + jpa-patterns, java-coding-standards + connection-context(init)  ← 按语言加载
Phase 2: /opsx + no extra agents                                       ← low 复杂度跳过
Phase 3: SKIP (backend-only)                                           ← 栈适配
Phase 4: code-researcher + 无额外                                      ← low 复杂度
Phase 5: AskUserQuestion + skip context-budget                         ← low 复杂度跳过
Phase 6: code-agent ×1 + springboot-patterns, jpa-patterns 注入         ← 语言技能注入
         可调用 connection-context(query) 辅助调试
Phase 7: /orch-review(java-reviewer) + code-researcher + code-change-report
         跳过 dev-server, design-verifier, e2e                         ← 栈适配
Phase 8: commit-deploy + /opsx:archive + connection-context(summary) + hooks
```

### 示例 2：OAuth2 全栈新功能

```
需求画像：scope=new-feature, stack=full-stack, languages=[java,typescript,vue],
          frameworks=[spring-boot,vue3], complexity=high,
          securitySensitive=true, databaseChanges=true, modelTier=opus

Phase 0: hido-router + requirement-classifier
Phase 1: clone+codegraph+UA + jpa-patterns, java-coding-standards, vue-patterns, vite-patterns + connection-context(init)
Phase 2: /opsx + planner(opus) + architect(opus) + product-lens + security-review
Phase 3: ui-prototype + design-system + frontend-a11y
Phase 4: code-researcher + code-architect + architecture-decision-records
          + database-migrations + springboot-security
Phase 5: AskUserQuestion + context-budget verbose
Phase 6: code-agent ×2 + 前端:vue-patterns,vite-patterns,frontend-patterns
          + 后端:springboot-patterns,springboot-tdd,springboot-security,jpa-patterns
          可调用 connection-context(query) 辅助调试
Phase 7: /orch-review(java-reviewer+vue-reviewer) + security-reviewer + security-scan
          + security-gate + database-reviewer + silent-failure-hunter + type-design-analyzer
          + code-researcher + design-verifier + /e2e + code-change-report
Phase 8: commit-deploy + production-audit + database-migrations + /opsx:archive + connection-context(summary)
```

---

## 智能模式反例与黑名单（基础模式反例全部适用，另加）

| # | 不要做 | 为什么 | 替代 |
|---|---|---|---|
| 13 | 决策矩阵要求的 agent/skill 不存在时卡住 | 不同安装模式有不同资源集 | 静默跳过 + tasks.md 标注 `skipped:agent-name` |
| 14 | 需求分类不确定时猜测 | 错误分类导致缺审或多审 | 默认 medium+full-stack（保守），宁可多审不少审 |
| 15 | 跳过 Phase 0 的 requirement-classifier | 无需求画像后续 Phase 无法决策 | Phase 0 必须产出 RequirementProfile |
| 16 | 只跑 grep/Read 就宣称"实现完成" | 静态检查代替不了编译与运行 | G3/G4 证据文件 |
| 17 | 用 `echo OK`、空脚本冒充自检 | 假证据比没证据更危险 | 自检脚本必须断言具体内容并输出计数 |
| 18 | 未执行就断言"环境不可用" | 掩盖了可用的替代验证手段 | G1 先跑命令留 exitCode |
| 19 | 文档断言与实物不符（写 11 个用例、实际 10 个） | 交付可信度直接归零 | G5 用命令产出数字 |
| 20 | 让前端改名迁就后端（`Ceil`→`Ceiling`） | 需求点名的契约不能单方面改 | 列入待确认项，Phase 5 决策 |
| 21 | 读完其他分支实现却写"未参考" | 事实性错误，破坏对比结论 | 写入 `provenance` |
| 22 | 无构建工具就跳过编译/测试 | 缺陷留到联调才暴露 | G1 找 javac/tsc 等替代，或明确标注未验证 |
| 23 | 同一会话自审后说"已评审" | 自审几乎必然漏掉自己的假设 | G6 用独立 subagent |

---

## 智能模式错误恢复（基础模式恢复表全部适用，另加）

| 触发条件 | 修复 | 兜底 |
|---|---|---|
| requirement-classifier 执行失败 | 用默认画像（new-feature, full-stack, medium, sonnet）继续 | 后续 Phase 按默认画像执行 |
| phase-agent-matrix.json 读取失败 | 用内联默认规则（等于降为基础模式行为） | 每个 Phase 用基础模式的固定 agent/skill |
| 语言 reviewer 全部不可用 | /orch-review 回落通用 code-reviewer | 所有 Phase 7 reviewer 变通用 |
| 需求画像 JSON 损坏 | 重跑 requirement-classifier | 重跑失败 → 用默认画像 |
| 构建工具缺失（无 mvn/mvnw） | 用 `javac`/`tsc`/`go build` 直接编译源码**与测试源码** | 仍不可用 → 标注"仅静态检查"，禁止宣称完成 |
| 测试源码编译失败 | 先修编译错误（import/签名/泛型），再谈运行 | 仍失败 → 记 `gates.G3=fail`，追溯表标未完成 |
| DB 约束与实现冲突（NOT NULL/无主键/无唯一索引） | 查 `information_schema` 确认约束，改实现或改 DDL | 需要放宽列约束 → 走 Phase 5 用户决策 |
| DDL 方言不匹配 | 按目标库方言重写（PG：`COMMENT ON COLUMN`） | 方言核对后再入 `doc/<分支名>/init.sql` |
| 表达式/公式函数注册后调用报错 | 用真实引擎最小表达式定位签名问题 | 不能修复 → 标为未实现，写入追溯表 |

---

## 模式无关的全局约束

无论基础模式还是智能模式，以下规则始终生效：

1. `tasks.md` 是恢复锚点——每个 phase 完成后追加 `phaseN:done`，格式 `phaseN:done | <ISO8601-timestamp>`
2. **`run-state.json` + `evidence/` 是完成判据**——G1–G7 未满足不得答复"已完成"，Phase 8 必须跑 `verify-run.js` 并贴原始输出
2. codegraph 和 UA 按需注入，不提前全查
3. Phase 5 是硬门禁，不通过不回 Phase 6
4. Phase 8 commit 前必须用户确认
5. 产物内容不拉回主会话（context 保护）
6. ECC hooks/agent/skill 都是增强项不是硬依赖——不可用时降级，不阻塞流程
7. **Token 追踪**——每个 `phaseN:done` 必须带 ISO8601 时间戳，用于 Phase 8 按 Phase 拆分 token 消耗。格式：`phaseN:done | 2026-10-19T10:30:00Z`。Phase 8 汇总时从 `~/.claude/metrics/costs.jsonl` 取本次 session 的总 token 和总成本，与 tasks.md 中各 Phase 的时间戳交叉关联，写入 `summary.md` 的「Token 消耗分析」章节。