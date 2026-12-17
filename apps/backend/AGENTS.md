# Java 后端

- 从本目录运行 Maven，依赖和模块以根 `pom.xml` 和 `yudao-dependencies/pom.xml` 为准。推荐 JDK 21，当前 POM 的编译目标为 Java 17。
- `yudao-server` 是启动入口，默认装配 `yudao-module-system` 与 `yudao-module-infra`。其他模块按各自的依赖和 SQL 要求启用。
- 业务代码沿用所属 `yudao-module-*` 的 Controller、Service、Mapper 与 DTO 组织。复用 `yudao-framework` 的鉴权、租户、数据权限和公共响应。变更 `/admin-api` 时检查管理端调用，变更 `/app-api` 时检查商城等用户端调用。
- 数据库变更提供对应方言的 SQL，参考 `sql/`；把真实连接参数和凭据放在外部配置或环境变量中。
- 使用 `mvn -pl yudao-server -am package '-Dmaven.test.skip=true'` 检查打包。按改动选择模块测试，先核对测试依赖及外部服务配置。
