<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    String path = request.getContextPath();
    String basePath = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort() + path + "/";
%>
<!DOCTYPE html>
<html>
<head>
    <base href="<%=basePath%>">
    <meta charset="UTF-8">
    <title>用户注册</title>
    <link rel="stylesheet" href="static/css/app.css">
    <script src="static/js/app.js"></script>
</head>
<body class="login-page">
<div class="login-box">
    <h2>用户注册</h2>
    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger">${errorMessage}</div>
    </c:if>
    <form action="user/register" method="post" onsubmit="return checkRegister()">
        <div class="form-group">
            <label>邮箱</label>
            <input type="email" class="form-control" name="bemail" value="${bemail}" placeholder="请输入您的邮箱" required>
        </div>
        <div class="form-group">
            <label>密码</label>
            <input type="password" class="form-control" id="regPwd" name="bpwd" placeholder="请输入您的密码" required>
        </div>
        <div class="form-group">
            <label>确认密码</label>
            <input type="password" class="form-control" id="regConfirm" placeholder="请再次输入您的密码" required>
        </div>
        <div class="form-actions">
            <button type="submit" class="btn btn-primary">注册</button>
            <button type="reset" class="btn btn-default">重置</button>
        </div>
    </form>
    <div class="login-links">
        <a href="user/toLogin">已有账号？立即登录</a>
        <a href="index?id=0">返回首页</a>
    </div>
</div>
</body>
</html>
