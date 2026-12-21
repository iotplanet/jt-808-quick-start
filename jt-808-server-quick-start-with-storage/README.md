# JT/T 808 带存储示例

用一条心跳了解报文如何进入 MySQL，再用一张图片了解苏标附件如何上传到 RustFS。
选一个应用即可。两版共用数据、端口和[前端](../jt-808-server-quick-start-with-storage-ui)，可以随时切换。

| 应用 | HTTP 与报文处理 | MySQL | RustFS |
| --- | --- | --- | --- |
| [阻塞版](../jt-808-server-quick-start-with-storage-blocking/README.md) | Spring MVC、虚拟线程 | MyBatis-MP、JDBC | S3Client |
| [非阻塞版](../jt-808-server-quick-start-with-storage-nonblocking/README.md) | WebFlux、Reactor | reactive-mybatis-support、R2DBC | S3AsyncClient |

## 复制一份 Compose 配置启动

使用 Docker Compose 2.23.1 或更高版本。在空目录将[文档里的完整 YAML](https://iotplanet.top/xtream-codec/ext/jt/jt808/quick-start/with-storage.html) 或本仓库的 [compose.yaml](compose.yaml) 保存为 `compose.yaml`。建表 SQL 已内嵌，启动无需其他文件、JDK 或 Node.js。示例会向宿主机网络开放四个终端端口，请在可信网络内使用。

**只用一个文件体验**，在该目录执行 `docker compose up -d server-blocking`。也可以将服务名换为 `server-nonblocking`。结束时执行 `docker compose --profile "*" down`，避免漏掉应用容器。

**日常使用推荐加一行配置**。在同目录新建 `.env`，填入以下内容。

```dotenv
COMPOSE_PROFILES=blocking
```

| `COMPOSE_PROFILES` | `docker compose up -d` 启动的服务 |
| --- | --- |
| `blocking` | MySQL、RustFS、`server-blocking` |
| `nonblocking` | MySQL、RustFS、`server-nonblocking` |
| 留空或未设置 | 仅 MySQL 和 RustFS |

```sh
docker compose up -d
docker compose ps
```

首次启动会拉取镜像并初始化存储。等[首页](http://localhost:8888/)显示端口后再发送心跳。用 `docker compose logs -f` 查看启动进度。

### 关闭和切换应用

在当前 `.env` 生效时执行以下命令。默认保留 MySQL 和 RustFS 的数据卷。

```sh
docker compose down
```

要切换应用，**先关闭，再修改** `.env` 中的 `COMPOSE_PROFILES`，然后重新执行 `docker compose up -d`。两个应用共用端口，一次只选一个。如果已经提前切换配置，执行 `docker compose --profile "*" down` 清理两版容器。

### 更换镜像仓库（可选）

默认从阿里云 `registry.cn-hangzhou.aliyuncs.com/xtream-codec` 拉取应用。要改用 Harbor，先确认仓库中有同名、同版本的镜像，在 `.env` 中追加以下配置。私有仓库先执行 `docker login harbor.example.com`。

```dotenv
JT808_IMAGE_PREFIX=harbor.example.com/xtream-codec
# 如需覆盖默认版本，取消下一行的注释并填写配套的镜像标签
# JT808_IMAGE_TAG=0.11.0
```

这两个变量只影响应用镜像。请使用与建表 SQL 配套的镜像，旧版多存储示例的镜像不兼容。

## 从源码启动

以下命令在仓库的本目录执行。默认的 `compose.yaml` 使用预构建镜像，本地镜像通过 `compose.local.yaml` 启用。

### 本地构建镜像

需要 JDK 21、Maven、Node.js 22 和 pnpm。首次使用且没有 `.env` 时，将 [.env.example](.env.example) 复制为 `.env`，默认选择阻塞版。脚本构建存储版前端，使用 Maven 打包可执行 JAR，然后构建本地镜像。Maven 依赖准备见[仓库说明](../README.md#maven-构建和运行)。

```sh
./build-local-image.sh blocking
docker compose -f compose.yaml -f compose.local.yaml --profile blocking up -d
```

使用非阻塞版时，将 `.env` 的 `COMPOSE_PROFILES` 和以上命令中的 `blocking` 改为 `nonblocking`。切换前先执行 `docker compose -f compose.yaml -f compose.local.yaml --profile "*" down`。

### 或者从 IDE 启动

```sh
docker compose up -d --wait mysql rustfs
```

在 IDE 中运行 [阻塞版入口](../jt-808-server-quick-start-with-storage-blocking/README.md) 或 [非阻塞版入口](../jt-808-server-quick-start-with-storage-nonblocking/README.md) 指向的 main 方法，无需指定 Spring Profile。只运行后端也能使用以下脚本和 API。Maven 构建会打包已构建的前端 `dist/`，开发服务器与内嵌页面的构建方法见各模块 README。

## 存储集成测试

启动 MySQL 和 RustFS 后，在仓库根目录选择一个存储模块运行。测试通过真实数据库验证请求日志和附件列表的分页接口。

```sh
JT808_STORAGE_IT=true mvn -f jt-808-server-quick-start-with-storage-blocking/pom.xml clean verify
```

## 发送第一条心跳

没有真实终端时，可将 [demo.py](demo.py) 保存到运行 Compose 的目录，脚本仅依赖 Python 3.8+ 标准库。

```sh
python3 demo.py
```

[demo.py](demo.py) 通过 TCP 3927 发送 `7e0002400001000000000139123443290000377e`，与 `Jt808ServerContextLifecycleTest` 使用同一帧。看到 `0x0002 心跳已收到 0x8001 应答` 后，打开[请求日志](http://localhost:8888/#/trace-log)，查找流水号 0 的终端心跳。请求、响应异步入库，必要时稍后刷新。也可以在 MySQL 核对两份 HEX。

```sh
docker compose exec -T mysql sh -c 'MYSQL_PWD="$MYSQL_PASSWORD" mysql -u"$MYSQL_USER" jt_808' <<'SQL'
SELECT q.request_id, q.trace_id, q.raw_hex, r.escaped_hex
FROM jt_808_request_trace_log q
LEFT JOIN jt_808_response_trace_log r ON q.request_id = r.request_id
WHERE q.raw_hex = '7e0002400001000000000139123443290000377e'
ORDER BY q.received_at DESC LIMIT 1;
SQL
```

从 `Jt808QuickStartRequestHandler.processMessage0002` 看心跳应答，再看 `EventBasedJt808RequestLifecycleListener` 如何采集请求和响应。`Jt808TraceLogSubscriber` 分别调用 `TraceLogService` 写入两张表。每个请求按 `requestId` 关联响应，独立的 `traceId` 用于追踪。没有响应的请求也能查询。

保持真实终端在线时，进入[在线终端](http://localhost:8888/#/terminals) 点击“查询终端参数”。`DemoCommandController` 下发 `0x8104`，在超时前等待该会话对应流水号的 `0x0104`。等待超时返回 HTTP 504。可在 [Dashboard](http://localhost:8888/dashboard-ui/) 核对会话。演示脚本执行完就断开。

## 进阶：上传一个报警附件

```sh
python3 demo.py --attachment
# 也可指定本地小视频
python3 demo.py --attachment ./sample.mp4
```

1. 脚本发送带苏标报警的定位 `0x0200`。`LocationService` 处理附加项 `0x64` 到 `0x67`，通过 `0x9208` 下发报警标识、附件服务地址和端口。
2. `AttachmentFileHandler` 处理 `0x1210` 登记、`0x1211` 建文件、`0x30316364` 分片和 `0x1212` 完成通知。`AttachmentFileService` 按偏移写入，检查分片覆盖范围和文件大小。收到 `0x1212` 时分片没收齐（UDP 的分片可能晚于它到达，也可能丢失），平台回复 `0x9212`（`uploadResult=0x01`）并列出缺失的偏移量和长度，终端补传后再发 `0x1212`。
3. `ObjectStorageService` 上传对象，`AttachmentInfoService` 将对象键写入 MySQL。两步都成功才清理临时文件并回复 `0x9212` 成功。保存成功后终端重发 `0x1212`，平台直接再次确认，不重复入库。脚本会核对预览字节及单段 Range 响应。
4. 打开[报警附件](http://localhost:8888/#/alarm-info)，点击文件名。浏览器通过 `AttachmentPreviewController` 读取私有桶，无需修改桶策略。**预览接口未做用户鉴权**，仅供本地演示，公开部署前需增加认证和逐条授权。

若未收到完成应答，按终端号和文件名检查日志。临时文件位于 `${java.io.tmpdir}/jt808-attachments`，文件名为对象键 `alarm/<UUID>` 的 UUID 部分。上传成功而入库失败时，用日志中的对象键查询 `jt_808_alarm_attachment_info.file_path`，确认没有引用且上传已结束后，才在 [RustFS 控制台](http://localhost:9001/) 手动清理残留对象和对应临时文件。仅清理临时文件失败时，已保存的记录仍有效。上传登记五分钟没有访问、或被同名文件重新登记时，应用会自动删除对应的临时文件。保存失败时临时文件会保留，终端重发 `0x1212` 即可重试。

## 查询与配置

```sh
api=http://localhost:8888/api/jt-808-quick-start-with-storage/v1/data-query
curl "$api/server-config"
curl "$api/trace-log?pageNumber=1&pageSize=10"
curl "$api/attachment-info?pageNumber=1&pageSize=10"
```

两个列表都返回 `total`、`data`。页码从 1 开始，每页默认 10 条，最多 200 条。用附件的相对路径 `previewUrl` 访问 `attachment-info/{id}/preview`。图片返回原始内容，视频支持单段字节范围（206），记录或对象缺失返回 404。

| 服务 | 本机端口 | 配置 |
| --- | --- | --- |
| HTTP | 8888 | 首页、查询接口和 Dashboard |
| 指令服务 | TCP 3927、UDP 3721 | 终端注册、鉴权、心跳和定位 |
| 附件服务 | TCP 3824、UDP 3618 | `ATTACHMENT_SERVER_IP` 默认 `127.0.0.1` |
| MySQL 9.7.2 | 3306 | `MYSQL_USERNAME`、`MYSQL_PASSWORD`，源码可覆盖 `MYSQL_JDBC_URL` 或 `MYSQL_R2DBC_URL` |
| RustFS 1.0.7 | S3 9000、控制台 9001 | `S3_ENDPOINT`、`S3_ACCESS_KEY`、`S3_SECRET_KEY` |

镜像已在 Linux arm64 上验证。两版使用 AWS SDK for Java 2.46.0，路径式访问，默认区域 `us-east-1`。应用首次启动创建私有桶 `jt-attachment`，重启复用。源码默认连接 localhost，Compose 内使用 mysql 和 rustfs 服务名。

默认凭据见 [.env.example](.env.example)，仅供本机演示。需要覆盖时，在首次启动前将需要的配置写入 `.env`，使用 IDE 时同步设置环境变量。Compose 仅向本机开放 HTTP 和存储端口，四个终端端口会发布到宿主机网络，请限制在可信网络内。真机接入时，指令连接指向宿主机，`ATTACHMENT_SERVER_IP` 填终端能连通的宿主机地址，重新启动应用使配置生效。不要填写容器名或监听地址 `0.0.0.0`。

## 从旧版迁移

- 保留原配置、镜像和数据目录，备份数据库与对象，停止旧服务后用本目录的独立卷启动。MySQL 首次执行 [compose.yaml](compose.yaml) 中的 `mysql-schema`，重复执行仅创建缺少的表，不升级旧表。不要直接挂载旧 MySQL 或 MinIO 卷。回退时停止新环境，恢复配套的旧代码、前端、配置、镜像与原卷。新旧数据不会自动复制。
- 三套 `docker/quick-start-*` 目录合并到本目录。移除多库、日志存储、MinIO 开关和 `docker_compose` Profile。前后端需一起更新，查询无需 `st`。请求仅保留 `raw_hex`（API 为 `requestHex`），响应为 `responseHex`。网络类型为 TCP 或 UDP，版本保存数字，页面显示如 V2019。
