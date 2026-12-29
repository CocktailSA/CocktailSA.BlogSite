# CocktailSA. 个人博客设计文档

- 项目名称：CocktailSA. 个人博客
- 项目类型：SSM 服务端渲染个人博客网站
- 运行容器：Apache Tomcat 10.1
- 文档版本：v1.0
- 更新日期：2026-12-28

---

## 1. 项目概述

CocktailSA. 个人博客是一个面向个人使用、同时支持公开留言的博客网站。网站拥有者和唯一管理员为 **CocktailSA.**，管理员可以登录后台发布、编辑和管理文章，管理分类与站点资料，并回复或隐藏访客留言。

项目采用 SSM（Spring + Spring MVC + MyBatis）服务端渲染架构，页面由 JSP + JSTL 生成，交互效果使用原生 CSS 3D 与 JavaScript 实现，不依赖前端框架。网站视觉采用黑白双色、粗边框、硬阴影和立体几何元素。

### 1.1 设计目标

1. 提供清晰、简洁的个人博客阅读体验。
2. 保留留言数据，用于首页背景文字展示和后台管理。
3. 后台可完整管理文章、分类、留言和站点资料。
4. 首页具有可识别的动态视觉：
   - 情绪几何体
   - 背景留言文字
5. 保持服务端渲染架构简单、可部署、可维护。
6. 视觉统一为黑白简约立体几何风格，支持移动端。

### 1.2 设计原则

- 服务端渲染优先，不引入前后端分离复杂度。
- 页面结构、数据查询和业务规则分层清晰。
- 所有用户输入均做服务端校验，输出时进行 HTML 转义。
- 动态效果可降级：Canvas 不可用时回退 CSS 立方体，减少动态效果时停止动画。
- 外部 AI 服务可选，失败时回退到本地关键词分析，不影响核心留言功能。

---

## 2. 技术选型

| 层次 | 技术 | 版本/说明 |
|---|---|---|
| 开发语言 | Java | JDK 17 |
| 核心框架 | Spring Framework | 6.1.14 |
| Web 框架 | Spring MVC | 6.1.14 |
| 持久层 | MyBatis | 3.5.16 |
| 数据库 | MySQL | 8.x |
| 连接池 | Apache Commons DBCP2 | 2.12.0 |
| 运行容器 | Apache Tomcat | 10.1.x |
| 视图技术 | JSP + JSTL | Jakarta EE 10 / JSTL 3.0 |
| Markdown | CommonMark + GFM Tables | 0.22.0 |
| JSON | Jackson | 2.17.2 |
| 日志 | reload4j | 1.2.25 |
| 构建工具 | Maven | 3.9.x |
| 前端 | 原生 HTML/CSS/JavaScript | 无前端框架 |
| 图形渲染 | Canvas 2D | 首页情绪几何体 |

### 2.1 Jakarta EE 兼容说明

项目使用 `jakarta.servlet.*` 与 JSTL URI `jakarta.tags.core`，因此必须部署在 **Tomcat 10.x**，不能部署到 Tomcat 9。

### 2.2 Spring 6 参数名解析

`pom.xml` 的 Maven 编译插件开启：

```xml
<parameters>true</parameters>
```

用于保证 Spring 6 在未显式指定 `@RequestParam` 名称时能够正确解析参数名，避免首页等接口出现参数解析异常。

---

## 3. 系统总体架构

```text
┌─────────────────────────────────────────────────┐
│                   浏览器 / 移动端                │
│   JSP 页面 + CSS 3D + Canvas 2D + 原生 JavaScript │
└───────────────────────┬─────────────────────────┘
                        │ HTTP
┌───────────────────────▼─────────────────────────┐
│                Tomcat 10.1 (WAR)                │
│                                                 │
│  Spring MVC 子容器                              │
│  ├─ BlogController      前台请求                │
│  ├─ AdminController     后台请求                │
│  └─ AdminLoginInterceptor 后台登录拦截           │
│                                                 │
│  Spring 根容器                                  │
│  ├─ BlogService / BlogServiceImpl               │
│  ├─ AdminService / AdminServiceImpl             │
│  └─ MoodService / MoodServiceImpl               │
│                                                 │
│  MyBatis                        DBCP2 连接池    │
│  ├─ BlogMapper                  JDBC            │
│  └─ AdminMapper                                 │
└───────────────────────┬─────────────────────────┘
                        │
┌───────────────────────▼─────────────────────────┐
│                  MySQL 8 数据库                  │
│  blog_admin / blog_category / blog_post         │
│  blog_message / blog_profile / blog_mood        │
└─────────────────────────────────────────────────┘
                        │
                        │ 可选 OpenAI 兼容接口
                        ▼
              DeepSeek / 其他大模型服务
```

### 3.1 分层职责

- **Controller**：接收请求参数，调用 Service，选择 JSP 视图或重定向。
- **Service**：业务规则、参数校验、分页计算、AI 结果校验。
- **Mapper / XML**：SQL 查询与写入。
- **Model**：数据库实体和页面分页对象。
- **JSP**：服务端渲染页面。
- **静态资源**：`blog.css` 与 `blog.js` 实现视觉、Canvas 几何体和背景留言文字布局。
- **Util**：Markdown 渲染、MD5 工具等。

### 3.2 Spring 容器划分

