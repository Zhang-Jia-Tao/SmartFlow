---
name: connection-context
description: 连接上下文管理——测试环境连接、只读数据库查询、服务器日志查询、写操作安全门禁与回滚、需求文档凝练。在 Phase 1（初始化目录结构）、开发中（按需查询）、Phase 8（凝练 summary.md）三处调用。Trigger on "连接测试服务器", "查询数据库", "查日志", "连测试环境", "连接信息", "测试环境配置", "connection", "db query", "database query", "server logs", "rollback", "回滚", "写数据库", "修改数据", "更新数据", "删除数据", "插入数据"。
---

# connection-context — 连接上下文管理

做完就停。不做具体实现，只负责连接信息管理、安全查询、回滚记录和文档凝练。

## 定位

本 skill 是 **SmartFlow 的连接与数据访问层**——不写业务代码，不替代 code-agent。它提供三个时间节点的服务：

| 调用时机 | 动作 | 触发条件 |
|---------|------|---------|
| Phase 1 末尾 | 初始化 `doc/<branch>/` 目录骨架 + `connection.json` 模板 | 编排器在 Phase 1 clone/codegraph/UA 完成后调用 |
| 开发中（Phase 6） | 按需：查询数据库 / 查询服务器日志 / 安全写操作 | 用户或 code-agent 需要查测试环境数据 |
| Phase 8 归档后 | 凝练整体需求文档，保存 `summary.md` | `/opsx:archive` 完成后 |

---

## Phase 1: 目录初始化

### Step 1.1: 确定分支名和路径

1. 运行 `git branch --show-current` 获取当前分支名
2. 去掉 `feature/` 或 `feature_` 前缀（如有），得到 `branchShortName`
3. 路径：`<项目根目录>/doc/<branchShortName>/`

如果项目根目录下没有 `doc/` 目录，创建它。

### Step 1.2: 创建目录骨架

在 `doc/<branchShortName>/` 下创建：

```
doc/<branchShortName>/
├── connection.json    # 连接信息（模板）
├── rollback/           # 写操作回滚 SQL 存放目录
└── .gitkeep            # 确保空目录被 git 追踪（放入 rollback/）
```

**不覆盖已有文件**——如果 `connection.json` 已存在，跳过创建，只报告"已存在"。

### Step 1.3: 生成 connection.json 模板

创建 `doc/<branchShortName>/connection.json`，内容为模板（所有值留空或为占位符）：

```json
{
  "_comment": "连接信息配置。密码和 token 不存明文——引用环境变量或密钥管理服务",
  "branch": "<branchShortName>",
  "createdAt": "<ISO timestamp>",
  "testServers": [
    {
      "name": "测试应用服务器",
      "host": "",
      "port": 22,
      "user": "",
      "authMethod": "ssh-key",
      "authRef": "${TEST_SSH_KEY_PATH}",
      "logPaths": [
        "/var/log/app/application.log",
        "/opt/app/logs/error.log"
      ],
      "connectionPriority": ["ssh", "kubectl", "direct"],
      "notes": "SSH 跳板机或直连"
    }
  ],
  "testDatabases": [
    {
      "name": "测试数据库",
      "type": "mysql",
      "host": "",
      "port": 3306,
      "database": "",
      "user": "",
      "passwordRef": "${TEST_DB_PASSWORD}",
      "connectionPriority": ["ssh-tunnel", "kubectl-port-forward", "direct"],
      "readOnly": true,
      "notes": "只读查询，写操作需用户确认并保存回滚"
    }
  ],
  "queryHistory": [],
  "rollbackRecords": []
}
```

**告知用户**：`connection.json` 模板已生成，路径 `doc/<branchShortName>/connection.json`，请填写真实的连接信息（密码用环境变量引用如 `${TEST_DB_PASSWORD}`，不存明文）。

Phase 1 初始化完成。tasks.md 不需要为此额外标记（Phase 1 自身的 `phase1:done` 已覆盖）。

---

## 连接测试（5 级优先级回退）

