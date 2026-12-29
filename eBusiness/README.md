# eBusiness 电子商务平台

## 项目说明

本项目依据《Java EE 框架整合开发入门到实战——Spring + Spring MVC + MyBatis（第 2 版）》第 17 章“电子商务平台的设计与实现”完成，包含后台管理子系统与前台电子商务子系统。

技术栈：

- JDK 17
- Spring Framework 6.1.14
- Spring MVC（JSP 视图）
- MyBatis 3.5.16
- MySQL 8
- Tomcat 10.1
- Maven 3.8 及以上

## 环境准备

1. 安装 JDK 17、Maven、MySQL 8、Tomcat 10.1。
2. 创建数据库并导入脚本：

```bash
mysql -uroot -p < sql/ch17.sql
```

3. 如数据库账号密码与默认值不同，修改：

```
src/main/resources/config/jdbc.properties
```

默认连接信息：

```
jdbc.username=root
jdbc.password=root
```

数据库名固定为 `ch17`，服务端口默认 3306。若数据库部署在其他主机，可设置环境变量 `DB_HOST`，或直接修改 `jdbc.url`。

## 构建与部署

```bash
mvn clean package
```

构建产物：

```
target/eBusiness.war
```

将 `eBusiness.war` 复制到 Tomcat 10.1 的 `webapps` 目录并启动 Tomcat，访问：

```
http://localhost:8080/eBusiness/
```

也可以使用 IDEA 或 Eclipse 将项目导入为 Maven Web 项目，配置本地 Tomcat 10.1 后部署运行。

## 初始账号

| 角色 | 账号 | 密码 |
| --- | --- | --- |
| 后台管理员 | admin | 123456 |
| 前台用户 | chenheng@126.com | 123456 |
| 前台用户 | lisi@126.com | 123456 |

后台入口：

```
http://localhost:8080/eBusiness/admin/toLogin
```

前台入口：

```
http://localhost:8080/eBusiness/
```

## 功能清单

后台管理子系统：

- 管理员登录、安全退出、登录权限拦截
- 商品类型的新增、查询、修改、删除
- 商品的新增、查询、详情、修改、删除、图片上传
- 订单查询与分页
- 近一年订单按月统计（ECharts 柱状图）
- 近一年订单按商品类型统计（ECharts 饼图）

前台电子商务子系统：

- 首页商品分类导航、广告商品、最新商品、搜索
- 商品详情、加入收藏、加入购物车
- 用户注册、登录、验证码、退出
- 购物车查询、加入商品、删除、清空
- 订单提交、支付、我的订单、订单详情
- 个人信息与密码修改
- 我的收藏

## 目录结构

```
eBusiness
├── pom.xml
├── sql
│   └── ch17.sql
└── src
    └── main
        ├── java
        │   ├── controller
        │   ├── dao
        │   ├── model
        │   ├── service
        │   ├── interceptor
        │   └── util
        ├── resources
        │   ├── config
        │   └── dao
        └── webapp
            ├── WEB-INF
            │   ├── pages
            │   └── web.xml
            └── static
```

## 实现说明

- 数据库共 8 张表：`ausertable`、`busertable`、`goodstype`、`goodstable`、`carttable`、`focustable`、`orderbasetable`、`orderdetail`。
- 图片上传使用 `StandardServletMultipartResolver`，保存到 Web 应用运行目录的 `static/images` 下。
- 用户密码使用 MD5 摘要存储，管理员密码按教材示例以明文校验。
- 分页大小与教材一致，商品、类型、订单均每页 2 条。
- ECharts 已放置在 `static/js/echarts.min.js`，运行时不依赖外网，许可证见 `static/js/echarts.LICENSE.txt`。
- 教材中商品新增 SQL 的字段顺序与表结构相反，本项目改为显式列名插入，避免类型与广告字段错位。
- 教材中图片上传路径写死为 Windows 开发目录，本项目改为 `ServletContext.getRealPath("static/images")`，可在任意系统运行。
- Service 层在 Spring 根容器中扫描，保证 `@Transactional` 订单提交事务生效。
- Spring 6 通过反射读取方法参数名，Maven 编译器已开启 `-parameters`，否则 `@RequestParam` 会报参数名缺失。
