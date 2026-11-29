# 表单输入组件

## ElInput 输入框

文档：`http://hui-2022.dev.hikhub.net/zh/form/input.html`

### 基本用法

```vue
<el-input v-model="value" placeholder="请输入内容" />
<el-input type="textarea" v-model="textarea" :rows="3" placeholder="请输入内容" />
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| type | 类型 | string | text / textarea | text |
| value | 绑定值 | string, number | — | — |
| placeholder | 输入框占位文本 | string | — | — |
| disabled | 禁用 | boolean | — | false |
| size | 输入框尺寸（只在 type!="textarea" 时有效） | string | large, small, mini | — |
| kind | 可选悬浮和面性样式 | string | surface, suspension | — |
| prefix-icon | 输入框头部图标 | string | — | — |
| suffix-icon | 输入框尾部图标 | string | — | — |
| rows | 输入框行数（只对 type="textarea" 有效） | number | — | 2 |
| autosize | 自适应内容高度（只对 type="textarea" 有效），可传入对象如 `{ minRows: 2, maxRows: 6, maxWidth: 480 }` | boolean/object | — | false |
| readonly | 是否只读 | boolean | — | false |
| clearable | 是否增加删除图标 | boolean | — | false |
| resize | 控制是否能被用户缩放（textarea） | string | none, both, horizontal, vertical | — |
| autofocus | 自动获取焦点 | boolean | — | false |
| tips | 输入框文字提示信息 | string | — | — |
| tips-max-width | 提示信息最大宽度 | string, number | — | — |
| tips-placement | 提示信息出现位置 | string | top / top-start / top-end / bottom / bottom-start / bottom-end 等 | top |
| tips-offset | 提示信息偏移量 | string | — | — |
| tips-class | 提示信息 class 类 | string | — | — |
| count | 计数（倒计），只在 type==="textarea" 时有效 | number | > 0 | — |
| debounce | 输入值的防抖，默认 0 秒 | number | — | 0 |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| click | 点击 Input 内的图标时触发 | `(event: Event)` |
| delete | 点击 clearable 图标时触发 | `(event: Event)` |
| clear | 点击 clearable 图标时触发 | `(event: Event)` |
| blur | 在 Input 失去焦点时触发 | `(event: Event)` |
| focus | 在 Input 获得焦点时触发 | `(event: Event)` |
| change | 在 Input 值改变时触发 | `(value: string \| number)` |

### Slots

| 名称 | 说明 |
|------|------|
| prefix | 输入框头部内容，只对 type="text" 有效 |
| suffix | 输入框尾部内容，只对 type="text" 有效 |
| prepend | 输入框前置内容，只对 type="text" 有效 |
| append | 输入框后置内容，只对 type="text" 有效 |

---

## ElSelect 选择器

文档：`http://hui-2022.dev.hikhub.net/zh/form/select.html`

### 基本用法

```vue
<el-select v-model="value" placeholder="请选择">
  <el-option v-for="item in options" :key="item.value" :label="item.label" :value="item.value" />
</el-select>
```

