# plugin-l4d2

[GamePlatform Manager](https://github.com/hakiGithub/game_platform_manager) 的《求生之路2》（Left 4 Dead 2）游戏增强插件。

本仓库从主平台的 `backend/plugin-l4d2` 拆分而来，保留完整的提交历史，独立构建并发布插件 JAR。

## 功能

- RCON 控制台、换图、难度/游戏模式切换、管理员与玩家管理
- 地图中心、创意工坊解析、地图识别与 VPK 工具
- SourceMod 插件安装/启停/配置管理、内置插件市场
- 服务器配置、预设、备份还原、重启管理
- 性能监控、玩家统计、游玩时长与日志
- Wujie 微前端管理界面（Vue 3 + Vite + Element Plus）

## 环境要求

- JDK 17
- Maven 3.9+
- Node.js 20+（仅构建前端时需要）

插件依赖 GamePlatform Plugin SDK（Maven Central 发布坐标）：

```xml
<dependency>
    <groupId>io.github.hakigithub</groupId>
    <artifactId>game-platform-plugin</artifactId>
    <version>1.0.0</version>
    <scope>provided</scope>
</dependency>
```

若 Maven Central 尚未解析到 SDK 1.0.0，先在主平台仓库本地安装：

```bash
mvn -f ../game_platform_manger/backend/sdk/pom.xml clean install
```

## 构建

```bash
# 前端 + Java 全量构建
bash scripts/build.sh

# 仅打包 Java（复用已有的 resources/ui 产物）
bash scripts/build.sh --skip-frontend

# 跳过测试（默认跳过，快速打包）
bash scripts/build.sh --skip-frontend --skip-tests

# 运行 Java 单元测试
bash scripts/build.sh --skip-frontend --with-tests
```

构建产物：`plugin-l4d2-core/target/plugin-l4d2-core-1.0.0.jar`。

前端构建产物输出到 `plugin-l4d2-core/src/main/resources/ui/`，不进入 Git。
内置 SourceMod 插件包约 118MB，由 `download-plugin-assets.sh` 下载（默认复用主仓库 `assets-v1` Release 资产），同样不进入 Git：

```bash
bash download-plugin-assets.sh
```

缺少内置插件包时仍可编译出插件 JAR，但「内置插件市场」为空。缺上前端 `ui/` 时平台会显示空 UI，请先执行前端构建。

## 目录

```text
.
├── frontend/                         # Vue 3 + Vite 子应用
├── plugin-l4d2-core/                 # 插件 Java 核心（PF4J 插件 JAR）
│   ├── pom.xml
│   └── src/
├── scripts/build.sh                  # 前端 + JAR 一键构建
├── download-plugin-assets.sh         # 下载内置 SourceMod 插件包
├── pack-builtin-plugins.ps1          # 本地打包内置插件 ZIP
└── pom.xml                           # 独立 Maven 聚合父 POM
```

## 部署

将 `plugin-l4d2-core/target/plugin-l4d2-core-1.0.0.jar` 放入主平台的 `backend/plugins/` 后启动主应用，或使用主平台热部署脚本：

```bash
PLUGIN_REPO_DIR=/absolute/path/to/plugin-l4d2 bash scripts/deploy-plugin.sh
```

## 许可证

Apache License 2.0，详见 [LICENSE](LICENSE)。