- `applicationContext.xml` 加载数据源、事务管理器、SqlSessionFactory、Mapper 扫描以及 `service` 包。
- `springmvc.xml` 加载 `controller` 包、静态资源映射、拦截器和 JSP 视图解析器。
- Service 位于根容器，Controller 位于子容器。
- 根容器已配置 `DataSourceTransactionManager` 与 `tx:annotation-driven`，当前业务以单条 SQL 操作为主，未显式使用 `@Transactional`。

---

## 4. 功能结构

```text
CocktailSA. 个人博客
├─ 前台
│  ├─ 首页
│  │  ├─ Hero：CocktailSA. 名称与入口
│  │  ├─ 情绪几何体：Canvas 多面体
│  │  └─ 背景留言文字：公开留言以淡化纯文本散布在首页背景
│  │  └─ 文章列表 / 暂无文章空状态
│  ├─ 文章列表
│  │  ├─ 分类筛选
│  │  ├─ 关键词搜索
│  │  └─ 分页
│  ├─ 文章详情
│  │  ├─ Markdown 正文渲染
│  │  ├─ 阅读数
│  │  ├─ 标签
│  │  ├─ 上一篇 / 下一篇
│  │  └─ 相关文章
│  ├─ 公开留言板
│  │  ├─ 无需登录留言
│  │  ├─ 公开留言列表
│  │  ├─ 博主回复展示
│  │  └─ 分页
│  ├─ 实时接口 /api/home/messages
│  │  ├─ 最新公开留言
│  │  └─ 当前情绪状态
│  └─ 关于
│     └─ CocktailSA. 站点资料
└─ 后台
   ├─ 管理员登录 / 退出
   ├─ 控制台统计
   ├─ 文章管理
   │  ├─ 新增 / 编辑 / 删除
   │  ├─ 草稿 / 发布
   │  └─ 首页推荐
   ├─ 分类管理
   │  ├─ 新增 / 编辑 / 删除
   │  └─ 有关联文章时禁止删除
   ├─ 留言管理
   │  ├─ 回复
   │  ├─ 公开 / 隐藏
   │  └─ 删除
   └─ 站点资料
      └─ 站点名称、博主名称、标语、简介、社交信息
```

---

## 5. 页面与视觉设计

### 5.1 首页布局

首页从上到下顺序：

```text
1. Header 导航栏
2. Hero 区域
   ├─ 左侧：CocktailSA. 标题、简介、查看文章按钮
   └─ 右侧：情绪几何体舞台
3. 无独立留言区块，留言以淡化文本显示在整页背景中
4. 02 / ARTICLES 文章列表
5. Footer
```

### 5.2 视觉规范

| 元素 | 设计 |
|---|---|
| 主色 | 黑 `#0b0b0b`、纸白 `#f2f2ee`、纯白 `#ffffff` |
| 灰阶 | `#e8e8e3`、`#d4d4cc`、`#9a9a92`、`#5f5f59` |
| 边框 | 2px 黑色实线 |
| 阴影 | 硬偏移阴影，无模糊 |
| 网格 | 浅色方格背景，用于 Hero 与几何舞台 |
| 按钮 | 方形或直角矩形，黑色底白色文字，悬停位移 |
| 几何装饰 | 圆环、方块、十字、椭圆轨道 |
| 响应式 | 1020px、760px 两级主要断点 |

### 5.3 通用页面组件

- `header.jsp`：站点 Logo、导航、搜索入口、移动端折叠菜单。
- `footer.jsp`：版权与站点信息。
- 页面空状态：文章为空、留言为空时显示提示，不显示无意义分页。

---

## 6. 核心功能详细设计

## 6.1 首页情绪几何体

### 6.1.1 功能目标

首页右侧主视觉根据最近公开留言的整体氛围，在五种几何体之间切换，形成“情绪几何体”。

### 6.1.2 五种情绪与默认几何体

| 情绪 key | 标签 | 默认几何体 | 默认视觉参数 |
|---|---|---|---|
| `calm` | 平静 | 正立方体 `cube` | 强度 0.35，24 秒旋转，1.8 线宽，纯白面，单圆环 |
| `thinking` | 思考中 | 正二十面体 `icosahedron` | 强度 0.62，18 秒旋转，2.2 线宽，棋盘格面，轨道+刻度 |
| `lively` | 活跃 | 正八面体 `octahedron` | 强度 0.78，9 秒旋转，2.6 线宽，棋盘格面，圆环+卫星方块 |
| `warm` | 温暖 | 正十二面体 `dodecahedron` | 强度 0.58，22 秒旋转，2.0 线宽，纯白面，圆环+刻度 |
| `quiet` | 安静 | 正四面体 `tetrahedron` | 强度 0.28，40 秒旋转，1.4 线宽，纯黑面，底座+散点 |

### 6.1.3 状态字段

`blog_mood` 表保存当前站点情绪：

- `mood`：情绪 key
- `label`：中文标签
- `intensity`：强度 0.2–0.95
- `shape`：几何体
- `speed`：旋转周期秒数
- `line_weight`：线宽
- `fill_mode`：填充方式 `plain / gray / checker / wire / ink`
- `aux`：辅助元素，逗号分隔
- `accent_count`：辅助元素数量
- `source_count`：参与分析留言数
- `engine`：`default / local / ai`
- `update_time`：更新时间

### 6.1.4 分析触发时机

情绪重新分析发生在：

