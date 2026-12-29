<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%
    String path = request.getContextPath();
    String basePath = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort() + path + "/";
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <base href="<%=basePath%>">
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${profile.siteName}"/></title>
    <meta name="description" content="CocktailSA. 的个人博客">
    <link rel="icon" href="static/images/favicon.svg" type="image/svg+xml">
    <link rel="stylesheet" href="static/css/blog.css?v=20261228-4">
    <script src="static/js/blog.js?v=20261228-4" defer></script>
</head>
<body class="page-home">
<div class="bg-danmaku-layer" id="bgDanmaku" aria-hidden="true">
    <c:forEach items="${orbitMessages}" var="message">
        <span class="bg-danmaku-item" title="${fn:escapeXml(message.nickname)} · ${fn:escapeXml(message.content)}"><c:out value="${message.content}"/></span>
    </c:forEach>
</div>
<jsp:include page="header.jsp"/>

<section class="hero">
    <div class="hero-inner">
        <div class="hero-copy reveal">
            <div class="hero-kicker">COCKTAILSA. / 2026</div>
            <h1 class="hero-title">
                Cocktail<br>
                <span class="outline">SA.</span>
            </h1>
            <p class="hero-desc">欢迎来到 CocktailSA. 的个人博客。</p>
            <div class="hero-actions">
                <a class="btn" href="${ctx}/posts">查看文章 →</a>
            </div>
        </div>
        <div class="hero-stage reveal">
            <c:set var="moodIndex" value="01"/>
            <c:choose>
                <c:when test="${mood.mood == 'thinking'}"><c:set var="moodIndex" value="02"/></c:when>
                <c:when test="${mood.mood == 'lively'}"><c:set var="moodIndex" value="03"/></c:when>
                <c:when test="${mood.mood == 'warm'}"><c:set var="moodIndex" value="04"/></c:when>
                <c:when test="${mood.mood == 'quiet'}"><c:set var="moodIndex" value="05"/></c:when>
            </c:choose>
            <div class="cube-scene" id="moodScene"
                 data-mood="${mood.mood}"
                 data-shape="${mood.shape}"
                 data-speed="${mood.speed}"
                 data-line="${mood.lineWeight}"
                 data-fill="${mood.fillMode}"
                 data-aux="${mood.aux}"
                 data-accent="${mood.accentCount}"
                 data-intensity="${mood.intensity}">
                <canvas class="mood-canvas" id="moodCanvas" aria-hidden="true"></canvas>
                <div class="cube">
                    <div class="cube-face cube-front"></div>
                    <div class="cube-face cube-back"></div>
                    <div class="cube-face cube-right"></div>
                    <div class="cube-face cube-left"></div>
                    <div class="cube-face cube-top"></div>
                    <div class="cube-face cube-bottom"></div>
                </div>
            </div>
            <div class="stage-label top">MOOD / ${moodIndex}</div>
            <div class="stage-label bottom">今日情绪 · <c:out value="${mood.label}"/></div>
            <div class="geo-ring"></div>
            <div class="geo-square"></div>
            <div class="geo-square light"></div>
            <div class="geo-plus"></div>
        </div>
    </div>
</section>

<section class="section">
    <div class="section-inner">
        <div class="section-head">
            <div>
                <div class="section-label">02 / ARTICLES</div>
                <h2 class="section-title">文章</h2>
                <p class="section-desc">CocktailSA. 发布的所有文章。</p>
            </div>
        </div>
        <c:choose>
            <c:when test="${not empty latest}">
                <div class="post-grid">
                    <c:forEach items="${latest}" var="post">
                        <article class="post-card reveal">
                            <a class="post-visual v${post.id % 4 + 1}" href="${ctx}/post/${post.id}">
                                <span class="visual-num"><c:if test="${post.id < 10}">0</c:if>${post.id}</span>
                            </a>
                            <div class="post-card-body">
                                <div class="post-cat">
                                    <a href="${ctx}/posts?category=${post.categoryId}"><c:out value="${post.categoryName}"/></a>
                                    <span>${post.readingTime} MIN</span>
                                </div>
                                <h3 class="post-title"><a href="${ctx}/post/${post.id}"><c:out value="${post.title}"/></a></h3>
                                <p class="post-summary"><c:out value="${post.summary}"/></p>
                                <div class="post-meta">
                                    <span><fmt:formatDate value="${post.createTime}" pattern="yyyy.MM.dd"/></span>
                                    <span>${post.views} 阅读 <span class="post-arrow">→</span></span>
                                </div>
                            </div>
                        </article>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div class="empty-state">
                    <strong>暂无文章</strong>
                    CocktailSA. 还没有发布文章。
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</section>

<jsp:include page="footer.jsp"/>
</body>
</html>
