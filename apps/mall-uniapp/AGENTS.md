# UniApp 商城用户端

- HBuilderX 项目入口是本目录。先执行 `npm install`，再用 HBuilderX 运行或发行目标平台。微信小程序使用微信开发者工具验证。
- 路由和平台配置分别位于 `pages.json`、`manifest.json`，页面在 `pages/`，公用组件、状态和基础设施在 `sheep/`，使用现有 `uni_modules/` 组件。
- API 定义在 `sheep/api/`，复用 `sheep/request/` 的请求封装处理用户鉴权和租户。接口变更时核对后端对应的 `/app-api` Controller。
- `.env` 是上游跟踪的公开默认值。开发地址用 `SHOPRO_DEV_BASE_URL`，发行地址和静态资源用 `SHOPRO_BASE_URL`、`SHOPRO_STATIC_URL`。个人配置可放入被忽略的 `.env.local`。
