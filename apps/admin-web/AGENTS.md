# Vue3 管理端

- 以 `package.json` 和 `pnpm-workspace.yaml` 为准，使用应用本地锁文件和声明的 pnpm 版本。根目录 README 给出启动、构建命令。
- 业务 API 放在 `src/api` 对应模块下，复用 `src/config/axios` 的鉴权、租户、令牌刷新和错误处理。接口变动同步检查调用页面与请求/响应类型。
- 从 `src/views` 的相邻业务页面沿用菜单路由、权限指令、字典和表单写法，优先使用 `src/components` 的公共组件。
- 验证受影响的功能时可用 `pnpm ts:check` 和 `pnpm build:local`，按改动范围补查 lint。保留上游已跟踪的 `.env.local` 模式配置，个人参数通过环境变量提供。
