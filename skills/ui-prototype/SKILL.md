---
name: ui-prototype
description: 生成对齐 HiDO 平台风格的自包含 HTML 交互原型。Triggers on "产出设计稿", "画交互稿", "做原型", "design from requirement", "create mockup", or when SmartFlow Phase 3 needs prototype.
---

# ui-prototype — 交互原型

生成自包含 HTML 文件，对齐 HiDO 平台视觉 token。做完就停，编排器推进下一个 phase。

## 输入

- OpenSpec specs/（行为逻辑）
- 设计文档（如有）

## 执行流程

### Step 0: 判定承接关系（先于页面类型）

先自问「**新页面 or 现有页面加东西**」，二者分叉，不要一律从零画：

- **挂现有平台**（挂 HiDO 菜单/分组/页签，如 iframe 微前端）→ 🔴 **必须**浏览器 MCP 打开真实页面，`evaluate_script` 抓真实 computed style + DOM 结构（顶栏/侧边/菜单分组的 bg/color/height/radius/font，logo 是图片还是文字、导航箭头图标、右侧按钮区），用真实框架做底座，只在里面加新分组/新页面。**禁止**套 visual-baseline token 自画头尾——抽象 token ≠ 真实页面，头尾必然对不上（HiDO-F-06 因此返工两次）。
- **全新独立页面**（不挂现有平台）→ 走 Step 1 按页面类型套布局。

> 实测真实门户结构（hido.hikvision.com.cn 2026-09）见 [references/visual-baseline.md](references/visual-baseline.md)「真实门户框架（实测）」节。

### Step 1: 确认页面类型

按页面类型套对应布局（门户首页/业务列表/详情表单/弹窗/抽屉），布局详情和视觉 token 见 [references/visual-baseline.md](references/visual-baseline.md)。

### Step 2: 生成 HTML 原型

生成自包含 HTML 文件，对齐 visual-baseline.md 的色彩、字体、组件、布局：

- 用 div + class 模拟 HUI 组件外观，不引入 hui 库
- 覆盖状态按页面类型映射（见 visual-baseline.md「按页面类型的状态映射」表），不机械凑齐五态
- 含交互演示（按钮点击、表单输入、弹窗、状态切换）
- 单文件，无外部依赖（CDN 可用）

保存为 `交互原型.html`。截图用 Chrome DevTools MCP 截页面全图保存为 `design-baseline.png`（MCP 不可用时 `npx playwright screenshot "file:///abs/path/交互原型.html" design-baseline.png --viewport-size=1440,900 --full-page`）。

### Step 3: 转 Pixso（可选，用户要求时）

用户要设计精度时转 Pixso，用企业组件替换 div+class 模拟：

1. 🔴 **CHECKPOINT**：确认 Pixso 桌面客户端已打开且 MCP 已连接（`get_all_components` 能返回）。MCP 未连接 → 不转，HTML 原型即为最终交付，标注 `no-pixso`。
2. 用 `code_to_design` 将 HTML 原型转为 Pixso 设计节点
3. 用 `create_instance` 替换为企业组件，`set_bound_variables`/`set_fill_style`/`set_text_style` 绑定 token
4. 用 `get_screenshot` 截图保存为 `design-baseline.png`
5. 用 `get_node_dsl` 获取根节点信息，记录节点 ID 为节点链接清单

## 产出

| 路径 | 产出物 |
|------|--------|
| HTML 原型（默认） | `交互原型.html`、`design-baseline.png` |
| 转 Pixso（用户要求） | Pixso 设计稿（含节点链接清单）、`design-baseline.png` |

## 失败模式与 fallback

| 触发条件 | 一线修复 | 仍失败兜底 |
|---|---|---|
| HTML 生成不完整（缺状态/缺交互） | 对照 visual-baseline.md 状态映射表补齐该页面类型适用的状态，缺啥补啥 | 3 次补不全 → 展示已有原型给用户，问"降级交付 / 继续" |
| 截图工具不可用（无 Chrome MCP / dev-server） | 换 `npx playwright screenshot` 命令行截图 | 仍失败 → 跳过截图，只交付 HTML，标注 `no-screenshot` |
| 转 Pixso MCP 断开 | 重连 MCP，重试 1 次 | 仍断 → HTML 原型为最终交付，标注 `no-pixso`，不阻塞流程 |
| `code_to_design` 转换失败（HTML 结构不兼容） | 精简 HTML 到纯 div+text 再转 | 2 次失败 → 手动在 Pixso 里建节点，用 HTML 原型作视觉参照 |
| visual-baseline.md 缺某组件 token（如分页/弹窗） | 用 visual-baseline 已有的色板/字号自行推导，保持 2px 圆角/32px 高体系 | 推导不出 → 参照 HUI 组件库实际渲染，标注 `token-gap:<组件名>` |
| 无 OpenSpec specs 的自由 prompt | 问用户要字段清单和数据模型 | 用户给不了 → 用合理 mock 数据，标注 `mock-guessed` |

## 反例与黑名单（不要做什么）

| # | 不要做 | 为什么 | 替代 |
|---|---|---|---|
| 1 | 引入 hui 库或外部组件库 | 原型要自包含、零依赖 | 用 div+class 模拟 HUI 组件外观 |
| 2 | 只做正常态，省略其他状态 | 状态覆盖不全，编码时返工 | 按 visual-baseline.md 状态映射表覆盖该页面类型适用的状态 |
| 3 | 截图方式不指定就交付 | 截图是 design-verifier 的对比基准，缺截图 Phase 7 失败 | Step 2 明确用 Chrome MCP 或 playwright 截图 |
| 4 | 转 Pixso 失败就卡住流程 | 编排器等不起，Phase 3 不该阻塞 | fallback 到 HTML 原型交付，标注 `no-pixso` |
| 5 | token 缺口时凭空编色值 | 破坏视觉一致性 | 用 visual-baseline 已有 token 推导，标注 `token-gap` |
| 6 | 做 Pixso 写操作（非 Step 3） | 违反只读原则，Pixso 设计稿被污染 | Step 3 的写操作仅在用户明确要求转 Pixso 时执行 |
| 7 | 挂现有平台却套 token 自画头尾 | 抽象 token ≠ 真实页面，头尾对不上必返工（HiDO-F-06 返工两次） | Step 0 先判承接关系，挂现有平台先浏览器 MCP 实测真实头尾做底座 |
| 8 | 菜单/导航层级从 URL 路由段推 | 路由段 ≠ 菜单显示名，层级必错 | 只信 DOM 实测（querySelectorAll('.menuBoxTitle') 等） |
