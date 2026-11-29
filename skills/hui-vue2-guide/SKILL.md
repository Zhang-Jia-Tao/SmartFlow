---
name: hui-vue2-guide
description: HUI-Vue（Vue 2）组件库使用指南。当用户需要在 HUI-Vue 项目中使用组件、创建表单、查询组件 API（props、events、slots、methods）时使用此 Skill。
---

# HUI-Vue 组件库使用指南

## 概述

HUI-Vue 是海康威视基于 Vue 2.x 和 HUI 设计规范的 UI 组件库。组件名以 `El` 为前缀（如 `ElForm`、`ElInput`），库名 `hui`。

- **文档站**：`http://hui-2022.dev.hikhub.net/zh/`
- **源码仓库**：`https://iris.hikvision.com.cn/hui-vue/hui-vue`（`2.40x` 分支，v2.44.8）
- **安装**：`npm i hui`（公司源 `http://af.hikvision.com.cn/artifactory/api/npm/npm-down/`）
- **全局引入**：`import HUI from 'hui'; import 'hui/lib/hui.css'; Vue.use(HUI);`

## 核心原则

**只使用文档站中确认存在的 API，不编造。** 所有 props、events、slots、methods 均来自文档站 `http://hui-2022.dev.hikhub.net/zh/` 的组件页面。

## 触发词

HUI、hui-vue、el-form、el-input、el-select、el-table、el-dialog、el-button、
el-message、el-messageBox、el-tabs、el-pagination、el-checkbox、el-radio、el-autocomplete、
el-slider、el-time-picker、el-date-picker、el-transfer、el-color-picker、el-progress、
el-badge、el-dropdown、el-anchor、el-carousel、el-scrollbar、el-affix、h-color-picker、
h-ip-input、h-pagedTable、el-config-provider 等。

## 组件索引