1. 访客新增公开留言后
2. 管理员隐藏留言后
3. 管理员重新公开留言后
4. 管理员删除留言后

每次分析最近 **10 条公开留言**（`status = 1`）。

无公开留言时，首页直接显示默认状态：

```text
mood = calm
label = 平静
shape = cube
```

### 6.1.5 AI 分析流程

```text
读取最近 10 条公开留言
        ↓
是否启用 AI 且调用成功？
        ├─ 是：请求 OpenAI 兼容接口
        │       ↓
        │  解析 JSON 参数
        │       ↓
        │  白名单校验与数值裁剪
        │       ↓
        │  engine = ai
        │
        └─ 否：本地关键词分析
                ↓
            engine = local
        ↓
写入 blog_mood
        ↓
首页读取并渲染
```

### 6.1.6 AI 输出格式

AI 只负责判断情绪与调整视觉参数，不返回 `shape`，几何体由 `mood` 按原本设计的固定映射决定：

| 情绪 | 几何体 |
|---|---|
| `calm` 平静 | `cube` 正立方体 |
| `thinking` 思考中 | `icosahedron` 正二十面体 |
| `lively` 活跃 | `octahedron` 正八面体 |
| `warm` 温暖 | `dodecahedron` 正十二面体 |
| `quiet` 安静 | `tetrahedron` 正四面体 |

AI 被要求只返回 JSON：

```json
{
  "mood": "thinking",
  "intensity": 0.62,
  "speed": 18,
  "lineWeight": 2.2,
  "fillMode": "checker",
  "aux": ["orbit", "ticks"],
  "accentCount": 3
}
```

服务端校验：

- `mood` 必须在五种情绪白名单中
- 几何体不再采用 AI 返回值，始终使用 `defaultMood(mood)` 中为该情绪定义的固定几何体；即使模型额外返回 `shape` 也会被忽略
- `fillMode` 必须在 `plain / gray / checker / wire / ink` 中
- `speed` 限制在 6–45
- `intensity` 限制在 0.2–0.95
- `lineWeight` 限制在 1.2–3.2
- `aux` 只接受 `ring / orbit / ticks / satellites / base / dots`，最多 4 个
- `accentCount` 限制在 0–6

任何一项不合法时，使用该情绪的默认参数或回退到本地分析。`MoodService.current()` 读取 `blog_mood` 时也会检查历史数据的 `shape` 是否与当前 `mood` 的固定映射一致，不一致会自动修正并写回数据库。

### 6.1.7 本地关键词回退

本地规则对每条留言按关键词出现次数计分，每个词每次加 1 分。

#### 思考中

```text
请问、怎么、如何、为什么、什么时候、学习、思考、卡住、问题、
疑惑、纠结、报错、求助、不懂、想问、教程、代码、bug、spring、
怎么办、吗？、吗?
```

每个问号额外加 0.25 分。

#### 活跃

```text
哈哈、好耶、太棒、厉害、酷、期待、更新、加油、支持、赞、
开心、快乐、棒、牛、喜欢、wow、cool、nice、great、awesome、
好看、漂亮
```

每个叹号额外加 0.15 分。

#### 温暖

```text
谢谢、感谢、祝福、祝、辛苦、温暖、欢迎、问候、喜欢、爱、
舒服、友好、幸会、hello、你好、嗨
```

#### 安静

```text
累、难过、失落、焦虑、迷茫、孤独、失败、糟糕、唉、失眠、
压力、烦、难受、崩溃、疲惫、伤心、低落、emo、sad、tired
```

- 所有关键词得分为 0：`calm`
- 同分优先级：`quiet > thinking > lively > warm`
- 本地强度：

```text
intensity = clamp(0.34 + 最高分 × 0.12, 0.34, 0.92)
```

### 6.1.8 Canvas 渲染设计

`blog.js` 中的 `initMoodScene()` 负责：

1. 从 `#moodScene` 的 `data-*` 属性读取情绪参数。
2. 使用 Canvas 2D 绘制多面体：
   - 顶点旋转
   - 透视投影
   - 面法线计算
   - 背面剔除
   - 深度排序
   - 面填充与边线绘制
3. 支持几何体：
   - `cube`
   - `tetrahedron`
   - `octahedron`
   - `icosahedron`
   - `dodecahedron`
4. 支持辅助元素：
   - `ring`：双椭圆环
   - `orbit`：反向轨道虚线
   - `ticks`：外围刻度
   - `satellites`：卫星方块
   - `base`：底座与阴影线
   - `dots`：环绕散点
5. 支持降级与可访问性：
   - Canvas 初始化失败时保留原 CSS 3D 立方体
   - `prefers-reduced-motion` 下渲染静态几何体
   - 页面隐藏时停止动画循环
   - Canvas 设置 `aria-hidden="true"`，状态文字由 DOM 提供

### 6.1.9 首页显示

舞台角落显示：

```text
MOOD / 01
今日情绪 · 平静
```

编号对应：

- 01 平静
- 02 思考中
- 03 活跃
- 04 温暖
- 05 安静

---

## 6.2 首页背景留言文字

### 6.2.1 功能目标

取消首页独立留言区块，将公开留言以**淡化纯文本**形式散布在整个首页背景中，作为页面背景文字循环横向滚动；鼠标悬停暂停并查看完整留言。

### 6.2.2 展示位置

