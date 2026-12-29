<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>管理员登录</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/app.css">
</head>
<body class="login-page">
<div class="login-box">
    <h2>管理员登录</h2>
    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger">${errorMessage}</div>
    </c:if>
    <c:if test="${not empty sessionScope.adminError}">
        <div class="alert alert-danger">${sessionScope.adminError}</div>
        <c:remove var="adminError" scope="session"/>
    </c:if>
    <form action="${pageContext.request.contextPath}/admin/login" method="post">
        <div class="form-group">
            <label>用户名</label>
            <input type="text" class="form-control" name="aname" value="${param.aname}" placeholder="用户名" required>
        </div>
        <div class="form-group">
            <label>密码</label>
            <input type="password" class="form-control" name="apwd" placeholder="密码" required>
        </div>
        <div class="form-actions">
            <button type="submit" class="btn btn-primary">登录</button>
            <button type="reset" class="btn btn-default">重置</button>
        </div>
    </form>
</div>
</body>
</html>
