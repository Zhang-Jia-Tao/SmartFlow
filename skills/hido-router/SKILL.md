---
name: hido-router
description: HiDO 模块识别器。从需求描述定位到涉及的业务模块和前后端仓库。三层漏斗：本地匹配 → GitLab 搜索 → 用户确认。确认后沉淀到本地模块表，下次自动命中。Triggers on "这个需求涉及哪个模块", "定位仓库", "模块识别", or when starting a new requirement and needing to identify the target repos.
---

# HiDO 模块识别器

## 定位

只做一件事：从需求描述定位到涉及的业务模块和前后端仓库。不做需求分析，不做编码，不做流程编排。

模块识别是业务语言到仓库名的映射，**不读代码**——仓库名和 README 在业务语言这一层，代码在更底层。唯一例外：本地有 `.codegraph/` 索引时，对"改现有功能"的需求用 `codegraph_explore` 查落点（有就用，没有不卡住）。

## 三层漏斗

用户带仓库名（如"给 ids-patchs 加个接口"）则直接确认，跳过漏斗。

### Step 1: 本地匹配

1. 从需求描述提取业务关键词，读 `references/modules.md` 关键词匹配
2. 如有已索引仓库（`.codegraph/` 存在），用 `codegraph_explore` 查询（传 `projectPath`）——仅对"改现有功能"有效；纯新功能搜不到，不卡住，进 Step 2
3. 命中 → 候选列表，进 Step 3；未命中 → Step 2

### Step 2: 查找 GitLab

1. 通过浏览器 MCP 访问 GitLab（`*.hikvision.com.cn`，读取 `~/.claude/hikvision-auth.json` 凭据登录 SSO）
2. 在 hiDO group 下搜索，**只读仓库名和 README**：仓库名匹配（第一信号，工程名 = 业务名），有歧义时读 README 确认
3. 命中 → 候选列表，进 Step 3；未命中 → Step 3 直接问用户

### Step 3: 用户确认

把候选仓库列表展示给用户（本地 + GitLab 合并结果），用 `AskUserQuestion` 让用户确认。

## 失败模式与 fallback

| 触发条件 | 一线修复 | 仍失败兜底 |
|---|---|---|
| 浏览器 MCP 不可用（未安装/未连接） | 跳过 Step 2 GitLab 搜索，直接进 Step 3 问用户要仓库名 | 用户也给不了 → 终止，提示"装浏览器 MCP 后重试" |
| SSO 登录失败（凭据过期/被拒） | 提示用户重新登录 SSO，中止本次识别 | 3 次失败 → 终止，提示用户检查 `~/.claude/hikvision-auth.json` |
| GitLab 搜索无结果（关键词太泛/太窄） | 换关键词重试 1 次（扩大/缩小业务范围） | 仍无 → Step 3 直接问用户业务名，不卡在搜索 |
| 候选多条无法自动消歧 | 列全部候选交用户用 `AskUserQuestion` 裁决 | 用户也不确定 → 让用户去 GitLab 手动确认后回来 |
| `references/modules.md` 缺失或为空 | 跳过 Step 1 本地匹配，直接进 Step 2 | 正常流程，首次使用必然走这条 |
| codegraph 查询报错（索引损坏/版本不匹配） | 忽略，不卡住，进 Step 2 | codegraph 是加速项不是依赖，坏了不用修 |

## 沉淀

用户确认后写入 `references/modules.md`（模块名、业务关键词、前后端 GitLab 地址、本地路径）。

## 产出

- 业务模块名、前后端仓库 GitLab 地址、本地路径（如已 clone）、codegraph 索引状态

## 反例与黑名单（不要做什么）

| # | 不要做 | 为什么 | 替代 |
|---|---|---|---|
| 1 | 未确认就写 `references/modules.md` | 沉淀未经用户确认的模块名会污染本地表，下次自动命中错的 | Step 3 用户确认后才写 |
| 2 | 凭猜测填本地路径 | 本地路径只有 clone 过才有，猜了产出不可信 | 查不到写"未 clone"，不编 |
| 3 | 为定位仓库去读源码 | 仓库名和 README 在业务语言层，读代码是越层 | 只读仓库名和 README |
| 4 | 臆造仓库地址 | GitLab 地址必须从搜索结果来，编了无法访问 | 搜不到 → 问用户 |
| 5 | codegraph 查不到就卡住 | codegraph 是加速项不是依赖，纯新功能本就搜不到 | 忽略，进 Step 2 |