### Select Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| multiple | 是否多选 | boolean | — | false |
| disabled | 是否禁用 | boolean | — | false |
| readonly | 是否只读 | boolean | — | false |
| value-key | 作为 value 唯一标识的键名，绑定值为对象类型时必填 | string | — | value |
| size | 输入框尺寸 | string | large / small / mini | — |
| clear | 单选时是否可以清空选项 | boolean | — | false |
| clearable | 多选时是否可以清空选项 | boolean | — | false |
| collapse-tags | 多选时是否将选中值按文字的形式展示 | boolean | — | false |
| multiple-limit | 多选时用户最多可以选择的项目数，为 0 则不限制 | number | — | 0 |
| max-width | 下拉框的最大宽度 | number | — | 默认为输入框宽度 |
| kind | 可选悬浮和面性样式 | string | surface, suspension | — |
| placeholder | 占位符 | string | — | 请选择 |
| filterable | 是否可搜索 | boolean | — | false |
| allow-create | 是否允许用户创建新条目（需配合 filterable 使用） | boolean | — | false |
| filter-method | 自定义过滤方法 | function | — | — |
| remote | 是否为远程搜索 | boolean | — | false |
| remote-method | 远程搜索方法 | function | — | `(val, isClickTrigger)` |
| loading | 是否正在从远程获取数据 | boolean | — | false |
| loading-text | 远程加载时显示的文字 | string | — | 加载中 |
| no-match-text | 搜索条件无匹配时显示的文字 | string | — | 暂无数据 |
| no-data-text | 选项为空时显示的文字 | string | — | 暂无结果 |
| popper-class | 下拉框的类名 | string | — | — |
| default-first-option | 在输入框按下回车选择第一个匹配项（需配合 filterable 或 remote） | boolean | — | false |
| popper-append-to-body | 是否将弹出框插入至 body 元素 | boolean | — | true |
| placement | vue-popper 默认起始位置 | String | bottom-start | — |

### Select Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| change | 选中值发生变化时触发 | 目前的选中值 |
| focus | 聚焦时触发（仅在 filterable 为 true 时生效） | 事件对象 |
| blur | 失焦时触发 | 事件对象 |
| visible-change | 下拉框出现/隐藏时触发 | 出现则为 true，隐藏则为 false |
| remove-tag | 多选模式下移除 tag 时触发 | 移除的 tag 值 |
| clear | 可清空的单选模式下用户点击清空按钮时触发 | — |
| on-scrolling-x | 下拉框横向滚动时触发 | `{scrollLeft, percentX}` |
| on-scrolling-y | 下拉框内容过多纵向滚动时触发 | `{scrollTop, percentY}` |
| on-scrolling | 下拉框内部滚动条滚动时触发 | `{scrollLeft, scrollTop, percentX, percentY}` |

### Select Slots

| 名称 | 说明 |
|------|------|
| prefix | Select 组件头部内容 |

### Option Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| value | 选项的值（必填） | string/number/array/object | — | — |
| label | 选项的标签，若不设置则默认与 value 相同 | string/number | — | — |
| disabled | 是否禁用该选项 | boolean | — | false |

### Option Group Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| label | 分组的组名 | string | — | — |
| disabled | 是否将该分组下所有选项置为禁用 | boolean | — | false |

---

## ElCheckbox 多选框

文档：`http://hui-2022.dev.hikhub.net/zh/form/checkbox.html`

### 基本用法

```vue
<!-- 单个 -->
<el-checkbox v-model="checked">备选项</el-checkbox>

<!-- 多选组 -->
<el-checkbox-group v-model="checkList">
  <el-checkbox label="选项A" />
  <el-checkbox label="选项B" />
  <el-checkbox label="选项C" />
</el-checkbox-group>
```

### Checkbox Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| label | 选中状态的值（在 checkbox-group 或绑定对象类型为 array 时有效） | string | — | — |
| true-label | 选中时的值 | string, number | — | — |
| false-label | 没有选中时的值 | string, number | — | — |
| show-label | 是否显示 label 值 | boolean | — | true |
| disabled | 按钮禁用 | boolean | — | false |
| checked | 当前是否勾选 | boolean | — | false |
| indeterminate | 设置 indeterminate 状态，只负责样式控制 | boolean | — | false |

### Checkbox Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| change | 当绑定值变化时触发 | 更新后的值 |

### Checkbox-Group Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| size | Checkbox 按钮组尺寸 | string | large, small | — |
| min | 可被勾选的 checkbox 的最小数量 | number | — | 0 |
| max | 可被勾选的 checkbox 的最大数量 | number | — | — |
| type | 选中时的样式 | string | default / simple | default |
| vertical | 是否垂直排列 | boolean | — | false |

---

## ElRadio 单选框

