---
name: dev-server
description: 打开浏览器访问本地开发服务。Triggers on "打开浏览器", "连接浏览器", "dev-browser", "打开页面", "启动浏览器调试", or when chrome-devtools MCP needs to navigate to a local/dev URL.
---

# dev-server — 打开浏览器访问本地开发服务

做完就停。

## 前置依赖

- **chrome-devtools MCP**：已安装并可用（`navigate_page`、`take_snapshot`、`take_screenshot`、`list_pages`、`select_page`、`new_page`）。

## Step 1: 确定目标地址

按优先级确定要访问的 URL（端口探测细节和常见默认端口见 [references/ports.md](references/ports.md)）：

1. 用户明确给了地址 → 直接用
2. 流程中已知 dev server 地址 → 直接用
3. 从项目配置推断端口（`package.json` scripts / `vite.config.*` / `vue.config.js` / `.env`）

## Step 2: 检查 localhost 域名映射（SSO 场景）

**关键**：很多企业内部项目使用 SSO（如 CAS）认证，认证回调地址通常是域名而非 `localhost`。直接用 `http://localhost:8080` 访问，SSO 登录后回调可能失败。

```powershell
# 读 hosts 文件，找 127.0.0.1 的域名映射
Get-Content C:\Windows\System32\drivers\etc\hosts | Select-String -Pattern "127\.0\.0\.1"
```

- **有映射**（如 `127.0.0.1 dev.mycorp.com`）→ 将 URL 中的 `localhost`/`127.0.0.1` 替换为映射域名
- **无映射** → 询问用户是否有 SSO 域名映射需求，或直接用 localhost

## Step 3: 打开浏览器并导航

用 chrome-devtools MCP：

1. `list_pages` 查看当前浏览器状态
2. 有已打开页面 → `select_page` 选择，再 `navigate_page` 导航到目标 URL
3. 无页面 → `new_page` 创建新页面并导航

## Step 4: 确认页面加载

导航后调 `take_snapshot` 确认页面已加载（有预期元素），而非空白页、错误页或 SSO 登录页。

- 正常加载 → 完成
- 跳转 SSO 登录页 → 🔴 **CHECKPOINT：停下，向用户输出「请在打开的 Chrome 窗口完成 SSO 登录，登录后回复"已登录"」，等回复后再继续。** 不代填账号密码、不点"记住我"、不重试导航。chrome-devtools MCP 用持久化 Chrome profile，首次手动登录后登录态保留
- 显示错误（404/500）→ dev server 可能未启动，用 `Test-NetConnection -ComputerName localhost -Port <port>` 探活：
  - 端口不通 → 提示用户"dev server 未启动，是否需要我启动？"，不自行启动
  - 端口通但 404 → 检查路径是否正确
  - 端口通但 500 → 检查终端输出看 dev server 报错

## 失败模式与 fallback

| 触发条件 | 一线修复 | 仍失败兜底 |
|---|---|---|
| chrome-devtools MCP 不可用（未安装/未连接） | 告知用户需安装 MCP，参考黑名单 #4 | 终止，不用 WebFetch 替代 |
| Step 1 推断不出端口（非前端工程/无配置文件） | 🔴 **CHECKPOINT：问用户要地址**，不自行猜测 | 用户也给不了 → 终止 |
| SSO 登录页反复出现（登录态不保留） | 提示用户检查是否用了无痕模式 | 让用户手动在 Chrome 里登录一次，再重试 |
| `Test-NetConnection` 超时 | 换 `curl http://localhost:<port>` 试 1 次 | 仍不通 → dev server 确实未启动 |

## 完成后返回

一句话 + 关键事实，不返回中间过程（导航历史、snapshot 原文不返回）：

| 结果 | 返回内容 |
|---|---|
| 打开成功 | `已打开 <最终 URL>｜page: <页面标识>` |
| 停在 CHECKPOINT | `等待用户完成 SSO 登录：<URL>` |
| 打开失败 | `打开失败：<现象>` + 已试过的一线修复 |

## 反例与黑名单（不要做什么）

| # | 不要做 | 为什么 | 替代 |
|---|---|---|---|
| 1 | 跳过 hosts 检查直接用 localhost | SSO 回调地址是域名，localhost 会导致认证失败 | Step 2 必做，有映射就替换 |
| 2 | 用户未确认就假定端口 | 猜错端口打开的是别人的服务或空白页；端口冲突时 dev server 可能自动换端口（8081/3001），以终端输出为准 | 推断不出 → 问用户 |
| 3 | 在 SSO 登录页自行尝试填表提交 | SSO 凭据不应由 agent 处理，且可能触发风控 | 停下让用户手动登录 |
| 4 | 用 WebFetch 替代浏览器 MCP | WebFetch 无登录态、无 JS 执行，打不开 SSO 页 | MCP 不可用就告知用户装 |
| 5 | 连续重试导航超过 3 次 | 页面打不开多半是 dev server 问题，重试无意义 | 3 次失败 → 探活或问用户 |
| 6 | 用非持久化 profile 开浏览器 | 用无痕/临时 profile 登录态不保留，每次都要重登 | 用 MCP 默认的持久化 Chrome profile；Edge 用户以 `msedge.exe --remote-debugging-port=9222` 启动后连 |