连接信息从 `doc/<branchShortName>/connection.json` 读取。按 `connectionPriority` 字段指定的顺序逐个尝试，首个成功即停止。

### Level 1: SSH

**适用**：服务器在内网、通过跳板机可达。

```bash
# 测试 SSH 连通性（不执行命令，仅验证认证）
ssh -o ConnectTimeout=5 -o BatchMode=yes <user>@<host> "echo SSH_OK"

# SSH 端口转发（数据库）
ssh -o ConnectTimeout=5 -f -N -L <localPort>:<dbHost>:<dbPort> <user>@<host>
```

成功标志：返回 `SSH_OK` 或端口转发建立成功。失败 → 进入 Level 2。

### Level 2: kubectl exec / port-forward

**适用**：服务部署在 Kubernetes 集群。

```bash
# 检查 kubectl 可用 + 集群连通
kubectl cluster-info

# 进入 pod 执行命令（查日志）
kubectl exec -it <pod-name> -- <command>

# 端口转发（数据库）
kubectl port-forward svc/<service-name> <localPort>:<servicePort>
```

成功标志：`kubectl cluster-info` 返回集群信息，或 `kubectl exec`/`port-forward` 成功。失败 → 进入 Level 3。

### Level 3: 直接 TCP 连接

**适用**：同网段、VPN 已连接。

根据操作系统选择测试方式：

```bash
# Windows (PowerShell)
Test-NetConnection -ComputerName <host> -Port <port> -InformationLevel Quiet

# macOS / Linux
nc -zv <host> <port> 2>&1
# 或
timeout 5 bash -c "echo >/dev/tcp/<host>/<port>" 2>&1 && echo "TCP_OK" || echo "TCP_FAIL"
# 或
telnet <host> <port>
```

成功标志：返回 `True`、`succeeded`、`TCP_OK` 或连接成功。失败 → 进入 Level 4。

### Level 4: MCP 工具

**适用**：已有 MCP 集成的数据库（如 Supabase MCP）。

检查可用的 MCP 工具：
1. 如果 `mcp__supabase` 可用 → 调用其 `list_tables` 或 `execute_sql`（SELECT only）测试连通
2. 如果 `mcp__codegraph` 的 `codegraph_explore` 当前项目有数据库配置文件 → 可以此为入口追踪连接信息

成功标志：MCP 调用返回数据。失败 → 进入 Level 5。

### Level 5: 用户手动输入

以上 4 级全部失败后：

1. 用 `AskUserQuestion` 告知用户目前所有自动连接方式均失败
2. 列出尝试过的连接方式和失败原因
3. 提供选项：
   - "我手动提供连接方式" → 用户输入 SSH 命令、kubectl 命令或直接连接信息
   - "跳过连接测试" → 继续流程，标注 `no-connection`，后续需要数据时再试
   - "更新 connection.json 后重试" → 等待用户修改配置后重新从 Level 1 开始

---

## 只读查询

### 数据库查询

**核心原则**：默认只允许只读操作。所有 SQL 在执行前必须过白名单检查。

#### SQL 白名单（允许的操作）

| 允许 | 禁止 |
|------|------|
| `SELECT` | `INSERT`, `UPDATE`, `DELETE` |
| `SHOW` (MySQL) | `ALTER`, `DROP`, `TRUNCATE` |
| `DESCRIBE` / `DESC` | `CREATE`, `RENAME` |
| `EXPLAIN` | `GRANT`, `REVOKE` |
| `\d` / `\dt` (PostgreSQL) | `COPY ... FROM` |
| `.tables` / `.schema` (SQLite) | 任何 DDL 语句 |

#### 执行流程

1. **读取连接信息**：从 `doc/<branchShortName>/connection.json` 读取 `testDatabases` 配置
2. **建立连接**：按连接优先级建立数据库连接（SSH tunnel → kubectl port-forward → direct）
3. **SQL 审查**：用户提供的 SQL 在执行前检查：
   - 提取第一个关键字（去除前导空格和注释）
   - 如果在**允许**列表 → 执行
   - 如果在**禁止**列表 → 进入「写操作安全门禁」流程
   - 无法识别 → 拒绝执行，提示用户明确意图