背景层覆盖整个首页正文区域：

```text
背景层：.bg-danmaku-layer（绝对定位，覆盖整页背景）
        ↓
Hero 区域（背景透明）
        ↓
文章区域（背景透明）
        ↓
Footer（不透明，覆盖背景层）
```

层级关系：

- `.bg-danmaku-layer`：`z-index: 1`
- Hero 与文章 `.section`：`z-index: 2`，背景透明
- Footer：`z-index: 2`，不透明
- Header：`z-index: 100`，不透明

### 6.2.3 数据来源

`BlogMapper.selectOrbitMessages()` 查询所有公开留言：

```sql
select id, nickname, content, reply, status, create_time, reply_time
from blog_message
where status = 1
order by create_time desc, id desc
```

只展示公开留言，隐藏留言自动排除，不展示邮箱和个人网站。

### 6.2.4 文本设计

- 每条留言渲染为一个 `<span class="bg-danmaku-item">`
- 只显示留言文本内容，不显示卡片边框、阴影或按钮
- 使用原生 `title` 属性保存完整信息：

```text
昵称 · 完整留言内容
```

- 默认透明度 0.05–0.12，保持淡化
- 悬停时透明度提升到 0.72，并显示浏览器原生提示查看完整内容
- 使用 CSS transform 横向循环移动，从右向左经过页面
- 每条文字动画周期 28–52 秒，随机负延迟让首屏各条文字分散出现
- 悬停时暂停该条文字动画
- 文字单行显示，超出宽度省略

### 6.2.5 随机布局

`initBackgroundDanmaku()` 在页面加载后计算：

1. 背景层高度为 Footer 顶部位置减去 40px。
2. 每条留言分配随机字号 15–43px。
3. 随机字重 500 / 600 / 700 / 800。
4. 随机透明度 0.05–0.12。
5. 按留言数量竖向分带，避免全部堆叠在顶部。
6. 左右两列随机分布，边界自动收敛，避免超出页面。
7. 为每条文字设置动画时长与负延迟，使首屏随机分布并循环滚动。
8. 窗口尺寸变化时重新计算位置、字号与动画延迟。

### 6.2.6 悬停与交互

- 背景层整体 `pointer-events: none`
- 每条背景文字单独 `pointer-events: auto`
- Hero 与文章区域设置 `pointer-events: none`，让空白区域的悬停事件穿透到背景文字
- 可点击内容（链接、按钮、文章卡片、标题区）恢复 `pointer-events: auto`
- 悬停背景文字时无页面跳转，暂停动画并显示完整留言的浏览器原生提示

### 6.2.7 页面不展示提示文本

页面中不展示任何 AI Prompt、系统提示词或操作说明文本；背景留言层只包含留言本身。

### 6.2.8 实时更新

前端通过 `GET /api/home/messages` 获取最新公开留言与当前情绪状态：

- 首页加载后立即请求一次，之后每 2.5 秒轮询一次
- 页面隐藏时暂停轮询，恢复可见时立即请求
- 留言列表签名发生变化时，重建背景文字节点并重新布局
- 情绪签名发生变化时，更新 Canvas 几何体参数和“今日情绪”标签
- 留言板提交表单时写入 `localStorage` 事件，其他标签页可立即触发一次请求

---

## 6.3 留言模块与 AI 留言审查

- 前台保留公开留言板 `/guestbook`
- 访客无需登录即可提交留言
- 留言提交后先经过 AI 留言审查，通过后才写入数据库并公开展示
- 审核不允许的内容：
  - 色情、18+、性暗示、成人内容
  - 广告、推广、引流、刷单、诈骗、赌博、办证、贷款、售卖资源等
  - 疑似广告：联系方式（微信、QQ、手机号、二维码）、外部链接、明显推广话术或引流意图
- 审核结果分为 `normal / nsfw / ad / suspected_ad / other`，拒绝时回到留言板并提示原因
- AI 不可用、超时或返回格式异常时，回退到本地关键词与正则过滤
- 本地 NSFW 词库与广告词、联系方式、URL 规则同时作为 AI 模式的兜底，避免违规内容绕过
- 审核通过后写入 `blog_message`，触发情绪分析刷新，并进入首页背景文字与实时轮询
- 导航栏与页脚保留“留言板”入口
- 后台“留言管理”支持回复、公开/隐藏和删除

### 6.3.1 审查流程

```text
提交留言
   ↓
基础字段校验（昵称、内容、邮箱、网站长度）
   ↓
本地 NSFW 硬过滤
   ↓
AI 审查（OpenAI 兼容接口返回 JSON）
   ├─ AI 判定违规 → 拒绝并返回留言板提示
   ├─ AI 判定放行 → 再经过本地广告/疑似广告兜底规则
   └─ AI 失败/超时 → 回退本地关键词与正则过滤
   ↓
通过后写入 blog_message，刷新情绪，首页轮询更新
```

## 6.4 文章模块

### 6.4.1 文章列表

- 每页 6 篇公开文章。
- 支持关键词搜索：
  - 标题
  - 摘要
  - 正文
  - 标签
- 支持分类筛选。
- 支持分页。
- 显示分类、摘要、阅读时长、日期、阅读数。
- 无文章时显示“暂无文章 / CocktailSA. 还没有发布文章。”

### 6.4.2 文章详情

