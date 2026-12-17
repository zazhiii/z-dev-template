# 官方上游

初始化日期为 **2026-12-17**（北京时间）。下表区分已导入的基线和后端候选版本。

| 应用目录 | Remote | 官方仓库 | 官方 Tag | 官方 Commit SHA | 状态 |
| --- | --- | --- | --- | --- | --- |
| `apps/backend` | `upstream-backend` | [YunaiV/ruoyi-vue-pro](https://github.com/YunaiV/ruoyi-vue-pro.git) | [`v2026.11(jdk17/21)`](https://github.com/YunaiV/ruoyi-vue-pro/releases/tag/v2026.11%28jdk17%2F21%29) | `2601c832abc997d86879f6901dcaaadd0aa65810` | 候选，暂缓导入 |
| `apps/admin-web` | `upstream-web` | [yudaocode/yudao-ui-admin-vue3](https://github.com/yudaocode/yudao-ui-admin-vue3.git) | [`v2026.11`](https://github.com/yudaocode/yudao-ui-admin-vue3/releases/tag/v2026.11) | `09932226b1a2350dabbbad4b2e9ea52855a1d86d` | 已导入 |
| `apps/mobile` | `upstream-mobile` | [yudaocode/yudao-ui-admin-uniapp](https://github.com/yudaocode/yudao-ui-admin-uniapp.git) | [`v2026.11`](https://github.com/yudaocode/yudao-ui-admin-uniapp/releases/tag/v2026.11) | `9bca64d962c46c393436c3411e29b31d8220de70` | 已导入 |

## 兼容性与限制

- 检查了三个官方仓库的公开分支、发布说明、Tag、POM 和 Node 包清单。后端候选是 Spring Boot 3 的 JDK 17/21 发行线，对应上游 `master-jdk17`。管理端使用 Vue3 + Element Plus 的发行线，移动端使用 Vue3 UniApp 管理端发行线。官方 [2026.11 发布说明](https://doc.iocoder.cn/changelog/2026-11/) 记录了该批次三端协同适配的工作流等功能。
- 静态核对了 `/admin-api/system/auth/login` 和 `/admin-api/system/auth/get-permission-info`。两端均使用候选后端的管理接口前缀，并发送对应的租户请求头。该核对支持采用同批次基线，实际模块能力仍取决于启用的后端模块与 SQL。三端运行时联调待完成。
- 候选后端的 AI 集成测试和 `yudao-server/src/main/resources/application*.yaml` 含疑似硬编码凭据，未验证有效性。为保留原版，经确认暂缓导入后端，先保留 Remote 与候选记录。完成核查和决定后端基线后再执行首次导入。
- Web 上游跟踪 `.env.local` 作为开发模式配置。移动端上游的 `prepare` 会初始化自己的 Git，Monorepo 中须按 [README](../README.md) 安装。

## 按需更新

1. 从仓库根目录执行 `powershell -NoProfile -File .\scripts\setup-upstream.ps1`。检查官方 Release、Tag、分支及 [官方更新日志](https://doc.iocoder.cn/changelog/)，从候选 Tag 解析并记录完整 Commit SHA。使用 `git ls-remote` 的 `^{}` 行解析附注 Tag，轻量 Tag 直接使用对应行。
2. 确认工作区干净，从 `main` 建立 `upstream/<应用>-<版本>` 分支。以下用管理端举例。将变量替换为已评审的新提交，再执行合并。

   ```powershell
   git switch -c upstream/web-YYYY-MM main
   git ls-remote upstream-web 'refs/tags/<新官方Tag>' 'refs/tags/<新官方Tag>^{}'
   $ref = '<新官方提交的完整 SHA>'
   git -c remote.upstream-web.tagOpt=--no-tags subtree pull --prefix=apps/admin-web upstream-web $ref --squash
   ```

   移动端对应 `apps/mobile` 和 `upstream-mobile`。多个上游的 Tag 可能同名，按 Remote 核对 SHA，并避免自动导入 Tag。
3. 解决冲突，检查数据库脚本、API、依赖、锁文件和配置变化，同时复查另外两端的兼容性及上游敏感配置。运行受影响应用的构建和测试，具备环境后完成必要联调。
4. 更新上表、兼容性说明与 `CHANGELOG.md`。经维护者确认后合并至 `main`。合并方式须保留上游分支的 subtree 合并提交和 trailer，不要对整个更新分支做 squash merge 或 rebase。验证后按需创建独立的 `template-vX.Y.Z` Tag。

后端经确认可首次导入时，将下列示例的 Tag 和 SHA 换成已获认可的同一版本。以后才使用 `subtree pull --squash`。

```powershell
git switch -c upstream/backend-initial main
git fetch --no-tags upstream-backend 'refs/tags/<已确认的官方Tag>'
git rev-parse 'FETCH_HEAD^{commit}'
# 人工核对上一步 SHA 后执行
git subtree add --prefix=apps/backend --squash '<已核对的完整 SHA>'
```