文档：`http://hui-2022.dev.hikhub.net/zh/form/radio.html`

### 基本用法

```vue
<el-radio-group v-model="radio">
  <el-radio label="选项A" />
  <el-radio label="选项B" />
</el-radio-group>
```

### Radio Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| label | Radio 的 value | string/number/boolean | — | — |
| disabled | 是否禁用 | boolean | — | false |
| size | Radio 的尺寸 | string | default / small / mini | — |
| max-width | radio 最大宽度 | Number | — | 默认 256px |

### Radio-group Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| size | Radio 按钮组尺寸 | string | large, small | — |
| type | 选中时的样式 | string | default / simple | default |

### Radio-group Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| change | 绑定值变化时触发 | 选中的 Radio label 值 |

---

## ElSwitch 开关

文档：`http://hui-2022.dev.hikhub.net/zh/form/switch.html`

### 基本用法

```vue
<el-switch v-model="value" active-text="按月付费" inactive-text="按年付费" />
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| value / v-model | 绑定值 | boolean / string / number | — | — |
| disabled | 是否禁用 | boolean | — | false |
| width | switch 的宽度（px） | number | — | 40 |
| active-text | switch 打开时的文字描述 | string | — | — |
| inactive-text | switch 关闭时的文字描述 | string | — | — |
| active-value | switch 打开时的值 | boolean / string / number | — | true |
| inactive-value | switch 关闭时的值 | boolean / string / number | — | false |
| active-color | switch 打开时的背景色 | string | — | #409EFF |
| inactive-color | switch 关闭时的背景色 | string | — | #C0CCDA |
| active-icon-class | switch 打开时的图标类名 | string | — | — |
| inactive-icon-class | switch 关闭时的图标类名 | string | — | — |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| change | switch 状态发生变化时的回调函数 | 新状态值 |

---

## ElDatePicker 日期选择器

文档：`http://hui-2022.dev.hikhub.net/zh/form/datePicker.html`

### 基本用法

```vue
<el-date-picker
  v-model="value"
  type="date"
  placeholder="请选择日期"
  format="yyyy/MM/dd"
  value-format="yyyy-MM-dd"
/>
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| value / v-model | 绑定值 | date / array | — | — |
| readonly | 完全只读 | boolean | — | false |
| disabled | 禁用 | boolean | — | false |
| editable | 文本框可输入 | boolean | — | true |
| clearable | 是否显示清除按钮 | boolean | — | true |
| size | 输入框尺寸 | string | large / small / mini | — |
| placeholder | 非范围选择时的占位内容 | string | — | — |
| start-placeholder | 范围选择时开始日期的占位内容 | string | — | — |
| end-placeholder | 范围选择时结束日期的占位内容 | string | — | — |
| type | 显示类型 | string | year / month / date / week / dates / daterange / monthrange | date |
| format | 显示在输入框中的格式 | string | 见日期格式 | yyyy/MM/dd |
| align | 对齐方式 | string | left / center / right | left |
| popper-class | DatePicker 下拉框的类名 | string | — | — |
| picker-options | 当前时间日期选择器特有的选项 | object | — | {} |
| range-separator | 选择范围时的分隔符 | string | — | '-' |
| default-value | 选择器打开时默认显示的时间 | Date | 可被 new Date() 解析 | — |
| default-time | 选中日期后的默认具体时刻 | string | 形如 12:00:00 | '00:00:00' |
| value-format | 绑定值的格式，不指定则绑定值为 Date 对象 | string | 见日期格式 | — |
| unlink-panels | 在范围选择器里取消两个日期面板之间的联动 | boolean | — | true |
| prefix-icon | 自定义头部图标的类名 | string | — | h-icon-date |
| clear-icon | 自定义清空图标的类名 | string | — | h-icon-close |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| change | 用户选定的值改变触发 | 绑定值 |
| blur | input 失去焦点时触发 | 组件绑定值 |
| focus | input 获得焦点时触发 | 组件绑定值 |

### Methods

| 方法名 | 说明 | 参数 |
|--------|------|------|
| focus | 使 input 获取焦点 | — |

---

## ElCascader 级联选择器

文档：`http://hui-2022.dev.hikhub.net/zh/form/cascader.html`