- Markdown 使用 CommonMark 渲染。
- 开启 HTML 转义，防止正文注入 HTML。
- 访问详情页时阅读数 `views + 1`。
- 显示上一篇、下一篇文章。
- 显示同分类相关文章。

### 6.4.3 阅读时长

`MarkdownUtil.readingTime()` 根据正文内容估算分钟数，用于文章卡片显示。

### 6.4.4 首页文章区

- 首页显示最新 6 篇已发布文章。
- 首页只展示已发布文章（`status = 1`）。
- 后台保留 `featured` 首页推荐字段，服务层已提供 `selectFeatured(3)` 查询能力，当前首页模板实际展示 `latest` 最新 6 篇，精选位可作为后续扩展。

---

## 6.5 关于页面

关于页展示 `blog_profile` 中的站点与博主资料：

- 站点名称
- 博主名称
- 标语
- 简介
- 邮箱（如填写）
- GitHub（如填写）
- 所在地（如填写）

---

## 6.6 后台管理

### 6.6.1 管理员登录

- 入口：`/admin/login`
- 账号信息存储于 `blog_admin`
- 密码使用 MD5 存放
- 登录成功后写入 Session：
  ```text
  session.attribute("admin") = AdminUser
  ```
- 退出登录调用 `session.invalidate()`

### 6.6.2 登录拦截

`AdminLoginInterceptor` 拦截：

```text
/admin/**
```

放行：

```text
/admin/login
```

未登录访问后台自动跳转登录页。

### 6.6.3 控制台

统计项：

- 文章总数
- 已发布文章数
- 留言总数
- 隐藏留言数
- 分类总数
- 总阅读数

同时展示最近文章和最近留言。

### 6.6.4 文章管理

- 列表分页：每页 8 篇
- 支持关键词、分类、状态筛选
- 支持新增、编辑、删除
- 支持草稿/发布
- 支持首页推荐
- 摘要为空时自动从正文生成
- 标签自动去重，支持中文逗号和空格转换

### 6.6.5 分类管理

- 支持新增、编辑、删除
- `slug` 仅允许小写字母、数字、连字符
- `slug` 唯一
- 分类下存在文章时禁止删除

### 6.6.6 留言管理

- 列表分页：每页 6 条
- 支持回复
- 支持公开/隐藏
- 支持删除
- 隐藏或删除留言后自动刷新站点情绪

### 6.6.7 站点资料

管理：

- 站点名称
- 博主名称
- 标语
- 简介
- 邮箱
- GitHub
- 所在地

更新时间直接覆盖 `blog_profile` 单行记录。

---

## 7. 数据库设计

数据库名：`blog`，字符集 `utf8mb4`，排序规则 `utf8mb4_general_ci`。

### 7.1 数据表总览

| 表名 | 说明 |
|---|---|
| `blog_admin` | 管理员账号 |
| `blog_category` | 文章分类 |
| `blog_post` | 博客文章 |
| `blog_message` | 公开留言与博主回复 |
| `blog_profile` | 站点资料，单行 |
| `blog_mood` | 首页情绪几何体状态，单行 |

### 7.2 blog_admin

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | int | 主键，自增 |
| `username` | varchar(50) | 用户名，唯一 |
| `password` | varchar(32) | MD5 密码 |
| `nickname` | varchar(50) | 显示昵称 |

初始数据：

```text
username = admin
nickname = CocktailSA.
```

开发环境初始密码见项目 README。

### 7.3 blog_category

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | int | 主键，自增 |
| `name` | varchar(50) | 分类名称 |
| `slug` | varchar(50) | 分类别名，唯一 |
| `description` | varchar(200) | 分类描述 |
| `sort_order` | int | 排序值 |

初始分类：

1. 设计 `design`
2. 技术 `tech`
3. 随笔 `notes`
4. 生活 `life`

### 7.4 blog_post

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | int | 主键，自增 |
| `title` | varchar(150) | 标题 |
| `summary` | varchar(300) | 摘要 |
| `content` | mediumtext | Markdown 正文 |
| `category_id` | int | 分类 ID |
| `tags` | varchar(120) | 标签，逗号分隔 |
| `featured` | tinyint | 是否首页推荐，0/1 |
| `status` | tinyint | 状态，0 草稿，1 发布 |
| `views` | int | 阅读数 |
| `create_time` | datetime | 创建时间 |
| `update_time` | datetime | 更新时间 |

索引：

- `idx_post_category(category_id)`
- `idx_post_status(status)`
- `idx_post_time(create_time)`

### 7.5 blog_message

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | int | 主键，自增 |
| `nickname` | varchar(50) | 昵称 |
| `email` | varchar(80) | 邮箱，仅后台可见 |
| `website` | varchar(120) | 个人网站 |
| `content` | varchar(1000) | 留言内容 |
| `reply` | varchar(1000) | 博主回复 |
| `status` | tinyint | 1 公开，0 隐藏 |
| `create_time` | datetime | 留言时间 |
| `reply_time` | datetime | 回复时间 |

索引：

- `idx_message_status(status)`
- `idx_message_time(create_time)`

### 7.6 blog_profile

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | int | 固定为 1 |
| `site_name` | varchar(50) | 站点名称 |
| `owner_name` | varchar(50) | 博主名称 |
| `tagline` | varchar(150) | 标语 |
| `bio` | varchar(500) | 简介 |
| `email` | varchar(100) | 邮箱 |
| `github` | varchar(150) | GitHub |
| `location` | varchar(100) | 所在地 |

