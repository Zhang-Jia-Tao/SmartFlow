# 快速开始

## 安装

```sh
# 切换到公司仓库源
npm config set registry http://af.hikvision.com.cn/artifactory/api/npm/npm-down/
npm i hui
```

或使用 yarn：

```sh
yarn config set registry http://af.hikvision.com.cn/artifactory/api/npm/npm-down/
yarn add hui
```

## 完整引入（推荐）

在项目入口文件 `main.js` 中全局注册 HUI 及其样式：

```js
import Vue from 'vue'
import HUI from 'hui'
import 'hui/lib/hui.css'

Vue.use(HUI)
```

完成后即可在 `.vue` 文件中使用所有 HUI 组件。

## 按需引入（不推荐）

官方文档明确建议不要使用按需引入模式，因为组件之间可能存在相互依赖（样式也是）。如果必须按需引入：

```sh
npm install -D sass sass-loader
```

```js
import Vue from 'vue'
import { Button } from 'hui'
import 'hui/packages/theme/button.scss'

Vue.component(Button.name, Button)
// 或 Vue.use(Button)
```

## 组件名规则

所有 HUI 组件名以 `El` 为前缀：
- 在模板中使用：`<el-form>`、`<el-input>`、`<el-button>` 等
- 在 JS 中引用：`ElForm`、`ElInput`、`ElButton` 等

## 浏览器支持

HUI-Vue 2.x 支持主流浏览器及 IE10+。

## 国际化

HUI-Vue 支持国际化（i18n），详见文档：`http://hui-2022.dev.hikhub.net/zh/guide/i18n.html`