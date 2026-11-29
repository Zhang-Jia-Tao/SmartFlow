---
name: security-gate
description: 安全门禁——扫描改动文件的 OWASP 漏洞、密钥泄漏、注入风险。Phase 7 代码审核的安全维度——发现 CRITICAL/HIGH 即阻挡交付。Based on ECC security-reviewer.
---

# Security Gate — 安全门禁

## 定位

SmartFlow Phase 7 的安全审核维度。委托给 ECC security-reviewer，扫描 Phase 6 产出的改动代码，发现密钥泄漏、SQL 注入、XSS、认证绕过等。安全 issue 分级处理：CRITICAL/HIGH 退回 Phase 6 修，MEDIUM 标注在审核报告中，LOW 不拦路。

> 本 skill 是 SmartFlow 与 ECC 的桥接器。ECC security-reviewer 不可用时**不阻塞流程**——跳过并标记 `no-security-review`。

## 调用时机

- SmartFlow Phase 7：代码质量审核之后，e2e-test 之前
- 任何涉及认证、授权、数据驱动、外部输入的功能

## 执行流程

### Step 1: 扫改动文件

用 `git diff --name-only <base>...HEAD` 获取 Phase 6 改动文件列表。只改配置文件（`.yml`, `.properties`）、文档（`.md`）、测试文件 → 跳过安全扫描，直接返回"无安全关注面"。

### Step 2: 委托 ECC security-reviewer

```
Agent(subagent_type:"security-reviewer")
输入：改动文件列表 + 变动摘要（来自 Phase 6 code-agent 产出）
工具委托：Read, Grep, Glob（只读）
```

### Step 3: 分级

ECC security-reviewer 返回的 findings 按表分级：

| 分级 | 控制 | 含义 |
|------|------|------|
| CRITICAL | **阻挡** | 密钥/Token 泄漏、SQL 注入、命令注入、可被公开利用的越权 |
| HIGH | **阻挡** | XSS、不安全的反序列化、认证绕过、敏感数据明文记录 |
| MEDIUM | 警告 | 不安全的随机数、弱密码算法、缺少 HTTPS 强制 |
| LOW | 通知 | 信息暴露、缺少 Security Header（不拦路） |

### 归宿

- 无 CRITICAL/HIGH → 继续 Phase 7 下一步（e2e-test），MEDIUM/LOW 写入审核报告
- 有 CRITICAL/HIGH → 退回 Phase 6 修复，在反馈中包含安全 findings

## 失败降级

| 触发条件 | 行为 |
|---------|------|
| security-reviewer 不存在 | 跳过，标记 `no-security-review`，继续 Phase 7 |
| security-reviewer 调用超时（>3min） | 重试 1 次；仍超 → 跳过，标注 `security-review-timeout` |
| git diff 无改动文件 | 跳过，无需安全扫描 |
| 仅配置文件/文档/测试文件改动 | 返回"无安全关注面" |

## 反例

| # | 不要做 | 为什么 | 替代 |
|---|--------|--------|------|
| 1 | 在 security-gate 内直接审查代码 | 安全审查需要 OWASP 知识，不应在本 skill 内重新实现 | 委托给 security-reviewer |
| 2 | security-reviewer 不可用时卡住流程 | ECC 是增强项不是硬依赖 | 跳过，标注 `no-security-review` |
| 3 | 手动判断 finding 严重级别 | 手动判断不一致，偏松偏严都有 | 标准化分级表 — 统一按 OWASP 定级 |