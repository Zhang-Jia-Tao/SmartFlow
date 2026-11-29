# Java 开发规则

> 组内研发共同遵守的编码约定。新代码一律按此执行；存量代码在改动时顺手统一，不必一次性大改。

## 1. 工程分层与包结构

### 1.1 模块职责

一个微服务有 2 个源码工程：
- `[服务名]-api`：只放契约（bo/常量/枚举/Feign client），用于服务间 Feign 调用 jar 的封装。
- 另一个就是主服务（业务实现）。

### 1.2 包结构

| 包 | 职责 |
|----|------|
| `config` | 项目的所有配置，比如数据库链接配置、线程池配置 |
| `common` | 公共处理类，比如错误码、异常统一处理、数据校验工具 |
| `bo` | 业务数据实体，可创建子包区分模块 |
| `controller` | 接口入口 |
| `service` | 业务处理 |
| `dao` | 数据库操作，其中子包 `repository` 存放数据库操作接口，与数据库实体一一对应 |
| `entity` | 数据表实体 |
| `out` | 外部接口调用或跨服务接口通信，对外接口需要封装成 service，如 `AppsecOutService` |

### 1.3 严格分层

1. 调用链：`controller → service → dao → repository`
2. 禁止跨层调用（controller 不得直接调 repository/dao）
3. 简单的不带事务的数据库操作直接放 repository，service 可以直接调用 repository
4. 复杂的带事务的数据库操作必须放 dao

### 1.4 类命名

| 类型 | 命名约定 |
|------|----------|
| Controller 类 | `XxxController` |
| Service 接口 | `XxxService`，实现 `XxxServiceImpl` |
| Repository 接口 | `[数据库实体类名]Repository` |
| Dao 接口 | `XxxDao`，实现 `XxxDaoImpl` |
| 枚举类 | `XxxEnum` |
| 常量类 | `XxxConstant` |
| 业务数据实体类 | `XxxBo` |
| 数据表实体 | 表名去下划线转驼峰，统一无后缀（如 `LibraryWhitelist`），靠 `@Entity` 注解区分 |

## 2. 数据对象

### 2.1 公用数据类

- 所有业务数据实体必须继承 `com.hikvision.ids.general.bo.base.BaseBo`，确保日志按 json 格式打印。
- 分页查询用 `com.hikvision.ids.general.bo.base.PageSearchBo`；分页查询涉及自定义参数的则继承 `PageSearchBo`。
- 接口返回用 `com.hikvision.ids.general.bo.base.ResponseBo<XxxBo>`，数据放 `data`。
- 分页数据用 `HidoPage<XxxBo>`。

### 2.2 职责边界

Controller 出入参一律用 `Bo`，**禁止直接返回数据库实体**。

### 2.3 字段注释

每个字段上方用 `/** 中文说明 */`。

## 3. 接口返回与统一封装

### 3.1 统一返回类型

统一返回 `com.hikvision.ids.general.bo.base.ResponseBo<XxxBo>`（带泛型，字段 `code`/`msg`/`data`）。

### 3.2 成功/失败码

- 成功码 `ErrorCode.SUCCESS.getErrorCode()`（即 `"0"`），失败用 `ErrorCode` 枚举的十六进制错误码。
- 错误码均定义在 `common.exception.ErrorCode` 类里面。

### 3.3 业务异常

统一用 `com.hikvision.ids.general.common.HiDOException`，错误码用 `ErrorCode` 枚举集中管理、分段规划。

### 3.4 抛出方式

业务代码只 `throw ErrorCode.XXX.throwException(msg)`，**不在 Service 里 try-catch 后手动拼错误响应**，交给全局 `ExceptionResolver` 兜底。

### 3.5 参数校验

1. 用 `@Valid` + JSR-303 注解（`@NotNull`/`@NotBlank`/`@Size`），校验逻辑不写进 Service。
2. controller 之前先通过 `ValidatorUtil` 验证格式。

## 4. 日志规范

### 4.1 日志门面

统一 Lombok `@Slf4j`，变量名 `log`；**禁止手写 `LoggerFactory.getLogger`**（枚举等无法用注解的场景除外）。

### 4.2 占位符

用 `{}` 占位符，**禁止字符串拼接**拼日志。

### 4.3 异常堆栈

异常对象作为**最后一个参数**传入，不写进 `{}`，slf4j 自动打印堆栈：`log.error("Url:{} 调用失败", url, e)`。

### 4.4 Controller 入参日志

建议打日志，风格 `log.info("[POST]/xxx, requestBody={}", body)`。

### 4.5 敏感信息

密码、token 等入参日志要脱敏。

### 4.6 其他分支

业务没有走主流程分支时，其他分支均要打印日志。

## 5. 注释规范

### 5.1 方法注释

1. Javadoc：功能 + `@param 参数名`；有返回值写清 `@return` 返回什么，**无返回值（void）不写 `@return`，不留空 `@return`**。
2. 所有方法均要加注释。

### 5.2 同步更新

注释与代码同步更新，过时注释及时删除。

## 6. 持久层（Spring Data JPA，非 MyBatis）

### 6.1 Repository 注解

继承 `JpaRepository`（必要时加 `JpaSpecificationExecutor`），**统一加 `@Repository` 注解**。

### 6.2 查询方式

1. 不在 Service 里拼 SQL。
2. Repository 中默认用原生 SQL。

### 6.3 Entity 约定

用 `@Entity @Table @Column`，继承 `Base`（id/createTime/updateTime），带 `@EntityListeners` 审计——保持此约定。

### 6.4 SQL 注入

`@Query nativeQuery` 的入参一律用 `@Param` 绑定，**禁止字符串拼接 SQL**（注入风险）。

## 7. Lombok 使用

| 对象 | 注解 |
|------|------|
| Entity | 统一 `@Getter @Setter`（不用 `@Data`，避免 `@EqualsAndHashCode` 与 JPA 冲突） |
| BO | `@Data` |
| 日志 | `@Slf4j` |
| 参数多的 BO | 可用 `@Builder`，不强求 |

## 8. 单元测试

### 8.1 框架

新测试用 **JUnit 5**（`org.junit.jupiter`），存量 JUnit 4 不强改。

### 8.2 方法命名

表达意图，如 `shouldReturnXxx_whenYyy()`，禁止 `parsing1()`/`parsinglImport()` 这类无意图命名。

### 8.3 断言

**必须有断言**（`assertNotNull`/`assertEquals` 等），无断言的测试不算测试。

### 8.4 数据装载脚本

白名单 init 等数据装载型"测试"挪出 `src/test` 单测范围，避免 `mvn test` 误跑、拖慢 CI。

### 8.5 集成测试

用 `@SpringBootTest` 标注，纯单元测试不启动容器。

## 9. 分支和项目要求

### 9.1 上线数据准备

1. `doc` 下创建对应开发分支（`feature` 开头的分支）的文件夹，文件夹名称尽量与分支名保持一致，不需要带 `feature`。
2. 数据表新增和修改，自动生成对应的 SQL 语句，放置在 doc 下分支文件夹，文件命名 `init.sql`。
3. 对应新增的 Nacos 配置项，自动生成对应的 Nacos 配置，放置在 doc 下分支文件夹，文件命名 `nacos`。