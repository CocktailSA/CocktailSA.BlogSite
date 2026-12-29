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
    <title>文章 · <c:out value="${profile.siteName}"/></title>
    <link rel="icon" href="static/images/favicon.svg" type="image/svg+xml">
    <link rel="stylesheet" href="static/css/blog.css?v=20261228-4">
    <script src="static/js/blog.js?v=20261228-4" defer></script>
</head>
<body>
<jsp:include page="header.jsp"/>

<section class="page-hero">
    <div class="page-hero-inner">
        <div>
            <div class="page-kicker">ARCHIVE / 文章</div>
            <h1 class="page-title">文章</h1>
            <p class="page-desc">CocktailSA. 的文章列表。按分类浏览，或使用关键词搜索。</p>
        </div>
        <div class="page-count">共 ${page.totalCount} 篇</div>
    </div>
</section>

<div class="layout">
    <main>
        <form class="filter-bar" action="${ctx}/posts" method="get">
            <input class="filter-input" type="text" name="keyword" value="${fn:escapeXml(keyword)}" placeholder="搜索标题、摘要、正文或标签">
            <c:if test="${not empty categoryId}">
                <input type="hidden" name="category" value="${categoryId}">
            </c:if>
            <button class="btn btn-sm" type="submit">搜索 →</button>
            <c:if test="${not empty keyword or not empty categoryId}">
                <a class="btn btn-sm btn-light" href="${ctx}/posts">重置</a>
            </c:if>
        </form>

        <div class="chips">
            <a class="chip ${empty categoryId ? 'active' : ''}" href="${ctx}/posts">全部</a>
            <c:forEach items="${categories}" var="category">
                <a class="chip ${categoryId == category.id ? 'active' : ''}" href="${ctx}/posts?category=${category.id}">
                    <c:out value="${category.name}"/> (${category.postCount})
                </a>
            </c:forEach>
        </div>

        <c:if test="${not empty keyword or not empty activeCategory}">
            <p class="page-desc" style="margin:0 0 22px;">
                <c:if test="${not empty keyword}">关键词：“<c:out value="${keyword}"/>” </c:if>
                <c:if test="${not empty activeCategory}">分类：“<c:out value="${activeCategory.name}"/>” </c:if>
                匹配 ${page.totalCount} 篇文章
            </p>
        </c:if>

        <c:forEach items="${posts}" var="post">
            <article class="post-list-item reveal">
                <a class="post-visual v${post.id % 4 + 1}" href="${ctx}/post/${post.id}">
                    <span class="visual-num"><c:if test="${post.id < 10}">0</c:if>${post.id}</span>
                </a>
                <div class="post-list-body">
                    <div class="post-cat">
                        <a href="${ctx}/posts?category=${post.categoryId}"><c:out value="${post.categoryName}"/></a>
                        <span>${post.readingTime} MIN</span>
                    </div>
                    <h2 class="post-title"><a href="${ctx}/post/${post.id}"><c:out value="${post.title}"/></a></h2>
                    <p class="post-summary"><c:out value="${post.summary}"/></p>
                    <div class="post-meta">
                        <span><fmt:formatDate value="${post.createTime}" pattern="yyyy.MM.dd"/> · ${post.views} 阅读</span>
                        <a class="post-arrow" href="${ctx}/post/${post.id}">阅读全文 →</a>
                    </div>
                </div>
            </article>
        </c:forEach>

        <c:if test="${empty posts}">
            <c:choose>
                <c:when test="${empty keyword and empty categoryId}">
                    <div class="empty-state">
                        <strong>暂无文章</strong>
                        CocktailSA. 还没有发布文章。
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="empty-state">
                        <strong>没有找到文章</strong>
                        换一个关键词或分类试试。
                    </div>
                </c:otherwise>
            </c:choose>
        </c:if>

        <c:if test="${page.totalCount > 0}">
        <div class="pagination">
            <c:url var="prevUrl" value="/posts">
                <c:param name="currentPage" value="${page.previousPage}"/>
                <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                <c:if test="${not empty categoryId}"><c:param name="category" value="${categoryId}"/></c:if>
            </c:url>
            <c:choose>
                <c:when test="${page.hasPrevious}">
                    <a class="page-link" href="${prevUrl}">← 上一页</a>
                </c:when>
                <c:otherwise>
                    <span class="page-link disabled">← 上一页</span>
                </c:otherwise>
            </c:choose>

            <c:forEach begin="1" end="${page.totalPage}" var="p">
                <c:url var="pageUrl" value="/posts">
                    <c:param name="currentPage" value="${p}"/>
                    <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                    <c:if test="${not empty categoryId}"><c:param name="category" value="${categoryId}"/></c:if>
                </c:url>
                <c:choose>
                    <c:when test="${p == page.currentPage}">
                        <span class="page-link active">${p}</span>
                    </c:when>
                    <c:otherwise>
                        <a class="page-link" href="${pageUrl}">${p}</a>
                    </c:otherwise>
                </c:choose>
            </c:forEach>

            <c:url var="nextUrl" value="/posts">
                <c:param name="currentPage" value="${page.nextPage}"/>
                <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                <c:if test="${not empty categoryId}"><c:param name="category" value="${categoryId}"/></c:if>
            </c:url>
            <c:choose>
                <c:when test="${page.hasNext}">
                    <a class="page-link" href="${nextUrl}">下一页 →</a>
                </c:when>
                <c:otherwise>
                    <span class="page-link disabled">下一页 →</span>
                </c:otherwise>
            </c:choose>
        </div>
        </c:if>
    </main>

    <aside class="sidebar">
        <div class="side-profile">
            <div class="side-title"><span>About</span><span>01</span></div>
            <h3><c:out value="${profile.ownerName}"/></h3>
            <p><c:out value="${profile.bio}"/></p>
            <a class="btn btn-light btn-sm" href="${ctx}/about">了解更多 →</a>
        </div>
        <div class="side-block">
            <div class="side-title"><span>Categories</span><span>02</span></div>
            <div class="cat-list">
                <a href="${ctx}/posts" class="${empty categoryId ? 'active' : ''}">
                    <span>全部文章</span><span>${stats.post_count}</span>
                </a>
                <c:forEach items="${categories}" var="category">
                    <a href="${ctx}/posts?category=${category.id}" class="${categoryId == category.id ? 'active' : ''}">
                        <span><c:out value="${category.name}"/></span><span>${category.postCount}</span>
                    </a>
                </c:forEach>
            </div>
        </div>
        <div class="side-block">
            <div class="side-title"><span>Recent</span><span>03</span></div>
            <c:forEach items="${recentPosts}" var="recent">
                <a class="side-recent-item" href="${ctx}/post/${recent.id}">
                    <strong><c:out value="${recent.title}"/></strong>
                    <span><fmt:formatDate value="${recent.createTime}" pattern="yyyy.MM.dd"/></span>
                </a>
            </c:forEach>
            <c:if test="${empty recentPosts}">
                <p class="side-empty">暂无文章</p>
            </c:if>
        </div>
    </aside>
</div>

<jsp:include page="footer.jsp"/>
</body>
</html>
