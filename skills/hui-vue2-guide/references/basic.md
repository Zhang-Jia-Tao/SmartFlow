# 基础组件

## ElButton 按钮

文档：`http://hui-2022.dev.hikhub.net/zh/basic/button.html`

### 基本用法

```vue
<el-button>默认按钮</el-button>
<el-button type="primary">主要按钮</el-button>
<el-button type="success">成功按钮</el-button>
<el-button type="warning">警告按钮</el-button>
<el-button type="danger">危险按钮</el-button>
<el-button type="info">信息按钮</el-button>
<el-button type="text">文字按钮</el-button>
<el-button :loading="true">加载中</el-button>
<el-button :disabled="true">禁用</el-button>
<el-button icon="h-icon-search" />
<el-button size="large">大按钮</el-button>
<el-button size="small">小按钮</el-button>
<el-button @click="handleClick">点击事件</el-button>
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| size | 尺寸 | string | large, small, mini | — |
| type | 类型 | string | primary, success, warning, danger, info, text, link, ghost | — |
| plain | 是否朴素按钮 | Boolean | — | false |
| radius | 是否圆角按钮 | Boolean | — | false |
| loading | 是否加载中状态 | Boolean | — | false |
| disabled | 是否禁用状态 | boolean | — | false |
| icon | 图标，已有的图标库中的图标名 | string | — | — |
| icon-border | 有边框写法的 icon | string | — | — |
| icon-suffix | 后缀图标 | string / object | — | — |
| min-width | button 最小宽度 | Number | — | 96px |
| max-width | button 最大宽度 | Number | — | 普通 192px, 图标 256px |
| autofocus | 是否默认聚焦 | boolean | — | false |
| native-type | 原生 type 属性 | string | button, submit, reset | button |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| click | 点击按钮时触发 | event |

### Slots

| 名称 | 说明 |
|------|------|
| — | 按钮内容 |
| icon | 自定义图标（SVG 组件） |
| iconSuffix | 后缀自定义图标 |

---

## ElIcon 图标

文档：`http://hui-2022.dev.hikhub.net/zh/basic/icon.html`

图标类名格式：`h-icon-{name}`，如 `h-icon-search`、`h-icon-close`、`h-icon-info`。

## ElLayout 布局

文档：`http://hui-2022.dev.hikhub.net/zh/basic/layout.html`

基于 24 栅格系统，用法类似 Element UI 的 el-row / el-col。

## ElColor 色彩

文档：`http://hui-2022.dev.hikhub.net/zh/basic/color.html`

HUI 使用一套特定调色板来规定颜色，为产品提供一致的视觉感受。

### 主色

| 名称 | 色值 |
|------|------|
| Red | `#E72528` |
| Green | `#42C707` |
| Blue | `#2080F7` |

### 功能性色彩

| 名称 | 色值 | 用途 |
|------|------|------|
| Urgent | `#FA3239` | 紧急/危险 |
| Warning | `#FF952C` | 警告 |
| Remind | `#FFCC00` | 提醒 |
| Success | `#02BF0F` | 成功 |
| Information | `#2196F3` | 信息 |

### 中性色

采用黑色透明度百分比的方式表现层次结构：

| 透明度 | 文本 | 输入框 | 滚动条 | 触控反馈 | 分割线 |
|--------|------|--------|--------|----------|--------|
| 90% | 标题 | 描边 Selected | — | — | — |
| 70% | 正常 | 描边 Hover | Pressed | — | — |
| 40% | 次要 | — | Hover | — | — |
| 30% | — | 描边 Normal | — | — | — |
| 20% | 禁用 | — | Normal | — | — |
| 12% | — | — | — | Pressed（图标/图文按钮、表格） | 深 |
| 8% | — | — | — | Pressed（下拉列表、树） | 浅（如表格） |
| 6% | — | — | — | Hover（图标/图文按钮、表格） | — |
| 4% | — | — | — | Pressed（下拉列表、树） | — |

---

## ElTypography 排版

文档：`http://hui-2022.dev.hikhub.net/zh/basic/typography.html`

### 字体

```css
font-family: 'Segoe UI', Microsoft YaHei, Arial, Helvetica, sans-serif;
```

### 字号

- 基础字号从 12 升级到 14（12 保留用作辅助信息）

### 行距

行高公式：字号 × 1.5 = 行高（逢单数减 1）。如 14 × 1.5 = 21 ≈ 20。

### 字重

BS 端产品推荐使用 400 与 500 的字重：

| 数值 | 名称 |
|------|------|
| 100 | thin |
| 200 | extra-light |
| 300 | light |
| 400 | normal / book |
| 500 | medium |
| 600 | demi-bold |
| 700 | bold |
| 800 | heavy |
| 900 | black |

---

## ElSvgIcon SVG 图标

文档：`http://hui-2022.dev.hikhub.net/zh/basic/svg-icon.html`

从 HUI v2.1 起，SVG 图标从 HUI 解耦，需额外依赖 `@hui/svg-icon`。

### 安装与引入

```bash
npm install @hui/svg-icon
```

```js
// main.js 全量引入
import icons from '@hui/svg-icon'
for (let icon of icons) {
  Vue.component(icon.name, icon)
}

// 按需引入
import { SvgAccessControl, SvgStateAlarm } from '@hui/svg-icon'
Vue.component(SvgAccessControl.name, SvgAccessControl)

// 样式
import '@hui/svg-icon/lib/svg-icon.css'
```

### h-svg-icon Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| svgs | 图标名或图标引用 | String / Array | — | — |
| size | 图标尺寸 | Number / String | — | 24 |
| offline | 是否为离线状态 | Boolean | — | false |
| active | 是否为激活状态（给树图标使用） | Boolean | — | false |
| colors | 图标的颜色 | String / Array | — | — |
| classes | 图标的样式类 | String / Array | — | — |

### 主形图标列表（节选）

`svg-access-control`、`svg-alarm`、`svg-camera`、`svg-device`、`svg-door-station`、`svg-elevator-control`、`svg-event`、`svg-face-and-id-comparison`、`svg-gis-map`、`svg-map`、`svg-monitoring-point`、`svg-organization`、`svg-parking-lot`、`svg-server`、`svg-site`、`svg-user`、`svg-user-defined`、`svg-zone` 等（完整列表见文档站）。

### 辅形图标列表

`svg-state-alarm`、`svg-state-cascade`、`svg-state-disable`、`svg-state-exception`、`svg-state-link`、`svg-state-offline`、`svg-state-play`、`svg-state-recording`、`svg-state-unknow` 等。

---

## ElConfigProvider 全局配置

文档：`http://hui-2022.dev.hikhub.net/zh/basic/configProvider.html`

> 支持版本 hui 2.42.0+。实验性功能，主要解决全局 z-index 问题。

### 基本用法

```vue
<el-config-provider :zIndex="1000">
  <el-dialog title="提示" :visible.sync="dialogVisible" :area="[480, 240]">
    <div>这个弹框的 z-index 从 1000 开始（HUI 默认从 2000 开始）</div>
  </el-dialog>
</el-config-provider>
```

也可通过外层组件 `provide` 传递配置：

```js
provide() {
  return { configProvider: this }
}
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| zIndex | 全局 z-index 起始值 | Number | — | — |