初始数据：

```text
site_name = CocktailSA.
owner_name = CocktailSA.
tagline = 记录与思考
bio = CocktailSA. 的个人博客。
```

### 7.7 blog_mood

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | int | 固定为 1 |
| `mood` | varchar(20) | 情绪 key |
| `label` | varchar(20) | 中文标签 |
| `intensity` | decimal(4,2) | 强度 |
| `shape` | varchar(20) | 几何体 |
| `speed` | int | 旋转周期秒数 |
| `line_weight` | decimal(4,2) | 线宽 |
| `fill_mode` | varchar(20) | 填充模式 |
| `aux` | varchar(120) | 辅助元素列表 |
| `accent_count` | int | 辅助元素数量 |
| `source_count` | int | 分析留言数量 |
| `engine` | varchar(20) | default / local / ai |
| `update_time` | datetime | 更新时间 |

初始状态：

```text
mood = calm
label = 平静
shape = cube
source_count = 0
engine = default
```

### 7.8 表关系

```text
blog_category 1 ───── N blog_post
blog_admin    独立表，无外键
blog_message  独立表，无外键
blog_profile  单行配置表
blog_mood     单行状态表
```

项目未使用数据库外键约束，关联关系由业务层和 SQL 保证。

---

## 8. 后端类与接口设计

### 8.1 包结构

```text
controller
├─ before.BlogController
└─ admin.AdminController
service
├─ before.BlogService / BlogServiceImpl
├─ before.MoodService / MoodServiceImpl
├─ before.MessageModerationService / MessageModerationServiceImpl
└─ admin.AdminService / AdminServiceImpl
dao
├─ before.BlogMapper
└─ admin.AdminMapper
model
├─ before.Category / Message / ModerationResult / Mood / PageResult / Post / Profile
└─ admin.AdminUser
interceptor
└─ AdminLoginInterceptor
util
├─ AiHttpUtil
├─ MarkdownUtil
└─ MD5Util
```

### 8.2 前台路由

| 方法 | 路径 | 功能 |
|---|---|---|
| GET | `/`、`/index` | 首页 |
| GET | `/posts` | 文章列表、搜索、分类、分页 |
| GET | `/post/{id}` | 文章详情 |
| GET | `/guestbook` | 留言板 |
| POST | `/guestbook/add` | 新增留言 |
| GET | `/api/home/messages` | 首页实时留言与情绪接口 |
| GET | `/about` | 关于页 |

### 8.3 后台路由

| 方法 | 路径 | 功能 |
|---|---|---|
| GET | `/admin/login` | 登录页 |
| POST | `/admin/login` | 登录提交 |
| GET | `/admin/logout` | 退出 |
| GET | `/admin`、`/admin/`、`/admin/index` | 控制台 |
| GET | `/admin/posts` | 文章列表 |
| GET | `/admin/post/new` | 新建文章 |
| GET | `/admin/post/edit/{id}` | 编辑文章 |
| POST | `/admin/post/save` | 保存文章 |
| POST | `/admin/post/delete/{id}` | 删除文章 |
| GET | `/admin/categories` | 分类管理 |
| POST | `/admin/category/save` | 保存分类 |
| POST | `/admin/category/delete/{id}` | 删除分类 |
| GET | `/admin/messages` | 留言管理 |
| POST | `/admin/message/reply` | 回复留言 |
| POST | `/admin/message/status` | 公开/隐藏留言 |
| POST | `/admin/message/delete/{id}` | 删除留言 |
| GET | `/admin/profile` | 站点资料 |
| POST | `/admin/profile` | 保存站点资料 |

### 8.4 Mapper 关键操作

`BlogMapper`：

- `selectProfile`
- `selectCategories`
- `selectPosts` / `countPosts`
- `selectFeatured` / `selectLatest`
- `selectPostById`
- `incrementViews`
- `selectPrevPost` / `selectNextPost`
- `selectRelated`
- `selectStats`
- `selectMessages` / `countMessages`
- `selectRecentMessages`
- `insertMessage`
- `selectMood` / `upsertMood`
- `selectMoodMessages`
- `selectOrbitMessages`

`AdminMapper`：

- `login`
- `selectDashboardStats`
- 文章 CRUD
- 分类 CRUD
- 留言查询、回复、状态更新、删除
- 站点资料查询与更新

---

## 9. 前端实现设计

### 9.1 CSS 组织

`static/css/blog.css` 包含：

- CSS 变量：颜色、字体、最大宽度
- 全局重置
- 顶部导航
- Hero 与 3D 立方体
- 情绪 Canvas 舞台
- 背景留言文字
- 文章卡片
- 文章列表与侧栏
- 关于页
- 后台页面
- 响应式断点
- 动画关键帧

### 9.2 JavaScript 功能

`static/js/blog.js` 包含：

| 函数 | 功能 |
|---|---|
| 导航切换 | 移动端菜单展开/折叠 |
| `reveal` | IntersectionObserver 入场动画 |
| `initMoodScene` | Canvas 情绪多面体渲染 |
| `initBackgroundDanmaku` | 首页背景留言文字随机位置、字号与滚动布局 |
| 表单确认 | `data-confirm` 表单提交前确认 |

### 9.3 状态与降级