4. **执行并返回结果**：只读查询直接执行，返回结果。大结果集（>100 行）提示截断并提供导出建议。
5. **连接信息更新**：将连接状态更新到 `connection.json` 的 `queryHistory` 数组中。

#### 日志查询模板

根据 `connection.json` 中的 `logPaths` 配置：

```bash
# SSH 方式查日志
ssh <user>@<host> "tail -n <lines> <logPath>"

# 带 grep 过滤
ssh <user>@<host> "grep '<pattern>' <logPath> | tail -n 50"

# 按时间范围
ssh <user>@<host> "awk '/2026-10-19 10:/, /2026-10-19 11:/' <logPath>"

# kubectl 方式
kubectl logs <pod-name> --tail=<lines>
kubectl logs <pod-name> --since=1h | grep '<pattern>'
```

---

## 写操作安全门禁

### 拦截流程

当 SQL 审查检测到**禁止关键字**（INSERT/UPDATE/DELETE/ALTER/DROP/TRUNCATE）时：

1. **硬阻断**：不执行 SQL
2. **提示确认**：用 `AskUserQuestion` 告知用户：
   ```
   问题：检测到写操作 [INSERT/UPDATE/DELETE/...]，默认禁止。是否确认执行？
   选项：
     "确认执行，先保存回滚数据" — 先 SELECT 原值，保存回滚 SQL，再执行写操作
     "取消操作" — 不执行任何操作
   ```
3. **保存回滚数据**（用户选择"确认执行"后）：
   - 解析 SQL，识别被修改的表和 WHERE 条件
   - 对每一行受影响的数据，先执行 `SELECT * FROM <table> WHERE <condition>` 获取原始值
   - 生成回滚 SQL 文件：`doc/<branchShortName>/rollback/<timestamp>_<operation>.sql`
   - 回滚文件格式见下节
4. **执行写操作**：回滚数据保存成功后，执行用户的写操作
5. **记录**：将写操作记录追加到 `connection.json` 的 `rollbackRecords` 数组：
   ```json
   {
     "timestamp": "<ISO timestamp>",
     "operation": "UPDATE",
     "table": "users",
     "condition": "id = 42",
     "rollbackFile": "rollback/20261019_103000_UPDATE_users.sql",
     "confirmedBy": "user"
   }
   ```

### 回滚文件格式

`doc/<branchShortName>/rollback/<timestamp>_<operation>.sql`：

```sql
-- ============================================
-- 回滚脚本
-- 原始操作: UPDATE users SET email='new@example.com' WHERE id=42
-- 执行时间: 2026-10-19 10:30:00
-- 操作人确认: user
-- ============================================

-- 回滚方式：执行以下 SQL 恢复原始值
UPDATE users SET email = 'old@example.com' WHERE id = 42;

-- 验证恢复
-- SELECT email FROM users WHERE id = 42;
-- 预期结果: old@example.com
```

如果是 INSERT 操作，回滚为 DELETE；如果是 DELETE 操作，回滚为 INSERT（含原始所有列值）。

---

## Phase 8: 文档凝练

### 触发条件

Phase 8 中 `/opsx:archive` 完成后调用。传入参数：
- `action=summary`
- `branch=<分支名>`
- `openspecDir=<openspec/changes/名称>`

### 凝练流程

1. **读取 OpenSpec artifacts**：从 `openspecDir` 读取：
   - `proposal.md` — 需求概述、背景、目标
   - `specs/` — 功能规格
   - `design.md` — 架构设计决策
   - `tasks.md` — 实际执行的任务列表（含 `phaseN:done`/`phaseN:skip` 标记）

