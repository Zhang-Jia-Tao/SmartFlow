---
name: commit-deploy
description: 提交代码、合并到 dev、部署到测试环境。Triggers on "提交代码", "commit", "合并到dev", "部署测试环境", "提交并部署", "上线测试", "push", "merge to dev", "deploy to test", or any combination of git commit + merge + deploy operations. Also use this when the user says they're done with a feature and want to wrap up the branch. 做完就停。
---

# commit-deploy — Commit and Deploy

做完就停。

## 两种模式

**Mode A: 仅提交**（"提交代码"、"commit"）— 只在当前 feature 分支 commit，不 merge、不 deploy。
Steps: 1 → 2 → 3 → 4 → 5 → 产出

**Mode B: 提交并部署**（"提交并部署"、"部署测试环境"、"上线测试"、"合并到dev并部署"）— commit → merge to dev → deploy to test。
Steps: 1 → 2 → 3 → 4 → 5 → 6 → 7 → 8 → 9 → 10 → 产出

## Workflow

### Step 1: Check current state

Run `git status` and `git branch --show-current` to confirm:
- There are changes to commit
- Current branch is NOT `dev` or `master` (should be a feature branch)
- Working directory is clean (no uncommitted conflicts)

If on `dev` or `master`, warn the user and abort.

### Step 2: Stage all changes

先 `git status --short` 扫一遍，确认没有构建产物/本地配置混入，再 add：

```bash
git status --short
git add .
```

**必须排除**（发现已暂存则 `git restore --staged <path>` 移出）：`node_modules/`、`dist/`、`build/`、`.vscode/`、`claude/`、`*.log`、`.env*`。

若 `.gitignore` 未含这些条目 → 告知用户建议补充，不擅自改 `.gitignore`。

### Step 3: Generate commit message

Run `git diff --cached --stat` to see what files changed, then generate a concise commit message following the project's convention:

**Format**: `type: description`（禁止使用 `type(scope):` 形式，不带 scope）

**Types**: feat | fix | docs | style | refactor | perf | test | ci | chore

**Rules**:
- Description max 50 characters
- 统一使用 `type: 内容` 形式，**不加 scope**（不要出现 `type(scope):`）
- 核心原则：**描述变动对用户的价值，而非仅描述做了什么**
  - ❌ `feat: 开发包标签简化展示` — 只说了动作
  - ✅ `feat: 开发包仅展示核心标签，减少信息干扰` — 说明了为什么对用户更好
- 问自己：用户为什么需要这个改动？从用户视角回答
- 使用中文

**Examples**:
- `feat: 开发包仅展示核心标签，减少信息干扰`
- `fix: 修复OssInventory查询缺少objectType参数`
- `feat: 新增开源白名单检测提示引导`
- `ci: 升级版本号`

### Step 4: Show and confirm commit message

Show the generated commit message to the user. Ask: "commit message 是否OK？" 

If the user says no, ask what they'd like to change. If yes, proceed.

### Step 5: Commit

**必须等用户在 Step 4 确认后才执行。** 不得自动 commit。

```bash
git commit -m "<message>"
```

### Step 6: Merge to dev

```bash
git checkout dev
git pull origin dev
git merge <feature-branch>
```

If merge conflicts occur, stop and tell the user to resolve them manually.

### Step 7: Push dev

```bash
git push origin dev
```

### Step 8: Ask about deployment

**留在 dev 分支**，不要切回 feature 分支。部署必须在 dev 分支执行。

Ask the user: "是否部署到测试环境？(npm run deploy:test)"

**Do NOT proceed without explicit confirmation.**

### Step 9: Deploy (if confirmed)

```bash
npm run deploy:test
```

This runs `npm run build && bash deploy-test.sh`. May take several minutes.

### Step 10: Switch back to feature branch

部署完成后（或用户跳过部署），切回开发分支：

```bash
git checkout <feature-branch>
```

## 产出

- Commit message 和 hash
- 分支已 merge 到 dev（Mode B）
- dev 已 push 到 remote（Mode B）
- 部署状态（Mode B，如已部署）

## 前置条件

- 当前目录是 git 仓库（`git rev-parse` 成功）
- 存在 `dev` 分支（`git branch -l dev` 非空）
- Mode B 还需 `package.json` 内有 `deploy:test` 脚本

任一不满足 → 停下告知用户，不擅自创建分支或脚本。

## 失败模式与 fallback

| 触发条件 | 一线修复 | 仍失败兜底 |
|---|---|---|
| `git status` 无可提交变更 | 展示 `git status --short`，告知"无变更"，终止 | 不空 commit，不继续后续步骤 |
| `git push origin dev` 被拒（non-fast-forward） | `git pull --rebase origin dev` 后重试 push 1 次 | 仍失败 → 停下，告知用户远端有新提交需手动处理 |
| `git checkout dev` 失败（无 dev 分支） | 停下告知用户"无 dev 分支"，不擅自创建 | 等用户确认是否需要创建 |
| `npm run deploy:test` 不存在 | 先 `cat package.json` 校验 scripts，告知缺失 | 停下，不自行编造部署命令 |
| 部署构建失败（build 报错/deploy-test.sh 中途失败） | 保留 dev 分支，输出报错摘要 | 询问用户"是否回滚 dev 的本次 merge"（`git revert -m 1 <merge-commit>`），不自动回滚 |
| merge 冲突 | 停止，告知用户手动解决 | `git merge --abort` 回到 merge 前，不强行提交 |

## 注意点

- **commit message 结尾**：按用户级 CLAUDE.md 约定，git commit 消息以 `Co-Authored-By: Claude Code <noreply@anthropic.com>` 结尾。
- **部署必须在 dev 分支**：Step 8-9 留在 dev 分支执行，不切回 feature 分支。

## 反例与黑名单（不要做什么）

| # | 不要做 | 为什么 | 替代 |
|---|---|---|---|
| 1 | `git push --force` 到 dev | 覆盖远端历史，队友提交丢失 | push 被拒 → `git pull --rebase` 后重试 |
| 2 | 直接 push 到 master | master 是保护分支，禁止直推 | 只在 feature 分支 commit，merge 到 dev |
| 3 | `git add -A` 提交构建产物 | node_modules/dist 污染仓库 | Step 2 先 `git status --short` 扫，产物 `git restore --staged` 移出 |
| 4 | 未确认就 commit | commit message 是用户确认点 | Step 4 必须等用户说 OK |
| 5 | 跳过 merge 直接 push feature 到 dev | 绕过 merge 流程，丢失 merge 记录 | Step 6 merge 到 dev 再 push |
| 6 | 部署失败后自动回滚 | 回滚是用户决策，不自动 | 询问用户是否回滚，给命令不执行 |