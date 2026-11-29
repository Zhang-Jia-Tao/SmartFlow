# 其他组件

## ElDialog 对话框

文档：`http://hui-2022.dev.hikhub.net/zh/others/dialog.html`

### 基本用法

```vue
<el-dialog title="提示" :visible.sync="dialogVisible" size="small" @close="handleClose">
  <span>这是一段信息</span>
  <span slot="footer" class="dialog-footer">
    <el-button @click="dialogVisible = false">取 消</el-button>
    <el-button type="primary" @click="dialogVisible = false">确 定</el-button>
  </span>
</el-dialog>
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| visible | 是否显示 Dialog，支持 .sync 修饰符 | boolean | — | false |
| title | Dialog 的标题，也可通过 slot 传入 | string | — | — |
| size | Dialog 的大小 | string | tiny / small / large / full | small |
| top | CSS 中的 top 值（不在 full 时有效），赋值为 middle 则垂直居中 | string | — | 15% |
| area | 指定宽度或宽高，使用后 size 自动失效 | Number / Array(Number, Number) | — | 480 |
| no-scrollbar | 可以指定不出现容器的滚动条 | boolean | — | true |
| modal | 是否需要遮罩层 | boolean | — | true |
| modal-append-to-body | 遮罩层是否插入至 body 元素上 | boolean | — | true |
| append-to-body | Dialog 自身是否插入至 body 元素上（嵌套 Dialog 必须指定为 true） | boolean | — | false |
| lock-scroll | 是否在 Dialog 出现时将 body 滚动锁定 | boolean | — | true |
| custom-class | 自定义类名 | string | — | — |
| close-on-click-modal | 是否可以通过点击 modal 关闭 Dialog | boolean | — | true |
| close-on-press-escape | 是否可以通过按下 ESC 关闭 Dialog | boolean | — | false |
| show-close | 是否显示关闭按钮 | boolean | — | true |
| before-close | 关闭前的回调，会暂停 Dialog 的关闭 | function(done) | — | — |
| draggable | 是否支持拖拽 | boolean | — | false |
| destroy-on-close | 关闭 Dialog 时销毁其中元素 | boolean | — | false |

### Slot

| name | 说明 |
|------|------|
| — | Dialog 的内容 |
| title | Dialog 标题区的内容 |
| footer | Dialog 按钮操作区的内容 |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| close | Dialog 关闭的回调 | — |
| open | Dialog 打开的回调 | — |
| closed | Dialog 完全关闭的回调 | — |
| opened | Dialog 完全打开的回调 | — |

---

## ElTooltip 文字提示

文档：`http://hui-2022.dev.hikhub.net/zh/others/tooltip.html`

## ElPopover 弹出框

文档：`http://hui-2022.dev.hikhub.net/zh/others/popover.html`

## ElCard 卡片

文档：`http://hui-2022.dev.hikhub.net/zh/others/card.html`

## ElCollapse 折叠面板

文档：`http://hui-2022.dev.hikhub.net/zh/others/collapse.html`

---

## ElScrollbar 滚动条

文档：`http://hui-2022.dev.hikhub.net/zh/others/scrollbar.html`

### 基本用法

```vue
<el-scrollbar>
  <ul>
    <li v-for="item in list" :key="item">{{ item }}</li>
  </ul>
</el-scrollbar>
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| tag | view 层的标签 | String | — | "div" |
| viewClass | view 的 class | String | — | "el-scrollbar__view" |
| viewStyle | view 的样式 | Object | — | — |
| wrapStyle | wrap 的样式 | Object | — | — |
| wrapClass | wrap 的 class | String | — | "el-scrollbar__wrap" |
| size | 滚动条宽度/高度（px，实际占位多出 8px） | Number | — | 4 |
| noresize | 是否不监听 container 尺寸变化 | Boolean | — | false |
| color | 滚动条颜色 | String | — | rgba(0,0,0,.1) |
| opacity | 滚动条透明度 | Number | — | 1 |
| pieceColor | 轨道颜色 | String | — | 透明（同容器背景色） |
| pieceOpacity | 轨道透明度 | Number | — | 1 |
| minLength | 滑块最小长度（px） | Number | — | 24 |
| overflow | 内容溢出行为 | String | auto / scroll / hidden / visible | auto |
| overflowX | 水平溢出行为 | String | auto / scroll / hidden / visible | auto |
| overflowY | 垂直溢出行为 | String | auto / scroll / hidden / visible | auto |
| extrusion | 滚动条是否占据内容区 | Boolean | — | false |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| on-scrolling-x | 横向滚动时触发 | {scrollLeft, percentX} |
| on-scrolling-y | 纵向滚动时触发 | {scrollTop, percentY} |
| on-scrolling | 滚动时触发 | {scrollLeft, scrollTop, percentX, percentY} |
| on-scrollbar-x | 横向滚动条出现/消失 | isShow |
| on-scrollbar-y | 纵向滚动条出现/消失 | isShow |

### Methods

| 方法名 | 说明 | 参数 |
|--------|------|------|
| setScroll | 设置滚动条坐标 | top, left, duration（默认 120） |

---

## ElCarousel 走马灯

文档：`http://hui-2022.dev.hikhub.net/zh/others/carousel.html`

### 基本用法

```vue
<el-carousel :interval="4000" type="card" height="200px">
  <el-carousel-item v-for="item in 4" :key="item">
    <h3>{{ item }}</h3>
  </el-carousel-item>
</el-carousel>
```

### Carousel Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| height | 走马灯高度 | string | — | — |
| initial-index | 初始激活幻灯片索引（从 0 开始） | number | — | 0 |
| trigger | 指示器触发方式 | string | click | — |
| autoplay | 是否自动切换 | boolean | — | true |
| interval | 自动切换间隔（毫秒） | number | — | 3000 |
| indicator-position | 指示器位置 | string | outside / none | — |
| arrow | 切换箭头显示时机 | string | always / hover / never | hover |
| type | 走马灯类型 | string | card | — |

### Carousel Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| change | 幻灯片切换时触发 | 当前激活索引、原索引 |

### Carousel Methods

| 方法名 | 说明 | 参数 |
|--------|------|------|
| setActiveItem | 手动切换幻灯片 | 索引或 el-carousel-item 的 name |
| prev | 切换至上一张 | — |
| next | 切换至下一张 | — |

### Carousel-Item Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| name | 幻灯片名字（用作 setActiveItem 参数） | string | — | — |
| label | 对应指示器的文本 | string | — | — |

---

## ElAffix 图钉

文档：`http://hui-2022.dev.hikhub.net/zh/others/affix.html`

### 基本用法

```vue
<el-affix :offset-top="60">
  <el-button>固定在距顶部 60px</el-button>
</el-affix>
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| container | 外层滚动容器（选择器） | String | — | window |
| offset-top | 距窗口顶部达到指定偏移量后触发 | Number | — | 0 |
| offset-bottom | 距窗口底部达到指定偏移量后触发 | Number | — | — |
| slot-width | 固定时占位元素宽度 | Number | — | 元素原宽度 |
| slot-height | 固定时占位元素高度 | Number | — | 元素原高度 |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| on-change | 固定状态改变时触发 | 当前固定状态 true / false |

### Methods

| 方法名 | 说明 | 参数 |
|--------|------|------|
| updateAffixStyle | 在固定状态下修改图钉样式 | 图钉样式（可设置 top、bottom、left、width） |