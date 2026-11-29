# 数据展示组件

## ElTable 表格

文档：`http://hui-2022.dev.hikhub.net/zh/data/table.html`

### 基本用法

```vue
<el-table :data="tableData" border stripe>
  <el-table-column prop="date" label="日期" width="180" />
  <el-table-column prop="name" label="品牌" />
  <el-table-column prop="address" label="地址" />
  <el-table-column label="操作" width="120">
    <template slot-scope="scope">
      <el-button type="text" @click="handleEdit(scope.row)">编辑</el-button>
    </template>
  </el-table-column>
</el-table>
```

### Table Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| data | 静态数据，适用于非异步请求，此时不可分页 | array | — | — |
| height | Table 的高度 | Number | — | — |
| max-height | Table 的最大高度 | string/number | — | — |
| stripe | 是否为斑马纹 table | boolean | — | false |
| border | 是否带有纵向边框 | boolean | — | false |
| fit | 列的宽度是否自撑开 | boolean | — | true |
| show-header | 是否显示表头 | boolean | — | true |
| highlight-current-row | 是否要高亮当前行 | boolean | — | false |
| current-row-key | 当前行的 key，只写属性 | String, Number | — | — |
| row-class-name | 行的 className 的回调方法 | Function({row, rowIndex}) / String | — | — |
| row-style | 行的 style 的回调方法 | Function({row, rowIndex}) / Object | — | — |
| cell-class-name | 单元格的 className 的回调方法 | Function({row, column, rowIndex, columnIndex}) / String | — | — |
| cell-style | 单元格的 style 的回调方法 | Function({row, column, rowIndex, columnIndex}) / Object | — | — |
| row-key | 行数据的 Key，使用 reserve-selection 功能时必填 | Function(row) / String | — | — |
| empty-text | 空数据时显示的文本内容 | String | — | 暂无数据 |
| default-sort | 默认的排序列的 prop 和顺序 | Object | `{ prop, order: 'ascending' \| 'descending' }` | — |
| default-sort-method | 默认排序方法 | Function(a, b) | — | — |
| show-summary | 是否在表尾显示合计行 | Boolean | — | false |
| sum-text | 合计行第一列的文本 | String | — | 合计 |
| summary-method | 自定义合计计算方法 | Function({ columns, data }) | — | — |
| span-method | 合并行或列的计算方法 | Function({ row, column, rowIndex, columnIndex }) | — | — |
| show-overflow-tooltip | 设置所有列内容过长被隐藏时显示 tooltip | Boolean | — | false |
| show-overflow-title | 设置所有列内容过长被隐藏时显示 title | Boolean | — | true |
| enable-virtual-scroll | 是否开启虚拟滚动（仅支持行高固定，不支持展开行和合并列） | Boolean | — | false |

### Table Events

| 事件名 | 说明 | 参数 |
|--------|------|------|
| select | 当用户手动勾选数据行的 Checkbox 时触发 | selection, row, selected |
| select-all | 当用户手动勾选全选 Checkbox 时触发 | selection, selected, changedList |
| selection-change | 当选择项发生变化时会触发该事件 | selection |
| cell-click | 当某个单元格被点击时会触发该事件 | row, column, cell, event |
| cell-dblclick | 当某个单元格被双击时会触发该事件 | row, column, cell, event |
| row-click | 当某一行被点击时会触发该事件 | row, event, column |
| row-dblclick | 当某一行被双击时会触发该事件 | row, event |
| header-click | 当某一列的表头被点击时会触发该事件 | column, event |
| sort-change | 当表格的排序条件发生变化时会触发该事件 | `{ column, prop, order }` |
| filter-change | 当表格的筛选条件发生变化时会触发该事件 | filters |
| current-change | 当表格的当前行发生变化时会触发该事件 | currentRow, oldCurrentRow |
| header-dragend | 当拖动表头改变了列的宽度时会触发该事件 | newWidth, oldWidth, column, event |
| on-scrolling-x | 表格横向滚动时触发 | `{ scrollLeft, percentX }` |
| on-scrolling-y | 表格纵向滚动时触发 | `{ scrollTop, percentY }` |

### Table Methods

| 方法名 | 说明 | 参数 |
|--------|------|------|
| clearSelection | 清空多选表格的选择 | — |
| toggleRowSelection | 切换某一行的选中状态 | row, selected, emit |
| setCurrentRow | 设定某一行为选中行 | row |
| getData | 获取表格当前数据 | index（可选） |
| setData | 修改表格某行或多行数据 | data, index |
| doLayout | 触发表格布局重排 | — |

