<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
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
    <title><c:out value="${post.title}"/> · <c:out value="${profile.siteName}"/></title>
    <meta name="description" content="<c:out value="${post.summary}"/>">
    <link rel="icon" href="static/images/favicon.svg" type="image/svg+xml">
    <link rel="stylesheet" href="static/css/blog.css?v=20261228-4">
    <script src="static/js/blog.js?v=20261228-4" defer></script>
</head>
<body>
<jsp:include page="header.jsp"/>

<section class="post-detail-hero">
    <div class="post-detail-head">
        <div class="page-kicker">ARTICLE / NO. <c:if test="${post.id < 10}">0</c:if>${post.id}</div>
        <h1 class="post-detail-title"><c:out value="${post.title}"/></h1>
        <div class="post-detail-meta">
            <span><fmt:formatDate value="${post.createTime}" pattern="yyyy.MM.dd"/></span>
            <span><c:out value="${post.categoryName}"/></span>
            <span>${post.readingTime} MIN READ</span>
            <span>${post.views} VIEWS</span>
        </div>
    </div>
</section>

<div class="post-visual post-cover v${post.id % 4 + 1}">
    <span class="visual-num"><c:if test="${post.id < 10}">0</c:if>${post.id}</span>
</div>

<div class="post-content-wrap">
    <article class="prose">
        <c:out value="${post.contentHtml}" escapeXml="false"/>
    </article>

    <c:if test="${not empty post.tags}">
        <div class="post-tags">
            <c:forTokens items="${post.tags}" delims="," var="tag">
                <span class="tag"><c:out value="${tag}"/></span>
            </c:forTokens>
        </div>
    </c:if>

    <div class="post-nav">
        <c:choose>
            <c:when test="${not empty prevPost}">
                <a class="post-nav-item prev" href="${ctx}/post/${prevPost.id}">
                    <span class="post-nav-label">← 上一篇</span>
                    <strong><c:out value="${prevPost.title}"/></strong>
                </a>
            </c:when>
            <c:otherwise>
                <span class="post-nav-empty">已经是第一篇</span>
            </c:otherwise>
        </c:choose>
        <c:choose>
            <c:when test="${not empty nextPost}">
                <a class="post-nav-item next" href="${ctx}/post/${nextPost.id}">
                    <span class="post-nav-label">下一篇 →</span>
                    <strong><c:out value="${nextPost.title}"/></strong>
                </a>
            </c:when>
            <c:otherwise>
                <span class="post-nav-empty">已经是最后一篇</span>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<c:if test="${not empty related}">
    <section class="section section-dark">
        <div class="section-inner">
            <div class="section-head">
                <div>
                    <div class="section-label">RELATED / 延伸阅读</div>
                    <h2 class="section-title">相关文章</h2>
                </div>
                <a class="btn btn-light" href="${ctx}/posts">全部文章 →</a>
            </div>
            <div class="post-grid">
                <c:forEach items="${related}" var="item">
                    <article class="post-card">
                        <a class="post-visual v${item.id % 4 + 1}" href="${ctx}/post/${item.id}">
                            <span class="visual-num"><c:if test="${item.id < 10}">0</c:if>${item.id}</span>
                        </a>
                        <div class="post-card-body">
                            <div class="post-cat">
                                <a href="${ctx}/posts?category=${item.categoryId}"><c:out value="${item.categoryName}"/></a>
                                <span>${item.readingTime} MIN</span>
                            </div>
                            <h3 class="post-title"><a href="${ctx}/post/${item.id}"><c:out value="${item.title}"/></a></h3>
                            <p class="post-summary"><c:out value="${item.summary}"/></p>
                            <div class="post-meta">
                                <span><fmt:formatDate value="${item.createTime}" pattern="yyyy.MM.dd"/></span>
                                <span>${item.views} 阅读 <span class="post-arrow">→</span></span>
                            </div>
                        </div>
                    </article>
                </c:forEach>
            </div>
        </div>
    </section>
</c:if>

<jsp:include page="footer.jsp"/>
</body>
</html>
