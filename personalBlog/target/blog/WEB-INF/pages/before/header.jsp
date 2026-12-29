<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" scope="request"/>
<c:set var="uri" value="${pageContext.request.requestURI}" scope="request"/>
<c:set var="isHome" value="${uri == ctx or fn:endsWith(uri, '/') or fn:endsWith(uri, '/index')}" scope="request"/>
<c:set var="isPosts" value="${fn:contains(uri, '/posts') or fn:contains(uri, '/post/')}" scope="request"/>
<c:set var="isGuest" value="${fn:contains(uri, '/guestbook')}" scope="request"/>
<c:set var="isAbout" value="${fn:contains(uri, '/about')}" scope="request"/>
<header class="site-header">
    <div class="header-inner">
        <a class="brand" href="${ctx}/">
            <span class="brand-mark">C</span>
            <span class="brand-text">
                <c:out value="${empty profile.siteName ? 'CocktailSA.' : profile.siteName}"/>
                <small>BLOG</small>
            </span>
        </a>
        <button class="nav-toggle" id="navToggle" type="button" aria-label="打开导航" aria-expanded="false">
            <span></span>
            <span></span>
            <span></span>
        </button>
        <nav class="nav" id="siteNav">
            <a href="${ctx}/" class="${isHome ? 'active' : ''}">首页</a>
            <a href="${ctx}/posts" class="${isPosts ? 'active' : ''}">文章</a>
            <a href="${ctx}/guestbook" class="${isGuest ? 'active' : ''}">留言板</a>
            <a href="${ctx}/about" class="${isAbout ? 'active' : ''}">关于</a>
        </nav>
        <form class="header-search" action="${ctx}/posts" method="get">
            <input type="text" name="keyword" placeholder="搜索文章" value="${fn:escapeXml(keyword)}">
            <button type="submit" aria-label="搜索">→</button>
        </form>
    </div>
</header>
