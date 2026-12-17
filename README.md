# 全栈开发模板

基于 RuoYi-Vue-Pro 的可复用 Monorepo。Web 管理端、UniApp 管理移动端和 UniApp 商城用户端连接同一 Java 后端，各应用保留自己的源码布局和构建工具。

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
│   ├── admin-uniapp/      # UniApp 管理移动端
│   └── mall-uniapp/       # UniApp 商城用户端
├── docs/
│   ├── architecture.md
│   ├── development.md
│   └── upstream.md
├── deploy/
│   └── README.md
└── scripts/
    └── setup-upstream.ps1
```

后续如新增独立的原生 Android 工程，放在 `apps/android`。

## 环境与版本

| 应用 | 基线 | 开发环境 |
| --- | --- | --- |
| 后端 | RuoYi-Vue-Pro `v2026.11(jdk17/21)`，Spring Boot 3.5.16、MyBatis-Plus 3.5.18.1 | 推荐 JDK 21，POM 的编译目标为 17。Maven 3.9，常用本地依赖为 MySQL 和 Redis |
| 管理端 | `v2026.11`，Vue 3.5.41、Element Plus 2.14.4、Vite 8.2.1、TypeScript 6.0.3 | Node.js `^22.22.1 \|\| >=24.11.0`，pnpm 固定为 `10.28.0` |
| 管理移动端 | `v2026.11`，unibest 4.1.0、UniApp `3.0.0-4070620250821001`、Vue 3.4.21、Vite 5.2.8、TypeScript 5.8.3、Wot UI 2.2.0 | Node.js ≥20，pnpm 固定为 `10.10.0`。微信小程序用微信开发者工具预览，App 原生调试与打包参考官方 HBuilderX 流程 |
| 商城用户端 | `v2026.11`，Vue `^3.5.11`、UniApp、Pinia | Node.js/npm、HBuilderX。微信小程序需要微信开发者工具 |

两套管理前端可共用 Node.js 24.11 或更高的 24.x 版本。以下命令假定在进入各应用后，`pnpm` 会按该应用的 `packageManager` 使用指定版本，例如通过已启用的 Corepack。使用 `pnpm --version` 确认。管理仓库需要带 `git subtree` 的 Git。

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

在 `apps/admin-uniapp` 执行。上游 `prepare` 含 `git init`。安装时跳过生命周期，再单独重建上游允许构建的依赖和初始化基础文件。其余开发和构建脚本沿用上游。

```powershell
pnpm install --frozen-lockfile --ignore-scripts
pnpm rebuild '@parcel/watcher' esbuild '@uni-helper/unocss-preset-uni'
pnpm run init-baseFiles
pnpm dev:h5
pnpm build:h5
```

`pnpm dev:mp` 和 `pnpm build:mp` 对应微信小程序，在微信开发者工具中打开对应的 `dist/dev/mp-weixin` 或 `dist/build/mp-weixin`。`pnpm dev:app` 和 `pnpm build:app` 对应 App。移动环境文件位于 `env/`，API 变量为 `VITE_SERVER_BASEURL`，默认同管理端。真机使用设备可访问的后端地址，并按平台要求配置域名和 App ID。 [官方前端启动指南](https://doc.iocoder.cn/quick-start-front/)

## UniApp 商城用户端

在 `apps/mall-uniapp` 执行 `npm install`，然后将该目录作为项目导入 HBuilderX，通过「运行」预览 H5 或微信小程序，通过「发行」构建目标平台。微信小程序使用自己的 AppID。该官方 Tag 的 `package.json` 只提供格式化脚本，编译由 HBuilderX 负责。 [官方前端启动指南](https://doc.iocoder.cn/quick-start-front/#_2-uni-app-商城移动端)

开发默认连接 `http://127.0.0.1:48080/app-api`。可在 `.env.local` 覆盖 `SHOPRO_DEV_BASE_URL`。发行前核对 `SHOPRO_BASE_URL`、`SHOPRO_TRIAL_BASE_URL` 和 `SHOPRO_STATIC_URL`。当前模板默认构建未启用商城、会员和支付模块，联调时按对应环境启用模块并准备 SQL。 [官方商城功能开启指南](https://doc.iocoder.cn/mall/build/)

## 后端

从 `apps/backend` 执行。根据上游 `application-local.yaml` 准备开发库和 Redis。使用 MySQL 时导入 `sql/mysql/ruoyi-vue-pro.sql` 与 `sql/mysql/quartz.sql`，连接信息通过外部配置或环境变量提供。

```powershell
mvn -pl yudao-server -am package '-Dmaven.test.skip=true'
java -jar yudao-server/target/yudao-server.jar --spring.profiles.active=local
```

也可在 IDE 运行 `YudaoServerApplication`。默认端口为 48080。按需启用的模块参考 [官方后端指南](https://doc.iocoder.cn/quick-start/)。

## Git 与新业务仓库

四个应用用 `git subtree --squash` 导入。模板在 `main` 维护稳定版本，用 `template-vX.Y.Z` 独立发布。克隆后运行 `powershell -NoProfile -File .\scripts\setup-upstream.ps1` 配置官方 Remote。详见 [上游版本与更新](docs/upstream.md) 和 [分支与开发流程](docs/development.md)。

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
