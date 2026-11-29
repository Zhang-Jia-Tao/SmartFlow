# 导航组件

## ElTabs 标签页

文档：`http://hui-2022.dev.hikhub.net/zh/navigation/tabs.html`

### 基本用法

```vue
<el-tabs v-model="activeName" @tab-click="handleClick">
  <el-tab-pane label="用户管理" name="first">用户管理内容</el-tab-pane>
  <el-tab-pane label="配置管理" name="second">配置管理内容</el-tab-pane>
  <el-tab-pane label="角色管理" name="third">角色管理内容</el-tab-pane>
</el-tabs>
```

### Tabs Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| type | 风格类型 | string | card / border-card | — |
| size | 尺寸 | string | small / medium / large | medium |
| closable | 标签是否可关闭 | boolean | — | false |
| addable | 标签是否可增加 | boolean | — | false |
| editable | 标签是否同时可增加和关闭 | boolean | — | false |
| tab-position | 选项卡所在位置 | string | top / right / bottom / left | top |
| value | 绑定值，选中选项卡的 name | string | — | 第一个选项卡的 name |
| orientation | 选项卡横向还是纵向排列 | string | vertical-left / vertical-right | 空（水平方向） |
| before-tab-change | 切换 tab 前的钩子，返回 Boolean 或 Promise\<Boolean\> | Function(tab, tabName, event) | — | `() => true` |
| before-leave | 切换标签之前的钩子（非兼容） | Function(activeName, oldActiveName) | — | `() => true` |
| label-max-width | 头部标签最大宽度 | Number | — | 默认 192px |
| fix-width | tab 的固定宽度，设置后 label-max-width 失效 | Number | — | — |

### Tabs Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| tab-click | tab 被选中时触发 | 被选中的标签 tab 实例 |
| tab-remove | 点击 tab 移除按钮后触发 | 被删除的标签的 name |
| tab-add | 点击 tabs 的新增按钮后触发 | — |
| edit | 点击 tabs 的新增按钮或 tab 被关闭后触发 | (targetName, action) |

### Tab-pane Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| label | 选项卡标题 | string | — | — |
| label-icon | 选项卡以图标标记 | string | hui 字体图标 | — |
| disabled | 是否禁用 | boolean | — | false |
| name | 与选项卡 activeName 对应的标识符 | string | — | 该选项卡的顺序值 |
| closable | 标签是否可关闭 | boolean | — | false |
| label-max-width | 头部标签最大宽度，可覆盖 Tabs 控件的值 | Number | — | 默认 192px |

---

## ElNavMenu 导航菜单

文档：`http://hui-2022.dev.hikhub.net/zh/navigation/navMenu.html`

## ElBreadcrumb 面包屑

文档：`http://hui-2022.dev.hikhub.net/zh/navigation/breadcrumb.html`

## ElSteps 步骤条

文档：`http://hui-2022.dev.hikhub.net/zh/navigation/steps.html`

---

## ElDropdown 下拉菜单

文档：`http://hui-2022.dev.hikhub.net/zh/navigation/dropDown.html`

### 基本用法

```vue
<el-dropdown @command="handleCommand">
  <span class="el-dropdown-link">下拉菜单</span>
  <el-dropdown-menu slot="dropdown">
    <el-dropdown-item command="a">选项一</el-dropdown-item>
    <el-dropdown-item command="b">选项二</el-dropdown-item>
    <el-dropdown-item command="c" disabled>禁用项</el-dropdown-item>
    <el-dropdown-item command="d" divided>分割线后</el-dropdown-item>
  </el-dropdown-menu>
</el-dropdown>
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| type | 菜单按钮类型（仅 split-button 为 true 时有效） | string | — | — |
| size | 菜单按钮尺寸（仅 split-button 为 true 时有效） | string | — | — |
| icon | 菜单按钮图标（仅 split-button 为 true 时有效） | string | — | — |
| split-button | 下拉触发元素呈现为按钮组 | boolean | — | false |
| menu-align | 菜单水平对齐方向 | string | start / end | end |
| placement | 菜单弹出位置 | string | top / top-start / top-end / bottom / bottom-start / bottom-end | bottom-end |
| trigger | 触发下拉的行为 | string | hover / click | hover |
| hide-on-click | 点击菜单项后是否隐藏菜单 | boolean | — | true |
| hide-on-click-outside | 点击外部区域后是否隐藏（需 trigger="click"） | boolean | — | true |
| show-timeout | 展开延时（仅 hover） | number | — | 250 |
| hide-timeout | 收起延时（仅 hover） | number | — | 150 |
| isItemKeyEnterShow | item 回车是否隐藏 | boolean | — | false |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| click | split-button 为 true 时点击左侧按钮 | — |
| command | 点击菜单项触发 | dropdown-item 的指令 |
| visible-change | 下拉框出现/隐藏时触发 | 出现 true / 隐藏 false |

### Slots

| 名称 | 说明 |
|------|------|
| — | 下拉触发元素 |
| dropdown | 下拉菜单内容 |

### Methods

| 方法名 | 说明 | 参数 |
|--------|------|------|
| show | 显示下拉菜单 | — |
| hide | 隐藏下拉菜单 | — |

### Dropdown-Item Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| command | 指令 | string / number / object | — | — |
| disabled | 禁用 | boolean | — | false |
| divided | 显示分割线 | boolean | — | false |

---

## ElAnchor 锚点

文档：`http://hui-2022.dev.hikhub.net/zh/navigation/anchor.html`

### 基本用法

```vue
<el-anchor :affix="true">
  <el-anchor-link href="#sectionA" title="章节A" />
  <el-anchor-link href="#sectionB" title="章节B">
    <el-anchor-link href="#sectionB-1" title="章节B-子节点1" />
    <el-anchor-link href="#sectionB-2" title="章节B-子节点2" />
  </el-anchor-link>
  <el-anchor-link href="#sectionC" title="章节C" />
</el-anchor>
```

### Anchor Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| affix | 固定模式 | Boolean | — | true |
| height | 面板高度（超出时出现滚动条） | String / Number | — | — |
| container | 外层滚动容器（选择器） | String | — | window |
| offset-top | 距窗口顶部达到指定偏移量后触发 | Number | — | 0 |
| offset-bottom | 距窗口底部达到指定偏移量后触发 | Number | — | — |
| bounds | 锚点区域边界（px） | Number | — | 5 |
| scroll-offset | 点击滚动的额外距离 | Number | — | 0 |
| show-ink | 是否显示小圆点 | Boolean | — | false |
| folded | 静止时是否折叠 | Boolean | — | false |
| folded-scroll-time | 滚动停止后面板收起的延后时间（仅 folded 为 true） | Number | — | 1000 |

### Anchor Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| on-select | 点击锚点时触发 | 点击的连接 |
| on-change | 链接改变时触发 | 新链接、旧链接 |

### Anchor-Link Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| href | 锚点链接 | String | — | — |
| title | 文字内容 | String | — | — |
| isCurrent | 是否为默认项 | Boolean | — | false |
| scroll-offset | 点击滚动的额外距离 | Number | — | 0 |