- `.js` 类由脚本添加到 `<html>`，无 JavaScript 时页面保持可见。
- Canvas 初始化失败时不添加 `mood-ready`，保留 CSS 3D 立方体。
- 背景留言层在 `.js` 存在时显示，由脚本计算整页随机位置和字号；未启用 JavaScript 时背景留言层不显示。
- `prefers-reduced-motion` 下停止几何动画。
- 页面切到后台时暂停 Canvas 动画。

---

## 10. AI 分析配置设计

### 10.1 配置文件

`src/main/resources/config/ai.properties`：

```properties
ai.enabled=false
ai.endpoint=https://api.deepseek.com/chat/completions
ai.api-key=
ai.model=deepseek-chat
ai.timeout-seconds=12
```

### 10.2 环境变量覆盖

支持以下环境变量覆盖配置文件：

| 环境变量 | 说明 |
|---|---|
| `AI_ENABLED` | `true` 开启 AI 分析 |
| `AI_ENDPOINT` | OpenAI 兼容接口完整地址 |
| `AI_API_KEY` | API Key |
| `AI_MODEL` | 模型名称 |

推荐使用 Tomcat `bin/setenv.sh` 配置，避免 Key 写入 WAR：

```bash
export AI_ENABLED=true
export AI_ENDPOINT=https://api.deepseek.com/chat/completions
export AI_API_KEY=sk-你的密钥
export AI_MODEL=deepseek-chat
```

### 10.3 AI 调用封装与审核

- `AiHttpUtil` 统一封装 OpenAI 兼容的 `chat/completions` 请求，供情绪分析和留言审查共用
- `ai.endpoint` 支持填写完整地址或基础地址：
  - `https://api.deepseek.com` 自动补全为 `https://api.deepseek.com/chat/completions`
  - `https://api.deepseek.com/v1` 自动补全为 `https://api.deepseek.com/v1/chat/completions`
- 留言审查使用与服务端相同的 `ai.enabled`、`ai.endpoint`、`ai.api-key`、`ai.model`、`ai.timeout-seconds` 配置
- 留言审查的 AI 输出为：
  ```json
  {"allowed": true, "category": "normal", "reason": "正常留言"}
  ```
- 服务端对 `allowed`、`category` 和 `reason` 做校验与长度裁剪；异常时自动回退本地规则

### 10.3 请求格式

```json
{
  "model": "deepseek-chat",
  "temperature": 0.2,
  "max_tokens": 300,
  "messages": [
    {
      "role": "system",
      "content": "情绪氛围分析器提示词"
    },
    {
      "role": "user",
      "content": "公开留言列表"
    }
  ]
}
```

### 10.4 失败处理

- 请求超时：回退本地关键词分析。
- HTTP 非 2xx：回退本地分析。
- 返回内容没有合法 JSON：回退本地分析。
- JSON 中 `mood` 不在白名单：回退本地分析。
- 单个字段非法：使用该字段默认值。
- AI 分析失败不能阻断留言提交。

---

## 11. 安全与异常处理

### 11.1 输入校验

- 昵称、留言内容、标题、分类名称、资料字段均有长度限制。
- 邮箱格式服务端校验。
- 分类 `slug` 使用正则 `^[a-z0-9-]+$`。
- 文章标题、正文非空校验。
- 留言状态只接受 0/1。

### 11.2 输出转义

- JSP 文本输出使用 `<c:out>`。
- 属性输出使用 `fn:escapeXml`。
- Markdown 渲染开启 HTML 转义。
- 留言内容、回复内容不直接拼接为 HTML。

### 11.3 SQL 注入

- 所有 SQL 使用 MyBatis `#{}` 参数绑定。
- 未使用 `${}` 拼接用户输入。

### 11.4 登录与权限

- `AdminLoginInterceptor` 保护 `/admin/**`。
- 管理员登录态存于 Session。
- 退出登录调用 `session.invalidate()`。

### 11.5 当前安全改进项

- 密码目前使用 MD5 存储，建议升级为 BCrypt 或 PBKDF2。
- 后台 POST 表单暂无 CSRF Token。
- 源码中不应保存真实 API Key。
- 生产环境应修改默认管理员密码。
- 建议通过环境变量或 Tomcat `setenv.sh` 提供 AI Key。

---

## 12. 部署与运行

### 12.1 环境要求

- JDK 17
- Maven 3.9+
- MySQL 8.x
- Tomcat 10.1.x

### 12.2 初始化数据库

```bash
mysql -h127.0.0.1 -uroot -proot < sql/blog.sql
```

注意：`sql/blog.sql` 会执行 `DROP DATABASE IF EXISTS blog` 并重建数据库，仅适用于初始化或测试环境。

### 12.3 修改数据库连接

`src/main/resources/config/jdbc.properties`：

```properties
jdbc.url=jdbc:mysql://localhost:3306/blog?useUnicode=true&characterEncoding=UTF-8&allowMultiQueries=true&serverTimezone=GMT%2B8&useSSL=false&allowPublicKeyRetrieval=true
jdbc.username=root
jdbc.password=root
```

支持通过环境变量 `DB_HOST` 覆盖主机名。

### 12.4 构建

```bash
mvn clean package
```

产物：

```text
target/blog.war
```

### 12.5 部署

```bash
cp target/blog.war /path/to/tomcat/webapps/blog.war
```

启动 Tomcat 10.1 后访问：

