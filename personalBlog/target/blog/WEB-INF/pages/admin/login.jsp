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
    <title>后台登录 · CocktailSA.</title>
    <link rel="icon" href="static/images/favicon.svg" type="image/svg+xml">
    <link rel="stylesheet" href="static/css/blog.css?v=20261228-4">
</head>
<body class="admin-login-body">
<div class="admin-login">
    <div class="login-art">
        <div class="login-art-content">
            <a class="brand" href="${pageContext.request.contextPath}/">
                <span class="brand-mark">C</span>
                <span class="brand-text">CocktailSA.<small>ADMIN CONSOLE</small></span>
            </a>
        </div>
        <h1 class="login-word">
            <span>Cocktail</span>
            <span class="outline">SA.</span>
        </h1>
        <p class="login-art-note">这里是 CocktailSA. 个人博客的后台管理入口。</p>
        <div class="geo-ring"></div>
        <div class="geo-square"></div>
    </div>
    <div class="login-form-wrap">
        <div class="login-card">
            <h1>后台登录</h1>
            <p class="sub">输入管理员账号进入内容管理。</p>
            <c:if test="${not empty error}">
                <div class="flash flash-error"><c:out value="${error}"/></div>
            </c:if>
            <form action="${pageContext.request.contextPath}/admin/login" method="post">
                <div class="form-group">
                    <label for="username">用户名</label>
                    <input class="input" id="username" type="text" name="username" placeholder="请输入管理员用户名" required autofocus>
                </div>
                <div class="form-group">
                    <label for="password">密码</label>
                    <input class="input" id="password" type="password" name="password" placeholder="请输入密码" required>
                </div>
                <button class="btn btn-block" type="submit">登录后台 →</button>
            </form>
            <div class="login-links">
                <a href="${pageContext.request.contextPath}/">← 返回博客</a>
                <a href="${pageContext.request.contextPath}/guestbook">查看留言板</a>
            </div>
        </div>
    </div>
</div>
</body>
</html>
