# CocktailSA. 个人博客

CocktailSA. 的个人博客网站，基于 SSM 服务端渲染架构，运行于 Tomcat 10。

## 技术栈

- JDK 17
- Spring Framework 6.1.14
- Spring MVC 6.1.14
- MyBatis 3.5.16
- MySQL 8
- Tomcat 10.1
- JSP + JSTL 3.0
- 原生 CSS 3D 与 JavaScript，无前端框架
- CommonMark 0.22.0（文章 Markdown 渲染）
- Maven 3.9

## 功能

前台：

- 首页：CocktailSA. 个人主页、文章列表；无文章时显示空状态
- 首页情绪几何体：根据最近公开留言氛围切换立方体、正八面体、正二十面体、十二面体、四面体
- 首页背景文字：所有公开留言以淡化纯文本随机散布在首页背景中，随机字号并循环横向滚动，悬停暂停并查看完整留言
- 文章列表：分页、分类筛选、关键词搜索
- 文章详情：Markdown 渲染、阅读数、标签、上一篇/下一篇、相关文章
- 公开留言板：无需登录即可留言，提交前经过 AI 内容审核，通过后公开展示，CocktailSA. 回复展示
- 实时同步：留言提交后首页通过 `/api/home/messages` 每 2.5 秒轮询更新背景文字和情绪几何体
- 关于页：CocktailSA. 的资料

后台：

- 管理员登录 / 退出
- 控制台：文章、留言、阅读量统计
- 文章管理：新增、编辑、删除、草稿/发布、首页推荐
- 分类管理：新增、编辑、删除（有关联文章时禁止删除）
- 留言管理：回复、公开/隐藏、删除（留言数据同时驱动首页背景文字与情绪几何体）
- 站点资料：站点名称、博主名称、标语、简介、邮箱、GitHub、所在地

## 初始状态

- 站点拥有者：CocktailSA.
- 文章：0 篇（空状态）
- 留言：0 条（初始空状态，可前台留言）
- 首页情绪：平静（正立方体）
- 分类：设计、技术、随笔、生活，可在后台调整
- 管理员账号：`admin / 123456`，管理员即站点拥有者 CocktailSA.

管理员登录后可在后台“文章管理”中发布第一篇文章。

## 数据库

数据库名：`blog`

导入脚本：

```bash
mysql -h127.0.0.1 -uroot -proot < sql/blog.sql
```

脚本会先删除并重建 `blog` 数据库，仅用于测试环境。

默认数据库连接配置：`src/main/resources/config/jdbc.properties`

## 情绪几何体与 AI 配置

首页右侧主视觉由 Canvas 2D 绘制，根据 `blog_mood` 表中的状态显示不同多面体。访客新增留言、管理员隐藏、公开或删除留言后会重新分析最近 10 条公开留言，结果写入 `blog_mood`。

默认使用本地关键词分析，不依赖外部服务。如需接入 OpenAI 兼容接口，修改 `src/main/resources/config/ai.properties`：

```properties
ai.enabled=true
ai.endpoint=https://api.openai.com/v1/chat/completions
ai.api-key=你的密钥
ai.model=gpt-4o-mini
ai.timeout-seconds=8
```

也可以使用环境变量覆盖：

- `AI_ENABLED=true`
- `AI_ENDPOINT=http://127.0.0.1:11434/v1/chat/completions`
- `AI_API_KEY=...`
- `AI_MODEL=...`

AI 同时用于首页情绪几何体分析和留言内容审查。AI 只决定情绪 `mood` 与视觉参数，几何体 `shape` 按固定映射决定：`calm→cube`、`thinking→icosahedron`、`lively→octahedron`、`warm→dodecahedron`、`quiet→tetrahedron`。`AiHttpUtil` 支持基础地址自动补全 `/chat/completions`。AI 只返回受限的 JSON 参数，服务端会校验字段；调用失败或超时会自动回退到本地分析或本地关键词审核。首页渲染 Canvas 失败时回退到原有 CSS 3D 立方体。

## 构建与部署

```bash
mvn clean package
```

生成 `target/blog.war`，复制到 Tomcat 10.1 的 `webapps` 目录：

```bash
cp target/blog.war /path/to/tomcat/webapps/
```

启动 Tomcat 后访问：

```
http://localhost:8080/blog/
```

后台入口：

```
http://localhost:8080/blog/admin/login
```

## 设计风格

- 黑白双色体系，少量灰阶用于层次
- 硬阴影、粗边框、方形按钮、网格背景
- CSS 3D 旋转立方体与几何圆环、方块、十字装饰
- 文章封面使用条纹、棋盘格、对角线、圆形等几何图案
- 响应式布局，支持移动端导航折叠

## 目录结构

```
personalBlog
├── pom.xml
├── sql
│   └── blog.sql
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
                ├── css
                ├── js
                └── images
```

## 说明

- 文章正文以 Markdown 存储，使用 CommonMark 渲染，并开启 HTML 转义。
- 留言无需登录；提交后先经过 AI 留言审查，拒绝色情/18+、广告、疑似广告或引流内容，通过后才公开展示。AI 不可用时回退本地关键词与正则过滤。邮箱仅后台可见。留言同时显示在首页背景文字中，并通过接口轮询实时更新。
- 所有前台页面共用 `header.jsp` 与 `footer.jsp`。
- 管理员登录拦截器保护 `/admin/**`，登录页 `/admin/login` 除外。
- 文章浏览数在访问详情页时递增。
- 初始数据不含示例文章和示例留言。
