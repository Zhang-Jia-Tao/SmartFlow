# SmartFlow 证据门禁参考（G1–G7）

> 本文件是 `SKILL.md`「运行状态与证据门禁」章节的展开。脚本不可用时按本文件的读写格式人工核对。

## 0. 为什么要有门禁

一次真实运行的复盘（同一个后端需求，9 个 phase 的编排）：

| 现象 | 后果 |
|---|---|
| 全程 `Skill()`/`Agent()` 调用数为 0，所有 phase 内联执行 | "编排器"退化为一次性手写，阶段的裁剪/门禁/交叉验证全部失效 |
| 没有跑任何编译命令，只在文档里写"本机无 mvn" | 提交的测试文件缺 import，`test-compile` 必失败，但无人知晓 |
| 自检写成 `grep ... ; echo OK` | 自检通过为假阳性，掩盖了真实缺陷 |
| 文档写"11 个用例/12 个函数" | 实际 10 个用例/11 个函数，交付可信度受损 |
| DDL 用了 MySQL 语法放进 PostgreSQL 项目 | 迁移执行即失败，且未随提交入库 |
| 更新分支依赖 `updateById`，但实体无主键、表无主键 | 更新路径 100% 运行时报错，单测全 mock 掉后测不出 |
| 新增公式函数只注册未调用 | `Sum(1,2,3)` 运行时直接报 `INVALID_ARGUMENT` |

门禁的目标不是"更多检查"，而是**让"完成"这个词有机械可验证的含义**。

---

## 1. 门禁定义

| 门禁 | 通过条件 | 记录位置 | 典型证据文件名 |
|---|---|---|---|
| G1 能力探针 | 每条候选命令都真实执行过，至少一条可用于自证编译/测试 | `run-state.capabilities` | `G1-capability.txt` |
| G2 契约核对 | `contract.identifiers/persistence/dialect` 非空且与需求原文逐字对应 | `run-state.contract` | `G2-contract.md` |
| G3 编译 | 最近一次编译 exitCode=0，且 `testsCompiled=true` | `run-state.gates.G3` | `G3-build.txt` |
| G4 运行期冒烟 | 追溯表里每个 `done` 项至少有 1 条真实调用记录 | `run-state.gates.G4` | `G4-smoke.txt` |
| G5 断言核对 | 每个文档断言 `expected === actual` | `run-state.claims[]` | `G5-claims.txt` |
| G6 独立评审 | 评审来自独立上下文 agent，静态结论已标注 | `run-state.gates.G6` | `G6-review.txt` |
| G7 交付完整 | `git status` 干净（除运行态目录），commit message 可读 | `run-state.gates.G7` | `G7-git.txt` |

---

## 2. `.smartflow/run-state.json` 最小示例

