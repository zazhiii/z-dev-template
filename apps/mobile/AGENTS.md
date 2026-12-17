# UniApp 管理移动端

- 先阅读 [上游 Cursor 规则](.cursor/rules/)。其中的安装命令以根目录 README 的 Monorepo 安装步骤为准。上游 `prepare` 会调用 `git init`，须跳过该根项目生命周期，单独执行基础文件初始化。
- 在 `src/api` 对应模块定义 TypeScript 接口，复用 `src/http/http.ts` 与 `src/http/interceptor.ts`，保留鉴权、租户请求头和错误处理。
- 复用邻近页面、Wot UI、组件和 Pinia store。维护 `pages.config.ts`、`manifest.config.ts` 和页面的 `definePage`；`src/pages.json` 与 `src/manifest.json` 由工具生成。
- 涉及条件编译、生命周期和平台 API 时，在实际受影响的平台检查。可执行 `pnpm type-check`、`pnpm build:h5` 或 `pnpm build:mp`，按改动范围选择。