| 分类 | 组件 | 文档路径 | Reference |
|------|------|----------|-----------|
| 快速开始 | 安装、引入 | `/zh/guide/getting-started.html` | [getting-started.md](references/getting-started.md) |
| 基础 | Button 按钮 | `/zh/basic/button.html` | [basic.md](references/basic.md) |
| 基础 | Icon 图标 | `/zh/basic/icon.html` | [basic.md](references/basic.md) |
| 基础 | Layout 布局 | `/zh/basic/layout.html` | [basic.md](references/basic.md) |
| 基础 | Color 色彩 | `/zh/basic/color.html` | [basic.md](references/basic.md) |
| 基础 | Typography 排版 | `/zh/basic/typography.html` | [basic.md](references/basic.md) |
| 基础 | SVG 图标 | `/zh/basic/svg-icon.html` | [basic.md](references/basic.md) |
| 基础 | ConfigProvider 全局配置 | `/zh/basic/configProvider.html` | [basic.md](references/basic.md) |
| 表单 | Form 表单 | `/zh/form/form.html` | [form.md](references/form.md) |
| 表单 | Input 输入框 | `/zh/form/input.html` | [form-inputs.md](references/form-inputs.md) |
| 表单 | InputNumber 微调控件 | `/zh/form/inputNumber.html` | [form-inputs.md](references/form-inputs.md) |
| 表单 | Select 选择器 | `/zh/form/select.html` | [form-inputs.md](references/form-inputs.md) |
| 表单 | Autocomplete 搜索框 | `/zh/form/autocomplete.html` | [form-inputs.md](references/form-inputs.md) |
| 表单 | Cascader 级联选择器 | `/zh/form/cascader.html` | [form-inputs.md](references/form-inputs.md) |
| 表单 | Checkbox 多选框 | `/zh/form/checkbox.html` | [form-inputs.md](references/form-inputs.md) |
| 表单 | Radio 单选框 | `/zh/form/radio.html` | [form-inputs.md](references/form-inputs.md) |
| 表单 | Switch 开关 | `/zh/form/switch.html` | [form-inputs.md](references/form-inputs.md) |
| 表单 | Slider 滑块 | `/zh/form/slider.html` | [form-inputs.md](references/form-inputs.md) |
| 表单 | DatePicker 日期选择器 | `/zh/form/datePicker.html` | [form-inputs.md](references/form-inputs.md) |
| 表单 | TimePicker 时间选择器 | `/zh/form/timePicker.html` | [form-inputs.md](references/form-inputs.md) |
| 表单 | DateTimePicker 日期时间选择器 | `/zh/form/dateTimePicker.html` | [form-inputs.md](references/form-inputs.md) |
| 表单 | Upload 上传 | `/zh/form/upload.html` | [form-inputs.md](references/form-inputs.md) |
| 表单 | Transfer 穿梭框 | `/zh/form/transfer.html` | [form-inputs.md](references/form-inputs.md) |
| 表单 | ColorPicker 颜色选择器 | `/zh/form/colorPicker.html` | [form-inputs.md](references/form-inputs.md) |
| 表单 | IpInput IP输入框 | `/zh/form/ipInput.html` | [form-inputs.md](references/form-inputs.md) |
| 数据 | Table 表格 | `/zh/data/table.html` | [data.md](references/data.md) |
| 数据 | Pagination 分页 | `/zh/data/pagination.html` | [data.md](references/data.md) |
| 数据 | Tag 标签 | `/zh/data/tag.html` | [data.md](references/data.md) |
| 数据 | Tree 树形控件 | `/zh/data/tree.html` | [data.md](references/data.md) |
| 数据 | PagedTable 分页表格 | `/zh/data/h-pagedTable.html` | [data.md](references/data.md) |
| 数据 | Progress 进度条 | `/zh/data/progress.html` | [data.md](references/data.md) |
| 数据 | Badge 标记 | `/zh/data/badge.html` | [data.md](references/data.md) |
| 通知 | Alert 警告 | `/zh/notice/alert.html` | [notice.md](references/notice.md) |
| 通知 | Message 消息提示 | `/zh/notice/message.html` | [notice.md](references/notice.md) |
| 通知 | MessageBox 弹框 | `/zh/notice/messageBox.html` | [notice.md](references/notice.md) |
| 通知 | Notification 通知 | `/zh/notice/notification.html` | [notice.md](references/notice.md) |
| 通知 | Loading 加载 | `/zh/notice/loading.html` | [notice.md](references/notice.md) |
| 导航 | Tabs 标签页 | `/zh/navigation/tabs.html` | [navigation.md](references/navigation.md) |
| 导航 | NavMenu 导航菜单 | `/zh/navigation/navMenu.html` | [navigation.md](references/navigation.md) |
| 导航 | Breadcrumb 面包屑 | `/zh/navigation/breadcrumb.html` | [navigation.md](references/navigation.md) |
| 导航 | Steps 步骤条 | `/zh/navigation/steps.html` | [navigation.md](references/navigation.md) |
| 导航 | Dropdown 下拉菜单 | `/zh/navigation/dropDown.html` | [navigation.md](references/navigation.md) |
| 导航 | Anchor 锚点 | `/zh/navigation/anchor.html` | [navigation.md](references/navigation.md) |
| 其他 | Dialog 对话框 | `/zh/others/dialog.html` | [others.md](references/others.md) |
| 其他 | Tooltip 文字提示 | `/zh/others/tooltip.html` | [others.md](references/others.md) |
| 其他 | Popover 弹出框 | `/zh/others/popover.html` | [others.md](references/others.md) |
| 其他 | Card 卡片 | `/zh/others/card.html` | [others.md](references/others.md) |
| 其他 | Collapse 折叠面板 | `/zh/others/collapse.html` | [others.md](references/others.md) |
| 其他 | Scrollbar 滚动条 | `/zh/others/scrollbar.html` | [others.md](references/others.md) |
| 其他 | Carousel 走马灯 | `/zh/others/carousel.html` | [others.md](references/others.md) |
| 其他 | Affix 图钉 | `/zh/others/affix.html` | [others.md](references/others.md) |
| 通用 | 常用模式与最佳实践 | — | [patterns.md](references/patterns.md) |

## 使用流程

1. 识别用户需要的组件
2. 加载对应的 reference 文件（`Read <skill-base>/references/<file>.md`）
3. 按 reference 中的 API 信息编写代码
4. 不确定某个 API 是否存在时，不要编造——去文档站查看对应页面确认

## 常用场景指引

- **创建表单** → [form.md](references/form.md)（ElForm + ElFormItem 组合、校验、常用控件组合）
- **表格 + 分页** → [data.md](references/data.md) + [patterns.md](references/patterns.md)
- **对话框 + 表单** → [others.md](references/others.md) + [patterns.md](references/patterns.md)
- **确认框 / 消息提示** → [notice.md](references/notice.md)
- **通用模式与最佳实践** → [patterns.md](references/patterns.md)