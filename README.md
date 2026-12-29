# plugin-l4d2

《求生之路 2》（Left 4 Dead 2）游戏服务器增强插件，为 [Game Platform Manager](https://github.com/hakiGithub/game_platform_manager) 提供完整的 Source 引擎运维管理台。

本仓库由主平台的 `backend/plugin-l4d2` 拆分而来，保留完整 Git 提交历史，作为平台的**参考插件实现**独立构建与发布。

## 基本信息

| 项 | 值 |
|---|---|
| `plugin.id` | `plugin-l4d2` |
| `gameCode` | `l4d2` |
| 插件版本 | `1.0.0` |
| 通信路线 | 宿主 `RconService`（Source RCON）+ 宿主文件 / 命令服务面 |
| REST 前缀 | `/api/plugin/l4d2/` |
| 前端开发端口 | `3100`（Vite dev） |
| 许可证 | Apache License 2.0 |

## 功能特性

菜单分为 6 个分组、15 个功能页面（由 `L4D2Extension.getMenus()` 声明）：

| 分组 | 菜单与路由 | 说明 |
|---|---|---|
| 仪表盘 | 仪表盘 `/dashboard` | 服务器运行概览、玩家与地图信息 |
| 配置管理 | 服务器配置 `/server-config`、服务器信息 `/server-info`、预设场景 `/preset` | `server.cfg` 管理、服务器参数查看、场景预设一键应用 |
| 运维控制 | 控制台 `/rcon`、系统监控 `/monitor`、日志 `/logs`、重启管理 `/restart` | RCON 命令下发、性能监控、日志查看、自动/定时重启 |
| 地图管理 | 地图管理 `/maps`、地图中心 `/map-center` | 本地地图维护、创意工坊解析与地图下载、VPK 分析与开图工具 |
| 玩家管理 | 玩家统计 `/player-stats`、管理员 `/admins` | 玩家在线统计与游玩时长、管理员名单维护 |
| 扩展与数据 | 插件管理 `/plugins`、备份还原 `/backup`、下载管理 `/download` | SourceMod 插件安装/启停/配置、内置插件市场（VPK 工具随包分发）、存档备份与下载任务 |

此外插件还实现了任务处理器（`TaskHandlerExtension`）、定时计划（`L4D2ScheduleExtension`）及实例动态信息扩展。

## 环境要求

- JDK 17+
- Maven 3.9+
- Node.js 20+（构建或调试前端时需要）
- （可选）Python 3：平台侧运行 VPK 分析脚本时需要

插件通过 `provided` 依赖平台 SDK（不打进插件 JAR）：

```xml
<dependency>
    <groupId>io.github.hakigithub</groupId>
    <artifactId>gpm-plugin</artifactId>
    <version>1.0.0</version>
    <scope>provided</scope>
</dependency>
```

若 Maven 尚未解析到 `1.0.0` SDK，或 SDK 源码刚有更新，请先在主平台仓库本地安装：

```powershell
mvn -f ..\game_platform_manger\backend\sdk\pom.xml clean install -DskipTests
```

## 构建与测试

### 一键脚本构建（推荐）

`scripts/build.sh` 串联前端构建与后端打包（需在 Git Bash / WSL / Linux 下执行）：

```bash
# 前端 + Java 全量构建（默认跳过测试）
bash scripts/build.sh

# 仅打包 Java（复用已有前端产物）
bash scripts/build.sh --skip-frontend

# 打包并运行 Java 单元测试
bash scripts/build.sh --skip-frontend --with-tests
```

### 手动分步构建

PowerShell：

```powershell
# 1. 构建前端：产物直接输出到 plugin-l4d2-core/src/main/resources/ui/
Push-Location frontend
npm install
npm run build      # 含 vue-tsc 类型检查
Pop-Location

# 2. 下载内置 SourceMod 插件资产（可选；缺失时仅"内置插件市场"为空）
bash download-plugin-assets.sh

# 3. 打包插件 JAR 并运行测试
mvn clean package
```

**构建产物**：`plugin-l4d2-core/target/plugin-l4d2-core-1.0.0.jar`。

> - 前端产物 `ui/` 与内置 SourceMod 插件包（约 118 MB，默认复用主仓库 `assets-v1` Release 资产）均不提交 Git。
> - 本地自打包内置插件 ZIP 可使用 `pack-builtin-plugins.ps1`。

### 单元测试

```powershell
mvn test
Push-Location frontend; npm run test; Pop-Location
```

### GitHub Actions 自动构建

仓库内置两条互不干扰的工作流：

- **单元测试 CI（[`.github/workflows/build.yml`](.github/workflows/build.yml)，工作流名 `test`）**：push 到 `main`/`master`、提交 Pull Request 时自动触发，只从 Maven Central 解析 GamePlatform SDK 并执行 `mvn -B clean test`；**不构建前端、不打包 JAR、不上传任何产物**，推送 `v*` tag 也不会触发。
- **手动打包 JAR（[`.github/workflows/release.yml`](.github/workflows/release.yml)，工作流名 `release`）**：只在 Actions 页面手动 `Run workflow` 触发，用于功能积累一批后打包看效果。流程包含前端构建、`mvn -B clean package` 与 `plugin.properties`/`ui/index.html`/`Plugin-Id` 校验；内置 SourceMod 资源（约 118MB）会从主仓库 `assets-v1` Release 下载并缓存；产物只上传到该次 Actions 运行页的 **Artifacts**（名称 `plugin-l4d2-jar`，保留 30 天）供下载测试，**不会创建或上传到 GitHub Release**。

内置 SourceMod 插件资源（约 118MB）不在 Git 中，CI 会从主仓库 `assets-v1` Release 自动下载并缓存。

下载 Artifact 后放入主平台 `game_platform_manger/backend/plugins/`（或用 `scripts/deploy-plugin.sh` 热部署），即可在「插件扩展台」加载。

## 部署与热更新

### 手动部署

将 `plugin-l4d2-core/target/plugin-l4d2-core-1.0.0.jar` 复制到主平台的 `backend/plugins/` 目录，启动（或重启）主应用即可自动加载。

### 热部署（免重启后端）

`deploy-plugin.sh` 位于主平台仓库的 `scripts/` 目录，默认即针对本插件（支持 `--skip-frontend` / `--skip-build` / `--jar` 参数）：

```bash
# 在主平台仓库根目录（Git Bash）执行：
# 自动调用本仓库 scripts/build.sh 构建后热部署
PLUGIN_REPO_DIR=/path/to/plugin-l4d2 bash scripts/deploy-plugin.sh

# 已自行打好 JAR 时直接部署
PLUGIN_ID=plugin-l4d2 JAR_NAME=plugin-l4d2-core-1.0.0.jar \
  bash scripts/deploy-plugin.sh --skip-build \
    --jar /path/to/plugin-l4d2-core-1.0.0.jar
```

脚本会先在运行中的平台上卸载旧插件（`purgeTasks=false`，保留任务历史）以释放文件锁，再覆盖 JAR 并重新加载；若平台后端未运行，则仅将 JAR 落盘到 `backend/plugins/`。

## 本地开发调试

前端支持两种运行模式（不支持已废弃的 standalone 模式）：

- **Wujie 插件模式**：由主应用容器加载，路由基座为 `/plugin/l4d2/ui/`（hash 路由），`instanceId` 与 token 由主应用注入。
- **Vite dev 模式**：独立启动前端开发服务器进行调试：

  ```powershell
  Set-Location frontend
  npm run dev    # http://localhost:3100，/api 代理到 http://localhost:8080
  ```

  dev 模式下没有宿主注入的实例上下文，通过 URL 查询参数指定实例：`http://localhost:3100/?instanceId=<实例ID>`。

> **菜单与路由对齐**：`getMenus()` 中每个菜单的 `path` 必须与 `frontend/src/router` 中的路由 path 完全一致，否则菜单点击会白屏。本插件具备前后端路径与接口契约的自动化测试保护。

## 项目结构

```text
plugin-l4d2/
├── pom.xml                           # 独立 Maven 聚合父 POM
├── plugin-l4d2-core/                 # PF4J 插件后端模块
│   └── src/main/
│       ├── java/com/gameplatform/plugin/l4d2/   # 扩展点、控制器、服务、任务、定时调度
│       └── resources/
│           ├── plugin.properties     # PF4J 清单（plugin.id / gameCode 等）
│           ├── tooling/              # 随包分发的 Python 工具脚本（VPK 分析）
│           └── ui/                   # 前端构建产物（不入 Git）
├── frontend/                         # Vue 3 + TypeScript + Vite + Element Plus 子应用
├── scripts/build.sh                  # 前端 + JAR 一键构建脚本
├── download-plugin-assets.sh         # 下载内置 SourceMod 插件包
├── pack-builtin-plugins.ps1          # 本地打包内置插件 ZIP 脚本
└── LICENSE                           # Apache License 2.0
```

## 许可证

本项目基于 [Apache License 2.0](LICENSE) 开源。
