# 常见端口参考

dev-server Step 1 推断端口时的参考表。以终端实际输出为准——默认端口被占用时 dev server 会自动换端口。

| 工具 | 默认端口 |
|------|---------|
| Vite | 5173 |
| Vue CLI / webpack-dev-server | 8080 |
| Create React App | 3000 |
| Next.js | 3000 |
| Angular | 4200 |
| Nuxt | 3000 |
| json-server (mock) | 3000 / 4002 |

## 端口探测优先级

按以下顺序找 dev server 地址：

1. **用户明确给了地址** → 直接用
2. **流程中已知地址** → 直接用（项目启动时终端输出的 `http://localhost:xxxx`）
3. **从项目配置推断**：
   - `package.json` 的 `scripts.dev` / `scripts.start` / `scripts.serve`
   - `vite.config.*` 的 `server.port`
   - `webpack.config.*` / `vue.config.js` 的 `devServer.port`
   - `.env` / `.env.development` / `.env.local` 中的 `PORT` / `VITE_PORT` / `DEV_PORT`