### 基本用法

```vue
<el-cascader
  v-model="selectedOptions"
  :options="options"
  @change="handleChange"
/>
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| value / v-model | 绑定值 | array | — | — |
| options | 可选项数据源 | array | — | — |
| props | 配置选项 | object | — | — |
| placeholder | 占位符 | string | — | 请选择 |
| disabled | 是否禁用 | boolean | — | false |
| clearable | 是否支持清空选项 | boolean | — | false |
| filterable | 是否可搜索选项 | boolean | — | false |
| filter-method | 自定义搜索方法 | function | — | — |
| separator | 选项分隔符 | string | — | / |
| show-all-levels | 输入框中是否显示选中值的完整路径 | boolean | — | true |
| collapse-tags | 多选模式下是否折叠 Tag | boolean | — | false |
| popper-class | 下拉框的类名 | string | — | — |
| popper-append-to-body | 是否将弹出框插入至 body 元素 | boolean | — | true |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| change | 绑定值变化时触发 | 当前值 |

---

## ElAutocomplete 搜索框

文档：`http://hui-2022.dev.hikhub.net/zh/form/autocomplete.html`

### 基本用法

```vue
<el-autocomplete
  v-model="state"
  :fetch-suggestions="querySearch"
  placeholder="请输入内容"
  :trigger-on-focus="false"
  @select="handleSelect"
/>
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| placeholder | 输入框占位文本 | string | — | — |
| kind | 可选悬浮和面性样式 | string | surface / suspension | — |
| disabled | 禁用 | boolean | — | false |
| props | 配置选项，默认 {value:'value'} 用于指定对象的 key 值 | object | — | {value:'value'} |
| value | 输入绑定值 | string | — | — |
| custom-item | 自定义输入建议列表项的组件名 | string | — | — |
| fetch-suggestions | 返回输入建议的方法，通过调用 callback(data:[]) 返回 | Function(queryString, callback) | — | — |
| popper-class | 下拉列表的类名 | string | — | — |
| trigger-on-focus | 是否在 focus 时显示建议列表 | boolean | — | true |
| clear-icon-click | 点击删除图标的回调函数 | function | — | — |
| debounce | 输入去抖延迟（毫秒） | number | — | 100 |
| tips | 输入框文字提示信息 | string | — | — |
| tips-max-width | 提示信息最大宽度 | string / number | — | — |
| tips-placement | 提示信息出现位置 | string | top / top-start / top-end / bottom / bottom-start / bottom-end / left / right 等 | top |
| tips-offset | 提示信息偏移量 | string | — | — |
| tips-trigger | 提示信息触发方式 | click / focus / hover / manual | — | focus |
| tips-class | 提示信息 class 类 | string | — | — |
| maxlength | 最大输入长度 | number | — | — |
| minlength | 最小输入长度 | number | — | — |
| popper-append-to-body | 是否将弹出框插入至 body 元素 | boolean | — | true |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| select | 点击选中建议项时触发 | 选中建议项 |
| visible | 建议栏开启和关闭时触发 | 建议栏是否显示 |
| focus | Input 获得焦点时触发 | (event: Event) |
| blur | Input 失去焦点时触发 | (event: Event) |
| input | Input 值改变时触发 | 修改后的值 |

### Slots

| 名称 | 说明 |
|------|------|
| prefix | 输入框头部内容 |
| suffix | 输入框尾部内容 |
| prepend | 输入框前置内容 |
| append | 输入框后置内容 |

---

## HIpInput IP输入框

文档：`http://hui-2022.dev.hikhub.net/zh/form/ipInput.html`

### 基本用法

