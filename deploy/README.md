# 部署入口

Web 管理端交付静态构建产物，使用应用内 Vite 配置选择目标环境。移动端从应用内的 `dist` 目录取得 H5、小程序或 App 对应产物。构建命令见 [README](../README.md)。

后端可执行 JAR 由 `apps/backend/yudao-server` 生成，部署示例位于 `apps/backend/script/docker-compose/`。实际环境的数据库、Redis、对象存储及应用连接配置由部署方配置。若在本目录保存本地运行数据，使用 `data/` 或 `volumes/`，两者均已忽略。
