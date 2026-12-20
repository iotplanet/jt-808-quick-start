# JT/T 808 带存储示例前端

阻塞版和非阻塞版共用此前端。使用 Node.js 22 和 `package.json` 声明的 pnpm 版本。

```sh
pnpm install --frozen-lockfile
pnpm dev
```

Vite 将查询、附件预览和 Dashboard 请求转发到 `http://localhost:8888`。开发时先启动一个存储版后端，再打开 Vite 输出的地址。

执行 `pnpm build` 生成 `dist/`。随后运行存储版的 Maven 构建，`dist/` 会打包到 JAR 的 `static/quickstart-ui/`。Dashboard 静态资源由 Xtream Dashboard starter 提供。
