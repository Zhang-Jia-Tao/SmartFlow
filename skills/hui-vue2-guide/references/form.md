# Form 表单 (ElForm / ElFormItem)

## 概述

ElForm 是 HUI-Vue 的表单组件，配合 ElFormItem 使用，提供表单校验、布局、标签对齐等功能。

## 创建表单的完整模式

```vue
<template>
  <el-form :model="formData" :rules="rules" ref="formRef" label-position="right" label-width="120px">
    <el-form-item label="用户名" prop="username">
      <el-input v-model="formData.username" placeholder="请输入用户名" />
    </el-form-item>
    <el-form-item label="角色" prop="role">
      <el-select v-model="formData.role" placeholder="请选择角色">
        <el-option label="管理员" value="admin" />
        <el-option label="普通用户" value="user" />
      </el-select>
    </el-form-item>
    <el-form-item label="备注" prop="remark">
      <el-input v-model="formData.remark" type="textarea" :rows="3" placeholder="请输入备注" />
    </el-form-item>
    <el-form-item>
      <el-button type="primary" @click="submitForm">提交</el-button>
      <el-button @click="resetForm">重置</el-button>
    </el-form-item>
  </el-form>
</template>

<script>
export default {
  data() {
    return {
      formData: {
        username: '',
        role: '',
        remark: ''
      },
      rules: {
        username: [
          { required: true, message: '请输入用户名', trigger: 'blur' },
          { min: 2, max: 20, message: '长度在 2 到 20 个字符', trigger: 'blur' }
        ],
        role: [
          { required: true, message: '请选择角色', trigger: 'change' }
        ]
      }
    }
  },
  methods: {
    submitForm() {
      this.$refs.formRef.validate((valid, invalidFields) => {
        if (valid) {
          // 提交表单
          console.log('submit', this.formData)
        }
      })
    },
    resetForm() {
      this.$refs.formRef.resetFields()
    }
  }
}
</script>
```

## ElForm Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| model | 表单数据对象 | object | — | — |
| rules | 表单验证规则 | object | — | — |
| inline | 行内表单模式 | boolean | — | false |
| text-form | 纯文本表单，设为 true 会调整表单间距 | boolean | — | false |
| label-position | 表单域标签的位置 | string | right / left / top | right |
| label-width | 表单域标签的宽度，子 form-item 会继承 | string | — | — |
| label-suffix | 表单域标签的后缀 | string | — | — |
| content-width | 表单域内容的宽度，子 form-item 会继承 | string | — | — |
| show-message | 是否显示校验错误信息 | boolean | — | true |
| message-position | 校验错误信息显示位置 | string | bottom / right | bottom |
| grid-layout | 栅格布局，设置后 label-width 和 content-width 将失效 | boolean | — | false |
| label-grid | 表单域标签断点栅格数 | object | — | `{ xl: 24, lg: 24, md: 24, sm: 24, sx: 24 }` |
| content-grid | 表单域内容断点栅格数 | object | — | `{ xl: 24, lg: 24, md: 24, sm: 24, sx: 24 }` |
| label-overflow-title | label 超长后是否隐藏且显示 title | Boolean | — | true |
| gutter | 表单项间距（建议不要设到 20 以下，否则错误信息可能被遮挡） | Number | — | 无默认值（样式中控制默认间距 24px） |
| validate-on-rule-change | rules 属性改变后是否立即触发一次验证 | boolean | — | true |

## ElForm Methods

通过 `this.$refs.formRef.xxx()` 调用：

| 方法名 | 说明 | 参数 |
|--------|------|------|
| validate | 对整个表单进行校验 | `Function(callback: Function(valid: boolean, invalidFields))` |
| validateField | 对部分表单字段进行校验 | `Function(prop: string, callback: Function(errorMessage: string))` |
| resetValidate | 移除某个字段的校验结果并重置规则 | `Function(prop: string, isResetRule: Boolean)` |
| resetValidates | 对整个表单校验信息进行重置，移除所有校验结果 | — |
| resetFields | 对整个表单进行重置，将所有字段值重置为初始值并移除校验结果 | `(isEmpty)` 若为 true 则清空所有字段，默认 false |
| focusFirstField | 自动聚焦在第一个错误的表单项中（仅对 el-input 有效） | — |

## ElForm Events

| 事件名称 | 说明 | 回调参数 |
|----------|------|----------|
| validate | 任一表单项被校验后触发 | 被校验的表单项 prop 值、校验是否通过 |

## ElFormItem Attributes

| 参数 | 说明 | 类型 | 可选值 | 默认值 |
|------|------|------|--------|--------|
| prop | 表单域 model 字段（使用 validate、resetFields 时必填） | string | Form 的 model 中的字段 | — |
| disabled | 表单项内容是否为禁用状态（禁用时不显示必填标识） | Boolean | — | false |
| label | 标签文本 | string | — | — |
| label-width | 表单域标签的宽度，可覆盖父控件的 label-width | string | — | — |
| content-width | 表单域内容的宽度，可覆盖父控件的 content-width | string | — | — |
| required | 是否必填，如不设置则根据校验规则自动生成 | boolean | — | false |
| required-right | 必填星号是否显示在文字右侧 | boolean | — | true |
| rules | 表单验证规则 | object | — | — |
| error | 表单域验证错误信息，设置该值会使验证状态变为 error 并显示错误信息 | string | — | — |
| show-message | 是否显示校验错误信息 | boolean | — | true |
| introduction | 表单项的介绍文字 | string | — | '' |
| introduction-icon | 介绍文字的图标 | string | — | 'h-icon-help' |
| introduction-placement | 介绍文字的出现位置 | string | 与 Tooltip placement 相同 | bottom |
| introduction-class | 为介绍文字弹出框添加类名 | string | — | — |
| description | 表单项描述信息 | string | — | — |
| description-render | 表单项描述信息的渲染函数 | Function | — | — |
| item-group | 是否作为群组 Item 的容器 | Boolean | — | false |
| label-grid | 表单域标签断点栅格数，可覆盖父控件的 label-grid | object | — | — |
| content-grid | 表单域内容断点栅格数，可覆盖父控件的 content-grid | object | — | — |
| before-validate | 表单校验前的回调，返回 false 则不再校验，支持 promise | function | — | — |
| show-ellipsis | 表单错误信息省略显示 | boolean | — | false |

## ElFormItem Slots

| name | 说明 |
|------|------|
| — | Form Item 的内容 |
| label | 标签文本的内容 |
| introduction | 解释说明文本 |

## 表单校验规则格式

```js
rules: {
  fieldName: [
    { required: true, message: '请输入xxx', trigger: 'blur' },
    { min: 2, max: 20, message: '长度在 2 到 20 个字符', trigger: 'blur' },
    { validator: (rule, value, callback) => { /* 自定义校验 */ }, trigger: 'blur' }
  ]
}
```

## 常用表单控件组合

| 场景 | 组件 |
|------|------|
| 文本输入 | ElInput (`type="text"`) |
| 多行文本 | ElInput (`type="textarea"`) |
| 数字输入 | ElInputNumber |
| 下拉选择 | ElSelect + ElOption |
| 级联选择 | ElCascader |
| 多选 | ElCheckbox / ElCheckboxGroup |
| 单选 | ElRadio / ElRadioGroup |
| 开关 | ElSwitch |
| 日期选择 | ElDatePicker |
| 上传 | ElUpload |