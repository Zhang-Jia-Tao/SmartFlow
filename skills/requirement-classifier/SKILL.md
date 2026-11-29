---
name: requirement-classifier
description: Analyze user requirements and project state to produce a RequirementProfile that drives the SmartFlow decision engine. Classifies scope, stack, languages, complexity, security sensitivity, and database changes. Runs automatically in smart mode after hido-router identifies modules.
---

# Requirement Classifier

## 定位

本 skill 分析用户需求和当前工程特征，产出结构化的 `RequirementProfile`，供 smart-flow 决策引擎在每个 Phase 选择最优 agent/skill 组合。只分析不执行——分类结果写入状态文件，由 smart-flow 编排器消费。

## 输入

- 用户原始需求文本
- Phase 0 产出的模块仓库路径
- `config/project-stack-mappings.json`（技术栈检测规则）
- `config/phase-agent-matrix.json`（分类关键词与规则）

## 产出

写入当前工作目录的 `.smartflow/requirement-profile.json`：

```json
{
  "scope": "new-feature",
  "stack": "full-stack",
  "languages": ["java", "typescript", "vue"],
  "frameworks": ["spring-boot", "vue3"],
  "complexity": "high",
  "securitySensitive": true,
  "databaseChanges": true,
  "modelTier": "opus",
  "classifiedAt": "2026-10-12T10:00:00Z",
  "originalRequest": "添加 OAuth2 登录功能..."
}
```

## 分类流程

### 1. 范围识别（Scope）

用 `phase-agent-matrix.json` 中的 `scopeKeywords` 匹配用户需求文本：

| 关键词命中 | scope |
|-----------|-------|
| add/build/implement/create/support/新增/开发 | `new-feature` |
| fix/broken/crash/error/bug/修复/缺陷 | `bug-fix` |
| refactor/restructure/clean up/重构/优化结构 | `refactor` |
| improve/enhance/optimize/优化/改进/升级 | `enhancement` |

如果多个范围命中，取优先级最高的（bug-fix > new-feature > refactor > enhancement）。

### 2. 技术栈检测（Stack & Languages）

读取 `config/project-stack-mappings.json`，扫描 hido-router 返回的仓库路径下的工程文件：

- `pom.xml` 含 `spring-boot` → java + spring-boot
- `pom.xml` 不含 spring-boot → java
- `build.gradle(.kts)` → java/kotlin（看内容）
- `package.json` 含 `vue` → typescript + vue
- `package.json` 含 `react` → typescript + react
- `package.json` 不含框架 → typescript / javascript
- `go.mod` → go
- `Cargo.toml` → rust
- `pyproject.toml` / `setup.py` → python（看依赖判 django/fastapi）
- `*.csproj` / `*.sln` → dotnet
- `CMakeLists.txt` → cpp
- `pubspec.yaml` → flutter/dart
- `composer.json` → php（看依赖判 laravel）
- `Package.swift` / `*.xcodeproj` → swift

**stack 判定**：
- 只有前端仓库 → `frontend-only`
- 只有后端仓库 → `backend-only`
- 前后端都有 → `full-stack`
- 移动端 → `mobile`
- 只有运维配置 → `infra`

### 3. 复杂度评估（Complexity）

基于需求描述的特征估算：

| 复杂度 | 判断条件 |
|--------|---------|
| `low` | 明确知道改哪 1-2 个文件，纯逻辑修改，无新依赖 |
| `medium` | 涉及 3-5 个文件，可能需要新增一个模块或一个设计决策 |
| `high` | 跨模块改动，引入新的外部依赖，有多个开放问题需要设计决策 |
| `critical` | 涉及公开 API 变更、安全关键路径（认证/鉴权/加密）、大规模架构调整 |

**默认值**：如果无法准确判断，默认 `medium`（安全做法——宁可多审不少审）。

### 4. 安全敏感度（Security Sensitive）

用 `phase-agent-matrix.json` 中的 `securityTriggerRegex` 正则匹配用户需求文本 + 涉及的文件路径：

```
/\b(auth|login|password|passwd|token|secret|credential|api[_-]?key|session|jwt|oauth|cookie|sql|query|exec|eval|crypto|...)\b/i
```

命中 → `true`，否则 `false`。

### 5. 数据库变更（Database Changes）

用 `phase-agent-matrix.json` 中的 `databaseTriggerKeywords` 匹配：

- 用户需求文本中出现 "migration", "schema", "table", "column", "database" 等关键词
- 或涉及 `@Entity`、`@Table`、migration 文件

命中 → `true`，否则 `false`。

### 6. 模型层级推导（Model Tier）

按 `phase-agent-matrix.json` 的 `modelTierRouting` 规则：

| complexity | securitySensitive | modelTier |
|-----------|-------------------|-----------|
| low | false | `haiku` |
| low | true | `sonnet` |
| medium | any | `sonnet` |
| high | any | `opus` |
| critical | any | `opus` |

---

## 注意事项

1. **本 skill 只做分类，不执行编码/规划**。产出 RequirementProfile JSON 后立即返回，由 smart-flow 消费。
2. **分类不确定时保守**：宁可高估 complexity（多分配 agent 审核），不可低估（跳过关键审核）。
3. **分类结果记录到 `tasks.md`**（OpenSpec 状态文件），与 Phase 状态一起持久化。
4. **失败时默认**：如果完全无法分类（如用户需求太模糊），默认 `scope=new-feature, stack=full-stack, complexity=medium, securitySensitive=false, databaseChanges=false, modelTier=sonnet`。