```json
{
  "runId": "2026-10-27T06:31:00Z-smarflow",
  "mode": "smart",
  "profilePath": ".smartflow/requirement-profile.json",
  "capabilities": {
    "probedAt": "2026-10-27T06:32:10Z",
    "probes": [
      { "cmd": "mvn -v", "exitCode": 127, "result": "mvn not found" },
      { "cmd": "javac -version", "exitCode": 0, "result": "javac 1.8.0_181" },
      { "cmd": "psql information_schema", "exitCode": 0, "result": "PG 9.x reachable (read-only)" }
    ],
    "primaryBuild": "javac -encoding UTF-8 -d out <sources>",
    "fallback": "无 mvn：javac 直编主源码 + 测试源码（junit jar 由 IDE 提供则记录路径）"
  },
  "conventions": [
    { "source": "CLAUDE.md §8.2", "rule": "测试方法命名 shouldXxx_whenYyy" },
    { "source": "CLAUDE.md §9.1", "rule": "SQL 放 doc/<分支名>/init.sql 并随分支提交" }
  ],
  "phases": {
    "0": { "status": "done", "at": "2026-10-27T06:33:00Z", "artifacts": [".smartflow/requirement-profile.json"] },
    "3": { "status": "skipped", "reason": "stack=backend-only" },
    "6": { "status": "done", "evidence": ["evidence/G3-build.txt"] }
  },
  "contract": {
    "identifiers": [
      { "spec": "Ceil()", "impl": "Ceiling/Ceil", "match": false, "action": "待确认：是否补 Ceil 别名" }
    ],
    "persistence": [
      { "table": "tpl_input_param", "pk": null, "notNull": ["param_code", "param_type", "editable"], "unique": [] }
    ],
    "dialect": "postgresql"
  },
  "requirementTraceability": [
    {
      "id": "P0-1",
      "source": "销售项计算_待补后端接口清单.md:12",
      "clause": "POST /api/input-params/save 逐条 upsert",
      "plannedFiles": ["InputParamController.java", "TplInputParamServiceBiz.java"],
      "verifyCommand": "curl -X POST ... | jq .code",
      "status": "partial",
      "note": "更新分支依赖实体主键，当前表无主键，未闭环"
    }
  ],
  "gates": {
    "G3": { "status": "pass", "command": "javac -encoding UTF-8 -d out $(sources)", "exitCode": 0, "testsCompiled": true, "evidence": "evidence/G3-build.txt" },
    "G4": { "status": "pass", "evidence": "evidence/G4-smoke.txt", "cases": 7 },
    "G6": { "status": "pass", "agent": "java-reviewer", "sameContext": false, "evidence": "evidence/G6-review.txt" },
    "G7": { "status": "pass", "untrackedDeliverables": [], "commit": "feat: 参数保存接口" }
  },
  "claims": [
    { "claim": "10 个单元测试", "command": "grep -c '@Test' TplInputParamServiceBizTest.java", "expected": 10, "actual": 10, "evidenceFile": "evidence/G5-claims.txt" }
  ],
  "provenance": {
    "readOtherImplementations": ["test/20261027_deliver@4b4dd014 的 service/controller/test"],
    "decision": "用户要求独立重写，已读过的文件如实登记"
  },
  "details": {},
  "delegation": [
    { "phase": "6", "target": "code-agent", "purpose": "实现 save 接口与单元测试", "result": "1 lane" },
    { "phase": "7", "target": "java-reviewer", "purpose": "独立评审（新上下文）", "result": "8 条问题" }
  ],
  "reviewFindings": [
    { "severity": "fatal", "file": "TplInputParamServiceBiz.java:185", "issue": "updateById 无主键", "fixed": false }
  ]
}
```

> `delegation` 是"编排形态自证"：Phase 6/7 没有任何 subagent/skill 调用记录 = 编排未生效。确需内联时写 `{ "phase": "6", "inline": true, "purpose": "单文件改动，内联更省 context" }`。

---

## 3. 证据文件规范

一个证据文件是**可复现的命令日志**，不写总结、不删错误行：

```text
$ javac -encoding UTF-8 -d out $(find src/main -name '*.java')
<原始输出>
$ exit=0

$ javac -encoding UTF-8 -d out -cp "$JUNIT" $(find src/test -name '*.java')
src/test/.../TplInputParamServiceBizTest.java:206: error: cannot find symbol
$ exit=1
```

规则：
- 命令与输出同文件，`$ exit=N` 必须写；
- 输出被截断时保留头尾并注明 `[truncated N lines]`，不改写关键行；
- 门禁失败也要保留证据（失败证据同样是证据）。

---

## 4. 各栈命令模板

### Java + Maven
```bash
mvn -v                                   # G1
mvn -o -q test-compile                   # G3（离线，避免拉网）
mvn -o -q test -Dtest='*BizTest'         # G4 的一部分（单测）
```
### Java 无 Maven
```bash
"$JAVA_HOME/bin/javac" -version
# 主源码
"$JAVA_HOME/bin/javac" -encoding UTF-8 -d /tmp/out $(find src/main/java -name '*.java')
# 测试源码（需要 junit-jupiter + mockito jar 在 classpath）
"$JAVA_HOME/bin/javac" -encoding UTF-8 -d /tmp/out -cp "/tmp/out:$JARS" $(find src/test/java -name '*.java')
```
### TypeScript / 前端
```bash
npx tsc --noEmit -p tsconfig.json
npx vitest run --reporter=dot
```
### Python
```bash
python -m compileall -q src
python -m pytest -q
```
### Go / Rust
```bash
go build ./... && go test ./...
cargo check --all-targets && cargo test
```