2. **提取关键信息**：
   - 需求标题（从 proposal.md 的 H1）
   - 一句话需求概述
   - 涉及模块/服务列表
   - 关键设计决策（从 design.md 提取 2-5 条）
   - 数据库变更摘要（如果 doc 下存在 `init.sql`）
   - 配置变更摘要（如果 doc 下存在 `nacos`）
   - 实际执行的 agent/skill 列表（从 tasks.md 提取）
   - 代码变更量（从 Phase 8 的 commit 信息中提取）

3. **生成 summary.md**：保存到 `doc/<branchShortName>/summary.md`：

```markdown
# <需求标题>

> 分支：`<branchShortName>` | 归档时间：<ISO timestamp> | 复杂度：<low/medium/high/critical>

## 需求概述

<从 proposal.md 提取的一两段概述>

## 涉及模块

| 模块 | 变更类型 | 说明 |
|------|---------|------|
| ... | ... | ... |

## 关键设计决策

1. <决策 1>
2. <决策 2>
...

## 数据库变更

<从 init.sql 摘要，无变更则写"无">

## 配置变更

<从 nacos 摘要，无变更则写"无">

## 执行流程摘要

| Phase | 状态 | 关键 agent/skill |
|-------|------|-----------------|
| 0 | done/skip | ... |
| 1 | done/skip | ... |
| ... | ... | ... |
| 8 | done | commit-deploy, /opsx:archive |

## 连接信息

- 测试服务器：<从 connection.json 摘要>
- 测试数据库：<从 connection.json 摘要>
- 写操作回滚记录：<条数> 条（见 `rollback/` 目录）

## 相关文件

- 连接配置：`doc/<branchShortName>/connection.json`
- 数据库迁移：`doc/<branchShortName>/init.sql`（如有）
- Nacos 配置：`doc/<branchShortName>/nacos`（如有）
- 回滚脚本：`doc/<branchShortName>/rollback/`（如有）
- OpenSpec 规范：`<openspecDir>/`

## Token 消耗分析

> 数据来源：`~/.claude/metrics/costs.jsonl`（本次 session）+ `tasks.md` 各 Phase 时间戳交叉关联

### 按 Phase 拆分

| Phase | 状态 | 执行时段 | 关键调用 | 预估占比 |
|-------|------|---------|---------|---------|
| 0 | done/skip | <T0-T1> | hido-router, requirement-classifier | ~5% |
| 1 | done/skip | <T1-T2> | clone, codegraph, UA, language skills | ~5% |
| 2 | done/skip | <T2-T3> | /opsx, planner/architect | ~15% |
| 3 | done/skip | <T3-T4> | pixso-reader / ui-prototype | ~5% |
| 4 | done/skip | <T4-T5> | code-researcher, code-architect | ~10% |
| 5 | done | <T5-T6> | AskUserQuestion（人工，无 token） | 0% |
| 6 | done/skip | <T6-T7> | code-agent ×N + language skills | ~35% |
| 7 | done/skip | <T7-T8> | orch-review + reviewers + security | ~20% |
| 8 | done | <T8-T9> | commit-deploy, /opsx:archive, summary | ~5% |

> 占比为预估值。实际按 costs.jsonl 中本 session 最后一行的 token 总量，结合各 Phase 时间跨度近似分配。

### 总消耗

| 指标 | 数值 |
|------|------|
| 总 input tokens | <从 costs.jsonl> |
| 总 output tokens | <从 costs.jsonl> |
| 总 cache read tokens | <从 costs.jsonl> |
| 总 cache write tokens | <从 costs.jsonl> |
| 预估成本 (USD) | <从 costs.jsonl estimated_cost_usd> |
| 模型 | <从 costs.jsonl model> |
| 总 Phase 数 | <done 的数量> |
| 跳过的 Phase | <skip 的数量及编号> |
```

