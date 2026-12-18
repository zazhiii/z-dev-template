# 模板变更记录

## 未发布 · 2026-12-17

- 建立 Monorepo 结构，以 squash subtree 导入 Java 后端的 `v2026.11(jdk17/21)`，以及两套管理前端的 `v2026.11`。
- 以 squash subtree 导入 UniApp 商城用户端 `v2026.11`，为其配置 `upstream-mall`，并记录未来原生 Android 工程的目录约定。
- 配置官方 Git Remote、跨平台换行规则和本地产物忽略规则。
- 新增开发、架构、上游同步和 Agent 协作文档，以及可重复执行的 Windows Remote 配置脚本。
- 记录后端上游源码中的疑似硬编码凭据及发布前核查事项。
- UniApp 管理移动端目录改为 `apps/admin-uniapp`，对应 Remote 更名为 `upstream-admin-uniapp`，沿用当前官方基线。