### Table Slots

| name | 说明 |
|------|------|
| append | 插入至表格最后一行之后的内容 |
| loading | 自定义表格"加载中"时的提示 |
| empty | 自定义表格无数据时的提示 |

### Table-column Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| type | 对应列的类型 | string | selection / radio / index / expand | — |
| label | 显示的标题 | string | — | — |
| prop | 对应列内容的字段名 | string | — | — |
| width | 对应列的宽度 | string | — | — |
| min-width | 对应列的最小宽度 | number | — | — |
| fixed | 列是否固定在左侧或者右侧 | string, boolean | true, left, right | — |
| sortable | 对应列是否可以排序 | boolean, string | true, false, 'custom' | false |
| formatter | 用来格式化内容 | Function(row, column, cellValue) | — | — |
| show-overflow-tooltip | 当内容过长被隐藏时显示 tooltip | Boolean | — | false |
| show-overflow-title | 当内容过长被隐藏时显示 title | Boolean | — | false |
| align | 对齐方式 | String | left / center / right | left |
| header-align | 表头对齐方式 | String | left / center / right | — |
| selectable | 对 type=selection/radio 的列有效，决定此行是否可勾选 | Function(row, index) | — | — |
| filters | 数据过滤的选项 | Array[{ text, value }] | — | — |
| filter-multiple | 数据过滤的选项是否多选 | Boolean | — | true |
| filter-method | 数据过滤使用的方法 | Function(value, row, column) | — | — |
| filtered-value | 选中的数据过滤项 | Array | — | — |
| render-header | 列标题渲染 Function | Function(h, { column, \$index }) | — | — |

### Table-column Scoped Slot

| name | 说明 |
|------|------|
| — | 自定义列内容，参数 `{ row, column, $index }` |
| header | 自定义表头内容，参数 `{ column, $index }` |

---

## ElPagination 分页

文档：`http://hui-2022.dev.hikhub.net/zh/data/pagination.html`

### 基本用法

```vue
<el-pagination
  :current-page="currentPage"
  :page-size="pageSize"
  :total="total"
  layout="prev, pager, next, sizes, jumper, total"
  @current-change="handleCurrentChange"
  @size-change="handleSizeChange"
/>
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| small | 是否使用小型分页样式 | Boolean | — | false |
| page-size | 每页显示条目个数 | Number | — | 10 |
| total | 总条目数 | Number | — | — |
| page-count | 总页数 | Number | — | — |
| current-page | 当前页数，支持 .sync 修饰符 | Number | — | 1 |
| pager-count | 页码按钮数量，超过该值时会折叠 | Number | 5~21 的奇数 | 7 |
| layout | 组件布局，子组件名用逗号分隔 | String | sizes, prev, pager, miniPager, huiPager, next, jumper, ->, total, slot, first, last | `'prev, pager, next, jumper, ->, total'` |
| page-sizes | 每页显示个数选择器的选项设置 | Number[] | — | `[10, 20, 30, 40, 50, 100]` |
| disabled | 是否禁用 | boolean | — | false |
| beforeCurrentChange | 分页跳转前的钩子 | Function(val, oldVal) | — | `() => true` |
| beforeSizeChange | 每页显示条目个数变化前的钩子 | Function(val, oldVal) | — | `() => true` |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| size-change | pageSize 改变时会触发 | 每页条数, 改变前每页条数 |
| current-change | currentPage 改变时会触发 | 当前页, 改变前的页数 |

---

## ElTag 标签

文档：`http://hui-2022.dev.hikhub.net/zh/data/tag.html`

## ElTree 树形控件

文档：`http://hui-2022.dev.hikhub.net/zh/data/tree.html`

---

## h-pagedTable 分页表格

文档：`http://hui-2022.dev.hikhub.net/zh/data/h-pagedTable.html`

封装了分页 + 请求 + 表格的复合组件，只需提供 url 或 fetch 即可完成带分页的数据表格。

### 基本用法

