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
    <title>用户登录</title>
    <link rel="stylesheet" href="static/css/app.css">
</head>
<body class="login-page">
<div class="login-box">
    <h2>用户登录</h2>
    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger">${errorMessage}</div>
    </c:if>
    <c:if test="${param.nologin == '1'}">
        <div class="alert alert-danger">请先登录！</div>
    </c:if>
    <form action="user/login" method="post">
        <div class="form-group">
            <label>邮箱</label>
            <input type="email" class="form-control" name="bemail" value="${bemail}" placeholder="请输入您的邮箱" required>
        </div>
        <div class="form-group">
            <label>密码</label>
            <input type="password" class="form-control" name="bpwd" placeholder="请输入您的密码" required>
        </div>
        <div class="form-group">
            <label>验证码</label>
            <div class="code-row">
                <input type="text" class="form-control" name="code" placeholder="请输入验证码" required>
                <img id="mycode" src="validateCode" alt="验证码" onclick="this.src='validateCode?t='+new Date().getTime()">
            </div>
            <a class="link-small" href="javascript:void(0)" onclick="document.getElementById('mycode').src='validateCode?t='+new Date().getTime()">看不清换一张</a>
        </div>
        <div class="form-actions">
            <button type="submit" class="btn btn-primary">登录</button>
            <button type="reset" class="btn btn-default">重置</button>
        </div>
    </form>
    <div class="login-links">
        <a href="user/toRegister">没有账号？立即注册</a>
        <a href="index?id=0">返回首页</a>
    </div>
</div>
</body>
</html>