```text
前台：http://localhost:8080/blog/
后台：http://localhost:8080/blog/admin/login
```

### 12.6 首次后台登录

- 用户名：`admin`
- 初始密码：`123456`
- 登录后可在“站点资料”和“文章管理”中初始化内容。

---

## 13. 测试与验证记录

### 13.1 构建与运行

- `mvn -q -DskipTests package` 构建成功。
- 部署到 Tomcat 10.1.62 后首页返回 HTTP 200。
- 根路径、文章、留言板、关于页和后台页面可访问。

### 13.2 情绪几何体

- 无留言时状态为 `calm / cube / 平静`。
- 新增“请问怎么学习 Spring，卡住了？”后本地分析为 `thinking / icosahedron`。
- 管理员删除测试留言后恢复 `calm / cube`。
- 五种几何体均完成截图检查。
- 模拟 OpenAI 兼容接口时，结果写入 `engine = ai`。
- AI 不可用时自动回退 `engine = local`。
- 移动端布局检查通过。

### 13.3 背景留言文字

- 首页全页背景以淡化纯文本展示所有公开留言。
- 每条留言随机字号、随机分布并横向循环滚动。
- 悬停时暂停动画、文字加深并可查看完整留言标题提示。
- 留言板提交后，首页通过 `/api/home/messages` 轮询接口更新背景文字与情绪几何体。
- 桌面端与移动端均正常显示。

### 13.4 其他

- 后台修改留言状态后首页背景留言文字实时反映数据库状态。
- 管理员隐藏留言后不会出现在前台列表和首页动态中。
- 分类有关联文章时无法删除。
- 文章阅读数在详情访问时递增。

---

## 14. 已知限制与后续扩展

### 14.1 当前限制

1. 首页背景留言一次性读取所有公开留言；留言数量很大时背景文字密度会增加，后续可考虑抽样或限制数量。
2. AI 分析在新增留言请求中同步执行，超时时间默认 12 秒；高并发场景可改为异步任务。
3. 当前情绪分析固定为 5 种情绪与 5 种几何体。
4. 后台密码为 MD5，且暂无 CSRF 防护。
5. 后台没有文章富文本编辑器，正文使用 Markdown 文本域。
6. 没有图片上传和文章封面管理。
7. 没有留言频率限制或验证码，公开留言可能被批量提交。
8. 站点资料为单行配置，不支持多用户。

### 14.2 可扩展方向

- 扩展到更多情绪与复合几何体。
- 增加情绪历史记录表和后台情绪趋势图。
- 为首页情绪几何体增加后台预览页面。
- 增加文章封面几何图案自动生成。
- 增加留言验证码、频率限制和敏感词过滤。
- 增加 AI 辅助写作、留言回复草稿和文章问答。
- 增加移动端 PWA、离线缓存或部署说明。

---

## 15. 项目文件清单

```text
personalBlog
├── pom.xml
├── README.md
├── sql
│   └── blog.sql
└── src
    └── main
        ├── java
        │   ├── controller
        │   │   ├── before/BlogController.java
        │   │   └── admin/AdminController.java
        │   ├── dao
        │   │   ├── before/BlogMapper.java
        │   │   └── admin/AdminMapper.java
        │   ├── model
        │   │   ├── before/{Category,Message,Mood,PageResult,Post,Profile}.java
        │   │   └── admin/AdminUser.java
        │   ├── service
        │   │   ├── before/{BlogService,BlogServiceImpl,MoodService,MoodServiceImpl}.java
        │   │   └── admin/{AdminService,AdminServiceImpl}.java
        │   ├── interceptor/AdminLoginInterceptor.java
        │   └── util/{MarkdownUtil,MD5Util}.java
        ├── resources
        │   ├── config
        │   │   ├── applicationContext.xml
        │   │   ├── springmvc.xml
        │   │   ├── mybatis-config.xml
        │   │   ├── jdbc.properties
        │   │   └── ai.properties
        │   ├── dao
        │   │   ├── before/BlogMapper.xml
        │   │   └── admin/AdminMapper.xml
        │   └── log4j.properties
        └── webapp
            ├── WEB-INF
            │   ├── web.xml
            │   └── pages
            │       ├── before
            │       │   ├── header.jsp
            │       │   ├── footer.jsp
            │       │   ├── index.jsp
            │       │   ├── guestbook.jsp
            │       │   ├── posts.jsp
            │       │   ├── post.jsp
            │       │   └── about.jsp
            │       └── admin
            │           ├── login.jsp
            │           ├── nav.jsp
            │           ├── dashboard.jsp
            │           ├── posts.jsp
            │           ├── postForm.jsp
            │           ├── categories.jsp
            │           ├── messages.jsp
            │           └── profile.jsp
            └── static
                ├── css/blog.css
                ├── js/blog.js
                └── images/favicon.svg
```

---

## 16. 总结

CocktailSA. 个人博客采用 SSM 服务端渲染架构，围绕“个人主页 + 公开留言 + 文章管理”构建，具备完整的文章、分类、留言、站点资料后台管理能力。首页通过 Canvas 情绪几何体与全页淡化背景留言文字形成黑白立体几何风格展示，同时保留本地回退、无 JavaScript 降级和移动端适配。整体结构清晰，便于后续继续扩展 AI 写作、留言审核、情绪历史和多形态几何体等功能。
