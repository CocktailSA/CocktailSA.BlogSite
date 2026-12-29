<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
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
    <title>关于 · <c:out value="${profile.siteName}"/></title>
    <link rel="icon" href="static/images/favicon.svg" type="image/svg+xml">
    <link rel="stylesheet" href="static/css/blog.css?v=20261228-4">
    <script src="static/js/blog.js?v=20261228-4" defer></script>
</head>
<body>
<jsp:include page="header.jsp"/>

<section class="page-hero">
    <div class="page-hero-inner">
        <div>
            <div class="page-kicker">ABOUT / 关于</div>
            <h1 class="page-title">关于</h1>
            <p class="page-desc">关于 CocktailSA.。</p>
        </div>
        <div class="page-count">EST. 2026</div>
    </div>
</section>

<div class="about-grid">
    <div class="about-copy">
        <h2>你好，我是 <c:out value="${profile.ownerName}"/>。</h2>
        <p><c:out value="${profile.bio}"/></p>
        <p>这里会记录一些文章与想法。</p>

        <c:if test="${not empty profile.location or not empty profile.email or not empty profile.github}">
            <div class="about-facts">
                <c:if test="${not empty profile.location}">
                    <div class="fact">
                        <span>Location</span>
                        <strong><c:out value="${profile.location}"/></strong>
                    </div>
                </c:if>
                <c:if test="${not empty profile.email}">
                    <div class="fact">
                        <span>Email</span>
                        <strong><c:out value="${profile.email}"/></strong>
                    </div>
                </c:if>
                <c:if test="${not empty profile.github}">
                    <div class="fact">
                        <span>GitHub</span>
                        <strong><c:out value="${profile.github}"/></strong>
                    </div>
                </c:if>
            </div>
        </c:if>

        <div class="hero-actions" style="margin-top:28px;">
            <a class="btn" href="${ctx}/posts">查看文章 →</a>
        </div>
    </div>

    <div class="about-portrait">
        <div class="about-monogram">C</div>
        <span class="portrait-tag">COCKTAILSA.</span>
    </div>
</div>

<jsp:include page="footer.jsp"/>
</body>
</html>
