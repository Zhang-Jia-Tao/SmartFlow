# 通用模式与最佳实践

## v-model 绑定

HUI 表单组件支持 `v-model` 双向绑定：

```vue
<el-input v-model="formData.username" />
<el-select v-model="formData.role" />
<el-checkbox-group v-model="formData.tags" />
<el-radio-group v-model="formData.gender" />
<el-switch v-model="formData.enabled" />
```

## 表单校验完整流程

```js
// 1. 定义表单数据和校验规则
data() {
  return {
    formData: { username: '', role: '' },
    rules: {
      username: [
        { required: true, message: '请输入用户名', trigger: 'blur' }
      ],
      role: [
        { required: true, message: '请选择角色', trigger: 'change' }
      ]
    }
  }
},

// 2. 提交时校验
methods: {
  submit() {
    this.$refs.formRef.validate((valid) => {
      if (valid) {
        // 提交
      }
    })
  }
}
```

## 表格 + 分页组合

```vue
<template>
  <div>
    <el-table :data="tableData" border>
      <el-table-column prop="name" label="名称" />
      <el-table-column label="操作">
        <template slot-scope="scope">
          <el-button type="text" @click="handleEdit(scope.row)">编辑</el-button>
        </template>
      </el-table-column>
    </el-table>
    <el-pagination
      :current-page="page"
      :page-size="size"
      :total="total"
      layout="prev, pager, next, sizes, total"
      @current-change="handlePageChange"
      @size-change="handleSizeChange"
    />
  </div>
</template>
```

## 对话框 + 表单组合

```vue
<el-dialog title="编辑用户" :visible.sync="dialogVisible" @close="handleClose">
  <el-form :model="formData" :rules="rules" ref="formRef">
    <el-form-item label="名称" prop="name">
      <el-input v-model="formData.name" />
    </el-form-item>
  </el-form>
  <span slot="footer">
    <el-button @click="dialogVisible = false">取消</el-button>
    <el-button type="primary" @click="submit">确定</el-button>
  </span>
</el-dialog>
```

## 确认对话框模式

```js
// 简单确认
this.$confirm('确认删除？', '提示', { type: 'warning' })
  .then(() => { /* 确认 */ })
  .catch(() => { /* 取消 */ })

// 消息提示
this.$message.success('操作成功')
this.$message.error('操作失败')

// 弹窗提示
this.$alert('内容', '标题')
```

## 组件通信

HUI 组件内部使用 `provide/inject` + `dispatch` 模式进行父子组件通信：

- **ElForm → ElFormItem**：通过 `provide/inject` 传递 `elForm`
- **ElFormItem → 表单控件**：通过 `dispatch` 向上传递 `el.form.blur`、`el.form.change` 事件
- **ElTable → ElTableColumn**：通过内部 store 管理状态

这是内部实现细节，开发者使用时无需关心，只需通过 `v-model` 和 `ref` 调用方法即可。

## 常见 icon 类名

| 图标 | 类名 |
|------|------|
| 搜索 | `h-icon-search` |
| 关闭 | `h-icon-close_f` |
| 信息 | `h-icon-info` |
| 帮助 | `h-icon-help` |
| 加载 | `h-icon-loading` |
| 成功 | `h-icon-success_f` |
| 警告 | `h-icon-warning_f` |
| 错误 | `h-icon-error_f` |
| 更多文档 | 查看 `http://hui-2022.dev.hikhub.net/zh/basic/icon.html` |