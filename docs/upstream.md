# 官方上游

初始化日期为 **2026-12-17**（北京时间）。四个应用的实际导入版本如下。

| 应用目录 | Remote | 官方仓库 | 官方 Tag | 官方 Commit SHA | 状态 |
| --- | --- | --- | --- | --- | --- |
| `apps/backend` | `upstream-backend` | [YunaiV/ruoyi-vue-pro](https://github.com/YunaiV/ruoyi-vue-pro.git) | [`v2026.11(jdk17/21)`](https://github.com/YunaiV/ruoyi-vue-pro/releases/tag/v2026.11%28jdk17%2F21%29) | `2601c832abc997d86879f6901dcaaadd0aa65810` | 已导入 |
| `apps/admin-web` | `upstream-web` | [yudaocode/yudao-ui-admin-vue3](https://github.com/yudaocode/yudao-ui-admin-vue3.git) | [`v2026.11`](https://github.com/yudaocode/yudao-ui-admin-vue3/releases/tag/v2026.11) | `09932226b1a2350dabbbad4b2e9ea52855a1d86d` | 已导入 |
| `apps/admin-uniapp` | `upstream-admin-uniapp` | [yudaocode/yudao-ui-admin-uniapp](https://github.com/yudaocode/yudao-ui-admin-uniapp.git) | [`v2026.11`](https://github.com/yudaocode/yudao-ui-admin-uniapp/releases/tag/v2026.11) | `9bca64d962c46c393436c3411e29b31d8220de70` | 已导入 |
| `apps/mall-uniapp` | `upstream-mall` | [yudaocode/yudao-mall-uniapp](https://github.com/yudaocode/yudao-mall-uniapp.git) | [`v2026.11`](https://github.com/yudaocode/yudao-mall-uniapp/releases/tag/v2026.11) | `40471d1b34796116037f6023c894d5116cff627a` | 已导入 |

## 兼容性与限制

- 检查了各官方仓库的公开分支、发布说明、Tag、POM 和 Node 包清单。后端是 Spring Boot 3 的 JDK 17/21 发行线，对应上游 `master-jdk17`。管理端使用 Vue3 + Element Plus 的发行线，移动端使用 Vue3 UniApp 管理端发行线。官方 [2026.11 发布说明](https://doc.iocoder.cn/changelog/2026-11/) 记录了该批次三端协同适配的工作流等功能。
- 静态核对了 `/admin-api/system/auth/login` 和 `/admin-api/system/auth/get-permission-info`。两个管理端均使用后端的管理接口前缀，并发送对应的租户请求头。该核对支持采用同批次基线，实际模块能力仍取决于启用的后端模块与 SQL。运行时联调待完成。
- 商城用户端使用同批次 `v2026.11`，对应官方 `master` 的 HBuilderX 版本。已静态核对 `/app-api` 前缀、会员登录、商品分页及详情调用与后端路由。当前后端默认未启用商城、会员和支付模块，联调前需按 [商城功能开启指南](https://doc.iocoder.cn/mall/build/) 准备模块和 SQL。
- 后端上游的 AI 集成测试和 `yudao-server/src/main/resources/application*.yaml` 含疑似硬编码凭据，未验证有效性，随官方快照原样保留在本地 Git 历史中。对外推送或发布模板前，须核查这些值及历史中的保留范围。实际部署使用外部配置提供自己的连接参数和凭据。
- Web 上游跟踪 `.env.local` 作为开发模式配置。移动端上游的 `prepare` 会初始化自己的 Git，Monorepo 中须按 [README](../README.md) 安装。

旧模板克隆若仍配置了官方地址的 `upstream-mobile`，运行 `scripts/setup-upstream.ps1` 会将其迁移为 `upstream-admin-uniapp`（新名称尚不存在时）。旧地址有差异或两个名称同时存在时会保留原配置并提示。

## 按需更新

1. 从仓库根目录执行 `powershell -NoProfile -File .\scripts\setup-upstream.ps1`。检查官方 Release、Tag、分支及 [官方更新日志](https://doc.iocoder.cn/changelog/)，从候选 Tag 解析并记录完整 Commit SHA。使用 `git ls-remote` 的 `^{}` 行解析附注 Tag，轻量 Tag 直接使用对应行。
2. 确认工作区干净，从 `main` 建立 `upstream/<应用>-<版本>` 分支。以下用管理端举例。将变量替换为已评审的新提交，再执行合并。

   ```powershell
   git switch -c upstream/web-YYYY-MM main
   git ls-remote upstream-web 'refs/tags/<新官方Tag>' 'refs/tags/<新官方Tag>^{}'
   $ref = '<新官方提交的完整 SHA>'
   git -c remote.upstream-web.tagOpt=--no-tags subtree pull --prefix=apps/admin-web upstream-web $ref --squash
   ```

   后端使用 `apps/backend` 和 `upstream-backend`，管理移动端使用 `apps/admin-uniapp` 和 `upstream-admin-uniapp`，商城用户端使用 `apps/mall-uniapp` 和 `upstream-mall`。多个上游的 Tag 可能同名，按 Remote 核对 SHA，并避免自动导入 Tag。
3. 解决冲突，检查数据库脚本、API、依赖、锁文件和配置变化，同时复查相关应用的兼容性及上游敏感配置。运行受影响应用的构建和测试，具备环境后完成必要联调。
4. 更新上表、兼容性说明与 `CHANGELOG.md`。经维护者确认后合并至 `main`。合并方式须保留上游分支的 subtree 合并提交和 trailer，不要对整个更新分支做 squash merge 或 rebase。验证后按需创建独立的 `template-vX.Y.Z` Tag。