```vue
<el-form label-width="80px" content-width="162px">
  <el-form-item label="IP地址">
    <h-ip-input v-model="ip" @blur="onBlur" tips="分为4段，每段范围为0~255的整数，参考格式：127.0.0.1。" />
  </el-form-item>
</el-form>
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| value | 绑定值 | String | — | — |
| width | IP 输入框宽度 | String | — | '100%' |
| item-width | 每项宽度 | String | — | null |
| disabled | 禁用 | Boolean | — | false |
| tips | 文字提示信息 | String | — | — |
| tips-max-width | 提示信息最大宽度 | String / Number | — | — |
| tips-placement | 提示信息出现位置 | String | top / bottom / left / right 等 | top |
| tips-offset | 提示信息偏移量 | String | — | — |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| blur | 单个输入框失焦事件 | (event: Event, i: Number) |
| input | 值改变事件 | arr |

---

## ElSlider 滑块

文档：`http://hui-2022.dev.hikhub.net/zh/form/slider.html`

### 基本用法

```vue
<el-slider v-model="value" />
<el-slider v-model="value" :show-tooltip="false" />
<el-slider v-model="value" :format-tooltip="formatTooltip" />
<el-slider v-model="value" disabled />
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| min | 最小值 | number | — | 0 |
| max | 最大值 | number | — | 100 |
| disabled | 是否禁用 | boolean | — | false |
| step | 步长 | number | — | 1 |
| marks | 标记，标记优先级高于 step | array / object | — | [] |
| show-input | 是否显示输入框 | boolean | — | false |
| show-button | 是否显示控制按钮 | boolean | — | false |
| show-input-controls | 显示输入框时是否显示控制按钮 | boolean | — | true |
| show-stops | 是否显示间断点 | boolean | — | false |
| show-stops-number | 是否显示间断点下标 | boolean | — | false |
| show-tooltip | 是否显示 tooltip | boolean | — | true |
| format-tooltip | 格式化 tooltip message | Function(value) | — | — |
| range | 是否为范围选择 | boolean | — | false |
| vertical | 是否竖向模式 | boolean | — | false |
| height | Slider 高度，竖向模式时必填 | String | — | — |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| change | 值改变时触发（拖曳时只在松开鼠标后触发） | 改变后的值 |
| drag-start | 拖拽开始前触发 | event, 当前值 |
| drag-end | 拖拽完成后触发 | 改变后的值 |
| before-click | 点击 slider 之前触发 | event, 当前值 |
| slider-click | 点击 slider 后触发 | 改变后的值 |

---

## TimePicker 时间选择器

文档：`http://hui-2022.dev.hikhub.net/zh/form/timePicker.html`

包含 `el-time-select`（固定时间点）和 `el-time-picker`（任意时间点）。

### 基本用法

