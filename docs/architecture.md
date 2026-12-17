# 工程架构

```text
Vue3 管理端（apps/admin-web） ─────── /admin-api ─┐
UniApp 管理端（apps/admin-uniapp） ── /admin-api ─┼─ RuoYi-Vue-Pro（apps/backend）→ MySQL / Redis
UniApp 商城端（apps/mall-uniapp） ───── /app-api ──┘
```

- Web 管理端提供桌面管理界面。Axios 层统一处理访问令牌、租户请求头和响应，API 定义在 `src/api`。
- UniApp 管理移动端通过 `src/http` 访问管理 API，页面和能力按 H5、小程序与 App 分发，用于移动管理。
- UniApp 商城用户端通过 `sheep/api` 和 `sheep/request` 调用会员、商品、交易、营销等用户接口，由 HBuilderX 编译。未来独立的原生 Android 工程使用 `apps/android`。
- 后端由 Maven 多模块工程的 `yudao-server` 统一暴露 REST API。系统模块提供登录、权限和租户等能力，基础设施模块提供配置、文件等公共能力。其余模块按上游依赖与数据库要求启用。
- Web 和 H5 均交付静态构建产物，发布时配置各自可访问的后端地址。小程序和 App 通过平台工具发布。后端独立交付可执行 JAR 和外部环境配置，数据库和 Redis 独立运维。
- 每个应用独立安装、构建和验证。Git 历史和跨端接口变更在根仓库统一管理。运行条件与命令见 [README](../README.md)。
