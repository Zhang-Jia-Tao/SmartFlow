# 通知反馈组件

## ElMessage 消息提示

文档：`http://hui-2022.dev.hikhub.net/zh/notice/message.html`

### 基本用法

```js
// 全局方法调用
this.$message.success('操作成功')
this.$message.error('操作失败')
this.$message.warning('警告信息')
this.$message.info('提示信息')

// 可关闭的消息
this.$message({
  message: '这是一条消息',
  type: 'success',
  showClose: true,
  duration: 5000
})
```

### Options

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| message | 消息文字 | string / VNode | — | — |
| type | 主题 | string | success / warning / info / error | info |
| iconClass | 自定义图标的类名，会覆盖 type | string | — | — |
| dangerouslyUseHTMLString | 是否将 message 属性作为 HTML 片段处理 | boolean | — | false |
| customClass | 自定义类名 | string | — | — |
| duration | 显示时间（毫秒），设为 0 则不会自动关闭 | number | — | 3000 |
| showClose | 是否显示关闭按钮 | boolean | — | false |
| onClose | 关闭时的回调函数 | function | — | — |

### 方法

| 方法名 | 说明 |
|--------|------|
| close | 关闭当前的 Message |

---

## ElMessageBox 弹框

文档：`http://hui-2022.dev.hikhub.net/zh/notice/messageBox.html`

### 基本用法

```js
// 确认框
this.$confirm('此操作将永久删除该文件, 是否继续?', '提示', {
  confirmButtonText: '确定',
  cancelButtonText: '取消',
  type: 'warning'
}).then(() => {
  this.$message.success('删除成功!')
}).catch(() => {
  this.$message.info('已取消删除')
})

// 提示框
this.$alert('这是一段内容', '标题', {
  confirmButtonText: '确定'
})

// 输入框
this.$prompt('请输入邮箱', '提示', {
  confirmButtonText: '确定',
  cancelButtonText: '取消',
  inputPattern: /[\w!#$%&'*+/=?^_`{|}~-]+(?:\.[\w!#$%&'*+/=?^_`{|}~-]+)*@(?:[\w](?:[\w-]*[\w])?\.)+[\w](?:[\w-]*[\w])?/,
  inputErrorMessage: '邮箱格式不正确'
})
```

### Options

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| title | MessageBox 标题 | string | — | — |
| type | 消息类型，用于显示图标 | string | success / info / warning / question / error | — |
| size | 尺寸 | string | small / middle / large | small |
| customClass | 自定义类名 | string | — | — |
| callback | 不使用 Promise 时，关闭后的回调 | function(action, instance) | — | — |
| beforeClose | 关闭前的回调，会暂停实例的关闭 | function(action, instance, done) | — | — |
| lockScroll | 是否在 MessageBox 出现时将 body 滚动锁定 | boolean | — | true |
| showCancelButton | 是否显示取消按钮 | boolean | — | false（confirm 和 prompt 方式默认为 true） |
| showConfirmButton | 是否显示确定按钮 | boolean | — | true |
| cancelButtonText | 取消按钮的文本内容 | string | — | 取消 |
| confirmButtonText | 确定按钮的文本内容 | string | — | 确定 |
| buttons | 自定义按钮的内容 | Array | `[{name, type, action}]` | — |
| closeOnClickModal | 是否可通过点击遮罩关闭 | boolean | — | false |
| closeOnPressEscape | 是否可通过按下 ESC 键关闭 | boolean | — | false |
| dangerouslyUseHTMLString | 是否将 message 属性作为 HTML 片段处理 | boolean | — | false |
| showInput | 是否显示输入框 | boolean | — | false（prompt 方式默认为 true） |
| inputPlaceholder | 输入框的占位符 | string | — | — |
| inputType | 输入框的类型 | string | — | text |
| inputValue | 输入框的初始文本 | string | — | — |
| inputPattern | 输入框的校验表达式 | regexp | — | — |
| inputValidator | 输入框的校验函数 | function | — | — |
| inputErrorMessage | 校验未通过时的提示文本 | string | — | 输入的数据不合法! |

---

## ElAlert 警告

文档：`http://hui-2022.dev.hikhub.net/zh/notice/alert.html`

### 基本用法

```vue
<el-alert
  title="成功提示的文案"
  type="success"
  :closable="false"
  show-icon
/>
```

### Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| title | 标题 | string | — | — |
| type | 主题 | string | success / warning / info / error | info |
| description | 辅助性文字，也可通过默认 slot 传入 | string | — | — |
| simple | 是否启用简单模式 | boolean | — | false |
| closable | 是否可关闭 | boolean | — | true |
| center | 是否居中显示文本 | boolean | — | false |
| close-text | 关闭按钮自定义文本 | string | — | — |
| close-icon | 自定义关闭按钮图标 | String | — | — |
| show-icon | 是否显示图标 | boolean | — | false |
| icon | 自定义图标 | String | — | — |

### Slot

| Name | 说明 |
|------|------|
| title | 标题的内容 |

### Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| close | 关闭 alert 时触发的事件 | — |

---

## ElNotification 通知

文档：`http://hui-2022.dev.hikhub.net/zh/notice/notification.html`

## ElLoading 加载

文档：`http://hui-2022.dev.hikhub.net/zh/notice/loading.html`

如需要使用这些组件，访问对应文档站页面获取完整 API。