```vue
<!-- 固定时间点 -->
<el-time-select
  v-model="value"
  :picker-options="{ start: '08:30', step: '00:15', end: '18:30' }"
  placeholder="请选择时间"
/>

<!-- 任意时间点 -->
<el-time-picker
  v-model="value"
  placeholder="请选择时间"
  value-format="HH:mm:ss"
/>
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| value / v-model | 绑定值 | date / string | — | — |
| readonly | 完全只读 | boolean | — | false |
| disabled | 禁用 | boolean | — | false |
| editable | 文本框可输入 | boolean | — | true |
| clearable | 是否显示清除按钮 | boolean | — | true |
| size | 输入框尺寸 | string | medium / small / mini | — |
| placeholder | 占位内容 | string | — | — |
| start-placeholder | 范围选择时开始时间占位 | string | — | — |
| end-placeholder | 范围选择时结束时间占位 | string | — | — |
| is-range | 是否为时间范围选择（仅 el-time-picker） | boolean | — | false |
| arrow-control | 是否使用箭头选择（仅 el-time-picker） | boolean | — | false |
| align | 对齐方式 | string | left / center / right | left |
| popper-class | 下拉框类名 | string | — | — |
| picker-options | 特有选项 | object | — | {} |
| range-separator | 范围分隔符 | string | — | '-' |
| value-format | 绑定值格式（仅 TimePicker），不指定则绑定值为 Date | string | 见日期格式 | — |
| default-value | 打开时默认显示的时间 | Date / string | — | — |
| prefix-icon | 头部图标类名 | string | — | h-icon-clock |
| clear-icon | 清空图标类名 | string | — | h-icon-close |
| unlink | 选择时间是否与输入框联动 | boolean | — | true |
| unlink-range | range 模式是否取消关联开始与结束时间 | boolean | — | true |
| compare-times | 自定义开始与结束时间大小判断方法（仅 is-range） | function | — | — |

### picker-options（el-time-select）

| 参数 | 说明 | 类型 | 默认值 |
|------|------|------|--------|
| start | 开始时间 | string | 09:00 |
| end | 结束时间 | string | 18:00 |
| step | 间隔时间 | string | 00:30 |
| minTime | 最小时间 | string | 00:00 |
| maxTime | 最大时间 | string | — |
| range | 可选时间段 | array | — |

### picker-options（el-time-picker）

| 参数 | 说明 | 类型 | 默认值 |
|------|------|------|--------|
| selectableRange | 可选时间段 | string / array | — |
| format | 时间格式化 | string | 'HH:mm:ss' |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| change | 用户选定的值改变触发 | 绑定值 |
| input | 输入框值改变触发 | 绑定值 |
| blur | input 失去焦点时触发 | 绑定值 |
| focus | input 获得焦点时触发 | 绑定值 |

### Methods

| 方法名 | 说明 | 参数 |
|--------|------|------|
| focus | 使 input 获取焦点 | — |

---

## DateTimePicker 日期时间选择器

文档：`http://hui-2022.dev.hikhub.net/zh/form/dateTimePicker.html`

### 基本用法

```vue
<el-date-picker
  v-model="value"
  type="datetime"
  placeholder="请选择日期时间"
  default-time="12:00:00"
/>
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| value / v-model | 绑定值 | date / array | — | — |
| readonly | 完全只读 | boolean | — | false |
| disabled | 禁用 | boolean | — | false |
| editable | 文本框可输入 | boolean | — | true |
| clearable | 是否显示清除按钮 | boolean | — | true |
| size | 输入框尺寸 | string | large / small / mini | — |
| placeholder | 占位内容 | string | — | — |
| start-placeholder | 范围选择时开始时间占位 | string | — | — |
| end-placeholder | 范围选择时结束时间占位 | string | — | — |
| time-arrow-control | 是否使用箭头选择时间 | boolean | — | false |
| type | 显示类型 | string | year / month / date / week / datetime / datetimerange / daterange | date |
| format | 输入框中的格式 | string | 见日期格式 | yyyy/MM/dd HH:mm:ss |
| align | 面板对齐方式 | string | left / center / right | left |
| popper-class | 下拉框类名 | string | — | — |
| picker-options | 特有选项 | object | — | {} |
| range-separator | 范围分隔符 | string | — | '-' |
| default-value | 打开时默认显示的时间 | Date | — | — |
| default-time | 选中日期后的默认具体时刻 | string / string[] | — | '00:00:00' |
| value-format | 绑定值格式，不指定则绑定值为 Date | string | 见日期格式 | — |
| unlink | 选择时间是否与输入框联动 | boolean | — | true |
| unlink-panels | 范围选择器取消两个面板联动 | boolean | — | true |
| unlink-range | range 模式取消关联开始与结束时间 | boolean | — | true |
| calendar-type | 国际日历格式（th 泰历 / np 尼泊尔历） | string | th / np | "" |

### picker-options

| 参数 | 说明 | 类型 | 默认值 |
|------|------|------|--------|
| shortcuts | 快捷选项 | Object[] | — |
| disabledDate | 设置禁用状态，返回 Boolean | Function | — |
| selectableRange | 可选时间段 | string / array | — |
| firstDayOfWeek | 周起始日 | Number | 1 |
| onPick | 选中日期后的回调（仅 daterange / datetimerange） | Function({ maxDate, minDate }) | — |
| customValidation | 日期范围自定义校验，返回 Boolean | Function({ maxDate, minDate }) | — |
| customPrompt | 校验不通过时的提示语句 | String | — |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| change | 用户选定的值改变触发 | 绑定值 |
| input | 输入框值改变触发 | 绑定值 |
| blur | input 失去焦点时触发 | 绑定值 |
| focus | input 获得焦点时触发 | 绑定值 |

### Slots

| 名称 | 说明 |
|------|------|
| range-separator | 自定义分隔符 |

### Methods

| 方法名 | 说明 | 参数 |
|--------|------|------|
| focus | 使 input 获取焦点 | — |

---

## ElTransfer 穿梭框

文档：`http://hui-2022.dev.hikhub.net/zh/form/transfer.html`

