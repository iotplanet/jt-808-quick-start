# jt-808-quick-start

## 介绍

- 这个仓库是 [xtream-codec](https://github.com/hylexus/xtream-codec) 中 [quick-start/jt](https://github.com/hylexus/xtream-codec/tree/develop/quick-start/jt) 的 `Maven`
  版本
- 不定期从 [xtream-codec](https://github.com/hylexus/xtream-codec) 同步 quick-start 代码

## 示例模块

| 模块 | 内容 |
| --- | --- |
| [`jt-808-server-quick-start`](jt-808-server-quick-start) | 指令服务，处理注册、鉴权和心跳 |
| [`jt-808-server-quick-start-with-dashboard`](jt-808-server-quick-start-with-dashboard) | 指令服务和 Dashboard |
| [`jt-808-attachment-server-quick-start-blocking`](jt-808-attachment-server-quick-start-blocking) | 阻塞式苏标附件接收 |
| [`jt-808-attachment-server-quick-start-nonblocking`](jt-808-attachment-server-quick-start-nonblocking) | 非阻塞式苏标附件接收 |
| [`jt-808-server-quick-start-with-storage-blocking`](jt-808-server-quick-start-with-storage-blocking/README.md) | Spring MVC、MySQL JDBC 和 RustFS |
| [`jt-808-server-quick-start-with-storage-nonblocking`](jt-808-server-quick-start-with-storage-nonblocking/README.md) | WebFlux、MySQL R2DBC 和 RustFS |

两种存储版共用 [Compose 和演示脚本](jt-808-server-quick-start-with-storage/README.md)以及[前端](jt-808-server-quick-start-with-storage-ui/README.md)。

## Maven 构建和运行

使用 JDK 21、Maven 3.9+。示例 POM 依赖 Xtream Codec `0.10.0` 和 Spring Boot `3.5.16`。

每个模块有独立的 POM。在仓库根目录选择一个模块构建并运行。

```sh
module=jt-808-server-quick-start
mvn -f "$module/pom.xml" clean verify
java -jar "$module/target/$module-0.0.1.jar"
```

基础版和 Dashboard 版监听指令 TCP `3927`、UDP `3721`。独立附件版监听附件 TCP `3824`、UDP `3618`。带 Dashboard 的示例可访问 [Dashboard](http://localhost:8888/dashboard-ui/)。多个示例共用端口，切换前先停止当前应用。运行存储版前，请按共用指南启动 MySQL 和 RustFS。

## 参考资料

- https://hylexus.github.io/xtream-codec/
- https://iotplanet.top/xtream-codec/
- [如果你要使用 xtream-codec 的 GitHub Packages 非生产包，点击这里查看如何配置 token](https://docs.github.com/zh/packages/working-with-a-github-packages-registry/working-with-the-apache-maven-registry)
