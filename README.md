# 全栈开发模板

基于 RuoYi-Vue-Pro 的可复用 Monorepo。两套管理前端共享同一套后端接口，各应用保留自己的源码布局和构建工具。后端、管理端和移动端通过 Git Subtree 纳入同一仓库。

```text
z-dev-template/
├── .git/
├── .gitignore
├── .gitattributes
├── AGENTS.md
├── README.md
├── CHANGELOG.md
├── apps/
│   ├── backend/           # RuoYi-Vue-Pro Java 后端
│   ├── admin-web/         # Vue3 + Element Plus 管理端
│   └── mobile/            # UniApp 管理移动端
├── docs/
│   ├── architecture.md
│   ├── development.md
│   └── upstream.md
├── deploy/
│   └── README.md
└── scripts/
    └── setup-upstream.ps1
```

## 环境与版本

| 应用 | 基线 | 开发环境 |
| --- | --- | --- |
| 后端 | RuoYi-Vue-Pro `v2026.11(jdk17/21)`，Spring Boot 3.5.16、MyBatis-Plus 3.5.18.1 | 推荐 JDK 21，POM 的编译目标为 17。Maven 3.9，常用本地依赖为 MySQL 和 Redis |
| 管理端 | `v2026.11`，Vue 3.5.41、Element Plus 2.14.4、Vite 8.2.1、TypeScript 6.0.3 | Node.js `^22.22.1 \|\| >=24.11.0`，pnpm 固定为 `10.28.0` |
| 移动端 | `v2026.11`，unibest 4.1.0、UniApp `3.0.0-4070620250821001`、Vue 3.4.21、Vite 5.2.8、TypeScript 5.8.3、Wot UI 2.2.0 | Node.js ≥20，pnpm 固定为 `10.10.0`。微信小程序用微信开发者工具预览，App 原生调试与打包参考官方 HBuilderX 流程 |

两套前端可共用 Node.js 24.11 或更高的 24.x 版本。以下命令假定在进入各应用后，`pnpm` 会按该应用的 `packageManager` 使用指定版本，例如通过已启用的 Corepack。使用 `pnpm --version` 确认。管理仓库需要带 `git subtree` 的 Git。

## Vue3 管理端

在 `apps/admin-web` 执行。

```powershell
pnpm install --frozen-lockfile
pnpm dev
pnpm build:local
pnpm build:prod
```

`pnpm dev` 使用上游 `.env.local`，默认 API 为 `http://localhost:48080/admin-api`。需要覆盖时，可在当前 PowerShell 会话设置 `VITE_BASE_URL`、`VITE_API_URL` 或 `VITE_PORT`。各构建环境及输出目录由 `.env*` 和 `vite.config.ts` 决定。

## UniApp 管理移动端

在 `apps/mobile` 执行。上游 `prepare` 含 `git init`。安装时跳过生命周期，再单独重建上游允许构建的依赖和初始化基础文件。其余开发和构建脚本沿用上游。

```powershell
pnpm install --frozen-lockfile --ignore-scripts
pnpm rebuild '@parcel/watcher' esbuild '@uni-helper/unocss-preset-uni'
pnpm run init-baseFiles
pnpm dev:h5
pnpm build:h5
```

`pnpm dev:mp` 和 `pnpm build:mp` 对应微信小程序，在微信开发者工具中打开对应的 `dist/dev/mp-weixin` 或 `dist/build/mp-weixin`。`pnpm dev:app` 和 `pnpm build:app` 对应 App。移动环境文件位于 `env/`，API 变量为 `VITE_SERVER_BASEURL`，默认同管理端。真机使用设备可访问的后端地址，并按平台要求配置域名和 App ID。 [官方前端启动指南](https://doc.iocoder.cn/quick-start-front/)

## 后端

从 `apps/backend` 执行。根据上游 `application-local.yaml` 准备开发库和 Redis。使用 MySQL 时导入 `sql/mysql/ruoyi-vue-pro.sql` 与 `sql/mysql/quartz.sql`，连接信息通过外部配置或环境变量提供。

```powershell
mvn -pl yudao-server -am package '-Dmaven.test.skip=true'
java -jar yudao-server/target/yudao-server.jar --spring.profiles.active=local
```

也可在 IDE 运行 `YudaoServerApplication`。默认端口为 48080。按需启用的模块参考 [官方后端指南](https://doc.iocoder.cn/quick-start/)。

## Git 与新业务仓库

三个应用用 `git subtree --squash` 导入。模板在 `main` 维护稳定版本，用 `template-vX.Y.Z` 独立发布。克隆后运行 `powershell -NoProfile -File .\scripts\setup-upstream.ps1` 配置官方 Remote。详见 [上游版本与更新](docs/upstream.md) 和 [分支与开发流程](docs/development.md)。

首个模板 Tag 发布后，以下流程从指定版本创建业务仓库并保留共同 Git 历史。请替换示例仓库地址和 Tag，业务仓库应已由其所有者创建。

```powershell
git clone --branch template-v1.0.0 https://example.com/owner/z-dev-template.git my-business
Set-Location my-business
git switch -c main
git remote rename origin template
git remote add origin https://example.com/owner/my-business.git
git remote -v
```

首次发布业务仓库时，由所有者执行 `git push -u origin main`。