### 基本用法

```vue
<el-transfer v-model="value" :data="data" />
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| data | 数据源 | array[{ key, label, disabled }] | — | [] |
| filterable | 是否可搜索 | boolean | — | false |
| filter-placeholder | 过滤框占位符 | string | — | 请输入搜索内容 |
| filter-method | 自定义过滤方法 | function | — | — |
| search-placeholder | 搜索框占位符（仅左面板） | string | — | 请输入搜索内容 |
| search-method | 自定义搜索方法（仅左面板） | function | — | — |
| titles | 自定义列表标题 | array | — | ['列表 1', '列表 2'] |
| button-texts | 自定义按钮文案 | array | — | [] |
| render-content | 自定义数据项渲染函数 | function(h, option) | — | — |
| footer-format | 列表底部勾选状态文案 | object / boolean | — | { noChecked: '共 ${total} 项', hasChecked: '已选 ${checked}/${total} 项' } |
| props | 数据源字段别名 | object{key, label, disabled} | — | — |
| left-default-checked | 左侧初始已勾选项 key 数组 | array | — | [] |
| right-default-checked | 右侧初始已勾选项 key 数组 | array | — | [] |
| before-add-to-right | 右移前操作，返回 Promise | function | — | () => Promise.resolve() |
| before-add-to-left | 左移前操作，返回 Promise | function | — | () => Promise.resolve() |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| change | 右侧列表元素变化时触发 | 当前值、方向（'left'/'right'）、移动的数据 key 数组 |
| on-left-scrolling | 左面板纵向滚动时触发 | {scrollTop, percentY} |
| on-right-scrolling | 右面板纵向滚动时触发 | {scrollTop, percentY} |

### Slots

| 名称 | 说明 |
|------|------|
| left-footer | 左侧列表底部内容 |
| right-footer | 右侧列表底部内容 |

### Methods

| 方法名 | 说明 | 参数 |
|--------|------|------|
| clearQuery | 清空某面板搜索关键词 | 'left' / 'right' |

---

## HColorPicker 颜色选择器

文档：`http://hui-2022.dev.hikhub.net/zh/form/colorPicker.html`

### 基本用法

```vue
<h-color-picker v-model="color" />
<h-color-picker v-model="color" :show-color-text="false" disabled />
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| show-alpha | 是否支持透明度选择 | boolean | — | false |
| is-simple | 是否为简单模式 | boolean | — | false |
| show-color-text | 输入框是否展示颜色值 | boolean | — | true |
| disabled | 是否禁用 | boolean | — | false |
| defaultColor | 输入框缺省颜色 | string（16进制） | — | — |
| placeholder | 输入框占位文本 | string | — | — |
| placement | 下拉配置参数 | — | — | — |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| change | 绑定值变化时触发 | 当前值 |