```vue
<h-pagedTable
  :url="url"
  :data="data"
  :total="total"
  :pageCount="pageCount"
  :loading.sync="loading"
  @size-change="handleSizeChange"
  @current-change="handleCurrentChange"
>
  <el-table slot-scope="props" :data="props.data" force-scroll>
    <el-table-column prop="rank" label="排名" />
    <el-table-column prop="name" label="名称" />
    <el-table-column prop="index" label="指数" />
  </el-table>
</h-pagedTable>
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| url | 构建 url 的函数或字符串 | Function(pageSize, currentPage, reloadOpt) / String | — | '' |
| fetch | 自定义请求函数，返回 Promise | Function(url, pageSize, currentPage, reloadOpt) | — | (url) => defaultPromise({ url }) |
| loading | 是否正在请求，用 .sync 同步 | Boolean | — | false |
| beforeCurrentChange | 分页跳转发请求前的钩子，返回 Boolean 或 Promise<Boolean> | Function(val, oldVal) | — | () => true |
| beforeSizeChange | 每页条数变化发请求前的钩子，返回 Boolean 或 Promise<Boolean> | Function(val, oldVal) | — | () => true |
| data | 获取表格数据的函数，参数 json 来自 fetch 返回值 | Function(json) | — | — |
| total | 获取总条目数的函数 | Function(json) | — | () => 0 |
| pageCount | 获取总页数的函数 | Function(json) | — | () => 0 |
| layout | 同 ElPagination | String | — | 'total, sizes, prev, pager, next, jumper' |
| pageSize | 每页条数 | Number | — | 10 |
| pageSizes | 每页条数选项 | Array | — | [10, 20, 30, 40, 50, 100] |
| currentPage | 当前页 | Number | — | 1 |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| size-change | pageSize 改变时触发 | 每页条数 size |
| current-change | currentPage 改变时触发 | 当前页 currentPage |
| fetch-success | 请求成功后触发 | 响应数据 |
| fetch-error | 请求失败后触发 | 错误对象 |

### Slots

| 名称 | 说明 |
|------|------|
| — | 以作用域插槽插入 ElTable，data 必须为 slot-scope="props" 提供的 props.data，必须设置 force-scroll，不能设置 ElTable 分页相关属性 |

### Methods

| 方法名 | 说明 | 参数 |
|--------|------|------|
| reload | 重新加载表格，参数会传给 url 和 fetch | reloadOpt |

---

## ElProgress 进度条

文档：`http://hui-2022.dev.hikhub.net/zh/data/progress.html`

### 基本用法

```vue
<el-progress :percentage="50" />
<el-progress :percentage="100" status="success" />
<el-progress :percentage="50" status="exception" />
<el-progress :percentage="70" type="circle" />
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| percentage | 百分比 | number | 0-100 | 0 |
| type | 进度条类型 | string | line / circle | line |
| stroke-width | 进度条高度（环形圆环内宽度），px | number | — | 12 |
| stroke-linecap | 圆角或方角 | string | square / round | square |
| text-inside | 进度条描述置于内部（仅 type='line'） | Boolean | — | false |
| color | 进度条背景色（覆盖 status） | string | — | — |
| background | 背景色，可实现渐变 | string | — | — |
| vertical-align | 文字是否显示在下方（仅 type='line'） | boolean | — | false |
| status | 当前状态 | string | exception / success | — |
| status-text | 状态图标后的文字 | string | — | — |
| width | 环形进度条画布宽度（仅 type='circle'） | number | — | 160 |
| show-text | 是否显示文字 | boolean | — | true |
| small | 小型进度条（仅线形非内显） | boolean | — | false |
| dynamic | 动态进度条（仅 type='line'） | boolean | — | false |
| duration | 动态播放时间（秒） | number | — | 1.5 |

### Slots

| 名称 | 说明 |
|------|------|
| text | 进度条的文字部分 |

---

## ElBadge 标记

文档：`http://hui-2022.dev.hikhub.net/zh/data/badge.html`

### 基本用法

```vue
<el-badge :value="12">
  <el-button size="small">评论</el-button>
</el-badge>
<el-badge :value="3">
  <el-button size="small">回复</el-button>
</el-badge>
<el-badge is-dot>
  <el-button size="small">消息</el-button>
</el-badge>
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| value | 显示值 | string / number | — | — |
| max | 最大值，超过显示 '{max}+'（要求 value 为 Number） | number | — | — |
| showTip | 鼠标悬停显示具体数值（仅在 max 存在时有效） | boolean | — | false |
| is-dot | 小圆点 | boolean | — | false |
| hidden | 隐藏 badge | boolean | — | false |