**Token 消耗分析章节用于后续分析**——扫描各 `doc/*/summary.md` 即可：
- 按 `complexity` 聚合，看 low/medium/high/critical 各档平均 token 和成本
- 按 `scope`（new-feature / bug-fix / refactor）聚合，看不同类型的消耗特征
- 识别高消耗 Phase（如 Phase 6 占比持续 >50% → 考虑优化 code-agent 的上下文投喂策略）
- 按 `languages` 和 `stack` 对比，看全栈 vs 纯后端 vs 纯前端的成本差异
- 为后续流程升级提供数据支撑（如 complexity=low 实际平均 $2.3 → 设置 $3 预算告警线）
```

### 不覆盖已有 summary.md

如果 `summary.md` 已存在（如多次归档），追加新版本标记：

```markdown
---
## 更新记录
- <新时间戳>：重新归档，更新执行流程摘要
---
```

将新内容追加在更新记录之后。

---

## 失败模式与 fallback

| 触发条件 | 一线修复 | 仍失败兜底 |
|---------|---------|----------|
| `connection.json` 不存在 | 用户尚未配置连接信息，跳过连接测试。提示用户在 `doc/<branchShortName>/connection.json` 中填写配置 | 不阻塞流程，标注 `no-connection-config` |
| SSH 连接超时 | 检查 host/port/user 是否正确，检查 SSH key 是否加载（`ssh-add -l`） | 进入下一级连接方式 |
| kubectl 不可用或未配置 | 检查 `kubectl config current-context` | 进入下一级连接方式 |
| 直接 TCP 连接被拒 | 检查防火墙/VPN 是否已连接，检查 host/port 是否正确 | 进入下一级连接方式 |
| 数据库只读查询失败 | 检查凭证、检查数据库是否可访问、检查 SQL 语法 | 提示用户修正 SQL 重试 |
| 写操作回滚 SELECT 失败 | 可能行已被其他操作修改，警告用户无法生成回滚 | AskUserQuestion 确认是否继续（无回滚保护） |
| OpenSpec 目录不存在 | Phase 8 未执行归档 | 跳过文档凝练，标注 `no-summary-openspec-missing` |
| git 命令失败（获取分支名） | 从当前目录名推断项目名 | 用目录名作为 branchShortName |

---

## 反例与黑名单

| # | 不要做 | 为什么 | 替代 |
|---|--------|--------|------|
| 1 | 在 `connection.json` 中存明文密码 | 安全风险——密码泄露 | 用环境变量引用 `${ENV_VAR}` 或密钥管理服务引用 |
| 2 | 默认允许写操作 | 数据安全——误操作导致数据丢失 | SQL 白名单拦截，写操作必须用户逐次确认 |
| 3 | 写操作前不保存回滚数据 | 无法恢复——误操作后果不可逆 | 先 SELECT 原值 → 生成回滚 SQL → 执行写操作 |
| 4 | 覆盖已有的 `connection.json` | 用户已填写的配置被抹除 | 只在文件不存在时生成模板，存在时跳过 |
| 5 | 连接失败时卡住流程 | 连接是增强项不是硬依赖 | fail-open 降级，标注缺失，不阻塞 Phase |
| 6 | 在 `summary.md` 中放敏感信息 | 密码/token 归档后可能被分享 | 引用文件路径而非内容，敏感信息用 `***` 或 `见 connection.json` |
| 7 | 用 `connection.json` 的 logPaths 做删除操作 | 生产日志不可逆 | 日志查询只做 `tail`/`grep`/`cat`（只读），不做 `rm`/`truncate` |
| 8 | 为 connection-context 创建独立 agent | 连接测试/查询是脚本化操作，不需要 LLM 推理 | Skill 内联 Bash 命令即可 |

---

## 与其他 Skill 的关系

- **database-migrations**：负责 schema 变更的 SQL 生成（`init.sql`）。connection-context 负责执行这些 SQL 前后的数据保护和查询。
- **commit-deploy**：负责提交和部署。connection-context 负责测试环境的连接和验证。
- **smart-flow（编排器）**：在 Phase 1/6/8 调用 connection-context——Phase 1 创建目录骨架，Phase 6 按需查询，Phase 8 凝练文档。
- **security-gate**：如果 security-gate 可用，写操作除了过本 skill 的门禁，还会过 security-gate 的敏感操作检查。