### 数据库 schema 探测（G2）
```sql
-- PostgreSQL
SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns WHERE table_name='<table>' ORDER BY ordinal_position;
SELECT c.conname, c.contype FROM pg_constraint c JOIN pg_class t ON t.oid=c.conrelid WHERE t.relname='<table>';
SELECT indexname, indexdef FROM pg_indexes WHERE tablename='<table>';
-- MySQL
SELECT COLUMN_NAME, IS_NULLABLE, COLUMN_DEFAULT, COLUMN_KEY FROM information_schema.COLUMNS WHERE TABLE_NAME='<table>';
```
方言对照（易错）：

| 需求 | PostgreSQL | MySQL |
|---|---|---|
| 列注释 | `COMMENT ON COLUMN t.c IS '...'` | `COMMENT '...'` 可内联 |
| 自增主键 | `GENERATED BY DEFAULT AS IDENTITY` / `serial` | `AUTO_INCREMENT` |
| upsert | `ON CONFLICT (k) DO UPDATE` | `ON DUPLICATE KEY UPDATE` |

### 断言核对（G5）
```bash
grep -c '@Test' src/test/java/**/XxxTest.java          # 用例数
grep -c '@QLFunction' src/main/java/**/CustomQlFunction.java   # 注册函数数
grep -rn 'PostMapping\|GetMapping' src/main/java/**/XxxController.java | wc -l
git status --short                                     # 交付完整性
git show --stat --oneline HEAD                         # 提交内容
```
> 数字必须来自命令，不许手写；文档写完后再跑一次并回填 `actual`。

---

## 5. 冒烟用例模板（G4）

| 被验证对象 | 最小冒烟 | 失败即说明 |
|---|---|---|
| 表达式/公式函数 | `Sum(1,2,3)`、`Ceiling(1.2)`、`Ceil(1.2)`、`Number(null)` | 签名不被引擎支持 / 别名缺失 / null 未兜底 |
| REST 接口 | `curl -s -X POST ... -d @body.json | jq .code` | 契约、校验、事务、异常包装 |
| 更新语义 | 对已存在业务键再保存一次 | 主键缺失、update 未生效、并发覆盖 |
| DDL | 目标库执行 + 回滚脚本 | 方言、非空约束、默认值 |
| 导入链路 | 用一份真实 Excel/CSV 走导入接口 | 字段漏映射（如 unit） |

---

## 6. 反作弊自查清单（Phase 7 结束前逐条回答）

1. 我跑过编译了吗？证据文件里的 exitCode 是多少？
2. 我跑过单元测试吗？还是只有 mock 单测？（mock 通过 ≠ 集成可用）
3. 我声称"环境不支持"之前，真的执行过那条命令吗？
4. 文档里每个数字，哪条命令产出的？
5. 需求点名的每个函数名/字段名，都逐字实现了吗（大小写也算）？
6. 我读过其他分支/历史实现吗？`provenance` 写了吗？
7. 表的主键、非空列、唯一索引，我看的是真实 schema 还是猜的？
8. 评审是独立上下文跑的吗？没跑的部分标注"未执行"了吗？

---

## 7. 与既有资源接线

| 门禁失败 | 首选资源 |
|---|---|
| G3 编译失败 | `agents/java-build-resolver.md`（或对应语言 build-resolver）→ 兜底 `build-error-resolver` |
| G4 冒烟失败 / 静默失败 | `agents/silent-failure-hunter.md`、`skills/verification-loop/` |
| G2 DB 契约 | `skills/database-migrations/`、`skills/postgres-patterns/`（或 mysql/prisma） |
| G6 评审 | `workflows/orch-review.workflow.js` + 语言 reviewer、`agents/code-reviewer.md` |
| 回归风险 | `skills/ai-regression-testing/` |
